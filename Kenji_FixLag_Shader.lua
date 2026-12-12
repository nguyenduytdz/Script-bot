-- KENJI LIQUID GLASS • RAINBOW • ROTARY FIX LAG 10%-90% (TRỄ 2S ÁP DỤNG ĐỒ HỌA)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Xóa UI cũ nếu chạy lại
if PlayerGui:FindFirstChild("KenjiPerfUI") then
	PlayerGui.KenjiPerfUI:Destroy()
end

local APPLY_DELAY = 2.0 -- Đợi 2 giây sau khi xoay tới số mới áp dụng đồ họa

-- Âm thanh click & tick khi xoay
local function playSound(id, volume, pitch)
	pcall(function()
		local snd = Instance.new("Sound")
		snd.SoundId = id
		snd.Volume = volume or 0.55
		snd.PlaybackSpeed = pitch or 1
		snd.Parent = SoundService
		snd:Play()
		snd.Ended:Connect(function()
			snd:Destroy()
		end)
	end)
end

local function playClickSound()
	playSound("rbxassetid://6895079853", 0.65, 1.05)
end

local function playTickSound(pct)
	local pitch = 0.9 + ((pct or 10) / 100) * 0.45
	playSound("rbxassetid://6895079853", 0.4, pitch)
end

local function addTextContrast(label, strokeTransparency, strokeColor)
	label.TextStrokeTransparency = strokeTransparency or 0.2
	label.TextStrokeColor3 = strokeColor or Color3.fromRGB(5, 7, 12)
end

-- Cấu hình FPS & Fix Lag
local FPSModes = {60, 90, 120, 0} -- 0 = Mặc định của game/máy
local currentFPSIndex = 1

local Config = {
	TargetFPS = FPSModes[currentFPSIndex],
	AntiAFK = true,
	FixLagEnabled = false,
	LagPercent = 80, -- 10 -> 90
	Minimized = false
}

local function applyFPSCap(fps)
	pcall(function()
		if setfpscap then
			setfpscap(fps == 0 and 60 or fps)
		end
	end)
end

-- Lưu trạng thái gốc để khôi phục khi tắt hoặc đổi mức %
local savedState = {
	Parts = {},
	Decals = {},
	Effects = {},
	Lighting = nil,
	Terrain = nil
}
local workspaceConn = nil
local applyToken = 0
local pendingApplyAt = nil

local function isCharacterPart(obj)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and obj:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local function restoreOptimizations()
	for obj, data in pairs(savedState.Parts) do
		if obj and obj.Parent then
			pcall(function()
				obj.Material = data.Material
				obj.CastShadow = data.CastShadow
			end)
		end
	end
	table.clear(savedState.Parts)

	for obj, trans in pairs(savedState.Decals) do
		if obj and obj.Parent then
			pcall(function()
				obj.Transparency = trans
			end)
		end
	end
	table.clear(savedState.Decals)

	for obj, enabled in pairs(savedState.Effects) do
		if obj and obj.Parent then
			pcall(function()
				obj.Enabled = enabled
			end)
		end
	end
	table.clear(savedState.Effects)

	if savedState.Lighting then
		pcall(function()
			Lighting.GlobalShadows = savedState.Lighting.GlobalShadows
			Lighting.FogEnd = savedState.Lighting.FogEnd
			for effect, wasEnabled in pairs(savedState.Lighting.Effects) do
				if effect and effect.Parent then
					effect.Enabled = wasEnabled
				end
			end
		end)
		savedState.Lighting = nil
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain and savedState.Terrain then
		pcall(function()
			terrain.WaterWaveSize = savedState.Terrain.WaterWaveSize
			terrain.WaterWaveSpeed = savedState.Terrain.WaterWaveSpeed
			terrain.WaterReflectance = savedState.Terrain.WaterReflectance
			terrain.WaterTransparency = savedState.Terrain.WaterTransparency
			terrain.Decoration = savedState.Terrain.Decoration
		end)
		savedState.Terrain = nil
	end
end

