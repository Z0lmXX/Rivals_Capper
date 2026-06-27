-- Services
local Players = game:GetService("Players")
local TweetService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Core ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CapperMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999999
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 600, 0, 380)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "Capper"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = TopBar

-- LEFT SIDE VERTICAL TAB CONTAINER
local TabContainer = Instance.new("Frame")
TabContainer.Name = "TabContainer"
TabContainer.Size = UDim2.new(0, 130, 1, -40)
TabContainer.Position = UDim2.new(0, 0, 0, 40)
TabContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.FillDirection = Enum.FillDirection.Vertical
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Padding = UDim.new(0, 8)
TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
TabListLayout.Parent = TabContainer

local TabPadding = Instance.new("UIPadding")
TabPadding.PaddingTop = UDim.new(0, 15)
TabPadding.Parent = TabContainer

-- Container for all Pages
local PageContainer = Instance.new("Frame")
PageContainer.Name = "PageContainer"
PageContainer.Size = UDim2.new(1, -150, 1, -60)
PageContainer.Position = UDim2.new(0, 140, 0, 50)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

-- Global State Configuration
local Config = {
	Aimbot = false,
	AimPart = "Head",
	FOV = 350,
	ShowFOV = false,
	Triggerbot = false,
	ESP = false,
	
	Fly = false,
	FlySpeed = 150,
	Speed = false,
	SpeedValue = 16,
	Jump = false,
	JumpValue = 50,
	
	Fling = false,
	MenuVisible = true,
	SelectedPlayer = "None",
	
	Binds = {
		Aimbot = Enum.KeyCode.E,      
		Triggerbot = Enum.KeyCode.Z,
		ESP = Enum.KeyCode.H,         
		Fly = Enum.KeyCode.F,
		Speed = Enum.KeyCode.V,
		Jump = Enum.KeyCode.G,
		Fling = Enum.KeyCode.X,
		Teleport = Enum.KeyCode.LeftAlt, -- Changed default from RightAlt to RightShift for safety
		MenuToggle = Enum.KeyCode.LeftControl
	}
}

-- Safe Drawing Environment Check for FOV Circle Frame
local FOVCircle = nil
pcall(function()
	FOVCircle = Drawing.new("Circle")
	FOVCircle.Color = Color3.fromRGB(255, 130, 0)
	FOVCircle.Thickness = 1
	FOVCircle.NumSides = 64
	FOVCircle.Filled = false
	FOVCircle.Visible = false
end)

local Pages = {}
local TabButtons = {}

-- UI Helper Creator Functions
local function CreatePage(name, order)
	local Page = Instance.new("ScrollingFrame")
	Page.Name = name .. "Page"
	Page.Size = UDim2.new(1, 0, 1, 0)
	Page.BackgroundTransparency = 1
	Page.CanvasSize = UDim2.new(0, 0, 0, 400)
	Page.ScrollBarThickness = 4
	Page.Visible = false
	Page.Parent = PageContainer

	local PageLayout = Instance.new("UIListLayout")
	PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	PageLayout.Padding = UDim.new(0, 12)
	PageLayout.Parent = Page

	local TabBtn = Instance.new("TextButton")
	TabBtn.Name = name .. "Tab"
	TabBtn.Size = UDim2.new(0, 110, 0, 32)
	TabBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	TabBtn.Text = name:upper()
	TabBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
	TabBtn.Font = Enum.Font.GothamSemibold
	TabBtn.TextSize = 11
	TabBtn.LayoutOrder = order
	TabBtn.Parent = TabContainer
	
	local BtnCorner = Instance.new("UICorner")
	BtnCorner.CornerRadius = UDim.new(0, 5)
	BtnCorner.Parent = TabBtn

	TabBtn.MouseButton1Click:Connect(function()
		for _, p in pairs(Pages) do p.Visible = false end
		for _, b in pairs(TabButtons) do b.TextColor3 = Color3.fromRGB(180, 180, 180) b.BackgroundColor3 = Color3.fromRGB(45, 45, 45) end
		Page.Visible = true
		TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		TabBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
	end)

	Pages[name] = Page
	TabButtons[name] = TabBtn
	return Page
