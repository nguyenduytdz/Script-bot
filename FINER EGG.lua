-- [[ BLOX FRUITS CHEST FARM - FIX LOOP 1 SPOT & FALSE CHESTS ]] --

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
	BaseDelay = 0.45,
	RandomJitter = 0.15,
	StepDistance = 260,
	StepDelay = 0.06,
	HeightOffset = 1.6,
	MaxTimePerChest = 1.8,        -- Tối đa 1.8s cho 1 rương để không đứng lì 1 chỗ
	RevisitCooldown = 45,         -- Thời gian chờ trước khi xét lại rương cũ
	MaxAttemptsPerSpot = 2,       -- Nếu lặp lại 1 vị trí quá 2 lần sẽ chặn tạm vị trí đó
	BlockDuration = 90,           -- Chặn tọa độ bị lặp trong 90 giây
	MaxChestSize = 14,            -- Rương thật không thể to như nguyên hòn đảo/sàn nhà
	DisableCollision = true,
}

-- ================= CHỐNG LẶP LẠI 1 VỊ TRÍ =================
local spotAttempts = {}   -- [key] = { count = number, lastTime = number }
local blockedSpots = {}   -- [key] = expireClock

local function getSpotKey(pos)
	-- Làm tròn tọa độ theo lưới 18 studs để nhận diện cùng 1 chỗ bị lặp
	local gx = math.floor(pos.X / 18 + 0.5)
	local gy = math.floor(pos.Y / 18 + 0.5)
	local gz = math.floor(pos.Z / 18 + 0.5)
	return string.format("%d_%d_%d", gx, gy, gz)
end

local function isSpotBlocked(pos)
	local key = getSpotKey(pos)
	local expTime = blockedSpots[key]
	if not expTime then return false end
	if os.clock() >= expTime then
		blockedSpots[key] = nil
		spotAttempts[key] = nil
		return false
	end
	return true
end

local function recordSpotVisit(pos)
	local key = getSpotKey(pos)
	local now = os.clock()
	local entry = spotAttempts[key]

	if not entry or (now - entry.lastTime) > 30 then
		entry = { count = 0, lastTime = now }
		spotAttempts[key] = entry
	end

	entry.count += 1
	entry.lastTime = now

	if entry.count >= CONFIG.MaxAttemptsPerSpot then
		blockedSpots[key] = now + CONFIG.BlockDuration
		spotAttempts[key] = nil
		return true -- Báo hiệu vị trí này vừa bị đưa vào danh sách chặn lặp
	end

	return false
end

-- ================= HÀM HỖ TRỢ NHÂN VẬT & RƯƠNG =================
local function getCharacterParts()
	local character = player.Character
	if not character or not character.Parent then return nil, nil, nil end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp or humanoid.Health <= 0 then
		return nil, nil, nil
	end

	return character, humanoid, hrp
end

local function applySafeMovementState(character, hrp, active)
	pcall(function()
		if not character or not hrp then return end
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero

		if CONFIG.DisableCollision then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = not active
				end
			end
		end
	end)
end

local function isCharacterOrNPC(obj)
	local model = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
	if not model then return false end
	return model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function isPartReasonableSize(part)
	if not part or not part:IsA("BasePart") then return false end
	local sz = part.Size
	if sz.X > CONFIG.MaxChestSize or sz.Y > CONFIG.MaxChestSize or sz.Z > CONFIG.MaxChestSize then
		return false
	end
	if sz.Magnitude < 0.4 then
		return false
	end
	return true
end

local function resolveTargetPart(obj)
	if not obj or not obj.Parent or isCharacterOrNPC(obj) then
		return nil
	end

	if obj:IsA("BasePart") then
		if isPartReasonableSize(obj) then
			return obj
		end
		return nil
	elseif obj:IsA("Model") then
		local touch = obj:FindFirstChildWhichIsA("TouchTransmitter", true)
		if touch and touch.Parent and touch.Parent:IsA("BasePart") and isPartReasonableSize(touch.Parent) then
			return touch.Parent
		end
		local candidate = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		if candidate and isPartReasonableSize(candidate) then
			return candidate
		end
	end

	return nil
end

