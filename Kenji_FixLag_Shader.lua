-- ----------------------------------------------------------- //
local cg = game:GetService("CoreGui")
-- ----------------------------------------------------------- //
local uis = game:GetService("UserInputService")
-- ----------------------------------------------------------- //
local ts = game:GetService("TweenService")
-- ----------------------------------------------------------- //
local rs = game:GetService("RunService")
-- ----------------------------------------------------------- //
local plrs = game:GetService("Players")
-- ----------------------------------------------------------- //
local lp = plrs.LocalPlayer
-- ----------------------------------------------------------- //
local hs = game:GetService("HttpService")
-- ----------------------------------------------------------- //
local spaceimg = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/Themes/space%20black.jpg"
-- ----------------------------------------------------------- //
local inoimg = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/Themes/Inoitoh.png"
-- ----------------------------------------------------------- //
local function geticon()
    local name = "ScarceIcon.png"
    local url = "https://raw.githubusercontent.com/holymolyaaa/Scarce-UI-lib/refs/heads/main/ScarceIcon.png"
    if not isfile(name) then
        local req = request or http_request or (syn and syn.request)
        if req then
            local ok, res = pcall(req, { Url = url, Method = "GET" })
            if ok and res and res.Body then
                pcall(writefile, name, res.Body)
            end
        end
    end
    local ok, asset = pcall(getcustomasset, name)
    if ok and type(asset) == "string" and asset ~= "" then
        return asset
    end
    return nil
