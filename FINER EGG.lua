-- [[ BLOX FRUITS CHEST AUTO FARM MENU + LIVE SERVER COUNTER ]] --

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ================= CẤU HÌNH CHO BLOX FRUITS =================
local CONFIG = {
	Keywords = { "chest" },         -- Quét mọi object trong map có chữ "chest" trong tên
	IgnoreKeywords = { "fruit", "key", "shop", "npc" }, -- Tránh nhầm các object phụ nếu có
	SearchFolder = workspace,
	TeleportDelay = 0.35,         -- Nên để >= 0.3s trong Blox Fruits để ổn định hơn
	HeightOffset = 1.5,           -- Đứng ngay trên rương để chạm/nhặt mượt
	SortByNearest = true,         -- Ưu tiên tele tới rương gần nhất trước
}
-- ==============================================================

if playerGui:FindFirstChild("ChestFarmMenuGui") then
	playerGui.ChestFarmMenuGui:Destroy()
end

local function isValidChestInstance(obj)
	local lowerName = string.lower(obj.Name)

	for _, bad in ipairs(CONFIG.IgnoreKeywords) do
		if string.find(lowerName, bad, 1, true) then
			return false
		end
	end

	for _, key in ipairs(CONFIG.Keywords) do
		if string.find(lowerName, key, 1, true) then
			return true
		end
	end

	return false
end

local function getPartPosition(part)
	if not part or not part.Parent then return nil end
	if part:IsA("BasePart") then
		return part.CFrame
	elseif part:IsA("Model") then
		local primary = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart", true)
		return primary and primary.CFrame or nil
	end
	return nil
end

-- Hàm lấy danh sách rương đang tồn tại thật sự trong server Blox Fruits
local function getChests()
	local found = {}
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local myPos = hrp and hrp.Position or Vector3.zero

	for _, obj in ipairs(CONFIG.SearchFolder:GetDescendants()) do
		if (obj:IsA("BasePart") or obj:IsA("Model")) and isValidChestInstance(obj) then
			local targetPart = nil

			if obj:IsA("BasePart") then
				targetPart = obj
			elseif obj:IsA("Model") then
				targetPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			end

			if targetPart and targetPart.Parent then
				-- Kiểm tra rương còn hiển thị & có kích thước hợp lệ
				local visible = true
				if targetPart:IsA("BasePart") then
					if targetPart.Transparency >= 0.98 or targetPart.Size.Magnitude < 0.5 then
						visible = false
					end
				end

				-- Kiểm tra nếu có TouchInterest/Prompt hoặc còn trong workspace
				if visible then
					local cf = targetPart:IsA("BasePart") and targetPart.CFrame or getPartPosition(targetPart)
					if cf then
						local dist = (cf.Position - myPos).Magnitude
						table.insert(found, {
							Instance = obj,
							Part = targetPart,
							CFrame = cf,
							Distance = dist
						})
					end
				end
			end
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

	for _, desc in ipairs(chestData.Instance:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then
			pcall(function()
				fireproximityprompt(desc)
			end)
		elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") and typeof(firetouchinterest) == "function" then
			pcall(function()
				firetouchinterest(hrp, desc.Parent, 0)
				task.wait(0.05)
				firetouchinterest(hrp, desc.Parent, 1)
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
mainFrame.Name = "MainFrame"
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
topBar.Name = "TopBar"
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
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -24, 1, -50)
contentFrame.Position = UDim2.new(0, 12, 0, 44)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local statusCard = Instance.new("Frame")
statusCard.Name = "StatusCard"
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
statusTitle.Text = "STATUS • RƯƠNG TRONG SERVER"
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
toggleBtn.Name = "ToggleFarmButton"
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

-- ================= KÉO THẢ & THU GỌN =================
local dragging = false
local dragInput, dragStart, startPos

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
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
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		contentFrame.Visible = false
		minBtn.Text = "+"
		TweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Size = UDim2.new(0, 250, 0, 38)
		}):Play()
	else
		minBtn.Text = "-"
		TweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Size = UDim2.new(0, 250, 0, 165)
		}):Play()
		task.wait(0.15)
		if not isMinimized then
			contentFrame.Visible = true
		end
	end
end)

-- ================= CẬP NHẬT STATUS SỐ LƯỢNG RƯƠNG =================
task.spawn(function()
	while screenGui.Parent do
		local chests = getChests()
		local count = #chests
		chestCountLabel.Text = "Hiện có: " .. tostring(count) .. " rương"

		if count > 0 then
			statusDot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
		else
			statusDot.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
		end

		task.wait(0.5)
	end
end)

-- ================= LOGIC AUTO FARM TELE THẲNG VÀO RƯƠNG =================
local farming = false

local function updateToggleVisual()
	if farming then
		toggleBtn.Text = "FARM CHEST: ON"
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), {
			BackgroundColor3 = Color3.fromRGB(22, 163, 74)
		}):Play()
	else
		toggleBtn.Text = "FARM CHEST: OFF"
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), {
			BackgroundColor3 = Color3.fromRGB(59, 130, 246)
		}):Play()
	end
end

toggleBtn.MouseButton1Click:Connect(function()
	farming = not farming
	updateToggleVisual()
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

				if chestData.CFrame and hrp and humanoid and humanoid.Health > 0 then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = chestData.CFrame * CFrame.new(0, CONFIG.HeightOffset, 0)

					interactWithChest(chestData)
				end

				task.wait(CONFIG.TeleportDelay)
			end
		end
		task.wait(0.2)
	end
end)
