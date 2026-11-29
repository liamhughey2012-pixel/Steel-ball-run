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