local function looksLikeChest(obj)
	if isCharacterOrNPC(obj) then return false end

	local nameLower = string.lower(obj.Name)
	local badWords = {
		"fruit", "shop", "npc", "water", "sea", "island", "map",
		"tree", "rock", "grass", "wall", "floor", "ground", "door",
		"button", "tele", "spawn", "portal", "quest", "boss", "raid"
	}

	for _, bad in ipairs(badWords) do
		if string.find(nameLower, bad, 1, true) then
			return false
		end
	end

	-- Ưu tiên tên có chứa "chest" hoặc Tag chứa "chest"
	if string.find(nameLower, "chest", 1, true) then
		return true
	end

	for _, tag in ipairs(CollectionService:GetTags(obj)) do
		if string.find(string.lower(tag), "chest", 1, true) then
			return true
		end
	end

	return false
end

local recentChests = {}

local function isChestRecentlyVisited(part)
	local lastTime = recentChests[part]
	if not lastTime then return false end
	if (os.clock() - lastTime) >= CONFIG.RevisitCooldown then
		recentChests[part] = nil
		return false
	end
	return true
end

local function markChestVisited(part)
	if part then
		recentChests[part] = os.clock()
	end
end

local function getChests(includeVisited)
	local found = {}
	local seenParts = {}
	local _, _, hrp = getCharacterParts()
	local myPos = hrp and hrp.Position or Vector3.zero

	for _, obj in ipairs(workspace:GetDescendants()) do
		if looksLikeChest(obj) then
			local part = resolveTargetPart(obj)
			if part and part.Parent and not seenParts[part] then
				if not isSpotBlocked(part.Position) then
					if includeVisited or not isChestRecentlyVisited(part) then
						seenParts[part] = true
						table.insert(found, {
							Instance = obj,
							Part = part,
							Distance = (part.Position - myPos).Magnitude
						})
					end
				end
			end
		end
	end

	table.sort(found, function(a, b)
		return a.Distance < b.Distance
	end)

	return found
end

local function triggerTouch(hrp, part)
	if not hrp or not part or not part.Parent then return end
	if typeof(firetouchinterest) == "function" then
		pcall(function()
			firetouchinterest(hrp, part, 0)
			task.wait(0.04)
			firetouchinterest(hrp, part, 1)
		end)
	end
end

local function moveSafelyToCFrame(targetCFrame, farmingFlagGetter)
	local character, humanoid, hrp = getCharacterParts()
	if not character or not humanoid or not hrp then return false end

	applySafeMovementState(character, hrp, true)

	local startPos = hrp.Position
	local endPos = targetCFrame.Position
	local totalDist = (endPos - startPos).Magnitude

	if totalDist > CONFIG.StepDistance then
		local steps = math.clamp(math.ceil(totalDist / CONFIG.StepDistance), 2, 12)
		for i = 1, steps do
			if not farmingFlagGetter() then
				applySafeMovementState(character, hrp, false)
				return false
			end

			character, humanoid, hrp = getCharacterParts()
			if not character or not humanoid or not hrp then return false end

			local alpha = i / steps
			local stepPos = startPos:Lerp(endPos, alpha)
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hrp.CFrame = CFrame.new(stepPos, endPos)
			end)
			task.wait(CONFIG.StepDelay)
		end
	end

	character, humanoid, hrp = getCharacterParts()
	if not character or not humanoid or not hrp then return false end

	pcall(function()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = targetCFrame
	end)

	return true
end

local function farmSingleChest(chestData, farmingFlagGetter)
	local startClock = os.clock()
	if not chestData or not chestData.Part or not chestData.Part.Parent then
		return false
	end

	local chestPos = chestData.Part.Position
	if isSpotBlocked(chestPos) then
		return false
	end

	markChestVisited(chestData.Part)
	local justBlocked = recordSpotVisit(chestPos)
	if justBlocked then
		return false
	end

	while farmingFlagGetter() and (os.clock() - startClock) < CONFIG.MaxTimePerChest do
		if not chestData.Part or not chestData.Part.Parent then
			break
		end

		local targetCF = chestData.Part.CFrame * CFrame.new(0, CONFIG.HeightOffset, 0)
		local moved = moveSafelyToCFrame(targetCF, farmingFlagGetter)
		if not moved then
			break
		end

		local character, humanoid, hrp = getCharacterParts()
		if not character or not humanoid or not hrp then
			break
		end

		triggerTouch(hrp, chestData.Part)

		for _, desc in ipairs(chestData.Instance:GetDescendants()) do
			if not farmingFlagGetter() then break end
			if desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
				triggerTouch(hrp, desc.Parent)
			elseif desc:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then
				pcall(function()
					fireproximityprompt(desc)
				end)
			end
		end

		if (hrp.Position - chestData.Part.Position).Magnitude <= 14 then
			task.wait(0.12)
			break
		end

		task.wait(0.15)
	end

	return true
