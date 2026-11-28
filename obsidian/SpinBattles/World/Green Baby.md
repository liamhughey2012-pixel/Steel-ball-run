---
tags: [world, event, pucci]
status: built
updated: 2026-11-28
---
# THE GREEN BABY
A world event for [[Enrico Pucci]]. Code: `GreenBabyService` (server), started by the Pucci pack (`TuskActs/Pucci` Init), so it only runs in games with Pucci installed. The client side lives in `CMoonVFX`. Numbers: `TuskConfig.GreenBaby`.

- **When:** every 7 minutes (`Every = 420`); the first one comes 90 s after the server starts (20 s in Studio).
- **Where:** a random spot on open, low ground on the map. It crawls slowly round where it turned up.
- **What it looks like:** green all over, with a domed head of ridged plates, a leaf emblem on its brow, pointed ears, red eyes with spiky lashes, crawling on hands and knees.
- **Who can see it:** only players playing Pucci (Whitesnake) see it highlighted green through walls, and only they get the "hold E" prompt. Pucci players also get the banner "A GREEN BABY HAS APPEARED".
- **Who can take it:** only Pucci. The server refuses anyone else ("ONLY ENRICO PUCCI CAN TAKE THE GREEN BABY"), and a C-Moon can't take another one.
- **Taking it:**
  1. The cutscene plays (about 6.5 s, skippable, toggle `TuskConfig.Cutscenes.CMoon`). He can't be hurt while it plays.
  2. Then Whitesnake becomes [[C-Moon]] (Act 37) until he goes down.
- **The cutscene** (rebuilt 2026-11-28; 10 s, skippable, you can't be hurt while it plays):
  1. On the ground: the baby crawls toward the camera, red eyes, green motes drifting up; the sky dims.
  2. Over his shoulder: Pucci reaches down and lifts it to his chest.
  3. Close: it melts into **two strands of green DNA** that wind into his chest; his head tips back; the world goes green.
  4. Whitesnake behind him **cracks with green light**, and its skin of DNA letters (G A T C) peels off and flies away.
  5. A flash: the husk **shatters**, and **C-Moon** is underneath, turning to face front as it rises.
  6. Wide and low: **gravity turns over**. Rocks and dust fall UP into the sky round him, rings spread out, and a **green crescent moon** fills the sky. "C-MOON · THE NEW MOON RISES".
- **If nobody takes it:** it vanishes when the next one turns up.

![[cmoon_green_baby_preview.png]]
