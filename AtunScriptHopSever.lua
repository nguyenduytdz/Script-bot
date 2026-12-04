local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

for _, gui in ipairs(PlayerGui:GetChildren()) do
	if gui.Name == "ProfileAndFriendUI" then
		gui:Destroy()
	end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProfileAndFriendUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 336, 0, 285)
MainFrame.Position = UDim2.new(0.5, -168, 0.5, -142)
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
AvatarImg.Size = UDim2.new(0, 92, 0, 92)
AvatarImg.Position = UDim2.new(0, 10, 0.5, -46)
AvatarImg.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
AvatarImg.Image = ""
AvatarImg.Parent = CardFrame
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(0, 10)

local DisplayNameLbl = Instance.new("TextLabel")
DisplayNameLbl.Size = UDim2.new(1, -114, 0, 20)
DisplayNameLbl.Position = UDim2.new(0, 108, 0, 10)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Text = "Chưa có dữ liệu"
DisplayNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
DisplayNameLbl.Font = Enum.Font.GothamBold
DisplayNameLbl.TextSize = 13
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLbl.Parent = CardFrame

local HandleLbl = Instance.new("TextLabel")
HandleLbl.Size = UDim2.new(1, -114, 0, 18)
HandleLbl.Position = UDim2.new(0, 108, 0, 30)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Text = "@---"
HandleLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
HandleLbl.Font = Enum.Font.GothamMedium
HandleLbl.TextSize = 12
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.Parent = CardFrame

local OnlineStatusLbl = Instance.new("TextLabel")
OnlineStatusLbl.Size = UDim2.new(1, -114, 0, 18)
OnlineStatusLbl.Position = UDim2.new(0, 108, 0, 50)
OnlineStatusLbl.BackgroundTransparency = 1
OnlineStatusLbl.Text = "Trạng thái: ---"
OnlineStatusLbl.TextColor3 = Color3.fromRGB(170, 170, 180)
OnlineStatusLbl.Font = Enum.Font.GothamBold
OnlineStatusLbl.TextSize = 11
OnlineStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
OnlineStatusLbl.Parent = CardFrame

local ProfileJoinBtn = Instance.new("TextButton")
ProfileJoinBtn.Size = UDim2.new(1, -114, 0, 30)
ProfileJoinBtn.Position = UDim2.new(0, 108, 1, -38)
ProfileJoinBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
ProfileJoinBtn.Text = "JOIN (OFFLINE)"
ProfileJoinBtn.TextColor3 = Color3.fromRGB(140, 140, 150)
ProfileJoinBtn.Font = Enum.Font.GothamBold
ProfileJoinBtn.TextSize = 11
ProfileJoinBtn.Active = false
ProfileJoinBtn.AutoButtonColor = false
ProfileJoinBtn.Parent = CardFrame
Instance.new("UICorner", ProfileJoinBtn).CornerRadius = UDim.new(0, 6)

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
FriendInfoLbl.Size = UDim2.new(1, -78, 1, 0)
FriendInfoLbl.Position = UDim2.new(0, 0, 0, 0)
FriendInfoLbl.BackgroundTransparency = 1
FriendInfoLbl.Text = "Chưa quét bạn bè"
FriendInfoLbl.TextColor3 = Color3.fromRGB(195, 195, 205)
FriendInfoLbl.Font = Enum.Font.GothamMedium
FriendInfoLbl.TextSize = 11
FriendInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
FriendInfoLbl.TextTruncate = Enum.TextTruncate.AtEnd
FriendInfoLbl.Parent = FriendTopBar

local RefreshFriendBtn = Instance.new("TextButton")
RefreshFriendBtn.Size = UDim2.new(0, 72, 1, 0)
RefreshFriendBtn.Position = UDim2.new(1, -72, 0, 0)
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

local function cleanUsername(raw)
	local s = tostring(raw or "")
	s = string.gsub(s, "[%c%s]", "")
	s = string.gsub(s, "^@+", "")
	return s
end

local function makeAvatarUrl(userId)
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
end

local CachedFriendsById = {}

local function setProfileJoinState(canJoin, textLabel)
	if canJoin then
		ProfileJoinBtn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
		ProfileJoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		ProfileJoinBtn.Text = textLabel or "JOIN"
		ProfileJoinBtn.Active = true
		ProfileJoinBtn.AutoButtonColor = true
	else
		ProfileJoinBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		ProfileJoinBtn.TextColor3 = Color3.fromRGB(140, 140, 150)
		ProfileJoinBtn.Text = textLabel or "JOIN (OFFLINE)"
		ProfileJoinBtn.Active = false
		ProfileJoinBtn.AutoButtonColor = false
	end
end

-- ==================== LOGIC PROFILE ====================
local SelectedProfileTarget = nil
local isSearching = false

