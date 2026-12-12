-- KENJI FPS / PING / FIX LAG 10%-90% / ANTI-AFK
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Xóa UI cũ nếu chạy lại
if PlayerGui:FindFirstChild("KenjiPerfUI") then
	PlayerGui.KenjiPerfUI:Destroy()
end

-- Cấu hình mức giảm lag 10% -> 90%
local LagLevels = {10, 20, 30, 40, 50, 60, 70, 80, 90}
local currentLagIndex = 8 -- Mặc định 80%

-- Cấu hình FPS an toàn
local FPSModes = {60, 90, 120, 0} -- 0 = Mặc định của game/máy
local currentFPSIndex = 1

local Config = {
	TargetFPS = FPSModes[currentFPSIndex],
	AntiAFK = true,
	FixLagEnabled = false,
	LagPercent = LagLevels[currentLagIndex],
	Minimized = false
}

-- Hàm áp dụng mức FPS an toàn
local function applyFPSCap(fps)
	pcall(function()
		if setfpscap then
			if fps == 0 then
				setfpscap(60)
			else
				setfpscap(fps)
			end
		end
	end)
end

-- Lưu trạng thái gốc để khôi phục khi tắt hoặc đổi mức %
local savedState = {
	Parts = {},
	Decals = {},
	Effects = {},
	Lighting = nil,
	Terrain = nil,
	Quality = nil
}

local workspaceConn = nil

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
		-- 70%-80% ưu tiên khối lớn để giảm tải mà giữ chi tiết nhỏ; 90% tối ưu mọi part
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

local function applyFixLagPercent(enabled, pct)
	restoreOptimizations()

	if workspaceConn then
		workspaceConn:Disconnect()
		workspaceConn = nil
	end

	if not enabled then
		return
	end

	-- Tầng 10%+: tắt đổ bóng & hậu kỳ/khí quyển nhẹ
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

	-- Tầng 30%+: giảm tải mặt nước Terrain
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

	-- Tầng 70%+: hạ mức QualityLevel đồ họa
	if pct >= 70 then
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		optimizeObjectByPercent(obj, pct)
	end

	workspaceConn = workspace.DescendantAdded:Connect(function(obj)
		if Config.FixLagEnabled then
			optimizeObjectByPercent(obj, Config.LagPercent)
		end
	end)
end

-- Anti-AFK chống văng game khi treo máy
LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- Tạo UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KenjiPerfUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 305)
MainFrame.Position = UDim2.new(0.5, -150, 0.05, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(48, 54, 72)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Thanh tiêu đề (kéo thả)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 14)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -70, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "KENJI BOOST • FIX LAG 10-90%"
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 22)
MinBtn.Position = UDim2.new(1, -60, 0.5, -11)
MinBtn.BackgroundColor3 = Color3.fromRGB(36, 41, 56)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(220, 225, 240)
MinBtn.TextSize = 14
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 22)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -11)
CloseBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 55)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Kéo thả mượt trên cả cảm ứng và chuột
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

-- Vùng nội dung
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -16, 1, -44)
Body.Position = UDim2.new(0, 8, 0, 40)
Body.BackgroundTransparency = 1
Body.Parent = MainFrame

-- Khung Profile (Avatar + Tên + Thời gian chạy)
local ProfileCard = Instance.new("Frame")
ProfileCard.Size = UDim2.new(1, 0, 0, 56)
ProfileCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
ProfileCard.BorderSizePixel = 0
ProfileCard.Parent = Body

local ProfCorner = Instance.new("UICorner")
ProfCorner.CornerRadius = UDim.new(0, 10)
ProfCorner.Parent = ProfileCard

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 42, 0, 42)
AvatarImg.Position = UDim2.new(0, 7, 0.5, -21)
AvatarImg.BackgroundColor3 = Color3.fromRGB(35, 40, 54)
AvatarImg.BorderSizePixel = 0
AvatarImg.Parent = ProfileCard

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarImg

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
NameLabel.Position = UDim2.new(0, 55, 0, 7)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
NameLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
NameLabel.TextSize = 12
NameLabel.Font = Enum.Font.GothamBold
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
NameLabel.Parent = ProfileCard

local RuntimeLabel = Instance.new("TextLabel")
RuntimeLabel.Size = UDim2.new(1, -58, 0, 18)
RuntimeLabel.Position = UDim2.new(0, 55, 0, 28)
RuntimeLabel.BackgroundTransparency = 1
RuntimeLabel.Text = "Thời gian chạy: 00:00:00"
RuntimeLabel.TextColor3 = Color3.fromRGB(150, 165, 195)
RuntimeLabel.TextSize = 11
RuntimeLabel.Font = Enum.Font.Gotham
RuntimeLabel.TextXAlignment = Enum.TextXAlignment.Left
RuntimeLabel.Parent = ProfileCard