end

local function CreateSwitch(parent, text, configKey, layoutOrder, callback)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 35)
	Frame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	Frame.LayoutOrder = layoutOrder or 0
	Frame.Parent = parent
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.4, 0, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(230, 230, 230)
	Label.Font = Enum.Font.Gotham
	Label.TextSize = 13
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Size = UDim2.new(0, 45, 0, 22)
	ToggleBtn.Position = UDim2.new(0.9, -115, 0.5, -11)
	ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	ToggleBtn.Text = ""
	ToggleBtn.Parent = Frame
	Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

	local Indicator = Instance.new("Frame")
	Indicator.Size = UDim2.new(0, 16, 0, 16)
	Indicator.Position = UDim2.new(0, 3, 0.5, -8)
	Indicator.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	Indicator.Parent = ToggleBtn
	Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)

	local BindBtn = Instance.new("TextButton")
	BindBtn.Size = UDim2.new(0, 70, 0, 22)
	BindBtn.Position = UDim2.new(0.9, -60, 0.5, -11)
	BindBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	BindBtn.Font = Enum.Font.Gotham
	BindBtn.TextSize = 11
	BindBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
	BindBtn.Text = Config.Binds[configKey] and Config.Binds[configKey].Name or "NONE"
	BindBtn.Parent = Frame
	Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 4)

	if not Config.Binds[configKey] then
		BindBtn.Visible = false
	end

	local function toggle(state)
		if state == nil then state = not Config[configKey] end
		Config[configKey] = state
		local targetPos = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		local targetColor = state and Color3.fromRGB(70, 130, 180) or Color3.fromRGB(50, 50, 50)
		
		TweetService:Create(Indicator, TweenInfo.new(0.15), {Position = targetPos}):Play()
		TweetService:Create(ToggleBtn, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
		
		if callback then callback(state) end
	end

	ToggleBtn.MouseButton1Click:Connect(function() toggle() end)

	local listening = false
	BindBtn.MouseButton1Click:Connect(function()
		listening = true
		BindBtn.Text = "..."
		BindBtn.TextColor3 = Color3.fromRGB(255, 150, 0)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			Config.Binds[configKey] = input.KeyCode
			BindBtn.Text = input.KeyCode.Name
			BindBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
			listening = false
		elseif not listening and Config.Binds[configKey] and input.KeyCode == Config.Binds[configKey] then
			toggle()
		end
	end)
end

local function CreateStandaloneBind(parent, text, configKey, layoutOrder)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 35)
	Frame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	Frame.LayoutOrder = layoutOrder or 0
	Frame.Parent = parent
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.5, 0, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(230, 230, 230)
	Label.Font = Enum.Font.Gotham
	Label.TextSize = 13
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local BindBtn = Instance.new("TextButton")
	BindBtn.Size = UDim2.new(0, 100, 0, 22)
	BindBtn.Position = UDim2.new(1, -110, 0.5, -11)
	BindBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	BindBtn.Font = Enum.Font.GothamSemibold
	BindBtn.TextSize = 12
	BindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	BindBtn.Text = Config.Binds[configKey] and Config.Binds[configKey].Name or "NONE"
	BindBtn.Parent = Frame
	Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 4)

	local listening = false
	BindBtn.MouseButton1Click:Connect(function()
		listening = true
		BindBtn.Text = "..."
		BindBtn.TextColor3 = Color3.fromRGB(255, 150, 0)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			Config.Binds[configKey] = input.KeyCode
			BindBtn.Text = input.KeyCode.Name
			BindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			listening = false
		end
	end)
end

