---
tags: [character, gyro]
status: built
updated: 2026-11-22
---
# Gyro Zeppeli: Steel Ball master
Pick him from the character dropdown (top-left card ▼ → GYRO ZEPPELI → SELECT). Numbers: `TuskConfig.Gyro`.
He always holds the green Steel Ball, spinning in his right hand.

**Look** (`GyroOutfit`, everyone sees it): your own clothes stay on. Gyro gets his **hat** from the owner's pictures (tan, wide brim with slots cut all round, slits round the crown, domed top, two big ridged silver goggles on a dark strap) and long blond hair. Your own hats and hair are hidden while you play Gyro.

| Input | Move | What it does |
|---|---|---|
| M1 ×4 | STEEL BALL COMBO | jab, hook, kick, then a spinning-ball smash that hits everyone close |
| 1 | STEEL BALL THROW | the ball flies out, then spins back to his hand; it can hit again on the way back |
| 2 | SPIN TORNADO | bowls the ball along the ground: a green tornado travels forward for 2.2 s, sucking enemies in and juggling them, then bursts (stops at walls) |
| 3 | SPIN VIBRATION | presses the spinning ball into the enemy in front: long paralysis stun and a small launch |
| G | BALL BREAKER | charge: the Golden Rectangle (nested golden-ratio squares + spiral) forms in front of Gyro, 3 rings spin up round the ball · shot: giant ball trailing a spinning spiral · vortex: a ghostly skeletal Ball Breaker spirit rises and spins, rings shrink inward, dust swirls in · burst: green energy pillar, the spirit shatters, layered shockwaves |

- No Tusk Sneak and no Acts: Gyro is one form, and dying keeps you as Gyro.
- Code: server `TuskActs/GyroZeppeli`, client `TuskActVFX/Gyro` (registered internally as "Act 5").

Status: 🧪 built, not yet tested in Studio.

## Animations (procedural, whole-body)
Idle: ball held up at the chest, spinning. M1: jab → hook → front kick → overhead ball smash. Throw: baseball pitch with a leg lift. Tornado: underhand bowl. Spin Vibration: palm press. Ball Breaker: swaying wind-up, then the big pitch.

## Spin Vibration visuals
Wind-up: three tight green rings and a charge gathering on the ball in his hand. Hit: flash, starburst, a golden spiral pressed into the air (plus a Golden Rectangle on a hit), jittering zigzag "vibration" lines, four ripples pushed forward, heat haze; on a hit the ground cracks and sparks fly. Camera shake and a small FOV punch for Gyro.

## Steel Ball Throw bounces
The ball bounces off walls up to **3** times (`TuskConfig.Gyro.SteelBallThrow.MaxBounces`), keeping the range it has left and coming off each bounce 8% faster. Bank shots hit harder: +2 damage per bounce (`BounceBonusDamage`). Each enemy is hit once per throw. After the last bounce (or when it hits someone or runs out of range) it spins back to Gyro's hand. Bounce visuals: a ring flat on the wall, starburst, sparks along the new direction and a "BOUNCE x2" popup.

## Stand: Ball Breaker
Gyro's Stand is **Ball Breaker** (character card and dropdown say so; not "Steel Balls"). In his ultimate, Ball Breaker rises out of the vortex as in the owner's picture: a green ribbed figure with long arms and legs, a flat round lid head, pink bulbs all over and gold lightning crackling around it, then shatters into green, pink and gold sparks.
![[ball_breaker_vs_picture.png]]

## With the Saint's Corpse EYES (Act 29)
While Gyro holds the corpse's **Eyes**, he puts them to use: the eye is set into his steel ball. His face stays as normal; the eye in his face was removed on 2026-11-28.

