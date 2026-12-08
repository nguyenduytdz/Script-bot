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
local BackgroundImageURL = "https://4kwallpapers.com/images/wallpapers/jujutsu-kaisen-7680x4320-27211.png"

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

local clickSound = Instance.new("Sound")
clickSound.Name = "UiClickSound"
clickSound.SoundId = "rbxassetid://6895079853"
clickSound.Volume = 0.5
clickSound.RollOffMode = Enum.RollOffMode.Linear
clickSound.Parent = SoundService

local function playClickSound(pitch)
	pcall(function()
		clickSound.PlaybackSpeed = pitch or 1.0
		clickSound:Play()
	end)
end

local function safeIsFile(path)
	if type(isfile) ~= "function" then return false end
	local ok, res = pcall(isfile, path)
	return ok and res == true
end

local function safeWriteFile(path, content)
	if type(writefile) ~= "function" then return false end
	local ok = pcall(writefile, path, content)
	return ok == true
end

local function safeGetCustomAsset(path)
	if type(getcustomasset) ~= "function" then return nil end
	local ok, res = pcall(getcustomasset, path)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	return nil
end

local function resolveBackgroundAsset(url)
	local fileName = "kenji_sukuna_bg.jpg"
	if safeIsFile(fileName) then
		local asset = safeGetCustomAsset(fileName)
		if asset then return asset end
	end
	if httpRequest then
		local ok, res = pcall(function()
			return httpRequest({ Url = url, Method = "GET" })
		end)
		if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
			if safeWriteFile(fileName, res.Body) then
				local asset = safeGetCustomAsset(fileName)
				if asset then return asset end
			end
		end
	end
	return url
end

local bgAssetId = resolveBackgroundAsset(BackgroundImageURL)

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
-- OVERLAY NỔI: BACKGROUND, DYNAMIC ISLAND, GHI CHÚ & CHAT
-- ==========================================
local uiParent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "KenjiOverlayGui"
OverlayGui.ResetOnSpawn = false
OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
OverlayGui.Parent = uiParent

-- Background chuyển động nhẹ nhàng (ảnh 223.png)
local BgFrame = Instance.new("Frame")
BgFrame.Name = "KenjiAnimatedBg"
BgFrame.Size = UDim2.fromScale(1, 1)
BgFrame.Position = UDim2.fromScale(0, 0)
BgFrame.BackgroundTransparency = 1
BgFrame.ZIndex = 1
BgFrame.Parent = OverlayGui

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "SukunaBgImage"
BgImage.AnchorPoint = Vector2.new(0.5, 0.5)
BgImage.Position = UDim2.fromScale(0.5, 0.5)
BgImage.Size = UDim2.fromScale(1.12, 1.12)
BgImage.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BgImage.BackgroundTransparency = 0.25
BgImage.Image = bgAssetId
BgImage.ImageTransparency = 0.35
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 1
BgImage.Parent = BgFrame

local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 95)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 165, 255)),
})
BgGradient.Parent = BgImage

-- Ghi chú nổi trên màn hình
local DisplayContainer = Instance.new("Frame")
DisplayContainer.Name = "ScreenNoteDisplay"
DisplayContainer.Size = UDim2.new(0, 260, 0, 44)
DisplayContainer.Position = UDim2.new(0.5, -130, 0.14, 0)
DisplayContainer.BackgroundTransparency = 1
DisplayContainer.Active = true
DisplayContainer.Visible = false
DisplayContainer.ZIndex = 65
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
DisplayLabel.ZIndex = 66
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

-- Dynamic Island giờ VN nhấp nháy (kéo tự do lên sát mép trên)
local DynamicIsland = Instance.new("Frame")
DynamicIsland.Name = "DynamicIslandClock"
DynamicIsland.AnchorPoint = Vector2.new(0.5, 0)
DynamicIsland.Position = UDim2.new(0.5, 0, 0, 0)
DynamicIsland.Size = UDim2.new(0, 152, 0, 32)
DynamicIsland.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DynamicIsland.BorderSizePixel = 0
DynamicIsland.Active = true
DynamicIsland.Visible = true
DynamicIsland.ZIndex = 80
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
IslandVnClockLabel.ZIndex = 82
IslandVnClockLabel.Parent = DynamicIsland

do
	local draggingIsland = false
	local islandInput = nil
	local startPos = Vector2.zero
	local originUDim = UDim2.new()
	DynamicIsland.InputBegan:Connect(function(input)
		if draggingIsland then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingIsland = true
			islandInput = input
			startPos = input.Position
			originUDim = DynamicIsland.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and input == islandInput then
					draggingIsland = false
					islandInput = nil
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not draggingIsland or input ~= islandInput then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - startPos
			DynamicIsland.Position = UDim2.new(
				originUDim.X.Scale,
				originUDim.X.Offset + delta.X,
				originUDim.Y.Scale,
				math.max(0, originUDim.Y.Offset + delta.Y)
			)
		end
	end)
