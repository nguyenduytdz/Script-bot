-- KENJI LIQUID GLASS • RAINBOW • ROTARY FIX LAG 10%-90% + TABS (HOME / SERVER / HUB) + REMOTE BRIDGE
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local LocalizationService = game:GetService("LocalizationService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("KenjiPerfUI") then
	PlayerGui.KenjiPerfUI:Destroy()
end

local APPLY_DELAY = 2.0
local HUB_PLACE_ID = 134649509355224
local HUB_UNIVERSE_ID = 10776692342
local HUB_SCRIPT_NAME = "Snipe For Animals Hub"
local HUB_RAW_URL = "https://scriptblox.com/raw/Snipe-For-Animals-ADONISHUB-or-Auto-Train-Instant-Snipe-239184"

-- Cấu hình cầu nối xuyên mạng (phải khớp PREFIX bên Termux)
local CHANNEL_PREFIX = "kenji_vn_2026_demo_"
local STATUS_URL = "https://ntfy.sh/" .. CHANNEL_PREFIX .. "status"
local KICK_POLL_URL = "https://ntfy.sh/" .. CHANNEL_PREFIX .. "kick/json?poll=1&since=30s"
local KICK_TEXT = "bạn đã bị kick khỏi sever script này vui lòng vào lại"
local POLL_INTERVAL = 3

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

local FPSModes = {60, 90, 120, 0}
local currentFPSIndex = 1

local Config = {
	TargetFPS = FPSModes[currentFPSIndex],
	AntiAFK = true,
	FixLagEnabled = false,
	LagPercent = 80,
	Minimized = false,
	ActiveTab = "HOME"
}

local function applyFPSCap(fps)
	pcall(function()
		if setfpscap then
			setfpscap(fps == 0 and 60 or fps)
		end
	end)
end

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
local scriptActive = true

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

local function scheduleDelayedFixLag()
	if not Config.FixLagEnabled then
		pendingApplyAt = nil
		return
	end
	pendingApplyAt = os.clock() + APPLY_DELAY
end

LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

local UI_W, UI_H = 252, 332
local TOP_H = 30
local TAB_H = 28

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiPerfUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, UI_W, 0, UI_H)
MainFrame.Position = UDim2.new(0.5, -math.floor(UI_W / 2), 0.04, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 24)
MainFrame.BackgroundTransparency = 0.22
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 15)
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
MainStroke.Thickness = 1.8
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
local function applyGoldShimmerButton(btn, isActive, radius)
	btn.BackgroundColor3 = isActive and Color3.fromRGB(255, 195, 35) or Color3.fromRGB(145, 108, 22)
	btn.TextColor3 = isActive and Color3.fromRGB(18, 12, 2) or Color3.fromRGB(255, 238, 175)
	addTextContrast(btn, isActive and 0.65 or 0.25, isActive and Color3.fromRGB(255, 235, 140) or Color3.fromRGB(10, 8, 2))

	local corner = btn:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 9)
	corner.Parent = btn

	local stroke = btn:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = isActive and Color3.fromRGB(255, 245, 155) or Color3.fromRGB(215, 168, 55)
	stroke.Thickness = isActive and 1.5 or 1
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

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 13, 22)
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 15)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -64, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "KENJI GLASS • 10-90%"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 11
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar
addTextContrast(TitleLabel, 0.15)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 22, 0, 20)
MinBtn.Position = UDim2.new(1, -50, 0.5, -10)
MinBtn.Text = "-"
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
applyGoldShimmerButton(MinBtn, true, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 22, 0, 20)
CloseBtn.Position = UDim2.new(1, -26, 0.5, -10)
CloseBtn.Text = "X"
CloseBtn.TextSize = 10.5
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
applyGoldShimmerButton(CloseBtn, true, 6)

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
Body.Size = UDim2.new(1, -12, 1, -(TOP_H + TAB_H + 10))
Body.Position = UDim2.new(0, 6, 0, TOP_H + 4)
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
	c.CornerRadius = UDim.new(0, radius or 11)
	c.Parent = card

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(220, 235, 255)
	s.Transparency = 0.65
	s.Thickness = 1
	s.Parent = card

	return card
end

-- ================= TAB 1: HOME =================
local HomeTabFrame = Instance.new("Frame")
HomeTabFrame.Size = UDim2.new(1, 0, 1, 0)
HomeTabFrame.BackgroundTransparency = 1
HomeTabFrame.Visible = true
HomeTabFrame.Parent = Body

