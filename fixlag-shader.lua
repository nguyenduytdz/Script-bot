-- KENJI MENU MỚI: Fix Lag 80% (Giữ Màu & Mô Hình) + Shader Lên Màu Rõ + FPS/Ping + Anti-AFK + Auto-Rejoin + Dọn RAM 60s
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end
task.wait(1.2)

-- 1. MỞ KHÓA FPS
for _, fn in ipairs({setfpscap, set_fps_cap, fpscap}) do
    if type(fn) == "function" then
        pcall(function()
            fn(120)
        end)
    end
end

-- 2. FIX LAG 80% GIỮ MÀU SẮC & MÔ HÌNH (KHÔNG XÓA MÀU / TEXTURE CHÍNH)
local fixLag80Enabled = true
local currentShaderPreset = "GoldenAfternoon"

local KEEP_KEYWORDS = {
    "base", "floor", "ground", "platform", "road", "bridge", "wall", "fence",
    "spawn", "egg", "pet", "stand", "slot", "chest", "crate", "box", "loot",
    "reward", "prompt", "proximity", "click", "detector", "hitbox", "door", "portal"
}

local TRIM_KEYWORDS = {
    "leaf", "leaves", "grass", "bush", "tree", "foliage", "flower", "cloud",
    "debris", "ornament", "confetti"
}

local function isCharacterOrPet(obj)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and obj:IsDescendantOf(plr.Character) then
            return true
        end
    end
    local cur = obj
    for _ = 1, 5 do
        if not cur or cur == Workspace then break end
        local n = string.lower(cur.Name)
        if string.find(n, "pet", 1, true) or string.find(n, "npc", 1, true) then
            return true
        end
        cur = cur.Parent
    end
    return false
end

local function isProtectedModel(obj)
    local cur = obj
    for _ = 1, 6 do
        if not cur or cur == Workspace then break end
        local n = string.lower(cur.Name)
        if cur:IsA("ProximityPrompt") or cur:IsA("ClickDetector") then
            return true
        end
        for _, kw in ipairs(KEEP_KEYWORDS) do
            if string.find(n, kw, 1, true) then
                return true
            end
        end
        cur = cur.Parent
    end
    return false
end

local function isTrimObject(obj)
    local n = string.lower(obj.Name)
    for _, kw in ipairs(TRIM_KEYWORDS) do
        if string.find(n, kw, 1, true) then
            return true
        end
    end
    return false
end

local function applyFixLag80KeepColor(obj)
    if not fixLag80Enabled or not obj or not obj.Parent then return end

    -- Giữ nguyên nhân vật và thú cưng, chỉ tắt hạt/vệt sáng nặng bám theo
    if isCharacterOrPet(obj) then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
        end
        return
    end

    -- Tắt hiệu ứng hạt/lửa/khói/vệt sáng gây tụt FPS nặng
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") then
        obj.Enabled = false
        return
    end

    -- Giữ mô hình & vật thể chính, tắt bóng đổ để nhẹ máy nhưng giữ nguyên màu sắc
    if isProtectedModel(obj) then
        if obj:IsA("BasePart") then
            obj.CastShadow = false
        end
        return
    end

    -- Ẩn bớt chi tiết trang trí phụ nhỏ dư thừa
    if isTrimObject(obj) and obj:IsA("BasePart") then
        obj.LocalTransparencyModifier = 0.8
        obj.CastShadow = false
        return
    end

    -- Các mô hình / part khác: tắt bóng đổ nhưng giữ màu sắc để Shader bắt màu
    if obj:IsA("BasePart") then
        obj.CastShadow = false
    end
end

local function runFixLag80Pass()
    pcall(function()
        Lighting.GlobalShadows = false
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level03

        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0.15
            terrain.WaterTransparency = 0.25
        end
    end)

    task.spawn(function()
        local desc = Workspace:GetDescendants()
        for i = 1, #desc do
            if not fixLag80Enabled then break end
            pcall(applyFixLag80KeepColor, desc[i])
            if i % 300 == 0 then
                task.wait()
            end
        end
    end)
end

runFixLag80Pass()

Workspace.DescendantAdded:Connect(function(obj)
    if not fixLag80Enabled then return end
    task.delay(0.15, function()
        pcall(applyFixLag80KeepColor, obj)
    end)
end)

