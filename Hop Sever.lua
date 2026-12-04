-- MENU BO TRON: FPS/PING BAR + FIX LAG + JOIN SERVER 1 NGUOI
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

local function getGuiParent()
	local ok, res = pcall(function()
		return gethui and gethui() or CoreGui
	end)
	if ok and res then
		return res
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

-- Xoa menu cu neu chay lai script
local oldGui = getGuiParent():FindFirstChild("CompactLagHopGui")
if oldGui then
	oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CompactLagHopGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = getGuiParent()

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
end

-- Thanh hien thi FPS va Ping (hien ngay khi bat script)
local StatsBar = Instance.new("Frame")
StatsBar.Name = "StatsBar"
StatsBar.Size = UDim2.new(0, 176, 0, 30)
StatsBar.Position = UDim2.new(0.5, -88, 0, 10)
StatsBar.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
StatsBar.BackgroundTransparency = 0.1
StatsBar.Active = true
StatsBar.Draggable = true
StatsBar.Parent = ScreenGui
addCorner(StatsBar, 15)
addStroke(StatsBar, Color3.fromRGB(65, 75, 100), 1)

local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(1, -12, 1, 0)
StatsLabel.Position = UDim2.new(0, 6, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Font = Enum.Font.GothamBold
StatsLabel.TextSize = 12
StatsLabel.TextColor3 = Color3.fromRGB(255, 220, 80)
StatsLabel.Text = "FPS: -- | Ping: -- ms"
StatsLabel.Parent = StatsBar

-- Menu chinh bo tron 2 nut bam
local MainMenu = Instance.new("Frame")
MainMenu.Name = "MainMenu"
MainMenu.Size = UDim2.new(0, 214, 0, 96)
MainMenu.Position = UDim2.new(0.5, -107, 0, 48)
MainMenu.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
MainMenu.BackgroundTransparency = 0.08
MainMenu.Active = true
MainMenu.Draggable = true
MainMenu.Parent = ScreenGui
addCorner(MainMenu, 16)
addStroke(MainMenu, Color3.fromRGB(55, 65, 90), 1)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -16, 0, 24)
TitleLabel.Position = UDim2.new(0, 8, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
TitleLabel.Text = "LAG & SERVER HOP"
TitleLabel.Parent = MainMenu

local FixLagBtn = Instance.new("TextButton")
FixLagBtn.Name = "FixLagBtn"
FixLagBtn.Size = UDim2.new(0, 94, 0, 48)
FixLagBtn.Position = UDim2.new(0, 10, 0, 36)
FixLagBtn.BackgroundColor3 = Color3.fromRGB(36, 125, 90)
FixLagBtn.Font = Enum.Font.GothamBold
FixLagBtn.TextSize = 12
FixLagBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FixLagBtn.Text = "FIX LAG"
FixLagBtn.Parent = MainMenu
addCorner(FixLagBtn, 12)

local HopBtn = Instance.new("TextButton")
HopBtn.Name = "HopBtn"
HopBtn.Size = UDim2.new(0, 94, 0, 48)
HopBtn.Position = UDim2.new(0, 110, 0, 36)
HopBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 185)
HopBtn.Font = Enum.Font.GothamBold
HopBtn.TextSize = 12
HopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HopBtn.Text = "SERVER 1P\nPING THAP"
HopBtn.Parent = MainMenu
addCorner(HopBtn, 12)

-- Cap nhat FPS va Ping thoi gian thuc
local frameCount = 0
local elapsedTime = 0
local currentFps = 0