end

-- ==========================================
-- HỖ TRỢ KÉO MENU TRÊN CÁC VÙNG TRỐNG (TRỪ CHỮ / NÚT / Ô NHẬP)
-- ==========================================
local function isTextOrInteractiveElement(inst)
	if not inst or not inst:IsA("GuiObject") then return false end
	if inst:IsA("TextButton") or inst:IsA("ImageButton") or inst:IsA("TextBox") or inst:IsA("ScrollingFrame") then
		return true
	end
	if inst:IsA("TextLabel") then
		local t = tostring(inst.Text or "")
		if t:gsub("%s+", "") ~= "" then
			return true
		end
	end
	return false
end

local function isPointOverProtectedElement(screenPos, rootGui)
	local ok, guiObjects = pcall(function()
		return uiParent:GetGuiObjectsAtPosition(screenPos.X, screenPos.Y)
	end)
	if not ok or type(guiObjects) ~= "table" then return false end
	for _, obj in ipairs(guiObjects) do
		if rootGui and obj:IsDescendantOf(rootGui) and isTextOrInteractiveElement(obj) then
			return true
		end
	end
	return false
end

local function attachMenuBlankDrag(targetFrame, rootGui)
	if not targetFrame or not targetFrame:IsA("GuiObject") then return end
	local dragging = false
	local activeInp = nil
	local startMouse = Vector2.zero
	local startFramePos = UDim2.new()

	targetFrame.InputBegan:Connect(function(input)
		if dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if isPointOverProtectedElement(input.Position, rootGui) then
				return
			end
			dragging = true
			activeInp = input
			startMouse = input.Position
			startFramePos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and input == activeInp then
					dragging = false
					activeInp = nil
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or input ~= activeInp then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - startMouse
			targetFrame.Position = UDim2.new(
				startFramePos.X.Scale,
				startFramePos.X.Offset + delta.X,
				startFramePos.Y.Scale,
				startFramePos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- THẺ HỒ SƠ GÓC DƯỚI BÊN TRÁI MENU
-- ==========================================
local LeftProfileCard = Instance.new("Frame")
LeftProfileCard.Name = "KenjiLeftProfileCard"
LeftProfileCard.Size = UDim2.fromOffset(186, 44)
LeftProfileCard.Position = UDim2.new(0.5, -240, 0.5, 175)
LeftProfileCard.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
LeftProfileCard.BackgroundTransparency = 0.12
LeftProfileCard.BorderSizePixel = 0
LeftProfileCard.ZIndex = 62
LeftProfileCard.Parent = OverlayGui
Instance.new("UICorner", LeftProfileCard).CornerRadius = UDim.new(0, 10)
local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = Color3.fromRGB(95, 95, 115)
ProfileStroke.Thickness = 1
ProfileStroke.Parent = LeftProfileCard

local AvatarCircle = Instance.new("ImageLabel")
AvatarCircle.Name = "AvatarCircle"
AvatarCircle.Size = UDim2.fromOffset(32, 32)
AvatarCircle.Position = UDim2.new(0, 6, 0.5, -16)
AvatarCircle.BackgroundColor3 = Color3.fromRGB(38, 42, 56)
AvatarCircle.BorderSizePixel = 0
AvatarCircle.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&width=150&height=150", LocalPlayer.UserId)
AvatarCircle.ZIndex = 63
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
DisplayNameLbl.ZIndex = 63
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
AtUsernameLbl.ZIndex = 63
AtUsernameLbl.Parent = LeftProfileCard

task.spawn(function()
	while isRunning and LeftProfileCard.Parent do
		local windRoot = nil
		for _, g in ipairs(uiParent:GetChildren()) do
			if g ~= OverlayGui and g:IsA("ScreenGui") then
				for _, d in ipairs(g:GetDescendants()) do
					if d:IsA("Frame") and d.AbsoluteSize.X >= 360 and d.AbsoluteSize.Y >= 240 and d.Visible then
						windRoot = d
						break
					end
				end
			end
			if windRoot then break end
		end
		if windRoot then
			LeftProfileCard.Visible = true
			local ap = windRoot.AbsolutePosition
			local asz = windRoot.AbsoluteSize
			local cardW = math.clamp(math.floor(asz.X * 0.25), 148, 215)
			LeftProfileCard.Size = UDim2.fromOffset(cardW, 44)
			LeftProfileCard.Position = UDim2.fromOffset(ap.X + 10, ap.Y + asz.Y - 52)
			attachMenuBlankDrag(windRoot, windRoot)
		else
			LeftProfileCard.Visible = false
		end
		task.wait(0.25)
	end
end)

-- ==========================================
-- HỆ THỐNG CHAT XUYÊN SERVER (ĐƯA VÀO TAB ĐẦU TRONG MENU)
-- ==========================================
local scriptOnlineCount = 1
local selectedMsgId = nil
local activeReplyTarget = nil
local messageStore = {}
local chatOrderCounter = 0

local function getNormalizedEndpointUrl()
	local rawUrl = tostring(ChatEndpointURL or ""):gsub("^%s+", ""):gsub("%s+$", "")
	return (rawUrl:gsub("/+$", ""))
end

local ChatOnlineStatusRef = nil

local function refreshOnlineCountText()
	local count = math.max(1, tonumber(scriptOnlineCount) or 1)
	if ChatOnlineStatusRef then
		pcall(function()
			ChatOnlineStatusRef:SetDesc(string.format("🟢 %dng đang bật script (xuyên server)", count))
		end)
	end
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

local function dispatchChatPacket(packet)
	if packet.kind == "presence" then return end
	packet.fromUserId = LocalPlayer.UserId
	packet.senderName = LocalPlayer.DisplayName
	packet.sentAt = os.time()
	if getNormalizedEndpointUrl() ~= "" then
		task.spawn(function()
			sendChatViaHttp(packet)
		end)
	end
end

local TabChat = Window:Tab({
	Title = "Chat",
	Icon = "solar:chat-round-dots-bold",
	IconColor = Blue,
	IconShape = "Square",
	Border = true,
})

ChatOnlineStatusRef = TabChat:Paragraph({
	Title = "Chat Xuyên Server",
	Desc = "🟢 1ng đang bật script (xuyên server)",
})

local ChatFeedPara = TabChat:Paragraph({
	Title = "Tin nhắn gần đây",
	Desc = "Chưa có tin nhắn mới.",
})

local recentChatLines = {}
local seenChatIds = {}

local function pushChatLine(sender, text, timeStr)
	local line = string.format("[%s] %s: %s", tostring(timeStr or getVnShortTime()), tostring(sender or "Người dùng"), tostring(text or ""))
	table.insert(recentChatLines, line)
	if #recentChatLines > 10 then
		table.remove(recentChatLines, 1)
	end
	ChatFeedPara:SetDesc(table.concat(recentChatLines, "\n"))
end

local draftChatText = ""
TabChat:Input({
	Title = "Nhập tin nhắn xuyên server",
	Value = "",
	Placeholder = "Gõ nội dung chat...",
	Callback = function(v)
		draftChatText = tostring(v or "")
	end,
})

TabChat:Button({
	Title = "Gửi tin nhắn",
	Color = Blue,
	Callback = function()
		playClickSound(1.1)
		local clean = draftChatText:gsub("^%s+", ""):gsub("%s+$", "")
		if clean == "" then return end
		local msgId = HttpService:GenerateGUID(false)
		seenChatIds[msgId] = true
		local msgPayload = {
			msgId = msgId,
			userId = LocalPlayer.UserId,
			senderName = LocalPlayer.DisplayName,
			text = clean,
			timeStr = getVnShortTime(),
		}
		pushChatLine(msgPayload.senderName, msgPayload.text, msgPayload.timeStr)
		dispatchChatPacket({
			packetId = "c_" .. msgId,
			kind = "chat",
			msgData = msgPayload,
		})
	end,
})

local processedPacketIds = {}
local function handleIncomingPacket(payload)
	if type(payload) ~= "table" then return end
	if payload.kind == "presence" then return end
	if payload.packetId then
		if processedPacketIds[payload.packetId] then return end
		processedPacketIds[payload.packetId] = true
	end
	if payload.kind == "chat" and type(payload.msgData) == "table" then
		local mid = tostring(payload.msgData.msgId or "")
		if mid ~= "" and seenChatIds[mid] then return end
		if mid ~= "" then seenChatIds[mid] = true end
		pushChatLine(payload.msgData.senderName, payload.msgData.text, payload.msgData.timeStr)
		playClickSound(1.25)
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
						if type(pkt) == "table" and pkt.msgId and not pkt.kind then
							local mid = tostring(pkt.msgId)
							if not seenChatIds[mid] then
								seenChatIds[mid] = true
								pushChatLine(pkt.senderName, pkt.text, pkt.timeStr)
							end
						else
							handleIncomingPacket(pkt)
						end
					end
				end
			end
		end
		task.wait(2.5)
	end
end)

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
-- TAB HOP SEVER (NÚT ^ / v + CHỌN XONG HIỆN JOBID + NÚT TÌM/JOIN + DANH SÁCH)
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
local selectedHopMode = "one_player"
local selectedHopLabel = "Tìm sever 1 người"
local targetJobIdText = ""

local HopHeaderPara = TabHop:Paragraph({
	Title = "Tìm sever  [ ^ ]",
	Desc = "Bấm nút v để mở: Tìm sever 1 người / ping thấp / cũ",
})

local HopToggleBtn
local ModeOneBtn
local ModePingBtn
local ModeOldBtn
local JobPasteInput
local FindOrJoinSelectedBtn
local ServerListPara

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
		ServerListPara:SetDesc("Đang đổi server tự động...")
		local ok1, err1 = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		if ok1 then return true end
		local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId) end)
		if ok2 then return true end
		ServerListPara:SetDesc("Không thể teleport: " .. tostring(err2 or err1))
		return false
	end
	if cleanId == "" then tryStandardTeleport(); return end
	ServerListPara:SetDesc("Đang Join " .. lastHopTag .. "...")
	local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, cleanId, LocalPlayer) end)
	if not ok then
		ServerListPara:SetDesc("Lỗi JobId (" .. tostring(err):sub(1, 20) .. ") -> Đổi server...")
		task.wait(0.35)
		tryStandardTeleport()
	end
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if player == LocalPlayer then
		ServerListPara:SetDesc(string.format(
			"%s FAIL (%s): %s",
			tostring(lastHopTag),
			tostring(teleportResult and teleportResult.Name or teleportResult),
			tostring(errorMessage or "Không rõ")
		))
	end
