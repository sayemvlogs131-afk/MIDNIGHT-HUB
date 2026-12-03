--[[
	MIDNIGHT HUB - Blox Fruits
	Version: 1.2.1
	Seas: First, Second and Third (auto detected)
	Load: loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/MidnightHub.lua"))()
	Alternate: loadstring(game:HttpGet("https://raw.githubusercontent.com/sayemvlogs131-afk/MIDNIGHT-HUB/refs/heads/main/MidnightHub.lua"))()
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
local VERSION = "1.2.1"

--====================================================================
-- THEME
--====================================================================

local Theme = {
	Background = Color3.fromRGB(10, 9, 15),
	Header = Color3.fromRGB(20, 17, 30),
	HeaderAlt = Color3.fromRGB(15, 13, 23),
	Sidebar = Color3.fromRGB(13, 12, 20),
	Card = Color3.fromRGB(23, 20, 34),
	CardAlt = Color3.fromRGB(29, 25, 42),
	Stroke = Color3.fromRGB(52, 46, 74),
	StrokeSoft = Color3.fromRGB(40, 35, 58),
	Accent = Color3.fromRGB(150, 102, 255),
	Accent2 = Color3.fromRGB(56, 200, 248),
	AccentDark = Color3.fromRGB(70, 44, 132),
	Text = Color3.fromRGB(238, 234, 250),
	Muted = Color3.fromRGB(146, 138, 170),
	Dim = Color3.fromRGB(104, 98, 126),
	Green = Color3.fromRGB(88, 226, 144),
	Red = Color3.fromRGB(250, 112, 120),
	Yellow = Color3.fromRGB(250, 204, 92),
}

local FONT = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

--====================================================================
-- STATE
--====================================================================

local State = {
	AutoFarm = false,
	AutoQuest = true,
	AutoAttack = true,
	KillAura = false,
	AuraRange = 30,
	AttackDelay = 0.15,
	FarmRange = 600,
	AutoHaki = false,
	AutoKen = false,
	AutoStats = false,
	StatMode = "Melee",
	AutoChest = false,
	FruitSniper = false,
	FruitTeleport = false,
	AutoBoss = false,
	BossName = "",
	RaidChip = "Flame",
	AutoRaidChip = false,
	PlayerESP = false,
	MobESP = false,
	ChestESP = false,
	FruitESP = false,
	AntiAFK = true,
	WalkSpeed = 16,
	JumpPower = 50,
	MenuKey = Enum.KeyCode.RightShift,
	Notifications = true,
	QuestMode = "Auto",
	Weapon = "Auto",
}

local destroyed = false
local listeningForKey = false

--====================================================================
-- HELPERS
--====================================================================

local function clamp(value, low, high)
	if value < low then
		return low
	elseif value > high then
		return high
	end
	return value
end

local function create(class, props)
	local object = Instance.new(class)
	for key, value in pairs(props or {}) do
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

local function gradient(parent, colorA, colorB, rotation)
	local item = Instance.new("UIGradient")
	item.Color = ColorSequence.new(colorA, colorB)
	item.Rotation = rotation or 0
	item.Parent = parent
	return item
end

local function padding(parent, top, bottom, left, right)
	local item = Instance.new("UIPadding")
	item.PaddingTop = UDim.new(0, top or 0)
	item.PaddingBottom = UDim.new(0, bottom or 0)
	item.PaddingLeft = UDim.new(0, left or 0)
	item.PaddingRight = UDim.new(0, right or 0)
	item.Parent = parent
	return item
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

local function normalize(text)
	text = string.lower(tostring(text or ""))
	text = string.gsub(text, "[%s%p]", "")
	return text
end

--====================================================================
-- GAME / SEA DETECTION
--====================================================================

local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local CommF = RemotesFolder and (RemotesFolder:FindFirstChild("CommF_") or RemotesFolder:FindFirstChild("CommF"))
local CommE = RemotesFolder and (RemotesFolder:FindFirstChild("CommE") or RemotesFolder:FindFirstChild("CommE_"))

local function isBloxFruits()
	if RemotesFolder and (RemotesFolder:FindFirstChild("CommF_") or RemotesFolder:FindFirstChild("CommF")) then
		return true
	end
	local quests = ReplicatedStorage:FindFirstChild("Quests")
	return quests ~= nil
end

local SupportedGame = isBloxFruits()

local SEA_BY_PLACE = {
	[2753915549] = 1,
	[4442272183] = 2,
	[7449423635] = 3,
}

local SEA_SIGNATURE = {
	[1] = { "BanditCamp", "Jungle", "PirateVillage", "Desert", "FrozenVillage", "MarineFortress", "Skylands", "Prison", "Colosseum", "MagmaVillage", "FountainCity", "UnderwaterCity" },
	[2] = { "KingdomofRose", "GreenZone", "Graveyard", "SnowMountain", "IceCastle", "HotandCold", "CursedShip", "FrostIsland", "ForgottenIsland" },
	[3] = { "PortTown", "HydraIsland", "FloatingTurtle", "GreatTree", "CastleontheSea", "DeepForest", "HauntedCastle", "TikiOutpost", "SubmergedIsland", "ChocolateIsland", "PeanutIsland", "IceCreamIsland", "CakeIsland", "CandyIsland" },
}

local function getData()
	return LocalPlayer:FindFirstChild("Data")
end

local function getValue(name, default)
	local data = getData()
	local item = data and data:FindFirstChild(name)
	return item and item.Value or default
end

local function detectSea()
	local score = { [1] = 0, [2] = 0, [3] = 0 }
	local map = Workspace:FindFirstChild("Map")
	if map then
		for _, child in ipairs(map:GetChildren()) do
			local name = normalize(child.Name)
			for sea, signatures in pairs(SEA_SIGNATURE) do
				for _, signature in ipairs(signatures) do
					if string.find(name, normalize(signature), 1, true) then
						score[sea] = score[sea] + 2
						break
					end
				end
			end
		end
	end
	local spawnPoint = normalize(getValue("LastSpawnPoint", "")) .. normalize(getValue("SpawnPoint", ""))
	if #spawnPoint > 0 then
		for sea, signatures in pairs(SEA_SIGNATURE) do
			for _, signature in ipairs(signatures) do
				if string.find(spawnPoint, normalize(signature), 1, true) then
					score[sea] = score[sea] + 3
					break
				end
			end
		end
	end
	local bestSea, bestScore = 0, 0
	for sea = 1, 3 do
		if score[sea] > bestScore then
			bestSea, bestScore = sea, score[sea]
		end
	end
	if bestSea > 0 then
		return bestSea, "map"
	end
	local level = getValue("Level", 0)
	if level >= 1500 then
		return 3, "level"
	elseif level >= 700 then
		return 2, "level"
	elseif level > 0 then
		return 1, "level"
	end
	return SEA_BY_PLACE[game.PlaceId] or 1, "place"
end

local CurrentSea, SeaSource = detectSea()
local SeaText = "SEA " .. tostring(CurrentSea)

--====================================================================
-- QUEST DATA (read from the game itself)
--====================================================================

local QuestIndex = {}

local function loadQuests()
	QuestIndex = {}
	local module = ReplicatedStorage:FindFirstChild("Quests")
	if not module then
		return 0
	end
	local ok, data = pcall(require, module)
	if not ok or type(data) ~= "table" then
		return 0
	end
	for line, entries in pairs(data) do
		if type(entries) == "table" then
			for index, entry in ipairs(entries) do
				if type(entry) == "table" and entry.LevelReq and entry.Name then
					local mob = entry.Name
					local count = 0
					if type(entry.Task) == "table" then
						for name, amount in pairs(entry.Task) do
							mob = name
							count = amount
							break
						end
					end
					QuestIndex[#QuestIndex + 1] = {
						line = line,
						index = index,
						level = entry.LevelReq,
						mob = mob,
						count = count,
						key = line .. ":" .. tostring(index),
					}
				end
			end
		end
	end
	table.sort(QuestIndex, function(a, b)
		if a.level == b.level then
			return a.key < b.key
		end
		return a.level < b.level
	end)
	return #QuestIndex
end

loadQuests()

local QUEST_LINES = {}
local function refreshQuestLines()
	QUEST_LINES = { "Auto" }
	local seen = {}
	for _, entry in ipairs(QuestIndex) do
		if not seen[entry.line] then
			seen[entry.line] = true
			QUEST_LINES[#QUEST_LINES + 1] = entry.line
		end
	end
	table.sort(QUEST_LINES, function(a, b)
		if a == "Auto" then
			return true
		elseif b == "Auto" then
			return false
		end
		return a < b
	end)
end
refreshQuestLines()

--====================================================================
-- ISLAND DATA (live map pivots, static fallback)
--====================================================================

local ISLANDS = {
	[1] = {
		{ "Bandit Camp", { "Bandit Camp" }, Vector3.new(1059, 16, 1550) },
		{ "Jungle", { "Jungle" }, Vector3.new(-1598, 36, 153) },
		{ "Pirate Village", { "Pirate Village" }, Vector3.new(-1141, 4, 3831) },
		{ "Desert", { "Desert" }, Vector3.new(894, 5, 4392) },
		{ "Frozen Village", { "Frozen Village" }, Vector3.new(1389, 88, -1299) },
		{ "Marine Fortress", { "Marine Fortress" }, Vector3.new(-5039, 27, 4324) },
		{ "Skylands", { "Skylands" }, Vector3.new(-4839, 716, -2619) },
		{ "Upper Sky", { "Upper Sky" }, Vector3.new(-7894, 5547, -380) },
		{ "Prison", { "Prison", "Impel" }, Vector3.new(5308, 2, 475) },
		{ "Colosseum", { "Colosseum" }, Vector3.new(-1580, 6, -2986) },
		{ "Magma Village", { "Magma Village" }, Vector3.new(-5313, 11, 8515) },
		{ "Underwater City", { "Underwater City" }, Vector3.new(61122, 18, 1569) },
		{ "Fountain City", { "Fountain City" }, Vector3.new(5259, 37, 4050) },
		{ "Raid Room", { "Raid Map" }, Vector3.new(-6438, 251, -4499) },
	},
	[2] = {
		{ "Kingdom of Rose", { "Kingdom of Rose", "Dressrosa" }, Vector3.new(-429, 72, 1836) },
		{ "Green Zone", { "Green Zone", "GreenZone" }, Vector3.new(-2440, 72, -3216) },
		{ "Graveyard", { "Graveyard" }, Vector3.new(-5490, 60, -1200) },
		{ "Snow Mountain", { "Snow Mountain" }, Vector3.new(609, 400, -5372) },
		{ "Ice Castle", { "Ice Castle" }, Vector3.new(-6064, 15, -4902) },
		{ "Hot and Cold", { "Hot and Cold" }, Vector3.new(-5428, 15, -5299) },
		{ "Cursed Ship", { "Cursed Ship" }, Vector3.new(1037, 125, 32911) },
		{ "Frost Island", { "Frost Island" }, Vector3.new(5667, 26, -6486) },
		{ "Forgotten Island", { "Forgotten Island" }, Vector3.new(-3054, 235, -10142) },
		{ "Raid Room", { "Raid Map" }, Vector3.new(-6438, 251, -4499) },
	},
	[3] = {
		{ "Port Town", { "Port Town", "PortTown" }, Vector3.new(-290, 43, 5581) },
		{ "Hydra Island", { "Hydra Island", "HydraIsland" }, Vector3.new(5832, 51, -1101) },
		{ "Floating Turtle", { "Floating Turtle", "FloatingTurtle" }, Vector3.new(5446, 601, 749) },
		{ "Castle on the Sea", { "Castle on the Sea", "CastleOnTheSea" }, Vector3.new(2180, 27, -6741) },
		{ "Deep Forest", { "Deep Forest", "DeepForest" }, Vector3.new(-13234, 331, -7625) },
		{ "Haunted Castle", { "Haunted Castle", "HauntedCastle" }, Vector3.new(-9479, 141, 5566) },
		{ "Peanut Island", { "Peanut Island", "PeanutIsland" }, Vector3.new(-2241, 62, -10320) },
		{ "Ice Cream Island", { "Ice Cream Island", "IceCreamIsland" }, Vector3.new(-749, 248, -11054) },
		{ "Cake Island", { "Cake Island", "CakeIsland" }, Vector3.new(-2022, 36, -12030) },
		{ "Choc Island", { "Choc Island", "ChocolateIsland", "ChocIsland" }, Vector3.new(33, 94, -12824) },
		{ "Candy Island", { "Candy Island", "CandyIsland" }, Vector3.new(-1149, 13, -14445) },
		{ "Tiki Outpost", { "TikiOutpost", "Tiki Outpost" }, Vector3.new(-16683, 190, 524) },
		{ "Submerged Island", { "Submerged Island", "SubmergedIsland" }, Vector3.new(10214, -1734, 9940) },
		{ "Great Tree", { "Great Tree", "GreatTree" }, nil },
		{ "Raid Room", { "Raid Map" }, Vector3.new(-5004, 326, -2896) },
	},
}

local function findMapModel(aliases)
	local map = Workspace:FindFirstChild("Map")
	if not map then
		return nil
	end
	for _, alias in ipairs(aliases) do
		local wanted = normalize(alias)
		for _, child in ipairs(map:GetChildren()) do
			local name = normalize(child.Name)
			if name == wanted or string.find(name, wanted, 1, true) then
				return child
			end
		end
	end
	return nil
end

local function resolveIsland(entry)
	local model = findMapModel(entry[2])
	if model then
		local ok, pivot = pcall(function()
			return model:GetPivot().Position
		end)
		if ok and pivot then
			return pivot, true
		end
	end
	return entry[3], false
end

-- quest line -> island label used for travel when no mob is loaded
local QUEST_ISLAND = {
	BanditQuest1 = "Bandit Camp",
	JungleQuest = "Jungle",
	BuggyQuest1 = "Pirate Village",
	DesertQuest = "Desert",
	SnowQuest = "Frozen Village",
	MarineQuest = "Marine Fortress",
	MarineQuest2 = "Marine Fortress",
	SkyQuest = "Skylands",
	SkyExp1Quest = "Upper Sky",
	SkyExp2Quest = "Upper Sky",
	PrisonerQuest = "Prison",
	ImpelQuest = "Prison",
	ColosseumQuest = "Colosseum",
	MagmaQuest = "Magma Village",
	FishmanQuest = "Underwater City",
	FountainQuest = "Fountain City",
	Area1Quest = "Kingdom of Rose",
	Area2Quest = "Kingdom of Rose",
	MarineQuest3 = "Green Zone",
	ZombieQuest = "Graveyard",
	SnowMountainQuest = "Snow Mountain",
	IceSideQuest = "Ice Castle",
	FireSideQuest = "Hot and Cold",
	ShipQuest1 = "Cursed Ship",
	ShipQuest2 = "Cursed Ship",
	FrostQuest = "Frost Island",
	ForgottenQuest = "Forgotten Island",
	PiratePortQuest = "Port Town",
	DragonCrewQuest = "Hydra Island",
	DeepForestIsland = "Deep Forest",
	DeepForestIsland2 = "Deep Forest",
	DeepForestIsland3 = "Deep Forest",
	MarineTreeIsland = "Castle on the Sea",
	HauntedQuest1 = "Haunted Castle",
	HauntedQuest2 = "Haunted Castle",
	NutsIslandQuest = "Peanut Island",
	IceCreamIslandQuest = "Ice Cream Island",
	CakeQuest1 = "Cake Island",
	CakeQuest2 = "Cake Island",
	ChocQuest1 = "Choc Island",
	ChocQuest2 = "Choc Island",
	CandyQuest1 = "Candy Island",
	TikiQuest1 = "Tiki Outpost",
	TikiQuest2 = "Tiki Outpost",
	TikiQuest3 = "Tiki Outpost",
	SubmergedQuest1 = "Submerged Island",
	SubmergedQuest2 = "Submerged Island",
	SubmergedQuest3 = "Submerged Island",
}

local function islandByLabel(label)
	for _, entry in ipairs(ISLANDS[CurrentSea] or {}) do
		if entry[1] == label then
			return entry
		end
	end
	return nil
end

--====================================================================
-- CHARACTER / REMOTES
--====================================================================

local function getCharacter()
	return LocalPlayer.Character
end

local function getRoot()
	local character = getCharacter()
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
	local character = getCharacter()
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function isAlive()
	local humanoid = getHumanoid()
	return humanoid ~= nil and humanoid.Health > 0
end

local function invoke(...)
	if not CommF then
		return nil
	end
	local ok, result = pcall(function(...)
		return CommF:InvokeServer(...)
	end, ...)
	if ok then
		return result
	end
	return nil
end

local function fireCommE(...)
	if not CommE then
		return
	end
	pcall(function(...)
		CommE:FireServer(...)
	end, ...)
end

local function teleportTo(position, height)
	if not position then
		return false
	end
	local root = getRoot()
	if not root then
		return false
	end
	local offset = height or 3
	pcall(function()
		root.CFrame = CFrame.new(position + Vector3.new(0, offset, 0))
		root.AssemblyLinearVelocity = Vector3.zero
	end)
	return true
end

local function teleportToIsland(entry, silent)
	local position, live = resolveIsland(entry)
	if not position then
		if not silent then
			notify("ISLANDS", entry[1] .. " is not loaded yet. Walk closer once.", Theme.Red)
		end
		return false
	end
	teleportTo(position, 6)
	if not silent then
		notify("ISLANDS", "Teleported to " .. entry[1] .. (live and " (live)." or "."), Theme.Accent)
	end
	return true
end

--====================================================================
-- MOBS / COMBAT
--====================================================================

local function enemiesFolder()
	return Workspace:FindFirstChild("Enemies")
end

local function mobMatches(model, wanted)
	local name = string.lower(model.Name)
	local target = string.lower(wanted)
	return name == target or string.sub(name, 1, #target) == target
end

local function findMob(wanted, maxDistance)
	local folder = enemiesFolder()
	local root = getRoot()
	if not folder or not root then
		return nil
	end
	local best, bestDistance = nil, maxDistance or math.huge
	for _, model in ipairs(folder:GetChildren()) do
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local hrp = model:FindFirstChild("HumanoidRootPart")
		if humanoid and hrp and humanoid.Health > 0 and mobMatches(model, wanted) then
			local distance = (hrp.Position - root.Position).Magnitude
			if distance < bestDistance then
				best, bestDistance = model, distance
			end
		end
	end
	return best, bestDistance
end

local WEAPON_PRIORITY = {
	"godhuman", "sanguine art", "superhuman", "dragon talon", "death step", "sharkman karate",
	"electric claw", "fishman karate", "dragon breath", "saber", "dark blade", "cutlass",
	"trident", "katana", "musket", "serpent bow", "dragonstorm", "sword",
}

local function getBackpackTools()
	local list = {}
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				list[#list + 1] = item.Name
			end
		end
	end
	table.sort(list)
	return list
end

local function scoreTool(name)
	local lower = string.lower(name)
	if lower == "tool" or string.find(lower, "mask", 1, true) or string.find(lower, "cape", 1, true) then
		return -1
	end
	for index, keyword in ipairs(WEAPON_PRIORITY) do
		if string.find(lower, keyword, 1, true) then
			return 100 - index
		end
	end
	return 5
end

local function equipTool()
	local character = getCharacter()
	if not character then
		return nil
	end
	local equipped = character:FindFirstChildOfClass("Tool")
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return equipped
	end
	if State.Weapon ~= "Auto" and backpack then
		local chosen = backpack:FindFirstChild(State.Weapon)
		if chosen and chosen:IsA("Tool") then
			if equipped ~= chosen then
				pcall(function()
					humanoid:EquipTool(chosen)
				end)
			end
			return chosen
		end
	end
	if equipped and scoreTool(equipped.Name) >= 0 then
		return equipped
	end
	if not backpack then
		return equipped
	end
	local best, bestScore = nil, -1
	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") then
			local score = scoreTool(item.Name)
			if score > bestScore then
				best, bestScore = item, score
			end
		end
	end
	if best and bestScore >= 0 then
		if equipped ~= best then
			pcall(function()
				humanoid:EquipTool(best)
			end)
		end
		return best
	end
	return equipped
end

local lastAttack = 0
local function attack()
	if os.clock() - lastAttack < 0.05 then
		return
	end
	lastAttack = os.clock()
	local tool = equipTool()
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(0, 0))
		VirtualUser:Button1Up(Vector2.new(0, 0))
	end)
end

local function closeToMob(model)
	local hrp = model and model:FindFirstChild("HumanoidRootPart")
	local root = getRoot()
	if not hrp or not root then
		return
	end
	if (hrp.Position - root.Position).Magnitude > 12 then
		teleportTo(hrp.Position, 2)
	end
end

--====================================================================
-- QUEST SELECTION
--====================================================================

local function questForLevel()
	local level = getValue("Level", 0)
	local best = nil
	if State.QuestMode ~= "Auto" then
		for _, entry in ipairs(QuestIndex) do
			if entry.line == State.QuestMode then
				if entry.level <= level or not best then
					best = entry
				end
			end
		end
		return best
	end
	for _, entry in ipairs(QuestIndex) do
		if entry.level <= level then
			best = entry
		end
	end
	return best or QuestIndex[1]
end

local function questLabel(entry)
	if not entry then
		return "no quest data"
	end
	return "Lv " .. tostring(entry.level) .. " " .. entry.mob .. " (" .. entry.line .. " #" .. tostring(entry.index) .. ")"
end

--====================================================================
-- GUI
--====================================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MidnightHub"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 99999

-- Parent the window, then check it really landed somewhere drawable. Some
-- executors hand out a hidden container that silently refuses children, which
-- is how a hub ends up running with no visible window.
local function attachGui()
	local candidates = {}
	pcall(function()
		if gethui then
			candidates[#candidates + 1] = gethui()
		end
	end)
	pcall(function()
		candidates[#candidates + 1] = LocalPlayer:WaitForChild("PlayerGui", 5)
	end)
	pcall(function()
		candidates[#candidates + 1] = game:GetService("CoreGui")
	end)
	for _, container in ipairs(candidates) do
		if container then
			pcall(function()
				screenGui.Parent = container
			end)
			if screenGui.Parent == container then
				return container
			end
		end
	end
	return nil
end

local guiContainer = attachGui()

task.spawn(function()
	for _ = 1, 20 do
		task.wait(0.5)
		if destroyed then
			return
		end
		if not screenGui.Parent then
			guiContainer = attachGui()
		end
	end
end)

-- notifications -------------------------------------------------------

local notificationHolder = create("Frame", {
	Name = "Notifications",
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(250, 320),
	Position = UDim2.new(1, -262, 0, 12),
	Parent = screenGui,
})
local notificationLayout = create("UIListLayout", {
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = notificationHolder,
})

local notificationOrder = 0
function notify(title, text, color)
	if not State.Notifications or destroyed then
		return
	end
	notificationOrder = notificationOrder + 1
	local card = create("Frame", {
		Size = UDim2.fromOffset(250, 46),
		Position = UDim2.fromOffset(30, 0),
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		LayoutOrder = notificationOrder,
		ClipsDescendants = true,
		Parent = notificationHolder,
	})
	corner(card, 9)
	stroke(card, color or Theme.Accent, 1, 0.35)

	local bar = create("Frame", {
		Size = UDim2.fromOffset(3, 30),
		Position = UDim2.fromOffset(0, 8),
		BackgroundColor3 = color or Theme.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})
	corner(bar, 2)

	local titleLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 7),
		Size = UDim2.new(1, -22, 0, 13),
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = color or Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(title),
		Parent = card,
	})
	local bodyLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 22),
		Size = UDim2.new(1, -22, 0, 15),
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = text,
		Parent = card,
	})

	TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(0, 0),
	}):Play()

	task.delay(4, function()
		if not card.Parent then
			return
		end
		TweenService:Create(card, TweenInfo.new(0.25), {
			Position = UDim2.fromOffset(30, 0),
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(titleLabel, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		TweenService:Create(bodyLabel, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		task.wait(0.28)
		card:Destroy()
	end)
end

-- window -------------------------------------------------------------

local window = create("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(660, 486),
	Position = UDim2.new(0.5, -330, 0.5, -243),
	BackgroundColor3 = Theme.Background,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
	Parent = screenGui,
})
corner(window, 14)
stroke(window, Theme.Stroke, 1, 0)
gradient(window, Color3.fromRGB(15, 13, 24), Color3.fromRGB(9, 8, 14), 90)

local uiScale = create("UIScale", { Parent = window })

local accentBar = create("Frame", {
	Name = "TopStrip",
	Size = UDim2.new(1, -28, 0, 2),
	Position = UDim2.fromOffset(14, 0),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = window,
})
corner(accentBar, 2)
gradient(accentBar, Theme.Accent, Theme.Accent2, 0)

-- header -------------------------------------------------------------

local header = create("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = Theme.Header,
	BorderSizePixel = 0,
	Active = true,
	Parent = window,
})
gradient(header, Color3.fromRGB(24, 20, 36), Color3.fromRGB(16, 14, 25), 90)

local headerLine = create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = Theme.StrokeSoft,
	BorderSizePixel = 0,
	Parent = header,
})