local function optimizeObjectByPercent(obj, pct)
	if pct >= 40 and (obj:IsA("Decal") or obj:IsA("Texture")) then
		if savedState.Decals[obj] == nil then
			savedState.Decals[obj] = obj.Transparency
		end
		pcall(function()
			obj.Transparency = 1
		end)
	elseif pct >= 50 and (
		obj:IsA("ParticleEmitter")
		or obj:IsA("Trail")
		or obj:IsA("Beam")
		or obj:IsA("Fire")
		or obj:IsA("Smoke")
		or obj:IsA("Sparkles")
	) then
		if savedState.Effects[obj] == nil then
			savedState.Effects[obj] = obj.Enabled
		end
		pcall(function()
			obj.Enabled = false
		end)
	elseif pct >= 70 and obj:IsA("BasePart") and not isCharacterPart(obj) then
		local size = obj.Size
		local volume = size.X * size.Y * size.Z
		if pct >= 90 or volume >= 16 then
			if savedState.Parts[obj] == nil then
				savedState.Parts[obj] = {
					Material = obj.Material,
					CastShadow = obj.CastShadow
				}
			end
			pcall(function()
				if pct >= 80 then
					obj.Material = Enum.Material.SmoothPlastic
				end
				obj.CastShadow = false
			end)
		end
	end
end

-- Áp dụng theo từng đợt nhỏ để tránh đứng/cứng máy
local function applyFixLagPercentAsync(enabled, pct)
	applyToken += 1
	local myToken = applyToken

	restoreOptimizations()

	if workspaceConn then
		workspaceConn:Disconnect()
		workspaceConn = nil
	end

	if not enabled then
		return
	end

	task.spawn(function()
		if myToken ~= applyToken then
			return
		end

		pcall(function()
			local effectStates = {}
			for _, v in ipairs(Lighting:GetChildren()) do
				if v:IsA("PostEffect") or v:IsA("Atmosphere") then
					effectStates[v] = v.Enabled
					if pct >= 20 then
						v.Enabled = false
					end
				end
			end
			savedState.Lighting = {
				GlobalShadows = Lighting.GlobalShadows,
				FogEnd = Lighting.FogEnd,
				Effects = effectStates
			}
			if pct >= 10 then
				Lighting.GlobalShadows = false
			end
			if pct >= 60 then
				Lighting.FogEnd = 1e9
			end
		end)

		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain and pct >= 30 then
			pcall(function()
				savedState.Terrain = {
					WaterWaveSize = terrain.WaterWaveSize,
					WaterWaveSpeed = terrain.WaterWaveSpeed,
					WaterReflectance = terrain.WaterReflectance,
					WaterTransparency = terrain.WaterTransparency,
					Decoration = terrain.Decoration
				}
				terrain.WaterWaveSize = 0
				terrain.WaterWaveSpeed = 0
				terrain.WaterReflectance = 0
				if pct >= 60 then
					terrain.WaterTransparency = 1
				end
				if pct >= 70 then
					terrain.Decoration = false
				end
			end)
		end

		if pct >= 70 then
			pcall(function()
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
		end

		local descendants = workspace:GetDescendants()
		local batchSize = 250
		for i = 1, #descendants do
			if myToken ~= applyToken or not Config.FixLagEnabled then
				return
			end
			optimizeObjectByPercent(descendants[i], pct)
			if i % batchSize == 0 then
				task.wait()
			end
		end

		if myToken == applyToken and Config.FixLagEnabled then
			workspaceConn = workspace.DescendantAdded:Connect(function(obj)
				if Config.FixLagEnabled then
					optimizeObjectByPercent(obj, Config.LagPercent)
				end
			end)
		end
	end)
end

-- Đặt lịch áp dụng sau 2s kể từ lần xoay cuối cùng
local function scheduleDelayedFixLag()
	if not Config.FixLagEnabled then
		pendingApplyAt = nil
		return
	end
	pendingApplyAt = os.clock() + APPLY_DELAY
end

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- ================= TẠO GIAO DIỆN LIQUID GLASS & RAINBOW =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiPerfUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 315, 0, 385)
MainFrame.Position = UDim2.new(0.5, -157, 0.05, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 24)
MainFrame.BackgroundTransparency = 0.22
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 20)
MainCorner.Parent = MainFrame

local GlassGrad = Instance.new("UIGradient")
GlassGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 235, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 145, 205)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 95, 150))
})
GlassGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.82),
	NumberSequenceKeypoint.new(0.5, 0.92),
	NumberSequenceKeypoint.new(1, 0.85)
})
GlassGrad.Rotation = 135
GlassGrad.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 2.2
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local RainbowGrad = Instance.new("UIGradient")
RainbowGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 110)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 215, 65)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(70, 255, 155)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(70, 205, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(190, 105, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 110))
})
RainbowGrad.Parent = MainStroke