-- Khung FPS & Ping
local StatsRow = Instance.new("Frame")
StatsRow.Size = UDim2.new(1, 0, 0, 34)
StatsRow.Position = UDim2.new(0, 0, 0, 62)
StatsRow.BackgroundTransparency = 1
StatsRow.Parent = Body

local FpsBox = Instance.new("TextLabel")
FpsBox.Size = UDim2.new(0.485, 0, 1, 0)
FpsBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
FpsBox.Text = "FPS: --"
FpsBox.TextColor3 = Color3.fromRGB(80, 235, 145)
FpsBox.TextSize = 12
FpsBox.Font = Enum.Font.GothamBold
FpsBox.Parent = StatsRow

local FpsCorner = Instance.new("UICorner")
FpsCorner.CornerRadius = UDim.new(0, 8)
FpsCorner.Parent = FpsBox

local PingBox = Instance.new("TextLabel")
PingBox.Size = UDim2.new(0.485, 0, 1, 0)
PingBox.Position = UDim2.new(0.515, 0, 0, 0)
PingBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
PingBox.Text = "Ping: -- ms"
PingBox.TextColor3 = Color3.fromRGB(95, 185, 255)
PingBox.TextSize = 12
PingBox.Font = Enum.Font.GothamBold
PingBox.Parent = StatsRow

local PingCorner = Instance.new("UICorner")
PingCorner.CornerRadius = UDim.new(0, 8)
PingCorner.Parent = PingBox

-- Nút chọn mức FPS (60 / 90 / 120 / Mặc định)
local FpsCapBtn = Instance.new("TextButton")
FpsCapBtn.Size = UDim2.new(1, 0, 0, 34)
FpsCapBtn.Position = UDim2.new(0, 0, 0, 102)
FpsCapBtn.BackgroundColor3 = Color3.fromRGB(40, 75, 135)
FpsCapBtn.BorderSizePixel = 0
FpsCapBtn.Text = "Mức FPS tối đa: 60 FPS (Bấm để đổi)"
FpsCapBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
FpsCapBtn.TextSize = 12
FpsCapBtn.Font = Enum.Font.GothamBold
FpsCapBtn.Parent = Body

local FpsCapCorner = Instance.new("UICorner")
FpsCapCorner.CornerRadius = UDim.new(0, 8)
FpsCapCorner.Parent = FpsCapBtn

