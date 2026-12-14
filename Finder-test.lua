local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("CleanFinderUI") then
	playerGui.CleanFinderUI:Destroy()
end

-- WORKER MỚI CỦA BẠN
local WORKER_BASE = "https://finder-logegg.ngonguyenduy414.workers.dev"
local requestFn = (syn and syn.request) or (http and http.request) or http_request or request

-- DANH SÁCH ĐỘ HIẾM THEO ĐÚNG THỨ TỰ CỦA BẠN
local RARITY_ORDER = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythical",
	"Eternal",
	"Divine"
}

local FILTER_RARITIES = { "All" }
for _, r in ipairs(RARITY_ORDER) do
	table.insert(FILTER_RARITIES, r)
end

local RARITY_COLORS = {
	["Common"]    = Color3.fromRGB(185, 195, 210),
	["Uncommon"]  = Color3.fromRGB(110, 231, 130),
	["Rare"]      = Color3.fromRGB(96, 165, 250),
	["Epic"]      = Color3.fromRGB(192, 132, 252),
	["Legendary"] = Color3.fromRGB(251, 191, 36),
	["Mythical"]  = Color3.fromRGB(251, 113, 133),
	["Eternal"]   = Color3.fromRGB(56, 189, 248),
	["Divine"]    = Color3.fromRGB(255, 235, 130)
}

local function normalizeRarity(raw)
	local s = tostring(raw or "Common"):gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" then return "Common" end
	local lower = string.lower(s)
	for _, r in ipairs(RARITY_ORDER) do
		if string.lower(r) == lower then
			return r
		end
	end
	return s
end

local function getRarityRank(rarity)
	local norm = normalizeRarity(rarity)
	for idx, r in ipairs(RARITY_ORDER) do
		if r == norm then return idx end
	end
	return 0
end

local function getUtcDayKey()
	local now = 0
	pcall(function() now = math.floor(Workspace:GetServerTimeNow()) end)
	if now <= 0 then now = os.time() end
	return os.date("!%Y-%m-%d", now)
end

local function formatRate(num)
	num = tonumber(num) or 0
	if num >= 1e15 then return string.format("$%.2fQ/s", num / 1e15) end
	if num >= 1e12 then return string.format("$%.2fT/s", num / 1e12) end
	if num >= 1e9  then return string.format("$%.2fB/s", num / 1e9) end
	if num >= 1e6  then return string.format("$%.2fM/s", num / 1e6) end
	if num >= 1e3  then return string.format("$%.2fK/s", num / 1e3) end
	return string.format("$%d/s", math.floor(num))
end

local function parseNumber(val)
	if type(val) == "number" then return val end
	local s = tostring(val or ""):gsub(",", ""):gsub("%$", ""):gsub("/s", ""):lower()
	local n = tonumber(s:match("[%d%.]+")) or 0
	if s:find("q") then return n * 1e15 end
	if s:find("t") then return n * 1e12 end
	if s:find("b") then return n * 1e9 end
	if s:find("m") then return n * 1e6 end
	if s:find("k") then return n * 1e3 end
	return n
end

local function httpGetJson(url)
	local body
	pcall(function()
		if requestFn then
			local res = requestFn({ Url = url, Method = "GET", Headers = { ["Accept"] = "application/json" } })
			body = res and (res.Body or res.body)
		else
			body = game:HttpGet(url)
		end
	end)
	if type(body) ~= "string" or body == "" then return nil end
	local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
	return ok and decoded or nil
end

local function httpPostJson(url, payload)
	if not requestFn then return end
	pcall(function()
		requestFn({
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payload)
		})
	end)
end

local function reportItem(name, rarity, rate, weight, icon)
	local cleanIcon = tostring(icon or "")
	if tonumber(cleanIcon) then
		cleanIcon = "rbxassetid://" .. cleanIcon
	end
	httpPostJson(WORKER_BASE .. "/report", {
		name = tostring(name),
		rarity = normalizeRarity(rarity),
		rate = tonumber(rate) or 0,
		weight = tostring(weight or ""),
		icon = cleanIcon,
		dayKey = getUtcDayKey(),
		placeId = game.PlaceId,
		jobId = tostring(game.JobId)
	})
