--!strict
-- Rounded Server Hop UI + Detached External FPS & Ping Pill

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	MinFps = 55,                -- Chỉ nhận server có FPS >= 55
	MaxPingMs = 110,            -- Chỉ nhận server có Ping <= 110ms
	MaxPlayerRatio = 0.6,       -- Tối đa 60% người chơi để dễ AFK, ít lag
	MaxPagesToScan = 6,         -- Quét tối đa 6 trang
	PageLimit = 100,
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

local function createHopGui(): (ScreenGui, TextButton, TextLabel, TextLabel)
	local existing = PlayerGui:FindFirstChild("AxiomServerHopGui")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AxiomServerHopGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = PlayerGui

	-- Thanh FPS & Ping tách riêng hẳn bên ngoài menu
	local externalBar = Instance.new("Frame")
	externalBar.Name = "ExternalStatsBar"
	externalBar.AnchorPoint = Vector2.new(0.5, 0)
	externalBar.Position = UDim2.new(0.5, 0, 0.24, 0)
	externalBar.Size = UDim2.fromOffset(196, 30)
	externalBar.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	externalBar.BorderSizePixel = 0
	externalBar.Active = true
	externalBar.Draggable = true
	externalBar.Parent = screenGui

	local extCorner = Instance.new("UICorner")
	extCorner.CornerRadius = UDim.new(1, 0)
	extCorner.Parent = externalBar

	local extStroke = Instance.new("UIStroke")
	extStroke.Color = Color3.fromRGB(255, 210, 48)
	extStroke.Thickness = 1.5
	extStroke.Parent = externalBar

	local statsLabel = Instance.new("TextLabel")
	statsLabel.Name = "StatsLabel"
	statsLabel.Size = UDim2.fromScale(1, 1)
	statsLabel.BackgroundTransparency = 1
	statsLabel.Font = Enum.Font.GothamBlack
	statsLabel.Text = "FPS: --  |  PING: -- MS"
	statsLabel.TextColor3 = Color3.fromRGB(235, 240, 255)
	statsLabel.TextSize = 11
	statsLabel.Parent = externalBar

	-- Menu chính bo góc ở giữa màn hình
	local card = Instance.new("Frame")
	card.Name = "MainMenu"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(296, 158)
	card.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	card.BorderSizePixel = 0
	card.Active = true
	card.Draggable = true
	card.Parent = screenGui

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
	titleLabel.Position = UDim2.new(0.5, 0, 0.1, 0)
	titleLabel.Size = UDim2.new(0.92, 0, 0, 22)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = "LOW PING / HIGH FPS HOP"
	titleLabel.TextColor3 = Color3.fromRGB(255, 210, 48)
	titleLabel.TextSize = 14
	titleLabel.Parent = card

	local hopButton = Instance.new("TextButton")
	hopButton.Name = "HopButton"
	hopButton.AnchorPoint = Vector2.new(0.5, 0.5)
	hopButton.Position = UDim2.fromScale(0.5, 0.52)
	hopButton.Size = UDim2.fromOffset(224, 46)
	hopButton.BackgroundColor3 = Color3.fromRGB(255, 210, 48)
	hopButton.BorderSizePixel = 0
	hopButton.AutoButtonColor = true
	hopButton.Font = Enum.Font.GothamBlack
	hopButton.Text = "HOP BEST SERVER"
	hopButton.TextColor3 = Color3.fromRGB(16, 18, 24)
	hopButton.TextSize = 14
	hopButton.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = hopButton

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.AnchorPoint = Vector2.new(0.5, 1)
	statusLabel.Position = UDim2.new(0.5, 0, 0.93, 0)
	statusLabel.Size = UDim2.new(0.94, 0, 0, 20)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = "READY (PING <= 110MS | FPS >= 55)"
	statusLabel.TextColor3 = Color3.fromRGB(175, 182, 200)
	statusLabel.TextSize = 11
	statusLabel.Parent = card

	return screenGui, hopButton, statusLabel, statsLabel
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

local function parseValidServer(raw: any, strict: boolean): ServerEntry?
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

	local ratio = playing / maxPlayers
	if ratio > CONFIG.MaxPlayerRatio then
		return nil
	end

	local pingNum = tonumber(raw.ping)
	local fpsNum = tonumber(raw.fps)
	if strict and (pingNum == nil or fpsNum == nil) then
		return nil
	end

	local ping = pingNum or 999
	local fps = fpsNum or 0

	if strict then
		if ping > CONFIG.MaxPingMs or fps < CONFIG.MinFps then
			return nil
		end
	else
		if ping > (CONFIG.MaxPingMs + 60) or fps < 35 then
			return nil
		end
	end

	local score = (fps * 3.0) - (ping * 2.5) - (ratio * 80)

	return {
		id = raw.id,
		playing = playing,
		maxPlayers = maxPlayers,
		ping = ping,
		fps = fps,
		score = score,
	}
end

local function findBestServer(statusLabel: TextLabel): ServerEntry?
	local placeId = game.PlaceId
	local strictMatches: { ServerEntry } = {}
	local fallbackMatches: { ServerEntry } = {}
	local cursor: string? = nil

	for pageIndex = 1, CONFIG.MaxPagesToScan do
		statusLabel.Text = string.format("SCANNING PAGE %d/%d...", pageIndex, CONFIG.MaxPagesToScan)
		local page, nextCursor = fetchServerPage(placeId, cursor)
		if #page == 0 then
			break
		end

		for _, item in ipairs(page) do
			local strictEntry = parseValidServer(item, true)
			if strictEntry then
				table.insert(strictMatches, strictEntry)
			else
				local fallbackEntry = parseValidServer(item, false)
				if fallbackEntry then
					table.insert(fallbackMatches, fallbackEntry)
				end
			end
		end

		if #strictMatches >= 10 then
			break
		end

		if not nextCursor or nextCursor == "" then
			break
		end
		cursor = nextCursor
		task.wait(0.15)
	end

	if #strictMatches > 0 then
		table.sort(strictMatches, function(a, b)
			return a.score > b.score
		end)
		return strictMatches[1]
	end

	if #fallbackMatches > 0 then
		table.sort(fallbackMatches, function(a, b)
			return a.score > b.score
		end)
		return fallbackMatches[1]
	end

	return nil
end

local _, hopButton, statusLabel, statsLabel = createHopGui()
local busy = false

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

			if ping <= 100 and fps >= 55 then
				statsLabel.TextColor3 = Color3.fromRGB(95, 235, 135)
			elseif ping <= 180 and fps >= 35 then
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
	hopButton.Text = "HOP BEST SERVER"
	statusLabel.Text = "TP FAILED: " .. tostring(result.Name) .. (message ~= "" and (" (" .. message .. ")") or "")
end)

hopButton.MouseButton1Click:Connect(function()
	playClick()
	if busy then
		return
	end

	busy = true
	hopButton.Text = "FINDING..."

	task.spawn(function()
		local best = findBestServer(statusLabel)
		if not best then
			busy = false
			hopButton.Text = "HOP BEST SERVER"
			statusLabel.Text = "NO LOW-PING HIGH-FPS SERVER FOUND"
			return
		end

		statusLabel.Text = string.format(
			"JOINING | PING:%dms | FPS:%d | %d/%d",
			math.round(best.ping),
			math.round(best.fps),
			best.playing,
			best.maxPlayers
		)

		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer)
		end)

		if not ok then
			busy = false
			hopButton.Text = "HOP BEST SERVER"
			statusLabel.Text = "ERR: " .. tostring(err)
		end
	end)
end)
	
