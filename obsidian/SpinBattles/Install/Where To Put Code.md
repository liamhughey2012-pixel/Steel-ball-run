---
tags: [install, code]
updated: 2026-11-22
---
# Where To Put Code

Every script in Spin Battlegrounds, and exactly where it goes in Roblox Studio. Click a script name to open its note with the full code.

## The rules
1. **Make the containers first**, before any ModuleScripts:
   - Folder `SpinShared` in **ReplicatedStorage**
   - Script `SpinServer` in **ServerScriptService**
   - LocalScript `SpinClient` in **StarterPlayer › StarterPlayerScripts**
   - Folder `SpinTools` in **ServerStorage**
2. **Names must match exactly**, capitals included. The scripts find each other by name.
3. **"Inside a script"** means right-click that Script or LocalScript itself and insert there.
4. Three extra folders go inside the scripts:
   - `SpinServer › TuskActs` (Folder)
   - `SpinClient › TuskActVFX` (Folder)
   - `SpinClient › UI` (Folder)
5. Paste everything **before** pressing Play, or the Output window will show "is not a valid member" errors.
6. To update a script later: open it, Ctrl+A, and paste the new code over it. The name doesn't change.

## What a Studio Explorer should look like
```
ReplicatedStorage
└─ SpinShared                 Folder
   └─ (10 ModuleScripts)
ServerScriptService
└─ SpinServer                 Script
   ├─ (9 ModuleScripts)
   └─ TuskActs                Folder
      └─ TuskAct1             ModuleScript
StarterPlayer
└─ StarterPlayerScripts
   └─ SpinClient              LocalScript
      ├─ (13 ModuleScripts)
      ├─ TuskActVFX           Folder
      │  └─ Act1              ModuleScript
      └─ UI                   Folder
         ├─ SpinMeter         ModuleScript
         └─ TuskUI            ModuleScript
ServerStorage
└─ SpinTools                  Folder
   └─ SBRMapBuilder           ModuleScript
```