local logo = create("Frame", {
	Size = UDim2.fromOffset(32, 32),
	Position = UDim2.fromOffset(16, 14),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BorderSizePixel = 0,
	Parent = header,
})
corner(logo, 9)
gradient(logo, Theme.Accent, Theme.Accent2, 45)
create("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 17,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "M",
	Parent = logo,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(58, 13),
	Size = UDim2.fromOffset(220, 18),
	Font = FONT_BOLD,
	TextSize = 16,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "MIDNIGHT HUB",
	Parent = header,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(58, 32),
	Size = UDim2.fromOffset(190, 14),
	Font = FONT,
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "BLOX FRUITS  |  " .. SeaText .. "  |  v" .. VERSION,
	Parent = header,
})

local seaPill = create("Frame", {
	Size = UDim2.fromOffset(58, 20),
	Position = UDim2.fromOffset(262, 20),
	BackgroundColor3 = Theme.AccentDark,
	BorderSizePixel = 0,
	Parent = header,
})
corner(seaPill, 10)
gradient(seaPill, Color3.fromRGB(92, 58, 168), Color3.fromRGB(58, 44, 120), 0)
create("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 10,
	TextColor3 = Theme.Text,
	Text = "SEA " .. tostring(CurrentSea),
	Parent = seaPill,
})

