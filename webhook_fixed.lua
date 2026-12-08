-- ==========================================
-- CẤU HÌNH THÔNG TIN MẶC ĐỊNH
-- ==========================================
-- Dán URL API/Worker hỗ trợ GET & POST JSON tại đây để chat xuyên mọi server Roblox.
-- Nếu để trống (""), script tự đồng bộ chat giữa các acc cùng server qua kênh game + MessagingService.
local ChatEndpointURL = ""

-- ==========================================
-- DANH SÁCH SCRIPT TÙY CHỈNH TRONG TAB HUB
-- ==========================================
local CustomHubScripts = {
    {
        name = "HOP SEVER (NGUYENDUYTDZ)",
        desc = "Đổi server nhanh từ GitHub",
        type = "url",
        url = "https://raw.githubusercontent.com/nguyenduytdz/Script-bot/main/Hop%20Sever.lua"
    },
    {
        name = "ANTI AFK PRO",
        desc = "Chống văng khi treo máy",
        type = "code",
        run = function()
            local vu = game:GetService("VirtualUser")
            game:GetService("Players").LocalPlayer.Idled:Connect(function()
                vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                task.wait(1)
                vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            end)
        end
    },
    {
        name = "TỐC ĐỘ & NHẢY CAO",
        desc = "WalkSpeed 32 / JumpPower 75",
        type = "code",
        run = function()
            local lp = game:GetService("Players").LocalPlayer
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 32
                hum.UseJumpPower = true
                hum.JumpPower = 75
            end
        end
    },
    {
        name = "REJOIN SEVER HIỆN TẠI",
        desc = "Vào lại nhanh server này",
        type = "code",
        run = function()
            local lp = game:GetService("Players").LocalPlayer
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
        end
    }
}

-- ==========================================
-- KHỞI TẠO DỊCH VỤ & BIẾN TRẠNG THÁI
-- ==========================================
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local MessagingService = game:GetService("MessagingService")
local SoundService = game:GetService("SoundService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local FONT_HEAVY = Enum.Font.GothamBlack
local FONT_BOLD = Enum.Font.GothamBold

local function getUiParent()
    local ok, cg = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and cg then
        local testOk = pcall(function()
            local f = Instance.new("Folder")
            f.Parent = cg
            f:Destroy()
        end)
        if testOk then
            return cg
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UiParent = getUiParent()
local httpRequest = (syn and syn.request)
    or (http and http.request)
    or http_request
    or (fluxus and fluxus.request)
    or (krnl and krnl.request)
    or request

local isRunning = true
local startTime = tick()
local isUiReady = false

local liveActionStatus = "Sẵn sàng - Đang chờ thao tác của bạn"
local liveActionColor = Color3.fromRGB(130, 225, 255)

local function setLiveAction(msg, color)
    liveActionStatus = tostring(msg or "")
    liveActionColor = color or Color3.fromRGB(130, 225, 255)
end

-- ==========================================
-- ÂM THANH CLICK
-- ==========================================
local clickSound = Instance.new("Sound")
clickSound.Name = "UiClickSound"
clickSound.SoundId = "rbxassetid://6895079853"
clickSound.Volume = 0.45
clickSound.RollOffMode = Enum.RollOffMode.Linear
clickSound.Parent = SoundService

local function playClickSound(pitch)
    pcall(function()
        clickSound.PlaybackSpeed = pitch or 1.0
        clickSound:Play()
    end)
end

local function onButtonClicked(btn, callback, pitch)
    btn.MouseButton1Click:Connect(function()
        playClickSound(pitch or 1.0)
        callback()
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

local cachedGameName = "Throw Food For Animals"
pcall(function()
    cachedGameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

-- ==========================================
-- TẠO GIAO DIỆN (UI) BAN ĐẦU
-- ==========================================
if UiParent:FindFirstChild("ThrowFoodAutoMenu") then
    UiParent.ThrowFoodAutoMenu:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ThrowFoodAutoMenu"
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = UiParent

local function attachDrag(targetFrame, handleObject)
    handleObject = handleObject or targetFrame
    handleObject.Active = true

    local isDragging = false
    local activeInput = nil
    local dragOrigin = Vector2.zero
    local frameOrigin = UDim2.new()

    handleObject.InputBegan:Connect(function(input)
        if isDragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            activeInput = input
            dragOrigin = input.Position
            frameOrigin = targetFrame.Position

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
            targetFrame.Position = UDim2.new(
                frameOrigin.X.Scale,
                frameOrigin.X.Offset + delta.X,
                frameOrigin.Y.Scale,
                frameOrigin.Y.Offset + delta.Y
            )
        end
    end)
end

-- ==========================================
-- HỘP THOẠI HỎI TRƯỚC KHI XÓA
-- ==========================================
local ConfirmOverlay = Instance.new("Frame")
ConfirmOverlay.Name = "DeleteConfirmOverlay"
ConfirmOverlay.Size = UDim2.new(1, 0, 1, 0)
ConfirmOverlay.Position = UDim2.new(0, 0, 0, 0)
ConfirmOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmOverlay.BackgroundTransparency = 0.45
ConfirmOverlay.BorderSizePixel = 0
ConfirmOverlay.Visible = false
ConfirmOverlay.ZIndex = 110
ConfirmOverlay.Parent = ScreenGui

local ConfirmCard = Instance.new("Frame")
ConfirmCard.Name = "ConfirmDialog"
ConfirmCard.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmCard.Size = UDim2.new(0, 268, 0, 196)
ConfirmCard.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmCard.BackgroundColor3 = Color3.fromRGB(26, 27, 37)
ConfirmCard.BorderSizePixel = 0
ConfirmCard.ZIndex = 112
ConfirmCard.Parent = ConfirmOverlay
Instance.new("UICorner", ConfirmCard).CornerRadius = UDim.new(0, 16)

local ConfirmCardStroke = Instance.new("UIStroke")
ConfirmCardStroke.Color = Color3.fromRGB(255, 255, 255)
ConfirmCardStroke.Transparency = 0.8
ConfirmCardStroke.Thickness = 1.2
ConfirmCardStroke.Parent = ConfirmCard

local ConfirmTitle = Instance.new("TextLabel")
ConfirmTitle.Size = UDim2.new(1, -28, 0, 22)
ConfirmTitle.Position = UDim2.new(0, 14, 0, 14)
ConfirmTitle.BackgroundTransparency = 1
ConfirmTitle.Text = "Xóa mục này?"
ConfirmTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmTitle.TextSize = 14
ConfirmTitle.Font = FONT_HEAVY
ConfirmTitle.TextXAlignment = Enum.TextXAlignment.Left
ConfirmTitle.ZIndex = 113
ConfirmTitle.Parent = ConfirmCard

local ConfirmDesc = Instance.new("TextLabel")
ConfirmDesc.Size = UDim2.new(1, -28, 0, 48)
ConfirmDesc.Position = UDim2.new(0, 14, 0, 42)
ConfirmDesc.BackgroundTransparency = 1
ConfirmDesc.Text = "Dữ liệu đã chọn sẽ bị xóa. Hành động này không thể hoàn tác."
ConfirmDesc.TextColor3 = Color3.fromRGB(220, 224, 238)
ConfirmDesc.TextSize = 10
ConfirmDesc.Font = FONT_HEAVY
ConfirmDesc.TextWrapped = true
ConfirmDesc.TextXAlignment = Enum.TextXAlignment.Left
ConfirmDesc.TextYAlignment = Enum.TextYAlignment.Top
ConfirmDesc.ZIndex = 113
ConfirmDesc.Parent = ConfirmCard

local ConfirmCancelBtn = Instance.new("TextButton")
ConfirmCancelBtn.Size = UDim2.new(0.5, -18, 0, 34)
ConfirmCancelBtn.Position = UDim2.new(0, 14, 1, -46)
ConfirmCancelBtn.BackgroundColor3 = Color3.fromRGB(44, 47, 64)
ConfirmCancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmCancelBtn.Text = "Hủy"
ConfirmCancelBtn.TextSize = 11
ConfirmCancelBtn.Font = FONT_HEAVY
ConfirmCancelBtn.ZIndex = 114
ConfirmCancelBtn.Parent = ConfirmCard
Instance.new("UICorner", ConfirmCancelBtn).CornerRadius = UDim.new(0, 10)

local ConfirmDeleteBtn = Instance.new("TextButton")
ConfirmDeleteBtn.Size = UDim2.new(0.5, -18, 0, 34)
ConfirmDeleteBtn.Position = UDim2.new(0.5, 4, 1, -46)
ConfirmDeleteBtn.BackgroundColor3 = Color3.fromRGB(229, 72, 77)
ConfirmDeleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmDeleteBtn.Text = "Xóa"
ConfirmDeleteBtn.TextSize = 11
ConfirmDeleteBtn.Font = FONT_HEAVY
ConfirmDeleteBtn.ZIndex = 114
ConfirmDeleteBtn.Parent = ConfirmCard
Instance.new("UICorner", ConfirmDeleteBtn).CornerRadius = UDim.new(0, 10)

local pendingDeleteCallback = nil
local isConfirmBusy = false

local function closeConfirmDialog()
    isConfirmBusy = false
    pendingDeleteCallback = nil
    ConfirmOverlay.Visible = false
    ConfirmDeleteBtn.Text = "Xóa"
end

local function promptDeleteConfirm(titleText, descText, onConfirmed)
    if isConfirmBusy then return end
    pendingDeleteCallback = onConfirmed
    ConfirmTitle.Text = titleText or "Xác nhận xóa?"
    ConfirmDesc.Text = descText or "Hành động này sẽ xóa dữ liệu đã chọn."
    ConfirmDeleteBtn.Text = "Xóa"
    ConfirmOverlay.Visible = true
end

onButtonClicked(ConfirmCancelBtn, function()
    if isConfirmBusy then return end
    setLiveAction("Đã hủy xóa", Color3.fromRGB(185, 190, 210))
    closeConfirmDialog()
end)

onButtonClicked(ConfirmDeleteBtn, function()
    if isConfirmBusy then return end
    isConfirmBusy = true
    ConfirmDeleteBtn.Text = "Đang xóa..."
    task.delay(0.18, function()
        if pendingDeleteCallback then
            pcall(pendingDeleteCallback)
        end
        closeConfirmDialog()
    end)
end)

-- ==========================================
-- GHI CHÚ NỔI TRÊN MÀN HÌNH
-- ==========================================
local DisplayContainer = Instance.new("Frame")
DisplayContainer.Name = "ScreenNoteDisplay"
DisplayContainer.Size = UDim2.new(0, 250, 0, 44)
DisplayContainer.Position = UDim2.new(0.5, -125, 0.14, 0)
DisplayContainer.BackgroundTransparency = 1
DisplayContainer.Active = true
DisplayContainer.Visible = false
DisplayContainer.ZIndex = 65
DisplayContainer.Parent = ScreenGui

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

attachDrag(DisplayContainer, DisplayLabel)

-- ==========================================
-- CỤM 2 ICON NỔI RIÊNG BIỆT: ⚡ VÀ 💬
-- ==========================================
local FloatingDock = Instance.new("Frame")
FloatingDock.Name = "FloatingIconDock"
FloatingDock.Size = UDim2.new(0, 88, 0, 40)
FloatingDock.Position = UDim2.new(0.03, 0, 0.13, 0)
FloatingDock.BackgroundTransparency = 1
FloatingDock.Visible = false
FloatingDock.ZIndex = 22
FloatingDock.Parent = ScreenGui

local DockLayout = Instance.new("UIListLayout")
DockLayout.FillDirection = Enum.FillDirection.Horizontal
DockLayout.SortOrder = Enum.SortOrder.LayoutOrder
DockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
DockLayout.Padding = UDim.new(0, 8)
DockLayout.Parent = FloatingDock

local ToggleIconBtn = Instance.new("TextButton")
ToggleIconBtn.Name = "ToggleIconBtn"
ToggleIconBtn.LayoutOrder = 1
ToggleIconBtn.Size = UDim2.new(0, 38, 0, 38)
ToggleIconBtn.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
ToggleIconBtn.TextColor3 = Color3.fromRGB(255, 220, 50)
ToggleIconBtn.TextSize = 19
ToggleIconBtn.Font = FONT_HEAVY
ToggleIconBtn.Text = "⚡"
ToggleIconBtn.Active = true
ToggleIconBtn.ZIndex = 24
ToggleIconBtn.Parent = FloatingDock
Instance.new("UICorner", ToggleIconBtn).CornerRadius = UDim.new(1, 0)
local IconStroke = Instance.new("UIStroke")
IconStroke.Color = Color3.fromRGB(255, 200, 40)
IconStroke.Thickness = 2
IconStroke.Parent = ToggleIconBtn

local ChatIconBtn = Instance.new("TextButton")
ChatIconBtn.Name = "ChatIconBtn"
ChatIconBtn.LayoutOrder = 2
ChatIconBtn.Size = UDim2.new(0, 38, 0, 38)
ChatIconBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
ChatIconBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatIconBtn.TextSize = 18
ChatIconBtn.Font = FONT_HEAVY
ChatIconBtn.Text = "💬"
ChatIconBtn.Active = true
ChatIconBtn.ZIndex = 24
ChatIconBtn.Parent = FloatingDock
Instance.new("UICorner", ChatIconBtn).CornerRadius = UDim.new(1, 0)
local ChatIconStroke = Instance.new("UIStroke")
ChatIconStroke.Color = Color3.fromRGB(140, 205, 255)
ChatIconStroke.Thickness = 2
ChatIconStroke.Parent = ChatIconBtn

attachDrag(FloatingDock, ToggleIconBtn)

-- ==========================================
-- MENU CHÍNH THU GỌN (258 x 292)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 258, 0, 292)
MainFrame.Position = UDim2.new(0.03, 0, 0.21, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(123, 97, 255)
MainStroke.Transparency = 0.35
MainStroke.Thickness = 1.4
MainStroke.Parent = MainFrame

local isMenuVisible = true
onButtonClicked(ToggleIconBtn, function()
    if not isUiReady then return end
    isMenuVisible = not isMenuVisible
    MainFrame.Visible = isMenuVisible
    setLiveAction(isMenuVisible and "Đã mở giao diện chính" or "Đã thu gọn giao diện", Color3.fromRGB(255, 225, 110))
    TweenService:Create(ToggleIconBtn, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Rotation = ToggleIconBtn.Rotation + 360
    }):Play()
end, 1.05)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -10, 0, 22)
TitleLabel.Position = UDim2.new(0, 5, 0, 3)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🐾 THROW FOOD HUB"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 11
TitleLabel.Font = FONT_HEAVY
TitleLabel.ZIndex = 11
TitleLabel.Parent = MainFrame

-- THANH TAB BÊN DƯỚI (ĐÃ XÓA TAB LỊCH SỬ)
local BottomTabBar = Instance.new("ScrollingFrame")
BottomTabBar.Name = "BottomTabBar"
BottomTabBar.Size = UDim2.new(1, -8, 0, 30)
BottomTabBar.Position = UDim2.new(0, 4, 1, -34)
BottomTabBar.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
BottomTabBar.BorderSizePixel = 0
BottomTabBar.ScrollingDirection = Enum.ScrollingDirection.X
BottomTabBar.ScrollBarThickness = 2
BottomTabBar.ScrollBarImageColor3 = Color3.fromRGB(130, 150, 200)
BottomTabBar.CanvasSize = UDim2.new(0, 296, 0, 0)
BottomTabBar.ZIndex = 14
BottomTabBar.Parent = MainFrame
Instance.new("UICorner", BottomTabBar).CornerRadius = UDim.new(0, 8)

local TabBarLayout = Instance.new("UIListLayout")
TabBarLayout.FillDirection = Enum.FillDirection.Horizontal
TabBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabBarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabBarLayout.Padding = UDim.new(0, 3)
TabBarLayout.Parent = BottomTabBar

local TabBarPad = Instance.new("UIPadding")
TabBarPad.PaddingLeft = UDim.new(0, 3)
TabBarPad.PaddingRight = UDim.new(0, 3)
TabBarPad.Parent = BottomTabBar

local function makeBottomTabBtn(order, text)
    local b = Instance.new("TextButton")
    b.LayoutOrder = order
    b.Size = UDim2.new(0, 58, 0, 22)
    b.BackgroundColor3 = Color3.fromRGB(40, 42, 56)
    b.TextColor3 = Color3.fromRGB(235, 240, 255)
    b.TextSize = 8
    b.Font = FONT_HEAVY
    b.Text = text
    b.ZIndex = 16
    b.Parent = BottomTabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local TabHomeBtn = makeBottomTabBtn(1, "🏠 Home")
local TabHopBtn = makeBottomTabBtn(2, "🌐 Hop")
local TabHubBtn = makeBottomTabBtn(3, "🚀 Hub")
local TabSettingsBtn = makeBottomTabBtn(4, "⚙️ Update")
local TabNoteBtn = makeBottomTabBtn(5, "📝 Ghi chú")

-- ==========================================
-- ỨNG DỤNG NHẮN TIN (HTTP XUYÊN SERVER + DỰ PHƯƠNG CÙNG PHÒNG)
-- ==========================================
local ChatAppFrame = Instance.new("Frame")
ChatAppFrame.Name = "MessagingAppWindow"
ChatAppFrame.Size = UDim2.new(0, 268, 0, 344)
ChatAppFrame.Position = UDim2.new(0.5, -134, 0.17, 0)
ChatAppFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
ChatAppFrame.BorderSizePixel = 0
ChatAppFrame.Active = true
ChatAppFrame.Draggable = true
ChatAppFrame.Visible = false
ChatAppFrame.ZIndex = 75
ChatAppFrame.Parent = ScreenGui
Instance.new("UICorner", ChatAppFrame).CornerRadius = UDim.new(0, 18)
local ChatWindowStroke = Instance.new("UIStroke")
ChatWindowStroke.Color = Color3.fromRGB(45, 136, 255)
ChatWindowStroke.Thickness = 1.5
ChatWindowStroke.Parent = ChatAppFrame

local ChatHeader = Instance.new("Frame")
ChatHeader.Size = UDim2.new(1, 0, 0, 44)
ChatHeader.Position = UDim2.new(0, 0, 0, 0)
ChatHeader.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
ChatHeader.BorderSizePixel = 0
ChatHeader.ZIndex = 76
ChatHeader.Parent = ChatAppFrame
Instance.new("UICorner", ChatHeader).CornerRadius = UDim.new(0, 18)

local ChatTitleLbl = Instance.new("TextLabel")
ChatTitleLbl.Size = UDim2.new(1, -76, 0, 20)
ChatTitleLbl.Position = UDim2.new(0, 12, 0, 4)
ChatTitleLbl.BackgroundTransparency = 1
ChatTitleLbl.Text = "💬 CHAT TOÀN CẦU"
ChatTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatTitleLbl.TextSize = 11
ChatTitleLbl.Font = FONT_HEAVY
ChatTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
ChatTitleLbl.ZIndex = 77
ChatTitleLbl.Parent = ChatHeader

local ChatOnlineLbl = Instance.new("TextLabel")
ChatOnlineLbl.Size = UDim2.new(1, -76, 0, 15)
ChatOnlineLbl.Position = UDim2.new(0, 12, 0, 24)
ChatOnlineLbl.BackgroundTransparency = 1
ChatOnlineLbl.Text = "🟢 1 ĐANG DÙNG SCRIPT"
ChatOnlineLbl.TextColor3 = Color3.fromRGB(68, 224, 125)
ChatOnlineLbl.TextSize = 9
ChatOnlineLbl.Font = FONT_HEAVY
ChatOnlineLbl.TextXAlignment = Enum.TextXAlignment.Left
ChatOnlineLbl.ZIndex = 77
ChatOnlineLbl.Parent = ChatHeader

local ChatCloseBtn = Instance.new("TextButton")
ChatCloseBtn.Size = UDim2.new(0, 26, 0, 26)
ChatCloseBtn.Position = UDim2.new(1, -36, 0.5, -13)
ChatCloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 75)
ChatCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatCloseBtn.Text = "✕"
ChatCloseBtn.TextSize = 11
ChatCloseBtn.Font = FONT_HEAVY
ChatCloseBtn.ZIndex = 78
ChatCloseBtn.Parent = ChatHeader
Instance.new("UICorner", ChatCloseBtn).CornerRadius = UDim.new(1, 0)

