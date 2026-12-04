# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.3.3**.

`MidnightHub.lua` in this repo is a **protected build**: an encrypted payload
that decrypts itself inside the executor. The readable source is not published
anywhere, so a copy of this file does not hand anyone the script.

How the build is protected:

- the source is sealed with **ChaCha20** (the RFC 8439 stream cipher, 20 rounds),
  not a repeating-key XOR, so there is no short key to recover by eye or by
  frequency analysis
- a fresh random key and nonce are generated for every build and carried inside
  the file, so two builds of the same source share no ciphertext
- the ciphertext is packed into 6-bit characters over a **shuffled alphabet**, so
  a plain base64 decode returns nothing readable
- the loader checks an **FNV-1a hash** of the decrypted source and refuses to run
  if it does not match, so a patched payload dies instead of running half-edited
- the loader itself is small and readable on purpose: you can see exactly what it
  does, and it is the only part that has to be trusted

What it does not do: the source still has to exist in memory to run, so a memory
scanner pointed at a running executor can recover it. That is true of every
Lua obfuscator short of a hosted VM service, and pretending otherwise would be
dishonest. This build stops copying, re-hosting, and trivially patching.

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

`Teleport > Fly Speed` runs 40 to 400 studs per second (default 180) and
`Teleport > Travel Mode` picks how the trip is made:

| Mode | How it moves |
| --- | --- |
| Auto (default) | velocity flight under 400 studs, short hops beyond that |
| Fly | velocity only: the server sees a character that is moving, so there is nothing to snap back |
| Hop | chained 80-stud steps of the whole character, for long island trips |

While flying, the hub never writes `CFrame` on the root part and never sets a
position per frame. That is what the old build did at 900 studs/s, and it is
exactly what a server reverts. `PlatformStand` is released the moment the trip
ends, so you are not left floating. Farming uses the same flight, and it will not
restart for a mob that only moved a few studs, which removes the stutter.

## Attack modes

`Combat > Attack Mode` picks what auto attack swings:

| Mode | What it equips |
| --- | --- |
| Melee | fighting styles only: Godhuman, Sanguine Art, Superhuman, Dragon Talon, Death Step, Sharkman Karate, Electric Claw, Fishman Karate |
| Gun | Musket, Serpent Bow, Dragonstorm, Blunderbuss, Flintlock, Bazooka and the rest of the gun list |
| Sword | Saber, Dark Blade, Cutlass, Trident, Katana and the rest of the sword list |
| Fruit | fruit tools (`Dragon-Dragon Fruit`, `Kitsune-Kitsune Fruit`, ...) |

Melee used to fall back to "any weapon at all", which is why it grabbed a fruit or
a gun. Each mode now only accepts its own kind, and a fruit is recognised by the
word `Fruit` in its name, so `Dark Blade` still counts as a sword.

The M1 itself is a real mouse click (`mouse1click`, `mouse1press`, then
`VirtualInputManager`, then `VirtualUser`), because Blox Fruits weapons swing from
the mouse button, not from `Tool:Activate`. `Activate` is kept as the fallback for
clients that ignore synthetic clicks, and the click respects `Attack Delay` so it
cannot outrun the weapon's own cooldown.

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
- Teleport To Nearest Mob flies you to the closest loaded enemy, which is faster
  than the quest walk when the spawn is behind you
- Session card: time in this server and how many mobs died while farming, with a
  reset button. The count runs while Auto Farm, Boss Farm or Kill Aura is on. A
  mob that streams out of range counts too, because the client cannot tell a kill
  from a despawn.

## Other tabs

- **Combat**: Kill Aura, aura range, attack delay, auto attack, weapon and
  attack mode, auto Buso, auto Ken, haki shop, auto stats
- **Fruit**: fruit sniper, teleport to fruit, scan, Buy From Cousin, Check Stock
- **Boss**: bosses built from what is loaded, auto boss farm, teleport, refresh
- **Raid**: 20 chips, auto buy, buy, start raid, teleport to raid room
- **Islands**: every island of the current sea from live map pivots, Rescan Map
- **Visuals**: player, mob, chest and fruit ESP
- **Teleport**: cursor, saved waypoint (save / go / clear), coordinates box
  (`1024, 120, -338`), player, random player, walk speed, jump power, server hop,
  rejoin, job id, the fly controls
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
- Unpacking the protected build costs about 0.25 s once, at load time, and nothing
  afterwards (measured in plain Lua 5.4 with native integer bit ops).
- `_G.MIDNIGHT_HUB_STATS()` returns kills, elapsed seconds, whether a flight is
  running, how many flights started, frames in the last flight, the distance it
  ended at and any flight error - next to `_G.MIDNIGHT_HUB_STATE`,
  `_G.MIDNIGHT_HUB_DESTROY` and `_G.MIDNIGHT_HUB_TELEPORT(x, y, z)`.

## Disclaimer

Private and educational use. Using scripts in Roblox can violate the Roblox
Terms of Use and may get an account banned, and the fly travel and mob bring
features are exactly the kind of behavior that can. Use it at your own risk.
Midnight Hub is not affiliated with Roblox or the Blox Fruits developers.
