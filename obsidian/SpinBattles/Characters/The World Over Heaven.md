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

## How to get it
1. Play **DIO** (Act 21) and pick up parts of the **Saint's Corpse** around the map. Each part shows "SAINT'S CORPSE 1/3 · THE WAY TO HEAVEN" over his head.
2. With the **3rd part** (`OverHeaven.CorpseParts`) he ascends right away: an **8 s cutscene**, during which he can't be hurt. The parts circle him and rise, a pillar of light comes down, and The World fades into The World Over Heaven beside him. Then its eyes light up in a burst of light, and the camera cranes up the pillar of light. Everyone else sees a pillar of light where he stands.
3. Then he's **The World Over Heaven** until he goes down. When he dies he drops his corpse parts, as usual, so he has to gather three again.

## Moves
| Key | Move | What it does |
|---|---|---|
| M1 | OVER HEAVEN COMBO | Heavier MUDA blows. The 4th crackles with holy light and launches. |
| 1 | OVERWRITE PUNCH | He's suddenly in front of the nearest enemy (range 30) with a punch: 13 damage, a stun, and they're **Silenced** for 3 s (no abilities). He leaves afterimages, reality cracks into white-gold shards, and "OVERWRITTEN" shows over them. A miss steps him forward (4 s cooldown). |
| 2 | HEAVENLY LIGHTNING | Four bolts of holy lightning walk out along his aim (8 / 15 / 22 / 30 studs). The last one is bigger (12 damage). |
| 3 | REALITY OVERWRITE | His wounds never happened: he heals 15, any Silence on him is cleared, and he gets 0.5 s of iframes. If an enemy is in front of him (within 40), he's suddenly **behind** them. |
| G | OVER HEAVEN | A 3.2 s cutscene: he looks up into light, the Stand's eyes burn gold, and the world turns white. Then a **6 s time stop** over 70 studs, everyone in it frozen. He's 30% faster, and Overwrite Punch and Lightning are ready again. 1 s before time moves, every frozen enemy is **OVERWRITTEN**: a pillar of light and a bolt, 20 unblockable damage and 2.5 s of Silence. |

Config switches: `Cutscenes.OverHeaven` (the ascension) and `Cutscenes.OverHeavenUlt`.
