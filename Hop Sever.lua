--!strict
-- Ultra-Lite FPS & Ping Optimizer + 1-3 Player Low-Load Server Hop Bot

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	MaxPagesToScan = 25,
	PageLimit = 100,
	IdealMaxPlayers = 3,        -- Ưu tiên server chỉ có 1-3 người (ít load nhân vật/skill nhất -> tăng FPS & giảm nghẽn mạng)
	ClickSoundId = "rbxassetid://9118823101",
}

type ServerEntry = {
	id: string,
	playing: number,
	maxPlayers: number,
	ping: number,
	fps: number,
	score: number,
}

local function playClick()
	if not CONFIG.ClickSoundId or CONFIG.ClickSoundId == "" then
		return
	end
	local sfx = Instance.new("Sound")
	sfx.SoundId = CONFIG.ClickSoundId
	sfx.Volume = 0.65
	sfx.Parent = SoundService
	sfx:Play()
	sfx.Ended:Once(function()
		sfx:Destroy()
	end)
end

-- Ép mở khóa FPS nếu executor hỗ trợ & cắt toàn bộ hiệu ứng nặng cho máy yếu
local function applyPotatoMode()
	pcall(function()
		if typeof(setfpscap) == "function" then
			setfpscap(120)
		end
	end)

	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
	end)

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		Lighting.Brightness = 1
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("Clouds") then
				if v:IsA("PostEffect") or v:IsA("Atmosphere") then
					v.Enabled = false
				else
					v:Destroy()
				end
			end
		end
	end)

	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 0
			terrain.Decoration = false
		end)
	end

	local function stripInstance(inst: Instance)
		if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
			inst.Enabled = false
		elseif inst:IsA("Decal") or inst:IsA("Texture") then
			inst.Transparency = 1
		elseif inst:IsA("BasePart") then
			inst.Material = Enum.Material.SmoothPlastic
			inst.Reflectance = 0
			inst.CastShadow = false
		end
	end

	task.spawn(function()
		local count = 0
		for _, inst in ipairs(Workspace:GetDescendants()) do
			stripInstance(inst)
			count += 1
			if count % 400 == 0 then
				task.wait() -- Tránh đứng máy lúc mới bật script
			end
		end
	end)

	Workspace.DescendantAdded:Connect(function(inst: Instance)
		stripInstance(inst)
	end)
end

local function createDetachedStatsGui(): TextLabel
	local existing = PlayerGui:FindFirstChild("AxiomDetachedStatsGui")
	if existing then
		existing:Destroy()
	end

	local statsGui = Instance.new("ScreenGui")
	statsGui.Name = "AxiomDetachedStatsGui"
	statsGui.ResetOnSpawn = false
	statsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	statsGui.Parent = PlayerGui

	local bar = Instance.new("Frame")
	bar.Name = "DetachedFpsPingBar"
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0.08, 0)
	bar.Size = UDim2.fromOffset(196, 28)
	bar.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	bar.BorderSizePixel = 0
	bar.Active = true
	bar.Draggable = true
	bar.Parent = statsGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = bar

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 210, 48)
	stroke.Thickness = 1.5
	stroke.Parent = bar

	local label = Instance.new("TextLabel")
	label.Name = "StatsLabel"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = "FPS: --  |  PING: -- MS"
	label.TextColor3 = Color3.fromRGB(235, 240, 255)
	label.TextSize = 11
	label.Parent = bar

	return label
end

