local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("ProfileLookupUI") then
	PlayerGui.ProfileLookupUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProfileLookupUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 215)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -107)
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

CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -86, 0, 32)
InputBox.Position = UDim2.new(0, 10, 0, 38)
InputBox.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
InputBox.PlaceholderText = "Nhập @username (vd: @builderman)"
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
CardFrame.Size = UDim2.new(1, -20, 0, 125)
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
DisplayNameLbl.Size = UDim2.new(1, -124, 0, 24)
DisplayNameLbl.Position = UDim2.new(0, 116, 0, 14)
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
HandleLbl.Position = UDim2.new(0, 116, 0, 38)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Text = "@---"
HandleLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
HandleLbl.Font = Enum.Font.GothamMedium
HandleLbl.TextSize = 12
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.Parent = CardFrame

local UserIdLbl = Instance.new("TextLabel")
UserIdLbl.Size = UDim2.new(1, -124, 0, 20)
UserIdLbl.Position = UDim2.new(0, 116, 0, 60)
UserIdLbl.BackgroundTransparency = 1
UserIdLbl.Text = "UserId: ---"
UserIdLbl.TextColor3 = Color3.fromRGB(170, 170, 180)
UserIdLbl.Font = Enum.Font.Gotham
UserIdLbl.TextSize = 12
UserIdLbl.TextXAlignment = Enum.TextXAlignment.Left
UserIdLbl.Parent = CardFrame

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -124, 0, 22)
StatusLbl.Position = UDim2.new(0, 116, 0, 84)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "Trạng thái: Chờ nhập tên"
StatusLbl.TextColor3 = Color3.fromRGB(150, 210, 255)
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 11
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = CardFrame

local function cleanUsername(raw)
	local s = string.gsub(raw or "", "^%s*(.-)%s*$", "%1")
	if string.sub(s, 1, 1) == "@" then
		s = string.sub(s, 2)
	end
	return s
end

local function lookupUser(rawInput)
	local username = cleanUsername(rawInput)
	if username == "" then
		StatusLbl.Text = "Trạng thái: Vui lòng nhập @username"
		return
	end

	StatusLbl.Text = "Trạng thái: Đang tìm..."
	SearchBtn.Active = false

	task.spawn(function()
		local okId, userId = pcall(function()
			return Players:GetUserIdFromNameAsync(username)
		end)

		if not okId or not userId then
			DisplayNameLbl.Text = "Không tìm thấy tài khoản"
			HandleLbl.Text = "@" .. username
			UserIdLbl.Text = "UserId: ---"
			StatusLbl.Text = "Trạng thái: Tên sai hoặc không tồn tại"
			SearchBtn.Active = true
			return
		end

		-- Lấy tên chính xác theo hệ thống (nếu có trong server hoặc qua NameFromUserIdAsync)
		local resolvedName = username
		local okName, fetchedName = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if okName and fetchedName then
			resolvedName = fetchedName
		end

		local displayName = resolvedName
		local plrInServer = Players:GetPlayerByUserId(userId)
		if plrInServer then
			displayName = plrInServer.DisplayName
		end

		-- Lấy ảnh avatar (AvatarBust / AvatarHeadShot / AvatarThumbnail)
		local okThumb, thumbUrl = pcall(function()
			local content = Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size150x150
			)
			return content
		end)

		DisplayNameLbl.Text = displayName
		HandleLbl.Text = "@" .. resolvedName
		UserIdLbl.Text = "UserId: " .. tostring(userId)

		if okThumb and thumbUrl then
			AvatarImg.Image = thumbUrl
		end

		if plrInServer then
			StatusLbl.Text = "Trạng thái: Đang có mặt trong server này"
			StatusLbl.TextColor3 = Color3.fromRGB(95, 225, 130)
		else
			StatusLbl.Text = "Trạng thái: Đã tải profile (không ở server này)"
			StatusLbl.TextColor3 = Color3.fromRGB(255, 220, 60)
		end

		SearchBtn.Active = true
	end)
end

SearchBtn.MouseButton1Click:Connect(function()
	lookupUser(InputBox.Text)
end)

InputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		lookupUser(InputBox.Text)
	end
end)