local levelPill = create("Frame", {
	Size = UDim2.fromOffset(74, 20),
	Position = UDim2.fromOffset(328, 20),
	BackgroundColor3 = Theme.CardAlt,
	BorderSizePixel = 0,
	Parent = header,
})
corner(levelPill, 10)
stroke(levelPill, Theme.StrokeSoft, 1, 0.2)
local levelPillLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 10,
	TextColor3 = Theme.Muted,
	Text = "LV 0",
	Parent = levelPill,
})

local beliPill = create("Frame", {
	Size = UDim2.fromOffset(110, 20),
	Position = UDim2.fromOffset(410, 20),
	BackgroundColor3 = Theme.CardAlt,
	BorderSizePixel = 0,
	Parent = header,
})
corner(beliPill, 10)
stroke(beliPill, Theme.StrokeSoft, 1, 0.2)
local beliPillLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = FONT_BOLD,
	TextSize = 10,
	TextColor3 = Theme.Muted,
	Text = "0",
	Parent = beliPill,
})

local function headerButton(text, xOffset, callback)
	local button = create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, xOffset, 0, 17),
		BackgroundColor3 = Theme.CardAlt,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT_BOLD,
		TextSize = 13,
		TextColor3 = Theme.Muted,
		Text = text,
		Parent = header,
	})
	corner(button, 7)
	stroke(button, Theme.StrokeSoft, 1, 0.2)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Text }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = Theme.CardAlt, TextColor3 = Theme.Muted }):Play()
	end)
	button.MouseButton1Click:Connect(callback)
	return button