local function CreateSelector(parent, text, options, configKey, layoutOrder)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 40)
	Frame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	Frame.LayoutOrder = layoutOrder or 0
	Frame.Parent = parent
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.5, 0, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(230, 230, 230)
	Label.Font = Enum.Font.Gotham
	Label.TextSize = 13
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local SelectorBtn = Instance.new("TextButton")
	SelectorBtn.Size = UDim2.new(0, 120, 0, 26)
	SelectorBtn.Position = UDim2.new(1, -130, 0.5, -13)
	SelectorBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	SelectorBtn.Font = Enum.Font.GothamSemibold
	SelectorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	SelectorBtn.TextSize = 12
	SelectorBtn.Text = Config[configKey]
	SelectorBtn.Parent = Frame
	Instance.new("UICorner", SelectorBtn).CornerRadius = UDim.new(0, 4)

	local currentIdx = 1
	SelectorBtn.MouseButton1Click:Connect(function()
		currentIdx = currentIdx % #options + 1
		Config[configKey] = options[currentIdx]
		SelectorBtn.Text = options[currentIdx]
	end)
end

local function CreateSlider(parent, text, min, max, configKey, layoutOrder, callback)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 50)
	Frame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	Frame.LayoutOrder = layoutOrder or 0
	Frame.Parent = parent
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.5, 0, 0, 25)
	Label.Position = UDim2.new(0, 10, 0, 2)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(230, 230, 230)
	Label.Font = Enum.Font.Gotham
	Label.TextSize = 13
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local ValueLabel = Instance.new("TextLabel")
	ValueLabel.Size = UDim2.new(0, 50, 0, 25)
	ValueLabel.Position = UDim2.new(1, -60, 0, 2)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.Text = tostring(Config[configKey])
	ValueLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	ValueLabel.Font = Enum.Font.Gotham
	ValueLabel.TextSize = 12
	ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
	ValueLabel.Parent = Frame

	local SliderTrack = Instance.new("TextButton")
	SliderTrack.Size = UDim2.new(1, -20, 0, 6)
	SliderTrack.Position = UDim2.new(0, 10, 0, 32)
	SliderTrack.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	SliderTrack.Text = ""
	SliderTrack.AutoButtonColor = false
	SliderTrack.Parent = Frame
	Instance.new("UICorner", SliderTrack).CornerRadius = UDim.new(1, 0)

	local SliderFill = Instance.new("Frame")
	SliderFill.Size = UDim2.new((Config[configKey] - min) / (max - min), 0, 1, 0)
	SliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
	SliderFill.BorderSizePixel = 0
	SliderFill.Parent = SliderTrack
	Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

	local function updateSlider(input)
		local relativeX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
		local value = math.floor(min + (relativeX * (max - min)))
		Config[configKey] = value
		ValueLabel.Text = tostring(value)
		SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
		if callback then callback(value) end
	end

	local holding = false
	SliderTrack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = true
			updateSlider(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if holding and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateSlider(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = false
		end
	end)
end

-- ==========================================
-- POPULATING TABS (Vertical Layout)
-- ==========================================

-- 1. Aimbot Tab
local AimbotPage = CreatePage("aimbot", 1)
CreateSwitch(AimbotPage, "Master Aimbot Module", "Aimbot", 1)
CreateSelector(AimbotPage, "Target Bone Structure", {"Head", "HumanoidRootPart", "Torso"}, "AimPart", 2)
CreateSlider(AimbotPage, "Field of View Scale", 1, 1000, "FOV", 3)
CreateSwitch(AimbotPage, "Show FOV Circle", "ShowFOV", 4)

-- 2. Triggerbot Tab
local TriggerPage = CreatePage("trigger bot", 2)
CreateSwitch(TriggerPage, "Enable Triggerbot", "Triggerbot", 1)

-- 3. ESP Tab
local ESPPage = CreatePage("esp", 3)
CreateSwitch(ESPPage, "Enable Master Orange Chams", "ESP", 1)

-- 4. Fling Tab
local FlingPage = CreatePage("fling", 4)
local GameStorage = game:GetService("ReplicatedStorage")
if not GameStorage:FindFirstChild("juisdfj0i32i0eidsuf0iok") then
	local block = Instance.new("Decal")
	block.Name = "juisdfj0i32i0eidsuf0iok"
	block.Parent = GameStorage
end
CreateSwitch(FlingPage, "Enable Touch To Fling", "Fling", 1)

-- 5. Teleportation Tab
local TeleportPage = CreatePage("teleportation", 5)

local function ExecuteTeleportation()
	if Config.SelectedPlayer ~= "None" then
		local targetPlayer = Players:FindFirstChild(Config.SelectedPlayer)
		if targetPlayer and targetPlayer.Character then
			local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
			local myCharacter = LocalPlayer.Character
			local myHRP = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
			
			if targetHRP and myHRP then
				myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 2)
			end
		end
	end
