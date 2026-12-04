local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("ProfileAndFriendUI") then
	PlayerGui.ProfileAndFriendUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProfileAndFriendUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 330, 0, 275)
MainFrame.Position = UDim2.new(0.5, -165, 0.5, -137)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 30)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "PROFILE & FRIEND"
Title.TextColor3 = Color3.fromRGB(255, 220, 60)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 2)
CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

CloseBtn.Activated:Connect(function()
	ScreenGui:Destroy()
end)

-- Thanh 2 tab: Profile & Friend
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 28)
TabBar.Position = UDim2.new(0, 10, 0, 32)
TabBar.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
TabBar.Parent = MainFrame
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 6)

local ProfileTabBtn = Instance.new("TextButton")
ProfileTabBtn.Size = UDim2.new(0.5, -2, 1, -4)
ProfileTabBtn.Position = UDim2.new(0, 2, 0, 2)
ProfileTabBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 235)
ProfileTabBtn.Text = "Profile"
ProfileTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ProfileTabBtn.Font = Enum.Font.GothamBold
ProfileTabBtn.TextSize = 12
ProfileTabBtn.Parent = TabBar
Instance.new("UICorner", ProfileTabBtn).CornerRadius = UDim.new(0, 5)

local FriendTabBtn = Instance.new("TextButton")
FriendTabBtn.Size = UDim2.new(0.5, -2, 1, -4)
FriendTabBtn.Position = UDim2.new(0.5, 0, 0, 2)
FriendTabBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
FriendTabBtn.Text = "Friend"
FriendTabBtn.TextColor3 = Color3.fromRGB(185, 185, 195)
FriendTabBtn.Font = Enum.Font.GothamBold
FriendTabBtn.TextSize = 12
FriendTabBtn.Parent = TabBar
Instance.new("UICorner", FriendTabBtn).CornerRadius = UDim.new(0, 5)

-- ==================== TAB 1: PROFILE ====================
local ProfilePage = Instance.new("Frame")
ProfilePage.Size = UDim2.new(1, -20, 1, -70)
ProfilePage.Position = UDim2.new(0, 10, 0, 66)
ProfilePage.BackgroundTransparency = 1
ProfilePage.Visible = true
ProfilePage.Parent = MainFrame

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -74, 0, 30)
InputBox.Position = UDim2.new(0, 0, 0, 0)
InputBox.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
InputBox.PlaceholderText = "Nhập @username..."
InputBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
InputBox.Text = ""
InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
InputBox.Font = Enum.Font.Gotham
InputBox.TextSize = 12
InputBox.ClearTextOnFocus = false
InputBox.Parent = ProfilePage
Instance.new("UICorner", InputBox).CornerRadius = UDim.new(0, 6)

local SearchBtn = Instance.new("TextButton")
SearchBtn.Size = UDim2.new(0, 66, 0, 30)
SearchBtn.Position = UDim2.new(1, -66, 0, 0)
SearchBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 235)
SearchBtn.Text = "TÌM"
SearchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBtn.Font = Enum.Font.GothamBold
SearchBtn.TextSize = 12
SearchBtn.Parent = ProfilePage
Instance.new("UICorner", SearchBtn).CornerRadius = UDim.new(0, 6)

local CardFrame = Instance.new("Frame")
CardFrame.Size = UDim2.new(1, 0, 1, -38)
CardFrame.Position = UDim2.new(0, 0, 0, 38)
CardFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
CardFrame.Parent = ProfilePage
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
DisplayNameLbl.Position = UDim2.new(0, 116, 0, 12)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Text = "Chưa có dữ liệu"
DisplayNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
DisplayNameLbl.Font = Enum.Font.GothamBold
DisplayNameLbl.TextSize = 14
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLbl.Parent = CardFrame

local HandleLbl = Instance.new("TextLabel")
HandleLbl.Size = UDim2.new(1, -124, 0, 20)
HandleLbl.Position = UDim2.new(0, 116, 0, 34)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Text = "@---"
HandleLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
HandleLbl.Font = Enum.Font.GothamMedium
HandleLbl.TextSize = 12
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.Parent = CardFrame