end

local floatButton = create("TextButton", {
	Name = "Reopen",
	Size = UDim2.fromOffset(44, 44),
	Position = UDim2.new(0, 16, 1, -60),
	BackgroundColor3 = Theme.Accent,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Font = FONT_BOLD,
	TextSize = 18,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "M",
	Visible = false,
	Parent = screenGui,
})
corner(floatButton, 22)
stroke(floatButton, Color3.fromRGB(255, 255, 255), 1, 0.8)

local function setWindowVisible(visible)
	window.Visible = visible
	floatButton.Visible = not visible
end

headerButton("X", -37, function()
	setWindowVisible(false)
end)
headerButton("-", -69, function()
	setWindowVisible(false)
end)

floatButton.MouseButton1Click:Connect(function()
	setWindowVisible(true)
end)

-- dragging -----------------------------------------------------------

local dragging, dragStart, dragOrigin = false, nil, nil

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		dragOrigin = window.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X, dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- sidebar ------------------------------------------------------------

local sidebar = create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, 158, 1, -90),
	Position = UDim2.fromOffset(0, 60),
	BackgroundTransparency = 1,
	Parent = window,
})
create("UIListLayout", {
	Padding = UDim.new(0, 3),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = sidebar,
})
padding(sidebar, 8, 8, 10, 8)

local tabMarker = create("Frame", {
	Name = "TabMarker",
	Size = UDim2.fromOffset(3, 18),
	Position = UDim2.fromOffset(4, 72),
	BackgroundColor3 = Theme.Accent,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = window,
})
corner(tabMarker, 2)
gradient(tabMarker, Theme.Accent, Theme.Accent2, 90)

local content = create("Frame", {
	Name = "Content",
	Size = UDim2.new(1, -176, 1, -90),
	Position = UDim2.fromOffset(166, 60),
	BackgroundTransparency = 1,
	Parent = window,
})

local pageTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 6),
	Size = UDim2.new(1, 0, 0, 20),
	Font = FONT_BOLD,
	TextSize = 15,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Farm",
	Parent = content,
})

local pageDescription = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 26),
	Size = UDim2.new(1, 0, 0, 14),
	Font = FONT,
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "",
	Parent = content,
})

-- status bar ---------------------------------------------------------

local statusBar = create("Frame", {
	Name = "StatusBar",
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.new(0, 0, 1, -30),
	BackgroundColor3 = Theme.HeaderAlt,
	BorderSizePixel = 0,
	Parent = window,
})
local statusLine = create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = Theme.StrokeSoft,
	BorderSizePixel = 0,
	Parent = statusBar,
})

local statusLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 7),
	Size = UDim2.new(1, -230, 0, 16),
	Font = FONT,
	TextSize = 10,
	TextColor3 = Theme.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Starting...",
	Parent = statusBar,
})

local statsLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -214, 0, 7),
	Size = UDim2.fromOffset(198, 16),
	Font = FONT,
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "",
	Parent = statusBar,
})

--====================================================================
-- WIDGETS
--====================================================================

local pages = {}
local tabButtons = {}
local pageDescriptions = {}
local activeTab = nil
local orderCounter = 0
local menuKeyLabel = nil

local function nextOrder()
	orderCounter = orderCounter + 1
	return orderCounter
end

local function showTab(name)
	if not pages[name] then
		return
	end
	if activeTab == name then
		return
	end
	activeTab = name
	for tabName, page in pairs(pages) do
		page.Visible = (tabName == name)
	end
	for tabName, button in pairs(tabButtons) do
		local selected = (tabName == name)
		button.BackgroundTransparency = selected and 0.15 or 1
		button.TextColor3 = selected and Theme.Text or Theme.Muted
		local bar = button:FindFirstChild("Marker")
		if bar then
			bar.Visible = selected
		end
	end
	local button = tabButtons[name]
	if button then
		local function moveMarker()
			local offset = button.AbsolutePosition.Y - window.AbsolutePosition.Y + 6
			if offset < 60 then
				offset = 60 + (button.LayoutOrder - 1) * 32 + 8
			end
			TweenService:Create(tabMarker, TweenInfo.new(0.16, Enum.EasingStyle.Quart), {
				Position = UDim2.fromOffset(4, offset),
			}):Play()
		end
		moveMarker()
		task.delay(0.2, moveMarker)
	end
	pageTitle.Text = name
	pageDescription.Text = pageDescriptions[name] or ""
end