end

local DropdownFrame = Instance.new("Frame")
DropdownFrame.Size = UDim2.new(1, 0, 0, 40)
DropdownFrame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
DropdownFrame.LayoutOrder = 1
DropdownFrame.ZIndex = 10 -- Forced base setup layer to keep alignment clean
DropdownFrame.Parent = TeleportPage
Instance.new("UICorner", DropdownFrame).CornerRadius = UDim.new(0, 5)

local DropdownLabel = Instance.new("TextLabel")
DropdownLabel.Size = UDim2.new(0.5, 0, 1, 0)
DropdownLabel.Position = UDim2.new(0, 10, 0, 0)
DropdownLabel.BackgroundTransparency = 1
DropdownLabel.Text = "Select Target Player"
DropdownLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
DropdownLabel.Font = Enum.Font.Gotham
DropdownLabel.TextSize = 13
DropdownLabel.TextXAlignment = Enum.TextXAlignment.Left
DropdownLabel.Parent = DropdownFrame

local DropdownBtn = Instance.new("TextButton")
DropdownBtn.Size = UDim2.new(0, 140, 0, 26)
DropdownBtn.Position = UDim2.new(1, -150, 0.5, -13)
DropdownBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
DropdownBtn.Font = Enum.Font.GothamSemibold
DropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DropdownBtn.TextSize = 12
DropdownBtn.Text = Config.SelectedPlayer
DropdownBtn.ZIndex = 11
DropdownBtn.Parent = DropdownFrame
Instance.new("UICorner", DropdownBtn).CornerRadius = UDim.new(0, 4)

local ScrollList = Instance.new("ScrollingFrame")
ScrollList.Size = UDim2.new(0, 140, 0, 150)
ScrollList.Position = UDim2.new(1, -150, 1, 5)
ScrollList.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
ScrollList.BorderSizePixel = 1
ScrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollList.ScrollBarThickness = 4
ScrollList.Visible = false
ScrollList.ZIndex = 100 -- High ZIndex priority so drop-down pop-out renders above other frames
ScrollList.Parent = DropdownFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.SortOrder = Enum.SortOrder.Name
ListLayout.Padding = UDim.new(0, 4)
ListLayout.Parent = ScrollList

local function UpdatePlayerListMenu()
	for _, child in pairs(ScrollList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	
	local count = 0
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			count = count + 1
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, 0, 0, 25)
			pBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
			pBtn.Font = Enum.Font.Gotham
			pBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			pBtn.TextSize = 12
			pBtn.Text = player.Name
			pBtn.ZIndex = 101
			pBtn.Parent = ScrollList
			
			pBtn.MouseButton1Click:Connect(function()
				Config.SelectedPlayer = player.Name
				DropdownBtn.Text = player.Name
				ScrollList.Visible = false
			end)
		end
	end
	ScrollList.CanvasSize = UDim2.new(0, 0, 0, count * 29)
end

DropdownBtn.MouseButton1Click:Connect(function()
	ScrollList.Visible = not ScrollList.Visible
	if ScrollList.Visible then UpdatePlayerListMenu() end
end)

local ActionFrame = Instance.new("Frame")
ActionFrame.Size = UDim2.new(1, 0, 0, 40)
ActionFrame.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
ActionFrame.LayoutOrder = 2
ActionFrame.Parent = TeleportPage
Instance.new("UICorner", ActionFrame).CornerRadius = UDim.new(0, 5)

