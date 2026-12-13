-- KENJI CONSOLE • KZENHUB.LOG (ĐÃ SỬA FONT & NÚT BẤM)
local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("KenjiConsoleUI") then
	PlayerGui.KenjiConsoleUI:Destroy()
end

local UI_W, UI_H = 280, 240
local TOP_H = 28
local BAR_H = 24
local MAX_ENTRIES = 60

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiConsoleUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0, UI_W, 0, UI_H)
MainWindow.Position = UDim2.new(0.5, -math.floor(UI_W / 2), 0.14, 0)
MainWindow.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.ClipsDescendants = true
MainWindow.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainWindow

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 0, 0)
MainStroke.Transparency = 0.55
MainStroke.Thickness = 1.5
MainStroke.Parent = MainWindow

-- Thanh trên #333344 + 3 chấm + Kzenhub.log
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
TopBar.BackgroundColor3 = Color3.fromRGB(51, 51, 68)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainWindow

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TopBottomCover = Instance.new("Frame")
TopBottomCover.Size = UDim2.new(1, 0, 0.5, 0)
TopBottomCover.Position = UDim2.new(0, 0, 0.5, 0)
TopBottomCover.BackgroundColor3 = Color3.fromRGB(51, 51, 68)
TopBottomCover.BorderSizePixel = 0
TopBottomCover.Parent = TopBar

local function createTrafficDot(hexColor, xPos)
	local dot = Instance.new("TextButton")
	dot.Size = UDim2.new(0, 11, 0, 11)
	dot.Position = UDim2.new(0, xPos, 0.5, -5.5)
	dot.BackgroundColor3 = hexColor
	dot.Text = ""
	dot.BorderSizePixel = 0
	dot.AutoButtonColor = false
	dot.ZIndex = 3
	dot.Parent = TopBar

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = dot
	return dot
end

local RedDot = createTrafficDot(Color3.fromRGB(255, 59, 48), 11)   -- Đóng
local YellowDot = createTrafficDot(Color3.fromRGB(255, 214, 10), 27) -- Thu gọn
local GreenDot = createTrafficDot(Color3.fromRGB(50, 215, 75), 43)  -- Phóng to/thu nhỏ

local TopTitle = Instance.new("TextLabel")
TopTitle.Size = UDim2.new(1, -66, 1, 0)
TopTitle.Position = UDim2.new(0, 60, 0, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = "Kzenhub.log"
TopTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
TopTitle.TextSize = 11
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.ZIndex = 2
TopTitle.Parent = TopBar

-- Kéo thả khung qua TopBar
do
	local dragging = false
	local dragInput, dragStart, startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainWindow.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainWindow.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Thanh điều khiển: ALL + TEST (bắn thử Log/Warn/Error để kiểm tra nhanh)
local ActionBar = Instance.new("Frame")
ActionBar.Name = "ActionBar"
ActionBar.Size = UDim2.new(1, -16, 0, BAR_H)
ActionBar.Position = UDim2.new(0, 8, 0, TOP_H + 4)
ActionBar.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
ActionBar.BorderSizePixel = 0
ActionBar.Parent = MainWindow

local ActionCorner = Instance.new("UICorner")
ActionCorner.CornerRadius = UDim.new(0, 6)
ActionCorner.Parent = ActionBar

local AllBtn = Instance.new("TextButton")
AllBtn.Name = "AllBtn"
AllBtn.Size = UDim2.new(0.66, -3, 1, -4)
AllBtn.Position = UDim2.new(0, 2, 0, 2)
AllBtn.BackgroundColor3 = Color3.fromRGB(75, 75, 100)
AllBtn.Text = "ALL"
AllBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AllBtn.TextSize = 11
AllBtn.Font = Enum.Font.GothamBold
AllBtn.BorderSizePixel = 0
AllBtn.Parent = ActionBar

local AllCorner = Instance.new("UICorner")
AllCorner.CornerRadius = UDim.new(0, 5)
AllCorner.Parent = AllBtn

local TestBtn = Instance.new("TextButton")
TestBtn.Name = "TestBtn"
TestBtn.Size = UDim2.new(0.34, -3, 1, -4)
TestBtn.Position = UDim2.new(0.66, 1, 0, 2)
TestBtn.BackgroundColor3 = Color3.fromRGB(52, 92, 168)
TestBtn.Text = "TEST"
TestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TestBtn.TextSize = 10.5
TestBtn.Font = Enum.Font.GothamBold
TestBtn.BorderSizePixel = 0
TestBtn.Parent = ActionBar

local TestCorner = Instance.new("UICorner")
TestCorner.CornerRadius = UDim.new(0, 5)
TestCorner.Parent = TestBtn

-- Vùng cuộn console
local ScrollContent = Instance.new("ScrollingFrame")
ScrollContent.Name = "ScrollContent"
ScrollContent.Size = UDim2.new(1, -16, 1, -(TOP_H + BAR_H + 12))
ScrollContent.Position = UDim2.new(0, 8, 0, TOP_H + BAR_H + 8)
ScrollContent.BackgroundTransparency = 1
ScrollContent.BorderSizePixel = 0
ScrollContent.ScrollBarThickness = 3
ScrollContent.ScrollBarImageColor3 = Color3.fromRGB(68, 68, 85)
ScrollContent.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollContent.Parent = MainWindow

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 3)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ScrollContent

