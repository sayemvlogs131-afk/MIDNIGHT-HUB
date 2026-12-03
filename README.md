# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.3.0**.

`MidnightHub.lua` in this repo is a **protected build**: an encrypted payload
that decrypts itself inside the executor. The readable source is not published
anywhere, so a copy of this file does not hand anyone the script.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sayemvlogs131-afk/MIDNIGHT-HUB/refs/heads/main/MidnightHub.lua"))()
```

That is the only line. There is no key system, no second loader and no extra
file. If an executor has cached an older copy, add `?v=1.3.0` to the URL or use
the jsDelivr mirror:

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/MidnightHub.lua"))()
```

## Seas

| Sea | Place id |
| --- | --- |
| First Sea | 2753915549 |
| Second Sea | 79091703265657 |
| Third Sea | 100117331123089 |

These ids are trusted first. Any other Blox Fruits place is worked out from the
island models in `Workspace.Map`, then `Data.LastSpawnPoint`, then
`Data.Level`, so alternate and private experiences still land on the right sea.
The header shows the sea and the Misc tab shows which source decided it.

## Fly travel (no more pull-back)

Every teleport now **flies** to the target instead of jumping:

- the body moves in small per-frame steps at the configured speed
- velocity is held at zero for the whole trip, so it never falls
- on arrival the position is re-seated for four frames, which stops the physics
  correction that used to drag the character back
- a newer teleport cancels the older one, and `Stop Flight` cancels everything

`Teleport > Fly Speed` goes from 200 to 3000 studs per second (default 900) and
`Fly Teleport` turns the flight off if you ever want the old instant jump.
Farming uses the same flight, so the character now travels to mobs smoothly
instead of snapping.

## Attack modes

`Combat > Attack Mode` picks what auto attack swings:

| Mode | What it equips |
| --- | --- |
| Melee | fighting styles first: Godhuman, Sanguine Art, Superhuman, Dragon Talon, Death Step, Sharkman Karate, Electric Claw, Fishman Karate, then melee weapons |
| Sword | Saber, Dark Blade, Cutlass, Trident, Katana and the rest of the sword list |
| Fruit | fruit tools (`Dragon-Dragon Fruit`, `Kitsune-Kitsune Fruit`, ...) and anything matching the fruit names |

The weapon is equipped for you and activated on the attack timer. There are no
extra animations added; the tool just fires. If nothing matches the chosen
mode, the hub falls back to any usable weapon so farming never stops. A specific
weapon can still be forced with `Combat > Weapon`.

## Bring mobs

`Farm > Bring Mobs` flies every enemy inside `Bring Range` onto the player every
0.35 s, so a whole spawn is farmed at once. `Bring Now` is a one-shot version.
Range goes up to 2000 studs.

## Farm

- Auto Farm Level driven by the game's own `ReplicatedStorage.Quests` (118
  entries across all seas)
- the best quest for your level, or a quest line you pick yourself
- accepts quests with `CommF_:InvokeServer("StartQuest", line, index)`, the same
  call the game's dialogs use
- flies to the quest mob, attacks with the chosen mode, then moves on
- if the mob is not spawned, flies to that quest's island so it streams in
- Teleport To Quest Mob, Accept Current Quest, Reload Quest Data, Auto Collect
  Chests, live quest and farm status

## Other tabs

- **Combat**: Kill Aura, aura range, attack delay, auto attack, weapon and
  attack mode, auto Buso, auto Ken, haki shop, auto stats
- **Fruit**: fruit sniper, teleport to fruit, scan, Buy From Cousin, Check Stock
- **Boss**: bosses built from what is loaded, auto boss farm, teleport, refresh
- **Raid**: 20 chips, auto buy, buy, start raid, teleport to raid room
- **Islands**: every island of the current sea from live map pivots, Rescan Map
- **Visuals**: player, mob, chest and fruit ESP
- **Teleport**: cursor, player, random player, walk speed, jump power, server
  hop, rejoin, job id, the fly controls
- **Misc**: anti AFK, FPS boost, reset, destroy, session info
- **Settings**: menu key, notifications, hide window

## Interface

Two-column dark window, 660x486, purple to cyan:

- header with logo, version, sea pill, level pill, beli pill, close and minimise
- ten tabs with a sliding accent marker
- cards with section headings, gradient sliders, cycling selects
- animated toggles, press feedback on every button, hover glow
- the top accent bar's gradient rotates the whole time
- switching tabs slides the page in from the right
- opening and hiding the window scales and fades it
- notifications slide in from the right with a coloured edge
- status bar with sea, mobs in range, quest count, FPS and ping

## Notes

- Auto farm needs `ReplicatedStorage.Quests`; every Blox Fruits place has it.
  If it is ever missing the tab says `no quest data`.
- Mobs must be streamed in before they can be hit. `Bring Mobs` and the island
  fallback both exist for that reason.
- Chest farming uses the chest `ProximityPrompt`; executors that block
  `fireproximityprompt` cannot collect chests.
- Remote spy is not needed. The hub uses the game's own quest table and the same
  remote calls its scripts use, so there is no hook to install.

## Disclaimer

Private and educational use. Using scripts in Roblox can violate the Roblox
Terms of Use and may get an account banned, and the fly travel and mob bring
features are exactly the kind of behavior that can. Use it at your own risk.
Midnight Hub is not affiliated with Roblox or the Blox Fruits developers.
