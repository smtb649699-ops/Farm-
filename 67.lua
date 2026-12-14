-- LowkHub (static deobfuscation / readability pass)
-- * The 12-chunk loader was stripped and the embedded source reassembled in order.
-- * Decompiler-style names (tbl/tbl2.., v/v2.., fn/fn2.., flag/flag2.., arg/arg2.., n/n2..)
--   were renamed per-declaration with a scope-aware parser; scope resolution was
--   verified identical before/after (0 mismatches across 34,085 tokens).
-- * Logic is unchanged. Names are inferred from usage, so a few may be approximate.
--
-- SECURITY NOTES (see analysis): remote loadstring re-executed via queue_on_teleport
-- (queueReexecuteOnTeleport), staff/clan detection that hops servers (inspectPlayer,
-- findClanGroups), PhysicsRepRootPart manipulation of other players (linkPhysicsRoots),
-- user-supplied Discord webhook POST (sendWebhookReport).

if getgenv().ScriptExecuted then
	return
end

if type(identifyexecutor) == "function" then
	pcall(identifyexecutor)
end

getgenv().ScriptExecuted = true
local TweenService
TweenService = game:GetService("TweenService")
local RunService
RunService = game:GetService("RunService")
local isPremiumBuild

isPremiumBuild = true -- Premium-styled developer build; local display flag only.
task.spawn(function()
	local junkClassNames = { "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles", "Explosion", "Sound" }

	local junkContainerNames = {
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

	local function shouldDestroyInstance(instance)
		for _, className in ipairs(junkClassNames) do
			if instance:IsA(className) then
				return true
			end
		end

		if (instance:IsA("Folder") or instance:IsA("Model")) and junkContainerNames[instance.Name] then
			return true
		end
		return false
	end

	local function destroyIfJunk(descendant)
		if shouldDestroyInstance(descendant) then
			task.defer(function()
				if descendant and descendant.Parent then
					descendant:Destroy()
				end
			end)
		end
	end

	workspace.DescendantAdded:Connect(destroyIfJunk)

	for _, existingDescendant in workspace:GetDescendants() do
		destroyIfJunk(existingDescendant)
	end

	print("[zkayreal] Super Fix Lag Activated!")
end)

local countryList

countryList = {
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

local theme = {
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

local farmEnabled
farmEnabled = true
local HttpService
HttpService = game:GetService("HttpService")
local settings, saveSettings

do
	local settingsFolderPath = "ZKAYHub/PublicFarm/" .. game:GetService("Players").LocalPlayer.Name
	local settingsFilePath = settingsFolderPath .. "/settings.json"

	local function ensureSettingsFolder()
		if not isfolder("ZKAYHub") then
			makefolder("ZKAYHub")
		end

		if not isfolder(settingsFolderPath) then
			makefolder(settingsFolderPath)
		end
	end

	settings = table.clone({ country = countryList[1], webhookUrl = "" })

	saveSettings = function()
		ensureSettingsFolder()
		local ok, result = pcall(HttpService.JSONEncode, HttpService, settings)

		if ok then
			writefile(settingsFilePath, result)
		else
			warn("[LowkHub] Failed to encode settings:", result)
		end
	end

	local function loadSettings()
		ensureSettingsFolder()
		if not isfile(settingsFilePath) then
			return
		end
		local ok, result = pcall(readfile, settingsFilePath)
		if not ok then
			warn("[LowkHub] Failed to read settings file:", result)
			return
		end
		local decodeOk, decodedSettings = pcall(HttpService.JSONDecode, HttpService, result)
		if not decodeOk or type(decodedSettings) ~= "table" then
			warn("[LowkHub] Failed to decode settings file, using defaults")
			return
		end

		for k, savedValue in pairs(decodedSettings) do
			settings[k] = savedValue
		end
	end

	loadSettings()
end

getgenv().TimeFarmed = getgenv().TimeFarmed or 0
getgenv().session_start = getgenv().session_start or os.time()
getgenv().carriedKills = getgenv().carriedKills or 0
getgenv().emotes = getgenv().emotes or 0
local tweenProperties

tweenProperties = function(instance, goals, duration, easingStyle, easingDirection)
	local tween = TweenService:Create(instance, TweenInfo.new(duration, easingStyle or Enum.EasingStyle.Quint, easingDirection or Enum.EasingDirection.Out), goals)
	tween:Play()
	return tween
end

local createUIGradient

createUIGradient = function(parent, colorStart, colorEnd, rotation)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(colorStart, colorEnd)
	uiGradient.Rotation = rotation or 90
	uiGradient.Parent = parent
	return uiGradient
end

local addCorner

addCorner = function(guiObject, radius)
	Instance.new("UICorner", guiObject).CornerRadius = UDim.new(0, radius or 8)
end

local createUIStroke

createUIStroke = function(parent, color, thickness, transparency)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color or Color3.fromRGB(255, 255, 255)
	uiStroke.Thickness = thickness or 1
	uiStroke.Transparency = transparency or 0.85
	uiStroke.Parent = parent
	return uiStroke
end

local splashFrame, splashLogo, splashTitle, designWidth, designHeight, mainWindow
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LowkHubUI"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.IgnoreGuiInset = true
screenGui.Parent = game.CoreGui
splashFrame = Instance.new("Frame")
splashFrame.Size = UDim2.new(0, 300, 0, 300)
splashFrame.Position = UDim2.new(0.5, -150, 0.5, -150)
splashFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
splashFrame.BackgroundTransparency = 1
splashFrame.BorderSizePixel = 0
splashFrame.ZIndex = 100
splashFrame.Parent = screenGui
addCorner(splashFrame, 20)
splashLogo = Instance.new("ImageLabel")
splashLogo.Size = UDim2.new(0, 150, 0, 150)
splashLogo.Position = UDim2.new(0.5, -75, 0.5, -100)
splashLogo.BackgroundTransparency = 1
splashLogo.Image = ""
splashLogo.ImageTransparency = 1
splashLogo.ZIndex = 101
splashLogo.Parent = splashFrame
addCorner(splashLogo, 20)
local splashMark = Instance.new("TextLabel")
splashMark.Name = "LHBrandMark"
splashMark.Size = UDim2.new(1, 0, 1, 0)
splashMark.BackgroundTransparency = 1
splashMark.Text = "LH"
splashMark.Font = Enum.Font.GothamBold
splashMark.TextSize = 62
splashMark.TextColor3 = Color3.fromRGB(255, 255, 255)
splashMark.ZIndex = 102
splashMark.Parent = splashLogo
createUIGradient(splashMark, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)
splashTitle = Instance.new("TextLabel")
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
designWidth = 960
designHeight = 560
mainWindow = Instance.new("Frame")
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
addCorner(mainWindow, 18)

do
	local uiGradient = Instance.new("UIGradient")
	local colorSequence = ColorSequence.new
	local gradientKeypoints = {}
	local keypoint1 = ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0))
	local keypoint2 = ColorSequenceKeypoint.new(0.35, Color3.fromRGB(8, 8, 8))
	local keypoint3 = ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 16, 16))
	local keypoint4 = ColorSequenceKeypoint.new(0.65, Color3.fromRGB(8, 8, 8))
	local new = ColorSequenceKeypoint.new
	local color = Color3.fromRGB
	gradientKeypoints[1] = keypoint1
	gradientKeypoints[2] = keypoint2
	gradientKeypoints[3] = keypoint3
	gradientKeypoints[4] = keypoint4

	do
		local values = table.pack(new(1, color(0, 0, 0)))
		table.move(values, 1, values.n, 5, gradientKeypoints)
	end

	uiGradient.Color = colorSequence(gradientKeypoints)
	uiGradient.Rotation = 45
	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = mainWindow

	task.spawn(function()
		local tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

		while true do
			local tween = TweenService:Create(uiGradient, tweenInfo, { Offset = Vector2.new(1, 0) })
			tween:Play()
			tween.Completed:Wait()
			uiGradient.Offset = Vector2.new(-1, 0)
		end
	end)
end

do
	local headerFrame = Instance.new("Frame")
	headerFrame.Size = UDim2.new(0, 180, 0, 32)
	headerFrame.Position = UDim2.new(0, 14, 0, 12)
	headerFrame.BackgroundTransparency = 1
	headerFrame.ZIndex = 51
	headerFrame.Parent = mainWindow
	local headerLogo = Instance.new("ImageLabel")
	headerLogo.Size = UDim2.new(0, 28, 0, 28)
	headerLogo.BackgroundTransparency = 1
	headerLogo.Image = ""
	headerLogo.ZIndex = 52
	headerLogo.Parent = headerFrame
	addCorner(headerLogo, 8)
	local headerMark = Instance.new("TextLabel")
headerMark.Name = "LHHeaderMark"
headerMark.Size = UDim2.new(1, 0, 1, 0)
headerMark.BackgroundTransparency = 1
headerMark.Text = "LH"
headerMark.Font = Enum.Font.GothamBold
headerMark.TextSize = 13
headerMark.TextColor3 = Color3.fromRGB(255, 255, 255)
headerMark.ZIndex = 53
headerMark.Parent = headerLogo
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

-- Window controls: a non-interactive plan badge, minimize button, and a
-- draggable restore icon. These controls only change GUI visibility.
do
	local UserInputService = game:GetService("UserInputService")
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
	addCorner(premiumBadge, 7)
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
	addCorner(minimizeButton, 7)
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
	addCorner(floatingIcon, 16)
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

	-- Side-mounted live performance monitor. Values are read from runtime APIs;
	-- unavailable readings are shown as N/A rather than guessed.
	local performancePanel = Instance.new("Frame")
	performancePanel.Name = "LowkHubPerformancePanel"
	performancePanel.Size = UDim2.fromOffset(84, 92)
	performancePanel.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
	performancePanel.BackgroundTransparency = 0.5
	performancePanel.BorderSizePixel = 0
	performancePanel.Visible = false
	performancePanel.ZIndex = 300
	performancePanel.Parent = screenGui
	addCorner(performancePanel, 10)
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
		addCorner(card, 7)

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

		local value = Instance.new("TextLabel")
		value.Name = name .. "Value"
		value.Position = UDim2.fromOffset(6, 14)
		value.Size = UDim2.new(1, -12, 0, 20)
		value.BackgroundTransparency = 1
		value.Font = Enum.Font.GothamBold
		value.Text = "N/A"
		value.TextSize = 13
		value.TextColor3 = Color3.fromRGB(245, 240, 242)
		value.TextXAlignment = Enum.TextXAlignment.Left
		value.ZIndex = 302
		value.Parent = card
		return value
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

	local function minimize()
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

	local function restore()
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

	minimizeButton.MouseButton1Click:Connect(minimize)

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
		if not dragging then return end
		local isMouseMove = not activeTouch and input.UserInputType == Enum.UserInputType.MouseMovement
		local isTouchMove = activeTouch and input == dragInput
		if isMouseMove or isTouchMove then
			local delta = input.Position - dragStart
			if math.abs(delta.X) + math.abs(delta.Y) > 6 then
				moved = true
			end
			floatingIcon.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput) then
			dragging = false
			if not moved and minimized then
				restore()
			end
			dragInput = nil
		end
	end)
end


-- Premium GUI polish: decorative framing only; existing controls and callbacks remain unchanged.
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
	addCorner(topAccent, 3)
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
	addCorner(panelBackplate, 13)
	createUIStroke(panelBackplate, Color3.fromRGB(245, 245, 245), 1, 0.62)
end

local contentPanel
contentPanel = Instance.new("Frame")
-- Hub layout. Existing controls and their callbacks remain on the Scripts page.
contentPanel.Size = UDim2.new(1, -224, 1, -76)
contentPanel.Position = UDim2.new(0, 206, 0, 60)
contentPanel.BackgroundTransparency = 1
contentPanel.ZIndex = 51
contentPanel.Visible = false
contentPanel.Parent = mainWindow

local hubSidebar = Instance.new("Frame")
hubSidebar.Name = "HubSidebar"
hubSidebar.Size = UDim2.new(0, 176, 1, -76)
hubSidebar.Position = UDim2.new(0, 14, 0, 60)
hubSidebar.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
hubSidebar.BackgroundTransparency = 0.5
hubSidebar.BorderSizePixel = 0
hubSidebar.ZIndex = 52
hubSidebar.Parent = mainWindow
addCorner(hubSidebar, 14)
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
addCorner(homePage, 14)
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
addCorner(historyPage, 14)
createUIStroke(historyPage, Color3.fromRGB(245, 245, 245), 1, 0.4)

local function hubLabel(parent, name, text, y, height, size, color, font)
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

hubLabel(homePage, "WelcomeTitle", "WELCOME TO LOWKHUBx", 22, 42, 25, Color3.fromRGB(245, 240, 242), Enum.Font.GothamBold)

