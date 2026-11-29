---
tags: [character, dio, the-world-over-heaven]
status: built
updated: 2026-11-29
---
# THE WORLD OVER HEAVEN (DIO, Act 39)
[[DIO]]'s The World after he reaches Heaven through the [[Saints Corpse|Saint's Corpse]]. Its power is **overwriting reality**. It lasts until he goes down; then he's back to The World (Act 21). Numbers: `TuskConfig.OverHeaven`.

| Part | Code |
|---|---|
| Server moves + the way to get it | `TuskActs/OverHeaven` (time stop shared from `TuskActs/Dio`: `Dio.timeStop`) |
| Visuals | `TuskActVFX/OverHeavenVFX` (reuses DioVFX for M1 and the time-stop dome) |
| Stand model | `TuskActVFX/OverHeavenStand`: a lavender body, ribbed yellow straps over the shoulders and down the chest, a white ribcage, a tall white mask head, a gold hip disc, and yellow knee boots |
| DIO's look | `OverHeavenOutfit`: lavender skin, a long blond mane, a gold diadem and cheek mark, a gold broad collar with a "D", white top, sash, trousers and cape, gold bands, anklets and shoes |
| Script it ships in | `Dio_Server` / `Dio_Client` (in the Dio pack) |

![[the_world_over_heaven_preview.png]]

## How to get it: DIO's Diary
1. **DIO'S DIARY** is hidden somewhere in **[[More Places|DIO's Mansion]]**, in one of six places:
   - DIO's throne on the balcony
   - the coffin on the balcony
   - the fireplace mantel in the hall
   - the reading desk in the library wing
   - the bedside table in the bedchamber wing
   - the sarcophagus in the graveyard crypt

   It's a red leather book with gold corners.
2. **Only DIO (Act 21) can find it.** On his screen it glows gold, with a light, and he gets the "Read the diary" prompt (hold E for 1.5 s). Nobody else sees the glow or gets the prompt, and anyone else trying gets "ONLY DIO CAN READ THIS DIARY". When it appears, and the first time you play DIO while it's out, you get the hint "DIO'S DIARY IS HIDDEN IN THE MANSION".
3. **Reading it** starts the **8 s ascension cutscene**. He can't be hurt while it plays:
   - the diary opens in the air and its pages tear loose and wheel round him ("DIO'S DIARY · THE WAY TO HEAVEN IS WRITTEN HERE");
   - his face, lit from above;
   - The World fades into The World Over Heaven;
   - a burst of light;
   - the camera cranes up a pillar of light.

   Everyone else sees the pillar of light and "<name> HAS READ DIO'S DIARY".
4. He's **The World Over Heaven** until he goes down. The diary turns up again **4 minutes later** in a different hiding place (`OverHeaven.Diary.Respawn`). It first appears 15 s after the server starts.

## Moves
| Key | Move | What it does |
|---|---|---|
| M1 | OVER HEAVEN COMBO | Heavier MUDA blows. The 4th crackles with holy light and launches. |
| 1 | OVERWRITE PUNCH | He's suddenly in front of the nearest enemy (range 30) with a punch: 13 damage, a stun, and they're **Silenced** for 3 s (no abilities). He leaves afterimages, reality cracks into white-gold shards, and "OVERWRITTEN" shows over them. A miss steps him forward (4 s cooldown). |
| 2 | HEAVENLY LIGHTNING | Four bolts of holy lightning walk out along his aim (8 / 15 / 22 / 30 studs). The last one is bigger (12 damage). |
| 3 | REALITY OVERWRITE | His wounds never happened: he heals 15, any Silence on him is cleared, and he gets 0.5 s of iframes. If an enemy is in front of him (within 40), he's suddenly **behind** them. |
| G | OVER HEAVEN | A 3.2 s cutscene: he looks up into light, the Stand's eyes burn gold, and the world turns white. Then a **6 s time stop** over 70 studs, everyone in it frozen. He's 30% faster, and Overwrite Punch and Lightning are ready again. 1 s before time moves, every frozen enemy is **OVERWRITTEN**: a pillar of light and a bolt, 20 unblockable damage and 2.5 s of Silence. |

Config switches: `Cutscenes.OverHeaven` (the ascension) and `Cutscenes.OverHeavenUlt`.