local goldShimmerGradients = {}
local function applyGoldShimmerButton(btn, isActive)
	btn.BackgroundColor3 = isActive and Color3.fromRGB(255, 195, 35) or Color3.fromRGB(145, 108, 22)
	btn.TextColor3 = isActive and Color3.fromRGB(18, 12, 2) or Color3.fromRGB(255, 238, 175)
	addTextContrast(btn, isActive and 0.65 or 0.25, isActive and Color3.fromRGB(255, 235, 140) or Color3.fromRGB(10, 8, 2))

	local corner = btn:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = btn

	local stroke = btn:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = isActive and Color3.fromRGB(255, 245, 155) or Color3.fromRGB(215, 168, 55)
	stroke.Thickness = isActive and 1.8 or 1.2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = btn

	local grad = btn:FindFirstChild("GoldShimmer")
	if not grad then
		grad = Instance.new("UIGradient")
		grad.Name = "GoldShimmer"
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(195, 140, 22)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 205, 50)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 248, 185)),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 205, 50)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(195, 140, 22))
		})
		grad.Rotation = 20
		grad.Parent = btn
		table.insert(goldShimmerGradients, grad)
	end
end

-- Thanh tiêu đề kính lỏng (kéo thả)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 13, 22)
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 20)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -84, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "KENJI GLASS • ROTARY BOOST"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar
addTextContrast(TitleLabel, 0.15)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -66, 0.5, -12)
MinBtn.Text = "-"
MinBtn.TextSize = 15
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
applyGoldShimmerButton(MinBtn, true)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 24)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
CloseBtn.Text = "X"
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
applyGoldShimmerButton(CloseBtn, true)

do
	local dragging = false
	local dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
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
			update(input)
		end
	end)
end

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -18, 1, -46)
Body.Position = UDim2.new(0, 9, 0, 42)
Body.BackgroundTransparency = 1
Body.Parent = MainFrame

local function createGlassCard(parent, size, pos, radius)
	local card = Instance.new("Frame")
	card.Size = size
	card.Position = pos
	card.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
	card.BackgroundTransparency = 0.28
	card.BorderSizePixel = 0
	card.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 14)
	c.Parent = card

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(220, 235, 255)
	s.Transparency = 0.65
	s.Thickness = 1
	s.Parent = card

	return card
end

-- Thẻ Profile
local ProfileCard = createGlassCard(Body, UDim2.new(1, 0, 0, 56), UDim2.new(0, 0, 0, 0), 14)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 42, 0, 42)
AvatarImg.Position = UDim2.new(0, 7, 0.5, -21)
AvatarImg.BackgroundColor3 = Color3.fromRGB(25, 32, 48)
AvatarImg.BorderSizePixel = 0
AvatarImg.Parent = ProfileCard

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarImg

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Color3.fromRGB(255, 215, 70)
AvatarStroke.Thickness = 1.6
AvatarStroke.Parent = AvatarImg

pcall(function()
	local thumb = Players:GetUserThumbnailAsync(
		LocalPlayer.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size100x100
	)
	AvatarImg.Image = thumb
end)

local NameLabel = Instance.new("TextLabel")
NameLabel.Size = UDim2.new(1, -58, 0, 20)
NameLabel.Position = UDim2.new(0, 56, 0, 7)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
NameLabel.TextSize = 12
NameLabel.Font = Enum.Font.GothamBold
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
NameLabel.Parent = ProfileCard
addTextContrast(NameLabel, 0.15)

local RuntimeLabel = Instance.new("TextLabel")
RuntimeLabel.Size = UDim2.new(1, -58, 0, 18)
RuntimeLabel.Position = UDim2.new(0, 56, 0, 28)
RuntimeLabel.BackgroundTransparency = 1
RuntimeLabel.Text = "Thời gian chạy: 00:00:00"
RuntimeLabel.TextColor3 = Color3.fromRGB(255, 224, 110)
RuntimeLabel.TextSize = 11
RuntimeLabel.Font = Enum.Font.GothamBold
RuntimeLabel.TextXAlignment = Enum.TextXAlignment.Left
RuntimeLabel.Parent = ProfileCard
addTextContrast(RuntimeLabel, 0.15)