end
-- ----------------------------------------------------------- //
local Scarce = {}
-- ----------------------------------------------------------- //
function Scarce:CreateWindow(opts)
    opts = opts or {}
    local wname = opts.Name or "Scarce"
    for _, n in ipairs({"ScarceUI", "ownui"}) do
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
    main.Size = UDim2.fromOffset(700, 480)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.ZIndex = 10
    main.Visible = true
    main.Parent = sg
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = main
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(55, 55, 55)
    stroke.Thickness = 1
    stroke.Parent = main
    -- ----------------------------------------------------------- //
    local bgimg = Instance.new("ImageLabel")
    bgimg.Name = "bgimg"
    bgimg.Size = UDim2.fromScale(1, 1)
    bgimg.BackgroundTransparency = 1
    bgimg.Image = ""
    bgimg.ImageTransparency = 1
    bgimg.ScaleType = Enum.ScaleType.Crop
    bgimg.ZIndex = 1
    bgimg.Parent = main
    -- ----------------------------------------------------------- //
    local bgimgc = Instance.new("UICorner")
    bgimgc.CornerRadius = UDim.new(0, 8)
    bgimgc.Parent = bgimg
    -- ----------------------------------------------------------- //
    local bggrad = Instance.new("UIGradient")
    bggrad.Enabled = false
    bggrad.Parent = main

    local top = Instance.new("Frame")
    top.Name = "top"
    top.Position = UDim2.fromOffset(0, 0)
    top.Size = UDim2.new(1, 0, 0, 46)
    top.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
    top.BorderSizePixel = 0
    top.ZIndex = 11
    top.Parent = main
    local topc = Instance.new("UICorner")
    topc.CornerRadius = UDim.new(0, 8)
    topc.Parent = top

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
    -- ----------------------------------------------------------- //
    local tg = Instance.new("UIGradient")
    tg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(120, 120, 120)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 60, 60)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(120, 120, 120)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    tg.Offset = Vector2.new(-1, 0)
    tg.Parent = timg
    -- ----------------------------------------------------------- //
    task.spawn(function()
        while sg.Parent do
            tg.Offset = Vector2.new(-1, 0)
            local tw = ts:Create(tg, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Offset = Vector2.new(1, 0),
            })
            tw:Play()
            tw.Completed:Wait()
            task.wait(3)
        end
    end)

    local sec = Instance.new("Frame")
    sec.Name = "sec"
    sec.Position = UDim2.fromOffset(14, 58)
    sec.Size = UDim2.new(0, 230, 1, -72)
    sec.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    sec.BorderSizePixel = 0
    sec.ZIndex = 11
    sec.Parent = main
    local secc = Instance.new("UICorner")
    secc.CornerRadius = UDim.new(0, 6)
    secc.Parent = sec
    local secpad = Instance.new("UIPadding")
    secpad.PaddingTop = UDim.new(0, 10)
    secpad.PaddingLeft = UDim.new(0, 8)
    secpad.PaddingRight = UDim.new(0, 8)
    secpad.Parent = sec
    local seclist = Instance.new("UIListLayout")
    seclist.SortOrder = Enum.SortOrder.LayoutOrder
    seclist.Padding = UDim.new(0, 8)
    seclist.Parent = sec
    -- ----------------------------------------------------------- //
    if opts.Icon and opts.Icon ~= "" then
        local icwrap = Instance.new("Frame")
        icwrap.Name = "icon"
        icwrap.LayoutOrder = 0
        icwrap.Size = UDim2.new(1, 0, 0, 36)
        icwrap.BackgroundTransparency = 1
        icwrap.ZIndex = 12
        icwrap.Parent = sec
        -- ----------------------------------------------------------- //
        local ic = Instance.new("ImageLabel")
        ic.Name = "img"
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.fromScale(0.5, 0.5)
        ic.Size = UDim2.fromOffset(24, 24)
        ic.BackgroundTransparency = 1
        ic.Image = opts.Icon
        ic.ScaleType = Enum.ScaleType.Fit
        ic.ImageColor3 = Color3.fromRGB(220, 220, 220)
        ic.ZIndex = 12
        ic.Parent = icwrap
    end

    local sec2 = Instance.new("Frame")
    sec2.Name = "sec2"
    sec2.Position = UDim2.fromOffset(258, 58)
    sec2.Size = UDim2.new(1, -272, 1, -72)
    sec2.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    sec2.BorderSizePixel = 0
    sec2.ZIndex = 11
    sec2.Parent = main
    local sec2c = Instance.new("UICorner")
    sec2c.CornerRadius = UDim.new(0, 6)
    sec2c.Parent = sec2
    -- ----------------------------------------------------------- //
    local ibtns = {}
    local win
    local applytheme
    -- ----------------------------------------------------------- //
    local function setcontenttrans(on)
        for _, d in ipairs(sec2:GetDescendants()) do
            if d:IsA("TextButton") or d:IsA("Frame") or d:IsA("TextBox") or d:IsA("ScrollingFrame") then
                if d.Name ~= "bar" and d.Name ~= "knob" and d.Name ~= "dot" then
                    if on then
                        if d.BackgroundTransparency < 1 then
                            d.BackgroundTransparency = 0.35
                        end
                    else
                        if d:IsA("TextButton") or d:IsA("TextBox") then
                            d.BackgroundTransparency = 0
                        elseif d:IsA("ScrollingFrame") then
                            d.BackgroundTransparency = 1
                        elseif d:IsA("Frame") then
                            if d.BackgroundTransparency < 1 then
                                d.BackgroundTransparency = 0
                            end
                        end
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
    -- ----------------------------------------------------------- //
    local function resettheme()
        bgimg.Image = ""
        bgimg.ImageTransparency = 1
        bggrad.Enabled = false
        main.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        main.BackgroundTransparency = 0
        top.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
        top.BackgroundTransparency = 0
        sec.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
        sec.BackgroundTransparency = 0
        sec2.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
        sec2.BackgroundTransparency = 0
        stroke.Color = Color3.fromRGB(55, 55, 55)
        timg.ImageTransparency = 0
        for _, b in ipairs(ibtns) do
            b.ImageTransparency = 0
        end
        setcontenttrans(false)
    end
    -- ----------------------------------------------------------- //
    local function getasset(path)
        local p = tostring(path or "")
        if p == "" then return "" end
        if string.find(p, "rbxassetid://") or string.find(p, "http") then
            return p
        end
        local ok, a = pcall(function() return getcustomasset(p) end)
        if ok and a and a ~= "" then return a end
        local base = string.match(p, "([^\\/]+)$") or p
        if base ~= p then
            local okb, ab = pcall(function() return getcustomasset(base) end)
            if okb and ab and ab ~= "" then return ab end
        end
        local ok2, data = pcall(function() return readfile(p) end)
        if ok2 and type(data) == "string" and #data > 0 then
            local name = "scarce_custom_" .. tostring(math.floor(os.clock() * 1000)) .. ".img"
            local ok3 = pcall(function() writefile(name, data) end)
            if ok3 then
                local ok4, a2 = pcall(function() return getcustomasset(name) end)
                if ok4 and a2 then return a2 end
            end
        end
        local ok5, data2 = pcall(function() return readfile(base) end)
        if ok5 and type(data2) == "string" and #data2 > 0 then
            local name2 = "scarce_custom_" .. tostring(math.floor(os.clock() * 1000)) .. ".img"
            local ok6 = pcall(function() writefile(name2, data2) end)
            if ok6 then
                local ok7, a3 = pcall(function() return getcustomasset(name2) end)
                if ok7 and a3 then return a3 end
            end
        end
        if base == "space black.jpg" and not isfile("space black.jpg") then
            local req = request or http_request or (syn and syn.request)
            if req then
                local okr, res = pcall(req, { Url = spaceimg, Method = "GET" })
                if okr and res and res.Body then
                    pcall(writefile, "space black.jpg", res.Body)
                    local ok8, a4 = pcall(function() return getcustomasset("space black.jpg") end)
                    if ok8 and a4 and a4 ~= "" then return a4 end
                end
            end
        end
        if base == "Inoitoh.png" and not isfile("Inoitoh.png") then
            local req = request or http_request or (syn and syn.request)
            if req then
                local okr, res = pcall(req, { Url = inoimg, Method = "GET" })
                if okr and res and res.Body then
                    pcall(writefile, "Inoitoh.png", res.Body)
                    local ok8, a4 = pcall(function() return getcustomasset("Inoitoh.png") end)
                    if ok8 and a4 and a4 ~= "" then return a4 end
                end
            end
        end
        return ""
    end
    -- ----------------------------------------------------------- //
    applytheme = function(kind, val)
        if kind == "default" then
            resettheme()
        elseif kind == "space" then
            resettheme()
            local asset = getasset("space black.jpg")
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
            timg.ImageTransparency = 0
            for _, b in ipairs(ibtns) do
                b.ImageTransparency = 0
            end
            setcontenttrans(true)
        elseif kind == "ino" then
            resettheme()
            local asset = getasset("Inoitoh.png")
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
            timg.ImageTransparency = 0
            for _, b in ipairs(ibtns) do
                b.ImageTransparency = 0
            end
            setcontenttrans(true)
        elseif kind == "custom" then
            local asset = getasset(val)
            if asset == "" then
                if win and win.Notify then
                    win:Notify({ Title = "Scarce", Text = "could not load image", Duration = 3 })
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
            timg.ImageTransparency = 0
            for _, b in ipairs(ibtns) do
                b.ImageTransparency = 0
            end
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
    mini.TextSize = 15
    mini.Font = Enum.Font.Gotham
    mini.AutoButtonColor = false
    mini.Visible = false
    mini.ZIndex = 30
    mini.Parent = sg
    local minic = Instance.new("UICorner")
    minic.CornerRadius = UDim.new(0, 8)
    minic.Parent = mini
    local minis = Instance.new("UIStroke")
    minis.Color = Color3.fromRGB(55, 55, 55)
    minis.Thickness = 1
    minis.Parent = mini
    -- ----------------------------------------------------------- //
    local setp = Instance.new("CanvasGroup")
    setp.Name = "setp"
    setp.AnchorPoint = Vector2.new(0.5, 0)
    setp.Size = UDim2.fromOffset(700, 170)
    setp.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    setp.BorderSizePixel = 0
    setp.Visible = false
    setp.GroupTransparency = 1
    setp.ZIndex = 20
    setp.Parent = sg
    -- ----------------------------------------------------------- //
    local setpc = Instance.new("UICorner")
    setpc.CornerRadius = UDim.new(0, 8)
    setpc.Parent = setp
    -- ----------------------------------------------------------- //
    local setps = Instance.new("UIStroke")
    setps.Color = Color3.fromRGB(55, 55, 55)
    setps.Thickness = 1
    setps.Parent = setp
    -- ----------------------------------------------------------- //
    local setin = Instance.new("Frame")
    setin.Name = "in"
    setin.Position = UDim2.fromOffset(12, 12)
    setin.Size = UDim2.new(1, -24, 1, -24)
    setin.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    setin.BorderSizePixel = 0
    setin.ZIndex = 21
    setin.Parent = setp
    -- ----------------------------------------------------------- //
    local setinc = Instance.new("UICorner")
    setinc.CornerRadius = UDim.new(0, 6)
    setinc.Parent = setin
    -- ----------------------------------------------------------- //
    local setrz = Instance.new("TextButton")
    setrz.Name = "rz"
    setrz.AnchorPoint = Vector2.new(1, 1)
    setrz.Position = UDim2.new(1, -10, 1, -8)
    setrz.Size = UDim2.fromOffset(46, 8)
    setrz.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    setrz.BorderSizePixel = 0
    setrz.Text = ""
    setrz.AutoButtonColor = false
    setrz.ZIndex = 24
    setrz.Parent = setp
    -- ----------------------------------------------------------- //
    local setrzc = Instance.new("UICorner")
    setrzc.CornerRadius = UDim.new(1, 0)
    setrzc.Parent = setrz
    -- ----------------------------------------------------------- //
    local rzdrag = false
    local rzstarty = 0
    local rzstarth = 0
    -- ----------------------------------------------------------- //
    setrz.MouseEnter:Connect(function()
        ts:Create(setrz, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(90, 90, 90) }):Play()
    end)
    -- ----------------------------------------------------------- //
    setrz.MouseLeave:Connect(function()
        if not rzdrag then
            ts:Create(setrz, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(55, 55, 55) }):Play()
        end
    end)
    -- ----------------------------------------------------------- //
    setrz.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            rzdrag = true
            rzstarty = i.Position.Y
            rzstarth = setp.Size.Y.Offset
        end
    end)
    -- ----------------------------------------------------------- //
    setrz.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            rzdrag = false
            ts:Create(setrz, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(55, 55, 55) }):Play()
        end
    end)
    -- ----------------------------------------------------------- //
    uis.InputChanged:Connect(function(i)
        if rzdrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local dy = i.Position.Y - rzstarty
            local nh = math.clamp(rzstarth + dy, 140, 320)
            setp.Size = UDim2.fromOffset(setp.Size.X.Offset, nh)
        end
    end)
    -- ----------------------------------------------------------- //
    local reqp = Instance.new("CanvasGroup")
    reqp.Name = "reqp"
    reqp.AnchorPoint = Vector2.new(0.5, 1)
    reqp.Size = UDim2.fromOffset(700, 160)
    reqp.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    reqp.BorderSizePixel = 0
    reqp.Visible = false
    reqp.GroupTransparency = 1
    reqp.ZIndex = 20
    reqp.Parent = sg
    -- ----------------------------------------------------------- //
    local reqpc = Instance.new("UICorner")
    reqpc.CornerRadius = UDim.new(0, 8)
    reqpc.Parent = reqp
    -- ----------------------------------------------------------- //
    local reqps = Instance.new("UIStroke")
    reqps.Color = Color3.fromRGB(55, 55, 55)
    reqps.Thickness = 1
    reqps.Parent = reqp
    -- ----------------------------------------------------------- //
    local reqin = Instance.new("Frame")
    reqin.Name = "in"
    reqin.Position = UDim2.fromOffset(12, 12)
    reqin.Size = UDim2.new(1, -24, 1, -24)
    reqin.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    reqin.BorderSizePixel = 0
    reqin.ZIndex = 21
    reqin.Parent = reqp
    -- ----------------------------------------------------------- //
    local reqinc = Instance.new("UICorner")
    reqinc.CornerRadius = UDim.new(0, 6)
    reqinc.Parent = reqin
    -- ----------------------------------------------------------- //
    local reqtxt = Instance.new("TextLabel")
    reqtxt.Name = "txt"
    reqtxt.Position = UDim2.fromOffset(12, 10)
    reqtxt.Size = UDim2.new(1, -24, 0, 28)
    reqtxt.BackgroundTransparency = 1
    reqtxt.Text = "Feel free to send suggestions, and I might think about updating the UI later based from your suggestion."
    reqtxt.TextColor3 = Color3.fromRGB(200, 200, 200)
    reqtxt.TextTransparency = 0.35
    reqtxt.TextSize = 12
    reqtxt.Font = Enum.Font.Gotham
    reqtxt.TextXAlignment = Enum.TextXAlignment.Left
    reqtxt.TextYAlignment = Enum.TextYAlignment.Top
    reqtxt.TextWrapped = true
    reqtxt.ZIndex = 22
    reqtxt.Parent = reqin
    -- ----------------------------------------------------------- //
    local reqbox = Instance.new("TextBox")
    reqbox.Name = "box"
    reqbox.Position = UDim2.fromOffset(12, 44)
    reqbox.Size = UDim2.new(1, -24, 0, 44)
    reqbox.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
    reqbox.BorderSizePixel = 0
    reqbox.Text = ""
    reqbox.PlaceholderText = "type your suggestion..."
    reqbox.TextColor3 = Color3.fromRGB(230, 230, 230)
    reqbox.PlaceholderColor3 = Color3.fromRGB(130, 130, 130)
    reqbox.TextSize = 13
    reqbox.Font = Enum.Font.Gotham
    reqbox.ClearTextOnFocus = false
    reqbox.TextXAlignment = Enum.TextXAlignment.Left
    reqbox.TextYAlignment = Enum.TextYAlignment.Top
    reqbox.TextWrapped = true
    reqbox.MultiLine = true
    reqbox.ZIndex = 22
    reqbox.Parent = reqin
    -- ----------------------------------------------------------- //
    local reqboxc = Instance.new("UICorner")
    reqboxc.CornerRadius = UDim.new(0, 6)
    reqboxc.Parent = reqbox
    -- ----------------------------------------------------------- //
    local reqboxp = Instance.new("UIPadding")
    reqboxp.PaddingLeft = UDim.new(0, 10)
    reqboxp.PaddingRight = UDim.new(0, 10)
    reqboxp.PaddingTop = UDim.new(0, 8)
    reqboxp.Parent = reqbox
    -- ----------------------------------------------------------- //
    local reqboxs = Instance.new("UIStroke")
    reqboxs.Color = Color3.fromRGB(60, 60, 60)
    reqboxs.Thickness = 1
    reqboxs.Parent = reqbox
    -- ----------------------------------------------------------- //
    local reqsend = Instance.new("TextButton")
    reqsend.Name = "send"
    reqsend.AnchorPoint = Vector2.new(1, 1)
    reqsend.Position = UDim2.new(1, -12, 1, -10)
    reqsend.Size = UDim2.fromOffset(84, 30)
    reqsend.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    reqsend.BorderSizePixel = 0
    reqsend.Text = "Send"
    reqsend.TextColor3 = Color3.fromRGB(235, 235, 235)
    reqsend.TextSize = 13
    reqsend.Font = Enum.Font.Gotham
    reqsend.AutoButtonColor = false
    reqsend.ZIndex = 22
    reqsend.Parent = reqin
    -- ----------------------------------------------------------- //
    local reqsendc = Instance.new("UICorner")
    reqsendc.CornerRadius = UDim.new(0, 6)
    reqsendc.Parent = reqsend
    -- ----------------------------------------------------------- //
    local reqsends = Instance.new("UIStroke")
    reqsends.Color = Color3.fromRGB(65, 65, 65)
    reqsends.Thickness = 1
    reqsends.Parent = reqsend
    -- ----------------------------------------------------------- //
    reqsend.MouseEnter:Connect(function()
        ts:Create(reqsend, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(52, 52, 52) }):Play()
    end)
    -- ----------------------------------------------------------- //
    reqsend.MouseLeave:Connect(function()
        ts:Create(reqsend, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(40, 40, 40) }):Play()
    end)
    -- ----------------------------------------------------------- //
    local reqopen = false
    -- ----------------------------------------------------------- //
    local function syncreq()
        local ap = main.AbsolutePosition
        local asz = main.AbsoluteSize
        local ss = reqp.Size
        reqp.Position = UDim2.fromOffset(ap.X + (asz.X / 2), ap.Y - 8)
        reqp.Size = UDim2.fromOffset(asz.X, ss.Y.Offset)
    end
    -- ----------------------------------------------------------- //
    local function closereq()
        if not reqopen then return end
        reqopen = false
        local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        ts:Create(reqp, ti, { GroupTransparency = 1 }):Play()
        ts:Create(reqps, ti, { Transparency = 1 }):Play()
        task.delay(0.2, function()
            if not reqopen then
                reqp.Visible = false
            end
        end)
    end
    -- ----------------------------------------------------------- //
    local function openreq()
        if reqopen then return end
        reqopen = true
        syncreq()
        reqp.GroupTransparency = 1
        reqps.Transparency = 1
        reqp.Visible = true
        local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        ts:Create(reqp, ti, { GroupTransparency = 0 }):Play()
        ts:Create(reqps, ti, { Transparency = 0 }):Play()
    end
    -- ----------------------------------------------------------- //
    local function togglereq()
        if reqopen then closereq() else openreq() end
    end
    -- ----------------------------------------------------------- //
    main:GetPropertyChangedSignal("Position"):Connect(syncreq)
    main:GetPropertyChangedSignal("Size"):Connect(syncreq)
    main:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncreq)
    main:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncreq)
    -- ----------------------------------------------------------- //
    local function getreqfn()
        if syn and syn.request then return syn.request end
        if http and http.request then return http.request end
        if http_request then return http_request end
        if request then return request end
        if fluxus and fluxus.request then return fluxus.request end
        return nil
    end
    -- ----------------------------------------------------------- //
    reqsend.MouseButton1Click:Connect(function()
        local msg = tostring(reqbox.Text or "")
        if msg == "" then return end
        local fn = getreqfn()
        if not fn then
            if win and win.Notify then
                win:Notify({ Title = "Scarce", Text = "no request function", Duration = 3 })
            end
            return
        end
        local lp = plrs.LocalPlayer
        local uname = lp and lp.Name or "unknown"
        local dname = lp and lp.DisplayName or uname
        local uid = lp and lp.UserId or 0
        local head = ""
        pcall(function()
            head = plrs:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if string.find(head, "rbxthumb://") then
            head = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(uid) .. "&width=150&height=150&format=png"
        end
        local embed = {
            title = "Scarce Suggestion",
            description = msg,
            color = 10197915,
            fields = {
                { name = "Username", value = uname, inline = true },
                { name = "Display", value = dname, inline = true },
            },
            footer = { text = "Scarce UI" },
        }
        if head ~= "" then
            embed.thumbnail = { url = head }
        end
        local body = hs:JSONEncode({ embeds = { embed } })
        local ok, res = pcall(function()
            return fn({
                Url = "https://example.invalid/disabled-webhook",
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = body,
            })
        end)
        if ok then
            reqbox.Text = ""
            if win and win.Notify then
                win:Notify({ Title = "Scarce", Text = "sent", Duration = 3 })
            end
        else
            if win and win.Notify then
                win:Notify({ Title = "Scarce", Text = "failed to send", Duration = 3 })
            end
        end
    end)
    -- ----------------------------------------------------------- //
    local stitle = Instance.new("TextLabel")
    stitle.Name = "s"
    stitle.Position = UDim2.fromOffset(14, 10)
    stitle.Size = UDim2.fromOffset(24, 24)
    stitle.BackgroundTransparency = 1
    stitle.Text = "S"
    stitle.TextColor3 = Color3.fromRGB(235, 235, 235)
    stitle.TextSize = 20
    stitle.Font = Enum.Font.GothamBold
    stitle.TextXAlignment = Enum.TextXAlignment.Left
    stitle.ZIndex = 22
    stitle.Parent = setin
    -- ----------------------------------------------------------- //
    local srow = Instance.new("Frame")
    srow.Name = "row"
    srow.Position = UDim2.fromOffset(14, 44)
    srow.Size = UDim2.new(1, -28, 0, 40)
    srow.BackgroundTransparency = 1
    srow.ZIndex = 22
    srow.Parent = setin
    -- ----------------------------------------------------------- //
    local srl = Instance.new("UIListLayout")
    srl.FillDirection = Enum.FillDirection.Horizontal
    srl.SortOrder = Enum.SortOrder.LayoutOrder
    srl.Padding = UDim.new(0, 10)
    srl.Parent = srow
    -- ----------------------------------------------------------- //
    local cbox = Instance.new("TextBox")
    cbox.Name = "custom"
    cbox.Position = UDim2.fromOffset(14, 96)
    cbox.Size = UDim2.new(1, -28, 0, 34)
    cbox.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
    cbox.BorderSizePixel = 0
    cbox.Text = ""
    cbox.PlaceholderText = "paste image path or asset id..."
    cbox.TextColor3 = Color3.fromRGB(230, 230, 230)
    cbox.PlaceholderColor3 = Color3.fromRGB(130, 130, 130)
    cbox.TextSize = 13
    cbox.Font = Enum.Font.Gotham
    cbox.ClearTextOnFocus = false
    cbox.TextXAlignment = Enum.TextXAlignment.Left
    cbox.Visible = false
    cbox.ZIndex = 22
    cbox.Parent = setin
    -- ----------------------------------------------------------- //
    local cboxc = Instance.new("UICorner")
    cboxc.CornerRadius = UDim.new(0, 6)
    cboxc.Parent = cbox
    -- ----------------------------------------------------------- //
    local cboxp = Instance.new("UIPadding")
    cboxp.PaddingLeft = UDim.new(0, 10)
    cboxp.PaddingRight = UDim.new(0, 10)
    cboxp.Parent = cbox
    -- ----------------------------------------------------------- //
    local cboxs = Instance.new("UIStroke")
    cboxs.Color = Color3.fromRGB(60, 60, 60)
    cboxs.Thickness = 1
    cboxs.Parent = cbox
    -- ----------------------------------------------------------- //
    local setopen = false
    -- ----------------------------------------------------------- //
    local function mksetbtn(name, order)
        local b = Instance.new("TextButton")
        b.Name = name
        b.LayoutOrder = order
        b.Size = UDim2.fromOffset(120, 38)
        b.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
        b.BorderSizePixel = 0
        b.Text = name
        b.TextColor3 = Color3.fromRGB(225, 225, 225)
        b.TextSize = 14
        b.Font = Enum.Font.Gotham
        b.AutoButtonColor = false
        b.ZIndex = 23
        b.Parent = srow
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 6)
        bc.Parent = b
        local bs = Instance.new("UIStroke")
        bs.Color = Color3.fromRGB(60, 60, 60)
        bs.Thickness = 1
        bs.Parent = b
        b.MouseEnter:Connect(function()
            ts:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(42, 42, 42) }):Play()
        end)
        b.MouseLeave:Connect(function()
            ts:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(32, 32, 32) }):Play()
        end)
        return b
    end
    -- ----------------------------------------------------------- //
    local defb = mksetbtn("Default", 1)
    local spaceb = mksetbtn("Space", 2)
    local inob = mksetbtn("Ino", 3)
    local customb = mksetbtn("Custom", 4)
    -- ----------------------------------------------------------- //
    defb.MouseButton1Click:Connect(function()
        cbox.Visible = false
        if applytheme then applytheme("default") end
    end)
    -- ----------------------------------------------------------- //
    spaceb.MouseButton1Click:Connect(function()
        cbox.Visible = false
        if applytheme then applytheme("space") end
    end)
    -- ----------------------------------------------------------- //
    inob.MouseButton1Click:Connect(function()
        cbox.Visible = false
        if applytheme then applytheme("ino") end
    end)
    -- ----------------------------------------------------------- //
    customb.MouseButton1Click:Connect(function()
        cbox.Visible = not cbox.Visible
    end)
    -- ----------------------------------------------------------- //
    cbox.FocusLost:Connect(function(enter)
        if enter and cbox.Text ~= "" and applytheme then
            applytheme("custom", cbox.Text)
        end
    end)
    -- ----------------------------------------------------------- //
    local function syncset()
        local ap = main.AbsolutePosition
        local asz = main.AbsoluteSize
        local ss = setp.Size
        setp.Position = UDim2.fromOffset(ap.X + (asz.X / 2), ap.Y + asz.Y + 8)
        setp.Size = UDim2.fromOffset(asz.X, ss.Y.Offset)
    end
    -- ----------------------------------------------------------- //
    local function closeset()
        if not setopen then return end
        setopen = false
        local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        ts:Create(setp, ti, { GroupTransparency = 1 }):Play()
        ts:Create(setps, ti, { Transparency = 1 }):Play()
        task.delay(0.35, function()
            if not setopen then
                setp.Visible = false
            end
        end)
    end
    -- ----------------------------------------------------------- //
    local function openset()
        if setopen then return end
        setopen = true
        syncset()
        setp.GroupTransparency = 1
        setps.Transparency = 1
        setp.Visible = true
        local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        ts:Create(setp, ti, { GroupTransparency = 0 }):Play()
        ts:Create(setps, ti, { Transparency = 0 }):Play()
    end
    -- ----------------------------------------------------------- //
    local function toggleset()
        if setopen then closeset() else openset() end
    end
    -- ----------------------------------------------------------- //
    main:GetPropertyChangedSignal("Position"):Connect(syncset)
    main:GetPropertyChangedSignal("Size"):Connect(syncset)
    main:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncset)
    main:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncset)
    -- ----------------------------------------------------------- //

    local setcb = opts.Settings or opts.OnSettings
    local reqcb = opts.Requests or opts.Suggestions
    -- ----------------------------------------------------------- //
    local btns = {
        { n = "set", img = "rbxassetid://80758916183665", x = -116 },
        { n = "min", img = "rbxassetid://121304296213645", x = -84 },
        { n = "max", img = "rbxassetid://76045941763188", x = -52 },
        { n = "close", img = "rbxassetid://110786993356448", x = -20 },
    }
    local maxed = false
    local oldsize = main.Size
    local oldpos = main.Position
    local busy = false
    ibtns = {}
    local function minisize() return mini.Size end
    local function minipos()
        local ssz = minisize()
        return UDim2.new(1, -(20 + (ssz.X.Offset / 2)), 1, -(40 + (ssz.Y.Offset / 2)))
    end
    local function fadeicons(v)
        for _, b in ipairs(ibtns) do
            ts:Create(b, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { ImageTransparency = v }):Play()
        end
        ts:Create(timg, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { ImageTransparency = v }):Play()
    end
    local function showmain()
        if busy then return end
        busy = true
        mini.Visible = false
        main.Visible = true
        main.Size = minisize()
        main.Position = minipos()
        fadeicons(0)
        local t = ts:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = oldsize, Position = oldpos })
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
        reqopen = false
        reqp.Visible = false
        fadeicons(1)
        local t = ts:Create(main, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), { Size = minisize(), Position = minipos() })
        t:Play()
        t.Completed:Once(function() main.Visible = false mini.Visible = true busy = false end)
    end
    mini.MouseButton1Click:Connect(function() showmain() end)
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
        table.insert(ibtns, btn)
        btn.MouseEnter:Connect(function()
            ts:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { ImageColor3 = Color3.fromRGB(255, 255, 255), Size = UDim2.fromOffset(23, 23) }):Play()
        end)
        btn.MouseLeave:Connect(function()
            ts:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { ImageColor3 = Color3.fromRGB(200, 200, 200), Size = UDim2.fromOffset(20, 20) }):Play()
        end)
        btn.MouseButton1Click:Connect(function()
            if b.n == "close" then
                sg:Destroy()
            elseif b.n == "min" then
                hidemain()
            elseif b.n == "max" then
                maxed = not maxed
                if maxed then
                    oldsize = main.Size
                    oldpos = main.Position
                    ts:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(900, 650), Position = UDim2.fromScale(0.5, 0.5) }):Play()
                else
                    ts:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = oldsize, Position = oldpos }):Play()
                end
            elseif b.n == "set" then
                toggleset()
                if setcb then setcb() end
            elseif b.n == "req" then
                togglereq()
                if reqcb then reqcb() end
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

    local tip = Instance.new("Frame")
    tip.Name = "tip"
    tip.AutomaticSize = Enum.AutomaticSize.XY
    tip.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    tip.BorderSizePixel = 0
    tip.Visible = false
    tip.ZIndex = 60
    tip.Parent = sg
    -- ----------------------------------------------------------- //
    local tipc = Instance.new("UICorner")
    tipc.CornerRadius = UDim.new(0, 6)
    tipc.Parent = tip
    -- ----------------------------------------------------------- //
    local tips = Instance.new("UIStroke")
    tips.Color = Color3.fromRGB(55, 55, 55)
    tips.Thickness = 1
    tips.Parent = tip
    -- ----------------------------------------------------------- //
    local tipp = Instance.new("UIPadding")
    tipp.PaddingTop = UDim.new(0, 6)
    tipp.PaddingBottom = UDim.new(0, 6)
    tipp.PaddingLeft = UDim.new(0, 8)
    tipp.PaddingRight = UDim.new(0, 8)
    tipp.Parent = tip
    -- ----------------------------------------------------------- //
    local tipl = Instance.new("TextLabel")
    tipl.Name = "lbl"
    tipl.AutomaticSize = Enum.AutomaticSize.XY
    tipl.BackgroundTransparency = 1
    tipl.Text = ""
    tipl.TextColor3 = Color3.fromRGB(230, 230, 230)
    tipl.TextSize = 13
    tipl.Font = Enum.Font.Gotham
    tipl.TextXAlignment = Enum.TextXAlignment.Left
    tipl.ZIndex = 61
    tipl.Parent = tip
    -- ----------------------------------------------------------- //
    local tipon = false
    -- ----------------------------------------------------------- //
    local function showtip(txt)
        tipl.Text = txt
        tip.Visible = true
        tipon = true
    end
    -- ----------------------------------------------------------- //
    local function hidetip()
        tip.Visible = false
        tipon = false
    end
    -- ----------------------------------------------------------- //
    local tipcon
    tipcon = rs.RenderStepped:Connect(function()
        if not sg.Parent then
            if tipcon then tipcon:Disconnect() end
            return
        end
        if not tipon then return end
        local m = uis:GetMouseLocation()
        tip.Position = UDim2.fromOffset(m.X + 8, m.Y + 8)
    end)
    -- ----------------------------------------------------------- //
    sg.Destroying:Connect(function()
        if tipcon then tipcon:Disconnect() tipcon = nil end
    end)
    -- ----------------------------------------------------------- //
    local nholder = Instance.new("Frame")
    nholder.Name = "nholder"
    nholder.AnchorPoint = Vector2.new(1, 0)
    nholder.Position = UDim2.new(1, -20, 0, 20)
    nholder.Size = UDim2.fromOffset(340, 500)
    nholder.BackgroundTransparency = 1
    nholder.ZIndex = 50
    nholder.Parent = sg
    -- ----------------------------------------------------------- //
    local nlist = Instance.new("UIListLayout")
    nlist.SortOrder = Enum.SortOrder.LayoutOrder
    nlist.VerticalAlignment = Enum.VerticalAlignment.Top
    nlist.Padding = UDim.new(0, 10)
    nlist.Parent = nholder
    -- ----------------------------------------------------------- //
    local pages = {}
    local tabbtns = {}
    local first = true
    local taborder = 1

    local function showpage(name)
        for k, p in pairs(pages) do
            p.Visible = k == name
        end
        for k, b in pairs(tabbtns) do
            local col = k == name and Color3.fromRGB(34, 34, 34) or Color3.fromRGB(26, 26, 26)
            ts:Create(b, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = col }):Play()
        end
    end

    win = {}

    function win:SetSettings(fn)
        setcb = fn
    end

    function win:SetRequests(fn)
        reqcb = fn
    end

    function win:Settings()
        return setin
    end

    function win:ToggleSettings()
        toggleset()
    end
    -- ----------------------------------------------------------- //
    function win:SetBackground(img)
        applytheme("custom", img)
    end
    -- ----------------------------------------------------------- //
    function win:SendNotification(opts)
        return win:Notify(opts)
    end

    function win:Notify(opts)
        opts = opts or {}
        local title = opts.Title or "Scarce"
        local text = opts.Text or ""
        local dur = opts.Duration or 3
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, 96)
        f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 1
        f.ClipsDescendants = true
        f.ZIndex = 51
        f.Parent = nholder
        -- ----------------------------------------------------------- //
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = f
        -- ----------------------------------------------------------- //
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 14, 14)),
            ColorSequenceKeypoint.new(0.35, Color3.fromRGB(48, 48, 48)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(58, 58, 58)),
            ColorSequenceKeypoint.new(0.65, Color3.fromRGB(48, 48, 48)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 14)),
        })
        g.Rotation = 25
        g.Offset = Vector2.new(-1, 0)
        g.Parent = f
        -- ----------------------------------------------------------- //
        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(60, 60, 60)
        st.Thickness = 1
        st.Transparency = 1
        st.Parent = f
        -- ----------------------------------------------------------- //
        local icon = Instance.new("ImageLabel")
        icon.Name = "icon"
        icon.Position = UDim2.fromOffset(14, 30)
        icon.Size = UDim2.fromOffset(20, 20)
        icon.BackgroundTransparency = 1
        icon.Image = "rbxassetid://94612128913941"
        icon.ImageColor3 = Color3.fromRGB(230, 230, 230)
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ImageTransparency = 1
        icon.ZIndex = 52
        icon.Parent = f
        -- ----------------------------------------------------------- //
        local tl = Instance.new("TextLabel")
        tl.BackgroundTransparency = 1
        tl.Position = UDim2.fromOffset(46, 22)
        tl.Size = UDim2.new(1, -60, 0, 22)
        tl.Text = title
        tl.TextColor3 = Color3.fromRGB(240, 240, 240)
        tl.TextSize = 15
        tl.Font = Enum.Font.GothamBold
        tl.TextXAlignment = Enum.TextXAlignment.Left
        tl.TextTransparency = 1
        tl.ZIndex = 52
        tl.Parent = f
        -- ----------------------------------------------------------- //
        local dl = Instance.new("TextLabel")
        dl.BackgroundTransparency = 1
        dl.Position = UDim2.fromOffset(46, 48)
        dl.Size = UDim2.new(1, -60, 0, 24)
        dl.Text = text
        dl.TextColor3 = Color3.fromRGB(180, 180, 180)
        dl.TextSize = 13
        dl.Font = Enum.Font.Gotham
        dl.TextXAlignment = Enum.TextXAlignment.Left
        dl.TextYAlignment = Enum.TextYAlignment.Top
        dl.TextWrapped = true
        dl.TextTransparency = 1
        dl.ZIndex = 52
        dl.Parent = f
        -- ----------------------------------------------------------- //
        local barbg = Instance.new("Frame")
        barbg.Name = "barbg"
        barbg.AnchorPoint = Vector2.new(0, 1)
        barbg.Position = UDim2.new(0, 14, 1, -12)
        barbg.Size = UDim2.new(1, -28, 0, 3)
        barbg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        barbg.BorderSizePixel = 0
        barbg.BackgroundTransparency = 1
        barbg.ZIndex = 52
        barbg.Parent = f
        -- ----------------------------------------------------------- //
        local barbgc = Instance.new("UICorner")
        barbgc.CornerRadius = UDim.new(1, 0)
        barbgc.Parent = barbg
        -- ----------------------------------------------------------- //
        local bar = Instance.new("Frame")
        bar.Name = "bar"
        bar.Size = UDim2.new(1, 0, 1, 0)
        bar.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
        bar.BorderSizePixel = 0
        bar.BackgroundTransparency = 1
        bar.ZIndex = 53
        bar.Parent = barbg
        -- ----------------------------------------------------------- //
        local barc = Instance.new("UICorner")
        barc.CornerRadius = UDim.new(1, 0)
        barc.Parent = bar
        -- ----------------------------------------------------------- //
        task.spawn(function()
            while f.Parent do
                g.Offset = Vector2.new(-1, 0)
                local tw = ts:Create(g, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Offset = Vector2.new(1, 0),
                })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
        -- ----------------------------------------------------------- //
        f.Position = UDim2.new(1, 40, 0, 0)
        ts:Create(f, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
        ts:Create(st, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0 }):Play()
        ts:Create(icon, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { ImageTransparency = 0 }):Play()
        ts:Create(tl, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
        ts:Create(dl, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
        ts:Create(barbg, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
        ts:Create(bar, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
        ts:Create(f, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
        ts:Create(bar, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 1, 0) }):Play()
        -- ----------------------------------------------------------- //
        task.delay(dur, function()
            if not f.Parent then return end
            local out = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            local t2 = ts:Create(f, out, { Position = UDim2.new(1, 40, 0, 0) })
            ts:Create(f, out, { BackgroundTransparency = 1 }):Play()
            ts:Create(st, out, { Transparency = 1 }):Play()
            ts:Create(icon, out, { ImageTransparency = 1 }):Play()
            ts:Create(tl, out, { TextTransparency = 1 }):Play()
            ts:Create(dl, out, { TextTransparency = 1 }):Play()
            ts:Create(barbg, out, { BackgroundTransparency = 1 }):Play()
            ts:Create(bar, out, { BackgroundTransparency = 1 }):Play()
            t2:Play()
            t2.Completed:Wait()
            if f.Parent then f:Destroy() end
        end)
    end

    function win:CreateTab(topts)
        topts = topts or {}
        local tname = topts.Name or "Tab"
        local ticon = topts.Icon or ""

        local p = Instance.new("Frame")
        p.Name = tname
        p.Size = UDim2.fromScale(1, 1)
        p.BackgroundTransparency = 1
        p.Visible = false
        p.ZIndex = 12
        p.Parent = sec2
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 12)
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.Parent = p
        local list = Instance.new("UIListLayout")
        list.SortOrder = Enum.SortOrder.LayoutOrder
        list.Padding = UDim.new(0, 10)
        list.Parent = p
        pages[tname] = p

        local b = Instance.new("TextButton")
        b.Name = tname
        b.LayoutOrder = taborder
        b.Size = UDim2.new(1, 0, 0, 46)
        taborder = taborder + 1
        b.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
        b.BorderSizePixel = 0
        b.Text = tname
        b.TextColor3 = Color3.fromRGB(235, 235, 235)
        b.TextSize = 15
        b.Font = Enum.Font.Gotham
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.ZIndex = 12
        b.Parent = sec
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 6)
        bc.Parent = b
        local bst = Instance.new("UIStroke")
        bst.Color = Color3.fromRGB(60, 60, 60)
        bst.Thickness = 1
        bst.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        bst.Parent = b
        local bp = Instance.new("UIPadding")
        bp.PaddingLeft = UDim.new(0, 12)
        bp.PaddingRight = UDim.new(0, 12)
        bp.Parent = b
        if ticon ~= "" then
            local bi = Instance.new("ImageLabel")
            bi.AnchorPoint = Vector2.new(1, 0.5)
            bi.Position = UDim2.new(1, 0, 0.5, 0)
            bi.Size = UDim2.fromOffset(18, 18)
            bi.BackgroundTransparency = 1
            bi.Image = ticon
            bi.ScaleType = Enum.ScaleType.Fit
            bi.ImageColor3 = Color3.fromRGB(210, 210, 210)
            bi.ZIndex = 12
            bi.Parent = b
        end
        b.MouseButton1Click:Connect(function()
            showpage(tname)
        end)
        b.MouseEnter:Connect(function()
            if not p.Visible then
                ts:Create(b, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(42, 42, 42) }):Play()
            end
        end)
        b.MouseLeave:Connect(function()
            local col = p.Visible and Color3.fromRGB(34, 34, 34) or Color3.fromRGB(26, 26, 26)
            ts:Create(b, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = col }):Play()
        end)
        tabbtns[tname] = b
        if first then
            first = false
            showpage(tname)
        end

        local tab = {}

        function tab:Button(bopts)
            bopts = bopts or {}
            local bt = Instance.new("TextButton")
            bt.Size = UDim2.new(1, 0, 0, 44)
            bt.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
            bt.BorderSizePixel = 0
            bt.Text = bopts.Name or "Button"
            bt.TextColor3 = Color3.fromRGB(235, 235, 235)
            bt.TextSize = 14
            bt.Font = Enum.Font.Gotham
            bt.AutoButtonColor = false
            bt.ZIndex = 12
            bt.Parent = p
            local btc = Instance.new("UICorner")
            btc.CornerRadius = UDim.new(0, 6)
            btc.Parent = bt
            local desc = bopts.Description or bopts.ButtonDescription or bopts.buttonDescription
            bt.MouseEnter:Connect(function()
                ts:Create(bt, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(42, 42, 42) }):Play()
                if desc and desc ~= "" then
                    showtip(desc)
                end
            end)
            bt.MouseLeave:Connect(function()
                ts:Create(bt, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(26, 26, 26) }):Play()
                hidetip()
            end)
            bt.MouseButton1Click:Connect(function()
                if bopts.Callback then
                    bopts.Callback()
                end
            end)
            return bt
        end

        function tab:Toggle(tgopts)
            tgopts = tgopts or {}
            local state = tgopts.Default == true
            local tog = Instance.new("Frame")
            tog.Size = UDim2.new(1, 0, 0, 44)
            tog.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            tog.BorderSizePixel = 0
            tog.ZIndex = 12
            tog.Parent = p
            local togc = Instance.new("UICorner")
            togc.CornerRadius = UDim.new(0, 6)
            togc.Parent = tog
            local togl = Instance.new("TextLabel")
            togl.BackgroundTransparency = 1
            togl.Position = UDim2.fromOffset(12, 0)
            togl.Size = UDim2.new(1, -70, 1, 0)
            togl.Text = tgopts.Name or "Toggle"
            togl.TextColor3 = Color3.fromRGB(235, 235, 235)
            togl.TextSize = 14
            togl.Font = Enum.Font.Gotham
            togl.TextXAlignment = Enum.TextXAlignment.Left
            togl.ZIndex = 12
            togl.Parent = tog
            local togbtn = Instance.new("TextButton")
            togbtn.AnchorPoint = Vector2.new(1, 0.5)
            togbtn.Position = UDim2.new(1, -12, 0.5, 0)
            togbtn.Size = UDim2.fromOffset(42, 24)
            togbtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            togbtn.BorderSizePixel = 0
            togbtn.Text = ""
            togbtn.AutoButtonColor = false
            togbtn.ZIndex = 12
            togbtn.Parent = tog
            local togbtnc = Instance.new("UICorner")
            togbtnc.CornerRadius = UDim.new(1, 0)
            togbtnc.Parent = togbtn
            local togknob = Instance.new("Frame")
            togknob.AnchorPoint = Vector2.new(0, 0.5)
            togknob.Position = UDim2.new(0, 3, 0.5, 0)
            togknob.Size = UDim2.fromOffset(18, 18)
            togknob.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
            togknob.BorderSizePixel = 0
            togknob.ZIndex = 13
            togknob.Parent = togbtn
            local togknobc = Instance.new("UICorner")
            togknobc.CornerRadius = UDim.new(1, 0)
            togknobc.Parent = togknob

            local function render(v)
                if v then
                    ts:Create(togbtn, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(185, 185, 185) }):Play()
                    ts:Create(togknob, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(1, -21, 0.5, 0) }):Play()
                else
                    ts:Create(togbtn, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromRGB(55, 55, 55) }):Play()
                    ts:Create(togknob, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 3, 0.5, 0) }):Play()
                end
            end

            local api = {}
            function api:Set(v)
                state = v == true
                render(state)
                if tgopts.Callback then
                    tgopts.Callback(state)
                end
            end
            function api:Get()
                return state
            end

            togbtn.MouseButton1Click:Connect(function()
                api:Set(not state)
            end)

            if state then
                render(true)
            end

            return api
        end

        function tab:Slider(sopts)
            sopts = sopts or {}
            local minv = sopts.Min or 0
            local maxv = sopts.Max or 100
            local val = math.clamp(sopts.Default or minv, minv, maxv)

            local sld = Instance.new("Frame")
            sld.Size = UDim2.new(1, 0, 0, 64)
            sld.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            sld.BorderSizePixel = 0
            sld.ZIndex = 12
            sld.Parent = p
            local sldc = Instance.new("UICorner")
            sldc.CornerRadius = UDim.new(0, 6)
            sldc.Parent = sld
            local sldl = Instance.new("TextLabel")
            sldl.BackgroundTransparency = 1
            sldl.Position = UDim2.fromOffset(12, 8)
            sldl.Size = UDim2.new(1, -80, 0, 20)
            sldl.Text = sopts.Name or "Slider"
            sldl.TextColor3 = Color3.fromRGB(235, 235, 235)
            sldl.TextSize = 14
            sldl.Font = Enum.Font.Gotham
            sldl.TextXAlignment = Enum.TextXAlignment.Left
            sldl.ZIndex = 12
            sldl.Parent = sld
            local sldv = Instance.new("TextLabel")
            sldv.BackgroundTransparency = 1
            sldv.AnchorPoint = Vector2.new(1, 0)
            sldv.Position = UDim2.new(1, -12, 0, 8)
            sldv.Size = UDim2.fromOffset(60, 20)
            sldv.Text = tostring(val)
            sldv.TextColor3 = Color3.fromRGB(180, 180, 180)
            sldv.TextSize = 13
            sldv.Font = Enum.Font.Gotham
            sldv.TextXAlignment = Enum.TextXAlignment.Right
            sldv.ZIndex = 12
            sldv.Parent = sld
            local bar = Instance.new("Frame")
            bar.Position = UDim2.fromOffset(12, 40)
            bar.Size = UDim2.new(1, -24, 0, 6)
            bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            bar.BorderSizePixel = 0
            bar.ZIndex = 12
            bar.Parent = sld
            local barc = Instance.new("UICorner")
            barc.CornerRadius = UDim.new(1, 0)
            barc.Parent = bar
            local fill = Instance.new("Frame")
            fill.Size = UDim2.fromScale(0, 1)
            fill.BackgroundColor3 = Color3.fromRGB(185, 185, 185)
            fill.BorderSizePixel = 0
            fill.ZIndex = 13
            fill.Parent = bar
            local fillc = Instance.new("UICorner")
            fillc.CornerRadius = UDim.new(1, 0)
            fillc.Parent = fill
            local knob = Instance.new("Frame")
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.fromScale(0, 0.5)
            knob.Size = UDim2.fromOffset(14, 14)
            knob.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
            knob.BorderSizePixel = 0
            knob.ZIndex = 14
            knob.Parent = bar
            local knobc = Instance.new("UICorner")
            knobc.CornerRadius = UDim.new(1, 0)
            knobc.Parent = knob

            local dragging = false
            local function setv(v, instant)
                val = math.clamp(math.floor(v + 0.5), minv, maxv)
                local pct = (val - minv) / math.max(maxv - minv, 1)
                local ti = instant and TweenInfo.new(0, Enum.EasingStyle.Linear, Enum.EasingDirection.Out) or TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                ts:Create(fill, ti, { Size = UDim2.fromScale(pct, 1) }):Play()
                ts:Create(knob, ti, { Position = UDim2.fromScale(pct, 0.5) }):Play()
                sldv.Text = tostring(val)
                if sopts.Callback then
                    sopts.Callback(val)
                end
            end
            local function fromx(x)
                local ax = bar.AbsolutePosition.X
                local aw = bar.AbsoluteSize.X
                if aw <= 0 then return end
                local pct = math.clamp((x - ax) / aw, 0, 1)
                setv(minv + (maxv - minv) * pct)
            end
            knob.MouseEnter:Connect(function()
                ts:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
            end)
            knob.MouseLeave:Connect(function()
                if not dragging then
                    ts:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(235, 235, 235) }):Play()
                end
            end)
            bar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    ts:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
                    fromx(i.Position.X)
                end
            end)
            bar.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                    ts:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(235, 235, 235) }):Play()
                end
            end)
            uis.InputChanged:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                    fromx(i.Position.X)
                end
            end)
            uis.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                    ts:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(235, 235, 235) }):Play()
                end
            end)

            setv(val)
            local api = {}
            function api:Set(v) setv(v) end
            function api:Get() return val end
            return api
        end

        tab.makebutton = tab.Button
        tab.createtoggle = tab.Toggle
        tab.makeslider = tab.Slider
        -- ----------------------------------------------------------- //
        return tab
    end

    win.maketab = win.CreateTab
    -- ----------------------------------------------------------- //
    return win
