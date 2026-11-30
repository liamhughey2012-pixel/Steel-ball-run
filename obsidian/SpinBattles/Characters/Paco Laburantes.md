---
tags: [character, paco, part9, stand]
status: built
updated: 2026-11-30
---
# PACO LABURANTES + THE HUSTLE (Part 9)
Paco Laburantes (Part 9, The JOJOLands), with the Stand **The Hustle**, which lives in his own body: it pumps his muscles up or squeezes him down. No floating Stand. id 48. Numbers: `TuskConfig.TheHustle`.

| Part | Code |
|---|---|
| Server moves | `TuskActs/TheHustle` |
| His look | `PacoOutfit` |
| Visuals | `TuskActVFX/TheHustleVFX` (steam, small ring, pump glow, rush dust, ground-slam slabs) |
| Script it ships in | `Paco_Server` / `Paco_Client` (the Paco pack) |

**No floating Stand.** The Hustle is Paco's own body: it works on his muscles, so there's no separate figure next to him. Every move shows on Paco himself: he shrinks, swells up, glows orange when pumped and blows off steam.

![[part9_new_outfits.png]]

**His look (also original):**
- **Build:** bulked-up chest, shoulders and arms.
- **Head:** a dark buzzcut and a red headband tied at the back.
- **Top:** a white tank top.
- **Bottom:** olive cargo trousers with side pockets and a belt.
- **Boots:** heavy brown work boots.
- **Marks:** dark tattoo bands round both upper arms and a mark on the right forearm.

## Moves
| Key | Move | What it does |
|---|---|---|
| M1 | HUSTLE PUNCHES | Slow, heavy blows. The 4th is a haymaker. |
| 1 | SHRINK DOWN | He shrinks to 55% size (`Model:ScaleTo`, in a pcall) for 6 s: 1.35× speed and only 55% damage taken. His **next landed hit** pops him back to size with an uppercut: 10 damage and a big launch. |
| 2 | PUMP UP | Swollen muscles (a little bigger, an orange glow): armored for 1.5 s, and for 6 s his hits deal ×1.3 damage with ×1.6 knockback. |
| 3 | HUSTLE RUSH | A shoulder charge 26 studs down a line: everyone in the way is bulldozed forward and aside (11 damage). |
| G | THE HUSTLE | Armored, he swells to 1.9× and slams the ground: everyone within 26 studs takes 26 unblockable damage and is launched high. Then he shrinks back to size. |

Corpse move: the same as [[Okuyasu Nijimura]]'s.