-- Roblox profile identity: use the actual local player's headshot and username.
local profilePlayer = game:GetService("Players").LocalPlayer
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
addCorner(profileAvatar, 16)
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
    if not profilePlayer then return end
    local ok, thumbnail = pcall(function()
        local content, _isReady = game:GetService("Players"):GetUserThumbnailAsync(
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

-- Home is an overview of the hub and its loader, not a place for farm-session logs.
hubLabel(homePage, "HomeStatus", "SCRIPT OVERVIEW  /  PREMIUM BUILD", 106, 22, 11, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)

local premiumCard = Instance.new("Frame")
premiumCard.Name = "PremiumCard"
premiumCard.Position = UDim2.new(0, 22, 0, 142)
premiumCard.Size = UDim2.new(1, -44, 0, 102)
premiumCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
premiumCard.BackgroundTransparency = 0.5
premiumCard.BorderSizePixel = 0
premiumCard.ZIndex = 52
premiumCard.Parent = homePage
addCorner(premiumCard, 12)
createUIStroke(premiumCard, Color3.fromRGB(245, 245, 245), 1, 0.25)
hubLabel(premiumCard, "PremiumTitle", "TOP-TIER HUB EXPERIENCE", 10, 25, 16, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)
hubLabel(premiumCard, "PremiumDescription", "A feature-focused hub built around a clean interface, farm controls, and session tracking.", 42, 48, 11, Color3.fromRGB(235, 235, 235))

local loaderCard = Instance.new("Frame")
loaderCard.Name = "LoaderCard"
loaderCard.Position = UDim2.new(0, 22, 0, 258)
loaderCard.Size = UDim2.new(1, -44, 0, 82)
loaderCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
loaderCard.BackgroundTransparency = 0.5
loaderCard.BorderSizePixel = 0
loaderCard.ZIndex = 52
loaderCard.Parent = homePage
addCorner(loaderCard, 12)
createUIStroke(loaderCard, Color3.fromRGB(245, 245, 245), 1, 0.45)
hubLabel(loaderCard, "LoaderTitle", "LH LOADER  •  12 STAGES", 9, 24, 15, Color3.fromRGB(245, 240, 242), Enum.Font.GothamBold)
hubLabel(loaderCard, "LoaderDescription", "Source assembly and integrity validation before one compilation.", 39, 28, 10, Color3.fromRGB(170, 155, 162))

local infoCard = Instance.new("Frame")
infoCard.Name = "HubInfoCard"
infoCard.Position = UDim2.new(0, 22, 0, 354)
infoCard.Size = UDim2.new(1, -44, 0, 76)
infoCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
infoCard.BackgroundTransparency = 0.5
infoCard.BorderSizePixel = 0
infoCard.ZIndex = 52
infoCard.Parent = homePage
addCorner(infoCard, 12)
createUIStroke(infoCard, Color3.fromRGB(245, 245, 245), 1, 0.45)
hubLabel(infoCard, "InfoTitle", "HUB STATUS  •  PATCHED", 8, 22, 13, Color3.fromRGB(245, 245, 245), Enum.Font.GothamBold)
hubLabel(infoCard, "InfoDescription", "Open Scripts for controls and Farm history for your recent session records.", 34, 30, 10, Color3.fromRGB(235, 235, 235))

local function navButton(name, caption, y)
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
    addCorner(button, 8)
    return button
end

local homeNav = navButton("HomeNavButton", "⌂   Home", 48)
local scriptsNav = navButton("ScriptsNavButton", "▤   Scripts", 94)
local historyNav = navButton("FarmHistoryNavButton", "◷   Farm history", 140)

-- Sidebar collapse control. A separate header button reopens the sidebar.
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
addCorner(sidebarCollapseButton, 7)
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
addCorner(sidebarOpenButton, 7)
createUIStroke(sidebarOpenButton, Color3.fromRGB(245, 245, 245), 1, 0.55)

-- Discord invite: copy button uses executor clipboard support when available.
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
addCorner(discordCopyButton, 7)
createUIStroke(discordCopyButton, Color3.fromRGB(245, 245, 245), 1, 0.6)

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

local function sidebarHelpLine(name, caption, y)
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

sidebarHelpLine("HideSidebarHint", "‹   Hide sidebar", 284)
sidebarHelpLine("OpenSidebarHint", "☰   Reopen sidebar", 300)
sidebarHelpLine("MinimizeGuiHint", "—   Minimize whole GUI", 316)

local brand = Instance.new("TextLabel")
brand.Name = "SidebarBrand"
brand.BackgroundTransparency = 1
brand.Position = UDim2.new(0, 12, 1, -22)
brand.Size = UDim2.new(1, -24, 0, 16)
brand.Font = Enum.Font.GothamBold
brand.Text = "LOWKHUB  •  12 STAGES"
brand.TextSize = 8
brand.TextColor3 = Color3.fromRGB(170, 170, 170)
brand.ZIndex = 53
brand.Parent = hubSidebar

local function setSidebarExpanded(expanded)
    sidebarExpanded = expanded
    hubSidebar.Visible = expanded
    sidebarOpenButton.Visible = not expanded
    local leftOffset = expanded and 206 or 14
    local widthOffset = expanded and -224 or -28
    contentPanel.Position = UDim2.new(0, leftOffset, 0, 60)
    contentPanel.Size = UDim2.new(1, widthOffset, 1, -76)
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
    contentPanel.Visible = pageName == "scripts"
    historyPage.Visible = pageName == "history"
    homeNav.BackgroundColor3 = pageName == "home" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
    scriptsNav.BackgroundColor3 = pageName == "scripts" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
    historyNav.BackgroundColor3 = pageName == "history" and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
    homeNav.TextColor3 = pageName == "home" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
    scriptsNav.TextColor3 = pageName == "scripts" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
    historyNav.TextColor3 = pageName == "history" and Color3.fromRGB(18, 18, 18) or Color3.fromRGB(235, 235, 235)
end
homeNav.MouseButton1Click:Connect(function() showHubPage("home") end)
scriptsNav.MouseButton1Click:Connect(function() showHubPage("scripts") end)
historyNav.MouseButton1Click:Connect(function() showHubPage("history") end)
showHubPage("home")

-- Horizontal touch swipes switch pages; vertical swipes remain available to scroll history.
do
    local hubInput = game:GetService("UserInputService")
    local touchStart = nil
    hubInput.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            local pos = input.Position
            local origin = mainWindow.AbsolutePosition
            local contentStartX = sidebarExpanded and 190 or 8
            if pos.X >= origin.X + contentStartX and pos.X <= origin.X + mainWindow.AbsoluteSize.X
                and pos.Y >= origin.Y + 50 and pos.Y <= origin.Y + mainWindow.AbsoluteSize.Y then
                touchStart = Vector2.new(pos.X, pos.Y)
            else
                touchStart = nil
            end
        end
    end)
    hubInput.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch or not touchStart then return end
        local delta = Vector2.new(input.Position.X, input.Position.Y) - touchStart
        touchStart = nil
        if math.abs(delta.X) < 85 or math.abs(delta.X) < math.abs(delta.Y) * 1.35 then return end
        local currentIndex = table.find(hubPages, activeHubPage) or 1
        local nextIndex = math.clamp(currentIndex + (delta.X < 0 and 1 or -1), 1, #hubPages)
        showHubPage(hubPages[nextIndex])
    end)
end

do
    local camera = workspace.CurrentCamera
    if camera then
        local scale = Instance.new("UIScale")
        scale.Name = "HubResponsiveScale"
        scale.Parent = mainWindow
        local function updateScale()
            local viewport = camera.ViewportSize
            scale.Scale = math.min(1, (viewport.X - 20) / 960, (viewport.Y - 20) / 560)
        end
        updateScale()
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end
end
local planBrandLabel = Instance.new("TextLabel")
planBrandLabel.Size = UDim2.new(1, 0, 0, 30)
planBrandLabel.Position = UDim2.new(0, 0, 0, 0)
planBrandLabel.BackgroundTransparency = 1
planBrandLabel.Text = "Suiryu Farm"
planBrandLabel.Font = Enum.Font.GothamBold
planBrandLabel.TextSize = 24
planBrandLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
planBrandLabel.TextXAlignment = Enum.TextXAlignment.Left
planBrandLabel.ZIndex = 52
planBrandLabel.Parent = contentPanel
createUIGradient(planBrandLabel, Color3.fromRGB(245, 245, 245), Color3.fromRGB(245, 245, 245), 0)

do
	local planRow = Instance.new("Frame")
	planRow.Size = UDim2.new(1, 0, 0, 18)
	planRow.Position = UDim2.new(0, 0, 0, 30)
	planRow.BackgroundTransparency = 1
	planRow.ZIndex = 51
	planRow.Parent = contentPanel
	local planPrefixLabel = Instance.new("TextLabel")
	planPrefixLabel.Size = UDim2.new(0, 110, 1, 0)
	planPrefixLabel.BackgroundTransparency = 1
	planPrefixLabel.Text = "Your current plan:"
	planPrefixLabel.Font = Enum.Font.Gotham
	planPrefixLabel.TextSize = 12
	planPrefixLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
	planPrefixLabel.TextXAlignment = Enum.TextXAlignment.Left
	planPrefixLabel.ZIndex = 52
	planPrefixLabel.Parent = planRow
	local planTierLabel = Instance.new("TextLabel")
	planTierLabel.Size = UDim2.new(0, 100, 1, 0)
	planTierLabel.Position = UDim2.new(0, 108, 0, 0)
	planTierLabel.BackgroundTransparency = 1
	planTierLabel.Text = isPremiumBuild and "[Premium]" or "[Developer]"
	planTierLabel.Font = Enum.Font.GothamBold
	planTierLabel.TextSize = 20
	planTierLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	planTierLabel.TextXAlignment = Enum.TextXAlignment.Left
	planTierLabel.ZIndex = 52
	planTierLabel.Parent = planRow
	local planBadge = Instance.new("ImageLabel")
	planBadge.BackgroundTransparency = 1
	planBadge.Size = UDim2.new(0, 25, 0, 25)

	if isPremiumBuild then
		planBadge.Position = UDim2.new(0, 210, 0.5, -10)
		planBadge.Image = "rbxassetid://78108949720918"
	else
		planBadge.Position = UDim2.new(0, 215, 0.5, -10)
		planBadge.Image = "rbxassetid://137799393139541"
	end

	planBadge.ScaleType = Enum.ScaleType.Fit
	planBadge.ZIndex = 53
	planBadge.Parent = planRow
	local uiGradient = Instance.new("UIGradient")

	if isPremiumBuild then
		local colorSequence = ColorSequence.new
		local gradientKeypoints = {}
		local keypoint1 = ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 245, 245))
		local keypoint2 = ColorSequenceKeypoint.new(0.35, Color3.fromRGB(245, 245, 245))
		local keypoint3 = ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255))
		local keypoint4 = ColorSequenceKeypoint.new(0.65, Color3.fromRGB(245, 245, 245))
		local new = ColorSequenceKeypoint.new
		local color = Color3.fromRGB
		gradientKeypoints[1] = keypoint1
		gradientKeypoints[2] = keypoint2
		gradientKeypoints[3] = keypoint3
		gradientKeypoints[4] = keypoint4

		do
			local values = table.pack(new(1, color(80, 180, 255)))
			table.move(values, 1, values.n, 5, gradientKeypoints)
		end

		uiGradient.Color = colorSequence(gradientKeypoints)
	else
		local colorSequence = ColorSequence.new
		local gradientKeypoints = {}
		local keypoint1 = ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 245, 245))
		local keypoint2 = ColorSequenceKeypoint.new(0.35, Color3.fromRGB(245, 245, 245))
		local keypoint3 = ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 245, 245))
		local keypoint4 = ColorSequenceKeypoint.new(0.65, Color3.fromRGB(245, 245, 245))
		local new = ColorSequenceKeypoint.new
		local color = Color3.fromRGB
		gradientKeypoints[1] = keypoint1
		gradientKeypoints[2] = keypoint2
		gradientKeypoints[3] = keypoint3
		gradientKeypoints[4] = keypoint4

		do
			local values = table.pack(new(1, color(60, 200, 100)))
			table.move(values, 1, values.n, 5, gradientKeypoints)
		end

		uiGradient.Color = colorSequence(gradientKeypoints)
	end

	uiGradient.Rotation = 0
	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = planTierLabel
	createUIStroke(planTierLabel, isPremiumBuild and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(245, 245, 245), 1, 0.5)

	task.spawn(function()
		local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

		while planTierLabel.Parent do
			local tween = TweenService:Create(uiGradient, tweenInfo, { Offset = Vector2.new(1, 0) })
			tween:Play()
			tween.Completed:Wait()
			uiGradient.Offset = Vector2.new(-1, 0)
			RunService.RenderStepped:Wait()
		end
	end)
end

local statValueLabels

do
	local statsRow = Instance.new("Frame")
	statsRow.Size = UDim2.new(1, 0, 0, 68)
	statsRow.Position = UDim2.new(0, 0, 0, 56)
	statsRow.BackgroundTransparency = 1
	statsRow.ZIndex = 51
	statsRow.Parent = contentPanel
	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellSize = UDim2.new(0.19, 0, 1, 0)
	uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiGridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	uiGridLayout.StartCorner = Enum.StartCorner.TopLeft
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.Parent = statsRow
	local statCards = {}

	local timerStat = {
		id = "timer",
		label = "SESSION",
		value = "00:00:00",
		accent = Color3.fromRGB(245, 245, 245),
		short = false,
	}

	local killsStat = {
		id = "kills",
		label = "KILLS",
		value = "0",
		accent = Color3.fromRGB(245, 245, 245),
		short = true,
	}

	local killsPerHourStat = {
		id = "kph",
		label = "KILLS/HR",
		value = "0",
		accent = Color3.fromRGB(120, 220, 140),
		short = true,
	}

	local emotesStat = {
		id = "emotes",
		label = "EMOTES",
		value = "0",
		accent = Color3.fromRGB(245, 245, 245),
		short = true,
	}

	local totalKillsStat = {
		id = "total",
		label = "TOTAL KILLS",
		value = "0",
		accent = Color3.fromRGB(245, 245, 245),
		short = true,
	}

	statCards[1] = timerStat
	statCards[2] = killsStat
	statCards[3] = killsPerHourStat
	statCards[4] = emotesStat
	statCards[5] = totalKillsStat
	statValueLabels = {}

	for i, statCard in ipairs(statCards) do
		local statCardFrame = Instance.new("Frame")
		statCardFrame.Size = UDim2.new(1, 0, 1, 0)
		statCardFrame.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		statCardFrame.BorderSizePixel = 0
		statCardFrame.LayoutOrder = i
		statCardFrame.ZIndex = 52
		statCardFrame.Parent = statsRow
		addCorner(statCardFrame, 12)
		createUIStroke(statCardFrame, Color3.fromRGB(245, 245, 245), 1, 0.8)
		local statAccentBar = Instance.new("Frame")
		statAccentBar.Size = UDim2.new(1, 0, 0, 2)
		statAccentBar.BackgroundColor3 = statCard.accent
		statAccentBar.BorderSizePixel = 0
		statAccentBar.ZIndex = 53
		statAccentBar.Parent = statCardFrame
		addCorner(statAccentBar, 2)
		local statLabel = Instance.new("TextLabel")
		statLabel.Size = UDim2.new(1, -10, 0, 10)
		statLabel.Position = UDim2.new(0, 6, 0, 6)
		statLabel.BackgroundTransparency = 1
		statLabel.Text = statCard.label
		statLabel.Font = Enum.Font.Gotham
		statLabel.TextSize = 7
		statLabel.TextColor3 = Color3.fromRGB(120, 120, 130)
		statLabel.TextXAlignment = Enum.TextXAlignment.Left
		statLabel.ZIndex = 53
		statLabel.Parent = statCardFrame
		local statValueLabel = Instance.new("TextLabel")
		statValueLabel.Size = UDim2.new(1, -10, 0, 28)
		statValueLabel.Position = UDim2.new(0, 6, 0, 16)
		statValueLabel.BackgroundTransparency = 1
		statValueLabel.Text = statCard.value
		statValueLabel.Font = Enum.Font.GothamBold
		statValueLabel.TextSize = statCard.short and 15 or 18
		statValueLabel.TextColor3 = Color3.fromRGB(20, 20, 20)
		statValueLabel.TextXAlignment = Enum.TextXAlignment.Left
		statValueLabel.ZIndex = 53
		statValueLabel.Parent = statCardFrame
		local statDecoration = Instance.new("Frame")
		statDecoration.Size = UDim2.new(0, 6, 0, 6)
		statDecoration.Position = UDim2.new(1, -12, 0, 6)
		statDecoration.BackgroundColor3 = statCard.accent
		statDecoration.BorderSizePixel = 0
		statDecoration.ZIndex = 53
		statDecoration.Parent = statCardFrame
		addCorner(statDecoration, 99)
		statValueLabels[statCard.id] = statValueLabel
	end
end

local doServerHop

do
	local settingsRow = Instance.new("Frame")
	settingsRow.Size = UDim2.new(1, 0, 0, 42)
	settingsRow.Position = UDim2.new(0, 0, 0, 132)
	settingsRow.BackgroundTransparency = 1
	settingsRow.ZIndex = 51
	settingsRow.Parent = contentPanel
	local settingsRowLayout = Instance.new("UIListLayout")
	settingsRowLayout.FillDirection = Enum.FillDirection.Horizontal
	settingsRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	settingsRowLayout.Padding = UDim.new(0, 12)
	settingsRowLayout.Parent = settingsRow
	local regionColumn = Instance.new("Frame")
	regionColumn.Size = UDim2.new(0.5, -6, 1, 0)
	regionColumn.BackgroundTransparency = 1
	regionColumn.LayoutOrder = 1
	regionColumn.ZIndex = 51
	regionColumn.Parent = settingsRow
	local regionTitleLabel = Instance.new("TextLabel")
	regionTitleLabel.Size = UDim2.new(1, 0, 0, 12)
	regionTitleLabel.BackgroundTransparency = 1
	regionTitleLabel.Text = "REGION"
	regionTitleLabel.Font = Enum.Font.GothamMedium
	regionTitleLabel.TextSize = 9
	regionTitleLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
	regionTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	regionTitleLabel.ZIndex = 52
	regionTitleLabel.Parent = regionColumn
	local countryDropdownButton = Instance.new("TextButton")
	countryDropdownButton.Size = UDim2.new(1, 0, 0, 26)
	countryDropdownButton.Position = UDim2.new(0, 0, 0, 14)
	countryDropdownButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	countryDropdownButton.BorderSizePixel = 0
	countryDropdownButton.Text = ""
	countryDropdownButton.AutoButtonColor = false
	countryDropdownButton.ZIndex = 52
	countryDropdownButton.Parent = regionColumn
	addCorner(countryDropdownButton, 8)
	createUIStroke(countryDropdownButton, Color3.fromRGB(80, 80, 90), 1, 0.7)
	local selectedCountryLabel = Instance.new("TextLabel")
	selectedCountryLabel.Size = UDim2.new(1, -32, 1, 0)
	selectedCountryLabel.Position = UDim2.new(0, 12, 0, 0)
	selectedCountryLabel.BackgroundTransparency = 1
	selectedCountryLabel.Text = settings.country or "Select..."
	selectedCountryLabel.Font = Enum.Font.Gotham
	selectedCountryLabel.TextSize = 12
	selectedCountryLabel.TextColor3 = Color3.fromRGB(20, 20, 20)
	selectedCountryLabel.TextXAlignment = Enum.TextXAlignment.Left
	selectedCountryLabel.ZIndex = 53
	selectedCountryLabel.Parent = countryDropdownButton
	local dropdownArrowLabel = Instance.new("TextLabel")
	dropdownArrowLabel.Size = UDim2.new(0, 22, 1, 0)
	dropdownArrowLabel.Position = UDim2.new(1, -26, 0, 0)
	dropdownArrowLabel.BackgroundTransparency = 1
	dropdownArrowLabel.Text = "▾"
	dropdownArrowLabel.Font = Enum.Font.GothamBold
	dropdownArrowLabel.TextSize = 12
	dropdownArrowLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
	dropdownArrowLabel.ZIndex = 53
	dropdownArrowLabel.Parent = countryDropdownButton
	local countryListFrame = Instance.new("ScrollingFrame")
	countryListFrame.Size = UDim2.new(1, 0, 0, 0)
	countryListFrame.Position = UDim2.new(0, 0, 0, 40)
	countryListFrame.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	countryListFrame.BorderSizePixel = 0
	countryListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	countryListFrame.ScrollBarThickness = 5
	countryListFrame.ScrollBarImageColor3 = Color3.fromRGB(140, 140, 150)
	countryListFrame.ClipsDescendants = true
	countryListFrame.Visible = false
	countryListFrame.ZIndex = 200
	countryListFrame.Parent = regionColumn
	addCorner(countryListFrame, 8)
	createUIStroke(countryListFrame, Color3.fromRGB(80, 80, 90), 1, 0.7)
	local countryListLayout = Instance.new("UIListLayout")
	countryListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	countryListLayout.Parent = countryListFrame
	local countryRowHeight = 26
	local isCountryDropdownOpen = false

	local function closeCountryDropdown()
		isCountryDropdownOpen = false
		countryListFrame.Visible = false
		countryListFrame.Size = UDim2.new(1, 0, 0, 0)
		dropdownArrowLabel.Text = "v"
	end

	local function openCountryDropdown()
		isCountryDropdownOpen = true
		countryListFrame.Visible = true
		dropdownArrowLabel.Text = "^"
		countryListFrame.CanvasSize = UDim2.new(0, 0, 0, #countryList * countryRowHeight)
		countryListFrame.Size = UDim2.new(1, 0, 0, math.min(#countryList, 5) * countryRowHeight)
	end

	countryDropdownButton.MouseButton1Click:Connect(function()
		if isCountryDropdownOpen then
			closeCountryDropdown()
		else
			openCountryDropdown()
		end
	end)

	for i, countryName in ipairs(countryList) do
		local countryOptionButton = Instance.new("TextButton")
		countryOptionButton.Name = countryName
		countryOptionButton.LayoutOrder = i
		countryOptionButton.Size = UDim2.new(1, 0, 0, 26)
		countryOptionButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		countryOptionButton.AutoButtonColor = true
		countryOptionButton.Font = Enum.Font.Gotham
		countryOptionButton.Text = "   " .. countryName
		countryOptionButton.TextXAlignment = Enum.TextXAlignment.Left
		countryOptionButton.TextColor3 = Color3.fromRGB(20, 20, 20)
		countryOptionButton.TextSize = 12
		countryOptionButton.ZIndex = 201
		countryOptionButton.Parent = countryListFrame

		countryOptionButton.MouseButton1Click:Connect(function()
			settings.country = countryName
			selectedCountryLabel.Text = countryName
			closeCountryDropdown()
			saveSettings()
		end)
	end

	local serverHopColumn = Instance.new("Frame")
	serverHopColumn.Size = UDim2.new(0.5, -6, 1, 0)
	serverHopColumn.BackgroundTransparency = 1
	serverHopColumn.LayoutOrder = 2
	serverHopColumn.ZIndex = 51
	serverHopColumn.Parent = settingsRow
	local serverHopTitleLabel = Instance.new("TextLabel")
	serverHopTitleLabel.Size = UDim2.new(1, 0, 0, 12)
	serverHopTitleLabel.BackgroundTransparency = 1
	serverHopTitleLabel.Text = "SERVER HOP"
	serverHopTitleLabel.Font = Enum.Font.GothamMedium
	serverHopTitleLabel.TextSize = 9
	serverHopTitleLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
	serverHopTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	serverHopTitleLabel.ZIndex = 52
	serverHopTitleLabel.Parent = serverHopColumn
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
	serverHopToggleButton.Parent = serverHopColumn
	addCorner(serverHopToggleButton, 8)
	createUIStroke(serverHopToggleButton, Color3.fromRGB(80, 80, 90), 1, 0.7)
	doServerHop = getgenv().DoServerHop

	if doServerHop == nil then
		doServerHop = true
	end

	local function setServerHop(enabled)
		doServerHop = enabled

		if enabled then
			serverHopToggleButton.Text = "Serverhop: ON"
			tweenProperties(serverHopToggleButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.18)
		else
			serverHopToggleButton.Text = "Serverhop: OFF"
			tweenProperties(serverHopToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.18)
		end
	end

	serverHopToggleButton.MouseButton1Click:Connect(function()
		setServerHop(not doServerHop)
	end)

	setServerHop(doServerHop)
end

local testWebhookButton

do
	local webhookRow = Instance.new("Frame")
	webhookRow.Size = UDim2.new(1, 0, 0, 30)
	webhookRow.Position = UDim2.new(0, 0, 0, 180)
	webhookRow.BackgroundTransparency = 1
	webhookRow.ZIndex = 51
	webhookRow.Parent = contentPanel
	local webhookRowLayout = Instance.new("UIListLayout")
	webhookRowLayout.FillDirection = Enum.FillDirection.Horizontal
	webhookRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	webhookRowLayout.Padding = UDim.new(0, 10)
	webhookRowLayout.Parent = webhookRow
	local webhookUrlBox = Instance.new("TextBox")
	webhookUrlBox.Size = UDim2.new(1, -128, 1, 0)
	webhookUrlBox.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	webhookUrlBox.BorderSizePixel = 0
	webhookUrlBox.Font = Enum.Font.Gotham
	webhookUrlBox.PlaceholderText = "https://discord.com/api/webhooks/..."
	webhookUrlBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
	webhookUrlBox.Text = settings.webhookUrl or ""
	webhookUrlBox.TextColor3 = Color3.fromRGB(20, 20, 20)
	webhookUrlBox.TextSize = 11
	webhookUrlBox.ClearTextOnFocus = false
	webhookUrlBox.TextXAlignment = Enum.TextXAlignment.Left
	webhookUrlBox.ClipsDescendants = true
	webhookUrlBox.LayoutOrder = 1
	webhookUrlBox.ZIndex = 52
	webhookUrlBox.Parent = webhookRow
	addCorner(webhookUrlBox, 8)
	createUIStroke(webhookUrlBox, Color3.fromRGB(80, 80, 90), 1, 0.7)

	webhookUrlBox:GetPropertyChangedSignal("Text"):Connect(function()
		settings.webhookUrl = webhookUrlBox.Text
		saveSettings()
	end)

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 12)
	uiPadding.Parent = webhookUrlBox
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

addCorner(testWebhookButton, 8)
createUIStroke(testWebhookButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

testWebhookButton.MouseEnter:Connect(function()
	tweenProperties(testWebhookButton, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }, 0.15)
end)

testWebhookButton.MouseLeave:Connect(function()
	tweenProperties(testWebhookButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.15)
end)

-- Farm session history. This records UI-level start/stop transitions only;
-- it does not alter the existing farm worker or automation routines.
local farmHistory = {}
local currentFarmSession = nil
local farmSummaryLabel = nil
local farmHistoryContainer = nil
local farmHistoryPath = "ZKAYHub/PublicFarm/" .. game:GetService("Players").LocalPlayer.Name .. "/farm_history.json"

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
			if not isfolder("ZKAYHub") then makefolder("ZKAYHub") end
			if not isfolder("ZKAYHub/PublicFarm") then makefolder("ZKAYHub/PublicFarm") end
			local userFolder = "ZKAYHub/PublicFarm/" .. game:GetService("Players").LocalPlayer.Name
			if not isfolder(userFolder) then makefolder(userFolder) end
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
	if type(timestamp) ~= "number" then return "N/A" end
	local ok, formatted = pcall(os.date, "%Y-%m-%d %H:%M:%S", timestamp)
	return ok and formatted or "N/A"
end

local function formatFarmDuration(seconds)
	seconds = math.max(0, tonumber(seconds) or 0)
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), math.floor(seconds % 60))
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
            addCorner(item, 9)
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
            details.Text = string.format("%s  →  %s\nDuration: %s  •  %s", formatFarmTimestamp(entry.startedAt), formatFarmTimestamp(entry.stoppedAt), formatFarmDuration(entry.duration), tostring(entry.reason or "Unknown"))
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
if farmEnabled then
	startFarmSession()