local ActionLabel = Instance.new("TextLabel")
ActionLabel.Size = UDim2.new(0.4, 0, 1, 0)
ActionLabel.Position = UDim2.new(0, 10, 0, 0)
ActionLabel.BackgroundTransparency = 1
ActionLabel.Text = "Execute Teleport"
ActionLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
ActionLabel.Font = Enum.Font.Gotham
ActionLabel.TextSize = 13
ActionLabel.TextXAlignment = Enum.TextXAlignment.Left
ActionLabel.Parent = ActionFrame

local TeleportBtn = Instance.new("TextButton")
TeleportBtn.Size = UDim2.new(0, 85, 0, 24)
TeleportBtn.Position = UDim2.new(0.9, -155, 0.5, -12)
TeleportBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
TeleportBtn.Font = Enum.Font.GothamBold
TeleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportBtn.TextSize = 11
TeleportBtn.Text = "TELEPORT"
TeleportBtn.Parent = ActionFrame
Instance.new("UICorner", TeleportBtn).CornerRadius = UDim.new(0, 4)

TeleportBtn.MouseButton1Click:Connect(ExecuteTeleportation)

local BindBtn = Instance.new("TextButton")
BindBtn.Size = UDim2.new(0, 70, 0, 24)
BindBtn.Position = UDim2.new(0.9, -60, 0.5, -12)
BindBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
BindBtn.Font = Enum.Font.Gotham
BindBtn.TextSize = 11
BindBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
BindBtn.Text = Config.Binds.Teleport.Name
BindBtn.Parent = ActionFrame
Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 4)

local listenForTeleportKey = false
BindBtn.MouseButton1Click:Connect(function()
	listenForTeleportKey = true
	BindBtn.Text = "..."
	BindBtn.TextColor3 = Color3.fromRGB(255, 150, 0)
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if listenForTeleportKey and input.UserInputType == Enum.UserInputType.Keyboard then
		Config.Binds.Teleport = input.KeyCode
		BindBtn.Text = input.KeyCode.Name
		BindBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
		listenForTeleportKey = false
	elseif not listenForTeleportKey and input.KeyCode == Config.Binds.Teleport then
		ExecuteTeleportation()
	end
end)


-- 6. Universal Tab
local UniversalPage = CreatePage("universal", 6)
CreateSwitch(UniversalPage, "Toggle Flight Mode", "Fly", 1)
CreateSlider(UniversalPage, "Flight Velocity Speed", 1, 1000, "FlySpeed", 2)
CreateSwitch(UniversalPage, "Modify Walkspeed", "Speed", 3)
CreateSlider(UniversalPage, "Walkspeed Value", 1, 1000, "SpeedValue", 4)
CreateSwitch(UniversalPage, "Modify Jump Power", "Jump", 5)
CreateSlider(UniversalPage, "Jump Power Value", 1, 1000, "JumpValue", 6)
CreateStandaloneBind(UniversalPage, "Menu Visibility Keybind", "MenuToggle", 999)

-- Default focus to Aimbot page on launch
Pages["aimbot"].Visible = true
TabButtons["aimbot"].TextColor3 = Color3.fromRGB(255, 255, 255)
TabButtons["aimbot"].BackgroundColor3 = Color3.fromRGB(70, 130, 180)


-- ==========================================
-- FUNCTIONAL BACKEND IMPLEMENTATION LOOPS
-- ==========================================

local function GetClosestPlayerToMouse()
	local target = nil
	local maxDist = Config.FOV
	local mousePos = UserInputService:GetMouseLocation()

	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild(Config.AimPart) then
			local part = p.Character[Config.AimPart]
			local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
			
			if onScreen then
				local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
				if dist < maxDist then
					maxDist = dist
					target = p
				end
			end
		end
	end
	return target
end

local function GetCharacterFromTarget(target)
	if not target then return nil end
	local current = target
	while current and current ~= workspace do
		if current:FindFirstChildOfClass("Humanoid") then
			return current
		end
		current = current.Parent
	end
	return nil
end