local ChatScroll = Instance.new("ScrollingFrame")
ChatScroll.Size = UDim2.new(1, -12, 1, -114)
ChatScroll.Position = UDim2.new(0, 6, 0, 48)
ChatScroll.BackgroundColor3 = Color3.fromRGB(19, 22, 31)
ChatScroll.BorderSizePixel = 0
ChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatScroll.ScrollBarThickness = 3
ChatScroll.ZIndex = 76
ChatScroll.Parent = ChatAppFrame
Instance.new("UICorner", ChatScroll).CornerRadius = UDim.new(0, 12)

local ChatScrollLayout = Instance.new("UIListLayout")
ChatScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
ChatScrollLayout.Padding = UDim.new(0, 8)
ChatScrollLayout.Parent = ChatScroll

local ChatScrollPad = Instance.new("UIPadding")
ChatScrollPad.PaddingTop = UDim.new(0, 6)
ChatScrollPad.PaddingBottom = UDim.new(0, 8)
ChatScrollPad.PaddingLeft = UDim.new(0, 6)
ChatScrollPad.PaddingRight = UDim.new(0, 6)
ChatScrollPad.Parent = ChatScroll

local ReplyPreviewBar = Instance.new("Frame")
ReplyPreviewBar.Size = UDim2.new(1, -12, 0, 24)
ReplyPreviewBar.Position = UDim2.new(0, 6, 1, -64)
ReplyPreviewBar.BackgroundColor3 = Color3.fromRGB(32, 37, 54)
ReplyPreviewBar.BorderSizePixel = 0
ReplyPreviewBar.Visible = false
ReplyPreviewBar.ZIndex = 78
ReplyPreviewBar.Parent = ChatAppFrame
Instance.new("UICorner", ReplyPreviewBar).CornerRadius = UDim.new(0, 8)

local ReplyPreviewText = Instance.new("TextLabel")
ReplyPreviewText.Size = UDim2.new(1, -28, 1, 0)
ReplyPreviewText.Position = UDim2.new(0, 8, 0, 0)
ReplyPreviewText.BackgroundTransparency = 1
ReplyPreviewText.TextColor3 = Color3.fromRGB(145, 210, 255)
ReplyPreviewText.TextSize = 9
ReplyPreviewText.Font = FONT_HEAVY
ReplyPreviewText.TextXAlignment = Enum.TextXAlignment.Left
ReplyPreviewText.TextTruncate = Enum.TextTruncate.AtEnd
ReplyPreviewText.Text = "↩️ Trả lời..."
ReplyPreviewText.ZIndex = 79
ReplyPreviewText.Parent = ReplyPreviewBar

local ReplyCancelBtn = Instance.new("TextButton")
ReplyCancelBtn.Size = UDim2.new(0, 20, 0, 20)
ReplyCancelBtn.Position = UDim2.new(1, -22, 0.5, -10)
ReplyCancelBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 75)
ReplyCancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReplyCancelBtn.Text = "✕"
ReplyCancelBtn.TextSize = 9
ReplyCancelBtn.Font = FONT_HEAVY
ReplyCancelBtn.ZIndex = 80
ReplyCancelBtn.Parent = ReplyPreviewBar
Instance.new("UICorner", ReplyCancelBtn).CornerRadius = UDim.new(1, 0)