-- 3. SHADER LÊN MÀU RÕ (CHIỀU NẮNG VÀNG NHẸ / HOÀNG HÔN ẤM / MẶC ĐỊNH)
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

local function clearCustomShaderNodes()
    for _, name in ipairs({
        "KenjiShader_Color",
        "KenjiShader_Bloom",
        "KenjiShader_SunRays",
        "KenjiShader_Atmo"
    }) do
        local existing = Lighting:FindFirstChild(name)
        if existing then
            existing:Destroy()
        end
    end
end

local function applyShaderPreset(presetName)
    currentShaderPreset = presetName
    clearCustomShaderNodes()

    if presetName == "Default" then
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
            for _, eff in ipairs(savedEffects) do
                eff:Clone().Parent = Lighting
            end
        end)
        return
    end

    if presetName == "GoldenAfternoon" then
        pcall(function()
            Lighting.ClockTime = 16.4
            Lighting.Brightness = 1.9
            Lighting.ExposureCompensation = 0.14
            Lighting.Ambient = Color3.fromRGB(115, 92, 54)
            Lighting.OutdoorAmbient = Color3.fromRGB(205, 165, 96)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 220, 135)
            Lighting.ColorShift_Bottom = Color3.fromRGB(145, 112, 68)
            Lighting.FogStart = 160
            Lighting.FogEnd = 3000
            Lighting.FogColor = Color3.fromRGB(252, 218, 155)
            Lighting.EnvironmentDiffuseScale = 0.85
            Lighting.EnvironmentSpecularScale = 0.75

            local atmo = Instance.new("Atmosphere")
            atmo.Name = "KenjiShader_Atmo"
            atmo.Density = 0.24
            atmo.Offset = 0.14
            atmo.Color = Color3.fromRGB(252, 218, 158)
            atmo.Decay = Color3.fromRGB(185, 145, 88)
            atmo.Glare = 0.32
            atmo.Haze = 1.25
            atmo.Parent = Lighting

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 236, 188)
            cc.Contrast = 0.12
            cc.Saturation = 0.22
            cc.Brightness = 0.04
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.52
            bloom.Size = 20
            bloom.Threshold = 1.05
            bloom.Parent = Lighting

            local sunRays = Instance.new("SunRaysEffect")
            sunRays.Name = "KenjiShader_SunRays"
            sunRays.Intensity = 0.18
            sunRays.Spread = 0.7
            sunRays.Parent = Lighting
        end)
    elseif presetName == "WarmSunset" then
        pcall(function()
            Lighting.ClockTime = 17.85
            Lighting.Brightness = 1.55
            Lighting.ExposureCompensation = 0.1
            Lighting.Ambient = Color3.fromRGB(102, 68, 64)
            Lighting.OutdoorAmbient = Color3.fromRGB(205, 128, 96)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 172, 118)
            Lighting.ColorShift_Bottom = Color3.fromRGB(115, 78, 76)
            Lighting.FogStart = 140
            Lighting.FogEnd = 2500
            Lighting.FogColor = Color3.fromRGB(245, 175, 130)

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 212, 180)
            cc.Contrast = 0.14
            cc.Saturation = 0.24
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.62
            bloom.Size = 22
            bloom.Threshold = 1.0
            bloom.Parent = Lighting
        end)
    end
end

-- Giữ màu Shader ổn định khi game có script map tự đổi Lighting
task.spawn(function()
    while task.wait(5) do
        if currentShaderPreset ~= "Default" then
            pcall(function()
                if not Lighting:FindFirstChild("KenjiShader_Color") then
                    applyShaderPreset(currentShaderPreset)
                end
            end)
        end
    end
end)