local ProfileCard = createGlassCard(HomeTabFrame, UDim2.new(1, 0, 0, 42), UDim2.new(0, 0, 0, 0), 11)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 32, 0, 32)
AvatarImg.Position = UDim2.new(0, 5, 0.5, -16)
AvatarImg.BackgroundColor3 = Color3.fromRGB(25, 32, 48)
AvatarImg.BorderSizePixel = 0
AvatarImg.Parent = ProfileCard

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarImg

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Color3.fromRGB(255, 215, 70)
AvatarStroke.Thickness = 1.4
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
NameLabel.Size = UDim2.new(1, -44, 0, 15)
NameLabel.Position = UDim2.new(0, 42, 0, 4)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
NameLabel.TextSize = 10
NameLabel.Font = Enum.Font.GothamBold
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
NameLabel.Parent = ProfileCard
addTextContrast(NameLabel, 0.15)

local RuntimeLabel = Instance.new("TextLabel")
RuntimeLabel.Size = UDim2.new(1, -44, 0, 14)
RuntimeLabel.Position = UDim2.new(0, 42, 0, 21)
RuntimeLabel.BackgroundTransparency = 1
RuntimeLabel.Text = "Chạy: 00:00:00"
RuntimeLabel.TextColor3 = Color3.fromRGB(255, 224, 110)
RuntimeLabel.TextSize = 9.5
RuntimeLabel.Font = Enum.Font.GothamBold
RuntimeLabel.TextXAlignment = Enum.TextXAlignment.Left
RuntimeLabel.Parent = ProfileCard
addTextContrast(RuntimeLabel, 0.15)

local StatsRow = Instance.new("Frame")
StatsRow.Size = UDim2.new(1, 0, 0, 26)
StatsRow.Position = UDim2.new(0, 0, 0, 46)
StatsRow.BackgroundTransparency = 1
StatsRow.Parent = HomeTabFrame

local FpsCard = createGlassCard(StatsRow, UDim2.new(0.485, 0, 1, 0), UDim2.new(0, 0, 0, 0), 9)
local FpsBox = Instance.new("TextLabel")
FpsBox.Size = UDim2.new(1, 0, 1, 0)
FpsBox.BackgroundTransparency = 1
FpsBox.Text = "FPS: --"
FpsBox.TextColor3 = Color3.fromRGB(65, 255, 155)
FpsBox.TextSize = 10
FpsBox.Font = Enum.Font.GothamBold
FpsBox.Parent = FpsCard
addTextContrast(FpsBox, 0.15)

local PingCard = createGlassCard(StatsRow, UDim2.new(0.485, 0, 1, 0), UDim2.new(0.515, 0, 0, 0), 9)
local PingBox = Instance.new("TextLabel")
PingBox.Size = UDim2.new(1, 0, 1, 0)
PingBox.BackgroundTransparency = 1
PingBox.Text = "Ping: -- ms"
PingBox.TextColor3 = Color3.fromRGB(85, 205, 255)
PingBox.TextSize = 10
PingBox.Font = Enum.Font.GothamBold
PingBox.Parent = PingCard
addTextContrast(PingBox, 0.15)

local DialCard = createGlassCard(HomeTabFrame, UDim2.new(1, 0, 0, 114), UDim2.new(0, 0, 0, 76), 12)

local DialHeader = Instance.new("TextLabel")
DialHeader.Size = UDim2.new(1, -12, 0, 15)
DialHeader.Position = UDim2.new(0, 6, 0, 2)
DialHeader.BackgroundTransparency = 1
DialHeader.Text = "XOAY 10-90% • TRỄ 2S"
DialHeader.TextColor3 = Color3.fromRGB(255, 222, 85)
DialHeader.TextSize = 9.5
DialHeader.Font = Enum.Font.GothamBold
DialHeader.TextXAlignment = Enum.TextXAlignment.Left
DialHeader.Parent = DialCard
addTextContrast(DialHeader, 0.15)

local DialHolder = Instance.new("Frame")
DialHolder.Size = UDim2.new(0, 92, 0, 92)
DialHolder.Position = UDim2.new(0, 6, 0, 18)
DialHolder.BackgroundTransparency = 1
DialHolder.Parent = DialCard