## Shared: ReplicatedStorage › SpinShared
Used by both the server and players.
| # | Script | Type | Put it in |
|---|---|---|---|
| 1 | [[Blockify]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 2 | [[HorseModel]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 3 | [[Maid]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 4 | [[NailModel]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 5 | [[Net]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 6 | [[OutfitVariants]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 7 | [[RaptorModel]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 8 | [[SpinConfig]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 9 | [[SteelBallModel]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 10 | [[TuskActRegistry]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 11 | [[TuskConfig]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 12 | [[TuskStandModels]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 13 | [[VFXQuality]] | ModuleScript | `ReplicatedStorage › SpinShared` |
| 14 | [[WreckingBallModel]] | ModuleScript | `ReplicatedStorage › SpinShared` |

## Server: ServerScriptService › SpinServer
Damage, cooldowns, projectiles, Tusk, Sneak, NPCs. Players can't see or change these.
| # | Script | Type | Put it in |
|---|---|---|---|
| 1 | [[ArrowService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 2 | [[AxlOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 3 | [[BGCombat]] | ModuleScript | `ServerScriptService › SpinServer` |
| 4 | [[BattleAwakening]] | ModuleScript | `ServerScriptService › SpinServer` |
| 5 | [[BlackmoreOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 6 | [[BountyService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 7 | [[CaesarOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 8 | [[CombatAdapter]] | ModuleScript | `ServerScriptService › SpinServer` |
| 9 | [[CooldownService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 10 | [[CorpseMoves]] | ModuleScript | `ServerScriptService › SpinServer` |
| 11 | [[CorpseService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 12 | [[CrewService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 13 | [[DataService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 14 | [[DefenseService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 15 | [[DevilsPalmService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 16 | [[DiavoloOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 17 | [[DiegoAUOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 18 | [[DiegoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 19 | [[DioOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 20 | [[DragonaOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 21 | [[EmoteService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 22 | [[GiornoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 23 | [[GreenBabyService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 24 | [[GyroOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 25 | [[HeavenService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 26 | [[HotPantsOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 27 | [[JodioOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 28 | [[JohnnyOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 29 | [[JolyneOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 30 | [[JosephOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 31 | [[Josuke4Outfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 32 | [[JosukeOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 33 | [[JotaroOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 34 | [[KarsOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 35 | [[KillFeedService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 36 | [[KiraOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 37 | [[MountainTimOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 38 | [[NPCService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 39 | [[OjiroOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 40 | [[OkuyasuOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 41 | [[OutfitService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 42 | [[OverHeavenOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 43 | [[PacoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 44 | [[PolnareffOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 45 | [[PorkPieOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 46 | [[ProjectileService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 47 | [[PucciOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 48 | [[QuestService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 49 | [[RaceMap]] | ModuleScript | `ServerScriptService › SpinServer` |
| 50 | [[RaceService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 51 | [[RaidArena]] | ModuleScript | `ServerScriptService › SpinServer` |
| 52 | [[RaidBoss]] | ModuleScript | `ServerScriptService › SpinServer` |
| 53 | [[RaidService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 54 | [[RingoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 55 | [[RohanOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 56 | [[SandmanOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 57 | [[ShopBalls]] | ModuleScript | `ServerScriptService › SpinServer` |
| 58 | [[StandAssetLoader]] | ModuleScript | `ServerScriptService › SpinServer` |
| 59 | [[StandBots]] | ModuleScript | `ServerScriptService › SpinServer` |
| 60 | [[TestDummies]] | ModuleScript | `ServerScriptService › SpinServer` |
| 61 | [[TooruOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 62 | [[TuskAwakening]] | ModuleScript | `ServerScriptService › SpinServer` |
| 63 | [[TuskHitbox]] | ModuleScript | `ServerScriptService › SpinServer` |
| 64 | [[TuskMoves]] | ModuleScript | `ServerScriptService › SpinServer` |
| 65 | [[TuskService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 66 | [[TuskSneakService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 67 | [[ValentineOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 68 | [[VoidRescue]] | ModuleScript | `ServerScriptService › SpinServer` |
| 69 | [[WeatherReportOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 70 | [[WeatherService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 71 | [[YasuhoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 72 | [[YoungJosephOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 73 | [[SpinServer]] | Script | `ServerScriptService` |
| 74 | [[Axl]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 75 | [[BitesTheDust]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 76 | [[Blackmore]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 77 | [[BornThisWay]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 78 | [[CMoon]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 79 | [[Caesar]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 80 | [[ChariotRequiem]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 81 | [[Diavolo]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 82 | [[DiegoAU]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 83 | [[DiegoBrando]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 84 | [[Dio]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 85 | [[Giorno]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 86 | [[GoldExperienceRequiem]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 87 | [[GyroEyes]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 88 | [[GyroZeppeli]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 89 | [[HotPants]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 90 | [[Jodio]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 91 | [[JohnRod]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 92 | [[Jolyne]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 93 | [[Joseph]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 94 | [[Josuke]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 95 | [[Josuke4]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 96 | [[Jotaro]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 97 | [[Kars]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 98 | [[Kira]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 99 | [[LoveTrain]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 100 | [[MadeInHeaven]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 101 | [[MountainTim]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 102 | [[Okuyasu]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 103 | [[OverHeaven]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 104 | [[PaisleyPark]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 105 | [[Polnareff]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 106 | [[PorkPieHatKid]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 107 | [[Pucci]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 108 | [[Ringo]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 109 | [[Rohan]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 110 | [[Sandman]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 111 | [[SmoothOperators]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 112 | [[TheHustle]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 113 | [[Tooru]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 114 | [[TuskAct1]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 115 | [[TuskAct2]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 116 | [[TuskAct3]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 117 | [[TuskAct4]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 118 | [[UltimateKars]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 119 | [[Valentine]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 120 | [[WeatherReport]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 121 | [[YoungJoseph]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |

## Client: StarterPlayer › StarterPlayerScripts › SpinClient
Controls, effects, the Tusk Stand, HUD, NPC speech bubbles.
| # | Script | Type | Put it in |
|---|---|---|---|
| 1 | [[BattleAwakeningClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 2 | [[CameraFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 3 | [[Cinematic]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 4 | [[CorpseClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 5 | [[Cutscenes]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 6 | [[DefenseClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 7 | [[DevilsPalmClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 8 | [[Fighters]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 9 | [[HitFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 10 | [[JohnnyArmCutscene]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 11 | [[JointCache]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 12 | [[RaceClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 13 | [[RequiemClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 14 | [[ShopBallClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 15 | [[TuskActCommon]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 16 | [[TuskAnimation]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 17 | [[TuskController]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 18 | [[TuskProjectiles]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 19 | [[TuskSneakController]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 20 | [[TuskStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 21 | [[TuskVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 22 | [[VFXLib]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 23 | [[WeatherClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 24 | [[WorldClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 25 | [[SpinClient]] | LocalScript | `StarterPlayer › StarterPlayerScripts` |
| 26 | [[Act1]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 27 | [[Act2]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 28 | [[Act3]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 29 | [[Act4]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 30 | [[AxlVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 31 | [[BitesTheDustVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 32 | [[BlackmoreVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 33 | [[BornThisWayStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 34 | [[BornThisWayVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 35 | [[CMoonStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 36 | [[CMoonVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 37 | [[CaesarVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 38 | [[ChariotRequiemStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 39 | [[ChariotRequiemVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 40 | [[CivilWarStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 41 | [[CrazyDiamondStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 42 | [[D4CStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 43 | [[DiavoloVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 44 | [[Diego]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 45 | [[DiegoAUVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 46 | [[DioVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 47 | [[GERStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 48 | [[GERVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 49 | [[GiornoVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 50 | [[GoldExperienceStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 51 | [[Gyro]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 52 | [[GyroEyesVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 53 | [[HeavensDoorStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 54 | [[HermitPurpleStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 55 | [[HotPantsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 56 | [[JodioVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 57 | [[JohnRodStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 58 | [[JohnRodVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 59 | [[JolyneVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 60 | [[JosephVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 61 | [[Josuke4VFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 62 | [[JosukeVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 63 | [[JotaroVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 64 | [[KarsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 65 | [[KillerQueenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 66 | [[KingCrimsonStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 67 | [[KiraVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 68 | [[LoveTrainStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 69 | [[LoveTrainVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 70 | [[MadeInHeavenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 71 | [[MadeInHeavenVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 72 | [[MandomStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 73 | [[MountainTimVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 74 | [[NovemberRainStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 75 | [[OkuyasuVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 76 | [[OverHeavenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 77 | [[OverHeavenVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 78 | [[PaisleyParkStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 79 | [[PaisleyParkVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 80 | [[PolnareffVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 81 | [[PorkPie]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 82 | [[PucciVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 83 | [[RingoVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 84 | [[RohanVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 85 | [[SandmanVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 86 | [[SilentWayStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 87 | [[SilverChariotStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 88 | [[SmoothOperatorsStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 89 | [[SmoothOperatorsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 90 | [[SoftAndWetStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 91 | [[StarPlatinumStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 92 | [[StoneFreeStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 93 | [[TheHandStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 94 | [[TheHustleVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 95 | [[TheWorldDioStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 96 | [[TheWorldStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 97 | [[TooruVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 98 | [[UltimateKarsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 99 | [[ValentineVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 100 | [[WeatherReportStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 101 | [[WeatherReportVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 102 | [[WhitesnakeStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 103 | [[WonderOfUStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 104 | [[YoungJosephVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 105 | [[BattleHUD]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 106 | [[BountyUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 107 | [[CharacterCard]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 108 | [[CombatUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 109 | [[CrewUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 110 | [[EmoteClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 111 | [[KillFeedUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 112 | [[MobileControls]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 113 | [[OutfitClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 114 | [[QuestUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 115 | [[RaidUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 116 | [[SettingsUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 117 | [[TuskUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 118 | [[UITheme]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |

## Tools: ServerStorage › SpinTools
Only used in Studio, to build the map once.
| # | Script | Type | Put it in |
|---|---|---|---|
| 1 | [[SBRMapBuilder]] | ModuleScript | `ServerStorage › SpinTools` |

After everything is in: build the map from View › Command Bar with `require(game.ServerStorage.SpinTools.SBRMapBuilder).Build()`, then File › Save. See [[Install Steps]].

## Adding new code later
Every new update will say which scripts are **new** and which are **changed**:
- **New script:** create it in the place shown in its note.
- **Changed script:** open it, Ctrl+A, paste the new version.
- **Asset ids** (sounds, animations) go in [[SpinConfig]] and [[TuskConfig]], not in new scripts.