FpsCapBtn.MouseButton1Click:Connect(function()
	currentFPSIndex = (currentFPSIndex % #FPSModes) + 1
	Config.TargetFPS = FPSModes[currentFPSIndex]
	local labelText = (Config.TargetFPS == 0) and "Mặc định" or (tostring(Config.TargetFPS) .. " FPS")
	FpsCapBtn.Text = "Mức FPS tối đa: " .. labelText .. " (Bấm để đổi)"
	applyFPSCap(Config.TargetFPS)
end)

-- Hàng chọn % Giảm Lag (10% -> 90%) + Nút Bật/Tắt Fix Lag
local LagRow = Instance.new("Frame")
LagRow.Size = UDim2.new(1, 0, 0, 34)
LagRow.Position = UDim2.new(0, 0, 0, 142)
LagRow.BackgroundTransparency = 1
LagRow.Parent = Body

local LagPercentBtn = Instance.new("TextButton")
LagPercentBtn.Size = UDim2.new(0.42, 0, 1, 0)
LagPercentBtn.BackgroundColor3 = Color3.fromRGB(65, 52, 115)
LagPercentBtn.BorderSizePixel = 0
LagPercentBtn.Text = "Mức giảm: 80%"
LagPercentBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
LagPercentBtn.TextSize = 12
LagPercentBtn.Font = Enum.Font.GothamBold
LagPercentBtn.Parent = LagRow

local LagPercentCorner = Instance.new("UICorner")
LagPercentCorner.CornerRadius = UDim.new(0, 8)
LagPercentCorner.Parent = LagPercentBtn

local FixLagToggleBtn = Instance.new("TextButton")
FixLagToggleBtn.Size = UDim2.new(0.55, 0, 1, 0)
FixLagToggleBtn.Position = UDim2.new(0.45, 0, 0, 0)
FixLagToggleBtn.BackgroundColor3 = Color3.fromRGB(34, 39, 52)
FixLagToggleBtn.BorderSizePixel = 0
FixLagToggleBtn.Text = "Fix Lag: TẮT"
FixLagToggleBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
FixLagToggleBtn.TextSize = 12
FixLagToggleBtn.Font = Enum.Font.GothamBold
FixLagToggleBtn.Parent = LagRow

local FixLagToggleCorner = Instance.new("UICorner")
FixLagToggleCorner.CornerRadius = UDim.new(0, 8)
FixLagToggleCorner.Parent = FixLagToggleBtn

local function refreshFixLagUI()
	LagPercentBtn.Text = "Mức giảm: " .. tostring(Config.LagPercent) .. "%"
	FixLagToggleBtn.Text = "Fix Lag (" .. tostring(Config.LagPercent) .. "%): " .. (Config.FixLagEnabled and "BẬT" or "TẮT")
	FixLagToggleBtn.BackgroundColor3 = Config.FixLagEnabled and Color3.fromRGB(32, 115, 75) or Color3.fromRGB(34, 39, 52)
end

LagPercentBtn.MouseButton1Click:Connect(function()
	currentLagIndex = (currentLagIndex % #LagLevels) + 1
	Config.LagPercent = LagLevels[currentLagIndex]
	refreshFixLagUI()
	if Config.FixLagEnabled then
		applyFixLagPercent(true, Config.LagPercent)
	end
end)

FixLagToggleBtn.MouseButton1Click:Connect(function()
	Config.FixLagEnabled = not Config.FixLagEnabled
	refreshFixLagUI()
	applyFixLagPercent(Config.FixLagEnabled, Config.LagPercent)
end)

refreshFixLagUI()

-- Nút Anti-AFK
local function createToggle(text, yPos, initialState, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.Position = UDim2.new(0, 0, 0, yPos)
	btn.BorderSizePixel = 0
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.fromRGB(245, 248, 255)
	btn.Parent = Body

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	local state = initialState
	local function refresh()
		btn.Text = text .. ": " .. (state and "BẬT" or "TẮT")
		btn.BackgroundColor3 = state and Color3.fromRGB(32, 115, 75) or Color3.fromRGB(34, 39, 52)
	end

	refresh()
	btn.MouseButton1Click:Connect(function()
		state = not state
		refresh()
		callback(state)
	end)

	return btn
end

createToggle("Anti-AFK (Chống văng)", 182, Config.AntiAFK, function(v)
	Config.AntiAFK = v
end)

-- Thu gọn / Đóng UI
MinBtn.MouseButton1Click:Connect(function()
	Config.Minimized = not Config.Minimized
	Body.Visible = not Config.Minimized
	MainFrame.Size = Config.Minimized and UDim2.new(0, 300, 0, 34) or UDim2.new(0, 300, 0, 305)
	MinBtn.Text = Config.Minimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
	if workspaceConn then
		workspaceConn:Disconnect()
		workspaceConn = nil
	end
	ScreenGui:Destroy()
end)

-- Áp dụng mức FPS ban đầu (60 FPS an toàn)
applyFPSCap(Config.TargetFPS)

-- Vòng lặp cập nhật FPS, Ping, Thời gian chạy
local startTime = os.clock()
local frameCount = 0
local lastTick = os.clock()

RunService.RenderStepped:Connect(function()
	frameCount += 1
	local now = os.clock()
	local elapsed = now - lastTick

	if elapsed >= 0.5 then
		local fps = math.floor(frameCount / elapsed + 0.5)
		frameCount = 0
		lastTick = now

		local targetText = (Config.TargetFPS == 0) and "Auto" or tostring(Config.TargetFPS)
		FpsBox.Text = string.format("FPS: %d / %s", fps, targetText)
		if fps >= 50 then
			FpsBox.TextColor3 = Color3.fromRGB(80, 235, 145)
		elseif fps >= 30 then
			FpsBox.TextColor3 = Color3.fromRGB(250, 200, 75)
		else
			FpsBox.TextColor3 = Color3.fromRGB(245, 90, 95)
		end

		local pingMs = 0
		pcall(function()
			pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
		end)
		PingBox.Text = string.format("Ping: %d ms", pingMs)
		if pingMs <= 100 then
			PingBox.TextColor3 = Color3.fromRGB(95, 185, 255)
		elseif pingMs <= 200 then
			PingBox.TextColor3 = Color3.fromRGB(250, 200, 75)
		else
			PingBox.TextColor3 = Color3.fromRGB(245, 90, 95)
		end

		local totalSec = math.floor(now - startTime)
		local h = math.floor(totalSec / 3600)
		local m = math.floor((totalSec % 3600) / 60)
		local s = totalSec % 60
		RuntimeLabel.Text = string.format("Thời gian chạy: %02d:%02d:%02d", h, m, s)
	end
end)
