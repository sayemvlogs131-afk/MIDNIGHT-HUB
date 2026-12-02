--[[
	MIDNIGHT HUB - Blox Fruits
	Version: 1.1.1
	Game: Blox Fruits (2753915549)
	Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/sayemvlogs131-afk/MIDNIGHT-HUB/refs/heads/main/MidnightHub.lua"))()
	Free and keyless. Client-side only. Use at your own risk.
]]

if _G.MIDNIGHT_HUB_DESTROY then
	pcall(_G.MIDNIGHT_HUB_DESTROY)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local VERSION = "1.1.1"

local ALLOWED_PLACES = { [2753915549] = true, [4442272183] = true, [7449423635] = true }
local function isBloxFruits()
	if ALLOWED_PLACES[game.PlaceId] then
		return true
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	return remotes ~= nil and remotes:FindFirstChild("CommF_") ~= nil
end

local SupportedGame = isBloxFruits()
if not SupportedGame then
	warn("[Midnight Hub] Blox Fruits not detected (place " .. tostring(game.PlaceId) .. "). GUI loads in preview mode.")
end

local SEA_BY_PLACE = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 }
local CurrentSea = SEA_BY_PLACE[game.PlaceId] or (SupportedGame and 1 or 0)
local SeaText = CurrentSea > 0 and ("SEA " .. tostring(CurrentSea)) or "NO SEA"

local Theme = {
	Background = Color3.fromRGB(11, 9, 17),
	Panel = Color3.fromRGB(19, 16, 27),
	PanelLight = Color3.fromRGB(28, 23, 39),
	Stroke = Color3.fromRGB(48, 41, 64),
	Accent = Color3.fromRGB(146, 96, 255),
	AccentDark = Color3.fromRGB(82, 51, 148),
	Accent2 = Color3.fromRGB(56, 189, 248),
	Text = Color3.fromRGB(236, 232, 246),
	Muted = Color3.fromRGB(146, 138, 166),
	Green = Color3.fromRGB(74, 222, 128),
	Red = Color3.fromRGB(248, 113, 113),
}

local State = {
	AutoFarm = false,
	AutoQuest = true,
	AutoAttack = true,
	KillAura = false,
	AuraRange = 28,
	AutoHaki = false,
	AutoKen = false,
	AutoStats = false,
	StatMode = "Melee",
	AutoChest = false,
	FruitSniper = false,
	FruitTeleport = false,
	AutoBoss = false,
	BossName = "Diamond",
	RaidChip = "Flame",
	AutoRaidChip = false,
	PlayerESP = false,
	ChestESP = false,
	FruitESP = false,
	AntiAFK = true,
	FarmRange = 400,
	AttackDelay = 0.18,
	MenuKey = Enum.KeyCode.RightShift,
	Notifications = true,
}

local FONT = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local destroyed = false
local listeningForKey = false

local function clamp(value, low, high)
	if value < low then
		return low
	elseif value > high then
		return high
	end
	return value
end

local function formatValue(value)
	if math.abs(value - math.floor(value + 0.5)) < 0.001 then
		return string.format("%d", math.floor(value + 0.5))
	end
	return string.format("%.2f", value)
end

local function formatNumber(value)
	local text = tostring(math.floor(value))
	local result
	repeat
		text, result = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
	until result == 0
	return text
end

local function newInstance(class, props)
	local object = Instance.new(class)
	for key, value in pairs(props) do
		object[key] = value
	end
	return object
end

local function corner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius or 8)
	item.Parent = parent
	return item
end

local function stroke(parent, color, thickness, transparency)
	local item = Instance.new("UIStroke")
	item.Color = color or Theme.Stroke
	item.Thickness = thickness or 1
	item.Transparency = transparency or 0
	item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	item.Parent = parent
	return item
end

local parentGui
local coreOk, coreGui = pcall(function()
	return game:GetService("CoreGui")
end)
if coreOk and coreGui then
	parentGui = coreGui
else
	parentGui = LocalPlayer:WaitForChild("PlayerGui")
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MidnightHub"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
local parentOk = pcall(function()
	screenGui.Parent = parentGui
end)
if not parentOk or not screenGui.Parent then
	pcall(function()
		screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end)
end

local watermark = Instance.new("Frame")
watermark.Name = "Watermark"
watermark.Size = UDim2.fromOffset(230, 24)
watermark.Position = UDim2.fromOffset(14, 12)
watermark.BackgroundTransparency = 1
watermark.Parent = screenGui

local watermarkBar = Instance.new("Frame")
watermarkBar.Size = UDim2.fromOffset(3, 14)
watermarkBar.Position = UDim2.fromOffset(0, 5)
watermarkBar.BackgroundColor3 = Theme.Accent
watermarkBar.BorderSizePixel = 0
watermarkBar.Parent = watermark
corner(watermarkBar, 2)

local watermarkLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.fromOffset(220, 24),
	Font = FONT_BOLD,
	TextSize = 13,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "MIDNIGHT HUB  |  " .. SeaText,
})
watermarkLabel.Parent = watermark

local notifHolder = Instance.new("Frame")
notifHolder.Name = "Notifications"
notifHolder.BackgroundTransparency = 1
notifHolder.Size = UDim2.fromOffset(244, 320)
notifHolder.Position = UDim2.new(1, -256, 0, 12)
notifHolder.Parent = screenGui

local notifLayout = Instance.new("UIListLayout")
notifLayout.Padding = UDim.new(0, 6)
notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
notifLayout.Parent = notifHolder

local notifOrder = 0
local function notify(title, text, color)
	if not State.Notifications then
		return
	end
	notifOrder = notifOrder + 1
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 52)
	card.BackgroundColor3 = Theme.Panel
	card.BorderSizePixel = 0
	card.LayoutOrder = notifOrder
	card.Parent = notifHolder
	corner(card, 8)
	stroke(card, color or Theme.Accent, 1, 0)

	local titleLabel = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 14),
		Font = FONT_BOLD,
		TextSize = 12,
		TextColor3 = color or Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(title),
	})
	titleLabel.Parent = card

	local textLabel = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 26),
		Size = UDim2.new(1, -24, 0, 16),
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = text,
	})
	textLabel.Parent = card

	task.delay(4, function()
		if card.Parent then
			TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(titleLabel, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
			TweenService:Create(textLabel, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
			task.wait(0.3)
			card:Destroy()
		end
	end)
end

local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.fromOffset(620, 470)
window.Position = UDim2.new(0.5, -310, 0.5, -235)
window.BackgroundColor3 = Theme.Background
window.BorderSizePixel = 0
window.Active = true
window.Parent = screenGui
corner(window, 12)
stroke(window, Theme.Stroke, 1, 0)

local uiScale = Instance.new("UIScale")
uiScale.Parent = window

local topStrip = Instance.new("Frame")
topStrip.Name = "TopStrip"
topStrip.Size = UDim2.new(1, -24, 0, 3)
topStrip.Position = UDim2.new(0, 12, 0, 2)
topStrip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
topStrip.BorderSizePixel = 0
topStrip.ZIndex = 2
topStrip.Parent = window
corner(topStrip, 2)
local topGradient = Instance.new("UIGradient")
topGradient.Color = ColorSequence.new(Theme.Accent, Theme.Accent2)
topGradient.Parent = topStrip

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundColor3 = Theme.Panel
header.BorderSizePixel = 0
header.Active = true
header.Parent = window
corner(header, 12)

local headerCover = Instance.new("Frame")
headerCover.Size = UDim2.new(1, 0, 0, 14)
headerCover.Position = UDim2.new(0, 0, 1, -14)
headerCover.BackgroundColor3 = Theme.Panel
headerCover.BorderSizePixel = 0
headerCover.Parent = header

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BackgroundColor3 = Theme.Stroke
headerLine.BorderSizePixel = 0
headerLine.Parent = header

local logoDot = Instance.new("Frame")
logoDot.Size = UDim2.fromOffset(26, 26)
logoDot.Position = UDim2.fromOffset(16, 14)
logoDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
logoDot.BorderSizePixel = 0
logoDot.Parent = header
corner(logoDot, 7)
local logoGradient = Instance.new("UIGradient")
logoGradient.Color = ColorSequence.new(Theme.Accent, Theme.Accent2)
logoGradient.Rotation = 45
logoGradient.Parent = logoDot
local logoText = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 15,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "M",
})
logoText.Parent = logoDot

local titleLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(52, 10),
	Size = UDim2.fromOffset(240, 20),
	Font = FONT_BOLD,
	TextSize = 17,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "MIDNIGHT HUB",
})
titleLabel.Parent = header

local subtitleLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(52, 29),
	Size = UDim2.fromOffset(120, 14),
	Font = FONT,
	TextSize = 11,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "BLOX FRUITS",
})
subtitleLabel.Parent = header

local seaPill = Instance.new("Frame")
seaPill.Name = "SeaPill"
seaPill.Size = UDim2.fromOffset(54, 18)
seaPill.Position = UDim2.fromOffset(178, 19)
seaPill.BackgroundColor3 = Theme.AccentDark
seaPill.BackgroundTransparency = 0.15
seaPill.BorderSizePixel = 0
seaPill.Parent = header
corner(seaPill, 9)
local seaPillLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 10,
	TextColor3 = Theme.Text,
	Text = SeaText,
})
seaPillLabel.Parent = seaPill

local playerLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -220, 0, 18),
	Size = UDim2.fromOffset(120, 18),
	Font = FONT,
	TextSize = 12,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = LocalPlayer.Name,
})
playerLabel.Parent = header

local function makeHeaderButton(text, xOffset)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(26, 26)
	button.Position = UDim2.new(1, xOffset, 0, 14)
	button.BackgroundColor3 = Theme.PanelLight
	button.BorderSizePixel = 0
	button.Font = FONT_BOLD
	button.TextSize = 14
	button.TextColor3 = Theme.Muted
	button.Text = text
	button.Parent = header
	corner(button, 6)
	return button
end

local closeButton = makeHeaderButton("X", -36)
local minimizeButton = makeHeaderButton("-", -68)

local floatButton = nil
local function setWindowVisible(visible)
	window.Visible = visible
	if floatButton then
		floatButton.Visible = not visible
	end
end

closeButton.MouseButton1Click:Connect(function()
	setWindowVisible(false)
end)

minimizeButton.MouseButton1Click:Connect(function()
	setWindowVisible(false)
end)

local dragging = false
local dragStart = nil
local dragOrigin = nil

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		dragOrigin = window.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X, dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 150, 1, -80)
sidebar.Position = UDim2.fromOffset(0, 54)
sidebar.BackgroundTransparency = 1
sidebar.Parent = window

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 4)
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Parent = sidebar

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingLeft = UDim.new(0, 12)
sidebarPadding.PaddingTop = UDim.new(0, 10)
sidebarPadding.PaddingRight = UDim.new(0, 8)
sidebarPadding.Parent = sidebar

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -176, 1, -80)
content.Position = UDim2.fromOffset(162, 54)
content.BackgroundTransparency = 1
content.Parent = window

local pageTitle = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 6),
	Size = UDim2.new(1, 0, 0, 20),
	Font = FONT_BOLD,
	TextSize = 15,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Combat",
})
pageTitle.Parent = content

local pageDescription = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 26),
	Size = UDim2.new(1, 0, 0, 14),
	Font = FONT,
	TextSize = 11,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "",
})
pageDescription.Parent = content

local statusBar = Instance.new("Frame")
statusBar.Name = "StatusBar"
statusBar.Size = UDim2.new(1, 0, 0, 26)
statusBar.Position = UDim2.new(0, 0, 1, -26)
statusBar.BackgroundColor3 = Theme.Panel
statusBar.BorderSizePixel = 0
statusBar.Parent = window
corner(statusBar, 12)

local statusCover = Instance.new("Frame")
statusCover.Size = UDim2.new(1, 0, 0, 14)
statusCover.Position = UDim2.new(0, 0, 0, 0)
statusCover.BackgroundColor3 = Theme.Panel
statusCover.BorderSizePixel = 0
statusCover.Parent = statusBar

local statusLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 4),
	Size = UDim2.new(1, -200, 0, 18),
	Font = FONT,
	TextSize = 11,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Loading...",
})
statusLabel.Parent = statusBar

local brandLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -180, 0, 4),
	Size = UDim2.fromOffset(164, 18),
	Font = FONT,
	TextSize = 11,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "MIDNIGHT HUB  |  v" .. VERSION,
})
brandLabel.Parent = statusBar

floatButton = Instance.new("TextButton")
floatButton.Name = "Reopen"
floatButton.Size = UDim2.fromOffset(40, 40)
floatButton.Position = UDim2.new(0, 14, 1, -56)
floatButton.BackgroundColor3 = Theme.Accent
floatButton.BorderSizePixel = 0
floatButton.Font = FONT_BOLD
floatButton.TextSize = 18
floatButton.TextColor3 = Color3.fromRGB(255, 255, 255)
floatButton.Text = "M"
floatButton.Visible = false
floatButton.Parent = screenGui
corner(floatButton, 20)

floatButton.MouseButton1Click:Connect(function()
	setWindowVisible(true)
end)

local tabIndicator = Instance.new("Frame")
tabIndicator.Name = "TabIndicator"
tabIndicator.Size = UDim2.fromOffset(3, 18)
tabIndicator.Position = UDim2.fromOffset(6, 70)
tabIndicator.BackgroundColor3 = Theme.Accent
tabIndicator.BorderSizePixel = 0
tabIndicator.ZIndex = 2
tabIndicator.Parent = window
corner(tabIndicator, 2)

local pages = {}
local pageDescriptions = {}
local tabButtons = {}
local activeTab = nil

local function showTab(name)
	if activeTab == name then
		return
	end
	activeTab = name
	for tabName, page in pairs(pages) do
		page.Visible = (tabName == name)
		local button = tabButtons[tabName]
		if button then
			button.TextColor3 = (tabName == name) and Theme.Text or Theme.Muted
			button.BackgroundTransparency = (tabName == name) and 0.65 or 1
		end
	end
	if tabIndicator and tabButtons[name] then
		local order = tabButtons[name].LayoutOrder
		tabIndicator.Position = UDim2.fromOffset(6, 70 + (order - 1) * 34)
	end
	pageTitle.Text = name
	pageDescription.Text = pageDescriptions[name] or ""
end

local tabOrder = 0
local function addTab(name, description)
	tabOrder = tabOrder + 1
	local button = Instance.new("TextButton")
	button.Name = name .. "Tab"
	button.Size = UDim2.new(1, 0, 0, 30)
	button.BackgroundColor3 = Theme.AccentDark
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Font = FONT
	button.TextSize = 13
	button.TextColor3 = Theme.Muted
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.Text = "  " .. name
	button.LayoutOrder = tabOrder
	button.Parent = sidebar
	corner(button, 6)
	button.MouseButton1Click:Connect(function()
		showTab(name)
	end)
	tabButtons[name] = button
	pageDescriptions[name] = description

	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, 0, 1, -46)
	page.Position = UDim2.fromOffset(0, 46)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = Theme.Accent
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = content
	pages[name] = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 4)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.Parent = page

	return page
end

local widgetOrder = 0
local function nextOrder()
	widgetOrder = widgetOrder + 1
	return widgetOrder
end

local function newSection(parent, text)
	local label = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(text),
		LayoutOrder = nextOrder(),
	})
	label.Parent = parent
	return label
end

local function newLabel(parent, text)
	local label = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Text = text,
		LayoutOrder = nextOrder(),
	})
	label.Parent = parent
	return label
end

