---
tags: [system, server, client, mode]
status: built
updated: 2026-11-29
---
# Boss Raid: DIO's Mansion
Server: `RaidService`, `RaidArena` (the raid's own mansion), and `StandBots.spawnCustom` for the boss, the zombies and Jonathan. Client: `UI/RaidUI`. Remote: `Raid`. Numbers: `TuskConfig.Raid`.

**The button:** **RAID** at the top right, in a column with **OUTFITS** above **VFX** above **RAID**. (OUTFITS used to sit on the left, over the "Choose your fighter" list. TUSK ACTS and the race card moved down below the column.)

**The raid board:**
- **YOUR PARTY:** everyone in your party. The leader is marked ♛ and can kick with X.
- **IN THE LOBBY:** everyone else in the server, each with **INVITE**. An invited player gets a card ("<name> INVITED YOU") with ACCEPT / DECLINE; it goes away after 30 s.
- **Starting:** the leader presses **GO ALONE**, or **START RAID · n PLAYERS** with any number of players up to `MaxParty` (12). This opens the team pose; nobody is sent anywhere yet.
- **LEAVE PARTY** leaves. If someone else is raiding, the board says the Mansion is busy (one raid at a time).

**The raid:**
1. **The team pose:** pressing START RAID shows everyone in the party posed together, like the Stardust Crusaders group shot.
   - **Layout:** the back row stands (Jotaro's pose, arms crossed, hand on hip and so on) and the front row sits on desert rocks or kneels, under a blue sky with clouds and mesas.
   - **The figures:** each one is a copy of the player's real character, outfit included, in a 3D view (a ViewportFrame with a WorldModel). The camera pushes in slowly.
   - **Changing fighter:** **CHANGE FIGHTER** tucks the screen away so you can use the character list. A **TEAM POSE ▸** tab brings it back, and the pose updates for everyone whenever someone switches.
   - **Starting:** the leader presses **START**, and everyone else sees "WAITING FOR THE LEADER TO PRESS START". **BACK** returns to the board. There's no time limit.
   - **Locking:** after START comes a 3 s countdown on the pose. Then characters are **locked**: TuskService refuses switching while the player has `RaidLocked` ("YOU CAN'T SWITCH CHARACTERS IN A RAID").
2. **A whole new place:** the party is taken to the raid's own **huge DIO's Mansion**, built far off the map at `ArenaOrigin` (-6000, 0, 0) the first time a raid needs it.
   - **The grounds:** a dark stone island in the night with an iron fence and gate, a long drive lined with lamps and dead trees, a giant fountain with DIO's golden statue, a graveyard and a rose garden.
   - **The hall:** 200 × 120 × 80, with a checkered marble floor and red carpet, eight giant columns, two grand staircases up to a balcony with DIO's throne, three chandeliers, portraits, tall glowing windows and a red rose window.
   - **The towers:** spired towers 160 high stand at the corners, one with a giant clock.
   - **The lineup:** the party is lined up in the court in two rows facing the doors. The camera pushes in from low in front ("DIO'S MANSION" and the party's names), then pans across their faces ("VAMPIRE DIO AWAITS").
   - **Going home:** everyone's spot on the map is remembered, and they're sent back after the raid.
   - **Going alone?** **JONATHAN JOESTAR** fights with you. He is an NPC with his own look: blue-black hair, a navy sleeveless top, bracers, a belt, and Hamon crackling on his hands.
     - **No Stand:** he has no Hermit Purple and no Stand at all (`NoStand`). He fights with Hamon punches (Joseph's M1 combo) and his own **SUNLIGHT YELLOW OVERDRIVE**: every 4.5 s, up close, a 30-damage Hamon blow with golden ripples. It does double damage on DIO and his zombies.
     - **Straight for DIO:** he starts at the mansion doors and charges into the hall at once. He goes for DIO (or the zombies) and never targets players. DIO and the zombies fight him back.
     - **On screen:** his health shows on the party HUD, and he stands in your team pose (arms crossed).
   - **Loading:** the raid mansion is always loaded (`Persistent`), and every teleport there and back first asks Roblox to load the area round the spot. This stops "Gameplay Paused" when you arrive.
   - **The court:** the fountain sits beside the drive, so nothing blocks the walk from the gate to the doors.

![[raid_mansion.png]]
![[raid_team_poses.png]]

3. **The fight:** **VAMPIRE DIO** is a 1.45× DIO NPC using DIO's real moves: knives, Vampire Drain, Stingy Eyes, Za Warudo with the road roller.
   - **Health:** 900, plus 500 per extra player.
   - **Targets:** he only goes after the party. His health bar sits at the top of the screen, with ◆ phase pips, and the party's health runs down the left.
   - **Phase 2 (66%):** his ultimate is charged at once, and zombies climb out of the graveyard (2, plus one per extra player).
   - **Phase 3 (33%):** charged again, more zombies, and he gets faster.
4. **The end:**
   - **Victory:** DIO falls. The party is stood in the lineup again in the hall where DIO fell ("THE END?" / "VAMPIRE DIO HAS FALLEN"), an **"Achievement Made! / The End?"** toast slides in at the top left, and everyone in the party gets **$400**. After 8 s everyone is sent back to where they were on the map.
   - **Going down:** you're **out** of the raid ("OUT OF THE RAID"), respawn back on the map, and are free to switch characters again.
   - **Failure:** if the whole party goes down, or **10 minutes** pass, the raid fails.

**Boss fallback:** if DIO's pack isn't installed, the boss is the first installed of Diavolo, Pucci, Jotaro or Kira (or Johnny).

## Vampire DIO's look and moves (`RaidBoss`)
**The look:** his own outfit, which character outfits skip.
- **Head:** pale skin, glowing red eyes, swept-back golden hair with bangs and spikes, and a gold heart headband.
- **Clothes:** a high-collared dark green vest with gold trim and a heart on the chest, a gold belt, gold heart knee pads and a long crimson cape.
- **Mist:** a red mist and glow surround him, and both thicken in phase 3.

**His vampire moves:** these come on top of DIO's own (M1s, knives, ZA WARUDO). Each one is **warned first** so it can be dodged.
- **SPACE RIPPER STINGY EYES:** his eyes flare and a red line marks the ground. After 0.75 s two beams shoot down it, 80 studs long, dealing 28 damage to **everyone** on the line. Every 7 s.
- **VAPORIZATION FREEZING:** frost spreads round his feet. After 0.8 s everyone within 14 studs is frozen in ice: 20 damage and a 1.8 s stun. Every 9 s.
- **BLOOD DRAIN** ("YOUR BLOOD IS MINE!"): he lunges up to 26 studs at someone and drinks, dealing 22 damage and healing himself 50. Every 11 s.
- **Phase 3:** every move comes back 35% faster, and his eyes burn brighter.

Numbers: `TuskConfig.Raid.Boss`.

## No friendly fire
- **The party:** everyone in a raid, and Jonathan, share a `RaidTeam` tag, and CombatAdapter refuses any hit between two characters with the same tag.
  - You can't hurt your teammates or Jonathan, and he can't hurt you.
  - This covers every move, area attacks and ultimates included.
- **The boss side:** DIO and his zombies share a different tag, so his freeze and beams can't hurt his own zombies.
- **Removing the tag:** it's removed when you go down or the raid ends. Outside a raid, nothing changes.

## The victory cutscene (DIO's death)
When Vampire DIO falls, the zombies crumble at once and the party can't be hurt, then everyone in it sees a 5 s cutscene:
1. **The scream:** close and low on his face, his head thrown back and arms flung wide, with a red flare. "WRYYYYYYYY—!"
2. **The sun rises:** a shaft of golden sunlight breaks into the hall and pools round him. He goes grey and crumbles into ash, piece by piece from the top down. "THE SUN RISES" / "VAMPIRE DIO TURNS TO DUST".
3. **It's over:** the dust settling where he stood. "IT'S OVER, DIO!"

Then the victory lineup ("THE END?"), the "Achievement Made!" toast and the reward follow as before.
- **Client-only:** the crumbling DIO is a copy on each client, and the real one is hidden.
- **Settings:** the length is `TuskConfig.Raid.DeathCutscene`, and `TuskConfig.Cutscenes.RaidVictory = false` turns it off (a title card plays instead).

## Picking a raid: the second raid is Funny Valentine
The RAID board starts with **one card per raid** (`TuskConfig.Raid.List`).
- **Picking:** the leader clicks one and everyone in the party sees it (▶). Invites, the team pose, the lineup titles, the boss bar, the achievement and the reward all follow the raid picked.
- **One at a time:** only one raid runs at once, across both.

| | DIO'S MANSION | THE PRESIDENT'S TRAIN |
|---|---|---|
| Boss | Vampire DIO (900 HP) | **Funny Valentine** with D4C (750 HP, +350 per extra player), in his own outfit |
| Place | The huge mansion at (-6000, 0, 0) | A **sunset railroad** at (-6000, 0, -3000) |
| Minions | Zombies from the graveyard | **Parallel Soldiers** (pale white figures) beside the cars |
| Solo ally | Jonathan Joestar (Hamon) | **Gyro Zeppeli** with his **full moveset** (Steel Ball Throw, Spin Tornado, Spin Vibration and his Ball Breaker ultimate) and his own outfit. Without the Gyro pack he still looks like Gyro and throws steel balls, plus a Ball Breaker up close, and Output says the pack is missing. |
| Death cutscene | The sun rises; he turns to dust | A flag drops over him; he's pulled into another world |
| Achievement | "The End?" | "Dirty Deeds Done Dirt Cheap" |
| Reward | $400 | $500 |

**The President's Train** (`RaidArena.ensure("Train")`), built from the user's manga panels:
- **The track:** a sunset desert with a long railroad curving through the sand, with gravel, wooden ties and two rails.
- **The train:** the President's steam train stopped on the line.
  - **Locomotive:** a black boiler with brass bands, a smokestack puffing smoke, a headlamp, a cab, a red cowcatcher and red drive wheels, plus its coal tender.
  - **Cars:** two green-roofed passenger cars with lit windows and railed end platforms, then his private car with a crest and the **Stars and Stripes** on its rear balcony.
- **The scenery:** red mesas and buttes all round, a mountain and a low setting sun behind, dead trees and scrub along the line, and two covered wagons with barrels beside it.
- **Arriving:** you ride in down the tracks towards the train, like the panel of Gyro and Johnny.
- **The sunset:** while you're in it your screen is tinted to a sunset, and the team pose has a sunset sky.

![[raid_train.png]]
![[raid_train_map.png]]

**Funny Valentine's moves:** these come on top of D4C's own, and each is warned first.
- **FLAG HOP ("D4C!"):** a flag unfurls right behind someone. After 1.1 s he steps out of it behind them and strikes for 16 damage. Every 11 s.
- **DOJYAAAN~:** a flag drops beside him and **one parallel-world Valentine** steps out and fights. It has 100 HP and is on his team. Every 24 s.
- **LOVE TRAIN** (from 66% health): a golden shell and a pillar of light wrap him for 3 s, and he takes only **half** the damage. Every 26 s.
- **Phase 3:** every move comes back 15% faster, and the other-world motes round him thicken.
- **Easier than DIO:**
  - **Speed and minions:** he walks a little slower (15) and brings fewer Parallel Soldiers (1, then 2).
  - **His ultimate:** a phase change does **not** fill it.
  - **History:** he was made easier on 2026-11-29 after the user found him too hard.

Numbers: `TuskConfig.Raid.Valentine`.
