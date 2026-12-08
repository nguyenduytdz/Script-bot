local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local HttpService = cloneref(game:GetService("HttpService"))
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- CẤU HÌNH THÔNG TIN MẶC ĐỊNH
-- ==========================================
local ChatEndpointURL = "https://wandering-sea-74a9.ngonguyenduy414.workers.dev"

local CustomHubScripts = {
	{
		name = "HOP SEVER (NGUYENDUYTDZ)",
		desc = "Đổi server nhanh từ GitHub",
		type = "url",
		url = "https://raw.githubusercontent.com/nguyenduytdz/Script-bot/main/Hop%20Sever.lua",
	},
	{
		name = "ANTI AFK PRO",
		desc = "Chống văng khi treo máy",
		type = "code",
		run = function()
			local vu = game:GetService("VirtualUser")
			LocalPlayer.Idled:Connect(function()
				vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				task.wait(1)
				vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			end)
		end,
	},
	{
		name = "TỐC ĐỘ & NHẢY CAO",
		desc = "WalkSpeed 32 / JumpPower 75",
		type = "code",
		run = function()
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = 32
				hum.UseJumpPower = true
				hum.JumpPower = 75
			end
		end,
	},
	{
		name = "REJOIN SEVER HIỆN TẠI",
		desc = "Vào lại nhanh server này",
		type = "code",
		run = function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end,
	},
}

-- ==========================================
-- TẢI WINDUI
-- ==========================================
local WindUI

do
	local ok, result = pcall(function()
		return require("./src/Init")
	end)

	if ok then
		WindUI = result
	else
		if cloneref(RunService):IsStudio() then
			WindUI = require(cloneref(ReplicatedStorage:WaitForChild("WindUI"):WaitForChild("Init")))
		else
			WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
		end
	end
end

-- ==========================================
-- BIẾN TRẠNG THÁI & TIỆN ÍCH CHUNG
-- ==========================================
local FONT_HEAVY = Enum.Font.GothamBlack
local FONT_BOLD = Enum.Font.GothamBold

local httpRequest = (syn and syn.request)
	or (http and http.request)
	or http_request
	or (fluxus and fluxus.request)
	or (krnl and krnl.request)
	or request

local isRunning = true
local startTime = tick()
local scriptOnlineCount = 1

local uiParent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local clickSound = Instance.new("Sound")
clickSound.Name = "KenjiClickSound"
clickSound.SoundId = "rbxassetid://6895079853"
clickSound.Volume = 0.8
clickSound.RollOffMode = Enum.RollOffMode.Linear
clickSound.Parent = uiParent

local function playClickSound(pitch)
	pcall(function()
		clickSound.TimePosition = 0
		clickSound.PlaybackSpeed = pitch or 1.0
		clickSound:Play()
	end)
end

local function getVnShortTime()
	local vnTimeTable = os.date("!*t", os.time() + 25200)
	return string.format("%02d:%02d", vnTimeTable.hour, vnTimeTable.min)
end

local function getVnBlinkingClock()
	local vnTimeTable = os.date("!*t", os.time() + 25200)
	local sep = (vnTimeTable.sec % 2 == 0) and ":" or " "
	return string.format("%02d%s%02d", vnTimeTable.hour, sep, vnTimeTable.min)
end