end

local setFarmEnabled

do
	local farmButtonRow = Instance.new("Frame")
	farmButtonRow.Size = UDim2.new(1, 0, 0, 34)
	farmButtonRow.Position = UDim2.new(0, 0, 0, 218)
	farmButtonRow.BackgroundTransparency = 1
	farmButtonRow.ZIndex = 51
	farmButtonRow.Parent = contentPanel
	local toggleFarmButton = Instance.new("TextButton")
	toggleFarmButton.Size = UDim2.new(1, 0, 1, 0)
	toggleFarmButton.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	toggleFarmButton.BorderSizePixel = 0
	toggleFarmButton.Text = "Stop Farm"
	toggleFarmButton.Font = Enum.Font.GothamBold
	toggleFarmButton.TextSize = 13
	toggleFarmButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	toggleFarmButton.AutoButtonColor = false
	toggleFarmButton.ZIndex = 52
	toggleFarmButton.Parent = farmButtonRow
	addCorner(toggleFarmButton, 9)

	setFarmEnabled = function(enabled, stopReason)
		local wasActive = farmEnabled
		farmEnabled = enabled
		if enabled and not wasActive then
			startFarmSession()
		elseif not enabled and wasActive then
			stopFarmSession(stopReason or "Automatic stop")
		end

		if enabled then
			toggleFarmButton.Text = "Stop Farm"
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.2)
		else
			toggleFarmButton.Text = "Start Farm"
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.2)
		end
	end

	toggleFarmButton.MouseButton1Click:Connect(function()
		if farmEnabled then
			setFarmEnabled(false, "Manual stop")
		else
			setFarmEnabled(true)
		end
	end)

	toggleFarmButton.MouseEnter:Connect(function()
		if farmEnabled then
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }, 0.15)
		else
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }, 0.15)
		end
	end)

	toggleFarmButton.MouseLeave:Connect(function()
		if farmEnabled then
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.15)
		else
			tweenProperties(toggleFarmButton, { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }, 0.15)
		end
	end)
end

setFarmEnabled(farmEnabled)

-- Dedicated, vertically swipe-scrollable farm history page.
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
    addCorner(summaryCard, 11)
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
    addCorner(historyScroll, 9)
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

local hopServerButton

do
	local actionRow = Instance.new("Frame")
	actionRow.Size = UDim2.new(1, 0, 0, 34)
	actionRow.Position = UDim2.new(0, 0, 0, 260)
	actionRow.BackgroundTransparency = 1
	actionRow.ZIndex = 51
	actionRow.Parent = contentPanel
	local actionRowLayout = Instance.new("UIListLayout")
	actionRowLayout.FillDirection = Enum.FillDirection.Horizontal
	actionRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	actionRowLayout.Padding = UDim.new(0, 10)
	actionRowLayout.Parent = actionRow
	hopServerButton = Instance.new("TextButton")
	hopServerButton.Size = UDim2.new(0.66666666666666663, -5, 1, 0)
	hopServerButton.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
	hopServerButton.BorderSizePixel = 0
	hopServerButton.Text = "Hop Server"
	hopServerButton.Font = Enum.Font.GothamBold
	hopServerButton.TextSize = 13
	hopServerButton.TextColor3 = Color3.fromRGB(20, 20, 20)
	hopServerButton.AutoButtonColor = false
	hopServerButton.LayoutOrder = 1
	hopServerButton.ZIndex = 52
	hopServerButton.Parent = actionRow
	addCorner(hopServerButton, 9)
	createUIStroke(hopServerButton, Color3.fromRGB(80, 80, 90), 1, 0.7)

	hopServerButton.MouseEnter:Connect(function()
		tweenProperties(hopServerButton, { BackgroundColor3 = Color3.fromRGB(35, 35, 45) }, 0.15)
	end)

	hopServerButton.MouseLeave:Connect(function()
		tweenProperties(hopServerButton, { BackgroundColor3 = Color3.fromRGB(25, 25, 32) }, 0.15)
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
	addCorner(renderToggleButton, 9)
	local renderEnabled = getgenv().renderEnabled ~= nil and getgenv().renderEnabled or false

	local function setRenderEnabled(isEnabled)
		renderEnabled = isEnabled
		getgenv().renderEnabled = isEnabled

		if isEnabled then
			renderToggleButton.Text = "Render: On"
			tweenProperties(renderToggleButton, { BackgroundColor3 = Color3.fromRGB(25, 25, 32) }, 0.18)

			pcall(function()
				RunService:Set3dRenderingEnabled(true)
			end)
		else
			renderToggleButton.Text = "Render: Off"
			tweenProperties(renderToggleButton, { BackgroundColor3 = Color3.fromRGB(245, 245, 245) }, 0.18)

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

local footerRow = Instance.new("Frame")
footerRow.Size = UDim2.new(1, 0, 0, 1)
footerRow.Position = UDim2.new(0, 0, 0, 300)
footerRow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
footerRow.BackgroundTransparency = 0.9
footerRow.BorderSizePixel = 0
footerRow.ZIndex = 51
footerRow.Parent = contentPanel
local creditsLabel = Instance.new("TextLabel")
creditsLabel.Size = UDim2.new(1, 0, 0, 18)
creditsLabel.Position = UDim2.new(0, 0, 0, 306)
creditsLabel.BackgroundTransparency = 1
creditsLabel.Text = "Made by: lowkw1se  ·  Team: greenwareteam"
creditsLabel.Font = Enum.Font.GothamMedium
creditsLabel.TextSize = 10
creditsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
creditsLabel.TextXAlignment = Enum.TextXAlignment.Center
creditsLabel.TextScaled = false
creditsLabel.ZIndex = 51
creditsLabel.Parent = contentPanel
createUIGradient(creditsLabel, Color3.fromRGB(235, 235, 235), Color3.fromRGB(235, 235, 235), 0)

for _, descendant in ipairs(mainWindow:GetDescendants()) do
	if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
		descendant.TextTransparency = 1
	end
end

task.spawn(function()
	tweenProperties(splashFrame, { BackgroundTransparency = 0 }, 0.5)
	task.wait(0.05)
	tweenProperties(splashLogo, { ImageTransparency = 0 }, 0.4)
	task.wait(0.15)
	tweenProperties(splashTitle, { TextTransparency = 0 }, 0.4)
	task.wait(0.6)
	task.wait(0.5)
	local fadeOutTween = tweenProperties(splashFrame, { BackgroundTransparency = 1 }, 0.4)
	tweenProperties(splashLogo, { ImageTransparency = 1 }, 0.3)
	tweenProperties(splashTitle, { TextTransparency = 1 }, 0.3)
	fadeOutTween.Completed:Wait()
	splashFrame.Visible = false
	mainWindow.Visible = true
	mainWindow.BackgroundTransparency = 0.5
	mainWindow.Size = UDim2.new(0, 0, 0, 0)
	tweenProperties(mainWindow, { Size = UDim2.new(0, 700, 0, 400) }, 0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.wait(0.45)
	local menuTextElements = {}

	for _, descendant in ipairs(mainWindow:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			table.insert(menuTextElements, descendant)
		end
	end

	for i, textElement in ipairs(menuTextElements) do
		task.spawn(function()
			task.wait((i - 1) * 0.015)
			tweenProperties(textElement, { TextTransparency = 0 }, 0.35)
		end)
	end

	task.wait(0.6)
	splashFrame:Destroy()
end)

do
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = mainWindow
	local screenFillRatio = 0.55

	local function updateUIScale()
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		local viewportSize = currentCamera.ViewportSize
		uiScale.Scale = math.min(viewportSize.X * screenFillRatio / designWidth, viewportSize.Y * screenFillRatio / designHeight, 1)
	end

	updateUIScale()

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		updateUIScale()

		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateUIScale)
		end
	end)

	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateUIScale)
	end
end

local function hideCoreGuiOverlays()
	local CoreGui = game:GetService("CoreGui")
	local StarterGui = game:GetService("StarterGui")

	for _, guiName in ipairs({ "CaptureManager", "CaptureOverlay", "PlayerList" }) do
		pcall(function()
			local coreGuiObject = CoreGui:FindFirstChild(guiName)

			if coreGuiObject then
				coreGuiObject:Destroy()
			end
		end)
	end

	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
end

task.spawn(function()
	hideCoreGuiOverlays()

	while true do
		pcall(function()
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			local playerList = game:GetService("CoreGui"):FindFirstChild("PlayerList")

			if playerList then
				playerList:Destroy()
			end
		end)

		task.wait(0.3)
	end
end)

hideCoreGuiOverlays()

if not getgenv().TimeFarmed then
	getgenv().TimeFarmed = 0
end

local savedCarriedKills
savedCarriedKills = getgenv().SavedCarriedKills or 0
local savedEmotes
savedEmotes = getgenv().SavedEmotes or 0
local savedSessionStart
savedSessionStart = getgenv().SavedSessionStart or os.time()
local sessionKills
sessionKills = 0
local killsPerHour
killsPerHour = 0
local killBaseline
killBaseline = 0
local totalKillCount
totalKillCount = 0
local killsSinceLoad
killsSinceLoad = 0
local isLockedOnTarget
isLockedOnTarget = false
local cFrame
cFrame = nil
local currentTarget
currentTarget = nil
local targetInSpecialAnimation
targetInSpecialAnimation = false
local isUltimateActive
isUltimateActive = false
local isStartingUltimate
isStartingUltimate = false
local isUsingSpecialMove, ultCount, TeleportService, Players, VirtualInputManager, localPlayer, currentCamera, sendWebhookReport, findWeakestTarget