local function newButton(parent, text, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 30)
	button.BackgroundColor3 = Theme.PanelLight
	button.BorderSizePixel = 0
	button.Font = FONT
	button.TextSize = 12
	button.TextColor3 = Theme.Text
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.Text = "  " .. text
	button.LayoutOrder = nextOrder()
	button.Parent = parent
	corner(button, 6)
	stroke(button, Theme.Stroke, 1, 0)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = Theme.AccentDark }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = Theme.PanelLight }):Play()
	end)
	button.MouseButton1Click:Connect(function()
		task.spawn(callback)
	end)
	return button
end

local function newToggle(parent, text, default, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = Theme.PanelLight
	row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0
	row.LayoutOrder = nextOrder()
	row.Parent = parent
	corner(row, 6)

	local label = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -66, 1, 0),
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	})
	label.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(34, 18)
	track.Position = UDim2.new(1, -46, 0.5, -9)
	track.BackgroundColor3 = Color3.fromRGB(54, 47, 70)
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 9)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(198, 192, 214)
	knob.BorderSizePixel = 0
	knob.Parent = track
	corner(knob, 7)

	local value = default and true or false
	local function apply(state, fire)
		value = state
		TweenService:Create(knob, TweenInfo.new(0.14), {
			Position = state and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2),
			BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(198, 192, 214),
		}):Play()
		TweenService:Create(track, TweenInfo.new(0.14), {
			BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(54, 47, 70),
		}):Play()
		if fire and callback then
			task.spawn(callback, state)
		end
	end

	local hitbox = Instance.new("TextButton")
	hitbox.BackgroundTransparency = 1
	hitbox.Size = UDim2.fromScale(1, 1)
	hitbox.Text = ""
	hitbox.Parent = row
	hitbox.MouseButton1Click:Connect(function()
		apply(not value, true)
	end)

	apply(value, false)
	return row
end

local function newSlider(parent, text, low, high, default, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 46)
	row.BackgroundColor3 = Theme.PanelLight
	row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0
	row.LayoutOrder = nextOrder()
	row.Parent = parent
	corner(row, 6)

	local label = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -90, 0, 14),
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	})
	label.Parent = row

	local valueLabel = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -76, 0, 6),
		Size = UDim2.fromOffset(64, 14),
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = formatValue(default),
	})
	valueLabel.Parent = row

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -24, 0, 6)
	bar.Position = UDim2.new(0, 12, 0, 32)
	bar.BackgroundColor3 = Color3.fromRGB(44, 38, 58)
	bar.BorderSizePixel = 0
	bar.Active = true
	bar.Parent = row
	corner(bar, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Theme.Accent
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 3)

	local draggingSlider = false
	local value = default

	local function setValue(newValue, fire)
		value = clamp(newValue, low, high)
		local alpha = (value - low) / (high - low)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		valueLabel.Text = formatValue(value)
		if fire and callback then
			task.spawn(callback, value)
		end
	end

	local function updateFromInput(input)
		local relative = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
		setValue(low + (high - low) * relative, true)
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			updateFromInput(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = false
		end
	end)

	setValue(default, false)
	return row
end

local function newSelect(parent, text, options, default, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = Theme.PanelLight
	row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0
	row.LayoutOrder = nextOrder()
	row.Parent = parent
	corner(row, 6)

	local label = newInstance("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -180, 1, 0),
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	})
	label.Parent = row

	local index = 1
	for position, option in ipairs(options) do
		if option == default then
			index = position
		end
	end

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(150, 22)
	button.Position = UDim2.new(1, -160, 0.5, -11)
	button.BackgroundColor3 = Theme.AccentDark
	button.BorderSizePixel = 0
	button.Font = FONT
	button.TextSize = 11
	button.TextColor3 = Theme.Text
	button.Text = options[index] .. "  >"
	button.Parent = row
	corner(button, 5)

	local function apply(newIndex, fire)
		index = ((newIndex - 1) % #options) + 1
		button.Text = options[index] .. "  >"
		if fire and callback then
			task.spawn(callback, options[index])
		end
	end

	button.MouseButton1Click:Connect(function()
		apply(index + 1, true)
	end)

	apply(index, false)
	return row
end

local function newTextBox(parent, placeholder, default, callback)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, 0, 0, 30)
	box.BackgroundColor3 = Theme.PanelLight
	box.BackgroundTransparency = 0.35
	box.BorderSizePixel = 0
	box.Font = FONT
	box.TextSize = 12
	box.TextColor3 = Theme.Text
	box.PlaceholderColor3 = Theme.Muted
	box.PlaceholderText = placeholder
	box.Text = default or ""
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.LayoutOrder = nextOrder()
	box.Parent = parent
	corner(box, 6)
	stroke(box, Theme.Stroke, 1, 0)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.Parent = box

	box.FocusLost:Connect(function()
		if callback then
			task.spawn(callback, box.Text)
		end
	end)
	return box
end

local function getRoot()
	local character = LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
	local character = LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function isAlive()
	local humanoid = getHumanoid()
	return humanoid ~= nil and humanoid.Health > 0
end

local function teleportTo(position)
	local root = getRoot()
	if root then
		root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	end
end

local function getData()
	return LocalPlayer:FindFirstChild("Data")
end

local function getLevel()
	local data = getData()
	local level = data and data:FindFirstChild("Level")
	return level and level.Value or 0
end

local function getBeli()
	local data = getData()
	local beli = data and data:FindFirstChild("Beli")
	return beli and beli.Value or 0
end

local Remotes = nil
local CommF = nil
local CommRemote = nil

local function refreshRemotes()
	if not Remotes then
		Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	end
	if Remotes then
		if not CommF then
			CommF = Remotes:FindFirstChild("CommF_")
		end
		if not CommRemote then
			CommRemote = Remotes:FindFirstChild("CommE_")
		end
	end
end

local function invoke(name, ...)
	refreshRemotes()
	if not CommF then
		return nil
	end
	local ok, result = pcall(function(...)
		return CommF:InvokeServer(...)
	end, name, ...)
	if ok then
		return result
	end
	return nil
end

local function Q(minLevel, maxLevel, label, questName, questNumber, giverName, x, y, z, mob)
	return {
		min = minLevel,
		max = maxLevel,
		name = label,
		quest = questName,
		num = questNumber,
		giverName = giverName,
		giver = Vector3.new(x, y, z),
		mobs = { mob },
	}
end

