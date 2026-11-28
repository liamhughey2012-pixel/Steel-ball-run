---
tags: [character, pucci, c-moon]
status: built
updated: 2026-11-28
---
# C-MOON (Enrico Pucci, Act 37)
This is what Whitesnake becomes when [[Enrico Pucci]] takes in the [[Green Baby]]. It lasts until he goes down, then he's back to Whitesnake (Act 36). Numbers: `TuskConfig.CMoon`.
- Server moves: `TuskActs/CMoon`
- Visuals: `TuskActVFX/CMoonVFX`
- Stand model: `TuskActVFX/CMoonStand`

All of it is in the Pucci pack (`Pucci_Server` + `Pucci_Client`). Matched to the five reference images the user sent (2026-11-28).

**Look:**
- A lean, pale body with deep-cut abs, and dark striped bands across the chest written with DNA letters ("GACTGACT").
- A green mantle over the shoulders: a collar plate and a V of straps down the chest, studded with green arrow-shaped spikes pointing outward.
- Green gauntlets with ragged cuffs.
- A ragged green belt over yellow shorts with a gold buckle, and green boots.
- A long green helmet-head with a horn curling up, red eyes ringed with yellow markings, a yellow sigil on the brow and a wide toothy grin.

| Input | Move | What it does |
|---|---|---|
| M1 | C-MOON COMBO | Strikes from wherever C-Moon is, even far away while you steer it. |
| 1 | GRAVITY FLIP | A zone (13 studs across, 40 high, for 4.5 s) where gravity points **the way you aim**. Aim at the sky and they fall upward. Aim at the ground and they're pinned flat (slowed to 30%). Aim level and they fall sideways that way. Entering: 4 damage. Then 0.8 every 0.5 s while they're in it. When it ends, gravity snaps back and everyone it caught crashes (9). The zone is 14 studs in front of you, or round C-Moon while you're steering it. 14 s cooldown. |
| 2 | SURFACE INVERSION | C-Moon's touch turns the nearest enemy (to C-Moon) inside out: 14 damage, then 3 bleeds of 2, slowed for 3 s. 13 s cooldown (3 s on a miss). |
| 3 | CENTER OF GRAVITY | Everything within 18 studs of C-Moon is flung away (8 damage). 10 s cooldown. |
| **R** | REMOTE CONTROL | Send C-Moon off and steer it with your movement keys at **any distance** (no range limit). It floats over walls. You stand still and your camera follows it, with a green thread linking you. R again brings it back. If you're hit while steering, it snaps back. |
| G | NEW MOON | Needs someone within 40 studs of C-Moon. A short close-up plays for you (`TuskConfig.Cutscenes.CMoonUlt`). Everyone near falls into the sky for 1.8 s, then is slammed back down (6 + 22, unblockable). |

**How it's wired:**
- R is bound by `CMoonVFX` only while you're C-Moon, at a higher priority. R stays the Spin key for everyone else.
- It's sent as the new request `Special`, which `TuskService` routes to a module's `Special` function.
- Steering reuses John Rod's system: the client sends `Steer` input, and the server moves C-Moon and publishes `StandRemotePos` / `StandRemoteYaw`, which `TuskStand` draws.
- Gravity Flip pushes each caught enemy with a `LinearVelocity` (`CMoonGravity`) while they're inside the zone, and removes it when they leave or it ends. It skips Armored targets.

**Next:** as C-Moon you get a secret gravity point on the map. Say the fourteen words there and C-Moon becomes [[Made in Heaven]].

![[cmoon_green_baby_preview.png]]
