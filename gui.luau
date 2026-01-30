-- Roblox Cheat GUI with Draggable Bar
-- Created by: Rozix
-- Version: 1.0

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Load cheat logic module
local CheatLogic = require(script.Parent.main)

-- Main GUI Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RozixCheatGUI"
screenGui.Parent = playerGui
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ResetOnSpawn = false

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Parent = screenGui
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
mainFrame.Size = UDim2.new(0, 400, 0, 300)
mainFrame.ClipsDescendants = true

-- Add corner rounding
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

-- Draggable Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Parent = mainFrame
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
titleBar.BorderSizePixel = 0
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.Size = UDim2.new(1, 0, 0, 40)

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

-- Title Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Parent = titleBar
titleLabel.BackgroundTransparency = 1
titleLabel.BorderSizePixel = 0
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "Rozix Cheat GUI"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Parent = titleBar
closeButton.BackgroundTransparency = 1
closeButton.BorderSizePixel = 0
closeButton.Position = UDim2.new(1, -30, 0, 10)
closeButton.Size = UDim2.new(0, 20, 0, 20)
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "×"
closeButton.TextColor3 = Color3.fromRGB(255, 100, 100)
closeButton.TextSize = 18

-- Minimize Button
local minimizeButton = Instance.new("TextButton")
minimizeButton.Name = "MinimizeButton"
minimizeButton.Parent = titleBar
minimizeButton.BackgroundTransparency = 1
minimizeButton.BorderSizePixel = 0
minimizeButton.Position = UDim2.new(1, -55, 0, 10)
minimizeButton.Size = UDim2.new(0, 20, 0, 20)
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Text = "−"
minimizeButton.TextColor3 = Color3.fromRGB(255, 200, 100)
minimizeButton.TextSize = 18

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Parent = mainFrame
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.Position = UDim2.new(0, 10, 0, 50)
contentFrame.Size = UDim2.new(1, -20, 1, -60)

-- Tab Buttons Container
local tabButtonsFrame = Instance.new("Frame")
tabButtonsFrame.Name = "TabButtonsFrame"
tabButtonsFrame.Parent = contentFrame
tabButtonsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
tabButtonsFrame.BorderSizePixel = 0
tabButtonsFrame.Position = UDim2.new(0, 0, 0, 0)
tabButtonsFrame.Size = UDim2.new(1, 0, 0, 40)

local tabButtonsCorner = Instance.new("UICorner")
tabButtonsCorner.CornerRadius = UDim.new(0, 4)
tabButtonsCorner.Parent = tabButtonsFrame

-- Tab Content Frame
local tabContentFrame = Instance.new("Frame")
tabContentFrame.Name = "TabContentFrame"
tabContentFrame.Parent = contentFrame
tabContentFrame.BackgroundTransparency = 1
tabContentFrame.BorderSizePixel = 0
tabContentFrame.Position = UDim2.new(0, 0, 0, 50)
tabContentFrame.Size = UDim2.new(1, 0, 1, -50)

-- Draggable functionality
local isDragging = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		isDragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				isDragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- Tab system
local tabs = {}
local currentTab = nil

function createTab(name, icon)
	local tabButton = Instance.new("TextButton")
	tabButton.Name = name .. "Tab"
	tabButton.Parent = tabButtonsFrame
	tabButton.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
	tabButton.BorderSizePixel = 0
	tabButton.Position = UDim2.new(0, #tabs * 105, 0, 5)
	tabButton.Size = UDim2.new(0, 100, 0, 30)
	tabButton.Font = Enum.Font.Gotham
	tabButton.Text = icon and (icon .. " " .. name) or name
	tabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
	tabButton.TextSize = 12

	local tabButtonCorner = Instance.new("UICorner")
	tabButtonCorner.CornerRadius = UDim.new(0, 4)
	tabButtonCorner.Parent = tabButton

	local tabContent = Instance.new("ScrollingFrame")
	tabContent.Name = name .. "Content"
	tabContent.Parent = tabContentFrame
	tabContent.BackgroundTransparency = 1
	tabContent.BorderSizePixel = 0
	tabContent.Position = UDim2.new(0, 0, 0, 0)
	tabContent.Size = UDim2.new(1, 0, 1, 0)
	tabContent.ScrollBarThickness = 6
	tabContent.Visible = false
	tabContent.CanvasSize = UDim2.new(0, 0, 0, 0)

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.Parent = tabContent
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 5)

	tabs[name] = {
		button = tabButton,
		content = tabContent
	}

	tabButton.MouseEnter:Connect(function()
		if currentTab ~= name then
			TweenService:Create(tabButton, TweenInfo.new(0.2), {
				BackgroundColor3 = Color3.fromRGB(50, 50, 70)
			}):Play()
		end
	end)

	tabButton.MouseLeave:Connect(function()
		if currentTab ~= name then
			TweenService:Create(tabButton, TweenInfo.new(0.2), {
				BackgroundColor3 = Color3.fromRGB(40, 40, 55)
			}):Play()
		end
	end)

	tabButton.MouseButton1Click:Connect(function()
		switchTab(name)
	end)

	return tabContent