**Reference: the anime clip the cutscene is built from** (the user's recording). Every shot length and colour in the cutscene is matched to this:

![[gyro_eyes_reference_clip.mp4|Reference clip · Gyro gets the Saint's Corpse eyes (10.75 s)]]

**The cutscene (2026-11-28; rebuilt frame by frame against the user's anime clip):** when *you* pick up the Eyes as Gyro. It lasts 10.75 s, exactly as long as the clip, and every shot length is measured from it:
1. **0.00–0.40 s, wide:** from high in front, he kneels in the dunes. The picture fades in from dark into a bright cyan-teal grade, and his long hair and a green cape whip to the side in the wind, with sand and streaks blowing past.
2. **0.40–1.57 s, his palm:** close on his cupped hand. The Saint's eyes have melted into glowing pale-cyan liquid, with three thin streams running out between his fingers and drops falling. There's no eyeball here, just as in the clip.
3. **1.57–3.13 s, the hat:** straight down on his bowed hat (the crown, the slotted brim, the goggles at the front), held still.
4. **3.13–5.45 s, the goggles:** right on the goggles, the camera tilting slowly down until the brim's edge shows. His eyes begin to glow cyan underneath.
5. **5.45–7.80 s, under the brim:** the grade drops to deep indigo. From just outside the brim, the camera tilts down past his glowing eye to the big eyeball now set in his cheek. It's lavender in the shadow, with a pale blue iris, a crescent of light and creases round the socket, and it stares.
6. **7.80–9.40 s, the panels:** three slanted panels with thick white borders slide in over the held shot, in the clip's order and timing. First the RIGHT one (7.8 s: a pale face, lime-green hair, a wide-open eye, purple lips). Then the LEFT one (8.4 s: cyan skin, a yellow-green slit eye). Then the MIDDLE one pops in (8.85 s: a big black-ringed eye with lashes and cracked skin). There's no text and no flash.
7. **9.40–10.75 s, the grin (end frame):** washed out pale blue, a close shot from his right with a slight tilt, as in the clip. His own eyes are almond-shaped (white, glowing cyan iris, heavy dark lids and folds). The cheek eye is bigger (larger than his own eyes) and sits beside the grin. He has a long shaded nose with nostrils, a wide grin pulled to one side with two rows of engraved gold teeth ("GO! GO!" / "ZEPPELI"), and thick glossy teal lips with upturned corners, smile lines and a shine on the lower lip. There are teal studs along his jaw, hatching on his cheeks and long pale strands of hair either side. A glint sweeps across the teeth and sparkles off the end.

![[gyro_grin_endframe.png]]

**The film layer on top (same shots, same timing):**
- Depth of field follows each shot's subject (the liquid, the hat, the goggles, his face), with the rest soft.
- Bloom makes the liquid and his eyes really glow (strongest under the brim).
- A slow handheld drift on every shot.
- The liquid lights his hand cyan and glitters.
- His eyes flicker on (on, off, on, steady) and throw cyan light on his face.
- **THE STARE:** the cheek eye arrives rolled up into his head (only the white showing). As the camera reaches it, it rolls down and locks onto the camera, the pupil shrinking to a pinpoint, with a ring of light, anime focus lines rushing in and a bloom flash. It keeps staring at you through the panels and the grin.
- A glint sweeps across the gold teeth, with a sparkle off the end.

**The anime's colours on his hat** (added 2026-11-28 after comparing the game's shots with the clip side by side). During the cutscene only, and only on your screen, his hat takes the clip's colours, and everything goes back afterwards:
- An olive-yellow hat with a dark navy brim underside, navy brim slots and crown slits.
- Big teal goggle lenses with dark slits.
- The raised oval panel on top of the crown.

The hat-top and goggle shots now aim at the real hat-top and goggle parts, so the goggle close-up frames the goggles like the clip. The shots under the brim are lighter (indigo, not black), and his eyes glow pale cyan-white as in the clip.

![[gyro_eyes_clip_vs_game.png]]
*The clip (left) and the game (right): the hat from above, the goggles, under the brim.*

He stays kneeling the whole time and only lifts his head for the grin. There are no title cards, just as in the clip. Everything it adds (the liquid, cheek eye, glowing eyes, mouth, hair, cape and grade) only shows for you and is removed when it ends or you skip it.

![[gyro_eyes_cutscene_shots.png]]
*Test renders of shots 1–5 and 7 (on a standing test rig, with the head bowed).*

It won't replay within 20 s. Toggle: `TuskConfig.Cutscenes.GyroEyes`. Code: `GyroEyesVFX` (playEyesCutscene); poses `GyroKneel`, `GyroKneelLook` and `GyroGrin`, and action `GyroEyesKneel` in TuskAnimation. His moves change; when he loses the Eyes or goes down, he's back to Act 5. Numbers: `TuskConfig.GyroEyes`. Server: `TuskActs/GyroEyes`, which also watches for the switch. Visuals: `TuskActVFX/GyroEyesVFX`. Both are in Gyro's pack.

| Input | Move | What it does |
|---|---|---|
| M1 | STEEL BALL COMBO | as ever |
| 1 | SCAN SHOT | like the anime: he **tosses the eye-ball up**, throws a **second steel ball into it** at the top, and knocks it **down** onto the nearest enemy in front. It comes from above, so it goes over cover, and steers after them: 13 damage, plus 5 where it lands (6-stud splash), and they're revealed to him for 6 s. 7 s |
| 2 | SCAN | every enemy within 130 studs is revealed to him through walls (green glow, an eye over their head) for 8 s, and his hits on them do +20%. **Vibration lines** ripple across the ground: five waves roll out one after another, each further and paler, then pairs of wavy rings (near and wide) and jittering dashes round him while the scan lasts, and small rings pulse under everyone revealed. 14 s |
| 3 | EYE RICOCHET | the eye-ball **hops in arcs** from enemy to enemy (up to 5), bouncing off the ground between on long hops. Each hit does more than the last (6, 8, 10, 12, 14), with a climbing "1 HIT… 5 HITS!" count, and the last one is sent flying. Then the ball **flies back to his hand**. 9 s |
| G | SCAN: GOLDEN SPIN | the eyes find the nearest enemy anywhere within 200 studs. A golden-spinning ball goes **straight through everything** to them: 26 damage, can't be blocked, paralysed 2 s. Anyone in its path takes 10 |

![[gyro_eye_ball_preview.png]]
**The eye-ball (matched to the art, 2026-11-28):** a green ball with darker streaks, a big white eyeball bulging out, a gold-brown iris ringed with dark flecks, orange spin arcs whirling round it, and gold-white sparkles. Used everywhere: in his hand, Scan Shot, Ricochet and Golden Spin.

**Look (polished 2026-11-27):**
- The eye-ball in his hand has a green spin ring circling it, and the eye "looks" now and then (a thin green beam sweeps out).
- Combo: the ball whirls on each swing, the 4th hit throws off a spin ring, and the finisher sends out a vibration ring.
- Scan Shot: spin rings, green afterimages and a lock-on beam to the target. On a hit, spiral ripples, a vibration ring and an eye opening over the target.
- Scan: a big eye opens over his head, green scan lines sweep his screen, and vibration lines ripple across the ground.
- Ricochet: a fading green zigzag of its path, with a ripple and a vibration ring at each bounce.
- Golden Spin: a turning golden rectangle locks onto the target, a gold eye opens over Gyro, a gold spin gathers in his hand and a "SCAN / GOLDEN SPIN" title appears. A golden helix unwinds along the path, and golden rectangles burst out where it hits.

### Variants (2026-11-28)
The moves change **in the air** (jump, then use them) and **while Scan is active**. A name pops up over him for each. Numbers: `TuskConfig.GyroEyes.Variants`.

| Move | In the air | While scanning |
|---|---|---|
| 1 Scan Shot | **SKY SCAN**: no toss; straight down from where he is, 25% faster, 15 damage, a bigger 9.6-stud landing (7) | **SPLIT SHOT**: the struck ball splits in a golden burst onto up to 3 scanned enemies (9 each) |
| 2 Scan | **SKY EYE**: sees 40% further (182 studs) and slams a vibration into the ground below (11 studs, 4 damage, 1 s stun) | (on cooldown) |
| 3 Eye Ricochet | **DOWNWARD RICOCHET**: smashes the ground in front first (7 studs, 6 damage, launches), then hops on from the crater to anyone near | **TRACKING RICOCHET**: only goes for scanned enemies, 60-stud hops, one extra hop, can't be blocked |
| G Golden Spin | | **FULL SCAN** on a scanned target: +35% damage (35) and 1 s more paralysis |

**Shop:** Gyro buying a Steel Ball gets a **Spin boost** for 60 s: +20% damage, +10% speed and abilities recharge 25% faster (`TuskConfig.ShopBalls.GyroBoost`).
