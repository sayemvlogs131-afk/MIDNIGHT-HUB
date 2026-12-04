# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.4.4**.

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

There is **no instant teleport in this build**. Every move - quest mob, island,
waypoint, coordinates, player, `_G.MIDNIGHT_HUB_TELEPORT` - flies:

- the character is moved only by `AssemblyLinearVelocity`; the hub never writes
  `CFrame` and never uses `PivotTo` while travelling
- speed **ramps in** (320 studs/s of acceleration) and **brakes** on approach
  (velocity drops to `distance x 1.5`), so the server sees a body accelerating
  and slowing like a player instead of one that jumps to cruise speed on the
  first frame and then has to be corrected
- it finishes 4 studs out and stops dead. There is no arrival snap, because a
  snap is a teleport, and teleports are what get a character kicked
- `PlatformStand` is set for the trip and always released afterwards
- NoClip is on for the duration of a flight, so terrain cannot stop the trip
- a newer teleport cancels the older one, `Stop Flight` cancels everything, and
  a trip that somehow runs 60 seconds gives up and lands instead of hanging
- a flight ignores new targets within 60 studs of the one it is already heading
  for, which is what stopped the farm stutter

Why the earlier builds kicked: they moved the character with per-frame `CFrame`
writes and 80-stud `PivotTo` hops. Each of those is a teleport as far as the
server is concerned, and a teleport is what it reverts or kicks for. Neither
mechanism exists in this build.

`Teleport > Fly Speed` runs 40 to **300** studs per second, default **120**. If
you still get pulled back or kicked on a strict server, lower it further - the
hub cannot make a server accept a speed the game's own checks reject, it can only
stay under them.

### No Clip

`Teleport > No Clip` (default off) makes every part of the character stop
colliding, and it is re-applied **every frame** - a one-off write gets reverted
by the server, which is why noclip "did nothing" in some builds. It also covers
a respawn, because a new character comes back with collisions on.

`Farm > Farm NoClip` (default on) stays on for the **whole time Auto Farm is
running**, not only while a flight is moving you.

Standing on the ground with collisions off would normally mean sinking through
it, so a **floor guard** runs every frame while noclip is active: a short ray
down from the root finds the floor under you and the vertical velocity is held at
zero while you stand on it. If the body already sank a little, it is lifted back
with vertical velocity - never with a position write. Off a ledge the ray finds
nothing and you fall normally.

Manual `Teleport > No Clip` gets the same guard, so it does not drop you through
the map either. There is still one case it cannot save: noclip over a gap with no
floor beneath you (open water, the void) - toggle it off to land.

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

`_G.MIDNIGHT_HUB_LAST_CLICK` records what the last swing actually did:
`{ method = "mouse" | "virtual" | "activate-only" | "equipping", action =
"click" | "activate" | "none", weapon = "...", source = "forced" | "mode", mode = "..." }`. That is the
honest answer to "which path fires on my executor" - read it in game.

The weapon is equipped for you and clicked on the attack timer. Time spent
equipping does not consume the attack timer, so an equip can never eat a swing.
There are no
extra animations added; the tool just fires. If nothing matches the chosen mode
nothing is swung - there is no cross-mode fallback - so Melee can never pick up a
fruit or a gun. A specific weapon can still be forced with `Combat > Weapon`.

## Bring mobs

`Farm > Bring Mobs` pulls mobs onto the player, but only when it is useful:

- while Auto Farm is running it brings **only the NPC of the current quest** and
  leaves every other mob where the game put it, so farming one quest never drags
  the whole spawn on top of you
- it waits 1.5 s between pulls while farming (0.6 s when you use it by hand), and
  a mob already within 8 studs is not touched again, which is what used to make
  the screen shake
- with Auto Farm off it brings whatever is inside `Bring Range`, as before
- `Bring Now` is a one-shot version and follows the same targeting rule

Range goes up to 2000 studs.

## Farm

- Auto Farm Level driven by the game's own `ReplicatedStorage.Quests` (118
  entries across all seas)
- the best quest for your level, or a quest line you pick yourself
- accepts quests with `CommF_:InvokeServer("StartQuest", line, index)`, the same
  call the game's dialogs use