-- 4. GIAO DIỆN MENU MỚI
pcall(function()
    if CoreGui:FindFirstChild("KenjiNewMenu") then
        CoreGui.KenjiNewMenu:Destroy()
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiNewMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function makeDraggable(frame, handle)
    local dragging = false
    local dragInput, dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local MainMenu = Instance.new("Frame")
MainMenu.Name = "MainMenu"
MainMenu.Size = UDim2.new(0, 260, 0, 210)
MainMenu.Position = UDim2.new(0.5, -130, 0, 14)
MainMenu.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
MainMenu.BackgroundTransparency = 0.06
MainMenu.BorderSizePixel = 0
MainMenu.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainMenu

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 204, 0)
MainStroke.Thickness = 1.4
MainStroke.Transparency = 0.25
MainStroke.Parent = MainMenu

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainMenu

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 14)
TopCorner.Parent = TopBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -76, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 12
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = Color3.fromRGB(255, 224, 90)
TitleLbl.Text = "KENJI • FPS: -- | PING: -- ms"
TitleLbl.Parent = TopBar

local TabSwitchBtn = Instance.new("TextButton")
TabSwitchBtn.Size = UDim2.new(0, 44, 0, 24)
TabSwitchBtn.Position = UDim2.new(1, -74, 0.5, -12)
TabSwitchBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 50)
TabSwitchBtn.TextColor3 = Color3.fromRGB(18, 18, 22)
TabSwitchBtn.Font = Enum.Font.GothamBold
TabSwitchBtn.TextSize = 10
TabSwitchBtn.Text = "Shader"
TabSwitchBtn.Parent = TopBar

local TabSwitchCorner = Instance.new("UICorner")
TabSwitchCorner.CornerRadius = UDim.new(0, 8)
TabSwitchCorner.Parent = TabSwitchBtn

local CollapseBtn = Instance.new("TextButton")
CollapseBtn.Size = UDim2.new(0, 24, 0, 24)
CollapseBtn.Position = UDim2.new(1, -26, 0.5, -12)
CollapseBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
CollapseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CollapseBtn.Font = Enum.Font.GothamBold
CollapseBtn.TextSize = 13
CollapseBtn.Text = "-"
CollapseBtn.Parent = TopBar

local CollapseCorner = Instance.new("UICorner")
CollapseCorner.CornerRadius = UDim.new(0, 8)
CollapseCorner.Parent = CollapseBtn

makeDraggable(MainMenu, TopBar)

local MainTabFrame = Instance.new("Frame")
MainTabFrame.Size = UDim2.new(1, -16, 1, -46)
MainTabFrame.Position = UDim2.new(0, 8, 0, 42)
MainTabFrame.BackgroundTransparency = 1
MainTabFrame.Visible = true
MainTabFrame.Parent = MainMenu

local FixLagBtn = Instance.new("TextButton")
FixLagBtn.Size = UDim2.new(1, 0, 0, 34)
FixLagBtn.Position = UDim2.new(0, 0, 0, 4)
FixLagBtn.BackgroundColor3 = Color3.fromRGB(36, 92, 54)
FixLagBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FixLagBtn.Font = Enum.Font.GothamBold
FixLagBtn.TextSize = 11
FixLagBtn.Text = "Fix Lag 80% (Giữ Màu & Mô Hình): BẬT"
FixLagBtn.Parent = MainTabFrame

local FixLagCorner = Instance.new("UICorner")
FixLagCorner.CornerRadius = UDim.new(0, 9)
FixLagCorner.Parent = FixLagBtn

FixLagBtn.MouseButton1Click:Connect(function()
    fixLag80Enabled = not fixLag80Enabled
    if fixLag80Enabled then
        FixLagBtn.BackgroundColor3 = Color3.fromRGB(36, 92, 54)
        FixLagBtn.Text = "Fix Lag 80% (Giữ Màu & Mô Hình): BẬT"
        runFixLag80Pass()
    else
        FixLagBtn.BackgroundColor3 = Color3.fromRGB(65, 42, 42)
        FixLagBtn.Text = "Fix Lag 80% (Giữ Màu & Mô Hình): TẮT"
    end
end)

local StatusInfo = Instance.new("TextLabel")
StatusInfo.Size = UDim2.new(1, 0, 0, 110)
StatusInfo.Position = UDim2.new(0, 0, 0, 44)
StatusInfo.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
StatusInfo.TextColor3 = Color3.fromRGB(215, 215, 225)
StatusInfo.Font = Enum.Font.GothamSemibold
StatusInfo.TextSize = 11
StatusInfo.TextWrapped = true
StatusInfo.TextXAlignment = Enum.TextXAlignment.Left
StatusInfo.TextYAlignment = Enum.TextYAlignment.Top
StatusInfo.Text = "  • 120 FPS: Đã kích hoạt\n  • Anti-AFK: Đang chạy ngầm\n  • Auto-Rejoin: Sẵn sàng khi mất kết nối\n  • Dọn RAM: Tự động mỗi 60 giây\n  • Shader hiện tại: Chiều Nắng Vàng Nhẹ"
StatusInfo.Parent = MainTabFrame

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 9)
StatusCorner.Parent = StatusInfo