end

getgenv().ReportPetToFinder = reportItem

local function fetchItems(dayKey)
	local data = httpGetJson(WORKER_BASE .. "/pets?day=" .. dayKey)
	if data and type(data.items) == "table" then
		return data.items
	end
	return {}
end

local function joinTargetServer(placeId, jobId, statusLabel)
	local pid = tonumber(placeId) or game.PlaceId
	local jid = tostring(jobId or "")
	if jid == "" then return end
	if statusLabel then
		statusLabel.Text = "Joining..."
	end
	pcall(function()
		TeleportService:TeleportToPlaceInstance(pid, jid, player)
	end)
end

-- GIAO DIỆN 2 CỘT
local gui = Instance.new("ScreenGui")
gui.Name = "CleanFinderUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0.76, 0, 0.78, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(100, 108, 124)
mainStroke.Thickness = 2

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(33, 37, 46)
topBar.BorderSizePixel = 0
topBar.Parent = main
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0.65, -10, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Server & Pet Finder"
titleLbl.TextColor3 = Color3.fromRGB(255, 200, 45)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.28, 0, 1, 0)
statusLbl.Position = UDim2.new(0.64, 0, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Ready"
statusLbl.TextColor3 = Color3.fromRGB(140, 225, 165)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Right
statusLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -29, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 55)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- BÊN TRÁI: BỘ LỌC
local leftPane = Instance.new("Frame")
leftPane.Size = UDim2.new(0, 155, 1, -42)
leftPane.Position = UDim2.new(0, 6, 0, 38)
leftPane.BackgroundColor3 = Color3.fromRGB(19, 22, 28)
leftPane.BorderSizePixel = 0
leftPane.Parent = main
Instance.new("UICorner", leftPane).CornerRadius = UDim.new(0, 8)

-- sortMode: 1 = Highest $/s, 2 = Lowest $/s, 3 = Highest Rarity
local sortMode = 1
local sortLabels = { "Sort: Highest $/s", "Sort: Lowest $/s", "Sort: Highest Rarity" }
local sortBtn = Instance.new("TextButton")
sortBtn.Size = UDim2.new(1, -12, 0, 28)
sortBtn.Position = UDim2.new(0, 6, 0, 6)
sortBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
sortBtn.Text = sortLabels[sortMode]
sortBtn.TextColor3 = Color3.new(1, 1, 1)
sortBtn.Font = Enum.Font.GothamSemibold
sortBtn.TextSize = 11
sortBtn.Parent = leftPane
Instance.new("UICorner", sortBtn).CornerRadius = UDim.new(0, 6)

local rarIdx = 1
local rarBtn = Instance.new("TextButton")
rarBtn.Size = UDim2.new(1, -12, 0, 28)
rarBtn.Position = UDim2.new(0, 6, 0, 40)
rarBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
rarBtn.Text = "Rarity: All"
rarBtn.TextColor3 = Color3.new(1, 1, 1)
rarBtn.Font = Enum.Font.GothamSemibold
rarBtn.TextSize = 11
rarBtn.Parent = leftPane
Instance.new("UICorner", rarBtn).CornerRadius = UDim.new(0, 6)

local minBox = Instance.new("TextBox")
minBox.Size = UDim2.new(1, -12, 0, 28)
minBox.Position = UDim2.new(0, 6, 0, 74)
minBox.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
minBox.PlaceholderText = "Min $/s (vd: 1M)"
minBox.Text = ""
minBox.TextColor3 = Color3.new(1, 1, 1)
minBox.PlaceholderColor3 = Color3.fromRGB(140, 148, 165)
minBox.Font = Enum.Font.Gotham
minBox.TextSize = 11
minBox.Parent = leftPane
Instance.new("UICorner", minBox).CornerRadius = UDim.new(0, 6)

