# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.0.0**.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sayemvlogs131-afk/MIDNIGHT-HUB/refs/heads/main/MidnightHub.lua"))()
```

Works with Real and most executors that provide `game:HttpGet`, `loadstring`
and `fireproximityprompt`. Tested place: **Blox Fruits** (`2753915549`).
The hub also loads in Second Sea (`4442272183`) and Third Sea (`7449423635`)
for ESP, combat, teleport and server tools.

## Features

### Combat
- Kill Aura with adjustable range and attack delay
- Auto Attack while farming
- Auto Haki (Buso)
- Auto Observation (Ken)
- Auto Allocate Stats: Melee, Defense, Sword, Gun, Demon Fruit

### Farm
- Auto Farm Level (First Sea quest table, levels 1-700)
- Auto Accept Quest at the correct quest giver
- Adjustable search range
- Live farm status line
- Teleport To Current Quest
- Auto Collect Chests (ProximityPrompt)
- Bring Mobs

### Fruits
- Fruit Sniper: watches Workspace for loose fruit Tools
- Optional teleport to the fruit
- Manual Scan Now
- Live found-fruit label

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

## Notes

- Auto Farm uses the First Sea quest table because the requested place id is
  `2753915549`. Quest giver positions can move after a game update; use
  **Farm > Teleport To Current Quest** to check one, and report it.
- Fruit detection matches loose `Tool` names in `Workspace` against the
  Blox Fruits fruit list.
- Chest farming uses the chest `ProximityPrompt`; some executors block
  `fireproximityprompt`, in which case chest farming will not work but the
  rest of the hub is unaffected.
- The menu is draggable, scales to small screens, and reopens with the `M`
  button when hidden.

## Disclaimer

This project is for private use and educational purposes. Using scripts in
Roblox can violate the Roblox Terms of Use and may get an account banned.
Use it at your own risk. Midnight Hub is not affiliated with Roblox or with
the Blox Fruits developers.
