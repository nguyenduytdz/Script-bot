-- [[ BLOX FRUITS FAST TELE CHEST FARM + AUTO RE-EXEC ON HOP ]] --

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("ChestFarmMenuGui") then
	playerGui.ChestFarmMenuGui:Destroy()
end

local CONFIG = {
	TeleportDelay = 0.08,         -- Giảm độ trễ để tele sang rương tiếp theo nhanh hơn
	HeightOffset = 1.0,           -- Tele thẳng vào ngay trên rương
	MaxTimePerChest = 0.65,       -- Giảm tối đa thời gian xử lý 1 rương để không bị chậm nhịp
	MaxChestSize = 14,
	DisableCollision = true,
	IslandScanWait = 0.35,        -- Tải nhanh rương khi chuyển sang cụm đảo tiếp theo
	PreferLowPlayerServer = true,
	AutoResumeAfterHop = true,    -- Tự bật lại Farm Chest sau khi vào server mới
}

local SEA_WAYPOINTS = {
	[2753915549] = {
		Vector3.new(1071, 16, 1426),
		Vector3.new(-1603, 36, 145),
		Vector3.new(-1181, 4, 3803),
		Vector3.new(944, 20, 4373),
		Vector3.new(-4607, 872, -1667),
		Vector3.new(4851, 5, 718),
		Vector3.new(-1442, 62, -2832),
		Vector3.new(-5231, 8, 8500),
		Vector3.new(61163, 11, 1819),
		Vector3.new(5244, 38, 4050),
	},
	[4442272183] = {
		Vector3.new(-11, 29, 2771),
		Vector3.new(-2272, 72, -3156),
		Vector3.new(-5411, 48, -721),
		Vector3.new(753, 408, -5274),
		Vector3.new(-5924, 15, -4530),
		Vector3.new(-3052, 239, -10191),
		Vector3.new(5749, 28, -6421),
		Vector3.new(-5084, 314, -3150),
	},
	[7449423635] = {
		Vector3.new(-288, 73, 5342),
		Vector3.new(5730, 601, -282),
		Vector3.new(2828, 442, -911),
		Vector3.new(-11993, 331, -8844),
		Vector3.new(-5073, 314, -3150),
		Vector3.new(-9515, 142, 5537),
		Vector3.new(-2097, 38, -10192),
		Vector3.new(-16269, 23, 1371),
	}
}

-- ================= TỰ CHẠY LẠI SCRIPT KHI ĐỔI SERVER =================
local farming = false
local autoHopEnabled = true
local isHopping = false
local queuedOnce = false

local function getReExecuteSource(shouldAutoFarm)
	local autoFlag = shouldAutoFarm and "true" or "false"
	-- Nếu Executor có lưu script gốc hoặc dùng loadstring/clipboard, ưu tiên chạy lại sạch sẽ
	return string.format([[
		getgenv().CF_AUTO_START = %s
		local src = getgenv().CF_SCRIPT_SOURCE
		if type(src) == "string" and #src > 100 then
			local fn = loadstring(src)
			if fn then pcall(fn) end
		end
	]], autoFlag)
end

-- Lưu mã nguồn hiện tại nếu Executor hỗ trợ debug/getinfo hoặc chạy từ file/chuỗi
pcall(function()
	if not getgenv().CF_SCRIPT_SOURCE and debug and debug.info then
		local infoSource = debug.info(1, "s")
		if type(infoSource) == "string" and #infoSource > 100 and not string.match(infoSource, "^%[C%]") then
			getgenv().CF_SCRIPT_SOURCE = infoSource
		end
	end
end)

local function queueScriptOnTeleport(shouldAutoFarm)
	if queuedOnce then return end
	local queueFn = queue_on_teleport
		or (syn and syn.queue_on_teleport)
		or (fluxus and fluxus.queue_on_teleport)

	if typeof(queueFn) == "function" then
		pcall(function()
			queueFn(getReExecuteSource(shouldAutoFarm))
			queuedOnce = true
		end)
	end
end

-- ================= FAST SERVER HOP =================
local visitedServers = { [game.JobId] = true }

local function fastServerHop(statusCallback)
	if isHopping then return end
	isHopping = true

	queueScriptOnTeleport(CONFIG.AutoResumeAfterHop and farming)

	if statusCallback then
		statusCallback("Đang nhảy server nhanh...")
	end

	local placeId = game.PlaceId
	local currentJobId = game.JobId

	task.spawn(function()
		local servers = {}
		local sortOrder = CONFIG.PreferLowPlayerServer and "Asc" or "Desc"
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100",
			placeId,
			sortOrder
		)

		local ok, response = pcall(function()
			return game:HttpGet(url)
		end)

		if ok and response then
			local decodeOk, data = pcall(function()
				return HttpService:JSONDecode(response)
			end)

			if decodeOk and data and type(data.data) == "table" then
				for _, srv in ipairs(data.data) do
					if type(srv) == "table"
						and srv.id
						and srv.id ~= currentJobId
						and not visitedServers[srv.id]
						and tonumber(srv.playing)
						and tonumber(srv.maxPlayers)
						and srv.playing < srv.maxPlayers then
						table.insert(servers, srv)
					end
				end
			end
		end

		if #servers > 0 then
			local poolSize = math.min(#servers, 15)
			local chosen = servers[math.random(1, poolSize)]
			visitedServers[chosen.id] = true

			if statusCallback then
				statusCallback(string.format("Hop -> (%d/%d)...", chosen.playing, chosen.maxPlayers))
			end

			pcall(function()
				TeleportService:TeleportToPlaceInstance(placeId, chosen.id, player)
			end)
		else
			if statusCallback then
				statusCallback("Hop dự phòng...")
			end
			pcall(function()
				TeleportService:Teleport(placeId, player)
			end)
		end

		task.wait(3.5)
		isHopping = false
		queuedOnce = false
	end)