local cachedGameName = "Roblox Game"
pcall(function()
	cachedGameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

-- ==========================================
-- CỬA SỔ WINDUI CHÍNH (KENJI)
-- ==========================================
local Window = WindUI:CreateWindow({
	Title = "KENJI",
	Folder = "kenji_hub_ui",
	Icon = "solar:folder-2-bold-duotone",
	NewElements = true,
	HideSearchBar = false,
	OpenButton = {
		Title = "Open KENJI",
		CornerRadius = UDim.new(1, 0),
		StrokeThickness = 3,
		Enabled = true,
		Draggable = true,
		OnlyMobile = false,
		Scale = 0.5,
		Color = ColorSequence.new(
			Color3.fromHex("#30FF6A"),
			Color3.fromHex("#e7ff2f")
		),
	},
	Topbar = {
		Height = 44,
		ButtonsType = "Mac",
	},
})

do
	Window:Tag({
		Title = "KENJI",
		Icon = "flame",
		Color = Color3.fromHex("#1c1c1c"),
		Border = true,
	})
end

local Purple = Color3.fromHex("#7775F2")
local Yellow = Color3.fromHex("#ECA201")
local Green = Color3.fromHex("#10C550")
local Grey = Color3.fromHex("#83889E")
local Blue = Color3.fromHex("#257AF7")
local Red = Color3.fromHex("#EF4F1D")

local function notifyHub(title, content, duration)
	pcall(function()
		WindUI:Notify({
			Title = tostring(title or "KENJI"),
			Content = tostring(content or ""),
			Duration = duration or 3,
		})
	end)
end

-- ==========================================
-- OVERLAY NỔI: DYNAMIC ISLAND SÁT TRÊN, GHI CHÚ & ICON CHAT RIÊNG
-- ==========================================
local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "KenjiOverlayGui"
OverlayGui.ResetOnSpawn = false
OverlayGui.DisplayOrder = 999
OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
OverlayGui.Parent = uiParent

-- Ghi chú nổi trên màn hình
local DisplayContainer = Instance.new("Frame")
DisplayContainer.Name = "ScreenNoteDisplay"
DisplayContainer.Size = UDim2.new(0, 260, 0, 44)
DisplayContainer.Position = UDim2.new(0.5, -130, 0.14, 0)
DisplayContainer.BackgroundTransparency = 1
DisplayContainer.Active = true
DisplayContainer.Visible = false
DisplayContainer.ZIndex = 110
DisplayContainer.Parent = OverlayGui

local DisplayLabel = Instance.new("TextLabel")
DisplayLabel.Name = "NoteText"
DisplayLabel.Size = UDim2.new(1, 0, 1, 0)
DisplayLabel.BackgroundTransparency = 1
DisplayLabel.Text = "Ghi chú của bạn..."
DisplayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
DisplayLabel.TextSize = 20
DisplayLabel.Font = FONT_HEAVY
DisplayLabel.TextWrapped = true
DisplayLabel.RichText = true
DisplayLabel.ZIndex = 111
DisplayLabel.Parent = DisplayContainer

local TextStroke = Instance.new("UIStroke")
TextStroke.Thickness = 2.5
TextStroke.Color = Color3.fromRGB(0, 0, 0)
TextStroke.Parent = DisplayLabel

do
	local isDragging = false
	local activeInput = nil
	local dragOrigin = Vector2.zero
	local frameOrigin = UDim2.new()
	DisplayLabel.Active = true
	DisplayLabel.InputBegan:Connect(function(input)
		if isDragging then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDragging = true
			activeInput = input
			dragOrigin = input.Position
			frameOrigin = DisplayContainer.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and input == activeInput then
					isDragging = false
					activeInput = nil
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not isDragging or input ~= activeInput then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragOrigin
			DisplayContainer.Position = UDim2.new(
				frameOrigin.X.Scale,
				frameOrigin.X.Offset + delta.X,
				frameOrigin.Y.Scale,
				frameOrigin.Y.Offset + delta.Y
			)
		end
	end)
end

-- Dynamic Island giờ VN cố định sát mép trên cùng
local DynamicIsland = Instance.new("Frame")
DynamicIsland.Name = "DynamicIslandClock"
DynamicIsland.AnchorPoint = Vector2.new(0.5, 0)
DynamicIsland.Position = UDim2.new(0.5, 0, 0, 0)
DynamicIsland.Size = UDim2.new(0, 152, 0, 32)
DynamicIsland.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DynamicIsland.BorderSizePixel = 0
DynamicIsland.Active = false
DynamicIsland.Visible = true
DynamicIsland.ZIndex = 120
DynamicIsland.Parent = OverlayGui
Instance.new("UICorner", DynamicIsland).CornerRadius = UDim.new(0, 16)
local IslandStroke = Instance.new("UIStroke")
IslandStroke.Color = Color3.fromRGB(255, 220, 50)
IslandStroke.Transparency = 0.55
IslandStroke.Thickness = 1.2
IslandStroke.Parent = DynamicIsland

local IslandVnClockLabel = Instance.new("TextLabel")
IslandVnClockLabel.Size = UDim2.new(1, -18, 1, 0)
IslandVnClockLabel.Position = UDim2.new(0, 9, 0, 0)
IslandVnClockLabel.BackgroundTransparency = 1
IslandVnClockLabel.Text = "00:00"
IslandVnClockLabel.TextColor3 = Color3.fromRGB(255, 220, 50)
IslandVnClockLabel.TextSize = 19
IslandVnClockLabel.Font = FONT_HEAVY
IslandVnClockLabel.TextXAlignment = Enum.TextXAlignment.Right
IslandVnClockLabel.TextYAlignment = Enum.TextYAlignment.Center
IslandVnClockLabel.ZIndex = 121
IslandVnClockLabel.Parent = DynamicIsland

-- ==========================================
-- ICON CHAT RIÊNG & CỬA SỔ CHAT XUYÊN SERVER
-- ==========================================
local ChatIconBtn = Instance.new("TextButton")
ChatIconBtn.Name = "ChatFloatingIcon"
ChatIconBtn.Position = UDim2.new(0.03, 0, 0.16, 0)
ChatIconBtn.Size = UDim2.fromOffset(42, 42)
ChatIconBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
ChatIconBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatIconBtn.TextSize = 18
ChatIconBtn.Font = FONT_HEAVY
ChatIconBtn.Text = "💬"
ChatIconBtn.Active = true
ChatIconBtn.Draggable = true
ChatIconBtn.ZIndex = 105
ChatIconBtn.Parent = OverlayGui
Instance.new("UICorner", ChatIconBtn).CornerRadius = UDim.new(1, 0)

local ChatAppFrame = Instance.new("Frame")
ChatAppFrame.Name = "MessagingAppWindow"
ChatAppFrame.Size = UDim2.new(0, 272, 0, 344)
ChatAppFrame.Position = UDim2.new(0.5, -136, 0.18, 0)
ChatAppFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
ChatAppFrame.BorderSizePixel = 0
ChatAppFrame.Active = true
ChatAppFrame.Draggable = true
ChatAppFrame.Visible = false
ChatAppFrame.ZIndex = 108
ChatAppFrame.Parent = OverlayGui
Instance.new("UICorner", ChatAppFrame).CornerRadius = UDim.new(0, 18)

local ChatHeader = Instance.new("Frame")
ChatHeader.Size = UDim2.new(1, 0, 0, 44)
ChatHeader.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
ChatHeader.BorderSizePixel = 0
ChatHeader.ZIndex = 109
ChatHeader.Parent = ChatAppFrame
Instance.new("UICorner", ChatHeader).CornerRadius = UDim.new(0, 18)

local ChatTitleLbl = Instance.new("TextLabel")
ChatTitleLbl.Size = UDim2.new(1, -76, 0, 20)
ChatTitleLbl.Position = UDim2.new(0, 12, 0, 4)
ChatTitleLbl.BackgroundTransparency = 1
ChatTitleLbl.Text = "💬 CHAT XUYÊN SERVER"
ChatTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatTitleLbl.TextSize = 11
ChatTitleLbl.Font = FONT_HEAVY
ChatTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
ChatTitleLbl.ZIndex = 110
ChatTitleLbl.Parent = ChatHeader

local ChatOnlineLbl = Instance.new("TextLabel")
ChatOnlineLbl.Size = UDim2.new(1, -76, 0, 15)
ChatOnlineLbl.Position = UDim2.new(0, 12, 0, 24)
ChatOnlineLbl.BackgroundTransparency = 1
ChatOnlineLbl.Text = "🟢 1ng"
ChatOnlineLbl.TextColor3 = Color3.fromRGB(68, 224, 125)
ChatOnlineLbl.TextSize = 9
ChatOnlineLbl.Font = FONT_HEAVY
ChatOnlineLbl.TextXAlignment = Enum.TextXAlignment.Left
ChatOnlineLbl.ZIndex = 110
ChatOnlineLbl.Parent = ChatHeader

local ChatCloseBtn = Instance.new("TextButton")
ChatCloseBtn.Size = UDim2.new(0, 26, 0, 26)
ChatCloseBtn.Position = UDim2.new(1, -36, 0.5, -13)
ChatCloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 75)
ChatCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatCloseBtn.Text = "✕"
ChatCloseBtn.TextSize = 11
ChatCloseBtn.Font = FONT_HEAVY
ChatCloseBtn.ZIndex = 111
ChatCloseBtn.Parent = ChatHeader
Instance.new("UICorner", ChatCloseBtn).CornerRadius = UDim.new(1, 0)