end)

local function syncHopDropdownUi()
	local arrow = isHopDropdownOpen and "v" or "^"
	HopHeaderPara:SetTitle("Tìm sever  [" .. arrow .. "]")
	if HopToggleBtn then
		HopToggleBtn:SetTitle(isHopDropdownOpen and "Đóng danh sách tìm sever  [v]" or "Mở danh sách tìm sever  [^]")
	end
	for _, b in ipairs({ ModeOneBtn, ModePingBtn, ModeOldBtn }) do
		if b and b.UIElements and b.UIElements.Main then
			b.UIElements.Main.Visible = isHopDropdownOpen
		end
	end
end

local function scanServersForMode(mode, labelText)
	if isHopping then return end
	isHopping = true
	selectedHopMode = mode
	selectedHopLabel = labelText
	ServerListPara:SetDesc("Đang quét " .. labelText .. "...")
	task.spawn(function()
		local sortOrder = (mode == "old_server") and "Desc" or "Asc"
		local servers, err = fetchPublicServers(3, sortOrder)
		if not servers then
			ServerListPara:SetDesc("Lỗi: " .. tostring(err))
			isHopping = false
			return
		end
		if #servers == 0 then
			ServerListPara:SetDesc("Không có server công khai khác")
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
			ServerListPara:SetDesc(table.concat(lines, "\n"))
		else
			ServerListPara:SetDesc("Không tìm thấy server phù hợp")
		end
		isHopping = false
	end)