local QUEST_DATA = {
	[1] = {
		Q(1, 9, "Bandit", "BanditQuest1", 1, "Bandit Quest Giver", 1059, 16, 1550, "Bandit"),
		Q(10, 14, "Monkey", "JungleQuest", 1, "Adventurer", -1598, 36, 153, "Monkey"),
		Q(15, 29, "Gorilla", "JungleQuest", 2, "Adventurer", -1598, 36, 153, "Gorilla"),
		Q(30, 39, "Pirate", "BuggyQuest1", 1, "Pirate Adventurer", -1141, 4, 3831, "Pirate"),
		Q(40, 59, "Brute", "BuggyQuest1", 2, "Pirate Adventurer", -1141, 4, 3831, "Brute"),
		Q(60, 74, "Desert Bandit", "DesertQuest", 1, "Desert Adventurer", 894, 5, 4392, "Desert Bandit"),
		Q(75, 89, "Desert Officer", "DesertQuest", 2, "Desert Adventurer", 894, 5, 4392, "Desert Officer"),
		Q(90, 99, "Snow Bandit", "SnowQuest", 1, "Villager", 1389, 88, -1299, "Snow Bandit"),
		Q(100, 119, "Snowman", "SnowQuest", 2, "Villager", 1389, 88, -1299, "Snowman"),
		Q(120, 149, "Chief Petty Officer", "MarineQuest2", 1, "Marine", -5039, 27, 4324, "Chief Petty Officer"),
		Q(150, 174, "Sky Bandit", "SkyQuest", 1, "Sky Adventurer", -4839, 716, -2619, "Sky Bandit"),
		Q(175, 189, "Dark Master", "SkyQuest", 2, "Sky Adventurer", -4839, 716, -2619, "Dark Master"),
		Q(190, 209, "Prisoner", "PrisonerQuest", 1, "Jail Keeper", 5308, 2, 475, "Prisoner"),
		Q(210, 249, "Dangerous Prisoner", "PrisonerQuest", 2, "Jail Keeper", 5308, 2, 475, "Dangerous Prisoner"),
		Q(250, 274, "Toga Warrior", "ColosseumQuest", 1, "Colosseum Quest Giver", -1580, 6, -2986, "Toga Warrior"),
		Q(275, 299, "Gladiator", "ColosseumQuest", 2, "Colosseum Quest Giver", -1580, 6, -2986, "Gladiator"),
		Q(300, 324, "Military Soldier", "MagmaQuest", 1, "The Mayor", -5313, 11, 8515, "Military Soldier"),
		Q(325, 374, "Military Spy", "MagmaQuest", 2, "The Mayor", -5313, 11, 8515, "Military Spy"),
		Q(375, 399, "Fishman Warrior", "FishmanQuest", 1, "King Neptune", 61122, 18, 1569, "Fishman Warrior"),
		Q(400, 449, "Fishman Commando", "FishmanQuest", 2, "King Neptune", 61122, 18, 1569, "Fishman Commando"),
		Q(450, 474, "God's Guard", "SkyExp1Quest", 1, "Mole", -4721, 844, -1949, "God's Guard"),
		Q(475, 524, "Shanda", "SkyExp1Quest", 2, "Mole", -7894, 5547, -380, "Shanda"),
		Q(525, 549, "Royal Squad", "SkyExp2Quest", 1, "Gan Fall Adventurer", -7906, 5634, -1411, "Royal Squad"),
		Q(550, 624, "Royal Soldier", "SkyExp2Quest", 2, "Gan Fall Adventurer", -7906, 5634, -1411, "Royal Soldier"),
		Q(625, 649, "Galley Pirate", "FountainQuest", 1, "Freezeburg Quest Giver", 5259, 37, 4050, "Galley Pirate"),
		Q(650, 699, "Galley Captain", "FountainQuest", 2, "Freezeburg Quest Giver", 5259, 37, 4050, "Galley Captain"),
	},
	[2] = {
		Q(700, 724, "Raider", "Area1Quest", 1, "Area 1 Quest Giver", -429, 72, 1836, "Raider"),
		Q(725, 774, "Mercenary", "Area1Quest", 2, "Area 1 Quest Giver", -429, 72, 1836, "Mercenary"),
		Q(775, 799, "Swan Pirate", "Area2Quest", 1, "Area 2 Quest Giver", 638, 72, 918, "Swan Pirate"),
		Q(800, 874, "Factory Staff", "Area2Quest", 2, "Area 2 Quest Giver", 638, 72, 918, "Factory Staff"),
		Q(875, 899, "Marine Lieutenant", "MarineQuest3", 1, "Marine Quest Giver", -2440, 72, -3216, "Marine Lieutenant"),
		Q(900, 949, "Marine Captain", "MarineQuest3", 2, "Marine Quest Giver", -2440, 72, -3216, "Marine Captain"),
		Q(950, 974, "Zombie", "ZombieQuest", 1, "Graveyard Quest Giver", -5490, 60, -1200, "Zombie"),
		Q(975, 999, "Vampire", "ZombieQuest", 2, "Graveyard Quest Giver", -5490, 60, -1200, "Vampire"),
		Q(1000, 1049, "Snow Trooper", "SnowMountainQuest", 1, "Snow Quest Giver", 609, 400, -5372, "Snow Trooper"),
		Q(1050, 1099, "Winter Warrior", "SnowMountainQuest", 2, "Snow Quest Giver", 609, 400, -5372, "Winter Warrior"),
		Q(1100, 1124, "Lab Subordinate", "IceSideQuest", 1, "Ice Quest Giver", -6064, 15, -4902, "Lab Subordinate"),
		Q(1125, 1174, "Horned Warrior", "IceSideQuest", 2, "Ice Quest Giver", -6064, 15, -4902, "Horned Warrior"),
		Q(1175, 1199, "Magma Ninja", "FireSideQuest", 1, "Fire Quest Giver", -5428, 15, -5299, "Magma Ninja"),
		Q(1200, 1249, "Lava Pirate", "FireSideQuest", 2, "Fire Quest Giver", -5428, 15, -5299, "Lava Pirate"),
		Q(1250, 1274, "Ship Deckhand", "ShipQuest1", 1, "Rear Crew Quest Giver", 1037, 125, 32911, "Ship Deckhand"),
		Q(1275, 1299, "Ship Engineer", "ShipQuest1", 2, "Rear Crew Quest Giver", 1037, 125, 32911, "Ship Engineer"),
		Q(1300, 1324, "Ship Steward", "ShipQuest2", 1, "Front Crew Quest Giver", 968, 125, 33244, "Ship Steward"),
		Q(1325, 1374, "Ship Officer", "ShipQuest2", 2, "Front Crew Quest Giver", 968, 125, 33244, "Ship Officer"),
		Q(1375, 1399, "Arctic Warrior", "FrostQuest", 1, "Frost Quest Giver", 5667, 26, -6486, "Arctic Warrior"),
		Q(1400, 1424, "Snow Lurker", "FrostQuest", 2, "Frost Quest Giver", 5667, 26, -6486, "Snow Lurker"),
		Q(1425, 1449, "Sea Soldier", "ForgottenQuest", 1, "Forgotten Quest Giver", -3054, 235, -10142, "Sea Soldier"),
		Q(1450, 1499, "Water Fighter", "ForgottenQuest", 2, "Forgotten Quest Giver", -3054, 235, -10142, "Water Fighter"),
	},
	[3] = {
		Q(1500, 1524, "Pirate Millionaire", "PiratePortQuest", 1, "Pirate Port Quest Giver", -290, 43, 5581, "Pirate Millionaire"),
		Q(1525, 1574, "Pistol Billionaire", "PiratePortQuest", 2, "Pirate Port Quest Giver", -290, 43, 5581, "Pistol Billionaire"),
		Q(1575, 1599, "Dragon Crew Warrior", "AmazonQuest", 1, "Dragon Crew Quest Giver", 5832, 51, -1101, "Dragon Crew Warrior"),
		Q(1600, 1624, "Dragon Crew Archer", "AmazonQuest", 2, "Dragon Crew Quest Giver", 5832, 51, -1101, "Dragon Crew Archer"),
		Q(1625, 1649, "Female Islander", "AmazonQuest2", 1, "Hydra Town Quest Giver", 5446, 601, 749, "Female Islander"),
		Q(1650, 1699, "Giant Islander", "AmazonQuest2", 2, "Hydra Town Quest Giver", 5446, 601, 749, "Giant Islander"),
		Q(1700, 1724, "Marine Commodore", "MarineTreeIsland", 1, "Marine Tree Quest Giver", 2180, 27, -6741, "Marine Commodore"),
		Q(1725, 1774, "Marine Rear Admiral", "MarineTreeIsland", 2, "Marine Tree Quest Giver", 2180, 27, -6741, "Marine Rear Admiral"),
		Q(1775, 1799, "Fishman Raider", "DeepForestIsland3", 1, "Deep Forest Quest Giver", -10581, 330, -8761, "Fishman Raider"),
		Q(1800, 1824, "Fishman Captain", "DeepForestIsland3", 2, "Deep Forest Quest Giver", -10581, 330, -8761, "Fishman Captain"),
		Q(1825, 1849, "Forest Pirate", "DeepForestIsland", 1, "Deep Forest Quest Giver", -13234, 331, -7625, "Forest Pirate"),
		Q(1850, 1899, "Mythological Pirate", "DeepForestIsland", 2, "Deep Forest Quest Giver", -13234, 331, -7625, "Mythological Pirate"),
		Q(1900, 1924, "Jungle Pirate", "DeepForestIsland2", 1, "Deep Forest Quest Giver", -12680, 389, -9902, "Jungle Pirate"),
		Q(1925, 1974, "Musketeer Pirate", "DeepForestIsland2", 2, "Deep Forest Quest Giver", -12680, 389, -9902, "Musketeer Pirate"),
		Q(1975, 1999, "Reborn Skeleton", "HauntedQuest1", 1, "Haunted Castle Quest Giver", -9479, 141, 5566, "Reborn Skeleton"),
		Q(2000, 2024, "Living Zombie", "HauntedQuest1", 2, "Haunted Castle Quest Giver", -9479, 141, 5566, "Living Zombie"),
		Q(2025, 2049, "Demonic Soul", "HauntedQuest2", 1, "Haunted Castle Quest Giver", -9479, 141, 5566, "Demonic Soul"),
		Q(2050, 2074, "Posessed Mummy", "HauntedQuest2", 2, "Haunted Castle Quest Giver", -9516, 172, 6078, "Posessed Mummy"),
		Q(2075, 2099, "Peanut Scout", "NutsIslandQuest", 1, "Peanut Quest Giver", -2104, 38, -10194, "Peanut Scout"),
		Q(2100, 2124, "Peanut President", "NutsIslandQuest", 2, "Peanut Quest Giver", -2104, 38, -10194, "Peanut President"),
		Q(2125, 2149, "Ice Cream Chef", "IceCreamIslandQuest", 1, "Ice Cream Quest Giver", -819, 65, -10965, "Ice Cream Chef"),
		Q(2150, 2199, "Ice Cream Commander", "IceCreamIslandQuest", 2, "Ice Cream Quest Giver", -819, 65, -10965, "Ice Cream Commander"),
		Q(2200, 2224, "Cookie Crafter", "CakeQuest1", 1, "Cake Quest Giver", -2022, 36, -12030, "Cookie Crafter"),
		Q(2225, 2249, "Cake Guard", "CakeQuest1", 2, "Cake Quest Giver", -2022, 36, -12030, "Cake Guard"),
		Q(2250, 2274, "Baking Staff", "CakeQuest2", 1, "Cake Quest Giver", -1928, 37, -12840, "Baking Staff"),
		Q(2275, 2299, "Head Baker", "CakeQuest2", 2, "Cake Quest Giver", -1928, 37, -12840, "Head Baker"),
		Q(2300, 2324, "Cocoa Warrior", "ChocQuest1", 1, "Choc Quest Giver", 231, 23, -12200, "Cocoa Warrior"),
		Q(2325, 2349, "Chocolate Bar Battler", "ChocQuest1", 2, "Choc Quest Giver", 231, 23, -12200, "Chocolate Bar Battler"),
		Q(2350, 2374, "Sweet Thief", "ChocQuest2", 1, "Choc Quest Giver", 151, 23, -12774, "Sweet Thief"),
		Q(2375, 2399, "Candy Rebel", "ChocQuest2", 2, "Choc Quest Giver", 151, 23, -12774, "Candy Rebel"),
		Q(2400, 2424, "Candy Pirate", "CandyQuest1", 1, "Candy Quest Giver", -1149, 13, -14445, "Candy Pirate"),
		Q(2425, 9999, "Snow Demon", "CandyQuest1", 2, "Candy Quest Giver", -1149, 13, -14445, "Snow Demon"),
	},
}