local ChatInputBar = Instance.new("Frame")
ChatInputBar.Size = UDim2.new(1, -12, 0, 36)
ChatInputBar.Position = UDim2.new(0, 6, 1, -40)
ChatInputBar.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
ChatInputBar.BorderSizePixel = 0
ChatInputBar.ZIndex = 76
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
ChatInputBox.ZIndex = 77
ChatInputBox.Parent = ChatInputBar

local ChatSendBtn = Instance.new("TextButton")
ChatSendBtn.Size = UDim2.new(0, 46, 0, 26)
ChatSendBtn.Position = UDim2.new(1, -50, 0.5, -13)
ChatSendBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
ChatSendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatSendBtn.Text = "Gửi"
ChatSendBtn.TextSize = 10
ChatSendBtn.Font = FONT_HEAVY
ChatSendBtn.ZIndex = 78
ChatSendBtn.Parent = ChatInputBar
Instance.new("UICorner", ChatSendBtn).CornerRadius = UDim.new(0, 10)

local MsgContextMenu = Instance.new("Frame")
MsgContextMenu.Size = UDim2.new(1, -16, 0, 34)
MsgContextMenu.Position = UDim2.new(0, 8, 0, 52)
MsgContextMenu.BackgroundColor3 = Color3.fromRGB(34, 38, 56)
MsgContextMenu.BorderSizePixel = 0
MsgContextMenu.Visible = false
MsgContextMenu.ZIndex = 86
MsgContextMenu.Parent = ChatAppFrame
Instance.new("UICorner", MsgContextMenu).CornerRadius = UDim.new(0, 10)
local MsgMenuStroke = Instance.new("UIStroke")
MsgMenuStroke.Color = Color3.fromRGB(115, 195, 255)
MsgMenuStroke.Thickness = 1.2
MsgMenuStroke.Parent = MsgContextMenu

local selectedMsgId = nil
local activeReplyTarget = nil
local messageStore = {}
local chatOrderCounter = 0
local onlineUsersMap = {}
onlineUsersMap[tostring(LocalPlayer.UserId)] = os.clock()

local function clearReplyState()
    activeReplyTarget = nil
    ReplyPreviewBar.Visible = false
    ChatScroll.Size = UDim2.new(1, -12, 1, -114)
    ChatScroll.Position = UDim2.new(0, 6, 0, 48)
end

onButtonClicked(ReplyCancelBtn, clearReplyState)

local function getAvatarContent(userId)
    local numId = tonumber(userId) or LocalPlayer.UserId
    local content = ""
    pcall(function()
        content = Players:GetUserThumbnailAsync(numId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if content == "" then
        content = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", numId)
    end
    return content
end

local function refreshOnlineCountText()
    local nowClock = os.clock()
    local cnt = 0
    for uid, lastSeen in pairs(onlineUsersMap) do
        if (nowClock - lastSeen) <= 25 then
            cnt = cnt + 1
        else
            onlineUsersMap[uid] = nil
        end
    end
    local modeTag = (ChatEndpointURL ~= "") and "TOÀN CẦU" or "CÙNG PHÒNG"
    ChatOnlineLbl.Text = string.format("🟢 %d ONLINE (%s)", math.max(1, cnt), modeTag)
end

local function refreshReactionsDisplay(msgId)
    local entry = messageStore[msgId]
    if not entry or not entry.reactLabel then return end
    local parts = {}
    for emoji, cnt in pairs(entry.reactions) do
        if cnt and cnt > 0 then
            table.insert(parts, emoji .. " " .. tostring(cnt))
        end
    end
    if #parts > 0 then
        entry.reactLabel.Text = table.concat(parts, "  ")
        entry.reactLabel.Visible = true
    else
        entry.reactLabel.Text = ""
        entry.reactLabel.Visible = false
    end
end

-- ==========================================
-- KÊNH ĐỒNG BỘ CHAT (HTTP + DỰ PHƯƠNG PHÒNG)
-- ==========================================
local CHAT_WIRE_PREFIX = "\u{2063}[SCHAT]"

local function sendChatViaHttp(payloadTable)
    if ChatEndpointURL == "" or not httpRequest then return false end
    local ok, res = pcall(function()
        return httpRequest({
            Url = ChatEndpointURL,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode(payloadTable)
        })
    end)
    if ok and type(res) == "table" then
        local code = tonumber(res.StatusCode or res.Status or 200) or 200
        return code >= 200 and code < 300
    end
    return ok
end

local function pollChatViaHttp()
    if ChatEndpointURL == "" or not httpRequest then return nil end
    local ok, res = pcall(function()
        return httpRequest({
            Url = ChatEndpointURL,
            Method = "GET",
            Headers = { ["Accept"] = "application/json" }
        })
    end)
    if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
        local dOk, decoded = pcall(function()
            return HttpService:JSONDecode(res.Body)
        end)
        if dOk and type(decoded) == "table" then
            return decoded
        end
    end
    return nil
end

local function sendInRoomChatPacket(packet)
    pcall(function()
        local raw = CHAT_WIRE_PREFIX .. HttpService:JSONEncode(packet)
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TextChatService:FindFirstChild("TextChannels")
            local general = channels and channels:FindFirstChild("RBXGeneral")
            if general then
                general:SendAsync(raw)
            end
        else
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            local sayMsg = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
            if sayMsg then
                sayMsg:FireServer(raw, "All")
            end
        end
    end)
end

local function dispatchChatPacket(packet)
    packet.fromUserId = LocalPlayer.UserId
    packet.sentAt = os.time()

    if ChatEndpointURL ~= "" then
        task.spawn(function()
            sendChatViaHttp(packet)
        end)
    else
        sendInRoomChatPacket(packet)
        pcall(function()
            MessagingService:PublishAsync("ScriptChatBridge_v1", HttpService:JSONEncode(packet))
        end)
    end
end

local function applyReactionToMessage(msgId, emoji, broadcast)
    local entry = messageStore[msgId]
    if not entry then return end
    entry.reactions[emoji] = (entry.reactions[emoji] or 0) + 1
    refreshReactionsDisplay(msgId)
    if broadcast then
        dispatchChatPacket({
            kind = "react",
            msgId = msgId,
            emoji = emoji
        })
    end
end

local function removeMessageById(msgId, broadcast)
    local entry = messageStore[msgId]
    if not entry then return end
    if entry.uiRow and entry.uiRow.Parent then
        entry.uiRow:Destroy()
    end
    messageStore[msgId] = nil
    if selectedMsgId == msgId then
        selectedMsgId = nil
        MsgContextMenu.Visible = false
    end
    if activeReplyTarget and activeReplyTarget.id == msgId then
        clearReplyState()
    end
    task.defer(function()
        ChatScroll.CanvasSize = UDim2.new(0, 0, 0, ChatScrollLayout.AbsoluteContentSize.Y + 14)
    end)
    if broadcast then
        dispatchChatPacket({
            kind = "delete",
            msgId = msgId
        })
    end
end

local quickEmojis = { "👍", "❤️", "😂", "🔥" }
for i, emj in ipairs(quickEmojis) do
    local eb = Instance.new("TextButton")
    eb.Size = UDim2.new(0, 26, 0, 24)
    eb.Position = UDim2.new(0, 5 + (i - 1) * 29, 0.5, -12)
    eb.BackgroundColor3 = Color3.fromRGB(46, 52, 74)
    eb.TextColor3 = Color3.fromRGB(255, 255, 255)
    eb.Text = emj
    eb.TextSize = 12
    eb.Font = FONT_HEAVY
    eb.ZIndex = 87
    eb.Parent = MsgContextMenu
    Instance.new("UICorner", eb).CornerRadius = UDim.new(1, 0)
    onButtonClicked(eb, function()
        if selectedMsgId then
            applyReactionToMessage(selectedMsgId, emj, true)
        end
        MsgContextMenu.Visible = false
    end, 1.15)
end

local CtxReplyBtn = Instance.new("TextButton")
CtxReplyBtn.Size = UDim2.new(0, 56, 0, 24)
CtxReplyBtn.Position = UDim2.new(1, -104, 0.5, -12)
CtxReplyBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
CtxReplyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CtxReplyBtn.Text = "↩️ Trả lời"
CtxReplyBtn.TextSize = 8
CtxReplyBtn.Font = FONT_HEAVY
CtxReplyBtn.ZIndex = 87
CtxReplyBtn.Parent = MsgContextMenu
Instance.new("UICorner", CtxReplyBtn).CornerRadius = UDim.new(0, 6)

local CtxDeleteBtn = Instance.new("TextButton")
CtxDeleteBtn.Size = UDim2.new(0, 42, 0, 24)
CtxDeleteBtn.Position = UDim2.new(1, -45, 0.5, -12)
CtxDeleteBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 75)
CtxDeleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CtxDeleteBtn.Text = "🗑️ Xóa"
CtxDeleteBtn.TextSize = 8
CtxDeleteBtn.Font = FONT_HEAVY
CtxDeleteBtn.ZIndex = 87
CtxDeleteBtn.Parent = MsgContextMenu
Instance.new("UICorner", CtxDeleteBtn).CornerRadius = UDim.new(0, 6)

onButtonClicked(CtxReplyBtn, function()
    if selectedMsgId and messageStore[selectedMsgId] then
        local d = messageStore[selectedMsgId].data
        activeReplyTarget = {
            id = selectedMsgId,
            sender = d.senderName or "Người dùng",
            text = d.text or ""
        }
        ReplyPreviewText.Text = string.format("↩️ Trả lời %s: %s", activeReplyTarget.sender, activeReplyTarget.text)
        ReplyPreviewBar.Visible = true
        ChatScroll.Size = UDim2.new(1, -12, 1, -138)
        ChatScroll.Position = UDim2.new(0, 6, 0, 48)
    end
    MsgContextMenu.Visible = false
end)

onButtonClicked(CtxDeleteBtn, function()
    if selectedMsgId then
        local targetId = selectedMsgId
        MsgContextMenu.Visible = false
        promptDeleteConfirm(
            "Xóa tin nhắn?",
            "Tin nhắn này sẽ bị xóa khỏi khung chat.",
            function()
                removeMessageById(targetId, true)
            end
        )
    end
end)

local function attachHoldOrTap(targetObj, msgId)
    targetObj.Active = true
    local holdToken = 0

    targetObj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            holdToken = holdToken + 1
            local curToken = holdToken
            task.delay(0.38, function()
                if holdToken == curToken and messageStore[msgId] then
                    playClickSound(1.2)
                    selectedMsgId = msgId
                    MsgContextMenu.Visible = true
                end
            end)
        end
    end)

    targetObj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            holdToken = holdToken + 1
        end
    end)
end