local function lookupUser(rawInput)
	if isSearching then return end
	local username = cleanUsername(rawInput)
	if username == "" then
		OnlineStatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
		OnlineStatusLbl.Text = "Chưa nhập @username"
		setProfileJoinState(false, "JOIN (OFFLINE)")
		return
	end

	isSearching = true
	SelectedProfileTarget = nil
	AvatarImg.Image = ""
	setProfileJoinState(false, "ĐANG TẢI...")
	OnlineStatusLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
	OnlineStatusLbl.Text = "Đang tìm @" .. username .. "..."

	task.spawn(function()
		local userId = nil
		local resolvedName = username
		local displayName = username

		local okId, idRes = pcall(function()
			return Players:GetUserIdFromNameAsync(username)
		end)
		if okId and type(idRes) == "number" and idRes > 0 then
			userId = idRes
		end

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
			OnlineStatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
			OnlineStatusLbl.Text = "Offline / Không tồn tại"
			setProfileJoinState(false, "JOIN (OFFLINE)")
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

		local friendEntry = CachedFriendsById[userId]
		local isOnline = (plrInServer ~= nil) or (friendEntry ~= nil and friendEntry.IsOnline == true)

		DisplayNameLbl.Text = displayName
		HandleLbl.Text = "@" .. resolvedName
		AvatarImg.Image = makeAvatarUrl(userId)

		pcall(function()
			local thumbUrl = Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size150x150
			)
			if type(thumbUrl) == "string" and thumbUrl ~= "" then
				AvatarImg.Image = thumbUrl
			end
		end)

		if plrInServer then
			OnlineStatusLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
			OnlineStatusLbl.Text = "Trạng thái: Online (Cùng server)"
			setProfileJoinState(false, "ĐANG Ở CÙNG SERVER")
		elseif isOnline then
			SelectedProfileTarget = { UserId = userId, Username = resolvedName }
			OnlineStatusLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
			OnlineStatusLbl.Text = "Trạng thái: Online"
			setProfileJoinState(true, "JOIN")
		else
			OnlineStatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
			OnlineStatusLbl.Text = "Trạng thái: Offline"
			setProfileJoinState(false, "JOIN (OFFLINE)")
		end

		isSearching = false
	end)
end

ProfileJoinBtn.Activated:Connect(function()
	if not ProfileJoinBtn.Active or not SelectedProfileTarget then return end
	ProfileJoinBtn.Text = "ĐANG JOIN..."
	local okTp, errTp = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { LocalPlayer })
	end)
	if not okTp then
		OnlineStatusLbl.TextColor3 = Color3.fromRGB(235, 95, 95)
		OnlineStatusLbl.Text = "Lỗi Join: " .. tostring(errTp)
		setProfileJoinState(true, "JOIN")
	end
end)

SearchBtn.Activated:Connect(function()
	lookupUser(InputBox.Text)
end)

InputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		lookupUser(InputBox.Text)
	end
end)