RunService.RenderStepped:Connect(function(dt)
	frameCount += 1
	elapsedTime += dt
	if elapsedTime >= 0.5 then
		currentFps = math.round(frameCount / elapsedTime)
		frameCount = 0
		elapsedTime = 0

		local pingMs = 0
		pcall(function()
			pingMs = math.round(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
		end)

		StatsLabel.Text = string.format("FPS: %d | Ping: %d ms", currentFps, pingMs)
		if currentFps >= 30 then
			StatsLabel.TextColor3 = Color3.fromRGB(110, 235, 145)
		elseif currentFps >= 18 then
			StatsLabel.TextColor3 = Color3.fromRGB(255, 220, 80)
		else
			StatsLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
		end
	end
end)

-- Kiem tra vat the co thuoc nhan vat nguoi choi hoac model co Humanoid
local function isProtectedCharacter(obj)
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and (obj == char or obj:IsDescendantOf(char)) then
			return true
		end
	end

	local cur = obj
	while cur and cur ~= Workspace do
		if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then
			return true
		end
		cur = cur.Parent
	end

	return false
end

local function optimizeMapObject(obj)
	if not obj or not obj.Parent or isProtectedCharacter(obj) then
		return
	end

	if obj:IsA("BasePart") then
		obj.Material = Enum.Material.SmoothPlastic
		obj.Reflectance = 0
		obj.CastShadow = false
	end

	if obj:IsA("MeshPart") then
		obj.TextureID = ""
		obj.RenderFidelity = Enum.RenderFidelity.Performance
	elseif obj:IsA("SpecialMesh") then
		obj.TextureId = ""
	elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
		obj:Destroy()
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
		obj.Enabled = false
		obj:Destroy()
	elseif obj:IsA("Sound") then
		obj.Volume = 0
	end
end

local lagFixed = false
local watcherConn = nil

FixLagBtn.MouseButton1Click:Connect(function()
	if lagFixed then
		FixLagBtn.Text = "DA BAT FIX"
		return
	end
	lagFixed = true
	FixLagBtn.Text = "DANG FIX..."
	FixLagBtn.BackgroundColor3 = Color3.fromRGB(25, 95, 68)

	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
	end)

	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	Lighting.Brightness = 1
	Lighting.EnvironmentDiffuseScale = 0
	Lighting.EnvironmentSpecularScale = 0

	for _, v in ipairs(Lighting:GetDescendants()) do
		if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
			pcall(function() v:Destroy() end)
		end
	end

	if Terrain then
		Terrain.WaterWaveSize = 0
		Terrain.WaterWaveSpeed = 0
		Terrain.WaterReflectance = 0
		Terrain.WaterTransparency = 0.5
		Terrain.Decoration = false
	end

	task.spawn(function()
		local items = Workspace:GetDescendants()
		for i = 1, #items do
			pcall(optimizeMapObject, items[i])
			if i % 250 == 0 then
				task.wait()
			end
		end
		FixLagBtn.Text = "FIX LAG: ON"
	end)

	if not watcherConn then
		watcherConn = Workspace.DescendantAdded:Connect(function(obj)
			task.delay(0.15, function()
				pcall(optimizeMapObject, obj)
			end)
		end)
	end

	if setfpscap then
		pcall(function() setfpscap(60) end)
	end
end)

-- Tim va vao server it nguoi (uu tien 1 nguoi) va ping thap
local hopping = false
local function requestServers(cursor)
	local url = string.format(
		"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
		game.PlaceId,
		cursor and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
	)
	local raw = game:HttpGet(url)
	return HttpService:JSONDecode(raw)
end

HopBtn.MouseButton1Click:Connect(function()
	if hopping then
		return
	end
	hopping = true
	HopBtn.Text = "DANG TIM..."
	HopBtn.BackgroundColor3 = Color3.fromRGB(165, 115, 25)

	task.spawn(function()
		local candidates = {}
		local cursor = nil

		for _ = 1, 5 do
			local ok, data = pcall(function()
				return requestServers(cursor)
			end)
			if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
				break
			end

			for _, srv in ipairs(data.data) do
				local playing = srv.playing or 999
				local maxPlayers = srv.maxPlayers or 1
				if srv.id ~= game.JobId and playing < maxPlayers then
					table.insert(candidates, {
						id = srv.id,
						playing = playing,
						ping = srv.ping or 9999
					})
				end
			end

			if data.nextPageCursor then
				cursor = data.nextPageCursor
			else
				break
			end
		end

		-- Uu tien server 1 nguoi (hoac it nguoi nhat), sau do uu tien ping thap nhat
		table.sort(candidates, function(a, b)
			local aOne = (a.playing == 1) and 0 or 1
			local bOne = (b.playing == 1) and 0 or 1
			if aOne ~= bOne then
				return aOne < bOne
			end
			if a.playing ~= b.playing then
				return a.playing < b.playing
			end
			return a.ping < b.ping
		end)

		local target = candidates[1]
		if target then
			HopBtn.Text = string.format("VAO (%dp|%dms)", target.playing, target.ping)
			local okTp = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, LocalPlayer)
			end)
			if not okTp then
				HopBtn.Text = "THU LAI..."
				hopping = false
				HopBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 185)
			end
		else
			HopBtn.Text = "KHONG CO SV"
			task.wait(2)
			HopBtn.Text = "SERVER 1P\nPING THAP"
			hopping = false
			HopBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 185)
		end
	end)
end)