end
-- ----------------------------------------------------------- //
local ScarceUI = Scarce


-- Note: the discord webhook isnt used for malicious things, all it does is that the user would suggest something then if they hit send, it would make an http request to that API and would call it to grab only their username/display name

-- so for example.

-- this person suggested ESP.

--- Scarce Suggestion
--- esp
--- Username
--- Yanisdz7777777
--- Display
--- Yanisdz7777777
--- Scarce UI

-- it only grabbed their username/display name but feel free to look around in the code, and I dont really mind if people are messing with my webhook I could just always create a new one.

-- ============================================================
-- KENJI PERFORMANCE UI - giữ nguyên các chức năng của script gốc
-- Giao diện được thay bằng Scarce UI từ file freeui.txt.
-- ============================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end
task.wait(1.5)

-- 1. Giới hạn FPS 120 (nếu executor hỗ trợ)
if setfpscap then
    pcall(function()
        setfpscap(120)
    end)
end

-- Lưu Lighting gốc để có thể khôi phục
local originalLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    ExposureCompensation = Lighting.ExposureCompensation,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ColorShift_Top = Lighting.ColorShift_Top,
    ColorShift_Bottom = Lighting.ColorShift_Bottom,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    FogColor = Lighting.FogColor,
    EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
}

local savedEffects = {}
for _, child in ipairs(Lighting:GetChildren()) do
    if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
        table.insert(savedEffects, child:Clone())
    end
