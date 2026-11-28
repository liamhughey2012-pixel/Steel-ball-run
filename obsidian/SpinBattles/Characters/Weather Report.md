---
tags: [character, weather-report]
status: built
updated: 2026-11-28
---
# WEATHER REPORT
A visitor from Part 6 (Stone Ocean); the man and his Stand share the name. He's last in the character list, as Act 35. Numbers: `TuskConfig.WeatherReport`.
- Server moves: `TuskActs/WeatherReport`
- Outfit: `WeatherReportOutfit`
- Visuals: `TuskActVFX/WeatherReportVFX`
- Stand model: `TuskActVFX/WeatherReportStand`
- Scripts: `WeatherReport_Server` + `WeatherReport_Client`

He controls the weather round him. His lightning works with the server's rain (see [[WeatherService]]), and his ultimate brings the rain itself. That also helps [[Blackmore]], who walks on raindrops.

His outfit is matched to the reference image the user sent (2026-11-28). The Stand is still a first pass.

![[weather_report_preview.png]]
**Weather Report:**
- A white fluffy hood-hat over his head and down to his jaw, with a shaggy edge round his face.
- Two little gold horns on top of the hat, each with a dark triangle mark under it.
- Heavy-lidded dark eyes, pale brows and full lips.
- A dark navy top torn full of ragged holes (front, back and the short sleeves), with a wide torn neckline.
- Dark trousers, dark boots and bare forearms.

**The Stand:**
- A tall, smooth white-lavender body with slate-blue weather-front lines.
- A glowing raindrop emblem on its chest.
- Cloud puffs piled on its shoulders, waist, wrists and ankles.
- A domed helmet with a cloud crest, a dark faceplate and a glowing pale-blue visor slit.

| Input | Move | What it does |
|---|---|---|
| M1 | WEATHER REPORT COMBO | Punches with white gust streaks. The 4th is a GUST that blasts them away. |
| 1 | LIGHTNING | A thundercloud gathers over the nearest enemy in front (up to 45 studs), then a bolt: 12 damage and a 1 s stun. **In the rain:** ×1.5, and it jumps to a second enemy within 14 studs (9). 10 s cooldown (3 s if nobody's there). |
| 2 | CLOUD SUIT | Cloud swirls round him for 5 s, and every hit on him does only 55%. 16 s cooldown. |
| 3 | CYCLONE | A whirlwind tears 32 studs along the ground. Anyone it reaches is lifted, spun and thrown (9 damage). 11 s cooldown. |
| G | HEAVY WEATHER | Needs someone within 55 studs he can see. A short cutscene plays for him (looking up past him at the sky; toggle `TuskConfig.Cutscenes.HeavyWeather`). The sky darkens and a rainbow arcs over him. Everyone caught starts turning into a snail: a shell on their back and a slime trail, slowed to 35% and taking 2 every 0.5 s for 6 s (unblockable). If it isn't already raining, it rains for 25 s. |
| Corpse | THUNDERSTORM | Lightning strikes everyone within 20 studs (9 damage, 1 s stun). |

**Attributes and engine hooks:**
- Cloud Suit sets the character attributes `CloudSuitUntil` and `CloudSuitResist`, which `CombatAdapter.dealHit` reads.
- Heavy Weather's slow is the move modifier `HeavyWeather`.
- The rain uses `ReplicatedStorage.SpinRaining` / `SpinRainEnds`. His rain only ends itself, never the server's own.
- His animations are named `WR…`.
