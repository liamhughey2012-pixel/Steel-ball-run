---
tags: [world, map]
status: built
updated: 2026-11-29
---
# More Places (Mansion, Colosseum, Prison, Launch Site)
Four landmarks added in the last open ground of the [[SBR Map]] (found by an occupancy scan of the built map: none overlaps anything). Each is its own model in `SBRMap`, built by `SBRMapBuilder.BuildExtraDistricts`, so a place whose map was **saved before** gets them at start (like [[Spiral Heights]]). Each one flattens its ground and has an NPC.

| Place | Where | What's there | NPC |
|---|---|---|---|
| **DIO's Mansion** (`DioMansion`) | west (-180, 110) | A dark manor with a hollow grand hall you can fight in (red carpet, a grand staircase up to a balcony, a coffin, chandeliers). Two spired towers, the right one with a clock, a portico with columns, an iron-fenced court with a gate, and a graveyard. | Mansion Butler (hints at the corpse and Heaven) |
| **The Colosseum** (`Colosseum`) | south (100, -260) | A ruined ring of 32 arched bays, 1–3 tiers high, round a sand arena. Four seat rows, a podium wall and four gates, with fallen blocks around it. | Gladiator Fan |
| **The Prison** (`Prison`) | south-west (-170, -185) | Green Dolphin Street Prison: 16-high walls with barbed wire and a barred gate on the east side. Four watchtowers with searchlights, a two-storey cell block with barred windows and a walkway, and a yard with a hoop, benches and a pull-up bar. | Prison Guard |
| **The Launch Site** (`LaunchSite`) | north, past the river (-120, 390) | A rocket on its pad beside a red steel launch tower with swing arms and a beacon. Fuel tanks, a control bunker behind a berm, and the green **NewMoonPad**: Pucci's gravity point for [[Made in Heaven]]. | Launch Engineer (hints at the fourteen words) |

![[map_mansion.png]]
![[map_colosseum.png]]
![[map_prison.png]]
![[map_launch.png]]