end

local function clearCustomShader()
    for _, name in ipairs({
        "KenjiShader_Color",
        "KenjiShader_Bloom",
        "KenjiShader_SunRays",
        "KenjiShader_Atmo"
    }) do
        local old = Lighting:FindFirstChild(name)
        if old then old:Destroy() end
    end
end

local function applyShader(mode)
    clearCustomShader()

    if mode == "Default" then
        pcall(function()
            Lighting.ClockTime = originalLighting.ClockTime
            Lighting.Brightness = originalLighting.Brightness
            Lighting.ExposureCompensation = originalLighting.ExposureCompensation
            Lighting.Ambient = originalLighting.Ambient
            Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
            Lighting.ColorShift_Top = originalLighting.ColorShift_Top
            Lighting.ColorShift_Bottom = originalLighting.ColorShift_Bottom
            Lighting.FogStart = originalLighting.FogStart
            Lighting.FogEnd = originalLighting.FogEnd
            Lighting.FogColor = originalLighting.FogColor
            Lighting.EnvironmentDiffuseScale = originalLighting.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = originalLighting.EnvironmentSpecularScale

            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
                    child:Destroy()
                end
            end
            for _, effect in ipairs(savedEffects) do
                effect:Clone().Parent = Lighting
            end
        end)
        return
    end

    if mode == "GoldenAfternoon" then
        pcall(function()
            Lighting.ClockTime = 16.35
            Lighting.Brightness = 1.75
            Lighting.ExposureCompensation = 0.1
            Lighting.Ambient = Color3.fromRGB(105, 84, 50)
            Lighting.OutdoorAmbient = Color3.fromRGB(190, 152, 90)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 218, 132)
            Lighting.ColorShift_Bottom = Color3.fromRGB(132, 104, 65)
            Lighting.FogStart = 140
            Lighting.FogEnd = 2800
            Lighting.FogColor = Color3.fromRGB(250, 215, 154)
            Lighting.EnvironmentDiffuseScale = 0.8
            Lighting.EnvironmentSpecularScale = 0.7

            local atmo = Instance.new("Atmosphere")
            atmo.Name = "KenjiShader_Atmo"
            atmo.Density = 0.22
            atmo.Offset = 0.12
            atmo.Color = Color3.fromRGB(250, 215, 154)
            atmo.Decay = Color3.fromRGB(175, 138, 86)
            atmo.Glare = 0.28
            atmo.Haze = 1.15
            atmo.Parent = Lighting

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 237, 192)
            cc.Contrast = 0.08
            cc.Saturation = 0.16
            cc.Brightness = 0.03
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.45
            bloom.Size = 18
            bloom.Threshold = 1.1
            bloom.Parent = Lighting

            local sunRays = Instance.new("SunRaysEffect")
            sunRays.Name = "KenjiShader_SunRays"
            sunRays.Intensity = 0.15
            sunRays.Spread = 0.65
            sunRays.Parent = Lighting
        end)
    elseif mode == "WarmSunset" then
        pcall(function()
            Lighting.ClockTime = 17.85
            Lighting.Brightness = 1.45
            Lighting.ExposureCompensation = 0.08
            Lighting.Ambient = Color3.fromRGB(96, 64, 60)
            Lighting.OutdoorAmbient = Color3.fromRGB(192, 120, 92)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 170, 118)
            Lighting.ColorShift_Bottom = Color3.fromRGB(108, 74, 74)
            Lighting.FogStart = 120
            Lighting.FogEnd = 2400
            Lighting.FogColor = Color3.fromRGB(242, 172, 128)

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 212, 182)
            cc.Contrast = 0.12
            cc.Saturation = 0.2
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.58
            bloom.Size = 20
            bloom.Threshold = 1.05
            bloom.Parent = Lighting
        end)
    end
