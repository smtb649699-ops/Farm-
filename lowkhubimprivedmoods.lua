-- LowkHub: Deobfuscated & Variable-Renamed Source
-- Assembled from 12 loader chunks and cleaned for readability.

if getgenv().ScriptExecuted then
	return
end

if type(identifyexecutor) == "function" then
	pcall(identifyexecutor)
end

getgenv().ScriptExecuted = true

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")

local isPremiumDisplay = true -- Premium-styled developer build; local display flag only.
local isFarmingActive = true

-- Super Fix Lag cleanup loop
task.spawn(function()
	local removableClasses = {
		"ParticleEmitter",
		"Trail",
		"Beam",
		"Fire",
		"Smoke",
		"Sparkles",
		"Explosion",
		"Sound",
	}

	local removableContainers = {
		Thrown = true,
		Preload = true,
		Built = true,
		Benchs = true,
		["Floor/Roads"] = true,
		GrassBottom = true,
		GrassTop = true,
		Stuff = true,
		Trash = true,
		Trees = true,
		Grass = true,
		Walls = true,
		Tunnel = true,
	}

	local function shouldRemove(instance)
		for _, className in ipairs(removableClasses) do
			if instance:IsA(className) then
				return true
			end
		end

		if (instance:IsA("Folder") or instance:IsA("Model")) and removableContainers[instance.Name] then
			return true
		end

		return false
	end

	local function handleDescendant(descendant)
		if shouldRemove(descendant) then
			task.defer(function()
				if descendant and descendant.Parent then
					descendant:Destroy()
				end
			end)
		end
	end

	workspace.DescendantAdded:Connect(handleDescendant)

	for _, descendant in ipairs(workspace:GetDescendants()) do
		handleDescendant(descendant)
	end

	print("[zkayreal] Super Fix Lag Activated!")
end)

local availableRegions = {
	"France",
	"Netherlands",
	"United States",
	"United Kingdom",
	"Australia",
	"Germany",
	"India",
	"Brazil",
	"Singapore",
	"Japan",
}

local themePalette = {
	Background = Color3.fromRGB(8, 8, 8),
	Panel = Color3.fromRGB(18, 18, 18),
	PanelAlt = Color3.fromRGB(28, 28, 28),
	Stroke = Color3.fromRGB(245, 245, 245),
	TextPrimary = Color3.fromRGB(240, 240, 245),
	TextDim = Color3.fromRGB(175, 175, 175),
	Amber = Color3.fromRGB(235, 235, 235),
	Teal = Color3.fromRGB(235, 235, 235),
	Rose = Color3.fromRGB(245, 245, 245),
	Lavender = Color3.fromRGB(235, 235, 235),
	FarmOn = Color3.fromRGB(235, 235, 235),
	FarmOff = Color3.fromRGB(200, 200, 200),
}

local settingsData, saveSettings
do
	local playerName = Players.LocalPlayer and Players.LocalPlayer.Name or "Unknown"
	local userSettingsFolder = "ZKAYHub/PublicFarm/" .. playerName
	local settingsFilePath = userSettingsFolder .. "/settings.json"

	local function ensureSettingsFolders()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			if not isfolder("ZKAYHub") then
				makefolder("ZKAYHub")
			end
			if not isfolder(userSettingsFolder) then
				makefolder(userSettingsFolder)
			end
		end
	end

	settingsData = table.clone({
		country = availableRegions[1],
		webhookUrl = "",
	})

	saveSettings = function()
		if type(writefile) ~= "function" then
			return
		end
		ensureSettingsFolders()
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, settingsData)
		if ok then
			writefile(settingsFilePath, encoded)
		else
			warn("[LowkHub] Failed to encode settings:", encoded)
		end
	end

	local function loadSettings()
		if type(isfile) ~= "function" or type(readfile) ~= "function" then
			return
		end
		ensureSettingsFolders()
		if not isfile(settingsFilePath) then
			return
		end

		local okRead, rawContent = pcall(readfile, settingsFilePath)
		if not okRead then
			warn("[LowkHub] Failed to read settings file:", rawContent)
			return
		end

		local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, rawContent)
		if not okDecode or type(decoded) ~= "table" then
			warn("[LowkHub] Failed to decode settings file, using defaults")
			return
		end

		for key, value in pairs(decoded) do
			settingsData[key] = value
		end
	end

	loadSettings()
end

getgenv().TimeFarmed = getgenv().TimeFarmed or 0
getgenv().session_start = getgenv().session_start or os.time()
getgenv().carriedKills = getgenv().carriedKills or 0
getgenv().emotes = getgenv().emotes or 0

-- UI helper functions
local function playTween(instance, properties, duration, easingStyle, easingDirection)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(
			duration,
			easingStyle or Enum.EasingStyle.Quint,
			easingDirection or Enum.EasingDirection.Out
		),
		properties
	)
	tween:Play()
	return tween
end

local function createUIGradient(parent, colorStart, colorEnd, rotation)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(colorStart, colorEnd)
	uiGradient.Rotation = rotation or 90
	uiGradient.Parent = parent
	return uiGradient
end

local function applyCornerRadius(parent, radius)
	Instance.new("UICorner", parent).CornerRadius = UDim.new(0, radius or 8)
end

local function createUIStroke(parent, color, thickness, transparency)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color or Color3.fromRGB(255, 255, 255)
	uiStroke.Thickness = thickness or 1
	uiStroke.Transparency = transparency or 0.85
	uiStroke.Parent = parent
	return uiStroke
end

-- Root GUI & Splash Screen
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LowkHubUI"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.IgnoreGuiInset = true
screenGui.Parent = game.CoreGui

local splashFrame = Instance.new("Frame")
splashFrame.Size = UDim2.new(0, 300, 0, 300)
splashFrame.Position = UDim2.new(0.5, -150, 0.5, -150)
splashFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
splashFrame.BackgroundTransparency = 1
splashFrame.BorderSizePixel = 0
splashFrame.ZIndex = 100
splashFrame.Parent = screenGui
applyCornerRadius(splashFrame, 20)

local splashImage = Instance.new("ImageLabel")
splashImage.Size = UDim2.new(0, 150, 0, 150)
splashImage.Position = UDim2.new(0.5, -75, 0.5, -100)
splashImage.BackgroundTransparency = 1
splashImage.Image = ""
splashImage.ImageTransparency = 1
splashImage.ZIndex = 101
splashImage.Parent = splashFrame
applyCornerRadius(splashImage, 20)

local splashMark = Instance.new("TextLabel")
splashMark.Name = "LHBrandMark"
splashMark.Size = UDim2.new(1, 0, 1, 0)
splashMark.BackgroundTransparency = 1
splashMark.Text = "LH"
splashMark.Font = Enum.Font.GothamBold
splashMark.TextSize = 62
splashMark.TextColor3 = Color3.fromRGB(255, 255, 255)
splashMark.ZIndex = 102
splashMark.Parent = splashImage
createUIGradient(splashMark, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)

local splashTitle = Instance.new("TextLabel")
splashTitle.Size = UDim2.new(0, 300, 0, 50)
splashTitle.Position = UDim2.new(0.5, -150, 0.5, 70)
splashTitle.BackgroundTransparency = 1
splashTitle.Text = "LowkHub"
splashTitle.Font = Enum.Font.GothamBold
splashTitle.TextSize = 28
splashTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
splashTitle.TextTransparency = 1
splashTitle.ZIndex = 101
splashTitle.Parent = splashFrame
createUIGradient(splashTitle, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)

local baseScaleRefWidth = 960
local baseScaleRefHeight = 560

-- Main Hub Window
local mainWindow = Instance.new("Frame")
mainWindow.Name = "Sigma"
mainWindow.Size = UDim2.new(0, 760, 0, 430)
mainWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
mainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
mainWindow.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
mainWindow.BackgroundTransparency = 0.5
mainWindow.BorderSizePixel = 0
mainWindow.Active = true
mainWindow.Draggable = true
mainWindow.ZIndex = 50
mainWindow.ClipsDescendants = true
mainWindow.Visible = false
mainWindow.Parent = screenGui
applyCornerRadius(mainWindow, 18)

-- Animated shimmer gradient on main window
do
	local shimmerGradient = Instance.new("UIGradient")
	shimmerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(8, 8, 8)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 16, 16)),
		ColorSequenceKeypoint.new(0.65, Color3.fromRGB(8, 8, 8)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
	})
	shimmerGradient.Rotation = 45
	shimmerGradient.Offset = Vector2.new(-1, 0)
	shimmerGradient.Parent = mainWindow

	task.spawn(function()
		local tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		while shimmerGradient.Parent do
			local tween = TweenService:Create(shimmerGradient, tweenInfo, { Offset = Vector2.new(1, 0) })
			tween:Play()
			tween.Completed:Wait()
			shimmerGradient.Offset = Vector2.new(-1, 0)
		end
	end)
end

-- Header bar
do
	local headerFrame = Instance.new("Frame")
	headerFrame.Size = UDim2.new(0, 180, 0, 32)
	headerFrame.Position = UDim2.new(0, 14, 0, 12)
	headerFrame.BackgroundTransparency = 1
	headerFrame.ZIndex = 51
	headerFrame.Parent = mainWindow

	local headerIconBox = Instance.new("ImageLabel")
	headerIconBox.Size = UDim2.new(0, 28, 0, 28)
	headerIconBox.BackgroundTransparency = 1
	headerIconBox.Image = ""
	headerIconBox.ZIndex = 52
	headerIconBox.Parent = headerFrame
	applyCornerRadius(headerIconBox, 8)

	local headerMark = Instance.new("TextLabel")
	headerMark.Name = "LHHeaderMark"
	headerMark.Size = UDim2.new(1, 0, 1, 0)
	headerMark.BackgroundTransparency = 1
	headerMark.Text = "LH"
	headerMark.Font = Enum.Font.GothamBold
	headerMark.TextSize = 13
	headerMark.TextColor3 = Color3.fromRGB(255, 255, 255)
	headerMark.ZIndex = 53
	headerMark.Parent = headerIconBox

	local headerTitle = Instance.new("TextLabel")
	headerTitle.Size = UDim2.new(0, 140, 0, 16)
	headerTitle.Position = UDim2.new(0, 36, 0, 6)
	headerTitle.BackgroundTransparency = 1
	headerTitle.Text = "LowkHub"
	headerTitle.Font = Enum.Font.GothamBold
	headerTitle.TextSize = 12
	headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	headerTitle.TextXAlignment = Enum.TextXAlignment.Left
	headerTitle.ZIndex = 52
	headerTitle.Parent = headerFrame
	createUIGradient(headerTitle, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)
end

-- Window controls, floating restore icon, and live FPS/Ping monitor
do
	local controls = Instance.new("Frame")
	controls.Name = "WindowControls"
	controls.Size = UDim2.new(0, 112, 0, 28)
	controls.Position = UDim2.new(1, -126, 0, 12)
	controls.BackgroundTransparency = 1
	controls.ZIndex = 60
	controls.Parent = mainWindow

	local premiumBadge = Instance.new("TextButton")
	premiumBadge.Name = "PremiumBadge"
	premiumBadge.Size = UDim2.new(0, 66, 0, 25)
	premiumBadge.Position = UDim2.new(0, 0, 0, 1)
	premiumBadge.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
	premiumBadge.BorderSizePixel = 0
	premiumBadge.Text = "PREMIUM"
	premiumBadge.Font = Enum.Font.GothamBold
	premiumBadge.TextSize = 9
	premiumBadge.TextColor3 = Color3.fromRGB(245, 245, 245)
	premiumBadge.AutoButtonColor = false
	premiumBadge.Active = false
	premiumBadge.Selectable = false
	premiumBadge.ZIndex = 61
	premiumBadge.Parent = controls
	applyCornerRadius(premiumBadge, 7)
	createUIStroke(premiumBadge, Color3.fromRGB(245, 245, 245), 1, 0.35)

	local minimizeButton = Instance.new("TextButton")
	minimizeButton.Name = "MinimizeButton"
	minimizeButton.Size = UDim2.new(0, 32, 0, 25)
	minimizeButton.Position = UDim2.new(1, -32, 0, 1)
	minimizeButton.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	minimizeButton.BorderSizePixel = 0
	minimizeButton.Text = "—"
	minimizeButton.Font = Enum.Font.GothamBold
	minimizeButton.TextSize = 17
	minimizeButton.TextColor3 = Color3.fromRGB(245, 245, 245)
	minimizeButton.AutoButtonColor = false
	minimizeButton.ZIndex = 61
	minimizeButton.Parent = controls
	applyCornerRadius(minimizeButton, 7)
	createUIStroke(minimizeButton, Color3.fromRGB(245, 245, 245), 1, 0.35)

	local floatingIcon = Instance.new("ImageButton")
	floatingIcon.Name = "LowkHubFloatingIcon"
	floatingIcon.Size = UDim2.new(0, 54, 0, 54)
	floatingIcon.Position = UDim2.new(0, 22, 0.5, -27)
	floatingIcon.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
	floatingIcon.BackgroundTransparency = 0.5
	floatingIcon.BorderSizePixel = 0
	floatingIcon.Image = ""
	floatingIcon.ImageColor3 = Color3.fromRGB(245, 245, 245)
	floatingIcon.AutoButtonColor = false
	floatingIcon.Visible = false
	floatingIcon.Active = true
	floatingIcon.ZIndex = 200
	floatingIcon.Parent = screenGui
	applyCornerRadius(floatingIcon, 16)
	createUIStroke(floatingIcon, Color3.fromRGB(245, 245, 245), 1.5, 0.15)

	local floatingLabel = Instance.new("TextLabel")
	floatingLabel.Name = "LowkHubIconText"
	floatingLabel.Size = UDim2.new(1, 0, 1, 0)
	floatingLabel.BackgroundTransparency = 1
	floatingLabel.Text = "LH"
	floatingLabel.Font = Enum.Font.GothamBold
	floatingLabel.TextSize = 17
	floatingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	floatingLabel.TextStrokeColor3 = Color3.fromRGB(30, 30, 30)
	floatingLabel.TextStrokeTransparency = 0.35
	floatingLabel.ZIndex = 201
	floatingLabel.Parent = floatingIcon

	local performancePanel = Instance.new("Frame")
	performancePanel.Name = "LowkHubPerformancePanel"
	performancePanel.Size = UDim2.fromOffset(84, 92)
	performancePanel.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
	performancePanel.BackgroundTransparency = 0.5
	performancePanel.BorderSizePixel = 0
	performancePanel.Visible = false
	performancePanel.ZIndex = 300
	performancePanel.Parent = screenGui
	applyCornerRadius(performancePanel, 10)
	createUIStroke(performancePanel, Color3.fromRGB(245, 245, 245), 1.2, 0.2)

	local function makeMetricCard(name, caption, y)
		local card = Instance.new("Frame")
		card.Name = name
		card.Position = UDim2.fromOffset(5, y)
		card.Size = UDim2.new(1, -10, 0, 38)
		card.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
		card.BackgroundTransparency = 0.5
		card.BorderSizePixel = 0
		card.ZIndex = 301
		card.Parent = performancePanel
		applyCornerRadius(card, 7)

		local heading = Instance.new("TextLabel")
		heading.Name = name .. "Label"
		heading.Position = UDim2.fromOffset(6, 3)
		heading.Size = UDim2.new(1, -12, 0, 11)
		heading.BackgroundTransparency = 1
		heading.Font = Enum.Font.GothamBold
		heading.Text = caption
		heading.TextSize = 8
		heading.TextColor3 = Color3.fromRGB(235, 235, 235)
		heading.TextXAlignment = Enum.TextXAlignment.Left
		heading.ZIndex = 302
		heading.Parent = card

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Name = name .. "Value"
		valueLabel.Position = UDim2.fromOffset(6, 14)
		valueLabel.Size = UDim2.new(1, -12, 0, 20)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.Text = "N/A"
		valueLabel.TextSize = 13
		valueLabel.TextColor3 = Color3.fromRGB(245, 240, 242)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Left
		valueLabel.ZIndex = 302
		valueLabel.Parent = card
		return valueLabel
	end

	local fpsValueLabel = makeMetricCard("FPSCard", "FPS", 5)
	local pingValueLabel = makeMetricCard("PingCard", "PING", 48)

	local function positionPerformancePanel()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local viewport = camera.ViewportSize
		local panelSize = performancePanel.AbsoluteSize
		local rightEdge = mainWindow.AbsolutePosition.X + mainWindow.AbsoluteSize.X
		local x = math.min(rightEdge + 8, viewport.X - panelSize.X - 8)
		local y = math.clamp(mainWindow.AbsolutePosition.Y + 62, 8, math.max(8, viewport.Y - panelSize.Y - 8))
		performancePanel.Position = UDim2.fromOffset(math.max(8, x), y)
	end

	local minimized = false
	local animating = false

	mainWindow:GetPropertyChangedSignal("Visible"):Connect(function()
		performancePanel.Visible = mainWindow.Visible and not minimized
		if performancePanel.Visible then
			positionPerformancePanel()
		end
	end)
	mainWindow:GetPropertyChangedSignal("AbsolutePosition"):Connect(positionPerformancePanel)
	mainWindow:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionPerformancePanel)

	local fpsFrames = 0
	local fpsElapsed = 0
	RunService.RenderStepped:Connect(function(deltaTime)
		fpsFrames += 1
		fpsElapsed += deltaTime
		if fpsElapsed >= 1 then
			local measuredFps = fpsFrames / math.max(fpsElapsed, 0.001)
			fpsValueLabel.Text = tostring(math.floor(measuredFps + 0.5))
			fpsFrames = 0
			fpsElapsed = 0
			positionPerformancePanel()
		end
	end)

	task.spawn(function()
		local statsService = game:GetService("Stats")
		while performancePanel.Parent do
			local ok, ping = pcall(function()
				local network = statsService:FindFirstChild("Network") or statsService.Network
				local serverStats = network and (network:FindFirstChild("ServerStatsItem") or network.ServerStatsItem)
				local dataPing = serverStats and (serverStats:FindFirstChild("Data Ping") or serverStats["Data Ping"])
				assert(dataPing, "Data Ping statistic unavailable")
				return dataPing:GetValue()
			end)
			if ok and type(ping) == "number" and ping >= 0 then
				pingValueLabel.Text = string.format("%d ms", math.floor(ping + 0.5))
			else
				pingValueLabel.Text = "N/A"
			end
			task.wait(1)
		end
	end)

	local dragging = false
	local moved = false
	local dragInput = nil
	local dragStart = nil
	local startPosition = nil
	local activeTouch = false
	local restorePosition = mainWindow.Position

	local minimizeScale = Instance.new("UIScale")
	minimizeScale.Name = "MinimizeAnimationScale"
	minimizeScale.Scale = 1
	minimizeScale.Parent = mainWindow

	local function getFloatingIconCenter()
		local absolutePosition = floatingIcon.AbsolutePosition
		local absoluteSize = floatingIcon.AbsoluteSize
		return Vector2.new(absolutePosition.X + absoluteSize.X / 2, absolutePosition.Y + absoluteSize.Y / 2)
	end

	local function minimizeWindow()
		if minimized or animating then
			return
		end
		animating = true
		minimized = true
		performancePanel.Visible = false
		restorePosition = mainWindow.Position
		local center = getFloatingIconCenter()
		floatingIcon.Visible = true
		floatingIcon.BackgroundTransparency = 1
		floatingIcon.ImageTransparency = 1
		floatingLabel.TextTransparency = 1

		local info = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local scaleTween = TweenService:Create(minimizeScale, info, { Scale = 0.06 })
		local positionTween = TweenService:Create(mainWindow, info, { Position = UDim2.fromOffset(center.X, center.Y) })
		local iconTween = TweenService:Create(floatingIcon, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.08,
			ImageTransparency = 0,
		})
		local labelTween = TweenService:Create(floatingLabel, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 })

		scaleTween:Play()
		positionTween:Play()
		iconTween:Play()
		labelTween:Play()
		scaleTween.Completed:Wait()
		mainWindow.Visible = false
		animating = false
	end

	local function restoreWindow()
		if not minimized or animating then
			return
		end
		animating = true
		local center = getFloatingIconCenter()
		mainWindow.Position = UDim2.fromOffset(center.X, center.Y)
		minimizeScale.Scale = 0.06
		mainWindow.Visible = true

		local info = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local scaleTween = TweenService:Create(minimizeScale, info, { Scale = 1 })
		local positionTween = TweenService:Create(mainWindow, info, { Position = restorePosition })
		local iconTween = TweenService:Create(floatingIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
			ImageTransparency = 1,
		})
		local labelTween = TweenService:Create(floatingLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })

		scaleTween:Play()
		positionTween:Play()
		iconTween:Play()
		labelTween:Play()
		scaleTween.Completed:Wait()
		floatingIcon.Visible = false
		minimized = false
		performancePanel.Visible = true
		positionPerformancePanel()
		animating = false
	end

	minimizeButton.MouseButton1Click:Connect(minimizeWindow)

	floatingIcon.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			activeTouch = input.UserInputType == Enum.UserInputType.Touch
			dragInput = input
			dragStart = input.Position
			startPosition = floatingIcon.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		local isMouseMove = not activeTouch and input.UserInputType == Enum.UserInputType.MouseMovement
		local isTouchMove = activeTouch and input == dragInput
		if isMouseMove or isTouchMove then
			local delta = input.Position - dragStart
			if math.abs(delta.X) + math.abs(delta.Y) > 6 then
				moved = true
			end
			floatingIcon.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput) then
			dragging = false
			if not moved and minimized then
				restoreWindow()
			end
			dragInput = nil
		end
	end)
