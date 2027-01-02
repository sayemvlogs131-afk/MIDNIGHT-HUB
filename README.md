# Midnight Hub - Blox Fruits

Free, keyless Blox Fruits hub. Version **v1.19.2**.

## Dev tab

Explorer: a read-only tree of Workspace, ReplicatedStorage, the player,
Lighting, Players and ReplicatedFirst, with a name filter, a properties line and
Copy Selected Path.

Script Source: select a Script, LocalScript or ModuleScript row and press **View
Source**. The hub hands it to whatever decompiler your executor exposes and shows
the text in a read-only box with the line count, byte count and which entry
point produced it. The chain is `decompile()`, then `debug.decompile()`, then
`script.Source`, then `getscriptbytecode()` / `getscriptclosure()` fed back to
the decompiler (a `string.dump` of the closure too, when the executor has one).
Bytecode is never shown as if it were source: the result is checked for the LuaU
header and control bytes first. When none of that works the box says why - no
decompiler in the executor, only `getscriptbytecode()`, or the decompiler
refused the script - and the card label says up front if your executor has no
decompiler at all. A very long script shows its first 150,000 characters and
the label says so; **Copy Source** takes the whole text.

Remote Spy: hooks `__namecall` via `hookmetamethod` (raw metatable fallback),
logs every FireServer/InvokeServer call with its arguments and passes every
call through untouched. Remote Spy starts off (switch it on in Dev > Remote
Spy): each call is then printed to
the Roblox output (F9) in real time as `[Midnight Spy] <remote full name>
<method>(args)` and also shown in the list card on the Dev tab (last 80 calls,
Copy Last Call, Clear Log). The print and the log line are built by a separate
0.05 s loop outside the hook, because calling anything inside `__namecall` (a
`GetFullName` on the remote or on an argument) is another namecall and
re-enters the hook - that recursion is what produced a console full of `C stack
While the switch is off the hook is not installed, so it costs nothing at load.
The hook only queues the call (capped at 1000 entries);
each call shows up to 10 arguments, with strings up to 120 characters. The
game's own `__namecall` is captured once and kept in
`_G.MIDNIGHT_SPY_ORIGINAL`; a reload reuses it rather than registering it
again, and Destroy Hub turns the hook off through `_G.MIDNIGHT_SPY_OFF`
instead of installing a new one, so hooks cannot stack. If the executor
returns no original at all, the hook passes the call through the method itself
(`self[method]`) instead of failing. If the executor has no namecall hook, the
Remote Spy switch turns itself back off. A second switch on the same
card, **Print Spy To Output** (on by default, `State.SpyPrint`), stops the
Roblox output prints only: turn it off when the game lags, because printing
every remote call is the most expensive part of the spy. Remote Spy stays on
and the list card keeps logging. **Only one copy of the
hub runs at a time**: a second load refuses, notifies the running window and
returns without creating a GUI, loops or a hook. Nothing is written to the game
from this tab; decompiled text is displayed, never run or edited.

## Auto farm

One controller decides everything, re-checked every 0.12 s: the selected boss
while it is loaded and alive, then the quest mob, then any hostile NPC in range,
then kill aura. A boss that is dead, missing or out of range never blocks the
farm: the fallback happens on the same tick and the boss is picked up again when
it spawns. Toggling any combat feature off stops the flight, the movement and
the queued attack immediately.

Live diagnosis in Third Sea (level 2163, Ice Cream Island) found why Auto Farm
Level did not work, and each cause is fixed:

- **Death loop.** The character flew into a pack of Ice Cream Commanders (20k
  health each) and died in about 4 seconds, every time, for 8k damage dealt. The
  farm now watches health: at 35% or less it breaks away from the pack, climbs
  about 60 studs out of reach and waits for health to come back (65% or a 20 s
  cap) before it engages again. The status line shows `Healing: low health`.
- **Quest picker jump.** A missing `Data.Level` read (for example during a
  respawn) made the picker return the first quest in the table, which is how one
  wrong quest (`Area1Quest #3 Diamond`) was accepted. The last good level and
  quest are cached, and a missing or lower read keeps the cached quest.
- **Quest finished but never accepted again.** The farm now reads the game's
  quest tracker (`QuestWindow.Title_1`, e.g. `Defeat 8 Ice Cream Commanders
  (3/8)`). When it shows the goal reached (`8/8`), says complete, or is gone, the
  farm accepts the quest again after 1.5 s. While the tracker shows progress it
  does not call `StartQuest`, so progress cannot be reset.
- **Fallback found nothing in Third Sea.** The old fallback skipped every mob
  with 2000+ max health, and every Third Sea normal mob has 20k. A mob is now
  treated as a boss only when it has 100k+ health, is 200+ levels above the
  player, or has far more health per level than a normal mob (normal mobs have
  about 10 health per level; Cake Queen has 255k at level 2175). The Boss tab
  uses the same rule.
