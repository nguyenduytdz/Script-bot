--!strict
-- Real Low-Ping & High-FPS Server Hopper (Filters Real Server Metrics + Auto-Retry Queue)

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	PageLimit = 100,
	MaxPages = 15,              -- Quét sâu tối đa 15 trang để tìm đúng server ping thấp & fps cao
	MaxPingMs = 110,            -- Ưu tiên server có ping <= 110ms
	MinFps = 55,                -- Ưu tiên server có fps >= 55
	MaxPlayerRatio = 0.75,      -- Tránh server gần full dễ kẹt slot khi teleport
	MaxAttempts = 6,            -- Tự thử server tiếp theo trong danh sách nếu teleport lỗi/đầy
	ClickSoundId = "rbxassetid://9118823101",
}

type ServerNode = {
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

local function createHopUi(): (TextButton, TextLabel)
	local existing = PlayerGui:FindFirstChild("AxiomRealHopGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "AxiomRealHopGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = PlayerGui

	local frame = Instance.new("Frame")
	frame.Name = "HopPanel"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(304, 162)
	frame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 210, 48)
	stroke.Thickness = 2
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0.09, 0)
	title.Size = UDim2.new(0.92, 0, 0, 22)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.Text = "REAL PING / FPS HOPPER"
	title.TextColor3 = Color3.fromRGB(255, 210, 48)
	title.TextSize = 14
	title.Parent = frame

	local hopBtn = Instance.new("TextButton")
	hopBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	hopBtn.Position = UDim2.fromScale(0.5, 0.52)
	hopBtn.Size = UDim2.fromOffset(232, 46)
	hopBtn.BackgroundColor3 = Color3.fromRGB(255, 210, 48)
	hopBtn.BorderSizePixel = 0
	hopBtn.AutoButtonColor = true
	hopBtn.Font = Enum.Font.GothamBlack
	hopBtn.Text = "HOP LOW PING / HIGH FPS"
	hopBtn.TextColor3 = Color3.fromRGB(16, 18, 24)
	hopBtn.TextSize = 12
	hopBtn.Parent = frame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = hopBtn

	local status = Instance.new("TextLabel")
	status.AnchorPoint = Vector2.new(0.5, 1)
	status.Position = UDim2.new(0.5, 0, 0.93, 0)
	status.Size = UDim2.new(0.94, 0, 0, 22)
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.GothamBold
	status.Text = "READY | REAL SERVER METRICS ONLY"
	status.TextColor3 = Color3.fromRGB(175, 182, 200)
	status.TextSize = 10
	status.TextWrapped = true
	status.Parent = frame

	return hopBtn, status
end

local function getServerPage(placeId: number, cursor: string?): ({ any }, string?)
	local cursorQuery = (cursor and cursor ~= "") and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
	local url = string.format(
		"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=%d%s",
		placeId,
		CONFIG.PageLimit,
		cursorQuery
	)

	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or typeof(body) ~= "string" then
		return {}, nil
	end

	local decodedOk, decoded = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	if not decodedOk or typeof(decoded) ~= "table" or typeof(decoded.data) ~= "table" then
		return {}, nil
	end

	local nextCursor: string? = if typeof(decoded.nextPageCursor) == "string" then decoded.nextPageCursor else nil
	return decoded.data, nextCursor
end

local function parseRealServer(raw: any, requireStrictMetrics: boolean): ServerNode?
	if typeof(raw) ~= "table" or typeof(raw.id) ~= "string" then
		return nil
	end
	if raw.id == game.JobId then
		return nil
	end

	local playing = tonumber(raw.playing)
	local maxPlayers = tonumber(raw.maxPlayers)
	local ping = tonumber(raw.ping)
	local fps = tonumber(raw.fps)

	if not playing or not maxPlayers or maxPlayers <= 0 or playing >= maxPlayers then
		return nil
	end
	if (playing / maxPlayers) > CONFIG.MaxPlayerRatio then
		return nil
	end

	-- Chỉ lấy server thật có đủ chỉ số ping & fps do Roblox trả về
	if not ping or not fps or ping <= 0 or fps <= 0 then
		return nil
	end

	if requireStrictMetrics then
		if ping > CONFIG.MaxPingMs or fps < CONFIG.MinFps then
			return nil
		end
	else
		if ping > (CONFIG.MaxPingMs + 70) or fps < 35 then
			return nil
		end
	end

	local score = (fps * 3.0) - (ping * 2.5) - ((playing / maxPlayers) * 50)
	return {
		id = raw.id,
		playing = playing,
		maxPlayers = maxPlayers,
		ping = ping,
		fps = fps,
		score = score,
	}
end

local function buildRankedQueue(status: TextLabel): { ServerNode }
	local placeId = game.PlaceId
	local cursor: string? = nil
	local strictList: { ServerNode } = {}
	local backupList: { ServerNode } = {}

	for page = 1, CONFIG.MaxPages do
		status.Text = string.format("SCANNING REAL SERVERS (PAGE %d/%d)...", page, CONFIG.MaxPages)
		local list, nextCursor = getServerPage(placeId, cursor)
		if #list == 0 then
			break
		end

		for _, item in ipairs(list) do
			local strictNode = parseRealServer(item, true)
			if strictNode then
				table.insert(strictList, strictNode)
			else
				local backupNode = parseRealServer(item, false)
				if backupNode then
					table.insert(backupList, backupNode)
				end
			end
		end

		if #strictList >= 12 then
			break
		end

		if not nextCursor or nextCursor == "" then
			break
		end
		cursor = nextCursor
		task.wait(0.15)
	end

	local chosen = if #strictList > 0 then strictList else backupList
	table.sort(chosen, function(a, b)
		return a.score > b.score
	end)

	return chosen
end

local hopBtn, status = createHopUi()
local running = false
local failedIds: { [string]: boolean } = {}

TeleportService.TeleportInitFailed:Connect(function(_, result, msg)
	status.Text = "RETRYING NEXT SERVER (" .. tostring(result.Name) .. (msg ~= "" and (" - " .. msg) or "") .. ")"
end)

hopBtn.MouseButton1Click:Connect(function()
	playClick()
	if running then
		return
	end

	running = true
	hopBtn.Text = "FINDING..."

	task.spawn(function()
		local queue = buildRankedQueue(status)
		local attempts = 0

		for _, node in ipairs(queue) do
			if attempts >= CONFIG.MaxAttempts then
				break
			end
			if not failedIds[node.id] then
				attempts += 1
				status.Text = string.format(
					"TP #%d | PING: %dms | FPS: %d | %d/%d",
					attempts,
					math.round(node.ping),
					math.round(node.fps),
					node.playing,
					node.maxPlayers
				)

				local ok = pcall(function()
					TeleportService:TeleportToPlaceInstance(game.PlaceId, node.id, LocalPlayer)
				end)

				if ok then
					task.wait(4.5)
					-- Nếu vẫn còn ở server cũ sau 4.5s nghĩa là slot đầy/bị từ chối -> đánh dấu và thử server kế
					failedIds[node.id] = true
				else
					failedIds[node.id] = true
				end
			end
		end

		running = false
		hopBtn.Text = "HOP LOW PING / HIGH FPS"
		status.Text = "NO OTHER FREE LOW-PING/HIGH-FPS SERVER RIGHT NOW"
	end)
end)
		
