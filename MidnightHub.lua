--[[
	MIDNIGHT HUB - Blox Fruits
	Version: 1.0.0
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
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local VERSION = "1.0.0"

local ALLOWED_PLACES = { [2753915549] = true, [4442272183] = true, [7449423635] = true }
if not ALLOWED_PLACES[game.PlaceId] then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Midnight Hub",
			Text = "This hub only works in Blox Fruits.",
			Duration = 6,
		})
	end)
	return
end

local Theme = {
	Background = Color3.fromRGB(11, 9, 17),
	Panel = Color3.fromRGB(19, 16, 27),
	PanelLight = Color3.fromRGB(28, 23, 39),
	Stroke = Color3.fromRGB(48, 41, 64),
	Accent = Color3.fromRGB(146, 96, 255),
	AccentDark = Color3.fromRGB(82, 51, 148),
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
if not parentOk then
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local uiScale = Instance.new("UIScale")
uiScale.Parent = screenGui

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
window.Size = UDim2.fromOffset(584, 404)
window.Position = UDim2.new(0.5, -292, 0.5, -202)
window.BackgroundColor3 = Theme.Background
window.BorderSizePixel = 0
window.Active = true
window.Parent = screenGui
corner(window, 12)
stroke(window, Theme.Stroke, 1, 0)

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
logoDot.Size = UDim2.fromOffset(10, 10)
logoDot.Position = UDim2.fromOffset(18, 16)
logoDot.BackgroundColor3 = Theme.Accent
logoDot.BorderSizePixel = 0
logoDot.Parent = header
corner(logoDot, 5)

local titleLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(34, 10),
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
	Position = UDim2.fromOffset(35, 29),
	Size = UDim2.fromOffset(260, 14),
	Font = FONT,
	TextSize = 11,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "BLOX FRUITS  |  v" .. VERSION,
})
subtitleLabel.Parent = header

local playerLabel = newInstance("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -250, 0, 18),
	Size = UDim2.fromOffset(140, 18),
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
sidebar.Size = UDim2.new(0, 140, 1, -80)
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
content.Size = UDim2.new(1, -156, 1, -80)
content.Position = UDim2.fromOffset(152, 54)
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

local QUESTS = {
	{ min = 1, max = 9, name = "Bandit", quest = "BanditQuest1", num = 1, giver = Vector3.new(1059, 16, 1547), mobs = { "Bandit" } },
	{ min = 10, max = 14, name = "Monkey", quest = "JungleQuest", num = 1, giver = Vector3.new(-1598, 37, 153), mobs = { "Monkey" } },
	{ min = 15, max = 29, name = "Gorilla", quest = "JungleQuest", num = 2, giver = Vector3.new(-1598, 37, 153), mobs = { "Gorilla" } },
	{ min = 30, max = 39, name = "Pirate", quest = "BuggyQuest1", num = 1, giver = Vector3.new(-1140, 20, 3830), mobs = { "Pirate" } },
	{ min = 40, max = 59, name = "Brute", quest = "BuggyQuest1", num = 2, giver = Vector3.new(-1140, 20, 3830), mobs = { "Brute" } },
	{ min = 60, max = 74, name = "Desert Bandit", quest = "DesertQuest", num = 1, giver = Vector3.new(897, 16, 4343), mobs = { "Desert Bandit" } },
	{ min = 75, max = 89, name = "Desert Officer", quest = "DesertQuest", num = 2, giver = Vector3.new(897, 16, 4343), mobs = { "Desert Officer" } },
	{ min = 90, max = 99, name = "Snow Bandit", quest = "SnowQuest", num = 1, giver = Vector3.new(1284, 97, -1436), mobs = { "Snow Bandit" } },
	{ min = 100, max = 119, name = "Snowman", quest = "SnowQuest", num = 2, giver = Vector3.new(1284, 97, -1436), mobs = { "Snowman" } },
	{ min = 120, max = 149, name = "Chief Petty Officer", quest = "MarineQuest2", num = 1, giver = Vector3.new(-4510, 20, 4250), mobs = { "Chief Petty Officer" } },
	{ min = 150, max = 224, name = "Sky Bandit", quest = "SkyQuest", num = 1, giver = Vector3.new(-4850, 718, -2620), mobs = { "Sky Bandit" } },
	{ min = 225, max = 274, name = "Toga Warrior", quest = "ColosseumQuest", num = 1, giver = Vector3.new(-1450, 28, -2720), mobs = { "Toga Warrior" } },
	{ min = 275, max = 299, name = "Gladiator", quest = "ColosseumQuest", num = 2, giver = Vector3.new(-1450, 28, -2720), mobs = { "Gladiator" } },
	{ min = 300, max = 329, name = "Military Soldier", quest = "MagmaQuest", num = 1, giver = Vector3.new(5000, 28, 4100), mobs = { "Military Soldier" } },
	{ min = 330, max = 449, name = "Military Spy", quest = "MagmaQuest", num = 2, giver = Vector3.new(5000, 28, 4100), mobs = { "Military Spy" } },
	{ min = 450, max = 474, name = "God's Guard", quest = "SkyExp1Quest", num = 1, giver = Vector3.new(-7850, 5540, -1660), mobs = { "God's Guard" } },
	{ min = 475, max = 624, name = "Shanda", quest = "SkyExp1Quest", num = 2, giver = Vector3.new(-7850, 5540, -1660), mobs = { "Shanda" } },
	{ min = 625, max = 699, name = "Galley Pirate", quest = "FountainQuest", num = 1, giver = Vector3.new(5500, 315, -310), mobs = { "Galley Pirate" } },
	{ min = 700, max = 9999, name = "Raider", quest = "FountainQuest", num = 2, giver = Vector3.new(5500, 315, -310), mobs = { "Raider" } },
}

local function getQuest()
	local level = getLevel()
	for _, entry in ipairs(QUESTS) do
		if level >= entry.min and level <= entry.max then
			return entry
		end
	end
	return nil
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

local combatPage = addTab("Combat", "Melee, haki and stat automation.")
local farmPage = addTab("Farm", "Level farming, quests and chests.")
local fruitPage = addTab("Fruits", "Fruit sniper and pickup tools.")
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
		teleportTo(quest.giver)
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
					teleportTo(quest.giver)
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
					teleportTo(quest.giver + Vector3.new(0, 0, 12))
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
		task.wait(1)
		if statusLabel.Parent then
			local level = getLevel()
			local beli = getBeli()
			local ping = 0
			pcall(function()
				ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
			end)
			statusLabel.Text = "Level " .. tostring(level) .. "   |   Beli " .. formatNumber(beli) .. "   |   " .. tostring(ping) .. " ms"
		else
			break
		end
	end
end)

local camera = Workspace.CurrentCamera
local function updateScale()
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local scale = math.min(viewport.X / 660, viewport.Y / 500)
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

notify("MIDNIGHT HUB", "Loaded v" .. VERSION .. " for Blox Fruits.", Theme.Accent)