end

-- 2. Giảm đồ họa vừa phải, giữ nhân vật và các object quan trọng
pcall(function()
    Lighting.GlobalShadows = false
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level04
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0.1
        terrain.WaterTransparency = 0.2
    end
end)

local PROTECTED_KEYWORDS = {
    "chest", "crate", "box", "loot", "reward", "prompt", "proximity",
    "click", "detector", "hitbox", "trigger", "zone", "door", "portal"
}

local function isProtectedObject(obj)
    local current = obj
    for _ = 1, 6 do
        if not current or current == Workspace then break end
        local lowerName = string.lower(current.Name)
        for _, keyword in ipairs(PROTECTED_KEYWORDS) do
            if string.find(lowerName, keyword, 1, true) then
                return true
            end
        end
        if current:IsA("ProximityPrompt") or current:IsA("ClickDetector") then
            return true
        end
        current = current.Parent
    end
    return false
end

local function isCharacterPart(obj)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character and obj:IsDescendantOf(player.Character) then
            return true
        end
    end
    return false
end

local function stripGraphicsLight(obj)
    if not obj or not obj.Parent then return end

    if isCharacterPart(obj) then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
        end
        return
    end

    if isProtectedObject(obj) then
        if obj:IsA("BasePart") then obj.CastShadow = false end
        return
    end

    if obj:IsA("BasePart") then
        obj.CastShadow = false
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") then
        obj.Enabled = false
    end