-- Thẻ FPS & Ping
local StatsRow = Instance.new("Frame")
StatsRow.Size = UDim2.new(1, 0, 0, 34)
StatsRow.Position = UDim2.new(0, 0, 0, 62)
StatsRow.BackgroundTransparency = 1
StatsRow.Parent = Body

local FpsCard = createGlassCard(StatsRow, UDim2.new(0.485, 0, 1, 0), UDim2.new(0, 0, 0, 0), 12)
local FpsBox = Instance.new("TextLabel")
FpsBox.Size = UDim2.new(1, 0, 1, 0)
FpsBox.BackgroundTransparency = 1
FpsBox.Text = "FPS: --"
FpsBox.TextColor3 = Color3.fromRGB(65, 255, 155)
FpsBox.TextSize = 12
FpsBox.Font = Enum.Font.GothamBold
FpsBox.Parent = FpsCard
addTextContrast(FpsBox, 0.15)

local PingCard = createGlassCard(StatsRow, UDim2.new(0.485, 0, 1, 0), UDim2.new(0.515, 0, 0, 0), 12)
local PingBox = Instance.new("TextLabel")
PingBox.Size = UDim2.new(1, 0, 1, 0)
PingBox.BackgroundTransparency = 1
PingBox.Text = "Ping: -- ms"
PingBox.TextColor3 = Color3.fromRGB(85, 205, 255)
PingBox.TextSize = 12
PingBox.Font = Enum.Font.GothamBold
PingBox.Parent = PingCard
addTextContrast(PingBox, 0.15)

-- ================= VÒNG XOAY GIẢM ĐỒ HỌA 10% - 90% CÓ MŨI TÊN & TRỄ 2S =================
local DialCard = createGlassCard(Body, UDim2.new(1, 0, 0, 148), UDim2.new(0, 0, 0, 102), 16)

local DialHeader = Instance.new("TextLabel")
DialHeader.Size = UDim2.new(1, -16, 0, 20)
DialHeader.Position = UDim2.new(0, 10, 0, 4)
DialHeader.BackgroundTransparency = 1
DialHeader.Text = "XOAY MỨC GIẢM (10-90%) • ĐỢI 2S ÁP DỤNG"
DialHeader.TextColor3 = Color3.fromRGB(255, 222, 85)
DialHeader.TextSize = 11
DialHeader.Font = Enum.Font.GothamBold
DialHeader.TextXAlignment = Enum.TextXAlignment.Left
DialHeader.Parent = DialCard
addTextContrast(DialHeader, 0.15)

local DialHolder = Instance.new("Frame")
DialHolder.Size = UDim2.new(0, 114, 0, 114)
DialHolder.Position = UDim2.new(0, 10, 0, 26)
DialHolder.BackgroundTransparency = 1
DialHolder.Parent = DialCard

local DialCircle = Instance.new("Frame")
DialCircle.Name = "DialCircle"
DialCircle.Size = UDim2.new(0, 92, 0, 92)
DialCircle.Position = UDim2.new(0.5, -46, 0.5, -46)
DialCircle.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
DialCircle.BackgroundTransparency = 0.12
DialCircle.BorderSizePixel = 0
DialCircle.Active = true
DialCircle.Parent = DialHolder

local DialCorner = Instance.new("UICorner")
DialCorner.CornerRadius = UDim.new(1, 0)
DialCorner.Parent = DialCircle

local DialStroke = Instance.new("UIStroke")
DialStroke.Color = Color3.fromRGB(255, 210, 65)
DialStroke.Thickness = 2.2
DialStroke.Parent = DialCircle

local function percentToAngle(pct)
	local t = (pct - 10) / 80
	return -135 + t * 270
end

local function angleToPercent(deg)
	local clamped = math.clamp(deg, -135, 135)
	local t = (clamped + 135) / 270
	local step = math.floor(t * 8 + 0.5)
	return 10 + step * 10
end

local tickLabels = {}
for pct = 10, 90, 10 do
	local ang = math.rad(percentToAngle(pct) - 90)
	local r = 52
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 22, 0, 12)
	lbl.Position = UDim2.new(0.5, math.cos(ang) * r - 11, 0.5, math.sin(ang) * r - 6)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(pct)
	lbl.TextSize = 10
	lbl.Font = Enum.Font.GothamBold
	lbl.TextColor3 = Color3.fromRGB(235, 242, 255)
	lbl.Parent = DialHolder
	addTextContrast(lbl, 0.1)
	tickLabels[pct] = lbl