local ChatScroll = Instance.new("ScrollingFrame")
ChatScroll.Size = UDim2.new(1, -12, 1, -90)
ChatScroll.Position = UDim2.new(0, 6, 0, 48)
ChatScroll.BackgroundColor3 = Color3.fromRGB(19, 22, 31)
ChatScroll.BorderSizePixel = 0
ChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatScroll.ScrollBarThickness = 3
ChatScroll.ZIndex = 109
ChatScroll.Parent = ChatAppFrame
Instance.new("UICorner", ChatScroll).CornerRadius = UDim.new(0, 12)

local ChatScrollLayout = Instance.new("UIListLayout")
ChatScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
ChatScrollLayout.Padding = UDim.new(0, 8)
ChatScrollLayout.Parent = ChatScroll

local ChatInputBar = Instance.new("Frame")
ChatInputBar.Size = UDim2.new(1, -12, 0, 36)
ChatInputBar.Position = UDim2.new(0, 6, 1, -40)
ChatInputBar.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
ChatInputBar.BorderSizePixel = 0
ChatInputBar.ZIndex = 109
ChatInputBar.Parent = ChatAppFrame
Instance.new("UICorner", ChatInputBar).CornerRadius = UDim.new(0, 14)

local ChatInputBox = Instance.new("TextBox")
ChatInputBox.Size = UDim2.new(1, -58, 1, -4)
ChatInputBox.Position = UDim2.new(0, 8, 0, 2)
ChatInputBox.BackgroundTransparency = 1
ChatInputBox.Text = ""
ChatInputBox.PlaceholderText = "Nhắn tin..."
ChatInputBox.PlaceholderColor3 = Color3.fromRGB(160, 170, 195)
ChatInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatInputBox.TextSize = 10
ChatInputBox.Font = FONT_HEAVY
ChatInputBox.TextXAlignment = Enum.TextXAlignment.Left
ChatInputBox.ClearTextOnFocus = false
ChatInputBox.ZIndex = 110
ChatInputBox.Parent = ChatInputBar

local ChatSendBtn = Instance.new("TextButton")
ChatSendBtn.Size = UDim2.new(0, 46, 0, 26)
ChatSendBtn.Position = UDim2.new(1, -50, 0.5, -13)
ChatSendBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
ChatSendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatSendBtn.Text = "Gửi"
ChatSendBtn.TextSize = 10
ChatSendBtn.Font = FONT_HEAVY
ChatSendBtn.ZIndex = 111
ChatSendBtn.Parent = ChatInputBar
Instance.new("UICorner", ChatSendBtn).CornerRadius = UDim.new(0, 10)

local chatOrderCounter = 0
local seenMsgIds = {}

local function getNormalizedEndpointUrl()
	local rawUrl = tostring(ChatEndpointURL or ""):gsub("^%s+", ""):gsub("%s+$", "")
	return (rawUrl:gsub("/+$", ""))
end

local function refreshOnlineCountText()
	local count = math.max(1, tonumber(scriptOnlineCount) or 1)
	ChatOnlineLbl.Text = string.format("🟢 %dng", count)
end

local function sendChatViaHttp(payloadTable)
	local endpoint = getNormalizedEndpointUrl()
	if endpoint == "" or not httpRequest then return nil end
	local ok, res = pcall(function()
		return httpRequest({
			Url = endpoint,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payloadTable),
		})
	end)
	if ok and type(res) == "table" then
		if type(res.Body) == "string" and res.Body ~= "" then
			local dOk, decoded = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
			if dOk and type(decoded) == "table" and tonumber(decoded.onlineCount) then
				scriptOnlineCount = math.max(1, tonumber(decoded.onlineCount))
				refreshOnlineCountText()
			end
		end
		local code = tonumber(res.StatusCode or res.Status or 200) or 200
		return code >= 200 and code < 300
	end
	return false
end

local function pollChatViaHttp()
	local endpoint = getNormalizedEndpointUrl()
	if endpoint == "" or not httpRequest then return nil end
	local ok, res = pcall(function()
		return httpRequest({
			Url = endpoint,
			Method = "GET",
			Headers = { ["Accept"] = "application/json" },
		})
	end)
	if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
		local dOk, decoded = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if dOk and type(decoded) == "table" then
			if tonumber(decoded.onlineCount) then
				scriptOnlineCount = math.max(1, tonumber(decoded.onlineCount))
				refreshOnlineCountText()
			end
			return decoded
		end
	end
	return nil
end