local function addTab(name, description)
	local button = create("TextButton", {
		Name = name .. "Tab",
		Size = UDim2.new(1, 0, 0, 29),
		BackgroundColor3 = Theme.AccentDark,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "   " .. name,
		LayoutOrder = nextOrder(),
		Parent = sidebar,
	})
	corner(button, 7)
	stroke(button, Theme.StrokeSoft, 1, 0.4)
	local marker = create("Frame", {
		Name = "Marker",
		Size = UDim2.fromOffset(3, 15),
		Position = UDim2.fromOffset(0, 7),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Visible = false,
		Parent = button,
	})
	corner(marker, 2)
	button.MouseEnter:Connect(function()
		if activeTab ~= name then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0.75, TextColor3 = Theme.Text }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if activeTab ~= name then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 1, TextColor3 = Theme.Muted }):Play()
		end
	end)
	button.MouseButton1Click:Connect(function()
		showTab(name)
	end)
	tabButtons[name] = button
	pageDescriptions[name] = description

	local page = create("ScrollingFrame", {
		Name = name .. "Page",
		Size = UDim2.new(1, 0, 1, -46),
		Position = UDim2.fromOffset(0, 46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent,
		ScrollBarImageTransparency = 0.3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = content,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	padding(page, 0, 12, 0, 8)
	pages[name] = page
	return page
end

local function card(parent, title, description)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(frame, 10)
	stroke(frame, Theme.StrokeSoft, 1, 0.15)
	padding(frame, 9, 9, 10, 10)
	create("UIListLayout", {
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = frame,
	})
	if title then
		local row = create("Frame", {
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			LayoutOrder = -2,
			Parent = frame,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -60, 1, 0),
			Font = FONT_BOLD,
			TextSize = 10,
			TextColor3 = Theme.Accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.upper(title),
			Parent = row,
		})
		local dot = create("Frame", {
			Size = UDim2.fromOffset(5, 5),
			Position = UDim2.new(1, -5, 0.5, -2),
			BackgroundColor3 = Theme.Accent2,
			BorderSizePixel = 0,
			Parent = row,
		})
		corner(dot, 3)
	end
	if description then
		local label = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 14),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = FONT,
			TextSize = 10,
			TextColor3 = Theme.Dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Text = description,
			LayoutOrder = -1,
			Parent = frame,
		})
		label.RichText = false
	end
	return frame
end

local function label(parent, text, color)
	local item = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = FONT,
		TextSize = 10,
		TextColor3 = color or Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Text = text,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	return item
end

local function toggle(parent, text, default, callback)
	local value = default and true or false

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.CardAlt,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(row, 7)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -62, 1, 0),
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = row,
	})

	local track = create("Frame", {
		Size = UDim2.fromOffset(36, 18),
		Position = UDim2.new(1, -46, 0.5, -9),
		BackgroundColor3 = Color3.fromRGB(55, 49, 72),
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(track, 9)
	local trackGradient = gradient(track, Theme.Accent, Theme.Accent2, 0)
	trackGradient.Enabled = false

	local knob = create("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.fromRGB(196, 190, 214),
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(knob, 6)

	local function apply(state, fire)
		value = state
		trackGradient.Enabled = state
		TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quart), {
			Position = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(196, 190, 214),
		}):Play()
		TweenService:Create(track, TweenInfo.new(0.15), {
			BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(55, 49, 72),
		}):Play()
		local nameLabel = row:FindFirstChildOfClass("TextLabel")
		if nameLabel then
			nameLabel.TextColor3 = state and Theme.Text or Theme.Muted
		end
		if fire and callback then
			task.spawn(callback, state)
		end
	end

	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		AutoButtonColor = false,
		Parent = row,
	})
	hit.MouseButton1Click:Connect(function()
		apply(not value, true)
	end)

	apply(value, false)
	return row
end

local function slider(parent, text, low, high, default, callback)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.CardAlt,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(row, 7)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(11, 5),
		Size = UDim2.new(1, -90, 0, 14),
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = row,
	})

	local valueLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -76, 0, 5),
		Size = UDim2.fromOffset(64, 14),
		Font = FONT_BOLD,
		TextSize = 10,
		TextColor3 = Theme.Accent2,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = formatValue(default),
		Parent = row,
	})

	local bar = create("Frame", {
		Size = UDim2.new(1, -22, 0, 5),
		Position = UDim2.fromOffset(11, 29),
		BackgroundColor3 = Color3.fromRGB(48, 42, 64),
		BorderSizePixel = 0,
		Active = true,
		Parent = row,
	})
	corner(bar, 3)

	local fill = create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Parent = bar,
	})
	corner(fill, 3)
	gradient(fill, Theme.Accent, Theme.Accent2, 0)

	local value = default
	local draggingSlider = false

	local function setValue(newValue, fire)
		value = clamp(newValue, low, high)
		local alpha = (high - low > 0) and (value - low) / (high - low) or 0
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		valueLabel.Text = formatValue(value)
		if fire and callback then
			task.spawn(callback, value)
		end
	end

	local function fromInput(input)
		local relative = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
		setValue(low + (high - low) * clamp(relative, 0, 1), true)
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			fromInput(input)
		end
	end)
	bar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromInput(input)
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

local function selectRow(parent, text, options, default, callback)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.CardAlt,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(row, 7)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -170, 1, 0),
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = row,
	})

	local index = 1
	for position, option in ipairs(options) do
		if option == default then
			index = position
		end
	end
	if #options == 0 then
		options = { "-" }
	end

	local button = create("TextButton", {
		Size = UDim2.fromOffset(148, 21),
		Position = UDim2.new(1, -158, 0.5, -10),
		BackgroundColor3 = Theme.AccentDark,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT,
		TextSize = 10,
		TextColor3 = Theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = options[index] .. "  >",
		Parent = row,
	})
	corner(button, 6)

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
	return row, {
		set = function(value)
			for position, option in ipairs(options) do
				if option == value then
					apply(position, false)
					return
				end
			end
		end,
		get = function()
			return options[index]
		end,
	}
end

local function button(parent, text, callback, accent)
	local item = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 29),
		BackgroundColor3 = accent and Theme.AccentDark or Theme.CardAlt,
		BackgroundTransparency = accent and 0.25 or 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "   " .. text,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(item, 7)
	local strokeItem = stroke(item, Theme.StrokeSoft, 1, 0.35)
	item.MouseEnter:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), { BackgroundTransparency = 0.1 }):Play()
		strokeItem.Color = Theme.Accent
	end)
	item.MouseLeave:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), { BackgroundTransparency = accent and 0.25 or 0.45 }):Play()
		strokeItem.Color = Theme.StrokeSoft
	end)
	item.MouseButton1Click:Connect(function()
		task.spawn(callback)
	end)
	return item
end

local function grid(parent, cellHeight)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	create("UIGridLayout", {
		CellSize = UDim2.new(0.5, -4, 0, cellHeight or 27),
		CellPadding = UDim2.new(0, 4, 0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = frame,
	})
	return frame
end

local function gridButton(parent, text, callback)
	local item = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.CardAlt,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT,
		TextSize = 10,
		TextColor3 = Theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = text,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(item, 6)
	local strokeItem = stroke(item, Theme.StrokeSoft, 1, 0.4)
	item.MouseEnter:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), { BackgroundColor3 = Theme.AccentDark, BackgroundTransparency = 0.2 }):Play()
		strokeItem.Color = Theme.Accent
	end)
	item.MouseLeave:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), { BackgroundColor3 = Theme.CardAlt, BackgroundTransparency = 0.4 }):Play()
		strokeItem.Color = Theme.StrokeSoft
	end)
	item.MouseButton1Click:Connect(function()
		task.spawn(callback)
	end)
	return item
end

local function textBox(parent, placeholder, default, callback)
	local box = create("TextBox", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = Theme.CardAlt,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.Dim,
		PlaceholderText = placeholder,
		Text = default or "",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(),
		Parent = parent,
	})
	corner(box, 7)
	stroke(box, Theme.StrokeSoft, 1, 0.3)
	padding(box, 0, 0, 10, 10)
	box.FocusLost:Connect(function()
		if callback then
			task.spawn(callback, box.Text)
		end
	end)
	return box
end

--====================================================================
-- ACTIONS
--====================================================================

