---
tags: [character, pucci, made-in-heaven]
status: built
updated: 2026-11-28
---
# MADE IN HEAVEN (Enrico Pucci, Act 38)
The last form of [[Enrico Pucci]]'s Stand: Whitesnake → [[C-Moon]] (the [[Green Baby]]) → **Made in Heaven**. It lasts until he goes down, then he's back to Whitesnake. Numbers: `TuskConfig.MadeInHeaven`, `TuskConfig.Heaven`.

| Part | Code |
|---|---|
| Server moves | `TuskActs/MadeInHeaven` |
| The way to get it | `HeavenService` |
| Visuals | `TuskActVFX/MadeInHeavenVFX` |
| Stand model | `TuskActVFX/MadeInHeavenStand` |
| Script it ships in | `Pucci_Server` / `Pucci_Client` (all in the Pucci pack) |

## How to get it (the way to heaven)
1. **Be C-Moon.** A **gravity point** is chosen for you: the rocket pad at the **Launch Site** (Cape Canaveral, north of the river, see [[More Places]]). If the map has no launch site, it's 180–340 studs from the middle instead. Only you see it: a tall green-white beam with rings spiralling up it, and "THE NEW MOON · 240m" over it. Nobody else sees it, and only you get its prompt.
2. **Go there and hold E.** Say the **fourteen words**, standing still (about 12 s). Each word appears big on your screen ("7 / 14") with a spiral of light winding up round you, and anyone near sees the words over your head. The words are: SPIRAL STAIRCASE, RHINOCEROS BEETLE, DESOLATION ROW, FIG TART, RHINOCEROS BEETLE, VIA DOLOROSA, RHINOCEROS BEETLE, SINGULARITY POINT, GIOTTO, ANGEL, HYDRANGEA, RHINOCEROS BEETLE, SINGULARITY POINT, SECRET EMPEROR.
3. **Don't get hit.** A hit, stepping off the point or stopping being C-Moon **breaks the words** ("THE WORDS WERE BROKEN"). You can start again after 4 s.
4. **The fourteenth word: the cutscene.** It takes about 7.5 s, it's skippable, and you can't be hurt while it plays (toggle `TuskConfig.Cutscenes.MadeInHeaven`):
   1. Low, looking up: arms raised, the sky darkens and a pale new moon appears, with a spiral of light.
   2. C-Moon behind you spins faster and faster and cracks with white light.
   3. A whiteout, and Made in Heaven gallops toward you out of the light.
   4. Wide and low: it rears behind you, and the sun begins to race across the sky. "MADE IN HEAVEN · TIME ACCELERATES".

   Then you're Made in Heaven. Players nearby see a pillar of light.

## Look
Matched to the five reference images the user sent (2026-11-28): a muscular silver-white **rider grown out of a white horse**.

**The rider:**
- Glossy silver-white and muscular, with round **gauges** (white dials, cyan rims, gold needles) on its shoulders and forearms.
- A dark head with a **gauge for a face** (gold rim, cyan arc) and **green wire** coiled round it.
- A fan of **white feathers with pink tips** spread out behind its head like wings.

**The horse:**
- White-silver, with a black stripe slanting across its shoulder and a big gauge on each flank.
- Its own long head and ears, with a **gold gear gauge** on the brow and **gold plates** (blinkers) with little dials on each side.
- A **red bridle**, and **red reins** running back to the rider's hands.
- **Gold hooves**, and a long **gold tube tail** curving up and back.
- The front legs move with the Stand's animations; the back legs are fixed.

![[made_in_heaven_preview.png]]

## Moves
| Input | Move | What it does |
|---|---|---|
| Passive | ACCELERATED TIME | Always 30% faster. |
| M1 | MADE IN HEAVEN COMBO | A blur of quick strikes (0.2 s apart). |
| 1 | SPEED BLITZ | He streaks 45 studs ahead in an instant, leaving a trail of afterimages. Everyone on the line takes 10. 7 s cooldown. |
| 2 | ACCELERATED KNIVES | 8 knives that speed up as they fly, all into the nearest enemy in front (2.5 each; the last one knocks back). 10 s cooldown. |
| 3 | TIME ACCELERATION | For 6 s he's 1.6× faster and his combo comes twice as quick. A clock ring with a sweeping hand surrounds him, with speed lines. 18 s cooldown. |
| G | UNIVERSE RESET | Needs someone within 60 studs. Everyone caught is held for 3 s while **a cutscene plays for him** (toggle `TuskConfig.Cutscenes.MadeInHeavenUlt`): the speed dial's needle spinning up, then looking up as the sun races across the sky, then wide round him: "UNIVERSE RESET". Everyone near sees the sky race day-night-day. Then a white flash, "THE UNIVERSE HAS RESET", and everyone caught takes 30 (unblockable, thrown). He can't be hurt during it. |

## Universe Reset cutscene (2026-11-28, wind-up 3.8 s)
1. Pucci, close: "MADE IN HEAVEN".
2. The speed dial, its needle spinning up.
3. Looking up: **the sun races round the sky**, leaving a burning trail, faster and faster, while stars come out.
4. Wide round him: everyone frozen, and **Made in Heaven a blur of afterimages** racing round them in two rings.
5. Looking straight up: **the stars spiral in to a white point**, a whiteout, then "UNIVERSE RESET · TIME HAS REACHED ITS END".

Everyone near still sees the sky race day-night-day. The reset hit (30, unblockable) lands when the cutscene ends.

## How it's wired
- **The point:** the server picks it each second for any player on Act 37 and puts it in the character attribute `NewMoonPoint`. There's also an invisible part tagged `NewMoonPoint` (attribute `OwnerId`) with the prompt, which only the owner's client turns on.
- **The words:** while he says them, `HeavenChannel` is set and he's held still (move modifier `HeavenWords` = 0). A `CombatAdapter` Hit breaks them.
- **The events:** WorldFX `Heaven` phases are `Point`, `Begin`, `Word`, `Broken`, `Ascend` and `Awakened`.
- **The time-lapse:** it spins `Lighting.ClockTime` locally and puts it back afterwards.