local function renderChatMessage(msgData, shouldNotifySound)
	local msgId = tostring(msgData.msgId or HttpService:GenerateGUID(false))
	if seenMsgIds[msgId] then return end
	seenMsgIds[msgId] = true

	local isOutgoing = (tonumber(msgData.userId) == LocalPlayer.UserId) or (msgData.isLocalSelf == true)
	chatOrderCounter = chatOrderCounter + 1

	local row = Instance.new("Frame")
	row.Name = "MsgRow_" .. msgId
	row.LayoutOrder = chatOrderCounter
	row.Size = UDim2.new(1, -4, 0, 46)
	row.BackgroundTransparency = 1
	row.ZIndex = 110
	row.Parent = ChatScroll

	local bubbleWidth = 196
	local bubble = Instance.new("Frame")
	bubble.Size = UDim2.new(0, bubbleWidth, 0, 40)
	bubble.Position = UDim2.new(isOutgoing and 1 or 0, isOutgoing and -bubbleWidth or 4, 0, 0)
	bubble.BackgroundColor3 = isOutgoing and Color3.fromRGB(24, 118, 242) or Color3.fromRGB(38, 42, 60)
	bubble.BorderSizePixel = 0
	bubble.ZIndex = 111
	bubble.Parent = row
	Instance.new("UICorner", bubble).CornerRadius = UDim.new(0, 12)

	local metaLbl = Instance.new("TextLabel")
	metaLbl.Size = UDim2.new(1, -12, 0, 13)
	metaLbl.Position = UDim2.new(0, 6, 0, 3)
	metaLbl.BackgroundTransparency = 1
	metaLbl.TextColor3 = isOutgoing and Color3.fromRGB(215, 238, 255) or Color3.fromRGB(165, 210, 255)
	metaLbl.TextSize = 8
	metaLbl.Font = FONT_HEAVY
	metaLbl.TextXAlignment = isOutgoing and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
	metaLbl.Text = string.format("%s • %s", tostring(msgData.senderName or "Người chơi"), tostring(msgData.timeStr or getVnShortTime()))
	metaLbl.ZIndex = 112
	metaLbl.Parent = bubble

	local bodyLbl = Instance.new("TextLabel")
	bodyLbl.Size = UDim2.new(1, -12, 0, 20)
	bodyLbl.Position = UDim2.new(0, 6, 0, 16)
	bodyLbl.BackgroundTransparency = 1
	bodyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	bodyLbl.TextSize = 10
	bodyLbl.Font = FONT_HEAVY
	bodyLbl.TextWrapped = true
	bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
	bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
	bodyLbl.Text = tostring(msgData.text or "")
	bodyLbl.ZIndex = 112
	bodyLbl.Parent = bubble

	if shouldNotifySound and not isOutgoing then
		playClickSound(1.25)
	end

	task.defer(function()
		local textH = math.max(18, bodyLbl.TextBounds.Y + 4)
		bodyLbl.Size = UDim2.new(1, -12, 0, textH)
		local bubbleH = 16 + textH + 6
		bubble.Size = UDim2.new(0, bubbleWidth, 0, bubbleH)
		row.Size = UDim2.new(1, -4, 0, bubbleH + 4)
		ChatScroll.CanvasSize = UDim2.new(0, 0, 0, ChatScrollLayout.AbsoluteContentSize.Y + 12)
		ChatScroll.CanvasPosition = Vector2.new(0, math.max(0, ChatScroll.CanvasSize.Y.Offset - ChatScroll.AbsoluteSize.Y))
	end)
end

local function sendChatMessage()
	local msg = tostring(ChatInputBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" then return end
	ChatInputBox.Text = ""

	local msgPayload = {
		msgId = HttpService:GenerateGUID(false),
		userId = LocalPlayer.UserId,
		senderName = LocalPlayer.DisplayName,
		text = msg,
		timeStr = getVnShortTime(),
	}
	renderChatMessage(msgPayload, false)

	if getNormalizedEndpointUrl() ~= "" then
		task.spawn(function()
			sendChatViaHttp({
				packetId = "c_" .. msgPayload.msgId,
				kind = "chat",
				fromUserId = LocalPlayer.UserId,
				senderName = LocalPlayer.DisplayName,
				sentAt = os.time(),
				msgData = msgPayload,
			})
		end)
	end
end

ChatSendBtn.MouseButton1Click:Connect(function() playClickSound(1.1); sendChatMessage() end)
ChatInputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then playClickSound(1.1); sendChatMessage() end
end)
ChatIconBtn.MouseButton1Click:Connect(function()
	playClickSound(1.05)
	ChatAppFrame.Visible = not ChatAppFrame.Visible
	refreshOnlineCountText()
end)
ChatCloseBtn.MouseButton1Click:Connect(function()
	playClickSound(1.0)
	ChatAppFrame.Visible = false
end)

local processedPacketIds = {}
local function handleIncomingPacket(payload)
	if type(payload) ~= "table" then return end
	if payload.kind == "presence" then return end
	if payload.packetId then
		if processedPacketIds[payload.packetId] then return end
		processedPacketIds[payload.packetId] = true
	end
	if payload.kind == "chat" and type(payload.msgData) == "table" then
		renderChatMessage(payload.msgData, true)
	end
end

task.spawn(function()
	while isRunning do
		if getNormalizedEndpointUrl() ~= "" then
			sendChatViaHttp({
				kind = "heartbeat",
				userId = LocalPlayer.UserId,
				senderName = LocalPlayer.DisplayName,
			})
		end
		task.wait(12)
	end
end)

task.spawn(function()
	while isRunning do
		refreshOnlineCountText()
		if getNormalizedEndpointUrl() ~= "" then
			local data = pollChatViaHttp()
			if type(data) == "table" then
				local items = data.events or data.messages or data
				if type(items) == "table" then
					for _, pkt in ipairs(items) do
						handleIncomingPacket(pkt)
					end
				end
			end
		end
		task.wait(2.5)
	end
end)

renderChatMessage({
	msgId = "welcome_1",
	userId = 1,
	senderName = "KENJI",
	text = "Chat xuyên server sẵn sàng (🟢 xng).",
	timeStr = getVnShortTime(),
}, false)

-- ==========================================
-- TÌM KHUNG WINDUI & KÉO NHẠY MỌI CHỖ (TRÊN LẪN DƯỚI)
-- ==========================================
local function findWindUiWindowFrame()
	local bestFrame = nil
	local bestArea = 0
	for _, g in ipairs(uiParent:GetChildren()) do
		if g ~= OverlayGui and g:IsA("ScreenGui") and g.Enabled ~= false then
			for _, d in ipairs(g:GetDescendants()) do
				if d:IsA("Frame") and d.Visible and d.AbsoluteSize.X >= 340 and d.AbsoluteSize.Y >= 220 then
					local area = d.AbsoluteSize.X * d.AbsoluteSize.Y
					if area > bestArea then
						bestArea = area
						bestFrame = d
					end
				end
			end
		end
	end
	return bestFrame
end

local function isTopObjectInteractive(pos)
	local ok, objs = pcall(function()
		return uiParent:GetGuiObjectsAtPosition(pos.X, pos.Y)
	end)
	if not ok or type(objs) ~= "table" or #objs == 0 then return false end
	local topObj = objs[1]
	if topObj:IsA("TextBox") or topObj:IsA("TextButton") or topObj:IsA("ImageButton") then
		return true
	end
	return false
end

local activeMenuDragFrame = nil
local menuDragging = false
local menuDragInput = nil
local menuDragStartPos = Vector2.zero
local menuFrameOrigin = UDim2.new()

