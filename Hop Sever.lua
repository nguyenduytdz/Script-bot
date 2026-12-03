--!strict
-- Low-Impact Discord JobId Sniper (Prevents FPS Drops While Scanning & Sending)

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	PageLimit = 100,
	MaxPingMs = 120,
	MinFps = 55,
	DefaultScanLimit = 600,    -- Quét vừa đủ để không nghẽn và giữ FPS ổn định
	DefaultSendCount = 5,
	ScanYieldEvery = 25,       -- Nhả khung hình sau mỗi 25 server để không rớt FPS
	ClickSoundId = "rbxassetid://9118823101",
}

type ServerCandidate = {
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

local function httpPostRequest(url: string, headers: { [string]: string }, body: string): (boolean, string)
	local reqFunc = (typeof(request) == "function" and request)
		or (typeof(http_request) == "function" and http_request)
		or (syn and typeof(syn.request) == "function" and syn.request)
		or (http and typeof(http.request) == "function" and http.request)

	if reqFunc then
		local ok, res = pcall(function()
			return reqFunc({
				Url = url,
				Method = "POST",
				Headers = headers,
				Body = body,
			})
		end)
		if ok and res then
			local code = tonumber(res.StatusCode or res.Status) or 0
			return (code >= 200 and code < 300), tostring(code)
		end
		return false, "Request failed"
	end

	local okPost, errPost = pcall(function()
		HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson)
	end)
	return okPost, tostring(errPost)
end

local function createWebhookGui()
	local existing = PlayerGui:FindFirstChild("AxiomDiscordServerSniper")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AxiomDiscordServerSniper"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = PlayerGui

	local card = Instance.new("Frame")
	card.Name = "MainCard"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(336, 304)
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

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.AnchorPoint = Vector2.new(0.5, 0)
	header.Position = UDim2.new(0.5, 0, 0.04, 0)
	header.Size = UDim2.new(0.92, 0, 0, 22)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBlack
	header.Text = "DISCORD JOB ID SNIPER (LITE)"
	header.TextColor3 = Color3.fromRGB(255, 210, 48)
	header.TextSize = 13
	header.Parent = card

	local function makeInputBox(placeholder: string, defaultText: string, yPos: number, widthScale: number, xPos: number): TextBox
		local box = Instance.new("TextBox")
		box.AnchorPoint = Vector2.new(xPos == 0.5 and 0.5 or 0, 0)
		box.Position = UDim2.new(xPos, 0, yPos, 0)
		box.Size = UDim2.new(widthScale, 0, 0, 34)
		box.BackgroundColor3 = Color3.fromRGB(26, 30, 40)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.Font = Enum.Font.GothamBold
		box.PlaceholderText = placeholder
		box.PlaceholderColor3 = Color3.fromRGB(125, 134, 155)
		box.Text = defaultText
		box.TextColor3 = Color3.fromRGB(240, 244, 255)
		box.TextSize = 11
		box.Parent = card

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = box

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(52, 58, 76)
		stroke.Thickness = 1
		stroke.Parent = box

		return box
	end

	local webhookInput = makeInputBox("Paste Discord Webhook URL...", "", 0.14, 0.9, 0.5)
	local discordIdInput = makeInputBox("Discord User ID (optional ping)...", "", 0.28, 0.9, 0.5)

	local scanLbl = Instance.new("TextLabel")
	scanLbl.Position = UDim2.new(0.05, 0, 0.415, 0)
	scanLbl.Size = UDim2.new(0.43, 0, 0, 16)
	scanLbl.BackgroundTransparency = 1
	scanLbl.Font = Enum.Font.GothamBold
	scanLbl.Text = "SL QUET SERVER"
	scanLbl.TextColor3 = Color3.fromRGB(185, 192, 210)
	scanLbl.TextSize = 10
	scanLbl.TextXAlignment = Enum.TextXAlignment.Left
	scanLbl.Parent = card

	local sendLbl = Instance.new("TextLabel")
	sendLbl.Position = UDim2.new(0.52, 0, 0.415, 0)
	sendLbl.Size = UDim2.new(0.43, 0, 0, 16)
	sendLbl.BackgroundTransparency = 1
	sendLbl.Font = Enum.Font.GothamBold
	sendLbl.Text = "SL GUI VE DISCORD"
	sendLbl.TextColor3 = Color3.fromRGB(185, 192, 210)
	sendLbl.TextSize = 10
	sendLbl.TextXAlignment = Enum.TextXAlignment.Left
	sendLbl.Parent = card

	local scanCountInput = makeInputBox("Scan count", tostring(CONFIG.DefaultScanLimit), 0.475, 0.43, 0.05)
	local sendCountInput = makeInputBox("Send count", tostring(CONFIG.DefaultSendCount), 0.475, 0.43, 0.52)

	local sendButton = Instance.new("TextButton")
	sendButton.Name = "StartSniperButton"
	sendButton.AnchorPoint = Vector2.new(0.5, 0)
	sendButton.Position = UDim2.new(0.5, 0, 0.635, 0)
	sendButton.Size = UDim2.new(0.9, 0, 0, 44)
	sendButton.BackgroundColor3 = Color3.fromRGB(255, 210, 48)
	sendButton.BorderSizePixel = 0
	sendButton.AutoButtonColor = true
	sendButton.Font = Enum.Font.GothamBlack
	sendButton.Text = "SCAN & SEND JOB IDs"
	sendButton.TextColor3 = Color3.fromRGB(16, 18, 24)
	sendButton.TextSize = 13
	sendButton.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = sendButton

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.AnchorPoint = Vector2.new(0.5, 1)
	statusLabel.Position = UDim2.new(0.5, 0, 0.96, 0)
	statusLabel.Size = UDim2.new(0.92, 0, 0, 32)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = "READY | NON-BLOCKING SCANNER"
	statusLabel.TextColor3 = Color3.fromRGB(175, 182, 200)
	statusLabel.TextSize = 10
	statusLabel.TextWrapped = true
	statusLabel.Parent = card

	return webhookInput, discordIdInput, scanCountInput, sendCountInput, sendButton, statusLabel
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