end

local PointerArm = Instance.new("Frame")
PointerArm.Name = "PointerArm"
PointerArm.Size = UDim2.new(1, 0, 1, 0)
PointerArm.BackgroundTransparency = 1
PointerArm.Parent = DialCircle

local ArrowShaft = Instance.new("Frame")
ArrowShaft.Size = UDim2.new(0, 4, 0, 30)
ArrowShaft.Position = UDim2.new(0.5, -2, 0, 10)
ArrowShaft.BackgroundColor3 = Color3.fromRGB(255, 215, 60)
ArrowShaft.BorderSizePixel = 0
ArrowShaft.Parent = PointerArm

local ShaftCorner = Instance.new("UICorner")
ShaftCorner.CornerRadius = UDim.new(1, 0)
ShaftCorner.Parent = ArrowShaft

local ArrowTip = Instance.new("TextLabel")
ArrowTip.Size = UDim2.new(0, 16, 0, 16)
ArrowTip.Position = UDim2.new(0.5, -8, 0, 1)
ArrowTip.BackgroundTransparency = 1
ArrowTip.Text = "▲"
ArrowTip.TextColor3 = Color3.fromRGB(255, 240, 110)
ArrowTip.TextSize = 13
ArrowTip.Font = Enum.Font.GothamBold
ArrowTip.Parent = PointerArm
addTextContrast(ArrowTip, 0.2)

local CenterCap = Instance.new("Frame")
CenterCap.Size = UDim2.new(0, 40, 0, 40)
CenterCap.Position = UDim2.new(0.5, -20, 0.5, -20)
CenterCap.BackgroundColor3 = Color3.fromRGB(255, 195, 35)
CenterCap.BorderSizePixel = 0
CenterCap.Parent = DialCircle

local CapCorner = Instance.new("UICorner")
CapCorner.CornerRadius = UDim.new(1, 0)
CapCorner.Parent = CenterCap

local DialValueText = Instance.new("TextLabel")
DialValueText.Size = UDim2.new(1, 0, 1, 0)
DialValueText.BackgroundTransparency = 1
DialValueText.Text = "80%"
DialValueText.TextColor3 = Color3.fromRGB(15, 10, 2)
DialValueText.TextSize = 12
DialValueText.Font = Enum.Font.GothamBold
DialValueText.Parent = CenterCap
DialValueText.TextStrokeTransparency = 0.75
DialValueText.TextStrokeColor3 = Color3.fromRGB(255, 240, 160)

local SideInfo = Instance.new("Frame")
SideInfo.Size = UDim2.new(1, -134, 0, 114)
SideInfo.Position = UDim2.new(0, 128, 0, 26)
SideInfo.BackgroundTransparency = 1
SideInfo.Parent = DialCard

local LevelDescLabel = Instance.new("TextLabel")
LevelDescLabel.Size = UDim2.new(1, 0, 0, 48)
LevelDescLabel.Position = UDim2.new(0, 0, 0, 0)
LevelDescLabel.BackgroundTransparency = 1
LevelDescLabel.TextWrapped = true
LevelDescLabel.TextXAlignment = Enum.TextXAlignment.Left
LevelDescLabel.TextYAlignment = Enum.TextYAlignment.Top
LevelDescLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LevelDescLabel.TextSize = 11
LevelDescLabel.Font = Enum.Font.GothamBold
LevelDescLabel.Parent = SideInfo
addTextContrast(LevelDescLabel, 0.15)

local DelayStatusLabel = Instance.new("TextLabel")
DelayStatusLabel.Size = UDim2.new(1, 0, 0, 18)
DelayStatusLabel.Position = UDim2.new(0, 0, 0, 48)
DelayStatusLabel.BackgroundTransparency = 1
DelayStatusLabel.Text = "Trạng thái: Sẵn sàng"
DelayStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
DelayStatusLabel.TextSize = 10
DelayStatusLabel.Font = Enum.Font.GothamBold
DelayStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
DelayStatusLabel.Parent = SideInfo
addTextContrast(DelayStatusLabel, 0.15)