end

local function selectModeAndCollapse(mode, labelText)
	playClickSound(1.05)
	selectedHopMode = mode
	selectedHopLabel = labelText
	isHopDropdownOpen = false
	syncHopDropdownUi()
	if FindOrJoinSelectedBtn then
		FindOrJoinSelectedBtn:SetTitle(labelText .. " / Join Job")
	end
	scanServersForMode(mode, labelText)
end

HopToggleBtn = TabHop:Button({
	Title = "Mở danh sách tìm sever  [^]",
	Callback = function()
		playClickSound(1.0)
		isHopDropdownOpen = not isHopDropdownOpen
		syncHopDropdownUi()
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
	Title = "Tìm sever 1 người / Join Job",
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

TabHop:Button({
	Title = "Join server đầu tiên (Join)",
	Color = Green,
	Callback = function()
		playClickSound(1.1)
		teleportToJob(targetJobIdText, "JOIN")
	end,
})

task.defer(syncHopDropdownUi)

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
-- VÒNG LẶP CẬP NHẬT TRẠNG THÁI & CHUYỂN ĐỘNG NỀN
-- ==========================================
local frameCount = 0
local lastFpsUpdate = tick()
local currentFps = 60
local noteTickCount = 0

RunService.RenderStepped:Connect(function(dt)
	local now = tick()

	if BgImage.Visible then
		BgImage.Position = UDim2.new(0.5, math.sin(now * 0.65) * 10, 0.5, math.cos(now * 0.45) * 8)
		BgGradient.Rotation = (BgGradient.Rotation + dt * 16) % 360
	end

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

notifyHub("KENJI", "Đã tải giao diện KENJI hoàn chỉnh", 3)