local minimized = false
local expanded = false
local active = true

RedDot.MouseButton1Click:Connect(function()
	active = false
	ScreenGui:Destroy()
end)

YellowDot.MouseButton1Click:Connect(function()
	minimized = not minimized
	ActionBar.Visible = not minimized
	ScrollContent.Visible = not minimized
	MainWindow.Size = minimized and UDim2.new(0, UI_W, 0, TOP_H) or UDim2.new(0, UI_W, 0, expanded and (UI_H + 64) or UI_H)
end)

GreenDot.MouseButton1Click:Connect(function()
	if minimized then return end
	expanded = not expanded
	MainWindow.Size = UDim2.new(0, UI_W, 0, expanded and (UI_H + 64) or UI_H)
end)

local entries = {}
local seq = 0

local function appendConsoleEntry(prefix, message, color3)
	if not active or not ScreenGui.Parent then return end
	seq += 1

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -4, 0, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.BackgroundTransparency = 1
	lbl.Text = string.format("[%s] %s: %s", os.date("%H:%M:%S"), prefix, tostring(message))
	lbl.TextColor3 = color3
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.LayoutOrder = seq
	lbl.Parent = ScrollContent

	table.insert(entries, lbl)
	if #entries > MAX_ENTRIES then
		local oldest = table.remove(entries, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end

	task.wait()
	ScrollContent.CanvasPosition = Vector2.new(0, math.max(0, ScrollContent.AbsoluteCanvasSize.Y))
end

local function classifyMessageType(msgType)
	if msgType == Enum.MessageType.MessageError then
		return "ERR", Color3.fromRGB(255, 59, 48) -- Đỏ
	elseif msgType == Enum.MessageType.MessageWarning then
		return "WARN", Color3.fromRGB(255, 214, 10) -- Vàng
	else
		return "LOG", Color3.fromRGB(255, 255, 255) -- Trắng
	end
end

AllBtn.MouseButton1Click:Connect(function()
	task.wait()
	ScrollContent.CanvasPosition = Vector2.new(0, math.max(0, ScrollContent.AbsoluteCanvasSize.Y))
end)

TestBtn.MouseButton1Click:Connect(function()
	print("Kzenhub log test ok")
	warn("Kzenhub warning test")
	task.spawn(function()
		error("Kzenhub error test")
	end)
end)

-- Nạp lịch sử log có sẵn
pcall(function()
	local history = LogService:GetLogHistory()
	if type(history) == "table" then
		local startIdx = math.max(1, #history - 10)
		for i = startIdx, #history do
			local rec = history[i]
			if rec and rec.message then
				local pfx, col = classifyMessageType(rec.messageType)
				appendConsoleEntry(pfx, rec.message, col)
			end
		end
	end
end)

-- Dòng khởi tạo rõ ràng để thấy ngay console đã hoạt động
appendConsoleEntry("LOG", "Kzenhub.log ready", Color3.fromRGB(255, 255, 255))

-- Lắng nghe Logs / Warning / Errors mới
local logConn
logConn = LogService.MessageOut:Connect(function(message, messageType)
	if not active or not ScreenGui.Parent then
		if logConn then
			logConn:Disconnect()
		end
		return
	end
	local pfx, col = classifyMessageType(messageType)
	appendConsoleEntry(pfx, message, col)
end)
