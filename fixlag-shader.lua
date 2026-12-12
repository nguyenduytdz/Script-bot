-- Script Gộp: Fix Lag 80% (Giữ Nhân Vật & Mô Hình) + Tab Shader + FPS/Ping + Anti-AFK + Auto-Rejoin + Dọn RAM 60s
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
task.wait(1.2)

-- 1. MỞ KHÓA FPS
for _, fn in ipairs({setfpscap, set_fps_cap, fpscap}) do
    if type(fn) == "function" then
        pcall(function()
            fn(120)
        end)
    end
end

-- 2. FIX LAG 80% (CHỈ GIỮ NHÂN VẬT & CÁC MÔ HÌNH / VẬT THỂ CHÍNH)
pcall(function()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 5000
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level02

    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 0.2
    end
end)

local KEEP_KEYWORDS = {
    "base", "floor", "ground", "platform", "road", "bridge", "wall", "fence",
    "spawn", "egg", "pet", "stand", "slot", "chest", "crate", "box", "loot",
    "reward", "prompt", "proximity", "click", "detector", "hitbox", "door", "portal"
}

local TRIM_KEYWORDS = {
    "leaf", "leaves", "grass", "bush", "tree", "foliage", "flower", "cloud",
    "debris", "prop", "deco", "decor", "ornament", "confetti", "lightpart"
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

local function applyFixLag80(obj)
    if not obj or not obj.Parent then return end

    -- Giữ nguyên nhân vật và pet
    if isCharacterOrPet(obj) then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
        end
        return
    end

    -- Tắt hiệu ứng hạt/vệt sáng/lửa/khói nặng
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") then
        obj.Enabled = false
        return
    end

    -- Giữ các mô hình & vật thể chính, chỉ giảm bóng đổ và độ bóng
    if isProtectedModel(obj) then
        if obj:IsA("BasePart") then
            obj.CastShadow = false
            obj.Reflectance = 0
            if obj.Material == Enum.Material.Neon or obj.Material == Enum.Material.Glass then
                obj.Material = Enum.Material.SmoothPlastic
            end
        end
        return
    end

    -- Cắt bớt các chi tiết trang trí phụ nhỏ gây nặng máy
    if isTrimObject(obj) and obj:IsA("BasePart") then
        obj.LocalTransparencyModifier = 0.85
        obj.CastShadow = false
        return
    end

    -- Các mô hình / part khác: giữ hình dạng mô hình, chuyển về SmoothPlastic và tắt bóng
    if obj:IsA("BasePart") then
        obj.Material = Enum.Material.SmoothPlastic
        obj.Reflectance = 0
        obj.CastShadow = false
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 0.65
    end
end

task.spawn(function()
    local desc = Workspace:GetDescendants()
    for i = 1, #desc do
        pcall(applyFixLag80, desc[i])
        if i % 300 == 0 then
            task.wait()
        end
    end
end)

Workspace.DescendantAdded:Connect(function(obj)
    task.delay(0.1, function()
        pcall(applyFixLag80, obj)
    end)
end)

-- 3. LƯU ÁNH SÁNG GỐC & PRESET SHADER (CHIỀU NẮNG VÀNG NHẸ)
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
            Lighting.ClockTime = 16.35
            Lighting.Brightness = 1.65
            Lighting.ExposureCompensation = 0.08
            Lighting.Ambient = Color3.fromRGB(92, 74, 46)
            Lighting.OutdoorAmbient = Color3.fromRGB(168, 136, 82)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 214, 130)
            Lighting.ColorShift_Bottom = Color3.fromRGB(120, 96, 62)
            Lighting.FogStart = 120
            Lighting.FogEnd = 2600
            Lighting.FogColor = Color3.fromRGB(246, 212, 152)
            Lighting.EnvironmentDiffuseScale = 0.75
            Lighting.EnvironmentSpecularScale = 0.65

            local atmo = Instance.new("Atmosphere")
            atmo.Name = "KenjiShader_Atmo"
            atmo.Density = 0.22
            atmo.Offset = 0.12
            atmo.Color = Color3.fromRGB(248, 214, 156)
            atmo.Decay = Color3.fromRGB(165, 132, 86)
            atmo.Glare = 0.25
            atmo.Haze = 1.15
            atmo.Parent = Lighting

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 238, 198)
            cc.Contrast = 0.06
            cc.Saturation = 0.1
            cc.Brightness = 0.02
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.42
            bloom.Size = 18
            bloom.Threshold = 1.15
            bloom.Parent = Lighting

            local sunRays = Instance.new("SunRaysEffect")
            sunRays.Name = "KenjiShader_SunRays"
            sunRays.Intensity = 0.14
            sunRays.Spread = 0.65
            sunRays.Parent = Lighting
        end)
    elseif presetName == "WarmSunset" then
        pcall(function()
            Lighting.ClockTime = 17.85
            Lighting.Brightness = 1.35
            Lighting.ExposureCompensation = 0.05
            Lighting.Ambient = Color3.fromRGB(85, 58, 56)
            Lighting.OutdoorAmbient = Color3.fromRGB(175, 112, 88)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 165, 115)
            Lighting.ColorShift_Bottom = Color3.fromRGB(95, 68, 72)
            Lighting.FogStart = 100
            Lighting.FogEnd = 2200
            Lighting.FogColor = Color3.fromRGB(238, 168, 128)

            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "KenjiShader_Color"
            cc.TintColor = Color3.fromRGB(255, 214, 185)
            cc.Contrast = 0.1
            cc.Saturation = 0.16
            cc.Parent = Lighting

            local bloom = Instance.new("BloomEffect")
            bloom.Name = "KenjiShader_Bloom"
            bloom.Intensity = 0.55
            bloom.Size = 22
            bloom.Threshold = 1.05
            bloom.Parent = Lighting
        end)
    end