UserInputService.InputBegan:Connect(function(input)
	if menuDragging then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		local winFrame = findWindUiWindowFrame()
		if not winFrame then return end
		local p = input.Position
		local ap = winFrame.AbsolutePosition
		local asz = winFrame.AbsoluteSize
		if p.X >= ap.X and p.X <= ap.X + asz.X and p.Y >= ap.Y and p.Y <= ap.Y + asz.Y then
			if isTopObjectInteractive(p) then
				return
			end
			activeMenuDragFrame = winFrame
			menuDragging = true
			menuDragInput = input
			menuDragStartPos = p
			menuFrameOrigin = winFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and input == menuDragInput then
					menuDragging = false
					menuDragInput = nil
				end
			end)
		end
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not menuDragging or input ~= menuDragInput or not activeMenuDragFrame then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - menuDragStartPos
		activeMenuDragFrame.Position = UDim2.new(
			menuFrameOrigin.X.Scale,
			menuFrameOrigin.X.Offset + delta.X,
			menuFrameOrigin.Y.Scale,
			menuFrameOrigin.Y.Offset + delta.Y
		)
	end
end)

-- ==========================================
-- Ô HỒ SƠ GÓC DƯỚI BÊN TRÁI (AVATAR TRÒN + TÊN CHÍNH + @USERNAME)
-- ==========================================
local LeftProfileCard = Instance.new("Frame")
LeftProfileCard.Name = "KenjiLeftProfileCard"
LeftProfileCard.Size = UDim2.fromOffset(180, 44)
LeftProfileCard.Position = UDim2.new(0.5, -240, 0.5, 175)
LeftProfileCard.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
LeftProfileCard.BackgroundTransparency = 0.08
LeftProfileCard.BorderSizePixel = 0
LeftProfileCard.Visible = true
LeftProfileCard.ZIndex = 115
LeftProfileCard.Parent = OverlayGui
Instance.new("UICorner", LeftProfileCard).CornerRadius = UDim.new(0, 10)
local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = Color3.fromRGB(115, 115, 140)
ProfileStroke.Thickness = 1
ProfileStroke.Parent = LeftProfileCard

local AvatarCircle = Instance.new("ImageLabel")
AvatarCircle.Name = "AvatarCircle"
AvatarCircle.Size = UDim2.fromOffset(32, 32)
AvatarCircle.Position = UDim2.new(0, 6, 0.5, -16)
AvatarCircle.BackgroundColor3 = Color3.fromRGB(38, 42, 56)
AvatarCircle.BorderSizePixel = 0
AvatarCircle.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&width=150&height=150", LocalPlayer.UserId)
AvatarCircle.ZIndex = 116
AvatarCircle.Parent = LeftProfileCard
Instance.new("UICorner", AvatarCircle).CornerRadius = UDim.new(1, 0)

local DisplayNameLbl = Instance.new("TextLabel")
DisplayNameLbl.Name = "DisplayNameLbl"
DisplayNameLbl.Size = UDim2.new(1, -46, 0, 16)
DisplayNameLbl.Position = UDim2.new(0, 44, 0, 5)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Text = tostring(LocalPlayer.DisplayName or LocalPlayer.Name)
DisplayNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
DisplayNameLbl.TextSize = 11
DisplayNameLbl.Font = FONT_HEAVY
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLbl.ZIndex = 116
DisplayNameLbl.Parent = LeftProfileCard

local AtUsernameLbl = Instance.new("TextLabel")
AtUsernameLbl.Name = "AtUsernameLbl"
AtUsernameLbl.Size = UDim2.new(1, -46, 0, 14)
AtUsernameLbl.Position = UDim2.new(0, 44, 0, 22)
AtUsernameLbl.BackgroundTransparency = 1
AtUsernameLbl.Text = "@" .. tostring(LocalPlayer.Name)
AtUsernameLbl.TextColor3 = Color3.fromRGB(165, 175, 195)
AtUsernameLbl.TextSize = 9
AtUsernameLbl.Font = FONT_BOLD
AtUsernameLbl.TextXAlignment = Enum.TextXAlignment.Left
AtUsernameLbl.TextTruncate = Enum.TextTruncate.AtEnd
AtUsernameLbl.ZIndex = 116
AtUsernameLbl.Parent = LeftProfileCard

-- ==========================================
-- TAB HOME
-- ==========================================
local TabHome = Window:Tab({
	Title = "Home",
	Icon = "solar:home-2-bold",
	IconColor = Grey,
	IconShape = "Square",
	Border = true,
})

local HomeStatsPara = TabHome:Paragraph({
	Title = "Tổng quan hệ thống",
	Desc = "Đang tải thông tin server...",
})

local currentJobInput = tostring(game.JobId ~= "" and game.JobId or "Studio / Local")
TabHome:Input({
	Title = "JobId Server Hiện Tại",
	Value = currentJobInput,
	Placeholder = "JobId...",
	Callback = function(v)
		currentJobInput = tostring(v or "")
	end,
})

local function copyJobToClipboard()
	local curId = tostring(game.JobId ~= "" and game.JobId or "Studio / Local")
	local copied = false
	if setclipboard then
		pcall(function() setclipboard(curId); copied = true end)
	elseif toclipboard then
		pcall(function() toclipboard(curId); copied = true end)
	end
	notifyHub("JobId", copied and ("Đã copy: " .. curId:sub(1, 18)) or ("JobId: " .. curId:sub(1, 18)), 3)
end

TabHome:Button({
	Title = "Copy JobId Server Hiện Tại",
	Icon = "copy",
	Callback = function()
		playClickSound(1.05)
		copyJobToClipboard()
	end,
})

-- ==========================================
-- TAB HOP SEVER (ẨN HẾT TỚI KHI ẤN v; CHỌN XONG THU LẠI & HIỆN JOBID + NÚT TÌM/JOIN + DANH SÁCH + JOIN)
-- ==========================================
local TabHop = Window:Tab({
	Title = "Hop Sever",
	Icon = "solar:square-transfer-horizontal-bold",
	IconColor = Blue,
	IconShape = "Square",
	Border = true,
})

local isHopping = false
local lastHopTag = "SEVER"
local isHopDropdownOpen = false
local hasChosenHopMode = false
local selectedHopMode = "one_player"
local selectedHopLabel = "Tìm sever 1 người"
local targetJobIdText = ""

