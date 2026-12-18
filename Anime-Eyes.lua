-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Config
local BOND_NAMES = {
	"Bond",
	"Bonds",
	"SilverBond",
	"GoldBond",
	"BondItem"
}

local function isBondObject(inst)
	if not inst:IsA("BasePart") and not inst:IsA("Model") then
		return false
	end
	local lower = string.lower(inst.Name)
	if string.find(lower, "bond", 1, true) then
		return true
	end
	for _, name in ipairs(BOND_NAMES) do
		if inst.Name == name then
			return true
		end
	end
	return false
end

local function getAnchorPart(obj)
	if obj:IsA("BasePart") then
		return obj
	end
	if obj:IsA("Model") then
		return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function collectBondsInMap()
	local found = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if isBondObject(desc) then
			-- Avoid double-counting parts belonging to an already-matched Bond model
			local parentModel = desc:FindFirstAncestorOfClass("Model")
			if not (parentModel and isBondObject(parentModel) and desc ~= parentModel.PrimaryPart) then
				local part = getAnchorPart(desc)
				if part then
					table.insert(found, { object = desc, part = part })
				end
			end
		end
	end
	return found
end

-- Build Rounded UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AxiomBondFrameGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(250, 148)
MainFrame.Position = UDim2.new(0.5, -125, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(68, 76, 96)
Stroke.Thickness = 1.2
Stroke.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 14)
HeaderCorner.Parent = Header

local HeaderCover = Instance.new("Frame")
HeaderCover.Size = UDim2.new(1, 0, 0, 14)
HeaderCover.Position = UDim2.new(0, 0, 1, -14)
HeaderCover.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
HeaderCover.BorderSizePixel = 0
HeaderCover.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -44, 1, 0)
TitleLabel.Position = UDim2.fromOffset(12, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
TitleLabel.Text = "BOND FRAME"
TitleLabel.Parent = Header

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.fromOffset(28, 22)
ToggleBtn.Position = UDim2.new(1, -34, 0.5, -11)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 68)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
ToggleBtn.Text = "-"
ToggleBtn.Parent = Header

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 7)
ToggleCorner.Parent = ToggleBtn

local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Size = UDim2.new(1, -20, 1, -46)
Body.Position = UDim2.fromOffset(10, 40)
Body.BackgroundTransparency = 1
Body.Parent = MainFrame

local TimeLabel = Instance.new("TextLabel")
TimeLabel.Size = UDim2.new(1, 0, 0, 22)
TimeLabel.Position = UDim2.fromOffset(0, 0)
TimeLabel.BackgroundTransparency = 1
TimeLabel.Font = Enum.Font.GothamMedium
TimeLabel.TextSize = 13
TimeLabel.TextXAlignment = Enum.TextXAlignment.Left
TimeLabel.TextColor3 = Color3.fromRGB(165, 210, 255)
TimeLabel.Text = "Time: 00:00:00"
TimeLabel.Parent = Body

local BondsLabel = Instance.new("TextLabel")
BondsLabel.Size = UDim2.new(1, 0, 0, 22)
BondsLabel.Position = UDim2.fromOffset(0, 24)
BondsLabel.BackgroundTransparency = 1
BondsLabel.Font = Enum.Font.GothamMedium
BondsLabel.TextSize = 13
BondsLabel.TextXAlignment = Enum.TextXAlignment.Left
BondsLabel.TextColor3 = Color3.fromRGB(140, 245, 185)
BondsLabel.Text = "Bonds in Map: 0"
BondsLabel.Parent = Body

local FrameButton = Instance.new("TextButton")
FrameButton.Name = "FrameButton"
FrameButton.Size = UDim2.new(1, 0, 0, 36)
FrameButton.Position = UDim2.new(0, 0, 1, -36)
FrameButton.BackgroundColor3 = Color3.fromRGB(58, 128, 246)
FrameButton.Font = Enum.Font.GothamBold
FrameButton.TextSize = 14
FrameButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FrameButton.Text = "Frame"
FrameButton.Parent = Body

local FrameBtnCorner = Instance.new("UICorner")
FrameBtnCorner.CornerRadius = UDim.new(0, 10)
FrameBtnCorner.Parent = FrameButton

-- Dragging (Mouse + Touch)
do
	local dragging = false
	local dragInput, dragStart, startPos

	Header.InputBegan:Connect(function(input)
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

	Header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Collapse Toggle
local collapsed = false
ToggleBtn.MouseButton1Click:Connect(function()
	collapsed = not collapsed
	Body.Visible = not collapsed
	ToggleBtn.Text = collapsed and "+" or "-"
	MainFrame.Size = collapsed and UDim2.fromOffset(250, 34) or UDim2.fromOffset(250, 148)
end)

-- Pickup Dispatch (ProximityPrompt -> firetouchinterest -> Remote fallback)
local function tryClaimBond(entry)
	local obj, part = entry.object, entry.part
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	-- 1. ProximityPrompt if present
	local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		pcall(function()
			fireproximityprompt(prompt)
		end)
	end

	-- 2. Touch interest if executor exposes it
	if root and typeof(firetouchinterest) == "function" then
		pcall(function()
			firetouchinterest(root, part, 0)
			task.wait()
			firetouchinterest(root, part, 1)
		end)
	end

	-- 3. Local CFrame pull fallback for client-owned/unanchored pickups
	if root and part and not part.Anchored then
		pcall(function()
			local origCF = part.CFrame
			part.CFrame = root.CFrame
			task.wait(0.03)
			if part.Parent then
				part.CFrame = origCF
			end
		end)
	end
end

local busy = false
FrameButton.MouseButton1Click:Connect(function()
	if busy then return end
	busy = true
	FrameButton.Text = "Framing..."
	FrameButton.BackgroundColor3 = Color3.fromRGB(38, 92, 185)

	task.spawn(function()
		local bonds = collectBondsInMap()
		for _, entry in ipairs(bonds) do
			if entry.object and entry.object.Parent then
				tryClaimBond(entry)
			end
		end
		task.wait(0.15)
		local remaining = #collectBondsInMap()
		BondsLabel.Text = "Bonds in Map: " .. tostring(remaining)
		FrameButton.Text = "Frame"
		FrameButton.BackgroundColor3 = Color3.fromRGB(58, 128, 246)
		busy = false
	end)
end)

-- Live Clock & Bond Count Loop
local startClock = os.clock()
local lastScan = 0

RunService.RenderStepped:Connect(function()
	local elapsed = math.floor(os.clock() - startClock)
	local h = math.floor(elapsed / 3600)
	local m = math.floor((elapsed % 3600) / 60)
	local s = elapsed % 60
	TimeLabel.Text = string.format("Time: %02d:%02d:%02d", h, m, s)

	local now = os.clock()
	if now - lastScan >= 0.75 then
		lastScan = now
		local count = #collectBondsInMap()
		BondsLabel.Text = "Bonds in Map: " .. tostring(count)
	end
end)
