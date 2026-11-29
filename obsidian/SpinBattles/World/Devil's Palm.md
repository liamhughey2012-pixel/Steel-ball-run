---
tags: [world, event, corpse]
status: built
updated: 2026-11-29
---
# The Devil's Palm
In the race, the Devil's Palm is a place in the desert that **moves**: where the Saint's Corpse is found and where Stands awaken. Server: `DevilsPalmService`. Client: `DevilsPalmClient`. Numbers: `TuskConfig.DevilsPalm`.

![[devils_palm.png]]

- **When:** every **8 minutes** (the first 2 minutes after the server starts; 20 s in Studio), it opens somewhere new. It stays open for **4 minutes**, then the sand closes over it.
- **Where:** open desert ground 150–360 studs from the middle of the map. The ground under it and all round it has to be bare terrain, so it never opens inside a town, the Mansion or any landmark.
- **What it looks like:**
  - a sunken, darkened basin 48 studs across, with a ring of rocks;
  - five giant stone **fingers** and a thumb rising from the rim and curling in over it like a cupped hand, with bone claws at the tips;
  - bones and skulls half-buried in the sand, and a glowing violet circle in the middle.

  A tall column of swirling violet dust rises over it so it can be found from far away.
- **Everyone is told:** "SOMETHING HAS OPENED IN THE DESERT · THE DEVIL'S PALM".
- **The Saint's Corpse:** a corpse part lying out in the desert (nobody holding it) is drawn into its middle (`CorpseService.summon`). The title card says so.
- **Inside:**
  - the deep sand slows you (0.85×);
  - the world tints violet;
  - **rocks fall** from the fingers: a red warning circle, then a boulder drops 1 s later for 9 damage (iframes protect you).
- **The trial:** stay inside, alive, for **15 seconds** in all ("THE TRIAL 7 / 15" on screen) and you're **AWAKENED**, once per Palm. You get a short orbit cutscene and "YOU HAVE BEEN AWAKENED", then for **2 minutes**:
  - 15% more damage dealt and 10% less damage taken;
  - the ultimate charges 40% faster and jumps by 50 at once;
  - a violet glint follows you.
- **Johnny:** on Tusk Act 1–3, the Palm **awakens Tusk one Act higher**, as the corpse did for him in the story ("TUSK ACT 3").
- Combat reads `PalmAwakenUntil` / `PalmDamage` / `PalmResist` (CombatAdapter) and `PalmUltGain` (TuskService.addUlt).