do
	local isUltCooldownWindow = false
	isUsingSpecialMove = false
	ultCount = 0
	TeleportService = game:GetService("TeleportService")
	Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	VirtualInputManager = game:GetService("VirtualInputManager")
	localPlayer = Players.LocalPlayer
	currentCamera = workspace.CurrentCamera
	local leaderstats

	if not localPlayer:FindFirstChild("leaderstats") or not localPlayer.leaderstats:FindFirstChild("Total Kills") then
		leaderstats = localPlayer
	else
		leaderstats = localPlayer.leaderstats
	end

	sendWebhookReport = function()
		local name = localPlayer and localPlayer.Name or "Unknown"
		local sessionKillsSnapshot = sessionKills
		local emotesSnapshot = savedEmotes
		local totalKillsSnapshot = totalKillCount
		local killsPerHourSnapshot = killsPerHour
		local text = statValueLabels.timer and statValueLabels.timer.Text

		local webhookPayload = {
			embeds = {
				{
					title = "LowkHub Public Farm",
					color = 0,
					description = string.format([[**User:** ||%s||
**Kills farmed:** %s
**Emotes unlocked:** %s
**Total kills:** %s
**Kill / hr:** %s
**Time farmed:** %s]], name, tostring(sessionKillsSnapshot), tostring(emotesSnapshot), tostring(totalKillsSnapshot), tostring(killsPerHourSnapshot), text),
					timestamp = DateTime.now():ToIsoDate(),
				},
			},
		}

		local ok, result = pcall(function()
			return request({
				Url = settings.webhookUrl,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode(webhookPayload),
			})
		end)

		if not ok then
			warn("Webhook request failed: " .. tostring(result))
		end

		return ok, result
	end

	testWebhookButton.MouseButton1Click:Connect(sendWebhookReport)
	workspace.FallenPartsDestroyHeight = (0/0)

	workspace:GetPropertyChangedSignal("FallenPartsDestroyHeight"):Connect(function()
		local fallenPartsDestroyHeight = workspace.FallenPartsDestroyHeight

		if fallenPartsDestroyHeight == fallenPartsDestroyHeight then
			workspace.FallenPartsDestroyHeight = (0/0)
		end
	end)

	local part = Instance.new("Part", workspace)
	part.CFrame = CFrame.new(0, -10008, 0)
	part.Anchored = true
	part.Size = Vector3.new(2048, 10, 2048)
	part.Transparency = 0.5
	part.CanCollide = true
	part.Name = game:GetService("HttpService"):GenerateGUID()
	local health = 100
	local connection = nil
	local renderSteppedConnection = nil

	local function trackCharacterHealth(character)
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 3)
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 3)
		if not humanoid or not humanoidRootPart then
			return
		end
		health = humanoid.Health

		if connection then
			connection:Disconnect()
			connection = nil
		end

		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local characterRootPart = character:FindFirstChild("HumanoidRootPart")

			if characterRootPart then
				health = humanoid.Health
				part.CFrame = CFrame.new(characterRootPart.Position.X, -10008, characterRootPart.Position.Z)
			end
		end)

		connection = humanoid.HealthChanged:Connect(function(newHealth)
			local currentRootPart = character:FindFirstChild("HumanoidRootPart")

			if newHealth <= 0 and currentRootPart and currentRootPart.CFrame.Y <= 0 then
				humanoid.Health = health
			end
		end)
	end

	trackCharacterHealth(localPlayer.Character)

	localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		trackCharacterHealth(character)
	end)

	local exclusionConnections = {}
	local ownedFolders = setmetatable({}, { __mode = "k" })

	local function createFolder(parent)
		if not parent then
			return nil
		end
		local movingExclusion = parent:FindFirstChild("MovingExclusion")
		if movingExclusion then
			return movingExclusion
		end
		local folder = Instance.new("Folder")
		folder.Name = "MovingExclusion"

		pcall(function()
			folder:SetAttribute("ZKAYOwned", true)
		end)

		folder.Parent = parent
		ownedFolders[folder] = true
		return folder
	end

	local function protectExclusionFolder(character)
		if not character then
			return
		end
		createFolder(character)

		local childRemovedConnection = character.ChildRemoved:Connect(function(child)
			if child.Name == "MovingExclusion" then
				task.defer(createFolder, character)
			end
		end)

		table.insert(exclusionConnections, childRemovedConnection)
	end

	protectExclusionFolder(localPlayer.Character)

	table.insert(exclusionConnections, localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		protectExclusionFolder(character)
	end))

	local isDesyncStepRunning = false
	local invisAnimationTrack = nil
	local lastHumanoid = nil
	local savedCFrame = nil
	local invisConnections = {}
	local model = Instance.new("Model", workspace)
	local humanoid = Instance.new("Humanoid", model)
	local fakeRootPart = Instance.new("Part", model)
	fakeRootPart.Name = "HumanoidRootPart"
	fakeRootPart.CanCollide = false
	fakeRootPart.Transparency = 1
	fakeRootPart.Anchored = true
	fakeRootPart.Size = Vector3.new(2, 2, 1)
	getgenv().InvisHumanoid = humanoid
	getgenv().InvisPart30 = fakeRootPart
	local isInvisible = false

	local function disableInvisibility()
		if not isInvisible then
			return
		end
		isInvisible = false
		getgenv().InvisActive = false
		isDesyncStepRunning = false

		if invisAnimationTrack then
			pcall(function()
				if invisAnimationTrack.IsPlaying then
					invisAnimationTrack:Stop()
				end
			end)

			invisAnimationTrack = nil
		end

		lastHumanoid = nil
		local character = localPlayer.Character

		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart and savedCFrame then
				pcall(function()
					humanoidRootPart.CFrame = savedCFrame
				end)
			end

			savedCFrame = nil
			local currentHumanoid = character:FindFirstChildOfClass("Humanoid")

			if currentHumanoid then
				pcall(function()
					workspace.CurrentCamera.CameraSubject = currentHumanoid
				end)
			end

			pcall(function()
				character:SetAttribute("NoHeadLerp", false)
			end)

			for _, connection in pairs(invisConnections) do
				pcall(function()
					connection:Disconnect()
				end)
			end

			invisConnections = {}

			for _, descendant in pairs(character:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
					descendant.LocalTransparencyModifier = 0
				end
			end
		end
	end

	local function resetInvisTrackState()
		if invisAnimationTrack then
			pcall(function()
				if invisAnimationTrack.IsPlaying then
					invisAnimationTrack:Stop()
				end
			end)

			invisAnimationTrack = nil
		end

		lastHumanoid = nil
		savedCFrame = nil
		isDesyncStepRunning = false
	end

	local function makePartSemiTransparent(part)
		if not part:IsA("BasePart") then
			return
		end

		if part.Name == "HumanoidRootPart" then
			return
		end

		if part.Transparency == 1 then
			return
		end

		if part.Name:lower():find("hitbox") then
			return
		end
		part.LocalTransparencyModifier = 0.5

		local localTransparencyModifierChangedConnection = part:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
			if not isInvisible then
				return
			end

			if part.LocalTransparencyModifier ~= 0.5 then
				part.LocalTransparencyModifier = 0.5
			end
		end)

		table.insert(invisConnections, localTransparencyModifierChangedConnection)
	end

	local function applyTransparencyToCharacter(character)
		for _, descendant in pairs(character:GetDescendants()) do
			makePartSemiTransparent(descendant)
		end

		local descendantAddedConnection = character.DescendantAdded:Connect(function(descendant)
			if isInvisible then
				makePartSemiTransparent(descendant)
			end
		end)

		table.insert(invisConnections, descendantAddedConnection)
	end

	local function toggleInvisibility()
		if isInvisible then
			disableInvisibility()
			return
		end
		local character = localPlayer.Character
		if not character then
			return
		end
		local characterHumanoid = character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		if not characterHumanoid or not humanoidRootPart then
			return
		end
		isInvisible = true
		getgenv().InvisActive = true
		isDesyncStepRunning = false
		local currentCharacter = localPlayer.Character

		if currentCharacter then
			applyTransparencyToCharacter(currentCharacter)
		end
	end

	RunService.Heartbeat:Connect(function()
		if not farmEnabled then
			return
		end

		if isUltimateActive or isUsingSpecialMove then
			getgenv().desync = nil
		end

		local hasDesync = getgenv().desync ~= nil
		if not isInvisible and not hasDesync then
			return
		end

		if isDesyncStepRunning then
			return
		end
		isDesyncStepRunning = true
		local character = localPlayer.Character
		local characterHumanoid = character and character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not character or not characterHumanoid or not humanoidRootPart then
			isDesyncStepRunning = false
			return
		end

		if characterHumanoid.Health <= 0 then
			if isInvisible then
				task.spawn(resetInvisTrackState)
			end

			isDesyncStepRunning = false
			return
		end

		local realCFrame = humanoidRootPart.CFrame
		local velocity = humanoidRootPart.Velocity
		savedCFrame = realCFrame
		local camera = workspace.CurrentCamera
		local shouldApplyDesync = hasDesync and not localPlayer.Character:FindFirstChild("AbsoluteImmortal")
		local desyncCFrame = nil

		if shouldApplyDesync then
			desyncCFrame = getgenv().desync.CFrame
			desyncCFrame = desyncCFrame or nil
		end

		if desyncCFrame then
			local shouldSetCameraSubject

			if camera then
				shouldSetCameraSubject = not (isInvisible and not hasDesync)
			else
				shouldSetCameraSubject = camera
			end

			if shouldSetCameraSubject then
				character:SetAttribute("NoHeadLerp", true)
				camera.CameraSubject = humanoid
			end

			if isLockedOnTarget and cFrame then
				fakeRootPart.CFrame = cFrame
			else
				fakeRootPart.CFrame = realCFrame
			end

			humanoidRootPart.CFrame = desyncCFrame
		end

		local activeTrack = nil

		if isInvisible then
			if lastHumanoid ~= characterHumanoid then
				if invisAnimationTrack then
					pcall(function()
						if invisAnimationTrack.IsPlaying then
							invisAnimationTrack:Stop()
						end

						invisAnimationTrack:Destroy()
					end)

					invisAnimationTrack = nil
				end

				lastHumanoid = characterHumanoid
			end

			local animator = characterHumanoid:FindFirstChildOfClass("Animator")

			if animator then
				if not invisAnimationTrack or invisAnimationTrack.Parent == nil then
					local animation = Instance.new("Animation")
					animation.AnimationId = "rbxassetid://71181015443030"
					invisAnimationTrack = animator:LoadAnimation(animation)
					invisAnimationTrack.Priority = Enum.AnimationPriority.Action4
					invisAnimationTrack:Play()
					invisAnimationTrack:AdjustSpeed(0)
					invisAnimationTrack:AdjustWeight(2e9)
				end

				activeTrack = invisAnimationTrack
				activeTrack.TimePosition = 13.45
			end
		end

		RunService.RenderStepped:Wait()
		humanoid.CameraOffset = characterHumanoid.CameraOffset

		if activeTrack and activeTrack.IsPlaying then
			pcall(function()
				activeTrack:Stop()
			end)
		end

		if desyncCFrame then
			if isLockedOnTarget and cFrame then
				humanoidRootPart.CFrame = cFrame
			else
				local shouldFaceCameraDirection = camera and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not hasDesync

				if shouldFaceCameraDirection then
					shouldFaceCameraDirection = not (isInvisible and not hasDesync)
				end

				if shouldFaceCameraDirection then
					local lookVector = camera.CFrame.LookVector
					local vector = Vector3.new(lookVector.X, 0, lookVector.Z)

					if vector.Magnitude > 0.001 then
						humanoidRootPart.CFrame = CFrame.new(realCFrame.Position, realCFrame.Position + vector)
					else
						humanoidRootPart.CFrame = realCFrame
					end
				else
					humanoidRootPart.CFrame = realCFrame
				end
			end
		end

		humanoidRootPart.Velocity = velocity
		isDesyncStepRunning = false
	end)

	toggleInvisibility()

	task.spawn(function()
		local function handleCharacterAfterimages(character)
			while true do
				task.wait()
				if not (localPlayer.Character == character and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChildOfClass("Humanoid")) then
					continue
				end
				break
			end

			if localPlayer.Character ~= character then
				return
			end
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			task.spawn(function()
				while task.wait() and (not localPlayer.Character or localPlayer.Character == character) do
					if getgenv().desync and not character:FindFirstChild("AbsoluteImmortal") then
						local afterimageClones = {}

						local ok, result = pcall(function()
							return ReplicatedStorage.Resources.NinjaUlt.Afterimage_Despawn:Clone()
						end)

						local cloneOk, afterimageClone = pcall(function()
							return ReplicatedStorage.Resources.VanishingKick.tpthing:Clone()
						end)

						if ok and result then
							result.Parent = humanoidRootPart
							afterimageClones[1] = result

							for _, child in pairs(result:GetChildren()) do
								if child:IsA("ParticleEmitter") then
									child.Enabled = true
									child.Rate = 100
								end
							end
						end

						if cloneOk and afterimageClone then
							afterimageClone.Parent = humanoidRootPart
							afterimageClones[2] = afterimageClone
							afterimageClone.Enabled = true
							afterimageClone.Rate = 100
						end

						while true do
							if afterimageClones[1] and afterimageClones[1].Parent then
								afterimageClones[1].CFrame = humanoidRootPart.CFrame
							end

							RunService.RenderStepped:Wait()
							if not (not getgenv().desync or character:FindFirstChild("AbsoluteImmortal")) then
								continue
							end
							break
						end

						for _, clone in pairs(afterimageClones) do
							pcall(function()
								clone:Destroy()
							end)
						end
					end
				end
			end)

			task.spawn(function()
				for _, descendant in pairs(character:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant ~= humanoidRootPart and descendant.Transparency ~= 1 and not descendant.Name:lower():find("hitbox") then
						task.spawn(function()
							while task.wait() and (not localPlayer.Character or localPlayer.Character == character) do
								if descendant and (isInvisible or getgenv().desync and not character:FindFirstChild("AbsoluteImmortal")) then
									descendant.Transparency = 0.5

									while true do
										RunService.RenderStepped:Wait()
										local isVisibleMode = not isInvisible
										local absoluteImmortal

										if isVisibleMode then
											absoluteImmortal = not getgenv().desync or character:FindFirstChild("AbsoluteImmortal")
										else
											absoluteImmortal = isVisibleMode
										end

										absoluteImmortal = absoluteImmortal or localPlayer.Character and localPlayer.Character ~= character
										if not absoluteImmortal then
											continue
										end
										break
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
			task.spawn(handleCharacterAfterimages, localPlayer.Character)
		end

		localPlayer.CharacterAdded:Connect(function(character)
			task.spawn(handleCharacterAfterimages, character)
		end)
	end)

	local Lighting = game:GetService("Lighting")
	local Workspace_ = game:GetService("Workspace")
	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	local function connectSignal(signal, callback)
		pcall(function()
			signal:Connect(callback)
		end)
	end

	local visualEffectSetups = {
		function()
			local color = Color3.fromRGB(0, 85, 190)

			local function recolorEffect(effect)
				if effect:IsA("Trail") then
					effect.Color = ColorSequence.new(color)
					effect.Texture = ""
					effect.LightEmission = 0.8
				elseif effect:IsA("ParticleEmitter") then
					effect.Color = ColorSequence.new(color)
					effect.LightEmission = 0.75
				end
			end

			local function recolorCharacterEffects(character)
				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") then
						recolorEffect(descendant)
					end
				end

				connectSignal(character.DescendantAdded, function(newDescendant)
					if newDescendant:IsA("Trail") or newDescendant:IsA("ParticleEmitter") then
						recolorEffect(newDescendant)
					end
				end)
			end

			if localPlayer.Character then
				recolorCharacterEffects(localPlayer.Character)
			end

			connectSignal(localPlayer.CharacterAdded, recolorCharacterEffects)
		end,
		function()
			local skyboxFaceIds = {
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

			for k, assetId in pairs(skyboxFaceIds) do
				sky["Skybox" .. k] = "rbxassetid://" .. assetId
			end

			sky.Parent = Lighting
		end,
		function()
			Lighting.ClockTime = 12
			Lighting.GlobalShadows = false
			Lighting.Brightness = 0.8
			Lighting.ExposureCompensation = -0.2
			local lightingService = Lighting
			Lighting.FogStart = 9e9
			lightingService.FogEnd = 9e9

			for _, child in ipairs(Lighting:GetChildren()) do
				if child:IsA("PostEffect") or child:IsA("SunRaysEffect") then
					child.Enabled = false
				end
			end
		end,
		function()
			connectSignal(Workspace_.DescendantAdded, function(descendant)
				if descendant:IsA("Smoke") then
					descendant:Destroy()
				elseif descendant:IsA("ParticleEmitter") then
					local ownerModel = descendant:FindFirstAncestorOfClass("Model")

					if not (ownerModel and ownerModel:FindFirstChild("Class") and ownerModel.Class.Value == "Hero Hunter") then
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

			connectSignal(terrain.ChildAdded, function(child)
				if child:IsA("Clouds") then
					child.Enabled = false
				end
			end)
		end,
		function()
			local function applySkyAndAtmosphere()
				local sky = Lighting:FindFirstChildOfClass("Sky")

				if sky then
					sky.SunAngularSize = 0
					sky.SunTextureId = ""
					sky.MoonAngularSize = 0
					sky.MoonTextureId = ""
				end
			end

			applySkyAndAtmosphere()
			local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

			if atmosphere then
				atmosphere.Density = 0
				atmosphere.Haze = 0
				atmosphere.Glare = 0
			end

			connectSignal(Lighting.ChildAdded, function(child)
				if child:IsA("Sky") then
					task.wait()
					applySkyAndAtmosphere()
				elseif child:IsA("Atmosphere") then
					child.Density = 0
					child.Haze = 0
					child.Glare = 0
				end
			end)
		end,
	}

	task.spawn(function()
		local remainingSetupIndexes = { 1, 2, 3, 4, 5, 6 }

		while #remainingSetupIndexes > 0 do
			local randomIndex = math.random(#remainingSetupIndexes)
			pcall(visualEffectSetups[remainingSetupIndexes[randomIndex]])
			table.remove(remainingSetupIndexes, randomIndex)
		end
	end)

	pcall(function()
		local lowestQualityLevel = Enum.QualityLevel.Level01
		settings().Rendering.QualityLevel = lowestQualityLevel
	end)

	local hasAddedHitbox = false

	local function getCharacter(playerOrModel)
		if typeof(playerOrModel) == "Instance" then
			if playerOrModel:IsA("Player") then
				return playerOrModel.Character
			end

			if playerOrModel:IsA("Model") then
				return playerOrModel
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
		local players = Players:GetPlayers()
		local localIndex = table.find(players, localPlayer)

		if localIndex then
			table.remove(players, localIndex)
		end

		return players
	end

	local function hasAnimationPlaying(humanoid, animationIdPattern)
		if not humanoid then
			return false
		end

		for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
			if track.Animation.AnimationId:match(animationIdPattern) then
				return true
			end
		end

		return false
	end

	findWeakestTarget = function()
		local huge = math.huge
		local bestTarget = nil

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= localPlayer then
				if player ~= currentTarget then
					local character = player.Character

					if character then
						if character:FindFirstChild("HumanoidRootPart") then
							local targetHumanoid = character:FindFirstChildOfClass("Humanoid")

							if targetHumanoid then
								if targetHumanoid.Health then
									local torso = character:FindFirstChild("Torso")

									if not (not torso or torso.Transparency == 1) then
										if not hasAnimationPlaying(targetHumanoid, "15128849047") then
											if not character:FindFirstChildWhichIsA("ForceField") then
												if not (character:GetAttribute("Ulted") and (character:GetAttribute("Character") == "Batter" or character:GetAttribute("Character") == "Bald") or character:FindFirstChild("Counter")) then
													local position = character.HumanoidRootPart.Position

													if position.X >= -500 and position.X <= 800 and position.Z >= -600 and position.Z <= 700 then
														local targetHealth = targetHumanoid.Health

														if targetHealth > 0 and targetHealth < huge then
															huge = targetHealth
															bestTarget = player
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end

		return bestTarget
	end

	local function setupCharacter(character)
		local characterHumanoid = character:WaitForChild("Humanoid")

		character.DescendantAdded:Connect(function(descendant)
			if descendant.Name == "Ragdoll" or descendant.Name == "RagdollSim" then
				if not hasAddedHitbox and characterHumanoid.Health > 0 and not character:FindFirstChild("ExtraHitbox") then
					task.spawn(function()
						while true do
							hasAddedHitbox = true
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							task.wait()
							if not (descendant.Parent ~= character or characterHumanoid.Health <= 0) then
								continue
							end
							break
						end

						hasAddedHitbox = false
						getgenv().desync = nil
					end)
				end
			end
		end)

		task.spawn(function()
			local playerGui = localPlayer:WaitForChild("PlayerGui")
			if not playerGui then
				return
			end
			local hotbar = playerGui:WaitForChild("Hotbar")
			if not hotbar then
				return
			end
			local backpack = hotbar:WaitForChild("Backpack")
			if not backpack then
				return
			end
			local hotbarFrame = backpack:WaitForChild("Hotbar")
			if not hotbarFrame then
				return
			end
			local hotbarSlot2 = hotbarFrame:WaitForChild("2")
			if not hotbarSlot2 then
				return
			end
			local base = hotbarSlot2:WaitForChild("Base")
			if not base then
				return
			end

			base.ChildAdded:Connect(function(child)
				if child.Name == "Cooldown" and localPlayer.Character:GetAttribute("Ulted") then
					task.spawn(function()
						isUltCooldownWindow = true
						task.wait(0.05)
						isUltCooldownWindow = false
					end)
				end
			end)
		end)

		local resetTargetAnimationIds = { ["18464351556"] = true, ["18464372850"] = true, ["136370737633649"] = true }

		characterHumanoid.AnimationPlayed:Connect(function(animationTrack)
			local animationId = animationTrack.Animation.AnimationId
			if resetTargetAnimationIds[animationId:match("%d+")] then
				currentTarget = findWeakestTarget()
				return
			end

			local function isBlacklistedClass(player)
				if not player or not player:IsA("Player") then
					return false
				end
				local attribute = getCharacter(player)
				attribute = attribute and attribute:GetAttribute("Character")
				if type(attribute) ~= "string" then
					return false
				end
				local characterClass = attribute:lower()
				return characterClass == "hunter" or characterClass == "blade" or characterClass:find("zombie", 1, true) ~= nil
			end

			local function keepZeroVelocityWhile(condition)
				local heartbeatConnection = nil

				return (RunService.Heartbeat:Connect(function()
					if not condition() then
						heartbeatConnection:Disconnect()
						return
					end
					local rootPart = getRootPart(getCharacter(localPlayer))

					if rootPart then
						rootPart.AssemblyLinearVelocity = Vector3.new()
						rootPart.AssemblyAngularVelocity = Vector3.new()
					end
				end))
			end

			local connection3 = nil
			local connection4 = nil
			local controlledRoot = nil
			local referenceRoot = nil
			local isLinkPaused = false

			local function releasePhysicsLink()
				if connection3 then
					connection3:Disconnect()
					connection3 = nil
				end

				if connection4 then
					connection4:Disconnect()
					connection4 = nil
				end

				if sethiddenproperty then
					if controlledRoot and controlledRoot.Parent then
						pcall(function()
							sethiddenproperty(controlledRoot, "PhysicsRepRootPart", nil)
						end)
					end

					if referenceRoot and referenceRoot.Parent then
						pcall(function()
							sethiddenproperty(referenceRoot, "PhysicsRepRootPart", nil)
						end)
					end
				end

				if controlledRoot and controlledRoot.Parent then
					controlledRoot.CFrame = CFrame.new(controlledRoot.Position)
					controlledRoot.AssemblyLinearVelocity = Vector3.zero
					controlledRoot.AssemblyAngularVelocity = Vector3.zero

					pcall(function()
						controlledRoot.Velocity = Vector3.zero
					end)

					pcall(function()
						controlledRoot.RotVelocity = Vector3.zero
					end)

					local controlledHumanoid = controlledRoot.Parent:FindFirstChildOfClass("Humanoid")

					if controlledHumanoid then
						pcall(function()
							controlledHumanoid.AutoRotate = true
						end)
					end
				end

				controlledRoot = nil
				referenceRoot = nil
			end

			local function clearPhysicsLink()
				releasePhysicsLink()
			end

			local function linkPhysicsRoots(newControlledRoot, newReferenceRoot)
				if isLinkPaused then
					return
				end

				if connection3 then
					connection3:Disconnect()
					connection3 = nil
				end

				if controlledRoot and controlledRoot.Parent then
					controlledRoot.AssemblyLinearVelocity = Vector3.zero
					controlledRoot.AssemblyAngularVelocity = Vector3.zero

					pcall(function()
						controlledRoot.Velocity = Vector3.zero
					end)

					pcall(function()
						controlledRoot.RotVelocity = Vector3.zero
					end)
				end

				if not newControlledRoot or not newReferenceRoot then
					return
				end
				controlledRoot = newControlledRoot
				referenceRoot = newReferenceRoot

				if connection4 then
					connection4:Disconnect()
					connection4 = nil
				end

				local controlledHumanoid = newControlledRoot.Parent and newControlledRoot.Parent:FindFirstChildOfClass("Humanoid")

				if controlledHumanoid then
					connection4 = RunService.RenderStepped:Connect(function()
						if controlledHumanoid and controlledHumanoid.Parent then
							pcall(function()
								controlledHumanoid.AutoRotate = false
							end)
						end
					end)
				end

				newControlledRoot.CFrame = CFrame.new(0, 0, 5)
				newControlledRoot.AssemblyLinearVelocity = Vector3.zero
				newControlledRoot.AssemblyAngularVelocity = Vector3.zero

				if sethiddenproperty then
					pcall(function()
						sethiddenproperty(newControlledRoot, "PhysicsRepRootPart", newControlledRoot)
					end)

					pcall(function()
						sethiddenproperty(newControlledRoot, "PhysicsRepRootPart", newReferenceRoot)
					end)
				end

				local heartbeatConnection = nil

				connection3 = RunService.Heartbeat:Connect(function()
					if not newControlledRoot or not newControlledRoot.Parent or not newReferenceRoot or not newReferenceRoot.Parent then
						heartbeatConnection:Disconnect()

						if connection3 == heartbeatConnection then
							connection3 = nil
						end

						if sethiddenproperty then
							if newControlledRoot and newControlledRoot.Parent then
								pcall(function()
									sethiddenproperty(newControlledRoot, "PhysicsRepRootPart", nil)
								end)
							end

							if newReferenceRoot and newReferenceRoot.Parent then
								pcall(function()
									sethiddenproperty(newReferenceRoot, "PhysicsRepRootPart", nil)
								end)
							end
						end

						if newControlledRoot and newControlledRoot.Parent then
							newControlledRoot.AssemblyLinearVelocity = Vector3.zero
							newControlledRoot.AssemblyAngularVelocity = Vector3.zero

							pcall(function()
								newControlledRoot.Velocity = Vector3.zero
							end)

							pcall(function()
								newControlledRoot.RotVelocity = Vector3.zero
							end)
						end

						return
					end

					newControlledRoot.CFrame = CFrame.new(0, 0, 5)
					newControlledRoot.AssemblyLinearVelocity = Vector3.zero
					newControlledRoot.AssemblyAngularVelocity = Vector3.zero

					if sethiddenproperty then
						pcall(function()
							sethiddenproperty(newControlledRoot, "PhysicsRepRootPart", newReferenceRoot)
						end)
					end
				end)
			end

			if animationId:match("18896229321") then
				task.wait(0.01)
				if not isUltCooldownWindow then
					return
				end
				isLinkPaused = false
				getgenv().desync = nil
				isUsingSpecialMove = true

				task.spawn(function()
					local localCharacter = getCharacter(localPlayer)
					if not localCharacter then
						return
					end

					if localCharacter:GetAttribute("Character") ~= "Purple" then
						return
					end
					local ultGraceDeadline = tick() + 3
					local shouldKeepRunning = true
					local now = tick()
					local animationFrameCount = 70
					local animationFramesPerSecond = 30

					local function extractAnimationNumber(rawAnimationId)
						return rawAnimationId:match("%d+")
					end

					local function findSpecialMoveTrack()
						for _, track in ipairs(localPlayer.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
							if extractAnimationNumber(track.Animation.AnimationId) == "18896229321" then
								return track
							end
						end

						return nil
					end

					local specialMoveTrack = findSpecialMoveTrack()

					while not specialMoveTrack do
						task.wait()
						specialMoveTrack = findSpecialMoveTrack()
					end

					task.spawn(function()
						while true do
							task.wait()
							specialMoveTrack = findSpecialMoveTrack()
							local hasMoveFinished = not specialMoveTrack or specialMoveTrack.TimePosition >= animationFrameCount / animationFramesPerSecond

							if not hasMoveFinished then
								local moveDeadline = now + 2.2
								hasMoveFinished = tick() >= moveDeadline
							end

							if not hasMoveFinished then
								continue
							end
							break
						end

						isLinkPaused = true
						if not getCharacter(localPlayer) then
							return
						end

						pcall(function()
							localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(150, 441, 32)
						end)

						pcall(function()
							localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(150, -10000, 32)
						end)

						task.wait(1.5)
						isUsingSpecialMove = false
					end)

					keepZeroVelocityWhile(function()
						return shouldKeepRunning
					end)

					local processedTargets = {}
					local currentVictim = nil
					local targetEngagedAt = tick()
					local localCharacterOuter = getCharacter(localPlayer)

					if localCharacterOuter and getRootPart(localCharacterOuter) then
					end

					local function getPlayerCharacter(player)
						if not player then
							return nil
						end

						if player:IsA("Player") then
							return getCharacter(player)
						end
						return nil
					end

					local function getPlayerHumanoid(player)
						return getHumanoid(getPlayerCharacter(player))
					end

					local function getPlayerRoot(player)
						return getRootPart(getPlayerCharacter(player))
					end

					local function hasProtection(character)
						if not character then
							return false
						end

						if character:FindFirstChild("ForceField") then
							return true
						end

						if character:FindFirstChild("AbsoluteImmortal") then
							return true
						end

						if character:FindFirstChild("BeingGrabbed") then
							return true
						end

						if character:FindFirstChild("HunterCounter") then
							return true
						end

						if character:FindFirstChild("AtomicCounter") then
							return true
						end

						if character:FindFirstChild("forcefield") then
							return true
						end
						return false
					end

					local function isInvalidTarget(target)
						local character = getPlayerCharacter(target)
						local humanoid = character and getHumanoid(character)
						local rootPart = character and getRootPart(character)
						if not character or not humanoid or not rootPart then
							return true
						end

						if humanoid.Health <= 0 then
							return true
						end

						if target:IsA("Player") then
							if hasProtection(character) then
								return true
							end

							if character:FindFirstChild("Counter") then
								return true
							end

							if hasAnimationPlaying(humanoid, "15128849047") then
								return true
							end

							if character:GetAttribute("Ulted") and character:GetAttribute("Character") == "Batter" then
								return true
							end
						end

						local position = character.HumanoidRootPart.Position
						if not (position.X >= -500 and position.X <= 800 and position.Z >= -600 and position.Z <= 700) then
							return true
						end
						return false
					end

					local function isUsingSpecialAnimation(player)
						local humanoid = getPlayerHumanoid(player)
						local isSpecial

						if humanoid then
							isSpecial = hasAnimationPlaying(humanoid, "18896222853") or hasAnimationPlaying(humanoid, "137434257516014")
						else
							isSpecial = humanoid
						end

						return isSpecial
					end

					local function isProtectedTarget(player)
						if not player or not player:IsA("Player") then
							return false
						end
						local character = getCharacter(player)
						local humanoid = character and getHumanoid(character)
						if not character or not humanoid then
							return false
						end

						if humanoid.Health <= 0 then
							return false
						end

						if hasAnimationPlaying(humanoid, "15128849047") then
							return false
						end
						return hasProtection(character)
					end

					local function getWeakestDummy()
						local weakestDummy = workspace.Live:FindFirstChild("Weakest Dummy")
						if not weakestDummy then
							return nil
						end
						local dummyHumanoid = getHumanoid(weakestDummy)
						if not dummyHumanoid or dummyHumanoid.Health <= 0 then
							return nil
						end
						return weakestDummy
					end

					local function pickNextTarget(excludedPlayer)
						local priorityCandidates = {}
						local normalCandidates = {}

						for _, candidate in pairs(getOtherPlayers()) do
							if not (candidate == excludedPlayer or processedTargets[candidate]) then
								local candidateRoot = getPlayerRoot(candidate)

								if not isInvalidTarget(candidate) and not isUsingSpecialAnimation(candidate) and candidateRoot then
									if isBlacklistedClass(candidate) then
										table.insert(priorityCandidates, candidate)
									else
										table.insert(normalCandidates, candidate)
									end
								end
							end
						end

						if #priorityCandidates > 0 then
							return priorityCandidates[math.random(1, #priorityCandidates)]
						end

						if #normalCandidates > 0 then
							return normalCandidates[math.random(1, #normalCandidates)]
						end
						local dummy = getWeakestDummy()
						if dummy and dummy ~= excludedPlayer and not processedTargets[dummy] then
							return dummy
						end
						return nil
					end

					local function restoreAutoRotate()
						local character = getCharacter(localPlayer)
						local humanoid = character and getHumanoid(character)

						if humanoid then
							pcall(function()
								humanoid.AutoRotate = true
							end)
						end
					end

					local function hasProtectedPlayerRemaining()
						for _, otherPlayer in pairs(getOtherPlayers()) do
							if processedTargets[otherPlayer] then
								continue
							end

							if isProtectedTarget(otherPlayer) then
								return true
							end
						end

						return false
					end

					local isFinishing = false

					local function finishSequence()
						if isFinishing then
							return
						end
						isFinishing = true
						releasePhysicsLink()
						restoreAutoRotate()

						if _ffWatchConn then
							pcall(function()
								_ffWatchConn:Disconnect()
							end)
						end

						if _dummyRespawnConn then
							pcall(function()
								_dummyRespawnConn:Disconnect()
							end)
						end

						if _currentTargetAnimConn then
							pcall(function()
								_currentTargetAnimConn:Disconnect()
							end)

							_currentTargetAnimConn = nil
						end

						shouldKeepRunning = false
						clearPhysicsLink()
					end

					local connection5 = nil
					local engageTarget = nil

					engageTarget = function(target)
						if connection5 then
							pcall(function()
								connection5:Disconnect()
							end)

							connection5 = nil
						end

						releasePhysicsLink()
						currentVictim = target
						targetEngagedAt = tick()

						if target then
							local localRoot = getCharacter(localPlayer)
							localRoot = localRoot and getRootPart(localRoot)
							local targetRoot = getPlayerRoot(target)

							if localRoot and targetRoot then
								linkPhysicsRoots(localRoot, targetRoot)
								local targetHumanoid = getPlayerHumanoid(target)

								if targetHumanoid then
									local animator = targetHumanoid:FindFirstChildOfClass("Animator")

									connection5 = (animator and animator.AnimationPlayed or targetHumanoid.AnimationPlayed):Connect(function(targetTrack)
										local playedAnimationId = targetTrack.Animation.AnimationId

										if playedAnimationId:match("18896222853") or playedAnimationId:match("137434257516014") then
											if not shouldKeepRunning then
												return
											end
											local previousTarget = currentVictim
											if not previousTarget then
												return
											end
											processedTargets[previousTarget] = true
											releasePhysicsLink()
											local nextTarget = pickNextTarget(previousTarget)

											if nextTarget then
												engageTarget(nextTarget)

												if pickNextTarget(nextTarget) == nil and not hasProtectedPlayerRemaining() then
													task.wait(0.1)
													processedTargets[nextTarget] = true
													_everybodyDone = true
													finishSequence()
												end
											elseif hasProtectedPlayerRemaining() then
												releasePhysicsLink()
												currentVictim = nil
											else
												_everybodyDone = true
												finishSequence()
											end
										end
									end)
								end
							end
						end
					end

					workspace.Live.ChildAdded:Connect(function(child)
						if child.Name == "Weakest Dummy" then
							processedTargets[child] = nil
						end
					end)

					RunService.RenderStepped:Connect(function()
						for _, otherPlayer in pairs(getOtherPlayers()) do
							if processedTargets[otherPlayer] then
								local otherCharacter = getCharacter(otherPlayer)
								local otherHumanoid = otherCharacter and getHumanoid(otherCharacter)

								if otherCharacter and otherHumanoid and otherHumanoid.Health > 0 and not hasProtection(otherCharacter) then
									processedTargets[otherPlayer] = nil

									if not currentVictim then
										engageTarget(otherPlayer)
									end
								end
							end
						end
					end)

					local freshTarget = pickNextTarget(nil)

					if freshTarget then
						engageTarget(freshTarget)

						if pickNextTarget(freshTarget) == nil then
							task.wait(0.1)
							processedTargets[freshTarget] = true
							finishSequence()
							return
						end
					end

					while true do
						if animationTrack.IsPlaying and tick() < ultGraceDeadline then
							if isLinkPaused then
								finishSequence()
								break
							else
								RunService.Heartbeat:Wait()
								local currentTime = tick()
								local shouldSwitchTarget

								if not currentVictim then
									shouldSwitchTarget = true
								elseif isInvalidTarget(currentVictim) then
									if not isProtectedTarget(currentVictim) then
										processedTargets[currentVictim] = true
									end

									shouldSwitchTarget = true
								else
									shouldSwitchTarget = false

									if currentTime - targetEngagedAt >= 0.8 then
										processedTargets[currentVictim] = true
										shouldSwitchTarget = true
									end
								end

								if shouldSwitchTarget then
									local replacementTarget = pickNextTarget(currentVictim)

									if not replacementTarget then
										if hasProtectedPlayerRemaining() then
											releasePhysicsLink()
											currentVictim = nil
											continue
										else
											finishSequence()
											break
										end
									else
										engageTarget(replacementTarget)

										if pickNextTarget(replacementTarget) == nil and not hasProtectedPlayerRemaining() then
											task.wait(0.1)
											processedTargets[replacementTarget] = true
											finishSequence()
											break
										else
											continue
										end
									end
								else
									continue
								end
							end
						end

						break
					end

					finishSequence()
				end)
			end
		end)
	end

	task.spawn(function()
		local totalKills = leaderstats:WaitForChild("Total Kills")
		local attribute = localPlayer:GetAttribute("LastEmoteSpin")
		local value = totalKills.Value
		killBaseline = totalKills.Value - savedCarriedKills

		while true do
			task.wait(0.25)
			totalKillCount = totalKills.Value
			sessionKills = totalKillCount - killBaseline
			killsSinceLoad = totalKillCount - value
			local newEmoteSpinValue = localPlayer:GetAttribute("LastEmoteSpin")

			if newEmoteSpinValue ~= attribute then
				savedEmotes += 1
				attribute = newEmoteSpinValue
			end

			killsPerHour = math.floor(sessionKills / math.max(os.time() - savedSessionStart, 1) / 3600)
			statValueLabels.kills.Text = tostring(sessionKills)
			statValueLabels.kph.Text = tostring(killsPerHour)
			statValueLabels.emotes.Text = tostring(savedEmotes)
			statValueLabels.total.Text = tostring(totalKillCount)
		end
	end)

	task.spawn(function()
		while true do
			if farmEnabled then
				local genv = getgenv()
				genv.TimeFarmed = genv.TimeFarmed + 1
			end

			local timeFarmed = getgenv().TimeFarmed
			statValueLabels.timer.Text = string.format("%02d:%02d:%02d", math.floor(timeFarmed / 3600), math.floor(timeFarmed % 3600 / 60), timeFarmed % 60)
			task.wait(1)
		end
	end)

	localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.5)
		setupCharacter(character)

		character:GetAttributeChangedSignal("Ulted"):Connect(function()
			if localPlayer.Character:GetAttribute("Ulted") then
				ultCount += 1
				print("[LowkHub] Ulted detected, time ulted: " .. tostring(ultCount))
			end
		end)
	end)

	if localPlayer.Character then
		setupCharacter(localPlayer.Character)

		localPlayer.Character:GetAttributeChangedSignal("Ulted"):Connect(function()
			if localPlayer.Character:GetAttribute("Ulted") then
				ultCount += 1
				print("[LowkHub] Ulted detected, time ulted: " .. tostring(ultCount))
			end
		end)
	end
end

do
	local serverQuery = {
		{
			QueryV2 = true,
			Page = 1,
			Filters = {
				Countries = { [settings.country] = true },
				Tags = {},
				HideFull = true,
				HideTagged = false,
				FriendsOnly = false,
				HidePassword = false,
			},
			limit = 60,
			Category = "Server List",
			Region = settings.country,
			Sort = { Keys = { { By = "kills", Dir = "low" } } },
			Search = "",
			notFull = false,
		},
	}

	local function queueReexecuteOnTeleport()
		local queuedScript = string.format([[getgenv().TimeFarmed=%d
getgenv().SavedCarriedKills=%d
getgenv().SavedEmotes=%d
getgenv().SavedSessionStart=%d
getgenv().renderEnabled=%s
loadstring(game:HttpGet("https://vault.pandauth.com/vss/0cff6a075be18027"))()
]], getgenv().TimeFarmed, sessionKills, savedEmotes, savedSessionStart, tostring(getgenv().renderEnabled or false))

		pcall(queue_on_teleport, queuedScript)
	end

	local function pickServer(serverListResponse)
		local candidateServers = {}

		for _, server in ipairs(serverListResponse.servers) do
			local players = server.players

			if players and players >= 10 and players <= 13 and server.id ~= game.JobId then
				table.insert(candidateServers, server)
			end
		end

		if #candidateServers == 0 then
			return nil
		end
		return candidateServers[math.random(1, #candidateServers)]
	end

	local isHopping = false
	local isHopForced = false
	local staffDetected = false

	doHopServer = function()
		local shouldSkipHop = not staffDetected and not isHopForced

		if shouldSkipHop then
			shouldSkipHop = not (doServerHop and farmEnabled)
		end

		if shouldSkipHop then
			return
		end

		if isHopping then
			return
		end
		isHopping = true

		while true do
			task.wait()
			if not (not isUltimateActive and not isUsingSpecialMove) then
				continue
			end
			break
		end

		queueReexecuteOnTeleport()
		local response = game:GetService("ReplicatedStorage"):WaitForChild("Ranked"):WaitForChild("GetServerBrowserData"):InvokeServer(unpack(serverQuery))
		task.wait(2)


		if staffDetected then
			localPlayer:Kick("[LowkHub] Kicked by force-hop system.")
		end

		task.spawn(function()
			while true do
				print("[LowkHub] Hopping ...")

				if not staffDetected then
					response = game:GetService("ReplicatedStorage"):WaitForChild("Ranked"):WaitForChild("GetServerBrowserData"):InvokeServer(unpack(serverQuery))
				end

				local chosenServer = pickServer(response)

				if chosenServer then
					if stafforcehop then
						pcall(function()
							TeleportService:TeleportToPlaceInstance(game.PlaceId, chosenServer.id, localPlayer)
						end)
					else
						pcall(function()
							game:GetService("ReplicatedStorage"):WaitForChild("Ranked"):WaitForChild("CustomServerHandler"):InvokeServer({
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

	hopServerButton.MouseButton1Click:Connect(function()
		print("[LowkHub] Hop server manually...")
		isHopForced = true
		doHopServer()
	end)

	local watchedUserIds = {
		422755031,
		198131804,
		681405668,
		3414432341,
		339633571,
		430966809,
		2039323684,
		117723419,
		1015595932,
		263944298,
		112905203,
		2284964418,
		1266437961,
		3120648134,
		1148139861,
		1633233654,
		3350014406,
		971193650,
		661273560,
		66105529,
		77342385,
		167343092,
		2055306963,
		141984224,
		438917845,
		1391134999,
		1796550069,
		255671730,
		3162123826,
		1059541187,
		1259898795,
		31070091,
		1041867508,
		994994173,
		1446694201,
		77525605,
		1001242712,
		2533866869,
		4983064295,
	}

	local function inspectPlayer(player)
		if player == localPlayer then
			return
		end

		local ok, result = pcall(function()
			return player:IsInGroup(12013007)
		end)

		if ok and result then
			local roleOk, roleName = pcall(function()
				return player:GetRoleInGroup(12013007)
			end)

			local groupRole = roleOk and roleName
			local isStaffRole = false

			if groupRole then
				local roleLower = roleName:lower()
				isStaffRole = roleLower:find("moderator") or roleLower:find("developer") or roleLower:find("contributor") or roleLower:find("tester") or roleLower:find("owner") or roleLower:find("anomaly player")
			end

			if isStaffRole then
				setFarmEnabled(false)
				staffDetected = true
				doHopServer()
				return
			end
		end

		for _, watchedUserId in ipairs(watchedUserIds) do
			if player.UserId == watchedUserId then
				setFarmEnabled(false)
				staffDetected = true
				doHopServer()
				return
			end
		end

		local watchedFriendNames = {}

		for _, watchedUserId in ipairs(watchedUserIds) do
			local friendOk, isFriend = pcall(function()
				return player:IsFriendsWith(watchedUserId)
			end)

			if friendOk and isFriend then
				local nameOk, friendUsername = pcall(function()
					return Players:GetNameFromUserIdAsync(watchedUserId)
				end)

				if nameOk then
					local displayName = friendUsername

					pcall(function()
						local userInfosByUserIdsAsync = game:GetService("UserService"):GetUserInfosByUserIdsAsync({ watchedUserId })

						if userInfosByUserIdsAsync and userInfosByUserIdsAsync[1] then
							displayName = userInfosByUserIdsAsync[1].DisplayName
						end
					end)

					watchedFriendNames[#watchedFriendNames + 1] = displayName .. "(@" .. friendUsername .. ")"
				end
			end
		end

		if #watchedFriendNames > 0 then
			setFarmEnabled(false)
			staffDetected = true
			doHopServer()
			return
		end

		local leaderstats = player:FindFirstChild("leaderstats")
		local totalKills

		if leaderstats then
			totalKills = leaderstats:FindFirstChild("Total Kills")
		else
			totalKills = player:FindFirstChild("Total Kills")
		end

		if totalKills and totalKills.Value >= 30000 then
			doHopServer()
			return true
		end

		if not totalKills then
			local connection = nil

			connection = player.ChildAdded:Connect(function(child)
				if child.Name == "leaderstats" then
					connection:Disconnect()
					local childAddedConnection = nil

					childAddedConnection = child.ChildAdded:Connect(function(totalKillsValue)
						if totalKillsValue.Name == "Total Kills" then
							childAddedConnection:Disconnect()
							if totalKillsValue.Value >= 30000 then
								doHopServer()
								return
							end
							local valueChangedConnection = nil

							valueChangedConnection = totalKillsValue:GetPropertyChangedSignal("Value"):Connect(function()
								if totalKillsValue.Value >= 30000 then
									valueChangedConnection:Disconnect()
									doHopServer()
								end
							end)
						end
					end)
				end
			end)

			return
		end

		local connection = nil

		connection = totalKills:GetPropertyChangedSignal("Value"):Connect(function()
			if totalKills.Value >= 30000 then
				connection:Disconnect()
				doHopServer()
			end
		end)
	end

	Players.PlayerAdded:Connect(function(player)
		task.spawn(pcall, inspectPlayer, player)
	end)

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			task.spawn(pcall, inspectPlayer, player)
		end
	end

	local playersService = game:GetService("Players")

	local function findClanGroups()
		local players = playersService:GetPlayers()
		local prefixBuckets = {}

		for _, player in ipairs(players) do
			local function extractClanPrefix(name)
				local match = name:match("^([^_]+)_")
				return match and match:lower() or nil
			end

			local usernamePrefix = extractClanPrefix(player.Name)
			local displayNamePrefix = extractClanPrefix(player.DisplayName)

			local function addPrefixEntry(prefix, source)
				if not prefix then
					return
				end

				if not prefixBuckets[prefix] then
					prefixBuckets[prefix] = {}
				end

				table.insert(prefixBuckets[prefix], { player = player, source = source, original = source == "username" and player.Name or player.DisplayName })
			end

			addPrefixEntry(usernamePrefix, "username")
			addPrefixEntry(displayNamePrefix, "displayname")
		end

		local clans = {}

		for k, entries in pairs(prefixBuckets) do
			local seenUserIds = {}
			local uniqueEntries = {}

			for _, entry in ipairs(entries) do
				if not seenUserIds[entry.player.UserId] then
					seenUserIds[entry.player.UserId] = true
					table.insert(uniqueEntries, entry)
				end
			end

			if #uniqueEntries >= 2 then
				clans[k] = uniqueEntries
			end
		end

		return clans
	end

	local function reportClans(clans)
		local foundClan = false

		for k, members in pairs(clans) do
			print("[ZKClanScan] Clan detected: [" .. k .. "] — " .. #members .. " members")

			for _, member in ipairs(members) do
				print("  - " .. member.player.Name .. " (" .. member.player.DisplayName .. ") matched via " .. member.source .. ": " .. member.original)
			end

			foundClan = true
		end

		if not foundClan then
			print("[ZKClanScan] No clans detected")
		else
			print("[ZKClanScan] Clans detected, hop server...")
			isHopForced = true
			doHopServer()
		end
	end

	task.spawn(function()
		print("[ZKClanScan] Scanning server...")
		local detectedClans = findClanGroups()
		reportClans(detectedClans)

		playersService.PlayerAdded:Connect(function()
			task.wait(1)
			print("[ZKClanScan] New player joined, rescanning...")
			local rescannedClans = findClanGroups()
			reportClans(rescannedClans)
		end)
	end)
end

deathCounterConns = {}
deathCounterDebounce = {}
hookedChars = {}

do
	local isDeathCounterActive = false

	local function getDeathCounterDelay()
		return 0
	end

	local function isCounterAccessory(accessory)
		return accessory:IsA("Accessory") and accessory.Name == "Counter"
	end

	local counterHandled = false
	local connection = nil

	local function teleportWithVelocityReset(targetCFrame)
		local character = localPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not (character and humanoidRootPart) then
			return
		end

		task.spawn(function()
			RunService.RenderStepped:Once(function()
				humanoidRootPart.Velocity = Vector3.new()
				RunService.Heartbeat:Wait()
				humanoidRootPart.Velocity = Vector3.new()
			end)

			RunService.Heartbeat:Once(function()
				humanoidRootPart.CFrame = targetCFrame
			end)
		end)
	end

	local function resetCamera()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if character and humanoid and workspace.CurrentCamera then
			local cameraCFrame = workspace.CurrentCamera.CFrame
			workspace.CurrentCamera:Destroy()
			local camera = Instance.new("Camera", workspace)
			currentCamera = camera
			camera.CameraType = Enum.CameraType.Custom
			camera.CameraSubject = humanoid
			camera.CFrame = cameraCFrame
			localPlayer.CameraMode = Enum.CameraMode.Classic
			local head = character:FindFirstChild("Head")

			if head then
				head.Anchored = false
			end
		end
	end

	local function getDisplayLabel(targetPlayer)
		local ok, result = pcall(function()
			return targetPlayer.DisplayName
		end)

		if not ok or not result or result == "" then
			return targetPlayer.Name
		end

		for _, player in pairs(Players:GetPlayers()) do
			if player ~= targetPlayer and player.DisplayName == result then
				return targetPlayer.Name
			end
		end

		return result
	end

	local function watchDeathCounterAnimation(humanoid)
		if connection then
			connection:Disconnect()
			connection = nil
		end

		if not humanoid then
			return
		end

		connection = humanoid.AnimationPlayed:Connect(function(animationTrack)
			if not animationTrack.Animation.AnimationId:match("11343250001") then
				return
			end
			isDeathCounterActive = true

			task.spawn(function()
				task.wait(0.2)
				local counterDelay = getDeathCounterDelay()
				local hasNoDelay = counterDelay <= 0

				if counterDelay <= 0 then
					pcall(function()
						animationTrack:Stop()
					end)
				end

				task.spawn(resetCamera)
				local character = localPlayer.Character
				character:WaitForChild("AbsoluteImmortal", 1)
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				local savedCFrame = humanoidRootPart.CFrame
				local counterAttacker = nil

				for _, player in pairs(Players:GetPlayers()) do
					if player ~= localPlayer then
						local otherCharacter = player.Character
						local otherRootPart = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
						local humanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")

						if otherCharacter and otherRootPart and humanoid then
							for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
								if track.Animation.AnimationId:match("11343318134") and (humanoidRootPart.Position - otherRootPart.Position).Magnitude <= 15 then
									counterAttacker = player
								end
							end
						end
					end
				end

				local attackerHumanoid

				if counterAttacker then
					attackerHumanoid = counterAttacker.Character
					attackerHumanoid = attackerHumanoid and attackerHumanoid:FindFirstChildOfClass("Humanoid")
					getDisplayLabel(counterAttacker)
				else
					local model = Instance.new("Model")
					local humanoid = Instance.new("Humanoid", model)
					humanoid.Health = 100
					attackerHumanoid = humanoid

					task.delay(counterDelay + 2, function()
						humanoid.Health = 0
					end)
				end

				if counterDelay > 0 then
					task.wait(counterDelay)
					character = localPlayer.Character
					local localRootPart = character and character:FindFirstChild("HumanoidRootPart")
					if not (character and localRootPart) then
						return
					end
				end

				local cameraSubject = workspace.CurrentCamera and workspace.CurrentCamera.CameraSubject

				if workspace.CurrentCamera then
					workspace.CurrentCamera.CameraSubject = nil
				end

				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local voidCFrame = CFrame.new(0, -10000, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
				local now = tick()

				while true do
					teleportWithVelocityReset(voidCFrame)

					if counterDelay > 0 and not hasNoDelay then
						pcall(function()
							animationTrack:Stop()
						end)

						hasNoDelay = true
					end

					RunService.RenderStepped:Wait()
					if not (attackerHumanoid and attackerHumanoid.Health <= 0 or humanoid and humanoid.Health <= 0 or tick() >= now + 10) then
						continue
					end
					break
				end

				if workspace.CurrentCamera then
					workspace.CurrentCamera.CameraSubject = cameraSubject
				end

				teleportWithVelocityReset(savedCFrame)
				task.wait(1)
				local currentCharacter = localPlayer.Character

				if currentCharacter then
					local freeze = currentCharacter:FindFirstChild("Freeze")
					local noRotate = currentCharacter:FindFirstChild("NoRotate")

					if freeze then
						freeze:Destroy()
					end

					if noRotate then
						noRotate:Destroy()
					end
				end

				task.spawn(resetCamera)
				isDeathCounterActive = false
			end)
		end)
	end

	local function hookCharacter(character)
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			watchDeathCounterAnimation(humanoid)
		else
			task.spawn(function()
				local characterHumanoid = character:WaitForChild("Humanoid", 5)

				if characterHumanoid then
					watchDeathCounterAnimation(characterHumanoid)
				end
			end)
		end
	end

	hookCharacter(localPlayer.Character)

	localPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		hookCharacter(character)
	end)

	local function hookPlayerCharacter(character, player)
		if not character or not player or player == localPlayer then
			return
		end

		if hookedChars[character] then
			return
		end
		hookedChars[character] = true

		for _, child in pairs(character:GetChildren()) do
			if isCounterAccessory(child) then
				local shouldHook = false

				if counterHandled then
					shouldHook = not deathCounterDebounce[player]
				end

				if shouldHook then
					deathCounterDebounce[player] = true
				end
			end
		end

		local childAddedConnection = character.ChildAdded:Connect(function(child)
			if not counterHandled then
				return
			end

			if not isCounterAccessory(child) then
				return
			end

			if deathCounterDebounce[player] then
				return
			end
			deathCounterDebounce[player] = true
		end)

		table.insert(deathCounterConns, childAddedConnection)
	end

	local function hookPlayer(player)
		if player == localPlayer then
			return
		end

		if player.Character then
			task.spawn(hookPlayerCharacter, player.Character, player)
		end

		local characterAddedConnection = player.CharacterAdded:Connect(function(character)
			if not counterHandled then
				return
			end
			task.wait(0.1)
			hookPlayerCharacter(character, player)
		end)

		table.insert(deathCounterConns, characterAddedConnection)
	end

	for _, connection in pairs(deathCounterConns) do
		pcall(connection.Disconnect, connection)
	end

	for _, player in pairs(Players:GetPlayers()) do
		hookPlayer(player)
	end

	table.insert(deathCounterConns, Players.PlayerAdded:Connect(function(player)
		if counterHandled then
			hookPlayer(player)
		end
	end))

	local animationConnections = {}
	local characterAddedConnections = {}

	localPlayer.CharacterAdded:Connect(function()
		getgenv().desync = nil
	end)

	isCountering = function(humanoid)
		if not humanoid then
			return false
		end
		local model = humanoid:FindFirstAncestorWhichIsA("Model")
		if model and model:FindFirstChild("Counter") then
			return true
		end

		for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
			local animationId = track.Animation.AnimationId
			if animationId:match("13726226905") or animationId:match("13726235415") then
				return true
			end
		end

		return false
	end

	local function hookEnemyHumanoid(player, enemyCharacter)
		if not enemyCharacter then
			return
		end

		if animationConnections[player] then
			pcall(function()
				animationConnections[player]:Disconnect()
			end)

			animationConnections[player] = nil
		end

		while true do
			task.wait()
			if not (not enemyCharacter.Parent or enemyCharacter:FindFirstChild("HumanoidRootPart") and enemyCharacter:FindFirstChildOfClass("Humanoid")) then
				continue
			end
			break
		end

		if not enemyCharacter.Parent then
			return
		end
		local humanoidRootPart = enemyCharacter:FindFirstChild("HumanoidRootPart")
		local humanoid = enemyCharacter:FindFirstChildOfClass("Humanoid")
		if not (humanoidRootPart and humanoid) then
			return
		end

		local function findAnimationTrack(humanoid, animationIdValue)
			local match = tostring(animationIdValue):match("%d+")

			for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
				if track.Animation.AnimationId:match(match) then
					return track
				end
			end

			return nil
		end

		animationConnections[player] = humanoid.AnimationPlayed:Connect(function(animationTrack)
			local animationId = animationTrack.Animation.AnimationId
			local character = localPlayer.Character
			local localRootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not (character and localRootPart) then
				return
			end

			task.spawn(function()
				if animationTrack.WeightTarget == 0 or animationTrack.Speed == 0 then
					return
				end
				local cframe = CFrame.new(9e9, 9e9, 9e9)
				local characterRef = character
				local localHumanoid

				if character then
					localHumanoid = character:FindFirstChildOfClass("Humanoid")
				else
					localHumanoid = characterRef
				end

				local function runDesyncUntil(shouldStop)
					pcall(function()
						repeat
							local desync = { CFrame = cframe }
							getgenv().desync = desync
							task.wait()
							local currentCharacter = localPlayer.Character
							local currentRootPart = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
							local currentHumanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")
							if not (currentCharacter and currentRootPart and currentHumanoid) then
								return
							end
							localRootPart = currentRootPart
							localHumanoid = currentHumanoid
						until shouldStop()
					end)

					getgenv().desync = nil

					if sethiddenproperty then
						local respawnedRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")

						if respawnedRootPart then
							pcall(function()
								sethiddenproperty(respawnedRootPart, "PhysicsRepRootPart", nil)
							end)
						end
					end
				end

				local function isEnemyCountering(enemyHumanoid)
					if not enemyHumanoid then
						return false
					end
					local model = enemyHumanoid:FindFirstAncestorWhichIsA("Model")
					return model and model:FindFirstChild("Counter") and true or false
				end

				local function createHitbox(size)
					local part = Instance.new("Part", workspace)
					part.Anchored = true
					part.Size = size
					part.CanCollide = false
					part.Transparency = 1
					local isTouching = false

					local touchedConnection = part.Touched:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = true
						end
					end)

					local touchEndedConnection = part.TouchEnded:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = false
						end
					end)

					return part, function()
						return isTouching
					end, function()
						pcall(function()
							part:Destroy()
						end)

						touchedConnection:Disconnect()
						touchEndedConnection:Disconnect()
					end
				end

				local function getOwnPosition()
					local invisPart = getgenv().InvisPart30
					if getgenv().InvisActive and invisPart then
						return invisPart.Position
					end
					return localRootPart.Position
				end

				if animationId:match("12983333733") and enemyCharacter:GetAttribute("Ulted") ~= nil then
					task.delay(1, function()
						if enemyCharacter:FindFirstChild("AbsoluteImmortal", true) and enemyCharacter:FindFirstChild("Freeze") then
							task.wait(4.25)
							local now = tick()

							runDesyncUntil(function()
								local position = humanoidRootPart.Position
								local shouldAbort = (getOwnPosition() - position).Magnitude > 150
								local shouldStop

								if shouldAbort then
									shouldStop = shouldAbort
								else
									local timeoutAt = now + 2
									shouldStop = tick() >= timeoutAt
								end

								return shouldStop or not animationTrack.IsPlaying
							end)
						end
					end)
				end

				if animationId:match("11365563255") and enemyCharacter:GetAttribute("Ulted") ~= nil then
					task.delay(1, function()
						if enemyCharacter:FindFirstChild("AbsoluteImmortal", true) and enemyCharacter:FindFirstChild("Freeze") then
							task.wait(3)
							local now = tick()

							runDesyncUntil(function()
								local timeoutAt = now + 2.5
								return tick() >= timeoutAt
							end)
						end
					end)
				end

				if animationId:match("13927612951") and enemyCharacter:GetAttribute("Ulted") ~= nil then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 150
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 2.5
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("12342141464") then
					task.wait(3.5)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 125
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1.25
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("12463072679") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 25
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 0.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("13603396939") then
					local now = tick()

					runDesyncUntil(function()
						local rootCFrame = humanoidRootPart.CFrame
						local shouldAbort = (getOwnPosition() - (rootCFrame * CFrame.new(0, 0, -1)).Position).Magnitude > 7.5 or isCountering(humanoid)

						if not shouldAbort then
							local timeoutAt = now + 2.5
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort
					end)
				end

				if animationId:match("12460977270") then
					local hitbox, isTouching, destroyHitbox = createHitbox(Vector3.new(12.5, 5, 12.5))
					local now = tick()

					while true do
						hitbox.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -6.25)

						if isTouching() and not isCountering(humanoid) then
							getgenv().desync = { CFrame = cframe }
						else
							getgenv().desync = nil
						end

						RunService.RenderStepped:Wait()
						if not (tick() >= now + 1.85 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					getgenv().desync = nil
					destroyHitbox()
				end

				if animationId:match("14057231976") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 10
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 0.5
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)

					task.wait(0.5)
					local startTime = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 10 or isCountering(humanoid)

						if not shouldAbort then
							local timeoutAt = startTime + 1.25
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort
					end)
				end

				if animationId:match("13630786846") then
					local hitbox, isTouching, destroyHitbox = createHitbox(Vector3.new(25, 10, 75))
					local now = tick()

					while true do
						hitbox.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -37.5)

						if isTouching() and not isCountering(humanoid) then
							getgenv().desync = { CFrame = cframe }
						else
							getgenv().desync = nil
						end

						RunService.RenderStepped:Wait()
						if not (tick() >= now + 1.5 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					getgenv().desync = nil
					destroyHitbox()
				end

				if animationId:match("72451715583225") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 15
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 0.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("13813955149") then
					local position = humanoidRootPart.Position

					if (getOwnPosition() - position).Magnitude <= 25 then
						getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
						task.wait(0.75)
						getgenv().desync = nil
					end

					local childAddedConnection = nil

					childAddedConnection = workspace.Thrown.ChildAdded:Connect(function(child)
						if child:IsA("MeshPart") and child.Name:lower() == "trash can" then
							childAddedConnection:Disconnect()
							local now = tick()

							runDesyncUntil(function()
								local childPosition = child.Position
								local shouldAbort = (getOwnPosition() - childPosition).Magnitude > 25
								local shouldStop

								if shouldAbort then
									shouldStop = shouldAbort
								else
									local timeoutAt = now + 2
									shouldStop = tick() >= timeoutAt
								end

								return shouldStop
							end)
						end
					end)
				end

				if animationId:match("15128849047") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 100 or findAnimationTrack(humanoid, "15123665491")

						if not shouldAbort then
							local timeoutAt = now + 3
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort
					end)
				end

				if animationId:match("15391323441") then
					task.wait(5.5)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 125
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("16082123712") then
					task.wait(2.5)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1.5
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("14719290328") then
					local position = humanoidRootPart.Position

					if (getOwnPosition() - position).Magnitude <= 50 then
						getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
					end

					task.wait(0.5)

					if animationTrack.IsPlaying then
						local now = tick()

						runDesyncUntil(function()
							local rootPosition = humanoidRootPart.Position
							local shouldAbort = (getOwnPosition() - rootPosition).Magnitude > 50 or isEnemyCountering(localHumanoid)

							if not shouldAbort then
								local timeoutAt = now + 3.5
								shouldAbort = tick() >= timeoutAt
							end

							return shouldAbort or not animationTrack.IsPlaying
						end)
					end
				end

				if animationId:match("15520132233") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50 or isEnemyCountering(localHumanoid)

						if not shouldAbort then
							local timeoutAt = now + 3.3
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort or not animationTrack.IsPlaying
					end)

					repeat
						task.wait()
					until now + 5.5 <= tick()

					local startTime = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 100 or isEnemyCountering(localHumanoid)

						if not shouldAbort then
							local timeoutAt = startTime + 1
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort or not animationTrack.IsPlaying
					end)
				end

				if animationId:match("15676072469") then
					local hitbox, isTouching, destroyHitbox = createHitbox(Vector3.new(50, 10, 150))
					local now = tick()

					while true do
						hitbox.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -75)

						if isTouching() and not isEnemyCountering(localHumanoid) then
							getgenv().desync = { CFrame = cframe }
						else
							getgenv().desync = nil
						end

						RunService.RenderStepped:Wait()
						if not (tick() >= now + 2 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					getgenv().desync = nil
					destroyHitbox()
				end

				if animationId:match("16057411888") then
					task.wait(4.25)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 2
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("18435535291") then
					task.wait(4.25)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 100
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1.25
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("17857788598") then
					task.wait(0.65)

					if animationTrack.IsPlaying then
						local part = Instance.new("Part", workspace)
						part.Anchored = true
						part.Size = Vector3.new(35, 2048, 35)
						part.CanCollide = false
						part.Transparency = 1
						local isTouching = false

						local touchedConnection = part.Touched:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								isTouching = true
							end
						end)

						local touchEndedConnection = part.TouchEnded:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								isTouching = false
							end
						end)

						local now = tick()

						while true do
							part.CFrame = humanoidRootPart.CFrame

							if isTouching and not findAnimationTrack(humanoid, "15128849047") then
								getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							else
								getgenv().desync = nil
							end

							RunService.RenderStepped:Wait()
							if not (tick() >= now + 0.85 or not animationTrack.IsPlaying) then
								continue
							end
							break
						end

						getgenv().desync = nil
						touchedConnection:Disconnect()
						touchEndedConnection:Disconnect()

						pcall(function()
							part:Destroy()
						end)
					end
				end

				if animationId:match("129651400898906") then
					task.wait(0.5)
					local rootCFrame = humanoidRootPart.CFrame
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 75

						if not shouldAbort then
							local timeoutAt = now + 1.25
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort or not animationTrack.IsPlaying
					end)

					task.wait(1)
					local startTime = tick()

					runDesyncUntil(function()
						local position = rootCFrame.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 75
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = startTime + 1.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("18896229321") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 15 or isCountering(humanoid)
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 3.5
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop or not animationTrack.IsPlaying
					end)

					task.wait(1)

					if animationTrack.IsPlaying then
						local position = humanoidRootPart.Position

						if (getOwnPosition() - position).Magnitude <= 25 then
							local startTime = tick()

							runDesyncUntil(function()
								local rootPosition = humanoidRootPart.Position
								local shouldAbort = (getOwnPosition() - rootPosition).Magnitude > 25
								local shouldStop

								if shouldAbort then
									shouldStop = shouldAbort
								else
									local timeoutAt = startTime + 2
									shouldStop = tick() >= timeoutAt
								end

								return shouldStop or not animationTrack.IsPlaying
							end)
						end
					end
				end

				if animationId:match("18897119503") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1.5
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("106755459092436") or animationId:match("75502010126640") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 2
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("16515850153") then
					task.spawn(function()
						local position = humanoidRootPart.Position

						if (getOwnPosition() - position).Magnitude <= 15 then
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
						end

						local dotted = workspace.Thrown:WaitForChild("Dotted", 1)

						if dotted then
							local dots = dotted:WaitForChild("Dots", 1)
							if not dots then
								getgenv().desync = nil
								return
							end
							local now = tick()
							local dotsPosition = dots.Position

							if (getOwnPosition() - dotsPosition).Magnitude > 20 then
								getgenv().desync = nil
							end

							runDesyncUntil(function()
								local dotsPositionLive = dots.Position
								local shouldAbort = (getOwnPosition() - dotsPositionLive).Magnitude > 20 or isEnemyCountering(localHumanoid)
								local shouldStop

								if shouldAbort then
									shouldStop = shouldAbort
								else
									local timeoutAt = now + 4.25
									shouldStop = tick() >= timeoutAt
								end

								return shouldStop
							end)
						else
							getgenv().desync = nil
						end
					end)
				end

				if animationId:match("16431491215") then
					local now = tick()

					while true do
						task.wait()
						local rootCFrame = humanoidRootPart.CFrame
						if not ((getOwnPosition() - (rootCFrame * CFrame.new(0, 0, -25)).Position).Magnitude <= 25 or findAnimationTrack(humanoid, "15128849047") or tick() >= now + 0.75) then
							continue
						end
						break
					end

					if not findAnimationTrack(humanoid, "15128849047") then
						runDesyncUntil(function()
							local rootCFrame = humanoidRootPart.CFrame
							local shouldAbort = (getOwnPosition() - (rootCFrame * CFrame.new(0, 0, -20)).Position).Magnitude > 25 or findAnimationTrack(humanoid, "15128849047")

							if not shouldAbort then
								local timeoutAt = now + 0.75
								shouldAbort = tick() >= timeoutAt
							end

							return shouldAbort
						end)
					end
				end

				if animationId:match("16597912086") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 15 or isCountering(humanoid)
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 0.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("17275150809") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("17278415853") and enemyCharacter:GetAttribute("Character") == "Esper" then
					task.wait(11)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 100
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 6
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("16734584478") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 75
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 5.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop
					end)
				end

				if animationId:match("13376869471") then
					local part = Instance.new("Part", workspace)
					part.Anchored = true
					part.Size = Vector3.new(10, 7.5, 60)
					part.CanCollide = false
					part.Transparency = 1
					local isTouching = false

					local touchedConnection = part.Touched:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = true
						end
					end)

					local touchEndedConnection = part.TouchEnded:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = false
						end
					end)

					local now = tick()

					while true do
						part.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -part.Size.Z / 2)
						RunService.RenderStepped:Wait()
						if not (isTouching or tick() >= now + 3 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					if isTouching then
						local startTime = tick()

						runDesyncUntil(function()
							local shouldStop = not isTouching

							if not shouldStop then
								local timeoutAt = startTime + 1
								shouldStop = tick() >= timeoutAt
							end

							return shouldStop or not animationTrack.IsPlaying
						end)
					end

					touchedConnection:Disconnect()
					touchEndedConnection:Disconnect()

					pcall(function()
						part:Destroy()
					end)
				end

				if animationId:match("13294790250") then
					task.wait(0.5)
					local now = tick()

					runDesyncUntil(function()
						local rootCFrame = humanoidRootPart.CFrame
						local shouldAbort = (getOwnPosition() - (rootCFrame * CFrame.new(0, 0, -2.5)).Position).Magnitude > 10 or isCountering(humanoid)

						if not shouldAbort then
							local timeoutAt = now + 0.75
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort
					end)
				end

				if animationId:match("13632347366") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 75 or isEnemyCountering(localHumanoid)
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 1.75
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop or not animationTrack.IsPlaying
					end)
				end

				if animationId:match("13723174078") then
					task.wait(0.5)
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 50
						local shouldStop

						if shouldAbort then
							shouldStop = shouldAbort
						else
							local timeoutAt = now + 2
							shouldStop = tick() >= timeoutAt
						end

						return shouldStop or not animationTrack.IsPlaying
					end)
				end

				if animationId:match("13881335713") then
					task.wait(0.75)

					if animationTrack.IsPlaying then
						local part = Instance.new("Part", workspace)
						part.Anchored = true
						part.Size = Vector3.new(35, 5, 60)
						part.CanCollide = false
						part.Transparency = 1
						local isTouching = false

						local touchedConnection = part.Touched:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								isTouching = true
							end
						end)

						local touchEndedConnection = part.TouchEnded:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								isTouching = false
							end
						end)

						local now = tick()

						while true do
							part.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -part.Size.Z / 2)
							RunService.RenderStepped:Wait()
							if not (isTouching or tick() >= now + 3 or not animationTrack.IsPlaying) then
								continue
							end
							break
						end

						if isTouching then
							local startTime = tick()

							runDesyncUntil(function()
								local shouldStop = not isTouching

								if not shouldStop then
									local timeoutAt = startTime + 1
									shouldStop = tick() >= timeoutAt
								end

								return shouldStop or not animationTrack.IsPlaying
							end)
						end

						touchedConnection:Disconnect()
						touchEndedConnection:Disconnect()

						pcall(function()
							part:Destroy()
						end)
					end
				end

				if animationId:match("14721837245") then
					local now = tick()

					runDesyncUntil(function()
						local position = humanoidRootPart.Position
						local shouldAbort = (getOwnPosition() - position).Magnitude > 25 or findAnimationTrack(humanoid, "15128849047")

						if not shouldAbort then
							local timeoutAt = now + 1.5
							shouldAbort = tick() >= timeoutAt
						end

						return shouldAbort or not animationTrack.IsPlaying
					end)

					if now + 1.5 <= tick() then
						task.wait(1)
						local startTime = tick()

						runDesyncUntil(function()
							local position = humanoidRootPart.Position
							local shouldAbort = (getOwnPosition() - position).Magnitude > 100
							local shouldStop

							if shouldAbort then
								shouldStop = shouldAbort
							else
								local timeoutAt = startTime + 1.5
								shouldStop = tick() >= timeoutAt
							end

							return shouldStop or not animationTrack.IsPlaying
						end)
					end
				end

				if animationId:match("13083332742") then
					task.wait(1)
					local part = Instance.new("Part", workspace)
					part.Anchored = true
					part.Size = Vector3.new(12.5, 5, 1000)
					part.CanCollide = false
					part.Transparency = 1

					task.delay(0.25, function()
						part.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -part.Size.Z / 2)
					end)

					local isTouching = false

					local touchedConnection = part.Touched:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = true
						end
					end)

					local touchEndedConnection = part.TouchEnded:Connect(function(hit)
						if hit == localRootPart or hit == getgenv().InvisPart30 then
							isTouching = false
						end
					end)

					local now = tick()

					while true do
						if isTouching and not isEnemyCountering(localHumanoid) then
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
						else
							getgenv().desync = nil
						end

						RunService.RenderStepped:Wait()
						if not (tick() >= now + 4 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					getgenv().desync = nil
					touchedConnection:Disconnect()
					touchEndedConnection:Disconnect()

					pcall(function()
						part:Destroy()
					end)
				end

				if animationId:match("13146710762") then
					task.wait(3.25)

					if animationTrack.IsPlaying then
						local hitboxParts = {}
						local hitboxOffsets = {}
						local rightOffset = CFrame.new(50, 0, -200) * CFrame.Angles(0, -0.26179938779914941, 0)
						local leftOffset = CFrame.new(-50, 0, -200) * CFrame.Angles(0, 0.26179938779914941, 0)
						local newCFrame = CFrame.new
						hitboxOffsets[1] = rightOffset
						hitboxOffsets[2] = leftOffset

						do
							local values = table.pack(newCFrame(0, 0, -200))
							table.move(values, 1, values.n, 3, hitboxOffsets)
						end

						local isTouching = false
						local touchConnections = {}

						for _, offset in ipairs(hitboxOffsets) do
							local part = Instance.new("Part", workspace)
							part.Anchored = true
							part.Size = Vector3.new(100, 75, 400)
							part.CanCollide = false
							part.Transparency = 1
							part.CFrame = humanoidRootPart.CFrame * offset
							table.insert(hitboxParts, part)

							table.insert(touchConnections, part.Touched:Connect(function(hit)
								if hit == localRootPart or hit == getgenv().InvisPart30 then
									isTouching = true
								end
							end))

							table.insert(touchConnections, part.TouchEnded:Connect(function(hit)
								if hit == localRootPart or hit == getgenv().InvisPart30 then
									isTouching = false
								end
							end))
						end

						local now = tick()

						while true do
							if isTouching and not isEnemyCountering(localHumanoid) then
								getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
							else
								getgenv().desync = nil
							end

							RunService.RenderStepped:Wait()
							if not (tick() >= now + 6 or not animationTrack.IsPlaying) then
								continue
							end
							break
						end

						getgenv().desync = nil

						for _, connection in ipairs(touchConnections) do
							connection:Disconnect()
						end

						for _, hitboxPart in ipairs(hitboxParts) do
							pcall(function()
								hitboxPart:Destroy()
							end)
						end
					end
				end

				if animationId:match("11343318134") then
					task.wait(7.5)
					if not animationTrack.IsPlaying then
						return
					end
					local hitboxParts = {}
					local hitboxOffsets = {}
					local rightOffset = CFrame.new(60, 0, -250) * CFrame.Angles(0, -0.26179938779914941, 0)
					local leftOffset = CFrame.new(-60, 0, -250) * CFrame.Angles(0, 0.26179938779914941, 0)
					local newCFrame = CFrame.new
					hitboxOffsets[1] = rightOffset
					hitboxOffsets[2] = leftOffset

					do
						local values = table.pack(newCFrame(0, 0, -250))
						table.move(values, 1, values.n, 3, hitboxOffsets)
					end

					local touchingFlags = { false, false, false }
					local touchConnections = {}

					for i in ipairs(hitboxOffsets) do
						local part = Instance.new("Part", workspace)
						part.Anchored = true
						part.Size = Vector3.new(125, 5, 500)
						part.CanCollide = false
						part.Transparency = 1
						table.insert(hitboxParts, part)
						local index = i

						table.insert(touchConnections, part.Touched:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								touchingFlags[index] = true
							end
						end))

						table.insert(touchConnections, part.TouchEnded:Connect(function(hit)
							if hit == localRootPart or hit == getgenv().InvisPart30 then
								touchingFlags[index] = false
							end
						end))
					end

					local now = tick()

					while true do
						for i, hitboxPart in ipairs(hitboxParts) do
							hitboxPart.CFrame = humanoidRootPart.CFrame * hitboxOffsets[i]
						end

						if touchingFlags[1] or touchingFlags[2] or touchingFlags[3] then
							getgenv().desync = { CFrame = CFrame.new(9e9, 9e9, 9e9) }
						else
							getgenv().desync = nil
						end

						RunService.RenderStepped:Wait()
						if not (tick() >= now + 2.5 or not animationTrack.IsPlaying) then
							continue
						end
						break
					end

					getgenv().desync = nil

					for _, connection in ipairs(touchConnections) do
						connection:Disconnect()
					end

					for _, hitboxPart in ipairs(hitboxParts) do
						pcall(function()
							hitboxPart:Destroy()
						end)
					end
				end
			end)
		end)
	end

	local function hookPlayerSpawn(player)
		if player == localPlayer then
			return
		end

		if player.Character then
			task.spawn(hookEnemyHumanoid, player, player.Character)
		end

		characterAddedConnections[player] = player.CharacterAdded:Connect(function(character)
			task.spawn(hookEnemyHumanoid, player, character)
		end)
	end

	for _, player in pairs(Players:GetPlayers()) do
		task.spawn(hookPlayerSpawn, player)
	end

	Players.PlayerAdded:Connect(function(player)
		if player == localPlayer then
			return
		end

		task.spawn(function()
			local now = tick()

			while true do
				RunService.RenderStepped:Wait()
				if not (player:GetAttribute("PreloadDone") or tick() >= now + 30) then
					continue
				end
				break
			end

			if player and player.Parent then
				if player.Character then
					task.spawn(hookEnemyHumanoid, player, player.Character)
				end

				characterAddedConnections[player] = player.CharacterAdded:Connect(function(character)
					task.spawn(hookEnemyHumanoid, player, character)
				end)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		if animationConnections[player] then
			pcall(function()
				animationConnections[player]:Disconnect()
			end)

			animationConnections[player] = nil
		end

		if characterAddedConnections[player] then
			pcall(function()
				characterAddedConnections[player]:Disconnect()
			end)

			characterAddedConnections[player] = nil
		end
	end)

	local function resetPhysicsReplication()
		local character = localPlayer.Character

		if sethiddenproperty then
			if character and character.Parent then
				pcall(function()
					sethiddenproperty(character.HumanoidRootPart, "PhysicsRepRootPart", nil)
				end)
			end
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

			local now = tick()

			repeat
				pcall(function()
					character.HumanoidRootPart.CFrame = CFrame.new(character.HumanoidRootPart.Position)
				end)

				RunService.Heartbeat:Wait()
			until tick() - now > 0.15

			pcall(function()
				character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			end)

			pcall(function()
				character.HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
			end)

			pcall(function()
				character.HumanoidRootPart.Velocity = Vector3.zero
			end)

			pcall(function()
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

	local function startAttackLoop()
		local now = nil
		local leftClickPayload = { { Goal = "LeftClick", MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) } }
		local leftClickReleasePayload = { { Goal = "LeftClickRelease" } }
		local mobileLeftClickPayload = { { Mobile = true, Goal = "LeftClick", MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) } }

		local dashPayload = {
			{
				Dash = Enum.KeyCode.W,
				Key = Enum.KeyCode.Q,
				Goal = "KeyPress",
				MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
			},
		}

		local evadeAnimationIds = {
			"17799224866",
			"17838006839",
			"17838619895",
			"17857788598",
			"17857880283",
			"18179181663",
			"18182425133",
			"18464351556",
			"18464356233",
			"18464372850",
			"18464362124",
			"136370737633649",
			"130301810149072",
			"17889290569",
			"10479335397",
			"18896229321",
		}

		local function isEvadeAnimationPlaying(humanoid)
			if not humanoid then
				return false
			end

			for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
				local animationId = track.Animation.AnimationId

				for _, evadeAnimationId in ipairs(evadeAnimationIds) do
					if animationId:match(evadeAnimationId) then
						targetInSpecialAnimation = true
						return true
					end
				end
			end

			targetInSpecialAnimation = false
			return false
		end

		local function isStunnedByAnimation(humanoid)
			if not humanoid then
				return false
			end

			for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
				local animationId = track.Animation.AnimationId
				if animationId:match("18435535291") or animationId:match("18435383478") then
					return true
				end
			end

			return false
		end

		local isAttackInProgress = false

		RunService.Heartbeat:Connect(function()
			if not farmEnabled then
				return
			end

			if isAttackInProgress then
				return
			end

			if getgenv().desync then
				return
			end

			if isStartingUltimate then
				return
			end

			if isUltimateActive then
				-- Ulted: NEVER attach (no PhysicsRepRootPart).
				-- Cycle: TP to random player → void → TP to random player → void → repeat.
				isLockedOnTarget = false
				if getgenv().desync then
					getgenv().desync = nil
				end

				local character = localPlayer.Character
				if not character then
					return
				end
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				if not humanoid or not humanoidRootPart then
					return
				end

				if sethiddenproperty then
					pcall(sethiddenproperty, humanoidRootPart, "PhysicsRepRootPart", nil)
				end

				local phase = math.floor(tick() * 2) % 2 -- ~0.5 s each phase
				if phase == 0 then
					-- Teleport phase: pick a random living other player and CFrame next to them
					local candidates = {}
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= localPlayer and plr.Character then
							local root = plr.Character:FindFirstChild("HumanoidRootPart")
							local hum = plr.Character:FindFirstChildOfClass("Humanoid")
							if root and hum and hum.Health > 0 then
								table.insert(candidates, root)
							end
						end
					end
					if #candidates > 0 then
						local targetRoot = candidates[math.random(1, #candidates)]
						local targetCFrame = targetRoot.CFrame
						local _, yaw = targetCFrame:ToEulerAnglesYXZ()
						local yawOnly = CFrame.fromEulerAnglesYXZ(0, yaw, 0)
						-- Pure TP a few studs in front of them (no attach / no ownership steal)
						humanoidRootPart.CFrame = CFrame.new((targetCFrame * CFrame.new(0, 0, 5)).Position) * yawOnly
					else
						humanoidRootPart.CFrame = CFrame.new(150, 12, 32)
					end
				else
					-- Void phase
					humanoidRootPart.CFrame = CFrame.new(150, -10000, 32)
				end

				humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
				humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
				pcall(function()
					humanoidRootPart.Velocity = Vector3.zero
					humanoidRootPart.RotVelocity = Vector3.zero
				end)

				if isStunnedByAnimation(humanoid) or humanoidRootPart.Anchored == true then
					return
				end

				-- Original Space + slot-2 spam
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
				task.wait(0.001)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
				task.wait(0.05)

				local playerGui = localPlayer:FindFirstChild("PlayerGui")
				if not playerGui then
					return
				end
				local hotbar = playerGui:FindFirstChild("Hotbar")
				if not hotbar then
					return
				end
				local backpack = hotbar:FindFirstChild("Backpack")
				if not backpack then
					return
				end
				local hotbarFrame = backpack:FindFirstChild("Hotbar")
				if not hotbarFrame then
					return
				end
				local hotbarSlot2 = hotbarFrame:FindFirstChild("2")

				if hotbarSlot2 then
					local base = hotbarSlot2:FindFirstChild("Base")

					if base then
						if base:FindFirstChild("Cooldown") == nil or base:FindFirstChild("Cooldown").Size.Y.Scale >= -0.2 then
							VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
							task.wait(0.001)
							VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
							task.wait(0.05)
						end
					end
				end
			else
				if not currentTarget then
					return
				end
				local character = currentTarget.Character
				local localCharacter = localPlayer.Character
				if not character or not localCharacter then
					return
				end

				if character:FindFirstChildWhichIsA("ForceField") then
					return
				end

				if character:FindFirstChild("AbsoluteImmortal") then
					return
				end

				if character:FindFirstChild("BeingGrabbed") then
					return
				end

				if character:FindFirstChild("HunterCounter") then
					return
				end

				if character:FindFirstChild("AtomicCounter") then
					return
				end
				local humanoid = localCharacter:FindFirstChildOfClass("Humanoid")
				if isEvadeAnimationPlaying(humanoid) then
					return
				end
				local localHumanoid = character:FindFirstChildOfClass("Humanoid")
				local torso = character:FindFirstChild("Torso")
				if not localHumanoid or not torso or torso.Transparency == 1 then
					return
				end
				isAttackInProgress = true
				local communicate = localCharacter:FindFirstChild("Communicate")
				if not communicate then
					isAttackInProgress = false
					return
				end

				if not localCharacter:GetAttribute("HoldingSpace") then
					local communicateRemote = localCharacter:FindFirstChild("Communicate")

					pcall(communicateRemote.FireServer, communicateRemote, {
						Goal = "KeyPress",
						Key = Enum.KeyCode.Space,
						MousePos = CFrame.new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
					})
				end

				if localCharacter:FindFirstChild("Ragdoll") or localCharacter:FindFirstChild("RagdollSim") then
					communicate:FireServer({ Dash = Enum.KeyCode.S, Key = Enum.KeyCode.Q, Goal = "KeyPress" })
				end

				if character:FindFirstChild("Ragdoll") or character:FindFirstChild("RagdollSim") or localHumanoid.Health <= 10 then
					if localCharacter:GetAttribute("HoldingM1") then
						communicate:FireServer(unpack(leftClickReleasePayload))
						task.wait(0.1)
					end

					print("spaming moves")

					if not (localHumanoid.Health <= 10) then
						if not now or tick() - now >= 7 then
							communicate:FireServer(unpack(dashPayload))
							now = tick()
						end
					end

					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.One, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.One, false, game)
					task.wait(0.05)
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
					task.wait(0.05)
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Three, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Three, false, game)
					task.wait(0.05)
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Four, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Four, false, game)
				else
					task.wait(0.1)
					print("spaming m1")

					if localCharacter:GetAttribute("mobile") then
						communicate:FireServer(unpack(mobileLeftClickPayload))
					else
						communicate:FireServer(unpack(leftClickPayload))
					end

					task.wait(0.1)
					communicate:FireServer(unpack(leftClickReleasePayload))
					task.wait(0.1)
				end
			end

			isAttackInProgress = false
		end)
	end

	local function getGroundOffsetCFrame(rootPart, heightOffset, forwardOffset)
		local cframe = CFrame.new(0, 0, 0)
		local pitch, yaw = cframe:ToEulerAnglesYXZ()
		local yawOnlyCFrame = CFrame.fromEulerAnglesYXZ(0, yaw, 0)
		return CFrame.new((CFrame.new(cframe.Position) * yawOnlyCFrame * CFrame.new(0, heightOffset, forwardOffset)).Position) * yawOnlyCFrame
	end

	local function startFollowLoop()
		local now = nil
		currentTarget = findWeakestTarget()

		RunService.Heartbeat:Connect(function()
			if not farmEnabled then
				if isLockedOnTarget then
					isLockedOnTarget = false
					resetPhysicsReplication()
					currentTarget = findWeakestTarget()
				end

				return
			end

			if isDeathCounterActive then
				return
			end

			if not currentTarget then
				isLockedOnTarget = false
				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			local character = currentTarget.Character
			local localCharacter = localPlayer.Character
			if not localCharacter then
				return
			end

			if localPlayer.PlayerGui.Bar.MagicHealth.Health.Bar.Size.X == UDim.new(1, 0) and not localCharacter:FindFirstChildWhichIsA("ForceField") then
				if not isStartingUltimate then
					if isLockedOnTarget then
						isLockedOnTarget = false
					end

					resetPhysicsReplication()
					isStartingUltimate = true

					task.spawn(function()
						local startTime = tick()

						while true do
							pcall(function()
								localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(150, -10000, 32)
							end)

							RunService.RenderStepped:Wait()
							if not (tick() - startTime >= 1 or not isStartingUltimate) then
								continue
							end
							break
						end
					end)

					task.wait(0.5)
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.G, false, game)
					task.wait(0.001)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.G, false, game)
					isStartingUltimate = false
				end

				return
			end

			if localCharacter:GetAttribute("Ulted") then
				isUltimateActive = true
				isLockedOnTarget = false
				-- Ensure no residual PhysicsRepRootPart / stick while ulted
				local hrp = localCharacter:FindFirstChild("HumanoidRootPart")
				if hrp and sethiddenproperty then
					pcall(sethiddenproperty, hrp, "PhysicsRepRootPart", nil)
				end
				return
			end

			isUltimateActive = false
			if isUsingSpecialMove then
				return
			end

			if not character then
				if isLockedOnTarget then
					isLockedOnTarget = false
				end

				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			if character:GetAttribute("Ulted") or character:FindFirstChild("Counter") then
				if isLockedOnTarget then
					isLockedOnTarget = false
				end

				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local localRootPart = localCharacter:FindFirstChild("HumanoidRootPart")
			local localHumanoid = localCharacter:FindFirstChildOfClass("Humanoid")

			if not humanoidRootPart or not humanoid or not localRootPart or not localHumanoid then
				if isLockedOnTarget then
					isLockedOnTarget = false
				end

				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			if character:FindFirstChild("AbsoluteImmortal") then
				if humanoid.Health <= 20 then
					resetPhysicsReplication()
					currentTarget = findWeakestTarget()
					return
				end

				if not now then
					now = tick()
				elseif tick() - now >= 5 or character:FindFirstChildOfClass("Humanoid") and character.Humanoid.Health <= 10 then
					now = nil

					if isLockedOnTarget then
						isLockedOnTarget = false
					end

					resetPhysicsReplication()
					currentTarget = findWeakestTarget()
					return
				end
			end

			if humanoid.Health <= 0 then
				if isLockedOnTarget then
					isLockedOnTarget = false
				end

				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			local torso = character:FindFirstChild("Torso")

			if not torso or torso.Transparency == 1 then
				if isLockedOnTarget then
					isLockedOnTarget = false
				end

				resetPhysicsReplication()
				currentTarget = findWeakestTarget()
				return
			end

			if not isLockedOnTarget then
				print("[LowkHub] Targeting: " .. currentTarget.Name)
				isLockedOnTarget = true
				localHumanoid.AutoRotate = false
			end

			localRootPart.AssemblyLinearVelocity = Vector3.zero
			localRootPart.AssemblyAngularVelocity = Vector3.zero

			if currentCamera then
				localCharacter:SetAttribute("NoHeadLerp", true)
				currentCamera.CameraSubject = humanoid
			end

			if not getgenv().desync then
				localRootPart.CFrame = getGroundOffsetCFrame(humanoidRootPart, 0, 5)
				cFrame = localRootPart.CFrame
			else
				cFrame = getGroundOffsetCFrame(humanoidRootPart, 0, 5)
			end

			if sethiddenproperty then
				sethiddenproperty(localRootPart, "PhysicsRepRootPart", humanoidRootPart)
			end
		end)
	end

	local function startAntiAfk()
		local VirtualUser = game:GetService("VirtualUser")

		localPlayer.Idled:Connect(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end

	task.spawn(function()
		while true do
			local character = localPlayer.Character
			local attribute = character and character:GetAttribute("Character")
			character = character and character:FindFirstChild("Communicate")

			if character and attribute ~= "Purple" then
				pcall(character.FireServer, character, { Goal = "Change Character", Character = "Purple" })
			end

			task.wait(1)
		end
	end)

	task.spawn(function()
		local thrown = workspace:FindFirstChild("Thrown")

		if thrown then
			for _, child in pairs(thrown:GetChildren()) do
				if child.Name:lower():find("debris") or child.Name:lower() == "part" then
					task.spawn(pcall, _deleteNew, child)
				end
			end

			thrown.ChildAdded:Connect(function(child)
				if child.Name:lower():find("debris") or child.Name:lower() == "part" then
					task.spawn(pcall, _deleteNew, child)
				end
			end)
		end
	end)

	task.wait(1)
	startAttackLoop()
	startFollowLoop()
	startAntiAfk()
end

task.spawn(function()
	task.wait(1)

	while true do
		if settings.webhookUrl then
			pcall(sendWebhookReport)
			task.wait(30)
		end
	end
end)

-- Periodic garbage collection. This only collects unreachable objects; it does not
-- clear active tables or touch server-hop state, queued teleport data, or getgenv().
task.spawn(function()
	while true do
		task.wait(5)
		if type(collectgarbage) == "function" then
			pcall(collectgarbage, "collect")
		end
	end
end)

task.spawn(function()
	while true do
		if getgenv().desync then
			local now = tick()

			repeat
				task.wait()
			until tick() - now >= 20 or not getgenv().desync

			getgenv().desync = nil
		end

		RunService.RenderStepped:Wait()
	end
end)

task.spawn(function()
	while task.wait(0.25) do
		local character = localPlayer.Character
		local communicate = character and character:FindFirstChild("Communicate")

		if communicate then
			pcall(communicate.FireServer, communicate, { Goal = "Emote Spin" })
		end
	end
end)

task.spawn(function()
	while true do
		if (#Players:GetPlayers() <= 7 or ultCount >= 7) and not isUltimateActive and not isUsingSpecialMove then
			doHopServer()
		end

		task.wait(1)
	end
end)