end

-- Decorative framing
do
	local outerStroke = Instance.new("UIStroke")
	outerStroke.Name = "PremiumOuterStroke"
	outerStroke.Color = Color3.fromRGB(245, 245, 245)
	outerStroke.Thickness = 1.35
	outerStroke.Transparency = 0.12
	outerStroke.Parent = mainWindow

	local topAccent = Instance.new("Frame")
	topAccent.Name = "PremiumTopAccent"
	topAccent.Size = UDim2.new(1, -28, 0, 3)
	topAccent.Position = UDim2.new(0, 14, 0, 0)
	topAccent.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	topAccent.BorderSizePixel = 0
	topAccent.ZIndex = 55
	topAccent.Parent = mainWindow
	applyCornerRadius(topAccent, 3)
	createUIGradient(topAccent, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)

	local headerDivider = Instance.new("Frame")
	headerDivider.Name = "PremiumHeaderDivider"
	headerDivider.Size = UDim2.new(1, -32, 0, 1)
	headerDivider.Position = UDim2.new(0, 16, 0, 45)
	headerDivider.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	headerDivider.BackgroundTransparency = 0.38
	headerDivider.BorderSizePixel = 0
	headerDivider.ZIndex = 52
	headerDivider.Parent = mainWindow

	local panelBackplate = Instance.new("Frame")
	panelBackplate.Name = "PremiumContentBackplate"
	panelBackplate.Size = UDim2.new(1, -24, 1, -68)
	panelBackplate.Position = UDim2.new(0, 12, 0, 54)
	panelBackplate.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
	panelBackplate.BackgroundTransparency = 0.5
	panelBackplate.BorderSizePixel = 0
	panelBackplate.ZIndex = 50
	panelBackplate.Parent = mainWindow
	applyCornerRadius(panelBackplate, 13)
	createUIStroke(panelBackplate, Color3.fromRGB(245, 245, 245), 1, 0.62)
end

-- Pages & Sidebar
local scriptsPage = Instance.new("Frame")
scriptsPage.Name = "ScriptsPage"
scriptsPage.Size = UDim2.new(1, -224, 1, -76)
scriptsPage.Position = UDim2.new(0, 206, 0, 60)
scriptsPage.BackgroundTransparency = 1
scriptsPage.ZIndex = 51
scriptsPage.Visible = false
scriptsPage.Parent = mainWindow

local hubSidebar = Instance.new("Frame")
hubSidebar.Name = "HubSidebar"
hubSidebar.Size = UDim2.new(0, 176, 1, -76)
hubSidebar.Position = UDim2.new(0, 14, 0, 60)
hubSidebar.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
hubSidebar.BackgroundTransparency = 0.5
hubSidebar.BorderSizePixel = 0
hubSidebar.ZIndex = 52
hubSidebar.Parent = mainWindow
applyCornerRadius(hubSidebar, 14)
createUIStroke(hubSidebar, Color3.fromRGB(245, 245, 245), 1, 0.35)

local navTitle = Instance.new("TextLabel")
navTitle.BackgroundTransparency = 1
navTitle.Position = UDim2.new(0, 14, 0, 14)
navTitle.Size = UDim2.new(1, -58, 0, 18)
navTitle.Font = Enum.Font.GothamBold
navTitle.Text = "NAVIGATION"
navTitle.TextSize = 10
navTitle.TextColor3 = Color3.fromRGB(155, 145, 150)
navTitle.TextXAlignment = Enum.TextXAlignment.Left
navTitle.ZIndex = 53
navTitle.Parent = hubSidebar

local homePage = Instance.new("Frame")
homePage.Name = "HomePage"
homePage.Size = UDim2.new(1, -224, 1, -76)
homePage.Position = UDim2.new(0, 206, 0, 60)
homePage.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
homePage.BackgroundTransparency = 0.5
homePage.BorderSizePixel = 0
homePage.ZIndex = 51
homePage.Parent = mainWindow
applyCornerRadius(homePage, 14)
createUIStroke(homePage, Color3.fromRGB(245, 245, 245), 1, 0.4)

local historyPage = Instance.new("Frame")
historyPage.Name = "FarmHistoryPage"
historyPage.Size = UDim2.new(1, -224, 1, -76)
historyPage.Position = UDim2.new(0, 206, 0, 60)
historyPage.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
historyPage.BackgroundTransparency = 0.5
historyPage.BorderSizePixel = 0
historyPage.ZIndex = 51
historyPage.Visible = false
historyPage.Parent = mainWindow
applyCornerRadius(historyPage, 14)
createUIStroke(historyPage, Color3.fromRGB(245, 245, 245), 1, 0.4)

local function createHubLabel(parent, name, text, y, height, size, color, font)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 22, 0, y)
	label.Size = UDim2.new(1, -44, 0, height)
	label.Font = font or Enum.Font.Gotham
	label.Text = text
	label.TextSize = size
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextWrapped = true
	label.ZIndex = 53
	label.Parent = parent
	return label
end

createHubLabel(homePage, "WelcomeTitle", "WELCOME TO LOWKHUBx", 22, 42, 25, Color3.fromRGB(245, 240, 242), Enum.Font.GothamBold)

local profilePlayer = Players.LocalPlayer
local profileAvatar = Instance.new("ImageLabel")
profileAvatar.Name = "ProfileAvatar"
profileAvatar.Position = UDim2.new(0, 22, 0, 66)
profileAvatar.Size = UDim2.fromOffset(32, 32)
profileAvatar.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
profileAvatar.BackgroundTransparency = 0
profileAvatar.BorderSizePixel = 0
profileAvatar.Image = ""
profileAvatar.ScaleType = Enum.ScaleType.Crop
profileAvatar.ZIndex = 54
profileAvatar.Parent = homePage
applyCornerRadius(profileAvatar, 16)
createUIStroke(profileAvatar, Color3.fromRGB(245, 245, 245), 1, 0.2)

local profileName = Instance.new("TextLabel")
profileName.Name = "ProfileUsername"
profileName.Position = UDim2.new(0, 64, 0, 66)
profileName.Size = UDim2.new(1, -86, 0, 32)
profileName.BackgroundTransparency = 1
profileName.Text = profilePlayer and ("@" .. profilePlayer.Name) or "@Unknown"
profileName.Font = Enum.Font.GothamBold
profileName.TextSize = 14
profileName.TextColor3 = Color3.fromRGB(235, 235, 235)
profileName.TextXAlignment = Enum.TextXAlignment.Left
profileName.TextYAlignment = Enum.TextYAlignment.Center
profileName.TextTruncate = Enum.TextTruncate.AtEnd
profileName.ZIndex = 54
profileName.Parent = homePage

task.spawn(function()
	if not profilePlayer then
		return
	end
	local ok, thumbnail = pcall(function()
		local content = Players:GetUserThumbnailAsync(
			profilePlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
		return content
	end)
	if ok and profileAvatar and profileAvatar.Parent then
		profileAvatar.Image = thumbnail
	end
end)

createHubLabel(homePage, "HomeStatus", "SCRIPT OVERVIEW  /  PREMIUM BUILD", 106, 22, 11, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)

local premiumCard = Instance.new("Frame")
premiumCard.Name = "PremiumCard"
premiumCard.Position = UDim2.new(0, 22, 0, 142)
premiumCard.Size = UDim2.new(1, -44, 0, 102)
premiumCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
premiumCard.BackgroundTransparency = 0.5
premiumCard.BorderSizePixel = 0
premiumCard.ZIndex = 52
premiumCard.Parent = homePage
applyCornerRadius(premiumCard, 12)
createUIStroke(premiumCard, Color3.fromRGB(245, 245, 245), 1, 0.25)
createHubLabel(premiumCard, "PremiumTitle", "TOP-TIER HUB EXPERIENCE", 10, 25, 16, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)
createHubLabel(premiumCard, "PremiumDescription", "A feature-focused hub built around a clean interface, farm controls, and session tracking.", 42, 48, 11, Color3.fromRGB(235, 235, 235))

local loaderCard = Instance.new("Frame")
loaderCard.Name = "LoaderCard"
loaderCard.Position = UDim2.new(0, 22, 0, 258)
loaderCard.Size = UDim2.new(1, -44, 0, 82)
loaderCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
loaderCard.BackgroundTransparency = 0.5
loaderCard.BorderSizePixel = 0
loaderCard.ZIndex = 52
loaderCard.Parent = homePage
applyCornerRadius(loaderCard, 12)
createUIStroke(loaderCard, Color3.fromRGB(245, 245, 245), 1, 0.45)
createHubLabel(loaderCard, "LoaderTitle", "LH LOADER  •  12 STAGES", 9, 24, 15, Color3.fromRGB(245, 240, 242), Enum.Font.GothamBold)
createHubLabel(loaderCard, "LoaderDescription", "Source assembly and integrity validation before one compilation.", 39, 28, 10, Color3.fromRGB(170, 155, 162))

local infoCard = Instance.new("Frame")
infoCard.Name = "HubInfoCard"
infoCard.Position = UDim2.new(0, 22, 0, 354)
infoCard.Size = UDim2.new(1, -44, 0, 76)
infoCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
infoCard.BackgroundTransparency = 0.5
infoCard.BorderSizePixel = 0
infoCard.ZIndex = 52
infoCard.Parent = homePage
applyCornerRadius(infoCard, 12)
createUIStroke(infoCard, Color3.fromRGB(245, 245, 245), 1, 0.45)
createHubLabel(infoCard, "InfoTitle", "HUB STATUS  •  PATCHED", 8, 22, 13, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)
createHubLabel(infoCard, "InfoDescription", "Open Scripts for controls and Farm history for your recent session records.", 34, 30, 10, Color3.fromRGB(235, 235, 235))

local function createNavButton(name, caption, y)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = UDim2.new(0, 10, 0, y)
	button.Size = UDim2.new(1, -20, 0, 38)
	button.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	button.BackgroundTransparency = 0.5
	button.BorderSizePixel = 0
	button.Text = caption
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.TextColor3 = Color3.fromRGB(235, 220, 225)
	button.AutoButtonColor = true
	button.ZIndex = 53
	button.Parent = hubSidebar
	applyCornerRadius(button, 8)
	return button
end

local homeNav = createNavButton("HomeNavButton", "⌂   Home", 48)
local scriptsNav = createNavButton("ScriptsNavButton", "▤   Scripts", 94)
local historyNav = createNavButton("FarmHistoryNavButton", "◷   Farm history", 140)

local sidebarExpanded = true
local sidebarCollapseButton = Instance.new("TextButton")
sidebarCollapseButton.Name = "CollapseSidebarButton"
sidebarCollapseButton.Position = UDim2.new(1, -32, 0, 7)
sidebarCollapseButton.Size = UDim2.fromOffset(24, 24)
sidebarCollapseButton.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
sidebarCollapseButton.BackgroundTransparency = 0.35
sidebarCollapseButton.BorderSizePixel = 0
sidebarCollapseButton.Text = "‹"
sidebarCollapseButton.Font = Enum.Font.GothamBold
sidebarCollapseButton.TextSize = 19
sidebarCollapseButton.TextColor3 = Color3.fromRGB(245, 245, 245)
sidebarCollapseButton.ZIndex = 54
sidebarCollapseButton.Parent = hubSidebar
applyCornerRadius(sidebarCollapseButton, 7)
createUIStroke(sidebarCollapseButton, Color3.fromRGB(245, 245, 245), 1, 0.55)

local sidebarOpenButton = Instance.new("TextButton")
sidebarOpenButton.Name = "OpenSidebarButton"
sidebarOpenButton.Position = UDim2.new(0, 194, 0, 12)
sidebarOpenButton.Size = UDim2.fromOffset(28, 26)
sidebarOpenButton.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
sidebarOpenButton.BackgroundTransparency = 0.25
sidebarOpenButton.BorderSizePixel = 0
sidebarOpenButton.Text = "☰"
sidebarOpenButton.Font = Enum.Font.GothamBold
sidebarOpenButton.TextSize = 15
sidebarOpenButton.TextColor3 = Color3.fromRGB(245, 245, 245)
sidebarOpenButton.Visible = false
sidebarOpenButton.ZIndex = 62
sidebarOpenButton.Parent = mainWindow
applyCornerRadius(sidebarOpenButton, 7)
createUIStroke(sidebarOpenButton, Color3.fromRGB(245, 245, 245), 1, 0.55)

local discordTitle = Instance.new("TextLabel")
discordTitle.Name = "DiscordSectionTitle"
discordTitle.BackgroundTransparency = 1
discordTitle.Position = UDim2.new(0, 13, 0, 190)
discordTitle.Size = UDim2.new(1, -26, 0, 18)
discordTitle.Font = Enum.Font.GothamBold
discordTitle.Text = "◈  DISCORD"
discordTitle.TextSize = 10
discordTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
discordTitle.TextXAlignment = Enum.TextXAlignment.Left
discordTitle.ZIndex = 54
discordTitle.Parent = hubSidebar

local discordInvite = "https://discord.gg/XvGUukaA6"
local discordCopyButton = Instance.new("TextButton")
discordCopyButton.Name = "CopyDiscordInviteButton"
discordCopyButton.Position = UDim2.new(0, 10, 0, 211)
discordCopyButton.Size = UDim2.new(1, -20, 0, 30)
discordCopyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
discordCopyButton.BackgroundTransparency = 0.25
discordCopyButton.BorderSizePixel = 0
discordCopyButton.Text = "Copy invite link"
discordCopyButton.Font = Enum.Font.GothamBold
discordCopyButton.TextSize = 10
discordCopyButton.TextColor3 = Color3.fromRGB(245, 245, 245)
discordCopyButton.ZIndex = 54
discordCopyButton.Parent = hubSidebar
applyCornerRadius(discordCopyButton, 7)
createUIStroke(discordCopyButton, Color3.fromRGB(245, 245, 245), 1, 0.6)

local discordLinkText = Instance.new("TextBox")
discordLinkText.Name = "DiscordInviteText"
discordLinkText.BackgroundTransparency = 1
discordLinkText.BorderSizePixel = 0
discordLinkText.ClearTextOnFocus = false
discordLinkText.TextEditable = false
discordLinkText.Position = UDim2.new(0, 10, 0, 244)
discordLinkText.Size = UDim2.new(1, -20, 0, 18)
discordLinkText.Font = Enum.Font.Gotham
discordLinkText.Text = "discord.gg/XvGUukaA6"
discordLinkText.TextSize = 9
discordLinkText.TextColor3 = Color3.fromRGB(205, 205, 205)
discordLinkText.TextXAlignment = Enum.TextXAlignment.Center
discordLinkText.ZIndex = 54
discordLinkText.Parent = hubSidebar

discordCopyButton.MouseButton1Click:Connect(function()
	local clipboard = setclipboard or toclipboard
	if type(clipboard) == "function" then
		local ok = pcall(clipboard, discordInvite)
		discordCopyButton.Text = ok and "Invite copied" or "Copy unavailable"
	else
		discordCopyButton.Text = "Select invite below"
		discordLinkText:CaptureFocus()
		discordLinkText.SelectionStart = 1
		discordLinkText.CursorPosition = #discordInvite + 1
	end
	task.delay(1.8, function()
		if discordCopyButton and discordCopyButton.Parent then
			discordCopyButton.Text = "Copy invite link"
		end
	end)
end)

local sidebarHelpTitle = Instance.new("TextLabel")
sidebarHelpTitle.Name = "SidebarControlsTitle"
sidebarHelpTitle.BackgroundTransparency = 1
sidebarHelpTitle.Position = UDim2.new(0, 13, 0, 267)
sidebarHelpTitle.Size = UDim2.new(1, -26, 0, 16)
sidebarHelpTitle.Font = Enum.Font.GothamBold
sidebarHelpTitle.Text = "QUICK CONTROLS"
sidebarHelpTitle.TextSize = 9
sidebarHelpTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
sidebarHelpTitle.TextXAlignment = Enum.TextXAlignment.Left
sidebarHelpTitle.ZIndex = 54
sidebarHelpTitle.Parent = hubSidebar

local function createSidebarHelpLine(name, caption, y)
	local line = Instance.new("TextLabel")
	line.Name = name
	line.BackgroundTransparency = 1
	line.Position = UDim2.new(0, 13, 0, y)
	line.Size = UDim2.new(1, -26, 0, 15)
	line.Font = Enum.Font.Gotham
	line.Text = caption
	line.TextSize = 9
	line.TextColor3 = Color3.fromRGB(205, 205, 205)
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.ZIndex = 54
	line.Parent = hubSidebar
	return line
end

createSidebarHelpLine("HideSidebarHint", "‹   Hide sidebar", 284)
createSidebarHelpLine("OpenSidebarHint", "☰   Reopen sidebar", 300)
createSidebarHelpLine("MinimizeGuiHint", "—   Minimize whole GUI", 316)

local brandLabel = Instance.new("TextLabel")
brandLabel.Name = "SidebarBrand"
brandLabel.BackgroundTransparency = 1
brandLabel.Position = UDim2.new(0, 12, 1, -22)
brandLabel.Size = UDim2.new(1, -24, 0, 16)
brandLabel.Font = Enum.Font.GothamBold
brandLabel.Text = "LOWKHUB  •  12 STAGES"
brandLabel.TextSize = 8
brandLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
brandLabel.ZIndex = 53
brandLabel.Parent = hubSidebar

local function setSidebarExpanded(expanded)
	sidebarExpanded = expanded
	hubSidebar.Visible = expanded
	sidebarOpenButton.Visible = not expanded
	local leftOffset = expanded and 206 or 14
	local widthOffset = expanded and -224 or -28
	scriptsPage.Position = UDim2.new(0, leftOffset, 0, 60)
	scriptsPage.Size = UDim2.new(1, widthOffset, 1, -76)
	homePage.Position = UDim2.new(0, leftOffset, 0, 60)
	homePage.Size = UDim2.new(1, widthOffset, 1, -76)
	historyPage.Position = UDim2.new(0, leftOffset, 0, 60)
	historyPage.Size = UDim2.new(1, widthOffset, 1, -76)
end

sidebarCollapseButton.MouseButton1Click:Connect(function()
	setSidebarExpanded(false)
end)
sidebarOpenButton.MouseButton1Click:Connect(function()
	setSidebarExpanded(true)
end)

local hubPages = { "home", "scripts", "history" }
local activeHubPage = "home"

local function showHubPage(pageName)
	activeHubPage = pageName
	homePage.Visible = pageName == "home"
	scriptsPage.Visible = pageName == "scripts"
	historyPage.Visible = pageName == "history"

	homeNav.BackgroundColor3 = pageName == "home" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
	scriptsNav.BackgroundColor3 = pageName == "scripts" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
	historyNav.BackgroundColor3 = pageName == "history" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)

	homeNav.TextColor3 = pageName == "home" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
	scriptsNav.TextColor3 = pageName == "scripts" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
	historyNav.TextColor3 = pageName == "history" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
end

homeNav.MouseButton1Click:Connect(function()
	showHubPage("home")
end)
scriptsNav.MouseButton1Click:Connect(function()
	showHubPage("scripts")
end)
historyNav.MouseButton1Click:Connect(function()
	showHubPage("history")
end)
showHubPage("home")

-- Touch swipe page navigation
do
	local touchStart = nil
	UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			local pos = input.Position
			local origin = mainWindow.AbsolutePosition
			local contentStartX = sidebarExpanded and 190 or 8
			if pos.X >= origin.X + contentStartX
				and pos.X <= origin.X + mainWindow.AbsoluteSize.X
				and pos.Y >= origin.Y + 50
				and pos.Y <= origin.Y + mainWindow.AbsoluteSize.Y then
				touchStart = Vector2.new(pos.X, pos.Y)
			else
				touchStart = nil
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch or not touchStart then
			return
		end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - touchStart
		touchStart = nil
		if math.abs(delta.X) < 85 or math.abs(delta.X) < math.abs(delta.Y) * 1.35 then
			return
		end
		local currentIndex = table.find(hubPages, activeHubPage) or 1
		local nextIndex = math.clamp(currentIndex + (delta.X < 0 and 1 or -1), 1, #hubPages)
		showHubPage(hubPages[nextIndex])
	end)