local UserIdLbl = Instance.new("TextLabel")
UserIdLbl.Size = UDim2.new(1, -124, 0, 20)
UserIdLbl.Position = UDim2.new(0, 116, 0, 56)
UserIdLbl.BackgroundTransparency = 1
UserIdLbl.Text = "UserId: ---"
UserIdLbl.TextColor3 = Color3.fromRGB(170, 170, 180)
UserIdLbl.Font = Enum.Font.Gotham
UserIdLbl.TextSize = 12
UserIdLbl.TextXAlignment = Enum.TextXAlignment.Left
UserIdLbl.Parent = CardFrame

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -124, 0, 36)
StatusLbl.Position = UDim2.new(0, 116, 0, 78)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "Trạng thái: Chờ nhập @username"
StatusLbl.TextColor3 = Color3.fromRGB(150, 210, 255)
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 11
StatusLbl.TextWrapped = true
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextYAlignment = Enum.TextYAlignment.Top
StatusLbl.Parent = CardFrame

-- ==================== TAB 2: FRIEND ====================
local FriendPage = Instance.new("Frame")
FriendPage.Size = UDim2.new(1, -20, 1, -70)
FriendPage.Position = UDim2.new(0, 10, 0, 66)
FriendPage.BackgroundTransparency = 1
FriendPage.Visible = false
FriendPage.Parent = MainFrame

local FriendTopBar = Instance.new("Frame")
FriendTopBar.Size = UDim2.new(1, 0, 0, 26)
FriendTopBar.Position = UDim2.new(0, 0, 0, 0)
FriendTopBar.BackgroundTransparency = 1
FriendTopBar.Parent = FriendPage

local FriendInfoLbl = Instance.new("TextLabel")
FriendInfoLbl.Size = UDim2.new(1, -76, 1, 0)
FriendInfoLbl.Position = UDim2.new(0, 0, 0, 0)
FriendInfoLbl.BackgroundTransparency = 1
FriendInfoLbl.Text = "Đang quét bạn bè..."
FriendInfoLbl.TextColor3 = Color3.fromRGB(195, 195, 205)
FriendInfoLbl.Font = Enum.Font.GothamMedium
FriendInfoLbl.TextSize = 11
FriendInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
FriendInfoLbl.TextTruncate = Enum.TextTruncate.AtEnd
FriendInfoLbl.Parent = FriendTopBar

local RefreshFriendBtn = Instance.new("TextButton")
RefreshFriendBtn.Size = UDim2.new(0, 70, 1, 0)
RefreshFriendBtn.Position = UDim2.new(1, -70, 0, 0)
RefreshFriendBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 54)
RefreshFriendBtn.Text = "Quét lại"
RefreshFriendBtn.TextColor3 = Color3.fromRGB(255, 220, 60)
RefreshFriendBtn.Font = Enum.Font.GothamBold
RefreshFriendBtn.TextSize = 11
RefreshFriendBtn.Parent = FriendTopBar
Instance.new("UICorner", RefreshFriendBtn).CornerRadius = UDim.new(0, 5)

local FriendScroll = Instance.new("ScrollingFrame")
FriendScroll.Size = UDim2.new(1, 0, 1, -30)
FriendScroll.Position = UDim2.new(0, 0, 0, 30)
FriendScroll.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
FriendScroll.BorderSizePixel = 0
FriendScroll.ScrollBarThickness = 4
FriendScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
FriendScroll.Parent = FriendPage
Instance.new("UICorner", FriendScroll).CornerRadius = UDim.new(0, 8)

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 6)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = FriendScroll

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 6)
ListPadding.PaddingBottom = UDim.new(0, 6)
ListPadding.PaddingLeft = UDim.new(0, 6)
ListPadding.PaddingRight = UDim.new(0, 6)
ListPadding.Parent = FriendScroll

ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	FriendScroll.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 14)
end)