local function renderChatMessage(msgData, shouldNotifySound)
    local msgId = tostring(msgData.msgId or HttpService:GenerateGUID(false))
    if messageStore[msgId] then return end

    local isOutgoing = (tonumber(msgData.userId) == LocalPlayer.UserId) or (msgData.isLocalSelf == true)
    chatOrderCounter = chatOrderCounter + 1

    if msgData.userId and tonumber(msgData.userId) ~= 1 then
        onlineUsersMap[tostring(msgData.userId)] = os.clock()
        refreshOnlineCountText()
    end

    local row = Instance.new("Frame")
    row.Name = "MsgRow_" .. msgId
    row.LayoutOrder = chatOrderCounter
    row.Size = UDim2.new(1, -4, 0, 56)
    row.BackgroundTransparency = 1
    row.ZIndex = 77
    row.Parent = ChatScroll

    local avatarImg = Instance.new("ImageLabel")
    avatarImg.Size = UDim2.new(0, 26, 0, 26)
    avatarImg.Position = isOutgoing and UDim2.new(1, -26, 0, 2) or UDim2.new(0, 0, 0, 2)
    avatarImg.BackgroundColor3 = Color3.fromRGB(36, 40, 58)
    avatarImg.Image = getAvatarContent(msgData.userId)
    avatarImg.ZIndex = 78
    avatarImg.Parent = row
    Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)

    local bubbleWidth = 176
    local bubble = Instance.new("Frame")
    bubble.Size = UDim2.new(0, bubbleWidth, 0, 44)
    bubble.Position = UDim2.new(isOutgoing and 1 or 0, isOutgoing and -(bubbleWidth + 32) or 32, 0, 0)
    bubble.BackgroundColor3 = isOutgoing and Color3.fromRGB(24, 118, 242) or Color3.fromRGB(38, 42, 60)
    bubble.BorderSizePixel = 0
    bubble.ZIndex = 78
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
    metaLbl.ZIndex = 79
    metaLbl.Parent = bubble

    local yOffset = 16
    if msgData.replyTo and tostring(msgData.replyTo.text or "") ~= "" then
        local quoteLbl = Instance.new("TextLabel")
        quoteLbl.Size = UDim2.new(1, -12, 0, 15)
        quoteLbl.Position = UDim2.new(0, 6, 0, yOffset)
        quoteLbl.BackgroundColor3 = isOutgoing and Color3.fromRGB(16, 86, 185) or Color3.fromRGB(28, 31, 45)
        quoteLbl.TextColor3 = Color3.fromRGB(220, 235, 255)
        quoteLbl.TextSize = 8
        quoteLbl.Font = FONT_BOLD
        quoteLbl.TextXAlignment = Enum.TextXAlignment.Left
        quoteLbl.TextTruncate = Enum.TextTruncate.AtEnd
        quoteLbl.Text = " ↩️ " .. tostring(msgData.replyTo.sender or "") .. ": " .. tostring(msgData.replyTo.text or "")
        quoteLbl.ZIndex = 79
        quoteLbl.Parent = bubble
        Instance.new("UICorner", quoteLbl).CornerRadius = UDim.new(0, 5)
        yOffset = yOffset + 17
    end

    local bodyLbl = Instance.new("TextLabel")
    bodyLbl.Size = UDim2.new(1, -12, 0, 20)
    bodyLbl.Position = UDim2.new(0, 6, 0, yOffset)
    bodyLbl.BackgroundTransparency = 1
    bodyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    bodyLbl.TextSize = 10
    bodyLbl.Font = FONT_HEAVY
    bodyLbl.TextWrapped = true
    bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
    bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
    bodyLbl.Text = tostring(msgData.text or "")
    bodyLbl.ZIndex = 79
    bodyLbl.Parent = bubble

    local reactLbl = Instance.new("TextLabel")
    reactLbl.Size = UDim2.new(0, bubbleWidth, 0, 15)
    reactLbl.Position = UDim2.new(isOutgoing and 1 or 0, isOutgoing and -(bubbleWidth + 32) or 32, 1, -15)
    reactLbl.BackgroundColor3 = Color3.fromRGB(30, 34, 48)
    reactLbl.TextColor3 = Color3.fromRGB(255, 235, 130)
    reactLbl.TextSize = 9
    reactLbl.Font = FONT_HEAVY
    reactLbl.TextXAlignment = isOutgoing and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    reactLbl.Text = ""
    reactLbl.Visible = false
    reactLbl.ZIndex = 80
    reactLbl.Parent = row
    Instance.new("UICorner", reactLbl).CornerRadius = UDim.new(0, 7)

    messageStore[msgId] = {
        uiRow = row,
        data = msgData,
        reactions = {},
        reactLabel = reactLbl
    }

    if type(msgData.reactions) == "table" then
        for emoji, cnt in pairs(msgData.reactions) do
            messageStore[msgId].reactions[emoji] = tonumber(cnt) or 0
        end
        refreshReactionsDisplay(msgId)
    end

    attachHoldOrTap(bubble, msgId)
    attachHoldOrTap(row, msgId)

    if shouldNotifySound and not isOutgoing then
        playClickSound(1.25)
    end

    task.defer(function()
        local textH = math.max(18, bodyLbl.TextBounds.Y + 4)
        bodyLbl.Size = UDim2.new(1, -12, 0, textH)
        local bubbleH = yOffset + textH + 6
        bubble.Size = UDim2.new(0, bubbleWidth, 0, bubbleH)
        row.Size = UDim2.new(1, -4, 0, bubbleH + 16)
        ChatScroll.CanvasSize = UDim2.new(0, 0, 0, ChatScrollLayout.AbsoluteContentSize.Y + 14)
        ChatScroll.CanvasPosition = Vector2.new(0, math.max(0, ChatScroll.CanvasSize.Y.Offset - ChatScroll.AbsoluteSize.Y))
    end)
end

local processedPacketIds = {}
local function handleIncomingPacket(payload)
    if type(payload) ~= "table" then return end
    if payload.packetId then
        if processedPacketIds[payload.packetId] then return end
        processedPacketIds[payload.packetId] = true
    end

    local senderUid = payload.fromUserId or payload.userId or (payload.msgData and payload.msgData.userId)
    if senderUid and tonumber(senderUid) ~= 1 then
        onlineUsersMap[tostring(senderUid)] = os.clock()
        refreshOnlineCountText()
    end

    if payload.kind == "chat" and payload.msgData then
        renderChatMessage(payload.msgData, true)
    elseif payload.kind == "react" and payload.msgId and payload.emoji then
        if tonumber(senderUid) ~= LocalPlayer.UserId then
            applyReactionToMessage(payload.msgId, payload.emoji, false)
        end
    elseif payload.kind == "delete" and payload.msgId then
        removeMessageById(payload.msgId, false)
    end
end