end

-- Responsive scaling
do
	local camera = workspace.CurrentCamera
	if camera then
		local responsiveScale = Instance.new("UIScale")
		responsiveScale.Name = "HubResponsiveScale"
		responsiveScale.Parent = mainWindow

		local function updateResponsiveScale()
			local viewport = camera.ViewportSize
			responsiveScale.Scale = math.min(1, (viewport.X - 20) / 960, (viewport.Y - 20) / 560)
		end

		updateResponsiveScale()
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
	end
end

-- Scripts Page Content
local farmHeaderTitle = Instance.new("TextLabel")
farmHeaderTitle.Size = UDim2.new(1, 0, 0, 30)
farmHeaderTitle.Position = UDim2.new(0, 0, 0, 0)
farmHeaderTitle.BackgroundTransparency = 1
farmHeaderTitle.Text = "Suiryu Farm"
farmHeaderTitle.Font = Enum.Font.GothamBold
farmHeaderTitle.TextSize = 24
farmHeaderTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
farmHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
farmHeaderTitle.ZIndex = 52
farmHeaderTitle.Parent = scriptsPage
createUIGradient(farmHeaderTitle, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)

-- Plan badge row
do
	local planRow = Instance.new("Frame")
	planRow.Size = UDim2.new(1, 0, 0, 18)
	planRow.Position = UDim2.new(0, 0, 0, 30)
	planRow.BackgroundTransparency = 1
	planRow.ZIndex = 51
	planRow.Parent = scriptsPage

	local planPrefix = Instance.new("TextLabel")
	planPrefix.Size = UDim2.new(0, 110, 1, 0)
	planPrefix.BackgroundTransparency = 1
	planPrefix.Text = "Your current plan:"
	planPrefix.Font = Enum.Font.Gotham
	planPrefix.TextSize = 12
	planPrefix.TextColor3 = Color3.fromRGB(180, 180, 190)
	planPrefix.TextXAlignment = Enum.TextXAlignment.Left
	planPrefix.ZIndex = 52
	planPrefix.Parent = planRow

	local planValueLabel = Instance.new("TextLabel")
	planValueLabel.Size = UDim2.new(0, 100, 1, 0)
	planValueLabel.Position = UDim2.new(0, 108, 0, 0)
	planValueLabel.BackgroundTransparency = 1
	planValueLabel.Text = isPremiumDisplay and "[Premium]" or "[Developer]"
	planValueLabel.Font = Enum.Font.GothamBold
	planValueLabel.TextSize = 20
	planValueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	planValueLabel.TextXAlignment = Enum.TextXAlignment.Left
	planValueLabel.ZIndex = 52
	planValueLabel.Parent = planRow

	local planBadgeIcon = Instance.new("ImageLabel")
	planBadgeIcon.BackgroundTransparency = 1
	planBadgeIcon.Size = UDim2.new(0, 25, 0, 25)
	if isPremiumDisplay then
		planBadgeIcon.Position = UDim2.new(0, 210, 0.5, -10)
		planBadgeIcon.Image = "rbxassetid://78108949720918"
	else
		planBadgeIcon.Position = UDim2.new(0, 215, 0.5, -10)
		planBadgeIcon.Image = "rbxassetid://137799393139541"
	end
	planBadgeIcon.ScaleType = Enum.ScaleType.Fit
	planBadgeIcon.ZIndex = 53
	planBadgeIcon.Parent = planRow

	local planGradient = Instance.new("UIGradient")
	if isPremiumDisplay then
		planGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 180, 255)),
		})
	else
		planGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 200, 100)),
		})
	end
	planGradient.Rotation = 0
	planGradient.Offset = Vector2.new(-1, 0)
	planGradient.Parent = planValueLabel
	createUIStroke(planValueLabel, Color3.fromRGB(245, 245, 245), 1, 0.5)

	task.spawn(function()
		local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		while planValueLabel.Parent do
			local tween = TweenService:Create(planGradient, tweenInfo, { Offset = Vector2.new(1, 0) })
			tween:Play()
			tween.Completed:Wait()
			planGradient.Offset = Vector2.new(-1, 0)
			RunService.RenderStepped:Wait()
		end
	end)
end

-- Stat cards row
local statValueLabels = {}
do
	local statsGridFrame = Instance.new("Frame")
	statsGridFrame.Size = UDim2.new(1, 0, 0, 68)
	statsGridFrame.Position = UDim2.new(0, 0, 0, 56)
	statsGridFrame.BackgroundTransparency = 1
	statsGridFrame.ZIndex = 51
	statsGridFrame.Parent = scriptsPage

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.new(0.19, 0, 1, 0)
	gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	gridLayout.StartCorner = Enum.StartCorner.TopLeft
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.Parent = statsGridFrame

	local statDefinitions = {
		{ id = "timer", label = "SESSION", value = "00:00:00", accent = Color3.fromRGB(245, 245, 245), short = false },
		{ id = "kills", label = "KILLS", value = "0", accent = Color3.fromRGB(245, 245, 245), short = true },
		{ id = "kph", label = "KILLS/HR", value = "0", accent = Color3.fromRGB(120, 220, 140), short = true },
		{ id = "emotes", label = "EMOTES", value = "0", accent = Color3.fromRGB(245, 245, 245), short = true },
		{ id = "total", label = "TOTAL KILLS", value = "0", accent = Color3.fromRGB(245, 245, 245), short = true },
	}

	for index, stat in ipairs(statDefinitions) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 1, 0)
		card.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		card.BorderSizePixel = 0
		card.LayoutOrder = index
		card.ZIndex = 52
		card.Parent = statsGridFrame
		applyCornerRadius(card, 12)
		createUIStroke(card, Color3.fromRGB(245, 245, 245), 1, 0.8)

		local topBar = Instance.new("Frame")
		topBar.Size = UDim2.new(1, 0, 0, 2)
		topBar.BackgroundColor3 = stat.accent
		topBar.BorderSizePixel = 0
		topBar.ZIndex = 53
		topBar.Parent = card
		applyCornerRadius(topBar, 2)

		local captionLabel = Instance.new("TextLabel")
		captionLabel.Size = UDim2.new(1, -10, 0, 10)
		captionLabel.Position = UDim2.new(0, 6, 0, 6)
		captionLabel.BackgroundTransparency = 1
		captionLabel.Text = stat.label
		captionLabel.Font = Enum.Font.Gotham
		captionLabel.TextSize = 7
		captionLabel.TextColor3 = Color3.fromRGB(120, 120, 130)
		captionLabel.TextXAlignment = Enum.TextXAlignment.Left
		captionLabel.ZIndex = 53
		captionLabel.Parent = card

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Size = UDim2.new(1, -10, 0, 28)
		valueLabel.Position = UDim2.new(0, 6, 0, 16)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = stat.value
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.TextSize = stat.short and 15 or 18
		valueLabel.TextColor3 = Color3.fromRGB(20, 20, 20)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Left
		valueLabel.ZIndex = 53
		valueLabel.Parent = card

		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 6, 0, 6)
		dot.Position = UDim2.new(1, -12, 0, 6)
		dot.BackgroundColor3 = stat.accent
		dot.BorderSizePixel = 0
		dot.ZIndex = 53
		dot.Parent = card
		applyCornerRadius(dot, 99)

		statValueLabels[stat.id] = valueLabel
	end
end

