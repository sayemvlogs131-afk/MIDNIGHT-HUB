# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.1.2**.

## Load

```lua
loadstring(game:HttpGet("https://github.com/sayemvlogs131-afk/MIDNIGHT-HUB/raw/main/MidnightHub.lua"))()
```

`raw.githubusercontent.com` can hand an executor a stale cached copy after a
release; the `github.com/.../raw/main` path above is the reliable one. If your
executor blocks it, use the jsDelivr mirror:

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/MidnightHub.lua"))()
```

Works with Real and most executors that provide `game:HttpGet`, `loadstring`
and `fireproximityprompt`.

## Seas

| Sea | Place id | Status |
| --- | --- | --- |
| First Sea | 2753915549 | Supported |
| Second Sea | 4442272183 | Supported |
| Third Sea | 7449423635 | Supported |

The hub detects the sea from `game.PlaceId`, shows it in the header and status
bar, and uses the matching quest table and island list automatically.

If it is loaded in any other place it still builds the window in preview mode:
the header shows `NO SEA`, the status bar shows `PREVIEW`, and game features
stay idle until you join Blox Fruits. Private or alternate Blox Fruits
experiences that expose `ReplicatedStorage.Remotes.CommF_` are detected as
Blox Fruits and use the First Sea table by default.

## Features

### Combat
- Kill Aura with adjustable range and attack delay
- Auto Attack while farming
- Auto Haki (Buso)
- Auto Observation (Ken)
- Auto Allocate Stats: Melee, Defense, Sword, Gun, Demon Fruit
- Haki shop: Buy Buso Haki, Buy Soru, Buy Ken Haki

### Farm
- Auto Farm Level for all three seas (levels 1-2450+)
- Auto Accept Quest at the correct quest giver
- Quest giver is found in `Workspace.NPCs` at runtime, with saved coordinates
  as a fallback
- Adjustable search range up to 800 studs
- Live farm status line
- Teleport To Current Quest
- Auto Collect Chests (ProximityPrompt)
- Bring Mobs

### Fruits
- Fruit Sniper: watches Workspace for loose fruit Tools
- Optional teleport to the fruit
- Manual Scan Now
- Live found-fruit label

### Boss
- Boss picker with 20 bosses (Diamond, Jeremy, Don Swan, Orbitus, Darkbeard,
  Dough King, Cake Prince, Kitsune and more)
- Auto Farm Boss: teleports to the spawned boss and attacks it
- Teleport To Boss
- Raid chip picker (20 chips)
- Auto Buy Raid Chip (Second and Third Sea)
- Buy Raid Chip through `RaidsNpc`
- Teleport To Raid Room

### Islands
- One button per island for the current sea
- Islands resolve from the live `Workspace.Map` first, then from saved
  coordinates, so map updates do not break the list
- First Sea: 13 islands, Second Sea: 10, Third Sea: 14

### Visuals
- Player ESP
- Chest ESP
- Fruit ESP
- Clear ESP

### Teleport
- Teleport To Cursor
- Teleport To Player (by name)
- Teleport To Random Player
- Server Hop
- Rejoin Server
- Copy Job ID

### Misc
- Anti AFK
- FPS Boost (disables post effects)
- Reset Character
- Destroy Hub

### Settings
- Change Menu Key (default `RightShift`)
- Toggle notifications
- Version and usage notes

## Interface

- Dark glass window with a purple-to-cyan gradient cap and logo mark
- Sea pill in the header and a screen watermark
- Draggable window, active-tab indicator, animated toggles and sliders
- Status bar with sea, level, beli, FPS and ping
- Reopen with the `M` button when the window is hidden

## Notes

- Quest tables cover First Sea (levels 1-699), Second Sea (700-1499) and
  Third Sea (1500-2450+). Boss entries are not part of the quest chain.
- Quest giver positions are read from the live NPC folder first. If an NPC
  is missing, the saved coordinates are used.
- Island teleports prefer the live map model; the saved coordinates are a
  fallback and may need refreshing after a large map update.
- Raid chips are bought with `RaidsNpc`; the raid itself is started in game
  by talking to the raid summon after the chip is in your inventory.
- Fruit detection matches loose `Tool` names in `Workspace` against the
  Blox Fruits fruit list.
- Chest farming uses the chest `ProximityPrompt`; executors that block
  `fireproximityprompt` cannot collect chests.

## Disclaimer

This project is for private use and educational purposes. Using scripts in
Roblox can violate the Roblox Terms of Use and may get an account banned.
Use it at your own risk. Midnight Hub is not affiliated with Roblox or with
the Blox Fruits developers.
