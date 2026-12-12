-- Script Gộp Cập Nhật (Dựa trên file gốc của bạn): Fix Lag Vừa Phải + 120 FPS + FPS/Ping + Tab Shader (Chiều Nắng Vàng Nhẹ) + Anti-AFK + Auto-Rejoin + Dọn Rác RAM 60s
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

-- Đợi nhân vật tải ổn định trước khi can thiệp map
if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end
task.wait(1.5)

-- 1. KHÓA 120 FPS
if setfpscap then
    pcall(function()
        setfpscap(120)
    end)
end

-- Lưu ánh sáng gốc để khi bấm Mặc Định Game sẽ trả về đúng như ban đầu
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
        if old then
            old:Destroy()
        end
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
            for _, eff in ipairs(savedEffects) do
                eff:Clone().Parent = Lighting
            end
        end)
        return
    end

    if mode == "GoldenAfternoon" then
        -- Shader trời buổi chiều ánh nắng vàng nhẹ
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

-- 2. GIẢM ĐỒ HỌA VỪA PHẢI (GIỮ NHÂN VẬT, MÔ HÌNH & MÀU SẮC CHO SHADER)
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
    local cur = obj
    for _ = 1, 6 do
        if not cur or cur == Workspace then break end
        local lowerName = string.lower(cur.Name)
        for _, kw in ipairs(PROTECTED_KEYWORDS) do
            if string.find(lowerName, kw, 1, true) then
                return true
            end
        end
        if cur:IsA("ProximityPrompt") or cur:IsA("ClickDetector") then
            return true
        end
        cur = cur.Parent
    end
    return false
end

local function isCharacterPart(obj)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and obj:IsDescendantOf(plr.Character) then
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
        if obj:IsA("BasePart") then
            obj.CastShadow = false
        end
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
        if i % 300 == 0 then
            task.wait()
        end
    end
end)

Workspace.DescendantAdded:Connect(function(obj)
    task.delay(0.15, function()
        pcall(stripGraphicsLight, obj)
    end)
end)

-- 3. HIỂN THỊ FPS & PING + NÚT TAB SHADER TRÊN CÙNG THANH PILL
pcall(function()
    if CoreGui:FindFirstChild("PerfOverlay99") then
        CoreGui.PerfOverlay99:Destroy()
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PerfOverlay99"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Pill = Instance.new("Frame")
Pill.Size = UDim2.new(0, 238, 0, 32)
Pill.Position = UDim2.new(0.5, -119, 0, 8)
Pill.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Pill.BackgroundTransparency = 0.15
Pill.BorderSizePixel = 0
Pill.Active = true
Pill.Draggable = true
Pill.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(1, 0)
Corner.Parent = Pill

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(255, 204, 0)
Stroke.Thickness = 1.2
Stroke.Transparency = 0.35
Stroke.Parent = Pill

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(0.68, -6, 1, 0)
InfoLabel.Position = UDim2.new(0, 10, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Font = Enum.Font.GothamBold
InfoLabel.TextSize = 11
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextColor3 = Color3.fromRGB(255, 230, 80)
InfoLabel.Text = "FPS: --  |  PING: -- ms"
InfoLabel.Parent = Pill

local ShaderBtn = Instance.new("TextButton")
ShaderBtn.Size = UDim2.new(0.29, -4, 0.72, 0)
ShaderBtn.Position = UDim2.new(0.695, 0, 0.14, 0)
ShaderBtn.BackgroundColor3 = Color3.fromRGB(255, 204, 0)
ShaderBtn.TextColor3 = Color3.fromRGB(18, 18, 22)
ShaderBtn.Font = Enum.Font.GothamBold
ShaderBtn.TextSize = 11
ShaderBtn.Text = "Shader"
ShaderBtn.Parent = Pill

local ShaderBtnCorner = Instance.new("UICorner")
ShaderBtnCorner.CornerRadius = UDim.new(1, 0)
ShaderBtnCorner.Parent = ShaderBtn

-- Tab Shader bật tắt khi bấm nút Shader
local ShaderTab = Instance.new("Frame")
ShaderTab.Size = UDim2.new(0, 210, 0, 140)
ShaderTab.Position = UDim2.new(0.5, -105, 0, 46)
ShaderTab.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
ShaderTab.BackgroundTransparency = 0.12
ShaderTab.BorderSizePixel = 0
ShaderTab.Visible = false
ShaderTab.Active = true
ShaderTab.Draggable = true
ShaderTab.Parent = ScreenGui

local ShaderTabCorner = Instance.new("UICorner")
ShaderTabCorner.CornerRadius = UDim.new(0, 12)
ShaderTabCorner.Parent = ShaderTab

local ShaderTabStroke = Instance.new("UIStroke")
ShaderTabStroke.Color = Color3.fromRGB(255, 204, 0)
ShaderTabStroke.Thickness = 1.2
ShaderTabStroke.Transparency = 0.35
ShaderTabStroke.Parent = ShaderTab

local ShaderTitle = Instance.new("TextLabel")
ShaderTitle.Size = UDim2.new(1, -12, 0, 24)
ShaderTitle.Position = UDim2.new(0, 6, 0, 4)
ShaderTitle.BackgroundTransparency = 1
ShaderTitle.Font = Enum.Font.GothamBold
ShaderTitle.TextSize = 11
ShaderTitle.TextColor3 = Color3.fromRGB(255, 230, 80)
ShaderTitle.Text = "TAB SHADER • Chiều Nắng Vàng Nhẹ"
ShaderTitle.Parent = ShaderTab

local function addShaderOption(labelText, yPos, modeKey)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -14, 0, 28)
    b.Position = UDim2.new(0, 7, 0, yPos)
    b.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
    b.TextColor3 = Color3.fromRGB(240, 240, 245)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Text = labelText
    b.Parent = ShaderTab

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b

    b.MouseButton1Click:Connect(function()
        applyShader(modeKey)
        ShaderTitle.Text = "TAB SHADER • " .. labelText
    end)
end

addShaderOption("Chiều Nắng Vàng Nhẹ", 32, "GoldenAfternoon")
addShaderOption("Hoàng Hôn Ấm", 65, "WarmSunset")
addShaderOption("Mặc Định Game", 98, "Default")

ShaderBtn.MouseButton1Click:Connect(function()
    ShaderTab.Visible = not ShaderTab.Visible
end)

-- Áp dụng sẵn shader Chiều Nắng Vàng Nhẹ
applyShader("GoldenAfternoon")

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
        InfoLabel.Text = string.format("FPS: %d  |  PING: %d ms", fps, ping)
        frameCount = 0
        lastTime = now
    end
end)

-- 4. ANTI-AFK (CHỐNG NGẮT KẾT NỐI 20 PHÚT)
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 5. AUTO-REJOIN KHI BỊ DISCONNECTED (CÓ CHỐNG GỌI CHỒNG)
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

-- 6. DỌN RÁC BỘ NHỚ ĐỊNH KỲ MỖI 60 GIÂY ĐỂ HẠN CHẾ TRÀN RAM
task.spawn(function()
    while task.wait(60) do
        pcall(function()
            collectgarbage("collect")
        end)
    end
end)

print("Đã cập nhật trực tiếp từ script của bạn: Fix lag vừa phải + 120 FPS + FPS/Ping + Tab Shader (Chiều Nắng Vàng Nhẹ)!")