end

task.spawn(function()
    local descendants = Workspace:GetDescendants()
    for i = 1, #descendants do
        pcall(stripGraphicsLight, descendants[i])
        if i % 300 == 0 then task.wait() end
    end
end)

Workspace.DescendantAdded:Connect(function(obj)
    task.delay(0.15, function()
        pcall(stripGraphicsLight, obj)
    end)
end)

-- 3. Tạo Scarce UI và các tab điều khiển
local window = ScarceUI:CreateWindow({
    Name = "Kenji Performance",
    Icon = ""
})

-- Thu nhỏ giao diện hợp lý trên màn hình điện thoại
task.defer(function()
    task.wait()
    local gui = CoreGui:FindFirstChild("ScarceUI")
    local mainFrame = gui and gui:FindFirstChild("main")
    local camera = Workspace.CurrentCamera
    if mainFrame and camera then
        local viewport = camera.ViewportSize
        local scale = math.min(1, (viewport.X - 18) / 700, (viewport.Y - 30) / 480)
        local uiScale = Instance.new("UIScale")
        uiScale.Scale = math.clamp(scale, 0.42, 1)
        uiScale.Parent = mainFrame
    end
end)

local performanceTab = window:CreateTab({Name = "Fix Lag"})
local shaderTab = window:CreateTab({Name = "Shader"})

