local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("MistyFinderUI") then
	playerGui.MistyFinderUI:Destroy()
end

-- CẤU HÌNH WORKER CỦA BẠN
local WORKER_BASE = "https://misty-sun-8658.ngonguyenduy414.workers.dev"
local WORKER_GET_URL = WORKER_BASE .. "/pets?day="
local WORKER_REPORT_URL = WORKER_BASE .. "/report"

local PET_ICONS = {
	["Rainbow Stag"] = "rbxassetid://7072718362",
	["Golden Stag"]  = "rbxassetid://7072718362",
	["Jellynova"]    = "rbxassetid://7072720637",
	["Default"]      = "rbxassetid://7072706620"
}

local RARITY_COLORS = {
	["Secret"] = Color3.fromRGB(255, 85, 170),
	["Cosmic"] = Color3.fromRGB(140, 110, 255),
	["Mythic"] = Color3.fromRGB(255, 190, 50),
	["Common"] = Color3.fromRGB(180, 190, 205)
}

local function formatRate(num)
	num = tonumber(num) or 0
	if num >= 1e12 then
		return string.format("$%.2fT/s", num / 1e12)
	elseif num >= 1e9 then
		return string.format("$%.2fB/s", num / 1e9)
	elseif num >= 1e6 then
		return string.format("$%.2fM/s", num / 1e6)
	elseif num >= 1e3 then
		return string.format("$%.2fK/s", num / 1e3)
	else
		return string.format("$%d/s", num)
	end
end

local function getCurrentDayKey()
	local serverNow = math.floor(workspace:GetServerTimeNow())
	return os.date("!%Y-%m-%d", serverNow)
end

local function getTimeUntilReset()
	local serverNow = math.floor(workspace:GetServerTimeNow())
	local remaining = 86400 - (serverNow % 86400)
	local h = math.floor(remaining / 3600)
	local m = math.floor((remaining % 3600) / 60)
	local s = remaining % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function httpGetJson(url)
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if req then
		local res = req({ Url = url, Method = "GET" })
		if res and res.Body then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
			if ok then return decoded end
		end
	end
	local ok, raw = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and raw then
		local ok2, decoded2 = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if ok2 then return decoded2 end
	end
	return nil
end

local function httpPostJson(url, payload)
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if req then
		pcall(function()
			req({
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode(payload)
			})
		end)
	end
end

-- HÀM GỬI DỮ LIỆU LÊN WORKER KHI PHÁT HIỆN CON MỚI TRONG SERVER
local function reportFoundPet(name, rarity, rate, weight, icon)
	local dayKey = getCurrentDayKey()
	httpPostJson(WORKER_REPORT_URL, {
		name = name,
		rarity = rarity,
		rate = rate,
		weight = weight,
		icon = icon or PET_ICONS[name] or PET_ICONS["Default"],
		dayKey = dayKey,
		placeId = game.PlaceId,
		jobId = game.JobId
	})
end

-- Gắn ra global để bạn có thể gọi reportFoundPet(...) từ script quét của bạn
getgenv().ReportPetToFinder = reportFoundPet

local function fetchPetServers(dayKey)
	local data = httpGetJson(WORKER_GET_URL .. dayKey)
	if data and type(data.items) == "table" then
		return data.items
	end
	return {}
end

local function joinServer(placeId, jobId, statusLabel)
	if not placeId or not jobId or tostring(jobId) == "" then return end
	statusLabel.Text = "Joining..."
	pcall(function()
		TeleportService:TeleportToPlaceInstance(tonumber(placeId), tostring(jobId), player)
	end)
end

-- GIAO DIỆN CHÍNH
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MistyFinderUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0.76, 0, 0.78, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
main.Active = true
main.Draggable = true
main.Parent = screenGui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(95, 102, 118)
stroke.Thickness = 2

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(32, 36, 45)
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0.45, 0, 1, 0)
titleLbl.Position = UDim2.new(0, 12, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Misty Pet Finder"
titleLbl.TextColor3 = Color3.fromRGB(255, 205, 55)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = header

local resetTimerLbl = Instance.new("TextLabel")
resetTimerLbl.Size = UDim2.new(0.42, 0, 1, 0)
resetTimerLbl.Position = UDim2.new(0.46, 0, 0, 0)
resetTimerLbl.BackgroundTransparency = 1
resetTimerLbl.Text = "Reset: 00:00:00"
resetTimerLbl.TextColor3 = Color3.fromRGB(130, 220, 160)
resetTimerLbl.Font = Enum.Font.GothamSemibold
resetTimerLbl.TextSize = 12
resetTimerLbl.TextXAlignment = Enum.TextXAlignment.Right
resetTimerLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -32, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 55)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

