-- ==========================================
-- CẤU HÌNH THÔNG TIN MẶC ĐỊNH
-- ==========================================
local ChatEndpointURL = "https://wandering-sea-74a9.ngonguyenduy414.workers.dev"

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
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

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

-- ==========================================
-- ÂM THANH CLICK & ĐỊNH DẠNG GIỜ VN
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
-- DỰNG SCARCE UI
-- ==========================================
local function buildScarceLibrary()
    local cg = game:GetService("CoreGui")
    local uis = game:GetService("UserInputService")
    local ts = game:GetService("TweenService")

    local spaceimg = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/Themes/space%20black.jpg"
    local inoimg = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/Themes/Inoitoh.png"

    local function safeIsFile(path)
        if type(isfile) ~= "function" then return false end
        local ok, res = pcall(isfile, path)
        return ok and res == true
    end

    local function safeReadFile(path)
        if type(readfile) ~= "function" then return nil end
        local ok, res = pcall(readfile, path)
        if ok then return res end
        return nil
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

    local function geticon()
        local name = "ScarceIcon.png"
        local url = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/ScarceIcon.png"
        if not safeIsFile(name) then
            local req = request or http_request or (syn and syn.request)
            if req then
                local ok, res = pcall(req, { Url = url, Method = "GET" })
                if ok and res and res.Body then
                    safeWriteFile(name, res.Body)
                end
            end
        end
        return safeGetCustomAsset(name)
    end

    local Scarce = {}

    function Scarce:CreateWindow(opts)
        opts = opts or {}
        local wname = opts.Name or "Scarce"
        for _, n in ipairs({ "ScarceUI", "ownui" }) do
            local old = cg:FindFirstChild(n)
            if old then
                old:Destroy()
            end
        end

        local sg = Instance.new("ScreenGui")
        sg.Name = "ScarceUI"
        sg.ResetOnSpawn = false
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        sg.Parent = cg

        local main = Instance.new("Frame")
        main.Name = "main"
        main.Size = UDim2.fromOffset(660, 440)
        main.Position = UDim2.fromScale(0.5, 0.52)
        main.AnchorPoint = Vector2.new(0.5, 0.5)
        main.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        main.BorderSizePixel = 0
        main.ClipsDescendants = true
        main.ZIndex = 10
        main.Visible = true
        main.Parent = sg
        Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(55, 55, 55)
        stroke.Thickness = 1
        stroke.Parent = main

        local bgimg = Instance.new("ImageLabel")
        bgimg.Name = "bgimg"
        bgimg.Size = UDim2.fromScale(1, 1)
        bgimg.BackgroundTransparency = 1
        bgimg.Image = ""
        bgimg.ImageTransparency = 1
        bgimg.ScaleType = Enum.ScaleType.Crop
        bgimg.ZIndex = 1
        bgimg.Parent = main
        Instance.new("UICorner", bgimg).CornerRadius = UDim.new(0, 8)

        local top = Instance.new("Frame")
        top.Name = "top"
        top.Position = UDim2.fromOffset(0, 0)
        top.Size = UDim2.new(1, 0, 0, 46)
        top.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
        top.BorderSizePixel = 0
        top.ZIndex = 11
        top.Parent = main
        Instance.new("UICorner", top).CornerRadius = UDim.new(0, 8)

        local timg = Instance.new("ImageLabel")
        timg.Name = "title"
        timg.AnchorPoint = Vector2.new(0.5, 0)
        timg.BackgroundTransparency = 1
        timg.Position = UDim2.new(0.5, 0, 0, 6)
        timg.Size = UDim2.fromOffset(130, 34)
        local icon2 = geticon()
        if icon2 then
            timg.Image = icon2
        else
            timg.Visible = false
        end
        timg.ScaleType = Enum.ScaleType.Fit
        timg.ImageColor3 = Color3.fromRGB(255, 255, 255)
        timg.ZIndex = 12
        timg.Parent = main

        local sec = Instance.new("Frame")
        sec.Name = "sec"
        sec.Position = UDim2.fromOffset(14, 58)
        sec.Size = UDim2.new(0, 210, 1, -72)
        sec.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
        sec.BorderSizePixel = 0
        sec.ZIndex = 11
        sec.Parent = main
        Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 6)
        local secpad = Instance.new("UIPadding")
        secpad.PaddingTop = UDim.new(0, 10)
        secpad.PaddingLeft = UDim.new(0, 8)
        secpad.PaddingRight = UDim.new(0, 8)
        secpad.Parent = sec
        local seclist = Instance.new("UIListLayout")
        seclist.SortOrder = Enum.SortOrder.LayoutOrder
        seclist.Padding = UDim.new(0, 8)
        seclist.Parent = sec

        local sec2 = Instance.new("Frame")
        sec2.Name = "sec2"
        sec2.Position = UDim2.fromOffset(238, 58)
        sec2.Size = UDim2.new(1, -252, 1, -72)
        sec2.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
        sec2.BorderSizePixel = 0
        sec2.ZIndex = 11
        sec2.Parent = main
        Instance.new("UICorner", sec2).CornerRadius = UDim.new(0, 6)

        local function setcontenttrans(on)
            for _, d in ipairs(sec2:GetDescendants()) do
                if d:IsA("TextButton") or d:IsA("Frame") or d:IsA("TextBox") or d:IsA("ScrollingFrame") then
                    if on and d.BackgroundTransparency < 1 then
                        d.BackgroundTransparency = 0.35
                    elseif not on then
                        if d:IsA("TextButton") or d:IsA("TextBox") then
                            d.BackgroundTransparency = 0
                        elseif d:IsA("ScrollingFrame") then
                            d.BackgroundTransparency = 1
                        elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
                            d.BackgroundTransparency = 0
                        end
                    end
                end
            end
            for _, d in ipairs(sec:GetDescendants()) do
                if d:IsA("TextButton") then
                    d.BackgroundTransparency = on and 0.35 or 0
                end
            end
        end

        local function resettheme()
            bgimg.Image = ""
            bgimg.ImageTransparency = 1
            main.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
            main.BackgroundTransparency = 0
            top.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
            top.BackgroundTransparency = 0
            sec.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
            sec.BackgroundTransparency = 0
            sec2.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
            sec2.BackgroundTransparency = 0
            stroke.Color = Color3.fromRGB(55, 55, 55)
            setcontenttrans(false)
        end

        local function getasset(path)
            local p = tostring(path or "")
            if p == "" then return "" end
            if string.find(p, "rbxassetid://") or string.find(p, "http") then
                return p
            end
            local a = safeGetCustomAsset(p)
            if a then return a end
            local base = string.match(p, "([^\\/]+)$") or p
            if base ~= p then
                local ab = safeGetCustomAsset(base)
                if ab then return ab end
            end
            local data = safeReadFile(p)
            if type(data) == "string" and #data > 0 then
                local tmp = "scarce_custom_" .. tostring(math.floor(os.clock() * 1000)) .. ".img"
                if safeWriteFile(tmp, data) then
                    local a2 = safeGetCustomAsset(tmp)
                    if a2 then return a2 end
                end
            end
            if base == "space black.jpg" and not safeIsFile("space black.jpg") then
                local req = request or http_request or (syn and syn.request)
                if req then
                    local okr, res = pcall(req, { Url = spaceimg, Method = "GET" })
                    if okr and res and res.Body then
                        safeWriteFile("space black.jpg", res.Body)
                        local a4 = safeGetCustomAsset("space black.jpg")
                        if a4 then return a4 end
                    end
                end
            end
            if base == "Inoitoh.png" and not safeIsFile("Inoitoh.png") then
                local req = request or http_request or (syn and syn.request)
                if req then
                    local okr, res = pcall(req, { Url = inoimg, Method = "GET" })
                    if okr and res and res.Body then
                        safeWriteFile("Inoitoh.png", res.Body)
                        local a4 = safeGetCustomAsset("Inoitoh.png")
                        if a4 then return a4 end
                    end
                end
            end
            return ""
        end

        local win
        local function applytheme(kind, val)
            if kind == "default" then
                resettheme()
            elseif kind == "space" or kind == "ino" or kind == "custom" then
                local target = kind == "space" and "space black.jpg" or (kind == "ino" and "Inoitoh.png" or val)
                local asset = getasset(target)
                if asset == "" then
                    if win and win.Notify then
                        win:Notify({ Title = "Scarce", Text = "Không tải được ảnh nền", Duration = 3 })
                    end
                    return
                end
                resettheme()
                bgimg.Image = asset
                bgimg.ImageTransparency = 0
                main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
                main.BackgroundTransparency = 0.25
                top.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
                top.BackgroundTransparency = 0.35
                sec.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
                sec.BackgroundTransparency = 0.35
                sec2.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
                sec2.BackgroundTransparency = 0.35
                stroke.Color = Color3.fromRGB(90, 90, 90)
                setcontenttrans(true)
            end
        end

        local mini = Instance.new("TextButton")
        mini.Name = "mini"
        mini.AnchorPoint = Vector2.new(1, 1)
        mini.Position = UDim2.new(1, -20, 1, -40)
        mini.Size = UDim2.fromOffset(220, 44)
        mini.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        mini.BorderSizePixel = 0
        mini.Text = wname
        mini.TextColor3 = Color3.fromRGB(230, 230, 230)
        mini.TextSize = 14
        mini.Font = Enum.Font.GothamBold
        mini.AutoButtonColor = false
        mini.Visible = false
        mini.ZIndex = 30
        mini.Parent = sg
        Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 8)
        local minis = Instance.new("UIStroke")
        minis.Color = Color3.fromRGB(55, 55, 55)
        minis.Thickness = 1
        minis.Parent = mini

        local setp = Instance.new("CanvasGroup")
        setp.Name = "setp"
        setp.AnchorPoint = Vector2.new(0.5, 0)
        setp.Size = UDim2.fromOffset(660, 140)
        setp.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        setp.BorderSizePixel = 0
        setp.Visible = false
        setp.GroupTransparency = 1
        setp.ZIndex = 20
        setp.Parent = sg
        Instance.new("UICorner", setp).CornerRadius = UDim.new(0, 8)
        local setps = Instance.new("UIStroke")
        setps.Color = Color3.fromRGB(55, 55, 55)
        setps.Thickness = 1
        setps.Parent = setp

        local setin = Instance.new("Frame")
        setin.Name = "in"
        setin.Position = UDim2.fromOffset(12, 12)
        setin.Size = UDim2.new(1, -24, 1, -24)
        setin.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
        setin.BorderSizePixel = 0
        setin.ZIndex = 21
        setin.Parent = setp
        Instance.new("UICorner", setin).CornerRadius = UDim.new(0, 6)

        local srow = Instance.new("Frame")
        srow.Position = UDim2.fromOffset(14, 14)
        srow.Size = UDim2.new(1, -28, 0, 38)
        srow.BackgroundTransparency = 1
        srow.ZIndex = 22
        srow.Parent = setin
        local srl = Instance.new("UIListLayout")
        srl.FillDirection = Enum.FillDirection.Horizontal
        srl.SortOrder = Enum.SortOrder.LayoutOrder
        srl.Padding = UDim.new(0, 10)
        srl.Parent = srow

        local cbox = Instance.new("TextBox")
        cbox.Position = UDim2.fromOffset(14, 62)
        cbox.Size = UDim2.new(1, -28, 0, 34)
        cbox.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
        cbox.BorderSizePixel = 0
        cbox.Text = ""
        cbox.PlaceholderText = "Dán đường dẫn ảnh hoặc asset id..."
        cbox.TextColor3 = Color3.fromRGB(230, 230, 230)
        cbox.PlaceholderColor3 = Color3.fromRGB(130, 130, 130)
        cbox.TextSize = 13
        cbox.Font = Enum.Font.Gotham
        cbox.ClearTextOnFocus = false
        cbox.TextXAlignment = Enum.TextXAlignment.Left
        cbox.Visible = false
        cbox.ZIndex = 22
        cbox.Parent = setin
        Instance.new("UICorner", cbox).CornerRadius = UDim.new(0, 6)

        local function mksetbtn(name, order)
            local b = Instance.new("TextButton")
            b.Name = name
            b.LayoutOrder = order
            b.Size = UDim2.fromOffset(110, 36)
            b.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
            b.BorderSizePixel = 0
            b.Text = name
            b.TextColor3 = Color3.fromRGB(225, 225, 225)
            b.TextSize = 13
            b.Font = Enum.Font.Gotham
            b.AutoButtonColor = false
            b.ZIndex = 23
            b.Parent = srow
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            return b
        end

        local defb = mksetbtn("Default", 1)
        local spaceb = mksetbtn("Space", 2)
        local inob = mksetbtn("Ino", 3)
        local customb = mksetbtn("Custom", 4)

        defb.MouseButton1Click:Connect(function() cbox.Visible = false; applytheme("default") end)
        spaceb.MouseButton1Click:Connect(function() cbox.Visible = false; applytheme("space") end)
        inob.MouseButton1Click:Connect(function() cbox.Visible = false; applytheme("ino") end)
        customb.MouseButton1Click:Connect(function() cbox.Visible = not cbox.Visible end)
        cbox.FocusLost:Connect(function(enter)
            if enter and cbox.Text ~= "" then applytheme("custom", cbox.Text) end
        end)

        local setopen = false
        local function syncset()
            local ap = main.AbsolutePosition
            local asz = main.AbsoluteSize
            setp.Position = UDim2.fromOffset(ap.X + (asz.X / 2), ap.Y + asz.Y + 8)
            setp.Size = UDim2.fromOffset(asz.X, setp.Size.Y.Offset)
        end
        local function toggleset()
            if setopen then
                setopen = false
                local ti = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                ts:Create(setp, ti, { GroupTransparency = 1 }):Play()
                ts:Create(setps, ti, { Transparency = 1 }):Play()
                task.delay(0.25, function() if not setopen then setp.Visible = false end end)
            else
                setopen = true
                syncset()
                setp.GroupTransparency = 1
                setps.Transparency = 1
                setp.Visible = true
                local ti = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                ts:Create(setp, ti, { GroupTransparency = 0 }):Play()
                ts:Create(setps, ti, { Transparency = 0 }):Play()
            end
            end

        main:GetPropertyChangedSignal("Position"):Connect(syncset)
        main:GetPropertyChangedSignal("Size"):Connect(syncset)
        main:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncset)
        main:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncset)

        local oldsize = main.Size
        local oldpos = main.Position
        local busy = false
        local maxed = false

        local function minipos()
            local ssz = mini.Size
            return UDim2.new(1, -(20 + (ssz.X.Offset / 2)), 1, -(40 + (ssz.Y.Offset / 2)))
        end

        local function showmain()
            if busy then return end
            busy = true
            mini.Visible = false
            main.Visible = true
            main.Size = mini.Size
            main.Position = minipos()
            local t = ts:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = oldsize, Position = oldpos })
            t:Play()
            t.Completed:Once(function() busy = false end)
        end

        local function hidemain()
            if busy then return end
            busy = true
            oldsize = main.Size
            oldpos = main.Position
            setopen = false
            setp.Visible = false
            local t = ts:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), { Size = mini.Size, Position = minipos() })
            t:Play()
            t.Completed:Once(function() main.Visible = false; mini.Visible = true; busy = false end)
        end

        mini.MouseButton1Click:Connect(function() playClickSound(1.05); showmain() end)

        local btns = {
            { n = "set", img = "rbxassetid://80758916183665", x = -84 },
            { n = "min", img = "rbxassetid://121304296213645", x = -52 },
            { n = "close", img = "rbxassetid://110786993356448", x = -20 },
        }
        for _, b in ipairs(btns) do
            local btn = Instance.new("ImageButton")
            btn.Name = b.n
            btn.AnchorPoint = Vector2.new(1, 0)
            btn.Position = UDim2.new(1, b.x, 0, 13)
            btn.Size = UDim2.fromOffset(20, 20)
            btn.BackgroundTransparency = 1
            btn.BorderSizePixel = 0
            btn.Image = b.img
            btn.ImageColor3 = Color3.fromRGB(200, 200, 200)
            btn.ScaleType = Enum.ScaleType.Fit
            btn.AutoButtonColor = false
            btn.ZIndex = 12
            btn.Parent = main
            btn.MouseButton1Click:Connect(function()
                playClickSound(1.0)
                if b.n == "close" then
                    sg:Destroy()
                elseif b.n == "min" then
                    hidemain()
                elseif b.n == "set" then
                    toggleset()
                end
            end)
        end

        local drag = { on = false, start = nil, pos = nil }
        local function topbarhit(p)
            local ap = main.AbsolutePosition
            local asz = main.AbsoluteSize
            return p.X >= ap.X and p.X <= ap.X + asz.X and p.Y >= ap.Y and p.Y <= ap.Y + 46
        end
        main.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                if topbarhit(i.Position) then
                    drag.on = true
                    drag.start = i.Position
                    drag.pos = main.Position
                end
            end
        end)
        main.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                drag.on = false
            end
        end)
        uis.InputChanged:Connect(function(i)
            if not drag.on then return end
            if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
                local d = i.Position - drag.start
                ts:Create(main, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    Position = UDim2.new(drag.pos.X.Scale, drag.pos.X.Offset + d.X, drag.pos.Y.Scale, drag.pos.Y.Offset + d.Y),
                }):Play()
            end
        end)

        local nholder = Instance.new("Frame")
        nholder.Name = "nholder"
        nholder.AnchorPoint = Vector2.new(1, 0)
        nholder.Position = UDim2.new(1, -20, 0, 20)
        nholder.Size = UDim2.fromOffset(320, 400)
        nholder.BackgroundTransparency = 1
        nholder.ZIndex = 50
        nholder.Parent = sg
        local nlist = Instance.new("UIListLayout")
        nlist.SortOrder = Enum.SortOrder.LayoutOrder
        nlist.VerticalAlignment = Enum.VerticalAlignment.Top
        nlist.Padding = UDim.new(0, 10)
        nlist.Parent = nholder

        local pages = {}
        local tabbtns = {}
        local first = true
        local taborder = 1

        local function showpage(name)
            for k, p in pairs(pages) do
                p.Visible = k == name
            end
            for k, b in pairs(tabbtns) do
                local col = k == name and Color3.fromRGB(38, 38, 42) or Color3.fromRGB(26, 26, 26)
                ts:Create(b, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = col }):Play()
            end
        end

        win = {
            ScreenGui = sg,
            MainFrame = main,
            MiniButton = mini,
            ShowMain = showmain,
            HideMain = hidemain,
            SelectTab = showpage,
        }

        function win:Notify(nopts)
            nopts = nopts or {}
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, 0, 0, 76)
            f.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
            f.BorderSizePixel = 0
            f.BackgroundTransparency = 1
            f.ZIndex = 51
            f.Parent = nholder
            Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke")
            st.Color = Color3.fromRGB(65, 65, 75)
            st.Thickness = 1
            st.Transparency = 1
            st.Parent = f

            local tl = Instance.new("TextLabel")
            tl.BackgroundTransparency = 1
            tl.Position = UDim2.fromOffset(14, 12)
            tl.Size = UDim2.new(1, -28, 0, 18)
            tl.Text = tostring(nopts.Title or "Scarce")
            tl.TextColor3 = Color3.fromRGB(245, 245, 245)
            tl.TextSize = 13
            tl.Font = Enum.Font.GothamBold
            tl.TextXAlignment = Enum.TextXAlignment.Left
            tl.TextTransparency = 1
            tl.ZIndex = 52
            tl.Parent = f

            local dl = Instance.new("TextLabel")
            dl.BackgroundTransparency = 1
            dl.Position = UDim2.fromOffset(14, 34)
            dl.Size = UDim2.new(1, -28, 0, 26)
            dl.Text = tostring(nopts.Text or "")
            dl.TextColor3 = Color3.fromRGB(190, 195, 210)
            dl.TextSize = 12
            dl.Font = Enum.Font.Gotham
            dl.TextXAlignment = Enum.TextXAlignment.Left
            dl.TextYAlignment = Enum.TextYAlignment.Top
            dl.TextWrapped = true
            dl.TextTransparency = 1
            dl.ZIndex = 52
            dl.Parent = f

            ts:Create(f, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.08 }):Play()
            ts:Create(st, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0 }):Play()
            ts:Create(tl, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
            ts:Create(dl, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()

            task.delay(nopts.Duration or 3, function()
                if not f.Parent then return end
                local out = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                ts:Create(f, out, { BackgroundTransparency = 1 }):Play()
                ts:Create(st, out, { Transparency = 1 }):Play()
                ts:Create(tl, out, { TextTransparency = 1 }):Play()
                local t2 = ts:Create(dl, out, { TextTransparency = 1 })
                t2:Play()
                t2.Completed:Wait()
                if f.Parent then f:Destroy() end
            end)
        end

        function win:CreateTab(topts)
            topts = topts or {}
            local tname = topts.Name or "Tab"
            local p = Instance.new("ScrollingFrame")
            p.Name = tname
            p.Size = UDim2.fromScale(1, 1)
            p.BackgroundTransparency = 1
            p.BorderSizePixel = 0
            p.ScrollBarThickness = 3
            p.CanvasSize = UDim2.new(0, 0, 0, 0)
            p.AutomaticCanvasSize = Enum.AutomaticSize.Y
            p.Visible = false
            p.ZIndex = 12
            p.Parent = sec2
            local pad = Instance.new("UIPadding")
            pad.PaddingTop = UDim.new(0, 12)
            pad.PaddingLeft = UDim.new(0, 12)
            pad.PaddingRight = UDim.new(0, 12)
            pad.PaddingBottom = UDim.new(0, 12)
            pad.Parent = p
            local list = Instance.new("UIListLayout")
            list.SortOrder = Enum.SortOrder.LayoutOrder
            list.Padding = UDim.new(0, 8)
            list.Parent = p
            pages[tname] = p

            local b = Instance.new("TextButton")
            b.Name = tname
            b.LayoutOrder = taborder
            b.Size = UDim2.new(1, 0, 0, 42)
            taborder = taborder + 1
            b.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
            b.BorderSizePixel = 0
            b.Text = tname
            b.TextColor3 = Color3.fromRGB(235, 235, 235)
            b.TextSize = 14
            b.Font = Enum.Font.GothamBold
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.AutoButtonColor = false
            b.ZIndex = 12
            b.Parent = sec
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            local bst = Instance.new("UIStroke")
            bst.Color = Color3.fromRGB(60, 60, 60)
            bst.Thickness = 1
            bst.Parent = b
            local bp = Instance.new("UIPadding")
            bp.PaddingLeft = UDim.new(0, 12)
            bp.PaddingRight = UDim.new(0, 12)
            bp.Parent = b

            b.MouseButton1Click:Connect(function()
                playClickSound(1.0)
                showpage(tname)
            end)
            tabbtns[tname] = b
            if first then
                first = false
                showpage(tname)
            end

            local tab = {}

            function tab:Label(lopts)
                lopts = lopts or {}
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, lopts.Height or 42)
                lbl.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
                lbl.BorderSizePixel = 0
                lbl.Text = lopts.Text or ""
                lbl.TextColor3 = lopts.Color or Color3.fromRGB(235, 235, 235)
                lbl.TextSize = lopts.TextSize or 12
                lbl.Font = Enum.Font.GothamBold
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextYAlignment = Enum.TextYAlignment.Center
                lbl.TextWrapped = true
                lbl.ZIndex = 12
                lbl.Parent = p
                Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
                local lpadd = Instance.new("UIPadding")
                lpadd.PaddingLeft = UDim.new(0, 10)
                lpadd.PaddingRight = UDim.new(0, 10)
                lpadd.Parent = lbl
                return lbl
            end

            function tab:Button(bopts)
                bopts = bopts or {}
                local bt = Instance.new("TextButton")
                bt.Size = UDim2.new(1, 0, 0, 40)
                bt.BackgroundColor3 = bopts.Color or Color3.fromRGB(32, 32, 36)
                bt.BorderSizePixel = 0
                bt.Text = bopts.Name or "Button"
                bt.TextColor3 = Color3.fromRGB(240, 240, 240)
                bt.TextSize = 13
                bt.Font = Enum.Font.GothamBold
                bt.AutoButtonColor = false
                bt.ZIndex = 12
                bt.Parent = p
                Instance.new("UICorner", bt).CornerRadius = UDim.new(0, 6)
                bt.MouseButton1Click:Connect(function()
                    playClickSound(1.05)
                    if bopts.Callback then
                        bopts.Callback()
                    end
                end)
                return bt
            end

            function tab:TextBox(tbopts)
                tbopts = tbopts or {}
                local box = Instance.new("TextBox")
                box.Size = UDim2.new(1, 0, 0, tbopts.Height or 38)
                box.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
                box.BorderSizePixel = 0
                box.Text = tbopts.Default or ""
                box.PlaceholderText = tbopts.Placeholder or ""
                box.TextColor3 = Color3.fromRGB(235, 235, 235)
                box.PlaceholderColor3 = Color3.fromRGB(135, 140, 155)
                box.TextSize = 12
                box.Font = Enum.Font.GothamBold
                box.ClearTextOnFocus = false
                box.MultiLine = tbopts.MultiLine == true
                box.TextWrapped = true
                box.TextXAlignment = Enum.TextXAlignment.Left
                box.ZIndex = 12
                box.Parent = p
                Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
                local padbox = Instance.new("UIPadding")
                padbox.PaddingLeft = UDim.new(0, 10)
                padbox.PaddingRight = UDim.new(0, 10)
                padbox.Parent = box
                return box
            end

            return tab
        end

        return win
    end

    return Scarce
end

local ScarceLib = buildScarceLibrary()
local Win = ScarceLib:CreateWindow({ Name = "THROW FOOD HUB" })
local ScreenGui = Win.ScreenGui

-- ==========================================
-- GHI CHÚ NỔI TRÊN MÀN HÌNH
-- ==========================================
local DisplayContainer = Instance.new("Frame")
DisplayContainer.Name = "ScreenNoteDisplay"
DisplayContainer.Size = UDim2.new(0, 260, 0, 44)
DisplayContainer.Position = UDim2.new(0.5, -130, 0.14, 0)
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

-- ==========================================
-- DYNAMIC ISLAND: GIỜ VN NHẤP NHÁY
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
-- NÚT NỔI MỞ APP CHAT (💬) & ĐẾM NGƯỜI DÙNG SCRIPT
-- ==========================================
local ChatIconBtn = Instance.new("TextButton")
ChatIconBtn.Name = "ChatIconBtn"
ChatIconBtn.Position = UDim2.new(0.03, 0, 0.14, 0)
ChatIconBtn.Size = UDim2.fromOffset(40, 40)
ChatIconBtn.BackgroundColor3 = Color3.fromRGB(24, 118, 242)
ChatIconBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatIconBtn.TextSize = 18
ChatIconBtn.Font = FONT_HEAVY
ChatIconBtn.Text = "💬"
ChatIconBtn.Active = true
ChatIconBtn.Draggable = true
ChatIconBtn.ZIndex = 74
ChatIconBtn.Parent = ScreenGui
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
ChatAppFrame.ZIndex = 75
ChatAppFrame.Parent = ScreenGui
Instance.new("UICorner", ChatAppFrame).CornerRadius = UDim.new(0, 18)

local ChatHeader = Instance.new("Frame")
ChatHeader.Size = UDim2.new(1, 0, 0, 44)
ChatHeader.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
ChatHeader.BorderSizePixel = 0
ChatHeader.ZIndex = 76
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
ChatTitleLbl.ZIndex = 77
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

local selectedMsgId = nil
local activeReplyTarget = nil
local messageStore = {}
local chatOrderCounter = 0

local function getNormalizedEndpointUrl()
    local rawUrl = tostring(ChatEndpointURL or ""):gsub("^%s+", ""):gsub("%s+$", "")
    return (rawUrl:gsub("/+$", ""))
end

local function refreshOnlineCountText()
    local count = math.max(1, tonumber(scriptOnlineCount) or 1)
    ChatOnlineLbl.Text = string.format("🟢 %dng", count)
end

local function clearReplyState()
    activeReplyTarget = nil
    ReplyPreviewBar.Visible = false
    ChatScroll.Size = UDim2.new(1, -12, 1, -114)
    ChatScroll.Position = UDim2.new(0, 6, 0, 48)
end

ReplyCancelBtn.MouseButton1Click:Connect(function()
    playClickSound(1.0)
    clearReplyState()
end)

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

local function sendChatViaHttp(payloadTable)
    local endpoint = getNormalizedEndpointUrl()
    if endpoint == "" or not httpRequest then return nil end
    local ok, res = pcall(function()
        return httpRequest({
            Url = endpoint,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode(payloadTable)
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
            Headers = { ["Accept"] = "application/json" }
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

local function applyReactionToMessage(msgId, emoji, broadcast)
    local entry = messageStore[msgId]
    if not entry then return end
    entry.reactions[emoji] = (entry.reactions[emoji] or 0) + 1
    refreshReactionsDisplay(msgId)
    if broadcast then
        dispatchChatPacket({ kind = "react", msgId = msgId, emoji = emoji })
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
        dispatchChatPacket({ kind = "delete", msgId = msgId })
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
    eb.MouseButton1Click:Connect(function()
        playClickSound(1.15)
        if selectedMsgId then applyReactionToMessage(selectedMsgId, emj, true) end
        MsgContextMenu.Visible = false
    end)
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

CtxReplyBtn.MouseButton1Click:Connect(function()
    playClickSound(1.05)
    if selectedMsgId and messageStore[selectedMsgId] then
        local d = messageStore[selectedMsgId].data
        activeReplyTarget = { id = selectedMsgId, sender = d.senderName or "Người dùng", text = d.text or "" }
        ReplyPreviewText.Text = string.format("↩️ Trả lời %s: %s", activeReplyTarget.sender, activeReplyTarget.text)
        ReplyPreviewBar.Visible = true
        ChatScroll.Size = UDim2.new(1, -12, 1, -138)
        ChatScroll.Position = UDim2.new(0, 6, 0, 48)
    end
    MsgContextMenu.Visible = false
end)

CtxDeleteBtn.MouseButton1Click:Connect(function()
    playClickSound(1.05)
    if selectedMsgId then
        local targetId = selectedMsgId
        MsgContextMenu.Visible = false
        removeMessageById(targetId, true)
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

    local row = Instance.new("Frame")
    row.Name = "MsgRow_" .. msgId
    row.LayoutOrder = chatOrderCounter
    row.Size = UDim2.new(1, -4, 0, 56)
    row.BackgroundTransparency = 1
    row.ZIndex = 77
    row.Parent = ChatScroll

    local bubbleWidth = 196
    local bubble = Instance.new("Frame")
    bubble.Size = UDim2.new(0, bubbleWidth, 0, 44)
    bubble.Position = UDim2.new(isOutgoing and 1 or 0, isOutgoing and -bubbleWidth or 4, 0, 0)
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
    reactLbl.Position = UDim2.new(isOutgoing and 1 or 0, isOutgoing and -bubbleWidth or 4, 1, -15)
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

    messageStore[msgId] = { uiRow = row, data = msgData, reactions = {}, reactLabel = reactLbl }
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
    if payload.kind == "presence" then return end
    if payload.packetId then
        if processedPacketIds[payload.packetId] then return end
        processedPacketIds[payload.packetId] = true
    end

    local senderUid = payload.fromUserId or payload.userId or (payload.msgData and payload.msgData.userId)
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

-- Gửi heartbeat lên Worker để đếm đúng người đang bật script khác server (không gửi ra chat game)
task.spawn(function()
    while isRunning do
        if getNormalizedEndpointUrl() ~= "" then
            sendChatViaHttp({
                kind = "heartbeat",
                userId = LocalPlayer.UserId,
                senderName = LocalPlayer.DisplayName
            })
        end
        task.wait(12)
    end
end)

-- Poll tin nhắn & onlineCount từ Worker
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
    senderName = "Hệ thống",
    text = "Đã kết nối Worker chat xuyên server. Đếm số người dùng script online (xng).",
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
end

ChatSendBtn.MouseButton1Click:Connect(function() playClickSound(1.1); sendChatMessage() end)
ChatInputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then playClickSound(1.1); sendChatMessage() end
end)
ChatIconBtn.MouseButton1Click:Connect(function()
    playClickSound(1.05)
    ChatAppFrame.Visible = not ChatAppFrame.Visible
    MsgContextMenu.Visible = false
    refreshOnlineCountText()
end)
ChatCloseBtn.MouseButton1Click:Connect(function()
    playClickSound(1.0)
    ChatAppFrame.Visible = false
    MsgContextMenu.Visible = false
end)

-- ==========================================
-- CÁC TAB TRONG SCARCE UI
-- ==========================================
local TabHome = Win:CreateTab({ Name = "🏠 Home" })
local TabHop = Win:CreateTab({ Name = "🌐 Hop Sever" })
local TabHub = Win:CreateTab({ Name = "🚀 Hub" })
local TabUpdate = Win:CreateTab({ Name = "⚙️ Update" })
local TabNote = Win:CreateTab({ Name = "📝 Ghi chú" })

local HomeStatsLbl = TabHome:Label({
    Text = "🏠 TỔNG QUAN HỆ THỐNG\nĐang tải thông tin server...",
    Height = 62
})
local HomeJobBox = TabHome:TextBox({
    Default = tostring(game.JobId ~= "" and game.JobId or "Studio / Local"),
    Placeholder = "JobId...",
    Height = 34
})
local function copyJobToClipboard()
    local curId = tostring(game.JobId ~= "" and game.JobId or "Studio / Local")
    local copied = false
    if setclipboard then
        pcall(function() setclipboard(curId); copied = true end)
    elseif toclipboard then
        pcall(function() toclipboard(curId); copied = true end)
    end
    HomeJobBox.Text = curId
    Win:Notify({
        Title = "JobId",
        Text = copied and ("Đã copy: " .. curId:sub(1, 18)) or ("Đã điền: " .. curId:sub(1, 18)),
        Duration = 3
    })
end
TabHome:Button({ Name = "📋 Copy JobId Server Hiện Tại", Callback = copyJobToClipboard })
TabHome:Button({ Name = "🌐 Mở Tab Hop Sever", Callback = function() Win.SelectTab("🌐 Hop Sever") end })

local HopStatusLbl = TabHop:Label({ Text = "🌐 Chọn loại server để tìm danh sách", Height = 36 })
local JobInputBox = TabHop:TextBox({ Default = "", Placeholder = "Dán JobId tại đây...", Height = 34 })

local isHopping = false
local lastHopTag = "SEVER"

local function rawHttpGet(url)
    if httpRequest then
        local ok, res = pcall(function()
            return httpRequest({
                Url = url,
                Method = "GET",
                Headers = { ["Accept"] = "application/json", ["User-Agent"] = "Mozilla/5.0" }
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
        HopStatusLbl.Text = "🔄 Đang đổi server tự động..."
        local ok1, err1 = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
        if ok1 then return true end
        local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId) end)
        if ok2 then return true end
        HopStatusLbl.Text = "❌ Không thể teleport: " .. tostring(err2 or err1)
        return false
    end
    if cleanId == "" then tryStandardTeleport(); return end
    HopStatusLbl.Text = "🔄 Đang Join " .. lastHopTag .. "..."
    local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, cleanId, LocalPlayer) end)
    if not ok then
        HopStatusLbl.Text = "⚠️ Lỗi JobId (" .. tostring(err):sub(1, 20) .. ") -> Đổi server..."
        task.wait(0.35)
        tryStandardTeleport()
    end
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
    if player == LocalPlayer then
        HopStatusLbl.Text = string.format(
            "❌ %s FAIL (%s): %s",
            tostring(lastHopTag),
            tostring(teleportResult and teleportResult.Name or teleportResult),
            tostring(errorMessage or "Không rõ")
        )
    end
end)

local serverResultButtons = {}
local function clearServerButtons()
    for _, b in ipairs(serverResultButtons) do
        if b and b.Parent then b:Destroy() end
    end
    table.clear(serverResultButtons)
end

local function renderServerButtons(serverRows, titlePrefix)
    clearServerButtons()
    for idx, srv in ipairs(serverRows) do
        local srvId = tostring(srv.id)
        local btn = TabHop:Button({
            Name = string.format("%s #%d (%s người | %sms) - Join", titlePrefix, idx, tostring(srv.playing or "?"), tostring(srv.ping or "?")),
            Callback = function()
                JobInputBox.Text = srvId
                teleportToJob(srvId, "SEVER " .. idx)
            end
        })
        table.insert(serverResultButtons, btn)
    end
    HopStatusLbl.Text = string.format("%s: Tìm thấy %d server", titlePrefix, #serverRows)
end

local function loadServersByMode(mode)
    if isHopping then return end
    isHopping = true
    local modeName = mode == "one_player" and "👤 Ít người" or (mode == "low_ping" and "⚡ Ping thấp" or "🕰️ Server cũ")
    HopStatusLbl.Text = "🔍 Đang tải " .. modeName .. "..."
    task.spawn(function()
        local sortOrder = (mode == "old_server") and "Desc" or "Asc"
        local servers, err = fetchPublicServers(3, sortOrder)
        if not servers then
            HopStatusLbl.Text = "⚠️ " .. tostring(err)
            isHopping = false
            return
        end
        if #servers == 0 then
            HopStatusLbl.Text = "⚠️ Không có server công khai khác"
            isHopping = false
            return
        end
        local list = {}
        if mode == "one_player" then
            table.sort(servers, function(a, b) return (tonumber(a.playing) or 999999) < (tonumber(b.playing) or 999999) end)
            for i = 1, math.min(12, #servers) do table.insert(list, servers[i]) end
            renderServerButtons(list, "👤 Ít người")
        elseif mode == "low_ping" then
            for _, srv in ipairs(servers) do
                if srv.ping ~= nil then table.insert(list, srv) end
            end
            table.sort(list, function(a, b) return (tonumber(a.ping) or 999999) < (tonumber(b.ping) or 999999) end)
            local top12 = {}
            for i = 1, math.min(12, #list) do table.insert(top12, list[i]) end
            renderServerButtons(top12, "⚡ Ping thấp")
        else
            for i = 1, math.min(12, #servers) do table.insert(list, servers[i]) end
            renderServerButtons(list, "🕰️ Server cũ")
        end
        isHopping = false
    end)
end

TabHop:Button({ Name = "👤 Tìm Server Ít Người", Callback = function() loadServersByMode("one_player") end })
TabHop:Button({ Name = "⚡ Tìm Server Ping Thấp", Callback = function() loadServersByMode("low_ping") end })
TabHop:Button({ Name = "🕰️ Tìm Server Cũ", Callback = function() loadServersByMode("old_server") end })
TabHop:Button({ Name = "📋 Copy JobId Hiện Tại", Callback = copyJobToClipboard })
TabHop:Button({ Name = "🚀 Join JobId Đã Dán", Callback = function() teleportToJob(JobInputBox.Text, "JOBID ĐÃ DÁN") end })

local HubStatusLbl = TabHub:Label({ Text = "🚀 Chọn script tùy chỉnh để chạy", Height = 32 })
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
        Name = "📜 " .. tostring(item.name or "Script") .. " — " .. tostring(item.desc or ""),
        Callback = function()
            local sName = tostring(item.name or "Script")
            HubStatusLbl.Text = "⚡ Đang chạy: " .. sName
            local ok, err = pcall(function() executeHubItem(item) end)
            if ok then
                HubStatusLbl.Text = "✅ Đã chạy: " .. sName
                Win:Notify({ Title = "Hub", Text = "Đã chạy " .. sName, Duration = 2.5 })
            else
                HubStatusLbl.Text = "⚠️ Lỗi: " .. tostring(err):sub(1, 32)
                Win:Notify({ Title = "Lỗi Hub", Text = tostring(err):sub(1, 36), Duration = 3 })
            end
        end
    })
end

TabUpdate:Label({
    Text = "v3.3 • Worker wandering-sea-74a9\n• Cập nhật endpoint chat xuyên server mới\n• Hiển thị số người dùng script online dạng xng",
    Height = 68
})

local NoteBox = TabNote:TextBox({
    Default = "",
    Placeholder = "Nhập ghi chú hiển thị nổi trên màn hình...",
    Height = 52,
    MultiLine = true
})
local currentNoteSize = 20
local isNoteShowing = false
local hasNoteBg = false
local noteColors = {
    { Name = "TRẮNG", Val = Color3.fromRGB(255, 255, 255) },
    { Name = "VÀNG GOLD", Val = Color3.fromRGB(255, 215, 0) },
    { Name = "XANH NEON", Val = Color3.fromRGB(0, 255, 170) },
    { Name = "ĐỎ RỰC", Val = Color3.fromRGB(255, 65, 65) },
    { Name = "XANH DƯƠNG", Val = Color3.fromRGB(0, 170, 255) },
    { Name = "TÍM HỒNG", Val = Color3.fromRGB(220, 100, 255) }
}
local noteColorIdx = 1
local noteEffects = { "KHÔNG", "CẦU VỒNG (RGB)", "NHẤP NHÁY (PULSE)", "PHÁT SÁNG (NEON)", "LƠ LỬNG (FLOAT)" }
local noteEffectIdx = 1

NoteBox:GetPropertyChangedSignal("Text"):Connect(function()
    DisplayLabel.Text = (NoteBox.Text == "") and "Ghi chú trống..." or NoteBox.Text
end)

local NoteToggleBtn
NoteToggleBtn = TabNote:Button({
    Name = "👁️ Hiện / Ẩn Ghi Chú",
    Callback = function()
        isNoteShowing = not isNoteShowing
        DisplayContainer.Visible = isNoteShowing
        if isNoteShowing and NoteBox.Text ~= "" then DisplayLabel.Text = NoteBox.Text end
        NoteToggleBtn.Text = isNoteShowing and "🙈 Đang Hiện Ghi Chú (Bấm để Ẩn)" or "👁️ Hiện / Ẩn Ghi Chú"
    end
})
TabNote:Button({
    Name = "🗑️ Xóa Nội Dung Ghi Chú",
    Callback = function() NoteBox.Text = ""; DisplayLabel.Text = "" end
})
local NoteSizeBtn
NoteSizeBtn = TabNote:Button({
    Name = "🔠 Cỡ Chữ: 20 (Bấm để tăng)",
    Callback = function()
        currentNoteSize = currentNoteSize + 4
        if currentNoteSize > 48 then currentNoteSize = 14 end
        DisplayLabel.TextSize = currentNoteSize
        NoteSizeBtn.Text = "🔠 Cỡ Chữ: " .. currentNoteSize .. " (Bấm để đổi)"
    end
})
local NoteColorBtn
NoteColorBtn = TabNote:Button({
    Name = "🎨 Màu Chữ: TRẮNG",
    Callback = function()
        noteColorIdx = (noteColorIdx % #noteColors) + 1
        DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val
        NoteColorBtn.Text = "🎨 Màu Chữ: " .. noteColors[noteColorIdx].Name
    end
})
local NoteEffectBtn
NoteEffectBtn = TabNote:Button({
    Name = "✨ Hiệu Ứng: KHÔNG",
    Callback = function()
        noteEffectIdx = (noteEffectIdx % #noteEffects) + 1
        local eff = noteEffects[noteEffectIdx]
        NoteEffectBtn.Text = "✨ Hiệu Ứng: " .. eff
        DisplayLabel.TextTransparency = 0
        TextStroke.Color = Color3.fromRGB(0, 0, 0)
        TextStroke.Thickness = 2.5
        DisplayLabel.TextColor3 = noteColors[noteColorIdx].Val
        if eff == "PHÁT SÁNG (NEON)" then
            TextStroke.Color = noteColors[noteColorIdx].Val
            TextStroke.Thickness = 3.5
            DisplayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
})
local NoteBgBtn
NoteBgBtn = TabNote:Button({
    Name = "⬛ Nền Chữ: TẮT",
    Callback = function()
        hasNoteBg = not hasNoteBg
        if hasNoteBg then
            DisplayContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
            DisplayContainer.BackgroundTransparency = 0.35
            if not DisplayContainer:FindFirstChild("UICorner") then
                Instance.new("UICorner", DisplayContainer).CornerRadius = UDim.new(0, 10)
            end
            NoteBgBtn.Text = "⬛ Nền Chữ: BẬT"
        else
            DisplayContainer.BackgroundTransparency = 1
            NoteBgBtn.Text = "⬛ Nền Chữ: TẮT"
        end
    end
})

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

    HomeStatsLbl.Text = string.format(
        "🏠 %s\n👤 %d/%d | ⏱️ %s | 🇻🇳 %s | ⚡ %d FPS | 📶 %dms",
        tostring(cachedGameName),
        #Players:GetPlayers(),
        Players.MaxPlayers,
        runTimeStr,
        vnClockStr,
        currentFps,
        ping
    )

    if DynamicIsland.Visible then
        IslandVnClockLabel.Text = getVnBlinkingClock()
    end
end)

Win:Notify({ Title = "Throw Food Hub", Text = "Đã gắn link Worker & Scarce UI", Duration = 3 })