end

function switchTab(tabName)
	if currentTab == tabName then return end

	-- Hide current tab
	if currentTab and tabs[currentTab] then
		tabs[currentTab].content.Visible = false
		TweenService:Create(tabs[currentTab].button, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(40, 40, 55),
			TextColor3 = Color3.fromRGB(200, 200, 200)
		}):Play()
	end

	-- Show new tab
	if tabs[tabName] then
		tabs[tabName].content.Visible = true
		TweenService:Create(tabs[tabName].button, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(60, 60, 80),
			TextColor3 = Color3.fromRGB(255, 255, 255)
		}):Play()
		currentTab = tabName
	end
end

-- Utility functions for creating GUI elements
function createToggle(parent, text, defaultState, callback)
	local toggleFrame = Instance.new("Frame")
	toggleFrame.Name = "Toggle_" .. text
	toggleFrame.Parent = parent
	toggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	toggleFrame.BorderSizePixel = 0
	toggleFrame.Size = UDim2.new(1, 0, 0, 30)

	local toggleCorner = Instance.new("UICorner")
	toggleCorner.CornerRadius = UDim.new(0, 4)
	toggleCorner.Parent = toggleFrame

	local toggleLabel = Instance.new("TextLabel")
	toggleLabel.Name = "Label"
	toggleLabel.Parent = toggleFrame
	toggleLabel.BackgroundTransparency = 1
	toggleLabel.BorderSizePixel = 0
	toggleLabel.Position = UDim2.new(0, 10, 0, 0)
	toggleLabel.Size = UDim2.new(1, -60, 1, 0)
	toggleLabel.Font = Enum.Font.Gotham
	toggleLabel.Text = text
	toggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleLabel.TextSize = 12
	toggleLabel.TextXAlignment = Enum.TextXAlignment.Left

	local toggleButton = Instance.new("TextButton")
	toggleButton.Name = "Button"
	toggleButton.Parent = toggleFrame
	toggleButton.BackgroundColor3 = defaultState and Color3.fromRGB(100, 200, 100) or Color3.fromRGB(200, 100, 100)
	toggleButton.BorderSizePixel = 0
	toggleButton.Position = UDim2.new(1, -50, 0, 5)
	toggleButton.Size = UDim2.new(0, 40, 0, 20)
	toggleButton.Font = Enum.Font.Gotham
	toggleButton.Text = defaultState and "ON" or "OFF"
	toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleButton.TextSize = 10

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 10)
	buttonCorner.Parent = toggleButton

	local state = defaultState

	toggleButton.MouseButton1Click:Connect(function()
		state = not state
		toggleButton.BackgroundColor3 = state and Color3.fromRGB(100, 200, 100) or Color3.fromRGB(200, 100, 100)
		toggleButton.Text = state and "ON" or "OFF"
		if callback then
			callback(state)
		end
	end)

	return toggleFrame, state
end

function createButton(parent, text, callback)
	local buttonFrame = Instance.new("TextButton")
	buttonFrame.Name = "Button_" .. text
	buttonFrame.Parent = parent
	buttonFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
	buttonFrame.BorderSizePixel = 0
	buttonFrame.Size = UDim2.new(1, 0, 0, 30)
	buttonFrame.Font = Enum.Font.Gotham
	buttonFrame.Text = text
	buttonFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
	buttonFrame.TextSize = 12

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 4)
	buttonCorner.Parent = buttonFrame

	buttonFrame.MouseEnter:Connect(function()
		TweenService:Create(buttonFrame, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(70, 70, 90)
		}):Play()
	end)

	buttonFrame.MouseLeave:Connect(function()
		TweenService:Create(buttonFrame, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(50, 50, 70)
		}):Play()
	end)

	buttonFrame.MouseButton1Click:Connect(function()
		if callback then
			callback()
		end
	end)

	return buttonFrame
