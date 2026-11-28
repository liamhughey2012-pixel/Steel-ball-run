---
tags: [character, jolyne, stone-free]
status: built
updated: 2026-11-28
---
# JOLYNE CUJOH (STONE FREE)
A visitor from Part 6 (Stone Ocean), last in the character list. She is Act 34, and her numbers are in `TuskConfig.Jolyne`.
- Server moves: `TuskActs/Jolyne`
- Outfit: `JolyneOutfit`
- Visuals: `TuskActVFX/JolyneVFX`
- Stand model: `TuskActVFX/StoneFreeStand`
- Scripts: `Jolyne_Server` + `Jolyne_Client`

Stone Free unravels her body into string, which can stretch, bind, catch and come back together.

![[jolyne_stone_free_preview.png]]
**Jolyne:**
- Dark hair with yellow streaks: two buns on top, bangs, and a long braid down her back.
- A green cropped top with a dark green spider web on it, and a bare midriff.
- A dark butterfly tattoo on her left upper arm.
- Green trousers with dark oval cut-outs and webs, and dark shoes.
- Purple lips and green eyes.
- She stands in a boxer's guard.

**Stone Free:**
- A slim sky-blue body wound all over with navy string bands, crossing at the back.
- A pale chest plate with a spool of string on it, and a navy belt.
- A rounded helmet with a navy crest, a dark visor with two glowing pale lenses, a pale lower face and ear guards.
- Glowing coils of string at the wrists and ankles, and loose strands unravelling from the fingertips.
- A blue aura.

| Input | Move | What it does |
|---|---|---|
| M1 | STONE FREE COMBO | Blue fists ("ORA"). The 4th hit is a string lash that reaches further and launches. |
| 1 | STRING LASSO | A string shoots up to 38 studs. If it hooks an enemy: 4 damage, they're yanked to her, then an ORA (8), with a 9 s cooldown. If it catches a wall instead, it pulls **her** there (5 s). A miss costs 3 s. |
| 2 | STRING WEB | A web (spokes and rings) spreads on the ground 9 studs in front, radius 9, for 5 s. Anyone in it is caught once (6 damage, 1.2 s stun, coils), then slowed to 45% and cut for 1.2 every 0.5 s. 15 s cooldown. |
| 3 | UNRAVEL | She comes apart into strings and whips 26 studs forward. Nothing can touch her while she's string. Everyone she passed through is bound (9 damage, 1.3 s stun). 10 s cooldown. |
| G | ORA ORA STRING RUSH | Needs an enemy within 40 studs in front. A short cutscene plays for her (Stone Free's visor close up, then over her shoulder as the strings shoot out; toggle `TuskConfig.Cutscenes.StoneFree`). Strings wrap the target and reel them in, then 11 rush punches (2.2 each) and a final ORA!! (16, launches), none of which can be blocked. Nothing is spent if nobody's there. |
| Corpse | STRING CAGE | A cage of string snaps shut round her: everyone within 16 studs is bound (8 damage, 1.4 s stun). |

Unravel uses the character attribute `StringFormUntil` (iframes). The web's slow is the move modifier `StoneFreeWeb`.

Her animations are named `JL…` (`JLStance`, `JL_M1_1`…) because Joseph already uses `JO…`.