local ISLAND_DATA = {
	[1] = {
		{ "Bandit Camp", "Bandit Camp", 1059, 16, 1550 },
		{ "Jungle", "Jungle", -1598, 36, 153 },
		{ "Pirate Village", "Pirate Village", -1141, 4, 3831 },
		{ "Desert", "Desert", 894, 5, 4392 },
		{ "Frozen Village", "Frozen Village", 1389, 88, -1299 },
		{ "Marine Fortress", "Marine Fortress", -5039, 27, 4324 },
		{ "Skylands", "Skylands", -4839, 716, -2619 },
		{ "Prison", "Prison", 5308, 2, 475 },
		{ "Colosseum", "Colosseum", -1580, 6, -2986 },
		{ "Magma Village", "Magma Village", -5313, 11, 8515 },
		{ "Underwater City", "Underwater City", 61122, 18, 1569 },
		{ "Upper Sky", "Upper Sky", -7894, 5547, -380 },
		{ "Fountain City", "Fountain City", 5259, 37, 4050 },
	},
	[2] = {
		{ "Kingdom of Rose", "Kingdom of Rose", -429, 72, 1836 },
		{ "Green Zone", "Green Zone", -2440, 72, -3216 },
		{ "Graveyard", "Graveyard", -5490, 60, -1200 },
		{ "Snow Mountain", "Snow Mountain", 609, 400, -5372 },
		{ "Ice Castle", "Ice Castle", -6064, 15, -4902 },
		{ "Hot and Cold", "Hot and Cold", -5428, 15, -5299 },
		{ "Cursed Ship", "Cursed Ship", 1037, 125, 32911 },
		{ "Frost Island", "Frost Island", 5667, 26, -6486 },
		{ "Forgotten Island", "Forgotten Island", -3054, 235, -10142 },
		{ "Raid Room", "Raid Room", -6438, 251, -4499 },
	},
	[3] = {
		{ "Port Town", "Port Town", -290, 43, 5581 },
		{ "Hydra Island", "Hydra Island", 5832, 51, -1101 },
		{ "Floating Turtle", "Floating Turtle", 5446, 601, 749 },
		{ "Castle on the Sea", "Castle on the Sea", 2180, 27, -6741 },
		{ "Deep Forest", "Deep Forest", -13234, 331, -7625 },
		{ "Submerged Island", "Submerged Island", -10581, 330, -8761 },
		{ "Haunted Castle", "Haunted Castle", -9479, 141, 5566 },
		{ "Peanut Island", "Peanut", -2104, 38, -10194 },
		{ "Ice Cream Island", "Ice Cream", -819, 65, -10965 },
		{ "Cake Island", "Cake", -2022, 36, -12030 },
		{ "Choc Island", "Choc", 231, 23, -12200 },
		{ "Candy Island", "Candy", -1149, 13, -14445 },
		{ "Tiki Outpost", "Tiki", 151, 23, -12774 },
		{ "Raid Room", "Raid Room", -5004, 326, -2896 },
	},
}

local BOSSES = {
	"Diamond", "Jeremy", "Don Swan", "Orbitus", "Smoke Admiral", "Awakened Ice Admiral",
	"Tide Keeper", "Cursed Captain", "Darkbeard", "Order", "Stone", "Hydra Leader",
	"Captain Elephant", "Beautiful Pirate", "Longma", "Soul Reaper", "Rip Indra",
	"Dough King", "Cake Prince", "Kitsune",
}

local RAID_CHIPS = {
	"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma",
	"Human: Buddha", "Sand", "Door", "Gravity", "Dough", "Shadow", "Control",
	"Spirit", "Venom", "Dragon", "Leopard", "Kitsune",
}

local RAID_ROOM = {
	[2] = Vector3.new(-6438, 251, -4499),
	[3] = Vector3.new(-5004, 326, -2896),
}

local function getQuest()
	local level = getLevel()
	for _, entry in ipairs(QUEST_DATA[CurrentSea] or {}) do
		if level >= entry.min and level <= entry.max then
			return entry
		end
	end
	return nil
end

local function findQuestGiver(entry)
	local npcs = Workspace:FindFirstChild("NPCs")
	if npcs and entry.giverName and entry.giverName ~= "" then
		for _, model in ipairs(npcs:GetChildren()) do
			if model.Name == entry.giverName then
				local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
				if root then
					return root.Position
				end
			end
		end
	end
	return entry.giver
end

local FRUIT_NAMES = {
	"Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Flame", "Falcon",
	"Ice", "Sand", "Dark", "Diamond", "Light", "Rubber", "Barrier", "Ghost",
	"Magma", "Door", "Quake", "Human", "Phoenix", "Love", "Spider", "Sound",
	"Paw", "Gravity", "Dough", "Shadow", "Venom", "Control", "Spirit",
	"Dragon", "Leopard", "Kitsune", "Mammoth", "Gas", "Yeti", "Creation",
	"Revive", "Eagle", "Snow", "Tiger", "Portal", "Pain", "Blizzard", "Buddha",
}

