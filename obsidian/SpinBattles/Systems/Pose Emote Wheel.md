---
tags: [system, client, server, cosmetic]
status: built
updated: 2026-12-03
---
# JoJo Pose Emote Wheel
Client: `UI/EmoteClient`. Server: `EmoteService`. Remote: `Emote`. Poses: `TuskAnimation` ("Pose…" poses, "Emote…" and "KarsRise" sequences). List: `TuskConfig.Emotes`.

**Opening it:**
- **Hold B**, point at a pose with the mouse and let go.
- Or tap **POSES (B)** at the top right (under OUTFITS, VFX and RAID) and click or tap a pose. That also works on phones.
- On a gamepad, **Select** toggles the wheel.

**The 8 poses** (clockwise from the top):

| Pose | What it is | Line (the character's own words) |
|---|---|---|
| JOTARO | side-on, pointing straight at you, the other hand pulling his cap brim | YARE YARE DAZE. |
| JOSUKE (PART 4) | leaning back, one hand fixing the pompadour, the other arm swept down and out | WHAT DID YOU SAY ABOUT MY HAIR?! |
| **JOHNNY** | down on one knee (his legs), right arm aimed straight out like a Nail Shot, the left hand steadying it | I'M STILL AT MINUS... I WANT TO GET BACK TO ZERO! |
| JOSEPH | leaning in, finger thrust at you, fist on his hip, knees bent | YOUR NEXT LINE IS... |
| **KARS RISES** | the clip: **flat on his back** with his arms crossed (asleep, like in the pillar), sits up, draws his knees in, kneels, stands, head back, then **arms spread down and out, chest up**, all in one flowing motion, then the **Ultimate Life Form** aura (below) | I HAVE BECOME THE ULTIMATE LIFE FORM! |
| GIORNO | twisted, back of the hand at his face, the other arm up over his head, hip out | I, GIORNO GIOVANNA, HAVE A DREAM. |
| DIO | arched far back, a hand over his face, the other arm thrown down and out | IT WAS ME, DIO! |
| PUCCI | one arm straight up to heaven, a hand on his chest, head raised | COUNT THE PRIME NUMBERS... 2, 3, 5, 7, 11, 13... |

Johnny replaced Josuke (Part 8) on 2026-12-03 (the user asked for a Johnny pose). The lines are the characters' famous lines; wording differs a little between translations. Over the head they wrap onto two lines; the wheel's centre shows them too.

![[emote_kars_rise.png]]

**The Ultimate Life Form glow** (2026-12-03, from the user's clip of the anime reveal; the user then asked for **the body to glow instead** of a sun, rays and crystals in the scene). It starts at 4.75 s, as Kars throws his head back. Code: `ultimateLife()` in `UI/EmoteClient`, switched on by `Aura = "UltimateLife"` on the Kars entry in `TuskConfig.Emotes`.
- **His body glows:** a Highlight fills him with white-gold light that pulses toward green, with a **rainbow outline** that keeps cycling through the colours.
- **A warm light on his torso** (a PointLight, range 18) that throbs with the glow.
- **Rainbow sparkles** drift up off his body (a ParticleEmitter using the built-in sparkle texture).
- **14 short rainbow rays** fan out from just behind his body and turn slowly. Each viewer's client places them on the far side of him from that viewer's camera, so he always looks lit from behind.
- **A soft warm flash** on the screen for anyone watching from within 100 studs.
- His ゴ letters and his line are green, like the kana in the clip.
- Ending the pose fades it all out over 0.45 s.
- His end pose is **arms spread down and out, chest up and head raised**, as in the clip.
- (The first version had a giant sun, big rays and crystal spikes in the scene. It was replaced the same day.)

**How it plays:**
- The server checks you're alive and not posing more than once a second, then tells **every** client.
- Each client snaps your character into the pose (with an overshoot) and holds it.
- **ゴゴゴゴ** letters float and throb round you (after the rise, for Kars), and your line shows over your head.
- **Ending:** moving, jumping or using any move ends the pose, and your character's own stance comes back.

**The poses, reworked again (v3, 2026-12-03):** every pose was redone with the preview renders, with stronger silhouettes: one clear line per arm, a real stance, and the body turned three-quarters. Kars got his own end pose (`PoseKars`) after the rise.

**Smoother animation (2026-12-03):**
- Every emote winds up with a slower crouch (Smooth ease), then **glides** into the pose (about 0.5 s) with a gentle drift past it that eases back. This is the new "Soft" ease: the overshoot fades in and out with the motion, so there is no snap or stop-start.
- The blend into the held pose no longer fights the emote clip frame by frame (that caused jitter at the start).
- The breathing on a held pose fades in over 0.8 s instead of popping on.
- Ending a pose (moving, jumping, a move) cuts the clip short, even Kars mid-rise, and glides out over 0.35 s.
- All blends now use smootherstep (no sudden start or stop).
- **Kars rise (v2):** he now starts on his back, not face down. The rise is about 5.5 s and uses the new **"Flow"** ease: one unbroken curve (Hermite spline on the pose values) through sit-up, tuck, kneel, stand and head back, so he never stops at each step. The letters come in at 4.8 s and his line at 5.0 s. The colours in the renders below are only for reading them: red is the right arm, blue the left.

![[emote_poses_1.png]]
![[emote_poses_2.png]]
