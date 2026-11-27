-- Roblox Client Lua UI & Feature Template (Delta / Executor Friendly)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Purana UI ho toh remove karein
if PlayerGui:FindFirstChild("CustomDarkHub") then
	PlayerGui.CustomDarkHub:Destroy()
end

-- ScreenGui Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomDarkHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Main Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 560, 0, 340)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -170)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(45, 50, 60)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Top Header
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 25, 30)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "DELTA HUB  |  " .. LocalPlayer.Name
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 248)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Close / Minimize Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(240, 90, 90)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui.Enabled = not ScreenGui.Enabled
end)

-- Left Sidebar (Tabs)
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 145, 1, -54)
Sidebar.Position = UDim2.new(0, 10, 0, 48)
Sidebar.BackgroundColor3 = Color3.fromRGB(20, 23, 28)
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.Parent = MainFrame

Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 6)
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.Parent = Sidebar

-- Right Content Container
local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -170, 1, -54)
ContentHolder.Position = UDim2.new(0, 162, 0, 48)
ContentHolder.BackgroundColor3 = Color3.fromRGB(20, 23, 28)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame

Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 10)

-- Helper: Create Tab & Page
local Pages = {}
local function CreateTab(tabName)
	local TabBtn = Instance.new("TextButton")
	TabBtn.Size = UDim2.new(1, 0, 0, 34)
	TabBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 39)
	TabBtn.Text = tabName
	TabBtn.TextColor3 = Color3.fromRGB(190, 198, 210)
	TabBtn.TextSize = 13
	TabBtn.Font = Enum.Font.GothamSemibold
	TabBtn.Parent = Sidebar
	Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 8)

	local Page = Instance.new("ScrollingFrame")
	Page.Name = tabName .. "Page"
	Page.Size = UDim2.new(1, 0, 1, 0)
	Page.BackgroundTransparency = 1
	Page.BorderSizePixel = 0
	Page.ScrollBarThickness = 3
	Page.Visible = false
	Page.Parent = ContentHolder

	local PageLayout = Instance.new("UIListLayout")
	PageLayout.Padding = UDim.new(0, 8)
	PageLayout.Parent = Page

	local PagePad = Instance.new("UIPadding")
	PagePad.PaddingTop = UDim.new(0, 10)
	PagePad.PaddingLeft = UDim.new(0, 10)
	PagePad.PaddingRight = UDim.new(0, 10)
	PagePad.Parent = Page

	Pages[tabName] = {Button = TabBtn, Frame = Page}

	TabBtn.MouseButton1Click:Connect(function()
		for _, data in pairs(Pages) do
			data.Frame.Visible = false
			data.Button.BackgroundColor3 = Color3.fromRGB(28, 32, 39)
			data.Button.TextColor3 = Color3.fromRGB(190, 198, 210)
		end
		Page.Visible = true
		TabBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 240)
		TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	end)

	return Page
end

-- Helper: Create Toggle Switch
local function CreateToggle(parent, titleText, descText, defaultState, callback)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, 0, 0, 48)
	Row.BackgroundColor3 = Color3.fromRGB(27, 31, 38)
	Row.BorderSizePixel = 0
	Row.Parent = parent
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -70, 0, 20)
	Title.Position = UDim2.new(0, 10, 0, 5)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.TextColor3 = Color3.fromRGB(235, 240, 248)
	Title.TextSize = 13
	Title.Font = Enum.Font.GothamBold
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Row

	local Desc = Instance.new("TextLabel")
	Desc.Size = UDim2.new(1, -70, 0, 16)
	Desc.Position = UDim2.new(0, 10, 0, 25)
	Desc.BackgroundTransparency = 1
	Desc.Text = descText
	Desc.TextColor3 = Color3.fromRGB(145, 155, 170)
	Desc.TextSize = 11
	Desc.Font = Enum.Font.Gotham
	Desc.TextXAlignment = Enum.TextXAlignment.Left
	Desc.Parent = Row

	local SwitchBg = Instance.new("TextButton")
	SwitchBg.Size = UDim2.new(0, 44, 0, 22)
	SwitchBg.Position = UDim2.new(1, -54, 0.5, -11)
	SwitchBg.BackgroundColor3 = defaultState and Color3.fromRGB(45, 190, 110) or Color3.fromRGB(55, 60, 70)
	SwitchBg.Text = ""
	SwitchBg.Parent = Row
	Instance.new("UICorner", SwitchBg).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0, 18, 0, 18)
	Knob.Position = defaultState and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Knob.Parent = SwitchBg
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local state = defaultState or false
	SwitchBg.MouseButton1Click:Connect(function()
		state = not state
		TweenService:Create(SwitchBg, TweenInfo.new(0.15), {
			BackgroundColor3 = state and Color3.fromRGB(45, 190, 110) or Color3.fromRGB(55, 60, 70)
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.15), {
			Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
		}):Play()
		if callback then
			callback(state)
		end
	end)
end

-- Tabs banana (Screenshot ke hisaab se)
local HomePage = CreateTab("Home")
local MovementPage = CreateTab("Movement")
local VisualPage = CreateTab("Visual")
local DefensePage = CreateTab("Defense")
local MiscPage = CreateTab("Misc")

-- Default active tab
HomePage.Visible = true
Pages["Home"].Button.BackgroundColor3 = Color3.fromRGB(60, 120, 240)
Pages["Home"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)

-- ================= FEATURES LOGIC =================

-- 1. Speed Boost
local speedEnabled = false
local targetSpeed = 36
CreateToggle(MovementPage, "Speed Boost", "Increase character walk speed", false, function(val)
	speedEnabled = val
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and not val then
		hum.WalkSpeed = 16
	end
end)

RunService.RenderStepped:Connect(function()
	if speedEnabled then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = targetSpeed
		end
	end
end)

-- 2. NoClip
local noclipEnabled = false
CreateToggle(MovementPage, "NoClip", "Walk through walls locally", false, function(val)
	noclipEnabled = val
end)

RunService.Stepped:Connect(function()
	if noclipEnabled and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

-- 3. Player Highlight (ESP)
local espEnabled = false
local function applyHighlight(plr)
	if plr == LocalPlayer or not plr.Character then return end
	local existing = plr.Character:FindFirstChild("HubHighlight")
	if espEnabled then
		if not existing then
			local hl = Instance.new("Highlight")
			hl.Name = "HubHighlight"
			hl.FillColor = Color3.fromRGB(80, 150, 255)
			hl.OutlineColor = Color3.fromRGB(255, 255, 255)
			hl.FillTransparency = 0.5
			hl.Parent = plr.Character
		end
	elseif existing then
		existing:Destroy()
	end
end

CreateToggle(VisualPage, "Player ESP", "Highlight other players through walls", false, function(val)
	espEnabled = val
	for _, plr in ipairs(Players:GetPlayers()) do
		applyHighlight(plr)
	end
end)

-- 4. Anti-AFK
local antiAfkConn = nil
CreateToggle(DefensePage, "Anti-AFK", "Prevent idle disconnect", false, function(val)
	if val then
		antiAfkConn = LocalPlayer.Idled:Connect(function()
			local VirtualUser = game:GetService("VirtualUser")
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	elseif antiAfkConn then
		antiAfkConn:Disconnect()
		antiAfkConn = nil
	end
end)
