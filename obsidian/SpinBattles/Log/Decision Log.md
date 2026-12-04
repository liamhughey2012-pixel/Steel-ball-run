---
tags: [log]
updated: 2026-11-22
---
# Decision Log
| Date | Decision |
|---|---|
| 2026-11-22 | Second Brain created; moved to HTML, then to this Obsidian vault |
| 2026-11-22 | No place file yet, so systems are drop-ins with [[Combat Adapter]] as the single integration point |
| 2026-11-22 | Green ball = Steel Ball; orange studded = Wrecking Ball |
| 2026-11-22 | Tusk built on the existing framework (one combat path), Act by Act; Act 1 first |
| 2026-11-22 | Stands render client-side from the replicated `TuskAct` attribute (no server cost) |
| 2026-11-22 | Unfinished Acts are shown as IN DEVELOPMENT, never as working buttons |
| 2026-11-22 | The map is a one-time builder tool, so the result is editable parts saved in the place |
| 2026-11-22 | NPCs are invulnerable, talk via ProximityPrompt, and share one 0.5 s brain loop |
| 2026-11-22 | Ultimates awaken Tusk to the next Act (Awaken mode); death resets to Act 1 |
| 2026-11-22 | Acts 2–4 Stands are procedural first passes until reference images arrive |
| 2026-11-22 | Johnny Joestar card in the top left, live avatar portrait by default |
| 2026-11-22 | Map upgrade: landforms, railway, mine, oasis, horses, moving life (client-only) |
| 2026-11-22 | Character card became a dropdown roster (Johnny playable; Gyro in development) |
| 2026-11-22 | Tusk Act 1 uses the owner's Creator Store model 8768080824; loaded scripts are stripped for safety |
| 2026-11-22 | Slower ultimate progression: per-Act meter gain + 45 s lock after each awakening; Studio refill off |
| 2026-11-22 | Act 1 and Act 2 Stands rebuilt from the owner's images; Act 1 store model is optional (AssetId 0 by default) |
| 2026-11-22 | Stand previews are rendered outside Studio with tools/preview (Roblox maths stand-in + ray tracer) |
| 2026-11-22 | Act 3 and Act 4 Stands rebuilt from the owner's images |
| 2026-11-22 | Act 1 default look is the blue/cyan Mascot (owner's description); the pink Classic look stays as an option |
| 2026-11-22 | Both scripts check they are in the right kind of script and explain the fix if not |
| 2026-11-22 | Act 1 back to the pink Classic look by default (owner re-sent the drawing); Mascot kept as an option |
| 2026-11-22 | Johnny's nails: cyan glow + spinning blue Spin whirls |
| 2026-11-22 | Gyro Zeppeli playable with a Steel Ball moveset (reuses the Tusk ability system as Act 5) |
| 2026-11-22 | Golden Spin (R for everyone) removed; its hit feedback and settings button kept in new modules |
| 2026-11-22 | Gyro's Wrecking Balls replaced by Spin Tornado |
| 2026-11-22 | Separate procedural animation sets for Johnny (finger guns) and Gyro (ball thrower) |
| 2026-11-22 | Gyro's look built from parts (hat, hair, striped outfit) since no catalog ids were given |
| 2026-11-22 | Attack poses now twist, lean and dip the whole body; poses checked on a stand-in R15 rig |
| 2026-11-22 | Gyro outfit removed (player keeps own clothes); hat rebuilt from the owner's pictures with goggles |
| 2026-11-22 | Ball Breaker visuals: Golden Rectangle charge, Ball Breaker spirit, inward pulses, energy pillar |
| 2026-11-22 | Animations: support AnimationConstraint joints, warn when no joints, hold poses slightly longer |
| 2026-11-22 | Tusk Awakening rebuilt: screen darkens, stacked magic circles, 8 cyan nails orbit and fly out, pillar + ground cracks + starburst |
| 2026-11-22 | VFX polish for Johnny and Gyro: crescent M1 slashes, impact stars on every hit (cyan/green by attacker), finisher and ultimate ground cracks |
| 2026-11-22 | Gyro: Steel Ball Throw gets a glow, spiral trails, afterimages, a release ring and drilling ripples; Spin Tornado gets spiral strands, a wind body, a ground swirl, flying debris and sparks |
| 2026-11-22 | Map upgrade 3: river with waterfall, covered bridge, railway trestle, gold camp, Dustwater ghost town, Lucky Horseshoe Ranch, Fort Dust, signpost, 8 NPCs |
| 2026-11-22 | Spin Vibration visuals rebuilt (charge, spiral, zigzag vibration lines, ripples, cracks) |
| 2026-11-22 | Move HUD rebuilt as a battlegrounds hotbar: drawn move icons, cooldown drain + ready flash, charge bars, ULT card with glow/shine, combo counter, toast pills, ゴゴゴ banner |
| 2026-11-22 | Fixed glowing charge orbs that never disappeared (Act 3 ultimate, Ball Breaker windup and vortex) |
| 2026-11-22 | Steel Ball Throw bounces off walls (3 bounces, +2 damage per bounce, faster each time) |
| 2026-11-22 | Animation engine upgrade: eases (In/Snap/Back/Sine), impact shake, elbows + legs + forward lunge, mirrored poses, breathing idle, smooth settle; every move re-keyed |
| 2026-11-22 | Diego Brando / Scary Monsters added as character 6 (from the owner's raptor and Diego pictures): claw combo, Raptor Pounce, Dino Infection, Scary Monsters raptor form with Kinetic Vision, Raptor Pack ultimate |
| 2026-11-22 | Blocky (classic Roblox) look for the Tusk Stands, the Scary Monsters raptor and Diego's tail (SpinShared.Blockify, TuskConfig.BlockyModels) |
| 2026-11-22 | Tusk Act 2 uses golden-ratio visuals (Golden Rectangle + spiral) instead of portals; moves renamed; golden spiral construction fixed (also improves Gyro's Ball Breaker) |
| 2026-11-22 | Scary Monsters slashes are blue |
| 2026-11-22 | Dino Infection turns the victim into a dinosaur in their avatar's colours that Diego commands for 10 s (25 s cooldown on hit) |
| 2026-11-23 | Raptor Pounce fixed: the leap is flown by the owning client (smooth arc), the server decides the landing spot and damage |
| 2026-11-23 | Tusk Stands look like Tusk again: signature round shapes kept smooth, other big round pieces become stepped voxel-round shapes |
| 2026-11-23 | Tusk Act 1 reshaped to match the drawing (leaf ears, fanned heart legs, frills); Act 1 stays round |
| 2026-11-23 | Pink energy aura on every Tusk Stand |
| 2026-11-23 | Gyro's Stand named Ball Breaker; the Ball Breaker figure rebuilt from the owner's picture |
| 2026-11-23 | Pork Pie Hat Kid (Wired) added as a playable character, from the owner's pictures and description |
| 2026-11-23 | All Stands mostly blocky: every Tusk Act and Ball Breaker use boxes / stepped voxel-round shapes; only eyes stay round |
| 2026-11-23 | Each character is its own script (core Spin_Server/Spin_Client + a Server and Client ModuleScript per character in SpinCharacters folders); the map is its own script too |
| 2026-11-23 | Johnny moved back into the core scripts so Spin_Server / Spin_Client work on their own; the other characters and the map stay as optional extra scripts |
| 2026-11-23 | The SBR map moved back into Spin_Server (it went missing when it was an optional script) |
| 2026-11-23 | Character menu: Tusk Act rows removed (one row per character); characters whose scripts are not installed show NOT INSTALLED |
| 2026-11-23 | M1 animations polished for every character: coil before the strike, a stepping strike with overshoot, a short hit-stop hold, then follow-through |
| 2026-11-23 | Sandman (In a Silent Way) added, built from the description; sounds are blocky 3D written words |
| 2026-11-23 | Stand-user NPCs (StandBots) fight players with real character movesets |
| 2026-11-23 | Tusk looks like Tusk again: each Act keeps its signature curved pieces smooth (egg body, ears, ear discs, round body, helmet); the rest stays blocky |
| 2026-11-23 | Practice dummies restyled as burlap training dummies (stitched face, straw, chest target) |
| 2026-11-23 | Combat UI: enemy health bar on hit, red damage edges; hit sparks, shock rings, camera kick, bigger damage numbers; layered M1 swipes |
| 2026-11-23 | Stand-user NPCs scattered round the map (6, at landmark spots checked clear of buildings) |
| 2026-11-23 | Block (F) and Dash (Q) for every character: guard bar, guard break, perfect block, dash i-frames; NPCs use them too |
| 2026-11-23 | Bounty board by the spawn (owner's design): wanted-poster UI, accept/decline, tracker + target marker, Cash and kill streaks in leaderstats |
| 2026-11-23 | Tusk Act 1 rebuilt from the owner's Studio screenshots (smooth lilac, bat-wing ears); bounty Accept button bug fixed |
| 2026-11-23 | Bounty posters show NPC faces (live viewport); the Accept/Decline card sits on its own top layer |
| 2026-11-23 | Bounty board UI polished: framed board, tabs, cash, richer posters, contract card with ACCEPTED stamp |
| 2026-11-23 | Sandman walks 30% faster (Registry WalkSpeed); Mountain Tim (Oh! Lonesome Me) added, also as an NPC and bounty target |
| 2026-11-23 | Character-script loader only loads real character scripts (Gyro_Server etc.), not other *_Server modules; print/warn captured at the top of the bundles |
| 2026-11-23 | Mountain Tim reworked: victim body-split, Split Dodge counter (CombatAdapter.DodgeHandlers), Split Barrage reel; braided rope, knotted lasso, real body-part pieces |
| 2026-11-23 | Hot Pants (Cream Starter) added from the description: flesh spray/seal/mend, Flesh Storm cocoons; also an NPC and bounty target |
| 2026-11-23 | Mountain Tim bug fixes: split body stays hidden (camera-proof) and restores faces exactly, hats ride the pieces, Split Dodge holds still + safe counter spot, gentler pulls, NPC lasso ropes |
| 2026-11-23 | Hot Pants always holds Cream Starter in her hand (hip can removed); new animations (can shakes, spray sweeps, lunge seal, body-spray mend) |
| 2026-11-23 | Character selection redesigned: CHOOSE YOUR FIGHTER screen (themed tiles, status badges, details panel with moves + keys, SELECT) |

## 2026-11-23: Character menu back to the dropdown; balance pass
- The full-screen CHOOSE YOUR FIGHTER screen was reverted at the user's request. The top-left card + dropdown is back, polished: a colour badge with initials, name, Stand, and a status chip on each row; hover highlight; the whole row is clickable; your character is outlined and listed first; the list closes after picking.
- Balance target: abilities roughly 1.5 to 2.5 damage per second of cooldown, ultimates 24 to 34 on one target (Tusk Act 4 stays stronger, since it's earned).

| Character | Change | Why |
|---|---|---|
| Johnny Act 1 | Tusk Jab 3 → 3.5 | starter combo was below everyone else |
| Gyro | Steel Ball cd 5 → 6, return 5 → 4, bank bonus 2 → 1.5; Ball Breaker ticks 2 → 1.5, burst 14 → 12 | throw was ~4 dmg/s; ult was ~44 |
| Diego | Scary Monsters lasts 8 s (was 10) | ~40% uptime on a big buff |
| Pork Pie | Wired Hook 6 → 7; winch slam 14 → 16 | lowest damage kit |
| Sandman | Sound Trap cd 5 → 7; walk speed 1.3 → 1.25 | traps came back too fast; still the fastest runner |
| Mountain Tim | Split Barrage cd 7 → 8 | 15 damage every 7 s |
| Hot Pants | Flesh Mend heal 22 → 18, cd 14 → 16 | too much sustain |
| Blackmore | Cage slow 30% → 45%, cuts 2.5 → 2; storm radius 22 → 18, ticks 2 → 1.5 | cage could do 25+; storm was the biggest AoE in the game |

## 2026-11-23: UI and bounty board broken in the pasted game (fixed)
- **Cause:** the In a Silent Way update made `SandmanVFX` require `TuskStandModels` through `ReplicatedStorage:WaitForChild("SpinShared")`.
  - The bundler only rewrote `Shared.X` / `script.X` requires, so that line shipped as-is.
  - In the pasted install there is no SpinShared folder, so it waited forever.
  - That froze `TuskController.init`, and everything after it never started: the character card, combat UI, defense UI and the bounty UI.
- **Fixes:**
  - SandmanVFX uses `Shared.TuskStandModels`.
  - The bundler rewrites `WaitForChild("SpinShared").X` requires too, and **refuses to build** if any runtime code still mentions SpinShared.
  - Character (act) modules load in `pcall`, so one broken character can't take the game down.
  - Every core system starts in its own `pcall` (`__start`).
- **Also found:** the bundle start-up (hand-written in build_bundles.py) never started `WeatherService` / `WeatherClient`, so it never rained in the pasted game. Both are added now, and the bundler **fails the build** if the source `init.server.lua` / `init.client.lua` starts a system the bundle doesn't.
- **Lesson:** smoke tests ran the source modules, not the built bundles. The new build-time guards cover the two ways the bundles drifted from the source.

## 2026-11-24: un-rewritable require caught before it shipped broken
- BountyService loaded CorpseService with `pcall(require, script.Parent.CorpseService)`. The bundler only rewrites `require(script...)`, so in the pasted install it would have indexed a missing child of ServerScriptService. That throws outside the pcall and breaks the bounty board's list. It was caught by the old bounty test the same session; the fix was re-sent.
- Fix: `pcall(function() return require(script.Parent.CorpseService) end)`, which the bundler rewrites to `__require`.
- **New build guard:** build_bundles refuses any `require, script` / `require(script` left in a module after rewriting.

## 2026-11-28: Gyro cutscene end frame rebuilt
- The final grin frame was a grey block face with a small cheek eye and a flat mouth. It's now a full face built from welded parts: almond eyes, a nose, a bigger cheek eye, a wider grin, jaw studs, hatching and hair. The camera is a closer, tilted shot, compared against the clip's last frame.
- The test mock has no `head.Color`, so the face falls back to a default skin colour.

## 2026-11-28: Jolyne Cujoh + Stone Free (Act 34)
- Moveset built around string: a lasso that either reels an enemy in or zips her to a wall; a ground web that catches and slows; Unravel (an iframe string dash that binds everyone passed); and an ultimate that binds, reels in and rushes one target.
- Her animations use the `JL` prefix. The first draft used `JO`, which overwrote Joseph's stance, M1 and web animations. That led to a new duplicate-key guard in build_bundles, which also caught Tooru's `T_M1_*` overwriting Mountain Tim's.

## 2026-11-28: Jolyne + Stone Free restyled to the reference art
- Jolyne: blonde hair with dark green buns, and a dark top and trousers covered in a pale diamond lattice (diagonal lines clipped to each face, so the part count stays low). Lime lips, wristbands.
- Stone Free: glossy cyan with rivets, slate shoulder pads, grey striped joints and hands with gold rings, green sunglasses and a three-ridged helmet.

## 2026-11-28: Weather Report (Act 35)
- Built around the existing server rain: Lightning gets ×1.5 and chains while `SpinRaining`, and Heavy Weather starts a 25 s rain if none is falling (it only ever ends its own rain).
- Heavy Weather is the snail rainbow: a slow + damage over time with a shell on the victim's back, rather than an outright stun.
- Cloud Suit is a new damage-taken multiplier in `CombatAdapter.dealHit` (`CloudSuitUntil` / `CloudSuitResist`).
- No reference images were sent, so the look is a first pass.

## 2026-11-28: Weather Report's outfit matched to the reference
- The cloud cap became the white fluffy hood-hat with two gold horns, and the grey top became a dark navy top torn full of holes (skin patches with dark rims).

## 2026-11-28: Enrico Pucci + Whitesnake (Act 36)
- Disc theft uses the existing `SilencedUntil` attribute (from Josuke's corpse move), which TuskService and StandBots already respect, so no new combat code was needed.
- Moveset: Stand Disc (silence), Melting Fog (an area slow + damage over time with a misty screen), Command Disc ("STOP." freeze), and Disc Extraction (a big hit + 8 s silence + slow).

## 2026-11-28: Green Baby + C-Moon (Act 37)
- The Green Baby spawner lives in the Pucci pack (started from Pucci.Init), so games without Pucci never spawn babies. The highlight and prompt are client-side and only for Pucci players, and the server re-checks that the taker is Act 36.
- C-Moon's remote control reuses John Rod's server-owned steering (`Steer`, `StandRemotePos`) with no range limit, and floats over walls instead of stopping.
- R needed a new input. A generic `Special` request was added to TuskService, and the Pucci client binds R only while you're C-Moon (priority 3000), so the Spin charge keeps R for everyone else.
- Gravity Flip reads the aim: steep up = UP, steep down = DOWN, else SIDEWAYS along the aim. Each caught enemy gets a LinearVelocity, removed when they leave, then a crash hit when gravity snaps back.

## 2026-11-28: Made in Heaven (Act 38) and the way to get it
- The way follows the story: a secret gravity point (only the C-Moon player sees it), then the fourteen words spoken standing still. A hit, stepping off or losing C-Moon breaks them. This makes it a risky, interruptible channel that other players can contest, without telling them where.
- HeavenService is started by the Pucci pack like the Green Baby. No point is handed out during the ascension cutscene (`HeavenToken`), so a fresh beacon doesn't flash up in it.
- The ultimate's cutscene holds the targets for its 3 s windup (a 0.1-damage, unblockable stun), so it can't be dodged out of while the cutscene plays.

## 2026-11-28: C-Moon gravity menu + wall walking; Made in Heaven restyled
- Gravity Flip now asks for a direction in a menu rather than reading the aim. Your own body follows that gravity, using a small client-side gravity controller. A full custom character controller was out of scope; PlatformStand plus constraints is enough to stand and walk on walls and ceilings for 10 s.
- The screen turn restores the camera script's CFrame before it runs each frame, so the default camera's mouse-look state never sees the rotated frame (otherwise it would feed back and spin).
- Made in Heaven was rebuilt as the rider-on-a-horse from the reference art: gauges, green wire, feathers, gold bridle, red reins and a gold tail.

## 2026-11-28: Ultimates don't refund the meter; race reworked
- Ultimate hits used to feed `addUlt` (0.9 per damage), so a big ultimate could refill a good part of the next. Now a 10 s no-gain window starts when the meter is spent.
- Race: checkpoints removed. Progress is measured by projecting each rider onto the stage route (searching a few legs ahead, within 70 studs of the road), which makes shortcuts count. The finish needs 80% progress, so you can't skip a stage.
- Combat is off in stage 1 (an attribute check in `canBeHit`, so it covers every character's moves and the jockeys' whips alike).
- Jockeys: 3 defenders with grudges, plus brawlers who only fight other jockeys, so NPCs fight each other and only fight players who started it.
- Obstacles and shortcuts are built per stage in `RaceService.buildExtras` (the course folder), not in RaceMap, so they work on both the race map and the main-map course.

## 2026-11-28: C-Moon wall walking (passive) + Spiral Heights
- Wall walking is automatic: a short ray along your walking direction. A wall (|normal.Y| < 0.35 from the ground; > 60 degrees off your current "up" from a surface) turns your gravity to it. Slopes don't count, so dunes don't flip you.
- Switching surfaces reuses the controller without tearing down the camera hooks, so the screen blends from the old "up" to the new one instead of snapping back level first.
- Spiral Heights was placed at the only fully clear 140x140 patch the occupancy scan of the built map found (south-east corner). It's a separate model added at start, so places with an older saved map get it too.

## 2026-11-28: C-Moon moveset upgrade; Made in Heaven ultimate cutscene; build guard
- C-Moon: the M1 finisher flips gravity, Inversion flips the victim's screen (a camera roll on THEIR client, via the `CMoonInvertedUntil` attribute, so it works on any character), Center of Gravity pulls then flings, and New Moon has a cutscene, a crescent moon and craters.
- Made in Heaven's ultimate has a 5-shot cutscene (wind-up 3.0 → 3.8 s).
- A test caught `pushOn` being called from the M1 before its `local function` (a nil global at that point). New build guard: build_bundles fails if any local function is called above its definition (block comments are stripped first).

## 2026-11-28: Green Baby cutscene rebuilt (6.5 s → 10 s)
- Six beats following the story: the baby crawls in, he lifts it, it unwinds into a DNA helix into his chest, Whitesnake sheds its letter skin, the husk shatters to reveal C-Moon, then gravity turns over under the crescent moon. `GreenBaby.CutsceneTime` = 10 keeps the server's untouchable window and the switch to C-Moon in step with it.

## 2026-11-28: Diavolo ultimate cutscene; Chariot Requiem cutscene rebuilt
- Diavolo's ultimate wind-up went from 0.6 to 2.8 s for a 4-shot cutscene. The targets are held (a 0.1-damage, unblockable stun), so it can't be walked out of, and Diavolo has iframes during it.
- Chariot Requiem: 7 shots, 11.4 s. ArrowService now delays Polnareff's switch to Act 24 until the armour shatters (3.8 s) and protects him (iframes, Armored, locked) for the whole cutscene. The cutscene length comes from the server (`Time` on the event).
- Caught by the tests: a config edit had put a comment mid-line and commented out Diavolo's ultimate Radius / MaxTargets / Gap. Fixed.

## 2026-11-28: Jotaro and DIO time-stop cutscenes
- Both ultimates now open with a 4-shot cutscene: his face, the Stand's eyes, the stop (an inverted sphere, a clock whose hands race then freeze, colour draining away) and a wide orbit with dust frozen mid-air. Wind-ups: Jotaro 0.7 → 2.6 s, DIO 0.8 → 2.8 s. Both have iframes during the wind-up, cleared when it ends.
- DIO's road roller gets its own short shot (looking up from the ground) on his screen.
- Config switches: `Cutscenes.StarPlatinumTheWorld`, `Cutscenes.ZaWarudo`, `Cutscenes.RoadRoller`. Only the user sees the cutscene; everyone else sees the old label. It won't replay within 8 s.

## 2026-11-29: The World Over Heaven; four new places; Second Brain redesign
- **The World Over Heaven (Act 39)** for DIO, reached with 3 Saint's Corpse parts. The corpse was chosen because it's already in the game, it's contested, and he drops the parts when he dies, so the form has a real cost. It reverts to Act 21 on death through the usual StartAct reset.
- DIO's time stop was moved into `Dio.timeStop(S, player, state, opts)` so Over Heaven's longer stop uses the same freeze, thaw and projectile code. The DIO test output is identical before and after.
- **Map:** DIO's Mansion, the Colosseum, the Prison and the Launch Site, placed in free patches found by scanning the built map. They are built before the desert detail pass so no clutter lands inside them. The bundle start code adds them to saved maps.
- **Heaven point:** Pucci's gravity point is now the Launch Site's rocket pad, as in the story's Cape Canaveral (`Heaven.UseLaunchSite`). The random far-out spot is the fallback.
- **Second Brain page redesign:** a dashboard with the roster by Part, built from TuskActRegistry, the latest decisions and the systems. It also gets a folder sidebar, `/` search, syntax-highlighted code with Copy buttons, an "On this page" outline with backlinks, and a phone drawer.

## 2026-11-29: The World Over Heaven and Heaven DIO restyled from art
- The Stand was rebuilt from scratch to match the art (it had been a recoloured The World with wings and a halo). It now has a lavender body, ribbed yellow straps, a white ribcage, a white mask head, a gold hip disc and yellow boots.
- DIO in Act 39 gets his own outfit (`OverHeavenOutfit`) instead of the Part 3 one. `DioOutfit.Acts` is back to `{21}`. It has a lavender skin overlay (it hides the face decal), a blond mane, a diadem, a gold broad collar with a "D", white robes and a cape.

## 2026-11-29: The way to Heaven is DIO's Diary; Mansion rebuilt
- The World Over Heaven now comes from **DIO's Diary**, found in DIO's Mansion, instead of 3 corpse parts. Only DIO sees it glow and gets the prompt; the client enables the prompt and the server checks again. There's one copy, which moves to a different hiding spot 4 minutes after it's read. All of this lives in `TuskActs/OverHeaven` (`spawnDiary` / `takeDiary`). `TuskConfig.OverHeaven.CorpseParts` was replaced by `OverHeaven.Diary`.
- **Mansion version 2:** a full rebuild with a court, fountain and statue, gardens, a marble hall, throne, library and bedchamber wings, and a crypt. `buildExtras` now rebuilds any district whose `Version` attribute is older, so saved maps get the new Mansion.
- The Second Brain was given a full-site premium pass (see the page).

## 2026-11-29: Upcoming Ideas section
- New vault folder `Ideas/` with 15 idea notes and an [[Upcoming Ideas]] overview. Each note has `kind`, `effort`, `impact` and `pitch` in its frontmatter. On the Second Brain dashboard they show as section 03, "Upcoming ideas": cards sorted by impact, then effort. Idea notes get a sunset-and-lightbulb header.

## 2026-11-29: Four ideas built: Bites the Dust, Kars, alternate outfits, mobile/gamepad
- **Killer Queen: Bites the Dust (Act 40)** comes from the Requiem Arrow on Kira. To avoid two moves with one name, Kira's base ultimate was renamed **TOTAL DETONATION** (its mechanics are unchanged).
  - BTD reuses Kira's First Bomb and Stray Cat by calling `Kira.Ability`. Their events still carry Act 26, so KiraVFX draws them.
  - New moves: the eye bomb, which triggers when the marked enemy hits Kira and undoes the damage, and the loop ultimate, where hits are recorded per target through `Adapter.on("Hit")` and repeated at the rewind.
- **Kars (Act 41)** is the first Part 2 character, with no Stand. The **Red Stone of Aja** in Fort Dust uses the same pattern as DIO's Diary (one copy, only he can see and take it, moves after a respawn). It turns him into the **Ultimate Lifeform (Act 42)**.
  - The passive (regen and speed) is a half-second loop in `UltimateKars.Init`.
  - The Second Brain roster gets a Part 2 banner (a Pillar Men temple and the Red Stone). Form chips now match notes without punctuation (`norm_title`).
- **Alternate outfits:** one shared hook (`OutfitVariants.push`) gives all 30 outfits five looks, unlocked by KOs and saved. Choosing a look rebuilds the outfit through the `OutfitVariant` attribute.
- **Mobile and gamepad:** a touch layout, touch aim assist and gamepad hints (built by a parallel agent, client only). The existing `TuskConfig.Keys` gamepad mapping was kept rather than changed.
- A test caught a leak in the Ultimate Lifeform cutscene: skipping it before 3.2 s left the sunbeam in the sky. The beam now removes itself.

## 2026-11-29: Kars restyled; "Acts" only for Tusk; TuskConfig fallback
- **Kars** was restyled from the art: leopard-print headwrap, a huge purple-black mane, a purple scarf, ribbed purple bracers, a purple loincloth and bare legs. The white headwrap, harness, hip wrap and trousers were removed. The Ultimate Lifeform now glows (head wings, glowing hair streaks, red eyes) instead of having big back wings.
- **Only Johnny's Tusk forms are "Acts."** In the Second Brain, cards say the Part (e.g. "Part 2"), forms say "Form", and the spotlight says "Newest fighter" / "Newest form". A "Tusk Act" box shows only for Johnny. Character notes say "id N" for the registry number.
- **Crash fix:** `Kars_Server:466 attempt to index nil with 'Stone'` happened because the place's ReplicatedStorage.TuskConfig was older than the script, so `TuskConfig.Kars` was nil.
  - The bundler now gives every script a built-in copy of the TuskConfig sections it reads (plus anything those sections depend on).
  - Every `require(TuskConfig)` goes through `__withTuskDefaults`, which fills in missing sections and warns once in Output: "replace TuskConfig with the newest version".
  - This applies to every script, so an out-of-date TuskConfig can't crash a new character again.

## 2026-11-29: The Devil's Palm; idea list checked against the game
- **The Devil's Palm** is a world event in its own core service, like the Requiem Arrow. It moves every 8 minutes, as in the story. It only opens on bare terrain (every probe round it must hit Terrain), so it can never land in a built place.
  - It reuses `CorpseService.summon` to draw a corpse part in.
  - It reuses the Tusk awakening path (`S.select`) to raise Johnny's Act.
  - Its buff is a separate set of attributes, so it stacks cleanly with the Arrow's Blessing.
- **Ideas audit:** each idea was searched for in the code.
  - "Horses in the Open World" was **already in the game** (M calls your horse; the shop sells coats and blankets), so it was removed.
  - 15 new ideas were added, none of which exist in the game or the old list: Avdol, Kakyoin, Bucciarati, Mista, Caesar, a Pillar Men world event, crews, leaderboards, achievements/titles, a pose emote wheel, the running train, sandstorms, daily/weekly challenges, Stand Bot survival and a death recap.
  - The Upcoming Ideas hub is now rebuilt from the idea notes' frontmatter.

## 2026-11-29: Boss Raid (DIO's Mansion); Red Stone harder plus a bounty; button column
- **Raid:** `RaidService` handles the party lobby (invite anyone, or go alone, no fixed size), the 10 s pick, the lock (`RaidLocked`, checked in TuskService's request handler), the lineup, the fight and the end.
  - The boss and zombies come from the new `StandBots.spawnCustom`: a custom NPC with a target `Filter`, leash, scale, NoAbilities/NoUlt and OnDied. They use the same think loop and the same move code as players.
  - `NoBounty` keeps them off the bounty board. Stand Bots' think loop now always runs, even with camp bots off, so raids work either way.
- **The lineup** copies the "end of the journey" group shot (two rows, the front kneeling via `GyroKneel`), with a Minecraft-style "Achievement Made! / The End?" toast on victory.
- **Red Stone of Aja:**
  - It's taken through a 6 s **channel** that a hit breaks (with a retry delay). Everyone is told where.
  - Two **Hamon Guardian** custom bots defend it.
  - It glows red **through walls** (Highlight AlwaysOnTop), with a red sky beam for Kars only.
  - A bounty board contract (`Kind = "Stone"`) and a bounty bonus on the Ultimate Lifeform were added.
  - The channel's timing uses server time, not `os.clock` (a test caught it).
- **Top-right button column:** OUTFITS, then VFX, then RAID. OUTFITS no longer overlaps the "Choose your fighter" list. TUSK ACTS, the race card and the phone menu pill moved below the column.

## 2026-11-29: JoJo Pose Emote Wheel
- There are 8 poses on a wheel: hold B (or the POSES button, or Select on a gamepad).
  - The poses are procedural TuskAnimation poses, so no uploads are needed.
  - Kars's rise is a 5-key sequence (prone → push-up → kneel → stand → head back) copied from the user's clip.
- Poses replicate through `EmoteService` (validated, 1 s cooldown) to every client.
- A pose is held, and the character's previous stance (`TuskAnimation.currentHold`) is restored afterwards.
- It ends on movement or a jump (root velocity, which replicates, unlike MoveDirection) or on any TuskFX event from that character. Otherwise the hold would snap back after an attack.
- The top-right column is now OUTFITS, VFX, RAID, POSES (B). TUSK ACTS, the race card and the phone menu pill moved below it.

## 2026-11-29: Raid team pose, the raid's own mansion, and Jonathan
- **START RAID** no longer sends anyone anywhere. It opens a **team pose** screen copied from the user's Stardust Crusaders picture: the back row stands, the front row sits on rocks, with a blue sky behind.
  - The figures are client-side clones of the real characters in a ViewportFrame, posed with the new `TuskAnimation.poseClone`. It writes joint C0s straight from the source character's original C0s.
  - The leader presses **START** on it, then a 3 s countdown runs.
  - The 10 s pick timer is gone. You pick on the pose screen, and it updates when anyone switches. The server polls each member's character, act and outfit every second.
- The raid is in a **whole new place**: `RaidArena` builds a huge mansion at (-6000, 0, 0), far from both the map and the race track (+6000).
  - The old KeepOut push for the map Mansion went away, since nobody wanders in there.
  - Return CFrames are stored, and players go home after the victory lineup (8 s) or a failure (3 s).
- **Solo raiders get Jonathan Joestar:** a `StandBots.spawnCustom` ally.
  - **New StandBots options:** `TargetModels` (NPC targets), `Follow` (where to idle) and `SkipOutfits`.
  - **Outfits:** all 30 outfit modules skip a model marked `SkipOutfits`, so Jonathan keeps his own look.
  - **Targeting:** DIO and the zombies get `TargetModels = {Jonathan}`, so they fight back.

## 2026-11-29: Character emblems in the Second Brain, better poses
- **Emblems:** search results and the sidebar list show a unique emblem for each character and Stand form: a gradient tile in their colours with an SVG glyph (DIO's knife, Jotaro's star, Kars's blade and so on). Light colours get a dark glyph so it stays readable.
- **Poses:** the 7 emote poses and Kars's final pose were rewritten with real stances (weight shift, a three-quarter twist, legs apart or crossed) and checked from the front, three-quarter and side in a forward-kinematics render.
  - Each emote plays Idle → `EmoteWind` (a crouch) → the pose on a "Back" (overshoot) ease, instead of easing straight from idle.

## 2026-11-29: "Gameplay Paused" fix, Jonathan reworked
- **The pause:** the user hit a "Gameplay Paused: please wait while the game content loads" screen after an NPC hit them. That screen comes from Roblox content streaming: the character ends up somewhere not yet streamed in.
  - **Fixes:** raid teleports call `RequestStreamAroundAsync` first, and the raid mansion is `ModelStreamingMode = Persistent`.
  - **The setting:** the server also tries to set `Workspace.StreamingIntegrityMode = Disabled`. If a script isn't allowed to, set it by hand in Studio.
- **Jonathan:** he had Hermit Purple, because he borrowed Joseph's act. He now has `NoStand` (TuskStand skips models with it), no abilities or ultimate, and his own `Attack` hook (a new StandBots option): Sunlight Yellow Overdrive.
  - **Going in:** he spawns at the doors and his `Follow` target is DIO, so he goes straight in.
  - **The fountain:** it moved off the drive so it no longer blocks NPC paths.

## 2026-11-29: No more being flung into the void
- Infinite-force `LinearVelocity` pushes (knockback, NPC dash, C-Moon gravity) stacked on rapid hits and blew up the physics.
- **The fixes:** finite forces; one knockback push per character (a new hit replaces the old one); the NPC dash is horizontal-only; NaN guards.
- **A safety net:** `VoidRescue` returns anyone at a broken position or in the void to their last safe spot.

## 2026-11-29: Vampire DIO's look and moves, no friendly fire in raids
- **The boss:** `RaidBoss` gives the boss his own Vampire DIO outfit (with `SkipOutfits`) and 3 telegraphed vampire moves through the StandBots `Attack` hook: Stingy Eyes (a line), Vaporization Freezing (a ring) and Blood Drain (a lunge that heals him). Phase 3 enrages him.
- **The team tag:** CombatAdapter `canBeHit` refuses hits between characters with the same `RaidTeam`: the party plus Jonathan on one side, DIO plus the zombies on the other.

## 2026-11-29: Raid victory cutscene; Spin_Client break in VFXLib.part
- **The victory cutscene:** DIO's death gets its own cutscene: a scream, then the sunrise turning him to dust, then "IT'S OVER, DIO!". It plays before the lineup.
  - **On the server:** `RaidService.bossDown` clears the zombies, makes the party invulnerable, and waits `DeathCutscene` seconds before `endRaid(true)`.
  - **No misfires:** the raid's watch loop no longer fails the raid or changes phase during it.
- **The client break:** Studio stopped in `VFXLib.part` at `p[k] = v`. I couldn't see the error text, so I made `part` defensive:
  - **Bad values:** each property is set inside a `pcall`. A bad value is skipped and reported once in Output with a traceback ("[Spin VFX] skipped a bad effect setting").
  - **Runaway loops:** a guard yields if an effect builds more than 3000 parts in a frame. A runaway loop, such as a trail to someone flung to an infinite position, would otherwise time the script out.

## 2026-11-29: Raid selection and Funny Valentine's raid
- **The raid list:** raids are now data (`TuskConfig.Raid.List`: boss, place, ally, minion, achievement, reward), the leader picks on the board, and `RaidService` reads the party's pick everywhere.
- **The train:** `RaidArena.ensure("Train")` builds the President's Train from the user's panels: a sunset railroad, a steam train with the flag on the rear car, mesas and covered wagons.
- **Valentine's kit:** `RaidBoss.forRaid("Valentine")` gives him Flag Hop, DOJYAAAN~ clones (spawned through `RaidService.spawnClone`) and Love Train (`LoveTrainKeep` 0.2).
- **The rest:** Gyro is the solo ally, the minions are Parallel Soldiers, and he gets his own death cutscene. The sunset tint is client-side (ColorCorrection + Bloom) and is removed afterwards.

## 2026-11-29: Caesar Zeppeli, Joseph (Part 2) and his plane, Crews
- **Two new characters, not forms:** Caesar (44) and young Joseph (43), so old Joseph (22, Hermit Purple) stays as he is. Neither has a Stand: both are Hamon users.
  - **Caesar's bubbles** are real server projectiles (`Projectiles.fire`, Kind "CaesarBubble"), drawn by CaesarVFX.
  - **Bubble Lens damage** depends on who it hits: x2 on Pillar Men and vampires, x0.25 on the Ultimate Lifeform.
- **"Your next line is...!"** uses `Adapter.DodgeHandlers` (like Axl's): an attack during the window is negated and countered.
- **THE PLANE:**
  - **Built by the server:** an anchored model moved every Heartbeat, with the pilot anchored in the cockpit.
  - **Steering:** the client sends its camera's look direction through the existing "Steer" request (as C-Moon and John Rod do), and the plane turns towards it at a limited rate.
  - **Crashing:** it crashes on a fighter near the nose or on a raycast hit ahead.
  - **R and DIVE:** they go through "Special".
  - **Safety:** NaN or odd steering input is ignored, and Cleanup crashes the plane, so a dead pilot is never left anchored.
- **Crews:**
  - **Names:** filtered with `TextService:FilterStringAsync`, and chat is filtered per reader (`GetChatForUserAsync`).
  - **Saving:** the crew is saved as JSON on the `Crew` attribute (DataService) with string member keys, because JSON can't hold sparse number keys.
  - **No friendly fire** comes from `CrewId` on characters, checked in `canBeHit`.
  - **Bounty share:** BountyService calls `CrewService.onBountyPaid`.
- **Layout:** the top-right column is now OUTFITS, VFX, RAID, POSES (B), TUSK ACTS, CREW. The race card and the phone menu pill moved to y=232.

## 2026-11-29: Ultimates are never locked
- The user asked that ultimates not be locked when they get them. `TuskConfig.Ultimate.MinSecondsPerAct` went from 45 to **0**, so a full meter is READY at once, for every character, right after switching or awakening.
- **Side effect:** Johnny can now chain Act 1 to Act 4 as fast as he fills the meter (each Act's meter still fills slower: `GainByAct`). Set it back to 45 to bring the lock back.

## 2026-11-29: Funny Valentine raid made easier
The user found him too hard.
- **Per-raid settings:** each raid in `TuskConfig.Raid.List` can now set its own `Health`, `HealthPerPlayer`, `WalkSpeed`, `Minions` and `ChargeUlt` (whether a phase change fills the boss's ultimate). DIO keeps the old defaults.
- **Valentine's base numbers:** 1100 to 750 HP, +500 to +350 per extra player, walk speed 17 to 15, soldiers {2, 4} to {1, 2}, and his ultimate is no longer refilled each phase.
- **His moves:** Flag Hop 26 dmg every 8 s to 16 every 11 s (a longer warning); clones 2 to 1, with 160 to 100 HP; Love Train 20% taken for 5 s to 50% for 3 s, less often; phase 3 speed-up 35% to 15%.

## 2026-11-29: Race card no longer overlaps the top-right buttons
- **The cause:** the race ScreenGui used `IgnoreGuiInset = true` while every top-right button's ScreenGui doesn't. On screen the race card sat about a top-bar's height higher than its y says, over the lower buttons.
- **The fix:** it now uses the same inset as the buttons, and the card moved to y=284, under the whole column (OUTFITS 12, VFX 48, RAID 84, POSES 120, TUSK ACTS 156, CREW 192, phone menu 232-276).
- POSES was already directly under RAID.

## 2026-11-29: A trailer on the home page
- `tools/make_trailer.py` cuts a 40 s, 1280×720 trailer from the game's own renders in the vault's Assets, with no recorded gameplay. It writes `trailer.mp4` and `trailer_poster.jpg` into the vault's Assets.
  - **Opening:** a ゴゴゴ intro and the logo, then the race.
  - **Fighters:** a fast character montage (name and Stand on a colour slash, white-flash cuts), then the ultimates (The World Over Heaven, Made in Heaven, Love Train, Joseph's plane).
  - **Places:** the map's places, then BOSS RAIDS (both raids, the team pose), then the logo outro.
  - **Style and sound:** camera pushes, speed lines, letterbox bars, and a synthesized beat (a drone, kicks, snares, an impact on each cut).
- **On the site:** it's the first block on the home page ("The trailer"), with a big gold play button. It plays with sound on click, and the video's own controls appear once it plays.
- **Remaking it:** run `python3 tools/make_trailer.py` again after adding renders, then rebuild the site.

## 2026-11-29: The Red Stone of Aja made easier
The user asked for it to be easier to get.
- **The hold:** 6 s to **3 s**, range 10 to 14, and the slowdown goes from 25% speed to 60% speed.
- **What breaks it:** only a hit of **8+ damage** from a **player** (`BreakDamage`, `BreakByNPCs = false`). The guardian, bots and small hits no longer break it.
- **Guardians:** 2 with 260 HP to **1 with 150 HP**.
- **Timing:** the retry wait goes from 5 s to 2 s, the first spawn from 20 s to 10 s, and the respawn from 240 s to 150 s.
- The bounty board's contract text now reads the hold time from the config.

## 2026-11-29: Raid Gyro gets his real moveset; CREW under POSES
- **The raid Gyro:** he now uses the Gyro pack's whole kit, his ultimate (Ball Breaker) included, and casts abilities more often (`AbilityEvery` 1.7 s, a new StandBots custom-bot option).
  - **Without the Gyro pack:** he used to fall back to Johnny's act (and Johnny's look). Now he keeps Gyro's look (`dressGyro`) and gets a built-in steel-ball kit (`gyroAttack`), and Output warns that the pack is missing.
- **Top-right column:** OUTFITS, VFX, RAID, POSES, **CREW**, TUSK ACTS. CREW and TUSK ACTS swapped places.

## 2026-11-29: The Gallery (graph view) on the site
- There's a new **Gallery** tab in the site's header (`#/gallery`): an Obsidian-style graph of the whole vault.
  - **Dots and lines:** every page is a dot, sized by how many links it has and coloured by section (characters in their own colours). Every wikilink between pages is a line.
  - **Controls:** drag to pan, scroll or pinch to zoom, drag a dot to move it. Hovering lights up its links and neighbours and shows its name and link count, and clicking opens the page.
  - **Finding and filtering:** "Find a page" highlights matches (Enter flies to the first). Section chips show or hide each folder; the 231 Code pages start hidden. "Reset view" fits everything.
- **How it's built:**
  - **The link list:** it's baked into the page at build time (`GRAPH`, from the same backlinks the notes use), so the graph draws without waiting for `notes.json`.
  - **The drawing:** a small force layout in plain JS on a canvas, with no libraries. Pages of a section gather together, and it follows light/dark mode.

## 2026-11-29: Speedwagon, the quest giver
- `QuestService` spawns **Robert E. O. Speedwagon** by the bounty board, in his own Part 1 look, untouchable and anchored, with a Talk prompt.
  - **The quests:** he hands out a chain of 7 (`TuskConfig.Quests.Speedwagon.List`).
  - **Counting:** goals reuse BountyService's job counters (it now calls `QuestService.progress`) plus raid victories.
  - **Saving:** progress is saved as JSON on the `SpeedwagonQuest` attribute (DataService).
- `UI/QuestUI` shows his dialogue panel (typed lines; ACCEPT / TURN IN / GOODBYE), a quest tracker on the left, toasts, and a per-player ! or ? marker over his head.
- **Testing:** the old bounty_server test harness fails the same way without this change, so that's a stale harness, not this feature.

## 2026-11-29: The Gallery, rebuilt as a showpiece
- **Look:** a starfield and nebula background, glowing orbs, characters as emblem tiles, curved links with gradients and light flowing along the selected page's links, labels that never overlap, and big section names.
- **Layout:** a grid-bucketed force layout with collision and distinct section clusters. It's seeded per page, so it's the same every visit, and runs about 2-3 ms a frame with all 350 pages.
- **The side panel** (a bottom sheet on phones): Open page, Local graph, the linked pages (click to fly to them), and pin/unpin.
- **Modes:** Global, Local (depth 1-3) and Characters web, plus section chips, Orphans, and a timeline that grows the vault in creation order (Play).
- **Tools:** fuzzy search with fly-to, a minimap, zoom/fit/fullscreen buttons, keyboard shortcuts, settings saved in the browser, and `#/gallery/<page>` deep links.
- **Build data:** the build now gives the graph directed links (745) and each page's first-commit time (`born`).

## 2026-11-30: The site's theme music
- The user's guitar version of the Steel Ball Run opening ("SPIN") is the site's music: `Assets/spin_theme.mp3`, which the site build now copies.
- **The player:** a floating player sits at the bottom right with play/pause, a live equaliser (Web Audio analyser), volume, and "–" to shrink it (double-click to expand). It loops.
  - **Starting:** browsers need a click before sound, so it starts on its play button. If it was on last time, it starts on your first click anywhere.
  - **Remembered:** on/off, volume and size are saved in the browser.
  - **The trailer:** the music fades out while the trailer plays and back after.
  - **On the Gallery:** it shrinks and sits beside the minimap.
- **The trailer's soundtrack** is now the song too. `make_trailer.py` picks the song's most energetic 40 s (its finale, about 3:00 in), fades it in and out, and lays a punch on every cut. Without the song it falls back to the synthesized beat.

## 2026-11-30: The Gallery gets the Steel Ball Run look and icons in every dot
- **A Steel Ball Run backdrop** (both themes): a dusk sky, a low banded sun, mesas and dunes, the dashed race route with flags, a horseshoe and Gyro's golden-ratio spiral.
  - **Moving:** two steel balls orbiting the spiral, drifting ゴ/ド letters, blowing dust and a tumbleweed.
  - **Toggles:** "Desert at dusk" and "Drifting dust & ゴゴゴ" in its settings. It all stays still under reduced motion.
- **Icons in every dot:** characters show their emblem tile, and every other page is a coin in its colour with its section's icon. Pages with a picture show it as a round thumbnail when zoomed in, hovered or selected, and large in the side panel.
- **Clutter:** the 233 Code pages start grouped into one "Code" star that bursts open on click. Section names sit outside their clusters, and soft coloured blobs mark each section.
- **New buttons:** **Tour** (flies through all 44 characters, 3 s each) and **Random page**. Zoom glides smoothly, hovered dots get a ring, and there's an empty state when filters hide everything.
- **Speed:** about 2-3 ms a frame.

## 2026-11-30: Start-up can't be blocked by one stuck system
- **The report:** the user's Studio screenshot showed no game interface at all (no buttons, no move bar, no character list), though the server had run (Speedwagon was there).
- **The cause it points to:** the client started its systems one after another, so one system stuck waiting would stop every system after it. A full client boot in a stub environment runs clean, so it's something in the real place that waits.
- **The fix:** every system on both the client and the server now starts in its own thread. A **watchdog** names any system still stuck or failed after 15 s, in Output and in a red on-screen "SPIN START PROBLEM" notice, so the cause can be found.

## 2026-11-30: Yasuho + Paisley Park and Ojiro + Born This Way (Part 8)
- **Two new characters with Stands:** [[Yasuho Hirose]] (45) and [[Ojiro Sasame]] (46). Each has its own pack (`Yasuho_*`, `Ojiro_*`), roster entry, palette, Stand Bot look and Corpse move.
- **Original designs:** both Stand models and both outfits are original blocky designs built around the theme, not copies of official art.
  - **Paisley Park:** a compass-headed guide spirit with map-tile panels.
  - **Born This Way:** a helmeted, scarfed rider fused to a motorcycle.
- **Guidance's bonus** uses an `Adapter.on("Hit")` hook in `PaisleyPark.Init`. Any hit Yasuho lands on the target she marked adds 35% as a separate "PaisleyBonus" hit, and that Source stops it repeating forever.
- **Signal Jam** reuses the existing `SilencedUntil` silence and `BlindUntil` attributes. PaisleyParkVFX draws its own static overlay only while the player is both blinded and silenced.
- **Open Trap** keeps up to 2 doors per player on the server, polling every 0.15 s. The door is drawn client-side by its Id (Place / Open / Fade), and cleanup on death or swap fades every door.
- **Tests:**
  - Pack loading passed for both packs, server and client, with the current and the old TuskConfig.
  - A full client boot ran to the end, and all 70 shipped scripts compile.
  - A functional server run of every move passed: bonus damage, expiry, a Guidance miss, silence and blind, iframes, the Navigation route and its refusal, the trap triggering only once, the 2-door limit, slow cleanup, Rampage ticks and launch, and Cleanup.

## 2026-11-30: Dragona + Smooth Operators and Paco + The Hustle (Part 9)
- **Two new characters with Stands:** [[Dragona Joestar]] (47) and [[Paco Laburantes]] (48). Each has its own pack (`Dragona_*`, `Paco_*`), roster entry, palette, Stand Bot look and Corpse move (Dragona borrows Rohan's, Paco borrows Okuyasu's).
- **Original designs:** both Stand models and both outfits are original blocky designs built around the theme, not copies of official art.
  - **Smooth Operators:** a cloud of tiny one-eyed magenta-and-white operators; two side squads throw themselves forward as the "arms".
  - **The Hustle:** a rust-and-steel muscle machine with a pressure gauge, valve wheels, pipes and piston forearms.
- **New combat hooks in `CombatAdapter.dealHit`**, all attribute-driven so any move can use them:
  - `RelocatedUntil` / `RelocatedBonus`: the next hit on the target is multiplied, then the mark is used up. Relocate's own hit doesn't use it up.
  - `HustleResistUntil` / `HustleResist`: damage taken is multiplied (Shrink Down).
  - `HustleDamageUntil` / `HustleDamage` / `HustleKnockback`: the attacker's damage and knockback are multiplied (Pump Up).
- **Relocate's "can't block"** reuses the existing guard-break lockout: it drops any held block and sets `GuardBrokenUntil`, which `DefenseService.block` already refuses.
- **Shrink Down / Pump Up / The Hustle sizing** uses `Model:ScaleTo` inside a pcall, relative to the character's own scale (saved in `HustleBaseScale`); growing lifts him so his feet don't sink. Cleanup always restores size 1. If a rig can't be scaled, the speed, resistance and client visuals (a ring at his feet, a pump glow) still carry the move.
- **Shrink Down's pop** uses an `Adapter.on("Hit")` hook in `TheHustle.Init`: his next landed hit while small un-shrinks him and adds a "HustlePop" uppercut, and that Source stops it repeating.
- **Tests:**
  - Pack loading passed for both packs, server and client, with the current and the old TuskConfig.
  - A full client boot ran to the end, and all 74 shipped scripts compile.
  - A functional server run of every move passed: Shift pull, aside and miss; Relocate's guard drop; Slide iframes and pass-through hit; the Swarm pile and slam and its refusal; Shrink, its pop and timeout; Pump's armor window and expiry; Rush line hits; the Ultimate's grow, slam and shrink; and Cleanup for both.
  - A CombatAdapter check passed: the Relocate bonus applies once, the block is refused during the lockout, shrunk damage is ×0.55, and pumped damage and knockback are ×1.3 and ×1.6.
| 2026-11-30 | Smooth Operators redrawn from the user's reference: gold operators on tank treads with goggle eyes and long reaching arms (effects recoloured gold). The Hustle has no floating Stand: its power shows on Paco's own body (TheHustleStand removed) |
| 2026-12-01 | Blank-UI report again (no notice on screen): the client start-up watchdog now starts before the character scripts load, and loading them is guarded, so a hang or error there is named on screen too. The likely remaining cause is Spin_Client not compiling or not running at all, which only Studio's Output window shows |
| 2026-12-01 | UI still blank: added a server-side client check. Spin_Client tells the server it started (new ClientCheck remote); if it never does within 30 s, the SERVER puts a "Spin_Client is not running" notice on screen. 15 s in, the client reports stuck/failed systems and its ScreenGuis to the server Output |
| 2026-12-02 | **Blank UI cause found:** the server-side check proved Spin_Client never ran. Spin_Client had grown past 1,000,000 bytes with the Speedwagon quest update, the same update after which the UI vanished. The shipped Spin_Client / Spin_Server now drop comments (1,019 KB → 862 KB; 885 KB → 718 KB; compiled code checked identical), and the build fails if any script goes over 950,000 bytes. Commented source stays in src/ and the vault |
| 2026-12-02 | [[Battlegrounds Update]]: genre mechanics from modern battlegrounds fighters (the user's example: Jujutsu Shenanigans), not its content. Downslam/uppercut, Evasive, dash-cancel cooldown, perfect block; bottom hotbar HUD with MENU + Classic toggle; kill feed + streak announcer; Battle Awakening (G awakens 45 s, G again = the real ultimate) for all but transformation ults and bots. Built by three parallel forks with separate files |
| 2026-12-03 | Battlegrounds HUD restyled to the clean dark see-through look (closer to JJS, our own layout): 1/2/3/G hotbar, white text, thin outlines; kill feed + MENU match; compact top-left CHARACTERS button replaces the wooden card in the new HUD; quest tracker hides while the character list is open (they overlapped) |
| 2026-12-03 | Pose wheel v3: all 8 poses redone with preview renders; Johnny (kneeling Nail Shot aim) replaces Josuke (Part 8); every line is now the character's own famous line (Jotaro, Josuke, Johnny, Joseph, Kars, Giorno, DIO, Pucci); quote text wraps over the head and in the wheel |
| 2026-12-03 | Smoother pose emotes: new Soft ease (fading overshoot) and Smooth ease (smootherstep); longer glide into poses; play() cancels a running blend (removed start jitter); idle breathing fades in; ending a pose cancels its clip and glides out over 0.35 s |
| 2026-12-03 | Kars rise v2: starts on his back (arms crossed), sits up, tucks, kneels, stands; new Flow ease (spline through keys) so the rise is one continuous motion; line/letters timed to the new 5.5 s length |
| 2026-12-03 | Kars emote matches the user's Ultimate Life Form clip: arms spread down/out end pose; camera-relative backlight sun + rainbow rays + foreground crystal spikes + rainbow outline + screen flash; green letters/line. Laid out per viewer's camera so the sun never sits between the camera and him |
| 2026-12-03 | Kars Ultimate Life Form: the user wanted their own body to glow instead of the scene effects. Sun, big rays and crystals removed; now a pulsing white-gold/green fill, a rainbow outline, a torso light, rainbow sparkles and short rays from behind the body (camera-relative), plus a soft flash |
| 2026-12-03 | Speedwagon no longer floats (raycast to the ground, boots on the floor); quest tracker pinned top-left under the character card + tab so it never overlaps it |
| 2026-12-03 | Speedwagon turns to face whoever talks to him (0.3 s yaw turn, server-side PivotTo), then back to his resting facing after 10 s |
| 2026-12-04 | Second Brain: added a Searchblox tab (the user's other game, a search engine inside Roblox) with 4 notes; summarised from its own Claude Code session |