local DialCircle = Instance.new("Frame")
DialCircle.Name = "DialCircle"
DialCircle.Size = UDim2.new(0, 70, 0, 70)
DialCircle.Position = UDim2.new(0.5, -35, 0.5, -35)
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
DialStroke.Thickness = 1.8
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
	local r = 40
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 20, 0, 10)
	lbl.Position = UDim2.new(0.5, math.cos(ang) * r - 10, 0.5, math.sin(ang) * r - 5)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(pct)
	lbl.TextSize = 8.5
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
ArrowShaft.Size = UDim2.new(0, 3, 0, 22)
ArrowShaft.Position = UDim2.new(0.5, -1.5, 0, 8)
ArrowShaft.BackgroundColor3 = Color3.fromRGB(255, 215, 60)
ArrowShaft.BorderSizePixel = 0
ArrowShaft.Parent = PointerArm

local ShaftCorner = Instance.new("UICorner")
ShaftCorner.CornerRadius = UDim.new(1, 0)
ShaftCorner.Parent = ArrowShaft

local ArrowTip = Instance.new("TextLabel")
ArrowTip.Size = UDim2.new(0, 14, 0, 14)
ArrowTip.Position = UDim2.new(0.5, -7, 0, 0)
ArrowTip.BackgroundTransparency = 1
ArrowTip.Text = "▲"
ArrowTip.TextColor3 = Color3.fromRGB(255, 240, 110)
ArrowTip.TextSize = 10.5
ArrowTip.Font = Enum.Font.GothamBold
ArrowTip.Parent = PointerArm
addTextContrast(ArrowTip, 0.2)

local CenterCap = Instance.new("Frame")
CenterCap.Size = UDim2.new(0, 30, 0, 30)
CenterCap.Position = UDim2.new(0.5, -15, 0.5, -15)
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
DialValueText.TextSize = 9.5
DialValueText.Font = Enum.Font.GothamBold
DialValueText.Parent = CenterCap
DialValueText.TextStrokeTransparency = 0.75
DialValueText.TextStrokeColor3 = Color3.fromRGB(255, 240, 160)

local SideInfo = Instance.new("Frame")
SideInfo.Size = UDim2.new(1, -104, 0, 92)
SideInfo.Position = UDim2.new(0, 100, 0, 18)
SideInfo.BackgroundTransparency = 1
SideInfo.Parent = DialCard

local LevelDescLabel = Instance.new("TextLabel")
LevelDescLabel.Size = UDim2.new(1, 0, 0, 36)
LevelDescLabel.Position = UDim2.new(0, 0, 0, 0)
LevelDescLabel.BackgroundTransparency = 1
LevelDescLabel.TextWrapped = true
LevelDescLabel.TextXAlignment = Enum.TextXAlignment.Left
LevelDescLabel.TextYAlignment = Enum.TextYAlignment.Top
LevelDescLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LevelDescLabel.TextSize = 9
LevelDescLabel.Font = Enum.Font.GothamBold
LevelDescLabel.Parent = SideInfo
addTextContrast(LevelDescLabel, 0.15)

local DelayStatusLabel = Instance.new("TextLabel")
DelayStatusLabel.Size = UDim2.new(1, 0, 0, 15)
DelayStatusLabel.Position = UDim2.new(0, 0, 0, 37)
DelayStatusLabel.BackgroundTransparency = 1
DelayStatusLabel.Text = "Sẵn sàng"
DelayStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
DelayStatusLabel.TextSize = 9
DelayStatusLabel.Font = Enum.Font.GothamBold
DelayStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
DelayStatusLabel.Parent = SideInfo
addTextContrast(DelayStatusLabel, 0.15)

local FixLagToggleBtn = Instance.new("TextButton")
FixLagToggleBtn.Size = UDim2.new(1, 0, 0, 32)
FixLagToggleBtn.Position = UDim2.new(0, 0, 1, -32)
FixLagToggleBtn.TextSize = 9.5
FixLagToggleBtn.Font = Enum.Font.GothamBold
FixLagToggleBtn.Parent = SideInfo

local function getLevelSummary(pct)
	if pct <= 20 then
		return pct .. "%: Tắt bóng & hậu kỳ."
	elseif pct <= 40 then
		return pct .. "%: Giảm nước & decal."
	elseif pct <= 60 then
		return pct .. "%: Tắt hạt & khói lửa."
	elseif pct <= 80 then
		return pct .. "%: Hạ đồ họa & khối lớn."
	else
		return "90%: SmoothPlastic toàn map."
	end
end