- flies to the quest mob, attacks with the chosen mode, then moves on
- **NoClip while farming**: with `Farm > Farm NoClip` on (the default)
  collisions are off for the entire Auto Farm session, so walls, terrain and the
  mob pile cannot block the approach or the fight. A floor guard holds the body
  on the ground underneath it, so it cannot sink through the map. Released the
  moment Auto Farm stops, and re-applied after a respawn
- if the mob is not spawned, flies to that quest's island so it streams in
- **boss quest with no boss**: when the quest target is not in range after 8
  seconds, the hub farms the nearest living **normal** NPC instead of standing
  there, and the status reads `Farming: <npc> (no <boss>)`. Enemies with 2000+
  max health are never picked as the fallback, so it cannot send you into another
  boss. The quest target is re-checked every tick, so the moment the boss spawns
  the hub switches back to it by itself
- Teleport To Quest Mob, Accept Current Quest, Reload Quest Data, Auto Collect
  Chests, live quest and farm status
- Teleport To Nearest Mob flies you to the closest loaded enemy, which is faster
  than the quest walk when the spawn is behind you
- Session card: time in this server and how many mobs died while farming, with a
  reset button. The count runs while Auto Farm, Boss Farm or Kill Aura is on. A
  mob that streams out of range counts too, because the client cannot tell a kill
  from a despawn.

## Island travel

Every island button flies you to a point that is **projected onto real ground**:

- the island is found in `Workspace.Map` by name (exact, then starts with, then
  contains; aliases under 4 characters are ignored so short names cannot grab the
  wrong island)
- the model's pivot is **not** trusted as a landing point. A ray is cast from 400
  studs above it straight down 800 studs, and the hit point plus 4 studs is the
  target, so you land on the surface instead of in the air, inside a hill or in
  the sea
- a pivot within 200 studs of the world origin, or more than 25000 studs from the
  saved coordinate, is thrown away and the saved coordinate is used, because some
  map models report their pivot at (0, 0, 0)
- if the island is not streamed in yet, the saved coordinate is used, and for the
  next 10 seconds the hub keeps looking for the model: the moment it appears it
  flies the last stretch onto the real surface. That is the "two stage" landing
- saved coordinates are only a fallback and they are coarse. Great Tree had none
  at all (so the button did nothing), Floating Turtle and Castle on the Sea were
  pointing at other islands' spots; all three are fixed

A static check runs over all three seas: 39 islands, every entry with a real
position, no duplicate labels per sea, and all 48 quest-to-island links pointing at
an island that exists.

## Other tabs

- **Combat**: Kill Aura, aura range, attack delay, auto attack, weapon and
  attack mode, auto Buso, auto Ken, haki shop, auto stats
- **Fruit**: fruit sniper, teleport to fruit, scan, Buy From Cousin, Check Stock
- **Boss**: bosses built from what is loaded, auto boss farm, teleport, refresh
- **Raid**: 20 chips, auto buy, buy, start raid, teleport to raid room
- **Islands**: every island of the current sea, Rescan Map. See below for how the
  landing point is chosen
- **Visuals**: player, mob, chest and fruit ESP
- **Teleport**: cursor, saved waypoint (save / go / clear), coordinates box
  (`1024, 120, -338`), player, random player, walk speed, jump power, server hop,
  rejoin, job id, the fly controls and `Reset Speeds`

### Speed limits

Every speed control is clamped in one place, so a slider, the flight engine and
the character can never disagree:

| Setting | Range | Default |
| --- | --- | --- |
| Walk Speed | 16 - 300 | 16 |
| Jump Power | 50 - 300 | 50 |
| Fly Speed | 40 - 300 | 120 |

A one-second sync loop pushes the slider values onto the humanoid (including
after a respawn), which is what stops the "slider says 300, character moves at
16" drift. `Reset Speeds` puts all three back to the defaults.
- **Misc**: anti AFK, FPS boost, reset, destroy, session info
- **Settings**: menu key, notifications, hide window

## Interface

Two-column dark window, purple to cyan, with the hub artwork behind the content
(darkened so text stays readable) and the logo in the header badge and inside the
floating reopen button.

- responsive: the window is 660x486 on a desktop and 600x470 on a small screen,
  and a fit-to-viewport scale keeps it fully on screen down to a 0.5x phone
  viewport, so nothing is ever cut off. On compact screens rows, buttons and tabs
  grow from 29-30 px to 32-34 px so they can be tapped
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
