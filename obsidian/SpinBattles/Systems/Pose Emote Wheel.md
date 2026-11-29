---
tags: [system, client, server, cosmetic]
status: built
updated: 2026-11-29
---
# JoJo Pose Emote Wheel
Client: `UI/EmoteClient`. Server: `EmoteService`. Remote: `Emote`. Poses: `TuskAnimation` ("Pose…" poses, "Emote…" and "KarsRise" sequences). List: `TuskConfig.Emotes`.

**Opening it:**
- **Hold B**, point at a pose with the mouse and let go.
- Or tap **POSES (B)** at the top right (under OUTFITS, VFX and RAID) and click or tap a pose. That also works on phones.
- On a gamepad, **Select** toggles the wheel.

**The 8 poses** (clockwise from the top):

| Pose | What it is | Line |
|---|---|---|
| JOTARO | the point: right arm straight out, left hand in his pocket, leaning back | YARE YARE DAZE |
| JOSUKE (PART 4) | a hand up fixing his pompadour, the other on his hip, hips cocked | DON'T TALK ABOUT MY HAIR |
| JOSUKE (PART 8) | the JoJolion twist: crouched, one arm curved over his head, the other across his chest | WHO AM I? |
| JOSEPH | pointing across ("your next line is..."), the other hand on his hip | YOUR NEXT LINE IS... |
| **KARS RISES** | the clip: **face down on the ground, pushing himself up, kneeling, standing tall, head back** (4.4 s) | THE ULTIMATE BEING |
| GIORNO | a hand across his chest, the other raised by his face, legs crossed | I HAVE A DREAM |
| DIO | WRYYY: leaning far back, arms flung wide, head back | WRYYYYY! |
| PUCCI | pointing up to heaven, the other hand on his heart | HEAVEN IS NEAR |

![[emote_kars_rise.png]]

**How it plays:**
- The server checks you're alive and not posing more than once a second, then tells **every** client.
- Each client snaps your character into the pose (with an overshoot) and holds it.
- **ゴゴゴゴ** letters float and throb round you (after the rise, for Kars), and your line shows over your head.
- **Ending:** moving, jumping or using any move ends the pose, and your character's own stance comes back.

**The poses, reworked (v2):** every pose now has a real stance, with wide or crossed legs, the hips cocked, and the body twisted three-quarters to the camera.
- **Jotaro:** points straight ahead with one hand at his cap brim.
- **Josuke (4):** one hand on the pompadour, the other palm out.
- **Josuke (8):** a deep crouching twist with an arm over his head.
- **Joseph:** leans in, points up ("your next line is…") with a hand on his hip.
- **Giorno:** a hand across his face, the other arm over his head, legs crossed.
- **DIO:** leans back, one arm flung up and one out wide.
- **Pucci:** one finger to heaven, a hand at his chest.
- **Kars:** stands at the end chest out, arms spread and head back.

Every emote now winds up first, with a quick crouch and the arms drawn in, then snaps into the pose with an overshoot. The colours in the renders below are only for reading them: red is the right arm, blue the left.

![[emote_poses_1.png]]
![[emote_poses_2.png]]