RunService.RenderStepped:Connect(function()
	if Config.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local targetPlayer = GetClosestPlayerToMouse()
		if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild(Config.AimPart) then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPlayer.Character[Config.AimPart].Position)
		end
	end

	if Config.Triggerbot and Mouse.Target and not triggerCoolDown then
		local detectedChar = GetCharacterFromTarget(Mouse.Target)
		if detectedChar then
			local targetPlayer = Players:GetPlayerFromCharacter(detectedChar)
			if targetPlayer and targetPlayer ~= LocalPlayer then
				triggerCoolDown = true
				VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 1)
				task.wait(0.01)
				VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 1)
				task.wait(0.05)
				triggerCoolDown = false
			end
		end
	end

	if FOVCircle then
		if Config.ShowFOV and Config.MenuVisible then
			FOVCircle.Position = UserInputService:GetMouseLocation()
			FOVCircle.Radius = Config.FOV
			FOVCircle.Visible = true
		else
			FOVCircle.Visible = false
		end
	end
end)

local function ApplyOrangeChams(player)
	if player == LocalPlayer then return end

	local function setupChar(char)
		local existing = char:FindFirstChild("CapperESP")
		if existing then existing:Destroy() end

		local Highlight = Instance.new("Highlight")
		Highlight.Name = "CapperESP"
		Highlight.FillColor = Color3.fromRGB(255, 130, 0)
		Highlight.FillTransparency = 0.4
		Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		Highlight.OutlineTransparency = 0
		Highlight.Parent = char

		local updateConnection
		updateConnection = RunService.Heartbeat:Connect(function()
			if not char.Parent then
				updateConnection:Disconnect()
				return
			end
			Highlight.Enabled = Config.ESP
		end)
	end

	if player.Character then setupChar(player.Character) end
	player.CharacterAdded:Connect(setupChar)
end

for _, p in pairs(Players:GetPlayers()) do ApplyOrangeChams(p) end
Players.PlayerAdded:Connect(ApplyOrangeChams)


-- ==========================================
-- MENU INTERACTIVE UTILITIES
-- ==========================================

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Config.Binds.MenuToggle then
		Config.MenuVisible = not Config.MenuVisible
		MainFrame.Visible = Config.MenuVisible
	end
end)

local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

local BodyVelocity = nil
RunService.Heartbeat:Connect(function()
	local character = LocalPlayer.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then return end

	if Config.Speed then humanoid.WalkSpeed = Config.SpeedValue else humanoid.WalkSpeed = 16 end

	if Config.Jump then 
		humanoid.UseJumpPower = true 
		humanoid.JumpPower = Config.JumpValue 
	else 
		humanoid.JumpPower = 50 
	end

	if Config.Fly then
		if not BodyVelocity or BodyVelocity.Parent ~= rootPart then
			BodyVelocity = Instance.new("BodyVelocity")
			BodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			BodyVelocity.Parent = rootPart
		end
		
		local flyDir = Vector3.new(0, 0, 0)
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then flyDir = flyDir + Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then flyDir = flyDir - Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then flyDir = flyDir - Camera.CFrame.LookVector:Cross(Vector3.new(0,1,0)) end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then flyDir = flyDir + Camera.CFrame.LookVector:Cross(Vector3.new(0,1,0)) end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then flyDir = flyDir + Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then flyDir = flyDir - Vector3.new(0, 1, 0) end
		
		BodyVelocity.Velocity = flyDir.Unit * Config.FlySpeed
		if flyDir == Vector3.new(0,0,0) then BodyVelocity.Velocity = Vector3.new(0,0,0) end
	else
		if BodyVelocity then
			BodyVelocity:Destroy()
			BodyVelocity = nil
		end
	end
end)


-- ==========================================
-- STUDY INTEGRATED VIP TOUCH FLING ENGINE
-- ==========================================
task.spawn(function()
	local movel = 0.1
	while true do
		RunService.Heartbeat:Wait()
		
		if Config.Fling then
			local character = LocalPlayer.Character
			local hrp = character and character:FindFirstChild("HumanoidRootPart")

			if hrp then
				local vel = hrp.Velocity
				
				hrp.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
				RunService.RenderStepped:Wait()
				
				hrp.Velocity = vel
				RunService.Stepped:Wait()
				
				hrp.Velocity = vel + Vector3.new(0, movel, 0)
				movel = -movel
			end
		end
	end
end)