local function updateDialVisuals(pct)
	PointerArm.Rotation = percentToAngle(pct)
	DialValueText.Text = tostring(pct) .. "%"
	LevelDescLabel.Text = getLevelSummary(pct)

	for p, lbl in pairs(tickLabels) do
		if p == pct then
			lbl.TextColor3 = Color3.fromRGB(255, 220, 55)
			lbl.TextSize = 9.5
		else
			lbl.TextColor3 = Color3.fromRGB(225, 235, 250)
			lbl.TextSize = 8.5
		end
	end

	FixLagToggleBtn.Text = (Config.FixLagEnabled and "BẬT • " or "TẮT • ") .. tostring(pct) .. "%"
	applyGoldShimmerButton(FixLagToggleBtn, Config.FixLagEnabled, 8)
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
		DelayStatusLabel.Text = "Đang áp dụng..."
		applyFixLagPercentAsync(true, Config.LagPercent)
	else
		pendingApplyAt = nil
		applyToken += 1
		DelayStatusLabel.Text = "Đã tắt"
		applyFixLagPercentAsync(false, Config.LagPercent)
	end
end)

updateDialVisuals(Config.LagPercent)

local FpsCapBtn = Instance.new("TextButton")
FpsCapBtn.Size = UDim2.new(1, 0, 0, 28)
FpsCapBtn.Position = UDim2.new(0, 0, 0, 194)
FpsCapBtn.Text = "FPS Max: 60"
FpsCapBtn.TextSize = 10
FpsCapBtn.Font = Enum.Font.GothamBold
FpsCapBtn.Parent = HomeTabFrame
applyGoldShimmerButton(FpsCapBtn, true, 9)

FpsCapBtn.MouseButton1Click:Connect(function()
	playClickSound()
	currentFPSIndex = (currentFPSIndex % #FPSModes) + 1
	Config.TargetFPS = FPSModes[currentFPSIndex]
	local labelText = (Config.TargetFPS == 0) and "Auto" or tostring(Config.TargetFPS)
	FpsCapBtn.Text = "FPS Max: " .. labelText
	applyFPSCap(Config.TargetFPS)
end)

local AntiAfkBtn = Instance.new("TextButton")
AntiAfkBtn.Size = UDim2.new(1, 0, 0, 28)
AntiAfkBtn.Position = UDim2.new(0, 0, 0, 226)
AntiAfkBtn.TextSize = 10
AntiAfkBtn.Font = Enum.Font.GothamBold
AntiAfkBtn.Parent = HomeTabFrame

local function refreshAntiAfkBtn()
	AntiAfkBtn.Text = "Anti-AFK: " .. (Config.AntiAFK and "BẬT" or "TẮT")
	applyGoldShimmerButton(AntiAfkBtn, Config.AntiAFK, 9)
end
refreshAntiAfkBtn()

AntiAfkBtn.MouseButton1Click:Connect(function()
	playClickSound()
	Config.AntiAFK = not Config.AntiAFK
	refreshAntiAfkBtn()
end)

-- ================= TAB 2: SERVER =================
local ServerTabFrame = Instance.new("Frame")
ServerTabFrame.Size = UDim2.new(1, 0, 1, 0)
ServerTabFrame.BackgroundTransparency = 1
ServerTabFrame.Visible = false
ServerTabFrame.Parent = Body

local ServerInfoCard = createGlassCard(ServerTabFrame, UDim2.new(1, 0, 0, 134), UDim2.new(0, 0, 0, 0), 11)

local ServerHeader = Instance.new("TextLabel")
ServerHeader.Size = UDim2.new(1, -12, 0, 16)
ServerHeader.Position = UDim2.new(0, 6, 0, 3)
ServerHeader.BackgroundTransparency = 1
ServerHeader.Text = "THÔNG TIN SERVER"
ServerHeader.TextColor3 = Color3.fromRGB(255, 222, 85)
ServerHeader.TextSize = 10
ServerHeader.Font = Enum.Font.GothamBold
ServerHeader.TextXAlignment = Enum.TextXAlignment.Left
ServerHeader.Parent = ServerInfoCard
addTextContrast(ServerHeader, 0.15)

local ServerDetailsLabel = Instance.new("TextLabel")
ServerDetailsLabel.Size = UDim2.new(1, -12, 1, -20)
ServerDetailsLabel.Position = UDim2.new(0, 6, 0, 19)
ServerDetailsLabel.BackgroundTransparency = 1
ServerDetailsLabel.TextWrapped = true
ServerDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
ServerDetailsLabel.TextYAlignment = Enum.TextYAlignment.Top
ServerDetailsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ServerDetailsLabel.TextSize = 9.2
ServerDetailsLabel.Font = Enum.Font.GothamBold
ServerDetailsLabel.Text = "Đang tải..."
ServerDetailsLabel.Parent = ServerInfoCard
addTextContrast(ServerDetailsLabel, 0.15)

local JoinByIdCard = createGlassCard(ServerTabFrame, UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, 138), 11)

