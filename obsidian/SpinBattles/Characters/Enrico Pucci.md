---
tags: [character, pucci, whitesnake]
status: built
updated: 2026-11-28
---
# ENRICO PUCCI (WHITESNAKE)
A visitor from Part 6 (Stone Ocean), last in the character list. He is Act 36, and his numbers are in `TuskConfig.Pucci`.
- Server moves: `TuskActs/Pucci`
- Outfit: `PucciOutfit`
- Visuals: `TuskActVFX/PucciVFX`
- Stand model: `TuskActVFX/WhitesnakeStand`
- Scripts: `Pucci_Server` + `Pucci_Client`

Matched to the two reference images the user sent (2026-11-28).

Whitesnake pulls discs out of people. Taking someone's Stand disc uses the existing `SilencedUntil` attribute, so `TuskService` refuses their abilities and ultimate, and NPCs respect it too.

![[pucci_whitesnake_preview.png]]
**Pucci:**
- Short white hair cropped close with lines shaved in, brown skin, a scar down his forehead and sharp brows.
- A long charcoal priest's robe to his ankles, with a silver clerical collar and an ornate gold cross (forked, curled ends) across his chest.
- Two gold stripes down the front to the hem, a slit with gold trim, and a gold band on his right wrist.
- He stands with a hand on his hip, the other raised palm up.

**Whitesnake:**
- Muscular and grey-lavender, written all over with the letters of DNA (A T G C).
- A black open vest studded with gold, a black collar with gold spikes, and a studded black belt.
- A black helmet with a crown of tall black spikes, and a black mask band over pale slit eyes.
- Black wristbands, gold claws, a shining disc in its left hand, and black studded boots.

| Input | Move | What it does |
|---|---|---|
| M1 | WHITESNAKE COMBO | Fists; the 4th hit launches. |
| 1 | STAND DISC | Whitesnake reaches into the nearest enemy in front (10 studs), and a gold disc pops out of their head into its hand. 8 damage, and **no abilities or ultimate for 4 s** ("NO STAND" over them). 16 s cooldown (3 s on a miss). |
| 2 | MELTING FOG | Lavender fog rolls out 16 studs round him for 5 s. Everyone in it melts: 1.5 damage every 0.5 s and slowed to 60%. Their screen goes misty with runs of colour. 18 s cooldown. |
| 3 | COMMAND DISC | A disc flies into the nearest enemy in front (14 studs): a big "STOP.", and they turn pale and freeze for 1.8 s (7 damage). 12 s cooldown. |
| G | DISC EXTRACTION | Needs an enemy in front within 16 studs. They're held, and a short cutscene plays for him (low beside the victim, looking up at Whitesnake; toggle `TuskConfig.Cutscenes.Whitesnake`). Two discs burst out (gold Stand, silver memory): 22 damage, unblockable, **8 s with no abilities or ultimate**, and slowed to 55%. The victim's screen drains grey with "YOUR MEMORIES WERE STOLEN". |
| Corpse | MELTING DREAM | Everyone within 18 studs melts for a moment (6 damage, 1.2 s stun). |

His animations are named `PU…`.

**C-Moon:** every 7 minutes a [[Green Baby]] turns up on the map. Only Pucci sees it (highlighted green) and can take it in: a cutscene plays, then Whitesnake becomes [[C-Moon]] until he goes down.
