---
tags: [world, map]
status: built
updated: 2026-11-29
---
# More Places (Mansion, Colosseum, Prison, Launch Site)
Four landmarks added in the last open ground of the [[SBR Map]] (found by an occupancy scan of the built map: none overlaps anything). Each is its own model in `SBRMap`. A model with a lower `Version` attribute than the builder's is rebuilt at start, which is how the Mansion upgrade reaches saved maps., built by `SBRMapBuilder.BuildExtraDistricts`, so a place whose map was **saved before** gets them at start (like [[Spiral Heights]]). Each one flattens its ground and has an NPC.

| Place | Where | What's there | NPC |
|---|---|---|---|
| **DIO's Mansion** (`DioMansion`, version 2) | west (-180, 110) | **Court:** an iron fence with spikes, an open gate under a "D I O" arch, a drive lined with hedges and lamps, a fountain with **DIO's golden statue**, a rose garden and a bench. **Hall:** a checkered marble floor and red runner, marble columns, portraits, a lit fireplace, a red grand stair up to a balcony with **DIO's throne** and his coffin, and candle chandeliers. The facade has arched windows, pilasters, a red rose window, a portico with marble columns and open doors, dormers and chimneys. **Wings:** the **library** (shelves, ladder, reading desk, globe) and the **bedchamber** (four-poster bed, wardrobe, mirror). Two spired towers, one with a clock. **Graveyard:** tombstones and a **crypt** with a sarcophagus. **DIO's Diary** hides in one of six places inside (`DiaryHide` markers). | Mansion Butler (hints at the diary) |
| **The Colosseum** (`Colosseum`) | south (100, -260) | A ruined ring of 32 arched bays, 1–3 tiers high, round a sand arena. Four seat rows, a podium wall and four gates, with fallen blocks around it. | Gladiator Fan |
| **The Prison** (`Prison`) | south-west (-170, -185) | Green Dolphin Street Prison: 16-high walls with barbed wire and a barred gate on the east side. Four watchtowers with searchlights, a two-storey cell block with barred windows and a walkway, and a yard with a hoop, benches and a pull-up bar. | Prison Guard |
| **The Launch Site** (`LaunchSite`) | north, past the river (-120, 390) | A rocket on its pad beside a red steel launch tower with swing arms and a beacon. Fuel tanks, a control bunker behind a berm, and the green **NewMoonPad**: Pucci's gravity point for [[Made in Heaven]]. | Launch Engineer (hints at the fourteen words) |

![[map_mansion.png]]
![[map_mansion_inside.png]]
![[map_colosseum.png]]
![[map_prison.png]]
![[map_launch.png]]