local joinBestBtn = Instance.new("TextButton")
joinBestBtn.Size = UDim2.new(1, -12, 0, 32)
joinBestBtn.Position = UDim2.new(0, 6, 1, -38)
joinBestBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 30)
joinBestBtn.Text = "Join Best"
joinBestBtn.TextColor3 = Color3.fromRGB(25, 25, 25)
joinBestBtn.Font = Enum.Font.GothamBold
joinBestBtn.TextSize = 12
joinBestBtn.Parent = leftPane
Instance.new("UICorner", joinBestBtn).CornerRadius = UDim.new(0, 7)

-- BÊN PHẢI: DANH SÁCH + NÚT JOIN
local rightPane = Instance.new("Frame")
rightPane.Size = UDim2.new(1, -173, 1, -42)
rightPane.Position = UDim2.new(0, 167, 0, 38)
rightPane.BackgroundColor3 = Color3.fromRGB(19, 22, 28)
rightPane.BorderSizePixel = 0
rightPane.Parent = main
Instance.new("UICorner", rightPane).CornerRadius = UDim.new(0, 8)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -12, 0, 26)
searchBox.Position = UDim2.new(0, 6, 0, 6)
searchBox.BackgroundColor3 = Color3.fromRGB(35, 39, 49)
searchBox.PlaceholderText = "Search..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.PlaceholderColor3 = Color3.fromRGB(140, 148, 165)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11
searchBox.Parent = rightPane
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -8, 1, -36)
scroll.Position = UDim2.new(0, 4, 0, 34)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.Parent = rightPane

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6)
end)

local cached = {}
local activeDay = getUtcDayKey()

local function renderList()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	local q = string.lower(searchBox.Text)
	local minVal = parseNumber(minBox.Text)
	local selRar = FILTER_RARITIES[rarIdx]
	local filtered = {}

	for _, item in ipairs(cached) do
		if item.DayKey == activeDay then
			local normRar = normalizeRarity(item.Rarity)
			local okRar = (selRar == "All") or (string.lower(normRar) == string.lower(selRar))
			local okRate = (tonumber(item.Rate) or 0) >= minVal
			local okSearch = (q == "")
				or string.find(string.lower(tostring(item.Name or "")), q, 1, true)
				or string.find(string.lower(normRar), q, 1, true)
			if okRar and okRate and okSearch then
				local copy = table.clone(item)
				copy.Rarity = normRar
				table.insert(filtered, copy)
			end
		end
	end

	table.sort(filtered, function(a, b)
		if sortMode == 1 then
			return (tonumber(a.Rate) or 0) > (tonumber(b.Rate) or 0)
		elseif sortMode == 2 then
			return (tonumber(a.Rate) or 0) < (tonumber(b.Rate) or 0)
		else
			local ra, rb = getRarityRank(a.Rarity), getRarityRank(b.Rarity)
			if ra ~= rb then return ra > rb end
			return (tonumber(a.Rate) or 0) > (tonumber(b.Rate) or 0)
		end
	end)

	statusLbl.Text = "Found: " .. tostring(#filtered)

	for i, item in ipairs(filtered) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 48)
		row.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
		row.BorderSizePixel = 0
		row.LayoutOrder = i
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		if item.Icon and item.Icon ~= "" then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(0, 38, 0, 38)
			img.Position = UDim2.new(0, 6, 0.5, -19)
			img.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
			img.Image = item.Icon
			img.ScaleType = Enum.ScaleType.Fit
			img.Parent = row
			Instance.new("UICorner", img).CornerRadius = UDim.new(0, 6)
		end

		local textX = (item.Icon and item.Icon ~= "") and 50 or 10

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -(textX + 76), 0, 20)
		nameLbl.Position = UDim2.new(0, textX, 0, 4)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = tostring(item.Name or "Unknown")
		nameLbl.TextColor3 = Color3.new(1, 1, 1)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 12
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.Parent = row

		local infoLbl = Instance.new("TextLabel")
		infoLbl.Size = UDim2.new(1, -(textX + 76), 0, 18)
		infoLbl.Position = UDim2.new(0, textX, 0, 24)
		infoLbl.BackgroundTransparency = 1
		infoLbl.RichText = true
		local rc = RARITY_COLORS[item.Rarity] or RARITY_COLORS["Common"]
		local hex = string.format("#%02X%02X%02X", rc.R * 255, rc.G * 255, rc.B * 255)
		infoLbl.Text = string.format(
			'<font color="%s"><b>%s</b></font>  <font color="#4ADE80"><b>%s</b></font>',
			hex,
			item.Rarity,
			formatRate(item.Rate)
		)
		infoLbl.Font = Enum.Font.Gotham
		infoLbl.TextSize = 11
		infoLbl.TextXAlignment = Enum.TextXAlignment.Left
		infoLbl.TextTruncate = Enum.TextTruncate.AtEnd
		infoLbl.Parent = row

		local joinBtn = Instance.new("TextButton")
		joinBtn.Size = UDim2.new(0, 62, 0, 30)
		joinBtn.Position = UDim2.new(1, -68, 0.5, -15)
		joinBtn.BackgroundColor3 = Color3.fromRGB(245, 175, 25)
		joinBtn.Text = "Join"
		joinBtn.TextColor3 = Color3.fromRGB(25, 25, 25)
		joinBtn.Font = Enum.Font.GothamBold
		joinBtn.TextSize = 12
		joinBtn.Parent = row
		Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 6)

		joinBtn.MouseButton1Click:Connect(function()
			joinTargetServer(item.PlaceId, item.JobId, statusLbl)
		end)
	end

	return filtered
