# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.2.1**.

## Load

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/MidnightHub.lua"))()
```

Alternate, in case jsDelivr is blocked:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sayemvlogs131-afk/MIDNIGHT-HUB/refs/heads/main/MidnightHub.lua"))()
```

CDNs cache independently and after a release one of them can still serve the
previous build for a while. If `Version` in the header is older than the one
below, wait a few minutes or check which URL serves it:
`https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/VERSION.txt`.
The `github.com/.../raw/main` form is the one that goes stale the longest, so
it is no longer the recommended line.

Works with Real and most executors that provide `game:HttpGet` and
`loadstring`.

## Seas

| Sea | Place id | Status |
| --- | --- | --- |
| First Sea | 2753915549 | Supported |
| Second Sea | 4442272183 | Supported |
| Third Sea | 7449423635 | Supported |
| Any other Blox Fruits place | auto | Supported |

The hub no longer trusts the place id alone. It works out the sea at load from
three things, in order:

1. The island models present in `Workspace.Map` (for example `TikiOutpost`,
   `SubmergedIsland`, `ChocolateIsland` mean Third Sea).
2. `Player.Data.LastSpawnPoint` / `SpawnPoint`.
3. `Player.Data.Level` (700+ is Second Sea, 1500+ is Third Sea).

That means alternate, private or newly published Blox Fruits experiences such
as place `100117331123089` are detected correctly instead of falling back to
First Sea. The header and status bar show the detected sea, and the Misc tab
shows which source decided it.

## Features

### Farm
- Auto Farm Level driven by the game's **own** quest module
  (`ReplicatedStorage.Quests`), 118 quest entries across all seas
- The best quest for your level is picked automatically, or choose a quest
  line yourself from the Quest Line dropdown
- Auto Accept Quest through `CommF_:InvokeServer("StartQuest", line, index)`
- Teleports to the quest mob, attacks it, and moves on to the next one
- If the mob is not spawned yet, walks the hub to the quest island so it
  streams in
- Teleport To Quest Mob, Accept Current Quest, Reload Quest Data
- Auto Collect Chests (`Workspace.ChestModels` and `Workspace`)
- Live quest and farm status labels

### Combat
- Kill Aura with adjustable range and attack delay
- Auto Attack while farming or bossing
- Weapon selector plus Equip Best Tool; fighting styles are preferred over
  swords, and junk items such as `Tool` or masks are skipped
- Auto Buso (Armament) and Auto Ken (Observation)
- Buy Buso Haki, Buy Ken Haki, Buy Soru
- Auto Allocate Stats: Melee, Defense, Sword, Gun, Demon Fruit

### Fruit
- Fruit Sniper: watches Workspace for loose fruit Tools
- Optional teleport to the fruit
- Manual Scan Now with a live found-fruit label
- Buy From Cousin and Check Fruit Stock through `CommF_`

### Boss
- The boss list is built from the bosses actually loaded in
  `Workspace.Enemies`, so it never shows a boss that is not there
- Auto Farm Boss and Teleport To Boss
- Refresh Boss List

### Raid
- 20 raid chips
- Auto Buy Raid Chip, Buy Raid Chip and Start Raid through `RaidsNpc`
- Teleport To Raid Room for the current sea

### Islands
- Every island button resolves its position from the live
  `Workspace.Map` model first, then from saved coordinates
- Third Sea coordinates were re-read from the live game (for example Tiki
  Outpost is at `-16683, 190, 524` and Submerged Island at `10214, -1734, 9940`,
  which the old saved list had completely wrong)
- Rescan Map refreshes the list after you sail somewhere new

### Visuals
- Player ESP, Mob ESP, Chest ESP, Fruit ESP, Clear ESP

### Teleport
- Teleport To Cursor
- Teleport To Player (by name)
- Teleport To Random Player
- Walk Speed and Jump Power sliders
- Server Hop, Rejoin Server, Copy Job ID

### Misc
- Anti AFK
- FPS Boost (disables post effects)
- Reset Character
- Destroy Hub
- Session info: place id, sea source, quests loaded

### Settings
- Change Menu Key (default `RightShift`)
- Notifications toggle
- Hide Window

## Interface

The window was rebuilt in v1.2.0:

- 660x486 dark panel, purple-to-cyan gradient cap, rounded 14px corners
- Header with logo mark, name, version, sea pill, level pill, beli pill and
  close / minimise buttons
- Sidebar with 10 tabs and an animated accent marker that follows the active
  tab
- Cards with section titles, animated toggles, gradient sliders, cycling
  selects and hover-lit buttons
- Notifications slide in from the right with a coloured edge and fade out
- Status bar with sea, mobs in range, quest count, FPS and ping
- Opens with a short scale and fade animation, then scales to the viewport
- Hidden window reopens from the floating `M` button

## Notes

- Auto farm needs `ReplicatedStorage.Quests` to be replicated. Every Blox
  Fruits place has it; if it is ever missing the Quest tab says
  `no quest data` and `Reload Quest Data` rebuilds the list.
- Quest acceptance uses the same remote the game's own dialogs use, so it
  works from any distance. Teleporting to the mob still needs the mob to be
  streamed in, which is why the farm walks to the quest island when nothing
  matches.
- Island positions are only known for islands the client has loaded. If an
  island button is missing, sail closer once and press Rescan Map.
- Fruit detection matches loose `Tool` names in `Workspace`.
- Chest farming uses the chest `ProximityPrompt`; executors that block
  `fireproximityprompt` cannot collect chests.
- Remote spy is not required. The hub uses the game's own quest table and the
  same remote calls its scripts use, so there is no hook to install.

## Disclaimer

This project is for private use and educational purposes. Using scripts in
Roblox can violate the Roblox Terms of Use and may get an account banned.
Use it at your own risk. Midnight Hub is not affiliated with Roblox or with
the Blox Fruits developers.