local HopToggleBtn
local ModeOneBtn
local ModePingBtn
local ModeOldBtn
local JobPasteInput
local FindOrJoinSelectedBtn
local ServerListPara
local JoinFirstServerBtn

local function setElementVisible(elem, vis)
	if not elem then return end
	local mainFrame = elem.UIElements and elem.UIElements.Main
	if mainFrame and mainFrame:IsA("GuiObject") then
		mainFrame.Visible = vis
		if not vis then
			mainFrame.Size = UDim2.new(1, 0, 0, 0)
		else
			mainFrame.Size = UDim2.new(1, 0, 0, mainFrame.Size.Y.Offset > 0 and mainFrame.Size.Y.Offset or 42)
		end
	end
end

local function syncHopVisibility()
	if HopToggleBtn then
		HopToggleBtn:SetTitle(isHopDropdownOpen and "Tìm sever  [v]" or "Tìm sever  [^]")
	end

	-- 3 lựa chọn chỉ hiện khi bấm [v]
	setElementVisible(ModeOneBtn, isHopDropdownOpen)
	setElementVisible(ModePingBtn, isHopDropdownOpen)
	setElementVisible(ModeOldBtn, isHopDropdownOpen)

	-- Sau khi chọn 1 cái và thu lại thì mới hiện ô dán job, nút tìm/join, danh sách sever và nút Join
	local showAfterPick = (not isHopDropdownOpen) and hasChosenHopMode
	setElementVisible(JobPasteInput, showAfterPick)
	setElementVisible(FindOrJoinSelectedBtn, showAfterPick)
	setElementVisible(ServerListPara, showAfterPick)
	setElementVisible(JoinFirstServerBtn, showAfterPick)
end

local function rawHttpGet(url)
	if httpRequest then
		local ok, res = pcall(function()
			return httpRequest({
				Url = url,
				Method = "GET",
				Headers = { ["Accept"] = "application/json", ["User-Agent"] = "Mozilla/5.0" },
			})
		end)
		if ok and type(res) == "table" then
			local statusCode = tonumber(res.StatusCode or res.Status or 0) or 0
			local body = tostring(res.Body or "")
			if body ~= "" then return body, statusCode end
			return nil, "HTTP " .. tostring(statusCode)
		end
	end
	if RunService:IsStudio() then
		local gOk, gBody = pcall(function() return HttpService:GetAsync(url, false) end)
		if gOk and type(gBody) == "string" and gBody ~= "" then return gBody, 200 end
	end
	return nil, "EXECUTOR CHẶN REQUEST"
end

local function fetchPublicServers(maxPages, sortOrder)
	local allServers = {}
	local cursor = ""
	local pages = 0
	local order = sortOrder or "Asc"
	while pages < (maxPages or 3) do
		pages = pages + 1
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s",
			game.PlaceId,
			order,
			cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
		)
		local body, codeOrErr = rawHttpGet(url)
		if not body then
			if #allServers > 0 then break end
			return nil, "LỖI KẾT NỐI (" .. tostring(codeOrErr) .. ")"
		end
		local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
		if not dOk or type(decoded) ~= "table" then
			if #allServers > 0 then break end
			return nil, "BỊ CHẶN / KHÔNG PHẢI JSON"
		end
		if type(decoded.errors) == "table" and #decoded.errors > 0 then
			local errItem = decoded.errors[1]
			if #allServers > 0 then break end
			return nil, string.format("ROBLOX ERR %s: %s", tostring(errItem and errItem.code or "?"), tostring(errItem and errItem.message or "API ERROR"))
		end
		if type(decoded.data) == "table" then
			for _, srv in ipairs(decoded.data) do
				if type(srv) == "table" and srv.id and tostring(srv.id) ~= tostring(game.JobId) then
					table.insert(allServers, srv)
				end
			end
		end
		if type(decoded.nextPageCursor) == "string" and decoded.nextPageCursor ~= "" then
			cursor = decoded.nextPageCursor
			task.wait(0.25)
		else
			break
		end
	end
	return allServers, nil
end

local function teleportToJob(jobId, labelHint)
	local cleanId = tostring(jobId or ""):gsub("^%s+", ""):gsub("%s+$", "")
	lastHopTag = string.upper(labelHint or "JOBID")
	local function tryStandardTeleport()
		if ServerListPara then ServerListPara:SetDesc("Đang đổi server tự động...") end
		local ok1, err1 = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		if ok1 then return true end
		local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId) end)
		if ok2 then return true end
		if ServerListPara then ServerListPara:SetDesc("Không thể teleport: " .. tostring(err2 or err1)) end
		return false
	end
	if cleanId == "" then tryStandardTeleport(); return end
	if ServerListPara then ServerListPara:SetDesc("Đang Join " .. lastHopTag .. "...") end
	local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, cleanId, LocalPlayer) end)
	if not ok then
		if ServerListPara then ServerListPara:SetDesc("Lỗi JobId (" .. tostring(err):sub(1, 20) .. ") -> Đổi server...") end
		task.wait(0.35)
		tryStandardTeleport()
	end
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if player == LocalPlayer and ServerListPara then
		ServerListPara:SetDesc(string.format(
			"%s FAIL (%s): %s",
			tostring(lastHopTag),
			tostring(teleportResult and teleportResult.Name or teleportResult),
			tostring(errorMessage or "Không rõ")
		))
	end
end)

