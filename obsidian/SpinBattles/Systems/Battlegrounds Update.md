---
tags: [system, server, client, combat, ui]
status: built
updated: 2026-12-02
---
# Battlegrounds Update
The user asked for the game to play like a modern Roblox "battlegrounds" fighter (Jujutsu Shenanigans was the example). Only the genre mechanics came over, in our own Steel Ball Run style; none of that game's characters, names or look.

![[battlegrounds_hud.png]]
*(Mock-up drawn from the layout numbers, not an in-game screenshot.)*

## Combat feel
Server: `BGCombat` (started by TuskService), plus edits in [[Combat Adapter]], `DefenseService`, `TuskService` (M1 goes through `BGCombat.m1`). Client: `TuskController`, `DefenseClient`, `MobileControls`. Numbers: `TuskConfig.BGCombat`.

| What | How |
|---|---|
| **Downslam** | Jump + M1: the 4th hit slams the target into the ground (crater, dust, 1 s stun). The server checks you're really in the air. |
| **Uppercut** | Hold Space + M1: the 4th hit launches the target high (follow-up window). |
| **Evasive** | Attribute `Evasive` (0-100): +8 per hit taken, +1.5/s. At 100, while stunned or just hit: **E** (controller L3, phone EVADE button) breaks the combo: stun cleared, 0.6 s i-frames, attackers within 12 studs pushed away. NPCs use it too, sometimes. |
| **Dashes** | Front/back/side by move direction (Q / R2, 2 charges). **Dash-cancel**: dashing in your own M1 recovery cancels it, 2.5 s cooldown. |
| **Perfect block** | Block within 0.22 s before a hit: no damage, the attacker is stunned, gold "PERFECT!". |

Works for every character without editing their modules.

## Battlegrounds HUD
Client: `UI/BattleHUD`. Numbers: `TuskConfig.BGHud`.
- **Hotbar:** bottom centre, M1 + 3 abilities + ultimate with key tags and cooldown timers (clickable). Above it: health, Evasive bar, ultimate meter (shows **AWAKENED Ns** while awakened).
- **MENU:** the top-right buttons (OUTFITS, VFX, RAID, POSES, CREW, TUSK ACTS, HUD) fold into one MENU panel.
- **Classic HUD:** the "HUD: NEW / CLASSIC" button switches back to the old layout (player attribute `ClassicHUD`).
- **Phones:** the slot row hides (the touch buttons do that job); the bars sit at the top centre.

## Kill feed and streaks
Server: `KillFeedService` (WorldFX event "KillFeed"). Client: `UI/KillFeedUI`.
- Top-right feed: killer, move, victim (last 5). Killer = last hitter within 6 s; bots get credit too. Dummies and lone NPC deaths aren't shown.
- Streak: player attribute `TrailStreak`, reset on death. Announcer at 3 (**HOT IRONS!**), 5 (**RAMPAGE ON THE TRAIL**), 10 and 15.

## Battle Awakening
Server: `BattleAwakening` (called from TuskService's Ultimate route). Client: `BattleAwakeningClient`. Numbers: `TuskConfig.BattleAwakening`. (Not the same as Johnny's Act evolution, which keeps the name `TuskConfig.Awakening`.)
- **G at full meter:** a 1.2 s shout (invulnerable, "<NAME> AWAKENS!" in the character's colours, shockwave), then **45 s awake**: aura, ×1.2 damage, ×0.6 cooldowns, ×1.12 speed, +1.5 HP/s.
- **G again while awake:** the character's real ultimate as the finisher; it ends the awakening. Time running out just ends it.
- Attributes: `Awakened`, `AwakenUntil`, `AwakenDamage`, `AwakenCooldown`.
- **Kept as before (direct ultimate):** Johnny's Acts 1-3 (their G already evolves the Act), Love Train (33), C-Moon (37), Made in Heaven (38), Young Joseph's plane (43), and NPC bots.
