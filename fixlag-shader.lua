-- Script Gộp Nhẹ: Giữ Nhân Vật & Vật Thể + Tab Chọn Shader (Chiều Nắng Vàng Nhẹ) + FPS/Ping + Anti-AFK + Auto-Rejoin + Dọn RAM 60s
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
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

-- 1. KHÓA FPS
if setfpscap then
    pcall(function()
        setfpscap(120)
    end)
end

-- 2. FIX LAG NHẸ (GIỮ NGUYÊN NHÂN VẬT, TEXTURE & VẬT THỂ MAP)
pcall(function()
    Lighting.GlobalShadows = false
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level04
end)

-- Lưu trạng thái ánh sáng gốc để có thể trả về Mặc Định Game bất cứ lúc nào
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
        "KenjiShader_DepthOfField",
        "KenjiShader_Atmo",
        "KenjiShader_Sky"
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
        -- Shader trời buổi chiều ánh nắng vàng nhẹ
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
        -- Shader hoàng hôn ấm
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

-- 3. UI FPS/PING NỔI + NÚT MỞ TAB SHADER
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

-- Cửa sổ Tab Shader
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

-- Áp dụng sẵn Chiều Nắng Vàng Nhẹ khi bật script
applyShaderPreset("GoldenAfternoon")
TitleLabel.Text = "TAB SHADER • Chiều Nắng Vàng Nhẹ"

-- Cập nhật FPS & Ping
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

-- 4. ANTI-AFK
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 5. AUTO-REJOIN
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

-- 6. DỌN RÁC RAM MỖI 60 GIÂY
task.spawn(function()
    while task.wait(60) do
        pcall(function()
            collectgarbage("collect")
        end)
    end
end)

print("Đã bật script kèm Tab Shader (Chiều Nắng Vàng Nhẹ)!")
