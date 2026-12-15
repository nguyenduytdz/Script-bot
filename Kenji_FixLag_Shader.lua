-- KENJI FULL ALL-IN-ONE SCRIPT
-- [1] Console Kzenhub.log (hiện ngay)
-- [2] Key Gate -> Mở Giao Diện Chính (HOME / SERVER / HUB [SAE | BLOX FRUITS])
-- [3] GitHub Raw JSON Remote Kick

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LogService = game:GetService("LogService")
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

for _, uiName in ipairs({"KenjiConsoleUI", "KenjiKeyGate", "KenjiPerfUI", "KenjiHubStandalone"}) do
	if PlayerGui:FindFirstChild(uiName) then
		PlayerGui[uiName]:Destroy()
	end
end

-- ================= CẤU HÌNH CHUNG (TÙY CHỈNH TẠI ĐÂY) =================
local VALID_KEYS = {
	"KENJI-HUB-NEW-VISON-1.5",
	"KENJI-FREE-KEY-HUB-KAZZ"
}
local GET_KEY_LINK = "https://link4m.com/your-get-key-link"

local APPLY_DELAY = 2.0

-- Danh sách script trong Tab HUB (có thể thêm/sửa trực tiếp ở đây)
local HUB_CATALOG = {
	SAE = {
		title = "Snipe For Animals",
		placeId = 134649509355224,
		universeId = 10776692342,
		scripts = {
			{
				name = "Snipe For Animals Hub",
				url = "https://scriptblox.com/raw/Snipe-For-Animals-ADONISHUB-or-Auto-Train-Instant-Snipe-239184"
			}
		}
	},
	BLOX_FRUITS = {
		title = "Blox Fruits",
		placeId = 2753915549,
		universeId = 994732206,
		withKey = {
			{
				name = "Real Kid hub (Key)",
				url = "https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/main.lua"
			}
		},
		noKey = {
			{
				name = "kazzzmo hub (No Key)",
				url = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/backhubkid.lua"
			}
		}
	}
}

-- Cầu nối Kick từ Termux qua GitHub Raw
local RAW_JSON_URL = "https://raw.githubusercontent.com/nguyenduytdz/Script-bot/refs/heads/main/Status-kick.json"
local KICK_MSG = "bạn đã bị kick khỏi sever script này vui lòng vào lại"
local KICK_POLL_INTERVAL = 3
-- =====================================================================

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

local function copyToClipboard(text)
	local clipFn = setclipboard or toclipboard or to_clipboard or (Clipboard and Clipboard.set)
	if clipFn then
		local ok = pcall(function()
			clipFn(text)
		end)
		return ok
	end
	return false
end

local function isValidKey(inputStr)
	local cleaned = string.match(tostring(inputStr or ""), "^%s*(.-)%s*$")
	if cleaned == "" then
		return false
	end
	for _, k in ipairs(VALID_KEYS) do
		if cleaned == k then
			return true
		end
	end
	return false
end

local function loadGameAvatar(imgLabel, placeId, universeId)
	task.spawn(function()
		local candidates = {
			"rbxthumb://type=GameIcon&id=" .. tostring(placeId) .. "&w=150&h=150",
			"rbxthumb://type=GameThumbnail&id=" .. tostring(placeId) .. "&w=150&h=150",
			"rbxthumb://type=GameIcon&id=" .. tostring(universeId) .. "&w=150&h=150",
			"rbxthumb://type=GameThumbnail&id=" .. tostring(universeId) .. "&w=150&h=150"
		}
		for _, url in ipairs(candidates) do
			pcall(function()
				imgLabel.Image = url
			end)
			task.wait(0.25)
			if imgLabel.IsLoaded then
				break
			end
		end
	end)
end