- **M1 missed the mob, or showed the hands swinging.** Silent M1 (on by
  default) sends the hit to the server through the game's own M1 remotes
  (`Modules.Net["RE/RegisterAttack"]` and `["RE/RegisterHit"]`, or the fruit
  tool's `LeftClickRemote`). There is no click and no `Tool.Activated`, so the
  hit lands and the hands do not swing. It covers Melee (with a fighting style
  tool in hand), Sword and Fruit; Gun mode has no silent remote and uses the
  normal swing with the animation stopped. If the mob's health does not drop
  twice in a row, the hub falls back to `Tool:Activate()` and a mouse click,
  and the swing animation is stopped at once. See **Attack modes** below.

## Fly

Fly (W A S D) flies with one connection, Space up, LeftCtrl down. Speed is
clamped to **400** everywhere; the default is 150. On a phone or a gamepad the
thumbstick steers too: with no key held, Fly reads the game's own move vector
(the PlayerModule control that still runs while `PlatformStand` is on, with
`Humanoid.MoveDirection` as the fallback), and a half-pushed stick flies at
half speed.

Fly does not stop itself. A death, a respawn, a fruit flight power, a hub
teleport or a stop button cannot switch it off: the connection stays on, waits
for a live body, and puts `PlatformStand` back every frame while the switch is
on. While a hub teleport or auto-flight steers the body, Fly leaves the
velocity to it and takes over again on arrival. With no key held, Fly holds the
hover altitude, so gravity or a power shove cannot drag the body down. Only
turning the switch off (or Destroy Hub) stops it.

## Look

Midnight X got a full visual pass in v1.16.0: a deeper near-black navy shell
with violet, cyan and pink accents, and a living background instead of a static
skin.

- the Midnight photo fills the whole window behind the content and slowly pans
  and zooms like a slow camera move; a dark gradient wash keeps text readable
- the same photo fills the header badge and the floating reopen button edge to
  edge, now larger with a soft glow behind the badge and a turning gradient ring
- the floating reopen (toggle) button starts in the top right corner, 16 px from
  the right edge and 56 px from the top - clear of the player list on PC and of
  the Roblox menu button on a phone. Drag it anywhere with the mouse or a
  finger; a drag never opens the hub, only a clean tap does
- two soft colour orbs (violet and cyan) drift behind the content
- the glow frame behind the window breathes, and its gradient, the window
  border gradient, the top strip, the logo ring and the reopen ring all turn
  slowly
- the sidebar sits on dark glass with a gradient edge line; the active row gets
  a violet-to-indigo fill, a growing marker on the left and a tile that pops
- cards have a glass sheen on the top edge, a gradient tick and rule, and they
  pop in one after another when a page opens
- accent buttons carry a light sweep on hover and click; plain buttons, grid
  buttons and selects lift on hover and press in with a bounce
- toggles are square check boxes on the right: a dark rounded square with a
  gradient border; when on it fills violet-to-pink, a white tick pops in and
  the box bounces on every click
- sliders have a rounded square thumb that grows and glows while dragged, and
  the value label bounces when the number changes
- notifications are coloured cards with a left edge bar, a round icon badge,
  a close button and a progress line that drains over the 4 seconds before the
  card slides away
- the status bar has a pulsing live dot; the level and beli pills bounce when
  their value changes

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
file. If an executor has cached an older copy, add `?v=1.19.2` to the URL or use
the jsDelivr mirror:

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/sayemvlogs131-afk/MIDNIGHT-HUB@main/MidnightHub.lua"))()
```

## Saved settings

The hub keeps your preferences in a small text file on the device, named
`MidnightHub_settings.txt`, when the executor has `writefile`, `readfile` and
`isfile`. The file is plain text, one `key=value` per line:

- saved (23 values): Notifications, Silent M1, Auto Accept Quest, Auto Attack,
  Player ESP, Mob ESP, Chest ESP, Fruit ESP, Anti AFK, Print Spy To Output, Walk
  Speed, Jump Power, Fly Speed, Aura Range, Attack Delay, Search Range, Bring
  Range, Attack Mode, Weapon, Stat Mode, Quest Line, Raid Chip and the Menu Key
  (by name, e.g. `MenuKey=F`)
- not saved: switches that move the body, attack or spend something (Auto Farm,
  Fly, Auto Collect Chests, Auto Stats, Auto Buso, Auto Ken, Bring Mobs, Auto
  Farm Boss, Auto Raid, Auto Buy Raid Chip, the Christmas features). They always
  start off,
  so a saved file cannot start a feature you did not ask for
- on load every value is checked and clamped to its slider range; a line with a
  wrong type, an unknown text value or a bad key name is ignored, and the rest
  still loads
- the file is written every 6 s when a saved value differs from the last save,
  and once more on Destroy Hub. The Settings tab has a Saved Settings card with
  the file status and a **Save Settings Now** button
- a reload (or the second load after Destroy Hub) shows the saved values in the
  sliders, toggles and dropdowns
- if the executor has no file functions the card says so and the hub runs with
  the defaults; nothing else changes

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
- speed **ramps in** (480 studs/s of acceleration) and **brakes** on approach
  (velocity drops to `distance x 1.5`), so the server sees a body accelerating
  and slowing like a player instead of one that jumps to cruise speed on the
  first frame and then has to be corrected
- it finishes 4 studs out and stops dead. There is no arrival snap, because a
  snap is a teleport, and teleports are what get a character kicked
- `PlatformStand` is set for the trip and always released afterwards, except
  while the Fly switch is on: then the Fly loop keeps the body in flight
- NoClip is always on, so terrain cannot stop the trip
- a newer teleport cancels the older one and `Stop Flight` cancels everything
- the frame budget scales with distance (about 1.5x the trip at cruise speed)
  instead of a fixed 60 seconds. That fixed cap is why long island trips used to
  stop half way and drop you into the sea: 15000 studs at 120 speed needs over
  two minutes, and the old cap allowed 7200 studs. Measured live: 9254 studs to
  Cake Island arrived in 82 seconds, 18 studs from the resolved spot
- a seated or anchored body is stood up and unanchored before the trip, and a
  flight that stops making progress for 1.2 s frees itself (stand up, unanchor,
  re-apply velocity with a small lift) up to four times, then reports `stuck` in
  `_G.MIDNIGHT_HUB_STATS()`
- long trips (over 1500 studs) first climb straight up to a cruise height of at
  least 450 (about 3 s at full speed), cross open sea there and only drop down
  near the destination. Live tests, Deep Forest to the North Pole (13,400
  studs): flown low over the water the body died half way; the high route
  reached y 442 within 6 s and crossed the sea at that height. Auto Farm Krampus
  flew North Pole to the Tree Portal at Deep Forest and landed on the portal
  (9 studs from it) with full health
- when the body dies or respawns mid-trip, the flight waits for the next
  character (up to 10 s) and carries on to the same target instead of ending
  and leaving the character in the sea
- a flight ignores new targets within 60 studs of the one it is already heading
  for, which is what stopped the farm stutter - unless it has not moved for two
  seconds, in which case the new request takes over

Why the earlier builds kicked: they moved the character with per-frame `CFrame`
writes and 80-stud `PivotTo` hops. Each of those is a teleport as far as the
server is concerned, and a teleport is what it reverts or kicks for. Neither
mechanism exists in this build.

`Teleport > Fly Speed` runs 40 to **400** studs per second, default **150**. If
you still get pulled back or kicked on a strict server, lower it further - the
hub cannot make a server accept a speed the game's own checks reject, it can only
stay under them.

### No Clip

NoClip is **always on**: there is no toggle any more. Every part of the character
stops colliding from the moment the hub loads - walking, flying, farming, standing
in a shop - and it is re-applied **every frame**, because a one-off write gets
reverted by the server (which is why noclip "did nothing" in some builds) and a
respawn hands you a fresh character with collisions back on.

Standing on the ground with collisions off would normally mean sinking through
it, so a **floor guard** runs every frame: a short ray down from the root finds
the floor under you and the vertical velocity is held at zero while you stand on
it. If the body already sank a little, it is lifted back with vertical velocity -
never with a position write. Off a ledge the ray finds nothing and you fall
normally.

### Walk on water

The water hold runs next to the floor guard, every frame you are alive and not
flying, and keeps the body on the surface with vertical velocity only:

- a part with `water` in its name (or water material) around the body gives the
  surface, so event maps with real water work too
- otherwise the held level is **y 4**, the sea surface in all three seas. The
  game's own `WaterBase-Plane` is the base of the water and follows the player, so
  it is not used as a surface
- solid ground within 20 studs below means you are standing on something, so the
  hold stays out of the way on islands, docks and boats
- a body below the surface is lifted back up at up to 60 studs/s, so falling in
  does not mean sinking to the bottom
- water is never treated as a floor: the floor guard ignores water parts, and the
  water hold ignores a ray that hits water, or the two would cancel each other

Measured in a live Third Sea client: the character walked across a water volume
and stayed at **y 3.7** for 11 seconds with health unchanged, while the water
base underneath is at y -20.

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
word `Fruit` in its name or by a doubled name such as `Dragon-Dragon`, so
`Dark Blade` still counts as a sword.

Silent M1 needs the right tool in hand: a fighting style for Melee (for example
Godhuman), a sword for Sword, a fruit for Fruit. Without a tool, or with a tool
of the wrong kind, the server drops the hit.

The M1 is **silent** by default: `Combat > Silent M1 (No Swing Animation)` is on.
The hit is sent to the server through the game's own M1 remotes and no hand
swing animation is played:

1. Fruit tools that have a `LeftClickRemote` child:
   `LeftClickRemote:FireServer(direction, combo)`, with the direction to the
   target and the combo 1 to 4.
2. `RegisterAttack` then `RegisterHit` through `ReplicatedStorage.Modules.Net`.
   Blox Fruits keeps `RegisterHit` virtual now: the real RemoteEvent is moved to
   a hidden folder, so the hub asks the game's own Net module for it
   (`Net:RemoteEvent("RegisterAttack", true)` and
   `Net:RemoteEvent("RegisterHit", true)`) and falls back to a raw child scan
   (`Modules.Net["RE/RegisterAttack"]` / `["RE/RegisterHit"]`, or the plain
   names) when the module cannot be required. The server wants a handshake
   token: the game sends
   `tostring(UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15)`
   once at startup from its own CombatUtil combat thread. The hub reads that
   thread (an upvalue of `Modules.CombatUtil.RunHitDetection` through
   `getupvalues`) and sends the game's real token. If the thread cannot be
   read, it sends its own token once as a fallback. Then for every swing:
   `RegisterAttack:FireServer(length, combo)` (length 0.25 s, combo 1 to 4) and
   `RegisterHit:FireServer(HeadOrRoot, hits, nil, token)` with the target's
   `Head` (or `HumanoidRootPart`) and a list of `{mob, part}` for every living
   enemy inside `M1 Range` (default 65 studs, slider 10 to 200). The list is
   capped at 65 studs because the server drops hits beyond that reach: live
   test with Godhuman landed at 10, 20, 30, 42, 49 and 60 studs and did
   nothing at 75 studs. The hub does not swing at a target farther than 65
   studs; the farm flies closer first. There is no click and no
   `Tool.Activated`, so the hands do not move.
3. Normal swing (`Tool:Activate()`, then the mouse-click chain: `mouse1click`,
   `mouse1press`/`mouse1release`, `VirtualInputManager` (`SendMouseMoveEvent`,
   `SendMouseButtonEvent` down and up), `VirtualUser:ClickButton1`,
   `VirtualUser:Button1Down`/`Button1Up`). This is the fallback when no silent
   method can be used.

Every attack mode uses the same chain, with the tool it picks for that mode:

| Attack mode | Silent method | Normal fallback |
|---|---|---|
| Melee (fighting style tool) | `RegisterAttack`/`RegisterHit` | `Tool:Activate()`, then a click |
| Sword | `RegisterAttack`/`RegisterHit` | `Tool:Activate()`, then a click |
| Fruit | `LeftClickRemote`, then `RegisterAttack`/`RegisterHit` | `Tool:Activate()`, then a click |
| Gun | none (guns have no M1 hit remote) | `Tool:Activate()`, then a click |

The bare-hand path (no tool in hand) sends the same `RegisterAttack`/`RegisterHit`
pair as a tool (`weapon = "none"` in `_G.MIDNIGHT_HUB_LAST_CLICK`), but the
server drops hits without a tool in hand, so Melee keeps a fighting style in
hand. In Gun mode
the first swing still tries `RegisterHit`; the health check then marks it dead
for Gun mode and the hub uses the normal swing with the animation stopped.

Steps 1 and 2 send the hit without playing a swing animation. On the normal
swing, any attack animation that starts in the next 0.5 s is stopped at once
through `Animator.AnimationPlayed`, and any attack-named track still playing
after the swing is stopped too. Idle, walk, run, jump and fall are never touched.

The silent hit is health-checked. After a silent hit the hub watches the target's
health for 0.6 s. If the health drops, silent M1 stays in use. If the health is
still the same after 0.6 s, that counts as one dry sample. Two dry samples in a
row mark that silent method dead for 60 s and the next swing uses the normal
swing instead; one dry sample can be a miss, so it only resets on the next hit.
The fruit remote and register-hit
methods are checked one by one, and dead methods are tracked per attack mode, so
a method that gives no damage with one weapon type (for example a gun) never
turns silent M1 off for another type. A target change, or a pause of more than
2 s before the next swing, clears the sample, so neither counts as a failed
silent hit. `_G.MIDNIGHT_HUB_LAST_SILENT_FALLBACK` records `{ method, mode, mob,
at }` for the last silent method that gave no damage.

With `Silent M1` off, the old path runs: `Tool:Activate()` first (it fires
`Tool.Activated` directly), then a click if `Activated` did not fire, with one
`Tool:Activate` retry 70 ms later.

Before each swing the camera is aimed at the target mob, and then turned the
extra few degrees that put the mob under the player's own cursor, because Blox
Fruits swings where the cursor points (`Mouse.Hit`). The turn is clamped to 35
degrees, so a cursor parked on the hub window cannot turn the camera away from
the mob.

The swing respects `Attack Delay` (default 0.03 s; slider 0.01 to 1 s, the
freeze floor is 0.01 s). The farm loop runs at 0.05 s per tick, so the delay is
what limits the swing rate. The old build sent `RegisterAttack(0.0001)` to a
remote the game no longer reads and listened for `Tool.Activated`, which the game
no longer fires for M1 - that is why Silent M1 gave no damage.

`_G.MIDNIGHT_HUB_LAST_CLICK` records what the last swing did: `{ method =
"register-hit" | "fruit-remote" | "activate" |
"mouse1click" | "mouse1press" | "virtualinput" | "clickbutton1" | "virtualuser" |
"activate-fallback" | "equipping", action = "silent-hit" | "activate" | "click" |
"none", confirmed = true | false, hits = number, silent = true | false, weapon =
"..." or "none" (no tool in hand), source = "forced" | "mode", mode = "..." }`. For the remote paths,
`confirmed = true` means the hit was sent without an error (the server sends no
reply); for the Activate and click paths it means `Tool.Activated` fired.

The weapon is equipped for you and clicked on the attack timer. Time spent
equipping does not consume the attack timer, so an equip can never eat a swing.
There are no
extra animations added; the tool just fires. If nothing matches the chosen mode
nothing is swung - there is no cross-mode fallback - so Melee can never pick up a
fruit or a gun. A specific weapon can still be forced with `Combat > Weapon`.

## Auto Raid

`Raid > Auto Raid` (not saved, starts off). One loop (`raid`, every 0.2 s) owns
the whole raid:

1. No microchip in the backpack or in hand: flies to the Mysterious Scientist
   in the raid room, then buys the selected chip with `RaidsNpc` `Check` then
   `Select` (`chip, currency, nil`). Live, the buy only works up close: 1400
   studs away the server returns nil, 55 studs away it answers with 1 or with
   its text (for example "[You must wait 01:55 to buy another Special
   Microchip.]", a 2 hour cooldown), which the hub shows on the `Raid:` line
   and retries every 20 s. The 9 basic chips (Flame, Ice, Quake, Light, Dark,
   Spider, Magma, Buddha, Sand) cost Beli; the advanced chips Phoenix and Dough
   cost Fragments. Old saved chip names that the game no longer sells are
   rejected and fall back to Flame.
2. Flies to the raid door `RaidSummon2`: Second Sea
   `Map.CircleIsland.RaidSummon2`, Third Sea `Map["Boat Castle"].RaidSummon2`,
   then `Boats.RaidSummon2`, and clicks it from about 6 studs (a click from 58
   studs does nothing; from 6 studs it starts the raid and uses the chip). The
   first `ClickDetector` is fired with `fireclickdetector` (or the first
   `ProximityPrompt` with `fireproximityprompt`). If no door is loaded the hub
   flies to the Raid Room (Second Sea: the raid door at -6540, 309, -4755, next
   to the scientist) and tries again every 6 s.
3. Raid running: the game's `Remotes.Raids` `OnClientEvent` (`StartTimer`,
   `Finished`) and the `PlayerGui.Main.TopHUDList.RaidTimer` HUD are watched.
   The hub fights the nearest living enemy (fly close, face, Silent M1). When no
   enemy is loaded it hops to `Workspace._WorldOrigin.Locations` `Island 1` to
   `Island 5` (one island every 5 s) until a wave spawns.
4. Raid finished (`Finished` event): the game pays the Fragments itself; the hub
   reads the `Data.Fragments` change and reports it ("Raid reward claimed: +N
   Fragments"). **Auto Leave And Claim Reward** (default on) then calls
   `Awakener` `Check` and `Awakener` `Teleport` to leave the Awakener room and
   return home. **Auto Awaken One Move** (default off) spends Fragments on the
   move `Awakener Check` offers only when that switch is on.
5. After 10 s the loop starts the next raid.

`Raid Actions` also has **Auto Buy Raid Chip** (buy when none is held),
**Buy Raid Chip**, **Start Raid Now**, **Teleport To Raid Room** and the live
`Raid:` status line. The buttons fly to the scientist or the raid door first,
and Auto Buy Raid Chip stands down while Auto Raid is on. The `raidchip` loop
uses the same buy helper.

Live check on v1.19.2: Auto Raid with no chip flew to the scientist from the
lobby and showed the 2 hour chip cooldown text from the server; Teleport To
Raid Room landed 3 studs from the live door. A full Auto Raid run (start,
waves, reward) is still to check on an account whose chip cooldown is over.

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
- **NoClip while farming**: collisions are off for the entire session (NoClip is
  not a toggle any more), so walls, terrain and the mob pile cannot block the
  approach or the fight. A floor guard holds the body on the ground underneath
  it, so it cannot sink through the map, and it is re-applied after a respawn
- if the mob is not spawned, flies to that quest's island so it streams in
- **boss quest with no boss**: when the quest target is not loaded or not in
  range, the hub falls back on the same tick to the nearest living **normal**
  NPC instead of standing there, and the status reads `Farming: <npc>
  (fallback)`. Bosses (100k+ health, 200+ levels above the player, or far more
  health per level than a normal mob) are never picked as the fallback, so it
  cannot send you into another boss, while Third Sea normal mobs (20k health)
  are usable. The quest target is re-checked every tick, so the moment the boss
  spawns the hub switches back to it by itself
- **survival**: at 35% health or less the farm breaks away and climbs out of
  reach, then resumes at 65% health (or after 20 s). The status line reads
  `Healing: low health`
- **quest tracker**: the farm reads the game's quest tracker and accepts the
  quest again when it is complete or gone, without resetting progress while it
  is active
- Teleport To Quest Mob, Accept Current Quest, Auto Collect Chests, live quest
  and farm status. The quest table reloads itself every 30 s
- Teleport To Nearest Mob flies you to the closest loaded enemy, which is faster
  than the quest walk when the spawn is behind you
- Session card: time in this server and how many mobs died while farming, with a
  reset button. The count runs while Auto Farm, Boss Farm or Kill Aura is on. A
  mob that streams out of range counts too, because the client cannot tell a kill
  from a despawn.

## Island travel

Island buttons use, in order:

1. **the game's own location marker** - `Workspace._WorldOrigin.Locations` holds
   the server's idea of where each island is (`Great Tree`, `Port Town`,
   `Hydra Island`, `Floating Turtle`, `Haunted Castle`, `Castle on the Sea`,
   `Tiki Outpost`, `Submerged Island`, `Mansion`, `North Pole`, ...). A marker is
   exact, live data and it beats any hand-typed coordinate.
2. **a map model** in `Workspace.Map`, matched by name (exact, then starts with,
   then contains; aliases under 4 characters are ignored so a short name cannot
   grab the wrong island).
3. **the saved coordinate** in the island table.

The chosen point is then pushed onto real ground with a **downward ray sampled
nine times**: the centre and rings at 20, 50 and 110 studs. Hits on walls, roofs
and tree tops (normal under 0.55) are rejected, and the flattest hit closest to
the island centre wins, so an island trip does not end on a roof or a cliff face.
Ray reach is per island: 800 studs by default, **2500-3000** for Hydra, Floating
Turtle, Great Tree and Submerged Island, and **3000/6000** for Skylands and Upper
Sky - the tall and sky islands are found instead of measured as empty air.

For markers that sit under water or inside the rock (Hydra's marker is at y -990,
Haunted Castle's at -133), the **nearest enemy spawn height** is used as the
surface, because NPCs only spawn where a player can stand.

Third Sea coordinates were re-read from a live client, not copied from a forum:
Great Tree `3036, 510, -7180`, Port Town `-610, 62, 6436`, Hydra
`5299, 1009, 345`, Haunted Castle `-9479, 175, 5700`, Deep Forest
`-12548, 342, -7487`, Tiki `-16642, 20, 435`, Submerged `10540, -2020, 9950`.
A point within 200 studs of the world origin, or more than 30000 studs from the
saved coordinate, is thrown away.

After the flight starts the hub keeps looking for the island for 10 seconds and
flies the last stretch if it appears, so a late-streaming island is still landed
on.

`_G.MIDNIGHT_HUB_RESOLVE("Great Tree")` returns `{x, y, z, live}` - where that
button would land - without moving the character.

A static check runs over all three seas: 41 islands, every entry with a real
position, no duplicate labels per sea, and all 48 quest-to-island links pointing at
an island that exists.

The **North Pole** event island is in the list for Sea 1 and Sea 2 (next to
Frozen Village and near Cursed Ship). Its live `North Pole` marker is used
first; the saved point is the neighbour island, so a missing marker still lands
beside the event. Sea 3 has it all year as Candy Island, which carries the same
marker. Live Third Sea check: the marker is at `-1133, 45, -14500`, the landing
point is on the island at about `-1133, 21, -14500`, and Santa Claus, Santa
Claws, Tree Elf, Greedy Elf, Magic Elf and the Candy Cane Quest Giver load
around it.

## Christmas (Update 31)

Blox Fruits Update 31 (24 December 2026) brought the Christmas event and the
Venom rework. The **Christmas** tab (after Boss) holds the event tools.

What the update added, as shown in the tab's Update 31 card:

- **Venom rework**: Hydra and the new Crawler form. Fruit shards from sea lairs
  unlock Crawler and the move upgrades.
- **Northern Dragon**: the third Dragon form, unlocked at the Mysterious
  Scientist on Castle on the Sea.
- **Sea lairs**: sail until the danger meter is full. New islands open into
  lairs that drop fruit shards and relics.
- **Chef subclass**: the NPC at the back of Tiki Outpost (Third Sea).
- **Christmas event** (24 December 2026 to 4 January 2027): Santa's present
  deliveries and Krampus for candy, gift boxes with decorations for the big
  tree, the Winter Gacha, and a free fruit every hour at the big tree on
  25 December.

The tab has:

| Card | What it does |
| --- | --- |
| North Pole | `Go To North Pole`, `Go To Santa Claus`, `Go To Tree Elf`, and a live label (refreshed every 6 s): North Pole entry of this sea, Santa here/far, Tree Elf here/far |
| Gift Boxes and Presents | `Auto Collect Gift Boxes` toggle, `Collect Nearest Gift Box` button, count label with the nearest distance |
| Krampus | `Auto Farm Krampus` toggle, `Go To Krampus Portal` and `Teleport To Krampus` buttons, and a live label (refreshed every 6 s): Krampus spawned or not, portal distance |
| Candy and Elves | `Candy: n  |  Elves: n` label |
| Update 31 | the update notes above |

How it works and what it cannot do:

- **North Pole**: `Go To North Pole` uses the game's `North Pole` location
  marker first. The event island only exists while the event is on, so in Sea 1
  and Sea 2 the button fails with a note when the marker is missing outside the
  event.
- **Gift boxes and presents** are found by name under Workspace (names like
  `GiftBox`, `Gift`, `Present`, up to three levels deep). Live Third Sea check:
  the boxes are `ChristmasGiftBox` models in `Workspace.ChristmasGiftBoxes` (49
  of them, spread over the islands), each with `Core`, `GiftBox` and `GiftShine`
  children and no `ProximityPrompt`. `Auto Collect Gift Boxes` flies to the
  nearest box, fires any prompt it has after landing, then drifts the body into
  the box for 1.5 s so the game's own touch pickup fires. A box still not
  collected 8 s after it became the target goes on hold for 60 s and the loop
  moves to the next box. The body is not moved by the drift while Fly holds it.
  Live test at the North Pole: the count went from 60 to 31 in about one minute;
  boxes the hub could not open were put on hold and skipped.
- **One shared scan** (`State.scanEvents`) finds everything the tab needs in a
  single walk of Workspace: the nearest gift box and the gift count, Santa
  Claus, Tree Elf, Krampus (mob or model), the Tree Portal and the living elf
  count. It is **skipped while the Christmas tab is closed** and no Christmas
  feature that needs it is on (auto-collect, Krampus farm travel), so a closed
  tab costs nothing. Opening the tab refreshes all labels at once; on the open
  tab the loop scans once every 1.5 s, with the 6 s status scan folded into the
  same walk. Auto-collect scans once a second while it is on. `State.EventScans`
  counts the walks, and `State.EventScan` holds the latest result. Live test
  (Third Sea): Farm tab with nothing on, 0 scans in 18.7 s; open Christmas tab,
  scans every ~1.56 s from one caller; auto-collect on with the tab closed,
  1 scan a second and gift boxes still collected.
- **Santa Claus, Tree Elf and Krampus** are found by name under Workspace too
  (`SantaClaus`, `TreeElf`, `Krampus`; spaces are ignored, because the live
  models are named `Santa Claus` and `Tree Elf`). The Santa and Tree Elf buttons fly to
  the NPC, fire its prompt if it has one and drift into it; dialogue choices
  still have to be clicked by you. `Auto Farm Krampus` never changes the Boss
  tab selection and never farms random mobs: while Krampus is loaded it flies to
  him and fights, and while he is not loaded it travels to the Tree Portal area
  (the `TreePortal` model under `Workspace.PortalBack` in Deep Forest, Third
  Sea, or the Deep Forest island point when the portal is not loaded yet) and
  waits there, retrying every 10 s. `Go To Krampus Portal` makes the same trip
  by hand, and `Teleport To Krampus` also works on his model when it has no
  `HumanoidRootPart`. The portal is opened by the Tree Elf after 10 Christmas
  Stockings and 30 Christmas Ornaments. Live Third Sea check: the Tree Portal
  sits at Deep Forest `-12609, 344, -7456`.
- **Candy** is read from any value in `LocalPlayer.Data` with `candy` in its
  name, or the `Candy` player attribute. If the game keeps it somewhere else
  the label says `Candy: not shown in player data`.
- **Elves** are living enemies in `Workspace.Enemies` with `elf` in the name.
- `_G.MIDNIGHT_HUB_CHRISTMAS()` returns what the tab sees right now: gifts,
  candy, santa, treeElf, krampus, northPole and northPolePosition.

This tab is checked in the mock harness (North Pole landing from the marker,
Santa prompt, gift box collection, Krampus target with the Boss tab selection
kept, labels) and in the live Third Sea game (North Pole landing, loaded NPCs,
gift box layout, Tree Portal position). The
event object names are read from the live game at run time, so check the labels
in game: if a count stays 0 while you stand next to the object, the live name is
not in the list yet.

## Other tabs

- **Combat**: Kill Aura, Silent M1 (No Swing Animation), aura range, attack delay
  (0.01 to 1 s), M1 range (10 to 200 studs),
  attack mode, weapon picker (the list refreshes when clicked), Equip Best Tool,
  auto Buso, auto Ken, Buy Buso, Buy
  Ken, Buy Soru, auto stats
- **Fruit**: fruit roll, teleport to fruit, a live "Found" label that scans on
  its own, Buy From Cousin, Check Fruit Stock
- **Boss**: bosses loaded near you (the list refreshes each time the dropdown is
  clicked), auto boss farm, Teleport To Boss
- **Christmas** (Update 31): North Pole, Santa Claus, Tree Elf, gift boxes and
  presents, Krampus, candy and Elves, and the update notes. See above for how it
  works
- **Raid**: Auto Raid, Auto Leave And Claim Reward, Auto Awaken One Move, the
  game's 11 raid chips (9 for Beli, Phoenix and Dough for Fragments), Auto Buy
  Raid Chip, Buy Raid Chip, Start Raid Now, Teleport To Raid Room, live Raid
  status line. See Auto Raid above
- **Islands**: every island of the current sea, Rescan Map. See below for how the
  landing point is chosen
- **Visuals**: player, mob, chest and fruit ESP
- **Teleport**: cursor, saved waypoint (save / go / clear), coordinates box
  (`1024, 120, -338`), player, walk speed, jump power, server hop, rejoin, the
  fly controls and `Reset Speeds`

### Speed limits

Every speed control is clamped in one place, so a slider, the flight engine and
the character can never disagree:

| Setting | Range | Default |
| --- | --- | --- |
| Walk Speed | 16 - 300 | 16 |
| Jump Power | 50 - 300 | 50 |
| Fly Speed | 40 - 400 | 150 |

A one-second sync loop pushes the slider values onto the humanoid (including
after a respawn), which is what stops the "slider says 300, character moves at
16" drift. `Reset Speeds` puts all three back to the defaults.
- **Misc**: anti AFK, FPS boost, reset, destroy, session info
- **Settings**: menu key, notifications, hide window, saved settings card (file status and Save Settings Now)

## Interface

Two-column dark window, purple to cyan and pink, with the Midnight photo behind
the content and the same photo in the header badge and the floating reopen
button.

- responsive: the window is 660x486 on a desktop and 600x470 on a small screen,
  and a fit-to-viewport scale keeps it fully on screen down to a 0.5x phone
  viewport, so nothing is ever cut off. On compact screens rows, buttons and tabs
  grow from 29-30 px to 32-34 px so they can be tapped
- header with logo badge, three-colour wordmark, sea pill, level pill, beli pill
  and one rounded pill holding the minimise "-" and close "X" buttons
- twelve tabs in the sidebar, each with its own colour pair: the icon tile, the
  filled active row and the rule under the page title take that tab's colours
  (Farm green, Combat red, Christmas ice blue, Dev yellow and so on), with a
  left marker on the active row. All twelve rows fit on a desktop; on a compact
  screen the sidebar scrolls with a thin accent scrollbar, so the last tab is
  never cut off
- a glowing frame behind the window that follows it while dragging
- cards with a gradient tick before the bold title, section headings, gradient
  sliders, square toggles, live dropdowns
- animated toggles that stay in sync when a feature stops itself (square check
  boxes with a popping tick), press feedback and a light sweep on every button,
  hover glow, a thumb that grows while a slider is dragged
- the top accent bar's gradient rotates the whole time; the window border, the
  glow, the logo ring, the reopen ring, the two colour orbs, the photo pan and
  the live dot move in one light animation loop. The loop sleeps while the
  window is hidden, so a closed hub costs no animation work
- switching tabs slides the page in from the right, scales it slightly and pops
  the cards in one after another
- opening scales the window up with a bounce and fades it in; hiding shrinks it
  and pops the reopen button in
- the reopen button sits at the top right (16 px from the right edge, 56 px from
  the top) and can be dragged anywhere with the mouse or a finger; it is clamped
  inside the screen, keeps its place across hide/show, and re-clamps after a
  rotation or a resize
- notifications slide in from the right as coloured cards with a tinted border
  gradient, a round icon badge, an "x" close button and a progress line
- status bar with sea, mobs in range, quest count, FPS and ping

## Notes

- Auto farm needs `ReplicatedStorage.Quests`; every Blox Fruits place has it.
  If it is ever missing the tab says `no quest data`.
- Mobs must be streamed in before they can be hit. `Bring Mobs` and the island
  fallback both exist for that reason.
- Chest farming touches the chest part. Current Blox Fruits chests are Parts
  (`Chest1`, `Chest2`, `Chest3`) under a loaded island: in its `Details` folder,
  directly in an `IslandChunks` chunk, or in a `Chests` folder inside a chunk
  (Tiki Outpost and Waterfall use that layout). Auto Collect Chests lists those
  parts and the display models in `Workspace.ChestModels`, counts each loaded
  chest once (a display model on a real part is the same chest), flies to the
  nearest active chest, then drifts the body into it so the game's touch pickup
  fires. A part counts only when `CanTouch` is true and `IsDisabled` is not
  true. Parked parts in `ReplicatedStorage.Unloaded.Chests` are not listed.
  A chest that is not collected 3 seconds after arrival is skipped for 20
  seconds and the loop moves to the next nearest chest; a target older than
  14 seconds is dropped the same way. A `ProximityPrompt` call is kept for old
  layouts. The chest scan runs while the Farm tab is open on screen or Auto
  Collect Chests is on; with the Farm tab closed and the feature off the loop
  does no scan.
- Each ESP switch owns its highlights: turning Player ESP off while Mob ESP
  stays on removes the player highlights at once (before, they stayed on screen
  until all four ESP switches were off).
- Destroy Hub disconnects every service connection the hub made (input, Idled,
  RenderStepped, camera resize, window move) and drops its global handles, so a
  destroyed hub does not stay in memory and a reload does not stack handlers.
  Session kills now also count during Auto Farm Krampus, and old mobs seen
  before farming was armed are never counted later.
- The HUD (level, beli, mob count, session line) stops reading game data while
  the window is hidden and refreshes on the next second after it is shown.
- Loop watchdog: all background loops (farm, raid, haki, stats, chests,
  Christmas, fruit, quests, raid chip, ESP, animation, bring, noclip, speed
  sync, session,
  HUD, spy drain, settings, watchdog) run inside a protected wrapper. An error in
  one pass is kept in `State.LoopErrors`, prints one warning, and the loop
  starts again one second later, so a single error cannot stop a loop for the
  rest of the session. A small watchdog loop checks every loop heartbeat and
  records a loop that stops ticking in `State.LoopStalls` with a warning.
  `_G.MIDNIGHT_HUB_LOOPS()` shows ticks, errors, restarts and stall state for
  every loop.
- Scan gating: the fruit scan walks Workspace only while the Fruit tab is open
  on screen or Fruit Roll is on. The ESP loop does no scan and no highlight work
  while every ESP switch is off; while any switch is on it keeps running with
  the window hidden too, because the highlights are drawn in the game world.
  The raid chip scan walks the backpack and character only while Auto Buy Raid
  Chip is on, the sea has raids and the body is alive (one scan every 6 s). The
  quest table refresh (30 s) is skipped while the window is hidden and no farm
  feature is armed (Auto Raid also keeps it awake).
- Remote Spy is on by default and is the only part that installs a hook. Turn
  its switch off on the Dev tab to stop the prints and the list, or turn only
  **Print Spy To Output** off to stop the output prints when the game lags (the
  list keeps logging). The rest of the
  hub uses the game's own quest table and the same remote calls its scripts use,
  so it needs no hook.
- Unpacking the protected build costs about 0.25 s once, at load time, and nothing
  afterwards (measured in plain Lua 5.4 with native integer bit ops).
- `_G.MIDNIGHT_HUB_STATS()` returns kills, elapsed seconds, whether a flight is
  running, how many flights started, frames in the last flight, the distance it
  ended at and any flight error - next to `_G.MIDNIGHT_HUB_STATE`,
  `_G.MIDNIGHT_HUB_DESTROY`, `_G.MIDNIGHT_HUB_TELEPORT(x, y, z)`,
  `_G.MIDNIGHT_HUB_RESOLVE(islandLabel)`, `_G.MIDNIGHT_HUB_CHRISTMAS()`,
  `_G.MIDNIGHT_HUB_LOOPS()` (ticks, errors, restarts and stall state of every
  background loop) and `_G.MIDNIGHT_HUB_SWING()`, which swings once with the
  current Attack Mode and returns the last-click table.

## Disclaimer

Private and educational use. Using scripts in Roblox can violate the Roblox
Terms of Use and may get an account banned, and the fly travel and mob bring
features are exactly the kind of behavior that can. Use it at your own risk.
Midnight Hub is not affiliated with Roblox or the Blox Fruits developers.
