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
| **KARS RISES** | the clip: face down, pushing up, kneeling, standing, head back, then **arms flung wide and up** | I HAVE BECOME THE ULTIMATE LIFE FORM! |
| GIORNO | twisted, back of the hand at his face, the other arm up over his head, hip out | I, GIORNO GIOVANNA, HAVE A DREAM. |
| DIO | arched far back, a hand over his face, the other arm thrown down and out | IT WAS ME, DIO! |
| PUCCI | one arm straight up to heaven, a hand on his chest, head raised | COUNT THE PRIME NUMBERS... 2, 3, 5, 7, 11, 13... |

Johnny replaced Josuke (Part 8) on 2026-12-03 (the user asked for a Johnny pose). The lines are the characters' famous lines; wording differs a little between translations. Over the head they wrap onto two lines; the wheel's centre shows them too.

![[emote_kars_rise.png]]

**How it plays:**
- The server checks you're alive and not posing more than once a second, then tells **every** client.
- Each client snaps your character into the pose (with an overshoot) and holds it.
- **ゴゴゴゴ** letters float and throb round you (after the rise, for Kars), and your line shows over your head.
- **Ending:** moving, jumping or using any move ends the pose, and your character's own stance comes back.

**The poses, reworked again (v3, 2026-12-03):** every pose was redone with the preview renders, with stronger silhouettes: one clear line per arm, a real stance, and the body turned three-quarters. Kars got his own end pose (`PoseKars`) after the rise.

Every emote now winds up first, with a quick crouch and the arms drawn in, then snaps into the pose with an overshoot. The colours in the renders below are only for reading them: red is the right arm, blue the left.

![[emote_poses_1.png]]
![[emote_poses_2.png]]