local function isFruit(object)
	if not object:IsA("Tool") then
		return false
	end
	if object.Parent ~= Workspace then
		return false
	end
	local name = object.Name
	for _, keyword in ipairs(FRUIT_NAMES) do
		if string.find(name, keyword, 1, true) then
			return true
		end
	end
	return false
end

local function findFruits()
	local list = {}
	for _, object in ipairs(Workspace:GetChildren()) do
		if isFruit(object) then
			list[#list + 1] = object
		end
	end
	return list
end

local function findChests()
	local list = {}
	for _, object in ipairs(Workspace:GetChildren()) do
		if object.Name == "Chest" then
			list[#list + 1] = object
		end
	end
	local folder = Workspace:FindFirstChild("Chests")
	if folder then
		for _, object in ipairs(folder:GetChildren()) do
			if object.Name == "Chest" then
				list[#list + 1] = object
			end
		end
	end
	return list
end

local function objectPosition(object)
	if object:IsA("BasePart") then
		return object.Position
	end
	local primary = object.PrimaryPart
	if primary then
		return primary.Position
	end
	local part = object:FindFirstChildWhichIsA("BasePart")
	return part and part.Position or nil
end

local function findNearestEnemy(patterns, maxDistance)
	local folder = Workspace:FindFirstChild("Enemies")
	local root = getRoot()
	if not folder or not root then
		return nil, math.huge
	end
	local best = nil
	local bestDistance = maxDistance or math.huge
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local hrp = model:FindFirstChild("HumanoidRootPart")
			if humanoid and hrp and humanoid.Health > 0 then
				local matched = patterns == nil
				if not matched then
					local lower = string.lower(model.Name)
					for _, pattern in ipairs(patterns) do
						if string.sub(lower, 1, #pattern) == string.lower(pattern) then
							matched = true
							break
						end
					end
				end
				if matched then
					local distance = (hrp.Position - root.Position).Magnitude
					if distance < bestDistance then
						best = model
						bestDistance = distance
					end
				end
			end
		end
	end
	return best, bestDistance
end

local function tpToEnemy(model)
	local hrp = model and model:FindFirstChild("HumanoidRootPart")
	local root = getRoot()
	if hrp and root and (hrp.Position - root.Position).Magnitude > 8 then
		root.CFrame = hrp.CFrame * CFrame.new(0, 2, 4)
	end
end

local lastAttack = 0
local function attack()
	if os.clock() - lastAttack < 0.05 then
		return
	end
	lastAttack = os.clock()
	local character = LocalPlayer.Character
	if not character then
		return
	end
	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if backpack and humanoid then
			for _, item in ipairs(backpack:GetChildren()) do
				if item:IsA("Tool") then
					pcall(function()
						humanoid:EquipTool(item)
					end)
					tool = item
					break
				end
			end
		end
	end
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(0, 0))
	end)
end

local function bringMobs()
	local folder = Workspace:FindFirstChild("Enemies")
	local root = getRoot()
	if not folder or not root then
		notify("BRING MOBS", "Enemies folder not found.", Theme.Red)
		return
	end
	local moved = 0
	for _, model in ipairs(folder:GetChildren()) do
		local hrp = model:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = root.CFrame * CFrame.new(math.random(-6, 6), 0, math.random(-6, 6))
			moved = moved + 1
		end
	end
	notify("BRING MOBS", "Moved " .. tostring(moved) .. " enemies.", Theme.Accent)
end

local function teleportToCursor()
	local mouse = LocalPlayer:GetMouse()
	local root = getRoot()
	if mouse and root then
		root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
	end
end

local function teleportToPlayer(playerName)
	local target = nil
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and string.lower(player.Name) == string.lower(playerName) then
			target = player
			break
		end
	end
	if not target then
		notify("TELEPORT", "Player not found.", Theme.Red)
		return
	end
	local root = getRoot()
	local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if root and targetRoot then
		root.CFrame = targetRoot.CFrame * CFrame.new(0, 3, 3)
	end
end

local function teleportToRandomPlayer()
	local candidates = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			candidates[#candidates + 1] = player
		end
	end
	if #candidates == 0 then
		notify("TELEPORT", "No other players found.", Theme.Red)
		return
	end
	local pick = candidates[math.random(1, #candidates)]
	teleportToPlayer(pick.Name)
end

local function serverHop()
	local endpoint = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
	local ok, body = pcall(function()
		return game:HttpGet(endpoint)
	end)
	if not ok or not body then
		notify("SERVER HOP", "HTTP request failed.", Theme.Red)
		return
	end
	local decoded = nil
	local decodedOk = pcall(function()
		decoded = HttpService:JSONDecode(body)
	end)
	if not decodedOk or not decoded or not decoded.data then
		notify("SERVER HOP", "Could not read the server list.", Theme.Red)
		return
	end
	for _, server in ipairs(decoded.data) do
		if server.id and server.id ~= game.JobId and server.playing < server.maxPlayers then
			notify("SERVER HOP", "Joining a new server...", Theme.Green)
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
			end)
			return
		end
	end
	notify("SERVER HOP", "No open server found.", Theme.Red)
end

local function rejoinserver()
	pcall(function()
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
	end)
end

local function copyJobId()
	pcall(function()
		setclipboard(game.JobId)
	end)
	notify("JOB ID", "Copied to clipboard.", Theme.Green)
end

local function fpsBoost()
	for _, object in ipairs(Lighting:GetDescendants()) do
		if object:IsA("PostEffect") then
			pcall(function()
				object.Enabled = false
			end)
		end
	end
	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	notify("FPS BOOST", "Post effects disabled.", Theme.Green)
end

local espPlayers = setmetatable({}, { __mode = "k" })
local espChests = setmetatable({}, { __mode = "k" })
local espFruits = setmetatable({}, { __mode = "k" })

local function syncHighlight(store, object, enabled, color)
	local existing = store[object]
	if not enabled then
		if existing then
			existing:Destroy()
			store[object] = nil
		end
		return
	end
	if existing and existing.Parent then
		return
	end
	local adornee = object
	if object:IsA("Tool") then
		adornee = object:FindFirstChild("Handle") or object
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "MidnightESP"
	highlight.FillColor = color
	highlight.FillTransparency = 0.65
	highlight.OutlineColor = color
	highlight.OutlineTransparency = 0.1
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = adornee
	store[object] = highlight
end

local function clearHighlights(store)
	for object, highlight in pairs(store) do
		pcall(function()
			highlight:Destroy()
		end)
		store[object] = nil
	end
end

local function findIslandPosition(island)
	local map = Workspace:FindFirstChild("Map")
	if map then
		local wanted = string.lower(island[2])
		local target = nil
		for _, child in ipairs(map:GetChildren()) do
			if string.find(string.lower(child.Name), wanted, 1, true) then
				target = child
				break
			end
		end
		if target then
			local ok, pivot = pcall(function()
				return target:GetPivot().Position
			end)
			if ok and pivot then
				return pivot
			end
			local part = target:FindFirstChildWhichIsA("BasePart")
			if part then
				return part.Position
			end
		end
	end
	return Vector3.new(island[3], island[4], island[5])
end

local function teleportToIsland(island)
	teleportTo(findIslandPosition(island))
	notify("ISLANDS", "Teleported to " .. island[1] .. ".", Theme.Accent)
end

local function findBoss(name)
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then
		return nil
	end
	local wanted = string.lower(name)
	for _, model in ipairs(folder:GetChildren()) do
		if string.sub(string.lower(model.Name), 1, #wanted) == wanted then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				return model
			end
		end
	end
	return nil
end

local function teleportToBoss()
	local boss = findBoss(State.BossName)
	if boss then
		local hrp = boss:FindFirstChild("HumanoidRootPart")
		if hrp then
			teleportTo(hrp.Position)
		end
	else
		notify("BOSS", State.BossName .. " is not spawned.", Theme.Red)
	end
end

local function hasRaidChip()
	local function scan(container)
		if not container then
			return false
		end
		for _, item in ipairs(container:GetChildren()) do
			if string.find(item.Name, "Microchip", 1, true) then
				return true
			end
		end
		return false
	end
	return scan(LocalPlayer:FindFirstChild("Backpack")) or scan(LocalPlayer.Character)
end

local function buyRaidChip(silent)
	invoke("RaidsNpc", "Check")
	invoke("RaidsNpc", "Select", State.RaidChip)
	if not silent then
		notify("RAID", "Requested the " .. State.RaidChip .. " chip.", Theme.Accent)
	end
end

local function teleportToRaidRoom()
	local position = RAID_ROOM[CurrentSea]
	if position then
		teleportTo(position)
	else
		notify("RAID", "Raids start in Second Sea.", Theme.Red)
	end
end

local combatPage = addTab("Combat", "Melee, haki and stat automation.")
local farmPage = addTab("Farm", "Level farming, quests and chests.")
local fruitPage = addTab("Fruits", "Fruit sniper and pickup tools.")
local bossPage = addTab("Boss", "Boss farming, raid chips and raid room.")
local islandPage = addTab("Islands", "Teleports for every island in this sea.")
local visualPage = addTab("Visuals", "ESP for players, chests and fruits.")
local teleportPage = addTab("Teleport", "Movement and server tools.")
local miscPage = addTab("Misc", "Utility, performance and cleanup.")
local settingsPage = addTab("Settings", "Menu key, notifications and info.")

showTab("Combat")

newSection(combatPage, "MELEE")
newToggle(combatPage, "Kill Aura", false, function(state)
	State.KillAura = state
end)
newSlider(combatPage, "Aura Range", 5, 80, 28, function(value)
	State.AuraRange = value
end)
newSlider(combatPage, "Attack Delay", 0.05, 1, 0.18, function(value)
	State.AttackDelay = value
end)
newToggle(combatPage, "Auto Attack (Farm)", true, function(state)
	State.AutoAttack = state
end)

newSection(combatPage, "HAKI")
newToggle(combatPage, "Auto Haki (Buso)", false, function(state)
	State.AutoHaki = state
end)
newToggle(combatPage, "Auto Observation (Ken)", false, function(state)
	State.AutoKen = state
end)

newSection(combatPage, "HAKI SHOP")
newButton(combatPage, "Buy Buso Haki", function()
	invoke("BuyHaki", "Buso")
end)
newButton(combatPage, "Buy Soru", function()
	invoke("BuyHaki", "Soru")
end)
newButton(combatPage, "Buy Ken Haki", function()
	invoke("KenTalk", "Buy")
end)

newSection(combatPage, "STATS")
newToggle(combatPage, "Auto Allocate Stats", false, function(state)
	State.AutoStats = state
end)
newSelect(combatPage, "Stat", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "Melee", function(value)
	State.StatMode = value
end)

newSection(farmPage, "AUTO FARM")
newToggle(farmPage, "Auto Farm Level", false, function(state)
	State.AutoFarm = state
end)
newToggle(farmPage, "Auto Accept Quest", true, function(state)
	State.AutoQuest = state
end)
newSlider(farmPage, "Search Range", 50, 800, 400, function(value)
	State.FarmRange = value
end)
local farmStatusLabel = newLabel(farmPage, "Farming: off")
farmStatusLabel.TextColor3 = Theme.Text
newButton(farmPage, "Teleport To Current Quest", function()
	local quest = getQuest()
	if quest then
		teleportTo(findQuestGiver(quest))
		notify("QUEST", "Moved to " .. quest.name .. ".", Theme.Accent)
	end
end)

newSection(farmPage, "CHESTS")
newToggle(farmPage, "Auto Collect Chests", false, function(state)
	State.AutoChest = state
end)

newSection(farmPage, "UTILITY")
newButton(farmPage, "Bring Mobs", function()
	bringMobs()
end)

newSection(fruitPage, "FRUIT SNIPER")
newToggle(fruitPage, "Fruit Sniper", false, function(state)
	State.FruitSniper = state
end)
newToggle(fruitPage, "Teleport To Fruit", false, function(state)
	State.FruitTeleport = state
end)
local fruitFoundLabel = newLabel(fruitPage, "Found: none")
fruitFoundLabel.TextColor3 = Theme.Text
newButton(fruitPage, "Scan Now", function()
	local fruits = findFruits()
	if #fruits == 0 then
		fruitFoundLabel.Text = "Found: none nearby"
		notify("FRUIT SCAN", "No fruit found nearby.", Theme.Muted)
	else
		fruitFoundLabel.Text = "Found: " .. fruits[1].Name .. " (" .. tostring(#fruits) .. ")"
		for _, fruit in ipairs(fruits) do
			notify("FRUIT FOUND", fruit.Name, Theme.Green)
		end
	end
end)
newLabel(fruitPage, "Fruits spawn as loose Tools in Workspace. The sniper checks every 1.5 seconds while enabled.")

newSection(bossPage, "BOSS FARM")
newSelect(bossPage, "Boss", BOSSES, "Diamond", function(value)
	State.BossName = value
end)
newToggle(bossPage, "Auto Farm Boss", false, function(state)
	State.AutoBoss = state
end)
newButton(bossPage, "Teleport To Boss", function()
	teleportToBoss()
end)
newLabel(bossPage, "Boss farming teleports to the spawned boss and attacks with your equipped tool. Some bosses need a summon item first.")

newSection(bossPage, "RAID")
newSelect(bossPage, "Raid Chip", RAID_CHIPS, "Flame", function(value)
	State.RaidChip = value
end)
newToggle(bossPage, "Auto Buy Raid Chip", false, function(state)
	State.AutoRaidChip = state
end)
newButton(bossPage, "Buy Raid Chip", function()
	buyRaidChip()
end)
newButton(bossPage, "Teleport To Raid Room", function()
	teleportToRaidRoom()
end)
if CurrentSea == 1 then
	newLabel(bossPage, "Raids are available in Second Sea and Third Sea only.")
end

newSection(islandPage, SupportedGame and (SeaText .. " ISLANDS") or "ISLANDS")
for _, island in ipairs(ISLAND_DATA[CurrentSea] or {}) do
	local entry = island
	newButton(islandPage, entry[1], function()
		teleportToIsland(entry)
	end)
end
if not SupportedGame then
	newLabel(islandPage, "Join Blox Fruits (place 2753915549) to use island teleports.")
end
newLabel(islandPage, "Islands are resolved from the live map first, then from saved coordinates. Report any island that lands in the water.")

newSection(visualPage, "ESP")
newToggle(visualPage, "Player ESP", false, function(state)
	State.PlayerESP = state
end)
newToggle(visualPage, "Chest ESP", false, function(state)
	State.ChestESP = state
end)
newToggle(visualPage, "Fruit ESP", false, function(state)
	State.FruitESP = state
end)
newButton(visualPage, "Clear ESP", function()
	clearHighlights(espPlayers)
	clearHighlights(espChests)
	clearHighlights(espFruits)
	notify("ESP", "All highlights cleared.", Theme.Accent)
end)

newSection(teleportPage, "MOVEMENT")
newButton(teleportPage, "Teleport To Cursor", function()
	teleportToCursor()
end)
local playerNameBox = newTextBox(teleportPage, "Player name", "")
newButton(teleportPage, "Teleport To Player", function()
	teleportToPlayer(playerNameBox.Text)
end)
newButton(teleportPage, "Teleport To Random Player", function()
	teleportToRandomPlayer()
end)

newSection(teleportPage, "SERVER")
newButton(teleportPage, "Server Hop", function()
	serverHop()
end)
newButton(teleportPage, "Rejoin Server", function()
	rejoinserver()
end)
newButton(teleportPage, "Copy Job ID", function()
	copyJobId()
end)

newSection(miscPage, "UTILITY")
newToggle(miscPage, "Anti AFK", true, function(state)
	State.AntiAFK = state
end)
newButton(miscPage, "FPS Boost", function()
	fpsBoost()
end)
newButton(miscPage, "Reset Character", function()
	local humanoid = getHumanoid()
	if humanoid then
		humanoid.Health = 0
	end
end)
newButton(miscPage, "Destroy Hub", function()
	if _G.MIDNIGHT_HUB_DESTROY then
		_G.MIDNIGHT_HUB_DESTROY()
	end
end)

newSection(settingsPage, "MENU")
local keyValueLabel = newLabel(settingsPage, "Menu key: " .. State.MenuKey.Name)
keyValueLabel.TextColor3 = Theme.Text
newButton(settingsPage, "Change Menu Key", function()
	listeningForKey = true
	keyValueLabel.Text = "Press a key..."
end)
newToggle(settingsPage, "Notifications", true, function(state)
	State.Notifications = state
end)

newSection(settingsPage, "ABOUT")
newLabel(settingsPage, "Midnight Hub v" .. VERSION .. " for Blox Fruits.")
newLabel(settingsPage, "Free and keyless. RightShift toggles the menu.")
newLabel(settingsPage, "Auto farm uses the First Sea quest table. If a quest position is off after a game update, use Farm > Teleport To Current Quest once and report it.")

UserInputService.InputBegan:Connect(function(input, processed)
	if destroyed or processed then
		return
	end
	if listeningForKey and input.UserInputType == Enum.UserInputType.Keyboard then
		State.MenuKey = input.KeyCode
		listeningForKey = false
		keyValueLabel.Text = "Menu key: " .. input.KeyCode.Name
		return
	end
	if input.KeyCode == State.MenuKey then
		setWindowVisible(not window.Visible)
	end
end)

LocalPlayer.Idled:Connect(function()
	if destroyed or not State.AntiAFK then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button2Down(Vector2.new(0, 0))
		task.wait(1)
		VirtualUser:Button2Up(Vector2.new(0, 0))
	end)
end)

task.spawn(function()
	while not destroyed do
		task.wait(State.AttackDelay)
		if State.KillAura and isAlive() then
			local folder = Workspace:FindFirstChild("Enemies")
			local root = getRoot()
			if folder and root then
				local found = false
				for _, model in ipairs(folder:GetChildren()) do
					local humanoid = model:FindFirstChildOfClass("Humanoid")
					local hrp = model:FindFirstChild("HumanoidRootPart")
					if humanoid and hrp and humanoid.Health > 0 and (hrp.Position - root.Position).Magnitude <= State.AuraRange then
						found = true
						break
					end
				end
				if found then
					attack()
				end
			end
		end
	end
end)

task.spawn(function()
	local currentQuest = nil
	local lastAttempt = 0
	local lastQuestStart = 0
	while not destroyed do
		task.wait(0.2)
		if State.AutoFarm and isAlive() and getLevel() > 0 then
			local quest = getQuest()
			if quest then
				local key = quest.quest .. ":" .. tostring(quest.num)
				local now = os.clock()
				if State.AutoQuest and (currentQuest ~= key or now - lastQuestStart > 30) and now - lastAttempt > 2 then
					lastAttempt = now
					lastQuestStart = now
					teleportTo(findQuestGiver(quest))
					task.wait(0.25)
					invoke("StartQuest", quest.quest, quest.num)
					currentQuest = key
				end
				if not farmStatusLabel.Parent then
					break
				end
				farmStatusLabel.Text = "Farming: " .. quest.name .. "  |  " .. quest.quest .. " #" .. tostring(quest.num)
				local enemy = findNearestEnemy(quest.mobs, State.FarmRange)
				if enemy then
					tpToEnemy(enemy)
					if State.AutoAttack then
						attack()
					end
				elseif os.clock() - lastAttempt > 3 then
					lastAttempt = os.clock()
					teleportTo(findQuestGiver(quest) + Vector3.new(0, 0, 12))
				end
			end
		elseif farmStatusLabel.Parent and farmStatusLabel.Text ~= "Farming: off" then
			farmStatusLabel.Text = "Farming: off"
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(1)
		if State.AutoHaki and isAlive() then
			local character = LocalPlayer.Character
			if character and not character:FindFirstChild("Buso") then
				invoke("Buso")
			end
		end
		if State.AutoKen and isAlive() then
			local character = LocalPlayer.Character
			if character and not character:FindFirstChild("Ken") then
				invoke("Ken")
			end
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(0.4)
		if State.AutoStats then
			invoke("AddPoint", State.StatMode, 1)
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(0.8)
		if State.AutoChest and isAlive() then
			local chests = findChests()
			local chest = chests[1]
			if chest then
				local position = objectPosition(chest)
				if position then
					teleportTo(position)
					local prompt = chest:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt and fireproximityprompt then
						pcall(fireproximityprompt, prompt)
					end
				end
			end
		end
	end
end)

task.spawn(function()
	local seen = setmetatable({}, { __mode = "k" })
	while not destroyed do
		task.wait(1.5)
		if State.FruitSniper then
			for _, fruit in ipairs(findFruits()) do
				if not seen[fruit] then
					seen[fruit] = true
					notify("FRUIT FOUND", fruit.Name, Theme.Green)
					fruitFoundLabel.Text = "Found: " .. fruit.Name
					if State.FruitTeleport then
						local handle = fruit:FindFirstChild("Handle")
						if handle then
							teleportTo(handle.Position)
						end
					end
				end
			end
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(1.5)
		if State.PlayerESP then
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					syncHighlight(espPlayers, player.Character, true, Theme.Accent)
				end
			end
		else
			clearHighlights(espPlayers)
		end
		if State.ChestESP then
			for _, chest in ipairs(findChests()) do
				syncHighlight(espChests, chest, true, Color3.fromRGB(250, 204, 21))
			end
		else
			clearHighlights(espChests)
		end
		if State.FruitESP then
			for _, fruit in ipairs(findFruits()) do
				syncHighlight(espFruits, fruit, true, Theme.Green)
			end
		else
			clearHighlights(espFruits)
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(0.4)
		if State.AutoBoss and isAlive() then
			local boss = findBoss(State.BossName)
			if boss then
				tpToEnemy(boss)
				if State.AutoAttack then
					attack()
				end
			end
		end
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(5)
		if State.AutoRaidChip and CurrentSea > 1 and not hasRaidChip() then
			buyRaidChip(true)
		end
	end
end)

local frameCounter = 0
local currentFps = 0
RunService.RenderStepped:Connect(function()
	frameCounter = frameCounter + 1
end)

task.spawn(function()
	while not destroyed do
		task.wait(1)
		currentFps = frameCounter
		frameCounter = 0
	end
end)

task.spawn(function()
	while not destroyed do
		task.wait(1)
		if statusLabel.Parent then
			local level = getLevel()
			local beli = getBeli()
			local ping = 0
			pcall(function()
				ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
			end)
			statusLabel.Text = (SupportedGame and "" or "PREVIEW   |   ") .. SeaText .. "   |   Lv " .. tostring(level) .. "   |   " .. formatNumber(beli) .. "   |   " .. tostring(currentFps) .. " FPS   |   " .. tostring(ping) .. " ms"
		else
			break
		end
	end
end)

local camera = Workspace.CurrentCamera
local function updateScale()
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local scale = math.min(viewport.X / 720, viewport.Y / 580)
	uiScale.Scale = clamp(scale, 0.65, 1)
end
updateScale()

if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

_G.MIDNIGHT_HUB_DESTROY = function()
	if destroyed then
		return
	end
	destroyed = true
	clearHighlights(espPlayers)
	clearHighlights(espChests)
	clearHighlights(espFruits)
	pcall(function()
		screenGui:Destroy()
	end)
end

if SupportedGame then
	notify("MIDNIGHT HUB", "Loaded v" .. VERSION .. " for Blox Fruits.", Theme.Accent)
else
	notify("MIDNIGHT HUB", "Preview mode - join Blox Fruits for features.", Theme.Red)
end
warn("[Midnight Hub] GUI ready v" .. VERSION .. " | place " .. tostring(game.PlaceId))