end

function createLabel(parent, text)
	local label = Instance.new("TextLabel")
	label.Name = "Label_" .. text
	label.Parent = parent
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.new(1, 0, 0, 20)
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = Color3.fromRGB(200, 200, 200)
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left

	return label
end

function createSlider(parent, text, min, max, default, callback)
	local sliderFrame = Instance.new("Frame")
	sliderFrame.Name = "Slider_" .. text
	sliderFrame.Parent = parent
	sliderFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	sliderFrame.BorderSizePixel = 0
	sliderFrame.Size = UDim2.new(1, 0, 0, 50)

	local sliderCorner = Instance.new("UICorner")
	sliderCorner.CornerRadius = UDim.new(0, 4)
	sliderCorner.Parent = sliderFrame

	local sliderLabel = Instance.new("TextLabel")
	sliderLabel.Name = "Label"
	sliderLabel.Parent = sliderFrame
	sliderLabel.BackgroundTransparency = 1
	sliderLabel.BorderSizePixel = 0
	sliderLabel.Position = UDim2.new(0, 10, 0, 5)
	sliderLabel.Size = UDim2.new(1, -20, 0, 15)
	sliderLabel.Font = Enum.Font.Gotham
	sliderLabel.Text = text .. ": " .. default
	sliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	sliderLabel.TextSize = 12
	sliderLabel.TextXAlignment = Enum.TextXAlignment.Left

	local sliderBar = Instance.new("Frame")
	sliderBar.Name = "Bar"
	sliderBar.Parent = sliderFrame
	sliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	sliderBar.BorderSizePixel = 0
	sliderBar.Position = UDim2.new(0, 10, 0, 25)
	sliderBar.Size = UDim2.new(1, -20, 0, 10)

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 5)
	barCorner.Parent = sliderBar

	local sliderFill = Instance.new("Frame")
	sliderFill.Name = "Fill"
	sliderFill.Parent = sliderBar
	sliderFill.BackgroundColor3 = Color3.fromRGB(100, 150, 200)
	sliderFill.BorderSizePixel = 0
	sliderFill.Position = UDim2.new(0, 0, 0, 0)
	sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 5)
	fillCorner.Parent = sliderFill

	local sliderButton = Instance.new("TextButton")
	sliderButton.Name = "Button"
	sliderButton.Parent = sliderBar
	sliderButton.BackgroundTransparency = 1
	sliderButton.BorderSizePixel = 0
	sliderButton.Position = UDim2.new((default - min) / (max - min), -10, 0, -5)
	sliderButton.Size = UDim2.new(0, 20, 0, 20)
	sliderButton.Font = Enum.Font.Gotham
	sliderButton.Text = ""
	sliderButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	sliderButton.TextSize = 10

	local value = default
	local isDraggingSlider = false

	sliderButton.MouseButton1Down:Connect(function()
		isDraggingSlider = true
	end)

	UserInputService.InputChanged:Connect(function(input)
		if isDraggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
			local relativeX = input.Position.X - sliderBar.AbsolutePosition.X
			local percentage = math.clamp(relativeX / sliderBar.AbsoluteSize.X, 0, 1)
			value = min + (max - min) * percentage
			
			sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
			sliderButton.Position = UDim2.new(percentage, -10, 0, -5)
			sliderLabel.Text = text .. ": " .. math.floor(value)
			
			if callback then
				callback(value)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			isDraggingSlider = false
		end
	end)

	return sliderFrame, value
end

-- Close button functionality
closeButton.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

-- Minimize button functionality
local isMinimized = false
local originalSize = mainFrame.Size

minimizeButton.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		TweenService:Create(mainFrame, TweenInfo.new(0.3), {
			Size = UDim2.new(0, 400, 0, 40)
		}):Play()
		minimizeButton.Text = "+"
		contentFrame.Visible = false
	else
		TweenService:Create(mainFrame, TweenInfo.new(0.3), {
			Size = originalSize
		}):Play()
		minimizeButton.Text = "−"
		contentFrame.Visible = true
	end