-- ================= 1. CONSOLE KZENHUB.LOG (HIỆN NGAY LÚC BẬT) =================
local function startKzenhubConsole()
	local UI_W, UI_H = 276, 220
	local TOP_H = 28
	local BAR_H = 24
	local MAX_ENTRIES = 60

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "KenjiConsoleUI"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = PlayerGui

	local MainWindow = Instance.new("Frame")
	MainWindow.Name = "MainWindow"
	MainWindow.Size = UDim2.new(0, UI_W, 0, UI_H)
	MainWindow.Position = UDim2.new(0.03, 0, 0.06, 0)
	MainWindow.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
	MainWindow.BorderSizePixel = 0
	MainWindow.Active = true
	MainWindow.ClipsDescendants = true
	MainWindow.Parent = ScreenGui

	local MainCorner = Instance.new("UICorner")
	MainCorner.CornerRadius = UDim.new(0, 12)
	MainCorner.Parent = MainWindow

	local MainStroke = Instance.new("UIStroke")
	MainStroke.Color = Color3.fromRGB(0, 0, 0)
	MainStroke.Transparency = 0.55
	MainStroke.Thickness = 1.5
	MainStroke.Parent = MainWindow

	local TopBar = Instance.new("Frame")
	TopBar.Name = "TopBar"
	TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
	TopBar.BackgroundColor3 = Color3.fromRGB(51, 51, 68)
	TopBar.BorderSizePixel = 0
	TopBar.Parent = MainWindow

	local TopCorner = Instance.new("UICorner")
	TopCorner.CornerRadius = UDim.new(0, 12)
	TopCorner.Parent = TopBar

	local TopBottomCover = Instance.new("Frame")
	TopBottomCover.Size = UDim2.new(1, 0, 0.5, 0)
	TopBottomCover.Position = UDim2.new(0, 0, 0.5, 0)
	TopBottomCover.BackgroundColor3 = Color3.fromRGB(51, 51, 68)
	TopBottomCover.BorderSizePixel = 0
	TopBottomCover.Parent = TopBar

	local function createTrafficDot(hexColor, xPos)
		local dot = Instance.new("TextButton")
		dot.Size = UDim2.new(0, 11, 0, 11)
		dot.Position = UDim2.new(0, xPos, 0.5, -5.5)
		dot.BackgroundColor3 = hexColor
		dot.Text = ""
		dot.BorderSizePixel = 0
		dot.AutoButtonColor = false
		dot.ZIndex = 3
		dot.Parent = TopBar

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = dot
		return dot
	end

	local RedDot = createTrafficDot(Color3.fromRGB(255, 59, 48), 11)
	local YellowDot = createTrafficDot(Color3.fromRGB(255, 214, 10), 27)
	local GreenDot = createTrafficDot(Color3.fromRGB(50, 215, 75), 43)

	local TopTitle = Instance.new("TextLabel")
	TopTitle.Size = UDim2.new(1, -66, 1, 0)
	TopTitle.Position = UDim2.new(0, 60, 0, 0)
	TopTitle.BackgroundTransparency = 1
	TopTitle.Text = "Kzenhub.log"
	TopTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	TopTitle.TextSize = 11
	TopTitle.Font = Enum.Font.GothamBold
	TopTitle.TextXAlignment = Enum.TextXAlignment.Left
	TopTitle.ZIndex = 2
	TopTitle.Parent = TopBar

	do
		local dragging = false
		local dragInput, dragStart, startPos

		TopBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = MainWindow.Position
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
				local delta = input.Position - dragStart
				MainWindow.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)
	end

	local ActionBar = Instance.new("Frame")
	ActionBar.Name = "ActionBar"
	ActionBar.Size = UDim2.new(1, -16, 0, BAR_H)
	ActionBar.Position = UDim2.new(0, 8, 0, TOP_H + 4)
	ActionBar.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
	ActionBar.BorderSizePixel = 0
	ActionBar.Parent = MainWindow

	local ActionCorner = Instance.new("UICorner")
	ActionCorner.CornerRadius = UDim.new(0, 6)
	ActionCorner.Parent = ActionBar

	local AllBtn = Instance.new("TextButton")
	AllBtn.Size = UDim2.new(0.66, -3, 1, -4)
	AllBtn.Position = UDim2.new(0, 2, 0, 2)
	AllBtn.BackgroundColor3 = Color3.fromRGB(75, 75, 100)
	AllBtn.Text = "ALL"
	AllBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	AllBtn.TextSize = 11
	AllBtn.Font = Enum.Font.GothamBold
	AllBtn.BorderSizePixel = 0
	AllBtn.Parent = ActionBar

	local AllCorner = Instance.new("UICorner")
	AllCorner.CornerRadius = UDim.new(0, 5)
	AllCorner.Parent = AllBtn

	local TestBtn = Instance.new("TextButton")
	TestBtn.Size = UDim2.new(0.34, -3, 1, -4)
	TestBtn.Position = UDim2.new(0.66, 1, 0, 2)
	TestBtn.BackgroundColor3 = Color3.fromRGB(52, 92, 168)
	TestBtn.Text = "TEST"
	TestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	TestBtn.TextSize = 10.5
	TestBtn.Font = Enum.Font.GothamBold
	TestBtn.BorderSizePixel = 0
	TestBtn.Parent = ActionBar

	local TestCorner = Instance.new("UICorner")
	TestCorner.CornerRadius = UDim.new(0, 5)
	TestCorner.Parent = TestBtn

	local ScrollContent = Instance.new("ScrollingFrame")
	ScrollContent.Name = "ScrollContent"
	ScrollContent.Size = UDim2.new(1, -16, 1, -(TOP_H + BAR_H + 12))
	ScrollContent.Position = UDim2.new(0, 8, 0, TOP_H + BAR_H + 8)
	ScrollContent.BackgroundTransparency = 1
	ScrollContent.BorderSizePixel = 0
	ScrollContent.ScrollBarThickness = 3
	ScrollContent.ScrollBarImageColor3 = Color3.fromRGB(68, 68, 85)
	ScrollContent.CanvasSize = UDim2.new(0, 0, 0, 0)
	ScrollContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ScrollContent.Parent = MainWindow

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.Padding = UDim.new(0, 3)
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Parent = ScrollContent

	local minimized = false
	local expanded = false
	local active = true

	RedDot.MouseButton1Click:Connect(function()
		active = false
		ScreenGui:Destroy()
	end)

	YellowDot.MouseButton1Click:Connect(function()
		minimized = not minimized
		ActionBar.Visible = not minimized
		ScrollContent.Visible = not minimized
		MainWindow.Size = minimized and UDim2.new(0, UI_W, 0, TOP_H) or UDim2.new(0, UI_W, 0, expanded and (UI_H + 64) or UI_H)
	end)

	GreenDot.MouseButton1Click:Connect(function()
		if minimized then return end
		expanded = not expanded
		MainWindow.Size = UDim2.new(0, UI_W, 0, expanded and (UI_H + 64) or UI_H)
	end)

	local entries = {}
	local seq = 0

	local function appendConsoleEntry(prefix, message, color3)
		if not active or not ScreenGui.Parent then return end
		seq += 1

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -4, 0, 0)
		lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1
		lbl.Text = string.format("[%s] %s: %s", os.date("%H:%M:%S"), prefix, tostring(message))
		lbl.TextColor3 = color3
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamBold
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Top
		lbl.LayoutOrder = seq
		lbl.Parent = ScrollContent

		table.insert(entries, lbl)
		if #entries > MAX_ENTRIES then
			local oldest = table.remove(entries, 1)
			if oldest and oldest.Parent then
				oldest:Destroy()
			end
		end

		task.wait()
		ScrollContent.CanvasPosition = Vector2.new(0, math.max(0, ScrollContent.AbsoluteCanvasSize.Y))
	end

	local function classifyMessageType(msgType)
		if msgType == Enum.MessageType.MessageError then
			return "ERR", Color3.fromRGB(255, 59, 48)
		elseif msgType == Enum.MessageType.MessageWarning then
			return "WARN", Color3.fromRGB(255, 214, 10)
		else
			return "LOG", Color3.fromRGB(255, 255, 255)
		end
	end

	AllBtn.MouseButton1Click:Connect(function()
		task.wait()
		ScrollContent.CanvasPosition = Vector2.new(0, math.max(0, ScrollContent.AbsoluteCanvasSize.Y))
	end)

	TestBtn.MouseButton1Click:Connect(function()
		print("Kzenhub log test ok")
		warn("Kzenhub warning test")
		task.spawn(function()
			error("Kzenhub error test")
		end)
	end)

	pcall(function()
		local history = LogService:GetLogHistory()
		if type(history) == "table" then
			local startIdx = math.max(1, #history - 10)
			for i = startIdx, #history do
				local rec = history[i]
				if rec and rec.message then
					local pfx, col = classifyMessageType(rec.messageType)
					appendConsoleEntry(pfx, rec.message, col)
				end
			end
		end
	end)

	appendConsoleEntry("LOG", "Kzenhub.log ready • UserId: " .. tostring(LocalPlayer.UserId), Color3.fromRGB(255, 255, 255))

	local logConn
	logConn = LogService.MessageOut:Connect(function(message, messageType)
		if not active or not ScreenGui.Parent then
			if logConn then
				logConn:Disconnect()
			end
			return
		end
		local pfx, col = classifyMessageType(messageType)
		appendConsoleEntry(pfx, message, col)
	end)
end

-- ================= 2. GIAO DIỆN CHÍNH (MỞ SAU KHI NHẬP KEY) =================
local function openMainPerfUI()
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
		if pct >= 35 and (obj:IsA("Decal") or obj:IsA("Texture") or (pct >= 90 and obj:IsA("SurfaceAppearance"))) then
			if obj:IsA("SurfaceAppearance") then
				pcall(function()
					obj:Destroy()
				end)
				return
			end
			if savedState.Decals[obj] == nil then
				savedState.Decals[obj] = obj.Transparency
			end
			pcall(function()
				obj.Transparency = 1
			end)
		elseif pct >= 45 and (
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
		elseif pct >= 65 and obj:IsA("BasePart") and not isCharacterPart(obj) then
			local size = obj.Size
			local volume = size.X * size.Y * size.Z
			local minVol = (pct >= 95 and 0) or (pct >= 85 and 4) or 16
			if volume >= minVol then
				if savedState.Parts[obj] == nil then
					savedState.Parts[obj] = {
						Material = obj.Material,
						CastShadow = obj.CastShadow
					}
				end
				pcall(function()
					if pct >= 75 then
						obj.Material = Enum.Material.SmoothPlastic
					end
					obj.CastShadow = false
					if pct >= 98 then
						obj.Reflectance = 0
					end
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
			if myToken ~= applyToken then return end

			pcall(function()
				local effectStates = {}
				for _, v in ipairs(Lighting:GetChildren()) do
					if v:IsA("PostEffect") or v:IsA("Atmosphere") then
						effectStates[v] = v.Enabled
						if pct >= 15 then
							v.Enabled = false
						end
					end
				end
				savedState.Lighting = {
					GlobalShadows = Lighting.GlobalShadows,
					FogEnd = Lighting.FogEnd,
					Effects = effectStates
				}
				if pct >= 1 then
					Lighting.GlobalShadows = false
				end
				if pct >= 55 then
					Lighting.FogEnd = 1e9
				end
			end)

			local terrain = workspace:FindFirstChildOfClass("Terrain")
			if terrain and pct >= 25 then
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
					if pct >= 55 then
						terrain.WaterTransparency = 1
					end
					if pct >= 65 then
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
			for i = 1, #descendants do
				if myToken ~= applyToken or not Config.FixLagEnabled then
					return
				end
				optimizeObjectByPercent(descendants[i], pct)
				if i % 250 == 0 then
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

	local UI_W, UI_H = 256, 352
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
	MainFrame.Position = UDim2.new(0.65, -math.floor(UI_W / 2), 0.05, 0)
	MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 24)
	MainFrame.BackgroundTransparency = 0.22
	MainFrame.BorderSizePixel = 0
	MainFrame.Active = true
	MainFrame.Parent = ScreenGui

	local MainCorner = Instance.new("UICorner")
	MainCorner.CornerRadius = UDim.new(0, 15)
	MainCorner.Parent = MainFrame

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
	TitleLabel.Text = "KENJI GLASS • 1-100%"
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
	Body.Name = "Body"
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

	-- ==================== TAB HOME ====================
	local HomeTabFrame = Instance.new("Frame")
	HomeTabFrame.Name = "HomeTabFrame"
	HomeTabFrame.Size = UDim2.new(1, 0, 1, 0)
	HomeTabFrame.BackgroundTransparency = 1
	HomeTabFrame.Visible = true
	HomeTabFrame.Parent = Body

	local ProfileCard = createGlassCard(HomeTabFrame, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 0), 11)

	local AvatarImg = Instance.new("ImageLabel")
	AvatarImg.Size = UDim2.new(0, 30, 0, 30)
	AvatarImg.Position = UDim2.new(0, 5, 0.5, -15)
	AvatarImg.BackgroundColor3 = Color3.fromRGB(25, 32, 48)
	AvatarImg.BorderSizePixel = 0
	AvatarImg.Parent = ProfileCard

	local AvatarCorner = Instance.new("UICorner")
	AvatarCorner.CornerRadius = UDim.new(1, 0)
	AvatarCorner.Parent = AvatarImg

	pcall(function()
		AvatarImg.Image = Players:GetUserThumbnailAsync(
			LocalPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
	end)

	local NameLabel = Instance.new("TextLabel")
	NameLabel.Size = UDim2.new(1, -42, 0, 14)
	NameLabel.Position = UDim2.new(0, 40, 0, 4)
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
	RuntimeLabel.Size = UDim2.new(1, -42, 0, 14)
	RuntimeLabel.Position = UDim2.new(0, 40, 0, 20)
	RuntimeLabel.BackgroundTransparency = 1
	RuntimeLabel.Text = "Chạy: 00:00:00"
	RuntimeLabel.TextColor3 = Color3.fromRGB(255, 224, 110)
	RuntimeLabel.TextSize = 9.5
	RuntimeLabel.Font = Enum.Font.GothamBold
	RuntimeLabel.TextXAlignment = Enum.TextXAlignment.Left
	RuntimeLabel.Parent = ProfileCard
	addTextContrast(RuntimeLabel, 0.15)

	local StatsRow = Instance.new("Frame")
	StatsRow.Size = UDim2.new(1, 0, 0, 24)
	StatsRow.Position = UDim2.new(0, 0, 0, 44)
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

	local DialCard = createGlassCard(HomeTabFrame, UDim2.new(1, 0, 0, 134), UDim2.new(0, 0, 0, 72), 12)

	local DialHeader = Instance.new("TextLabel")
	DialHeader.Size = UDim2.new(1, -12, 0, 14)
	DialHeader.Position = UDim2.new(0, 6, 0, 2)
	DialHeader.BackgroundTransparency = 1
	DialHeader.Text = "GIẢM LAG 1-100% • TRỄ 2S"
	DialHeader.TextColor3 = Color3.fromRGB(255, 222, 85)
	DialHeader.TextSize = 9.5
	DialHeader.Font = Enum.Font.GothamBold
	DialHeader.TextXAlignment = Enum.TextXAlignment.Left
	DialHeader.Parent = DialCard
	addTextContrast(DialHeader, 0.15)

	local DialHolder = Instance.new("Frame")
	DialHolder.Size = UDim2.new(0, 92, 0, 92)
	DialHolder.Position = UDim2.new(0, 6, 0, 24)
	DialHolder.BackgroundTransparency = 1
	DialHolder.Parent = DialCard

	local DialCircle = Instance.new("Frame")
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
		local clamped = math.clamp(pct, 1, 100)
		local t = (clamped - 1) / 99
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

	local CenterCap = Instance.new("Frame")
	CenterCap.Size = UDim2.new(0, 32, 0, 32)
	CenterCap.Position = UDim2.new(0.5, -16, 0.5, -16)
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
	DialValueText.TextSize = 9
	DialValueText.Font = Enum.Font.GothamBold
	DialValueText.Parent = CenterCap

	local SideInfo = Instance.new("Frame")
	SideInfo.Size = UDim2.new(1, -104, 0, 112)
	SideInfo.Position = UDim2.new(0, 100, 0, 18)
	SideInfo.BackgroundTransparency = 1
	SideInfo.Parent = DialCard

	local LevelDescLabel = Instance.new("TextLabel")
	LevelDescLabel.Size = UDim2.new(1, 0, 0, 26)
	LevelDescLabel.Position = UDim2.new(0, 0, 0, 0)
	LevelDescLabel.BackgroundTransparency = 1
	LevelDescLabel.TextWrapped = true
	LevelDescLabel.TextXAlignment = Enum.TextXAlignment.Left
	LevelDescLabel.TextYAlignment = Enum.TextYAlignment.Top
	LevelDescLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	LevelDescLabel.TextSize = 8.8
	LevelDescLabel.Font = Enum.Font.GothamBold
	LevelDescLabel.Parent = SideInfo
	addTextContrast(LevelDescLabel, 0.15)

	local CustomInputRow = Instance.new("Frame")
	CustomInputRow.Size = UDim2.new(1, 0, 0, 22)
	CustomInputRow.Position = UDim2.new(0, 0, 0, 28)
	CustomInputRow.BackgroundTransparency = 1
	CustomInputRow.Parent = SideInfo

	local CustomLagInput = Instance.new("TextBox")
	CustomLagInput.Size = UDim2.new(0.58, 0, 1, 0)
	CustomLagInput.Position = UDim2.new(0, 0, 0, 0)
	CustomLagInput.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
	CustomLagInput.BackgroundTransparency = 0.12
	CustomLagInput.PlaceholderText = "1-100"
	CustomLagInput.PlaceholderColor3 = Color3.fromRGB(155, 170, 200)
	CustomLagInput.Text = tostring(Config.LagPercent)
	CustomLagInput.TextColor3 = Color3.fromRGB(255, 230, 110)
	CustomLagInput.TextSize = 9.5
	CustomLagInput.Font = Enum.Font.GothamBold
	CustomLagInput.ClearTextOnFocus = false
	CustomLagInput.Parent = CustomInputRow

	local CustomInputCorner = Instance.new("UICorner")
	CustomInputCorner.CornerRadius = UDim.new(0, 6)
	CustomInputCorner.Parent = CustomLagInput

	local ApplyCustomBtn = Instance.new("TextButton")
	ApplyCustomBtn.Size = UDim2.new(0.39, 0, 1, 0)
	ApplyCustomBtn.Position = UDim2.new(0.61, 0, 0, 0)
	ApplyCustomBtn.Text = "ĐẶT %"
	ApplyCustomBtn.TextSize = 8.5
	ApplyCustomBtn.Font = Enum.Font.GothamBold
	ApplyCustomBtn.Parent = CustomInputRow
	applyGoldShimmerButton(ApplyCustomBtn, true, 6)

	local DelayStatusLabel = Instance.new("TextLabel")
	DelayStatusLabel.Size = UDim2.new(1, 0, 0, 14)
	DelayStatusLabel.Position = UDim2.new(0, 0, 0, 53)
	DelayStatusLabel.BackgroundTransparency = 1
	DelayStatusLabel.Text = "Sẵn sàng"
	DelayStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
	DelayStatusLabel.TextSize = 8.8
	DelayStatusLabel.Font = Enum.Font.GothamBold
	DelayStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	DelayStatusLabel.Parent = SideInfo
	addTextContrast(DelayStatusLabel, 0.15)

	local FixLagToggleBtn = Instance.new("TextButton")
	FixLagToggleBtn.Size = UDim2.new(1, 0, 0, 34)
	FixLagToggleBtn.Position = UDim2.new(0, 0, 1, -34)
	FixLagToggleBtn.TextSize = 9.5
	FixLagToggleBtn.Font = Enum.Font.GothamBold
	FixLagToggleBtn.Parent = SideInfo

	local function getLevelSummary(pct)
		if pct <= 20 then
			return pct .. "%: Tắt bóng & hậu kỳ."
		elseif pct <= 44 then
			return pct .. "%: Giảm nước & decal."
		elseif pct <= 64 then
			return pct .. "%: Tắt hạt, khói & sương."
		elseif pct <= 89 then
			return pct .. "%: Hạ đồ họa & khối lớn."
		else
			return pct .. "%: SmoothPlastic toàn map."
		end
	end

	local function updateDialVisuals(pct, syncTextBox)
		PointerArm.Rotation = percentToAngle(pct)
		DialValueText.Text = tostring(pct) .. "%"
		LevelDescLabel.Text = getLevelSummary(pct)
		if syncTextBox and not CustomLagInput:IsFocused() then
			CustomLagInput.Text = tostring(pct)
		end
		for p, lbl in pairs(tickLabels) do
			lbl.TextColor3 = (math.abs(p - pct) <= 4) and Color3.fromRGB(255, 220, 55) or Color3.fromRGB(225, 235, 250)
		end
		FixLagToggleBtn.Text = (Config.FixLagEnabled and "BẬT • " or "TẮT • ") .. tostring(pct) .. "%"
		applyGoldShimmerButton(FixLagToggleBtn, Config.FixLagEnabled, 8)
	end

	local function setCustomLagPercent(rawVal, playTick)
		local num = tonumber(rawVal)
		if not num then
			CustomLagInput.Text = tostring(Config.LagPercent)
			return
		end
		local clamped = math.clamp(math.floor(num + 0.5), 1, 100)
		CustomLagInput.Text = tostring(clamped)
		if clamped ~= Config.LagPercent then
			Config.LagPercent = clamped
			if playTick then
				playTickSound(clamped)
			end
			updateDialVisuals(clamped, false)
			scheduleDelayedFixLag()
		else
			updateDialVisuals(clamped, false)
		end
	end

	ApplyCustomBtn.MouseButton1Click:Connect(function()
		playClickSound()
		setCustomLagPercent(CustomLagInput.Text, true)
	end)

	CustomLagInput.FocusLost:Connect(function()
		setCustomLagPercent(CustomLagInput.Text, true)
	end)

	do
		local rotating = false
		local function updateDialFromPos(screenPos)
			local center = DialCircle.AbsolutePosition + (DialCircle.AbsoluteSize * 0.5)
			local deg = math.deg(math.atan2(screenPos.X - center.X, -(screenPos.Y - center.Y)))
			local newPct = angleToPercent(deg)
			if newPct ~= Config.LagPercent then
				Config.LagPercent = newPct
				playTickSound(newPct)
				updateDialVisuals(newPct, true)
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
		updateDialVisuals(Config.LagPercent, true)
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

	updateDialVisuals(Config.LagPercent, true)

	local FpsCapBtn = Instance.new("TextButton")
	FpsCapBtn.Size = UDim2.new(1, 0, 0, 26)
	FpsCapBtn.Position = UDim2.new(0, 0, 0, 212)
	FpsCapBtn.Text = "FPS Max: 60"
	FpsCapBtn.TextSize = 10
	FpsCapBtn.Font = Enum.Font.GothamBold
	FpsCapBtn.Parent = HomeTabFrame
	applyGoldShimmerButton(FpsCapBtn, true, 9)

	FpsCapBtn.MouseButton1Click:Connect(function()
		playClickSound()
		currentFPSIndex = (currentFPSIndex % #FPSModes) + 1
		Config.TargetFPS = FPSModes[currentFPSIndex]
		FpsCapBtn.Text = "FPS Max: " .. ((Config.TargetFPS == 0) and "Auto" or tostring(Config.TargetFPS))
		applyFPSCap(Config.TargetFPS)
	end)

	local AntiAfkBtn = Instance.new("TextButton")
	AntiAfkBtn.Size = UDim2.new(1, 0, 0, 26)
	AntiAfkBtn.Position = UDim2.new(0, 0, 0, 244)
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

	-- ==================== TAB SERVER ====================
	local ServerTabFrame = Instance.new("Frame")
	ServerTabFrame.Name = "ServerTabFrame"
	ServerTabFrame.Size = UDim2.new(1, 0, 1, 0)
	ServerTabFrame.BackgroundTransparency = 1
	ServerTabFrame.Visible = false
	ServerTabFrame.Parent = Body

	local ServerInfoCard = createGlassCard(ServerTabFrame, UDim2.new(1, 0, 0, 140), UDim2.new(0, 0, 0, 0), 11)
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
	ServerDetailsLabel.Parent = ServerInfoCard
	addTextContrast(ServerDetailsLabel, 0.15)

	local JoinByIdCard = createGlassCard(ServerTabFrame, UDim2.new(1, 0, 0, 62), UDim2.new(0, 0, 0, 145), 11)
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

	local JobCorner = Instance.new("UICorner")
	JobCorner.CornerRadius = UDim.new(0, 7)
	JobCorner.Parent = JobInput

	local JoinJobBtn = Instance.new("TextButton")
	JoinJobBtn.Size = UDim2.new(1, -12, 0, 24)
	JoinJobBtn.Position = UDim2.new(0, 6, 0, 32)
	JoinJobBtn.Text = "JOIN JOBID"
	JoinJobBtn.TextSize = 9.5
	JoinJobBtn.Font = Enum.Font.GothamBold
	JoinJobBtn.Parent = JoinByIdCard
	applyGoldShimmerButton(JoinJobBtn, true, 7)

	local HopServerBtn = Instance.new("TextButton")
	HopServerBtn.Size = UDim2.new(1, 0, 0, 28)
	HopServerBtn.Position = UDim2.new(0, 0, 0, 213)
	HopServerBtn.Text = "JOIN SERVER KHÁC"
	HopServerBtn.TextSize = 10
	HopServerBtn.Font = Enum.Font.GothamBold
	HopServerBtn.Parent = ServerTabFrame
	applyGoldShimmerButton(HopServerBtn, true, 9)

	local ServerStatusLabel = Instance.new("TextLabel")
	ServerStatusLabel.Size = UDim2.new(1, 0, 0, 16)
	ServerStatusLabel.Position = UDim2.new(0, 0, 0, 246)
	ServerStatusLabel.BackgroundTransparency = 1
	ServerStatusLabel.Text = "Sẵn sàng"
	ServerStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
	ServerStatusLabel.TextSize = 9
	ServerStatusLabel.Font = Enum.Font.GothamBold
	ServerStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	ServerStatusLabel.Parent = ServerTabFrame
	addTextContrast(ServerStatusLabel, 0.15)

	local cachedRegion = "N/A"
	pcall(function()
		local r = LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
		if r and r ~= "" then
			cachedRegion = r
		end
	end)

	local function updateServerInfoText(currentFps, currentPing)
		local sec = math.floor(workspace.DistributedGameTime)
		ServerDetailsLabel.Text = string.format(
			"• Place: %d\n• Job: %s\n• Người: %d/%d\n• Ping/FPS: %dms | %d\n• Vùng: %s\n• Chạy: %02d:%02d:%02d",
			game.PlaceId,
			(game.JobId ~= "" and game.JobId) or "Local",
			#Players:GetPlayers(),
			Players.MaxPlayers,
			currentPing or 0,
			currentFps or 0,
			cachedRegion,
			math.floor(sec / 3600),
			math.floor((sec % 3600) / 60),
			sec % 60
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
		pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	end)

	-- ==================== TAB HUB (SAE | BLOX FRUITS) ====================
	local HubTabFrame = Instance.new("Frame")
	HubTabFrame.Name = "HubTabFrame"
	HubTabFrame.Size = UDim2.new(1, 0, 1, 0)
	HubTabFrame.BackgroundTransparency = 1
	HubTabFrame.Visible = false
	HubTabFrame.Parent = Body

	local TopSubTabBar = Instance.new("Frame")
	TopSubTabBar.Size = UDim2.new(1, 0, 0, 24)
	TopSubTabBar.Position = UDim2.new(0, 0, 0, 0)
	TopSubTabBar.BackgroundTransparency = 1
	TopSubTabBar.Parent = HubTabFrame

	local SaeTabBtn = Instance.new("TextButton")
	SaeTabBtn.Size = UDim2.new(0.42, -2, 1, 0)
	SaeTabBtn.Position = UDim2.new(0, 0, 0, 0)
	SaeTabBtn.Text = "SAE"
	SaeTabBtn.TextSize = 9.5
	SaeTabBtn.Font = Enum.Font.GothamBold
	SaeTabBtn.Parent = TopSubTabBar

	local BfTabBtn = Instance.new("TextButton")
	BfTabBtn.Size = UDim2.new(0.58, -2, 1, 0)
	BfTabBtn.Position = UDim2.new(0.42, 2, 0, 0)
	BfTabBtn.Text = "BLOX FRUITS"
	BfTabBtn.TextSize = 9.5
	BfTabBtn.Font = Enum.Font.GothamBold
	BfTabBtn.Parent = TopSubTabBar

	local HubStatusLabel = Instance.new("TextLabel")
	HubStatusLabel.Size = UDim2.new(1, 0, 0, 16)
	HubStatusLabel.Position = UDim2.new(0, 0, 1, -16)
	HubStatusLabel.BackgroundTransparency = 1
	HubStatusLabel.Text = "Sẵn sàng Execute"
	HubStatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
	HubStatusLabel.TextSize = 9
	HubStatusLabel.Font = Enum.Font.GothamBold
	HubStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	HubStatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	HubStatusLabel.Parent = HubTabFrame
	addTextContrast(HubStatusLabel, 0.15)

	local HubContentScroll = Instance.new("ScrollingFrame")
	HubContentScroll.Size = UDim2.new(1, 0, 1, -44)
	HubContentScroll.Position = UDim2.new(0, 0, 0, 27)
	HubContentScroll.BackgroundTransparency = 1
	HubContentScroll.BorderSizePixel = 0
	HubContentScroll.ScrollBarThickness = 3
	HubContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	HubContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	HubContentScroll.Parent = HubTabFrame

	local HubLayout = Instance.new("UIListLayout")
	HubLayout.Padding = UDim.new(0, 6)
	HubLayout.SortOrder = Enum.SortOrder.LayoutOrder
	HubLayout.Parent = HubContentScroll

	local function createCenteredAvatarBanner(gameTitle, placeId, universeId, orderIdx)
		local banner = Instance.new("Frame")
		banner.Size = UDim2.new(1, 0, 0, 66)
		banner.BackgroundColor3 = Color3.fromRGB(12, 16, 28)
		banner.BackgroundTransparency = 0.25
		banner.BorderSizePixel = 0
		banner.LayoutOrder = orderIdx
		banner.Parent = HubContentScroll

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = banner

		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(255, 212, 70)
		s.Transparency = 0.5
		s.Thickness = 1
		s.Parent = banner

		local avatar = Instance.new("ImageLabel")
		avatar.Size = UDim2.new(0, 38, 0, 38)
		avatar.Position = UDim2.new(0.5, -19, 0, 5)
		avatar.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
		avatar.BorderSizePixel = 0
		avatar.ScaleType = Enum.ScaleType.Crop
		avatar.Parent = banner

		local ac = Instance.new("UICorner")
		ac.CornerRadius = UDim.new(0, 9)
		ac.Parent = avatar

		local as = Instance.new("UIStroke")
		as.Color = Color3.fromRGB(255, 215, 70)
		as.Thickness = 1.3
		as.Parent = avatar

		loadGameAvatar(avatar, placeId, universeId)

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -12, 0, 16)
		titleLbl.Position = UDim2.new(0, 6, 0, 45)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = gameTitle
		titleLbl.TextColor3 = Color3.fromRGB(255, 232, 115)
		titleLbl.TextSize = 9.5
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextXAlignment = Enum.TextXAlignment.Center
		titleLbl.Parent = banner
	end

	local function createSectionTitle(labelText, accentColor, orderIdx)
		local hdr = Instance.new("TextLabel")
		hdr.Size = UDim2.new(1, 0, 0, 16)
		hdr.BackgroundTransparency = 1
		hdr.Text = labelText
		hdr.TextColor3 = accentColor
		hdr.TextSize = 9.5
		hdr.Font = Enum.Font.GothamBold
		hdr.TextXAlignment = Enum.TextXAlignment.Left
		hdr.LayoutOrder = orderIdx
		hdr.Parent = HubContentScroll
	end

	local function createScriptRow(scriptItem, orderIdx)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundColor3 = Color3.fromRGB(16, 21, 35)
		row.BackgroundTransparency = 0.2
		row.BorderSizePixel = 0
		row.LayoutOrder = orderIdx
		row.Parent = HubContentScroll

		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 9)
		rc.Parent = row

		local rs = Instance.new("UIStroke")
		rs.Color = Color3.fromRGB(185, 205, 240)
		rs.Transparency = 0.65
		rs.Thickness = 1
		rs.Parent = row

		local execBtn = Instance.new("TextButton")
		execBtn.Size = UDim2.new(0, 56, 0, 26)
		execBtn.Position = UDim2.new(1, -61, 0.5, -13)
		execBtn.Text = "Execute"
		execBtn.TextSize = 9
		execBtn.Font = Enum.Font.GothamBold
		execBtn.Parent = row
		applyGoldShimmerButton(execBtn, true, 7)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -70, 1, -4)
		nameLbl.Position = UDim2.new(0, 7, 0, 2)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = scriptItem.name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextSize = 9.2
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextWrapped = true
		nameLbl.Parent = row

		-- Bấm Execute chạy ngay lập tức không delay
		execBtn.MouseButton1Click:Connect(function()
			playClickSound()
			HubStatusLabel.Text = "Đang chạy: " .. scriptItem.name
			local ok, err = pcall(function()
				loadstring(game:HttpGet(scriptItem.url))()
			end)
			if ok then
				HubStatusLabel.Text = "Đã bật: " .. scriptItem.name
			else
				HubStatusLabel.Text = "Lỗi: " .. tostring(err)
			end
		end)
	end

	local function renderHubSubTab(subKey)
		for _, child in ipairs(HubContentScroll:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		applyGoldShimmerButton(SaeTabBtn, subKey == "SAE", 7)
		applyGoldShimmerButton(BfTabBtn, subKey == "BLOX_FRUITS", 7)

		local idx = 0
		if subKey == "SAE" then
			local info = HUB_CATALOG.SAE
			idx += 1
			createCenteredAvatarBanner(info.title, info.placeId, info.universeId, idx)
			idx += 1
			createSectionTitle("DANH SÁCH SCRIPT SAE", Color3.fromRGB(255, 222, 85), idx)
			for _, sc in ipairs(info.scripts) do
				idx += 1
				createScriptRow(sc, idx)
			end
		else
			local info = HUB_CATALOG.BLOX_FRUITS
			idx += 1
			createCenteredAvatarBanner(info.title, info.placeId, info.universeId, idx)

			idx += 1
			createSectionTitle("CÓ KEY", Color3.fromRGB(255, 214, 70), idx)
			for _, sc in ipairs(info.withKey) do
				idx += 1
				createScriptRow(sc, idx)
			end

			idx += 1
			createSectionTitle("KHÔNG KEY", Color3.fromRGB(80, 245, 160), idx)
			for _, sc in ipairs(info.noKey) do
				idx += 1
				createScriptRow(sc, idx)
			end
		end
	end

	SaeTabBtn.MouseButton1Click:Connect(function()
		playClickSound()
		renderHubSubTab("SAE")
	end)

	BfTabBtn.MouseButton1Click:Connect(function()
		playClickSound()
		renderHubSubTab("BLOX_FRUITS")
	end)

	renderHubSubTab("SAE")

	-- ==================== THANH CHUYỂN TAB CHÍNH ====================
	local TabBar = Instance.new("Frame")
	TabBar.Size = UDim2.new(1, -12, 0, TAB_H)
	TabBar.Position = UDim2.new(0, 6, 1, -(TAB_H + 4))
	TabBar.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
	TabBar.BackgroundTransparency = 0.25
	TabBar.BorderSizePixel = 0
	TabBar.Parent = MainFrame

	local TabBarCorner = Instance.new("UICorner")
	TabBarCorner.CornerRadius = UDim.new(0, 10)
	TabBarCorner.Parent = TabBar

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

	HomeTabBtn.MouseButton1Click:Connect(function() playClickSound(); switchTab("HOME") end)
	ServerTabBtn.MouseButton1Click:Connect(function() playClickSound(); switchTab("SERVER") end)
	HubTabBtn.MouseButton1Click:Connect(function() playClickSound(); switchTab("HUB") end)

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

	-- Lắng nghe lệnh Kick từ GitHub Raw JSON
	task.spawn(function()
		local myUid = tostring(LocalPlayer.UserId)
		while scriptActive and LocalPlayer and LocalPlayer.Parent do
			local ok, raw = pcall(function()
				return game:HttpGet(RAW_JSON_URL .. "?t=" .. tostring(os.time()))
			end)
			if ok and raw and raw ~= "" then
				local okDecode, data = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if okDecode and type(data) == "table" and data.kick == true then
					local targetUid = tostring(data.userId or "")
					if targetUid == "" or targetUid == myUid then
						cleanupScript()
						LocalPlayer:Kick(KICK_MSG)
						break
					end
				end
			end
			task.wait(KICK_POLL_INTERVAL)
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
			if renderConn then renderConn:Disconnect() end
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

			local pingMs = 0
			pcall(function()
				pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
			end)
			PingBox.Text = string.format("Ping: %dms", pingMs)

			local totalSec = math.floor(now - startTime)
			RuntimeLabel.Text = string.format(
				"Chạy: %02d:%02d:%02d",
				math.floor(totalSec / 3600),
				math.floor((totalSec % 3600) / 60),
				totalSec % 60
			)

			if Config.ActiveTab == "SERVER" then
				updateServerInfoText(fps, pingMs)
			end
		end
	end)
end

-- ================= 3. KHUNG NHẬP KEY MỞ GIAO DIỆN CHÍNH =================
local function startKeyGateForMainUI()
	local BOX_SIZE = 196

	local KeyGui = Instance.new("ScreenGui")
	KeyGui.Name = "KenjiKeyGate"
	KeyGui.ResetOnSpawn = false
	KeyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	KeyGui.Parent = PlayerGui

	local KeyBoxFrame = Instance.new("Frame")
	KeyBoxFrame.Name = "KeyBoxFrame"
	KeyBoxFrame.Size = UDim2.new(0, BOX_SIZE, 0, BOX_SIZE)
	KeyBoxFrame.Position = UDim2.new(0.5, -math.floor(BOX_SIZE / 2), 0.5, -math.floor(BOX_SIZE / 2))
	KeyBoxFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 24)
	KeyBoxFrame.BackgroundTransparency = 0.2
	KeyBoxFrame.BorderSizePixel = 0
	KeyBoxFrame.Active = true
	KeyBoxFrame.Parent = KeyGui

	local BoxCorner = Instance.new("UICorner")
	BoxCorner.CornerRadius = UDim.new(0, 16)
	BoxCorner.Parent = KeyBoxFrame

	local BoxStroke = Instance.new("UIStroke")
	BoxStroke.Color = Color3.fromRGB(255, 255, 255)
	BoxStroke.Thickness = 1.8
	BoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	BoxStroke.Parent = KeyBoxFrame

	local RainbowGrad = Instance.new("UIGradient")
	RainbowGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 110)),
		ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 215, 65)),
		ColorSequenceKeypoint.new(0.40, Color3.fromRGB(70, 255, 155)),
		ColorSequenceKeypoint.new(0.60, Color3.fromRGB(70, 205, 255)),
		ColorSequenceKeypoint.new(0.80, Color3.fromRGB(190, 105, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 110))
	})
	RainbowGrad.Parent = BoxStroke

	local function styleGoldBtn(btn, activeState, radius)
		btn.BackgroundColor3 = activeState and Color3.fromRGB(255, 195, 35) or Color3.fromRGB(145, 108, 22)
		btn.TextColor3 = activeState and Color3.fromRGB(18, 12, 2) or Color3.fromRGB(255, 238, 175)
		local c = btn:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 8)
		c.Parent = btn
		local s = btn:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		s.Color = Color3.fromRGB(255, 245, 155)
		s.Thickness = 1.2
		s.Parent = btn
	end

	do
		local dragging = false
		local dragInput, dragStart, startPos

		KeyBoxFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = KeyBoxFrame.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)

		KeyBoxFrame.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				KeyBoxFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)
	end

	local HeaderLabel = Instance.new("TextLabel")
	HeaderLabel.Size = UDim2.new(1, -44, 0, 24)
	HeaderLabel.Position = UDim2.new(0, 12, 0, 8)
	HeaderLabel.BackgroundTransparency = 1
	HeaderLabel.Text = "KEY UI CHÍNH"
	HeaderLabel.TextColor3 = Color3.fromRGB(255, 224, 95)
	HeaderLabel.TextSize = 11
	HeaderLabel.Font = Enum.Font.GothamBold
	HeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
	HeaderLabel.Parent = KeyBoxFrame

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 22, 0, 22)
	CloseBtn.Position = UDim2.new(1, -32, 0, 9)
	CloseBtn.Text = "X"
	CloseBtn.TextSize = 10
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.Parent = KeyBoxFrame
	styleGoldBtn(CloseBtn, true, 6)

	local KeyInput = Instance.new("TextBox")
	KeyInput.Size = UDim2.new(1, -24, 0, 34)
	KeyInput.Position = UDim2.new(0, 12, 0, 40)
	KeyInput.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
	KeyInput.BackgroundTransparency = 0.12
	KeyInput.PlaceholderText = "Nhập key..."
	KeyInput.PlaceholderColor3 = Color3.fromRGB(150, 165, 195)
	KeyInput.Text = ""
	KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
	KeyInput.TextSize = 10
	KeyInput.Font = Enum.Font.GothamBold
	KeyInput.ClearTextOnFocus = false
	KeyInput.Parent = KeyBoxFrame

	local InputCorner = Instance.new("UICorner")
	InputCorner.CornerRadius = UDim.new(0, 8)
	InputCorner.Parent = KeyInput

	local ActivateBtn = Instance.new("TextButton")
	ActivateBtn.Size = UDim2.new(1, -24, 0, 36)
	ActivateBtn.Position = UDim2.new(0, 12, 0, 82)
	ActivateBtn.Text = "KÍCH HOẠT"
	ActivateBtn.TextSize = 10.5
	ActivateBtn.Font = Enum.Font.GothamBold
	ActivateBtn.Parent = KeyBoxFrame
	styleGoldBtn(ActivateBtn, true, 9)

	local GetKeyBtn = Instance.new("TextButton")
	GetKeyBtn.Size = UDim2.new(0, 74, 0, 26)
	GetKeyBtn.Position = UDim2.new(0, 12, 0, 126)
	GetKeyBtn.Text = "Get Key"
	GetKeyBtn.TextSize = 9.5
	GetKeyBtn.Font = Enum.Font.GothamBold
	GetKeyBtn.Parent = KeyBoxFrame
	styleGoldBtn(GetKeyBtn, false, 7)

	local StatusLabel = Instance.new("TextLabel")
	StatusLabel.Size = UDim2.new(1, -94, 0, 26)
	StatusLabel.Position = UDim2.new(0, 90, 0, 126)
	StatusLabel.BackgroundTransparency = 1
	StatusLabel.TextWrapped = true
	StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	StatusLabel.TextColor3 = Color3.fromRGB(120, 225, 255)
	StatusLabel.TextSize = 8.8
	StatusLabel.Font = Enum.Font.GothamBold
	StatusLabel.Text = "Chờ key..."
	StatusLabel.Parent = KeyBoxFrame

	local HintLabel = Instance.new("TextLabel")
	HintLabel.Size = UDim2.new(1, -24, 0, 22)
	HintLabel.Position = UDim2.new(0, 12, 1, -28)
	HintLabel.BackgroundTransparency = 1
	HintLabel.TextWrapped = true
	HintLabel.TextXAlignment = Enum.TextXAlignment.Center
	HintLabel.TextColor3 = Color3.fromRGB(210, 220, 240)
	HintLabel.TextSize = 8.5
	HintLabel.Font = Enum.Font.GothamBold
	HintLabel.Text = "Bấm Get Key để copy link"
	HintLabel.Parent = KeyBoxFrame

	local gateActive = true

	GetKeyBtn.MouseButton1Click:Connect(function()
		playClickSound()
		local copied = copyToClipboard(GET_KEY_LINK)
		StatusLabel.TextColor3 = copied and Color3.fromRGB(65, 255, 155) or Color3.fromRGB(255, 215, 65)
		StatusLabel.Text = copied and "Đã copy!" or "Không hỗ trợ copy"
		HintLabel.Text = GET_KEY_LINK
	end)

	local function attemptActivate()
		playClickSound()
		if isValidKey(KeyInput.Text) then
			StatusLabel.TextColor3 = Color3.fromRGB(65, 255, 155)
			StatusLabel.Text = "Key hợp lệ!"
			gateActive = false
			task.wait(0.1)
			if KeyGui and KeyGui.Parent then
				KeyGui:Destroy()
			end
			openMainPerfUI()
		else
			StatusLabel.TextColor3 = Color3.fromRGB(255, 90, 105)
			StatusLabel.Text = "Sai key!"
			HintLabel.Text = "Key mẫu: KENJI-VIP-2026"
		end
	end

	ActivateBtn.MouseButton1Click:Connect(attemptActivate)
	KeyInput.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			attemptActivate()
		end
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		playClickSound()
		gateActive = false
		if KeyGui and KeyGui.Parent then
			KeyGui:Destroy()
		end
	end)

	local rainbowRot = 0
	local gateConn
	gateConn = RunService.RenderStepped:Connect(function(dt)
		if not gateActive or not KeyGui.Parent then
			if gateConn then gateConn:Disconnect() end
			return
		end
		rainbowRot = (rainbowRot + dt * 95) % 360
		RainbowGrad.Rotation = rainbowRot
	end)
end

-- Khởi chạy tất cả
startKzenhubConsole()
startKeyGateForMainUI()