local function createHopMenuGui(): (TextButton, TextButton, TextLabel)
	local existing = PlayerGui:FindFirstChild("AxiomServerHopGui")
	if existing then
		existing:Destroy()
	end

	local hopGui = Instance.new("ScreenGui")
	hopGui.Name = "AxiomServerHopGui"
	hopGui.ResetOnSpawn = false
	hopGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	hopGui.Parent = PlayerGui

	local card = Instance.new("Frame")
	card.Name = "MainMenu"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(304, 198)
	card.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	card.BorderSizePixel = 0
	card.Active = true
	card.Draggable = true
	card.Parent = hopGui

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 18)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = Color3.fromRGB(255, 210, 48)
	cardStroke.Thickness = 2
	cardStroke.Parent = card

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Header"
	titleLabel.AnchorPoint = Vector2.new(0.5, 0)
	titleLabel.Position = UDim2.new(0.5, 0, 0.08, 0)
	titleLabel.Size = UDim2.new(0.92, 0, 0, 22)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = "POTATO FPS + EMPTY SERVER HOP"
	titleLabel.TextColor3 = Color3.fromRGB(255, 210, 48)
	titleLabel.TextSize = 13
	titleLabel.Parent = card

	local hopButton = Instance.new("TextButton")
	hopButton.Name = "HopButton"
	hopButton.AnchorPoint = Vector2.new(0.5, 0)
	hopButton.Position = UDim2.new(0.5, 0, 0.25, 0)
	hopButton.Size = UDim2.fromOffset(236, 42)
	hopButton.BackgroundColor3 = Color3.fromRGB(255, 210, 48)
	hopButton.BorderSizePixel = 0
	hopButton.AutoButtonColor = true
	hopButton.Font = Enum.Font.GothamBlack
	hopButton.Text = "HOP 1-3 PLAYER SERVER"
	hopButton.TextColor3 = Color3.fromRGB(16, 18, 24)
	hopButton.TextSize = 13
	hopButton.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = hopButton

	-- Nút tắt render 3D khi treo máy (giảm tải GPU/CPU tối đa)
	local blackScreenBtn = Instance.new("TextButton")
	blackScreenBtn.Name = "AfkRenderToggle"
	blackScreenBtn.AnchorPoint = Vector2.new(0.5, 0)
	blackScreenBtn.Position = UDim2.new(0.5, 0, 0.53, 0)
	blackScreenBtn.Size = UDim2.fromOffset(236, 34)
	blackScreenBtn.BackgroundColor3 = Color3.fromRGB(32, 37, 50)
	blackScreenBtn.BorderSizePixel = 0
	blackScreenBtn.AutoButtonColor = true
	blackScreenBtn.Font = Enum.Font.GothamBold
	blackScreenBtn.Text = "AFK 3D RENDER: ON"
	blackScreenBtn.TextColor3 = Color3.fromRGB(220, 226, 240)
	blackScreenBtn.TextSize = 11
	blackScreenBtn.Parent = card

	local blackCorner = Instance.new("UICorner")
	blackCorner.CornerRadius = UDim.new(0, 10)
	blackCorner.Parent = blackScreenBtn

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.AnchorPoint = Vector2.new(0.5, 1)
	statusLabel.Position = UDim2.new(0.5, 0, 0.94, 0)
	statusLabel.Size = UDim2.new(0.94, 0, 0, 20)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = "POTATO MODE ACTIVE | READY"
	statusLabel.TextColor3 = Color3.fromRGB(175, 182, 200)
	statusLabel.TextSize = 10
	statusLabel.Parent = card

	return hopButton, blackScreenBtn, statusLabel
end

local function getCurrentPingMs(): number
	local ok, ping = pcall(function()
		local net = Stats:FindFirstChild("Network")
		local serverStats = net and net:FindFirstChild("ServerStatsItem")
		local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
		return dataPing and (dataPing :: any):GetValue() or 0
	end)
	return ok and tonumber(ping) or 0
end

local function fetchServerPage(placeId: number, cursor: string?): ({ any }, string?)
	local cursorParam = (cursor and cursor ~= "") and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
	local url = string.format(
		"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=%d%s",
		placeId,
		CONFIG.PageLimit,
		cursorParam
	)

	local ok, response = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or typeof(response) ~= "string" then
		return {}, nil
	end

	local decodedOk, decoded = pcall(function()
		return HttpService:JSONDecode(response)
	end)
	if not decodedOk or typeof(decoded) ~= "table" or typeof(decoded.data) ~= "table" then
		return {}, nil
	end

	local nextCursor: string? = if typeof(decoded.nextPageCursor) == "string" then decoded.nextPageCursor else nil
	return decoded.data, nextCursor
end

local function evaluateServer(raw: any): ServerEntry?
	if typeof(raw) ~= "table" or typeof(raw.id) ~= "string" then
		return nil
	end
	if raw.id == game.JobId then
		return nil
	end

	local playing = tonumber(raw.playing) or 0
	local maxPlayers = tonumber(raw.maxPlayers) or 1
	if maxPlayers <= 0 or playing >= maxPlayers then
		return nil
	end

	local ping = tonumber(raw.ping) or 999
	local fps = tonumber(raw.fps) or 0

	-- Ưu tiên tuyệt đối server cực vắng (1-3 người) + ping thấp nhất có thể
	local lowPlayerBonus = math.max(0, (6 - playing)) * 95
	local pingScore = math.clamp(250 - ping, -250, 250) * 2.5
	local fpsScore = math.clamp(fps, 0, 240) * 1.5
	local score = lowPlayerBonus + pingScore + fpsScore

	return {
		id = raw.id,
		playing = playing,
		maxPlayers = maxPlayers,
		ping = ping,
		fps = fps,
		score = score,
	}
