-- [[ BLOX FRUITS CHEST AUTO FARM - BẢN SỬA NHẬN DIỆN RƯƠNG ]] --

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("ChestFarmMenuGui") then
	playerGui.ChestFarmMenuGui:Destroy()
end

local CONFIG = {
	TeleportDelay = 0.35,
	HeightOffset = 1,
	SortByNearest = true,
}

-- Hàm kiểm tra 1 object có phải rương trong Blox Fruits không
local function getChestPart(obj)
	if not obj or not obj.Parent then return nil end

	-- Bỏ qua nhân vật người chơi và NPC
	if obj:FindFirstAncestorOfClass("Model") then
		local ancestorModel = obj:FindFirstAncestorOfClass("Model")
		if ancestorModel:FindFirstChildOfClass("Humanoid") then
			return nil
		end
	end

	local nameLower = string.lower(obj.Name)

	-- 1. Kiểm tra Tag của CollectionService (Blox Fruits hay gắn tag cho rương/spawn)
	local hasChestTag = false
	for _, tag in ipairs(CollectionService:GetTags(obj)) do
		if string.find(string.lower(tag), "chest", 1, true) then
			hasChestTag = true
			break
		end
	end

	-- 2. Kiểm tra tên (Chest1, Chest2, Chest3, GoldChest, DiamondChest...)
	local hasChestName = string.find(nameLower, "chest", 1, true) ~= nil
		and not string.find(nameLower, "fruit", 1, true)
		and not string.find(nameLower, "shop", 1, true)
		and not string.find(nameLower, "npc", 1, true)

	if hasChestTag or hasChestName then
		if obj:IsA("BasePart") then
			return obj
		elseif obj:IsA("Model") then
			-- Ưu tiên part có TouchTransmitter (hitbox nhặt tiền), nếu không thì lấy PrimaryPart hoặc BasePart bất kỳ
			local touch = obj:FindFirstChildWhichIsA("TouchTransmitter", true)
			if touch and touch.Parent and touch.Parent:IsA("BasePart") then
				return touch.Parent
			end
			return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		end
	end

	return nil
end

local function getChests()
	local found = {}
	local seenModels = {}
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local myPos = hrp and hrp.Position or Vector3.zero

	-- Quét qua CollectionService trước
	for _, tag in ipairs(CollectionService:GetAllTags()) do
		if string.find(string.lower(tag), "chest", 1, true) then
			for _, taggedObj in ipairs(CollectionService:GetTagged(tag)) do
				local part = getChestPart(taggedObj)
				if part and part.Parent and not seenModels[part] then
					seenModels[part] = true
					table.insert(found, {
						Instance = taggedObj,
						Part = part,
						CFrame = part.CFrame,
						Distance = (part.Position - myPos).Magnitude
					})
				end
			end
		end
	end

	-- Quét thêm toàn bộ workspace
	for _, obj in ipairs(workspace:GetDescendants()) do
		local part = getChestPart(obj)
		if part and part.Parent and not seenModels[part] then
			seenModels[part] = true
			table.insert(found, {
				Instance = obj,
				Part = part,
				CFrame = part.CFrame,
				Distance = (part.Position - myPos).Magnitude
			})
		end
	end

	if CONFIG.SortByNearest then
		table.sort(found, function(a, b)
			return a.Distance < b.Distance
		end)
	end

	return found
end

local function interactWithChest(chestData)
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if typeof(firetouchinterest) == "function" and chestData.Part then
		pcall(function()
			firetouchinterest(hrp, chestData.Part, 0)
			task.wait(0.05)
			firetouchinterest(hrp, chestData.Part, 1)
		end)
	end

	for _, desc in ipairs(chestData.Instance:GetDescendants()) do
		if desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") and typeof(firetouchinterest) == "function" then
			pcall(function()
				firetouchinterest(hrp, desc.Parent, 0)
				task.wait(0.05)
				firetouchinterest(hrp, desc.Parent, 1)
			end)
		elseif desc:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then
			pcall(function()
				fireproximityprompt(desc)
			end)
		end
	end
end

