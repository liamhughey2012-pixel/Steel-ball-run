---
tags: [system, server, client, mode]
status: built
updated: 2026-11-29
---
# Boss Raid: DIO's Mansion
Server: `RaidService` (with `StandBots.spawnCustom` for the boss and zombies). Client: `UI/RaidUI`. Remote: `Raid`. Numbers: `TuskConfig.Raid`.

**The button:** **RAID** at the top right, in a column with **OUTFITS** above **VFX** above **RAID**. (OUTFITS used to sit on the left, over the "Choose your fighter" list. TUSK ACTS and the race card moved down below the column.)

**The raid board:**
- **YOUR PARTY:** everyone in your party. The leader is marked ♛ and can kick with X.
- **IN THE LOBBY:** everyone else in the server, each with **INVITE**. An invited player gets a card ("<name> INVITED YOU") with ACCEPT / DECLINE; it goes away after 30 s.
- **Starting:** the leader presses **GO ALONE**, or **START RAID · n PLAYERS** with any number of players up to `MaxParty` (12).
- **LEAVE PARTY** leaves. If someone else is raiding, the board says the Mansion is busy (one raid at a time).

**The raid:**
1. **Pick your fighter (10 s):** a countdown, "PICK YOUR FIGHTER · 10". Then characters are **locked**: TuskService refuses switching while the player has `RaidLocked` ("YOU CAN'T SWITCH CHARACTERS IN A RAID").
2. **The lineup:** the party is brought into the Mansion's court in two rows facing out. The back row stands and the front row kneels, like the crusaders at the end of their journey. The camera pushes in from low in front ("DIO'S MANSION" and the party's names), then pans across their faces ("VAMPIRE DIO AWAITS").
3. **The fight:** **VAMPIRE DIO** is a 1.45× DIO NPC using DIO's real moves: knives, Vampire Drain, Stingy Eyes, Za Warudo with the road roller.
   - **Health:** 900, plus 500 per extra player.
   - **Targets:** he only goes after the party. His health bar sits at the top of the screen, with ◆ phase pips, and the party's health runs down the left.
   - **Phase 2 (66%):** his ultimate is charged at once, and zombies climb out of the graveyard (2, plus one per extra player).
   - **Phase 3 (33%):** charged again, more zombies, and he gets faster.
   - **Keeping out:** anyone not in the raid is put outside the gate ("A RAID IS UNDER WAY IN THE MANSION").
4. **The end:**
   - **Victory:** DIO falls. The party is stood in the lineup again on the rubble ("THE END?" / "VAMPIRE DIO HAS FALLEN"), an **"Achievement Made! / The End?"** toast slides in at the top left, and everyone in the party gets **$400**.
   - **Going down:** you're **out** of the raid ("OUT OF THE RAID") and free to switch characters again.
   - **Failure:** if the whole party goes down, or **10 minutes** pass, the raid fails.

**Boss fallback:** if DIO's pack isn't installed, the boss is the first installed of Diavolo, Pucci, Jotaro or Kira (or Johnny).