local function scoreCandidate(raw: any): ServerCandidate?
	if typeof(raw) ~= "table" or typeof(raw.id) ~= "string" then
		return nil
	end

	local playing = tonumber(raw.playing) or 0
	local maxPlayers = tonumber(raw.maxPlayers) or 1
	if maxPlayers <= 0 or playing >= maxPlayers then
		return nil
	end

	local ping = tonumber(raw.ping) or 999
	local fps = tonumber(raw.fps) or 0

	local pingScore = math.clamp(240 - ping, -250, 240) * 2.5
	local fpsScore = math.clamp(fps, 0, 240) * 2.5
	local lowPopBonus = (1 - (playing / maxPlayers)) * 50
	local tierBonus = (ping <= CONFIG.MaxPingMs and fps >= CONFIG.MinFps) and 140 or 0

	return {
		id = raw.id,
		playing = playing,
		maxPlayers = maxPlayers,
		ping = ping,
		fps = fps,
		score = pingScore + fpsScore + lowPopBonus + tierBonus,
	}
end

local function collectBestServers(scanLimit: number, sendCount: number, statusLabel: TextLabel): ({ ServerCandidate }, number)
	local placeId = game.PlaceId
	local cursor: string? = nil
	local pool: { ServerCandidate } = {}
	local scanned = 0
	local stepCounter = 0

	local maxPages = math.clamp(math.ceil(scanLimit / CONFIG.PageLimit), 1, 50)

	for _ = 1, maxPages do
		if scanned >= scanLimit then
			break
		end

		statusLabel.Text = string.format("SCANNING %d/%d...", scanned, scanLimit)
		local page, nextCursor = fetchServerPage(placeId, cursor)
		if #page == 0 then
			break
		end

		for _, item in ipairs(page) do
			if scanned >= scanLimit then
				break
			end
			scanned += 1
			stepCounter += 1

			local entry = scoreCandidate(item)
			if entry then
				table.insert(pool, entry)
			end

			if stepCounter % CONFIG.ScanYieldEvery == 0 then
				RunService.Heartbeat:Wait()
			end
		end

		if not nextCursor or nextCursor == "" then
			break
		end
		cursor = nextCursor
		task.wait(0.25)
	end

	table.sort(pool, function(a, b)
		return a.score > b.score
	end)

	local topList: { ServerCandidate } = {}
	local take = math.min(#pool, sendCount)
	for i = 1, take do
		table.insert(topList, pool[i])
	end

	return topList, scanned
end

local function buildDiscordPayload(discordId: string, placeId: number, scanned: number, servers: { ServerCandidate }): string
	local cleanId = string.gsub(discordId, "%D", "")
	local mention = (cleanId ~= "") and ("<@" .. cleanId .. ">") or ""

	local lines: { string } = {}
	for idx, srv in ipairs(servers) do
		table.insert(
			lines,
			string.format(
				"**#%d** | Ping: `%dms` | FPS: `%d` | Players: `%d/%d`\nJobId: `%s`",
				idx,
				math.round(srv.ping),
				math.round(srv.fps),
				srv.playing,
				srv.maxPlayers,
				srv.id
			)
		)
	end

	local payload = {
		content = mention ~= "" and mention or nil,
		embeds = {
			{
				title = "Low Ping & High FPS Server List",
				description = table.concat(lines, "\n\n"),
				color = 16765232,
				fields = {
					{
						name = "Place ID",
						value = "`" .. tostring(placeId) .. "`",
						inline = true,
					},
					{
						name = "Scanned / Sent",
						value = string.format("`%d / %d`", scanned, #servers),
						inline = true,
					},
				},
			},
		},
	}

	return HttpService:JSONEncode(payload)
end

local webhookInput, discordIdInput, scanCountInput, sendCountInput, sendButton, statusLabel = createWebhookGui()
local busy = false

sendButton.MouseButton1Click:Connect(function()
	playClick()
	if busy then
		return
	end

	local webhookUrl = string.match(webhookInput.Text, "^%s*(.-)%s*$") or ""
	if webhookUrl == "" or not string.find(webhookUrl, "discord.com/api/webhooks", 1, true) then
		statusLabel.Text = "INVALID DISCORD WEBHOOK URL"
		return
	end

	local scanLimit = math.clamp(tonumber(scanCountInput.Text) or CONFIG.DefaultScanLimit, 50, 3000)
	local sendCount = math.clamp(tonumber(sendCountInput.Text) or CONFIG.DefaultSendCount, 1, 20)
	local discordId = discordIdInput.Text

	busy = true
	sendButton.Text = "SCANNING..."

	task.spawn(function()
		local topServers, scanned = collectBestServers(scanLimit, sendCount, statusLabel)
		if #topServers == 0 then
			busy = false
			sendButton.Text = "SCAN & SEND JOB IDs"
			statusLabel.Text = string.format("SCANNED %d | NO SERVERS FOUND", scanned)
			return
		end

		statusLabel.Text = string.format("SENDING %d JOB IDs...", #topServers)
		local payloadJson = buildDiscordPayload(discordId, game.PlaceId, scanned, topServers)
		local ok, info = httpPostRequest(webhookUrl, {
			["Content-Type"] = "application/json",
		}, payloadJson)

		busy = false
		sendButton.Text = "SCAN & SEND JOB IDs"

		if ok then
			statusLabel.Text = string.format("SENT %d SERVERS (FROM %d SCANNED)", #topServers, scanned)
		else
			statusLabel.Text = "WEBHOOK ERR: " .. tostring(info)
		end
	end)
end)
	