-- Chuyển tab
local function switchTab(isProfile)
	ProfilePage.Visible = isProfile
	FriendPage.Visible = not isProfile
	if isProfile then
		ProfileTabBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 235)
		ProfileTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		FriendTabBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
		FriendTabBtn.TextColor3 = Color3.fromRGB(185, 185, 195)
	else
		FriendTabBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 235)
		FriendTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		ProfileTabBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
		ProfileTabBtn.TextColor3 = Color3.fromRGB(185, 185, 195)
	end
end

ProfileTabBtn.Activated:Connect(function()
	switchTab(true)
end)

FriendTabBtn.Activated:Connect(function()
	switchTab(false)
end)

-- Hàm tiện ích
local function cleanUsername(raw)
	local s = tostring(raw or "")
	s = string.gsub(s, "[%c%s]", "")
	s = string.gsub(s, "^@+", "")
	return s
end

local function makeAvatarUrl(userId)
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
end

-- Logic Tab Profile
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
		local okId, userId = pcall(function()
			return Players:GetUserIdFromNameAsync(username)
		end)

		if not okId or type(userId) ~= "number" or userId <= 0 then
			DisplayNameLbl.Text = "Không tìm thấy"
			HandleLbl.Text = "@" .. username
			UserIdLbl.Text = "UserId: ---"
			StatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
			StatusLbl.Text = "Không tìm thấy @username hoặc lỗi mạng"
			isSearching = false
			return
		end

		local resolvedName = username
		local okName, fetchedName = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if okName and type(fetchedName) == "string" and fetchedName ~= "" then
			resolvedName = fetchedName
		end

		local displayName = resolvedName
		local plrInServer = Players:GetPlayerByUserId(userId)
		if plrInServer then
			displayName = plrInServer.DisplayName
			resolvedName = plrInServer.Name
		end

		DisplayNameLbl.Text = displayName
		HandleLbl.Text = "@" .. resolvedName
		UserIdLbl.Text = "UserId: " .. tostring(userId)
		AvatarImg.Image = makeAvatarUrl(userId)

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
		StatusLbl.Text = plrInServer and "Đang có mặt trong server này" or "Đã hiện profile & avatar"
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