local fpsStatus = performanceTab:Button({
    Name = "FPS: --  |  PING: -- ms"
})

performanceTab:Button({
    Name = "FPS cap: 120",
    Description = "Giới hạn FPS ở 120 nếu executor hỗ trợ."
})

performanceTab:Button({
    Name = "Anti-AFK: Đang bật",
    Description = "Tự xử lý sự kiện Idled như script gốc."
})

performanceTab:Button({
    Name = "Auto-Rejoin: Đang bật",
    Description = "Tự thử vào lại server khi Roblox báo lỗi ngắt kết nối."
})

shaderTab:Button({
    Name = "Chiều Nắng Vàng Nhẹ",
    Callback = function()
        applyShader("GoldenAfternoon")
        window:Notify({Title = "Shader", Text = "Đã bật Chiều Nắng Vàng Nhẹ", Duration = 2})
    end
})

shaderTab:Button({
    Name = "Hoàng Hôn Ấm",
    Callback = function()
        applyShader("WarmSunset")
        window:Notify({Title = "Shader", Text = "Đã bật Hoàng Hôn Ấm", Duration = 2})
    end
})

shaderTab:Button({
    Name = "Mặc Định Game",
    Callback = function()
        applyShader("Default")
        window:Notify({Title = "Shader", Text = "Đã khôi phục ánh sáng gốc", Duration = 2})
    end
})