-- CỘT TRÁI: FILTERS
local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0, 155, 1, -44)
leftPanel.Position = UDim2.new(0, 8, 0, 40)
leftPanel.BackgroundColor3 = Color3.fromRGB(19, 22, 28)
leftPanel.Parent = main
Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0, 8)

local sortHighFirst = true
local sortBtn = Instance.new("TextButton")
sortBtn.Size = UDim2.new(1, -14, 0, 30)
sortBtn.Position = UDim2.new(0, 7, 0, 8)
sortBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
sortBtn.Text = "Sort: Highest $/s"
sortBtn.TextColor3 = Color3.new(1, 1, 1)
sortBtn.Font = Enum.Font.GothamSemibold
sortBtn.TextSize = 11
sortBtn.Parent = leftPanel
Instance.new("UICorner", sortBtn).CornerRadius = UDim.new(0, 6)

local rarityList = { "All", "Secret", "Cosmic", "Mythic" }
local rarityIdx = 1
local rarityBtn = Instance.new("TextButton")
rarityBtn.Size = UDim2.new(1, -14, 0, 30)
rarityBtn.Position = UDim2.new(0, 7, 0, 44)
rarityBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
rarityBtn.Text = "Rarity: All"
rarityBtn.TextColor3 = Color3.new(1, 1, 1)
rarityBtn.Font = Enum.Font.GothamSemibold
rarityBtn.TextSize = 11
rarityBtn.Parent = leftPanel
Instance.new("UICorner", rarityBtn).CornerRadius = UDim.new(0, 6)

local minRateBox = Instance.new("TextBox")
minRateBox.Size = UDim2.new(1, -14, 0, 30)
minRateBox.Position = UDim2.new(0, 7, 0, 80)
minRateBox.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
minRateBox.PlaceholderText = "Min $/s (vd: 1000000)"
minRateBox.Text = ""
minRateBox.TextColor3 = Color3.new(1, 1, 1)
minRateBox.Font = Enum.Font.Gotham
minRateBox.TextSize = 11
minRateBox.Parent = leftPanel
Instance.new("UICorner", minRateBox).CornerRadius = UDim.new(0, 6)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -14, 0, 22)
statusLbl.Position = UDim2.new(0, 7, 1, -68)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Items: 0"
statusLbl.TextColor3 = Color3.fromRGB(160, 170, 185)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.Parent = leftPanel

local joinBestBtn = Instance.new("TextButton")
joinBestBtn.Size = UDim2.new(1, -14, 0, 34)
joinBestBtn.Position = UDim2.new(0, 7, 1, -42)
joinBestBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 30)
joinBestBtn.Text = "Join Best"
joinBestBtn.TextColor3 = Color3.fromRGB(25, 25, 25)
joinBestBtn.Font = Enum.Font.GothamBold
joinBestBtn.TextSize = 13
joinBestBtn.Parent = leftPanel
Instance.new("UICorner", joinBestBtn).CornerRadius = UDim.new(0, 7)

-- CỘT PHẢI: DANH SÁCH KẾT QUẢ + NÚT JOIN
local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(1, -177, 1, -44)
rightPanel.Position = UDim2.new(0, 169, 0, 40)
rightPanel.BackgroundColor3 = Color3.fromRGB(19, 22, 28)
rightPanel.Parent = main
Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 8)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -14, 0, 26)
searchBox.Position = UDim2.new(0, 7, 0, 6)
searchBox.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
searchBox.PlaceholderText = "Search pets..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.Parent = rightPanel
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -10, 1, -38)
scroll.Position = UDim2.new(0, 5, 0, 35)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.Parent = rightPanel

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6)
end)

local cachedItems = {}
local activeDayKey = getCurrentDayKey()

