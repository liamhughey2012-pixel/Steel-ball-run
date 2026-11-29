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
| 3 | [[BlackmoreOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 4 | [[BountyService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 5 | [[CombatAdapter]] | ModuleScript | `ServerScriptService › SpinServer` |
| 6 | [[CooldownService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 7 | [[CorpseMoves]] | ModuleScript | `ServerScriptService › SpinServer` |
| 8 | [[CorpseService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 9 | [[DataService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 10 | [[DefenseService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 11 | [[DevilsPalmService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 12 | [[DiavoloOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 13 | [[DiegoAUOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 14 | [[DiegoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 15 | [[DioOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 16 | [[EmoteService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 17 | [[GiornoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 18 | [[GreenBabyService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 19 | [[GyroOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 20 | [[HeavenService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 21 | [[HotPantsOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 22 | [[JodioOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 23 | [[JohnnyOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 24 | [[JolyneOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 25 | [[JosephOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 26 | [[Josuke4Outfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 27 | [[JosukeOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 28 | [[JotaroOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 29 | [[KarsOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 30 | [[KiraOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 31 | [[MountainTimOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 32 | [[NPCService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 33 | [[OkuyasuOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 34 | [[OutfitService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 35 | [[OverHeavenOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 36 | [[PolnareffOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 37 | [[PorkPieOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 38 | [[ProjectileService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 39 | [[PucciOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 40 | [[RaceMap]] | ModuleScript | `ServerScriptService › SpinServer` |
| 41 | [[RaceService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 42 | [[RaidArena]] | ModuleScript | `ServerScriptService › SpinServer` |
| 43 | [[RaidService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 44 | [[RingoOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 45 | [[RohanOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 46 | [[SandmanOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 47 | [[ShopBalls]] | ModuleScript | `ServerScriptService › SpinServer` |
| 48 | [[StandAssetLoader]] | ModuleScript | `ServerScriptService › SpinServer` |
| 49 | [[StandBots]] | ModuleScript | `ServerScriptService › SpinServer` |
| 50 | [[TestDummies]] | ModuleScript | `ServerScriptService › SpinServer` |
| 51 | [[TooruOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 52 | [[TuskAwakening]] | ModuleScript | `ServerScriptService › SpinServer` |
| 53 | [[TuskHitbox]] | ModuleScript | `ServerScriptService › SpinServer` |
| 54 | [[TuskMoves]] | ModuleScript | `ServerScriptService › SpinServer` |
| 55 | [[TuskService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 56 | [[TuskSneakService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 57 | [[ValentineOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 58 | [[VoidRescue]] | ModuleScript | `ServerScriptService › SpinServer` |
| 59 | [[WeatherReportOutfit]] | ModuleScript | `ServerScriptService › SpinServer` |
| 60 | [[WeatherService]] | ModuleScript | `ServerScriptService › SpinServer` |
| 61 | [[SpinServer]] | Script | `ServerScriptService` |
| 62 | [[Axl]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 63 | [[BitesTheDust]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 64 | [[Blackmore]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 65 | [[CMoon]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 66 | [[ChariotRequiem]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 67 | [[Diavolo]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 68 | [[DiegoAU]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 69 | [[DiegoBrando]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 70 | [[Dio]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 71 | [[Giorno]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 72 | [[GoldExperienceRequiem]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 73 | [[GyroEyes]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 74 | [[GyroZeppeli]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 75 | [[HotPants]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 76 | [[Jodio]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 77 | [[JohnRod]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 78 | [[Jolyne]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 79 | [[Joseph]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 80 | [[Josuke]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 81 | [[Josuke4]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 82 | [[Jotaro]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 83 | [[Kars]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 84 | [[Kira]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 85 | [[LoveTrain]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 86 | [[MadeInHeaven]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 87 | [[MountainTim]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 88 | [[Okuyasu]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 89 | [[OverHeaven]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 90 | [[Polnareff]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 91 | [[PorkPieHatKid]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 92 | [[Pucci]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 93 | [[Ringo]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 94 | [[Rohan]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 95 | [[Sandman]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 96 | [[Tooru]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 97 | [[TuskAct1]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 98 | [[TuskAct2]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 99 | [[TuskAct3]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 100 | [[TuskAct4]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 101 | [[UltimateKars]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 102 | [[Valentine]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |
| 103 | [[WeatherReport]] | ModuleScript | `ServerScriptService › SpinServer › TuskActs` |

## Client: StarterPlayer › StarterPlayerScripts › SpinClient
Controls, effects, the Tusk Stand, HUD, NPC speech bubbles.
| # | Script | Type | Put it in |
|---|---|---|---|
| 1 | [[CameraFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 2 | [[Cinematic]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 3 | [[CorpseClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 4 | [[Cutscenes]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 5 | [[DefenseClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 6 | [[DevilsPalmClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 7 | [[Fighters]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 8 | [[HitFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 9 | [[JohnnyArmCutscene]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 10 | [[JointCache]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 11 | [[RaceClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 12 | [[RequiemClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 13 | [[ShopBallClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 14 | [[TuskActCommon]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 15 | [[TuskAnimation]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 16 | [[TuskController]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 17 | [[TuskProjectiles]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 18 | [[TuskSneakController]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 19 | [[TuskStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 20 | [[TuskVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 21 | [[VFXLib]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 22 | [[WeatherClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 23 | [[WorldClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| 24 | [[SpinClient]] | LocalScript | `StarterPlayer › StarterPlayerScripts` |
| 25 | [[Act1]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 26 | [[Act2]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 27 | [[Act3]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 28 | [[Act4]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 29 | [[AxlVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 30 | [[BitesTheDustVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 31 | [[BlackmoreVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 32 | [[CMoonStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 33 | [[CMoonVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 34 | [[ChariotRequiemStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 35 | [[ChariotRequiemVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 36 | [[CivilWarStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 37 | [[CrazyDiamondStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 38 | [[D4CStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 39 | [[DiavoloVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 40 | [[Diego]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 41 | [[DiegoAUVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 42 | [[DioVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 43 | [[GERStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 44 | [[GERVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 45 | [[GiornoVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 46 | [[GoldExperienceStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 47 | [[Gyro]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 48 | [[GyroEyesVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 49 | [[HeavensDoorStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 50 | [[HermitPurpleStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 51 | [[HotPantsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 52 | [[JodioVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 53 | [[JohnRodStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 54 | [[JohnRodVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 55 | [[JolyneVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 56 | [[JosephVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 57 | [[Josuke4VFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 58 | [[JosukeVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 59 | [[JotaroVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 60 | [[KarsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 61 | [[KillerQueenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 62 | [[KingCrimsonStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 63 | [[KiraVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 64 | [[LoveTrainStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 65 | [[LoveTrainVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 66 | [[MadeInHeavenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 67 | [[MadeInHeavenVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 68 | [[MandomStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 69 | [[MountainTimVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 70 | [[NovemberRainStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 71 | [[OkuyasuVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 72 | [[OverHeavenStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 73 | [[OverHeavenVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 74 | [[PolnareffVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 75 | [[PorkPie]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 76 | [[PucciVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 77 | [[RingoVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 78 | [[RohanVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 79 | [[SandmanVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 80 | [[SilentWayStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 81 | [[SilverChariotStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 82 | [[SoftAndWetStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 83 | [[StarPlatinumStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 84 | [[StoneFreeStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 85 | [[TheHandStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 86 | [[TheWorldDioStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 87 | [[TheWorldStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 88 | [[TooruVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 89 | [[UltimateKarsVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 90 | [[ValentineVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 91 | [[WeatherReportStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 92 | [[WeatherReportVFX]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 93 | [[WhitesnakeStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 94 | [[WonderOfUStand]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| 95 | [[BountyUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 96 | [[CharacterCard]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 97 | [[CombatUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 98 | [[EmoteClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 99 | [[MobileControls]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 100 | [[OutfitClient]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 101 | [[RaidUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 102 | [[SettingsUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 103 | [[TuskUI]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| 104 | [[UITheme]] | ModuleScript | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |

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