local ShaderTabFrame = Instance.new("Frame")
ShaderTabFrame.Size = UDim2.new(1, -16, 1, -46)
ShaderTabFrame.Position = UDim2.new(0, 8, 0, 42)
ShaderTabFrame.BackgroundTransparency = 1
ShaderTabFrame.Visible = false
ShaderTabFrame.Parent = MainMenu

local ShaderHeader = Instance.new("TextLabel")
ShaderHeader.Size = UDim2.new(1, 0, 0, 24)
ShaderHeader.Position = UDim2.new(0, 0, 0, 2)
ShaderHeader.BackgroundTransparency = 1
ShaderHeader.Font = Enum.Font.GothamBold
ShaderHeader.TextSize = 12
ShaderHeader.TextXAlignment = Enum.TextXAlignment.Left
ShaderHeader.TextColor3 = Color3.fromRGB(255, 225, 110)
ShaderHeader.Text = "Chọn Shader Môi Trường:"
ShaderHeader.Parent = ShaderTabFrame

local function makeShaderBtn(label, yOffset, presetKey)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34)
    b.Position = UDim2.new(0, 0, 0, yOffset)
    b.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    b.TextColor3 = Color3.fromRGB(245, 245, 245)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Text = label
    b.Parent = ShaderTabFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 9)
    c.Parent = b

    b.MouseButton1Click:Connect(function()
        applyShaderPreset(presetKey)
        ShaderHeader.Text = "Shader đang dùng: " .. label
        StatusInfo.Text = "  • 120 FPS: Đã kích hoạt\n  • Anti-AFK: Đang chạy ngầm\n  • Auto-Rejoin: Sẵn sàng khi mất kết nối\n  • Dọn RAM: Tự động mỗi 60 giây\n  • Shader hiện tại: " .. label
    end)
    return b
end

makeShaderBtn("Chiều Nắng Vàng Nhẹ", 30, "GoldenAfternoon")
makeShaderBtn("Hoàng Hôn Ấm", 70, "WarmSunset")
makeShaderBtn("Mặc Định Game", 110, "Default")

local showingShaderTab = false
TabSwitchBtn.MouseButton1Click:Connect(function()
    showingShaderTab = not showingShaderTab
    MainTabFrame.Visible = not showingShaderTab
    ShaderTabFrame.Visible = showingShaderTab
    TabSwitchBtn.Text = showingShaderTab and "Menu" or "Shader"
end)

local collapsed = false
CollapseBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        MainTabFrame.Visible = false
        ShaderTabFrame.Visible = false
        MainMenu.Size = UDim2.new(0, 260, 0, 36)
        CollapseBtn.Text = "+"
    else
        MainMenu.Size = UDim2.new(0, 260, 0, 210)
        MainTabFrame.Visible = not showingShaderTab
        ShaderTabFrame.Visible = showingShaderTab
        CollapseBtn.Text = "-"
    end
end)

applyShaderPreset("GoldenAfternoon")
ShaderHeader.Text = "Shader đang dùng: Chiều Nắng Vàng Nhẹ"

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
        TitleLbl.Text = string.format("KENJI • FPS: %d | PING: %d ms", fps, ping)
        frameCount = 0
        lastTime = now
    end
end)

-- 5. ANTI-AFK
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 6. AUTO-REJOIN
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

GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and msg ~= "" then
        triggerRejoin()
    end
end)

-- 7. DỌN RÁC RAM MỖI 60 GIÂY
task.spawn(function()
    while task.wait(60) do
        pcall(function()
            collectgarbage("collect")
        end)
    end
end)

print("Đã bật Menu mới: Fix Lag 80% Giữ Màu + Shader Chiều Nắng Vàng Nhẹ!")