local JobInput = Instance.new("TextBox")
JobInput.Size = UDim2.new(1, -12, 0, 22)
JobInput.Position = UDim2.new(0, 6, 0, 5)
JobInput.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
JobInput.BackgroundTransparency = 0.15
JobInput.PlaceholderText = "Nhập JobId..."
JobInput.PlaceholderColor3 = Color3.fromRGB(155, 170, 200)
JobInput.Text = ""
JobInput.TextColor3 = Color3.fromRGB(255, 255, 255)
JobInput.TextSize = 9.5
JobInput.Font = Enum.Font.GothamBold
JobInput.ClearTextOnFocus = false
JobInput.Parent = JoinByIdCard
addTextContrast(JobInput, 0.2)

local JobInputCorner = Instance.new("UICorner")
JobInputCorner.CornerRadius = UDim.new(0, 7)
JobInputCorner.Parent = JobInput

local JobInputStroke = Instance.new("UIStroke")
JobInputStroke.Color = Color3.fromRGB(255, 210, 65)
JobInputStroke.Transparency = 0.45
JobInputStroke.Thickness = 1
JobInputStroke.Parent = JobInput

local JoinJobBtn = Instance.new("TextButton")
JoinJobBtn.Size = UDim2.new(1, -12, 0, 24)
JoinJobBtn.Position = UDim2.new(0, 6, 0, 31)
JoinJobBtn.Text = "JOIN JOBID"
JoinJobBtn.TextSize = 9.5
JoinJobBtn.Font = Enum.Font.GothamBold
JoinJobBtn.Parent = JoinByIdCard
applyGoldShimmerButton(JoinJobBtn, true, 7)

local HopServerBtn = Instance.new("TextButton")
HopServerBtn.Size = UDim2.new(1, 0, 0, 28)
HopServerBtn.Position = UDim2.new(0, 0, 0, 203)
HopServerBtn.Text = "JOIN SERVER KHÁC"
HopServerBtn.TextSize = 10
HopServerBtn.Font = Enum.Font.GothamBold
HopServerBtn.Parent = ServerTabFrame
applyGoldShimmerButton(HopServerBtn, true, 9)

local ServerStatusLabel = Instance.new("TextLabel")
ServerStatusLabel.Size = UDim2.new(1, 0, 0, 16)
ServerStatusLabel.Position = UDim2.new(0, 0, 0, 234)
ServerStatusLabel.BackgroundTransparency = 1
ServerStatusLabel.Text = "Sẵn sàng"
ServerStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
ServerStatusLabel.TextSize = 9
ServerStatusLabel.Font = Enum.Font.GothamBold
ServerStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
ServerStatusLabel.Parent = ServerTabFrame
addTextContrast(ServerStatusLabel, 0.15)

local function getServerRegionText()
	local region = "N/A"
	pcall(function()
		local r = LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
		if r and r ~= "" then
			region = r
		end
	end)
	return region
end

local cachedRegion = getServerRegionText()

local function updateServerInfoText(currentFps, currentPing)
	local placeId = game.PlaceId
	local jobIdStr = (game.JobId ~= "" and game.JobId) or "Local"
	local plrCount = #Players:GetPlayers()
	local maxPlr = Players.MaxPlayers
	local uptimeSec = math.floor(workspace.DistributedGameTime)
	local uh = math.floor(uptimeSec / 3600)
	local um = math.floor((uptimeSec % 3600) / 60)
	local us = uptimeSec % 60

	ServerDetailsLabel.Text = string.format(
		"• Place: %d\n• Job: %s\n• Người: %d/%d\n• Ping/FPS: %dms | %d\n• Vùng: %s\n• Chạy: %02d:%02d:%02d",
		placeId,
		jobIdStr,
		plrCount,
		maxPlr,
		currentPing or 0,
		currentFps or 0,
		cachedRegion,
		uh,
		um,
		us
	)
end

JoinJobBtn.MouseButton1Click:Connect(function()
	playClickSound()
	local targetJob = string.gsub(JobInput.Text, "%s+", "")
	if targetJob == "" then
		ServerStatusLabel.Text = "Chưa nhập JobId!"
		return
	end
	ServerStatusLabel.Text = "Đang join JobId..."
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, targetJob, LocalPlayer)
	end)
end)

HopServerBtn.MouseButton1Click:Connect(function()
	playClickSound()
	ServerStatusLabel.Text = "Đang tìm server khác..."
	task.spawn(function()
		local ok, err = pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
		if not ok then
			ServerStatusLabel.Text = "Lỗi: " .. tostring(err)
		end
	end)
end)