local function gatherMobs(range)
	local folder = enemiesFolder()
	local root = getRoot()
	if not folder or not root then
		return {}
	end
	local list = {}
	for _, model in ipairs(folder:GetChildren()) do
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local hrp = model:FindFirstChild("HumanoidRootPart")
		if humanoid and hrp and humanoid.Health > 0 then
			local distance = (hrp.Position - root.Position).Magnitude
			if distance <= (range or math.huge) then
				list[#list + 1] = model
			end
		end
	end
	return list
end

local function findChests()
	local list = {}
	local function scan(container)
		if not container then
			return
		end
		for _, object in ipairs(container:GetChildren()) do
			if string.find(string.lower(object.Name), "chest", 1, true) then
				list[#list + 1] = object
			end
		end
	end
	scan(Workspace:FindFirstChild("ChestModels"))
	scan(Workspace:FindFirstChild("Chests"))
	scan(Workspace)
	return list
end

local FRUIT_KEYWORDS = {
	"Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Flame", "Falcon", "Ice", "Sand", "Dark",
	"Diamond", "Light", "Rubber", "Barrier", "Ghost", "Magma", "Door", "Quake", "Human", "Phoenix",
	"Love", "Spider", "Sound", "Paw", "Gravity", "Dough", "Shadow", "Venom", "Control", "Spirit",
	"Dragon", "Leopard", "Kitsune", "Mammoth", "Gas", "Yeti", "Creation", "Revive", "Eagle", "Snow",
	"Tiger", "Portal", "Pain", "Blizzard", "Buddha", "Sound", "Dough", "T-Rex", "Gravity",
}

local function isFruit(object)
	if not object:IsA("Tool") or object.Parent ~= Workspace then
		return false
	end
	local name = string.lower(object.Name)
	for _, keyword in ipairs(FRUIT_KEYWORDS) do
		if string.find(name, string.lower(keyword), 1, true) then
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

local function objectPosition(object)
	if not object then
		return nil
	end
	if object:IsA("BasePart") then
		return object.Position
	end
	local primary = object.PrimaryPart
	if primary then
		return primary.Position
	end
	if object:IsA("Model") then
		local ok, pivot = pcall(function()
			return object:GetPivot().Position
		end)
		if ok and pivot then
			return pivot
		end
	end
	local part = object:FindFirstChildWhichIsA("BasePart", true)
	return part and part.Position or nil
end

local function bossList()
	local list = {}
	local seen = {}
	local folder = enemiesFolder()
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and humanoid.MaxHealth >= 2000 and not seen[model.Name] then
				seen[model.Name] = true
				list[#list + 1] = model.Name
			end
		end
	end
	return list
end

local function serverHop()
	local endpoint = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
	local ok, body = pcall(function()
		return game:HttpGet(endpoint)
	end)
	if not ok or not body then
		notify("SERVER HOP", "Request failed.", Theme.Red)
		return
	end
	local decoded
	local decodedOk = pcall(function()
		decoded = HttpService:JSONDecode(body)
	end)
	if not decodedOk or not decoded or not decoded.data then
		notify("SERVER HOP", "Could not read server list.", Theme.Red)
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

local highlightStore = setmetatable({}, { __mode = "k" })

local function syncHighlight(object, enabled, color)
	if not object or not object.Parent then
		return
	end
	local existing = highlightStore[object]
	if not enabled then
		if existing then
			pcall(function()
				existing:Destroy()
			end)
			highlightStore[object] = nil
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
	highlight.FillTransparency = 0.7
	highlight.OutlineColor = color
	highlight.OutlineTransparency = 0.15
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	pcall(function()
		highlight.Parent = adornee
	end)
	highlightStore[object] = highlight
end

local function clearHighlights()
	for object, highlight in pairs(highlightStore) do
		pcall(function()
			highlight:Destroy()
		end)
		highlightStore[object] = nil
	end
end

--====================================================================
-- PAGES
--====================================================================

local farmPage = addTab("Farm", "Auto farm reads the live quest table, so it follows every game update.")
local combatPage = addTab("Combat", "Melee, haki and stat automation.")
local fruitPage = addTab("Fruit", "Fruit sniper and shop tools.")
local bossPage = addTab("Boss", "Boss farming for the bosses loaded near you.")
local raidPage = addTab("Raid", "Raid chips and the raid room.")
local islandPage = addTab("Islands", "Every island in this sea, resolved from the live map.")
local visualPage = addTab("Visuals", "ESP for players, mobs, chests and fruits.")
local teleportPage = addTab("Teleport", "Movement, players and server tools.")
local miscPage = addTab("Misc", "Utility, performance and cleanup.")
local settingsPage = addTab("Settings", "Menu key, notifications and info.")

-- FARM ---------------------------------------------------------------

local farmQuestLabel
local farmStatusLabel

do
	local questCard = card(farmPage, "Auto Farm", "Picks the best quest for your level from the game's own quest table.")
	farmQuestLabel = label(questCard, "Quest: reading...", Theme.Text)
	farmQuestLabel.TextColor3 = Theme.Text
	toggle(questCard, "Auto Farm Level", false, function(value)
		State.AutoFarm = value
	end)
	toggle(questCard, "Auto Accept Quest", true, function(value)
		State.AutoQuest = value
	end)
	toggle(questCard, "Auto Attack", true, function(value)
		State.AutoAttack = value
	end)
	slider(questCard, "Search Range", 100, 2000, 600, function(value)
		State.FarmRange = value
	end)
	local _, questSelect = selectRow(questCard, "Quest Line", QUEST_LINES, "Auto", function(value)
		State.QuestMode = value
	end)
	farmStatusLabel = label(questCard, "Farming: off")
	farmStatusLabel.TextColor3 = Theme.Muted

	local actionsCard = card(farmPage, "Farm Actions")
	button(actionsCard, "Teleport To Quest Mob", function()
		local entry = questForLevel()
		if not entry then
			notify("QUEST", "No quest data found.", Theme.Red)
			return
		end
		local mob = findMob(entry.mob, math.huge)
		if mob then
			closeToMob(mob)
			notify("QUEST", "Moved to " .. entry.mob .. ".", Theme.Accent)
		else
			local island = islandByLabel(QUEST_ISLAND[entry.line] or "")
			if island then
				teleportToIsland(island)
			else
				notify("QUEST", entry.mob .. " is not loaded yet.", Theme.Red)
			end
		end
	end, true)
	button(actionsCard, "Accept Current Quest", function()
		local entry = questForLevel()
		if entry then
			invoke("StartQuest", entry.line, entry.index)
			notify("QUEST", "Accepted " .. entry.mob .. ".", Theme.Green)
		end
	end)
	button(actionsCard, "Reload Quest Data", function()
		local count = loadQuests()
		refreshQuestLines()
		questSelect.set("Auto")
		State.QuestMode = "Auto"
		notify("QUEST", tostring(count) .. " quests loaded.", count > 0 and Theme.Green or Theme.Red)
	end)

	local chestCard = card(farmPage, "Chests")
	toggle(chestCard, "Auto Collect Chests", false, function(value)
		State.AutoChest = value
	end)
	local chestLabel = label(chestCard, "Chests found: 0")
	button(chestCard, "Scan For Chests", function()
		local chests = findChests()
		chestLabel.Text = "Chests found: " .. tostring(#chests)
		if #chests > 0 then
			teleportTo(objectPosition(chests[1]), 3)
		end
	end)
end

-- COMBAT -------------------------------------------------------------

do
	local meleeCard = card(combatPage, "Melee")
	toggle(meleeCard, "Kill Aura", false, function(value)
		State.KillAura = value
	end)
	slider(meleeCard, "Aura Range", 5, 120, 30, function(value)
		State.AuraRange = value
	end)
	slider(meleeCard, "Attack Delay", 0.05, 1, 0.15, function(value)
		State.AttackDelay = value
	end)
	local weapons = { "Auto" }
	for _, toolName in ipairs(getBackpackTools()) do
		weapons[#weapons + 1] = toolName
	end
	selectRow(meleeCard, "Weapon", weapons, "Auto", function(value)
		State.Weapon = value
	end)
	button(meleeCard, "Equip Best Tool", function()
		local tool = equipTool()
		notify("MELEE", tool and ("Equipped " .. tool.Name .. ".") or "No weapon in backpack.", tool and Theme.Green or Theme.Red)
	end)

	local hakiCard = card(combatPage, "Haki")
	toggle(hakiCard, "Auto Buso (Armament)", false, function(value)
		State.AutoHaki = value
	end)
	toggle(hakiCard, "Auto Ken (Observation)", false, function(value)
		State.AutoKen = value
	end)
	button(hakiCard, "Buy Buso Haki", function()
		invoke("BuyHaki", "Buso")
	end)
	button(hakiCard, "Buy Ken Haki", function()
		invoke("KenTalk", "Buy")
	end)
	button(hakiCard, "Buy Soru", function()
		invoke("BuyHaki", "Soru")
	end)

	local statCard = card(combatPage, "Stats", "Adds one point at a time to the selected stat.")
	toggle(statCard, "Auto Allocate Stats", false, function(value)
		State.AutoStats = value
	end)
	selectRow(statCard, "Stat", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "Melee", function(value)
		State.StatMode = value
	end)
end

-- FRUIT --------------------------------------------------------------

do
	local sniperCard = card(fruitPage, "Fruit Sniper", "Fruits spawn as loose tools in Workspace.")
	toggle(sniperCard, "Fruit Sniper", false, function(value)
		State.FruitSniper = value
	end)
	toggle(sniperCard, "Teleport To Fruit", false, function(value)
		State.FruitTeleport = value
	end)
	local fruitLabel = label(sniperCard, "Found: none")
	fruitLabel.TextColor3 = Theme.Text
	button(sniperCard, "Scan Now", function()
		local fruits = findFruits()
		if #fruits == 0 then
			fruitLabel.Text = "Found: none"
			notify("FRUIT", "No fruit on the ground.", Theme.Muted)
		else
			fruitLabel.Text = "Found: " .. fruits[1].Name .. " (" .. tostring(#fruits) .. ")"
			for _, fruit in ipairs(fruits) do
				notify("FRUIT FOUND", fruit.Name, Theme.Green)
			end
		end
	end, true)

	local shopCard = card(fruitPage, "Fruit Shop")
	local buyBox = textBox(shopCard, "Fruit name, e.g. Dragon", "")
	button(shopCard, "Buy From Cousin", function()
		local name = buyBox.Text
		if #name > 0 then
			invoke("Cousin", "Buy", name)
			notify("FRUIT", "Requested " .. name .. ".", Theme.Accent)
		end
	end)
	button(shopCard, "Check Fruit Stock", function()
		invoke("Cousin", "Check")
		notify("FRUIT", "Opened the shop check.", Theme.Accent)
	end)
end

-- BOSS ---------------------------------------------------------------

local bossSelectHandle

do
	local bossCard = card(bossPage, "Boss Farm", "The list is built from the bosses currently loaded near you.")
	local _, bossHandle = selectRow(bossCard, "Boss", bossList(), "-", function(value)
		State.BossName = value
	end)
	toggle(bossCard, "Auto Farm Boss", false, function(value)
		State.AutoBoss = value
	end)
	button(bossCard, "Refresh Boss List", function()
		local list = bossList()
		if #list == 0 then
			notify("BOSS", "No boss loaded nearby.", Theme.Muted)
			return
		end
		bossHandle = selectRow(bossCard, "Boss", list, list[1], function(value)
			State.BossName = value
		end)
		State.BossName = list[1]
		notify("BOSS", tostring(#list) .. " bosses found.", Theme.Green)
	end)
	button(bossCard, "Teleport To Boss", function()
		local name = State.BossName
		if not name or name == "-" then
			notify("BOSS", "Pick a boss first.", Theme.Red)
			return
		end
		local mob = findMob(name, math.huge)
		if mob then
			closeToMob(mob)
			notify("BOSS", "Moved to " .. name .. ".", Theme.Accent)
		else
			notify("BOSS", name .. " is not spawned.", Theme.Red)
		end
	end, true)
end

-- RAID ---------------------------------------------------------------

do
	local chipCard = card(raidPage, "Raid Chips")
	local chips = {
		"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha",
		"Sand", "Door", "Gravity", "Dough", "Shadow", "Control", "Spirit", "Venom", "Dragon",
		"Leopard", "Kitsune",
	}
	selectRow(chipCard, "Raid Chip", chips, "Flame", function(value)
		State.RaidChip = value
	end)
	toggle(chipCard, "Auto Buy Raid Chip", false, function(value)
		State.AutoRaidChip = value
	end)
	button(chipCard, "Buy Raid Chip", function()
		invoke("RaidsNpc", "Check")
		invoke("RaidsNpc", "Select", State.RaidChip)
		notify("RAID", "Requested the " .. State.RaidChip .. " chip.", Theme.Accent)
	end, true)
	button(chipCard, "Start Raid", function()
		invoke("RaidsNpc", "Select", State.RaidChip)
		notify("RAID", "Starting the " .. State.RaidChip .. " raid.", Theme.Accent)
	end)

	local travelCard = card(raidPage, "Raid Room")
	button(travelCard, "Teleport To Raid Room", function()
		local island = islandByLabel("Raid Room")
		if island then
			teleportToIsland(island)
		end
	end)
	label(travelCard, "Buy a microchip from the raid NPC, then talk to the raid door to start. Raids open from Second Sea.")
end

-- ISLANDS ------------------------------------------------------------

do
	local islandCard = card(islandPage, "Islands", "Positions come from the live map first, then from saved coordinates.")
	local islandsGrid = grid(islandCard, 27)
	local function buildIslandButtons()
		for _, child in ipairs(islandsGrid:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for _, entry in ipairs(ISLANDS[CurrentSea] or {}) do
			local position = resolveIsland(entry)
			if position then
				gridButton(islandsGrid, entry[1], function()
					teleportToIsland(entry)
				end)
			end
		end
	end
	buildIslandButtons()
	button(islandCard, "Rescan Map", function()
		buildIslandButtons()
		notify("ISLANDS", "Island list refreshed from the live map.", Theme.Accent)
	end)
end

-- VISUALS ------------------------------------------------------------

do
	local espCard = card(visualPage, "ESP")
	toggle(espCard, "Player ESP", false, function(value)
		State.PlayerESP = value
	end)
	toggle(espCard, "Mob ESP", false, function(value)
		State.MobESP = value
	end)
	toggle(espCard, "Chest ESP", false, function(value)
		State.ChestESP = value
	end)
	toggle(espCard, "Fruit ESP", false, function(value)
		State.FruitESP = value
	end)
	button(espCard, "Clear ESP", function()
		clearHighlights()
		notify("ESP", "Highlights cleared.", Theme.Accent)
	end)
end

-- TELEPORT -----------------------------------------------------------

do
	local moveCard = card(teleportPage, "Movement")
	button(moveCard, "Teleport To Cursor", function()
		local mouse = LocalPlayer:GetMouse()
		if mouse then
			teleportTo(mouse.Hit.Position, 3)
		end
	end)
	slider(moveCard, "Walk Speed", 16, 300, 16, function(value)
		State.WalkSpeed = value
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end)
	slider(moveCard, "Jump Power", 50, 500, 50, function(value)
		State.JumpPower = value
		local humanoid = getHumanoid()
		if humanoid then
			pcall(function()
				humanoid.UseJumpPower = true
				humanoid.JumpPower = value
			end)
		end
	end)

	local playerCard = card(teleportPage, "Players")
	local playerBox = textBox(playerCard, "Player name", "")
	button(playerCard, "Teleport To Player", function()
		local name = string.lower(playerBox.Text)
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and string.lower(player.Name) == name then
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					teleportTo(root.Position, 2)
					return
				end
			end
		end
		notify("TELEPORT", "Player not found.", Theme.Red)
	end)
	button(playerCard, "Teleport To Random Player", function()
		local candidates = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
				candidates[#candidates + 1] = player
			end
		end
		if #candidates == 0 then
			notify("TELEPORT", "No other players.", Theme.Red)
			return
		end
		local pick = candidates[math.random(1, #candidates)]
		teleportTo(pick.Character.HumanoidRootPart.Position, 2)
	end)

	local serverCard = card(teleportPage, "Server")
	button(serverCard, "Server Hop", serverHop)
	button(serverCard, "Rejoin Server", function()
		pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	end)
	button(serverCard, "Copy Job ID", function()
		pcall(function()
			setclipboard(game.JobId)
		end)
		notify("JOB ID", "Copied to clipboard.", Theme.Green)
	end)
end

-- MISC ---------------------------------------------------------------

do
	local utilityCard = card(miscPage, "Utility")
	toggle(utilityCard, "Anti AFK", true, function(value)
		State.AntiAFK = value
	end)
	button(utilityCard, "FPS Boost", function()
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
	end)
	button(utilityCard, "Reset Character", function()
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.Health = 0
		end
	end)
	button(utilityCard, "Destroy Hub", function()
		if _G.MIDNIGHT_HUB_DESTROY then
			_G.MIDNIGHT_HUB_DESTROY()
		end
	end, true)

	local infoCard = card(miscPage, "Session")
	label(infoCard, "Place: " .. tostring(game.PlaceId))
	label(infoCard, "Sea source: " .. SeaSource)
	label(infoCard, "Quests loaded: " .. tostring(#QuestIndex))
end

-- SETTINGS -----------------------------------------------------------

do
	local menuCard = card(settingsPage, "Menu")
	menuKeyLabel = label(menuCard, "Menu key: " .. State.MenuKey.Name, Theme.Text)
	button(menuCard, "Change Menu Key", function()
		listeningForKey = true
		menuKeyLabel.Text = "Press any key..."
	end)
	toggle(menuCard, "Notifications", true, function(value)
		State.Notifications = value
	end)
	button(menuCard, "Hide Window", function()
		setWindowVisible(false)
	end)

	local aboutCard = card(settingsPage, "About")
	label(aboutCard, "Midnight Hub v" .. VERSION)
	label(aboutCard, "Free and keyless. RightShift toggles the menu.")
	label(aboutCard, "Auto farm uses the game's own quest module, so it stays correct after updates.")
end

showTab("Farm")

--====================================================================
-- LOOPS
--====================================================================

UserInputService.InputBegan:Connect(function(input, processed)
	if destroyed or processed then
		return
	end
	if listeningForKey and input.UserInputType == Enum.UserInputType.Keyboard then
		State.MenuKey = input.KeyCode
		listeningForKey = false
		if menuKeyLabel then
			menuKeyLabel.Text = "Menu key: " .. State.MenuKey.Name
		end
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

-- kill aura
task.spawn(function()
	while not destroyed do
		task.wait(math.max(State.AttackDelay, 0.05))
		if State.KillAura and isAlive() then
			local root = getRoot()
			if root then
				for _, model in ipairs(gatherMobs(State.AuraRange)) do
					local hrp = model:FindFirstChild("HumanoidRootPart")
					if hrp and (hrp.Position - root.Position).Magnitude <= State.AuraRange then
						attack()
						break
					end
				end
			end
		end
	end
end)

-- auto farm
task.spawn(function()
	local activeKey = nil
	local lastQuestStart = 0
	local lastIslandJump = 0
	while not destroyed do
		task.wait(0.2)
		if State.AutoFarm and isAlive() then
			local entry = questForLevel()
			if entry then
				local now = os.clock()
				if State.AutoQuest and (activeKey ~= entry.key or now - lastQuestStart > 40) then
					invoke("StartQuest", entry.line, entry.index)
					activeKey = entry.key
					lastQuestStart = now
				end
				local mob = findMob(entry.mob, State.FarmRange)
				if mob then
					closeToMob(mob)
					if State.AutoAttack then
						attack()
					end
					farmStatusLabel.Text = "Farming: " .. entry.mob
					farmStatusLabel.TextColor3 = Theme.Green
				else
					farmStatusLabel.Text = "Waiting for " .. entry.mob .. "..."
					farmStatusLabel.TextColor3 = Theme.Yellow
					if now - lastIslandJump > 5 then
						lastIslandJump = now
						local island = islandByLabel(QUEST_ISLAND[entry.line] or "")
						if island then
							teleportToIsland(island, true)
						end
					end
				end
				farmQuestLabel.Text = "Quest: " .. questLabel(entry)
			end
		elseif farmStatusLabel.Text ~= "Farming: off" then
			farmStatusLabel.Text = "Farming: off"
			farmStatusLabel.TextColor3 = Theme.Muted
		end
	end
end)

-- haki
task.spawn(function()
	while not destroyed do
		task.wait(2.5)
		if isAlive() then
			if State.AutoHaki then
				invoke("Buso")
			end
			if State.AutoKen then
				fireCommE("Ken", true)
			end
		end
	end
end)

-- stats
task.spawn(function()
	while not destroyed do
		task.wait(0.5)
		if State.AutoStats then
			invoke("AddPoint", State.StatMode, 1)
		end
	end
end)

-- chests
task.spawn(function()
	while not destroyed do
		task.wait(0.8)
		if State.AutoChest and isAlive() then
			local chests = findChests()
			local chest = chests[1]
			if chest then
				local position = objectPosition(chest)
				if position then
					teleportTo(position, 2)
					local prompt = chest:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt and fireproximityprompt then
						pcall(fireproximityprompt, prompt)
					end
				end
			end
		end
	end
end)

-- fruit sniper
task.spawn(function()
	local seen = setmetatable({}, { __mode = "k" })
	while not destroyed do
		task.wait(1.5)
		if State.FruitSniper then
			for _, fruit in ipairs(findFruits()) do
				if not seen[fruit] then
					seen[fruit] = true
					notify("FRUIT FOUND", fruit.Name, Theme.Green)
					if State.FruitTeleport then
						teleportTo(objectPosition(fruit), 3)
					end
				end
			end
		end
	end
end)

-- boss
task.spawn(function()
	while not destroyed do
		task.wait(0.5)
		if State.AutoBoss and isAlive() and State.BossName and State.BossName ~= "-" then
			local mob = findMob(State.BossName, State.FarmRange)
			if mob then
				closeToMob(mob)
				if State.AutoAttack then
					attack()
				end
			end
		end
	end
end)

-- raid chip
task.spawn(function()
	while not destroyed do
		task.wait(6)
		if State.AutoRaidChip and CurrentSea > 1 then
			local found = false
			local function scan(container)
				if not container then
					return
				end
				for _, item in ipairs(container:GetChildren()) do
					if string.find(item.Name, "Microchip", 1, true) then
						found = true
						return
					end
				end
			end
			scan(LocalPlayer:FindFirstChild("Backpack"))
			scan(getCharacter())
			if not found then
				invoke("RaidsNpc", "Check")
				invoke("RaidsNpc", "Select", State.RaidChip)
			end
		end
	end
end)

-- ESP
task.spawn(function()
	while not destroyed do
		task.wait(1.2)
		if State.PlayerESP then
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					syncHighlight(player.Character, true, Theme.Accent)
				end
			end
		end
		if State.MobESP then
			for _, model in ipairs(gatherMobs(math.huge)) do
				syncHighlight(model, true, Theme.Red)
			end
		end
		if State.ChestESP then
			for _, chest in ipairs(findChests()) do
				syncHighlight(chest, true, Theme.Yellow)
			end
		end
		if State.FruitESP then
			for _, fruit in ipairs(findFruits()) do
				syncHighlight(fruit, true, Theme.Green)
			end
		end
		if not (State.PlayerESP or State.MobESP or State.ChestESP or State.FruitESP) then
			clearHighlights()
		end
	end
end)

-- HUD
local frameCounter = 0
RunService.RenderStepped:Connect(function()
	frameCounter = frameCounter + 1
end)

task.spawn(function()
	local currentFps = 0
	while not destroyed do
		task.wait(1)
		currentFps = frameCounter
		frameCounter = 0
		if statusLabel.Parent then
			local level = getValue("Level", 0)
			local beli = getValue("Beli", 0)
			local ping = 0
			pcall(function()
				ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
			end)
			levelPillLabel.Text = "LV " .. tostring(level)
			beliPillLabel.Text = formatNumber(beli) .. " BELI"
			local mobs = #gatherMobs(State.FarmRange)
			statusLabel.Text = SeaText .. "  |  " .. tostring(mobs) .. " mobs in range  |  " .. tostring(#QuestIndex) .. " quests"
			statsLabel.Text = tostring(currentFps) .. " FPS  |  " .. tostring(ping) .. " ms"
		else
			break
		end
	end
end)

-- responsive scale
local camera = Workspace.CurrentCamera
local function updateScale()
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local scale = math.min(viewport.X / 760, viewport.Y / 560)
	uiScale.Scale = clamp(scale, 0.62, 1)
end
updateScale()
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- open animation
uiScale.Scale = 0.92
window.BackgroundTransparency = 1
TweenService:Create(uiScale, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	Scale = clamp(math.min((camera and camera.ViewportSize.X or 1280) / 760, (camera and camera.ViewportSize.Y or 720) / 560), 0.62, 1),
}):Play()
TweenService:Create(window, TweenInfo.new(0.22), { BackgroundTransparency = 0 }):Play()

--====================================================================
-- DESTROY
--====================================================================

_G.MIDNIGHT_HUB_STATE = State

_G.MIDNIGHT_HUB_DESTROY = function()
	if destroyed then
		return
	end
	destroyed = true
	clearHighlights()
	pcall(function()
		screenGui:Destroy()
	end)
end

if SupportedGame then
	notify("MIDNIGHT HUB", "v" .. VERSION .. " ready  |  " .. SeaText .. "  |  " .. tostring(#QuestIndex) .. " quests", Theme.Accent)
else
	notify("MIDNIGHT HUB", "Game not recognised. GUI only.", Theme.Red)
end
warn("[Midnight Hub] v" .. VERSION .. " | place " .. tostring(game.PlaceId) .. " | sea " .. tostring(CurrentSea) .. " via " .. SeaSource .. " | quests " .. tostring(#QuestIndex))
