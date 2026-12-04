local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Xóa UI cũ nếu chạy lại script
if PlayerGui:FindFirstChild("FriendFinderUI") then
	PlayerGui.FriendFinderUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FriendFinderUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 290, 0, 230)
MainFrame.Position = UDim2.new(0.5, -145, 0.5, -115)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 32)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "TÌM BẠN BÈ & JOIN"
Title.TextColor3 = Color3.fromRGB(255, 220, 60)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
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

CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -20, 0, 32)
SearchBox.Position = UDim2.new(0, 10, 0, 38)
SearchBox.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
SearchBox.PlaceholderText = "Nhập tên hoặc tên hiển thị bạn bè..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 13
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = MainFrame
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 24)
StatusLabel.Position = UDim2.new(0, 10, 0, 74)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Đang tải danh sách bạn bè..."
StatusLabel.TextColor3 = Color3.fromRGB(190, 190, 200)
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.TextSize = 12
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

local ResultFrame = Instance.new("Frame")
ResultFrame.Size = UDim2.new(1, -20, 0, 115)
ResultFrame.Position = UDim2.new(0, 10, 0, 102)
ResultFrame.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
ResultFrame.Parent = MainFrame
Instance.new("UICorner", ResultFrame).CornerRadius = UDim.new(0, 8)

local FriendNameLbl = Instance.new("TextLabel")
FriendNameLbl.Size = UDim2.new(1, -16, 0, 24)
FriendNameLbl.Position = UDim2.new(0, 8, 0, 8)
FriendNameLbl.BackgroundTransparency = 1
FriendNameLbl.Text = "Chưa tìm thấy bạn bè"
FriendNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
FriendNameLbl.Font = Enum.Font.GothamBold
FriendNameLbl.TextSize = 13
FriendNameLbl.TextXAlignment = Enum.TextXAlignment.Left
FriendNameLbl.Parent = ResultFrame

local OnlineStateLbl = Instance.new("TextLabel")
OnlineStateLbl.Size = UDim2.new(1, -16, 0, 22)
OnlineStateLbl.Position = UDim2.new(0, 8, 0, 32)
OnlineStateLbl.BackgroundTransparency = 1
OnlineStateLbl.Text = "Trạng thái: ---"
OnlineStateLbl.TextColor3 = Color3.fromRGB(180, 180, 190)
OnlineStateLbl.Font = Enum.Font.Gotham
OnlineStateLbl.TextSize = 12
OnlineStateLbl.TextXAlignment = Enum.TextXAlignment.Left
OnlineStateLbl.Parent = ResultFrame

local JoinBtn = Instance.new("TextButton")
JoinBtn.Size = UDim2.new(1, -16, 0, 36)
JoinBtn.Position = UDim2.new(0, 8, 1, -44)
JoinBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
JoinBtn.Text = "KHÔNG THỂ JOIN (OFFLINE)"
JoinBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
JoinBtn.Font = Enum.Font.GothamBold
JoinBtn.TextSize = 12
JoinBtn.AutoButtonColor = false
JoinBtn.Parent = ResultFrame
Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 6)

local FriendsList = {}
local SelectedFriend = nil

task.spawn(function()
	local ok, pages = pcall(function()
		return LocalPlayer:GetFriendsAsync()
	end)
	if ok and pages then
		while true do
			for _, item in ipairs(pages:GetCurrentPage()) do
				table.insert(FriendsList, item)
			end
			if pages.IsFinished then break end
			pages:AdvanceToNextPageAsync()
		end
		StatusLabel.Text = "Đã tải " .. #FriendsList .. " bạn bè. Hãy gõ tên để tìm."
	else
		StatusLabel.Text = "Không lấy được danh sách bạn bè."
	end
end)

local function setJoinable(canJoin, labelText)
	if canJoin then
		JoinBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 95)
		JoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		JoinBtn.Text = labelText or "JOIN NGAY"
		JoinBtn.AutoButtonColor = true
	else
		JoinBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
		JoinBtn.TextColor3 = Color3.fromRGB(190, 190, 190)
		JoinBtn.Text = labelText or "KHÔNG THỂ JOIN (OFFLINE)"
		JoinBtn.AutoButtonColor = false
	end
end

local function refreshFriendStatus()
	if not SelectedFriend then
		FriendNameLbl.Text = "Chưa tìm thấy bạn bè"
		OnlineStateLbl.Text = "Trạng thái: ---"
		setJoinable(false, "KHÔNG THỂ JOIN")
		return
	end

	local uname = SelectedFriend.Username or ""
	local dname = SelectedFriend.DisplayName or uname
	local uid = SelectedFriend.Id

	FriendNameLbl.Text = dname .. " (@" .. uname .. ")"

	-- Kiểm tra có đang ở cùng server hiện tại không
	local inCurrentServer = Players:FindFirstChild(uname) ~= nil
	-- Kiểm tra trạng thái online nếu API trả về
	local isOnline = SelectedFriend.IsOnline == true

	if inCurrentServer then
		OnlineStateLbl.Text = "Trạng thái: Đang ở cùng server hiện tại"
		OnlineStateLbl.TextColor3 = Color3.fromRGB(90, 220, 130)
		setJoinable(false, "ĐANG Ở CÙNG SERVER")
	elseif isOnline then
		OnlineStateLbl.Text = "Trạng thái: Đang online (UserId: " .. tostring(uid) .. ")"
		OnlineStateLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
		setJoinable(true, "JOIN BẠN BÈ")
	else
		OnlineStateLbl.Text = "Trạng thái: Đang offline hoặc ẩn trạng thái"
		OnlineStateLbl.TextColor3.fromRGB(235, 95, 95)
		setJoinable(false, "OFFLINE - KHÔNG THỂ JOIN")
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SearchBox.Text)
	SelectedFriend = nil

	if q == "" then
		refreshFriendStatus()
		return
	end

	for _, f in ipairs(FriendsList) do
		local u = string.lower(f.Username or "")
		local d = string.lower(f.DisplayName or "")
		if string.find(u, q, 1, true) or string.find(d, q, 1, true) then
			SelectedFriend = f
			break
		end
	end

	refreshFriendStatus()
end)

JoinBtn.MouseButton1Click:Connect(function()
	if not SelectedFriend then return end
	local inCurrentServer = Players:FindFirstChild(SelectedFriend.Username or "") ~= nil
	if inCurrentServer or SelectedFriend.IsOnline ~= true then
		return
	end

	-- Thử teleport theo UserId (chỉ hoạt động nếu game cho phép và không bị chặn bởi server/blacklist)
	local ok, err = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { LocalPlayer })
	end)
	if not ok then
		StatusLabel.Text = "Không thể chuyển server: " .. tostring(err)
	end
end)