-- ==================== LOGIC FRIEND ====================
local function clearFriendRows()
	for _, child in ipairs(FriendScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function fetchFriendsViaHttp(userId)
	local reqFn = (syn and syn.request) or request or http_request
	if type(reqFn) ~= "function" then
		return nil, "Executor không hỗ trợ HTTP request"
	end

	local okReq, res = pcall(function()
		return reqFn({
			Url = "https://friends.roblox.com/v1/users/" .. tostring(userId) .. "/friends",
			Method = "GET",
			Headers = {
				["Accept"] = "application/json"
			}
		})
	end)

	if not okReq or not res or not res.Body then
		return nil, "HTTP lỗi: " .. tostring(res)
	end

	local okDec, decoded = pcall(function()
		return HttpService:JSONDecode(res.Body)
	end)

	if not okDec or type(decoded) ~= "table" or type(decoded.data) ~= "table" then
		return nil, "Không đọc được dữ liệu JSON bạn bè"
	end

	local list = {}
	for _, item in ipairs(decoded.data) do
		if type(item) == "table" and item.id then
			table.insert(list, {
				Id = item.id,
				Username = item.name or ("user_" .. tostring(item.id)),
				DisplayName = item.displayName or item.name or ("user_" .. tostring(item.id)),
				IsOnline = (Players:GetPlayerByUserId(item.id) ~= nil)
			})
		end
	end

	return list, nil
end

local function fetchFriendsInCurrentServer()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local isFriend = false
			pcall(function()
				isFriend = LocalPlayer:IsFriendsWith(plr.UserId)
			end)
			if isFriend then
				table.insert(list, {
					Id = plr.UserId,
					Username = plr.Name,
					DisplayName = plr.DisplayName,
					IsOnline = true
				})
			end
		end
	end
	return list
end

local function createFriendRow(friendData, orderIndex)
	local uid = friendData.Id
	local uname = friendData.Username or ("user_" .. tostring(uid))
	local dname = friendData.DisplayName or uname
	local inServer = Players:GetPlayerByUserId(uid) ~= nil
	local isOnline = (friendData.IsOnline == true) or inServer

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

	local MainNameLbl = Instance.new("TextLabel")
	MainNameLbl.Size = UDim2.new(1, -126, 0, 18)
	MainNameLbl.Position = UDim2.new(0, 57, 0, 4)
	MainNameLbl.BackgroundTransparency = 1
	MainNameLbl.Text = dname
	MainNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	MainNameLbl.Font = Enum.Font.GothamBold
	MainNameLbl.TextSize = 12
	MainNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	MainNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	MainNameLbl.Parent = Row

	local AtNameLbl = Instance.new("TextLabel")
	AtNameLbl.Size = UDim2.new(1, -126, 0, 16)
	AtNameLbl.Position = UDim2.new(0, 57, 0, 21)
	AtNameLbl.BackgroundTransparency = 1
	AtNameLbl.Text = "@" .. uname
	AtNameLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
	AtNameLbl.Font = Enum.Font.GothamMedium
	AtNameLbl.TextSize = 11
	AtNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	AtNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	AtNameLbl.Parent = Row

	local StateLbl = Instance.new("TextLabel")
	StateLbl.Size = UDim2.new(1, -126, 0, 16)
	StateLbl.Position = UDim2.new(0, 57, 0, 37)
	StateLbl.BackgroundTransparency = 1
	StateLbl.Font = Enum.Font.GothamBold
	StateLbl.TextSize = 10
	StateLbl.TextXAlignment = Enum.TextXAlignment.Left
	StateLbl.Parent = Row

	local JoinBtn = Instance.new("TextButton")
	JoinBtn.Size = UDim2.new(0, 60, 0, 28)
	JoinBtn.Position = UDim2.new(1, -67, 0.5, -14)
	JoinBtn.Font = Enum.Font.GothamBold
	JoinBtn.TextSize = 11
	JoinBtn.Parent = Row
	Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 6)

	if inServer then
		StateLbl.Text = "Online (Cùng server)"
		StateLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		JoinBtn.Text = "Cùng sv"
		JoinBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		JoinBtn.TextColor3 = Color3.fromRGB(140, 140, 150)
		JoinBtn.Active = false
		JoinBtn.AutoButtonColor = false
	elseif isOnline then
		StateLbl.Text = "Online"
		StateLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		JoinBtn.Text = "Join"
		JoinBtn.BackgroundColor3 = Color3.fromRGB(40, 175, 90)
		JoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		JoinBtn.Active = true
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
		JoinBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		JoinBtn.TextColor3 = Color3.fromRGB(140, 140, 150)
		JoinBtn.Active = false
		JoinBtn.AutoButtonColor = false
	end
end

local scanToken = 0

local function scanFriends()
	scanToken += 1
	local currentToken = scanToken
	clearFriendRows()
	FriendInfoLbl.Text = "Đang quét bạn bè..."
	RefreshFriendBtn.Text = "Đang..."

	task.spawn(function()
		local allFriends = {}
		local lastErr = nil

		-- Cách 1: GetFriendsAsync
		local okPages, pages = pcall(function()
			return LocalPlayer:GetFriendsAsync()
		end)

		if okPages and pages then
			while true do
				if currentToken ~= scanToken then return end
				local okCur, pageItems = pcall(function()
					return pages:GetCurrentPage()
				end)
				if okCur and type(pageItems) == "table" then
					for _, item in ipairs(pageItems) do
						table.insert(allFriends, item)
					end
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
		else
			lastErr = tostring(pages)
		end

		-- Cách 2: Dự phòng qua HTTP request của executor nếu GetFriendsAsync lỗi/rỗng
		if #allFriends == 0 then
			local httpList, httpErr = fetchFriendsViaHttp(LocalPlayer.UserId)
			if type(httpList) == "table" and #httpList > 0 then
				allFriends = httpList
				lastErr = nil
			elseif httpErr and not lastErr then
				lastErr = httpErr
			end
		end

		-- Cách 3: Dự phòng bạn bè đang ở cùng server hiện tại
		if #allFriends == 0 then
			local serverFriends = fetchFriendsInCurrentServer()
			if #serverFriends > 0 then
				allFriends = serverFriends
			end
		end

		if currentToken ~= scanToken then return end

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
			if type(fData.Id) == "number" then
				CachedFriendsById[fData.Id] = fData
			end
			if (fData.IsOnline == true) or (Players:GetPlayerByUserId(fData.Id) ~= nil) then
				onlineCount += 1
			end
			createFriendRow(fData, i)
		end

		RefreshFriendBtn.Text = "Quét lại"

		if #allFriends == 0 then
			FriendInfoLbl.Text = "Lỗi quét: " .. tostring(lastErr or "Bị chặn bởi executor/game")
		else
			FriendInfoLbl.Text = "Bạn bè: " .. #allFriends .. " (" .. onlineCount .. " Online)"
		end
	end)
end

RefreshFriendBtn.Activated:Connect(function()
	scanFriends()
end)

scanFriends()