-- Lắng nghe kênh chat cùng phòng (TextChatService / Legacy Chat)
local function bindInRoomChatReceiver()
    pcall(function()
        TextChatService.MessageReceived:Connect(function(textChatMessage)
            local txt = tostring(textChatMessage.Text or "")
            if string.sub(txt, 1, #CHAT_WIRE_PREFIX) == CHAT_WIRE_PREFIX then
                local jsonStr = string.sub(txt, #CHAT_WIRE_PREFIX + 1)
                local ok, packet = pcall(function()
                    return HttpService:JSONDecode(jsonStr)
                end)
                if ok and type(packet) == "table" then
                    handleIncomingPacket(packet)
                end
            end
        end)
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        plr.Chatted:Connect(function(msg)
            if string.sub(msg, 1, #CHAT_WIRE_PREFIX) == CHAT_WIRE_PREFIX then
                local jsonStr = string.sub(msg, #CHAT_WIRE_PREFIX + 1)
                local ok, packet = pcall(function()
                    return HttpService:JSONDecode(jsonStr)
                end)
                if ok and type(packet) == "table" then
                    handleIncomingPacket(packet)
                end
            end
        end)
    end

    Players.PlayerAdded:Connect(function(plr)
        plr.Chatted:Connect(function(msg)
            if string.sub(msg, 1, #CHAT_WIRE_PREFIX) == CHAT_WIRE_PREFIX then
                local jsonStr = string.sub(msg, #CHAT_WIRE_PREFIX + 1)
                local ok, packet = pcall(function()
                    return HttpService:JSONDecode(jsonStr)
                end)
                if ok and type(packet) == "table" then
                    handleIncomingPacket(packet)
                end
            end
        end)
    end)
end

bindInRoomChatReceiver()

pcall(function()
    MessagingService:SubscribeAsync("ScriptChatBridge_v1", function(msg)
        if type(msg.Data) ~= "string" then return end
        local ok, payload = pcall(function()
            return HttpService:JSONDecode(msg.Data)
        end)
        if ok and type(payload) == "table" then
            task.defer(function()
                handleIncomingPacket(payload)
            end)
        end
    end)
end)

local function broadcastPresence()
    onlineUsersMap[tostring(LocalPlayer.UserId)] = os.clock()
    refreshOnlineCountText()
    dispatchChatPacket({
        packetId = "p_" .. tostring(LocalPlayer.UserId) .. "_" .. tostring(math.floor(os.clock())),
        kind = "presence",
        userId = LocalPlayer.UserId
    })
end

-- Vòng lặp đồng bộ tin nhắn & online (HTTP polling nếu có ChatEndpointURL, hoặc heartbeat cùng phòng)
task.spawn(function()
    while isRunning do
        broadcastPresence()
        if ChatEndpointURL ~= "" then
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
    senderName = "Hệ thống",
    text = (ChatEndpointURL ~= "")
        and "Đã bật chat toàn cầu HTTP. Nhấn giữ tin nhắn để thả icon, trả lời hoặc xóa."
        or "Đang dùng chat cùng phòng (điền ChatEndpointURL để chat xuyên mọi server).",
    timeStr = getVnShortTime()
}, false)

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
        replyTo = activeReplyTarget
    }
    clearReplyState()
    renderChatMessage(msgPayload, false)

    dispatchChatPacket({
        packetId = "c_" .. msgPayload.msgId,
        kind = "chat",
        msgData = msgPayload
    })

    setLiveAction("Đã gửi tin nhắn: " .. msg:sub(1, 18), Color3.fromRGB(68, 224, 125))
end

onButtonClicked(ChatSendBtn, sendChatMessage, 1.1)
ChatInputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        playClickSound(1.1)
        sendChatMessage()
    end
end)

onButtonClicked(ChatIconBtn, function()
    ChatAppFrame.Visible = not ChatAppFrame.Visible
    MsgContextMenu.Visible = false
    if ChatAppFrame.Visible then
        broadcastPresence()
    end
    setLiveAction(ChatAppFrame.Visible and "Đã mở app nhắn tin" or "Đã đóng app nhắn tin", Color3.fromRGB(90, 185, 255))
end, 1.05)

onButtonClicked(ChatCloseBtn, function()
    ChatAppFrame.Visible = false
    MsgContextMenu.Visible = false
end)

-- ==========================================
-- DYNAMIC ISLAND: CHỈ GIỜ VN MÀU VÀNG BÊN PHẢI, DẤU : NHẤP NHÁY TỪNG GIÂY
-- ==========================================
local DynamicIsland = Instance.new("Frame")
DynamicIsland.Name = "DynamicIslandClock"
DynamicIsland.AnchorPoint = Vector2.new(0.5, 0)
DynamicIsland.Position = UDim2.new(0.5, 0, 0, 6)
DynamicIsland.Size = UDim2.new(0, 152, 0, 32)
DynamicIsland.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DynamicIsland.BorderSizePixel = 0
DynamicIsland.Visible = true
DynamicIsland.ZIndex = 80
DynamicIsland.Parent = ScreenGui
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

-- ==========================================
-- INTRO (HIỂN THỊ CHUẨN THỜI GIAN THỰC)
-- ==========================================
local IntroRectFrame = Instance.new("Frame")
IntroRectFrame.Name = "IntroHorizontalRect"
IntroRectFrame.AnchorPoint = Vector2.new(0.5, 0.5)
IntroRectFrame.Size = UDim2.new(0, 300, 0, 122)
IntroRectFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
IntroRectFrame.BackgroundColor3 = Color3.fromRGB(10, 16, 28)
IntroRectFrame.BorderSizePixel = 0
IntroRectFrame.ZIndex = 120
IntroRectFrame.Parent = ScreenGui
Instance.new("UICorner", IntroRectFrame).CornerRadius = UDim.new(0, 16)

local IntroStroke = Instance.new("UIStroke")
IntroStroke.Color = Color3.fromRGB(115, 195, 255)
IntroStroke.Thickness = 1.5
IntroStroke.Parent = IntroRectFrame

local IntroLabel = Instance.new("TextLabel")
IntroLabel.Size = UDim2.new(1, -20, 0, 20)
IntroLabel.Position = UDim2.new(0, 10, 0, 10)
IntroLabel.BackgroundTransparency = 1
IntroLabel.Text = "✦ INTRO ORBIT CORE"
IntroLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
IntroLabel.TextSize = 11
IntroLabel.Font = FONT_HEAVY
IntroLabel.TextXAlignment = Enum.TextXAlignment.Left
IntroLabel.ZIndex = 121
IntroLabel.Parent = IntroRectFrame

local IntroBarBg = Instance.new("Frame")
IntroBarBg.Size = UDim2.new(1, -20, 0, 8)
IntroBarBg.Position = UDim2.new(0, 10, 0, 54)
IntroBarBg.BackgroundColor3 = Color3.fromRGB(22, 30, 48)
IntroBarBg.BorderSizePixel = 0
IntroBarBg.ZIndex = 121
IntroBarBg.Parent = IntroRectFrame
Instance.new("UICorner", IntroBarBg).CornerRadius = UDim.new(1, 0)

local IntroBarFill = Instance.new("Frame")
IntroBarFill.Size = UDim2.new(0, 0, 1, 0)
IntroBarFill.BackgroundColor3 = Color3.fromRGB(255, 220, 50)
IntroBarFill.BorderSizePixel = 0
IntroBarFill.ZIndex = 122
IntroBarFill.Parent = IntroBarBg
Instance.new("UICorner", IntroBarFill).CornerRadius = UDim.new(1, 0)

local IntroSubLabel = Instance.new("TextLabel")
IntroSubLabel.Size = UDim2.new(1, -20, 0, 20)
IntroSubLabel.Position = UDim2.new(0, 10, 0, 74)
IntroSubLabel.BackgroundTransparency = 1
IntroSubLabel.Text = "Đang tải giao diện... 0%"
IntroSubLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
IntroSubLabel.TextSize = 10
IntroSubLabel.Font = FONT_HEAVY
IntroSubLabel.TextXAlignment = Enum.TextXAlignment.Left
IntroSubLabel.ZIndex = 121
IntroSubLabel.Parent = IntroRectFrame

local openTab

task.spawn(function()
    task.wait(0.15)
    local totalSteps = 30
    for step = 1, totalSteps do
        local ratio = step / totalSteps
        IntroBarFill.Size = UDim2.new(ratio, 0, 1, 0)
        IntroSubLabel.Text = string.format("Đang tải giao diện... %d%%", math.floor(ratio * 100))
        task.wait(0.05)
    end

    task.wait(0.2)
    if IntroRectFrame and IntroRectFrame.Parent then
        IntroRectFrame:Destroy()
    end

    isUiReady = true
    if openTab then openTab("home") end
    FloatingDock.Visible = true
    MainFrame.Visible = true
    isMenuVisible = true
    setLiveAction("Đã tải xong menu - Sẵn sàng hoạt động", Color3.fromRGB(46, 204, 113))
end)

local CONTENT_TOP_Y = 27
local CONTENT_HEIGHT = 225

-- ==========================================
-- TAB HOME
-- ==========================================
local HomeContent = Instance.new("ScrollingFrame")
HomeContent.Size = UDim2.new(1, -10, 0, CONTENT_HEIGHT)
HomeContent.Position = UDim2.new(0, 5, 0, CONTENT_TOP_Y)
HomeContent.BackgroundTransparency = 1
HomeContent.BorderSizePixel = 0
HomeContent.CanvasSize = UDim2.new(0, 0, 0, 220)
HomeContent.ScrollBarThickness = 3
HomeContent.ScrollBarImageColor3 = Color3.fromRGB(145, 160, 205)
HomeContent.Visible = true
HomeContent.ZIndex = 12
HomeContent.Parent = MainFrame

local HomeInfoCard = Instance.new("TextLabel")
HomeInfoCard.Size = UDim2.new(1, -4, 0, 82)
HomeInfoCard.Position = UDim2.new(0, 0, 0, 0)
HomeInfoCard.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
HomeInfoCard.TextColor3 = Color3.fromRGB(255, 255, 255)
HomeInfoCard.TextSize = 10
HomeInfoCard.Font = FONT_HEAVY
HomeInfoCard.TextWrapped = true
HomeInfoCard.TextXAlignment = Enum.TextXAlignment.Left
HomeInfoCard.TextYAlignment = Enum.TextYAlignment.Top
HomeInfoCard.Text = " 🏠 TỔNG QUAN HỆ THỐNG\n Đang tải thông tin server..."
HomeInfoCard.ZIndex = 13
HomeInfoCard.Parent = HomeContent
Instance.new("UICorner", HomeInfoCard).CornerRadius = UDim.new(0, 8)

local HomeJobBox = Instance.new("TextBox")
HomeJobBox.Size = UDim2.new(1, -4, 0, 26)
HomeJobBox.Position = UDim2.new(0, 0, 0, 87)
HomeJobBox.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
HomeJobBox.TextColor3 = Color3.fromRGB(125, 220, 255)
HomeJobBox.TextSize = 9
HomeJobBox.Font = FONT_HEAVY
HomeJobBox.TextEditable = false
HomeJobBox.ClearTextOnFocus = false
HomeJobBox.Text = tostring(game.JobId ~= "" and game.JobId or "Studio / Local")
HomeJobBox.ZIndex = 13
HomeJobBox.Parent = HomeContent
Instance.new("UICorner", HomeJobBox).CornerRadius = UDim.new(0, 7)

local HomeCopyJobBtn = Instance.new("TextButton")
HomeCopyJobBtn.Size = UDim2.new(1, -4, 0, 28)
HomeCopyJobBtn.Position = UDim2.new(0, 0, 0, 118)
HomeCopyJobBtn.BackgroundColor3 = Color3.fromRGB(61, 139, 255)
HomeCopyJobBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HomeCopyJobBtn.TextSize = 9
HomeCopyJobBtn.Font = FONT_HEAVY
HomeCopyJobBtn.Text = "📋 COPY JOBID SEVER HIỆN TẠI"
HomeCopyJobBtn.ZIndex = 13
HomeCopyJobBtn.Parent = HomeContent
Instance.new("UICorner", HomeCopyJobBtn).CornerRadius = UDim.new(0, 8)

local HomeQuickHopBtn = Instance.new("TextButton")
HomeQuickHopBtn.Size = UDim2.new(1, -4, 0, 28)
HomeQuickHopBtn.Position = UDim2.new(0, 0, 0, 151)
HomeQuickHopBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
HomeQuickHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HomeQuickHopBtn.TextSize = 9
HomeQuickHopBtn.Font = FONT_HEAVY
HomeQuickHopBtn.Text = "🌐 MỞ TAB HOP SEVER"
HomeQuickHopBtn.ZIndex = 13
HomeQuickHopBtn.Parent = HomeContent
Instance.new("UICorner", HomeQuickHopBtn).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- TAB HOP SEVER (ĐÃ CẬP NHẬT FALLBACK 773)
-- ==========================================
local HopContent = Instance.new("ScrollingFrame")
HopContent.Size = UDim2.new(1, -10, 0, CONTENT_HEIGHT)
HopContent.Position = UDim2.new(0, 5, 0, CONTENT_TOP_Y)
HopContent.BackgroundTransparency = 1
HopContent.BorderSizePixel = 0
HopContent.ScrollingDirection = Enum.ScrollingDirection.Y
HopContent.CanvasSize = UDim2.new(0, 0, 0, 315)
HopContent.ScrollBarThickness = 3
HopContent.ScrollBarImageColor3 = Color3.fromRGB(145, 160, 205)
HopContent.Visible = false
HopContent.ZIndex = 12
HopContent.Parent = MainFrame

local HopStatusLabel = Instance.new("TextLabel")
HopStatusLabel.Size = UDim2.new(1, -4, 0, 30)
HopStatusLabel.Position = UDim2.new(0, 0, 0, 0)
HopStatusLabel.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
HopStatusLabel.TextColor3 = Color3.fromRGB(255, 240, 140)
HopStatusLabel.TextSize = 8
HopStatusLabel.Font = FONT_HEAVY
HopStatusLabel.TextWrapped = true
HopStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
HopStatusLabel.TextYAlignment = Enum.TextYAlignment.Center
HopStatusLabel.Text = " 🌐 CHỌN LOẠI SEVER ĐỂ TÌM DANH SÁCH"
HopStatusLabel.ZIndex = 13
HopStatusLabel.Parent = HopContent
Instance.new("UICorner", HopStatusLabel).CornerRadius = UDim.new(0, 7)

local Hop1PlayerBtn = Instance.new("TextButton")
Hop1PlayerBtn.Size = UDim2.new(0.32, -2, 0, 24)
Hop1PlayerBtn.Position = UDim2.new(0, 0, 0, 34)
Hop1PlayerBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
Hop1PlayerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
Hop1PlayerBtn.TextSize = 8
Hop1PlayerBtn.Font = FONT_HEAVY
Hop1PlayerBtn.Text = "👤 ÍT NGƯỜI"
Hop1PlayerBtn.ZIndex = 13
Hop1PlayerBtn.Parent = HopContent
Instance.new("UICorner", Hop1PlayerBtn).CornerRadius = UDim.new(0, 6)

local HopLowPingBtn = Instance.new("TextButton")
HopLowPingBtn.Size = UDim2.new(0.32, -2, 0, 24)
HopLowPingBtn.Position = UDim2.new(0.34, -1, 0, 34)
HopLowPingBtn.BackgroundColor3 = Color3.fromRGB(61, 139, 255)
HopLowPingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
Hop1PlayerBtn.TextSize = 8
HopLowPingBtn.TextSize = 8
HopLowPingBtn.Font = FONT_HEAVY
HopLowPingBtn.Text = "⚡ PING THẤP"
HopLowPingBtn.ZIndex = 13
HopLowPingBtn.Parent = HopContent
Instance.new("UICorner", HopLowPingBtn).CornerRadius = UDim.new(0, 6)

local HopOldServerBtn = Instance.new("TextButton")
HopOldServerBtn.Size = UDim2.new(0.32, -2, 0, 24)
HopOldServerBtn.Position = UDim2.new(0.68, -1, 0, 34)
HopOldServerBtn.BackgroundColor3 = Color3.fromRGB(155, 89, 182)
HopOldServerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HopOldServerBtn.TextSize = 8
HopOldServerBtn.Font = FONT_HEAVY
HopOldServerBtn.Text = "🕰️ SEVER CŨ"
HopOldServerBtn.ZIndex = 13
HopOldServerBtn.Parent = HopContent
Instance.new("UICorner", HopOldServerBtn).CornerRadius = UDim.new(0, 6)

local CopyCurrentJobBtn = Instance.new("TextButton")
CopyCurrentJobBtn.Size = UDim2.new(1, -4, 0, 22)
CopyCurrentJobBtn.Position = UDim2.new(0, 0, 0, 62)
CopyCurrentJobBtn.BackgroundColor3 = Color3.fromRGB(230, 126, 34)
CopyCurrentJobBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopyCurrentJobBtn.TextSize = 8
CopyCurrentJobBtn.Font = FONT_HEAVY
CopyCurrentJobBtn.Text = "📋 COPY JOBID SEVER HIỆN TẠI"
CopyCurrentJobBtn.ZIndex = 13
CopyCurrentJobBtn.Parent = HopContent
Instance.new("UICorner", CopyCurrentJobBtn).CornerRadius = UDim.new(0, 6)

local PasteJobInput = Instance.new("TextBox")
PasteJobInput.Size = UDim2.new(1, -58, 0, 24)
PasteJobInput.Position = UDim2.new(0, 0, 0, 88)
PasteJobInput.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
PasteJobInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PasteJobInput.PlaceholderColor3 = Color3.fromRGB(185, 192, 215)
PasteJobInput.PlaceholderText = "📌 DÁN JOBID..."
PasteJobInput.Text = ""
PasteJobInput.TextSize = 9
PasteJobInput.Font = FONT_HEAVY
PasteJobInput.ClearTextOnFocus = false
PasteJobInput.ZIndex = 13
PasteJobInput.Parent = HopContent
Instance.new("UICorner", PasteJobInput).CornerRadius = UDim.new(0, 6)

local JoinJobBtn = Instance.new("TextButton")
JoinJobBtn.Size = UDim2.new(0, 50, 0, 24)
JoinJobBtn.Position = UDim2.new(1, -54, 0, 88)
JoinJobBtn.BackgroundColor3 = Color3.fromRGB(31, 184, 154)
JoinJobBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
JoinJobBtn.TextSize = 9
JoinJobBtn.Font = FONT_HEAVY
JoinJobBtn.Text = "🚀 JOIN"
JoinJobBtn.ZIndex = 13
JoinJobBtn.Parent = HopContent
Instance.new("UICorner", JoinJobBtn).CornerRadius = UDim.new(0, 6)

local ServerListFrame = Instance.new("ScrollingFrame")
ServerListFrame.Size = UDim2.new(1, -4, 0, 106)
ServerListFrame.Position = UDim2.new(0, 0, 0, 116)
ServerListFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 38)
ServerListFrame.BorderSizePixel = 0
ServerListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ServerListFrame.ScrollBarThickness = 3
ServerListFrame.ZIndex = 13
ServerListFrame.Parent = HopContent
Instance.new("UICorner", ServerListFrame).CornerRadius = UDim.new(0, 7)

local ServerListLayout = Instance.new("UIListLayout")
ServerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ServerListLayout.Padding = UDim.new(0, 4)
ServerListLayout.Parent = ServerListFrame

local isHopping = false
local lastHopTag = "SEVER"
local function setHopStatus(msg)
    HopStatusLabel.Text = " " .. tostring(msg)
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
    if player == LocalPlayer then
        setHopStatus(string.format(
            "❌ %s FAIL (%s): %s",
            tostring(lastHopTag),
            tostring(teleportResult and teleportResult.Name or teleportResult),
            tostring(errorMessage or "Không rõ")
        ))
    end
end)

local function rawHttpGet(url)
    if httpRequest then
        local ok, res = pcall(function()
            return httpRequest({
                Url = url,
                Method = "GET",
                Headers = {
                    ["Accept"] = "application/json",
                    ["User-Agent"] = "Mozilla/5.0"
                }
            })
        end)
        if ok and type(res) == "table" then
            local statusCode = tonumber(res.StatusCode or res.Status or 0) or 0
            local body = tostring(res.Body or "")
            if body ~= "" then
                return body, statusCode
            end
            return nil, "HTTP " .. tostring(statusCode)
        end
    end

    if RunService:IsStudio() then
        local gOk, gBody = pcall(function()
            return HttpService:GetAsync(url, false)
        end)
        if gOk and type(gBody) == "string" and gBody ~= "" then
            return gBody, 200
        end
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

        local dOk, decoded = pcall(function()
            return HttpService:JSONDecode(body)
        end)

        if not dOk or type(decoded) ~= "table" then
            if #allServers > 0 then break end
            return nil, "BỊ CHẶN / TRẢ VỀ KHÔNG PHẢI JSON"
        end

        if type(decoded.errors) == "table" and #decoded.errors > 0 then
            local errItem = decoded.errors[1]
            local code = errItem and errItem.code or "?"
            local msg = errItem and errItem.message or "API ERROR"
            if #allServers > 0 then break end
            return nil, string.format("ROBLOX ERR %s: %s", tostring(code), tostring(msg))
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
        setHopStatus("🔄 ĐANG ĐỔI SEVER TỰ ĐỘNG...")
        local ok1, err1 = pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        if ok1 then return true end
        local ok2, err2 = pcall(function()
            TeleportService:Teleport(game.PlaceId)
        end)
        if ok2 then return true end
        setHopStatus("❌ KHÔNG THỂ TELEPORT: " .. tostring(err2 or err1))
        return false
    end

    if cleanId == "" then
        tryStandardTeleport()
        return
    end

    setHopStatus("🔄 ĐANG JOIN " .. lastHopTag .. "...")
    setLiveAction("Đang Join " .. lastHopTag, Color3.fromRGB(46, 204, 113))
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, cleanId, LocalPlayer)
    end)
    if not ok then
        setHopStatus("⚠️ LỖI JOBID (" .. tostring(err):sub(1, 20) .. ") -> ĐỔI SEVER...")
        task.wait(0.35)
        tryStandardTeleport()
    end