end

local function refreshData()
	activeDay = getUtcDayKey()
	cached = fetchItems(activeDay)
	renderList()
end

sortBtn.MouseButton1Click:Connect(function()
	sortMode = (sortMode % #sortLabels) + 1
	sortBtn.Text = sortLabels[sortMode]
	renderList()
end)

rarBtn.MouseButton1Click:Connect(function()
	rarIdx = (rarIdx % #FILTER_RARITIES) + 1
	local cur = FILTER_RARITIES[rarIdx]
	rarBtn.Text = "Rarity: " .. cur
	if RARITY_COLORS[cur] then
		rarBtn.TextColor3 = RARITY_COLORS[cur]
	else
		rarBtn.TextColor3 = Color3.new(1, 1, 1)
	end
	renderList()
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(renderList)
minBox:GetPropertyChangedSignal("Text"):Connect(renderList)

joinBestBtn.MouseButton1Click:Connect(function()
	local list = renderList()
	if #list > 0 then
		joinTargetServer(list[1].PlaceId, list[1].JobId, statusLbl)
	end
end)

task.spawn(function()
	while gui.Parent do
		pcall(function()
			for _, obj in ipairs(Workspace:GetDescendants()) do
				if obj:IsA("Model") or obj:IsA("Folder") then
					local rar = obj:GetAttribute("Rarity")
					local rateRaw = obj:GetAttribute("Rate") or obj:GetAttribute("MoneyPerSec") or obj:GetAttribute("CashPerSec")
					if rar and rateRaw then
						local rNum = parseNumber(rateRaw)
						if rNum > 0 then
							local icon = obj:GetAttribute("Icon") or ""
							if icon == "" then
								local img = obj:FindFirstChildWhichIsA("ImageLabel", true)
								if img then icon = img.Image end
							end
							reportItem(obj.Name, rar, rNum, obj:GetAttribute("Weight") or "", icon)
						end
					end
				end
			end
		end)
		task.wait(15)
	end
end)

task.spawn(function()
	while gui.Parent do
		local nowDay = getUtcDayKey()
		if nowDay ~= activeDay then
			cached = {}
			activeDay = nowDay
			renderList()
		end
		refreshData()
		task.wait(5)
	end
end)
