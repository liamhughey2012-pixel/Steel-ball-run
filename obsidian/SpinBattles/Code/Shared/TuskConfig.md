---
tags: [code, shared]
type: ModuleScript
location: "ReplicatedStorage › SpinShared"
updated: 2026-11-22
---
# TuskConfig

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ReplicatedStorage › SpinShared` |
| **Exact name** | `TuskConfig` (capitals matter) |

**What it does:** Every tunable number for Tusk. The server uses it for damage, timing, ranges and validation; the client uses it for UI and visuals. Balance changes go here, never in ability code.

## How to add it
1. In Studio's Explorer, find **SpinShared** (ReplicatedStorage › SpinShared).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **TuskConfig**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskConfig  (ReplicatedStorage.SpinShared.TuskConfig)

	Every tunable number for Tusk. The server uses it for damage, timing,
	ranges and validation; the client uses it for UI and visuals.
	Balance changes go here, never in ability code.
]]

local TuskConfig = {}

---------------------------------------------------------------------------
-- Controls (PC / controller). Mobile uses the on-screen HUD buttons.
---------------------------------------------------------------------------
TuskConfig.Keys = {
	M1 = { Keyboard = Enum.UserInputType.MouseButton1, Gamepad = Enum.KeyCode.ButtonR1 },
	Ability1 = { Keyboard = Enum.KeyCode.One, Gamepad = Enum.KeyCode.ButtonX },
	Ability2 = { Keyboard = Enum.KeyCode.Two, Gamepad = Enum.KeyCode.ButtonY },
	Ability3 = { Keyboard = Enum.KeyCode.Three, Gamepad = Enum.KeyCode.ButtonB },
	Ultimate = { Keyboard = Enum.KeyCode.G, Gamepad = Enum.KeyCode.DPadUp },
	Sneak = { Keyboard = Enum.KeyCode.C, Gamepad = Enum.KeyCode.ButtonL1 },
	ActMenu = { Keyboard = Enum.KeyCode.T, Gamepad = Enum.KeyCode.DPadDown },
	Block = { Keyboard = Enum.KeyCode.F, Gamepad = Enum.KeyCode.ButtonL2 }, -- hold
	Dash = { Keyboard = Enum.KeyCode.Q, Gamepad = Enum.KeyCode.ButtonR2 },
	CorpseMove = { Keyboard = Enum.KeyCode.V, Gamepad = Enum.KeyCode.DPadRight }, -- needs a corpse part
	ThrowItem = { Keyboard = Enum.KeyCode.X, Gamepad = Enum.KeyCode.ButtonR3 }, -- a Steel Ball or Wrecking Ball bought in the shop
	Horse = { Keyboard = Enum.KeyCode.M, Gamepad = Enum.KeyCode.DPadLeft }, -- call / send away your horse
	Gallop = { Keyboard = Enum.KeyCode.LeftShift, Gamepad = Enum.KeyCode.ButtonL3 }, -- (hold) gallop while racing
	RaceReturn = { Keyboard = Enum.KeyCode.H, Gamepad = Enum.KeyCode.DPadUp }, -- back to your last gate (racing)
}

---------------------------------------------------------------------------
-- Block and Dash (every character)
---------------------------------------------------------------------------
TuskConfig.Defense = {
	-- BLOCK (hold F): blocked hits do 35% damage, no stun, less knockback.
	BlockWalkSpeed = 0.45, -- walk speed multiplier while blocking
	FrontOnly = true, -- only hits from in front are blocked
	MaxMeter = 100, -- the guard bar
	MeterPerDamage = 4, -- guard lost per point of (unblocked) damage
	MeterRegen = 30, RegenDelay = 1.2, -- guard per second, after this long without a blocked hit
	GuardBreakStun = 1.0, GuardBreakLockout = 3, -- guard runs out: stunned, can't block for a bit
	-- PERFECT BLOCK: start blocking just before a hit lands.
	ParryWindow = 0.22, -- seconds
	ParryStun = 1.0, -- the attacker is stunned
	ParryRetry = 0.6, -- block spam doesn't count: needs this long since the last release
	-- DASH (Q): a quick burst in the direction you're moving (forward if standing still).
	DashCharges = 2, -- dashes stored up: chain them
	DashCooldown = 2.2, -- seconds for each charge to come back (one at a time)
	DashGap = 0.3, -- seconds between two dashes in a row
	DashSpeed = 80, DashTime = 0.21, -- about 17 studs
	DashIFrames = 0.22, -- can't be hit during the dash
	DashCancelM1 = true, -- a dash cancels the recovery after an M1 hit
	-- PERFECT DODGE: an attack that would have hit you lands while you dash.
	PerfectDodgeWindow = 0.22, -- seconds from the start of the dash
	PerfectDodgeRefund = true, -- gives the dash charge back
	PerfectDodgeUlt = 8, -- ultimate meter
	PerfectDodgeSlow = 0.5, PerfectDodgeSlowTime = 0.8, -- the attacker is slowed
	CounterTime = 1.5, CounterMultiplier = 1.4, -- your next hit within this long does +40%
}

---------------------------------------------------------------------------
-- Battlegrounds combat feel (every character): finisher variants, Evasive,
-- dash-cancel cooldown. (Block, perfect block and dashes: Defense above.)
---------------------------------------------------------------------------
TuskConfig.BGCombat = {
	-- FINISHERS: the 4th M1 of a combo, with Space held = UPPERCUT, in the
	-- air = DOWNSLAM. (The plain 4th hit stays the character's own finisher.)
	FinisherWindow = 0.8, -- seconds after the 4th M1 press its hits use the variant
	ComboReset = 1.2, -- for characters that keep their own combo count
	UppercutLaunch = 62, UppercutPush = 6, UppercutStun = 1.0, -- launched up, stunned: follow up in the air
	DownslamSpeed = 90, DownslamStun = 1.0, -- driven into the ground, knocked down
	-- EVASIVE (E): a 0-100 meter (the "Evasive" attribute) that fills as you
	-- take hits; when full, breaks you out of a stun or combo.
	EvasiveKey = { Keyboard = Enum.KeyCode.E, Gamepad = Enum.KeyCode.ButtonL3 },
	EvasiveMax = 100,
	EvasivePerHit = 8, -- meter per hit taken (not blocked)
	EvasiveRegen = 1.5, -- meter per second on its own
	EvasiveComboWindow = 1.2, -- usable while stunned or this long after a hit
	EvasiveIFrames = 0.6, -- can't be hit for this long
	EvasiveStunImmunity = 0.8, -- no new stun for this long after breaking out
	EvasiveRadius = 12, EvasivePush = 45, EvasiveLift = 12, -- nearby attackers are pushed off
	NPCEvasiveChance = 0.2, -- per check (4 a second) while an NPC is stunned with a full meter
	-- DASH-CANCEL: a dash during your own M1 recovery cuts it short (once per this long).
	DashCancelCooldown = 2.5,
}

---------------------------------------------------------------------------
-- Act selection / progression
---------------------------------------------------------------------------
TuskConfig.Progression = {
	-- "Awaken": everyone starts at Act 1; each ULTIMATE awakens Tusk to the
	--           next Act (1 -> 2 -> 3 -> 4) with a new Stand and new moves.
	-- "Menu":   any implemented Act can be picked from the Act menu (T).
	-- "Unlock": only Acts that IsUnlocked(player, act) approves.
	--           Point IsUnlocked at your existing unlock / quest system.
	Mode = "Awaken",
	ResetOnDeath = true, -- Awaken mode: dying sends you back to Act 1
	StudioMenu = false, -- true: the Act menu (T) works inside Studio for testing (off: awakening is the only way up)
	DefaultAct = 1,
	AutoEquip = true, -- players spawn as Tusk (set false if your game picks movesets elsewhere)
	ShowSelectionMenu = true,
	IsUnlocked = nil, -- function(player, actNumber) -> boolean
	SwitchCooldown = 3, -- seconds between Act switches
}

---------------------------------------------------------------------------
-- AWAKENING (G on Tusk Acts 1-3): INFINITE ROTATION. A golden spinning nail
-- (stronger each Act) that blasts where it lands; then Tusk awakens one Act
-- higher. One value per Act 1, 2, 3. (Act 4's G is the full Infinite Rotation.)
---------------------------------------------------------------------------
TuskConfig.Awakening = {
	Windup = { 1.4, 1.6, 1.8 },
	Damage = { 14, 19, 24 },
	ProjectileRadius = { 2, 2.6, 3.2 },
	BlastRadius = { 10, 13, 16 },
	BlastDamage = { 6, 8, 11 },
	Speed = 110, Range = 180,
	Stun = 0.7, Knockback = 55, Launch = 25,
}

---------------------------------------------------------------------------
-- Ultimate meter (shared by every Act)
---------------------------------------------------------------------------
TuskConfig.Ultimate = {
	MaxMeter = 100,
	GainPerDamage = 0.9, -- meter gained per point of damage dealt with Tusk
	-- Higher Acts fill the meter slower, so Act 4 takes real effort:
	-- Act 1 ~110 damage, Act 2 ~160, Act 3 ~220 to awaken the next Act.
	GainByAct = { 1, 0.7, 0.5, 0.45 },
	-- After switching character or awakening, the ultimate can stay locked
	-- this long (seconds). 0 = never locked: a full meter is ready at once.
	-- (Set it to e.g. 45 to stop Johnny chaining straight from Act 1 to Act 4.)
	MinSecondsPerAct = 0,
	-- Studio testing helpers (OFF by default; turn on to test every Act quickly):
	StudioStartFull = false, -- start with a full meter
	StudioRefill = false, -- refill after each ultimate
	-- An ultimate's own hits (and anything else for this long after using
	-- it) give NO meter back, so one ultimate can't pay for the next.
	NoGainAfterUse = 10,
}

---------------------------------------------------------------------------
-- BATTLE AWAKENING (every character): ult meter full + G = AWAKEN (a shout,
-- then a buffed state); G again while awake fires the Ultimate as the
-- finisher and ends it. NPC Stand users fire their ult straight away.
---------------------------------------------------------------------------
TuskConfig.BattleAwakening = {
	Enabled = true,
	ShoutTime = 1.2, -- the shout: locked in place, can't be hit
	Duration = 45, -- seconds awake after the shout
	DamageMultiplier = 1.2, -- all damage you deal
	CooldownMultiplier = 0.6, -- ability cooldowns
	SpeedMultiplier = 1.12, -- walk speed
	RegenPerSecond = 1.5, -- health per second
	-- Acts that keep the old G (their ult is already an awakening, a
	-- transformation or something you ride / pilot):
	--   1-3 Johnny's Tusk evolution, 33 Love Train, 37 C-Moon (pilot),
	--   38 Made in Heaven (universe reset), 43 Young Joseph's plane.
	Exclude = { 1, 2, 3, 33, 37, 38, 43 },
	-- Optional own shout per act (default: "<NAME> AWAKENS!").
	Lines = {
		[5] = "THE GOLDEN SPIN AWAKENS!",
		[13] = "DIRTY DEEDS, DONE DIRT CHEAP!",
		[21] = "THIS IS MY TRUE POWER!",
	},
}

---------------------------------------------------------------------------
-- Stand models from the Roblox Creator Store / your inventory.
-- AssetId = 0 keeps the built-in procedural Stand for that Act.
-- Height = how tall the Stand is in studs. Rotation fixes a model that
-- faces the wrong way (degrees, e.g. Vector3.new(0, 180, 0)).
-- Any Scripts inside a loaded model are removed for safety.
---------------------------------------------------------------------------
-- Blocky (classic Roblox) look for the Tusk Stands and the Scary Monsters
-- raptor: boxes instead of rounded shapes. false = smooth rounded models.
TuskConfig.BlockyModels = true

TuskConfig.StandModels = {
	[1] = {
		AssetId = 0, -- set 8768080824 to use the "Tusk1" store model instead
		Style = "Model", -- built-in look: "Model" (smooth lilac Tusk from the owner's Studio screenshots), "Classic" (pink star creature from the drawings) or "Mascot" (small blue/cyan toy-like humanoid)
		Height = 3.2,
		Rotation = Vector3.new(0, 0, 0),
	},
	[2] = { AssetId = 0, Height = 3.6, Rotation = Vector3.new(0, 0, 0) },
	[3] = { AssetId = 0, Height = 4.6, Rotation = Vector3.new(0, 0, 0) },
	[4] = { AssetId = 0, Height = 6, Rotation = Vector3.new(0, 0, 0) },
}

---------------------------------------------------------------------------
-- Character roster (shown in the top-left dropdown)
-- Available = false shows the character as IN DEVELOPMENT (not selectable).
---------------------------------------------------------------------------
-- CUTSCENES (client Cutscenes): short cinematic camera moves with letterbox
-- bars and a title card. Every one can be skipped (SKIP, Enter, Select).
TuskConfig.Cutscenes = {
	Enabled = true,
	Intro = true, IntroDelay = 2, -- a fly-over of the map when you first spawn (once a session)
	RaceStages = true, -- a sweep over each Steel Ball Run stage start during its countdown
	RaceWinner = true, -- circle the overall winner at the end of the race
	Ultimates = true, -- a quick close-up with your ultimate's name (under a second)
	CorpseComplete = true, -- a golden orbit when you complete the Saint's Corpse
	LoveTrain = true, -- Funny Valentine completing the Saint's Corpse: the parts fly into him, the wall of light comes down, D4C -LOVE TRAIN-
	JohnnyArm = true, -- Johnny taking the Saint's Corpse LEFT ARM: Tusk Act 1's first appearance, out of his palm (the anime clip)
	RaidLineup = true, -- the raid party lineup shots (start and 'The End?')
	RaidVictory = true, -- DIO's death in the raid: the sun rises and he turns to dust
	DevilsPalm = true, -- the Palm's Awakening: a short cinematic for whoever is awakened
	KarsUlt = true, -- Kars: Shining Blade Storm
	UltimateLifeform = true, -- the Red Stone of Aja: Kars becomes the Ultimate Lifeform
	RedStoneBeam = true, -- the Ultimate Lifeform's Red Stone Beam
	BitesTheDustArrow = true, -- the Requiem Arrow pierces Killer Queen: the clock tower, the loop beginning
	BitesTheDustUlt = true, -- Another One Bites the Dust: the morning repeating
	OverHeaven = true, -- DIO reaching Heaven: the corpse parts, the light, The World turning white
	OverHeavenUlt = true, -- The World Over Heaven's ultimate
	StarPlatinumTheWorld = true, -- Jotaro's ultimate: his face, Star Platinum's eyes, the world inverts and a clock's hands stop, everything frozen: "THE WORLD!"
	ZaWarudo = true, -- DIO's ultimate: the same for The World, "ZA WARUDO! TOKI WO TOMARE!"
	RoadRoller = true, -- DIO's road roller: looking up from the ground as it comes down
	KingCrimsonFinisher = true, -- Diavolo's Heart Punch killing someone: King Crimson's fist through them, Epitaph, "HAS FALLEN" (for him and for them)
	KingCrimson = true, -- Diavolo's ultimate: a close-up of King Crimson with Epitaph on its brow, Diavolo behind it, crimson mist
	ChariotRequiem = true, -- Polnareff taking the Requiem Arrow: the arrow pierces Silver Chariot, its armour shatters into shadow, night falls, Requiem rises
	GER = true, -- Giorno taking the Requiem Arrow: Gold Experience is pierced and becomes Gold Experience Requiem
	MadeInHeaven = true, -- C-Moon after the fourteen words: the new moon rises, gravity spirals, MADE IN HEAVEN gallops out of the light
	MadeInHeavenUlt = true, -- Made in Heaven's ultimate: time races to the end of the universe (the sun streaking across the sky), then the reset
	CMoon = true, -- Pucci taking in the GREEN BABY (10 s): it crawls to him, melts into green DNA that winds into his chest, Whitesnake sheds its skin of letters, C-MOON emerges, rocks fall into the sky under a green crescent moon
	CMoonUlt = true, -- C-Moon's ultimate: a short close-up, "NEW MOON"
	Whitesnake = true, -- Pucci's ultimate: Whitesnake close up with the two discs it just pulled out, "DISC EXTRACTION"
	HeavyWeather = true, -- Weather Report's ultimate: the sky darkens, the rainbow arcs over him, "HEAVY WEATHER"
	StoneFree = true, -- Jolyne's ultimate: strings wrapping round her target, Stone Free close up behind her, "ORA ORA ORA"
	GyroEyes = true, -- Gyro taking the Saint's Eyes: kneeling with the eye, the camera down over his hat, the eye in his cheek
}

-- CINEMATIC: the film look over the whole game (client; scaled by the VFX
-- setting: Low = grade + cards only, Medium = + vignette, High = + depth of
-- field and drifting dust).
TuskConfig.Cinematic = {
	Enabled = true,
	Grade = true, Contrast = 0.08, Saturation = 0.06, Tint = Color3.fromRGB(255, 247, 234),
	DepthOfField = true, FarBlur = 0.12,
	Vignette = true, VignetteStrength = 0.45,
	Dust = true, DustRate = 14,
	LowHealth = 0.3, -- below this much health the edges pulse red and colour drains
	KOCam = true, KOHold = 1.5, KOCooldown = 2.5, KillCredit = 6, -- "TAKEN DOWN" when you finish someone
	DeathCam = true, -- "YOU WERE TAKEN DOWN · BY ..." until you respawn
	TitleCards = true, -- big moments (bounties) get a letterboxed title card
}

TuskConfig.Roster = {
	{ Id = "Johnny", Name = "JOHNNY JOESTAR", Stand = "TUSK", Available = true, Color = Color3.fromRGB(90, 230, 255) },
	{ Id = "Gyro", Name = "GYRO ZEPPELI", Stand = "BALL BREAKER", Available = true, Color = Color3.fromRGB(110, 210, 90) },
	{ Id = "Diego", Name = "DIEGO BRANDO", Stand = "SCARY MONSTERS", Available = true, Color = Color3.fromRGB(80, 210, 220) },
	{ Id = "PorkPie", Name = "PORK PIE HAT KID", Stand = "WIRED", Available = true, Color = Color3.fromRGB(165, 215, 80) },
	{ Id = "Sandman", Name = "SANDMAN", Stand = "IN A SILENT WAY", Available = true, Color = Color3.fromRGB(245, 185, 80) },
	{ Id = "MountainTim", Name = "MOUNTAIN TIM", Stand = "OH! LONESOME ME", Available = true, Color = Color3.fromRGB(214, 156, 84) },
	{ Id = "HotPants", Name = "HOT PANTS", Stand = "CREAM STARTER", Available = true, Color = Color3.fromRGB(242, 140, 172) },
	{ Id = "Blackmore", Name = "BLACKMORE", Stand = "CATCH THE RAINBOW", Available = true, Color = Color3.fromRGB(110, 180, 255) },
	{ Id = "Axl", Name = "AXL RO", Stand = "CIVIL WAR", Available = true, Color = Color3.fromRGB(214, 60, 70) },
	{ Id = "Ringo", Name = "RINGO ROADAGAIN", Stand = "MANDOM", Available = true, Color = Color3.fromRGB(214, 120, 160) },
	{ Id = "Valentine", Name = "FUNNY VALENTINE", Stand = "D4C", Available = true, Color = Color3.fromRGB(120, 170, 255) },
	{ Id = "DiegoAU", Name = "DIEGO BRANDO (AU)", Stand = "THE WORLD", Available = true, Color = Color3.fromRGB(236, 196, 70) },
	{ Id = "Josuke", Name = "JOSUKE HIGASHIKATA (8)", Stand = "SOFT & WET", Available = true, Color = Color3.fromRGB(120, 190, 240) },
	{ Id = "Tooru", Name = "TOORU", Stand = "WONDER OF U", Available = true, Color = Color3.fromRGB(150, 70, 190) },
	{ Id = "JohnRod", Name = "JOHN ROD", Stand = "JOHN ROD", Available = true, Color = Color3.fromRGB(200, 215, 235) },
	{ Id = "Jodio", Name = "JODIO JOESTAR", Stand = "NOVEMBER RAIN", Available = true, Color = Color3.fromRGB(90, 170, 240) },
	{ Id = "Jotaro", Name = "JOTARO KUJO", Stand = "STAR PLATINUM", Available = true, Color = Color3.fromRGB(130, 110, 220) },
	{ Id = "Dio", Name = "DIO", Stand = "THE WORLD", Available = true, Color = Color3.fromRGB(240, 196, 50) },
	{ Id = "Joseph", Name = "JOSEPH JOESTAR", Stand = "HERMIT PURPLE", Available = true, Color = Color3.fromRGB(150, 80, 200) },
	{ Id = "Polnareff", Name = "JEAN PIERRE POLNAREFF", Stand = "SILVER CHARIOT", Available = true, Color = Color3.fromRGB(196, 206, 222) },
	{ Id = "Josuke4", Name = "JOSUKE HIGASHIKATA (4)", Stand = "CRAZY DIAMOND", Available = true, Color = Color3.fromRGB(236, 120, 190) },
	{ Id = "Kira", Name = "YOSHIKAGE KIRA", Stand = "KILLER QUEEN", Available = true, Color = Color3.fromRGB(196, 120, 200) },
	{ Id = "Okuyasu", Name = "OKUYASU NIJIMURA", Stand = "THE HAND", Available = true, Color = Color3.fromRGB(90, 130, 220) },
	{ Id = "Rohan", Name = "ROHAN KISHIBE", Stand = "HEAVEN'S DOOR", Available = true, Color = Color3.fromRGB(110, 190, 120) },
	{ Id = "Giorno", Name = "GIORNO GIOVANNA", Stand = "GOLD EXPERIENCE", Available = true, Color = Color3.fromRGB(240, 196, 70) },
	{ Id = "Diavolo", Name = "DIAVOLO", Stand = "KING CRIMSON", Available = true, Color = Color3.fromRGB(210, 50, 80) },
	{ Id = "Jolyne", Name = "JOLYNE CUJOH", Stand = "STONE FREE", Available = true, Color = Color3.fromRGB(110, 190, 240) },
	{ Id = "WeatherReport", Name = "WEATHER REPORT", Stand = "WEATHER REPORT", Available = true, Color = Color3.fromRGB(170, 200, 235) },
	{ Id = "Pucci", Name = "ENRICO PUCCI", Stand = "WHITESNAKE", Available = true, Color = Color3.fromRGB(176, 172, 200) },
	{ Id = "Kars", Name = "KARS", Stand = "LIGHT MODE (NO STAND)", Available = true, Color = Color3.fromRGB(120, 200, 230) },
	{ Id = "YoungJoseph", Name = "JOSEPH JOESTAR (PART 2)", Stand = "HAMON (NO STAND)", Available = true, Color = Color3.fromRGB(255, 196, 70) },
	{ Id = "Caesar", Name = "CAESAR ZEPPELI", Stand = "BUBBLE HAMON (NO STAND)", Available = true, Color = Color3.fromRGB(150, 220, 240) },
	{ Id = "Yasuho", Name = "YASUHO HIROSE", Stand = "PAISLEY PARK", Available = true, Color = Color3.fromRGB(80, 210, 200) },
	{ Id = "Ojiro", Name = "OJIRO SASAME", Stand = "BORN THIS WAY", Available = true, Color = Color3.fromRGB(220, 60, 60) },
	{ Id = "Dragona", Name = "DRAGONA JOESTAR", Stand = "SMOOTH OPERATORS", Available = true, Color = Color3.fromRGB(226, 70, 150) },
	{ Id = "Paco", Name = "PACO LABURANTES", Stand = "THE HUSTLE", Available = true, Color = Color3.fromRGB(214, 120, 50) },
}

---------------------------------------------------------------------------
-- Bounty board (by the spawn): pick a wanted poster, hunt that player or
-- Stand-user NPC down, get paid in Cash.
---------------------------------------------------------------------------
TuskConfig.Bounty = {
	Enabled = true,
	BoardOffset = Vector3.new(-20, 0, 140), -- from the map origin (the spawn is at 0, 0, 150)
	BoardFacing = Vector3.new(1, 0, 0.5), -- which way the posters face (towards the spawn)
	BaseReward = 100, -- Cash for a player
	StreakReward = 50, -- + this per kill on their current streak
	NPCReward = 75, -- Cash for a Stand-user NPC
	KillCreditTime = 6, -- seconds: your hit must be this recent for the kill to count
	Duration = 300, -- seconds before an accepted bounty runs out
	MaxPosters = 12,
	StartingCash = 250, -- every player starts with this (so they can post a bounty or shop straight away)
	StudioCash = 0, -- testing in Roblox Studio: start with at least this much (0 = no extra)
	-- PUT A PRICE ON THEIR HEAD: pay to raise another player's bounty. Whoever
	-- takes them down next gets it (contract or not); it's gone when they die.
	PlaceAmount = 100, PlaceMax = 10000,
	-- POST A BOUNTY (the POST tab): put your own Cash on anyone in the server
	-- (yourself too), any Stand-user NPC, or any Saint's Corpse part, for as
	-- much as you like. Whoever takes them down (or takes the part) is paid
	-- it, contract or not. A price on a player stays on until someone takes
	-- them down (dying any other way doesn't clear it). If the target leaves
	-- or an NPC vanishes without being taken down, everyone who posted gets
	-- their Cash back.
	Post = {
		Min = 25, -- smallest post
		Max = 5000, -- biggest single post
		Cap = 10000, -- most that can be on one target at once
		Quick = { 25, 100, 500 }, -- the +$ buttons
		Announce = true, -- tell the whole server when a bounty's posted
	},
	-- JOBS: a few paid tasks on the board, the same for everyone, swapped for
	-- new ones every RefreshEvery seconds. Progress counts on its own (no
	-- need to accept); you're paid the moment one's done.
	Jobs = {
		Count = 3, RefreshEvery = 600,
		Types = {
			{ Id = "NPCKills", Text = "Take down %d Stand-user NPCs", Goal = { 2, 4 }, PayEach = 60 },
			{ Id = "PlayerKills", Text = "Defeat %d players", One = "Defeat a player", Goal = { 1, 3 }, PayEach = 90 },
			{ Id = "Damage", Text = "Deal %d damage", Goal = { 300, 600 }, PayEach = 0.35 },
			{ Id = "PerfectBlocks", Text = "Land %d perfect blocks", Goal = { 2, 4 }, PayEach = 50 },
			{ Id = "PerfectDodges", Text = "Perfect-dodge %d attacks (dash through them)", Goal = { 2, 4 }, PayEach = 50 },
			{ Id = "Bounties", Text = "Claim %d bounties", One = "Claim a bounty", Goal = { 1, 2 }, PayEach = 120 },
			{ Id = "Corpse", Text = "Take %d Saint's Corpse parts", One = "Take a Saint's Corpse part", Goal = { 1, 1 }, PayEach = 150 },
		},
	},
	-- SHOP: spend Cash. Effects last until they run out or you die.
	-- Category groups them on the shop page; Emoji is the picture on the card;
	-- Tag is the short effect chip.
	Shop = {
		{ Id = "Bandages", Category = "SUPPLIES", Emoji = "🩹", Tag = "+40 HP", Name = "BANDAGES", Price = 60, Text = "Heal 40 health right now", Icon = "+", Heal = 40 },
		{ Id = "Tonic", Category = "TONICS", Emoji = "🧪", Tag = "+15% SPEED", Name = "SNAKE-OIL TONIC", Price = 90, Text = "+15% speed for 2 minutes", Icon = "~", Speed = 1.15, Time = 120 },
		{ Id = "Horseshoe", Category = "TONICS", Emoji = "🍀", Tag = "+25% ULT", Name = "LUCKY HORSESHOE", Price = 120, Text = "+25% ultimate charge for 2 minutes", Icon = "U", UltGain = 1.25, Time = 120 },
		{ Id = "Compass", Category = "SUPPLIES", Emoji = "🧭", Tag = "CORPSE FINDER", Name = "CORPSE COMPASS", Price = 100, Text = "Points you to the nearest Saint's Corpse part for 60 s", Icon = "N", Time = 60 },
		{ Id = "Canteen", Category = "SUPPLIES", Emoji = "🥤", Tag = "+3 HP/S", Name = "TIN CANTEEN", Price = 80, Text = "Heal 3 health a second for 20 s", Icon = "C", Regen = 3, Time = 20 },
		{ Id = "Duster", Category = "GEAR", Emoji = "🧥", Tag = "-15% DAMAGE TAKEN", Name = "LEATHER DUSTER", Price = 140, Text = "Take 15% less damage for 2 minutes", Icon = "D", Resist = 0.85, Time = 120 },
		{ Id = "Whiskey", Category = "TONICS", Emoji = "🥃", Tag = "+12% DAMAGE", Name = "RYE WHISKEY", Price = 130, Text = "Hit 12% harder for 90 s", Icon = "W", Damage = 1.12, Time = 90 },
		{ Id = "Badge", Category = "GEAR", Emoji = "⭐", Tag = "+50% BOUNTY PAY", Name = "PINKERTON BADGE", Price = 160, Text = "Bounties and prices you claim pay 50% more for 3 minutes", Icon = "*", BountyBonus = 1.5, Time = 180 },
		{ Id = "Smoke", Category = "GEAR", Emoji = "💨", Tag = "HIDE FROM HUNTERS", Name = "SMOKE BOMB", Price = 110, Text = "Hunters lose your trail (no marker, no distance) for 60 s", Icon = "S", Time = 60 },
		{ Id = "SteelBall", Category = "THROWABLES", Emoji = "🟢", Tag = "ONE THROW", Name = "STEEL BALL", Price = 150, Text = "One Zeppeli steel ball to throw (X). Gyro gets a Spin boost for 60 s too", Icon = "O", Throwable = "Steel" },
		{ Id = "WreckingBall", Category = "THROWABLES", Emoji = "🟠", Tag = "ONE THROW · BLAST", Name = "WRECKING BALL", Price = 220, Text = "One wrecking ball to throw (X): it bursts and blasts everyone near where it lands", Icon = "W", Throwable = "Wrecking" },
		{ Id = "ClearName", Category = "SERVICES", Emoji = "📜", Tag = "STREAK + PRICE WIPED", Name = "CLEAR YOUR NAME", Price = 0, Text = "Wipe your kill streak and any price on your head", Icon = "X", BaseCost = 50, PerStreak = 50 },
	},
}

---------------------------------------------------------------------------
-- SHOP THROWABLES: a Steel Ball or a Wrecking Ball bought on the bounty
-- board. One at a time, thrown once with ThrowItem (X), gone on death.
---------------------------------------------------------------------------
TuskConfig.ShopBalls = {
	Steel = { -- a fast, spinning steel ball: hits the first one it meets
		Speed = 120, Radius = 1.2, Range = 150,
		Damage = 14, Stun = 0.7, Knockback = 30,
	},
	Wrecking = { -- slower, and it bursts where it lands, blasting everyone near
		Speed = 85, Radius = 1.3, Range = 130,
		Damage = 8, -- the direct hit
		BlastRadius = 11, BlastDamage = 12, BlastKnockback = 45, BlastLaunch = 16, BlastStun = 0.8,
	},
	-- Gyro buying a Steel Ball: the Spin answers him for a while.
	GyroBoost = { Time = 60, Damage = 1.2, Speed = 1.1, Cooldown = 0.75 }, -- +20% damage, +10% speed, abilities recharge 25% faster
}

---------------------------------------------------------------------------
-- Stand-user NPCs that fight you (StandBots). They wait at a camp away from
-- the spawn, chase players who come close and use a real character's moves.
---------------------------------------------------------------------------
TuskConfig.StandBots = {
	Enabled = true,
	Count = 20, -- how many at once (each takes a free spot below)
	-- Every installed character gets an NPC: each new NPC is whichever of these
	-- has the fewest NPCs out right now (ties picked at random).
	Characters = { "Johnny", "Gyro", "Diego", "PorkPie", "Sandman", "MountainTim", "HotPants", "Blackmore", "Axl", "Ringo", "Valentine", "DiegoAU", "Josuke", "Tooru", "Jodio", "JohnRod", "Jotaro", "Dio", "Joseph", "Polnareff", "Josuke4", "Kira", "Okuyasu", "Rohan", "Giorno", "Diavolo", "Jolyne", "WeatherReport", "Pucci" },
	CorpseSeekRange = 60, -- idle bots pick up corpse parts lying this close to their camp
	CorpseSeekDelay = 120, -- seconds after an NPC spawns before it goes looking for parts
	CorpseFreshTime = 90, -- a part that just appeared is left alone by NPCs this long (players get first go)
	CorpseSeekEvery = 15, -- seconds between an idle NPC's looks for a part...
	CorpseSeekChance = 0.3, -- ...and the chance it bothers each time
	CorpseMaxPerBot = 1, -- an NPC holding this many parts stops collecting
	CorpseMaxForBots = 3, -- NPCs together never hold more than this many parts
	CorpsePickupTime = 2.5, -- an NPC kneels by a part this long before it has it (grab it first!)
	CorpseMoveChance = 0.12, -- per think tick in a fight, if they hold a part and it's ready
	RainWalkChance = 0.05, -- Blackmore NPCs: chance per think tick to start a rain walk while it rains
	Health = 200,
	WalkSpeed = 15,
	-- Where they camp (offsets from the map's origin). NPC 1 always camps
	-- at the first spot, NPC 2 at the second, and so on: the same place every
	-- time they respawn. Every camp is at least 90 studs from every Saint's
	-- Corpse spot (TuskConfig.Corpse.Spots) and 35 from the race course, on
	-- open ground. Without the map they gather Distance studs from the spawn.
	Spots = {
		Vector3.new(280, 0, 180), -- north-east flats
		Vector3.new(-260, 0, 110), -- west, beyond the oasis road
		Vector3.new(-140, 0, -310), -- south-west of the race track
		Vector3.new(110, 0, 40), -- east of the race track
		Vector3.new(-30, 0, 280), -- north of the spawn
		Vector3.new(230, 0, -370), -- far south-east desert
		Vector3.new(-340, 0, -130), -- far west desert
		Vector3.new(260, 0, 380), -- north-east corner
		Vector3.new(-120, 0, -160), -- western desert
		Vector3.new(380, 0, -230), -- east edge
		Vector3.new(-300, 0, 380), -- north-west corner
		Vector3.new(-380, 0, 220), -- west edge
		Vector3.new(-190, 0, -380), -- far south-west
		Vector3.new(110, 0, 380), -- far north
		Vector3.new(380, 0, 290), -- north-east edge
		Vector3.new(400, 0, -380), -- south-east corner
		Vector3.new(400, 0, 130), -- east edge
		Vector3.new(20, 0, 410), -- far north, beyond the river
		Vector3.new(-60, 0, -420), -- far south
		Vector3.new(420, 0, -120), -- east edge, south
	},
	Distance = 70, -- (no map) studs from the spawn to their camp
	Spacing = 14, -- (no map) studs between them at the camp
	AggroRange = 60, -- they chase players this close
	LeashRange = 120, -- and give up past this far from their camp
	AttackRange = 6, -- M1 range
	AbilityRange = 35, AbilityEvery = 2.5, -- seconds between abilities (roughly)
	BlockChance = 0.05, DashChance = 0.06, -- per think tick (0.15 s)
	RespawnTime = 10,
	StartDelay = 3,
	ThinkEvery = 0.15,
}

---------------------------------------------------------------------------
-- Character card (top-left)
---------------------------------------------------------------------------
TuskConfig.Character = {
	Name = "JOHNNY JOESTAR",
	Title = "STAND USER",
	-- Optional: upload a portrait image and paste "rbxassetid://..." here.
	-- Empty = a live 3D view of your own avatar.
	PortraitImage = "",
}

---------------------------------------------------------------------------
-- Tusk Sneak (shared by every Act)
---------------------------------------------------------------------------
TuskConfig.Sneak = {
	-- SNEAK (C, every character): crouched and slow, but hard to notice.
	--   * NPCs don't notice you unless you're this close (or you just hit them)
	--   * other players see you fade out with distance; your name and health bar are hidden
	--   * bounty hunters' marker and distance read HIDDEN past HiddenFromBounty studs
	--   * attacking out of sneak: Johnny's Tusk burrows (Sneak Attack, below);
	--     everyone else AMBUSHES: the first hit within AmbushWindow does extra damage
	NoticeRange = 12,
	NoticeMemory = 3, -- seconds an NPC keeps tracking you after it last saw you
	AmbushMultiplier = 1.5, AmbushWindow = 1.0,
	FadeStart = 12, FadeEnd = 40, MaxFade = 0.85, -- how see-through you look to others (by distance)
	HiddenFromBounty = 30,
	WalkSpeedMultiplier = 0.45,
	MaxDuration = 15, -- auto-exit after this long
	Cooldown = 4, -- after leaving sneak
	CameraDrop = 1.4, -- studs the camera lowers
	Attack = { -- press M1 while sneaking
		Cooldown = 12,
		FailCooldown = 2, -- no valid target found
		Range = 35,
		ConeDegrees = 75, -- target must be within this cone in front
		BurrowTime = 0.7, -- time underground before emerging
		WarningTime = 0.45, -- the target sees a warning this long before emergence
		EmergeDistance = 3.5, -- studs behind the target
		MaxTargetDrift = 14, -- if the target ran further than this, the attack whiffs
		HitRadius = 7,
		Damage = 12,
		Stun = 0.6,
		Knockback = 18,
		Launch = 38, -- upward velocity
	},
}

---------------------------------------------------------------------------
-- ACT 1 — the beginning of Spin
---------------------------------------------------------------------------
TuskConfig.Act1 = {
	M1 = {
		Interval = 0.3, -- min time between hits
		ResetAfter = 1.1, -- combo resets after this long without hitting
		EndLag = 0.9, -- recovery after the 4th hit
		Windup = 0.11, -- hitbox delay after the swing starts
		HitboxSize = Vector3.new(5, 5, 5.5),
		HitboxForward = 3.2,
		MaxTargets = 3,
		Hits = {
			{ Name = "Tusk Jab", Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Name = "Nail Strike", Damage = 3.5, Stun = 0.45, Knockback = 4 },
			{ Name = "Spinning Assist", Damage = 3, Stun = 0.45, Knockback = 5, Projectile = { Speed = 160, Radius = 0.9, Range = 22 } },
			{ Name = "Shock Finisher", Damage = 6, Stun = 0.5, Knockback = 42, Launch = 10, ShockwaveRadius = 7 },
		},
	},
	NailShot = {
		Cooldown = 4,
		Startup = 0.35, -- hand up, fingers up, nails whirling... then he levels it and fires
		Damage = 8,
		Speed = 150,
		Radius = 0.7,
		Range = 160,
		Stun = 0.35,
		Knockback = 10,
	},
	NailBarrage = {
		Cooldown = 9,
		Startup = 0.3,
		Count = 5,
		Interval = 0.09,
		SpreadDegrees = 7,
		Damage = 3,
		Speed = 170,
		Radius = 0.6,
		Range = 140,
		Stun = 0.25,
		Knockback = 4,
	},
	SpinningNail = {
		Cooldown = 10,
		FullChargeAt = 1.2, -- seconds to full charge (golden-blue trail)
		MaxHold = 3, -- auto-release
		WalkSpeedMultiplier = 0.6,
		MinDamage = 8,
		MaxDamage = 19,
		MinSpeed = 120,
		MaxSpeed = 190,
		MinRadius = 0.8,
		MaxRadius = 1.6,
		Range = 200,
		Stun = 0.55,
		Knockback = 38,
	},
	Ultimate = { -- TUSK AWAKENING -> evolves to Act 2
		Windup = 1.7, -- cinematic buildup (armored, can't be stunned)
		Radius = 18,
		Damage = 15,
		Stun = 0.6,
		Knockback = 55,
		Launch = 25,
		Duration = 20, -- (Menu mode only) Awakened buff length
		CooldownMultiplier = 0.6,
		DamageMultiplier = 1.25,
	},
}

---------------------------------------------------------------------------
-- ACT 2 — wormhole combat
---------------------------------------------------------------------------
TuskConfig.Act2 = {
	M1 = {
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.1,
		HitboxSize = Vector3.new(5.5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 4, Portal = true },
			{ Damage = 3.5, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 45, Launch = 14, Portal = true, ShockwaveRadius = 8 },
		},
	},
	WormholeNail = { Cooldown = 6, Startup = 0.35, Damage = 8, ExitDamage = 7, Speed = 160, Radius = 0.75, Range = 170, ExitDelay = 0.4, ExitSearch = 12, Stun = 0.4, Knockback = 14 },
	UndergroundPursuit = { Cooldown = 11, Range = 45, ConeDegrees = 100, BurrowTime = 0.55, WarningTime = 0.35, Damage = 11, Stun = 0.55, Knockback = 20, Launch = 30, HitRadius = 7 },
	NailDimension = { Cooldown = 13, Range = 70, ConeDegrees = 50, Portals = 3, PortalRadius = 11, OpenTime = 0.4, Damage = 5, Speed = 140, Stun = 0.35, Knockback = 8, FinalRadius = 9, FinalDamage = 6 },
	Ultimate = { -- DIMENSIONAL STORM -> evolves to Act 3
		Windup = 1.5, Radius = 24, Portals = 6, Waves = 3, WaveInterval = 0.35,
		NailDamage = 3, NailSpeed = 150, BurstRadius = 22, BurstDamage = 14, Stun = 0.6, Knockback = 55, Launch = 25,
	},
}

---------------------------------------------------------------------------
-- ACT 3 — master of spatial movement
---------------------------------------------------------------------------
TuskConfig.Act3 = {
	M1 = {
		Interval = 0.24, ResetAfter = 1.0, EndLag = 0.8, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.42, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.42, Knockback = 3, Portal = true },
			{ Damage = 4, Stun = 0.42, Knockback = 4, Portal = true },
			{ Damage = 7.5, Stun = 0.5, Knockback = 30, Launch = 42, Portal = true, ShockwaveRadius = 9 },
		},
	},
	DimensionalStep = { Cooldown = 5, Distance = 28, IFrames = 0.25 },
	SpatialPursuit = { Cooldown = 12, Range = 75, ConeDegrees = 60, Portals = 4, PortalRadius = 12, OpenTime = 0.35, Stagger = 0.14, Damage = 4.5, Speed = 170, Stun = 0.35, Knockback = 8 },
	DimensionalBreak = { Cooldown = 14, Charge = 0.75, Length = 34, Width = 12, Damage = 16, Stun = 0.6, Knockback = 60, Launch = 18 },
	Ultimate = { -- INFINITE DIMENSION -> evolves to Act 4
		Windup = 1.9, Radius = 26, Portals = 8, Damage = 20, Stun = 0.65, Knockback = 65, Launch = 35,
	},
}

---------------------------------------------------------------------------
-- ACT 4 — Infinite Rotation (gold + deep blue)
---------------------------------------------------------------------------
TuskConfig.Act4 = {
	M1 = {
		Interval = 0.33, ResetAfter = 1.2, EndLag = 1.0, Windup = 0.13,
		HitboxSize = Vector3.new(6.5, 6, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 5, Stun = 0.5, Knockback = 6 },
			{ Damage = 5, Stun = 0.5, Knockback = 6 },
			{ Damage = 2.5, Stun = 0.5, Knockback = 2, Repeat = 3, RepeatInterval = 0.08 },
			{ Damage = 10, Stun = 0.55, Knockback = 60, Launch = 22, ShockwaveRadius = 13, AoeRadius = 9 },
		},
	},
	GoldenSpinNail = { Cooldown = 7, Startup = 0.4, Damage = 16, Speed = 175, Radius = 1.4, Range = 210, Stun = 0.5, Knockback = 40, ImpactRadius = 6, ImpactDamage = 5 },
	InfiniteRotation = {
		Cooldown = 15, WalkSpeedMultiplier = 0.4, MaxHold = 3.5,
		Stages = { 0.6, 1.3, 2.0 }, -- seconds of charge for stage 1 / 2 / 3
		Damage = { 12, 20, 30 }, Radius = { 1.6, 2.4, 3.4 }, Speed = { 140, 150, 160 },
		ImpactRadius = { 6, 10, 16 }, ImpactDamage = { 4, 8, 12 }, Range = 220, Stun = 0.6, Knockback = 55,
	},
	GoldenPursuit = { Cooldown = 12, Distance = 32, Hits = 3, HitInterval = 0.13, HitDamage = 4, FinalDamage = 12, Stun = 0.5, Knockback = 65, Launch = 25, FinalRadius = 12 },
	Ultimate = { -- INFINITE ROTATION (Act 4 stays Act 4)
		Windup = 2.6, ProjectileRadius = 4, Speed = 95, Range = 180, Damage = 32,
		BlastRadius = 18, BlastDamage = 14, Stun = 0.8, Knockback = 80, Launch = 40,
	},
}

---------------------------------------------------------------------------
-- GYRO ZEPPELI — Steel Ball moveset (a separate character, "Act" 5 internally)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- Diego Brando: SCARY MONSTERS (dinosaur Stand)
---------------------------------------------------------------------------
TuskConfig.Diego = {
	M1 = { -- CLAW COMBO: claw, claw, tail whip, bite
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5.5, 5, 5.5), HitboxForward = 3.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.5, Stun = 0.45, Knockback = 8 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 10, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	-- Same combo with bigger numbers while transformed (Scary Monsters).
	DinoM1 = {
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.08,
		HitboxSize = Vector3.new(7, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Hits = {
			{ Damage = 4.5, Stun = 0.45, Knockback = 4 },
			{ Damage = 4.5, Stun = 0.45, Knockback = 4 },
			{ Damage = 6, Stun = 0.5, Knockback = 14 },
			{ Damage = 9, Stun = 0.55, Knockback = 50, Launch = 14, ShockwaveRadius = 9, AoeRadius = 8 },
		},
	},
	RaptorPounce = {
		Cooldown = 7, Windup = 0.18, Distance = 32, LeapTime = 0.36, LeapHeight = 7,
		TargetCone = 70, -- leaps at the nearest enemy inside this cone
		Damage = 9, Stun = 0.6, Knockback = 14, HitRadius = 6.5,
	},
	DinoInfection = { -- the bite turns the victim into a dinosaur Diego commands
		Cooldown = 25, -- after a hit
		MissCooldown = 4, -- after a miss
		Windup = 0.2, Damage = 7, Stun = 0.5, Knockback = 6,
		HitboxSize = Vector3.new(5, 6, 6), HitboxForward = 3,
		SpreadTime = 0.8, -- scales spread over the victim before they turn
		ThrallTime = 10, -- seconds Diego commands the dinosaur
		ThrallSpeed = 1.3, -- dinosaur walk speed multiplier
		ThrallTick = 0.15, ThrallAggroRange = 14, ThrallBiteRange = 4.5, ThrallBiteInterval = 0.9,
		ThrallDamage = 5, -- bites on nearby enemies
		CommandDamage = 7, CommandRange = 60, CommandCone = 50, CommandTime = 4, -- press again: "sic 'em"
	},
	ScaryMonsters = { -- turn into a full raptor
		Cooldown = 14, -- starts when the transformation ends
		Duration = 8, Transform = 0.5,
		SpeedMultiplier = 1.35, -- walk speed while transformed
		PounceMultiplier = 1.3, -- Raptor Pounce damage while transformed
		KineticVision = 90, -- studs: moving enemies glow for Diego while transformed
	},
	Ultimate = { -- RAPTOR PACK: roar, then a pack of raptors charges out
		Windup = 1.2, RoarRadius = 16, RoarDamage = 3, RoarStun = 0.9,
		Count = 5, Spread = 14, -- raptors, degrees between them
		Speed = 48, Range = 75, Tick = 0.08, HitRadius = 5,
		Damage = 12, Stun = 0.5, Knockback = 35, Launch = 14,
		MaxHitsPerTarget = 2, -- one enemy can be bitten by at most this many raptors
	},
}

---------------------------------------------------------------------------
-- Pork Pie Hat Kid: WIRED (fish hooks on steel cables from his mouth)
---------------------------------------------------------------------------
TuskConfig.PorkPie = {
	M1 = { -- HOOK COMBO: slap, slap, hook lash from the mouth, flying kick
		Interval = 0.29, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 6 },
			{ Damage = 7, Stun = 0.5, Knockback = 42, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	WiredHook = { -- a hook shoots out of his mouth; a hit snags the enemy and reels them in
		Cooldown = 7, Startup = 0.25,
		Speed = 120, Radius = 1.2, Range = 75,
		Damage = 7, Stun = 1.0,
		ReelTime = 0.6, ReelTick = 0.15, ReelStopDistance = 5, -- pulled in until this close
	},
	BaitPan = { -- a pan of water with a feather bait; hooks burst out at anyone who comes near
		Cooldown = 12, Startup = 0.3,
		Distance = 10, -- placed this far in front
		Duration = 10, -- how long the trap waits
		TriggerRadius = 7, CheckEvery = 0.15, MaxTargets = 2,
		Damage = 8, Stun = 1.0, Lift = 70, -- hooks hoist the victim high
		SlamAfter = 0.5, SlamDamage = 4, -- then yank them back down into the ground
	},
	DoubleHookLift = { -- both hooks: snag up to two enemies in front and hoist them like a horse
		Cooldown = 10, MissCooldown = 3, Windup = 0.3,
		Range = 22, Cone = 50, MaxTargets = 2,
		Damage = 6, Stun = 1.0, Lift = 75,
		SlamAfter = 0.55, SlamDamage = 7, SlamRadius = 6,
	},
	Ultimate = { -- WIRED WINCH: puddles all around, hooks erupt from every one, the winch reels everyone in, slam
		Windup = 1.0, Radius = 24, Puddles = 6, PuddleRadius = 14,
		SnagDamage = 6, SnagStun = 1.0, SnagLift = 55,
		ReelTime = 1.35, ReelTick = 0.15, TickDamage = 1.5, TickEvery = 0.3,
		SlamDamage = 16, SlamRadius = 10, SlamKnockback = 60, SlamLaunch = 30, SlamStun = 0.8,
	},
}

---------------------------------------------------------------------------
-- Sandman (Soundman): IN A SILENT WAY
---------------------------------------------------------------------------
TuskConfig.Sandman = {
	M1 = { -- SOUND CUT COMBO: chop, chop, spinning kick, a written sound that bursts
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 6 },
			{ Damage = 7, Stun = 0.5, Knockback = 42, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	SoundSlash = { -- a written sound ("ZBAAK!") flies along the ground and cuts
		Cooldown = 6, Startup = 0.2,
		Speed = 95, Radius = 1.8, Range = 65,
		Damage = 9, Stun = 0.55, Knockback = 16,
	},
	SoundTrap = { -- plant a written explosion ("DOGOOON") on the ground; stepping on it sets it off
		Cooldown = 7, Startup = 0.25,
		Distance = 12, MaxTraps = 3, Lifetime = 15,
		TriggerRadius = 5, CheckEvery = 0.15,
		Radius = 8, Damage = 10, Stun = 0.6, Knockback = 30, Launch = 25,
		ChainBonus = 2, -- traps in the blast go off together: one hit, +2 damage each
	},
	SandRun = { -- sprint straight through enemies, leaving sand and sound behind
		Cooldown = 7, Windup = 0.12,
		Distance = 38, Width = 6,
		Damage = 7, Stun = 0.6, Knockback = 12,
	},
	Ultimate = { -- SILENT SYMPHONY: gathers sound, then rains written sounds down, last one explodes
		Windup = 1.0, Distance = 16, Radius = 13,
		Waves = 4, WaveEvery = 0.3, WaveDamage = 5, WaveStun = 0.6,
		FinalDamage = 14, FinalKnockback = 55, FinalLaunch = 30, FinalStun = 0.8,
	},
}

---------------------------------------------------------------------------
-- Mountain Tim: OH! LONESOME ME
---------------------------------------------------------------------------
TuskConfig.MountainTim = {
	M1 = { -- LASSO COMBO: jab, jab, rope whip, overhead rope slam
		Interval = 0.29, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 6 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	LassoSnare = { -- throw the lasso: a catch splits their body apart along the rope and drags them in
		Cooldown = 7, Startup = 0.28,
		Speed = 105, Radius = 1.6, Range = 60,
		Damage = 6, Stun = 1.0,
		ReelTime = 0.6, ReelTick = 0.15, ReelStopDistance = 5,
		SplitTime = 0.9, -- their body is split apart along the rope this long
		SplitSlow = 0.5, SlowTime = 1.6, -- and they move at half speed for a bit
	},
	SplitDodge = { -- burst into pieces on the rope: get attacked and you reform behind them with a counter, otherwise slide forward
		Cooldown = 8, Window = 0.6,
		CounterDamage = 9, CounterStun = 0.9, CounterKnockback = 24, CounterLaunch = 10,
		Distance = 30, Travel = 0.3, Width = 5, -- the slide if nobody attacks
		Damage = 6, Stun = 0.5, Knockback = 10,
	},
	SplitBarrage = { -- his arm splits along the rope and flies out punching; the last punch reels them in
		Cooldown = 8, Windup = 0.18,
		Range = 26, Width = 4.5, Hits = 5, HitEvery = 0.1,
		Damage = 2.5, Stun = 0.5, FinalDamage = 5, ReelTime = 0.45, ReelTick = 0.15,
	},
	Ultimate = { -- LONESOME ROUNDUP: ropes to everyone nearby, his pieces ride them in, then he yanks everyone together
		Windup = 0.9, Radius = 24, MaxTargets = 6,
		RideHits = 4, RideEvery = 0.18, RideDamage = 3, RideStun = 0.6,
		ReelTime = 0.8, ReelTick = 0.15,
		SplitTime = 1.4, -- everyone roped is split apart along their rope while his pieces ride in
		SlamDamage = 12, SlamRadius = 9, SlamKnockback = 55, SlamLaunch = 28, SlamStun = 0.8,
	},
}

---------------------------------------------------------------------------
-- Hot Pants: CREAM STARTER (flesh spray)
---------------------------------------------------------------------------
TuskConfig.HotPants = {
	M1 = { -- SPRAY COMBO: jab, kick, a spray burst, roundhouse
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 4 },
			{ Damage = 4, Stun = 0.45, Knockback = 4 },
			{ Damage = 7, Stun = 0.5, Knockback = 42, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	FleshSpray = { -- a cone of flesh: everyone in it is coated (slowed) and takes ticks of damage
		Cooldown = 7, Startup = 0.12, Duration = 0.6, Tick = 0.15,
		Range = 15, Cone = 55, MaxTargets = 5,
		Damage = 2, Stun = 0.35,
		CoatTime = 2.5, CoatSlow = 0.6,
	},
	FleshSeal = { -- flesh over their mouth and nose: they suffocate for a few seconds
		Cooldown = 12, MissCooldown = 3, Windup = 0.25,
		Range = 11, Cone = 50,
		Damage = 4, Stun = 0.6,
		SealTime = 3, SealTick = 0.5, SealDamage = 2, SealSlow = 0.75,
	},
	FleshMend = { -- spray her own wounds shut
		Cooldown = 16, Duration = 1.2, Ticks = 4, Heal = 18,
	},
	Ultimate = { -- FLESH STORM: a flesh cloud hardens into cocoons round everyone caught, crushes them, bursts
		Windup = 0.7, Distance = 12, Radius = 13,
		EncaseDamage = 5, EncaseStun = 1.0, EncaseTime = 1.6, CrushEvery = 0.4, CrushDamage = 2,
		BurstDamage = 12, BurstKnockback = 50, BurstLaunch = 25, BurstStun = 0.7,
	},
}

---------------------------------------------------------------------------
-- Blackmore: CATCH THE RAINBOW (frozen raindrops)
---------------------------------------------------------------------------
TuskConfig.Blackmore = {
	M1 = { -- RAINDROP COMBO: shard strikes, the finisher fans out hardened drops
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 10, ShockwaveRadius = 7, AoeRadius = 7 },
		},
	},
	RaindropBlades = { -- drops freeze in a fan, then fire as a volley
		Cooldown = 6, Startup = 0.3,
		Drops = 7, Spread = 34, -- degrees across the fan
		Speed = 140, Radius = 0.8, Range = 55,
		Damage = 3, Stun = 0.35, Knockback = 4, MaxHitsPerTarget = 3,
	},
	RaindropStep = { -- dash along a stair of frozen drops; the hanging drops cut anyone who walks through
		Cooldown = 7, Windup = 0.08, Distance = 28, Travel = 0.25,
		TrailTime = 3, TrailWidth = 4, TrailTick = 0.25, TrailDamage = 2, TrailStun = 0.3, TrailHitEvery = 0.5,
	},
	RaindropCage = { -- a dome of frozen drops round the nearest enemy: moving cuts them
		Cooldown = 11, MissCooldown = 3, Windup = 0.22,
		Range = 16, Cone = 60,
		Damage = 5, Stun = 0.6,
		CageTime = 2.5, Slow = 0.45, Tick = 0.3, MoveDamage = 2, MoveThreshold = 0.8,
	},
	RainWalk = { -- while it rains (or in his own storm): double-jump to step on frozen raindrops in mid-air
		FloatTime = 6, -- seconds he can stay up per float
		MaxSteps = 8, -- jump again in the air to step higher, this many times
		Cooldown = 3, -- after the float ends
	},
	Ultimate = { -- CATCH THE RAINBOW: a downpour round him; the rain slices everyone, he scatters from the first hit, then every drop fires inward
		Windup = 0.8, Radius = 18, Duration = 5, Tick = 0.5, TickDamage = 1.5, TickStun = 0.4,
		ScatterDistance = 8,
		BurstDamage = 12, BurstKnockback = 45, BurstLaunch = 20, BurstStun = 0.7,
	},
}

---------------------------------------------------------------------------
-- Axl RO: CIVIL WAR (guilt made real; water / rain washes it away)
---------------------------------------------------------------------------
TuskConfig.Axl = {
	M1 = { -- GUILT COMBO: Civil War's long arms strike with him
		Interval = 0.29, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 6 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Guilt = { -- PASSIVE: every hit he lands marks the target with guilt; his moves feed on it
		Max = 5, FadeAfter = 8, -- stacks fade this long after the last one
	},
	GuiltSpecter = { -- ghosts rise from his shadow and hunt the nearest enemy, grabbing on contact
		Cooldown = 8, MissCooldown = 3, Windup = 0.25,
		Range = 45, -- picks the nearest enemy this close (any direction)
		Count = 1, GuiltPerExtra = 2, MaxCount = 3, -- +1 specter per 2 guilt on the target
		Speed = 24, Life = 3.2, GrabRadius = 3.5, Spread = 4,
		Damage = 5, Stun = 0.6, Knockback = 4, Launch = 8,
	},
	AbandonedJunk = { -- things they threw away fly at them and stick to their body
		Cooldown = 7, Startup = 0.3,
		Count = 6, Spread = 40,
		Speed = 110, Radius = 1.1, Range = 60,
		Damage = 2.5, Stun = 0.35, Knockback = 4, MaxHitsPerTarget = 3,
		StickTime = 4, SlowPerPiece = 0.1, -- each stuck piece slows them a bit more
	},
	GuiltMembrane = { -- their guilt wraps them in a membrane that shrinks and crushes; uses up their guilt
		Cooldown = 13, MissCooldown = 3, Windup = 0.3,
		Range = 16, Cone = 60,
		Damage = 4, Stun = 0.6,
		Time = 3, Tick = 0.5, TickDamage = 1, TickGrowth = 0.25, -- each squeeze hurts more
		Slow = 0.5, FinalDamage = 4,
		PerGuilt = 0.15, -- +15% squeeze damage per guilt used up
		FlattenStun = 1.2, FlattenLaunch = 16, -- at max guilt they're flattened
		RainMultiplier = 0.5, -- water washes guilt away: in the rain it lasts half as long
	},
	Ultimate = { -- CIVIL WAR: the junkyard rises; specters engulf everyone near; he breaks apart when hit
		Windup = 1.0, Radius = 20, Specters = 7,
		SpecterDamage = 4, SpecterStun = 0.8,
		Time = 3, Tick = 0.5, TickDamage = 1.5, Slow = 0.4,
		FinalDamage = 10, FinalKnockback = 45, FinalLaunch = 22, FinalStun = 0.7, -- the crush grows with their guilt
		ScatterDistance = 9, -- Civil War breaks apart and he reforms this far away
		GuiltAdded = 3, -- everyone caught is loaded with guilt; the crush uses it up
		RainMultiplier = 0.5,
	},
}

---------------------------------------------------------------------------
-- Funny Valentine: D4C (Dirty Deeds Done Dirt Cheap)
---------------------------------------------------------------------------
TuskConfig.Valentine = {
	M1 = { -- DIRTY DEEDS COMBO: D4C's chops with him; the 4th wraps them in a flag (a long stun, little knockback: follow up!)
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 6, Stun = 0.95, Knockback = 6, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	DimensionHop = { -- a flag sweeps over him; he steps out of another world behind the nearest enemy
		Cooldown = 7, Windup = 0.3, -- can't be hit while between worlds
		Range = 40, Cone = 80, -- finds an enemy in front this close
		Distance = 26, -- with nobody to hop to, he goes this far ahead
		Damage = 4, Stun = 0.6, Knockback = 4, StrikeRange = 7,
		SecondDamage = 4, SecondDelay = 0.18, SecondKnockback = 16, -- D4C follows up with a second chop
		ReturnWindow = 4, -- press again within this long to hop back through the flag he left
		FlagSlamRadius = 7, FlagSlamDamage = 6, FlagSlamStun = 0.6, -- hopping back slams the flag shut on whoever's near it
	},
	ParallelClone = { -- a Valentine from another world joins the fight for a while
		Cooldown = 12, Windup = 0.3,
		Duration = 7, Speed = 20, Range = 50,
		PunchRange = 4.5, PunchEvery = 0.75, MaxPunches = 6,
		Damage = 3.5, Stun = 0.45, Knockback = 4,
		SwapAt = 0.25, SwapHeal = 0.3, -- nearly beaten while it's out: they swap places and he's healed (once)
		ManualSwapIFrames = 0.25, -- press 2 again while it's out: trade places with it (once)
	},
	MengerSponge = { -- their other-world self appears beside them: they crumble into cubes
		Cooldown = 13, MissCooldown = 3, Windup = 0.3,
		Range = 18, Cone = 60,
		Damage = 4, Stun = 0.6,
		Time = 3, Tick = 0.4, TickDamage = 1, TickGrowth = 0.08, Slow = 0.55,
		FinalDamage = 6, FinalKnockback = 25, FinalStun = 0.7,
		DoubleOffset = 3.5, Leash = 10, -- they only crumble near their double: run from it to escape
		BurstRadius = 7, BurstDamage = 5, -- the burst hits enemies right next to them too
		SpreadRange = 12, SpreadTime = 1.6, SpreadTickDamage = 1.2, SpreadFinal = 4, -- ...and the cubes start crumbling the nearest other enemy
	},
	Ultimate = { -- D4C LOVE TRAIN: a wall of light; hits on him are cancelled and the misfortune lands on someone else
		Windup = 0.7, Duration = 6,
		RedirectRange = 30, RedirectShare = 0.8, RedirectMin = 3, RedirectEvery = 0.15,
		RedirectHeal = 2, -- each redirected hit heals him
		SpeedMultiplier = 1.2,
		PulseRadius = 14, PulseDamage = 8, PulseKnockback = 40, PulseStun = 0.6,
		PulsePerRedirect = 1.5, PulseBonusMax = 12, -- the end pulse grows with every hit it turned away
	},
}

---------------------------------------------------------------------------
-- Diego Brando from another world (AU): THE WORLD
---------------------------------------------------------------------------
TuskConfig.DiegoAU = {
	M1 = { -- MUDA COMBO: The World punches with him; the 4th hit is an uppercut that launches
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 30, Launch = 26, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	StandGrab = { -- 1: The World grabs the nearest enemy in front, punches them while holding them up, then hurls them
		Cooldown = 9, MissCooldown = 3, Windup = 0.2,
		Range = 14, Cone = 70,
		GrabDamage = 3, HoldTime = 0.9, -- held up in front of Diego this long...
		HoldPunches = 3, PunchDamage = 2, -- ...while The World punches them this many times
		ThrowDamage = 7, Knockback = 80, Launch = 30, Stun = 1,
		SplashDelay = 0.4, SplashRadius = 7, SplashDamage = 5, -- whoever they're thrown into gets hit too
		WallCheck = 20, WallDamage = 5, WallStun = 0.8, -- thrown into a wall this close: WALL SLAM
	},
	StandBarrage = { -- 2: The World rushes ahead of him with a storm of punches, dragging them along
		Cooldown = 12, Windup = 0.15,
		Duration = 1.6, Tick = 0.1,
		Damage = 0.9, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6, -- enemies caught in it are pulled back in front of it (they can't slip out)
		WalkMultiplier = 0.6, -- Diego can still walk while it punches (and it follows)
		FinalDamage = 6, FinalKnockback = 50, FinalLaunch = 12, FinalStun = 0.6,
		ShockwaveRadius = 8, ShockwaveDamage = 3, -- the last punch's shockwave hits everyone in front
	},
	KnifeThrow = { -- 3: three knives at once, fanned out; press again soon for a second volley
		Cooldown = 7, Windup = 0.18,
		Count = 3, Spread = 8, -- degrees between knives
		FollowUpWindow = 1.5, -- press again within this long for one more volley
		Speed = 150, Radius = 0.7, Range = 110,
		Damage = 4, Stun = 0.4, Knockback = 6,
		StoppedCount = 8, StoppedSpread = 7, StoppedCooldown = 2.5, -- KNIFE WALL while time is stopped
	},
	Ultimate = { -- THE WORLD: TIME STOP. Everyone else in the zone freezes; Diego moves freely
		Windup = 0.8,
		Duration = 6, -- seconds time stays stopped
		BotDuration = 4, -- shorter when an NPC Diego does it
		Range = 60, -- radius of the time-stop zone (shown as a dome); anyone inside freezes
		SpeedMultiplier = 1.2, -- Diego moves faster in stopped time
		ResetCooldowns = { "StandGrab", "KnifeThrow" }, -- ready the moment time stops
	},
	Revolver = { -- corpse move: a six-shooter
		Draw = 0.35, Shots = 6, Every = 0.14,
		Damage = 5, Stun = 0.3, Knockback = 4, Speed = 260, Range = 140,
		LastShotDamage = 9, -- the sixth round hits harder
	},
}

---------------------------------------------------------------------------
-- Josuke Higashikata (JoJolion): SOFT & WET
---------------------------------------------------------------------------
TuskConfig.Josuke = {
	M1 = { -- SOFT & WET COMBO
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	PlunderFriction = { -- 1: a bubble steals their friction: they slide about like on ice
		Cooldown = 8, Windup = 0.2,
		Speed = 75, Radius = 1.3, Range = 85,
		Damage = 5, Stun = 0.3, Knockback = 28, -- the pop shoves them, and they keep sliding
		Time = 3.5, -- seconds without friction
		Grip = 0.8, -- how quickly a frictionless body can change direction (lower = more slippery)
	},
	PlunderSight = { -- 2: a bubble steals their sight: their screen goes dark (NPCs lose you)
		Cooldown = 14, Windup = 0.2,
		Speed = 60, Radius = 1.3, Range = 70,
		Damage = 4, Stun = 0.3,
		Time = 3,
	},
	BubbleMines = { -- 3: bubbles drift out round him and float there; touch one and it pops
		Cooldown = 12, Windup = 0.25,
		Count = 6, Spread = 9, -- studs out from him
		Life = 8, Trigger = 3.5,
		Damage = 6, Stun = 0.6, Knockback = 20,
	},
	Ultimate = { -- GO BEYOND: a tiny bubble spinning infinitely: it can't be blocked
		Windup = 1.0,
		Speed = 55, Radius = 1.6, Range = 150,
		Damage = 30, Stun = 1.0, Knockback = 45, Launch = 15,
	},
	CorpseSilence = { Radius = 20, Time = 3.5, Damage = 5 }, -- corpse move PLUNDER: SOUND: no abilities for a while
}

---------------------------------------------------------------------------
-- Tooru (JoJolion): WONDER OF U. Whoever pursues him meets calamity.
---------------------------------------------------------------------------
TuskConfig.Tooru = {
	-- PASSIVE: CALAMITY. Anyone running at him (closing in fast) has
	-- something fall on them now and then. A shadow shows first: dodge it.
	Passive = {
		Range = 32, MinDistance = 6, -- they're this far away and closing in...
		ApproachSpeed = 11, -- ...faster than this (studs/s): running or dashing at him
		Every = 5, -- seconds between calamities on one pursuer
		Radius = 4.5, Damage = 3, Stun = 0.4, Knockback = 8,
	},
	M1 = { -- WONDER OF U COMBO: the old man's cane
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 38, Launch = 10, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
		CursedBonus = { Every = 1.2, Damage = 3, Stun = 0.3 }, -- M1 hits on a cursed enemy bring something down on them too
	},
	Debris = { -- 1: three shadows in a row chase the nearest enemy; each locks and something falls
		Cooldown = 8, Windup = 0.15,
		Range = 70, Cone = 100, -- who it picks (else a spot ahead of him)
		Drops = 3, Gap = 0.45, -- one after another, this far apart
		Follow = 0.55, -- seconds each shadow follows them
		Lock = 0.4, -- then it stops where they are: get out!
		Radius = 6, Damage = 5, Stun = 0.5, Knockback = 6,
		LastDamage = 9, LastStun = 0.9, LastKnockback = 20, LastLaunch = 10, -- the last one is the big one
	},
	Curse = { -- 2: enemies in front are cursed: moving TOWARD him brings calamity
		Cooldown = 13, Windup = 0.25,
		Range = 45, Cone = 140, MaxTargets = 4,
		Time = 6, -- seconds the curse lasts
		Slow = 0.8, -- cursed enemies walk at 80% (misfortune weighs on them)
		ApproachSpeed = 5, -- studs/s toward him that counts as pursuing
		Every = 0.9, -- seconds between calamities on one target
		Damage = 4, Stun = 0.5, Knockback = 14,
	},
	Appear = { -- 3: Wonder of U appears beside them and sweeps their legs with its cane
		Cooldown = 10, Windup = 0.2,
		Range = 50, -- (line of sight)
		Delay = 0.45, -- from appearing to the swing
		Radius = 6, Damage = 8, Stun = 1.0, Knockback = 8, Launch = 6,
		SwapWindow = 2.5, -- press 3 again within this long: Tooru swaps places with the old man
		SwapIFrames = 0.35,
	},
	Ultimate = { -- THE FLOW OF CALAMITY: attacking or chasing him is calamity
		Windup = 0.7, Duration = 7,
		ReflectDamage = 6, ReflectStun = 0.8, ReflectEvery = 0.8, -- anyone whose attack would hit him is struck instead
		Range = 45, ApproachSpeed = 4, -- anyone this close moving toward him...
		Damage = 7, Stun = 0.6, Knockback = 16, Every = 1.2, -- ...gets debris dropped on them
		Storm = { Delay = 0.7, Radius = 6, Damage = 12, Stun = 1.0, Knockback = 30, Launch = 18 }, -- when it ends: a big one on every enemy in range
	},
	CorpseCalamity = { Radius = 24, Delay = 0.6, Damage = 8, Stun = 0.7, Knockback = 12 }, -- corpse move: debris on everyone round him
}

---------------------------------------------------------------------------
-- Jodio Joestar (The JOJOLands): NOVEMBER RAIN. Heavy, crushing rain.
---------------------------------------------------------------------------
TuskConfig.Jodio = {
	-- PASSIVE: SOAKED. His rain soaks whoever it hits for SoakTime seconds;
	-- his rain hits a soaked enemy SoakBonus times harder.
	SoakTime = 5, SoakBonus = 1.25,
	M1 = { -- NOVEMBER RAIN COMBO
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 36, Launch = 10, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	HeavyRain = { -- 1: a storm cloud over them; the rain under it pins and pounds
		Cooldown = 11, Windup = 0.25,
		Range = 55, Cone = 100, -- who it's put over (else a spot ahead of him)
		Radius = 10, Time = 3, Tick = 0.3,
		Damage = 1.2, Stun = 0, -- per tick, to everyone under it (no stun: the pressure slows them instead)
		Pressure = 0.5, -- they walk at 50% under it (the rain presses them down)
	},
	RainBullets = { -- 2: a burst of heavy raindrops fired like bullets
		Cooldown = 7, Windup = 0.15,
		Count = 6, Gap = 0.07, Spread = 4, -- degrees
		Speed = 160, Radius = 0.9, Range = 90,
		Damage = 3, Stun = 0.25, Knockback = 3,
	},
	RainJet = { -- 3: November Rain blasts him forward on a jet of rain
		Cooldown = 9, Windup = 0.12,
		Distance = 30, Travel = 0.3, Width = 7,
		Damage = 6, Stun = 0.6, Knockback = 24,
	},
	Ultimate = { -- NOVEMBER RAIN: TORRENT: a huge storm that follows him, then crushes
		Windup = 0.8, Duration = 6, Radius = 35, Tick = 0.4,
		Damage = 2, Stun = 0, Pressure = 0.6,
		CrushDamage = 14, CrushStun = 1.2, CrushKnockback = 6, -- when it ends: everyone under it
	},
	CorpseRain = { Radius = 20, Delay = 0.5, Damage = 9, Stun = 0.8 }, -- corpse move: a crushing burst of rain round him
}

---------------------------------------------------------------------------
-- JOHN ROD: a bent metal rod in the outline of a man, steered from afar.
---------------------------------------------------------------------------
TuskConfig.JohnRod = {
	-- REMOTE CONTROL (ability 1): send John Rod off and steer it (WASD /
	-- thumbstick) while you stand still; your camera follows it. Its moves
	-- come from wherever it is. Press 1 again to bring it back.
	Pilot = {
		Range = 100, -- how far from you it can go (studs)
		Speed = 30, -- how fast it moves while you steer it
		MaxTime = 25, -- seconds before it comes back on its own
		Cooldown = 4, -- after it comes back
		HitBreaks = true, -- if YOU are hit while steering it, it snaps back (and you're stunned a moment)
		FeedbackStun = 0.6,
	},
	M1 = { -- ROD STRIKES: from John Rod, wherever it is
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85,
		Reach = 5, Size = Vector3.new(6, 6, 7),
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 36, Launch = 10 },
		},
	},
	Lash = { -- 2: the rod whips out straight ahead of John Rod
		Cooldown = 6, Windup = 0.15,
		Length = 16, Width = 4,
		Damage = 8, Stun = 0.6, Knockback = 22,
	},
	Snare = { -- 3: the rod wraps round the nearest enemy near John Rod: they can't move
		Cooldown = 11, Windup = 0.2,
		Range = 16, -- from John Rod
		Time = 1.6, Damage = 5, Stun = 0.3,
	},
	Ultimate = { -- OUTLINE CAGE: the rod bends into a cage round everyone near it, then squeezes
		Windup = 0.6, Radius = 14, Time = 3, Tick = 0.5,
		TickDamage = 2, Slow = 0.15,
		SqueezeDamage = 13, SqueezeStun = 1.1, SqueezeKnockback = 8,
	},
	-- NPCs can't steer: their John Rod flies at their target on its own.
	BotAuto = { Time = 5, StrikeRange = 6 },
	CorpseSnap = { Radius = 18, Damage = 8, Stun = 0.7 }, -- corpse move ROD SNAP: lashes everyone round John Rod
}

---------------------------------------------------------------------------
-- RINGO ROADAGAIN: MANDOM. Turning his watch rewinds time by exactly 6
-- seconds; only he remembers what happened.
---------------------------------------------------------------------------
TuskConfig.Ringo = {
	Rewind = 6, -- seconds Mandom turns back ("not a second more, not a second less")
	M1 = { -- REVOLVER COMBO: three blows and a point-blank shot
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.5, Knockback = 34, Launch = 8, ShockwaveRadius = 6 },
		},
	},
	SixSeconds = { -- 1: rewind 6 seconds: back where you were, with the health you had
		Cooldown = 18,
		Windup = 0.35, -- turning the watch
		MaxDistance = 140, -- never takes you further than this (a safety net)
		DazeRadius = 25, -- enemies this close lose the 6 seconds too:
		DazeTime = 0.9, -- snapped back to where they were and dazed
		EnemyMaxDistance = 60, -- (an enemy is only snapped back if that's this close)
	},
	QuickDraw = { -- 2: a revolver shot (instant)
		Cooldown = 5, Windup = 0.22,
		Range = 90, Width = 3,
		Damage = 9, Stun = 0.55, Knockback = 10,
	},
	Counter = { -- 3: MANDOM COUNTER: hit him while he's waiting and time rewinds:
		-- the hit never lands, he steps behind you and shoots
		Cooldown = 12, Window = 1.0,
		Behind = 4, Damage = 10, Stun = 0.9, Knockback = 24,
		WhiffLag = 0.35, -- if nobody hits him
	},
	Ultimate = { -- THE PATH OF JUSTICE: 6 seconds that happen twice. When they
		-- end, time rewinds: his health goes back to where it was, and every hit
		-- he landed in them lands AGAIN.
		Windup = 0.6, Duration = 6,
		EchoMultiplier = 1.0, MaxEchoes = 14, EchoGap = 0.08,
		EchoDazeTime = 0.6,
		Speed = 1.15, -- he moves a little faster while it runs
	},
	CorpseRewind = { Radius = 20, Damage = 7, Stun = 1.2 }, -- corpse move SECOND HAND: everyone round him loses 6 seconds (dazed)
}

---------------------------------------------------------------------------
-- JOTARO KUJO: STAR PLATINUM (a visitor from another world: Part 3).
-- Close-range power, precision and speed; stops time for a few seconds.
---------------------------------------------------------------------------
TuskConfig.Jotaro = {
	M1 = { -- ORA COMBO: Star Platinum punches with him; the 4th is a straight that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 42, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	OraRush = { -- 1: ORA ORA ORA: a storm of punches in front of him, dragging them along
		Cooldown = 11, Windup = 0.15,
		Duration = 1.5, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6,
		WalkMultiplier = 0.55,
		FinalDamage = 8, FinalKnockback = 70, FinalLaunch = 14, FinalStun = 0.7, -- "ORA!"
		ShockwaveRadius = 8, ShockwaveDamage = 3,
	},
	StarFinger = { -- 2: Star Platinum's fingers shoot out in a long, fast line
		Cooldown = 7, Windup = 0.2,
		Length = 22, Width = 3.5,
		Damage = 9, Stun = 0.7, Knockback = 14,
	},
	BearingShot = { -- 3: a ball bearing flicked like a bullet (instant)
		Cooldown = 6, Windup = 0.18,
		Range = 100, Width = 3,
		Damage = 7, Stun = 0.5, Knockback = 8,
	},
	Ultimate = { -- STAR PLATINUM: THE WORLD: time stops round him; only he moves
		Windup = 2.6, -- (the time-stop cutscene plays in this; he's untouchable)
		Duration = 5, BotDuration = 3.5,
		Range = 55,
		SpeedMultiplier = 1.15,
		ResetCooldowns = { "OraRush", "StarFinger" }, -- ready the moment time stops
	},
	CorpseOra = { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }, -- corpse move ORA BARRAGE: a 360 rush
}

---------------------------------------------------------------------------
-- JOSUKE HIGASHIKATA (Part 4): CRAZY DIAMOND (a visitor from another world:
-- Diamond is Unbreakable; not the JoJolion Josuke). Breaks things, and
-- "restores" them: into rock, or back to where they came from.
---------------------------------------------------------------------------
TuskConfig.Josuke4 = {
	M1 = { -- DORA COMBO: Crazy Diamond punches with him; the 4th is a heavy straight that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.7, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.7, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 42, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	DoraRush = { -- 1: DORARARA: a storm of punches in front of him, dragging them along
		Cooldown = 11, Windup = 0.15,
		Duration = 1.4, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6,
		WalkMultiplier = 0.55,
		FinalDamage = 8, FinalKnockback = 70, FinalLaunch = 12, FinalStun = 0.7, -- "DORA!"
		ShockwaveRadius = 8, ShockwaveDamage = 3,
	},
	RockFusion = { -- 2: BREAK & RESTORE: punch the nearest enemy in front, then "fix" them into a lump of rock
		Cooldown = 13, MissCooldown = 3, Windup = 0.25,
		Range = 9, Cone = 80,
		Damage = 7, -- the punch
		EncaseTime = 2.2, -- stuck in the rock (can't move or act)
		BurstDamage = 7, BurstKnockback = 40, BurstLaunch = 10, -- the rock breaks off
	},
	HomingShard = { -- 3: a bloodied glass shard; Crazy Diamond restores it, so it flies back to the blood (the nearest enemy)
		Cooldown = 8, Windup = 0.25,
		LockRange = 90, Cone = 120, -- picks the nearest enemy in front this close
		Speed = 75, Turn = 7, -- studs/s, how hard it steers
		Life = 2.2, HitRadius = 3,
		Damage = 8, Stun = 0.6, Knockback = 10,
	},
	Ultimate = { -- "WHAT DID YOU SAY ABOUT MY HAIR?!": he snaps. Hits harder, moves faster, rush and fusion ready at once
		Windup = 0.9,
		Duration = 10, BotDuration = 7,
		DamageMultiplier = 1.3,
		SpeedMultiplier = 1.2,
		ShoutRadius = 14, ShoutDamage = 6, ShoutKnockback = 45, -- the outburst blows people back
		ResetCooldowns = { "DoraRush", "RockFusion" },
	},
	CorpseDora = { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }, -- corpse move DORA BARRAGE: a 360 rush
}

---------------------------------------------------------------------------
-- YOSHIKAGE KIRA (Part 4): KILLER QUEEN (a visitor from another world).
-- Anything Killer Queen touches becomes a bomb.
---------------------------------------------------------------------------
TuskConfig.Kira = {
	M1 = { -- KILLER QUEEN COMBO: Killer Queen strikes with him; the 4th is a chop that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.0, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.0, Stun = 0.55, Knockback = 40, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	FirstBomb = { -- 1: touch the nearest enemy in front: they're a bomb. Press 1 again to detonate (click)
		Windup = 0.2, Range = 8, Cone = 80,
		TouchDamage = 3, TouchStun = 0.3,
		PrimeTime = 8, -- seconds to press it again before the bomb fizzles
		Damage = 15, Knockback = 50, Launch = 14, Stun = 0.8, -- the bomb going off
		SplashRadius = 7, SplashDamage = 5, -- anyone standing next to them
		Cooldown = 12, -- after it goes off
		MissCooldown = 2, FizzleCooldown = 5,
	},
	SheerHeartAttack = { -- 2: a little tank that rolls out after the nearest enemy and explodes ("LOOK HERE!")
		Cooldown = 16, Windup = 0.3,
		Speed = 24, SeekRange = 70, Life = 8,
		HitRadius = 3.5, ExplodeRadius = 9,
		Damage = 12, Knockback = 40, Launch = 12, Stun = 0.7,
	},
	StrayCat = { -- 3: three air bubbles (Stray Cat's air bombs) drift out in a fan; they burst on whoever they touch
		Cooldown = 9, Windup = 0.25,
		Count = 3, Spread = 14, Speed = 18, Life = 3,
		HitRadius = 3, ExplodeRadius = 6,
		Damage = 7, Knockback = 25, Stun = 0.5,
	},
	Ultimate = { -- BITES THE DUST: everyone near is marked; they blow up; then time rewinds for Kira (his health and where he stood)
		Windup = 0.8,
		Range = 45, Delay = 3,
		Damage = 18, Knockback = 30, Launch = 10, Stun = 1.0,
		RewindHealth = true, RewindPosition = true,
	},
	CorpseBlast = { Radius = 15, Damage = 10, Stun = 0.7, Knockback = 40 }, -- corpse move CONTACT DETONATION: an explosion round him
}

---------------------------------------------------------------------------
-- KARS (Part 2, Act 41): a Pillar Man. No Stand: blades of light from his
-- arms. The RED STONE OF AJA (hidden in Fort Dust) makes him the ULTIMATE
-- LIFEFORM (Act 42) until he goes down.
---------------------------------------------------------------------------
TuskConfig.Kars = {
	M1 = { -- LIGHT MODE COMBO: blades of light from his forearms; the 4th is a rising slash
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.06,
		HitboxSize = Vector3.new(6, 5, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 30, Launch = 22, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	BladeDash = { -- 1: he's through them in a flash of light: everyone on the line is cut
		Cooldown = 9, Windup = 0.18, Distance = 26, Width = 5,
		Damage = 11, Stun = 0.8, Knockback = 14,
	},
	Absorb = { -- 2: grab the nearest enemy; his flesh absorbs theirs (held, hurt, he heals)
		Cooldown = 13, MissCooldown = 3, Windup = 0.2, Range = 8, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.9,
		EndKnockback = 32, EndStun = 0.6,
	},
	Ambush = { -- 3: he melts into the ground and bursts up behind the nearest enemy with an uppercut
		Cooldown = 12, MissCooldown = 3, Windup = 0.45, Range = 40, Cone = 80, Behind = 3,
		Damage = 10, Stun = 0.9, Launch = 26, Knockback = 8,
	},
	Ultimate = { -- SHINING BLADE STORM: a whirlwind of light blades round him, then a burst
		Windup = 2.2, -- (a short cutscene; he's untouchable)
		Radius = 13, Time = 3, Tick = 0.25, TickDamage = 2.5, Pull = 6,
		BurstDamage = 14, BurstStun = 1.1, BurstKnockback = 46, BurstLaunch = 18,
	},
	Stone = { -- THE RED STONE OF AJA: hidden in Fort Dust; Kars takes it to become the Ultimate Lifeform
		-- (Made easier 2026-11-29: was a 6 s hold broken by any hit, 2 guardians with 260 HP, back every 4 min.)
		FirstSpawn = 10, Respawn = 150, CutsceneTime = 8,
		Channel = 3, -- seconds Kars must hold it (staying close) to take it
		ChannelRange = 14,
		ChannelSlow = 0.6, -- his walk speed while holding it (x)
		BreakDamage = 8, -- only a hit this big breaks the hold...
		BreakByNPCs = false, -- ...and only from a player (guardians and NPCs can't break it)
		RetryDelay = 2, -- after the hold breaks
		Guardians = 1, GuardianHealth = 150, -- Hamon guardians that attack Kars players near the stone
		GuardianLeash = 45,
		Bounty = 300, -- the bounty board's contract on the stone (paid to the Kars who takes it)
		UltimateBounty = 300, -- the Ultimate Lifeform is worth this much more on the bounty board
	},
}

TuskConfig.UltimateKars = {
	Passive = { Regen = 2, Speed = 1.15 }, -- health per second, and always a little faster
	M1 = { -- ULTIMATE COMBO: heavier blows
		Interval = 0.23, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.05,
		HitboxSize = Vector3.new(6.5, 5.5, 8), HitboxForward = 4.2, MaxTargets = 4,
		Hits = {
			{ Damage = 4.4, Stun = 0.45, Knockback = 4 },
			{ Damage = 4.4, Stun = 0.45, Knockback = 4 },
			{ Damage = 5, Stun = 0.5, Knockback = 6 },
			{ Damage = 9, Stun = 0.65, Knockback = 44, Launch = 22, ShockwaveRadius = 8, AoeRadius = 7.5 },
		},
	},
	Hamon = { -- 1: HAMON OF THE ULTIMATE: a cone of golden Hamon lightning
		Cooldown = 10, Windup = 0.35, Range = 28, Cone = 55,
		Damage = 16, Stun = 1.0, Knockback = 24, Launch = 8,
	},
	Feathers = { -- 2: FEATHER BLADES: a fan of razor feathers from his wings
		Cooldown = 9, Windup = 0.25, Count = 9, Spread = 6, Range = 46, Width = 2.2,
		Damage = 4, MaxPerTarget = 3, Stun = 0.35, Knockback = 6,
	},
	Spikes = { -- 3: FLESH SPIKES: bone spikes burst from the ground in a line
		Cooldown = 11, Windup = 0.3, Gap = 0.08, Distances = { 5, 10, 15, 20, 25, 30, 35 }, Radius = 4.5,
		Damage = 6, Stun = 0.6, Launch = 20, Knockback = 6,
	},
	Ultimate = { -- RED STONE BEAM: the Stone of Aja focuses the sun into a beam
		Windup = 2.8, -- (the cutscene plays in this; he's untouchable)
		Length = 95, Width = 6,
		Damage = 30, Stun = 1.4, Knockback = 40, Launch = 12,
	},
}

---------------------------------------------------------------------------
-- KILLER QUEEN: BITES THE DUST (Kira, Act 40, from the Requiem Arrow).
-- M1 and abilities 1 and 3 are Kira's (TuskConfig.Kira).
---------------------------------------------------------------------------
TuskConfig.BitesTheDust = {
	Plant = { -- 2: a tiny Killer Queen in the nearest enemy's eye; it goes off if THEY hit Kira
		Cooldown = 14, MissCooldown = 3, Windup = 0.2,
		Range = 35, Cone = 70,
		Time = 10, -- seconds it stays in them; then it goes off on its own (smaller)
		TriggerDamage = 18, TriggerStun = 1.2, -- when they hit Kira (and what they did to him is undone)
		ExpireDamage = 8, ExpireStun = 0.5,
		Knockback = 30, Launch = 12,
	},
	Ultimate = { -- ANOTHER ONE BITES THE DUST: a 5 s loop; then time rewinds for everyone but Kira and his hits land again
		Windup = 3.0, -- (the cutscene plays in this; he's untouchable)
		Range = 60, LoopTime = 5,
		MaxRepeat = 40, -- the most damage fate repeats on one target
		RepeatStun = 1.0, RepeatKnockback = 20, RepeatLaunch = 10,
	},
}

---------------------------------------------------------------------------
-- OKUYASU NIJIMURA (Part 4): THE HAND (a visitor from another world). Its
-- right palm ERASES whatever it swipes through, space included ("GAOON").
---------------------------------------------------------------------------
TuskConfig.Okuyasu = {
	M1 = { -- HAND COMBO: The Hand swings with him; the 4th is a heavy backhand that launches
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.9, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.9, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.3, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.8, Stun = 0.6, Knockback = 44, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Erase = { -- 1: SPACE ERASE: a swipe of the right palm erases everything in front ("GAOON"); can't be blocked
		Cooldown = 10, Windup = 0.35,
		HitboxSize = Vector3.new(8, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Damage = 13, Stun = 0.7, Knockback = 6,
	},
	ErasePull = { -- 2: erase the space between him and someone far off: they're yanked right up to him
		Cooldown = 11, MissCooldown = 3, Windup = 0.3,
		Range = 40, Cone = 50,
		Damage = 4, Stun = 0.9, -- landing in front of him, dazed
		PullTo = 4, -- studs in front of him
	},
	EraseDash = { -- 3: erase the space in front of himself: he's suddenly further along
		Cooldown = 7, Windup = 0.12,
		Distance = 26, IFrames = 0.3,
	},
	Ultimate = { -- ZA HANDO: GREAT ERASURE: The Hand swipes again and again, pulling everyone in front in, then one huge erase
		Windup = 0.6,
		Swipes = 6, Gap = 0.24,
		HitboxSize = Vector3.new(14, 7, 14), HitboxForward = 6, MaxTargets = 6,
		Damage = 4, Stun = 0.5, Pull = 0.6, -- each swipe drags them this fraction of the way to him
		FinalDamage = 18, FinalKnockback = 60, FinalLaunch = 16,
	},
	CorpsePull = { Radius = 26, Damage = 6, Stun = 0.8 }, -- corpse move SPACE PULL: everyone near is yanked in
}

---------------------------------------------------------------------------
-- ROHAN KISHIBE (Part 4): HEAVEN'S DOOR (a visitor from another world).
-- Turns people into BOOKS and writes commands in them.
---------------------------------------------------------------------------
TuskConfig.Rohan = {
	M1 = { -- PEN & PAGE COMBO: ink flicks and Heaven's Door's swipes; the 4th is a page-slash that launches
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.9, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.0, Stun = 0.55, Knockback = 40, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	OpenBook = { -- 1: HEAVEN'S DOOR: the nearest enemy in front is turned into a BOOK (stuck, pages out) and left readable
		Cooldown = 10, MissCooldown = 3, Windup = 0.3,
		Range = 12, Cone = 80,
		Damage = 6, BookTime = 1.8, -- stuck as a book
		ReadableTime = 7, -- how long after that he can write in them (moves 2 and 3)
	},
	CantAttack = { -- 2: WRITE "YOU CAN'T ATTACK KISHIBE ROHAN" in a book: their hits on him do nothing
		Cooldown = 12, Range = 40,
		Time = 7,
		SilenceTime = 2, -- and their abilities are blank for a moment
	},
	FlyBack = { -- 3: WRITE "FLY BACKWARDS AT 70 KM/H" in a book (or straight into someone in front)
		Cooldown = 9, Range = 40, TouchRange = 8, Windup = 0.2,
		Damage = 9, Knockback = 110, Launch = 22, Stun = 0.9,
	},
	Ultimate = { -- HEAVEN'S DOOR: EVERYONE IS A BOOK: everyone near becomes a book; then "YOU CAN'T ATTACK KISHIBE ROHAN" in all of them
		Windup = 0.8,
		Radius = 30,
		Damage = 10, BookTime = 3,
		CantAttackTime = 6,
	},
	CorpseBook = { Radius = 18, Damage = 7, Stun = 1.2 }, -- corpse move OPEN BOOK: everyone round him flaps open for a moment
}

---------------------------------------------------------------------------
-- GIORNO GIOVANNA (Part 5): GOLD EXPERIENCE (a visitor from another world).
-- Gives life to whatever it touches. The Requiem Arrow turns it into GOLD
-- EXPERIENCE REQUIEM (TuskConfig.GER) until he goes down.
---------------------------------------------------------------------------
TuskConfig.Giorno = {
	M1 = { -- MUDA COMBO: Gold Experience punches with him; the 4th is a heavy straight that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.0, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 40, Launch = 16, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	MudaRush = { -- 1: MUDA MUDA RUSH: a storm of punches in front of him, dragging them along
		Cooldown = 11, Windup = 0.15,
		Duration = 1.4, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6, WalkMultiplier = 0.55,
		FinalDamage = 9, FinalStun = 0.6, FinalKnockback = 60, FinalLaunch = 18,
	},
	Tree = { -- 2: LIFE GIVER: TREE: roots race to the nearest enemy in front and a tree bursts up under them
		Cooldown = 10, Windup = 0.3,
		Range = 34, Cone = 70, MissDistance = 16,
		Travel = 0.45, -- the roots' race along the ground
		Radius = 6, Damage = 11, Stun = 1.0, Launch = 46,
		TreeLife = 5, -- how long the tree stands (just for show)
	},
	Overload = { -- 3: SENSE OVERLOAD: too much life: their mind races, their body crawls; the pain comes late
		Cooldown = 13, MissCooldown = 3, Windup = 0.2,
		Range = 9, Cone = 75,
		Damage = 4, Stun = 0.4,
		Time = 3, SlowMultiplier = 0.25, -- how slow they move meanwhile
		LateDamage = 15, LateStun = 0.9, -- all at once, when it ends
	},
	Ultimate = { -- LIFE BURST: a jungle bursts up round him; vines hold them, snakes bite, he heals, the trees throw them
		Windup = 0.8, Radius = 28,
		GrabDamage = 4, HoldTime = 2.4, Tick = 0.4, BiteDamage = 2.5,
		Heal = 30,
		FinalDamage = 14, FinalStun = 0.8, FinalKnockback = 50, FinalLaunch = 40,
	},
	CorpseBloom = { Radius = 18, Damage = 8, Stun = 1.0, Heal = 12 }, -- corpse move LIFE BLOOM: flowers and vines burst up round him
}

---------------------------------------------------------------------------
-- GOLD EXPERIENCE REQUIEM (Giorno, Act 31): what the Requiem Arrow makes of
-- Gold Experience. Lasts until Giorno goes down. RETURN TO ZERO.
---------------------------------------------------------------------------
TuskConfig.GER = {
	M1 = { -- REQUIEM MUDA COMBO: heavier, longer-reaching blows
		Interval = 0.3, ResetAfter = 1.2, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(6.5, 6, 8), HitboxForward = 4.3, MaxTargets = 4,
		Hits = {
			{ Damage = 4.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 4.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 5.4, Stun = 0.55, Knockback = 7 },
			{ Damage = 10, Stun = 0.7, Knockback = 55, Launch = 18, ShockwaveRadius = 9, AoeRadius = 8 },
		},
	},
	Rush = { -- 1: MUDA RUSH: REQUIEM: a bigger storm of punches; the last MUDA! blasts them away
		Cooldown = 10, Windup = 0.12,
		Duration = 1.6, Tick = 0.08,
		Damage = 1.1, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(7, 6.5, 8), HitboxForward = 4.4, MaxTargets = 5,
		Drag = 7, WalkMultiplier = 0.6,
		FinalDamage = 12, FinalStun = 0.7, FinalKnockback = 80, FinalLaunch = 22,
		ShockwaveRadius = 9, ShockwaveDamage = 5,
	},
	Zero = { -- 2: RETURN TO ZERO: for a moment any attack on him never happens; the attacker goes back to where they started
		Cooldown = 14, Window = 1.3, WhiffLag = 0.35,
		SendBack = 22, -- studs they're thrown back
		Damage = 10, Stun = 1.6,
		SilenceTime = 3, -- and their abilities are blank this long
	},
	ZeroPunch = { -- 3: ZERO PUNCH: suddenly in front of them; an unblockable punch that cancels what they were doing
		Cooldown = 9, Windup = 0.12,
		Range = 22, Cone = 60,
		HitboxSize = Vector3.new(6, 6, 6), HitboxForward = 3.2, MaxTargets = 3,
		Damage = 12, Stun = 0.9, Knockback = 36, Launch = 10,
		SilenceTime = 2.5,
	},
	Ultimate = { -- INFINITE DEATH: the nearest enemy in range dies over and over and never arrives at the truth
		Windup = 0.6, Range = 60,
		Duration = 4.6, Deaths = 5, Scatter = 14,
		FirstDamage = 4, DeathDamage = 6, FinalDamage = 18, FinalStun = 1.4, FinalKnockback = 40, FinalLaunch = 30,
	},
}

---------------------------------------------------------------------------
-- DIAVOLO (Part 5): KING CRIMSON (a visitor from another world). Erases
-- time; its forehead face, Epitaph, sees the future.
---------------------------------------------------------------------------
TuskConfig.Diavolo = {
	M1 = { -- KING CRIMSON COMBO: heavy chops and punches; the 4th is a hammering blow that launches
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.5, Stun = 0.5, Knockback = 6 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 46, Launch = 16, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Epitaph = { -- 1: EPITAPH: for a moment, the next attack on him never lands: he's behind them and King Crimson chops
		Cooldown = 12, Window = 1.6,
		Damage = 11, Stun = 1.2, Knockback = 30,
	},
	Erase = { -- 2: TIME ERASE: untouchable and faster (but he can't hit anything); then ONLY THE RESULT REMAINS
		Cooldown = 18, Time = 3,
		SpeedMultiplier = 1.45,
		ResultTime = 1.5, ResultDamage = 1.5, -- after it: his hits land 50% harder and can't be blocked
		SeenRadius = 60, -- (how far away other players see time skip)
	},
	HeartPunch = { -- 3: HEART PUNCH: King Crimson's fist straight through the nearest enemy in front; they bleed
		Cooldown = 12, MissCooldown = 3, Windup = 0.3,
		Range = 9, Cone = 70,
		Damage = 16, Stun = 1.2, Knockback = 34, Launch = 6,
		BleedTicks = 4, BleedEvery = 0.6, BleedDamage = 2,
	},
	Ultimate = { -- ONLY THE RESULT REMAINS: time erased; behind each enemy near him in turn; every blow lands at once
		Windup = 2.8, Radius = 40, MaxTargets = 4, Gap = 0.35, -- (Windup: the cutscene; everyone caught is held while it plays)
		Damage = 18, Stun = 1.3, Knockback = 40, Launch = 18,
	},
	CorpseSkip = { Distance = 26, Damage = 9, Stun = 0.8, Radius = 5 }, -- corpse move TIME SKIP: he's suddenly 26 studs ahead; everyone he passed is hit
}

---------------------------------------------------------------------------
-- JOLYNE CUJOH (Part 6): STONE FREE. Unravels her body into string: it
-- stretches, binds, catches and comes back together.
---------------------------------------------------------------------------
TuskConfig.Jolyne = {
	M1 = { -- STONE FREE COMBO: ORA punches; the 4th is a string lash that reaches further and launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5.5, 8), HitboxForward = 4.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 44, Launch = 14, ShockwaveRadius = 6, AoeRadius = 7 },
		},
	},
	Lasso = { -- 1: STRING LASSO: hooks the first enemy in line and yanks them in (then a punch); hits a wall: pulls HER there
		Cooldown = 9, MissCooldown = 3, ZipCooldown = 5, Windup = 0.2,
		Range = 38, Width = 4,
		Damage = 4, Stun = 1.0,
		PullTime = 0.4, StopDistance = 4,
		PunchDamage = 8, PunchStun = 0.7, PunchKnockback = 22,
		MinZip = 8, ZipTime = 0.35,
	},
	Web = { -- 2: STRING WEB: a web on the ground in front; anyone in it is stopped once, then slowed and cut
		Cooldown = 15, Windup = 0.3,
		Forward = 9, Radius = 9, Time = 5, TickEvery = 0.5,
		CatchDamage = 6, CatchStun = 1.2, TickDamage = 1.2, Slow = 0.45,
	},
	Unravel = { -- 3: UNRAVEL: string-form dash; untouchable; everyone passed through is bound and hurt
		Cooldown = 10, Distance = 26, Time = 0.35, ExtraIFrames = 0.15,
		Width = 5, Damage = 9, Stun = 1.3, Knockback = 6,
	},
	Ultimate = { -- ORA ORA STRING RUSH: bind the nearest enemy in front, reel them in, a rush of punches, a final ORA
		Windup = 0.5, Range = 40, Cone = 120,
		BindDamage = 4, PullTime = 0.45, StopDistance = 3.5,
		Hits = 12, HitEvery = 0.11, HitDamage = 2.2,
		FinalDamage = 16, FinalStun = 1.2, FinalKnockback = 60, FinalLaunch = 24,
	},
	CorpseCage = { Radius = 16, Damage = 8, Stun = 1.4 }, -- corpse move STRING CAGE: a cage of string round her binds everyone near
}

---------------------------------------------------------------------------
-- WEATHER REPORT (Part 6): the Stand WEATHER REPORT. Controls the weather
-- round him. Lightning is stronger while it rains.
---------------------------------------------------------------------------
TuskConfig.WeatherReport = {
	M1 = { -- WEATHER REPORT COMBO: punches on gusts of wind; the 4th is a GUST that blasts them away
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 7 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 58, Launch = 12, ShockwaveRadius = 7, AoeRadius = 7.5 },
		},
	},
	Lightning = { -- 1: LIGHTNING: a bolt from a thundercloud onto the nearest enemy in front; in the rain x1.5 and it jumps
		Cooldown = 10, MissCooldown = 3, Windup = 0.45,
		Range = 45, Cone = 80,
		Damage = 12, Stun = 1.0, Knockback = 10,
		RainMultiplier = 1.5, ChainRange = 14, ChainDamage = 9,
	},
	CloudSuit = { -- 2: CLOUD SUIT: every hit on him does only this much for a few seconds
		Cooldown = 16, Time = 5, Resist = 0.55,
	},
	Cyclone = { -- 3: CYCLONE: a whirlwind tears forward along the ground; anyone it reaches is lifted and thrown
		Cooldown = 11, Windup = 0.25,
		Distance = 32, Time = 1.1, Radius = 5.5,
		Damage = 9, Stun = 0.9, Knockback = 26, Launch = 30,
	},
	Ultimate = { -- HEAVY WEATHER: a rainbow; everyone near who sees it turns slowly into a snail (slowed and hurting); the rain comes
		Windup = 1.0, Radius = 55,
		Damage = 6, Stun = 0.8,
		Time = 6, Slow = 0.35, TickEvery = 0.5, TickDamage = 2,
		RainTime = 25,
	},
	CorpseStorm = { Radius = 20, Damage = 9, Stun = 1.0 }, -- corpse move THUNDERSTORM: lightning strikes everyone within 20 studs
}

---------------------------------------------------------------------------
-- ENRICO PUCCI (Part 6): WHITESNAKE. Pulls discs out of people: their
-- Stand (no abilities), their memories; pushes in discs of commands.
---------------------------------------------------------------------------
TuskConfig.Pucci = {
	M1 = { -- WHITESNAKE COMBO: chops and punches; the 4th is a heavy blow that launches
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 46, Launch = 15, ShockwaveRadius = 6.5, AoeRadius = 6.5 },
		},
	},
	StandDisc = { -- 1: STAND DISC: their Stand disc pulled out: hit, and no abilities / ultimate for Silence seconds
		Cooldown = 16, MissCooldown = 3, Windup = 0.3,
		Range = 10, Cone = 70,
		Damage = 8, Stun = 0.8, Knockback = 12, Silence = 4,
	},
	Fog = { -- 2: MELTING FOG: a hallucination round him; everyone in it is slowed and hurt, their view clouded
		Cooldown = 18, Radius = 16, Time = 5, TickEvery = 0.5,
		TickDamage = 1.5, Slow = 0.6,
	},
	Command = { -- 3: COMMAND DISC: "STOP." pushed into the nearest enemy in front: frozen
		Cooldown = 12, MissCooldown = 3, Windup = 0.25,
		Range = 14, Cone = 70,
		Damage = 7, Stun = 1.8,
	},
	Ultimate = { -- DISC EXTRACTION: both discs taken from the nearest enemy in front: a huge hit, long silence, slowed
		Windup = 0.8, Range = 16, Cone = 90,
		Damage = 22, Stun = 1.2, Knockback = 30, Launch = 10,
		Silence = 8, Slow = 0.55,
	},
	CorpseDream = { Radius = 18, Damage = 6, Stun = 1.2 }, -- corpse move MELTING DREAM: everyone near melts for a moment (stunned)
}

---------------------------------------------------------------------------
-- THE GREEN BABY: every Every seconds it turns up somewhere on the map.
-- Only a player playing PUCCI (Whitesnake) sees it highlighted green and
-- can take it (hold E): a cutscene, then Whitesnake becomes C-MOON (Act 37)
-- until he goes down. One left alone vanishes when the next one turns up.
---------------------------------------------------------------------------
TuskConfig.GreenBaby = {
	Enabled = true,
	Every = 420, -- 7 minutes
	FirstAfter = 90, -- the first one, this long after the server starts
	StudioFirstAfter = 20,
	Radius = 340, -- how far from the map's middle it can turn up
	MaxHeight = 10, -- never up on the mountains
	TakeTime = 1.2, -- hold E this long
	CutsceneTime = 10, -- he's untouchable this long while it plays; then he's C-Moon
}

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN (HeavenService): while Pucci is C-Moon, a gravity point
-- is chosen for him far out on the map (only he sees it). There he says the
-- fourteen words, standing still; a hit, stepping off or stopping being
-- C-Moon breaks them. Then a cutscene, and C-Moon becomes MADE IN HEAVEN.
---------------------------------------------------------------------------
TuskConfig.Heaven = {
	Enabled = true,
	UseLaunchSite = true, -- the point is the rocket pad at the Launch Site (Cape Canaveral) when the map has it
	MinRadius = 180, MaxRadius = 340, -- otherwise: how far from the map's middle the point is
	MaxHeight = 12,
	PointRadius = 9, -- stay this close while you say the words
	WordEvery = 0.85, -- 14 words: about 12 s
	RetryDelay = 4, -- after the words break
	CutsceneTime = 7.5, -- he's untouchable this long; then he's Made in Heaven
}

---------------------------------------------------------------------------
-- MADE IN HEAVEN (Pucci, Act 38): time accelerates. Back to Whitesnake when
-- he goes down.
---------------------------------------------------------------------------
TuskConfig.MadeInHeaven = {
	Passive = { Speed = 1.3 }, -- always this much faster
	M1 = { -- MADE IN HEAVEN COMBO: a blur of quick strikes
		Interval = 0.2, ResetAfter = 1.0, EndLag = 0.7, Windup = 0.05,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 50, Launch = 16, ShockwaveRadius = 7, AoeRadius = 7 },
		},
	},
	Blitz = { -- 1: SPEED BLITZ: he streaks far ahead in an instant; everyone on the line is hit
		Cooldown = 7, Distance = 45, Width = 5,
		Damage = 10, Stun = 0.9, Knockback = 20, Launch = 10,
	},
	Knives = { -- 2: ACCELERATED KNIVES: a fan of knives that speed up, all into the nearest enemy in front
		Cooldown = 10, MissCooldown = 2, Windup = 0.2,
		Range = 55, Cone = 70,
		Count = 8, Every = 0.06, Damage = 2.5, Stun = 0.3, FinalKnockback = 20,
	},
	Accel = { -- 3: TIME ACCELERATION: much faster for a while; the combo comes twice as quick
		Cooldown = 18, Time = 6, Speed = 1.6, ComboSpeed = 0.5,
	},
	Ultimate = { -- UNIVERSE RESET: time races to the end of the universe, then everyone near is struck at the reset
		Windup = 3.8, Radius = 60,
		Damage = 30, Stun = 1.5, Knockback = 70, Launch = 30,
	},
}

---------------------------------------------------------------------------
-- C-MOON (Pucci, Act 37): Whitesnake after the Green Baby. He becomes the
-- centre of gravity. Back to Whitesnake when he goes down.
---------------------------------------------------------------------------
TuskConfig.CMoon = {
	M1 = { -- C-MOON COMBO: strikes from wherever C-Moon is (even far away while you steer it)
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Reach = 6, Size = Vector3.new(6, 6, 7),
		Hits = {
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.6, Stun = 0.5, Knockback = 6 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 10, Launch = 0 },
		},
		-- The finisher turns their gravity over: they fall UP for Time, then
		-- it snaps back and slams them down.
		Invert = { Time = 0.7, RiseSpeed = 26, SlamSpeed = 110, SlamDamage = 7, SlamStun = 0.9 },
	},
	Gravity = { -- 1: GRAVITY FLIP: a menu (UP / DOWN / LEFT / RIGHT); a zone where gravity points that way, and yours flips too
		Cooldown = 14, Time = 4.5, TickEvery = 0.1,
		Forward = 14, Radius = 13, Height = 40,
		UpSpeed = 12, DownSpeed = 60, SideSpeed = 26, PinnedSpeed = 0.3,
		EnterDamage = 4, EnterStun = 0.4,
		TickDamage = 0.8, TickDamageEvery = 0.5,
		CrashDamage = 9, CrashStun = 0.9, -- when gravity snaps back
		-- YOUR gravity flips the same way (walk on walls, the screen turns):
		SelfTime = 10, SelfMaxFall = 70, SurfaceRange = 150, SelfNoSurfaceTime = 2.5,
	},
	Inversion = { -- 2: SURFACE INVERSION: the nearest enemy (to C-Moon) turned inside out
		Cooldown = 13, MissCooldown = 3, Windup = 0.3,
		Range = 10, Cone = 90,
		Damage = 14, Stun = 1.0, Knockback = 10,
		Slow = 0.6, SlowTime = 3,
		BleedTicks = 3, BleedEvery = 0.7, BleedDamage = 2,
		FlipTime = 3, -- their screen turns upside down this long (they're "inside out")
		DisorientedBonus = 1.4, -- x damage on someone caught in a gravity zone or already inverted
	},
	Repel = { -- 3: CENTER OF GRAVITY: everything near falls TOWARD C-Moon, then it turns and they're flung out
		Cooldown = 11, Radius = 18,
		PullRadius = 26, PullTime = 0.7, PullSpeed = 40, PullDamage = 2,
		Damage = 9, Stun = 0.7, Knockback = 60, Launch = 18,
		PulledBonus = 1.25, -- x damage on the fling for anyone it pulled in
	},
	Pilot = { -- R: REMOTE CONTROL: steer C-Moon at any distance (no range limit)
		Speed = 36, Cooldown = 3,
		HitBreaks = true, -- getting hit while steering snaps it back
	},
	Ultimate = { -- NEW MOON: everyone near C-Moon falls into the sky, then is slammed back down
		Windup = 1.8, Radius = 40,
		LiftDamage = 6, Rise = 1.8, RiseSpeed = 22,
		SlamSpeed = 120, SlamDamage = 22, SlamStun = 1.2,
		CraterRadius = 10, CraterDamage = 6, -- each landing knocks down anyone round it
	},
}

---------------------------------------------------------------------------
-- D4C -LOVE TRAIN- (Funny Valentine, Act 33): what D4C becomes while he
-- holds the COMPLETE Saint's Corpse. Back to D4C the moment he doesn't.
---------------------------------------------------------------------------
TuskConfig.LoveTrain = {
	Passive = { -- THE GAP OF LIGHT: he only takes part of every hit; the rest lands on the nearest other enemy
		Keep = 0.45, -- the share of each hit that reaches him
		Share = 0.8, -- how much of the rest lands on someone else
		Range = 80, -- how far away that someone can be
	},
	M1 = { -- LOVE TRAIN COMBO: D4C's chops with light behind them; the 4th is a blow of light that launches
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 4,
		Hits = {
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.8, Stun = 0.5, Knockback = 6 },
			{ Damage = 9, Stun = 0.65, Knockback = 50, Launch = 18, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	Rail = { -- 1: LIGHT RAIL: glide forward inside the wall of light (untouchable); everyone passed through is struck
		Cooldown = 9, Distance = 34, Time = 0.45,
		Width = 5, Damage = 10, Stun = 0.9, Knockback = 24, Launch = 12,
	},
	Transfer = { -- 2: MISFORTUNE TRANSFER: everything he was hit for lately lands on the nearest enemy in front; he heals
		Cooldown = 15, Windup = 0.35, Range = 45, Cone = 80,
		Window = 8, -- seconds of damage it remembers
		MinDamage = 8, MaxDamage = 45,
		Stun = 1.4, Knockback = 30,
		HealShare = 0.5, -- he gets back this much of it
	},
	Hop = { -- 3: DIMENSION HOP: LOVE TRAIN: gone into the next world (untouchable), out right behind the nearest enemy; D4C strikes three times
		Cooldown = 11, Range = 45, Cone = 80,
		Wrap = 0.35, -- the light wraps him; he's gone this long
		Hits = 3, Gap = 0.2,
		Damage = 6, Stun = 0.5,
		LastDamage = 9, LastStun = 0.9, LastKnockback = 40, LastLaunch = 14,
	},
	Marks = { -- MISFORTUNE: whoever Love Train strikes is marked
		Time = 8,
		DamageTaken = 1.15, -- marked enemies take this much more from everyone
		SeekRange = 150, -- the shed misfortune seeks out marked enemies this far away first (and the ultimate's end strikes them)
		TransferBonus = 1.5, -- Misfortune Transfer on a marked enemy
	},
	Spears = { -- the ultimate opens with these: five spears of light fan out; each strikes the first enemy in its path
		Cooldown = 10, Windup = 0.3,
		Count = 5, Spread = 50, Range = 45, Width = 2.5,
		Damage = 9, Stun = 0.8, Knockback = 20,
	},
	Ultimate = { -- LOVE TRAIN: THE CHOSEN ONE: nothing reaches him at all; light pulses misfortune into everyone near; a burst at the end
		Windup = 0.7, Duration = 7,
		SpeedMultiplier = 1.25,
		PulseEvery = 1, PulseRadius = 22, PulseDamage = 5, PulseStun = 0.5,
		BurstRadius = 22, BurstDamage = 16, BurstStun = 1, BurstKnockback = 50,
		MarkedDamage = 12, MarkedStun = 1.2, -- at the end, every marked enemy within Marks.SeekRange
	},
}

---------------------------------------------------------------------------
-- DIO: THE WORLD (a visitor from another world: Part 3). Not Diego's The
-- World: a vampire with a golden Stand, knives, and a ROAD ROLLER.
---------------------------------------------------------------------------
TuskConfig.Dio = {
	M1 = { -- MUDA COMBO: The World punches with him; the 4th is a heavy hook that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 38, Launch = 18, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	VampireDrain = { -- 1: grab the nearest enemy in front and drink their blood: they're held and hurt, he heals
		Cooldown = 12, MissCooldown = 3, Windup = 0.2,
		Range = 9, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.8,
		EndKnockback = 30, EndStun = 0.6,
	},
	StingyEyes = { -- 2: SPACE RIPPER STINGY EYES: two thin beams of fluid from his eyes, long and fast
		Cooldown = 9, Windup = 0.35,
		Length = 70, Width = 2.5,
		Damage = 10, Stun = 0.6, Knockback = 6,
	},
	Knives = { -- 3: a fan of knives; thrown in stopped time they hang in the air until it moves again
		Cooldown = 7, Windup = 0.15,
		Count = 5, Spread = 7, -- degrees between knives
		StoppedCount = 10, StoppedSpread = 9, StoppedCooldown = 2, -- in his own stopped time: a wall of knives, quick
		Speed = 150, Radius = 0.7, Range = 110,
		Damage = 4, Stun = 0.35, Knockback = 5,
	},
	Ultimate = { -- ZA WARUDO: time stops round him... and a ROAD ROLLER comes down
		Windup = 2.8, -- (the time-stop cutscene plays in this; he's untouchable)
		Duration = 5, BotDuration = 3.5,
		Range = 55,
		SpeedMultiplier = 1.2,
		ResetCooldowns = { "Knives", "StingyEyes" },
		RollerAt = 1.3, -- seconds before time moves again: ROAD ROLLER DA!
		RollerRange = 40, -- on the nearest frozen enemy this close (else wherever he's facing)
		RollerRadius = 9, RollerDamage = 22, RollerStun = 1.2, RollerKnockback = 30,
	},
	CorpseDrain = { Radius = 18, Damage = 7, Stun = 0.6, HealPerDamage = 0.6 }, -- corpse move WRYYY: drains everyone round him
}

---------------------------------------------------------------------------
-- THE WORLD OVER HEAVEN (DIO, Act 39): DIO who reached Heaven through the
-- Saint's Corpse. He OVERWRITES REALITY. Back to The World when he goes down.
---------------------------------------------------------------------------
TuskConfig.OverHeaven = {
	Enabled = true,
	Diary = { -- DIO'S DIARY: hidden in DIO's Mansion; DIO reads it to reach Heaven
		FirstSpawn = 15, -- seconds after the server starts
		Respawn = 240, -- seconds after it's read, it turns up again somewhere else
	},
	CutsceneTime = 8, -- he's untouchable this long; then he's The World Over Heaven
	M1 = { -- OVER HEAVEN COMBO: heavier blows; the 4th crackles with holy light
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.6, Stun = 0.45, Knockback = 5 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 40, Launch = 20, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	OverwritePunch = { -- 1: he's in front of them at once; the punch OVERWRITES them (no abilities for a while)
		Cooldown = 11, MissCooldown = 4, Windup = 0.28,
		Range = 30, Cone = 70, Reach = 9, MissStep = 10,
		Damage = 13, Stun = 1.0, Knockback = 28, Launch = 8,
		Silence = 3, -- seconds they can't use abilities
	},
	HeavenlyLightning = { -- 2: bolts of holy lightning walk out along his aim
		Cooldown = 10, Windup = 0.35, Gap = 0.16,
		Distances = { 8, 15, 22, 30 },
		Radius = 6, Damage = 7, LastDamage = 12,
		Stun = 0.6, Knockback = 8, Launch = 12,
	},
	RealityOverwrite = { -- 3: his wounds close, debuffs vanish, and he's behind the enemy in front
		Cooldown = 15, Heal = 15, IFrames = 0.5,
		Range = 40, Cone = 60, Behind = 3.5,
	},
	Ultimate = { -- OVER HEAVEN: a bigger, longer time stop; then every frozen enemy is OVERWRITTEN
		Windup = 3.2, -- (the cutscene plays in this; he's untouchable)
		Duration = 6, BotDuration = 4,
		Range = 70,
		SpeedMultiplier = 1.3,
		ResetCooldowns = { "OverwritePunch", "HeavenlyLightning" },
		OverwriteAt = 1.0, -- seconds before time moves again
		OverwriteDamage = 20, OverwriteStun = 1.3, OverwriteKnockback = 26, OverwriteSilence = 2.5,
	},
}

---------------------------------------------------------------------------
-- JOSEPH JOESTAR: HERMIT PURPLE (a visitor from another world: Part 3).
-- Thorny purple vines, Hamon through them, and running away.
---------------------------------------------------------------------------
TuskConfig.Joseph = {
	M1 = { -- HAMON COMBO: Hamon-charged punches; the 4th is a SUNLIGHT YELLOW OVERDRIVE
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 36, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	HermitGrab = { -- 1: vines shoot out, snag the first enemy in line, drag them to him, Hamon shock
		Cooldown = 9, MissCooldown = 3, Windup = 0.2,
		Range = 38, Width = 3.5,
		Damage = 6, Stun = 1.0, PullTime = 0.35, StopDistance = 3.5,
		ShockDamage = 4, -- the Hamon jolt when they arrive
	},
	HamonVines = { -- 2: a fan of vines in front; Hamon surges through them into everyone they touch
		Cooldown = 10, Windup = 0.3,
		Range = 22, Cone = 70,
		Damage = 9, Stun = 0.9, Knockback = 14,
	},
	Nigerundayo = { -- 3: "NIGERUNDAYO!": run away! a burst of speed and a moment you can't be hit
		Cooldown = 14, Time = 3.5, Speed = 1.7, IFrames = 0.5,
	},
	Ultimate = { -- HERMIT WEB OVERDRIVE: vines burst up and bind everyone near; Hamon pulses; then a blast
		Windup = 0.6, Radius = 24,
		BindTime = 2.4, Tick = 0.4, TickDamage = 2.5,
		BlastDamage = 15, BlastStun = 1.2, BlastKnockback = 40, BlastLaunch = 16,
	},
	CorpseHamon = { Radius = 16, Damage = 8, Stun = 1.0 }, -- corpse move HAMON BEAT: a ripple through the ground round him
}

---------------------------------------------------------------------------
-- JOSEPH JOESTAR (PART 2): young Joseph, no Stand, Hamon and tricks
-- (TuskActs/YoungJoseph). His ultimate: a plane you fly and crash.
---------------------------------------------------------------------------
TuskConfig.YoungJoseph = {
	M1 = { -- HAMON COMBO; the 4th is a SUNLIGHT YELLOW OVERDRIVE
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 38, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Clackers = { -- 1: Hamon clackers fly out and swing back; hit on the way out and back
		Cooldown = 7, Windup = 0.2, Range = 26, Speed = 70, Radius = 4.5,
		Damage = 6, Stun = 0.6, Knockback = 10,
	},
	NextLine = { -- 2: "YOUR NEXT LINE IS...!": the next attack in the window misses; he counters
		Cooldown = 12, Window = 1.6, CounterDelay = 0.15,
		Damage = 12, Stun = 1.4, Knockback = 26, UltGain = 10,
	},
	Nigerundayo = { -- 3: run! faster for a while, can't be hit for half a second
		Cooldown = 14, Time = 3.5, Speed = 1.7, IFrames = 0.5,
	},
	Ultimate = { -- I'M CRASHING THIS PLANE!: fly a plane (camera steers) and crash it into them
		Windup = 0.7, StartHeight = 6, Takeoff = 0.9,
		Speed = 75, DiveSpeed = 110, TurnRate = 2.6,
		FlyTime = 9, DiveLimit = 4, -- (out of fuel: it dives; then it crashes wherever it is)
		HitRadius = 7, Radius = 22, Damage = 40, DirectBonus = 20,
		Stun = 1.4, Knockback = 60, Launch = 30,
		EjectDistance = 8, EjectIFrames = 1.5, WreckTime = 6,
	},
	CorpseHamon = { Radius = 16, Damage = 8, Stun = 1.0 },
}

---------------------------------------------------------------------------
-- CAESAR ZEPPELI (Part 2): no Stand, Hamon through soap bubbles
-- (TuskActs/Caesar).
---------------------------------------------------------------------------
TuskConfig.Caesar = {
	M1 = { -- HAMON COMBO; the 4th is a Hamon kick
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 34, Launch = 14, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	BubbleLauncher = { -- 1: a fan of Hamon bubbles that pop on whoever they touch
		Cooldown = 6, Windup = 0.25, Count = 5, Spread = 9,
		Speed = 45, Radius = 1.4, Range = 45, Damage = 4, Stun = 0.5, Knockback = 6, MaxPerTarget = 2,
	},
	BubbleCutter = { -- 2: spinning bubble discs rip forward in a line
		Cooldown = 9, Windup = 0.3, Range = 40, Speed = 90, Width = 4,
		Damage = 11, Stun = 0.7, Knockback = 14,
	},
	BubbleBarrier = { -- 3: a ring of bubbles round him; anyone close pops one
		Cooldown = 15, Time = 7, Tick = 0.15, Radius = 7, Bubbles = 8, PerTargetGap = 0.8,
		Damage = 6, Stun = 0.9, Knockback = 16,
	},
	Ultimate = { -- BUBBLE LENS: a sunlight beam focused through bubbles
		Windup = 0.9, Range = 70, Width = 5,
		Damage = 32, Stun = 1.2, Knockback = 40, Launch = 10,
		UndeadFactor = 2, LifeformFactor = 0.25, -- (Pillar Men and vampires take double; the Ultimate Lifeform shrugs it off)
	},
	CorpseHamon = { Radius = 16, Damage = 8, Stun = 1.0 },
}

---------------------------------------------------------------------------
-- YASUHO HIROSE: PAISLEY PARK (Part 8). It guides you the right way and
-- slips through phones and machines (TuskActs/PaisleyPark).
---------------------------------------------------------------------------
TuskConfig.PaisleyPark = {
	M1 = { -- PAISLEY COMBO: quick, precise strikes
		Interval = 0.23, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.06,
		HitboxSize = Vector3.new(4.5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 4 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 32, Launch = 10, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	Guidance = { -- 1: "THIS WAY!": mark the nearest enemy; your hits on them add Bonus x damage, and you run faster
		Cooldown = 12, MissCooldown = 3, Range = 60, Time = 8, Bonus = 0.35, Speed = 1.25,
	},
	SignalJam = { -- 2: a static burst round her: silences (no abilities) and scrambles their screen
		Cooldown = 14, Windup = 0.35, Radius = 16, Damage = 6, Stun = 0.6, Knockback = 10, Silence = 2.5, Blind = 3,
	},
	SafeRoute = { -- 3: three quick hops along the route it shows her; untouchable while hopping
		Cooldown = 10, Hops = 3, Distance = 9, Weave = 3, Gap = 0.14, IFramesAfter = 0.15,
	},
	Ultimate = { -- PAISLEY PARK NAVIGATION: a guided chain strike through everyone in range, then a stun
		Range = 40, MaxTargets = 6, Windup = 0.8, Gap = 0.32, Damage = 12, FinalDamage = 8, FinalStun = 1.6,
	},
}

---------------------------------------------------------------------------
-- OJIRO SASAME: BORN THIS WAY (Part 8). A motorcycle Stand on the wind that
-- strikes whoever opens something (TuskActs/BornThisWay).
---------------------------------------------------------------------------
TuskConfig.BornThisWay = {
	M1 = { -- WIND SLASH COMBO; the 4th knocks them back
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 40, Launch = 8, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	RideBy = { -- 1: the motorcycle Stand runs down a line, knocking everyone up
		Cooldown = 9, Windup = 0.3, Range = 40, Speed = 95, Width = 6, Damage = 12, Stun = 0.8, Knockback = 20, Launch = 22,
	},
	OpenTrap = { -- 2: a door; the first enemy to walk into it gets run over (up to Max traps)
		Cooldown = 8, Ahead = 6, Max = 2, Life = 25, ArmTime = 0.6, Tick = 0.15, Radius = 4.5,
		Damage = 18, Stun = 1.2, Knockback = 36, Launch = 26,
	},
	Gale = { -- 3: a blast of wind in front: thrown back and slowed
		Cooldown = 11, Windup = 0.25, Range = 24, Cone = 75, Damage = 5, Stun = 0.4, Knockback = 55, Launch = 6,
		Slow = 0.6, SlowTime = 2.5,
	},
	Ultimate = { -- BORN THIS WAY RAMPAGE: a tornado ring of motorcycle wind that drags in and keeps hitting, then launches
		Windup = 0.6, Time = 3, Tick = 0.25, Radius = 18, TickDamage = 2.5, Pull = 14,
		FinalDamage = 14, FinalStun = 1.2, FinalKnockback = 30, FinalLaunch = 55,
	},
}

---------------------------------------------------------------------------
-- DRAGONA JOESTAR: SMOOTH OPERATORS (Part 9). A swarm of tiny operators
-- that pick things (and people) up and set them down somewhere else
-- (TuskActs/SmoothOperators).
---------------------------------------------------------------------------
TuskConfig.SmoothOperators = {
	M1 = { -- SWARM JABS: a flurry of tiny fists; the 4th scatters them
		Interval = 0.22, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.05,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.2, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.2, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 30, Launch = 10, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	Shift = { -- 1: grab the nearest enemy, slide them a few studs and turn them to face away
		Cooldown = 9, MissCooldown = 2, Range = 30, Slide = 8, SlideTime = 0.35, Damage = 5, Stun = 1.1, TurnTime = 1.2, MinGap = 4,
	},
	Relocate = { -- 2: their guard is carried off: can't block for Time, and the next hit on them lands x Bonus
		Cooldown = 13, MissCooldown = 2, Range = 35, Damage = 3, Stun = 0.3, Time = 4, Bonus = 1.6,
	},
	SmoothSlide = { -- 3: a fast glide straight through enemies; untouchable while gliding
		Cooldown = 8, Distance = 22, Time = 0.32, Steps = 6, Width = 5, Damage = 4, Stun = 0.35, IFramesAfter = 0.12,
	},
	Ultimate = { -- OPERATORS SWARM: everyone in range carried into one pile in front of her, then slammed
		Radius = 28, MaxTargets = 8, Windup = 0.5, Carry = 0.7, Ahead = 7, Hold = 0.4,
		Damage = 22, Stun = 1.8, Knockback = 10, Launch = 30,
	},
}

---------------------------------------------------------------------------
-- PACO LABURANTES: THE HUSTLE (Part 9). A muscle machine of pipes and
-- valves that pumps him up or squeezes him down (TuskActs/TheHustle).
---------------------------------------------------------------------------
TuskConfig.TheHustle = {
	M1 = { -- HUSTLE PUNCHES: slow, heavy blows; the 4th is a haymaker
		Interval = 0.3, ResetAfter = 1.2, EndLag = 0.9, Windup = 0.09,
		HitboxSize = Vector3.new(6, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 5, Stun = 0.5, Knockback = 8 },
			{ Damage = 9.5, Stun = 0.7, Knockback = 46, Launch = 12, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	ShrinkDown = { -- 1: small, fast and hard to hit; his next hit pops him back up with an uppercut
		Cooldown = 12, Time = 6, Scale = 0.55, Speed = 1.35, Resist = 0.55,
		PopDamage = 10, PopStun = 0.8, PopKnockback = 8, PopLaunch = 34,
	},
	PumpUp = { -- 2: swollen muscles: armored for ArmorTime, hits land x Damage with x Knockback for Time
		Cooldown = 15, Time = 6, ArmorTime = 1.5, Damage = 1.3, Knockback = 1.6, Scale = 1.15,
	},
	HustleRush = { -- 3: a shoulder charge that bulldozes through a line
		Cooldown = 9, Windup = 0.2, Distance = 26, Time = 0.4, Steps = 6, Width = 6, Damage = 11, Stun = 0.8, Knockback = 38, Launch = 10,
	},
	Ultimate = { -- THE HUSTLE: swells huge, slams the ground; a shockwave launches everyone, then back to size
		Windup = 0.9, Scale = 1.9, Radius = 26, Damage = 26, Stun = 1.4, Knockback = 45, Launch = 60, Recover = 0.8,
	},
}

---------------------------------------------------------------------------
-- JEAN PIERRE POLNAREFF: SILVER CHARIOT (a visitor from another world:
-- Part 3). A knight with a rapier; faster still with its armour off.
---------------------------------------------------------------------------
TuskConfig.Polnareff = {
	M1 = { -- RAPIER COMBO: quick thrusts; the 4th is a lunge that sends them back
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.06,
		HitboxSize = Vector3.new(4, 5, 8), HitboxForward = 4.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.4, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.4, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 40, Launch = 8, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	M1ArmorOff = { -- the same, faster, while the armour's off
		Interval = 0.16, ResetAfter = 1.0, EndLag = 0.55, Windup = 0.04,
		HitboxSize = Vector3.new(4, 5, 8), HitboxForward = 4.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.2, Stun = 0.35, Knockback = 3 },
			{ Damage = 3.2, Stun = 0.35, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.4, Knockback = 5 },
			{ Damage = 6.5, Stun = 0.5, Knockback = 40, Launch = 8, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	HoraRush = { -- 1: a storm of rapier thrusts in front of him, holding them in place
		Cooldown = 11, Windup = 0.12,
		Duration = 1.4, Tick = 0.08,
		Damage = 0.9, Stun = 0.3, Knockback = 0,
		HitboxSize = Vector3.new(5, 6, 8), HitboxForward = 4.5, MaxTargets = 4,
		Drag = 6, WalkMultiplier = 0.6,
		FinalDamage = 7, FinalKnockback = 55, FinalLaunch = 10, FinalStun = 0.6,
		ShockwaveRadius = 7, ShockwaveDamage = 3,
	},
	ArmorOff = { -- 2: Silver Chariot sheds its armour: faster thrusts, faster feet
		Cooldown = 20, Time = 8, Speed = 1.35,
	},
	RapierShot = { -- 3: the Chariot fires its blade like a bullet (instant)
		Cooldown = 7, Windup = 0.25,
		Range = 85, Width = 3,
		Damage = 11, Stun = 0.6, Knockback = 18,
	},
	Ultimate = { -- AFTERIMAGE STORM: the Chariot splits into afterimages round the nearest enemy
		Windup = 0.5, Range = 30, Cone = 140, -- who it surrounds (else a spot in front)
		Radius = 10, Images = 7,
		Duration = 2.2, Tick = 0.15, TickDamage = 1.4, TickStun = 0.25,
		FinalDamage = 12, FinalStun = 1.0, FinalKnockback = 45, FinalLaunch = 14,
	},
	CorpseWhirl = { Radius = 14, Damage = 9, Stun = 0.7 }, -- corpse move SWORD WHIRL: the rapier spins round him
}

---------------------------------------------------------------------------
-- THE REQUIEM ARROW: one turns up somewhere in the desert every 5 minutes.
-- It isn't marked anywhere (no glow, no beam, no map marker): everyone is
-- told it's out there, and the bounty board posts a contract for it.
-- Take it (hold E next to it):
--   * playing POLNAREFF: Silver Chariot is pierced and becomes SILVER
--     CHARIOT REQUIEM (Act 24) until you go down
--   * playing GIORNO: Gold Experience is pierced and becomes GOLD
--     EXPERIENCE REQUIEM (Act 31) until you go down (with a cutscene)
--   * anyone else: THE ARROW'S BLESSING for a while
---------------------------------------------------------------------------
TuskConfig.RequiemArrow = {
	Enabled = true,
	Every = 300, -- seconds between arrows (an untaken one vanishes and a new one turns up elsewhere)
	FirstAfter = 60, -- the first one, this long after the server starts
	HoldTime = 1.5, -- hold E this long to take it
	HighlightTime = 5, -- seconds a purple highlight shows it (through walls) when it turns up; 0 = never
	Radius = 360, -- how far from the map's centre it can turn up
	MaxHeight = 10, -- never on high ground (studs above the map's base)
	Blessing = {
		Time = 90,
		Damage = 1.2, -- you hit 20% harder
		Resist = 0.8, -- you take 20% less
		Speed = 1.15,
		UltGain = 1.5,
	},
	Bounty = 250, -- the bounty board pays this to whoever takes it (with the contract)
}

---------------------------------------------------------------------------
-- SILVER CHARIOT REQUIEM (Polnareff, Act 24): what the Requiem Arrow makes
-- of Silver Chariot. Lasts until Polnareff goes down.
---------------------------------------------------------------------------
TuskConfig.Requiem = {
	M1 = { -- REQUIEM STRIKES: slow, heavy, long-reaching blows
		Interval = 0.34, ResetAfter = 1.2, EndLag = 0.95, Windup = 0.1,
		HitboxSize = Vector3.new(7, 6, 9), HitboxForward = 4.6, MaxTargets = 4,
		Hits = {
			{ Damage = 5, Stun = 0.55, Knockback = 6 },
			{ Damage = 5, Stun = 0.55, Knockback = 6 },
			{ Damage = 5.5, Stun = 0.6, Knockback = 8 },
			{ Damage = 10, Stun = 0.7, Knockback = 50, Launch = 14, ShockwaveRadius = 9, AoeRadius = 8 },
		},
	},
	SoulSwap = { -- 1: you and the nearest enemy in front swap places (and they're left reeling)
		Cooldown = 10, Windup = 0.35, Range = 45, Cone = 100,
		Damage = 8, Stun = 1.4,
	},
	Sleep = { -- 2: everyone round you falls asleep
		Cooldown = 16, Windup = 0.5, Radius = 26,
		Damage = 4, Time = 2.2,
	},
	ShadowStep = { -- 3: you slip forward like a shadow (you can't be hit for a moment)
		Cooldown = 6, Distance = 24, IFrames = 0.45,
	},
	Ultimate = { -- SOUL REVERSAL: everyone near: souls pulled out, held, then slammed back
		Windup = 0.8, Radius = 35,
		HoldTime = 2.2, Tick = 0.3, TickDamage = 2.5,
		FinalDamage = 18, FinalStun = 1.4,
	},
}

TuskConfig.Gyro = {
	M1 = {
		Interval = 0.3, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.1,
		HitboxSize = Vector3.new(5, 5, 5.5), HitboxForward = 3.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 4 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 45, Launch = 12, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	SteelBallThrow = {
		Cooldown = 6, Startup = 0.22, Damage = 10, ReturnDamage = 4, Speed = 140, ReturnSpeed = 120, Radius = 1.1, Range = 120, Stun = 0.4, Knockback = 18,
		MaxBounces = 3, -- bounces off walls this many times before returning (0 = no bounces)
		BounceBonusDamage = 1.5, -- extra damage per bounce (bank shots hit harder)
	},
	SpinTornado = {
		Cooldown = 11, Startup = 0.28,
		Speed = 22, -- studs per second along the ground
		Duration = 2.2, -- how long the tornado travels
		Radius = 6.5, Tick = 0.2, -- pull / hit every Tick seconds
		TickDamage = 1.2, Pull = 16, Lift = 20, -- sucks enemies in and juggles them
		BurstDamage = 6, BurstKnockback = 45, BurstLaunch = 25,
	},
	SpinVibration = { Cooldown = 8, Windup = 0.2, Damage = 9, Stun = 0.9, Knockback = 10, Launch = 16, HitboxSize = Vector3.new(5, 6, 6), HitboxForward = 3 },
	Ultimate = { -- BALL BREAKER
		Windup = 1.8, Speed = 85, Radius = 3, Range = 170, Damage = 14,
		VortexRadius = 14, VortexTime = 2.4, PullStrength = 22, TickDamage = 1.5, TickInterval = 0.3,
		BurstDamage = 12, BurstKnockback = 70, Launch = 30, Stun = 0.7,
	},
}

---------------------------------------------------------------------------
-- Sound ids. Upload assets/audio/tusk_*.ogg (Creator Hub > Asset Manager)
-- and paste "rbxassetid://..." here. Empty string = silent.
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- SAINT'S CORPSE: parts lie around the map. Take one (E) for a boost that
-- lasts until you die (then it drops where you fell). Holding any part
-- unlocks your character's CORPSE MOVE (V). Holders are worth more on the
-- bounty board, the Heart and the Head most of all.
---------------------------------------------------------------------------
TuskConfig.Corpse = {
	Enabled = true,
	DropDespawn = 60, -- a dropped part nobody takes moves to a new spot after this long
	-- Each part exists once. Buff: Damage / Resist / Cooldown / UltGain (fractions),
	-- Speed (fraction), MaxHealth (points).
	Parts = {
		{ Id = "Heart", Name = "HEART", Buff = "MaxHealth", Amount = 25, Text = "+25 max HP" },
		{ Id = "Head", Name = "HEAD", Buff = "Damage", Amount = 0.12, Text = "+12% damage" },
		{ Id = "LeftArm", Name = "LEFT ARM", Buff = "Damage", Amount = 0.08, Text = "+8% damage" },
		{ Id = "RightArm", Name = "RIGHT ARM", Buff = "Damage", Amount = 0.08, Text = "+8% damage" },
		{ Id = "Spine", Name = "SPINE", Buff = "Resist", Amount = 0.1, Text = "-10% damage taken" },
		{ Id = "Eyes", Name = "EYES", Buff = "Cooldown", Amount = 0.12, Text = "abilities recharge 12% faster" },
		{ Id = "Ears", Name = "EARS", Buff = "UltGain", Amount = 0.25, Text = "+25% ultimate charge" },
		{ Id = "Legs", Name = "LEGS", Buff = "Speed", Amount = 0.12, Text = "+12% speed" },
	},
	-- Where parts can lie (offsets from the map's origin; snapped to the ground).
	Spots = {
		-- All on flat open ground: none on the mountain ring round the map, the
		-- mesas, Headquarters hill, the mine hill or in the river.
		Vector3.new(-150, 0, -30), Vector3.new(-230, 0, -210), Vector3.new(-190, 0, 245), Vector3.new(150, 0, 232),
		Vector3.new(300, 0, 20), Vector3.new(40, 0, -262), Vector3.new(150, 0, -290), Vector3.new(210, 0, -190),
		Vector3.new(310, 0, -110), Vector3.new(-330, 0, 0), Vector3.new(100, 0, -120), Vector3.new(-120, 0, 120),
	},
	-- Bounties: holders are worth more; these parts most of all.
	PartBounty = 40, -- each part adds this to their price
	BigParts = { Heart = 150, Head = 150 }, -- ...or this, for these
	-- RETRIEVE contracts on the bounty board: one per part. Paid when you take
	-- that part (from where it lies, or by taking down whoever holds it).
	RetrieveReward = 120,
	RetrieveRewards = { Heart = 200, Head = 200 },
	Move = { Cooldown = 20 }, -- the CORPSE MOVE (each character's own; see CorpseMoves)
	-- ALL 8 PARTS: the holder glows gold, everyone is told, and V becomes
	-- THE SAINT'S MIRACLE (one use): can't be hit, healed to full, pillars of
	-- light strike every enemy in range in waves, a final blast; then the
	-- corpse leaves them and every part scatters back across the desert.
	Miracle = {
		Windup = 1.5, Range = 70,
		Waves = 5, WaveEvery = 0.6, Damage = 12, Stun = 0.8,
		FinalRadius = 22, FinalDamage = 20, FinalKnockback = 60, FinalLaunch = 40,
	},
	CompleteBounty = 500, -- extra on the board for whoever holds all of it
	MoveNames = {
		Johnny = "GOLDEN SPIN NAIL", Gyro = "GOLDEN RECTANGLE", Diego = "DINOSAUR CRASH", PorkPie = "HOOK HARVEST",
		Sandman = "SOUND BARRIER", MountainTim = "LASSO CYCLONE", HotPants = "FLESH COCOON", Blackmore = "RAIN CURTAIN",
		Axl = "GUILT FLOOD", Valentine = "CORPSE BLESSING", DiegoAU = "REVOLVER", Josuke = "PLUNDER: SOUND", Tooru = "UNAVOIDABLE CALAMITY", Jodio = "HEAVY RAINFALL", JohnRod = "ROD SNAP", Ringo = "SECOND HAND", Jotaro = "ORA BARRAGE", Dio = "WRYYY", Joseph = "HAMON BEAT", Polnareff = "SWORD WHIRL", Josuke4 = "DORA BARRAGE", Kira = "CONTACT DETONATION", Okuyasu = "SPACE PULL", Rohan = "OPEN BOOK", Giorno = "LIFE BLOOM", Diavolo = "TIME SKIP", Jolyne = "STRING CAGE", WeatherReport = "THUNDERSTORM", Pucci = "MELTING DREAM",
		Miracle = "THE SAINT'S MIRACLE", -- with the complete corpse (any character)
	},
}

---------------------------------------------------------------------------
-- THE STEEL BALL RUN: a horse race round the map. Every Every seconds entry
-- opens for EntryTime seconds (JOIN button on screen, or the start gate);
-- then everyone who entered is put on a horse at the start line, a
-- countdown, and they race through the checkpoints to the finish. Fighting
-- is allowed. Prizes for the top 3 (and a Saint's Corpse part for the winner).
---------------------------------------------------------------------------
TuskConfig.Race = {
	Enabled = true,
	Every = 600, -- seconds from one race's entry opening to the next (10 minutes)
	FirstAfter = 120, -- the first race opens this long after the server starts
	StudioFirstAfter = 20, -- in Studio the first race opens quickly so you can test it
	EntryTime = 45, -- seconds entry stays open
	Countdown = 4, -- seconds on the start line before each stage (3, 2, 1, GO!)
	TimeLimit = 420, -- the race ends after this long no matter what (7 minutes)
	FinishGrace = 40, -- ...or this long after the winner crosses the line
	-- The course (offsets from the map's origin; snapped to the ground):
	-- about 2,900 studs, a lap of the whole map. It starts inside the fenced
	-- race track behind its START arch, runs south down the track, swings
	-- west and right up the west side, across the north, down the east
	-- side, then back up past Headquarters hill to finish by the spawn.
	Start = Vector3.new(0, 0, 118), -- the front of the starting grid
	StartFacing = Vector3.new(0, 0, -1), -- down the track
	GridColumns = 4, GridSpacing = 4.5, GridRowGap = 7, -- riders line up 4 abreast inside the track
	Checkpoints = {
		Vector3.new(0, 0, -90), -- 1: down the race track
		Vector3.new(0, 0, -262), -- 2: out past the end of the track
		Vector3.new(-100, 0, -250), -- 3: south desert, heading west
		Vector3.new(-200, 0, -170), -- 4: western desert
		Vector3.new(-290, 0, -90), -- 5: far west
		Vector3.new(-340, 0, 60), -- 6: up the west side
		Vector3.new(-320, 0, 200), -- 7: north-west
		Vector3.new(-260, 0, 330), -- 8: north-west corner
		Vector3.new(-100, 0, 360), -- 9: across the north
		Vector3.new(50, 0, 330), -- 10: north
		Vector3.new(200, 0, 330), -- 11: north-east
		Vector3.new(330, 0, 300), -- 12: north-east corner
		Vector3.new(350, 0, 150), -- 13: down the east side
		Vector3.new(340, 0, -60), -- 14: past the western town
		Vector3.new(320, 0, -230), -- 15: south-east
		Vector3.new(200, 0, -190), -- 16: under Headquarters hill
		Vector3.new(185, 0, -40), -- 17: east desert, outside town
		Vector3.new(160, 0, 110), -- 18: the north-east flats
		Vector3.new(130, 0, 165), -- 19: the home stretch
		Vector3.new(45, 0, 175), -- FINISH, by the spawn
	},
	-- THE STAGES, like the real Steel Ball Run: nine stages from San Diego to
	-- New York, each its own race with a mass start where the last one ended.
	-- Placings score points (StagePoints); most points after the last stage
	-- wins. Our desert map stands in for America: each stage is a stretch of
	-- it, routed round every building, mesa, hill and the mountains, and it
	-- only crosses the river by the covered bridge. (Offsets from the map's
	-- origin; snapped to the ground.)
	Stages = {
		{ Name = "SAN DIEGO BEACH", Tagline = "The 15 km sprint off the beach", Start = Vector3.new(0, 0, 118), Gates = { Vector3.new(0, 0, -52), Vector3.new(0, 0, -260) } }, -- 1
		{ Name = "ARIZONA DESERT", Tagline = "Across the desert to Monument Valley", Start = Vector3.new(0, 0, -262), Gates = { Vector3.new(48, 0, -268), Vector3.new(148, 0, -332), Vector3.new(204, 0, -228), Vector3.new(236, 0, -204), Vector3.new(312, 0, -184), Vector3.new(332, 0, -40) } }, -- 2
		{ Name = "ROCKY MOUNTAINS", Tagline = "Up through the Rockies", Start = Vector3.new(330, 0, -40), Gates = { Vector3.new(308, 0, -80), Vector3.new(252, 0, -104), Vector3.new(180, 0, -120), Vector3.new(96, 0, -204), Vector3.new(52, 0, -208), Vector3.new(32, 0, -252), Vector3.new(-148, 0, -280), Vector3.new(-180, 0, -236), Vector3.new(-228, 0, -172) } }, -- 3
		{ Name = "GREAT PLAINS", Tagline = "The long flat run across the prairie", Start = Vector3.new(-230, 0, -170), Gates = { Vector3.new(-324, 0, -60), Vector3.new(-332, 0, 132), Vector3.new(-200, 0, 180) } }, -- 4
		{ Name = "MISSISSIPPI RIVER", Tagline = "Over the bridge and up the far bank", Start = Vector3.new(-200, 0, 180), Gates = { Vector3.new(-60, 0, 228), Vector3.new(-8, 0, 252), Vector3.new(0, 0, 332), Vector3.new(-180, 0, 332) } }, -- 5
		{ Name = "LAKE MICHIGAN", Tagline = "Along the northern shore", Start = Vector3.new(-180, 0, 330), Gates = { Vector3.new(-60, 0, 348), Vector3.new(60, 0, 356), Vector3.new(172, 0, 344) } }, -- 6
		{ Name = "PHILADELPHIA", Tagline = "Back over the river and east", Start = Vector3.new(170, 0, 345), Gates = { Vector3.new(0, 0, 336), Vector3.new(0, 0, 252), Vector3.new(120, 0, 184), Vector3.new(348, 0, 140) } }, -- 7
		{ Name = "NEW JERSEY", Tagline = "Down the east side, almost home", Start = Vector3.new(350, 0, 140), Gates = { Vector3.new(348, 0, -28), Vector3.new(332, 0, -160), Vector3.new(172, 0, -108), Vector3.new(136, 0, -52), Vector3.new(100, 0, 20) } }, -- 8
		{ Name = "NEW YORK", Tagline = "The final stage: to the finish line", Start = Vector3.new(100, 0, 20), Gates = { Vector3.new(172, 0, 60), Vector3.new(228, 0, 104), Vector3.new(120, 0, 148), Vector3.new(44, 0, 176) } }, -- 9
	},
	-- THE RACE MAP: a whole separate, giant world just for the race (RaceMap),
	-- built far from the main map when the server starts: about 12,000 studs of
	-- trail through the nine stages, each with its own scenery. Riders are
	-- taken there for the race and brought back to the spawn after. With it
	-- off, the stages above are run round the main map instead.
	Map = { Enabled = true, Origin = Vector3.new(6000, 0, 0), GateEvery = 260, WaterSlow = 0.45 },
	StagePoints = { 100, 70, 50, 40, 30, 25, 20, 15, 10, 5 }, -- by stage placing (riders who don't finish a stage score 0)
	StageWinnerCash = 50, -- a player who wins a stage
	StageRest = 6, -- seconds between stages (results, then line up again)
	StageTimeLimit = 150, -- a stage ends after this long no matter what...
	StageGrace = 25, -- ...or this long after its winner crosses the line
	GateWidth = 34, -- studs between the finish arch's posts
	-- NO CHECKPOINTS: each stage is just its start line and its FINISH line.
	-- Ride any way you like (take the shortcuts); you finish by crossing the
	-- finish line once you've ridden at least FinishNeeds of the stage.
	FinishRadius = 24, FinishNeeds = 0.8,
	-- OBSTACLES on the road (every stage, never on its first stretch):
	-- BOULDERS, a FALLEN TREE or a BROKEN WAGON over part of the road (ride
	-- round; hit one and your horse stumbles), and CREEKS right across it (a
	-- little ramp before each: jump it, or splash through slowly).
	-- SHORTCUTS cut across the bends: a narrow track with a sign, and a GAP
	-- to jump off a ramp (fall short into the quicksand and you're slowed).
	Obstacles = {
		Seed = 77, Spacing = 160, -- about one obstacle per this many studs of a long stretch (up to 3)
		CreekWidth = 44, CreekDepth = 12, CreekSlow = 0.45,
		ShortcutBend = 22, -- a bend sharper than this (degrees) gets a shortcut, if the way across is clear
		ShortcutGap = 16, ShortcutHeight = 5, QuicksandSlow = 0.3,
		OnRoute = 70, -- how far off the road you can be and still count as on it (for positions)
		JockeyMiss = 0.12, -- NPC jockeys misjudge a creek jump this often
	},
	-- Horses
	HorseSpeed = 3.2, -- walk speed multiplier while racing
	Coats = { -- NPC jockeys' horses (players ride the horse they set up in the shop)
		{ Color3.fromRGB(120, 76, 44), Color3.fromRGB(40, 26, 18) }, -- bay
		{ Color3.fromRGB(40, 36, 36), Color3.fromRGB(18, 16, 16) }, -- black
		{ Color3.fromRGB(226, 222, 212), Color3.fromRGB(180, 176, 168) }, -- grey / white
		{ Color3.fromRGB(170, 90, 44), Color3.fromRGB(130, 64, 30) }, -- chestnut
		{ Color3.fromRGB(214, 176, 110), Color3.fromRGB(245, 236, 210) }, -- palomino
		{ Color3.fromRGB(150, 110, 80), Color3.fromRGB(240, 238, 230) }, -- paint
	},
	-- NPC JOCKEYS ride too (they find their way round with pathfinding).
	NPCRacers = 7,
	SandmanOnFoot = true, -- Sandman runs the race on his own legs (no horse), exactly as fast as a horse
	NPCNames = { "Dusty Pete", "Sandstorm Sally", "Iron Hoof Ike", "Lucky Lou", "Prairie Pat", "Cactus Jack", "Two-Spur Tom", "Rattlesnake Rosa", "Big Sky Hank", "Whiskey Jim" },
	NPCSkill = { 0.88, 1.0 }, -- their horse speed is HorseSpeed times this (random per jockey): never faster than yours
	NPCHealth = 120,
	Prizes = { 500, 250, 150 },
	FinishPrize = 50,
	WinnerCorpsePart = true, -- a Saint's Corpse part appears at the finish for the winner (if one is lying out)
	-- GALLOP: hold Shift (L3, or GALLOP on mobile) while racing to go faster.
	-- It uses your horse's stamina; run it dry and your horse is WINDED (no
	-- galloping) until it's got its breath back.
	Gallop = {
		Speed = 1.35, -- speed multiplier while galloping
		Drain = 18, -- stamina per second while galloping (out of 100)
		Regen = 11, -- stamina back per second when not galloping...
		RegenDelay = 0.8, -- ...this long after you stop
		WindedUntil = 40, -- winded: no galloping until stamina is back to this
	},
	-- CARROTS: a crate of carrots on each leg of the course; ride through it
	-- for stamina and a little burst of speed. It comes back after a while.
	Carrots = { PerLeg = 1, Every = 320, Radius = 7, Refill = 45, Boost = 1.2, BoostTime = 1.5, Respawn = 10 }, -- PerLeg at least, or one per Every studs of a long leg
	-- HURDLES: log jumps across the course. Jump them (Space / A); hit one and
	-- your horse stumbles (slowed, loses stamina).
	Hurdles = { Every = 2, MinLeg = 70, Spacing = 220, Width = 30, Clearance = 4.2, StumbleSlow = 0.4, StumbleTime = 1.2, StumbleStamina = 20, ClearStamina = 5, JockeyMiss = 0.05 },
	-- LOST? Press H (D-pad up) to go back to the last gate you passed; you're
	-- held there ReturnPenalty seconds.
	ReturnPenalty = 3, ReturnCooldown = 8,
	-- JOCKEY smarts: they save stamina, sprint the last stretch of a stage,
	-- turn aside for carrots when they're tired, and a jockey who's fallen
	-- far behind digs in (CatchUp speed) so the field stays close.
	Jockey = {
		-- STAMINA: jockeys' horses tire like yours, only more: galloping drains
		-- them faster (StaminaDrain x) and they get it back slower (StaminaRegen x).
		StaminaDrain = 1.3, StaminaRegen = 0.75,
		GallopAbove = 60, StopBelow = 25,
		-- The final sprint: only in the last stretch of a stage, and only if
		-- they've got the breath for it (then they ride it until they're spent).
		SprintFrom = 0.85, SprintAbove = 40,
		CarrotBelow = 55, CarrotReach = 35,
		CatchUpBehind = 250, CatchUp = 1.0, -- (no catch-up speed: they race fair)
		Lane = 4, -- each jockey keeps to its own lane (studs either side of the road's middle) so they don't bunch up
		CornerCut = 12, -- near a gate they already aim on towards the next one
		-- FIGHTING: none in the first stage (no one can hurt anyone, players or
		-- jockeys). From FightFromStage on it's open:
		--  * DEFENDERS (the first Defenders jockeys) never start a fight, but
		--    whoever hits them (you, or another jockey) gets whipped back for
		--    GrudgeTime seconds
		--  * BRAWLERS (Brawlers share of the rest) pick fights with other
		--    JOCKEYS close by, never with players (unless a player hits them)
		FightFromStage = 2, Defenders = 3, Brawlers = 0.5,
		GrudgeTime = 25, GrudgeRange = 40,
		SeekRange = 18, FightRange = 9, FightEvery = { 2.5, 4.5 },
		Damage = 6, Stun = 0.45, Knockback = 26,
	},
	-- RECORDS: your best total time (all 9 stages) and your wins are saved (DataService).
}

---------------------------------------------------------------------------
-- YOUR HORSE: press M (controller D-pad left) to call your horse and ride it
-- anywhere; press again to get off. Customise it in the STABLE (bounty
-- board > SHOP): coat, mane & tail, saddle blanket, saddle leather, face
-- marking, socks and its name. You
-- race on it too. (Saved with your Cash: TuskConfig.Save.)
---------------------------------------------------------------------------
TuskConfig.Horses = {
	Enabled = true,
	RideSpeed = 2.8, -- walk speed multiplier on your own horse (races use Race.HorseSpeed)
	Cooldown = 2, -- seconds between calling / sending away your horse
	Coats = {
		{ Id = "Bay", Name = "BAY", Price = 0, Body = Color3.fromRGB(120, 76, 44), Mane = Color3.fromRGB(40, 26, 18) },
		{ Id = "Black", Name = "BLACK", Price = 150, Body = Color3.fromRGB(40, 36, 36), Mane = Color3.fromRGB(18, 16, 16) },
		{ Id = "Grey", Name = "DAPPLE GREY", Price = 150, Body = Color3.fromRGB(200, 198, 192), Mane = Color3.fromRGB(150, 148, 142) },
		{ Id = "Chestnut", Name = "CHESTNUT", Price = 150, Body = Color3.fromRGB(170, 90, 44), Mane = Color3.fromRGB(130, 64, 30) },
		{ Id = "Palomino", Name = "PALOMINO", Price = 250, Body = Color3.fromRGB(214, 176, 110), Mane = Color3.fromRGB(245, 236, 210) },
		{ Id = "Paint", Name = "PAINT", Price = 250, Body = Color3.fromRGB(150, 110, 80), Mane = Color3.fromRGB(240, 238, 230) },
		{ Id = "Midnight", Name = "MIDNIGHT", Price = 500, Body = Color3.fromRGB(24, 28, 52), Mane = Color3.fromRGB(190, 200, 230), Socks = false },
		{ Id = "Ghost", Name = "GHOST WHITE", Price = 600, Body = Color3.fromRGB(245, 245, 250), Mane = Color3.fromRGB(200, 220, 255), Socks = false },
		{ Id = "Golden", Name = "GOLDEN STEED", Price = 900, Body = Color3.fromRGB(230, 186, 60), Mane = Color3.fromRGB(255, 244, 200), Material = "Metal", Socks = false },
	},
	Blankets = {
		{ Id = "Red", Name = "RED", Price = 0, Color = Color3.fromRGB(170, 40, 40) },
		{ Id = "Blue", Name = "BLUE", Price = 60, Color = Color3.fromRGB(40, 80, 170) },
		{ Id = "Green", Name = "GREEN", Price = 60, Color = Color3.fromRGB(50, 130, 70) },
		{ Id = "Purple", Name = "PURPLE", Price = 80, Color = Color3.fromRGB(110, 50, 150) },
		{ Id = "Black", Name = "BLACK", Price = 80, Color = Color3.fromRGB(30, 30, 34) },
		{ Id = "Gold", Name = "GOLD TRIM", Price = 200, Color = Color3.fromRGB(230, 186, 60) },
		{ Id = "White", Name = "WHITE", Price = 60, Color = Color3.fromRGB(235, 232, 225) },
		{ Id = "Pink", Name = "PINK", Price = 80, Color = Color3.fromRGB(230, 130, 170) },
		{ Id = "Teal", Name = "TEAL", Price = 80, Color = Color3.fromRGB(60, 160, 160) },
	},
	-- Mane and tail colour ("Natural" = the coat's own).
	Manes = {
		{ Id = "Natural", Name = "NATURAL", Price = 0 },
		{ Id = "Black", Name = "BLACK", Price = 40, Color = Color3.fromRGB(20, 18, 18) },
		{ Id = "Flaxen", Name = "FLAXEN", Price = 60, Color = Color3.fromRGB(240, 222, 170) },
		{ Id = "Silver", Name = "SILVER", Price = 80, Color = Color3.fromRGB(200, 204, 214) },
		{ Id = "Red", Name = "FIERY RED", Price = 80, Color = Color3.fromRGB(190, 50, 30) },
		{ Id = "Blue", Name = "BLUE", Price = 120, Color = Color3.fromRGB(60, 110, 220) },
		{ Id = "Pink", Name = "PINK", Price = 120, Color = Color3.fromRGB(240, 130, 190) },
		{ Id = "Gold", Name = "GOLDEN", Price = 200, Color = Color3.fromRGB(240, 196, 70) },
	},
	-- Saddle, bridle and reins.
	Saddles = {
		{ Id = "Brown", Name = "BROWN", Price = 0, Color = Color3.fromRGB(96, 58, 32) },
		{ Id = "Black", Name = "BLACK", Price = 60, Color = Color3.fromRGB(28, 26, 26) },
		{ Id = "Tan", Name = "TAN", Price = 60, Color = Color3.fromRGB(190, 140, 90) },
		{ Id = "Red", Name = "RED", Price = 100, Color = Color3.fromRGB(150, 30, 30) },
		{ Id = "White", Name = "WHITE", Price = 100, Color = Color3.fromRGB(235, 230, 220) },
		{ Id = "Silver", Name = "SILVER", Price = 250, Color = Color3.fromRGB(190, 195, 205), Material = "Metal" },
	},
	-- Face markings.
	Markings = {
		{ Id = "Blaze", Name = "BLAZE", Price = 0, Style = "Blaze" },
		{ Id = "None", Name = "PLAIN", Price = 0, Style = "None" },
		{ Id = "Star", Name = "STAR", Price = 40, Style = "Star" },
		{ Id = "Stripe", Name = "STRIPE", Price = 40, Style = "Stripe" },
		{ Id = "Bald", Name = "BALD FACE", Price = 60, Style = "Bald" },
	},
	-- White socks.
	Socks = {
		{ Id = "Two", Name = "TWO", Price = 0, Style = "Two" },
		{ Id = "None", Name = "NONE", Price = 0, Style = "None" },
		{ Id = "Front", Name = "FRONT", Price = 30, Style = "Front" },
		{ Id = "Back", Name = "BACK", Price = 30, Style = "Back" },
		{ Id = "Four", Name = "ALL FOUR", Price = 50, Style = "Four" },
	},
	NameMaxLength = 20, -- name your horse (filtered); it's shown above it
}

---------------------------------------------------------------------------
-- SAVING (DataStore): Cash, Bounties and everything in the horse stable are
-- saved and come back next time you play. In Studio, turn on Game Settings >
-- Security > "Enable Studio Access to API Services" (place must be published).
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- THE DEVIL'S PALM (DevilsPalmService): a place in the desert that moves.
-- Every few minutes it opens somewhere new: a sunken basin with giant stone
-- fingers curling over it. A Saint's Corpse part is drawn into its middle;
-- rocks fall inside; survive the trial and you're AWAKENED.
---------------------------------------------------------------------------
TuskConfig.DevilsPalm = {
	Enabled = true,
	Every = 480, -- seconds between Palms (8 minutes)
	FirstAfter = 120, StudioFirstAfter = 20,
	Lasts = 240, -- seconds it stays open
	Radius = 24, -- the basin
	MinRadius = 150, MaxRadius = 360, -- how far from the map's middle
	SlowInside = 0.85, -- walk speed inside (deep sand)
	RockEvery = 1.4, RockWarn = 1.0, RockRadius = 5, RockDamage = 9,
	TrialTime = 15, -- seconds inside (alive) to be awakened (once per player per Palm)
	DrawCorpse = true, -- a Saint's Corpse part lying out in the desert is drawn into its middle
	Awakening = { -- THE PALM'S AWAKENING
		Time = 120, Damage = 1.15, Resist = 0.9, UltGain = 1.4,
		UltBonus = 50, -- added to the ultimate meter at once
		TuskAwaken = true, -- Johnny on Tusk Acts 1-3 awakens one Act higher
	},
}

---------------------------------------------------------------------------
-- BOSS RAID: DIO'S MANSION (RaidService / RaidUI). Make a party from the
-- lobby (or go alone), 10 s to pick a fighter, then characters are locked
-- and the party storms the Mansion against VAMPIRE DIO.
---------------------------------------------------------------------------
TuskConfig.Raid = {
	Enabled = true,
	PickTime = 10, -- (old flow; the team pose now has no time limit: pick your fighter on it)
	LaunchCountdown = 3, -- after the leader presses START on the team pose
	MaxParty = 12,
	InviteTimeout = 30,
	BossName = "VAMPIRE DIO",
	BossHealth = 900, HealthPerPlayer = 500, -- more players, more health
	BossScale = 1.45,
	BossWalkSpeed = 17,
	TimeLimit = 600, -- seconds before the raid fails
	Minions = { 2, 4 }, -- zombies at phase 2 and phase 3 (plus one per extra player)
	MinionHealth = 90,
	LineupTime = 4, -- the party lineup shot at the start
	Reward = 400, -- Cash to everyone in the party when DIO falls
	ArenaOrigin = Vector3.new(-6000, 0, 0), -- the raid's own huge mansion, far off the map
	TrainOrigin = Vector3.new(-6000, 0, -3000), -- Funny Valentine's sunset railroad, far off the map
	-- THE RAIDS the leader can pick from on the RAID board (the first is the default).
	List = {
		{
			Id = "Dio", Name = "DIO'S MANSION", Boss = "VAMPIRE DIO", Who = "Dio", Arena = "Mansion",
			Ally = "Jonathan", AllyName = "JONATHAN JOESTAR", Minion = "Zombie",
			Tagline = "VAMPIRE DIO AWAITS", Reward = 400, Achievement = "The End?",
			Color = Color3.fromRGB(176, 30, 40), Accent = Color3.fromRGB(255, 205, 90),
		},
		{
			Id = "Valentine", Name = "THE PRESIDENT'S TRAIN", Boss = "FUNNY VALENTINE", Who = "Valentine", Arena = "Train",
			Ally = "Gyro", AllyName = "GYRO ZEPPELI", Minion = "Parallel Soldier",
			Tagline = "DIRTY DEEDS DONE DIRT CHEAP", Reward = 500, Achievement = "Dirty Deeds Done Dirt Cheap",
			Color = Color3.fromRGB(40, 70, 150), Accent = Color3.fromRGB(255, 170, 70),
			-- (Made easier 2026-11-29: was 1100 HP, +500 per player, 2/4 minions, ultimate refilled each phase.)
			Health = 750, HealthPerPlayer = 350, WalkSpeed = 15,
			Minions = { 1, 2 }, -- Parallel Soldiers at phase 2 and phase 3 (plus one per extra player)
			ChargeUlt = false, -- a phase change doesn't fill his ultimate
		},
	},
	SoloAlly = true, -- going alone? Jonathan Joestar fights with you
	AllyHealth = 700,
	Boss = { -- VAMPIRE DIO's own moves (RaidBoss); each is warned first. Cooldowns x EnragedCooldown in phase 3.
		EyesRange = 70, EyesEvery = 7, EyesWindup = 0.75, EyesLength = 80, EyesWidth = 3, EyesDamage = 28, -- SPACE RIPPER STINGY EYES
		FreezeRange = 13, FreezeEvery = 9, FreezeWindup = 0.8, FreezeRadius = 14, FreezeDamage = 20, FreezeStun = 1.8, -- VAPORIZATION FREEZING
		DrainRange = 26, DrainEvery = 11, DrainDamage = 22, DrainHeal = 50, -- BLOOD DRAIN
		EnragedCooldown = 0.65,
	},
	Valentine = { -- FUNNY VALENTINE's own moves (RaidBoss); each is warned first
		-- (Made easier 2026-11-29: weaker, slower moves; one clone; a softer, shorter Love Train.)
		HopRange = 40, HopEvery = 11, HopWindup = 1.1, HopDamage = 16, -- FLAG HOP: a flag behind you, he steps out of it
		ClonesEvery = 24, ClonesCount = 1, CloneHealth = 100, -- DOJYAAAN~: parallel-world Valentines
		LoveTrainEvery = 26, LoveTrainTime = 3, LoveTrainKeep = 0.5, -- LOVE TRAIN (phase 2+): he only takes half the damage
		EnragedCooldown = 0.85,
	},
	Ally = { -- Jonathan: Hamon punches, plus SUNLIGHT YELLOW OVERDRIVE every few seconds
		WalkSpeed = 19, OverdriveRange = 9, OverdriveEvery = 4.5, OverdriveDamage = 30, -- (x2 on DIO and his zombies)
	},
	DeathCutscene = 5, -- DIO's death cutscene (the sun rises, he turns to dust) before the victory lineup
	VictoryStay = 8, -- seconds in the hall after DIO falls before everyone goes back
}

---------------------------------------------------------------------------
-- JOJO POSE EMOTE WHEEL (EmoteClient / EmoteService): hold B (or tap POSES)
-- for a wheel of 8 poses; posing shows ゴゴゴ letters round you, and any
-- move, jump or attack ends it. Everyone sees it.
---------------------------------------------------------------------------
TuskConfig.Emotes = {
	Enabled = true,
	Key = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonSelect,
	Cooldown = 1,
	List = { -- (clockwise from the top)
		-- Lines are the characters' own famous lines (wording varies a little between translations).
		{ Id = "Jotaro", Name = "JOTARO", Line = "YARE YARE DAZE.", Seq = "EmoteJotaro", Pose = "PoseJotaro", Color = Color3.fromRGB(150, 120, 255) },
		{ Id = "Josuke4", Name = "JOSUKE (PART 4)", Line = "WHAT DID YOU SAY ABOUT MY HAIR?!", Seq = "EmoteJosuke4", Pose = "PoseJosuke4", Color = Color3.fromRGB(150, 110, 220) },
		{ Id = "Johnny", Name = "JOHNNY", Line = "I'M STILL AT MINUS... I WANT TO GET BACK TO ZERO!", Seq = "EmoteJohnny", Pose = "PoseJohnny", Color = Color3.fromRGB(236, 120, 190) },
		{ Id = "Joseph", Name = "JOSEPH", Line = "YOUR NEXT LINE IS...", Seq = "EmoteJoseph", Pose = "PoseJoseph", Color = Color3.fromRGB(160, 90, 200) },
		{ Id = "Kars", Name = "KARS RISES", Line = "I HAVE BECOME THE ULTIMATE LIFE FORM!", Seq = "KarsRise", Pose = "PoseKars", Color = Color3.fromRGB(110, 240, 130), Rise = true, Aura = "UltimateLife" },
		{ Id = "Giorno", Name = "GIORNO", Line = "I, GIORNO GIOVANNA, HAVE A DREAM.", Seq = "EmoteGiorno", Pose = "PoseGiorno", Color = Color3.fromRGB(240, 200, 80) },
		{ Id = "Dio", Name = "DIO", Line = "IT WAS ME, DIO!", Seq = "EmoteDio", Pose = "PoseDio", Color = Color3.fromRGB(255, 210, 70) },
		{ Id = "Pucci", Name = "PUCCI", Line = "COUNT THE PRIME NUMBERS... 2, 3, 5, 7, 11, 13...", Seq = "EmotePucci", Pose = "PosePucci", Color = Color3.fromRGB(176, 172, 200) },
	},
}

---------------------------------------------------------------------------
-- VOID RESCUE (VoidRescue): anyone thrown somewhere broken (NaN, miles off
-- the map, or falling below it) is put back on the last spot they stood on.
---------------------------------------------------------------------------
TuskConfig.VoidRescue = {
	Enabled = true,
	Every = 0.25,
	LowestY = -150, -- (below this you're in the void)
	HighestY = 3000,
	MaxDistance = 20000, -- (the race track is at +6000, the raid mansion at -6000)
}

---------------------------------------------------------------------------
-- CREWS (CrewService / UI/CrewUI): up to 4 together; a name and colour over
-- your heads, no friendly fire, a shared bounty pot, crew chat. Saved.
---------------------------------------------------------------------------
TuskConfig.Crews = {
	Enabled = true,
	MaxSize = 4,
	NameMax = 20,
	InviteTimeout = 30,
	Share = 0.25, -- when a crewmate claims a bounty, each other crewmate online gets this much of it too
	TagDistance = 90,
	RestoreDelay = 3,
	Colors = {
		Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 190, 50),
		Color3.fromRGB(170, 90, 220), Color3.fromRGB(240, 130, 180), Color3.fromRGB(60, 200, 200), Color3.fromRGB(240, 140, 50),
	},
}

---------------------------------------------------------------------------
-- QUESTS (QuestService / UI/QuestUI): ROBERT E. O. SPEEDWAGON stands by
-- the bounty board and hands out these quests in order. Type is what
-- counts: Damage, NPCKills, PlayerKills, PerfectBlocks, PerfectDodges,
-- Bounties, Raids.
---------------------------------------------------------------------------
TuskConfig.Quests = {
	Enabled = true,
	TurnInRange = 18, SpawnDelay = 4,
	Speedwagon = {
		List = {
			{ Id = "Welcome", Name = "A GENTLEMAN'S WELCOME", Type = "Damage", Goal = 250, Reward = 150, Text = "Deal 250 damage",
				Line = "Name's Speedwagon! Robert E. O. Speedwagon. Out here a body needs to handle themselves. Go on, show me what you've got!",
				DoneLine = "Hah! Now that's a fighter. I could smell it on you from a mile off!" },
			{ Id = "Resolve", Name = "PROVE YOUR RESOLVE", Type = "NPCKills", Goal = 3, Reward = 200, Text = "Take down 3 Stand users",
				Line = "There are Stand users roaming these parts who'd rob a man blind. Take three of 'em down and I'll know you've got resolve.",
				DoneLine = "Three of 'em! You've got the same look in your eyes Jojo had. That's a compliment!" },
			{ Id = "Gentleman", Name = "A TRUE GENTLEMAN", Type = "PerfectBlocks", Goal = 3, Reward = 200, Text = "Land 3 perfect blocks",
				Line = "Any brute can swing a fist. A true gentleman knows when to take a blow. Block three hits right as they land!",
				DoneLine = "Perfect form! Ol' Zeppeli himself would tip his hat." },
			{ Id = "Hunter", Name = "THE BOUNTY HUNTER", Type = "Bounties", Goal = 1, Reward = 300, Text = "Claim a bounty from the board",
				Line = "See that board behind me? Wanted posters, every one. Pick one, hunt 'em down, and get paid. Easy money for someone like you.",
				DoneLine = "Collected already? You're a natural. Speedwagon withdraws... impressed!" },
			{ Id = "Dodge", Name = "SLIPPERY AS A SNAKE", Type = "PerfectDodges", Goal = 3, Reward = 250, Text = "Land 3 perfect dodges",
				Line = "Sometimes the best fight is the one that never touches you. Dash right as they strike, three times!",
				DoneLine = "Like smoke in the wind! Not even DIO could lay a finger on you." },
			{ Id = "Mansion", Name = "INTO THE MANSION", Type = "Raids", Goal = 1, Reward = 600, Text = "Clear a boss raid",
				Line = "I've seen that mansion, friend. I've seen what lives in it. If you mean to go in, take friends, and come back alive. Clear a raid!",
				DoneLine = "You... you actually came back! Ha ha! Drinks are on Speedwagon tonight!" },
			{ Id = "Foundation", Name = "THE SPEEDWAGON FOUNDATION", Type = "Damage", Goal = 3000, Reward = 1000, Text = "Deal 3,000 damage",
				Line = "One last job. I'm starting something big: the Speedwagon Foundation. I need someone who can fight like a storm. Show me 3,000 damage worth!",
				DoneLine = "That's it! You're Speedwagon Foundation through and through. I'll never forget this, friend!" },
		},
		Finished = "You've done everything I could ask, and more! The Speedwagon Foundation's doors are always open to you.",
	},
}

TuskConfig.Save = {
	Enabled = true,
	StoreName = "SpinPlayerData_v1", -- change the name to start everyone fresh
	AutosaveEvery = 120, -- seconds
	Retries = 3,
}

---------------------------------------------------------------------------
-- Weather: it rains for a while every few minutes (the whole server).
---------------------------------------------------------------------------
TuskConfig.Weather = {
	Enabled = true,
	RainEvery = 300, -- seconds between the start of one rain and the next (5 minutes)
	RainDuration = 60, -- how long each rain lasts
	FirstRainAfter = 300, -- seconds after the server starts (set lower to test)
	StudioFirstRainAfter = 15, -- in Studio the first rain comes quickly so you can test it
}

TuskConfig.Sounds = {
	Rain = "", -- a looping rain sound id (optional)
	Swing = "", -- tusk_swing.ogg
	Hit = "", -- tusk_hit.ogg
	Finisher = "", -- tusk_finisher.ogg
	NailFire = "", -- tusk_nail_fire.ogg
	NailImpact = "", -- tusk_nail_impact.ogg
	ChargeLoop = "", -- tusk_charge_loop.ogg
	ChargeFull = "", -- tusk_charge_full.ogg
	AwakeningBuild = "", -- tusk_awakening_build.ogg
	AwakeningBurst = "", -- tusk_awakening_burst.ogg
	SneakIn = "", -- tusk_sneak_in.ogg
	Burrow = "", -- tusk_burrow.ogg
	Warning = "", -- tusk_warning.ogg
	Emerge = "", -- tusk_emerge.ogg
}

---------------------------------------------------------------------------
-- Optional uploaded animations. Leave "" to use the built-in procedural
-- poses. Paste an id to have that move play your real animation instead.
---------------------------------------------------------------------------
TuskConfig.AnimationIds = {
	Idle = "", -- replaces the character's idle while Tusk is equipped
	Walk = "",
	Run = "",
	Sneak = "",
	M1_1 = "",
	M1_2 = "",
	M1_3 = "",
	M1_4 = "",
	NailShot = "",
	NailBarrage = "",
	SpinningNailCharge = "",
	SpinningNailRelease = "",
	Awakening = "",
	Burrow = "",
	Emerge = "",
}

TuskConfig.Colors = {
	Cyan = Color3.fromRGB(90, 230, 255),
	Blue = Color3.fromRGB(40, 120, 255),
	DeepBlue = Color3.fromRGB(20, 40, 160),
	Ice = Color3.fromRGB(210, 250, 255),
	Gold = Color3.fromRGB(255, 200, 70),
	GoldLight = Color3.fromRGB(255, 240, 170),
	Pink = Color3.fromRGB(236, 110, 196),
	PinkDark = Color3.fromRGB(170, 52, 132),
	Star = Color3.fromRGB(255, 196, 60),
	Heart = Color3.fromRGB(196, 40, 98),
	Metal = Color3.fromRGB(170, 175, 185),
}

---------------------------------------------------------------------------
-- GYRO WITH THE SAINT'S EYES (Act 29): Gyro holding the corpse's EYES puts
-- them to use: one in his own eye socket, one set into his steel ball. His
-- moves change while he holds them (back to Act 5 when he loses them).
---------------------------------------------------------------------------
TuskConfig.GyroEyes = {
	M1 = TuskConfig.Gyro.M1, -- the same steel ball combo
	ScanShot = { -- 1: he tosses the eye-ball up, throws a second ball into it, and knocks it DOWN onto his target (over cover); they're left revealed
		Cooldown = 7,
		LockRange = 110, Cone = 160, -- the eye picks the nearest enemy in front this close
		TossHeight = 14, TossForward = 3, TossTime = 0.5, -- the first ball goes up...
		StrikeTime = 0.14, -- ...the second ball meets it at the top...
		Speed = 130, Turn = 9, Life = 2, HitRadius = 3.5, -- ...and it dives down onto them, steering
		Damage = 13, Stun = 0.7, Knockback = 18, Launch = 6,
		SplashRadius = 6, SplashDamage = 5, -- where it lands
		RevealTime = 6,
	},
	Scan = { -- 2: the eyes see through everything: every enemy near is revealed (through walls) and takes more from him
		Cooldown = 14, Range = 130, Time = 8,
		BonusDamage = 1.2, -- his hits on someone he's scanned
	},
	Ricochet = { -- 3: the eye-ball picks its path: it hops from enemy to enemy (bouncing off the ground between), harder each time, then back to his hand
		Cooldown = 9, Windup = 0.25,
		FirstRange = 60, Cone = 100, -- the first one in front
		Range = 40, Bounces = 5, Gap = 0.22, -- then the nearest one it hasn't hit, up to this many; seconds per hop
		Damage = 6, BounceBonus = 2, -- each hit does this much more than the last
		Stun = 0.5, Knockback = 8,
		FinalKnockback = 40, FinalLaunch = 12, -- the last one it hits is sent flying
		ReturnTime = 0.35, -- flying back to his hand
	},
	Variants = { -- the moves change in the air, and while his Scan is active
		SkySpeed = 1.25, SkyBonusDamage = 2, SkySplash = 1.6, -- 1 in the air: SKY SCAN
		SplitCount = 3, SplitDamage = 9, -- 1 while scanning: SPLIT SHOT (each eye-ball)
		SkyEyeRange = 1.4, SkyEyeSlamRadius = 11, SkyEyeSlamDamage = 4, SkyEyeSlamStun = 1.0, -- 2 in the air: SKY EYE
		DownwardRadius = 7, DownwardDamage = 6, -- 3 in the air: DOWNWARD RICOCHET (the ground smash)
		TrackingRange = 60, -- 3 while scanning: TRACKING RICOCHET (hops this far, scanned only, +1 hop, unblockable)
		FullScanDamage = 1.35, FullScanStun = 1, -- G on a scanned target: FULL SCAN
	},
	Ultimate = { -- SCAN: GOLDEN SPIN: the eyes find the nearest enemy anywhere; a golden-spinning ball goes straight through everything to them
		Windup = 1.0,
		Range = 200, Width = 4,
		Damage = 26, Stun = 2.0, Knockback = 30, -- the target (Spin paralysis)
		PassDamage = 10, -- anyone else in its path
	},
}

-- BATTLEGROUNDS HUD + KILL FEED (BattleHUD, KillFeedUI, KillFeedService):
-- the bottom hotbar with health / ultimate / evasive bars, one MENU button
-- for the side column, the kill feed, kill streaks and the announcer.
TuskConfig.BGHud = {
	Enabled = true, -- false: always the Classic HUD
	ClassicDefault = false, -- true: players start on the Classic HUD (the HUD button swaps)
	SlotSize = 74, -- hotbar slot size (pixels, before scaling)
	KillFeed = true,
	FeedSize = 5, -- lines shown at most
	FeedLife = 7, -- seconds before a line fades
	FeedDummies = false, -- training dummies in the feed
	Streaks = { -- kills in a row (without dying): headline and subline
		[3] = { "HOT IRONS!", "THREE DOWN ON THE TRAIL" },
		[5] = { "RAMPAGE ON THE TRAIL", "FIVE IN A ROW, PARTNER" },
		[10] = { "LEGEND OF THE FRONTIER", "TEN STRAIGHT: THEY'LL WRITE SONGS ABOUT THIS" },
		[15] = { "THE WHOLE DESERT FEARS YOU", "FIFTEEN WITHOUT A SCRATCH" },
	},
}

return TuskConfig
```