local function renderItems()
	for _, v in ipairs(scroll:GetChildren()) do
		if v:IsA("Frame") then v:Destroy() end
	end

	local filtered = {}
	local q = string.lower(searchBox.Text)
	local minR = tonumber(minRateBox.Text) or 0
	local selectedRarity = rarityList[rarityIdx]

	for _, item in ipairs(cachedItems) do
		if item.DayKey == activeDayKey then
			local okRarity = (selectedRarity == "All") or (item.Rarity == selectedRarity)
			local okRate = (tonumber(item.Rate) or 0) >= minR
			local okSearch = (q == "") or string.find(string.lower(item.Name), q, 1, true)
			if okRarity and okRate and okSearch then
				table.insert(filtered, item)
			end
		end
	end

	table.sort(filtered, function(a, b)
		if sortHighFirst then
			return (a.Rate or 0) > (b.Rate or 0)
		else
			return (a.Rate or 0) < (b.Rate or 0)
		end
	end)

	statusLbl.Text = "Items: " .. tostring(#filtered)

	for i, item in ipairs(filtered) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 52)
		row.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
		row.LayoutOrder = i
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local icon = Instance.new("ImageLabel")
		icon.Size = UDim2.new(0, 42, 0, 42)
		icon.Position = UDim2.new(0, 6, 0.5, -21)
		icon.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
		icon.Image = (item.Icon and item.Icon ~= "") and item.Icon or (PET_ICONS[item.Name] or PET_ICONS["Default"])
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Parent = row
		Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 6)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -135, 0, 22)
		nameLbl.Position = UDim2.new(0, 56, 0, 4)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = item.Name
		nameLbl.TextColor3 = Color3.new(1, 1, 1)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 13
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Parent = row

		local infoLbl = Instance.new("TextLabel")
		infoLbl.Size = UDim2.new(1, -135, 0, 20)
		infoLbl.Position = UDim2.new(0, 56, 0, 26)
		infoLbl.BackgroundTransparency = 1
		infoLbl.RichText = true
		local rColor = RARITY_COLORS[item.Rarity] or RARITY_COLORS["Common"]
		local hex = string.format("#%02X%02X%02X", rColor.R * 255, rColor.G * 255, rColor.B * 255)
		infoLbl.Text = string.format(
			'<font color="%s"><b>%s</b></font>  <font color="#4ADE80"><b>%s</b></font>  <font color="#94A3B8">• %s</font>',
			hex,
			tostring(item.Rarity or "Common"),
			formatRate(item.Rate),
			tostring(item.Weight or "")
		)
		infoLbl.Font = Enum.Font.Gotham
		infoLbl.TextSize = 11
		infoLbl.TextXAlignment = Enum.TextXAlignment.Left
		infoLbl.Parent = row

		local joinBtn = Instance.new("TextButton")
		joinBtn.Size = UDim2.new(0, 68, 0, 32)
		joinBtn.Position = UDim2.new(1, -74, 0.5, -16)
		joinBtn.BackgroundColor3 = Color3.fromRGB(245, 175, 25)
		joinBtn.Text = "Join"
		joinBtn.TextColor3 = Color3.fromRGB(25, 25, 25)
		joinBtn.Font = Enum.Font.GothamBold
		joinBtn.TextSize = 13
		joinBtn.Parent = row
		Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 6)

		joinBtn.MouseButton1Click:Connect(function()
			joinServer(item.PlaceId, item.JobId, statusLbl)
		end)
	end

	return filtered
end

local function refreshAllData()
	activeDayKey = getCurrentDayKey()
	cachedItems = fetchPetServers(activeDayKey)
	renderItems()
end

sortBtn.MouseButton1Click:Connect(function()
	sortHighFirst = not sortHighFirst
	sortBtn.Text = sortHighFirst and "Sort: Highest $/s" or "Sort: Lowest $/s"
	renderItems()
end)

rarityBtn.MouseButton1Click:Connect(function()
	rarityIdx = (rarityIdx % #rarityList) + 1
	rarityBtn.Text = "Rarity: " .. rarityList[rarityIdx]
	renderItems()
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(renderItems)
minRateBox:GetPropertyChangedSignal("Text"):Connect(renderItems)

joinBestBtn.MouseButton1Click:Connect(function()
	local currentFiltered = renderItems()
	if #currentFiltered > 0 then
		joinServer(currentFiltered[1].PlaceId, currentFiltered[1].JobId, statusLbl)
	end
end)

task.spawn(function()
	while screenGui.Parent do
		resetTimerLbl.Text = "Reset: " .. getTimeUntilReset()
		local nowDay = getCurrentDayKey()
		if nowDay ~= activeDayKey then
			cachedItems = {}
			refreshAllData()
		end
		task.wait(1)
	end
end)

task.spawn(function()
	while screenGui.Parent do
		refreshAllData()
		task.wait(10)
	end
end)