end

local function botScanAllServers(statusLabel: TextLabel): (ServerEntry?, number)
	local placeId = game.PlaceId
	local cursor: string? = nil
	local bestOverall: ServerEntry? = nil
	local totalScanned = 0

	for pageIndex = 1, CONFIG.MaxPagesToScan do
		statusLabel.Text = string.format("SCANNING PAGE %d/%d (%d SRV)...", pageIndex, CONFIG.MaxPagesToScan, totalScanned)
		local page, nextCursor = fetchServerPage(placeId, cursor)
		if #page == 0 then
			break
		end

		for _, item in ipairs(page) do
			totalScanned += 1
			local entry = evaluateServer(item)
			if entry and (not bestOverall or entry.score > bestOverall.score) then
				bestOverall = entry
			end
		end

		-- Dừng sớm nếu đã tìm thấy server siêu ngon (1-2 người & ping dưới 95ms)
		if bestOverall and bestOverall.playing <= 2 and bestOverall.ping <= 95 then
			break
		end

		if not nextCursor or nextCursor == "" then
			break
		end
		cursor = nextCursor
		task.wait(0.1)
	end

	return bestOverall, totalScanned
end

applyPotatoMode()
local statsLabel = createDetachedStatsGui()
local hopButton, blackScreenBtn, statusLabel = createHopMenuGui()
local busy = false
local renderEnabled = true

blackScreenBtn.MouseButton1Click:Connect(function()
	playClick()
	renderEnabled = not renderEnabled
	RunService:Set3dRenderingEnabled(renderEnabled)
	if renderEnabled then
		blackScreenBtn.Text = "AFK 3D RENDER: ON"
		blackScreenBtn.BackgroundColor3 = Color3.fromRGB(32, 37, 50)
	else
		blackScreenBtn.Text = "AFK 3D RENDER: OFF (MAX FPS)"
		blackScreenBtn.BackgroundColor3 = Color3.fromRGB(46, 125, 75)
	end
end)

task.spawn(function()
	local frameCount = 0
	local elapsed = 0

	RunService.RenderStepped:Connect(function(dt: number)
		frameCount += 1
		elapsed += dt
		if elapsed >= 0.5 then
			local fps = math.round(frameCount / elapsed)
			local ping = math.round(getCurrentPingMs())
			statsLabel.Text = string.format("FPS: %d  |  PING: %d MS", fps, ping)

			if ping <= 100 and fps >= 50 then
				statsLabel.TextColor3 = Color3.fromRGB(95, 235, 135)
			elseif ping <= 180 and fps >= 30 then
				statsLabel.TextColor3 = Color3.fromRGB(255, 210, 48)
			else
				statsLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
			end

			frameCount = 0
			elapsed = 0
		end
	end)
end)

TeleportService.TeleportInitFailed:Connect(function(_, result, message)
	busy = false
	hopButton.Text = "HOP 1-3 PLAYER SERVER"
	statusLabel.Text = "TP FAILED: " .. tostring(result.Name) .. (message ~= "" and (" (" .. message .. ")") or "")
end)

hopButton.MouseButton1Click:Connect(function()
	playClick()
	if busy then
		return
	end

	busy = true
	hopButton.Text = "BOT SCANNING..."

	task.spawn(function()
		local best, scannedCount = botScanAllServers(statusLabel)
		if not best then
			busy = false
			hopButton.Text = "HOP 1-3 PLAYER SERVER"
			statusLabel.Text = string.format("SCANNED %d SRV | NONE FOUND", scannedCount)
			return
		end

		statusLabel.Text = string.format(
			"JOINING | %d/%d PLR | PING:%dms | FPS:%d",
			best.playing,
			best.maxPlayers,
			math.round(best.ping),
			math.round(best.fps)
		)

		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer)
		end)

		if not ok then
			busy = false
			hopButton.Text = "HOP 1-3 PLAYER SERVER"
			statusLabel.Text = "ERR: " .. tostring(err)
		end
	end)
end)
	