-- Region dropdown & Auto Serverhop toggle
local autoServerHopEnabled
do
	local controlsRow = Instance.new("Frame")
	controlsRow.Size = UDim2.new(1, 0, 0, 42)
	controlsRow.Position = UDim2.new(0, 0, 0, 132)
	controlsRow.BackgroundTransparency = 1
	controlsRow.ZIndex = 51
	controlsRow.Parent = scriptsPage

	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 12)
	rowLayout.Parent = controlsRow

	local regionColumn = Instance.new("Frame")
	regionColumn.Size = UDim2.new(0.5, -6, 1, 0)
	regionColumn.BackgroundTransparency = 1
	regionColumn.LayoutOrder = 1
	regionColumn.ZIndex = 51
	regionColumn.Parent = controlsRow

	local regionLabel = Instance.new("TextLabel")
	regionLabel.Size = UDim2.new(1, 0, 0, 12)
	regionLabel.BackgroundTransparency = 1
	regionLabel.Text = "REGION"
	regionLabel.Font = Enum.Font.GothamMedium
	regionLabel.TextSize = 9
	regionLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
	regionLabel.TextXAlignment = Enum.TextXAlignment.Left
	regionLabel.ZIndex = 52
	regionLabel.Parent = regionColumn

	local dropdownButton = Instance.new("TextButton")
	dropdownButton.Size = UDim2.new(1, 0, 0, 26)
	dropdownButton.Position = UDim2.new(0, 0, 0, 14)
	dropdownButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	dropdownButton.BorderSizePixel = 0
	dropdownButton.Text = ""
	dropdownButton.AutoButtonColor = false
	dropdownButton.ZIndex = 52
	dropdownButton.Parent = regionColumn
	applyCornerRadius(dropdownButton, 8)
	createUIStroke(dropdownButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

	local selectedRegionLabel = Instance.new("TextLabel")
	selectedRegionLabel.Size = UDim2.new(1, -32, 1, 0)
	selectedRegionLabel.Position = UDim2.new(0, 12, 0, 0)
	selectedRegionLabel.BackgroundTransparency = 1
	selectedRegionLabel.Text = settingsData.country or "Select..."
	selectedRegionLabel.Font = Enum.Font.Gotham
	selectedRegionLabel.TextSize = 12
	selectedRegionLabel.TextColor3 = Color3.fromRGB(20, 20, 20)
	selectedRegionLabel.TextXAlignment = Enum.TextXAlignment.Left
	selectedRegionLabel.ZIndex = 53
	selectedRegionLabel.Parent = dropdownButton

	local dropdownArrow = Instance.new("TextLabel")
	dropdownArrow.Size = UDim2.new(0, 22, 1, 0)
	dropdownArrow.Position = UDim2.new(1, -26, 0, 0)
	dropdownArrow.BackgroundTransparency = 1
	dropdownArrow.Text = "▾"
	dropdownArrow.Font = Enum.Font.GothamBold
	dropdownArrow.TextSize = 12
	dropdownArrow.TextColor3 = Color3.fromRGB(140, 140, 150)
	dropdownArrow.ZIndex = 53
	dropdownArrow.Parent = dropdownButton

	local dropdownScroll = Instance.new("ScrollingFrame")
	dropdownScroll.Size = UDim2.new(1, 0, 0, 0)
	dropdownScroll.Position = UDim2.new(0, 0, 0, 40)
	dropdownScroll.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	dropdownScroll.BorderSizePixel = 0
	dropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	dropdownScroll.ScrollBarThickness = 5
	dropdownScroll.ScrollBarImageColor3 = Color3.fromRGB(140, 140, 150)
	dropdownScroll.ClipsDescendants = true
	dropdownScroll.Visible = false
	dropdownScroll.ZIndex = 200
	dropdownScroll.Parent = regionColumn
	applyCornerRadius(dropdownScroll, 8)
	createUIStroke(dropdownScroll, Color3.fromRGB(80, 80, 90), 1, 0.7)

	local dropdownListLayout = Instance.new("UIListLayout")
	dropdownListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	dropdownListLayout.Parent = dropdownScroll

	local optionHeight = 26
	local dropdownOpen = false

	local function closeDropdown()
		dropdownOpen = false
		dropdownScroll.Visible = false
		dropdownScroll.Size = UDim2.new(1, 0, 0, 0)
		dropdownArrow.Text = "v"
	end

	local function openDropdown()
		dropdownOpen = true
		dropdownScroll.Visible = true
		dropdownArrow.Text = "^"
		dropdownScroll.CanvasSize = UDim2.new(0, 0, 0, #availableRegions * optionHeight)
		dropdownScroll.Size = UDim2.new(1, 0, 0, math.min(#availableRegions, 5) * optionHeight)
	end

	dropdownButton.MouseButton1Click:Connect(function()
		if dropdownOpen then
			closeDropdown()
		else
			openDropdown()
		end
	end)

	for index, regionName in ipairs(availableRegions) do
		local optionButton = Instance.new("TextButton")
		optionButton.Name = regionName
		optionButton.LayoutOrder = index
		optionButton.Size = UDim2.new(1, 0, 0, optionHeight)
		optionButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		optionButton.AutoButtonColor = true
		optionButton.Font = Enum.Font.Gotham
		optionButton.Text = "   " .. regionName
		optionButton.TextXAlignment = Enum.TextXAlignment.Left
		optionButton.TextColor3 = Color3.fromRGB(20, 20, 20)
		optionButton.TextSize = 12
		optionButton.ZIndex = 201
		optionButton.Parent = dropdownScroll

		optionButton.MouseButton1Click:Connect(function()
			settingsData.country = regionName
			selectedRegionLabel.Text = regionName
			closeDropdown()
			saveSettings()
		end)
	end

	local hopColumn = Instance.new("Frame")
	hopColumn.Size = UDim2.new(0.5, -6, 1, 0)
	hopColumn.BackgroundTransparency = 1
	hopColumn.LayoutOrder = 2
	hopColumn.ZIndex = 51
	hopColumn.Parent = controlsRow

	local hopTitle = Instance.new("TextLabel")
	hopTitle.Size = UDim2.new(1, 0, 0, 12)
	hopTitle.BackgroundTransparency = 1
	hopTitle.Text = "SERVER HOP"
	hopTitle.Font = Enum.Font.GothamMedium
	hopTitle.TextSize = 9
	hopTitle.TextColor3 = Color3.fromRGB(140, 140, 150)
	hopTitle.TextXAlignment = Enum.TextXAlignment.Left
	hopTitle.ZIndex = 52
	hopTitle.Parent = hopColumn

	local serverHopToggleButton = Instance.new("TextButton")
	serverHopToggleButton.Size = UDim2.new(1, 0, 0, 26)
	serverHopToggleButton.Position = UDim2.new(0, 0, 0, 14)
	serverHopToggleButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	serverHopToggleButton.BorderSizePixel = 0
	serverHopToggleButton.Text = "Serverhop: OFF"
	serverHopToggleButton.Font = Enum.Font.GothamBold
	serverHopToggleButton.TextSize = 11
	serverHopToggleButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	serverHopToggleButton.AutoButtonColor = false
	serverHopToggleButton.ZIndex = 52
	serverHopToggleButton.Parent = hopColumn
	applyCornerRadius(serverHopToggleButton, 8)
	createUIStroke(serverHopToggleButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

	autoServerHopEnabled = getgenv().DoServerHop
	if autoServerHopEnabled == nil then
		autoServerHopEnabled = true
	end

	local function setAutoServerHop(enabled)
		autoServerHopEnabled = enabled
		if enabled then
			serverHopToggleButton.Text = "Serverhop: ON"
			playTween(serverHopToggleButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.18)
		else
			serverHopToggleButton.Text = "Serverhop: OFF"
			playTween(serverHopToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.18)
		end
	end

	serverHopToggleButton.MouseButton1Click:Connect(function()
		setAutoServerHop(not autoServerHopEnabled)
	end)

	setAutoServerHop(autoServerHopEnabled)
end

-- Webhook input & test button
local testWebhookButton
do
	local webhookRow = Instance.new("Frame")
	webhookRow.Size = UDim2.new(1, 0, 0, 30)
	webhookRow.Position = UDim2.new(0, 0, 0, 180)
	webhookRow.BackgroundTransparency = 1
	webhookRow.ZIndex = 51
	webhookRow.Parent = scriptsPage

	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 10)
	rowLayout.Parent = webhookRow

	local webhookInput = Instance.new("TextBox")
	webhookInput.Size = UDim2.new(1, -128, 1, 0)
	webhookInput.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	webhookInput.BorderSizePixel = 0
	webhookInput.Font = Enum.Font.Gotham
	webhookInput.PlaceholderText = "https://discord.com/api/webhooks/..."
	webhookInput.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
	webhookInput.Text = settingsData.webhookUrl or ""
	webhookInput.TextColor3 = Color3.fromRGB(20, 20, 20)
	webhookInput.TextSize = 11
	webhookInput.ClearTextOnFocus = false
	webhookInput.TextXAlignment = Enum.TextXAlignment.Left
	webhookInput.ClipsDescendants = true
	webhookInput.LayoutOrder = 1
	webhookInput.ZIndex = 52
	webhookInput.Parent = webhookRow
	applyCornerRadius(webhookInput, 8)
	createUIStroke(webhookInput, Color3.fromRGB(80, 80, 90), 1, 0.7)

	webhookInput:GetPropertyChangedSignal("Text"):Connect(function()
		settingsData.webhookUrl = webhookInput.Text
		saveSettings()
	end)

	local inputPadding = Instance.new("UIPadding")
	inputPadding.PaddingLeft = UDim.new(0, 12)
	inputPadding.Parent = webhookInput

	testWebhookButton = Instance.new("TextButton")
	testWebhookButton.Size = UDim2.new(0, 118, 1, 0)
	testWebhookButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	testWebhookButton.BorderSizePixel = 0
	testWebhookButton.Text = "Test Webhook"
	testWebhookButton.Font = Enum.Font.GothamMedium
	testWebhookButton.TextSize = 11
	testWebhookButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	testWebhookButton.LayoutOrder = 2
	testWebhookButton.ZIndex = 52
	testWebhookButton.Parent = webhookRow
end

applyCornerRadius(testWebhookButton, 8)
createUIStroke(testWebhookButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

testWebhookButton.MouseEnter:Connect(function()
	playTween(testWebhookButton, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }, 0.15)
end)
testWebhookButton.MouseLeave:Connect(function()
	playTween(testWebhookButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.15)
end)

-- Farm session history persistence & UI
local farmHistory = {}
local currentFarmSession = nil
local farmSummaryLabel = nil
local farmHistoryContainer = nil
local farmHistoryPath = "ZKAYHub/PublicFarm/" .. (Players.LocalPlayer and Players.LocalPlayer.Name or "Unknown") .. "/farm_history.json"

local function trimFarmHistory()
	while #farmHistory > 10 do
		table.remove(farmHistory)
	end
end

local function saveFarmHistory()
	if type(writefile) ~= "function" then
		return
	end
	local ok, err = pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			if not isfolder("ZKAYHub") then
				makefolder("ZKAYHub")
			end
			if not isfolder("ZKAYHub/PublicFarm") then
				makefolder("ZKAYHub/PublicFarm")
			end
			local userFolder = "ZKAYHub/PublicFarm/" .. (Players.LocalPlayer and Players.LocalPlayer.Name or "Unknown")
			if not isfolder(userFolder) then
				makefolder(userFolder)
			end
		end
		local payload = { history = farmHistory, active = currentFarmSession }
		writefile(farmHistoryPath, HttpService:JSONEncode(payload))
	end)
	if not ok then
		warn("[LowkHub] Farm history save unavailable: " .. tostring(err))
	end
end

local function loadFarmHistory()
	if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(farmHistoryPath) then
		return
	end
	local ok, payload = pcall(function()
		return HttpService:JSONDecode(readfile(farmHistoryPath))
	end)
	if not ok or type(payload) ~= "table" then
		warn("[LowkHub] Farm history file invalid; starting with an empty history")
		return
	end
	if type(payload.history) == "table" then
		for _, entry in ipairs(payload.history) do
			if type(entry) == "table" and type(entry.startedAt) == "number" and type(entry.stoppedAt) == "number" then
				table.insert(farmHistory, entry)
			end
		end
	end
	if type(payload.active) == "table" and type(payload.active.startedAt) == "number" then
		local interrupted = payload.active
		interrupted.stoppedAt = os.time()
		interrupted.duration = math.max(0, interrupted.stoppedAt - interrupted.startedAt)
		interrupted.reason = "Interrupted / previous run ended"
		interrupted.status = "Interrupted"
		table.insert(farmHistory, 1, interrupted)
	end
	trimFarmHistory()
end

local function formatFarmTimestamp(timestamp)
	if type(timestamp) ~= "number" then
		return "N/A"
	end
	local ok, formatted = pcall(os.date, "%Y-%m-%d %H:%M:%S", timestamp)
	return ok and formatted or "N/A"
end

local function formatFarmDuration(seconds)
	seconds = math.max(0, tonumber(seconds) or 0)
	return string.format(
		"%02d:%02d:%02d",
		math.floor(seconds / 3600),
		math.floor(seconds % 3600 / 60),
		math.floor(seconds % 60)
	)
end

local function refreshFarmHistoryUI()
	if farmSummaryLabel then
		local last = farmHistory[1]
		if last then
			farmSummaryLabel.Text = string.format(
				"Started: %s\nStopped: %s\nDuration: %s\nStop reason: %s",
				formatFarmTimestamp(last.startedAt),
				formatFarmTimestamp(last.stoppedAt),
				formatFarmDuration(last.duration),
				tostring(last.reason or last.status or "Unknown")
			)
		else
			farmSummaryLabel.Text = "No completed farm session recorded yet. Start and stop a farm run to create your first entry."
		end
	end

	if farmHistoryContainer then
		for _, child in ipairs(farmHistoryContainer:GetChildren()) do
			if child:IsA("Frame") and child.Name == "FarmHistoryEntry" then
				child:Destroy()
			end
		end

		for index, entry in ipairs(farmHistory) do
			local item = Instance.new("Frame")
			item.Name = "FarmHistoryEntry"
			item.Size = UDim2.new(1, -8, 0, 76)
			item.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
			item.BackgroundTransparency = 0.05
			item.BorderSizePixel = 0
			item.LayoutOrder = index
			item.ZIndex = 54
			item.Parent = farmHistoryContainer
			applyCornerRadius(item, 9)
			createUIStroke(item, Color3.fromRGB(245, 245, 245), 1, 0.5)

			local heading = Instance.new("TextLabel")
			heading.BackgroundTransparency = 1
			heading.Position = UDim2.fromOffset(12, 7)
			heading.Size = UDim2.new(1, -24, 0, 18)
			heading.Font = Enum.Font.GothamBold
			heading.Text = string.format("SESSION %02d  •  %s", index, tostring(entry.status or "Stopped"):upper())
			heading.TextSize = 11
			heading.TextColor3 = Color3.fromRGB(20, 20, 20)
			heading.TextXAlignment = Enum.TextXAlignment.Left
			heading.ZIndex = 55
			heading.Parent = item

			local details = Instance.new("TextLabel")
			details.BackgroundTransparency = 1
			details.Position = UDim2.fromOffset(12, 29)
			details.Size = UDim2.new(1, -24, 0, 38)
			details.Font = Enum.Font.Gotham
			details.Text = string.format(
				"%s  →  %s\nDuration: %s  •  %s",
				formatFarmTimestamp(entry.startedAt),
				formatFarmTimestamp(entry.stoppedAt),
				formatFarmDuration(entry.duration),
				tostring(entry.reason or "Unknown")
			)
			details.TextSize = 9
			details.TextColor3 = Color3.fromRGB(235, 235, 235)
			details.TextXAlignment = Enum.TextXAlignment.Left
			details.TextYAlignment = Enum.TextYAlignment.Top
			details.TextWrapped = true
			details.ZIndex = 55
			details.Parent = item
		end

		if #farmHistory == 0 then
			local empty = Instance.new("TextLabel")
			empty.Name = "FarmHistoryEmptyState"
			empty.BackgroundTransparency = 1
			empty.Size = UDim2.new(1, -20, 0, 54)
			empty.Position = UDim2.fromOffset(10, 8)
			empty.Font = Enum.Font.Gotham
			empty.Text = "No saved sessions yet.\nYour completed farm runs will appear here."
			empty.TextSize = 10
			empty.TextColor3 = Color3.fromRGB(235, 235, 235)
			empty.TextWrapped = true
			empty.ZIndex = 55
			empty.Parent = farmHistoryContainer
		end

		local layout = farmHistoryContainer:FindFirstChildOfClass("UIListLayout")
		if layout then
			task.defer(function()
				if farmHistoryContainer and farmHistoryContainer.Parent then
					farmHistoryContainer.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
				end
			end)
		end
	end
end

local function startFarmSession()
	currentFarmSession = { startedAt = os.time(), status = "Running" }
	saveFarmHistory()
	refreshFarmHistoryUI()
end

local function stopFarmSession(reason)
	if not currentFarmSession then
		return
	end
	local stoppedAt = os.time()
	currentFarmSession.stoppedAt = stoppedAt
	currentFarmSession.duration = math.max(0, stoppedAt - currentFarmSession.startedAt)
	currentFarmSession.reason = reason or "Automatic stop"
	currentFarmSession.status = "Stopped"
	table.insert(farmHistory, 1, currentFarmSession)
	currentFarmSession = nil
	trimFarmHistory()
	saveFarmHistory()
	refreshFarmHistoryUI()
end

loadFarmHistory()
if isFarmingActive then
	startFarmSession()
end

-- Start/Stop Farm toggle button
local setFarmingState
do
	local farmToggleRow = Instance.new("Frame")
	farmToggleRow.Size = UDim2.new(1, 0, 0, 34)
	farmToggleRow.Position = UDim2.new(0, 0, 0, 218)
	farmToggleRow.BackgroundTransparency = 1
	farmToggleRow.ZIndex = 51
	farmToggleRow.Parent = scriptsPage

	local farmToggleButton = Instance.new("TextButton")
	farmToggleButton.Size = UDim2.new(1, 0, 1, 0)
	farmToggleButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	farmToggleButton.BorderSizePixel = 0
	farmToggleButton.Text = "Stop Farm"
	farmToggleButton.Font = Enum.Font.GothamBold
	farmToggleButton.TextSize = 13
	farmToggleButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	farmToggleButton.AutoButtonColor = false
	farmToggleButton.ZIndex = 52
	farmToggleButton.Parent = farmToggleRow
	applyCornerRadius(farmToggleButton, 9)

	setFarmingState = function(enabled, stopReason)
		local wasActive = isFarmingActive
		isFarmingActive = enabled
		if enabled and not wasActive then
			startFarmSession()
		elseif not enabled and wasActive then
			stopFarmSession(stopReason or "Automatic stop")
		end

		if enabled then
			farmToggleButton.Text = "Stop Farm"
			playTween(farmToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.2)
		else
			farmToggleButton.Text = "Start Farm"
			playTween(farmToggleButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.2)
		end
	end

	farmToggleButton.MouseButton1Click:Connect(function()
		if isFarmingActive then
			setFarmingState(false, "Manual stop")
		else
			setFarmingState(true)
		end
	end)

	farmToggleButton.MouseEnter:Connect(function()
		playTween(farmToggleButton, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }, 0.15)
	end)

	farmToggleButton.MouseLeave:Connect(function()
		if isFarmingActive then
			playTween(farmToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.15)
		else
			playTween(farmToggleButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.15)
		end
	end)
end

setFarmingState(isFarmingActive)

-- Dedicated Farm History Page UI
do
	local pageTitle = Instance.new("TextLabel")
	pageTitle.Name = "FarmHistoryPageTitle"
	pageTitle.Position = UDim2.fromOffset(20, 16)
	pageTitle.Size = UDim2.new(1, -40, 0, 28)
	pageTitle.BackgroundTransparency = 1
	pageTitle.Font = Enum.Font.GothamBold
	pageTitle.Text = "FARM HISTORY"
	pageTitle.TextSize = 20
	pageTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
	pageTitle.TextXAlignment = Enum.TextXAlignment.Left
	pageTitle.ZIndex = 53
	pageTitle.Parent = historyPage

	local pageSubtitle = Instance.new("TextLabel")
	pageSubtitle.Position = UDim2.fromOffset(20, 46)
	pageSubtitle.Size = UDim2.new(1, -40, 0, 22)
	pageSubtitle.BackgroundTransparency = 1
	pageSubtitle.Font = Enum.Font.Gotham
	pageSubtitle.Text = "Your latest farm run and saved session records"
	pageSubtitle.TextSize = 10
	pageSubtitle.TextColor3 = Color3.fromRGB(235, 235, 235)
	pageSubtitle.TextXAlignment = Enum.TextXAlignment.Left
	pageSubtitle.ZIndex = 53
	pageSubtitle.Parent = historyPage

	local summaryCard = Instance.new("Frame")
	summaryCard.Name = "LastFarmSummaryCard"
	summaryCard.Position = UDim2.fromOffset(18, 78)
	summaryCard.Size = UDim2.new(1, -36, 0, 116)
	summaryCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	summaryCard.BackgroundTransparency = 0.5
	summaryCard.BorderSizePixel = 0
	summaryCard.ZIndex = 52
	summaryCard.Parent = historyPage
	applyCornerRadius(summaryCard, 11)
	createUIStroke(summaryCard, Color3.fromRGB(245, 245, 245), 1, 0.3)

	local summaryTitle = Instance.new("TextLabel")
	summaryTitle.Position = UDim2.fromOffset(13, 8)
	summaryTitle.Size = UDim2.new(1, -26, 0, 18)
	summaryTitle.BackgroundTransparency = 1
	summaryTitle.Font = Enum.Font.GothamBold
	summaryTitle.Text = "LAST FARM SESSION"
	summaryTitle.TextSize = 11
	summaryTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
	summaryTitle.TextXAlignment = Enum.TextXAlignment.Left
	summaryTitle.ZIndex = 53
	summaryTitle.Parent = summaryCard

	local summary = Instance.new("TextLabel")
	summary.Name = "LastFarmSummary"
	summary.Position = UDim2.fromOffset(13, 31)
	summary.Size = UDim2.new(1, -26, 1, -39)
	summary.BackgroundTransparency = 1
	summary.Font = Enum.Font.GothamMedium
	summary.Text = "No completed farm session recorded yet."
	summary.TextSize = 9
	summary.TextColor3 = Color3.fromRGB(235, 235, 235)
	summary.TextXAlignment = Enum.TextXAlignment.Left
	summary.TextYAlignment = Enum.TextYAlignment.Top
	summary.TextWrapped = true
	summary.ZIndex = 53
	summary.Parent = summaryCard
	farmSummaryLabel = summary

	local historyHeading = Instance.new("TextLabel")
	historyHeading.Position = UDim2.fromOffset(20, 207)
	historyHeading.Size = UDim2.new(1, -40, 0, 20)
	historyHeading.BackgroundTransparency = 1
	historyHeading.Font = Enum.Font.GothamBold
	historyHeading.Text = "SESSION LOG  •  LAST 10"
	historyHeading.TextSize = 10
	historyHeading.TextColor3 = Color3.fromRGB(235, 235, 235)
	historyHeading.TextXAlignment = Enum.TextXAlignment.Left
	historyHeading.ZIndex = 53
	historyHeading.Parent = historyPage

	local historyScroll = Instance.new("ScrollingFrame")
	historyScroll.Name = "FarmHistoryScroll"
	historyScroll.Position = UDim2.fromOffset(18, 232)
	historyScroll.Size = UDim2.new(1, -36, 1, -248)
	historyScroll.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
	historyScroll.BackgroundTransparency = 0.5
	historyScroll.BorderSizePixel = 0
	historyScroll.ScrollBarThickness = 4
	historyScroll.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245)
	historyScroll.ScrollingDirection = Enum.ScrollingDirection.Y
	historyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	historyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	historyScroll.Active = true
	historyScroll.ZIndex = 52
	historyScroll.Parent = historyPage
	applyCornerRadius(historyScroll, 9)
	createUIStroke(historyScroll, Color3.fromRGB(245, 245, 245), 1, 0.55)

	local historyLayout = Instance.new("UIListLayout")
	historyLayout.Padding = UDim.new(0, 8)
	historyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	historyLayout.Parent = historyScroll

	local historyPadding = Instance.new("UIPadding")
	historyPadding.PaddingTop = UDim.new(0, 7)
	historyPadding.PaddingBottom = UDim.new(0, 7)
	historyPadding.PaddingLeft = UDim.new(0, 4)
	historyPadding.PaddingRight = UDim.new(0, 4)
	historyPadding.Parent = historyScroll

	farmHistoryContainer = historyScroll
	refreshFarmHistoryUI()
end

-- Hop Server & 3D Render toggle row
local manualHopButton
do
	local actionRow = Instance.new("Frame")
	actionRow.Size = UDim2.new(1, 0, 0, 34)
	actionRow.Position = UDim2.new(0, 0, 0, 260)
	actionRow.BackgroundTransparency = 1
	actionRow.ZIndex = 51
	actionRow.Parent = scriptsPage

	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 10)
	rowLayout.Parent = actionRow

	manualHopButton = Instance.new("TextButton")
	manualHopButton.Size = UDim2.new(0.66666666666666663, -5, 1, 0)
	manualHopButton.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
	manualHopButton.BorderSizePixel = 0
	manualHopButton.Text = "Hop Server"
	manualHopButton.Font = Enum.Font.GothamBold
	manualHopButton.TextSize = 13
	manualHopButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	manualHopButton.AutoButtonColor = false
	manualHopButton.LayoutOrder = 1
	manualHopButton.ZIndex = 52
	manualHopButton.Parent = actionRow
	applyCornerRadius(manualHopButton, 9)
	createUIStroke(manualHopButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

	manualHopButton.MouseEnter:Connect(function()
		playTween(manualHopButton, { BackgroundColor3 = Color3.fromRGB(35, 35, 45) }, 0.15)
	end)
	manualHopButton.MouseLeave:Connect(function()
		playTween(manualHopButton, { BackgroundColor3 = Color3.fromRGB(25, 25, 32) }, 0.15)
	end)

	local renderToggleButton = Instance.new("TextButton")
	renderToggleButton.Size = UDim2.new(0.33333333333333331, -5, 1, 0)
	renderToggleButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	renderToggleButton.BorderSizePixel = 0
	renderToggleButton.Text = "Render: Off"
	renderToggleButton.Font = Enum.Font.GothamBold
	renderToggleButton.TextSize = 11
	renderToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	renderToggleButton.AutoButtonColor = false
	renderToggleButton.LayoutOrder = 2
	renderToggleButton.ZIndex = 52
	renderToggleButton.Parent = actionRow
	applyCornerRadius(renderToggleButton, 9)

	local renderEnabled = getgenv().renderEnabled ~= nil and getgenv().renderEnabled or false

	local function setRenderEnabled(enabled)
		renderEnabled = enabled
		getgenv().renderEnabled = enabled

		if enabled then
			renderToggleButton.Text = "Render: On"
			playTween(renderToggleButton, { BackgroundColor3 = Color3.fromRGB(25, 25, 32) }, 0.18)
			pcall(function()
				RunService:Set3dRenderingEnabled(true)
			end)
		else
			renderToggleButton.Text = "Render: Off"
			playTween(renderToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.18)
			pcall(function()
				RunService:Set3dRenderingEnabled(false)
			end)
		end
	end

	renderToggleButton.MouseButton1Click:Connect(function()
		setRenderEnabled(not renderEnabled)
	end)

	setRenderEnabled(getgenv().renderEnabled ~= nil and getgenv().renderEnabled or false)
end

-- Footer credits
local footerDivider = Instance.new("Frame")
footerDivider.Size = UDim2.new(1, 0, 0, 1)
footerDivider.Position = UDim2.new(0, 0, 0, 300)
footerDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
footerDivider.BackgroundTransparency = 0.9
footerDivider.BorderSizePixel = 0
footerDivider.ZIndex = 51
footerDivider.Parent = scriptsPage

local creditLabel = Instance.new("TextLabel")
creditLabel.Size = UDim2.new(1, 0, 0, 18)
creditLabel.Position = UDim2.new(0, 0, 0, 306)
creditLabel.BackgroundTransparency = 1
creditLabel.Text = "Made by: lowkw1se  ·  Team: greenwareteam"
creditLabel.Font = Enum.Font.GothamMedium
creditLabel.TextSize = 10
creditLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
creditLabel.TextXAlignment = Enum.TextXAlignment.Center
creditLabel.TextScaled = false
creditLabel.ZIndex = 51
creditLabel.Parent = scriptsPage
createUIGradient(creditLabel, Color3.fromRGB(235, 235, 235), Color3.fromRGB(235, 235, 235), 0)

-- Splash animation & main window reveal
for _, descendant in ipairs(mainWindow:GetDescendants()) do
	if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
		descendant.TextTransparency = 1
	end
end

task.spawn(function()
	playTween(splashFrame, { BackgroundTransparency = 0 }, 0.5)
	task.wait(0.05)
	playTween(splashImage, { ImageTransparency = 0 }, 0.4)
	task.wait(0.15)
	playTween(splashTitle, { TextTransparency = 0 }, 0.4)
	task.wait(1.1)

	local fadeOutTween = playTween(splashFrame, { BackgroundTransparency = 1 }, 0.4)
	playTween(splashImage, { ImageTransparency = 1 }, 0.3)
	playTween(splashTitle, { TextTransparency = 1 }, 0.3)
	fadeOutTween.Completed:Wait()

	splashFrame.Visible = false
	mainWindow.Visible = true
	mainWindow.BackgroundTransparency = 0.5
	mainWindow.Size = UDim2.new(0, 0, 0, 0)
	playTween(mainWindow, { Size = UDim2.new(0, 700, 0, 400) }, 0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.wait(0.45)

	local textObjects = {}
	for _, descendant in ipairs(mainWindow:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			table.insert(textObjects, descendant)
		end
	end

	for index, textObj in ipairs(textObjects) do
		task.spawn(function()
			task.wait((index - 1) * 0.015)
			playTween(textObj, { TextTransparency = 0 }, 0.35)
		end)
	end

	task.wait(0.6)
	splashFrame:Destroy()
end)

-- Secondary viewport scale
do
	local secondaryScale = Instance.new("UIScale")
	secondaryScale.Parent = mainWindow
	local scaleFactor = 0.55

	local function refreshSecondaryScale()
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		local viewportSize = currentCamera.ViewportSize
		secondaryScale.Scale = math.min(
			viewportSize.X * scaleFactor / baseScaleRefWidth,
			viewportSize.Y * scaleFactor / baseScaleRefHeight,
			1
		)
	end

	refreshSecondaryScale()

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		refreshSecondaryScale()
		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshSecondaryScale)
		end
	end)

	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshSecondaryScale)
	end
end

-- Disable PlayerList / Capture UI
local function suppressCoreGuiElements()
	local CoreGui = game:GetService("CoreGui")
	local StarterGui = game:GetService("StarterGui")

	for _, guiName in ipairs({ "CaptureManager", "CaptureOverlay", "PlayerList" }) do
		pcall(function()
			local found = CoreGui:FindFirstChild(guiName)
			if found then
				found:Destroy()
			end
		end)
	end

	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
end

task.spawn(function()
	suppressCoreGuiElements()
	while true do
		suppressCoreGuiElements()
		task.wait(0.3)
	end
end)

suppressCoreGuiElements()

-- Farm telemetry & combat automation state
getgenv().TimeFarmed = getgenv().TimeFarmed or 0

local savedCarriedKills = getgenv().SavedCarriedKills or 0
local savedEmotes = getgenv().SavedEmotes or 0
local savedSessionStart = getgenv().SavedSessionStart or os.time()

local sessionKills = 0
local killsPerHour = 0
local baselineKillsOffset = 0
local totalKillsValue = 0
local killsSinceScriptStart = 0

local isLockingTarget = false
local lockedAnchorCFrame = nil
local currentTargetPlayer = nil
local isAttackingMove = false
local isUltActive = false
local isUsingUltActivation = false
local isPurpleComboActive = false

local sendWebhookReport, findBestTarget, doHopServer

