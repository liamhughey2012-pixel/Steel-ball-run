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

**Moveset upgrade (2026-11-28):**
- **M1 finisher (4th hit):** turns their gravity over. They fall UP for 0.7 s, then it snaps back and slams them down (7 more damage, with a dust ring).
- **Surface Inversion:** now **turns them inside out**, so for 3 s the victim's screen is upside down ("INSIDE OUT!"). It does **×1.4** on anyone caught in a Gravity Flip zone or already inverted.
- **Center of Gravity:** first **everything falls toward C-Moon** for 0.7 s (26 studs: rings closing in, dust streaking in, 2 damage), then it turns and they're **flung out** (9 damage, ×1.25 if they were pulled in).
- **New Moon:** a **3-shot cutscene** for you: C-Moon's face close up, then looking up as a **green crescent moon** fills the sky (everyone near sees the moon), then wide and low with "NEW MOON". Each slam leaves a **crater** that knocks down anyone within 10 studs (6 damage). The wind-up is now 1.8 s.

| Input | Move | What it does |
|---|---|---|
| M1 | C-MOON COMBO | Strikes from wherever C-Moon is, even far away while you steer it. |
| 1 | GRAVITY FLIP | Press 1: a menu with **UP / DOWN / LEFT / RIGHT** (click it, or W A S D / the arrow keys; 1 again cancels; it closes by itself after 6 s). LEFT and RIGHT are relative to where your camera faces. The zone (13 studs across, 40 high, 4.5 s) flips gravity that way for enemies: UP and they fall into the sky, DOWN and they're pinned (slowed to 30%), LEFT/RIGHT and they fall sideways. Entering it does 4 damage, then 0.8 every 0.5 s, and a crash (9) when it snaps back. **Your own gravity flips too, whether you're steering C-Moon or not:** you fall that way, can **walk on the wall or ceiling** you land on (WASD moves you along it, jump pushes off it), and **your screen turns** so the new "up" is up. It lasts 10 s, or 2.5 s if there's nothing to stand on within 150 studs that way. DOWN puts your gravity back. 14 s cooldown. |
| 2 | SURFACE INVERSION | C-Moon's touch turns the nearest enemy (to C-Moon) inside out: 14 damage, then 3 bleeds of 2, slowed for 3 s. 13 s cooldown (3 s on a miss). |
| 3 | CENTER OF GRAVITY | Everything within 18 studs of C-Moon is flung away (8 damage). 10 s cooldown. |
| **R** | REMOTE CONTROL | Send C-Moon off and steer it with your movement keys at **any distance** (no range limit). It floats over walls. You stand still and your camera follows it, with a green thread linking you. R again brings it back. If you're hit while steering, it snaps back. |
| G | NEW MOON | Needs someone within 40 studs of C-Moon. A short close-up plays for you (`TuskConfig.Cutscenes.CMoonUlt`). Everyone near falls into the sky for 1.8 s, then is slammed back down (6 + 22, unblockable). |

**WALL WALKING (passive, 2026-11-28):**
- As C-Moon, walk into any wall and your gravity turns to it: you walk up it with the screen turned to match.
- On a wall, walk into the next wall or a ceiling and you switch to that; walk onto level ground and you're back to normal.
- Jump off (gravity's normal again a moment later) or walk off an edge (after half a second with nothing under you) to get down.
- No ability needed, and it works whether you're steering C-Moon or not. While you steer, your body stays put; once you're back in control of it, walk on walls as normal.
- **Z** (or D-pad right) turns it off and on.
- Try it at [[Spiral Heights]].
- **Fixed (2026-11-28): no more sinking into or phasing through buildings.**
  - You now stand at your normal height off any wall or ceiling (as the Humanoid does on the ground); you're pushed back out if you sink in, and kept weightless while you're on the surface.
  - Stepping onto a new wall places you standing on it.
  - Walking into something stops you rather than tunnelling through.
  - The turned camera keeps itself out of walls (Roblox's own camera wall check only knows the un-turned camera).
- It uses the same client gravity controller as Gravity Flip. Wall walking has no time limit, and switching surfaces keeps the screen turned and blends it to the new "up".

**How the gravity menu and wall walking work:**
- `TuskController.ability` now lets a character's visuals module take over a key: if `CMoonVFX.ability` returns true, 1 opens the menu instead of firing.
- The pick is sent as the ability's aim: `{ Aim, Gravity = direction, Kind }`, and `CMoon.lua` validates it.
- Your own gravity is client-side, and starts when the server confirms the zone:
  - The Humanoid goes into PlatformStand.
  - A VectorForce cancels the world's pull and pulls your way instead.
  - An AlignOrientation stands you on the surface.
  - A plane LinearVelocity walks you along it, camera-relative.
  - Your fall is capped at 70 studs/s.
- The screen turn uses two RenderSteps around the camera. One restores the camera script's own CFrame (so mouse-look keeps working); the other rotates the view about you, or about C-Moon while you steer it.

**How it's wired:**
- R is bound by `CMoonVFX` only while you're C-Moon, at a higher priority. R stays the Spin key for everyone else.
- It's sent as the new request `Special`, which `TuskService` routes to a module's `Special` function.
- Steering reuses John Rod's system: the client sends `Steer` input, and the server moves C-Moon and publishes `StandRemotePos` / `StandRemoteYaw`, which `TuskStand` draws.
- Gravity Flip pushes each caught enemy with a `LinearVelocity` (`CMoonGravity`) while they're inside the zone, and removes it when they leave or it ends. It skips Armored targets.

**Next:** as C-Moon you get a secret gravity point on the map. Say the fourteen words there and C-Moon becomes [[Made in Heaven]].

![[cmoon_green_baby_preview.png]]
