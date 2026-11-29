---
tags: [character, kira, form, requiem]
status: built
updated: 2026-11-29
---
# KILLER QUEEN: BITES THE DUST (Kira, Act 40)
What the **[[Requiem Arrow]]** makes of [[Yoshikage Kira]]'s Killer Queen: the third bomb. It lasts until he goes down; then he's back to Killer Queen (Act 26). Numbers: `TuskConfig.BitesTheDust` (M1 and moves 1 and 3 use `TuskConfig.Kira`).

| Part | Code |
|---|---|
| Server moves | `TuskActs/BitesTheDust` (moves 1 and 3 are Kira's own, called through `Kira.Ability`) |
| Visuals | `TuskActVFX/BitesTheDustVFX` (M1 and moves 1 and 3 show through KiraVFX) |
| Stand | Killer Queen with a violet aura |
| Script | `Kira_Server` / `Kira_Client` (the Kira pack) |

**Getting it:** take a Requiem Arrow while playing Kira. A **7 s cutscene** plays and he can't be hurt:
- violet crackling round Killer Queen ("THE ARROW...");
- his face ("I JUST WANT TO LIVE QUIETLY");
- the sky turning morning-gold as a giant clock's hands turn backward ("THE MORNING... REPEATS");
- a pink flash: "KILLER QUEEN · BITES THE DUST".

| Key | Move | What it does |
|---|---|---|
| M1 | KILLER QUEEN COMBO | Kira's |
| 1 | FIRST BOMB | Kira's (touch, then press again to detonate) |
| 2 | BITES THE DUST | A tiny pink Killer Queen hides in the eye of the nearest enemy within 35 (it circles their head). For 10 s, **if they hit Kira** it goes off in them (18, unblockable) and **what they did to him never happened**: his health comes back. Left alone, it goes off on its own (8). |
| 3 | STRAY CAT AIR BOMBS | Kira's |
| G | ANOTHER ONE BITES THE DUST | A 3 s cutscene ("KILLER QUEEN..." / "DAISAN NO BAKUDAN" / "BITES THE DUST"), then **the loop**: everyone within 60 is caught for 5 s, under a giant clock turning backward and an old-morning tint. Then time **rewinds for everyone but Kira**: they're thrown back to where they stood (violet afterimages streak back), and **every hit Kira landed on them in the loop lands again** ("FATE", unblockable, up to 40). |