end

-- 4. UI FPS/PING NỔI + TAB SHADER
pcall(function()
    if CoreGui:FindFirstChild("KenjiShaderOverlay") then
        CoreGui.KenjiShaderOverlay:Destroy()
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiShaderOverlay"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Pill = Instance.new("Frame")
Pill.Size = UDim2.new(0, 240, 0, 32)
Pill.Position = UDim2.new(0.5, -120, 0, 8)
Pill.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Pill.BackgroundTransparency = 0.12
Pill.BorderSizePixel = 0
Pill.Active = true
Pill.Draggable = true
Pill.Parent = ScreenGui

local PillCorner = Instance.new("UICorner")
PillCorner.CornerRadius = UDim.new(1, 0)
PillCorner.Parent = Pill

local PillStroke = Instance.new("UIStroke")
PillStroke.Color = Color3.fromRGB(255, 204, 0)
PillStroke.Thickness = 1.2
PillStroke.Transparency = 0.3
PillStroke.Parent = Pill

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(0.68, -6, 1, 0)
InfoLabel.Position = UDim2.new(0, 10, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Font = Enum.Font.GothamBold
InfoLabel.TextSize = 11
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextColor3 = Color3.fromRGB(255, 230, 80)
InfoLabel.Text = "FPS: -- | PING: -- ms"
InfoLabel.Parent = Pill

local ShaderTabBtn = Instance.new("TextButton")
ShaderTabBtn.Size = UDim2.new(0.3, -4, 0.72, 0)
ShaderTabBtn.Position = UDim2.new(0.69, 0, 0.14, 0)
ShaderTabBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 55)
ShaderTabBtn.TextColor3 = Color3.fromRGB(20, 20, 24)
ShaderTabBtn.Font = Enum.Font.GothamBold
ShaderTabBtn.TextSize = 11
ShaderTabBtn.Text = "Shader"
ShaderTabBtn.Parent = Pill

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(1, 0)
BtnCorner.Parent = ShaderTabBtn

local ShaderPanel = Instance.new("Frame")
ShaderPanel.Size = UDim2.new(0, 230, 0, 152)
ShaderPanel.Position = UDim2.new(0.5, -115, 0, 46)
ShaderPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ShaderPanel.BackgroundTransparency = 0.08
ShaderPanel.BorderSizePixel = 0
ShaderPanel.Visible = false
ShaderPanel.Active = true
ShaderPanel.Draggable = true
ShaderPanel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 12)
PanelCorner.Parent = ShaderPanel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(255, 204, 0)
PanelStroke.Thickness = 1.2
PanelStroke.Transparency = 0.35
PanelStroke.Parent = ShaderPanel

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -16, 0, 28)
TitleLabel.Position = UDim2.new(0, 8, 0, 4)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Color3.fromRGB(255, 225, 110)
TitleLabel.Text = "TAB SHADER"
TitleLabel.Parent = ShaderPanel

local function createPresetButton(text, yPos, presetKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 30)
    btn.Position = UDim2.new(0, 8, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    btn.TextColor3 = Color3.fromRGB(245, 245, 245)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Text = text
    btn.Parent = ShaderPanel

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    btn.MouseButton1Click:Connect(function()
        applyShaderPreset(presetKey)
        TitleLabel.Text = "TAB SHADER • " .. text
    end)
    return btn
end

createPresetButton("Chiều Nắng Vàng Nhẹ", 36, "GoldenAfternoon")
createPresetButton("Hoàng Hôn Ấm", 72, "WarmSunset")
createPresetButton("Mặc Định Game", 108, "Default")

ShaderTabBtn.MouseButton1Click:Connect(function()
    ShaderPanel.Visible = not ShaderPanel.Visible
end)

applyShaderPreset("GoldenAfternoon")
TitleLabel.Text = "TAB SHADER • Chiều Nắng Vàng Nhẹ"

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
        InfoLabel.Text = string.format("FPS: %d | PING: %d ms", fps, ping)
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

print("Đã kích hoạt Fix Lag 80% + Giữ Nhân Vật & Mô Hình + Tab Shader!")
