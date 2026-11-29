--!strict
-- Rounded Server Hop UI (Low Ping / High FPS / AFK Friendly)

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	MinPlayerRatio = 0.0,       -- 0 = ưu tiên server ít người/vắng để đỡ lag & dễ AFK
	MaxPlayerRatio = 0.65,      -- Giới hạn số người tối đa so với MaxPlayers
	MaxPingMs = 140,            -- Ngưỡng ping tối đa ưu tiên (ms)
	PageLimit = 100,
	RetryDelay = 1.5,
	ClickSoundId = "rbxassetid://9118823101",
}

type ServerEntry = {
	id: string,
	playing: number,
	maxPlayers: number,
	ping: number?,
	fps: number?,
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

	local card = Instance.new("Frame")
	card.Name = "MainMenu"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(290, 155)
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
	titleLabel.Size = UDim2.new(0.9, 0, 0, 22)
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
	hopButton.Size = UDim2.fromOffset(220, 46)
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
	statusLabel.Size = UDim2.new(0.92, 0, 0, 20)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = "READY TO HOP"
	statusLabel.TextColor3 = Color3.fromRGB(175, 182, 200)
	statusLabel.TextSize = 11
	statusLabel.Parent = card

	return screenGui, hopButton, statusLabel, titleLabel
end

local function getCurrentPingMs(): number
	local ok, ping = pcall(function()
		local item = Stats.Network.ServerStatsItem["Data Ping"]
		return item and item:GetValue() or 100
	end)
	return ok and tonumber(ping) or 100
end

local function fetchServers(placeId: number, cursor: string?): { any }?
	local url = string.format(
		"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=%d%s",
		placeId,
		CONFIG.PageLimit,
		cursor and cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
	)

	local ok, response = pcall(function()
		return game:HttpGet(url)
	end)

	if not ok or typeof(response) ~= "string" then
		return nil
	end

	local decodedOk, decoded = pcall(function()
		return HttpService:JSONDecode(response)
	end)

	if not decodedOk or typeof(decoded) ~= "table" or typeof(decoded.data) ~= "table" then
		return nil
	end

	return decoded.data
end

local function scoreServer(raw: any): ServerEntry?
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
	if ratio < CONFIG.MinPlayerRatio or ratio > CONFIG.MaxPlayerRatio then
		return nil
	end

	local ping = tonumber(raw.ping) or 120
	local fps = tonumber(raw.fps) or 60

	-- Điểm càng cao càng ưu tiên: FPS cao, ping thấp, ít người để treo máy mượt
	local pingPenalty = math.max(0, ping - CONFIG.MaxPingMs) * 1.5
	local crowdPenalty = ratio * 120
	local fpsBonus = math.clamp(fps, 15, 240) * 1.2
	local lowPingBonus = math.max(0, 200 - ping) * 1.4
	local score = fpsBonus + lowPingBonus - pingPenalty - crowdPenalty

	return {
		id = raw.id,
		playing = playing,
		maxPlayers = maxPlayers,
		ping = ping,
		fps = fps,
		score = score,
	}
end

local function pickBestServer(): ServerEntry?
	local placeId = game.PlaceId
	local candidates: { ServerEntry } = {}
	local cursor: string? = nil

	for _ = 1, 3 do
		local page = fetchServers(placeId, cursor)
		if not page then
			break
		end

		for _, item in ipairs(page) do
			local scored = scoreServer(item)
			if scored then
				table.insert(candidates, scored)
			end
		end

		if #candidates >= 15 then
			break
		end

		cursor = nil
	end

	table.sort(candidates, function(a, b)
		return a.score > b.score
	end)

	return candidates[1]
end

local _, hopButton, statusLabel = createHopGui()
local busy = false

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
	hopButton.Text = "SCANNING..."
	statusLabel.Text = string.format("CURRENT PING: %dMS | FINDING SERVER...", math.round(getCurrentPingMs()))

	task.spawn(function()
		local best = pickBestServer()
		if not best then
			busy = false
			hopButton.Text = "HOP BEST SERVER"
			statusLabel.Text = "NO SUITABLE SERVER FOUND, TRY AGAIN"
			return
		end

		statusLabel.Text = string.format(
			"JOINING | PING: %dms | FPS: %d | %d/%d",
			math.round(best.ping or 0),
			math.round(best.fps or 60),
			best.playing,
			best.maxPlayers
		)

		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer)
		end)

		if not ok then
			task.wait(CONFIG.RetryDelay)
			busy = false
			hopButton.Text = "HOP BEST SERVER"
			statusLabel.Text = "ERR: " .. tostring(err)
		end
	end)
end)