local function scanServersForMode(mode, labelText)
	if isHopping then return end
	isHopping = true
	selectedHopMode = mode
	selectedHopLabel = labelText
	if ServerListPara then ServerListPara:SetDesc("Đang quét " .. labelText .. "...") end
	task.spawn(function()
		local sortOrder = (mode == "old_server") and "Desc" or "Asc"
		local servers, err = fetchPublicServers(3, sortOrder)
		if not servers then
			if ServerListPara then ServerListPara:SetDesc("Lỗi: " .. tostring(err)) end
			isHopping = false
			return
		end
		if #servers == 0 then
			if ServerListPara then ServerListPara:SetDesc("Không có server công khai khác") end
			isHopping = false
			return
		end
		local list = {}
		if mode == "one_player" then
			table.sort(servers, function(a, b) return (tonumber(a.playing) or 999999) < (tonumber(b.playing) or 999999) end)
			for i = 1, math.min(8, #servers) do table.insert(list, servers[i]) end
		elseif mode == "low_ping" then
			for _, srv in ipairs(servers) do
				if srv.ping ~= nil then table.insert(list, srv) end
			end
			table.sort(list, function(a, b) return (tonumber(a.ping) or 999999) < (tonumber(b.ping) or 999999) end)
			local top8 = {}
			for i = 1, math.min(8, #list) do table.insert(top8, list[i]) end
			list = top8
		else
			for i = 1, math.min(8, #servers) do table.insert(list, servers[i]) end
		end

		if #list > 0 then
			targetJobIdText = tostring(list[1].id)
			if JobPasteInput and JobPasteInput.Set then
				pcall(function() JobPasteInput:Set(targetJobIdText) end)
			end
			local lines = { labelText .. " (" .. tostring(#list) .. " sever):" }
			for idx, srv in ipairs(list) do
				table.insert(lines, string.format(
					"#%d | %s người | %sms | %s",
					idx,
					tostring(srv.playing or "?"),
					tostring(srv.ping or "?"),
					tostring(srv.id):sub(1, 14)
				))
			end
			if ServerListPara then ServerListPara:SetDesc(table.concat(lines, "\n")) end
		else
			if ServerListPara then ServerListPara:SetDesc("Không tìm thấy server phù hợp") end
		end
		isHopping = false
	end)
end

local function selectModeAndCollapse(mode, labelText)
	playClickSound(1.05)
	selectedHopMode = mode
	selectedHopLabel = labelText
	hasChosenHopMode = true
	isHopDropdownOpen = false
	if FindOrJoinSelectedBtn then
		FindOrJoinSelectedBtn:SetTitle(labelText .. " / Join Job")
	end
	syncHopVisibility()
	scanServersForMode(mode, labelText)
end

HopToggleBtn = TabHop:Button({
	Title = "Tìm sever  [^]",
	Callback = function()
		playClickSound(1.0)
		isHopDropdownOpen = not isHopDropdownOpen
		syncHopVisibility()
	end,
})

ModeOneBtn = TabHop:Button({
	Title = "Tìm sever 1 người",
	Callback = function() selectModeAndCollapse("one_player", "Tìm sever 1 người") end,
})

ModePingBtn = TabHop:Button({
	Title = "Tìm sever ping thấp",
	Callback = function() selectModeAndCollapse("low_ping", "Tìm sever ping thấp") end,
})

ModeOldBtn = TabHop:Button({
	Title = "Tìm sever cũ",
	Callback = function() selectModeAndCollapse("old_server", "Tìm sever cũ") end,
})

JobPasteInput = TabHop:Input({
	Title = "Chỗ dán job",
	Value = "",
	Placeholder = "Dán JobId tại đây...",
	Callback = function(v)
		targetJobIdText = tostring(v or "")
	end,
})

FindOrJoinSelectedBtn = TabHop:Button({
	Title = "Tìm sever đã chọn / Join Job",
	Color = Blue,
	Callback = function()
		playClickSound(1.1)
		local pasted = targetJobIdText:gsub("^%s+", ""):gsub("%s+$", "")
		if pasted ~= "" then
			teleportToJob(pasted, "JOIN JOB")
		else
			scanServersForMode(selectedHopMode, selectedHopLabel)
		end
	end,
})

ServerListPara = TabHop:Paragraph({
	Title = "Danh sách các sever",
	Desc = "Chưa có dữ liệu server.",
})

JoinFirstServerBtn = TabHop:Button({
	Title = "Join",
	Color = Green,
	Callback = function()
		playClickSound(1.1)
		teleportToJob(targetJobIdText, "JOIN")
	end,
})

task.spawn(function()
	for _ = 1, 6 do
		syncHopVisibility()
		task.wait(0.15)
	end
end)

-- ==========================================
-- TAB HUB
-- ==========================================
local TabHub = Window:Tab({
	Title = "Hub",
	Icon = "solar:cursor-square-bold",
	IconColor = Green,
	IconShape = "Square",
	Border = true,
})

local HubStatusPara = TabHub:Paragraph({
	Title = "Script Hub",
	Desc = "Chọn script tùy chỉnh để chạy",
})

local function executeHubItem(item)
	if item.type == "url" and type(item.url) == "string" and item.url ~= "" then
		local src = game:HttpGet(item.url)
		local fn = loadstring(src)
		if type(fn) == "function" then fn() end
	elseif type(item.run) == "function" then
		item.run()
	end
end

for _, item in ipairs(CustomHubScripts) do
	TabHub:Button({
		Title = tostring(item.name or "Script"),
		Desc = tostring(item.desc or ""),
		Callback = function()
			playClickSound(1.05)
			local sName = tostring(item.name or "Script")
			HubStatusPara:SetDesc("Đang chạy: " .. sName)
			local ok, err = pcall(function() executeHubItem(item) end)
			if ok then
				HubStatusPara:SetDesc("Đã chạy: " .. sName)
				notifyHub("KENJI", "Đã chạy " .. sName, 2.5)
			else
				HubStatusPara:SetDesc("Lỗi: " .. tostring(err):sub(1, 36))
				notifyHub("Lỗi Hub", tostring(err):sub(1, 36), 3)
			end
		end,
	})
end

-- ==========================================
-- TAB GHI CHÚ
-- ==========================================
local TabNote = Window:Tab({
	Title = "Ghi chú",
	Icon = "solar:file-text-bold",
	IconColor = Yellow,
	IconShape = "Square",
	Border = true,
})

local noteContentText = ""
local currentNoteSize = 20
local isNoteShowing = false
local hasNoteBg = false
local noteColors = {
	{ Name = "TRẮNG", Val = Color3.fromRGB(255, 255, 255) },
	{ Name = "VÀNG GOLD", Val = Color3.fromRGB(255, 215, 0) },
	{ Name = "XANH NEON", Val = Color3.fromRGB(0, 255, 170) },
	{ Name = "ĐỎ RỰC", Val = Color3.fromRGB(255, 65, 65) },
	{ Name = "XANH DƯƠNG", Val = Color3.fromRGB(0, 170, 255) },
	{ Name = "TÍM HỒNG", Val = Color3.fromRGB(220, 100, 255) },
}
local noteColorIdx = 1
local noteEffects = { "KHÔNG", "CẦU VỒNG (RGB)", "NHẤP NHÁY (PULSE)", "PHÁT SÁNG (NEON)", "LƠ LỬNG (FLOAT)" }
local noteEffectIdx = 1

TabNote:Input({
	Title = "Nội Dung Ghi Chú Nổi",
	Type = "Textarea",
	Value = "",
	Placeholder = "Nhập ghi chú hiển thị nổi trên màn hình...",
	Callback = function(v)
		noteContentText = tostring(v or "")
		DisplayLabel.Text = (noteContentText == "") and "Ghi chú trống..." or noteContentText
	end,
})

TabNote:Toggle({
	Title = "Hiện Ghi Chú Trên Màn Hình",
	Value = false,
	Callback = function(state)
		playClickSound(1.05)
		isNoteShowing = state == true
		DisplayContainer.Visible = isNoteShowing
		if isNoteShowing and noteContentText ~= "" then
			DisplayLabel.Text = noteContentText
		end
	end,
})

TabNote:Button({
	Title = "Đổi Cỡ Chữ Ghi Chú",
	Callback = function()
		playClickSound(1.05)
		currentNoteSize = currentNoteSize + 4
		if currentNoteSize > 48 then currentNoteSize = 14 end
		DisplayLabel.TextSize = currentNoteSize
		notifyHub("Ghi chú", "Cỡ chữ: " .. tostring(currentNoteSize), 2)
	end,
})

TabNote:Button({
	Title = "Đổi Màu Chữ Ghi Chú",
	Callback = function()
		playClickSound(1.05)
		noteColorIdx = (noteColorIdx % #noteColors) + 1
		DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val
		notifyHub("Ghi chú", "Màu chữ: " .. noteColors[noteColorIdx].Name, 2)
	end,
})

TabNote:Button({
	Title = "Đổi Hiệu Ứng Ghi Chú",
	Callback = function()
		playClickSound(1.05)
		noteEffectIdx = (noteEffectIdx % #noteEffects) + 1
		local eff = noteEffects[noteEffectIdx]
		DisplayLabel.TextTransparency = 0
		TextStroke.Color = Color3.fromRGB(0, 0, 0)
		TextStroke.Thickness = 2.5
		DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val
		if eff == "PHÁT SÁNG (NEON)" then
			TextStroke.Color = noteColors[noteColorIdx].Val
			TextStroke.Thickness = 3.5
			DisplayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
		notifyHub("Ghi chú", "Hiệu ứng: " .. eff, 2)
	end,
})

TabNote:Toggle({
	Title = "Nền Mờ Sau Chữ Ghi Chú",
	Value = false,
	Callback = function(state)
		playClickSound(1.05)
		hasNoteBg = state == true
		if hasNoteBg then
			DisplayContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
			DisplayContainer.BackgroundTransparency = 0.35
			if not DisplayContainer:FindFirstChild("UICorner") then
				Instance.new("UICorner", DisplayContainer).CornerRadius = UDim.new(0, 10)
			end
		else
			DisplayContainer.BackgroundTransparency = 1
		end
	end,
})

-- ==========================================
-- VÒNG LẶP CẬP NHẬT TRẠNG THÁI & VỊ TRÍ AVATAR
-- ==========================================
local frameCount = 0
local lastFpsUpdate = tick()
local currentFps = 60
local noteTickCount = 0

RunService.RenderStepped:Connect(function(dt)
	local now = tick()

	if isNoteShowing then
		noteTickCount = noteTickCount + dt
		local eff = noteEffects[noteEffectIdx]
		if eff == "CẦU VỒNG (RGB)" then
			DisplayLabel.TextColor3 = Color3.fromHSV((now * 0.25) % 1, 0.85, 1)
		elseif eff == "NHẤP NHÁY (PULSE)" then
			DisplayLabel.TextTransparency = ((math.sin(noteTickCount * 4) + 1) / 2) * 0.65
		elseif eff == "LƠ LỬNG (FLOAT)" then
			DisplayLabel.Position = UDim2.new(0, 0, 0, math.sin(noteTickCount * 3) * 6)
		else
			DisplayLabel.Position = UDim2.new(0, 0, 0, 0)
		end
	end

	local windRoot = findWindUiWindowFrame()
	if windRoot then
		LeftProfileCard.Visible = true
		local ap = windRoot.AbsolutePosition
		local asz = windRoot.AbsoluteSize
		local cardW = math.clamp(math.floor(asz.X * 0.24), 145, 205)
		LeftProfileCard.Size = UDim2.fromOffset(cardW, 42)
		LeftProfileCard.Position = UDim2.fromOffset(ap.X + 8, ap.Y + asz.Y - 48)
	else
		LeftProfileCard.Visible = false
	end

	frameCount = frameCount + 1
	if now - lastFpsUpdate >= 0.5 then
		currentFps = math.floor(frameCount / (now - lastFpsUpdate))
		frameCount = 0
		lastFpsUpdate = now
	end

	local vnTime = os.date("!*t", os.time() + 25200)
	local vnClockStr = string.format("%02d:%02d:%02d", vnTime.hour, vnTime.min, vnTime.sec)
	local ping = 0
	pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)

	local elapsedSeconds = math.floor(tick() - startTime)
	local runTimeStr = string.format(
		"%02d:%02d:%02d",
		math.floor(elapsedSeconds / 3600),
		math.floor((elapsedSeconds % 3600) / 60),
		elapsedSeconds % 60
	)

	HomeStatsPara:SetDesc(string.format(
		"%s\nNgười chơi: %d/%d | Chạy: %s | Giờ VN: %s | %d FPS | %dms",
		tostring(cachedGameName),
		#Players:GetPlayers(),
		Players.MaxPlayers,
		runTimeStr,
		vnClockStr,
		currentFps,
		ping
	))

	if DynamicIsland.Visible then
		IslandVnClockLabel.Text = getVnBlinkingClock()
	end
end)

notifyHub("KENJI", "Đã cập nhật đầy đủ các sửa lỗi", 3)