end

TeleportService.TeleportInitFailed:Connect(function()
	isHopping = false
	queuedOnce = false
	task.wait(0.15)
	fastServerHop()
end)

-- ================= CHỐNG LẶP 1 VỊ TRÍ =================
local spotAttempts = {}
local blockedSpots = {}

local function getSpotKey(pos)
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

	if entry.count >= 2 then
		blockedSpots[key] = now + 90
		spotAttempts[key] = nil
		return true
	end

	return false
end

-- ================= TELE THẲNG & QUÉT RƯƠNG =================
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

local function setNoClip(character, active)
	if not CONFIG.DisableCollision or not character then return end
	pcall(function()
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = not active
			end
		end
	end)
end

local function instantTeleport(targetCFrame)
	local character, humanoid, hrp = getCharacterParts()
	if not character or not humanoid or not hrp then return false end

	setNoClip(character, true)
	pcall(function()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = targetCFrame
	end)
	return true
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
	return sz.Magnitude >= 0.4
end

local function resolveTargetPart(obj)
	if not obj or not obj.Parent or isCharacterOrNPC(obj) then
		return nil
	end

	if obj:IsA("BasePart") then
		return isPartReasonableSize(obj) and obj or nil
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

local visitedParts = {}

local function getChests()
	local found = {}
	local seenParts = {}
	local _, _, hrp = getCharacterParts()
	local myPos = hrp and hrp.Position or Vector3.zero

	for _, obj in ipairs(workspace:GetDescendants()) do
		if looksLikeChest(obj) then
			local part = resolveTargetPart(obj)
			if part and part.Parent and not seenParts[part] and not visitedParts[part] then
				if not isSpotBlocked(part.Position) then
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
			task.wait(0.015)
			firetouchinterest(hrp, part, 1)
		end)
	end
end

local function farmSingleChest(chestData, farmingFlagGetter)
	local startClock = os.clock()
	if not chestData or not chestData.Part or not chestData.Part.Parent then
		return false
	end

	visitedParts[chestData.Part] = true
	local chestPos = chestData.Part.Position
	if isSpotBlocked(chestPos) or recordSpotVisit(chestPos) then
		return false
	end

	while farmingFlagGetter() and (os.clock() - startClock) < CONFIG.MaxTimePerChest do
		if not chestData.Part or not chestData.Part.Parent then
			break
		end

		local targetCF = chestData.Part.CFrame * CFrame.new(0, CONFIG.HeightOffset, 0)
		if not instantTeleport(targetCF) then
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
			break
		end

		task.wait(0.04)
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
mainFrame.Size = UDim2.new(0, 268, 0, 224)
mainFrame.Position = UDim2.new(0.5, -134, 0.35, -112)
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
titleLabel.Text = "TURBO TELE + AUTO HOP"
titleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
titleLabel.TextSize = 13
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
statusTitle.Text = "STATUS • RƯƠNG CÒN LẠI"
statusTitle.TextColor3 = Color3.fromRGB(150, 160, 182)
statusTitle.TextSize = 10
statusTitle.Font = Enum.Font.GothamBold
statusTitle.TextXAlignment = Enum.TextXAlignment.Left
statusTitle.Parent = statusCard

local chestCountLabel = Instance.new("TextLabel")
chestCountLabel.Size = UDim2.new(1, -34, 0, 20)
chestCountLabel.Position = UDim2.new(0, 30, 0, 21)
chestCountLabel.BackgroundTransparency = 1
chestCountLabel.Text = "Còn lại: 0 rương"
chestCountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
chestCountLabel.TextSize = 13
chestCountLabel.Font = Enum.Font.GothamBold
chestCountLabel.TextXAlignment = Enum.TextXAlignment.Left
chestCountLabel.Parent = statusCard

local stateSubLabel = Instance.new("TextLabel")
stateSubLabel.Size = UDim2.new(1, -34, 0, 14)
stateSubLabel.Position = UDim2.new(0, 30, 0, 41)
stateSubLabel.BackgroundTransparency = 1
stateSubLabel.Text = "Tele nhanh + Tự chạy lại khi Hop"
stateSubLabel.TextColor3 = Color3.fromRGB(130, 190, 155)
stateSubLabel.TextSize = 10
stateSubLabel.Font = Enum.Font.GothamMedium
stateSubLabel.TextXAlignment = Enum.TextXAlignment.Left
stateSubLabel.Parent = statusCard

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, 0, 0, 42)
toggleBtn.Position = UDim2.new(0, 0, 0, 68)
toggleBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
toggleBtn.Text = "FARM CHEST: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 13
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = contentFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 9)
toggleCorner.Parent = toggleBtn