-- ================= TAB 3: HUB =================
local HubTabFrame = Instance.new("Frame")
HubTabFrame.Size = UDim2.new(1, 0, 1, 0)
HubTabFrame.BackgroundTransparency = 1
HubTabFrame.Visible = false
HubTabFrame.Parent = Body

local HubHeaderCard = createGlassCard(HubTabFrame, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 0, 0), 9)
local HubHeaderLabel = Instance.new("TextLabel")
HubHeaderLabel.Size = UDim2.new(1, -10, 1, 0)
HubHeaderLabel.Position = UDim2.new(0, 6, 0, 0)
HubHeaderLabel.BackgroundTransparency = 1
HubHeaderLabel.Text = "SCRIPT HUB • SNIPE FOR ANIMALS"
HubHeaderLabel.TextColor3 = Color3.fromRGB(255, 222, 85)
HubHeaderLabel.TextSize = 9.5
HubHeaderLabel.Font = Enum.Font.GothamBold
HubHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
HubHeaderLabel.Parent = HubHeaderCard
addTextContrast(HubHeaderLabel, 0.15)

local ScriptRowCard = createGlassCard(HubTabFrame, UDim2.new(1, 0, 0, 52), UDim2.new(0, 0, 0, 28), 11)

local GameThumbBox = Instance.new("ImageLabel")
GameThumbBox.Name = "GameThumbBox"
GameThumbBox.Size = UDim2.new(0, 38, 0, 38)
GameThumbBox.Position = UDim2.new(0, 6, 0.5, -19)
GameThumbBox.BackgroundColor3 = Color3.fromRGB(22, 28, 44)
GameThumbBox.BorderSizePixel = 0
GameThumbBox.ScaleType = Enum.ScaleType.Crop
GameThumbBox.Parent = ScriptRowCard

local ThumbCorner = Instance.new("UICorner")
ThumbCorner.CornerRadius = UDim.new(0, 8)
ThumbCorner.Parent = GameThumbBox

local ThumbStroke = Instance.new("UIStroke")
ThumbStroke.Color = Color3.fromRGB(255, 215, 70)
ThumbStroke.Thickness = 1.4
ThumbStroke.Parent = GameThumbBox

task.spawn(function()
	local candidates = {
		"rbxthumb://type=GameThumbnail&id=" .. tostring(HUB_PLACE_ID) .. "&w=150&h=150",
		"rbxthumb://type=GameIcon&id=" .. tostring(HUB_PLACE_ID) .. "&w=150&h=150",
		"rbxthumb://type=GameThumbnail&id=" .. tostring(HUB_UNIVERSE_ID) .. "&w=150&h=150",
		"rbxthumb://type=GameIcon&id=" .. tostring(HUB_UNIVERSE_ID) .. "&w=150&h=150",
		"rbxthumb://type=Asset&id=" .. tostring(HUB_PLACE_ID) .. "&w=150&h=150"
	}

	for _, url in ipairs(candidates) do
		local ok = pcall(function()
			GameThumbBox.Image = url
		end)
		if ok then
			task.wait(0.35)
			if GameThumbBox.IsLoaded then
				break
			end
		end
	end
end)

local ExecuteBtn = Instance.new("TextButton")
ExecuteBtn.Name = "ExecuteBtn"
ExecuteBtn.Size = UDim2.new(0, 58, 0, 32)
ExecuteBtn.Position = UDim2.new(1, -64, 0.5, -16)
ExecuteBtn.Text = "Execute"
ExecuteBtn.TextSize = 9.5
ExecuteBtn.Font = Enum.Font.GothamBold
ExecuteBtn.Parent = ScriptRowCard
applyGoldShimmerButton(ExecuteBtn, true, 8)

local ScriptNameLabel = Instance.new("TextLabel")
ScriptNameLabel.Name = "ScriptNameLabel"
ScriptNameLabel.Size = UDim2.new(1, -114, 1, -6)
ScriptNameLabel.Position = UDim2.new(0, 49, 0, 3)
ScriptNameLabel.BackgroundTransparency = 1
ScriptNameLabel.TextWrapped = true
ScriptNameLabel.TextXAlignment = Enum.TextXAlignment.Left
ScriptNameLabel.TextYAlignment = Enum.TextYAlignment.Center
ScriptNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ScriptNameLabel.TextSize = 9.5
ScriptNameLabel.Font = Enum.Font.GothamBold
ScriptNameLabel.Text = HUB_SCRIPT_NAME
ScriptNameLabel.Parent = ScriptRowCard
addTextContrast(ScriptNameLabel, 0.15)