local FixLagToggleBtn = Instance.new("TextButton")
FixLagToggleBtn.Size = UDim2.new(1, 0, 0, 38)
FixLagToggleBtn.Position = UDim2.new(0, 0, 1, -40)
FixLagToggleBtn.TextSize = 12
FixLagToggleBtn.Font = Enum.Font.GothamBold
FixLagToggleBtn.Parent = SideInfo

local function getLevelSummary(pct)
	if pct <= 20 then
		return "Mức " .. pct .. "% (Nhẹ): Tắt bóng đổ & hậu kỳ."
	elseif pct <= 40 then
		return "Mức " .. pct .. "% (Vừa nhẹ): Giảm nước & decal."
	elseif pct <= 60 then
		return "Mức " .. pct .. "% (Trung bình): Tắt hạt & khói lửa."
	elseif pct <= 80 then
		return "Mức " .. pct .. "% (Mạnh): Hạ đồ họa & khối lớn."
	else
		return "Mức 90% (Tối đa): SmoothPlastic toàn map."
	end
end

local function updateDialVisuals(pct)
	PointerArm.Rotation = percentToAngle(pct)
	DialValueText.Text = tostring(pct) .. "%"
	LevelDescLabel.Text = getLevelSummary(pct)

	for p, lbl in pairs(tickLabels) do
		if p == pct then
			lbl.TextColor3 = Color3.fromRGB(255, 220, 55)
			lbl.TextSize = 11
		else
			lbl.TextColor3 = Color3.fromRGB(225, 235, 250)
			lbl.TextSize = 10
		end
	end

	FixLagToggleBtn.Text = (Config.FixLagEnabled and "ĐANG BẬT • " or "BẬT GIẢM • ") .. tostring(pct) .. "%"
	applyGoldShimmerButton(FixLagToggleBtn, Config.FixLagEnabled)
end

do
	local rotating = false

	local function updateDialFromPos(screenPos)
		local absPos = DialCircle.AbsolutePosition
		local absSize = DialCircle.AbsoluteSize
		local center = absPos + (absSize * 0.5)
		local dx = screenPos.X - center.X
		local dy = screenPos.Y - center.Y
		local deg = math.deg(math.atan2(dx, -dy))
		local newPct = angleToPercent(deg)
		if newPct ~= Config.LagPercent then
			Config.LagPercent = newPct
			playTickSound(newPct)
			updateDialVisuals(newPct)
			scheduleDelayedFixLag()
		end
	end

	DialCircle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			rotating = true
			updateDialFromPos(input.Position)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					rotating = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if rotating and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateDialFromPos(input.Position)
		end
	end)
end

FixLagToggleBtn.MouseButton1Click:Connect(function()
	playClickSound()
	Config.FixLagEnabled = not Config.FixLagEnabled
	updateDialVisuals(Config.LagPercent)
	if Config.FixLagEnabled then
		pendingApplyAt = nil
		DelayStatusLabel.Text = "Trạng thái: Đang áp dụng..."
		applyFixLagPercentAsync(true, Config.LagPercent)
	else
		pendingApplyAt = nil
		applyToken += 1
		DelayStatusLabel.Text = "Trạng thái: Đã tắt"
		applyFixLagPercentAsync(false, Config.LagPercent)
	end
end)

updateDialVisuals(Config.LagPercent)

-- Nút chọn mức FPS
local FpsCapBtn = Instance.new("TextButton")
FpsCapBtn.Size = UDim2.new(1, 0, 0, 36)
FpsCapBtn.Position = UDim2.new(0, 0, 0, 256)
FpsCapBtn.Text = "Mức FPS tối đa: 60 FPS"
FpsCapBtn.TextSize = 12
FpsCapBtn.Font = Enum.Font.GothamBold
FpsCapBtn.Parent = Body
applyGoldShimmerButton(FpsCapBtn, true)