local autoHopBtn = Instance.new("TextButton")
autoHopBtn.Size = UDim2.new(0.64, -4, 0, 42)
autoHopBtn.Position = UDim2.new(0, 0, 0, 118)
autoHopBtn.BackgroundColor3 = Color3.fromRGB(234, 88, 12)
autoHopBtn.Text = "AUTO HOP: ON"
autoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoHopBtn.TextSize = 12
autoHopBtn.Font = Enum.Font.GothamBold
autoHopBtn.AutoButtonColor = false
autoHopBtn.Parent = contentFrame

local autoHopCorner = Instance.new("UICorner")
autoHopCorner.CornerRadius = UDim.new(0, 9)
autoHopCorner.Parent = autoHopBtn

local hopNowBtn = Instance.new("TextButton")
hopNowBtn.Size = UDim2.new(0.36, -2, 0, 42)
hopNowBtn.Position = UDim2.new(0.64, 2, 0, 118)
hopNowBtn.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
hopNowBtn.Text = "HOP NGAY"
hopNowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hopNowBtn.TextSize = 12
hopNowBtn.Font = Enum.Font.GothamBold
hopNowBtn.AutoButtonColor = false
hopNowBtn.Parent = contentFrame

local hopNowCorner = Instance.new("UICorner")
hopNowCorner.CornerRadius = UDim.new(0, 9)
hopNowCorner.Parent = hopNowBtn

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
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 268, 0, 38) }):Play()
	else
		minBtn.Text = "-"
		TweenService:Create(mainFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 268, 0, 224) }):Play()
		task.wait(0.15)
		if not isMinimized then contentFrame.Visible = true end
	end
end)

-- Cập nhật Status
task.spawn(function()
	while screenGui.Parent do
		local ok, chests = pcall(getChests)
		local count = (ok and type(chests) == "table") and #chests or 0
		chestCountLabel.Text = "Còn lại: " .. tostring(count) .. " rương"
		statusDot.BackgroundColor3 = count > 0 and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
		task.wait(0.25)
	end
end)

local function setFarmingState(state)
	farming = state
	if farming then
		toggleBtn.Text = "FARM CHEST: ON"
		stateSubLabel.Text = "Đang tele nhanh tới rương..."
		TweenService:Create(toggleBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(22, 163, 74) }):Play()
	else
		toggleBtn.Text = "FARM CHEST: OFF"
		stateSubLabel.Text = "Đã tạm dừng farm"
		local character = getCharacterParts()
		setNoClip(character, false)
		TweenService:Create(toggleBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(59, 130, 246) }):Play()
	end
end

toggleBtn.MouseButton1Click:Connect(function()
	setFarmingState(not farming)
end)

autoHopBtn.MouseButton1Click:Connect(function()
	autoHopEnabled = not autoHopEnabled
	if autoHopEnabled then
		autoHopBtn.Text = "AUTO HOP: ON"
		TweenService:Create(autoHopBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(234, 88, 12) }):Play()
	else
		autoHopBtn.Text = "AUTO HOP: OFF"
		TweenService:Create(autoHopBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(71, 85, 105) }):Play()
	end
end)

hopNowBtn.MouseButton1Click:Connect(function()
	fastServerHop(function(msg)
		stateSubLabel.Text = msg
	end)
end)

-- Tự bật lại nếu vừa Hop từ server trước sang
if getgenv().CF_AUTO_START == true then
	getgenv().CF_AUTO_START = false
	task.defer(function()
		task.wait(0.8)
		setFarmingState(true)
	end)
end

-- Vòng lặp Tele nhanh
local islandIndex = 0
task.spawn(function()
	local waypoints = SEA_WAYPOINTS[game.PlaceId] or {}

	while screenGui.Parent do
		if farming and not isHopping then
			local ok, chests = pcall(getChests)
			if ok and type(chests) == "table" and #chests > 0 then
				for _, chestData in ipairs(chests) do
					if not farming or isHopping then break end
					stateSubLabel.Text = string.format("Tele rương (%.0fm)", chestData.Distance)
					farmSingleChest(chestData, function() return farming and not isHopping end)
					task.wait(CONFIG.TeleportDelay)
				end
			else
				if #waypoints > 0 and islandIndex < #waypoints then
					islandIndex += 1
					local nextPos = waypoints[islandIndex]
					stateSubLabel.Text = string.format("Quét đảo %d/%d...", islandIndex, #waypoints)
					instantTeleport(CFrame.new(nextPos))
					task.wait(CONFIG.IslandScanWait)
				else
					islandIndex = 0
					if autoHopEnabled then
						fastServerHop(function(msg)
							stateSubLabel.Text = msg
						end)
					else
						table.clear(visitedParts)
						stateSubLabel.Text = "Hết rương (Auto Hop tắt)"
						task.wait(0.5)
					end
				end
			end
		end
		task.wait(0.08)
	end
end)