local HubStatusLabel = Instance.new("TextLabel")
HubStatusLabel.Size = UDim2.new(1, 0, 0, 20)
HubStatusLabel.Position = UDim2.new(0, 0, 0, 85)
HubStatusLabel.BackgroundTransparency = 1
HubStatusLabel.TextWrapped = true
HubStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
HubStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
HubStatusLabel.TextSize = 9
HubStatusLabel.Font = Enum.Font.GothamBold
HubStatusLabel.Text = "Trạng thái: Sẵn sàng Execute"
HubStatusLabel.Parent = HubTabFrame
addTextContrast(HubStatusLabel, 0.15)

ExecuteBtn.MouseButton1Click:Connect(function()
	playClickSound()
	HubStatusLabel.Text = "Đang tải & chạy " .. HUB_SCRIPT_NAME .. "..."
	task.spawn(function()
		local ok, err = pcall(function()
			loadstring(game:HttpGet(HUB_RAW_URL))()
		end)
		if ok then
			HubStatusLabel.Text = "Đã chạy thành công!"
		else
			HubStatusLabel.Text = "Lỗi: " .. tostring(err)
		end
	end)
end)

-- ================= TAB BAR =================
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -12, 0, TAB_H)
TabBar.Position = UDim2.new(0, 6, 1, -(TAB_H + 4))
TabBar.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
TabBar.BackgroundTransparency = 0.25
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local TabBarCorner = Instance.new("UICorner")
TabBarCorner.CornerRadius = UDim.new(0, 10)
TabBarCorner.Parent = TabBar

local TabBarStroke = Instance.new("UIStroke")
TabBarStroke.Color = Color3.fromRGB(255, 215, 75)
TabBarStroke.Transparency = 0.45
TabBarStroke.Thickness = 1
TabBarStroke.Parent = TabBar

local HomeTabBtn = Instance.new("TextButton")
HomeTabBtn.Size = UDim2.new(0.325, 0, 1, -4)
HomeTabBtn.Position = UDim2.new(0, 2, 0, 2)
HomeTabBtn.Text = "HOME"
HomeTabBtn.TextSize = 9
HomeTabBtn.Font = Enum.Font.GothamBold
HomeTabBtn.Parent = TabBar

local ServerTabBtn = Instance.new("TextButton")
ServerTabBtn.Size = UDim2.new(0.325, 0, 1, -4)
ServerTabBtn.Position = UDim2.new(0.3375, 0, 0, 2)
ServerTabBtn.Text = "SERVER"
ServerTabBtn.TextSize = 9
ServerTabBtn.Font = Enum.Font.GothamBold
ServerTabBtn.Parent = TabBar

local HubTabBtn = Instance.new("TextButton")
HubTabBtn.Size = UDim2.new(0.325, 0, 1, -4)
HubTabBtn.Position = UDim2.new(0.675, -2, 0, 2)
HubTabBtn.Text = "HUB"
HubTabBtn.TextSize = 9
HubTabBtn.Font = Enum.Font.GothamBold
HubTabBtn.Parent = TabBar

local function switchTab(tabName)
	Config.ActiveTab = tabName
	HomeTabFrame.Visible = (tabName == "HOME")
	ServerTabFrame.Visible = (tabName == "SERVER")
	HubTabFrame.Visible = (tabName == "HUB")

	applyGoldShimmerButton(HomeTabBtn, tabName == "HOME", 8)
	applyGoldShimmerButton(ServerTabBtn, tabName == "SERVER", 8)
	applyGoldShimmerButton(HubTabBtn, tabName == "HUB", 8)
end

switchTab("HOME")

HomeTabBtn.MouseButton1Click:Connect(function()
	playClickSound()
	switchTab("HOME")
end)

ServerTabBtn.MouseButton1Click:Connect(function()
	playClickSound()
	switchTab("SERVER")
end)

HubTabBtn.MouseButton1Click:Connect(function()
	playClickSound()
	switchTab("HUB")
end)

local function cleanupScript()
	scriptActive = false
	applyToken += 1
	pendingApplyAt = nil
	if workspaceConn then
		workspaceConn:Disconnect()
		workspaceConn = nil
	end
	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

MinBtn.MouseButton1Click:Connect(function()
	playClickSound()
	Config.Minimized = not Config.Minimized
	Body.Visible = not Config.Minimized
	TabBar.Visible = not Config.Minimized
	MainFrame.Size = Config.Minimized and UDim2.new(0, UI_W, 0, TOP_H) or UDim2.new(0, UI_W, 0, UI_H)
	MinBtn.Text = Config.Minimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
	playClickSound()
	cleanupScript()
end)

