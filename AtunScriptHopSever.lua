local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("ProfileLookupUI") then
	PlayerGui.ProfileLookupUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProfileLookupUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 225)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -112)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 32)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "TRA CỨU PROFILE @USERNAME"
Title.TextColor3 = Color3.fromRGB(255, 220, 60)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -33, 0, 2)
CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

CloseBtn.Activated:Connect(function()
	ScreenGui:Destroy()
end)

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -86, 0, 32)
InputBox.Position = UDim2.new(0, 10, 0, 38)
InputBox.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
InputBox.PlaceholderText = "Nhập @username (vd: builderman)"
InputBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
InputBox.Text = ""
InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
InputBox.Font = Enum.Font.Gotham
InputBox.TextSize = 12
InputBox.ClearTextOnFocus = false
InputBox.Parent = MainFrame
Instance.new("UICorner", InputBox).CornerRadius = UDim.new(0, 6)

local SearchBtn = Instance.new("TextButton")
SearchBtn.Size = UDim2.new(0, 68, 0, 32)
SearchBtn.Position = UDim2.new(1, -78, 0, 38)
SearchBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 235)
SearchBtn.Text = "TÌM"
SearchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBtn.Font = Enum.Font.GothamBold
SearchBtn.TextSize = 12
SearchBtn.Parent = MainFrame
Instance.new("UICorner", SearchBtn).CornerRadius = UDim.new(0, 6)

local CardFrame = Instance.new("Frame")
CardFrame.Size = UDim2.new(1, -20, 0, 135)
CardFrame.Position = UDim2.new(0, 10, 0, 78)
CardFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
CardFrame.Parent = MainFrame
Instance.new("UICorner", CardFrame).CornerRadius = UDim.new(0, 8)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 96, 0, 96)
AvatarImg.Position = UDim2.new(0, 12, 0.5, -48)
AvatarImg.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
AvatarImg.Image = ""
AvatarImg.Parent = CardFrame
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(0, 10)

local DisplayNameLbl = Instance.new("TextLabel")
DisplayNameLbl.Size = UDim2.new(1, -124, 0, 22)
DisplayNameLbl.Position = UDim2.new(0, 116, 0, 10)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Text = "Chưa có dữ liệu"
DisplayNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
DisplayNameLbl.Font = Enum.Font.GothamBold
DisplayNameLbl.TextSize = 13
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLbl.Parent = CardFrame

local HandleLbl = Instance.new("TextLabel")
HandleLbl.Size = UDim2.new(1, -124, 0, 20)
HandleLbl.Position = UDim2.new(0, 116, 0, 32)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Text = "@---"
HandleLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
HandleLbl.Font = Enum.Font.GothamMedium
HandleLbl.TextSize = 12
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.Parent = CardFrame

local UserIdLbl = Instance.new("TextLabel")
UserIdLbl.Size = UDim2.new(1, -124, 0, 20)
UserIdLbl.Position = UDim2.new(0, 116, 0, 52)
UserIdLbl.BackgroundTransparency = 1
UserIdLbl.Text = "UserId: ---"
UserIdLbl.TextColor3 = Color3.fromRGB(170, 170, 180)
UserIdLbl.Font = Enum.Font.Gotham
UserIdLbl.TextSize = 12
UserIdLbl.TextXAlignment = Enum.TextXAlignment.Left
UserIdLbl.Parent = CardFrame

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -124, 0, 42)
StatusLbl.Position = UDim2.new(0, 116, 0, 74)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "Trạng thái: Chờ nhập @username"
StatusLbl.TextColor3 = Color3.fromRGB(150, 210, 255)
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 11
StatusLbl.TextWrapped = true
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextYAlignment = Enum.TextYAlignment.Top
StatusLbl.Parent = CardFrame

local function cleanUsername(raw)
	local s = tostring(raw or "")
	-- Xóa ký tự điều khiển, khoảng trắng đầu/cuối và dấu @
	s = string.gsub(s, "[%c%s]", "")
	s = string.gsub(s, "^@+", "")
	return s