end

local function renderServerList(serverRows, titlePrefix)
    for _, child in ipairs(ServerListFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local count = #serverRows
    for idx, srv in ipairs(serverRows) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -4, 0, 34)
        row.BackgroundColor3 = Color3.fromRGB(38, 42, 60)
        row.BorderSizePixel = 0
        row.LayoutOrder = idx
        row.ZIndex = 14
        row.Parent = ServerListFrame
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -52, 1, 0)
        lbl.Position = UDim2.new(0, 5, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextSize = 9
        lbl.Font = FONT_HEAVY
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextWrapped = true
        lbl.Text = string.format(
            "SEVER %d: %s NGƯỜI | %sMS\nID: %s",
            idx,
            tostring(srv.playing or "?"),
            tostring(srv.ping or "?"),
            tostring(srv.id):sub(1, 12) .. "..."
        )
        lbl.ZIndex = 15
        lbl.Parent = row

        local joinBtn = Instance.new("TextButton")
        joinBtn.Size = UDim2.new(0, 44, 0, 22)
        joinBtn.Position = UDim2.new(1, -48, 0.5, -11)
        joinBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
        joinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        joinBtn.TextSize = 9
        joinBtn.Font = FONT_HEAVY
        joinBtn.Text = "JOIN"
        joinBtn.ZIndex = 15
        joinBtn.Parent = row
        Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 5)

        local srvId = tostring(srv.id)
        onButtonClicked(joinBtn, function()
            PasteJobInput.Text = srvId
            teleportToJob(srvId, "SEVER " .. idx)
        end)
    end

    ServerListFrame.CanvasSize = UDim2.new(0, 0, 0, count * 38 + 6)
    local doneMsg = string.format("%s: TÌM THẤY %d SEVER", string.upper(titlePrefix), count)
    setHopStatus(doneMsg)
    setLiveAction("Đã tải xong " .. doneMsg, Color3.fromRGB(46, 204, 113))
end