-- Áp dụng shader mặc định của script gốc
applyShader("GoldenAfternoon")

-- FPS/Ping cập nhật mỗi 0.5 giây
local frameCount = 0
local lastTime = tick()

RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = tick()
    if now - lastTime >= 0.5 then
        local fps = math.floor(frameCount / (now - lastTime) + 0.5)
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if fpsStatus and fpsStatus.Parent then
            fpsStatus.Text = string.format("FPS: %d  |  PING: %d ms", fps, ping)
        end
        frameCount = 0
        lastTime = now
    end
end)

-- 4. Anti-AFK giữ nguyên trạng thái luôn bật như bản gốc
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 5. Auto-Rejoin giữ nguyên
local rejoining = false
local function triggerRejoin()
    if rejoining then return end
    rejoining = true
    task.wait(4)
    pcall(function()
        if game.JobId and game.JobId ~= "" then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        else
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    end)
    task.delay(8, function()
        rejoining = false
    end)
end

GuiService.ErrorMessageChanged:Connect(function(message)
    if message and message ~= "" then
        triggerRejoin()
    end
end)

-- 6. Dọn garbage collector mỗi 60 giây như bản gốc
task.spawn(function()
    while task.wait(60) do
        pcall(function()
            collectgarbage("collect")
        end)
    end
end)

window:Notify({
    Title = "Kenji Performance",
    Text = "Đã tải giao diện Scarce và các chức năng tối ưu.",
    Duration = 4
})

print("Kenji Performance + Scarce UI đã khởi chạy.")