-- ================= CẦU NỐI XUYÊN MẠNG (PC/ANDROID • START TIME • REGION • NAME • KICK) =================
local function detectDeviceType()
	local isTouch = UserInputService.TouchEnabled
	local isKeyboard = UserInputService.KeyboardEnabled
	local isMouse = UserInputService.MouseEnabled

	if isTouch and not (isKeyboard and isMouse) then
		return "Android"
	elseif isKeyboard and isMouse then
		return "PC"
	elseif isTouch then
		return "Android"
	else
		return "PC"
	end
end

local function httpPostJson(url, jsonBody)
	local reqFunc = (syn and syn.request) or (http and http.request) or request or http_request
	if reqFunc then
		pcall(function()
			reqFunc({
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = jsonBody
			})
		end)
	else
		pcall(function()
			game:HttpPost(url, jsonBody, "application/json")
		end)
	end
end

local function httpGetText(url)
	local reqFunc = (syn and syn.request) or (http and http.request) or request or http_request
	local out = nil
	if reqFunc then
		pcall(function()
			local r = reqFunc({ Url = url, Method = "GET" })
			if r and r.Body then
				out = r.Body
			end
		end)
	else
		pcall(function()
			out = game:HttpGet(url)
		end)
	end
	return out
end

local startUnix = os.time()
local startFormatted = os.date("%Y-%m-%d %H:%M:%S", startUnix)
local deviceType = detectDeviceType()
local myUserIdStr = tostring(LocalPlayer.UserId)

-- Nhịp gửi trạng thái lên Termux
task.spawn(function()
	while scriptActive and LocalPlayer and LocalPlayer.Parent do
		local payload = {
			userId = myUserIdStr,
			username = LocalPlayer.Name,
			displayName = LocalPlayer.DisplayName,
			device = deviceType,
			startTime = startFormatted,
			region = cachedRegion
		}
		httpPostJson(STATUS_URL, HttpService:JSONEncode(payload))
		task.wait(POLL_INTERVAL)
	end
end)

-- Nhịp kiểm tra lệnh Kick từ Termux
task.spawn(function()
	while scriptActive and LocalPlayer and LocalPlayer.Parent do
		local raw = httpGetText(KICK_POLL_URL)
		if raw and raw ~= "" then
			for line in string.gmatch(raw, "[^\r\n]+") do
				local okOuter, outer = pcall(function()
					return HttpService:JSONDecode(line)
				end)
				if okOuter and type(outer) == "table" and outer.event == "message" and type(outer.message) == "string" then
					local okInner, inner = pcall(function()
						return HttpService:JSONDecode(outer.message)
					end)
					if okInner and type(inner) == "table" and inner.action == "kick" and tostring(inner.userId) == myUserIdStr then
						local msg = (type(inner.message) == "string" and inner.message ~= "") and inner.message or KICK_TEXT
						cleanupScript()
						LocalPlayer:Kick(msg)
						return
					end
				end
			end
		end
		task.wait(POLL_INTERVAL)
	end
end)

applyFPSCap(Config.TargetFPS)
updateServerInfoText(0, 0)

local startTime = os.clock()
local frameCount = 0
local lastTick = os.clock()
local rainbowRot = 0

local renderConn
renderConn = RunService.RenderStepped:Connect(function(dt)
	if not scriptActive then
		if renderConn then
			renderConn:Disconnect()
		end
		return
	end

	local now = os.clock()

	if pendingApplyAt and Config.FixLagEnabled then
		local remain = pendingApplyAt - now
		if remain > 0 then
			DelayStatusLabel.Text = string.format("Đổi sau: %.1fs", remain)
		else
			pendingApplyAt = nil
			DelayStatusLabel.Text = "Đang áp dụng..."
			applyFixLagPercentAsync(true, Config.LagPercent)
		end
	elseif Config.FixLagEnabled then
		DelayStatusLabel.Text = "Đã bật: " .. tostring(Config.LagPercent) .. "%"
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
		FpsBox.Text = string.format("FPS: %d/%s", fps, targetText)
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
		PingBox.Text = string.format("Ping: %dms", pingMs)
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
		RuntimeLabel.Text = string.format("Chạy: %02d:%02d:%02d", h, m, s)

		if Config.ActiveTab == "SERVER" then
			updateServerInfoText(fps, pingMs)
		end
	end
end)