end)

-- Create example tabs
local playerTab = createTab("Player", "👤")
local visualTab = createTab("Visual", "👁️")
local combatTab = createTab("Combat", "⚔️")
local miscTab = createTab("Misc", "⚙️")

-- Add example content to Player tab
createLabel(playerTab, "Player Options")
local flyToggle = createToggle(playerTab, "Fly", false, function(state)
	if state then
		-- Fly logic here
		print("Fly enabled")
	else
		-- Disable fly logic here
		print("Fly disabled")
	end
end)

local speedSlider = createSlider(playerTab, "Walk Speed", 16, 100, 16, function(value)
	if player.Character and player.Character:FindFirstChild("Humanoid") then
		player.Character.Humanoid.WalkSpeed = value
	end
end)

local jumpSlider = createSlider(playerTab, "Jump Power", 50, 200, 50, function(value)
	if player.Character and player.Character:FindFirstChild("Humanoid") then
		player.Character.Humanoid.JumpPower = value
	end
end)

-- Add example content to Visual tab
createLabel(visualTab, "Visual Options")
local espToggle = createToggle(visualTab, "ESP", false, function(state)
	CheatLogic.CheatState.ESP.Enabled = state
	if state then
		CheatLogic.StartESP()
		print("ESP enabled")
	else
		CheatLogic.StopESP()
		print("ESP disabled")
	end
end)

local boxEspToggle = createToggle(visualTab, "Box ESP", CheatLogic.CheatState.ESP.BoxESP, function(state)
	CheatLogic.CheatState.ESP.BoxESP = state
end)

local skeletonEspToggle = createToggle(visualTab, "Skeleton ESP", CheatLogic.CheatState.ESP.SkeletonESP, function(state)
	CheatLogic.CheatState.ESP.SkeletonESP = state
end)

local nametagsToggle = createToggle(visualTab, "Nametags", false, function(state)
	CheatLogic.CheatState.Nametags.Enabled = state
	if state then
		CheatLogic.StartNametags()
		print("Nametags enabled")
	else
		CheatLogic.StopNametags()
		print("Nametags disabled")
	end
end)

-- Add example content to Combat tab
createLabel(combatTab, "Combat Options")
local aimbotToggle = createToggle(combatTab, "Aimbot", false, function(state)
	CheatLogic.CheatState.Aimbot.Enabled = state
	if state then
		CheatLogic.StartAimbot()
		print("Aimbot enabled")
	else
		CheatLogic.StopAimbot()
		print("Aimbot disabled")
	end
end)

local fovSlider = createSlider(combatTab, "Aimbot FOV", 30, 180, CheatLogic.CheatState.Aimbot.FOV, function(value)
	CheatLogic.CheatState.Aimbot.FOV = value
end)

local smoothnessSlider = createSlider(combatTab, "Smoothness", 0.01, 1, CheatLogic.CheatState.Aimbot.Smoothness, function(value)
	CheatLogic.CheatState.Aimbot.Smoothness = value
end)

local teamCheckToggle = createToggle(combatTab, "Team Check", CheatLogic.CheatState.Aimbot.TeamCheck, function(state)
	CheatLogic.CheatState.Aimbot.TeamCheck = state
	CheatLogic.CheatState.ESP.TeamCheck = state
	CheatLogic.CheatState.Nametags.TeamCheck = state
end)

local visibleCheckToggle = createToggle(combatTab, "Visible Check", CheatLogic.CheatState.Aimbot.VisibleCheck, function(state)
	CheatLogic.CheatState.Aimbot.VisibleCheck = state
end)

-- Add example content to Misc tab
createLabel(miscTab, "Miscellaneous Options")
local noclipToggle = createToggle(miscTab, "Noclip", false, function(state)
	if state then
		print("Noclip enabled")
	else
		print("Noclip disabled")
	end
end)

createButton(miscTab, "Destroy GUI", function()
	screenGui:Destroy()
end)

-- Auto-select first tab
switchTab("Player")

-- Update canvas sizes
for _, tab in pairs(tabs) do
	local content = tab.content
	content.CanvasSize = UDim2.new(0, 0, 0, content.UIListLayout.AbsoluteContentSize.Y + 10)
end

print("Rozix Cheat GUI loaded successfully!")