do
	local isSkill2ReadyWindow = false
	local ultActivationCount = 0
	local localPlayer = Players.LocalPlayer
	local currentCamera = workspace.CurrentCamera

	local statsContainer = localPlayer
	if localPlayer:FindFirstChild("leaderstats") and localPlayer.leaderstats:FindFirstChild("Total Kills") then
		statsContainer = localPlayer.leaderstats
	end

	sendWebhookReport = function()
		if not settingsData.webhookUrl or settingsData.webhookUrl == "" then
			return false
		end

		local playerName = localPlayer and localPlayer.Name or "Unknown"
		local timerText = statValueLabels.timer and statValueLabels.timer.Text or "00:00:00"

		local payload = {
			embeds = {
				{
					title = "LowkHub Public Farm",
					color = 0,
					description = string.format(
						"**User:** ||%s||\n**Kills farmed:** %s\n**Emotes unlocked:** %s\n**Total kills:** %s\n**Kill / hr:** %s\n**Time farmed:** %s",
						playerName,
						tostring(sessionKills),
						tostring(savedEmotes),
						tostring(totalKillsValue),
						tostring(killsPerHour),
						timerText
					),
					timestamp = DateTime.now():ToIsoDate(),
				},
			},
		}

		local reqFunc = (type(request) == "function" and request)
			or (type(http_request) == "function" and http_request)
			or (syn and type(syn.request) == "function" and syn.request)

		if not reqFunc then
			warn("Webhook request function unavailable in executor")
			return false
		end

		local ok, result = pcall(function()
			return reqFunc({
				Url = settingsData.webhookUrl,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode(payload),
			})
		end)

		if not ok then
			warn("Webhook request failed: " .. tostring(result))
		end

		return ok, result
	end

	testWebhookButton.MouseButton1Click:Connect(sendWebhookReport)

	-- Void floor safety platform
	workspace.FallenPartsDestroyHeight = 0 / 0
	workspace:GetPropertyChangedSignal("FallenPartsDestroyHeight"):Connect(function()
		local height = workspace.FallenPartsDestroyHeight
		if height == height then
			workspace.FallenPartsDestroyHeight = 0 / 0
		end
	end)

	local safetyFloor = Instance.new("Part")
	safetyFloor.CFrame = CFrame.new(0, -10008, 0)
	safetyFloor.Anchored = true
	safetyFloor.Size = Vector3.new(2048, 10, 2048)
	safetyFloor.Transparency = 0.5
	safetyFloor.CanCollide = true
	safetyFloor.Name = HttpService:GenerateGUID()
	safetyFloor.Parent = workspace

	local trackedHealth = 100
	local healthChangedConn = nil
	local floorFollowConn = nil

	local function bindCharacterSafety(character)
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 3)
		local rootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 3)
		if not humanoid or not rootPart then
			return
		end

		trackedHealth = humanoid.Health

		if floorFollowConn then
			floorFollowConn:Disconnect()
			floorFollowConn = nil
		end
		if healthChangedConn then
			healthChangedConn:Disconnect()
			healthChangedConn = nil
		end

		floorFollowConn = RunService.RenderStepped:Connect(function()
			local currentRoot = character:FindFirstChild("HumanoidRootPart")
			if currentRoot then
				trackedHealth = humanoid.Health
				safetyFloor.CFrame = CFrame.new(currentRoot.Position.X, -10008, currentRoot.Position.Z)
			end
		end)

		healthChangedConn = humanoid.HealthChanged:Connect(function(newHealth)
			local currentRoot = character:FindFirstChild("HumanoidRootPart")
			if newHealth <= 0 and currentRoot and currentRoot.CFrame.Y <= 0 then
				humanoid.Health = trackedHealth
			end
		end)
	end

	bindCharacterSafety(localPlayer.Character)
	localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		bindCharacterSafety(character)
	end)

	-- MovingExclusion folder protection
	local exclusionConnections = {}
	local ownedExclusions = setmetatable({}, { __mode = "k" })

	local function ensureMovingExclusion(parent)
		if not parent then
			return nil
		end
		local existing = parent:FindFirstChild("MovingExclusion")
		if existing then
			return existing
		end
		local folder = Instance.new("Folder")
		folder.Name = "MovingExclusion"
		pcall(function()
			folder:SetAttribute("ZKAYOwned", true)
		end)
		folder.Parent = parent
		ownedExclusions[folder] = true
		return folder
	end

	local function bindMovingExclusion(character)
		if not character then
			return
		end
		ensureMovingExclusion(character)
		local conn = character.ChildRemoved:Connect(function(child)
			if child.Name == "MovingExclusion" then
				task.defer(ensureMovingExclusion, character)
			end
		end)
		table.insert(exclusionConnections, conn)
	end

	bindMovingExclusion(localPlayer.Character)
	table.insert(exclusionConnections, localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		bindMovingExclusion(character)
	end))

	-- Desync & invisibility rig
	local isProcessingDesyncStep = false
	local invisAnimTrack = nil
	local invisBoundHumanoid = nil
	local savedPreDesyncCFrame = nil
	local invisTransparencyConns = {}

	local invisRigModel = Instance.new("Model")
	invisRigModel.Parent = workspace
	local invisDummyHumanoid = Instance.new("Humanoid")
	invisDummyHumanoid.Parent = invisRigModel
	local invisAnchorPart = Instance.new("Part")
	invisAnchorPart.Name = "HumanoidRootPart"
	invisAnchorPart.CanCollide = false
	invisAnchorPart.Transparency = 1
	invisAnchorPart.Anchored = true
	invisAnchorPart.Size = Vector3.new(2, 2, 1)
	invisAnchorPart.Parent = invisRigModel

	getgenv().InvisHumanoid = invisDummyHumanoid
	getgenv().InvisPart30 = invisAnchorPart

	local invisEnabled = false

	local function disableInvisibility()
		if not invisEnabled then
			return
		end
		invisEnabled = false
		getgenv().InvisActive = false
		isProcessingDesyncStep = false

		if invisAnimTrack then
			pcall(function()
				if invisAnimTrack.IsPlaying then
					invisAnimTrack:Stop()
				end
			end)
			invisAnimTrack = nil
		end

		invisBoundHumanoid = nil
		local character = localPlayer.Character
		if character then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart and savedPreDesyncCFrame then
				pcall(function()
					rootPart.CFrame = savedPreDesyncCFrame
				end)
			end
			savedPreDesyncCFrame = nil

			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				pcall(function()
					workspace.CurrentCamera.CameraSubject = humanoid
				end)
			end

			pcall(function()
				character:SetAttribute("NoHeadLerp", false)
			end)

			for _, conn in pairs(invisTransparencyConns) do
				pcall(function()
					conn:Disconnect()
				end)
			end
			invisTransparencyConns = {}

			for _, descendant in pairs(character:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
					descendant.LocalTransparencyModifier = 0
				end
			end
		end
	end

	local function resetInvisibilityTrack()
		if invisAnimTrack then
			pcall(function()
				if invisAnimTrack.IsPlaying then
					invisAnimTrack:Stop()
				end
			end)
			invisAnimTrack = nil
		end
		invisBoundHumanoid = nil
		savedPreDesyncCFrame = nil
		isProcessingDesyncStep = false
	end

	local function applyPartInvisModifier(part)
		if not part:IsA("BasePart") then
			return
		end
		if part.Name == "HumanoidRootPart" or part.Transparency == 1 or part.Name:lower():find("hitbox") then
			return
		end
		part.LocalTransparencyModifier = 0.5

		local conn = part:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
			if not invisEnabled then
				return
			end
			if part.LocalTransparencyModifier ~= 0.5 then
				part.LocalTransparencyModifier = 0.5
			end
		end)
		table.insert(invisTransparencyConns, conn)
	end

	local function bindCharacterInvisibility(character)
		for _, descendant in pairs(character:GetDescendants()) do
			applyPartInvisModifier(descendant)
		end
		local conn = character.DescendantAdded:Connect(function(descendant)
			if invisEnabled then
				applyPartInvisModifier(descendant)
			end
		end)
		table.insert(invisTransparencyConns, conn)
	end

	local function toggleInvisibility()
		if invisEnabled then
			disableInvisibility()
			return
		end
		local character = localPlayer.Character
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart then
			return
		end

		invisEnabled = true
		getgenv().InvisActive = true
		isProcessingDesyncStep = false
		bindCharacterInvisibility(character)
	end

	RunService.Heartbeat:Connect(function()
		if not isFarmingActive then
			return
		end
		if isUltActive or isPurpleComboActive then
			getgenv().desync = nil
		end

		local hasDesyncOverride = getgenv().desync ~= nil
		if not invisEnabled and not hasDesyncOverride then
			return
		end
		if isProcessingDesyncStep then
			return
		end
		isProcessingDesyncStep = true

		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not character or not humanoid or not rootPart then
			isProcessingDesyncStep = false
			return
		end

		if humanoid.Health <= 0 then
			if invisEnabled then
				task.spawn(resetInvisibilityTrack)
			end
			isProcessingDesyncStep = false
			return
		end

		local originalCFrame = rootPart.CFrame
		local originalVelocity = rootPart.Velocity
		savedPreDesyncCFrame = originalCFrame

		local camera = workspace.CurrentCamera
		local canUseDesyncCFrame = hasDesyncOverride and not character:FindFirstChild("AbsoluteImmortal")
		local desyncCFrame = canUseDesyncCFrame and getgenv().desync.CFrame or nil

		if desyncCFrame then
			local shouldLockCameraToDummy = camera and not (invisEnabled and not hasDesyncOverride)
			if shouldLockCameraToDummy then
				character:SetAttribute("NoHeadLerp", true)
				camera.CameraSubject = invisDummyHumanoid
			end

			if isLockingTarget and lockedAnchorCFrame then
				invisAnchorPart.CFrame = lockedAnchorCFrame
			else
				invisAnchorPart.CFrame = originalCFrame
			end

			rootPart.CFrame = desyncCFrame
		end

		local activeTrack = nil
		if invisEnabled then
			if invisBoundHumanoid ~= humanoid then
				if invisAnimTrack then
					pcall(function()
						if invisAnimTrack.IsPlaying then
							invisAnimTrack:Stop()
						end
						invisAnimTrack:Destroy()
					end)
					invisAnimTrack = nil
				end
				invisBoundHumanoid = humanoid
			end

			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				if not invisAnimTrack or invisAnimTrack.Parent == nil then
					local anim = Instance.new("Animation")
					anim.AnimationId = "rbxassetid://71181015443030"
					invisAnimTrack = animator:LoadAnimation(anim)
					invisAnimTrack.Priority = Enum.AnimationPriority.Action4
					invisAnimTrack:Play()
					invisAnimTrack:AdjustSpeed(0)
					invisAnimTrack:AdjustWeight(2e9)
				end
				activeTrack = invisAnimTrack
				activeTrack.TimePosition = 13.45
			end
		end

		RunService.RenderStepped:Wait()
		invisDummyHumanoid.CameraOffset = humanoid.CameraOffset

		if activeTrack and activeTrack.IsPlaying then
			pcall(function()
				activeTrack:Stop()
			end)
		end

		if desyncCFrame then
			if isLockingTarget and lockedAnchorCFrame then
				rootPart.CFrame = lockedAnchorCFrame
			else
				local alignToCamera = camera
					and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
					and not hasDesyncOverride
					and not (invisEnabled and not hasDesyncOverride)

				if alignToCamera then
					local look = camera.CFrame.LookVector
					local flatLook = Vector3.new(look.X, 0, look.Z)
					if flatLook.Magnitude > 0.001 then
						rootPart.CFrame = CFrame.new(originalCFrame.Position, originalCFrame.Position + flatLook)
					else
						rootPart.CFrame = originalCFrame
					end
				else
					rootPart.CFrame = originalCFrame
				end
			end
		end

		rootPart.Velocity = originalVelocity
		isProcessingDesyncStep = false
	end)

	toggleInvisibility()

	-- Visual afterimage & transparency helper for character
	task.spawn(function()
		local function watchCharacterVisuals(character)
			while true do
				task.wait()
				if localPlayer.Character == character
					and character:FindFirstChild("HumanoidRootPart")
					and character:FindFirstChildOfClass("Humanoid") then
					break
				end
				if localPlayer.Character ~= character then
					return
				end
			end

			local rootPart = character:FindFirstChild("HumanoidRootPart")

			task.spawn(function()
				while task.wait() and (not localPlayer.Character or localPlayer.Character == character) do
					if getgenv().desync and not character:FindFirstChild("AbsoluteImmortal") then
						local spawnedEffects = {}

						local ok1, afterimage = pcall(function()
							return ReplicatedStorage.Resources.NinjaUlt.Afterimage_Despawn:Clone()
						end)
						local ok2, tpEffect = pcall(function()
							return ReplicatedStorage.Resources.VanishingKick.tpthing:Clone()
						end)

						if ok1 and afterimage then
							afterimage.Parent = rootPart
							spawnedEffects[1] = afterimage
							for _, child in pairs(afterimage:GetChildren()) do
								if child:IsA("ParticleEmitter") then
									child.Enabled = true
									child.Rate = 100
								end
							end
						end

						if ok2 and tpEffect then
							tpEffect.Parent = rootPart
							spawnedEffects[2] = tpEffect
							tpEffect.Enabled = true
							tpEffect.Rate = 100
						end

						while true do
							if spawnedEffects[1] and spawnedEffects[1].Parent then
								spawnedEffects[1].CFrame = rootPart.CFrame
							end
							RunService.RenderStepped:Wait()
							if not (not getgenv().desync or character:FindFirstChild("AbsoluteImmortal")) then
								continue
							end
							break
						end

						for _, effect in pairs(spawnedEffects) do
							pcall(function()
								effect:Destroy()
							end)
						end
					end
				end
			end)

			task.spawn(function()
				for _, descendant in pairs(character:GetDescendants()) do
					if descendant:IsA("BasePart")
						and descendant ~= rootPart
						and descendant.Transparency ~= 1
						and not descendant.Name:lower():find("hitbox") then
						task.spawn(function()
							while task.wait() and (not localPlayer.Character or localPlayer.Character == character) do
								if descendant and (invisEnabled or (getgenv().desync and not character:FindFirstChild("AbsoluteImmortal"))) then
									descendant.Transparency = 0.5

									while true do
										RunService.RenderStepped:Wait()
										local shouldStayTranslucent = invisEnabled
											or (getgenv().desync ~= nil and not character:FindFirstChild("AbsoluteImmortal"))
										local characterSwitched = localPlayer.Character ~= nil and localPlayer.Character ~= character
										if not shouldStayTranslucent or characterSwitched then
											break
										end
									end

									descendant.Transparency = 0
								end
							end
						end)
					end
				end
			end)
		end

		if localPlayer.Character then
			task.spawn(watchCharacterVisuals, localPlayer.Character)
		end

		localPlayer.CharacterAdded:Connect(function(character)
			task.spawn(watchCharacterVisuals, character)
		end)
	end)

	-- Lighting & low-graphics optimizations
	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	local function safeConnect(signal, callback)
		pcall(function()
			signal:Connect(callback)
		end)
	end

	local graphicsTweaks = {
		function()
			local accentColor = Color3.fromRGB(0, 85, 190)

			local function tintEffect(effect)
				if effect:IsA("Trail") then
					effect.Color = ColorSequence.new(accentColor)
					effect.Texture = ""
					effect.LightEmission = 0.8
				elseif effect:IsA("ParticleEmitter") then
					effect.Color = ColorSequence.new(accentColor)
					effect.LightEmission = 0.75
				end
			end

			local function scanCharacterEffects(character)
				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") then
						tintEffect(descendant)
					end
				end
				safeConnect(character.DescendantAdded, function(descendant)
					if descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") then
						tintEffect(descendant)
					end
				end)
			end

			if localPlayer.Character then
				scanCharacterEffects(localPlayer.Character)
			end
			safeConnect(localPlayer.CharacterAdded, scanCharacterEffects)
		end,
		function()
			local skyboxIds = {
				Bk = 92959017845968,
				Ft = 129304841254693,
				Lf = 129249062260004,
				Rt = 117319232583147,
				Up = 121193772599100,
				Dn = 115022734343595,
			}

			for _, child in ipairs(Lighting:GetChildren()) do
				if child:IsA("Sky") then
					child:Destroy()
				end
			end

			local sky = Instance.new("Sky")
			for face, assetId in pairs(skyboxIds) do
				sky["Skybox" .. face] = "rbxassetid://" .. assetId
			end
			sky.Parent = Lighting
		end,
		function()
			Lighting.ClockTime = 12
			Lighting.GlobalShadows = false
			Lighting.Brightness = 0.8
			Lighting.ExposureCompensation = -0.2
			Lighting.FogStart = 9e9
			Lighting.FogEnd = 9e9

			for _, child in ipairs(Lighting:GetChildren()) do
				if child:IsA("PostEffect") or child:IsA("SunRaysEffect") then
					child.Enabled = false
				end
			end
		end,
		function()
			safeConnect(Workspace.DescendantAdded, function(descendant)
				if descendant:IsA("Smoke") then
					descendant:Destroy()
				elseif descendant:IsA("ParticleEmitter") then
					local ancestorModel = descendant:FindFirstAncestorOfClass("Model")
					if not (ancestorModel and ancestorModel:FindFirstChild("Class") and ancestorModel.Class.Value == "Hero Hunter") then
						descendant:Destroy()
					end
				end
			end)
		end,
		function()
			if not terrain then
				return
			end
			for _, child in ipairs(terrain:GetChildren()) do
				if child:IsA("Clouds") then
					child.Enabled = false
				end
			end
			safeConnect(terrain.ChildAdded, function(child)
				if child:IsA("Clouds") then
					child.Enabled = false
				end
			end)
		end,
		function()
			local function clearCelestialTextures()
				local sky = Lighting:FindFirstChildOfClass("Sky")
				if sky then
					sky.SunAngularSize = 0
					sky.SunTextureId = ""
					sky.MoonAngularSize = 0
					sky.MoonTextureId = ""
				end
			end

			clearCelestialTextures()
			local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmosphere then
				atmosphere.Density = 0
				atmosphere.Haze = 0
				atmosphere.Glare = 0
			end

			safeConnect(Lighting.ChildAdded, function(child)
				if child:IsA("Sky") then
					task.wait()
					clearCelestialTextures()
				elseif child:IsA("Atmosphere") then
					child.Density = 0
					child.Haze = 0
					child.Glare = 0
				end
			end)
		end,
	}

	task.spawn(function()
		local order = { 1, 2, 3, 4, 5, 6 }
		while #order > 0 do
			local pick = math.random(#order)
			pcall(graphicsTweaks[order[pick]])
			table.remove(order, pick)
		end
	end)

	pcall(function()
		if type(settings) == "function" then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end
	end)

	-- Target selection & combat helpers
	local isRagdollDesyncActive = false

	local function resolveCharacter(entity)
		if typeof(entity) == "Instance" then
			if entity:IsA("Player") then
				return entity.Character
			end
			if entity:IsA("Model") then
				return entity
			end
		end
		return nil
	end

	local function getRootPart(character)
		return character and character:FindFirstChild("HumanoidRootPart") or nil
	end

	local function getHumanoid(character)
		return character and character:FindFirstChildOfClass("Humanoid") or nil
	end

	local function getOtherPlayers()
		local list = Players:GetPlayers()
		local selfIndex = table.find(list, localPlayer)
		if selfIndex then
			table.remove(list, selfIndex)
		end
		return list
	end

	local function isPlayingAnimationId(humanoid, animIdPattern)
		if not humanoid then
			return false
		end
		for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
			if track.Animation and track.Animation.AnimationId:match(animIdPattern) then
				return true
			end
		end
		return false
	end

	findBestTarget = function()
		local lowestHealth = math.huge
		local chosenPlayer = nil

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= localPlayer and player ~= currentTargetPlayer then
				local character = player.Character
				local rootPart = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local torso = character and character:FindFirstChild("Torso")

				if rootPart and humanoid and humanoid.Health and torso and torso.Transparency ~= 1 then
					if not isPlayingAnimationId(humanoid, "15128849047")
						and not character:FindFirstChildWhichIsA("ForceField")
						and not (character:GetAttribute("Ulted")
							and (character:GetAttribute("Character") == "Batter" or character:GetAttribute("Character") == "Bald")
							or character:FindFirstChild("Counter")) then
						local pos = rootPart.Position
						if pos.X >= -500 and pos.X <= 800 and pos.Z >= -600 and pos.Z <= 700 then
							local hp = humanoid.Health
							if hp > 0 and hp < lowestHealth then
								lowestHealth = hp
								chosenPlayer = player
							end
						end
					end
				end
			end
		end

		return chosenPlayer
	end

	local function bindCharacterCombat(character)
		local humanoid = character:WaitForChild("Humanoid")

		character.DescendantAdded:Connect(function(descendant)
			if descendant.Name == "Ragdoll" or descendant.Name == "RagdollSim" then
				if not isRagdollDesyncActive and humanoid.Health > 0 and not character:FindFirstChild("ExtraHitbox") then
					task.spawn(function()
						while true do
							isRagdollDesyncActive = true
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							task.wait()
							if descendant.Parent ~= character or humanoid.Health <= 0 then
								break
							end
						end
						isRagdollDesyncActive = false
						getgenv().desync = nil
					end)
				end
			end
		end)

		task.spawn(function()
			local playerGui = localPlayer:WaitForChild("PlayerGui")
			local hotbar = playerGui and playerGui:WaitForChild("Hotbar")
			local backpack = hotbar and hotbar:WaitForChild("Backpack")
			local hotbarSlots = backpack and backpack:WaitForChild("Hotbar")
			local slot2 = hotbarSlots and hotbarSlots:WaitForChild("2")
			local base = slot2 and slot2:WaitForChild("Base")
			if not base then
				return
			end

			base.ChildAdded:Connect(function(child)
				if child.Name == "Cooldown" and localPlayer.Character and localPlayer.Character:GetAttribute("Ulted") then
					task.spawn(function()
						isSkill2ReadyWindow = true
						task.wait(0.05)
						isSkill2ReadyWindow = false
					end)
				end
			end)
		end)

		local retargetAnimIds = {
			["18464351556"] = true,
			["18464372850"] = true,
			["136370737633649"] = true,
		}

		humanoid.AnimationPlayed:Connect(function(track)
			local animId = track.Animation and track.Animation.AnimationId or ""
			if retargetAnimIds[animId:match("%d+")] then
				currentTargetPlayer = findBestTarget()
				return
			end

			local function isPriorityClass(player)
				if not player or not player:IsA("Player") then
					return false
				end
				local char = resolveCharacter(player)
				local classAttr = char and char:GetAttribute("Character")
				if type(classAttr) ~= "string" then
					return false
				end
				local lower = classAttr:lower()
				return lower == "hunter" or lower == "blade" or lower:find("zombie", 1, true) ~= nil
			end

			local function startVelocityZeroLoop(shouldContinue)
				local conn
				conn = RunService.Heartbeat:Connect(function()
					if not shouldContinue() then
						conn:Disconnect()
						return
					end
					local root = getRootPart(resolveCharacter(localPlayer))
					if root then
						root.AssemblyLinearVelocity = Vector3.zero
						root.AssemblyAngularVelocity = Vector3.zero
					end
				end)
				return conn
			end

			local releasePurpleAttachment = false

			if animId:match("18896229321") then
				task.wait(0.01)
				if not isSkill2ReadyWindow then
					return
				end

				releasePurpleAttachment = false
				getgenv().desync = nil
				isPurpleComboActive = true

				task.spawn(function()
					local selfChar = resolveCharacter(localPlayer)
					if not selfChar or selfChar:GetAttribute("Character") ~= "Purple" then
						isPurpleComboActive = false
						return
					end

					local comboDeadline = tick() + 3
					local comboLoopActive = true
					local comboStart = tick()
					local targetFrame = 70
					local frameRate = 30

					local function extractAnimId(idStr)
						return idStr:match("%d+")
					end

					local function findPurpleTrack()
						local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
						local animator = hum and hum:FindFirstChildOfClass("Animator")
						if not animator then
							return nil
						end
						for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
							if extractAnimId(t.Animation.AnimationId) == "18896229321" then
								return t
							end
						end
						return nil
					end

					local function finishPurpleTpCombo()
						comboLoopActive = false
						releasePurpleAttachment = true
						local hum = getHumanoid(resolveCharacter(localPlayer))
						if hum then
							pcall(function()
								hum.AutoRotate = true
							end)
						end
					end

					task.spawn(function()
						while comboLoopActive do
							task.wait()
							local purpleTrack = findPurpleTrack()
							local reachedWindow = not purpleTrack
								or purpleTrack.TimePosition >= (targetFrame / frameRate)
								or tick() >= (comboStart + 2.2)
							if reachedWindow then
								break
							end
						end

						finishPurpleTpCombo()
						local charNow = resolveCharacter(localPlayer)
						local rootNow = charNow and getRootPart(charNow)
						if not rootNow then
							isPurpleComboActive = false
							return
						end

						pcall(function()
							rootNow.AssemblyLinearVelocity = Vector3.zero
							rootNow.AssemblyAngularVelocity = Vector3.zero
							rootNow.CFrame = CFrame.new(150, 441, 32)
						end)
						pcall(function()
							rootNow.AssemblyLinearVelocity = Vector3.zero
							rootNow.AssemblyAngularVelocity = Vector3.zero
							rootNow.CFrame = CFrame.new(150, -10000, 32)
						end)

						task.wait(1.5)
						isPurpleComboActive = false
					end)

					startVelocityZeroLoop(function()
						return comboLoopActive
					end)

					local blacklistedTargets = {}
					local activeComboTarget = nil
					local lastTargetSwitch = tick()

					local function isProtected(char)
						if not char then
							return false
						end
						return char:FindFirstChild("ForceField") ~= nil
							or char:FindFirstChild("AbsoluteImmortal") ~= nil
							or char:FindFirstChild("BeingGrabbed") ~= nil
							or char:FindFirstChild("HunterCounter") ~= nil
							or char:FindFirstChild("AtomicCounter") ~= nil
							or char:FindFirstChild("forcefield") ~= nil
					end

					local function isInvalidTarget(entity)
						local char = resolveCharacter(entity)
						local hum = char and getHumanoid(char)
						local root = char and getRootPart(char)
						if not char or not hum or not root or hum.Health <= 0 then
							return true
						end
						if entity:IsA("Player") then
							if isProtected(char)
								or char:FindFirstChild("Counter")
								or isPlayingAnimationId(hum, "15128849047")
								or (char:GetAttribute("Ulted") and char:GetAttribute("Character") == "Batter") then
								return true
							end
						end
						local pos = root.Position
						return not (pos.X >= -500 and pos.X <= 800 and pos.Z >= -600 and pos.Z <= 700)
					end

					local function isTargetAttacking(entity)
						local hum = getHumanoid(resolveCharacter(entity))
						if not hum then
							return false
						end
						return isPlayingAnimationId(hum, "18896222853") or isPlayingAnimationId(hum, "137434257516014")
					end

					local function getFallbackDummy()
						local dummy = workspace:FindFirstChild("Live") and workspace.Live:FindFirstChild("Weakest Dummy")
						if not dummy then
							return nil
						end
						local hum = getHumanoid(dummy)
						if not hum or hum.Health <= 0 then
							return nil
						end
						return dummy
					end

					local function pickComboTarget(exclude)
						local priorityPool = {}
						local normalPool = {}

						for _, candidate in pairs(getOtherPlayers()) do
							if candidate ~= exclude and not blacklistedTargets[candidate] then
								if not isInvalidTarget(candidate) and not isTargetAttacking(candidate) and getRootPart(resolveCharacter(candidate)) then
									if isPriorityClass(candidate) then
										table.insert(priorityPool, candidate)
									else
										table.insert(normalPool, candidate)
									end
								end
							end
						end

						if #priorityPool > 0 then
							return priorityPool[math.random(1, #priorityPool)]
						end
						if #normalPool > 0 then
							return normalPool[math.random(1, #normalPool)]
						end

						local dummy = getFallbackDummy()
						if dummy and dummy ~= exclude and not blacklistedTargets[dummy] then
							return dummy
						end
						return nil
					end

					activeComboTarget = pickComboTarget(nil)
					lastTargetSwitch = tick()

					while comboLoopActive and track.IsPlaying and tick() < comboDeadline do
						if releasePurpleAttachment then
							break
						end

						RunService.Heartbeat:Wait()
						local now = tick()

						if not activeComboTarget or isInvalidTarget(activeComboTarget) or isTargetAttacking(activeComboTarget) then
							if activeComboTarget then
								blacklistedTargets[activeComboTarget] = true
							end
							activeComboTarget = pickComboTarget(activeComboTarget)
							lastTargetSwitch = now
						elseif now - lastTargetSwitch >= 0.25 then
							activeComboTarget = pickComboTarget(activeComboTarget) or activeComboTarget
							lastTargetSwitch = now
						end

						local selfRoot = getRootPart(resolveCharacter(localPlayer))
						local tRoot = activeComboTarget and getRootPart(resolveCharacter(activeComboTarget))
						if selfRoot and tRoot then
							pcall(function()
								selfRoot.AssemblyLinearVelocity = Vector3.zero
								selfRoot.AssemblyAngularVelocity = Vector3.zero
								selfRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, -2.5)
							end)
						end
					end

					finishPurpleTpCombo()
				end)
			end
		end)
	end

	-- Stats & session timer loops
	task.spawn(function()
		local totalKillsStat = statsContainer:WaitForChild("Total Kills")
		local lastEmoteSpinAttr = localPlayer:GetAttribute("LastEmoteSpin")
		local initialTotalKills = totalKillsStat.Value
		baselineKillsOffset = totalKillsStat.Value - savedCarriedKills

		while true do
			task.wait(0.25)
			totalKillsValue = totalKillsStat.Value
			sessionKills = totalKillsValue - baselineKillsOffset
			killsSinceScriptStart = totalKillsValue - initialTotalKills

			local currentEmoteSpin = localPlayer:GetAttribute("LastEmoteSpin")
			if currentEmoteSpin ~= lastEmoteSpinAttr then
				savedEmotes += 1
				lastEmoteSpinAttr = currentEmoteSpin
			end

			local elapsedSeconds = math.max(os.time() - savedSessionStart, 1)
			killsPerHour = math.floor(sessionKills / (elapsedSeconds / 3600))

			statValueLabels.kills.Text = tostring(sessionKills)
			statValueLabels.kph.Text = tostring(killsPerHour)
			statValueLabels.emotes.Text = tostring(savedEmotes)
			statValueLabels.total.Text = tostring(totalKillsValue)
		end
	end)

	task.spawn(function()
		while true do
			if isFarmingActive then
				local genv = getgenv()
				genv.TimeFarmed = genv.TimeFarmed + 1
			end

			local timeFarmed = getgenv().TimeFarmed
			statValueLabels.timer.Text = string.format(
				"%02d:%02d:%02d",
				math.floor(timeFarmed / 3600),
				math.floor(timeFarmed % 3600 / 60),
				timeFarmed % 60
			)
			task.wait(1)
		end
	end)

	local function bindUltTracker(character)
		character:GetAttributeChangedSignal("Ulted"):Connect(function()
			if localPlayer.Character and localPlayer.Character:GetAttribute("Ulted") then
				ultActivationCount += 1
				print("[LowkHub] Ulted detected, time ulted: " .. tostring(ultActivationCount))
			end
		end)
	end

	localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.5)
		bindCharacterCombat(character)
		bindUltTracker(character)
	end)

	if localPlayer.Character then
		bindCharacterCombat(localPlayer.Character)
		bindUltTracker(localPlayer.Character)
	end

	-- Server hopping & threat/clan detection
	do
		local serverBrowserQuery = {
			{
				QueryV2 = true,
				Page = 1,
				Filters = {
					Countries = { [settingsData.country] = true },
					Tags = {},
					HideFull = true,
					HideTagged = false,
					FriendsOnly = false,
					HidePassword = false,
				},
				limit = 60,
				Category = "Server List",
				Region = settingsData.country,
				Sort = { Keys = { { By = "kills", Dir = "low" } } },
				Search = "",
				notFull = false,
			},
		}

		local function queueRejoinScript()
			local queueFn = queue_on_teleport or (syn and syn.queue_on_teleport)
			if type(queueFn) ~= "function" then
				return
			end
			local scriptPayload = string.format(
				[[getgenv().TimeFarmed=%d
getgenv().SavedCarriedKills=%d
getgenv().SavedEmotes=%d
getgenv().SavedSessionStart=%d
getgenv().renderEnabled=%s
loadstring(game:HttpGet("https://vault.pandauth.com/vss/0cff6a075be18027"))()
]],
				getgenv().TimeFarmed,
				sessionKills,
				savedEmotes,
				savedSessionStart,
				tostring(getgenv().renderEnabled or false)
			)
			pcall(queueFn, scriptPayload)
		end

		local function pickCandidateServer(browserResponse)
			if type(browserResponse) ~= "table" or type(browserResponse.servers) ~= "table" then
				return nil
			end
			local candidates = {}
			for _, server in ipairs(browserResponse.servers) do
				local playerCount = server.players
				if playerCount and playerCount >= 10 and playerCount <= 13 and server.id ~= game.JobId then
					table.insert(candidates, server)
				end
			end
			if #candidates == 0 then
				return nil
			end
			return candidates[math.random(1, #candidates)]
		end

		local isHopping = false
		local manualHopRequested = false
		local threatForcedHop = false

		doHopServer = function()
			if not threatForcedHop and not manualHopRequested and not (autoServerHopEnabled and isFarmingActive) then
				return
			end
			if isHopping then
				return
			end
			isHopping = true

			while not isUltActive and not isPurpleComboActive do
				task.wait()
			end

			queueRejoinScript()
			local rankedFolder = ReplicatedStorage:WaitForChild("Ranked")
			local getBrowserRemote = rankedFolder:WaitForChild("GetServerBrowserData")
			local customServerRemote = rankedFolder:WaitForChild("CustomServerHandler")

			local response = getBrowserRemote:InvokeServer(unpack(serverBrowserQuery))
			task.wait(2)

			if threatForcedHop then
				localPlayer:Kick("[LowkHub] Kicked by force-hop system.")
			end

			task.spawn(function()
				while true do
					print("[LowkHub] Hopping ...")
					if not threatForcedHop then
						response = getBrowserRemote:InvokeServer(unpack(serverBrowserQuery))
					end

					local chosenServer = pickCandidateServer(response)
					if chosenServer then
						if stafforcehop then
							pcall(function()
								TeleportService:TeleportToPlaceInstance(game.PlaceId, chosenServer.id, localPlayer)
							end)
						else
							pcall(function()
								customServerRemote:InvokeServer({
									Action = "JoinServer",
									JobId = chosenServer.id,
									ServerCode = chosenServer.serverCode or "",
									JoinCode = chosenServer.joinCode or "",
									Password = nil,
								})
							end)
						end
					end
					task.wait(3)
				end
			end)
		end

		manualHopButton.MouseButton1Click:Connect(function()
			print("[LowkHub] Hop server manually...")
			manualHopRequested = true
			doHopServer()
		end)

		local flaggedUserIds = {
			422755031, 198131804, 681405668, 3414432341, 339633571, 430966809, 2039323684,
			117723419, 1015595932, 263944298, 112905203, 2284964418, 1266437961, 3120648134,
			1148139861, 1633233654, 3350014406, 971193650, 661273560, 66105529, 77342385,
			167343092, 2055306963, 141984224, 438917845, 1391134999, 1796550069, 255671730,
			3162123826, 1059541187, 1259898795, 31070091, 1041867508, 994994173, 1446694201,
			77525605, 1001242712, 2533866869, 4983064295,
		}

		local function evaluatePlayerThreat(player)
			if player == localPlayer then
				return
			end

			local okGroup, inGroup = pcall(function()
				return player:IsInGroup(12013007)
			end)

			if okGroup and inGroup then
				local okRole, roleName = pcall(function()
					return player:GetRoleInGroup(12013007)
				end)
				local isStaffRole = false
				if okRole and type(roleName) == "string" then
					local lowerRole = roleName:lower()
					isStaffRole = lowerRole:find("moderator") ~= nil
						or lowerRole:find("developer") ~= nil
						or lowerRole:find("contributor") ~= nil
						or lowerRole:find("tester") ~= nil
						or lowerRole:find("owner") ~= nil
						or lowerRole:find("anomaly player") ~= nil
				end
				if isStaffRole then
					setFarmingState(false)
					threatForcedHop = true
					doHopServer()
					return
				end
			end

			for _, blockedId in ipairs(flaggedUserIds) do
				if player.UserId == blockedId then
					setFarmingState(false)
					threatForcedHop = true
					doHopServer()
					return
				end
			end

			local matchedFriends = {}
			for _, blockedId in ipairs(flaggedUserIds) do
				local okFriend, isFriend = pcall(function()
					return player:IsFriendsWith(blockedId)
				end)
				if okFriend and isFriend then
					local okName, username = pcall(function()
						return Players:GetNameFromUserIdAsync(blockedId)
					end)
					if okName then
						local displayName = username
						pcall(function()
							local infos = game:GetService("UserService"):GetUserInfosByUserIdsAsync({ blockedId })
							if infos and infos[1] then
								displayName = infos[1].DisplayName
							end
						end)
						table.insert(matchedFriends, displayName .. "(@" .. username .. ")")
					end
				end
			end

			if #matchedFriends > 0 then
				setFarmingState(false)
				threatForcedHop = true
				doHopServer()
				return
			end

			local pStats = player:FindFirstChild("leaderstats")
			local pKills = pStats and pStats:FindFirstChild("Total Kills") or player:FindFirstChild("Total Kills")

			if pKills and pKills.Value >= 30000 then
				doHopServer()
				return true
			end

			if not pKills then
				local statsConn
				statsConn = player.ChildAdded:Connect(function(child)
					if child.Name == "leaderstats" then
						statsConn:Disconnect()
						local killConn
						killConn = child.ChildAdded:Connect(function(statChild)
							if statChild.Name == "Total Kills" then
								killConn:Disconnect()
								if statChild.Value >= 30000 then
									doHopServer()
									return
								end
								local valConn
								valConn = statChild:GetPropertyChangedSignal("Value"):Connect(function()
									if statChild.Value >= 30000 then
										valConn:Disconnect()
										doHopServer()
									end
								end)
							end
						end)
					end
				end)
				return
			end

			local valConn
			valConn = pKills:GetPropertyChangedSignal("Value"):Connect(function()
				if pKills.Value >= 30000 then
					valConn:Disconnect()
					doHopServer()
				end
			end)
		end

		Players.PlayerAdded:Connect(function(player)
			task.spawn(pcall, evaluatePlayerThreat, player)
		end)

		for _, player in pairs(Players:GetPlayers()) do
			if player ~= localPlayer then
				task.spawn(pcall, evaluatePlayerThreat, player)
			end
		end

		local function detectClans()
			local prefixGroups = {}

			local function extractPrefix(str)
				local prefix = str:match("^([^_]+)_")
				return prefix and prefix:lower() or nil
			end

			local function registerPrefix(prefix, player, sourceType, originalText)
				if not prefix then
					return
				end
				if not prefixGroups[prefix] then
					prefixGroups[prefix] = {}
				end
				table.insert(prefixGroups[prefix], {
					player = player,
					source = sourceType,
					original = originalText,
				})
			end

			for _, player in ipairs(Players:GetPlayers()) do
				registerPrefix(extractPrefix(player.Name), player, "username", player.Name)
				registerPrefix(extractPrefix(player.DisplayName), player, "displayname", player.DisplayName)
			end

			local detectedClans = {}
			for prefix, members in pairs(prefixGroups) do
				local seenIds = {}
				local uniqueMembers = {}
				for _, entry in ipairs(members) do
					if not seenIds[entry.player.UserId] then
						seenIds[entry.player.UserId] = true
						table.insert(uniqueMembers, entry)
					end
				end
				if #uniqueMembers >= 2 then
					detectedClans[prefix] = uniqueMembers
				end
			end

			return detectedClans
		end

		local function handleClanScanResult(clans)
			local foundAny = false
			for prefix, members in pairs(clans) do
				print("[ZKClanScan] Clan detected: [" .. prefix .. "] — " .. #members .. " members")
				for _, entry in ipairs(members) do
					print("  - " .. entry.player.Name .. " (" .. entry.player.DisplayName .. ") matched via " .. entry.source .. ": " .. entry.original)
				end
				foundAny = true
			end

			if not foundAny then
				print("[ZKClanScan] No clans detected")
			else
				print("[ZKClanScan] Clans detected, hop server...")
				manualHopRequested = true
				doHopServer()
			end
		end

		task.spawn(function()
			print("[ZKClanScan] Scanning server...")
			handleClanScanResult(detectClans())

			Players.PlayerAdded:Connect(function()
				task.wait(1)
				print("[ZKClanScan] New player joined, rescanning...")
				handleClanScanResult(detectClans())
			end)
		end)
	end

	-- Death counter & enemy attack evasion desync
	local deathCounterConns = {}
	local deathCounterDebounce = {}
	local hookedChars = {}

	do
		local isHandlingDeathCounter = false
		local deathCounterActive = false
		local animConn = nil

		local function getDeathCounterDelay()
			return 0
		end

		local function isCounterAccessory(inst)
			return inst:IsA("Accessory") and inst.Name == "Counter"
		end

		local function teleportRootOnce(targetCFrame)
			local character = localPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not (character and rootPart) then
				return
			end

			task.spawn(function()
				RunService.RenderStepped:Once(function()
					rootPart.Velocity = Vector3.zero
					RunService.Heartbeat:Wait()
					rootPart.Velocity = Vector3.zero
				end)
				RunService.Heartbeat:Once(function()
					rootPart.CFrame = targetCFrame
				end)
			end)
		end

		local function resetCameraAndHead()
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if character and humanoid and workspace.CurrentCamera then
				local camCFrame = workspace.CurrentCamera.CFrame
				workspace.CurrentCamera:Destroy()
				local newCam = Instance.new("Camera", workspace)
				currentCamera = newCam
				newCam.CameraType = Enum.CameraType.Custom
				newCam.CameraSubject = humanoid
				newCam.CFrame = camCFrame
				localPlayer.CameraMode = Enum.CameraMode.Classic
				local head = character:FindFirstChild("Head")
				if head then
					head.Anchored = false
				end
			end
		end

		local function getUniqueDisplayName(player)
			local ok, displayName = pcall(function()
				return player.DisplayName
			end)
			if not ok or not displayName or displayName == "" then
				return player.Name
			end
			for _, other in pairs(Players:GetPlayers()) do
				if other ~= player and other.DisplayName == displayName then
					return player.Name
				end
			end
			return displayName
		end

		local function bindDeathCounterHumanoid(humanoid)
			if animConn then
				animConn:Disconnect()
				animConn = nil
			end
			if not humanoid then
				return
			end

			animConn = humanoid.AnimationPlayed:Connect(function(track)
				if not track.Animation or not track.Animation.AnimationId:match("11343250001") then
					return
				end
				isHandlingDeathCounter = true

				task.spawn(function()
					task.wait(0.2)
					local delaySeconds = getDeathCounterDelay()
					local stoppedEarly = delaySeconds <= 0

					if stoppedEarly then
						pcall(function()
							track:Stop()
						end)
					end

					task.spawn(resetCameraAndHead)
					local character = localPlayer.Character
					if not character then
						isHandlingDeathCounter = false
						return
					end
					character:WaitForChild("AbsoluteImmortal", 1)
					local rootPart = character:FindFirstChild("HumanoidRootPart")
					if not rootPart then
						isHandlingDeathCounter = false
						return
					end
					local returnCFrame = rootPart.CFrame
					local attackerPlayer = nil

					for _, player in pairs(Players:GetPlayers()) do
						if player ~= localPlayer then
							local pChar = player.Character
							local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")
							local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
							if pChar and pRoot and pHum then
								for _, pTrack in pairs(pHum:GetPlayingAnimationTracks()) do
									if pTrack.Animation.AnimationId:match("11343318134")
										and (rootPart.Position - pRoot.Position).Magnitude <= 15 then
										attackerPlayer = player
									end
								end
							end
						end
					end

					local watchHumanoid
					if attackerPlayer then
						local aChar = attackerPlayer.Character
						watchHumanoid = aChar and aChar:FindFirstChildOfClass("Humanoid")
						getUniqueDisplayName(attackerPlayer)
					else
						local dummyModel = Instance.new("Model")
						local dummyHum = Instance.new("Humanoid", dummyModel)
						dummyHum.Health = 100
						watchHumanoid = dummyHum
						task.delay(delaySeconds + 2, function()
							dummyHum.Health = 0
						end)
					end

					if delaySeconds > 0 then
						task.wait(delaySeconds)
						character = localPlayer.Character
						if not (character and character:FindFirstChild("HumanoidRootPart")) then
							return
						end
					end

					local prevSubject = workspace.CurrentCamera and workspace.CurrentCamera.CameraSubject
					if workspace.CurrentCamera then
						workspace.CurrentCamera.CameraSubject = nil
					end

					local selfHum = character:FindFirstChildOfClass("Humanoid")
					local safeSpot = CFrame.new(0, -10000, 0) * CFrame.Angles(math.pi / 2, 0, 0)
					local evadeStart = tick()

					while true do
						teleportRootOnce(safeSpot)
						if delaySeconds > 0 and not stoppedEarly then
							pcall(function()
								track:Stop()
							end)
							stoppedEarly = true
						end
						RunService.RenderStepped:Wait()
						if (watchHumanoid and watchHumanoid.Health <= 0)
							or (selfHum and selfHum.Health <= 0)
							or tick() >= evadeStart + 10 then
							break
						end
					end

					if workspace.CurrentCamera then
						workspace.CurrentCamera.CameraSubject = prevSubject
					end

					teleportRootOnce(returnCFrame)
					task.wait(1)

					local postChar = localPlayer.Character
					if postChar then
						local freeze = postChar:FindFirstChild("Freeze")
						local noRotate = postChar:FindFirstChild("NoRotate")
						if freeze then
							freeze:Destroy()
						end
						if noRotate then
							noRotate:Destroy()
						end
					end

					task.spawn(resetCameraAndHead)
					isHandlingDeathCounter = false
				end)
			end)
		end

		local function setupDeathCounterChar(character)
			if not character then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				bindDeathCounterHumanoid(humanoid)
			else
				task.spawn(function()
					local waitedHum = character:WaitForChild("Humanoid", 5)
					if waitedHum then
						bindDeathCounterHumanoid(waitedHum)
					end
				end)
			end
		end

		setupDeathCounterChar(localPlayer.Character)
		localPlayer.CharacterAdded:Connect(function(character)
			task.wait(0.1)
			setupDeathCounterChar(character)
		end)

		local function hookCounterAccessoryOnChar(character, owner)
			if not character or not owner or owner == localPlayer then
				return
			end
			if hookedChars[character] then
				return
			end
			hookedChars[character] = true

			for _, child in pairs(character:GetChildren()) do
				if isCounterAccessory(child) and deathCounterActive and not deathCounterDebounce[owner] then
					deathCounterDebounce[owner] = true
				end
			end

			local conn = character.ChildAdded:Connect(function(child)
				if deathCounterActive and isCounterAccessory(child) and not deathCounterDebounce[owner] then
					deathCounterDebounce[owner] = true
				end
			end)
			table.insert(deathCounterConns, conn)
		end

		local function bindPlayerCounterWatch(player)
			if player == localPlayer then
				return
			end
			if player.Character then
				task.spawn(hookCounterAccessoryOnChar, player.Character, player)
			end
			local conn = player.CharacterAdded:Connect(function(character)
				if not deathCounterActive then
					return
				end
				task.wait(0.1)
				hookCounterAccessoryOnChar(character, player)
			end)
			table.insert(deathCounterConns, conn)
		end

		for _, conn in pairs(deathCounterConns) do
			pcall(conn.Disconnect, conn)
		end
		for _, player in pairs(Players:GetPlayers()) do
			bindPlayerCounterWatch(player)
		end
		table.insert(deathCounterConns, Players.PlayerAdded:Connect(function(player)
			if deathCounterActive then
				bindPlayerCounterWatch(player)
			end
		end))

		local enemyAnimConns = {}
		local enemyCharAddedConns = {}

		localPlayer.CharacterAdded:Connect(function()
			getgenv().desync = nil
		end)

		local function isEntityCountering(instanceOrHumanoid)
			if not instanceOrHumanoid then
				return false
			end
			local model = instanceOrHumanoid:FindFirstAncestorWhichIsA("Model")
			if model and model:FindFirstChild("Counter") then
				return true
			end
			if instanceOrHumanoid:IsA("Humanoid") then
				for _, t in pairs(instanceOrHumanoid:GetPlayingAnimationTracks()) do
					local id = t.Animation and t.Animation.AnimationId or ""
					if id:match("13726226905") or id:match("13726235415") then
						return true
					end
				end
			end
			return false
		end

		local function hookEnemyAnimations(player, enemyChar)
			if not enemyChar then
				return
			end
			if enemyAnimConns[player] then
				pcall(function()
					enemyAnimConns[player]:Disconnect()
				end)
				enemyAnimConns[player] = nil
			end

			while true do
				task.wait()
				if not enemyChar.Parent or (enemyChar:FindFirstChild("HumanoidRootPart") and enemyChar:FindFirstChildOfClass("Humanoid")) then
					break
				end
			end

			if not enemyChar.Parent then
				return
			end
			local enemyRoot = enemyChar:FindFirstChild("HumanoidRootPart")
			local enemyHum = enemyChar:FindFirstChildOfClass("Humanoid")
			if not (enemyRoot and enemyHum) then
				return
			end

			local function findTrackById(hum, idRaw)
				local pattern = tostring(idRaw):match("%d+")
				for _, t in pairs(hum:GetPlayingAnimationTracks()) do
					if t.Animation and t.Animation.AnimationId:match(pattern) then
						return t
					end
				end
				return nil
			end

			enemyAnimConns[player] = enemyHum.AnimationPlayed:Connect(function(enemyTrack)
				local animId = enemyTrack.Animation and enemyTrack.Animation.AnimationId or ""
				local selfChar = localPlayer.Character
				local selfRoot = selfChar and selfChar:FindFirstChild("HumanoidRootPart")
				if not (selfChar and selfRoot) then
					return
				end

				task.spawn(function()
					if enemyTrack.WeightTarget == 0 or enemyTrack.Speed == 0 then
						return
					end

					local voidCFrame = CFrame.new(9e9, 9e9, 9e9)
					local selfHum = selfChar:FindFirstChildOfClass("Humanoid")

					local function runDesyncUntil(stopCondition)
						pcall(function()
							repeat
								getgenv().desync = { CFrame = voidCFrame }
								task.wait()
								local curChar = localPlayer.Character
								local curRoot = curChar and curChar:FindFirstChild("HumanoidRootPart")
								local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
								if not (curChar and curRoot and curHum) then
									return
								end
								selfRoot = curRoot
								selfHum = curHum
							until stopCondition()
						end)

						getgenv().desync = nil
						if sethiddenproperty then
							local curRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
							if curRoot then
								pcall(function()
									sethiddenproperty(curRoot, "PhysicsRepRootPart", nil)
								end)
							end
						end
					end

					local function createHitboxZone(size)
						local zone = Instance.new("Part", workspace)
						zone.Anchored = true
						zone.Size = size
						zone.CanCollide = false
						zone.Transparency = 1
						local inside = false

						local c1 = zone.Touched:Connect(function(hit)
							if hit == selfRoot or hit == getgenv().InvisPart30 then
								inside = true
							end
						end)
						local c2 = zone.TouchEnded:Connect(function(hit)
							if hit == selfRoot or hit == getgenv().InvisPart30 then
								inside = false
							end
						end)

						return zone, function()
							return inside
						end, function()
							pcall(function()
								zone:Destroy()
							end)
							c1:Disconnect()
							c2:Disconnect()
						end
					end

					local function getEffectivePosition()
						local invisPart = getgenv().InvisPart30
						if getgenv().InvisActive and invisPart then
							return invisPart.Position
						end
						return selfRoot.Position
					end

					if animId:match("12983333733") and enemyChar:GetAttribute("Ulted") ~= nil then
						task.delay(1, function()
							if enemyChar:FindFirstChild("AbsoluteImmortal", true) and enemyChar:FindFirstChild("Freeze") then
								task.wait(4.25)
								local t0 = tick()
								runDesyncUntil(function()
									return (getEffectivePosition() - enemyRoot.Position).Magnitude > 150
										or tick() >= t0 + 2
										or not enemyTrack.IsPlaying
								end)
							end
						end)
					end

					if animId:match("11365563255") and enemyChar:GetAttribute("Ulted") ~= nil then
						task.delay(1, function()
							if enemyChar:FindFirstChild("AbsoluteImmortal", true) and enemyChar:FindFirstChild("Freeze") then
								task.wait(3)
								local t0 = tick()
								runDesyncUntil(function()
									return tick() >= t0 + 2.5
								end)
							end
						end)
					end

					if animId:match("13927612951") and enemyChar:GetAttribute("Ulted") ~= nil then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 150 or tick() >= t0 + 2.5
						end)
					end

					if animId:match("12342141464") then
						task.wait(3.5)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 125 or tick() >= t0 + 1.25
						end)
					end

					if animId:match("12463072679") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 25 or tick() >= t0 + 0.75
						end)
					end

					if animId:match("13603396939") then
						local t0 = tick()
						runDesyncUntil(function()
							local frontPos = (enemyRoot.CFrame * CFrame.new(0, 0, -1)).Position
							return (getEffectivePosition() - frontPos).Magnitude > 7.5
								or isEntityCountering(enemyHum)
								or tick() >= t0 + 2.5
						end)
					end

					if animId:match("12460977270") then
						local zone, isInside, cleanup = createHitboxZone(Vector3.new(12.5, 5, 12.5))
						local t0 = tick()
						while true do
							zone.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -6.25)
							if isInside() and not isEntityCountering(enemyHum) then
								getgenv().desync = { CFrame = voidCFrame }
							else
								getgenv().desync = nil
							end
							RunService.RenderStepped:Wait()
							if tick() >= t0 + 1.85 or not enemyTrack.IsPlaying then
								break
							end
						end
						getgenv().desync = nil
						cleanup()
					end

					if animId:match("14057231976") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 10 or tick() >= t0 + 0.5
						end)
						task.wait(0.5)
						local t1 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 10
								or isEntityCountering(enemyHum)
								or tick() >= t1 + 1.25
						end)
					end

					if animId:match("13630786846") then
						local zone, isInside, cleanup = createHitboxZone(Vector3.new(25, 10, 75))
						local t0 = tick()
						while true do
							zone.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -37.5)
							if isInside() and not isEntityCountering(enemyHum) then
								getgenv().desync = { CFrame = voidCFrame }
							else
								getgenv().desync = nil
							end
							RunService.RenderStepped:Wait()
							if tick() >= t0 + 1.5 or not enemyTrack.IsPlaying then
								break
							end
						end
						getgenv().desync = nil
						cleanup()
					end

					if animId:match("72451715583225") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 15 or tick() >= t0 + 0.75
						end)
					end

					if animId:match("13813955149") then
						if (getEffectivePosition() - enemyRoot.Position).Magnitude <= 25 then
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							task.wait(0.75)
							getgenv().desync = nil
						end

						local thrown = workspace:FindFirstChild("Thrown")
						if thrown then
							local trashConn
							trashConn = thrown.ChildAdded:Connect(function(child)
								if child:IsA("MeshPart") and child.Name:lower() == "trash can" then
									trashConn:Disconnect()
									local t0 = tick()
									runDesyncUntil(function()
										return (getEffectivePosition() - child.Position).Magnitude > 25 or tick() >= t0 + 2
									end)
								end
							end)
						end
					end

					if animId:match("15128849047") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 100
								or findTrackById(enemyHum, "15123665491") ~= nil
								or tick() >= t0 + 3
						end)
					end

					if animId:match("15391323441") then
						task.wait(5.5)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 125 or tick() >= t0 + 1
						end)
					end

					if animId:match("16082123712") then
						task.wait(2.5)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50 or tick() >= t0 + 1.5
						end)
					end

					if animId:match("14719290328") then
						if (getEffectivePosition() - enemyRoot.Position).Magnitude <= 50 then
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
						end
						task.wait(0.5)
						if enemyTrack.IsPlaying then
							local t0 = tick()
							runDesyncUntil(function()
								return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50
									or isEntityCountering(selfHum)
									or tick() >= t0 + 3.5
									or not enemyTrack.IsPlaying
							end)
						end
					end

					if animId:match("15520132233") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50
								or isEntityCountering(selfHum)
								or tick() >= t0 + 3.3
								or not enemyTrack.IsPlaying
						end)
						repeat
							task.wait()
						until t0 + 5.5 <= tick()
						local t1 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 100
								or isEntityCountering(selfHum)
								or tick() >= t1 + 1
								or not enemyTrack.IsPlaying
						end)
					end

					if animId:match("15676072469") then
						local zone, isInside, cleanup = createHitboxZone(Vector3.new(50, 10, 150))
						local t0 = tick()
						while true do
							zone.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -75)
							if isInside() and not isEntityCountering(selfHum) then
								getgenv().desync = { CFrame = voidCFrame }
							else
								getgenv().desync = nil
							end
							RunService.RenderStepped:Wait()
							if tick() >= t0 + 2 or not enemyTrack.IsPlaying then
								break
							end
						end
						getgenv().desync = nil
						cleanup()
					end

					if animId:match("16057411888") then
						task.wait(4.25)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50 or tick() >= t0 + 2
						end)
					end

					if animId:match("18435535291") then
						task.wait(4.25)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 100 or tick() >= t0 + 1.25
						end)
					end

					if animId:match("17857788598") then
						task.wait(0.65)
						if enemyTrack.IsPlaying then
							local pillar = Instance.new("Part", workspace)
							pillar.Anchored = true
							pillar.Size = Vector3.new(35, 2048, 35)
							pillar.CanCollide = false
							pillar.Transparency = 1
							local inside = false

							local c1 = pillar.Touched:Connect(function(hit)
								if hit == selfRoot or hit == getgenv().InvisPart30 then
									inside = true
								end
							end)
							local c2 = pillar.TouchEnded:Connect(function(hit)
								if hit == selfRoot or hit == getgenv().InvisPart30 then
									inside = false
								end
							end)

							local t0 = tick()
							while true do
								pillar.CFrame = enemyRoot.CFrame
								if inside and not findTrackById(enemyHum, "15128849047") then
									getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
								else
									getgenv().desync = nil
								end
								RunService.RenderStepped:Wait()
								if tick() >= t0 + 0.85 or not enemyTrack.IsPlaying then
									break
								end
							end

							getgenv().desync = nil
							c1:Disconnect()
							c2:Disconnect()
							pcall(function()
								pillar:Destroy()
							end)
						end
					end

					if animId:match("129651400898906") then
						task.wait(0.5)
						local anchorPos = enemyRoot.CFrame.Position
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 75
								or tick() >= t0 + 1.25
								or not enemyTrack.IsPlaying
						end)
						task.wait(1)
						local t1 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - anchorPos).Magnitude > 75 or tick() >= t1 + 1.75
						end)
					end

					if animId:match("18896229321") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 15
								or isEntityCountering(enemyHum)
								or tick() >= t0 + 3.5
								or not enemyTrack.IsPlaying
						end)
						task.wait(1)
						if enemyTrack.IsPlaying and (getEffectivePosition() - enemyRoot.Position).Magnitude <= 25 then
							local t1 = tick()
							runDesyncUntil(function()
								return (getEffectivePosition() - enemyRoot.Position).Magnitude > 25
									or tick() >= t1 + 2
									or not enemyTrack.IsPlaying
							end)
						end
					end

					if animId:match("18897119503") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50 or tick() >= t0 + 1.5
						end)
					end

					if animId:match("106755459092436") or animId:match("75502010126640") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50 or tick() >= t0 + 2
						end)
					end

					if animId:match("16515850153") then
						task.spawn(function()
							if (getEffectivePosition() - enemyRoot.Position).Magnitude <= 15 then
								getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							end
							local thrown = workspace:FindFirstChild("Thrown")
							local dotted = thrown and thrown:WaitForChild("Dotted", 1)
							if dotted then
								local dots = dotted:WaitForChild("Dots", 1)
								if not dots then
									getgenv().desync = nil
									return
								end
								local t0 = tick()
								if (getEffectivePosition() - dots.Position).Magnitude > 20 then
									getgenv().desync = nil
								end
								runDesyncUntil(function()
									return (getEffectivePosition() - dots.Position).Magnitude > 20
										or isEntityCountering(selfHum)
										or tick() >= t0 + 4.25
								end)
							else
								getgenv().desync = nil
							end
						end)
					end

					if animId:match("16431491215") then
						local t0 = tick()
						while true do
							task.wait()
							local strikePos = (enemyRoot.CFrame * CFrame.new(0, 0, -25)).Position
							if (getEffectivePosition() - strikePos).Magnitude <= 25
								or findTrackById(enemyHum, "15128849047") ~= nil
								or tick() >= t0 + 0.75 then
								break
							end
						end
						if not findTrackById(enemyHum, "15128849047") then
							runDesyncUntil(function()
								local strikePos = (enemyRoot.CFrame * CFrame.new(0, 0, -20)).Position
								return (getEffectivePosition() - strikePos).Magnitude > 25
									or findTrackById(enemyHum, "15128849047") ~= nil
									or tick() >= t0 + 0.75
							end)
						end
					end

					if animId:match("16597912086") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 15
								or isEntityCountering(enemyHum)
								or tick() >= t0 + 0.75
						end)
					end

					if animId:match("17275150809") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50 or tick() >= t0 + 1
						end)
					end

					if animId:match("17278415853") and enemyChar:GetAttribute("Character") == "Esper" then
						task.wait(11)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 100 or tick() >= t0 + 6
						end)
					end

					if animId:match("16734584478") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 75 or tick() >= t0 + 5.75
						end)
					end

					if animId:match("13376869471") then
						local zone, isInside, cleanup = createHitboxZone(Vector3.new(10, 7.5, 60))
						local t0 = tick()
						while true do
							zone.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -zone.Size.Z / 2)
							RunService.RenderStepped:Wait()
							if isInside() or tick() >= t0 + 3 or not enemyTrack.IsPlaying then
								break
							end
						end
						if isInside() then
							local t1 = tick()
							runDesyncUntil(function()
								return not isInside() or tick() >= t1 + 1 or not enemyTrack.IsPlaying
							end)
						end
						cleanup()
					end

					if animId:match("13294790250") then
						task.wait(0.5)
						local t0 = tick()
						runDesyncUntil(function()
							local nearPos = (enemyRoot.CFrame * CFrame.new(0, 0, -2.5)).Position
							return (getEffectivePosition() - nearPos).Magnitude > 10
								or isEntityCountering(enemyHum)
								or tick() >= t0 + 0.75
						end)
					end

					if animId:match("13632347366") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 75
								or isEntityCountering(selfHum)
								or tick() >= t0 + 1.75
								or not enemyTrack.IsPlaying
						end)
					end

					if animId:match("13723174078") then
						task.wait(0.5)
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 50
								or tick() >= t0 + 2
								or not enemyTrack.IsPlaying
						end)
					end

					if animId:match("13881335713") then
						task.wait(0.75)
						if enemyTrack.IsPlaying then
							local zone, isInside, cleanup = createHitboxZone(Vector3.new(35, 5, 60))
							local t0 = tick()
							while true do
								zone.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -zone.Size.Z / 2)
								RunService.RenderStepped:Wait()
								if isInside() or tick() >= t0 + 3 or not enemyTrack.IsPlaying then
									break
								end
							end
							if isInside() then
								local t1 = tick()
								runDesyncUntil(function()
									return not isInside() or tick() >= t1 + 1 or not enemyTrack.IsPlaying
								end)
							end
							cleanup()
						end
					end

					if animId:match("14721837245") then
						local t0 = tick()
						runDesyncUntil(function()
							return (getEffectivePosition() - enemyRoot.Position).Magnitude > 25
								or findTrackById(enemyHum, "15128849047") ~= nil
								or tick() >= t0 + 1.5
								or not enemyTrack.IsPlaying
						end)
						if t0 + 1.5 <= tick() then
							task.wait(1)
							local t1 = tick()
							runDesyncUntil(function()
								return (getEffectivePosition() - enemyRoot.Position).Magnitude > 100
									or tick() >= t1 + 1.5
									or not enemyTrack.IsPlaying
							end)
						end
					end

					if animId:match("13083332742") then
						task.wait(1)
						local beam = Instance.new("Part", workspace)
						beam.Anchored = true
						beam.Size = Vector3.new(12.5, 5, 1000)
						beam.CanCollide = false
						beam.Transparency = 1

						task.delay(0.25, function()
							beam.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, -beam.Size.Z / 2)
						end)

						local inside = false
						local c1 = beam.Touched:Connect(function(hit)
							if hit == selfRoot or hit == getgenv().InvisPart30 then
								inside = true
							end
						end)
						local c2 = beam.TouchEnded:Connect(function(hit)
							if hit == selfRoot or hit == getgenv().InvisPart30 then
								inside = false
							end
						end)

						local t0 = tick()
						while true do
							if inside and not isEntityCountering(selfHum) then
								getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							else
								getgenv().desync = nil
							end
							RunService.RenderStepped:Wait()
							if tick() >= t0 + 4 or not enemyTrack.IsPlaying then
								break
							end
						end

						getgenv().desync = nil
						c1:Disconnect()
						c2:Disconnect()
						pcall(function()
							beam:Destroy()
						end)
					end

					if animId:match("13146710762") then
						task.wait(3.25)
						if enemyTrack.IsPlaying then
							local zones = {}
							local offsets = {
								CFrame.new(50, 0, -200) * CFrame.Angles(0, -math.rad(15), 0),
								CFrame.new(-50, 0, -200) * CFrame.Angles(0, math.rad(15), 0),
								CFrame.new(0, 0, -200),
							}
							local insideAny = false
							local zoneConns = {}

							for _, offset in ipairs(offsets) do
								local zone = Instance.new("Part", workspace)
								zone.Anchored = true
								zone.Size = Vector3.new(100, 75, 400)
								zone.CanCollide = false
								zone.Transparency = 1
								zone.CFrame = enemyRoot.CFrame * offset
								table.insert(zones, zone)

								table.insert(zoneConns, zone.Touched:Connect(function(hit)
									if hit == selfRoot or hit == getgenv().InvisPart30 then
										insideAny = true
									end
								end))
								table.insert(zoneConns, zone.TouchEnded:Connect(function(hit)
									if hit == selfRoot or hit == getgenv().InvisPart30 then
										insideAny = false
									end
								end))
							end

							local t0 = tick()
							while true do
								if insideAny and not isEntityCountering(selfHum) then
									getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
								else
									getgenv().desync = nil
								end
								RunService.RenderStepped:Wait()
								if tick() >= t0 + 6 or not enemyTrack.IsPlaying then
									break
								end
							end

							getgenv().desync = nil
							for _, c in ipairs(zoneConns) do
								c:Disconnect()
							end
							for _, z in ipairs(zones) do
								pcall(function()
									z:Destroy()
								end)
							end
						end
					end

					if animId:match("11343318134") then
						task.wait(7.5)
						if not enemyTrack.IsPlaying then
							return
						end
						local zones = {}
						local offsets = {
							CFrame.new(60, 0, -250) * CFrame.Angles(0, -math.rad(15), 0),
							CFrame.new(-60, 0, -250) * CFrame.Angles(0, math.rad(15), 0),
							CFrame.new(0, 0, -250),
						}
						local zoneFlags = { false, false, false }
						local zoneConns = {}

						for idx in ipairs(offsets) do
							local zone = Instance.new("Part", workspace)
							zone.Anchored = true
							zone.Size = Vector3.new(125, 5, 500)
							zone.CanCollide = false
							zone.Transparency = 1
							table.insert(zones, zone)

							table.insert(zoneConns, zone.Touched:Connect(function(hit)
								if hit == selfRoot or hit == getgenv().InvisPart30 then
									zoneFlags[idx] = true
								end
							end))
							table.insert(zoneConns, zone.TouchEnded:Connect(function(hit)
								if hit == selfRoot or hit == getgenv().InvisPart30 then
									zoneFlags[idx] = false
								end
							end))
						end

						local t0 = tick()
						while true do
							for idx, zone in ipairs(zones) do
								zone.CFrame = enemyRoot.CFrame * offsets[idx]
							end
							if zoneFlags[1] or zoneFlags[2] or zoneFlags[3] then
								getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							else
								getgenv().desync = nil
							end
							RunService.RenderStepped:Wait()
							if tick() >= t0 + 2.5 or not enemyTrack.IsPlaying then
								break
							end
						end

						getgenv().desync = nil
						for _, c in ipairs(zoneConns) do
							c:Disconnect()
						end
						for _, z in ipairs(zones) do
							pcall(function()
								z:Destroy()
							end)
						end
					end
				end)
			end)
		end

		local function watchEnemyPlayer(player)
			if player == localPlayer then
				return
			end
			if player.Character then
				task.spawn(hookEnemyAnimations, player, player.Character)
			end
			enemyCharAddedConns[player] = player.CharacterAdded:Connect(function(character)
				task.spawn(hookEnemyAnimations, player, character)
			end)
		end

		for _, player in pairs(Players:GetPlayers()) do
			task.spawn(watchEnemyPlayer, player)
		end

		Players.PlayerAdded:Connect(function(player)
			if player == localPlayer then
				return
			end
			task.spawn(function()
				local startWait = tick()
				while true do
					RunService.RenderStepped:Wait()
					if player:GetAttribute("PreloadDone") or tick() >= startWait + 30 then
						break
					end
				end
				if player and player.Parent then
					if player.Character then
						task.spawn(hookEnemyAnimations, player, player.Character)
					end
					enemyCharAddedConns[player] = player.CharacterAdded:Connect(function(character)
						task.spawn(hookEnemyAnimations, player, character)
					end)
				end
			end)
		end)

		Players.PlayerRemoving:Connect(function(player)
			if enemyAnimConns[player] then
				pcall(function()
					enemyAnimConns[player]:Disconnect()
				end)
				enemyAnimConns[player] = nil
			end
			if enemyCharAddedConns[player] then
				pcall(function()
					enemyCharAddedConns[player]:Disconnect()
				end)
				enemyCharAddedConns[player] = nil
			end
		end)

		local function resetSelfPhysicsAndCamera()
			local character = localPlayer.Character
			if sethiddenproperty and character and character.Parent then
				pcall(function()
					sethiddenproperty(character.HumanoidRootPart, "PhysicsRepRootPart", nil)
				end)
			end

			if character and character.Parent then
				pcall(function()
					if currentCamera then
						character:SetAttribute("NoHeadLerp", false)
						if character.Humanoid then
							currentCamera.CameraSubject = character.Humanoid
						end
					end
				end)

				local resetStart = tick()
				repeat
					pcall(function()
						character.HumanoidRootPart.CFrame = CFrame.new(character.HumanoidRootPart.Position)
					end)
					RunService.Heartbeat:Wait()
				until tick() - resetStart > 0.15

				pcall(function()
					character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
					character.HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
					character.HumanoidRootPart.Velocity = Vector3.zero
					character.HumanoidRootPart.RotVelocity = Vector3.zero
				end)

				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					pcall(function()
						humanoid.AutoRotate = true
					end)
				end
			end
		end

		-- Auto M1 & skill spammer
		local function startCombatActionLoop()
			local lastDashTick = nil
			local m1PressPayload = { { Goal = "LeftClick", MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) } }
			local m1ReleasePayload = { { Goal = "LeftClickRelease" } }
			local mobileM1Payload = { { Mobile = true, Goal = "LeftClick", MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) } }
			local forwardDashPayload = {
				{
					Dash = Enum.KeyCode.W,
					Key = Enum.KeyCode.Q,
					Goal = "KeyPress",
					MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
				},
			}

			local busyAnimIds = {
				"17799224866", "17838006839", "17838619895", "17857788598", "17857880283",
				"18179181663", "18182425133", "18464351556", "18464356233", "18464372850",
				"18464362124", "136370737633649", "130301810149072", "17889290569", "10479335397",
				"18896229321",
			}

			local function isSelfBusy(humanoid)
				if not humanoid then
					return false
				end
				for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
					local id = track.Animation and track.Animation.AnimationId or ""
					for _, busyId in ipairs(busyAnimIds) do
						if id:match(busyId) then
							isAttackingMove = true
							return true
						end
					end
				end
				isAttackingMove = false
				return false
			end

			local function isSelfAerialMove(humanoid)
				if not humanoid then
					return false
				end
				for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
					local id = track.Animation and track.Animation.AnimationId or ""
					if id:match("18435535291") or id:match("18435383478") then
						return true
					end
				end
				return false
			end

			local actionBusy = false

			RunService.Heartbeat:Connect(function()
				if not isFarmingActive or actionBusy or getgenv().desync or isUsingUltActivation then
					return
				end

				if isUltActive then
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
					task.wait(0.05)

					local selfChar = localPlayer.Character
					if not selfChar then
						return
					end
					local selfHum = selfChar:FindFirstChildOfClass("Humanoid")
					local selfRoot = selfChar:FindFirstChild("HumanoidRootPart")
					if not selfHum or not selfRoot or isSelfAerialMove(selfHum) or selfRoot.Anchored then
						return
					end

					local playerGui = localPlayer:FindFirstChild("PlayerGui")
					local hotbar = playerGui and playerGui:FindFirstChild("Hotbar")
					local backpack = hotbar and hotbar:FindFirstChild("Backpack")
					local hotbarSlots = backpack and backpack:FindFirstChild("Hotbar")
					local slot2 = hotbarSlots and hotbarSlots:FindFirstChild("2")
					local base = slot2 and slot2:FindFirstChild("Base")

					if base then
						local cooldown = base:FindFirstChild("Cooldown")
						if not cooldown or cooldown.Size.Y.Scale >= -0.2 then
							VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
							task.wait(0.001)
							VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
							task.wait(0.05)
						end
					end
				else
					if not currentTargetPlayer then
						return
					end
					local targetChar = currentTargetPlayer.Character
					local selfChar = localPlayer.Character
					if not targetChar or not selfChar then
						return
					end

					if targetChar:FindFirstChildWhichIsA("ForceField")
						or targetChar:FindFirstChild("AbsoluteImmortal")
						or targetChar:FindFirstChild("BeingGrabbed")
						or targetChar:FindFirstChild("HunterCounter")
						or targetChar:FindFirstChild("AtomicCounter") then
						return
					end

					local selfHum = selfChar:FindFirstChildOfClass("Humanoid")
					if isSelfBusy(selfHum) then
						return
					end

					local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
					local targetTorso = targetChar:FindFirstChild("Torso")
					if not targetHum or not targetTorso or targetTorso.Transparency == 1 then
						return
					end

					actionBusy = true
					local communicate = selfChar:FindFirstChild("Communicate")
					if not communicate then
						actionBusy = false
						return
					end

					if not selfChar:GetAttribute("HoldingSpace") then
						pcall(communicate.FireServer, communicate, {
							Goal = "KeyPress",
							Key = Enum.KeyCode.Space,
							MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
						})
					end

					if selfChar:FindFirstChild("Ragdoll") or selfChar:FindFirstChild("RagdollSim") then
						communicate:FireServer({ Dash = Enum.KeyCode.S, Key = Enum.KeyCode.Q, Goal = "KeyPress" })
					end

					if targetChar:FindFirstChild("Ragdoll") or targetChar:FindFirstChild("RagdollSim") or targetHum.Health <= 10 then
						if selfChar:GetAttribute("HoldingM1") then
							communicate:FireServer(unpack(m1ReleasePayload))
							task.wait(0.1)
						end

						print("spaming moves")

						if targetHum.Health > 10 then
							if not lastDashTick or tick() - lastDashTick >= 7 then
								communicate:FireServer(unpack(forwardDashPayload))
								lastDashTick = tick()
							end
						end

						local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
						for _, keyCode in ipairs(keys) do
							VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
							task.wait(0.001)
							VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
							task.wait(0.05)
						end
					else
						task.wait(0.1)
						print("spaming m1")
						if selfChar:GetAttribute("mobile") then
							communicate:FireServer(unpack(mobileM1Payload))
						else
							communicate:FireServer(unpack(m1PressPayload))
						end
						task.wait(0.1)
						communicate:FireServer(unpack(m1ReleasePayload))
						task.wait(0.1)
					end
				end

				actionBusy = false
			end)
		end

		local function computeFollowCFrame(originCFrame, offsetY, offsetZ)
			local _, yaw = originCFrame:ToEulerAnglesYXZ()
			local flatRot = CFrame.fromEulerAnglesYXZ(0, yaw, 0)
			return CFrame.new((CFrame.new(originCFrame.Position) * flatRot * CFrame.new(0, offsetY, offsetZ)).Position) * flatRot
		end

		-- Main target-tracking & ult activation loop
		local function startTargetTrackingLoop()
			local immortalWatchStart = nil
			currentTargetPlayer = findBestTarget()

			RunService.Heartbeat:Connect(function()
				if not isFarmingActive then
					if isLockingTarget then
						isLockingTarget = false
						resetSelfPhysicsAndCamera()
						currentTargetPlayer = findBestTarget()
					end
					return
				end

				if isHandlingDeathCounter then
					return
				end

				if not currentTargetPlayer then
					isLockingTarget = false
					resetSelfPhysicsAndCamera()
					currentTargetPlayer = findBestTarget()
					return
				end

				local targetChar = currentTargetPlayer.Character
				local selfChar = localPlayer.Character
				if not selfChar then
					return
				end

				local magicBar = localPlayer:FindFirstChild("PlayerGui")
					and localPlayer.PlayerGui:FindFirstChild("Bar")
					and localPlayer.PlayerGui.Bar:FindFirstChild("MagicHealth")
					and localPlayer.PlayerGui.Bar.MagicHealth:FindFirstChild("Health")
					and localPlayer.PlayerGui.Bar.MagicHealth.Health:FindFirstChild("Bar")

				if magicBar and magicBar.Size.X == UDim.new(1, 0) and not selfChar:FindFirstChildWhichIsA("ForceField") then
					if not isUsingUltActivation then
						isLockingTarget = false
						resetSelfPhysicsAndCamera()
						isUsingUltActivation = true

						task.spawn(function()
							local ultStart = tick()
							while true do
								pcall(function()
									if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
										localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(150, -10000, 32)
									end
								end)
								RunService.RenderStepped:Wait()
								if tick() - ultStart >= 1 or not isUsingUltActivation then
									break
								end
							end
						end)

						task.wait(0.5)
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.G, false, game)
						task.wait(0.001)
						VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.G, false, game)
						isUsingUltActivation = false
					end
					return
				end

				if selfChar:GetAttribute("Ulted") then
					isUltActive = true
					isLockingTarget = false
					return
				end

				isUltActive = false
				if isPurpleComboActive then
					return
				end

				if not targetChar or targetChar:GetAttribute("Ulted") or targetChar:FindFirstChild("Counter") then
					isLockingTarget = false
					resetSelfPhysicsAndCamera()
					currentTargetPlayer = findBestTarget()
					return
				end

				local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
				local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
				local selfRoot = selfChar:FindFirstChild("HumanoidRootPart")
				local selfHum = selfChar:FindFirstChildOfClass("Humanoid")

				if not targetRoot or not targetHum or not selfRoot or not selfHum then
					isLockingTarget = false
					resetSelfPhysicsAndCamera()
					currentTargetPlayer = findBestTarget()
					return
				end

				if targetChar:FindFirstChild("AbsoluteImmortal") then
					if targetHum.Health <= 20 then
						resetSelfPhysicsAndCamera()
						currentTargetPlayer = findBestTarget()
						return
					end
					if not immortalWatchStart then
						immortalWatchStart = tick()
					elseif tick() - immortalWatchStart >= 5 or targetHum.Health <= 10 then
						immortalWatchStart = nil
						isLockingTarget = false
						resetSelfPhysicsAndCamera()
						currentTargetPlayer = findBestTarget()
						return
					end
				end

				local targetTorso = targetChar:FindFirstChild("Torso")
				if targetHum.Health <= 0 or not targetTorso or targetTorso.Transparency == 1 then
					isLockingTarget = false
					resetSelfPhysicsAndCamera()
					currentTargetPlayer = findBestTarget()
					return
				end

				if not isLockingTarget then
					print("[LowkHub] Targeting: " .. currentTargetPlayer.Name)
					isLockingTarget = true
					selfHum.AutoRotate = false
				end

				selfRoot.AssemblyLinearVelocity = Vector3.zero
				selfRoot.AssemblyAngularVelocity = Vector3.zero

				if currentCamera then
					selfChar:SetAttribute("NoHeadLerp", true)
					currentCamera.CameraSubject = targetHum
				end

				local followCFrame = computeFollowCFrame(targetRoot.CFrame, 0, 5)
				if not getgenv().desync then
					selfRoot.CFrame = followCFrame
				end
				lockedAnchorCFrame = followCFrame

				if sethiddenproperty then
					sethiddenproperty(selfRoot, "PhysicsRepRootPart", targetRoot)
				end
			end)
		end

		-- Anti-AFK idle prevention
		local function startAntiAfk()
			local VirtualUser = game:GetService("VirtualUser")
			localPlayer.Idled:Connect(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end

		-- Auto select Purple character
		task.spawn(function()
			while true do
				local char = localPlayer.Character
				local classAttr = char and char:GetAttribute("Character")
				local communicate = char and char:FindFirstChild("Communicate")
				if communicate and classAttr ~= "Purple" then
					pcall(communicate.FireServer, communicate, { Goal = "Change Character", Character = "Purple" })
				end
				task.wait(1)
			end
		end)

		-- Thrown debris cleanup
		task.spawn(function()
			local thrown = workspace:FindFirstChild("Thrown")
			if thrown then
				local function cleanDebris(child)
					if child.Name:lower():find("debris") or child.Name:lower() == "part" then
						task.spawn(pcall, function()
							child:Destroy()
						end)
					end
				end
				for _, child in pairs(thrown:GetChildren()) do
					cleanDebris(child)
				end
				thrown.ChildAdded:Connect(cleanDebris)
			end
		end)

		task.wait(1)
		startCombatActionLoop()
		startTargetTrackingLoop()
		startAntiAfk()
	end
end

-- Periodic webhook reporter
task.spawn(function()
	task.wait(1)
	while true do
		if settingsData.webhookUrl and settingsData.webhookUrl ~= "" then
			pcall(sendWebhookReport)
		end
		task.wait(30)
	end
end)

-- Periodic garbage collection
task.spawn(function()
	while true do
		task.wait(5)
		if type(collectgarbage) == "function" then
			pcall(collectgarbage, "collect")
		end
	end
end)

-- Safety timeout for desync overrides
task.spawn(function()
	while true do
		if getgenv().desync then
			local desyncStart = tick()
			repeat
				task.wait()
			until tick() - desyncStart >= 20 or not getgenv().desync
			getgenv().desync = nil
		end
		RunService.RenderStepped:Wait()
	end
end)

-- Emote spin loop
task.spawn(function()
	while task.wait(0.25) do
		local char = localPlayer.Character
		local communicate = char and char:FindFirstChild("Communicate")
		if communicate then
			pcall(communicate.FireServer, communicate, { Goal = "Emote Spin" })
		end
	end
end)

-- Auto server-hop trigger on low server population or high ult count
task.spawn(function()
	while true do
		if (#Players:GetPlayers() <= 7 or ultActivationCount >= 7) and not isUltActive and not isPurpleComboActive then
			doHopServer()
		end
		task.wait(1)
	end
end)