-- ================= GIAO DIỆN MENU =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChestFarmMenuGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 250, 0, 165)
mainFrame.Position = UDim2.new(0.5, -125, 0.35, -82)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(58, 64, 82)
mainStroke.Thickness = 1.2
mainStroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 12)
topFix.Position = UDim2.new(0, 0, 1, -12)
topFix.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
topFix.BorderSizePixel = 0
topFix.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "BLOX FRUITS CHEST"
titleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
titleLabel.TextSize = 14
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -34, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 58)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(220, 225, 240)
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 7)
minCorner.Parent = minBtn

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -24, 1, -50)
contentFrame.Position = UDim2.new(0, 12, 0, 44)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local statusCard = Instance.new("Frame")
statusCard.Size = UDim2.new(1, 0, 0, 52)
statusCard.BackgroundColor3 = Color3.fromRGB(30, 34, 45)
statusCard.BorderSizePixel = 0
statusCard.Parent = contentFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 9)
statusCorner.Parent = statusCard

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(48, 54, 70)
statusStroke.Thickness = 1
statusStroke.Parent = statusCard

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 10, 0, 10)
statusDot.Position = UDim2.new(0, 12, 0.5, -5)
statusDot.BackgroundColor3 = Color3.fromRGB(255, 193, 7)
statusDot.BorderSizePixel = 0
statusDot.Parent = statusCard

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = statusDot

local statusTitle = Instance.new("TextLabel")
statusTitle.Size = UDim2.new(1, -34, 0, 18)
statusTitle.Position = UDim2.new(0, 30, 0, 7)
statusTitle.BackgroundTransparency = 1
statusTitle.Text = "STATUS • RƯƠNG ĐÃ TẢI TRONG MAP"
statusTitle.TextColor3 = Color3.fromRGB(150, 160, 182)
statusTitle.TextSize = 10
statusTitle.Font = Enum.Font.GothamBold
statusTitle.TextXAlignment = Enum.TextXAlignment.Left
statusTitle.Parent = statusCard

local chestCountLabel = Instance.new("TextLabel")
chestCountLabel.Size = UDim2.new(1, -34, 0, 22)
chestCountLabel.Position = UDim2.new(0, 30, 0, 23)
chestCountLabel.BackgroundTransparency = 1
chestCountLabel.Text = "Đang đếm: 0 rương"
chestCountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
chestCountLabel.TextSize = 14
chestCountLabel.Font = Enum.Font.GothamBold
chestCountLabel.TextXAlignment = Enum.TextXAlignment.Left
chestCountLabel.Parent = statusCard

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, 0, 0, 44)
toggleBtn.Position = UDim2.new(0, 0, 1, -44)
toggleBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
toggleBtn.Text = "FARM CHEST: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = contentFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 9)
toggleCorner.Parent = toggleBtn

-- Kéo thả
local dragging, dragInput, dragStart, startPos
topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Thu gọn
local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		contentFrame.Visible = false
		minBtn.Text = "+"
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 250, 0, 38) }):Play()
	else
		minBtn.Text = "-"
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 250, 0, 165) }):Play()
		task.wait(0.15)
		if not isMinimized then contentFrame.Visible = true end
	end
end)

-- Cập nhật Status
task.spawn(function()
	while screenGui.Parent do
		local chests = getChests()
		local count = #chests
		chestCountLabel.Text = "Hiện có: " .. tostring(count) .. " rương"
		statusDot.BackgroundColor3 = count > 0 and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
		task.wait(0.5)
	end
end)

-- Auto Farm
local farming = false
toggleBtn.MouseButton1Click:Connect(function()
	farming = not farming
	if farming then
		toggleBtn.Text = "FARM CHEST: ON"
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(22, 163, 74) }):Play()
	else
		toggleBtn.Text = "FARM CHEST: OFF"
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(59, 130, 246) }):Play()
	end
end)

task.spawn(function()
	while screenGui.Parent do
		if farming then
			local chests = getChests()
			for _, chestData in ipairs(chests) do
				if not farming then break end
				local character = player.Character
				local hrp = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if chestData.Part and chestData.Part.Parent and hrp and humanoid and humanoid.Health > 0 then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = chestData.Part.CFrame * CFrame.new(0, CONFIG.HeightOffset, 0)
					interactWithChest(chestData)
				end
				task.wait(CONFIG.TeleportDelay)
			end
		end
		task.wait(0.2)
	end
end)