local function loadServersByMode(mode)
    if isHopping then return end
    isHopping = true
    local modeName = mode == "one_player" and "SEVER ÍT NGƯỜI" or (mode == "low_ping" and "SEVER PING THẤP" or "SEVER CŨ")
    setHopStatus("🔍 ĐANG TẢI " .. modeName .. "...")
    setLiveAction("Đang tải danh sách " .. modeName .. "...", Color3.fromRGB(130, 215, 255))

    task.spawn(function()
        local sortOrder = (mode == "old_server") and "Desc" or "Asc"
        local servers, err = fetchPublicServers(3, sortOrder)
        if not servers then
            setHopStatus("⚠️ " .. tostring(err))
            setLiveAction("Chưa tải được danh sách: " .. tostring(err), Color3.fromRGB(255, 195, 80))
            isHopping = false
            return
        end

        if #servers == 0 then
            setHopStatus("⚠️ GAME KHÔNG CÓ SERVER CÔNG KHAI KHÁC")
            isHopping = false
            return
        end

        local list = {}
        if mode == "one_player" then
            table.sort(servers, function(a, b)
                return (tonumber(a.playing) or 999999) < (tonumber(b.playing) or 999999)
            end)
            for i = 1, math.min(20, #servers) do
                table.insert(list, servers[i])
            end
            renderServerList(list, "👤 ÍT NGƯỜI")
        elseif mode == "low_ping" then
            for _, srv in ipairs(servers) do
                if srv.ping ~= nil then
                    table.insert(list, srv)
                end
            end
            table.sort(list, function(a, b)
                return (tonumber(a.ping) or 999999) < (tonumber(b.ping) or 999999)
            end)
            local topLow = {}
            for i = 1, math.min(20, #list) do
                table.insert(topLow, list[i])
            end
            renderServerList(topLow, "⚡ PING THẤP")
        elseif mode == "old_server" then
            for i = 1, math.min(20, #servers) do
                table.insert(list, servers[i])
            end
            renderServerList(list, "🕰️ SEVER CŨ")
        end

        isHopping = false
    end)
end

local function copyJobToClipboard()
    local curId = tostring(game.JobId ~= "" and game.JobId or "Studio / Local")
    local copied = false
    if setclipboard then
        pcall(function()
            setclipboard(curId)
            copied = true
        end)
    elseif toclipboard then
        pcall(function()
            toclipboard(curId)
            copied = true
        end)
    end
    PasteJobInput.Text = curId
    if copied then
        setHopStatus("📋 ĐÃ COPY JOBID: " .. curId:sub(1, 16))
        setLiveAction("Đã copy JobId: " .. curId:sub(1, 16), Color3.fromRGB(46, 204, 113))
    else
        setHopStatus("📌 ĐÃ ĐIỀN JOBID: " .. curId:sub(1, 16))
        setLiveAction("Đã điền JobId hiện tại", Color3.fromRGB(130, 215, 255))
    end
end

onButtonClicked(Hop1PlayerBtn, function() loadServersByMode("one_player") end)
onButtonClicked(HopLowPingBtn, function() loadServersByMode("low_ping") end)
onButtonClicked(HopOldServerBtn, function() loadServersByMode("old_server") end)
onButtonClicked(CopyCurrentJobBtn, copyJobToClipboard)
onButtonClicked(HomeCopyJobBtn, copyJobToClipboard)
onButtonClicked(JoinJobBtn, function()
    teleportToJob(PasteJobInput.Text, "JOBID ĐÃ DÁN")
end)

-- ==========================================
-- TAB HUB: CHẠY ĐÚNG SCRIPT BẠN THÊM VÀO CUSTOMHUBSCRIPTS
-- ==========================================
local HubContent = Instance.new("ScrollingFrame")
HubContent.Size = UDim2.new(1, -10, 0, CONTENT_HEIGHT)
HubContent.Position = UDim2.new(0, 5, 0, CONTENT_TOP_Y)
HubContent.BackgroundTransparency = 1
HubContent.BorderSizePixel = 0
HubContent.ScrollingDirection = Enum.ScrollingDirection.Y
HubContent.CanvasSize = UDim2.new(0, 0, 0, 250)
HubContent.ScrollBarThickness = 3
HubContent.ScrollBarImageColor3 = Color3.fromRGB(145, 160, 205)
HubContent.Visible = false
HubContent.ZIndex = 12
HubContent.Parent = MainFrame

local HubLayout = Instance.new("UIListLayout")
HubLayout.SortOrder = Enum.SortOrder.LayoutOrder
HubLayout.Padding = UDim.new(0, 5)
HubLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HubLayout.Parent = HubContent

local HubStatusBanner = Instance.new("TextLabel")
HubStatusBanner.LayoutOrder = 0
HubStatusBanner.Size = UDim2.new(1, -4, 0, 24)
HubStatusBanner.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
HubStatusBanner.TextColor3 = Color3.fromRGB(130, 235, 185)
HubStatusBanner.TextSize = 8
HubStatusBanner.Font = FONT_HEAVY
HubStatusBanner.TextXAlignment = Enum.TextXAlignment.Left
HubStatusBanner.Text = " 🚀 CHỌN SCRIPT TÙY CHỈNH ĐỂ CHẠY"
HubStatusBanner.ZIndex = 13
HubStatusBanner.Parent = HubContent
Instance.new("UICorner", HubStatusBanner).CornerRadius = UDim.new(0, 7)

local function executeHubItem(item)
    if item.type == "url" and type(item.url) == "string" and item.url ~= "" then
        local src = game:HttpGet(item.url)
        local fn = loadstring(src)
        if type(fn) == "function" then
            fn()
        end
    elseif type(item.run) == "function" then
        item.run()
    end
end

for idx, item in ipairs(CustomHubScripts) do
    local row = Instance.new("Frame")
    row.LayoutOrder = idx
    row.Size = UDim2.new(1, -4, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(34, 37, 52)
    row.BorderSizePixel = 0
    row.ZIndex = 13
    row.Parent = HubContent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local infoLbl = Instance.new("TextLabel")
    infoLbl.Size = UDim2.new(1, -56, 1, 0)
    infoLbl.Position = UDim2.new(0, 6, 0, 0)
    infoLbl.BackgroundTransparency = 1
    infoLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    infoLbl.TextSize = 8
    infoLbl.Font = FONT_HEAVY
    infoLbl.TextXAlignment = Enum.TextXAlignment.Left
    infoLbl.TextWrapped = true
    infoLbl.Text = string.format("📜 %s\n   %s", tostring(item.name or "Script"), tostring(item.desc or ""))
    infoLbl.ZIndex = 14
    infoLbl.Parent = row

    local runBtn = Instance.new("TextButton")
    runBtn.Size = UDim2.new(0, 46, 0, 24)
    runBtn.Position = UDim2.new(1, -50, 0.5, -12)
    runBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    runBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    runBtn.TextSize = 8
    runBtn.Font = FONT_HEAVY
    runBtn.Text = "CHẠY"
    runBtn.ZIndex = 15
    runBtn.Parent = row
    Instance.new("UICorner", runBtn).CornerRadius = UDim.new(0, 6)

    onButtonClicked(runBtn, function()
        local sName = tostring(item.name or "Script")
        HubStatusBanner.Text = " ⚡ ĐANG CHẠY: " .. sName
        setLiveAction("Đang chạy script: " .. sName, Color3.fromRGB(255, 220, 50))
        local ok, err = pcall(function()
            executeHubItem(item)
        end)
        if ok then
            HubStatusBanner.Text = " ✅ ĐÃ CHẠY: " .. sName
            setLiveAction("Đã chạy xong: " .. sName, Color3.fromRGB(46, 204, 113))
        else
            HubStatusBanner.Text = " ⚠️ LỖI: " .. tostring(err):sub(1, 24)
            setLiveAction("Lỗi chạy script: " .. tostring(err), Color3.fromRGB(255, 110, 110))
        end
    end, 1.12)
end

HubLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    HubContent.CanvasSize = UDim2.new(0, 0, 0, HubLayout.AbsoluteContentSize.Y + 12)
end)

-- ==========================================
-- TAB SETTINGS / UPDATE: CHỮ CHI TIẾT BẢN CẬP NHẬT ĐẬM RÕ
-- ==========================================
local Tab3Content = Instance.new("ScrollingFrame")
Tab3Content.Size = UDim2.new(1, -10, 0, CONTENT_HEIGHT)
Tab3Content.Position = UDim2.new(0, 5, 0, CONTENT_TOP_Y)
Tab3Content.BackgroundTransparency = 1
Tab3Content.BorderSizePixel = 0
Tab3Content.ScrollingDirection = Enum.ScrollingDirection.Y
Tab3Content.CanvasSize = UDim2.new(0, 0, 0, 310)
Tab3Content.ScrollBarThickness = 3
Tab3Content.ScrollBarImageColor3 = Color3.fromRGB(145, 160, 205)
Tab3Content.Visible = false
Tab3Content.ZIndex = 12
Tab3Content.Parent = MainFrame

local UpdateListLayout = Instance.new("UIListLayout")
UpdateListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UpdateListLayout.Padding = UDim.new(0, 5)
UpdateListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UpdateListLayout.Parent = Tab3Content

local UpdateEntries = {
    {
        time = "18:50",
        author = "Nguyen Duy Ngô",
        version = "v2.9",
        kind = "Gỡ Webhook & Lịch sử",
        details = "• ĐÃ XÓA TOÀN BỘ TAB LỊCH SỬ VÀ TÍNH NĂNG WEBHOOK DISCORD\n• GIỮ NGUYÊN INTRO THỜI GIAN THỰC, CHAT 2 ACC, HOP SEVER, HUB & GHI CHÚ"
    },
    {
        time = "12:49",
        author = "Nguyen Duy Ngô",
        version = "v2.8",
        kind = "Fix Intro & Chat",
        details = "• SỬA THANH TẢI INTRO CHẠY CHUẨN THỜI GIAN THỰC TRÊN ĐIỆN THOẠI\n• SỬA ĐỒNG BỘ CHAT 2 ACC (HỖ TRỢ HTTP XUYÊN SERVER + KÊNH PHÒNG TỰ ĐỘNG)\n• CẬP NHẬT FALLBACK LỖI 773 TRONG HOP SEVER"
    },
    {
        time = "23:06",
        author = "Nguyen Duy Ngô",
        version = "v2.6",
        kind = "Update tính năng",
        details = "• APP CHAT CHÂN THỰC: BÊN PHẢI / TRÁI, AVATAR ROBLOX, GIỜ NHẮN, SỐ ONLINE\n• NHẤN GIỮ TIN NHẮN ĐỂ THẢ ICON, TRẢ LỜI HOẶC XÓA\n• HUB TÙY CHỈNH SCRIPT RIÊNG, THU GỌN MENU & ÂM THANH CLICK"
    }
}

local expandedUpdateFlags = {}

local function refreshUpdateList()
    for _, ch in ipairs(Tab3Content:GetChildren()) do
        if ch:IsA("Frame") then
            ch:Destroy()
        end
    end

    for idx, entry in ipairs(UpdateEntries) do
        local isOpen = expandedUpdateFlags[idx] == true

        local card = Instance.new("Frame")
        card.LayoutOrder = idx
        card.Size = UDim2.new(1, -4, 0, 40)
        card.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 13
        card.Parent = Tab3Content
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

        local summaryBtn = Instance.new("TextButton")
        summaryBtn.Size = UDim2.new(1, 0, 0, 40)
        summaryBtn.Position = UDim2.new(0, 0, 0, 0)
        summaryBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
        summaryBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        summaryBtn.TextSize = 8
        summaryBtn.Font = FONT_HEAVY
        summaryBtn.TextXAlignment = Enum.TextXAlignment.Left
        summaryBtn.TextWrapped = true
        summaryBtn.Text = string.format(
            " %s ⏰ %s | 👤 %s\n    🏷️ %s • 🛠️ %s",
            isOpen and "▼" or "▶",
            entry.time,
            entry.author,
            entry.version,
            entry.kind
        )
        summaryBtn.ZIndex = 14
        summaryBtn.Parent = card
        Instance.new("UICorner", summaryBtn).CornerRadius = UDim.new(0, 8)

        local detailBox = Instance.new("TextLabel")
        detailBox.Size = UDim2.new(1, -8, 0, 74)
        detailBox.Position = UDim2.new(0, 4, 0, 44)
        detailBox.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
        detailBox.TextColor3 = Color3.fromRGB(255, 245, 175)
        detailBox.TextSize = 9
        detailBox.Font = FONT_HEAVY
        detailBox.TextXAlignment = Enum.TextXAlignment.Left
        detailBox.TextYAlignment = Enum.TextYAlignment.Top
        detailBox.TextWrapped = true
        detailBox.Text = entry.details
        detailBox.Visible = isOpen
        detailBox.ZIndex = 14
        detailBox.Parent = card
        Instance.new("UICorner", detailBox).CornerRadius = UDim.new(0, 6)

        local detailHeight = math.max(66, detailBox.TextBounds.Y + 14)
        detailBox.Size = UDim2.new(1, -8, 0, detailHeight)
        card.Size = UDim2.new(1, -4, 0, isOpen and (50 + detailHeight) or 40)

        onButtonClicked(summaryBtn, function()
            expandedUpdateFlags[idx] = not expandedUpdateFlags[idx]
            refreshUpdateList()
        end)
    end

    task.defer(function()
        Tab3Content.CanvasSize = UDim2.new(0, 0, 0, UpdateListLayout.AbsoluteContentSize.Y + 12)
    end)
end

refreshUpdateList()
UpdateListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Tab3Content.CanvasSize = UDim2.new(0, 0, 0, UpdateListLayout.AbsoluteContentSize.Y + 12)
end)

-- ==========================================
-- TAB GHI CHÚ MÀN HÌNH
-- ==========================================
local Tab4Content = Instance.new("ScrollingFrame")
Tab4Content.Size = UDim2.new(1, -10, 0, CONTENT_HEIGHT)
Tab4Content.Position = UDim2.new(0, 5, 0, CONTENT_TOP_Y)
Tab4Content.BackgroundTransparency = 1
Tab4Content.BorderSizePixel = 0
Tab4Content.ScrollingDirection = Enum.ScrollingDirection.Y
Tab4Content.CanvasSize = UDim2.new(0, 0, 0, 300)
Tab4Content.ScrollBarThickness = 3
Tab4Content.ScrollBarImageColor3 = Color3.fromRGB(145, 160, 205)
Tab4Content.ClipsDescendants = true
Tab4Content.Visible = false
Tab4Content.ZIndex = 12
Tab4Content.Parent = MainFrame

local NoteListLayout = Instance.new("UIListLayout")
NoteListLayout.Padding = UDim.new(0, 5)
NoteListLayout.SortOrder = Enum.SortOrder.LayoutOrder
NoteListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NoteListLayout.Parent = Tab4Content

NoteListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Tab4Content.CanvasSize = UDim2.new(0, 0, 0, NoteListLayout.AbsoluteContentSize.Y + 10)
end)

local NoteInputBox = Instance.new("TextBox")
NoteInputBox.Size = UDim2.new(1, -4, 0, 44)
NoteInputBox.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
NoteInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteInputBox.PlaceholderColor3 = Color3.fromRGB(175, 182, 205)
NoteInputBox.PlaceholderText = "Nhập ghi chú lên màn hình..."
NoteInputBox.Text = ""
NoteInputBox.Font = FONT_HEAVY
NoteInputBox.TextSize = 9
NoteInputBox.TextWrapped = true
NoteInputBox.ClearTextOnFocus = false
NoteInputBox.MultiLine = true
NoteInputBox.ZIndex = 13
NoteInputBox.Parent = Tab4Content
Instance.new("UICorner", NoteInputBox).CornerRadius = UDim.new(0, 8)

local NoteActionRow = Instance.new("Frame")
NoteActionRow.Size = UDim2.new(1, -4, 0, 26)
NoteActionRow.BackgroundTransparency = 1
NoteActionRow.ZIndex = 13
NoteActionRow.Parent = Tab4Content

local NoteToggleShowBtn = Instance.new("TextButton")
NoteToggleShowBtn.Size = UDim2.new(0.66, -2, 1, 0)
NoteToggleShowBtn.Position = UDim2.new(0, 0, 0, 0)
NoteToggleShowBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
NoteToggleShowBtn.Text = "👁️ HIỆN GHI CHÚ"
NoteToggleShowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteToggleShowBtn.Font = FONT_HEAVY
NoteToggleShowBtn.TextSize = 8
NoteToggleShowBtn.ZIndex = 14
NoteToggleShowBtn.Parent = NoteActionRow
Instance.new("UICorner", NoteToggleShowBtn).CornerRadius = UDim.new(0, 7)

local NoteClearBtn = Instance.new("TextButton")
NoteClearBtn.Size = UDim2.new(0.34, -2, 1, 0)
NoteClearBtn.Position = UDim2.new(0.66, 2, 0, 0)
NoteClearBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
NoteClearBtn.Text = "🗑️ XÓA"
NoteClearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteClearBtn.Font = FONT_HEAVY
NoteClearBtn.TextSize = 8
NoteClearBtn.ZIndex = 14
NoteClearBtn.Parent = NoteActionRow
Instance.new("UICorner", NoteClearBtn).CornerRadius = UDim.new(0, 7)

local NoteSizeRow = Instance.new("Frame")
NoteSizeRow.Size = UDim2.new(1, -4, 0, 26)
NoteSizeRow.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
NoteSizeRow.ZIndex = 13
NoteSizeRow.Parent = Tab4Content
Instance.new("UICorner", NoteSizeRow).CornerRadius = UDim.new(0, 8)

local NoteSizeLabel = Instance.new("TextLabel")
NoteSizeLabel.Size = UDim2.new(1, -68, 1, 0)
NoteSizeLabel.Position = UDim2.new(0, 6, 0, 0)
NoteSizeLabel.BackgroundTransparency = 1
NoteSizeLabel.Text = "CỠ CHỮ: 20"
NoteSizeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteSizeLabel.Font = FONT_HEAVY
NoteSizeLabel.TextSize = 9
NoteSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
NoteSizeLabel.ZIndex = 14
NoteSizeLabel.Parent = NoteSizeRow

local NoteMinusBtn = Instance.new("TextButton")
NoteMinusBtn.Size = UDim2.new(0, 26, 0, 20)
NoteMinusBtn.Position = UDim2.new(1, -58, 0.5, -10)
NoteMinusBtn.BackgroundColor3 = Color3.fromRGB(54, 58, 78)
NoteMinusBtn.Text = "-"
NoteMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteMinusBtn.Font = FONT_HEAVY
NoteMinusBtn.TextSize = 13
NoteMinusBtn.ZIndex = 14
NoteMinusBtn.Parent = NoteSizeRow
Instance.new("UICorner", NoteMinusBtn).CornerRadius = UDim.new(0, 6)

local NotePlusBtn = Instance.new("TextButton")
NotePlusBtn.Size = UDim2.new(0, 26, 0, 20)
NotePlusBtn.Position = UDim2.new(1, -29, 0.5, -10)
NotePlusBtn.BackgroundColor3 = Color3.fromRGB(54, 58, 78)
NotePlusBtn.Text = "+"
NotePlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteMinusBtn.Font = FONT_HEAVY
NotePlusBtn.Font = FONT_HEAVY
NotePlusBtn.TextSize = 13
NotePlusBtn.ZIndex = 14
NotePlusBtn.Parent = NoteSizeRow
Instance.new("UICorner", NotePlusBtn).CornerRadius = UDim.new(0, 6)

local NoteColorBtn = Instance.new("TextButton")
NoteColorBtn.Size = UDim2.new(1, -4, 0, 26)
NoteColorBtn.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
NoteColorBtn.Text = "🎨 MÀU CHỮ: TRẮNG"
NoteColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoteColorBtn.Font = FONT_HEAVY
NoteColorBtn.TextSize = 9
NoteColorBtn.ZIndex = 13
NoteColorBtn.Parent = Tab4Content
Instance.new("UICorner", NoteColorBtn).CornerRadius = UDim.new(0, 8)

local NoteEffectBtn = Instance.new("TextButton")
NoteEffectBtn.Size = UDim2.new(1, -4, 0, 26)
NoteEffectBtn.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
NoteEffectBtn.Text = "✨ HIỆU ỨNG: KHÔNG"
NoteEffectBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
NoteEffectBtn.Font = FONT_HEAVY
NoteEffectBtn.TextSize = 9
NoteEffectBtn.ZIndex = 13
NoteEffectBtn.Parent = Tab4Content
Instance.new("UICorner", NoteEffectBtn).CornerRadius = UDim.new(0, 8)

local NoteBgToggleBtn = Instance.new("TextButton")
NoteBgToggleBtn.Size = UDim2.new(1, -4, 0, 26)
NoteBgToggleBtn.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
NoteBgToggleBtn.Text = "⬛ NỀN CHỮ: TẮT"
NoteBgToggleBtn.TextColor3 = Color3.fromRGB(220, 225, 240)
NoteBgToggleBtn.Font = FONT_HEAVY
NoteBgToggleBtn.TextSize = 9
NoteBgToggleBtn.ZIndex = 13
NoteBgToggleBtn.Parent = Tab4Content
Instance.new("UICorner", NoteBgToggleBtn).CornerRadius = UDim.new(0, 8)

local currentNoteSize = 20
local isNoteShowing = false
local hasNoteBg = false

local noteColors = {
    {Name = "TRẮNG", Val = Color3.fromRGB(255, 255, 255)},
    {Name = "VÀNG GOLD", Val = Color3.fromRGB(255, 215, 0)},
    {Name = "XANH NEON", Val = Color3.fromRGB(0, 255, 170)},
    {Name = "ĐỎ RỰC", Val = Color3.fromRGB(255, 65, 65)},
    {Name = "XANH DƯƠNG", Val = Color3.fromRGB(0, 170, 255)},
    {Name = "TÍM HỒNG", Val = Color3.fromRGB(220, 100, 255)}
}
local noteColorIdx = 1

local noteEffects = {"KHÔNG", "CẦU VỒNG (RGB)", "NHẤP NHÁY (PULSE)", "PHÁT SÁNG (NEON)", "LƠ LỬNG (FLOAT)"}
local noteEffectIdx = 1

NoteInputBox:GetPropertyChangedSignal("Text"):Connect(function()
    if NoteInputBox.Text == "" then
        DisplayLabel.Text = "Ghi chú trống..."
    else
        DisplayLabel.Text = NoteInputBox.Text
    end
end)

onButtonClicked(NoteToggleShowBtn, function()
    isNoteShowing = not isNoteShowing
    DisplayContainer.Visible = isNoteShowing
    if isNoteShowing then
        if NoteInputBox.Text ~= "" then
            DisplayLabel.Text = NoteInputBox.Text
        end
        NoteToggleShowBtn.Text = "🙈 ẨN GHI CHÚ"
        NoteToggleShowBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
    else
        NoteToggleShowBtn.Text = "👁️ HIỆN GHI CHÚ"
        NoteToggleShowBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    end
end)

onButtonClicked(NoteClearBtn, function()
    NoteInputBox.Text = ""
    DisplayLabel.Text = ""
end)

onButtonClicked(NoteMinusBtn, function()
    currentNoteSize = math.max(10, currentNoteSize - 2)
    DisplayLabel.TextSize = currentNoteSize
    NoteSizeLabel.Text = "CỠ CHỮ: " .. currentNoteSize
end)

onButtonClicked(NotePlusBtn, function()
    currentNoteSize = math.min(72, currentNoteSize + 2)
    DisplayLabel.TextSize = currentNoteSize
    NoteSizeLabel.Text = "CỠ CHỮ: " .. currentNoteSize
end)

onButtonClicked(NoteColorBtn, function()
    noteColorIdx = (noteColorIdx % #noteColors) + 1
    DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val
    NoteColorBtn.Text = "🎨 MÀU CHỮ: " .. noteColors[noteColorIdx].Name
    NoteColorBtn.TextColor3 = noteColors[noteColorIdx].Val
end)

onButtonClicked(NoteEffectBtn, function()
    noteEffectIdx = (noteEffectIdx % #noteEffects) + 1
    local currentEffect = noteEffects[noteEffectIdx]
    NoteEffectBtn.Text = "✨ HIỆU ỨNG: " .. currentEffect

    DisplayLabel.TextTransparency = 0
    TextStroke.Color = Color3.fromRGB(0, 0, 0)
    TextStroke.Thickness = 2.5
    DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val

    if currentEffect == "PHÁT SÁNG (NEON)" then
        TextStroke.Color = noteColors[noteColorIdx].Val
        TextStroke.Thickness = 3.5
        DisplayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
end)

onButtonClicked(NoteBgToggleBtn, function()
    hasNoteBg = not hasNoteBg
    if hasNoteBg then
        DisplayContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        DisplayContainer.BackgroundTransparency = 0.35
        if not DisplayContainer:FindFirstChild("UICorner") then
            Instance.new("UICorner", DisplayContainer).CornerRadius = UDim.new(0, 10)
        end
        NoteBgToggleBtn.Text = "⬛ NỀN CHỮ: BẬT"
    else
        DisplayContainer.BackgroundTransparency = 1
        NoteBgToggleBtn.Text = "⬛ NỀN CHỮ: TẮT"
    end
end)

-- ==========================================
-- ĐIỀU HƯỚNG TAB
-- ==========================================
local allTabButtons = {
    home = TabHomeBtn,
    hop = TabHopBtn,
    hub = TabHubBtn,
    settings = TabSettingsBtn,
    note = TabNoteBtn
}

local tabNamesVi = {
    home = "Home",
    hop = "Hop Sever",
    hub = "Hub",
    settings = "Update",
    note = "Ghi chú"
}

local function setActiveTabStyle(tabKey)
    for k, b in pairs(allTabButtons) do
        if k == tabKey then
            b.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            b.BackgroundColor3 = Color3.fromRGB(40, 42, 56)
            b.TextColor3 = Color3.fromRGB(235, 240, 255)
        end
    end
end

openTab = function(tabKey)
    if type(tabKey) == "number" then
        local numMap = { "home", "hop", "hub", "settings", "note" }
        tabKey = numMap[tabKey] or "home"
    end

    setActiveTabStyle(tabKey)
    setLiveAction("Đã chuyển sang tab " .. (tabNamesVi[tabKey] or tostring(tabKey)), Color3.fromRGB(130, 215, 255))

    HomeContent.Visible = (tabKey == "home")
    HopContent.Visible = (tabKey == "hop")
    HubContent.Visible = (tabKey == "hub")
    Tab3Content.Visible = (tabKey == "settings")
    Tab4Content.Visible = (tabKey == "note")

    if tabKey == "settings" then
        refreshUpdateList()
    end
end

onButtonClicked(TabHomeBtn, function() openTab("home") end)
onButtonClicked(TabHopBtn, function() openTab("hop") end)
onButtonClicked(TabHubBtn, function() openTab("hub") end)
onButtonClicked(TabSettingsBtn, function() openTab("settings") end)
onButtonClicked(TabNoteBtn, function() openTab("note") end)
onButtonClicked(HomeQuickHopBtn, function() openTab("hop") end)

-- ==========================================
-- VÒNG LẶP CẬP NHẬT TRẠNG THÁI & HIỆU ỨNG
-- ==========================================
local frameCount = 0
local lastFpsUpdate = tick()
local currentFps = 60
local noteTickCount = 0

RunService.RenderStepped:Connect(function(dt)
    local now = tick()

    if isNoteShowing then
        noteTickCount = noteTickCount + dt
        local currentEffect = noteEffects[noteEffectIdx]
        if currentEffect == "CẦU VỒNG (RGB)" then
            local hue = (now * 0.25) % 1
            DisplayLabel.TextColor3 = Color3.fromHSV(hue, 0.85, 1)
        elseif currentEffect == "NHẤP NHÁY (PULSE)" then
            local alpha = (math.sin(noteTickCount * 4) + 1) / 2
            DisplayLabel.TextTransparency = alpha * 0.65
        elseif currentEffect == "LƠ LỬNG (FLOAT)" then
            local offset = math.sin(noteTickCount * 3) * 6
            DisplayLabel.Position = UDim2.new(0, 0, 0, offset)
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
    pcall(function()
        ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
    end)

    local elapsedSeconds = math.floor(tick() - startTime)
    local h = math.floor(elapsedSeconds / 3600)
    local m = math.floor((elapsedSeconds % 3600) / 60)
    local s = elapsedSeconds % 60
    local runTimeStr = string.format("%02d:%02d:%02d", h, m, s)

    local plrCount = #Players:GetPlayers()
    local maxPlr = Players.MaxPlayers

    HomeInfoCard.Text = string.format(
        " 🏠 TỔNG QUAN HỆ THỐNG\n 👤 NGƯỜI CHƠI: %d/%d | ⏱️ CHẠY: %s\n 🇻🇳 %s | ⚡ FPS: %d | 📶 PING: %dms",
        plrCount, maxPlr, runTimeStr, vnClockStr, currentFps, ping
    )

    if DynamicIsland.Visible then
        IslandVnClockLabel.Text = getVnBlinkingClock()
    end
end)