FpsCapBtn.MouseButton1Click:Connect(function()
	playClickSound()
	currentFPSIndex = (currentFPSIndex % #FPSModes) + 1
	Config.TargetFPS = FPSModes[currentFPSIndex]
	local labelText = (Config.TargetFPS == 0) and "Mặc định" or (tostring(Config.TargetFPS) .. " FPS")
	FpsCapBtn.Text = "Mức FPS tối đa: " .. labelText
	applyFPSCap(Config.TargetFPS)
end)

-- Nút Anti-AFK
local AntiAfkBtn = Instance.new("TextButton")
AntiAfkBtn.Size = UDim2.new(1, 0, 0, 36)
AntiAfkBtn.Position = UDim2.new(0, 0, 0, 298)
AntiAfkBtn.TextSize = 12
AntiAfkBtn.Font = Enum.Font.GothamBold
AntiAfkBtn.Parent = Body

local function refreshAntiAfkBtn()
	AntiAfkBtn.Text = "Anti-AFK (Chống văng): " .. (Config.AntiAFK and "BẬT" or "TẮT")
	applyGoldShimmerButton(AntiAfkBtn, Config.AntiAFK)
end
refreshAntiAfkBtn()

AntiAfkBtn.MouseButton1Click:Connect(function()
	playClickSound()
	Config.AntiAFK = not Config.AntiAFK
	refreshAntiAfkBtn()
end)

-- Thu gọn / Đóng UI
MinBtn.MouseButton1Click:Connect(function()
	playClickSound()
	Config.Minimized = not Config.Minimized
	Body.Visible = not Config.Minimized
	MainFrame.Size = Config.Minimized and UDim2.new(0, 315, 0, 38) or UDim2.new(0, 315, 0, 385)
	MinBtn.Text = Config.Minimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
	playClickSound()
	applyToken += 1
	pendingApplyAt = nil
	if workspaceConn then
		workspaceConn:Disconnect()
		workspaceConn = nil
	end
	ScreenGui:Destroy()
end)

applyFPSCap(Config.TargetFPS)

-- Vòng lặp chính: xử lý trễ 2s đổi đồ họa, viền Rainbow, ánh vàng, FPS/Ping/Runtime
local startTime = os.clock()
local frameCount = 0
local lastTick = os.clock()
local rainbowRot = 0

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()

	-- Kiểm tra bộ đếm trễ 2.0s sau khi xoay tới số mới
	if pendingApplyAt and Config.FixLagEnabled then
		local remain = pendingApplyAt - now
		if remain > 0 then
			DelayStatusLabel.Text = string.format("Đổi đồ họa sau: %.1fs", remain)
		else
			pendingApplyAt = nil
			DelayStatusLabel.Text = "Đang áp dụng " .. tostring(Config.LagPercent) .. "%..."
			applyFixLagPercentAsync(true, Config.LagPercent)
		end
	elseif Config.FixLagEnabled then
		DelayStatusLabel.Text = "Đã áp dụng: " .. tostring(Config.LagPercent) .. "%"
	end

	rainbowRot = (rainbowRot + dt * 95) % 360
	RainbowGrad.Rotation = rainbowRot

	local shimmerOffset = -1 + ((now * 0.85) % 2)
	for _, grad in ipairs(goldShimmerGradients) do
		if grad and grad.Parent then
			grad.Offset = Vector2.new(shimmerOffset, 0)
		end
	end

	frameCount += 1
	local elapsed = now - lastTick

	if elapsed >= 0.5 then
		local fps = math.floor(frameCount / elapsed + 0.5)
		frameCount = 0
		lastTick = now

		local targetText = (Config.TargetFPS == 0) and "Auto" or tostring(Config.TargetFPS)
		FpsBox.Text = string.format("FPS: %d / %s", fps, targetText)
		if fps >= 50 then
			FpsBox.TextColor3 = Color3.fromRGB(65, 255, 155)
		elseif fps >= 30 then
			FpsBox.TextColor3 = Color3.fromRGB(255, 215, 65)
		else
			FpsBox.TextColor3 = Color3.fromRGB(255, 85, 95)
		end

		local pingMs = 0
		pcall(function()
			pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
		end)
		PingBox.Text = string.format("Ping: %d ms", pingMs)
		if pingMs <= 100 then
			PingBox.TextColor3 = Color3.fromRGB(85, 205, 255)
		elseif pingMs <= 200 then
			PingBox.TextColor3 = Color3.fromRGB(255, 215, 65)
		else
			PingBox.TextColor3 = Color3.fromRGB(255, 85, 95)
		end

		local totalSec = math.floor(now - startTime)
		local h = math.floor(totalSec / 3600)
		local m = math.floor((totalSec % 3600) / 60)
		local s = totalSec % 60
		RuntimeLabel.Text = string.format("Thời gian chạy: %02d:%02d:%02d", h, m, s)
	end
end)