-- Logic Tab Friend
local function clearFriendRows()
	for _, child in ipairs(FriendScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function createFriendRow(friendData, orderIndex)
	local uid = friendData.Id
	local uname = friendData.Username or ("user_" .. tostring(uid))
	local dname = friendData.DisplayName or uname
	local inServer = Players:GetPlayerByUserId(uid) ~= nil
	local isOnline = friendData.IsOnline == true

	local Row = Instance.new("Frame")
	Row.Name = "FriendRow_" .. tostring(uid)
	Row.Size = UDim2.new(1, 0, 0, 58)
	Row.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
	Row.LayoutOrder = orderIndex
	Row.Parent = FriendScroll
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 7)

	local Img = Instance.new("ImageLabel")
	Img.Size = UDim2.new(0, 44, 0, 44)
	Img.Position = UDim2.new(0, 7, 0.5, -22)
	Img.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
	Img.Image = makeAvatarUrl(uid)
	Img.Parent = Row
	Instance.new("UICorner", Img).CornerRadius = UDim.new(0, 8)

	-- Tên chính nằm trên
	local MainNameLbl = Instance.new("TextLabel")
	MainNameLbl.Size = UDim2.new(1, -124, 0, 18)
	MainNameLbl.Position = UDim2.new(0, 57, 0, 4)
	MainNameLbl.BackgroundTransparency = 1
	MainNameLbl.Text = dname
	MainNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	MainNameLbl.Font = Enum.Font.GothamBold
	MainNameLbl.TextSize = 12
	MainNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	MainNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	MainNameLbl.Parent = Row

	-- Tên @ nằm dưới tên chính
	local AtNameLbl = Instance.new("TextLabel")
	AtNameLbl.Size = UDim2.new(1, -124, 0, 16)
	AtNameLbl.Position = UDim2.new(0, 57, 0, 21)
	AtNameLbl.BackgroundTransparency = 1
	AtNameLbl.Text = "@" .. uname
	AtNameLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
	AtNameLbl.Font = Enum.Font.GothamMedium
	AtNameLbl.TextSize = 11
	AtNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	AtNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	AtNameLbl.Parent = Row

	-- Trạng thái online / offline nằm dưới tên @
	local StateLbl = Instance.new("TextLabel")
	StateLbl.Size = UDim2.new(1, -124, 0, 16)
	StateLbl.Position = UDim2.new(0, 57, 0, 37)
	StateLbl.BackgroundTransparency = 1
	StateLbl.Font = Enum.Font.GothamBold
	StateLbl.TextSize = 10
	StateLbl.TextXAlignment = Enum.TextXAlignment.Left
	StateLbl.Parent = Row

	-- Nút Join nằm kế bên tên người đó
	local JoinBtn = Instance.new("TextButton")
	JoinBtn.Size = UDim2.new(0, 58, 0, 28)
	JoinBtn.Position = UDim2.new(1, -65, 0.5, -14)
	JoinBtn.Font = Enum.Font.GothamBold
	JoinBtn.TextSize = 11
	JoinBtn.Parent = Row
	Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 6)

	if inServer then
		StateLbl.Text = "Online (Cùng server)"
		StateLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		JoinBtn.Text = "Đang ở đây"
		JoinBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 62)
		JoinBtn.TextColor3 = Color3.fromRGB(165, 165, 175)
		JoinBtn.AutoButtonColor = false
	elseif isOnline then
		StateLbl.Text = "Online"
		StateLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		JoinBtn.Text = "Join"
		JoinBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 95)
		JoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		JoinBtn.AutoButtonColor = true

		JoinBtn.Activated:Connect(function()
			JoinBtn.Text = "..."
			local okTp, errTp = pcall(function()
				TeleportService:TeleportAsync(game.PlaceId, { LocalPlayer })
			end)
			if not okTp then
				FriendInfoLbl.Text = "Lỗi Join @" .. uname .. ": " .. tostring(errTp)
				JoinBtn.Text = "Join"
			end
		end)
	else
		StateLbl.Text = "Offline"
		StateLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
		JoinBtn.Text = "Offline"
		JoinBtn.BackgroundColor3 = Color3.fromRGB(58, 58, 66)
		JoinBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
		JoinBtn.AutoButtonColor = false
	end
end

local isScanningFriends = false

local function scanFriends()
	if isScanningFriends then return end
	isScanningFriends = true
	clearFriendRows()
	FriendInfoLbl.Text = "Đang quét danh sách bạn bè..."

	task.spawn(function()
		local allFriends = {}
		local okPages, pages = pcall(function()
			return LocalPlayer:GetFriendsAsync()
		end)

		if okPages and pages then
			while true do
				for _, item in ipairs(pages:GetCurrentPage()) do
					table.insert(allFriends, item)
				end
				if pages.IsFinished then
					break
				end
				local okNext = pcall(function()
					pages:AdvanceToNextPageAsync()
				end)
				if not okNext then
					break
				end
			end
		end

		-- Sắp xếp người Online lên đầu danh sách
		table.sort(allFriends, function(a, b)
			local aOn = (a.IsOnline == true) or (Players:GetPlayerByUserId(a.Id) ~= nil)
			local bOn = (b.IsOnline == true) or (Players:GetPlayerByUserId(b.Id) ~= nil)
			if aOn ~= bOn then
				return aOn
			end
			return string.lower(a.DisplayName or a.Username or "") < string.lower(b.DisplayName or b.Username or "")
		end)

		local onlineCount = 0
		for i, fData in ipairs(allFriends) do
			if (fData.IsOnline == true) or (Players:GetPlayerByUserId(fData.Id) ~= nil) then
				onlineCount += 1
			end
			createFriendRow(fData, i)
		end

		if #allFriends == 0 then
			FriendInfoLbl.Text = "Không lấy được danh sách bạn bè."
		else
			FriendInfoLbl.Text = "Bạn bè: " .. #allFriends .. " (" .. onlineCount .. " Online)"
		end

		isScanningFriends = false
	end)
end

RefreshFriendBtn.Activated:Connect(function()
	scanFriends()
end)

-- Tự động quét bạn bè ngay khi mở script
scanFriends()