end

-- ================= GIAO DIỆN MENU =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChestFarmMenuGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 260, 0, 174)
mainFrame.Position = UDim2.new(0.5, -130, 0.35, -87)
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
titleLabel.Text = "FULL ISLAND CHEST"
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
statusCard.Size = UDim2.new(1, 0, 0, 58)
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
statusTitle.Size = UDim2.new(1, -34, 0, 16)
statusTitle.Position = UDim2.new(0, 30, 0, 6)
statusTitle.BackgroundTransparency = 1
statusTitle.Text = "STATUS • RƯƠNG TRONG MAP"
statusTitle.TextColor3 = Color3.fromRGB(150, 160, 182)
statusTitle.TextSize = 10
statusTitle.Font = Enum.Font.GothamBold
statusTitle.TextXAlignment = Enum.TextXAlignment.Left
statusTitle.Parent = statusCard

local chestCountLabel = Instance.new("TextLabel")
chestCountLabel.Size = UDim2.new(1, -34, 0, 20)
chestCountLabel.Position = UDim2.new(0, 30, 0, 21)
chestCountLabel.BackgroundTransparency = 1
chestCountLabel.Text = "Hiện có: 0 rương"
chestCountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
chestCountLabel.TextSize = 13
chestCountLabel.Font = Enum.Font.GothamBold
chestCountLabel.TextXAlignment = Enum.TextXAlignment.Left
chestCountLabel.Parent = statusCard

local stateSubLabel = Instance.new("TextLabel")
stateSubLabel.Size = UDim2.new(1, -34, 0, 14)
stateSubLabel.Position = UDim2.new(0, 30, 0, 41)
stateSubLabel.BackgroundTransparency = 1
stateSubLabel.Text = "Chống lặp 1 chỗ: Bật"
stateSubLabel.TextColor3 = Color3.fromRGB(130, 190, 155)
stateSubLabel.TextSize = 10
stateSubLabel.Font = Enum.Font.GothamMedium
stateSubLabel.TextXAlignment = Enum.TextXAlignment.Left
stateSubLabel.Parent = statusCard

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
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 260, 0, 38) }):Play()
	else
		minBtn.Text = "-"
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 260, 0, 174) }):Play()
		task.wait(0.15)
		if not isMinimized then contentFrame.Visible = true end
	end
end)

-- Cập nhật Status
task.spawn(function()
	while screenGui.Parent do
		local ok, chests = pcall(getChests, true)
		local count = (ok and type(chests) == "table") and #chests or 0
		chestCountLabel.Text = "Hiện có: " .. tostring(count) .. " rương"
		statusDot.BackgroundColor3 = count > 0 and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
		task.wait(0.5)
	end
end)

-- Nút bật/tắt Farm Chest
local farming = false
toggleBtn.MouseButton1Click:Connect(function()
	farming = not farming
	if farming then
		toggleBtn.Text = "FARM CHEST: ON"
		stateSubLabel.Text = "Đang tìm rương mới..."
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(22, 163, 74) }):Play()
	else
		toggleBtn.Text = "FARM CHEST: OFF"
		stateSubLabel.Text = "Chống lặp 1 chỗ: Bật"
		local character, _, hrp = getCharacterParts()
		applySafeMovementState(character, hrp, false)
		TweenService:Create(toggleBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(59, 130, 246) }):Play()
	end
end)

-- Vòng lặp chính
task.spawn(function()
	while screenGui.Parent do
		if farming then
			local ok, chests = pcall(getChests, false)
			if ok and type(chests) == "table" and #chests > 0 then
				for _, chestData in ipairs(chests) do
					if not farming then break end
					stateSubLabel.Text = string.format("Rương cách %.0fm...", chestData.Distance)
					farmSingleChest(chestData, function() return farming end)

					local jitter = math.random() * CONFIG.RandomJitter
					task.wait(CONFIG.BaseDelay + jitter)
				end
			else
				table.clear(recentChests)
				stateSubLabel.Text = "Đang quét lại toàn bộ rương..."
				task.wait(0.6)
			end
		end
		task.wait(0.2)
	end
end)