end

local function fetchUserIdViaHttp(username)
	local reqFn = (syn and syn.request) or request or http_request
	if type(reqFn) == "function" then
		local okReq, res = pcall(function()
			return reqFn({
				Url = "https://users.roblox.com/v1/usernames/users",
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
					["Accept"] = "application/json"
				},
				Body = HttpService:JSONEncode({
					usernames = { username },
					excludeBannedUsers = false
				})
			})
		end)
		if okReq and res and res.Body then
			local okDec, decoded = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
			if okDec and decoded and decoded.data and decoded.data[1] and decoded.data[1].id then
				return decoded.data[1].id, decoded.data[1].name, decoded.data[1].displayName
			end
		end
	end
	return nil
end

local isSearching = false

local function lookupUser(rawInput)
	if isSearching then return end
	local username = cleanUsername(rawInput)
	if username == "" then
		StatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
		StatusLbl.Text = "Vui lòng nhập @username"
		return
	end

	isSearching = true
	AvatarImg.Image = ""
	StatusLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
	StatusLbl.Text = "Đang tìm @" .. username .. "..."

	task.spawn(function()
		local userId = nil
		local resolvedName = username
		local displayName = username

		-- 1. Thử API chuẩn của Roblox
		local okId, idRes = pcall(function()
			return Players:GetUserIdFromNameAsync(username)
		end)
		if okId and type(idRes) == "number" and idRes > 0 then
			userId = idRes
		end

		-- 2. Dự phòng HTTP nếu API chuẩn bị chặn hoặc lỗi
		if not userId then
			local httpId, httpName, httpDisp = fetchUserIdViaHttp(username)
			if type(httpId) == "number" and httpId > 0 then
				userId = httpId
				if httpName then resolvedName = httpName end
				if httpDisp then displayName = httpDisp end
			end
		end

		-- 3. Dự phòng tìm trong danh sách người chơi của server hiện tại
		if not userId then
			local lowerTarget = string.lower(username)
			for _, plr in ipairs(Players:GetPlayers()) do
				if string.lower(plr.Name) == lowerTarget or string.lower(plr.DisplayName) == lowerTarget then
					userId = plr.UserId
					resolvedName = plr.Name
					displayName = plr.DisplayName
					break
				end
			end
		end

		if not userId then
			DisplayNameLbl.Text = "Không tìm thấy"
			HandleLbl.Text = "@" .. username
			UserIdLbl.Text = "UserId: ---"
			StatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
			StatusLbl.Text = "Không lấy được UserId (kiểm tra lại @username hoặc mạng)"
			isSearching = false
			return
		end

		local okName, fetchedName = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if okName and type(fetchedName) == "string" and fetchedName ~= "" then
			resolvedName = fetchedName
			if displayName == username then
				displayName = fetchedName
			end
		end

		local plrInServer = Players:GetPlayerByUserId(userId)
		if plrInServer then
			displayName = plrInServer.DisplayName
			resolvedName = plrInServer.Name
		end

		DisplayNameLbl.Text = displayName
		HandleLbl.Text = "@" .. resolvedName
		UserIdLbl.Text = "UserId: " .. tostring(userId)

		-- Tải ảnh avatar, có dự phòng rbxthumb:// nếu GetUserThumbnailAsync lỗi
		local fallbackThumb = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
		AvatarImg.Image = fallbackThumb

		local okThumb, thumbUrl = pcall(function()
			return Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size150x150
			)
		end)
		if okThumb and type(thumbUrl) == "string" and thumbUrl ~= "" then
			AvatarImg.Image = thumbUrl
		end

		StatusLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		StatusLbl.Text = plrInServer and "Đang ở cùng server này" or "Đã hiện profile & avatar"
		isSearching = false
	end)
end

SearchBtn.Activated:Connect(function()
	lookupUser(InputBox.Text)
end)

InputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		lookupUser(InputBox.Text)
	end
end)
