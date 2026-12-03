--[[
	Spin_Server  (Script)
	PUT IT IN: ServerScriptService

	Spin Battlegrounds server CORE: combat, cooldowns, projectiles, NPCs and
	Studio practice dummies. Each character is its own script (ModuleScripts
	in ServerScriptService > SpinCharacters): Gyro_Server, Diego_Server,
	PorkPie_Server. Johnny and the SBR map (built automatically when the
	server starts) are built in, so this works on its own.

	Needs these ModuleScripts in ReplicatedStorage: SpinConfig, TuskConfig.
	Works with the LocalScript Spin_Client in StarterPlayerScripts.

	MAP SETTINGS (change here):
]]
if not game:GetService("RunService"):IsServer() or script:IsA("LocalScript") then
	error("[Spin] This is the Spin_SERVER code. It must go in a Script in ServerScriptService, not a LocalScript. Paste Spin_Client.lua into the LocalScript instead.")
end

local BUILD_MAP_ON_START = true 
local MAP_ORIGIN = Vector3.new(0, 0, 0) 

local print, warn = print, warn
local __modules = {}
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Act1 = {
	M1 = {
		Interval = 0.3, 
		ResetAfter = 1.1, 
		EndLag = 0.9, 
		Windup = 0.11, 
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
		Startup = 0.35, 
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
		FullChargeAt = 1.2, 
		MaxHold = 3, 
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
	Ultimate = { 
		Windup = 1.7, 
		Radius = 18,
		Damage = 15,
		Stun = 0.6,
		Knockback = 55,
		Launch = 25,
		Duration = 20, 
		CooldownMultiplier = 0.6,
		DamageMultiplier = 1.25,
	},
}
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
	Ultimate = { 
		Windup = 1.5, Radius = 24, Portals = 6, Waves = 3, WaveInterval = 0.35,
		NailDamage = 3, NailSpeed = 150, BurstRadius = 22, BurstDamage = 14, Stun = 0.6, Knockback = 55, Launch = 25,
	},
}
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
	Ultimate = { 
		Windup = 1.9, Radius = 26, Portals = 8, Damage = 20, Stun = 0.65, Knockback = 65, Launch = 35,
	},
}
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
		Stages = { 0.6, 1.3, 2.0 }, 
		Damage = { 12, 20, 30 }, Radius = { 1.6, 2.4, 3.4 }, Speed = { 140, 150, 160 },
		ImpactRadius = { 6, 10, 16 }, ImpactDamage = { 4, 8, 12 }, Range = 220, Stun = 0.6, Knockback = 55,
	},
	GoldenPursuit = { Cooldown = 12, Distance = 32, Hits = 3, HitInterval = 0.13, HitDamage = 4, FinalDamage = 12, Stun = 0.5, Knockback = 65, Launch = 25, FinalRadius = 12 },
	Ultimate = { 
		Windup = 2.6, ProjectileRadius = 4, Speed = 95, Range = 180, Damage = 32,
		BlastRadius = 18, BlastDamage = 14, Stun = 0.8, Knockback = 80, Launch = 40,
	},
}
TuskConfig.Awakening = {
	Windup = { 1.4, 1.6, 1.8 },
	Damage = { 14, 19, 24 },
	ProjectileRadius = { 2, 2.6, 3.2 },
	BlastRadius = { 10, 13, 16 },
	BlastDamage = { 6, 8, 11 },
	Speed = 110, Range = 180,
	Stun = 0.7, Knockback = 55, Launch = 25,
}
TuskConfig.BGCombat = {
	FinisherWindow = 0.8, 
	ComboReset = 1.2, 
	UppercutLaunch = 62, UppercutPush = 6, UppercutStun = 1.0, 
	DownslamSpeed = 90, DownslamStun = 1.0, 
	EvasiveKey = { Keyboard = Enum.KeyCode.E, Gamepad = Enum.KeyCode.ButtonL3 },
	EvasiveMax = 100,
	EvasivePerHit = 8, 
	EvasiveRegen = 1.5, 
	EvasiveComboWindow = 1.2, 
	EvasiveIFrames = 0.6, 
	EvasiveStunImmunity = 0.8, 
	EvasiveRadius = 12, EvasivePush = 45, EvasiveLift = 12, 
	NPCEvasiveChance = 0.2, 
	DashCancelCooldown = 2.5,
}
TuskConfig.BGHud = {
	Enabled = true, 
	ClassicDefault = false, 
	SlotSize = 74, 
	KillFeed = true,
	FeedSize = 5, 
	FeedLife = 7, 
	FeedDummies = false, 
	Streaks = { 
		[3] = { "HOT IRONS!", "THREE DOWN ON THE TRAIL" },
		[5] = { "RAMPAGE ON THE TRAIL", "FIVE IN A ROW, PARTNER" },
		[10] = { "LEGEND OF THE FRONTIER", "TEN STRAIGHT: THEY'LL WRITE SONGS ABOUT THIS" },
		[15] = { "THE WHOLE DESERT FEARS YOU", "FIFTEEN WITHOUT A SCRATCH" },
	},
}
TuskConfig.BattleAwakening = {
	Enabled = true,
	ShoutTime = 1.2, 
	Duration = 45, 
	DamageMultiplier = 1.2, 
	CooldownMultiplier = 0.6, 
	SpeedMultiplier = 1.12, 
	RegenPerSecond = 1.5, 
	Exclude = { 1, 2, 3, 33, 37, 38, 43 },
	Lines = {
		[5] = "THE GOLDEN SPIN AWAKENS!",
		[13] = "DIRTY DEEDS, DONE DIRT CHEAP!",
		[21] = "THIS IS MY TRUE POWER!",
	},
}
TuskConfig.Blackmore = {
	M1 = { 
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 10, ShockwaveRadius = 7, AoeRadius = 7 },
		},
	},
	RaindropBlades = { 
		Cooldown = 6, Startup = 0.3,
		Drops = 7, Spread = 34, 
		Speed = 140, Radius = 0.8, Range = 55,
		Damage = 3, Stun = 0.35, Knockback = 4, MaxHitsPerTarget = 3,
	},
	RaindropStep = { 
		Cooldown = 7, Windup = 0.08, Distance = 28, Travel = 0.25,
		TrailTime = 3, TrailWidth = 4, TrailTick = 0.25, TrailDamage = 2, TrailStun = 0.3, TrailHitEvery = 0.5,
	},
	RaindropCage = { 
		Cooldown = 11, MissCooldown = 3, Windup = 0.22,
		Range = 16, Cone = 60,
		Damage = 5, Stun = 0.6,
		CageTime = 2.5, Slow = 0.45, Tick = 0.3, MoveDamage = 2, MoveThreshold = 0.8,
	},
	RainWalk = { 
		FloatTime = 6, 
		MaxSteps = 8, 
		Cooldown = 3, 
	},
	Ultimate = { 
		Windup = 0.8, Radius = 18, Duration = 5, Tick = 0.5, TickDamage = 1.5, TickStun = 0.4,
		ScatterDistance = 8,
		BurstDamage = 12, BurstKnockback = 45, BurstLaunch = 20, BurstStun = 0.7,
	},
}
TuskConfig.BlockyModels = true
TuskConfig.Bounty = {
	Enabled = true,
	BoardOffset = Vector3.new(-20, 0, 140), 
	BoardFacing = Vector3.new(1, 0, 0.5), 
	BaseReward = 100, 
	StreakReward = 50, 
	NPCReward = 75, 
	KillCreditTime = 6, 
	Duration = 300, 
	MaxPosters = 12,
	StartingCash = 250, 
	StudioCash = 0, 
	PlaceAmount = 100, PlaceMax = 10000,
	Post = {
		Min = 25, 
		Max = 5000, 
		Cap = 10000, 
		Quick = { 25, 100, 500 }, 
		Announce = true, 
	},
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
TuskConfig.Corpse = {
	Enabled = true,
	DropDespawn = 60, 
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
	Spots = {
		Vector3.new(-150, 0, -30), Vector3.new(-230, 0, -210), Vector3.new(-190, 0, 245), Vector3.new(150, 0, 232),
		Vector3.new(300, 0, 20), Vector3.new(40, 0, -262), Vector3.new(150, 0, -290), Vector3.new(210, 0, -190),
		Vector3.new(310, 0, -110), Vector3.new(-330, 0, 0), Vector3.new(100, 0, -120), Vector3.new(-120, 0, 120),
	},
	PartBounty = 40, 
	BigParts = { Heart = 150, Head = 150 }, 
	RetrieveReward = 120,
	RetrieveRewards = { Heart = 200, Head = 200 },
	Move = { Cooldown = 20 }, 
	Miracle = {
		Windup = 1.5, Range = 70,
		Waves = 5, WaveEvery = 0.6, Damage = 12, Stun = 0.8,
		FinalRadius = 22, FinalDamage = 20, FinalKnockback = 60, FinalLaunch = 40,
	},
	CompleteBounty = 500, 
	MoveNames = {
		Johnny = "GOLDEN SPIN NAIL", Gyro = "GOLDEN RECTANGLE", Diego = "DINOSAUR CRASH", PorkPie = "HOOK HARVEST",
		Sandman = "SOUND BARRIER", MountainTim = "LASSO CYCLONE", HotPants = "FLESH COCOON", Blackmore = "RAIN CURTAIN",
		Axl = "GUILT FLOOD", Valentine = "CORPSE BLESSING", DiegoAU = "REVOLVER", Josuke = "PLUNDER: SOUND", Tooru = "UNAVOIDABLE CALAMITY", Jodio = "HEAVY RAINFALL", JohnRod = "ROD SNAP", Ringo = "SECOND HAND", Jotaro = "ORA BARRAGE", Dio = "WRYYY", Joseph = "HAMON BEAT", Polnareff = "SWORD WHIRL", Josuke4 = "DORA BARRAGE", Kira = "CONTACT DETONATION", Okuyasu = "SPACE PULL", Rohan = "OPEN BOOK", Giorno = "LIFE BLOOM", Diavolo = "TIME SKIP", Jolyne = "STRING CAGE", WeatherReport = "THUNDERSTORM", Pucci = "MELTING DREAM",
		Miracle = "THE SAINT'S MIRACLE", 
	},
}
TuskConfig.Crews = {
	Enabled = true,
	MaxSize = 4,
	NameMax = 20,
	InviteTimeout = 30,
	Share = 0.25, 
	TagDistance = 90,
	RestoreDelay = 3,
	Colors = {
		Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 190, 50),
		Color3.fromRGB(170, 90, 220), Color3.fromRGB(240, 130, 180), Color3.fromRGB(60, 200, 200), Color3.fromRGB(240, 140, 50),
	},
}
TuskConfig.Defense = {
	BlockWalkSpeed = 0.45, 
	FrontOnly = true, 
	MaxMeter = 100, 
	MeterPerDamage = 4, 
	MeterRegen = 30, RegenDelay = 1.2, 
	GuardBreakStun = 1.0, GuardBreakLockout = 3, 
	ParryWindow = 0.22, 
	ParryStun = 1.0, 
	ParryRetry = 0.6, 
	DashCharges = 2, 
	DashCooldown = 2.2, 
	DashGap = 0.3, 
	DashSpeed = 80, DashTime = 0.21, 
	DashIFrames = 0.22, 
	DashCancelM1 = true, 
	PerfectDodgeWindow = 0.22, 
	PerfectDodgeRefund = true, 
	PerfectDodgeUlt = 8, 
	PerfectDodgeSlow = 0.5, PerfectDodgeSlowTime = 0.8, 
	CounterTime = 1.5, CounterMultiplier = 1.4, 
}
TuskConfig.DevilsPalm = {
	Enabled = true,
	Every = 480, 
	FirstAfter = 120, StudioFirstAfter = 20,
	Lasts = 240, 
	Radius = 24, 
	MinRadius = 150, MaxRadius = 360, 
	SlowInside = 0.85, 
	RockEvery = 1.4, RockWarn = 1.0, RockRadius = 5, RockDamage = 9,
	TrialTime = 15, 
	DrawCorpse = true, 
	Awakening = { 
		Time = 120, Damage = 1.15, Resist = 0.9, UltGain = 1.4,
		UltBonus = 50, 
		TuskAwaken = true, 
	},
}
TuskConfig.Diavolo = {
	M1 = { 
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.5, Stun = 0.5, Knockback = 6 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 46, Launch = 16, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Epitaph = { 
		Cooldown = 12, Window = 1.6,
		Damage = 11, Stun = 1.2, Knockback = 30,
	},
	Erase = { 
		Cooldown = 18, Time = 3,
		SpeedMultiplier = 1.45,
		ResultTime = 1.5, ResultDamage = 1.5, 
		SeenRadius = 60, 
	},
	HeartPunch = { 
		Cooldown = 12, MissCooldown = 3, Windup = 0.3,
		Range = 9, Cone = 70,
		Damage = 16, Stun = 1.2, Knockback = 34, Launch = 6,
		BleedTicks = 4, BleedEvery = 0.6, BleedDamage = 2,
	},
	Ultimate = { 
		Windup = 2.8, Radius = 40, MaxTargets = 4, Gap = 0.35, 
		Damage = 18, Stun = 1.3, Knockback = 40, Launch = 18,
	},
	CorpseSkip = { Distance = 26, Damage = 9, Stun = 0.8, Radius = 5 }, 
}
TuskConfig.DiegoAU = {
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 30, Launch = 26, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	StandGrab = { 
		Cooldown = 9, MissCooldown = 3, Windup = 0.2,
		Range = 14, Cone = 70,
		GrabDamage = 3, HoldTime = 0.9, 
		HoldPunches = 3, PunchDamage = 2, 
		ThrowDamage = 7, Knockback = 80, Launch = 30, Stun = 1,
		SplashDelay = 0.4, SplashRadius = 7, SplashDamage = 5, 
		WallCheck = 20, WallDamage = 5, WallStun = 0.8, 
	},
	StandBarrage = { 
		Cooldown = 12, Windup = 0.15,
		Duration = 1.6, Tick = 0.1,
		Damage = 0.9, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6, 
		WalkMultiplier = 0.6, 
		FinalDamage = 6, FinalKnockback = 50, FinalLaunch = 12, FinalStun = 0.6,
		ShockwaveRadius = 8, ShockwaveDamage = 3, 
	},
	KnifeThrow = { 
		Cooldown = 7, Windup = 0.18,
		Count = 3, Spread = 8, 
		FollowUpWindow = 1.5, 
		Speed = 150, Radius = 0.7, Range = 110,
		Damage = 4, Stun = 0.4, Knockback = 6,
		StoppedCount = 8, StoppedSpread = 7, StoppedCooldown = 2.5, 
	},
	Ultimate = { 
		Windup = 0.8,
		Duration = 6, 
		BotDuration = 4, 
		Range = 60, 
		SpeedMultiplier = 1.2, 
		ResetCooldowns = { "StandGrab", "KnifeThrow" }, 
	},
	Revolver = { 
		Draw = 0.35, Shots = 6, Every = 0.14,
		Damage = 5, Stun = 0.3, Knockback = 4, Speed = 260, Range = 140,
		LastShotDamage = 9, 
	},
}
TuskConfig.Dio = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 38, Launch = 18, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	VampireDrain = { 
		Cooldown = 12, MissCooldown = 3, Windup = 0.2,
		Range = 9, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.8,
		EndKnockback = 30, EndStun = 0.6,
	},
	StingyEyes = { 
		Cooldown = 9, Windup = 0.35,
		Length = 70, Width = 2.5,
		Damage = 10, Stun = 0.6, Knockback = 6,
	},
	Knives = { 
		Cooldown = 7, Windup = 0.15,
		Count = 5, Spread = 7, 
		StoppedCount = 10, StoppedSpread = 9, StoppedCooldown = 2, 
		Speed = 150, Radius = 0.7, Range = 110,
		Damage = 4, Stun = 0.35, Knockback = 5,
	},
	Ultimate = { 
		Windup = 2.8, 
		Duration = 5, BotDuration = 3.5,
		Range = 55,
		SpeedMultiplier = 1.2,
		ResetCooldowns = { "Knives", "StingyEyes" },
		RollerAt = 1.3, 
		RollerRange = 40, 
		RollerRadius = 9, RollerDamage = 22, RollerStun = 1.2, RollerKnockback = 30,
	},
	CorpseDrain = { Radius = 18, Damage = 7, Stun = 0.6, HealPerDamage = 0.6 }, 
}
TuskConfig.Emotes = {
	Enabled = true,
	Key = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonSelect,
	Cooldown = 1,
	List = { 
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
TuskConfig.Giorno = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.0, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 40, Launch = 16, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	MudaRush = { 
		Cooldown = 11, Windup = 0.15,
		Duration = 1.4, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6, WalkMultiplier = 0.55,
		FinalDamage = 9, FinalStun = 0.6, FinalKnockback = 60, FinalLaunch = 18,
	},
	Tree = { 
		Cooldown = 10, Windup = 0.3,
		Range = 34, Cone = 70, MissDistance = 16,
		Travel = 0.45, 
		Radius = 6, Damage = 11, Stun = 1.0, Launch = 46,
		TreeLife = 5, 
	},
	Overload = { 
		Cooldown = 13, MissCooldown = 3, Windup = 0.2,
		Range = 9, Cone = 75,
		Damage = 4, Stun = 0.4,
		Time = 3, SlowMultiplier = 0.25, 
		LateDamage = 15, LateStun = 0.9, 
	},
	Ultimate = { 
		Windup = 0.8, Radius = 28,
		GrabDamage = 4, HoldTime = 2.4, Tick = 0.4, BiteDamage = 2.5,
		Heal = 30,
		FinalDamage = 14, FinalStun = 0.8, FinalKnockback = 50, FinalLaunch = 40,
	},
	CorpseBloom = { Radius = 18, Damage = 8, Stun = 1.0, Heal = 12 }, 
}
TuskConfig.Horses = {
	Enabled = true,
	RideSpeed = 2.8, 
	Cooldown = 2, 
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
	Saddles = {
		{ Id = "Brown", Name = "BROWN", Price = 0, Color = Color3.fromRGB(96, 58, 32) },
		{ Id = "Black", Name = "BLACK", Price = 60, Color = Color3.fromRGB(28, 26, 26) },
		{ Id = "Tan", Name = "TAN", Price = 60, Color = Color3.fromRGB(190, 140, 90) },
		{ Id = "Red", Name = "RED", Price = 100, Color = Color3.fromRGB(150, 30, 30) },
		{ Id = "White", Name = "WHITE", Price = 100, Color = Color3.fromRGB(235, 230, 220) },
		{ Id = "Silver", Name = "SILVER", Price = 250, Color = Color3.fromRGB(190, 195, 205), Material = "Metal" },
	},
	Markings = {
		{ Id = "Blaze", Name = "BLAZE", Price = 0, Style = "Blaze" },
		{ Id = "None", Name = "PLAIN", Price = 0, Style = "None" },
		{ Id = "Star", Name = "STAR", Price = 40, Style = "Star" },
		{ Id = "Stripe", Name = "STRIPE", Price = 40, Style = "Stripe" },
		{ Id = "Bald", Name = "BALD FACE", Price = 60, Style = "Bald" },
	},
	Socks = {
		{ Id = "Two", Name = "TWO", Price = 0, Style = "Two" },
		{ Id = "None", Name = "NONE", Price = 0, Style = "None" },
		{ Id = "Front", Name = "FRONT", Price = 30, Style = "Front" },
		{ Id = "Back", Name = "BACK", Price = 30, Style = "Back" },
		{ Id = "Four", Name = "ALL FOUR", Price = 50, Style = "Four" },
	},
	NameMaxLength = 20, 
}
TuskConfig.Jodio = {
	SoakTime = 5, SoakBonus = 1.25,
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 36, Launch = 10, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	HeavyRain = { 
		Cooldown = 11, Windup = 0.25,
		Range = 55, Cone = 100, 
		Radius = 10, Time = 3, Tick = 0.3,
		Damage = 1.2, Stun = 0, 
		Pressure = 0.5, 
	},
	RainBullets = { 
		Cooldown = 7, Windup = 0.15,
		Count = 6, Gap = 0.07, Spread = 4, 
		Speed = 160, Radius = 0.9, Range = 90,
		Damage = 3, Stun = 0.25, Knockback = 3,
	},
	RainJet = { 
		Cooldown = 9, Windup = 0.12,
		Distance = 30, Travel = 0.3, Width = 7,
		Damage = 6, Stun = 0.6, Knockback = 24,
	},
	Ultimate = { 
		Windup = 0.8, Duration = 6, Radius = 35, Tick = 0.4,
		Damage = 2, Stun = 0, Pressure = 0.6,
		CrushDamage = 14, CrushStun = 1.2, CrushKnockback = 6, 
	},
	CorpseRain = { Radius = 20, Delay = 0.5, Damage = 9, Stun = 0.8 }, 
}
TuskConfig.JohnRod = {
	Pilot = {
		Range = 100, 
		Speed = 30, 
		MaxTime = 25, 
		Cooldown = 4, 
		HitBreaks = true, 
		FeedbackStun = 0.6,
	},
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85,
		Reach = 5, Size = Vector3.new(6, 6, 7),
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 36, Launch = 10 },
		},
	},
	Lash = { 
		Cooldown = 6, Windup = 0.15,
		Length = 16, Width = 4,
		Damage = 8, Stun = 0.6, Knockback = 22,
	},
	Snare = { 
		Cooldown = 11, Windup = 0.2,
		Range = 16, 
		Time = 1.6, Damage = 5, Stun = 0.3,
	},
	Ultimate = { 
		Windup = 0.6, Radius = 14, Time = 3, Tick = 0.5,
		TickDamage = 2, Slow = 0.15,
		SqueezeDamage = 13, SqueezeStun = 1.1, SqueezeKnockback = 8,
	},
	BotAuto = { Time = 5, StrikeRange = 6 },
	CorpseSnap = { Radius = 18, Damage = 8, Stun = 0.7 }, 
}
TuskConfig.Jolyne = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5.5, 8), HitboxForward = 4.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 44, Launch = 14, ShockwaveRadius = 6, AoeRadius = 7 },
		},
	},
	Lasso = { 
		Cooldown = 9, MissCooldown = 3, ZipCooldown = 5, Windup = 0.2,
		Range = 38, Width = 4,
		Damage = 4, Stun = 1.0,
		PullTime = 0.4, StopDistance = 4,
		PunchDamage = 8, PunchStun = 0.7, PunchKnockback = 22,
		MinZip = 8, ZipTime = 0.35,
	},
	Web = { 
		Cooldown = 15, Windup = 0.3,
		Forward = 9, Radius = 9, Time = 5, TickEvery = 0.5,
		CatchDamage = 6, CatchStun = 1.2, TickDamage = 1.2, Slow = 0.45,
	},
	Unravel = { 
		Cooldown = 10, Distance = 26, Time = 0.35, ExtraIFrames = 0.15,
		Width = 5, Damage = 9, Stun = 1.3, Knockback = 6,
	},
	Ultimate = { 
		Windup = 0.5, Range = 40, Cone = 120,
		BindDamage = 4, PullTime = 0.45, StopDistance = 3.5,
		Hits = 12, HitEvery = 0.11, HitDamage = 2.2,
		FinalDamage = 16, FinalStun = 1.2, FinalKnockback = 60, FinalLaunch = 24,
	},
	CorpseCage = { Radius = 16, Damage = 8, Stun = 1.4 }, 
}
TuskConfig.Joseph = {
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 36, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	HermitGrab = { 
		Cooldown = 9, MissCooldown = 3, Windup = 0.2,
		Range = 38, Width = 3.5,
		Damage = 6, Stun = 1.0, PullTime = 0.35, StopDistance = 3.5,
		ShockDamage = 4, 
	},
	HamonVines = { 
		Cooldown = 10, Windup = 0.3,
		Range = 22, Cone = 70,
		Damage = 9, Stun = 0.9, Knockback = 14,
	},
	Nigerundayo = { 
		Cooldown = 14, Time = 3.5, Speed = 1.7, IFrames = 0.5,
	},
	Ultimate = { 
		Windup = 0.6, Radius = 24,
		BindTime = 2.4, Tick = 0.4, TickDamage = 2.5,
		BlastDamage = 15, BlastStun = 1.2, BlastKnockback = 40, BlastLaunch = 16,
	},
	CorpseHamon = { Radius = 16, Damage = 8, Stun = 1.0 }, 
}
TuskConfig.Josuke = {
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.5, Knockback = 40, Launch = 12, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	PlunderFriction = { 
		Cooldown = 8, Windup = 0.2,
		Speed = 75, Radius = 1.3, Range = 85,
		Damage = 5, Stun = 0.3, Knockback = 28, 
		Time = 3.5, 
		Grip = 0.8, 
	},
	PlunderSight = { 
		Cooldown = 14, Windup = 0.2,
		Speed = 60, Radius = 1.3, Range = 70,
		Damage = 4, Stun = 0.3,
		Time = 3,
	},
	BubbleMines = { 
		Cooldown = 12, Windup = 0.25,
		Count = 6, Spread = 9, 
		Life = 8, Trigger = 3.5,
		Damage = 6, Stun = 0.6, Knockback = 20,
	},
	Ultimate = { 
		Windup = 1.0,
		Speed = 55, Radius = 1.6, Range = 150,
		Damage = 30, Stun = 1.0, Knockback = 45, Launch = 15,
	},
	CorpseSilence = { Radius = 20, Time = 3.5, Damage = 5 }, 
}
TuskConfig.Josuke4 = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.7, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.7, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 42, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	DoraRush = { 
		Cooldown = 11, Windup = 0.15,
		Duration = 1.4, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6,
		WalkMultiplier = 0.55,
		FinalDamage = 8, FinalKnockback = 70, FinalLaunch = 12, FinalStun = 0.7, 
		ShockwaveRadius = 8, ShockwaveDamage = 3,
	},
	RockFusion = { 
		Cooldown = 13, MissCooldown = 3, Windup = 0.25,
		Range = 9, Cone = 80,
		Damage = 7, 
		EncaseTime = 2.2, 
		BurstDamage = 7, BurstKnockback = 40, BurstLaunch = 10, 
	},
	HomingShard = { 
		Cooldown = 8, Windup = 0.25,
		LockRange = 90, Cone = 120, 
		Speed = 75, Turn = 7, 
		Life = 2.2, HitRadius = 3,
		Damage = 8, Stun = 0.6, Knockback = 10,
	},
	Ultimate = { 
		Windup = 0.9,
		Duration = 10, BotDuration = 7,
		DamageMultiplier = 1.3,
		SpeedMultiplier = 1.2,
		ShoutRadius = 14, ShoutDamage = 6, ShoutKnockback = 45, 
		ResetCooldowns = { "DoraRush", "RockFusion" },
	},
	CorpseDora = { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }, 
}
TuskConfig.Jotaro = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 42, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	OraRush = { 
		Cooldown = 11, Windup = 0.15,
		Duration = 1.5, Tick = 0.09,
		Damage = 0.95, Stun = 0.35, Knockback = 0,
		HitboxSize = Vector3.new(6, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Drag = 6,
		WalkMultiplier = 0.55,
		FinalDamage = 8, FinalKnockback = 70, FinalLaunch = 14, FinalStun = 0.7, 
		ShockwaveRadius = 8, ShockwaveDamage = 3,
	},
	StarFinger = { 
		Cooldown = 7, Windup = 0.2,
		Length = 22, Width = 3.5,
		Damage = 9, Stun = 0.7, Knockback = 14,
	},
	BearingShot = { 
		Cooldown = 6, Windup = 0.18,
		Range = 100, Width = 3,
		Damage = 7, Stun = 0.5, Knockback = 8,
	},
	Ultimate = { 
		Windup = 2.6, 
		Duration = 5, BotDuration = 3.5,
		Range = 55,
		SpeedMultiplier = 1.15,
		ResetCooldowns = { "OraRush", "StarFinger" }, 
	},
	CorpseOra = { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }, 
}
TuskConfig.Kars = {
	M1 = { 
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.06,
		HitboxSize = Vector3.new(6, 5, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 30, Launch = 22, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	BladeDash = { 
		Cooldown = 9, Windup = 0.18, Distance = 26, Width = 5,
		Damage = 11, Stun = 0.8, Knockback = 14,
	},
	Absorb = { 
		Cooldown = 13, MissCooldown = 3, Windup = 0.2, Range = 8, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.9,
		EndKnockback = 32, EndStun = 0.6,
	},
	Ambush = { 
		Cooldown = 12, MissCooldown = 3, Windup = 0.45, Range = 40, Cone = 80, Behind = 3,
		Damage = 10, Stun = 0.9, Launch = 26, Knockback = 8,
	},
	Ultimate = { 
		Windup = 2.2, 
		Radius = 13, Time = 3, Tick = 0.25, TickDamage = 2.5, Pull = 6,
		BurstDamage = 14, BurstStun = 1.1, BurstKnockback = 46, BurstLaunch = 18,
	},
	Stone = { 
		FirstSpawn = 10, Respawn = 150, CutsceneTime = 8,
		Channel = 3, 
		ChannelRange = 14,
		ChannelSlow = 0.6, 
		BreakDamage = 8, 
		BreakByNPCs = false, 
		RetryDelay = 2, 
		Guardians = 1, GuardianHealth = 150, 
		GuardianLeash = 45,
		Bounty = 300, 
		UltimateBounty = 300, 
	},
}
TuskConfig.Kira = {
	M1 = { 
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.0, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.0, Stun = 0.55, Knockback = 40, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	FirstBomb = { 
		Windup = 0.2, Range = 8, Cone = 80,
		TouchDamage = 3, TouchStun = 0.3,
		PrimeTime = 8, 
		Damage = 15, Knockback = 50, Launch = 14, Stun = 0.8, 
		SplashRadius = 7, SplashDamage = 5, 
		Cooldown = 12, 
		MissCooldown = 2, FizzleCooldown = 5,
	},
	SheerHeartAttack = { 
		Cooldown = 16, Windup = 0.3,
		Speed = 24, SeekRange = 70, Life = 8,
		HitRadius = 3.5, ExplodeRadius = 9,
		Damage = 12, Knockback = 40, Launch = 12, Stun = 0.7,
	},
	StrayCat = { 
		Cooldown = 9, Windup = 0.25,
		Count = 3, Spread = 14, Speed = 18, Life = 3,
		HitRadius = 3, ExplodeRadius = 6,
		Damage = 7, Knockback = 25, Stun = 0.5,
	},
	Ultimate = { 
		Windup = 0.8,
		Range = 45, Delay = 3,
		Damage = 18, Knockback = 30, Launch = 10, Stun = 1.0,
		RewindHealth = true, RewindPosition = true,
	},
	CorpseBlast = { Radius = 15, Damage = 10, Stun = 0.7, Knockback = 40 }, 
}
TuskConfig.Okuyasu = {
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.9, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.9, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.3, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.8, Stun = 0.6, Knockback = 44, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	Erase = { 
		Cooldown = 10, Windup = 0.35,
		HitboxSize = Vector3.new(8, 6, 7), HitboxForward = 4, MaxTargets = 4,
		Damage = 13, Stun = 0.7, Knockback = 6,
	},
	ErasePull = { 
		Cooldown = 11, MissCooldown = 3, Windup = 0.3,
		Range = 40, Cone = 50,
		Damage = 4, Stun = 0.9, 
		PullTo = 4, 
	},
	EraseDash = { 
		Cooldown = 7, Windup = 0.12,
		Distance = 26, IFrames = 0.3,
	},
	Ultimate = { 
		Windup = 0.6,
		Swipes = 6, Gap = 0.24,
		HitboxSize = Vector3.new(14, 7, 14), HitboxForward = 6, MaxTargets = 6,
		Damage = 4, Stun = 0.5, Pull = 0.6, 
		FinalDamage = 18, FinalKnockback = 60, FinalLaunch = 16,
	},
	CorpsePull = { Radius = 26, Damage = 6, Stun = 0.8 }, 
}
TuskConfig.Polnareff = {
	M1 = { 
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.06,
		HitboxSize = Vector3.new(4, 5, 8), HitboxForward = 4.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.4, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.4, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 40, Launch = 8, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	M1ArmorOff = { 
		Interval = 0.16, ResetAfter = 1.0, EndLag = 0.55, Windup = 0.04,
		HitboxSize = Vector3.new(4, 5, 8), HitboxForward = 4.2, MaxTargets = 3,
		Hits = {
			{ Damage = 3.2, Stun = 0.35, Knockback = 3 },
			{ Damage = 3.2, Stun = 0.35, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.4, Knockback = 5 },
			{ Damage = 6.5, Stun = 0.5, Knockback = 40, Launch = 8, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	HoraRush = { 
		Cooldown = 11, Windup = 0.12,
		Duration = 1.4, Tick = 0.08,
		Damage = 0.9, Stun = 0.3, Knockback = 0,
		HitboxSize = Vector3.new(5, 6, 8), HitboxForward = 4.5, MaxTargets = 4,
		Drag = 6, WalkMultiplier = 0.6,
		FinalDamage = 7, FinalKnockback = 55, FinalLaunch = 10, FinalStun = 0.6,
		ShockwaveRadius = 7, ShockwaveDamage = 3,
	},
	ArmorOff = { 
		Cooldown = 20, Time = 8, Speed = 1.35,
	},
	RapierShot = { 
		Cooldown = 7, Windup = 0.25,
		Range = 85, Width = 3,
		Damage = 11, Stun = 0.6, Knockback = 18,
	},
	Ultimate = { 
		Windup = 0.5, Range = 30, Cone = 140, 
		Radius = 10, Images = 7,
		Duration = 2.2, Tick = 0.15, TickDamage = 1.4, TickStun = 0.25,
		FinalDamage = 12, FinalStun = 1.0, FinalKnockback = 45, FinalLaunch = 14,
	},
	CorpseWhirl = { Radius = 14, Damage = 9, Stun = 0.7 }, 
}
TuskConfig.Progression = {
	Mode = "Awaken",
	ResetOnDeath = true, 
	StudioMenu = false, 
	DefaultAct = 1,
	AutoEquip = true, 
	ShowSelectionMenu = true,
	IsUnlocked = nil, 
	SwitchCooldown = 3, 
}
TuskConfig.Pucci = {
	M1 = { 
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 46, Launch = 15, ShockwaveRadius = 6.5, AoeRadius = 6.5 },
		},
	},
	StandDisc = { 
		Cooldown = 16, MissCooldown = 3, Windup = 0.3,
		Range = 10, Cone = 70,
		Damage = 8, Stun = 0.8, Knockback = 12, Silence = 4,
	},
	Fog = { 
		Cooldown = 18, Radius = 16, Time = 5, TickEvery = 0.5,
		TickDamage = 1.5, Slow = 0.6,
	},
	Command = { 
		Cooldown = 12, MissCooldown = 3, Windup = 0.25,
		Range = 14, Cone = 70,
		Damage = 7, Stun = 1.8,
	},
	Ultimate = { 
		Windup = 0.8, Range = 16, Cone = 90,
		Damage = 22, Stun = 1.2, Knockback = 30, Launch = 10,
		Silence = 8, Slow = 0.55,
	},
	CorpseDream = { Radius = 18, Damage = 6, Stun = 1.2 }, 
}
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
TuskConfig.Race = {
	Enabled = true,
	Every = 600, 
	FirstAfter = 120, 
	StudioFirstAfter = 20, 
	EntryTime = 45, 
	Countdown = 4, 
	TimeLimit = 420, 
	FinishGrace = 40, 
	Start = Vector3.new(0, 0, 118), 
	StartFacing = Vector3.new(0, 0, -1), 
	GridColumns = 4, GridSpacing = 4.5, GridRowGap = 7, 
	Checkpoints = {
		Vector3.new(0, 0, -90), 
		Vector3.new(0, 0, -262), 
		Vector3.new(-100, 0, -250), 
		Vector3.new(-200, 0, -170), 
		Vector3.new(-290, 0, -90), 
		Vector3.new(-340, 0, 60), 
		Vector3.new(-320, 0, 200), 
		Vector3.new(-260, 0, 330), 
		Vector3.new(-100, 0, 360), 
		Vector3.new(50, 0, 330), 
		Vector3.new(200, 0, 330), 
		Vector3.new(330, 0, 300), 
		Vector3.new(350, 0, 150), 
		Vector3.new(340, 0, -60), 
		Vector3.new(320, 0, -230), 
		Vector3.new(200, 0, -190), 
		Vector3.new(185, 0, -40), 
		Vector3.new(160, 0, 110), 
		Vector3.new(130, 0, 165), 
		Vector3.new(45, 0, 175), 
	},
	Stages = {
		{ Name = "SAN DIEGO BEACH", Tagline = "The 15 km sprint off the beach", Start = Vector3.new(0, 0, 118), Gates = { Vector3.new(0, 0, -52), Vector3.new(0, 0, -260) } }, 
		{ Name = "ARIZONA DESERT", Tagline = "Across the desert to Monument Valley", Start = Vector3.new(0, 0, -262), Gates = { Vector3.new(48, 0, -268), Vector3.new(148, 0, -332), Vector3.new(204, 0, -228), Vector3.new(236, 0, -204), Vector3.new(312, 0, -184), Vector3.new(332, 0, -40) } }, 
		{ Name = "ROCKY MOUNTAINS", Tagline = "Up through the Rockies", Start = Vector3.new(330, 0, -40), Gates = { Vector3.new(308, 0, -80), Vector3.new(252, 0, -104), Vector3.new(180, 0, -120), Vector3.new(96, 0, -204), Vector3.new(52, 0, -208), Vector3.new(32, 0, -252), Vector3.new(-148, 0, -280), Vector3.new(-180, 0, -236), Vector3.new(-228, 0, -172) } }, 
		{ Name = "GREAT PLAINS", Tagline = "The long flat run across the prairie", Start = Vector3.new(-230, 0, -170), Gates = { Vector3.new(-324, 0, -60), Vector3.new(-332, 0, 132), Vector3.new(-200, 0, 180) } }, 
		{ Name = "MISSISSIPPI RIVER", Tagline = "Over the bridge and up the far bank", Start = Vector3.new(-200, 0, 180), Gates = { Vector3.new(-60, 0, 228), Vector3.new(-8, 0, 252), Vector3.new(0, 0, 332), Vector3.new(-180, 0, 332) } }, 
		{ Name = "LAKE MICHIGAN", Tagline = "Along the northern shore", Start = Vector3.new(-180, 0, 330), Gates = { Vector3.new(-60, 0, 348), Vector3.new(60, 0, 356), Vector3.new(172, 0, 344) } }, 
		{ Name = "PHILADELPHIA", Tagline = "Back over the river and east", Start = Vector3.new(170, 0, 345), Gates = { Vector3.new(0, 0, 336), Vector3.new(0, 0, 252), Vector3.new(120, 0, 184), Vector3.new(348, 0, 140) } }, 
		{ Name = "NEW JERSEY", Tagline = "Down the east side, almost home", Start = Vector3.new(350, 0, 140), Gates = { Vector3.new(348, 0, -28), Vector3.new(332, 0, -160), Vector3.new(172, 0, -108), Vector3.new(136, 0, -52), Vector3.new(100, 0, 20) } }, 
		{ Name = "NEW YORK", Tagline = "The final stage: to the finish line", Start = Vector3.new(100, 0, 20), Gates = { Vector3.new(172, 0, 60), Vector3.new(228, 0, 104), Vector3.new(120, 0, 148), Vector3.new(44, 0, 176) } }, 
	},
	Map = { Enabled = true, Origin = Vector3.new(6000, 0, 0), GateEvery = 260, WaterSlow = 0.45 },
	StagePoints = { 100, 70, 50, 40, 30, 25, 20, 15, 10, 5 }, 
	StageWinnerCash = 50, 
	StageRest = 6, 
	StageTimeLimit = 150, 
	StageGrace = 25, 
	GateWidth = 34, 
	FinishRadius = 24, FinishNeeds = 0.8,
	Obstacles = {
		Seed = 77, Spacing = 160, 
		CreekWidth = 44, CreekDepth = 12, CreekSlow = 0.45,
		ShortcutBend = 22, 
		ShortcutGap = 16, ShortcutHeight = 5, QuicksandSlow = 0.3,
		OnRoute = 70, 
		JockeyMiss = 0.12, 
	},
	HorseSpeed = 3.2, 
	Coats = { 
		{ Color3.fromRGB(120, 76, 44), Color3.fromRGB(40, 26, 18) }, 
		{ Color3.fromRGB(40, 36, 36), Color3.fromRGB(18, 16, 16) }, 
		{ Color3.fromRGB(226, 222, 212), Color3.fromRGB(180, 176, 168) }, 
		{ Color3.fromRGB(170, 90, 44), Color3.fromRGB(130, 64, 30) }, 
		{ Color3.fromRGB(214, 176, 110), Color3.fromRGB(245, 236, 210) }, 
		{ Color3.fromRGB(150, 110, 80), Color3.fromRGB(240, 238, 230) }, 
	},
	NPCRacers = 7,
	SandmanOnFoot = true, 
	NPCNames = { "Dusty Pete", "Sandstorm Sally", "Iron Hoof Ike", "Lucky Lou", "Prairie Pat", "Cactus Jack", "Two-Spur Tom", "Rattlesnake Rosa", "Big Sky Hank", "Whiskey Jim" },
	NPCSkill = { 0.88, 1.0 }, 
	NPCHealth = 120,
	Prizes = { 500, 250, 150 },
	FinishPrize = 50,
	WinnerCorpsePart = true, 
	Gallop = {
		Speed = 1.35, 
		Drain = 18, 
		Regen = 11, 
		RegenDelay = 0.8, 
		WindedUntil = 40, 
	},
	Carrots = { PerLeg = 1, Every = 320, Radius = 7, Refill = 45, Boost = 1.2, BoostTime = 1.5, Respawn = 10 }, 
	Hurdles = { Every = 2, MinLeg = 70, Spacing = 220, Width = 30, Clearance = 4.2, StumbleSlow = 0.4, StumbleTime = 1.2, StumbleStamina = 20, ClearStamina = 5, JockeyMiss = 0.05 },
	ReturnPenalty = 3, ReturnCooldown = 8,
	Jockey = {
		StaminaDrain = 1.3, StaminaRegen = 0.75,
		GallopAbove = 60, StopBelow = 25,
		SprintFrom = 0.85, SprintAbove = 40,
		CarrotBelow = 55, CarrotReach = 35,
		CatchUpBehind = 250, CatchUp = 1.0, 
		Lane = 4, 
		CornerCut = 12, 
		FightFromStage = 2, Defenders = 3, Brawlers = 0.5,
		GrudgeTime = 25, GrudgeRange = 40,
		SeekRange = 18, FightRange = 9, FightEvery = { 2.5, 4.5 },
		Damage = 6, Stun = 0.45, Knockback = 26,
	},
}
TuskConfig.Raid = {
	Enabled = true,
	PickTime = 10, 
	LaunchCountdown = 3, 
	MaxParty = 12,
	InviteTimeout = 30,
	BossName = "VAMPIRE DIO",
	BossHealth = 900, HealthPerPlayer = 500, 
	BossScale = 1.45,
	BossWalkSpeed = 17,
	TimeLimit = 600, 
	Minions = { 2, 4 }, 
	MinionHealth = 90,
	LineupTime = 4, 
	Reward = 400, 
	ArenaOrigin = Vector3.new(-6000, 0, 0), 
	TrainOrigin = Vector3.new(-6000, 0, -3000), 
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
			Health = 750, HealthPerPlayer = 350, WalkSpeed = 15,
			Minions = { 1, 2 }, 
			ChargeUlt = false, 
		},
	},
	SoloAlly = true, 
	AllyHealth = 700,
	Boss = { 
		EyesRange = 70, EyesEvery = 7, EyesWindup = 0.75, EyesLength = 80, EyesWidth = 3, EyesDamage = 28, 
		FreezeRange = 13, FreezeEvery = 9, FreezeWindup = 0.8, FreezeRadius = 14, FreezeDamage = 20, FreezeStun = 1.8, 
		DrainRange = 26, DrainEvery = 11, DrainDamage = 22, DrainHeal = 50, 
		EnragedCooldown = 0.65,
	},
	Valentine = { 
		HopRange = 40, HopEvery = 11, HopWindup = 1.1, HopDamage = 16, 
		ClonesEvery = 24, ClonesCount = 1, CloneHealth = 100, 
		LoveTrainEvery = 26, LoveTrainTime = 3, LoveTrainKeep = 0.5, 
		EnragedCooldown = 0.85,
	},
	Ally = { 
		WalkSpeed = 19, OverdriveRange = 9, OverdriveEvery = 4.5, OverdriveDamage = 30, 
	},
	DeathCutscene = 5, 
	VictoryStay = 8, 
}
TuskConfig.RequiemArrow = {
	Enabled = true,
	Every = 300, 
	FirstAfter = 60, 
	HoldTime = 1.5, 
	HighlightTime = 5, 
	Radius = 360, 
	MaxHeight = 10, 
	Blessing = {
		Time = 90,
		Damage = 1.2, 
		Resist = 0.8, 
		Speed = 1.15,
		UltGain = 1.5,
	},
	Bounty = 250, 
}
TuskConfig.Ringo = {
	Rewind = 6, 
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.5, Knockback = 34, Launch = 8, ShockwaveRadius = 6 },
		},
	},
	SixSeconds = { 
		Cooldown = 18,
		Windup = 0.35, 
		MaxDistance = 140, 
		DazeRadius = 25, 
		DazeTime = 0.9, 
		EnemyMaxDistance = 60, 
	},
	QuickDraw = { 
		Cooldown = 5, Windup = 0.22,
		Range = 90, Width = 3,
		Damage = 9, Stun = 0.55, Knockback = 10,
	},
	Counter = { 
		Cooldown = 12, Window = 1.0,
		Behind = 4, Damage = 10, Stun = 0.9, Knockback = 24,
		WhiffLag = 0.35, 
	},
	Ultimate = { 
		Windup = 0.6, Duration = 6,
		EchoMultiplier = 1.0, MaxEchoes = 14, EchoGap = 0.08,
		EchoDazeTime = 0.6,
		Speed = 1.15, 
	},
	CorpseRewind = { Radius = 20, Damage = 7, Stun = 1.2 }, 
}
TuskConfig.Rohan = {
	M1 = { 
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.9, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.0, Stun = 0.55, Knockback = 40, Launch = 14, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	OpenBook = { 
		Cooldown = 10, MissCooldown = 3, Windup = 0.3,
		Range = 12, Cone = 80,
		Damage = 6, BookTime = 1.8, 
		ReadableTime = 7, 
	},
	CantAttack = { 
		Cooldown = 12, Range = 40,
		Time = 7,
		SilenceTime = 2, 
	},
	FlyBack = { 
		Cooldown = 9, Range = 40, TouchRange = 8, Windup = 0.2,
		Damage = 9, Knockback = 110, Launch = 22, Stun = 0.9,
	},
	Ultimate = { 
		Windup = 0.8,
		Radius = 30,
		Damage = 10, BookTime = 3,
		CantAttackTime = 6,
	},
	CorpseBook = { Radius = 18, Damage = 7, Stun = 1.2 }, 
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
TuskConfig.Save = {
	Enabled = true,
	StoreName = "SpinPlayerData_v1", 
	AutosaveEvery = 120, 
	Retries = 3,
}
TuskConfig.ShopBalls = {
	Steel = { 
		Speed = 120, Radius = 1.2, Range = 150,
		Damage = 14, Stun = 0.7, Knockback = 30,
	},
	Wrecking = { 
		Speed = 85, Radius = 1.3, Range = 130,
		Damage = 8, 
		BlastRadius = 11, BlastDamage = 12, BlastKnockback = 45, BlastLaunch = 16, BlastStun = 0.8,
	},
	GyroBoost = { Time = 60, Damage = 1.2, Speed = 1.1, Cooldown = 0.75 }, 
}
TuskConfig.Sneak = {
	NoticeRange = 12,
	NoticeMemory = 3, 
	AmbushMultiplier = 1.5, AmbushWindow = 1.0,
	FadeStart = 12, FadeEnd = 40, MaxFade = 0.85, 
	HiddenFromBounty = 30,
	WalkSpeedMultiplier = 0.45,
	MaxDuration = 15, 
	Cooldown = 4, 
	CameraDrop = 1.4, 
	Attack = { 
		Cooldown = 12,
		FailCooldown = 2, 
		Range = 35,
		ConeDegrees = 75, 
		BurrowTime = 0.7, 
		WarningTime = 0.45, 
		EmergeDistance = 3.5, 
		MaxTargetDrift = 14, 
		HitRadius = 7,
		Damage = 12,
		Stun = 0.6,
		Knockback = 18,
		Launch = 38, 
	},
}
TuskConfig.StandBots = {
	Enabled = true,
	Count = 20, 
	Characters = { "Johnny", "Gyro", "Diego", "PorkPie", "Sandman", "MountainTim", "HotPants", "Blackmore", "Axl", "Ringo", "Valentine", "DiegoAU", "Josuke", "Tooru", "Jodio", "JohnRod", "Jotaro", "Dio", "Joseph", "Polnareff", "Josuke4", "Kira", "Okuyasu", "Rohan", "Giorno", "Diavolo", "Jolyne", "WeatherReport", "Pucci" },
	CorpseSeekRange = 60, 
	CorpseSeekDelay = 120, 
	CorpseFreshTime = 90, 
	CorpseSeekEvery = 15, 
	CorpseSeekChance = 0.3, 
	CorpseMaxPerBot = 1, 
	CorpseMaxForBots = 3, 
	CorpsePickupTime = 2.5, 
	CorpseMoveChance = 0.12, 
	RainWalkChance = 0.05, 
	Health = 200,
	WalkSpeed = 15,
	Spots = {
		Vector3.new(280, 0, 180), 
		Vector3.new(-260, 0, 110), 
		Vector3.new(-140, 0, -310), 
		Vector3.new(110, 0, 40), 
		Vector3.new(-30, 0, 280), 
		Vector3.new(230, 0, -370), 
		Vector3.new(-340, 0, -130), 
		Vector3.new(260, 0, 380), 
		Vector3.new(-120, 0, -160), 
		Vector3.new(380, 0, -230), 
		Vector3.new(-300, 0, 380), 
		Vector3.new(-380, 0, 220), 
		Vector3.new(-190, 0, -380), 
		Vector3.new(110, 0, 380), 
		Vector3.new(380, 0, 290), 
		Vector3.new(400, 0, -380), 
		Vector3.new(400, 0, 130), 
		Vector3.new(20, 0, 410), 
		Vector3.new(-60, 0, -420), 
		Vector3.new(420, 0, -120), 
	},
	Distance = 70, 
	Spacing = 14, 
	AggroRange = 60, 
	LeashRange = 120, 
	AttackRange = 6, 
	AbilityRange = 35, AbilityEvery = 2.5, 
	BlockChance = 0.05, DashChance = 0.06, 
	RespawnTime = 10,
	StartDelay = 3,
	ThinkEvery = 0.15,
}
TuskConfig.StandModels = {
	[1] = {
		AssetId = 0, 
		Style = "Model", 
		Height = 3.2,
		Rotation = Vector3.new(0, 0, 0),
	},
	[2] = { AssetId = 0, Height = 3.6, Rotation = Vector3.new(0, 0, 0) },
	[3] = { AssetId = 0, Height = 4.6, Rotation = Vector3.new(0, 0, 0) },
	[4] = { AssetId = 0, Height = 6, Rotation = Vector3.new(0, 0, 0) },
}
TuskConfig.Tooru = {
	Passive = {
		Range = 32, MinDistance = 6, 
		ApproachSpeed = 11, 
		Every = 5, 
		Radius = 4.5, Damage = 3, Stun = 0.4, Knockback = 8,
	},
	M1 = { 
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.09,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 7, Stun = 0.55, Knockback = 38, Launch = 10, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
		CursedBonus = { Every = 1.2, Damage = 3, Stun = 0.3 }, 
	},
	Debris = { 
		Cooldown = 8, Windup = 0.15,
		Range = 70, Cone = 100, 
		Drops = 3, Gap = 0.45, 
		Follow = 0.55, 
		Lock = 0.4, 
		Radius = 6, Damage = 5, Stun = 0.5, Knockback = 6,
		LastDamage = 9, LastStun = 0.9, LastKnockback = 20, LastLaunch = 10, 
	},
	Curse = { 
		Cooldown = 13, Windup = 0.25,
		Range = 45, Cone = 140, MaxTargets = 4,
		Time = 6, 
		Slow = 0.8, 
		ApproachSpeed = 5, 
		Every = 0.9, 
		Damage = 4, Stun = 0.5, Knockback = 14,
	},
	Appear = { 
		Cooldown = 10, Windup = 0.2,
		Range = 50, 
		Delay = 0.45, 
		Radius = 6, Damage = 8, Stun = 1.0, Knockback = 8, Launch = 6,
		SwapWindow = 2.5, 
		SwapIFrames = 0.35,
	},
	Ultimate = { 
		Windup = 0.7, Duration = 7,
		ReflectDamage = 6, ReflectStun = 0.8, ReflectEvery = 0.8, 
		Range = 45, ApproachSpeed = 4, 
		Damage = 7, Stun = 0.6, Knockback = 16, Every = 1.2, 
		Storm = { Delay = 0.7, Radius = 6, Damage = 12, Stun = 1.0, Knockback = 30, Launch = 18 }, 
	},
	CorpseCalamity = { Radius = 24, Delay = 0.6, Damage = 8, Stun = 0.7, Knockback = 12 }, 
}
TuskConfig.Ultimate = {
	MaxMeter = 100,
	GainPerDamage = 0.9, 
	GainByAct = { 1, 0.7, 0.5, 0.45 },
	MinSecondsPerAct = 0,
	StudioStartFull = false, 
	StudioRefill = false, 
	NoGainAfterUse = 10,
}
TuskConfig.VoidRescue = {
	Enabled = true,
	Every = 0.25,
	LowestY = -150, 
	HighestY = 3000,
	MaxDistance = 20000, 
}
TuskConfig.Weather = {
	Enabled = true,
	RainEvery = 300, 
	RainDuration = 60, 
	FirstRainAfter = 300, 
	StudioFirstRainAfter = 15, 
}
TuskConfig.WeatherReport = {
	M1 = { 
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 7 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 58, Launch = 12, ShockwaveRadius = 7, AoeRadius = 7.5 },
		},
	},
	Lightning = { 
		Cooldown = 10, MissCooldown = 3, Windup = 0.45,
		Range = 45, Cone = 80,
		Damage = 12, Stun = 1.0, Knockback = 10,
		RainMultiplier = 1.5, ChainRange = 14, ChainDamage = 9,
	},
	CloudSuit = { 
		Cooldown = 16, Time = 5, Resist = 0.55,
	},
	Cyclone = { 
		Cooldown = 11, Windup = 0.25,
		Distance = 32, Time = 1.1, Radius = 5.5,
		Damage = 9, Stun = 0.9, Knockback = 26, Launch = 30,
	},
	Ultimate = { 
		Windup = 1.0, Radius = 55,
		Damage = 6, Stun = 0.8,
		Time = 6, Slow = 0.35, TickEvery = 0.5, TickDamage = 2,
		RainTime = 25,
	},
	CorpseStorm = { Radius = 20, Damage = 9, Stun = 1.0 }, 
}
		return TuskConfig
	end)()
	local warned = false
	__withTuskDefaults = function(cfg)
		if type(cfg) ~= "table" then
			return defaults
		end
		for k, v in pairs(defaults) do
			if cfg[k] == nil then
				cfg[k] = v
				if not warned then
					warned = true
					warn("[Spin] ReplicatedStorage.TuskConfig is older than this script (it has no TuskConfig." .. tostring(k) .. "). Using the defaults built into the script for now: replace TuskConfig with the newest version.")
				end
			end
		end
		return cfg
	end
end
local __loaded = {}
local function __hasModule(name)
	return __modules[name] ~= nil
end
local function __require(name)
	local value = __loaded[name]
	if value == nil then
		local loader = __modules[name]
		assert(loader, "[Spin] missing bundled module: " .. tostring(name))
		value = loader()
		__loaded[name] = value
	end
	return value
end

__modules["ArrowService"] = function()


local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local ArrowService = {}
ArrowService.OnTaken = {}
ArrowService.OnSpawned = {}
ArrowService.OnVanished = {}
local cfg = TuskConfig.RequiemArrow or {}
local S 
local current 
local rng = Random.new()
local WorldFX

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("RequiemArrow", data)
end

function ArrowService.current()
	return current
end

function ArrowService.isOut()
	return current ~= nil and current.Model ~= nil and current.Model.Parent ~= nil
end

local GOLD = Color3.fromRGB(222, 178, 66)
local GOLD_DARK = Color3.fromRGB(164, 120, 38)
local GOLD_LIGHT = Color3.fromRGB(246, 214, 120)
local WOOD = Color3.fromRGB(92, 58, 34)
local BIND = Color3.fromRGB(56, 36, 24)
local GEM = Color3.fromRGB(120, 60, 176)
local FEATHER = Color3.fromRGB(236, 230, 214)
local STRIPE = Color3.fromRGB(120, 84, 52)
local SAND = Color3.fromRGB(206, 176, 128)

local function part(model, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.CastShadow = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

local function egg(model, name, size, cf, color, material)
	local p = part(model, name, size, cf, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function band(model, base, y, d, h, color, material)
	return part(model, "Band", Vector3.new(h, d, d), base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), color, material or Enum.Material.Metal, Enum.PartType.Cylinder)
end

local function buildArrow(at)
	local model = Instance.new("Model")
	model.Name = "RequiemArrow"
	local base = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0) * CFrame.Angles(math.rad(-26), 0, 0) * CFrame.new(0, 0.5, 0)
	local metal = Enum.Material.Metal

	local shaft = part(model, "Shaft", Vector3.new(0.14, 3.3, 0.14), base * CFrame.new(0, 2.55, 0), WOOD, Enum.Material.Wood, nil)
	model.PrimaryPart = shaft
	band(model, base, 1.0, 0.26, 0.22, GOLD) 
	band(model, base, 1.14, 0.3, 0.05, GOLD_LIGHT)
	band(model, base, 1.5, 0.2, 0.06, GOLD)
	for k = 0, 5 do
		band(model, base, 2.3 + k * 0.1, 0.18, 0.06, BIND, Enum.Material.Fabric)
	end
	band(model, base, 3.35, 0.2, 0.06, GOLD)

	local widths = { 0.1, 0.26, 0.42, 0.56, 0.66, 0.7, 0.64, 0.54 }
	for k, w in ipairs(widths) do
		part(model, "Blade", Vector3.new(w, 0.15, 0.08), base * CFrame.new(0, -0.5 + (k - 1) * 0.14, 0), k % 2 == 0 and GOLD or GOLD_LIGHT, metal)
	end
	part(model, "Ridge", Vector3.new(0.07, 1.0, 0.11), base * CFrame.new(0, 0.05, 0), GOLD_DARK, metal)
	for _, side in ipairs({ -1, 1 }) do
		part(model, "Barb", Vector3.new(0.12, 0.42, 0.08), base * CFrame.new(side * 0.36, 0.58, 0) * CFrame.Angles(0, 0, side * 0.55), GOLD, metal)
		part(model, "Engraving", Vector3.new(0.03, 0.55, 0.075), base * CFrame.new(side * 0.13, 0.12, 0) * CFrame.Angles(0, 0, side * -0.18), GOLD_DARK, metal)
	end

	for _, face in ipairs({ -1, 1 }) do
		local f = base * CFrame.new(0, 0.74, face * 0.1)
		egg(model, "ScarabBody", Vector3.new(0.34, 0.46, 0.2), f, GOLD_DARK, metal)
		for _, side in ipairs({ -1, 1 }) do
			egg(model, "WingCase", Vector3.new(0.17, 0.38, 0.12), f * CFrame.new(side * 0.085, -0.03, face * 0.06), GOLD, metal)
			for leg = -1, 1 do
				part(model, "Leg", Vector3.new(0.18, 0.035, 0.035), f * CFrame.new(side * 0.2, leg * 0.12, face * 0.02) * CFrame.Angles(0, 0, side * (0.4 + leg * 0.35)), GOLD_DARK, metal)
			end
		end
		part(model, "WingLine", Vector3.new(0.025, 0.36, 0.13), f * CFrame.new(0, -0.03, face * 0.07), GOLD_DARK, metal)
		part(model, "ScarabHead", Vector3.new(0.16, 0.16, 0.16), f * CFrame.new(0, 0.27, face * 0.02), GOLD_DARK, metal, Enum.PartType.Ball)
		part(model, "Gem", Vector3.new(0.11, 0.11, 0.11), f * CFrame.new(0, 0.08, face * 0.13), GEM, Enum.Material.Glass, Enum.PartType.Ball)
	end

	for k = 0, 2 do
		local spin = base * CFrame.new(0, 3.45, 0) * CFrame.Angles(0, k * math.pi * 2 / 3, 0)
		local profile = { 0.12, 0.2, 0.26, 0.28, 0.26, 0.2 }
		for i, w in ipairs(profile) do
			part(model, "Feather", Vector3.new(0.03, 0.15, w), spin * CFrame.new(0, (i - 1) * 0.14, 0.06 + w / 2), i % 3 == 0 and STRIPE or FEATHER, Enum.Material.Fabric)
		end
	end
	part(model, "Nock", Vector3.new(0.18, 0.14, 0.18), base * CFrame.new(0, 4.25, 0), GOLD, metal)

	part(model, "Sand", Vector3.new(0.08, 1.8, 1.8), CFrame.new(at + Vector3.new(0, 0.02, 0)) * CFrame.Angles(0, 0, math.pi / 2), SAND, Enum.Material.Sand, Enum.PartType.Cylinder)
	egg(model, "Mound", Vector3.new(0.9, 0.3, 0.7), CFrame.new(at + Vector3.new(0, 0.02, 0)), Color3.fromRGB(194, 165, 120), Enum.Material.Sand)
	for k = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0.6, 1.2)
		part(model, "Pebble", Vector3.new(0.14, 0.1, 0.12) * rng:NextNumber(0.8, 1.4), CFrame.new(at + Vector3.new(math.cos(a) * r, 0.1, math.sin(a) * r)) * CFrame.Angles(0, a, 0.3), Color3.fromRGB(150, 126, 96), Enum.Material.Slate)
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take the arrow"
	prompt.ObjectText = "Arrow"
	prompt.HoldDuration = cfg.HoldTime or 1.5
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = shaft
	return model, prompt
end

local function findSpot()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local radius = cfg.Radius or 360
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ignore, m)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber(0.05, 1)) * radius
		local x, z = origin.X + math.cos(a) * r, origin.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Normal.Y > 0.85 and hit.Position.Y < origin.Y + (cfg.MaxHeight or 10) and hit.Material ~= Enum.Material.Water then
			local open = hit.Instance:IsA("Terrain") or (hit.Instance:IsA("BasePart") and hit.Instance.Size.X * hit.Instance.Size.Z >= 400)
			if open then
				return hit.Position
			end
		end
	end
	local spots = TuskConfig.Corpse and TuskConfig.Corpse.Spots
	if spots and #spots > 0 then
		local s = spots[rng:NextInteger(1, #spots)]
		local hit = workspace:Raycast(origin + s + Vector3.new(0, 250, 0), Vector3.new(0, -400, 0), params)
		return hit and hit.Position or (origin + s)
	end
	return origin
end

local function bless(player, character)
	local b = cfg.Blessing or {}
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local untilT = now() + (b.Time or 90)
	character:SetAttribute("ArrowBlessUntil", untilT)
	character:SetAttribute("ArrowDamage", b.Damage or 1.2)
	character:SetAttribute("ArrowResist", b.Resist or 0.8)
	character:SetAttribute("ArrowUltGain", b.UltGain or 1.5)
	if humanoid then
		Adapter.setMoveModifier(humanoid, "ArrowBlessing", b.Speed or 1.15)
	end
	task.delay(b.Time or 90, function()
		if character.Parent and character:GetAttribute("ArrowBlessUntil") == untilT then
			character:SetAttribute("ArrowBlessUntil", nil)
			if humanoid and humanoid.Parent then
				Adapter.setMoveModifier(humanoid, "ArrowBlessing", nil)
			end
			fx({ Phase = "BlessingOver", Player = player.UserId })
		end
	end)
end

local REQUIEM_OF = {
	Polnareff = { Act = 24, Stand = "SILVER CHARIOT", Becomes = "SILVER CHARIOT REQUIEM", Delay = 3.8, Protect = 11.4 },
	Giorno = { Act = 31, Stand = "GOLD EXPERIENCE", Becomes = "GOLD EXPERIENCE REQUIEM", Delay = 1.2 },
	Kira = { Act = 40, Stand = "KILLER QUEEN", Becomes = "KILLER QUEEN: BITES THE DUST", Delay = 6.8, Protect = 7 },
}

local function take(player)
	if not current or not current.Model or not current.Model.Parent then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local at = current.Position
	current.Model:Destroy()
	current = nil
	for _, f in ipairs(ArrowService.OnTaken) do
		pcall(f, player)
	end
	local state = S and S.States and S.States[player]
	local act = state and state.Act
	local who = act and Registry.characterOf(act)
	local requiem = who and REQUIEM_OF[who]
	if requiem and act ~= requiem.Act and S.select then
		fx({ Phase = "Requiem", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Who = who, Stand = requiem.Stand, Becomes = requiem.Becomes, Act = requiem.Act, Time = requiem.Protect })
		if requiem.Protect then
			local iframes = Adapter.Settings and Adapter.Settings.IFrameAttribute or "IFrames"
			local token = tostring({})
			character:SetAttribute("RequiemToken", token)
			character:SetAttribute(iframes, true)
			character:SetAttribute("Armored", true)
			if S.lock and state then
				S.lock(state, requiem.Protect)
			end
			task.delay(requiem.Protect, function()
				if character.Parent and character:GetAttribute("RequiemToken") == token then
					character:SetAttribute("RequiemToken", nil)
					character:SetAttribute(iframes, nil)
					character:SetAttribute("Armored", nil)
				end
			end)
		end
		task.delay(requiem.Delay, function()
			if player.Character == character and humanoid.Health > 0 then
				S.select(player, requiem.Act, true)
			end
		end)
	else
		bless(player, character)
		fx({ Phase = "Blessing", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Time = (cfg.Blessing or {}).Time or 90 })
	end
end

local function spawnArrow()
	if current and current.Model and current.Model.Parent then
		current.Model:Destroy()
		fx({ Phase = "Vanished" })
		for _, f in ipairs(ArrowService.OnVanished) do
			pcall(f)
		end
	end
	local at = findSpot()
	local model, prompt = buildArrow(at)
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	current = { Model = model, Position = at, Spawned = now() }
	prompt.Triggered:Connect(take)
	local showFor = cfg.HighlightTime or 5
	if showFor > 0 then
		local hl = Instance.new("Highlight")
		hl.Name = "ArrowFlash"
		hl.Adornee = model
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = Color3.fromRGB(150, 70, 230)
		hl.OutlineColor = Color3.fromRGB(225, 190, 255)
		hl.FillTransparency = 0.35
		hl.OutlineTransparency = 0
		hl.Parent = model
		task.delay(math.max(0, showFor - 1), function()
			if hl.Parent then
				game:GetService("TweenService"):Create(hl, TweenInfo.new(1), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
			end
		end)
		task.delay(showFor, function()
			hl:Destroy()
		end)
	end
	fx({ Phase = "Spawned" })
	for _, f in ipairs(ArrowService.OnSpawned) do
		pcall(f)
	end
end
ArrowService.spawnNow = spawnArrow
ArrowService.buildArrow = buildArrow 

function ArrowService.init(service)
	S = service
	if cfg.Enabled == false then
		return
	end
	task.spawn(function()
		task.wait(cfg.FirstAfter or 60)
		while true do
			pcall(spawnArrow)
			task.wait(cfg.Every or 300)
		end
	end)
end

return ArrowService
end

__modules["BGCombat"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local BGCombat = {}
local S 
local cfg = TuskConfig.BGCombat or {}
local FX

local function now()
	return workspace:GetServerTimeNow()
end

local function inAir(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	local st = humanoid:GetState()
	return st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping or humanoid.FloorMaterial == Enum.Material.Air
end

local function jumping(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and (humanoid.Jump == true or inAir(character))
end
BGCombat.inAir, BGCombat.jumping = inAir, jumping

local function wasFinisher(state, before, after)
	if type(after) == "number" and after ~= before then
		state.BGComboAct = state.Act
	end
	if state.BGComboAct == state.Act then
		return after ~= before and ((before == 3 and after == 0) or (type(after) == "number" and after >= 4))
	end
	local t = os.clock()
	if t - (state.BGLast or 0) > (cfg.ComboReset or 1.2) then
		state.BGCount = 0
	end
	state.BGCount = (state.BGCount or 0) + 1
	state.BGLast = t
	if state.BGCount >= 4 then
		state.BGCount = 0
		return true
	end
	return false
end

function BGCombat.m1(player, state, modifier, call)
	local before, lockBefore = state.Combo, state.LockUntil
	call()
	if state.LockUntil == lockBefore then
		return nil 
	end
	if not wasFinisher(state, before, state.Combo) then
		return nil
	end
	local character = state.Character
	local kind
	if modifier == "Up" and jumping(character) then
		kind = "Uppercut"
	elseif modifier == "Air" and inAir(character) then
		kind = "Downslam"
	end
	if character and character.Parent then
		character:SetAttribute("BGFinisher", kind)
		character:SetAttribute("BGFinisherUntil", kind and now() + (cfg.FinisherWindow or 0.8) or nil)
	end
	return kind
end

local function ownerOf(character)
	local owner = Players:GetPlayerFromCharacter(character)
	if owner then
		return owner
	end
	for p, st in pairs(S and S.States or {}) do
		if st.Character == character then
			return p
		end
	end
	return nil
end

local function fighters()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		if not Players:GetPlayerFromCharacter(model) then
			table.insert(list, model)
		end
	end
	return list
end

function BGCombat.burst(character, player)
	local Adapter = S.Adapter
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return false
	end
	if (character:GetAttribute("Evasive") or 0) < (cfg.EvasiveMax or 100) then
		if typeof(player) == "Instance" then
			S.tell(player, "Denied", { Reason = "EvasiveNotReady" })
		end
		return false
	end
	local t = now()
	local inCombo = Adapter.isStunned(character) or t - (character:GetAttribute("LastHitTakenAt") or -math.huge) <= (cfg.EvasiveComboWindow or 1.2)
	if not inCombo then
		return false
	end
	character:SetAttribute("Evasive", 0)
	Adapter.clearStun(humanoid, cfg.EvasiveStunImmunity or 0.8)
	for _, old in ipairs(root:GetChildren()) do
		if old.Name == "SpinKnockback" then
			old:Destroy()
		end
	end
	root.AssemblyLinearVelocity = Vector3.new()
	local iframes = Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute(iframes, true)
	character:SetAttribute("EvasiveToken", token)
	task.delay(cfg.EvasiveIFrames or 0.6, function()
		if character:GetAttribute("EvasiveToken") == token then
			character:SetAttribute(iframes, nil)
			character:SetAttribute("EvasiveToken", nil)
		end
	end)
	local radius = cfg.EvasiveRadius or 12
	for _, other in ipairs(fighters()) do
		local orr = other ~= character and other:FindFirstChild("HumanoidRootPart")
		if orr and (orr.Position - root.Position).Magnitude <= radius and Adapter.canBeHit(player, other) then
			Adapter.applyKnockback(other, orr.Position - root.Position, cfg.EvasivePush or 45, cfg.EvasiveLift or 12)
		end
	end
	if FX then
		FX:FireAllClients("Evasive", { Character = character, Position = root.Position, Radius = radius })
	end
	Adapter.emit("Evasive", character)
	return true
end

function BGCombat.evasive(player, state)
	local character = state and state.Character
	if typeof(player) == "Instance" then
		character = player.Character
	end
	return BGCombat.burst(character, player)
end

local carry = setmetatable({}, { __mode = "k" }) 
local function tick(dt)
	local max = cfg.EvasiveMax or 100
	for _, character in ipairs(fighters()) do
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			local meter = character:GetAttribute("Evasive")
			if meter == nil then
				meter = 0
				character:SetAttribute("Evasive", 0)
			end
			if meter < max then
				local v = carry[character]
				if v == nil or math.floor(v) ~= math.floor(meter) then
					v = meter
				end
				v = math.min(max, v + (cfg.EvasiveRegen or 1.5) * dt)
				carry[character] = v
				if math.floor(v) ~= math.floor(meter) then
					character:SetAttribute("Evasive", math.floor(v))
				end
			elseif not Players:GetPlayerFromCharacter(character) and S.Adapter.isStunned(character)
				and math.random() < (cfg.NPCEvasiveChance or 0.2) then
				BGCombat.burst(character, ownerOf(character))
			end
		end
	end
end

function BGCombat.onHitTaken(target, damage)
	if damage <= 0 then
		return
	end
	local meter = target:GetAttribute("Evasive") or 0
	local max = cfg.EvasiveMax or 100
	target:SetAttribute("LastHitTakenAt", now())
	if meter < max then
		target:SetAttribute("Evasive", math.min(max, math.floor(meter) + (cfg.EvasivePerHit or 8)))
	end
end

function BGCombat.init(TuskService)
	S = TuskService
	FX = Net.get("SpinFX")
	S.Adapter.BGCombat = BGCombat
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= 0.25 then
			tick(acc)
			acc = 0
		end
	end)
end

return BGCombat
end

__modules["BattleAwakening"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local BattleAwakening = {}

local function cfg()
	return TuskConfig.BattleAwakening or {}
end

function BattleAwakening.applies(player, state)
	local c = cfg()
	if c.Enabled == false or typeof(player) ~= "Instance" or state.IsBot or not state.Act then
		return false
	end
	for _, act in ipairs(c.Exclude or {}) do
		if act == state.Act then
			return false
		end
	end
	return true
end

function BattleAwakening.stop(S, player, state, reason)
	local a = state.BattleAwake
	if not a then
		return
	end
	state.BattleAwake = nil
	local character = a.Character
	if character then
		for _, name in ipairs({ "Awakened", "AwakenUntil", "AwakenDamage", "AwakenCooldown" }) do
			character:SetAttribute(name, nil)
		end
		if a.SetIFrames and character:GetAttribute("IFrames") == true then
			character:SetAttribute("IFrames", nil)
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "BattleAwaken", nil)
		end
	end
	if typeof(player) == "Instance" and (player:GetAttribute("TuskUltNoGainUntil") or 0) >= (a.Until or 0) - 0.01 then
		player:SetAttribute("TuskUltNoGainUntil", nil)
	end
	S.fx("BattleAwaken", { Phase = "End", Character = character, Reason = reason })
end

function BattleAwakening.start(S, player, state)
	local c = cfg()
	if S.isBusy(state) or state.Charging then
		return false
	end
	local character, humanoid = S.Adapter.getAlive(player)
	if not character then
		return false
	end
	if not S.spendUlt(player) then
		return false
	end
	local now = workspace:GetServerTimeNow()
	local shout, duration = c.ShoutTime or 1.2, c.Duration or 45
	local untilT = now + shout + duration
	local token = {}
	local a = { Token = token, Until = untilT, Character = character, Act = state.Act, Life = state.Life }
	state.BattleAwake = a
	player:SetAttribute("TuskUltNoGainUntil", untilT) 
	character:SetAttribute("Awakened", true)
	character:SetAttribute("AwakenUntil", untilT)
	character:SetAttribute("AwakenDamage", c.DamageMultiplier or 1.2)
	character:SetAttribute("AwakenCooldown", c.CooldownMultiplier or 0.6)
	S.lock(state, shout)
	if character:GetAttribute("IFrames") ~= true then
		character:SetAttribute("IFrames", true)
		a.SetIFrames = true
	end
	local lines = c.Lines or {}
	S.fx("BattleAwaken", { Phase = "Shout", Character = character, Act = state.Act, Line = lines[state.Act], Shout = shout, Until = untilT })
	task.delay(shout, function()
		if state.BattleAwake ~= a then
			return
		end
		if a.SetIFrames and character:GetAttribute("IFrames") == true then
			character:SetAttribute("IFrames", nil)
		end
		a.SetIFrames = nil
		if humanoid.Parent then
			S.Adapter.setMoveModifier(humanoid, "BattleAwaken", c.SpeedMultiplier or 1.12)
		end
	end)
	task.spawn(function()
		local step = 0.5
		while state.BattleAwake == a do
			task.wait(step)
			if state.BattleAwake ~= a then
				return
			end
			if workspace:GetServerTimeNow() >= untilT then
				BattleAwakening.stop(S, player, state, "Timeout")
				return
			end
			if humanoid.Parent and humanoid.Health > 0 then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + (c.RegenPerSecond or 1.5) * step)
			end
		end
	end)
	return true
end

function BattleAwakening.takeFinisher(S, player, state)
	local a = state and state.BattleAwake
	if not (a and a.Finisher) then
		return false
	end
	a.Finisher = nil
	BattleAwakening.stop(S, player, state, "Finisher")
	if typeof(player) == "Instance" then
		player:SetAttribute("TuskUltNoGainUntil", workspace:GetServerTimeNow() + (TuskConfig.Ultimate.NoGainAfterUse or 10))
	end
	return true
end

function BattleAwakening.onUltimate(S, player, state, aim, module)
	if not BattleAwakening.applies(player, state) then
		return false
	end
	local a = state.BattleAwake
	if not a then
		BattleAwakening.start(S, player, state)
		return true
	end
	if S.isBusy(state) then
		return true
	end
	a.Finisher = true
	local ok, err = pcall(module.Ultimate, S, player, state, aim)
	if state.BattleAwake == a then
		a.Finisher = nil 
	end
	if not ok then
		warn("[Spin] Awakening finisher failed: " .. tostring(err))
	end
	return true
end

return BattleAwakening
end

__modules["Blockify"] = function()


local Blockify = {}

local ROUND = 0.82 
local ROD = 0.88 
local BIG = 0.7 
local CORE, ARM = 0.86, 0.62 

local function extraBox(part, size)
	local p = Instance.new("Part")
	p.Name = part.Name .. "Block"
	p.Size = size
	p.Color = part.Color
	p.Material = part.Material
	p.Reflectance = part.Reflectance
	p.Transparency = part.Transparency
	p.CastShadow = part.CastShadow
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = part.CFrame
	local weld = Instance.new("Weld")
	weld.Part0 = part
	weld.Part1 = p
	weld.C0 = CFrame.new()
	weld.Parent = p
	p.Parent = part.Parent
	return p
end

local function voxelRound(part, s, axes)
	part.Size = s * CORE
	for _, axis in ipairs(axes) do
		local x = axis == "X" and s.X or s.X * ARM
		local y = axis == "Y" and s.Y or s.Y * ARM
		local z = axis == "Z" and s.Z or s.Z * ARM
		extraBox(part, Vector3.new(x, y, z))
	end
end

local function convert(part, opts)
	if part:GetAttribute("KeepRound") or (opts.KeepRound and opts.KeepRound[part.Name]) then
		return
	end
	local canAdd = opts.Voxel ~= false and part.Parent ~= nil
	local mesh = part:FindFirstChildOfClass("SpecialMesh")
	if mesh and mesh.MeshType == Enum.MeshType.Sphere then
		mesh:Destroy()
		local s = part.Size
		if canAdd and math.max(s.X, s.Y, s.Z) >= BIG then
			voxelRound(part, s, { "X", "Y", "Z" })
		else
			part.Size = s * ROUND
		end
		return
	end
	if part:IsA("Part") then
		if part.Shape == Enum.PartType.Ball then
			part.Shape = Enum.PartType.Block
			local s = part.Size
			if canAdd and s.X >= BIG then
				voxelRound(part, s, { "X", "Y", "Z" })
			else
				part.Size = s * ROUND
			end
		elseif part.Shape == Enum.PartType.Cylinder then
			part.Shape = Enum.PartType.Block
			local s = part.Size
			local diameter = math.min(s.Y, s.Z)
			if canAdd and diameter >= BIG and s.X < diameter * 0.6 then
				part.Size = Vector3.new(s.X, s.Y * CORE, s.Z * CORE)
				extraBox(part, Vector3.new(s.X, s.Y, s.Z * ARM))
				extraBox(part, Vector3.new(s.X, s.Y * ARM, s.Z))
			else
				part.Size = Vector3.new(s.X, s.Y * ROD, s.Z * ROD)
			end
		end
	end
end

function Blockify.apply(model, opts)
	opts = opts or {}
	local parts = {}
	if model:IsA("BasePart") then
		table.insert(parts, model)
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	for _, p in ipairs(parts) do
		convert(p, opts)
	end
	return model
end

function Blockify.enabled(config)
	return not (config and config.BlockyModels == false)
end

return Blockify
end

__modules["BountyService"] = function()


local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskActRegistry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local BountyService = {}
local cfg = TuskConfig.Bounty or {}
local Remote
local active = {} 
local npcIds = setmetatable({}, { __mode = "k" }) 
local npcById = {} 
local nextNpcId = 0
local posterGuis = {} 
local posts = {} 
local corpsePosted = {} 
local arrowPosted = 0 
local pcfg = cfg.Post or {}

local WOOD = Color3.fromRGB(112, 74, 44)
local WOOD_DARK = Color3.fromRGB(88, 57, 34)
local WOOD_LIGHT = Color3.fromRGB(130, 88, 54)
local GRASS = Color3.fromRGB(88, 125, 52)
local PAPER = Color3.fromRGB(234, 205, 160) 
local INK = Color3.fromRGB(60, 36, 20)
local NAIL = Color3.fromRGB(60, 58, 62)

local function block(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Wood
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function posterGui(poster)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0.6
	gui.Parent = poster
	local function text(name, y, h, size, font, value)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromScale(0.05, y)
		l.Size = UDim2.fromScale(0.9, h)
		l.Font = font
		l.TextScaled = true
		l.TextColor3 = INK
		l.Text = value
		l.Parent = gui
		return l
	end
	text("Title", 0.03, 0.14, 1, Enum.Font.Bangers, "WANTED")
	local photo = Instance.new("ImageLabel")
	photo.Name = "Photo"
	photo.BackgroundColor3 = Color3.fromRGB(205, 175, 130)
	photo.BorderSizePixel = 0
	photo.Position = UDim2.fromScale(0.15, 0.19)
	photo.Size = UDim2.fromScale(0.7, 0.45)
	photo.ImageColor3 = Color3.fromRGB(235, 215, 185) 
	photo.Parent = gui
	text("PosterName", 0.66, 0.12, 1, Enum.Font.GothamBlack, "")
	text("Reward", 0.8, 0.14, 1, Enum.Font.Bangers, "")
	return gui
end

local function buildBoard(cf)
	local model = Instance.new("Model")
	model.Name = "BountyBoard"
	for _, x in ipairs({ -4.2, 4.2 }) do
		block(model, "Post", Vector3.new(0.9, 8.6, 0.9), cf * CFrame.new(x, 4.3, 0.6), WOOD_DARK)
		block(model, "Grass", Vector3.new(2.2, 0.5, 2.2), cf * CFrame.new(x, 0.25, 0.6), GRASS, Enum.Material.Grass)
		block(model, "Grass", Vector3.new(1.4, 0.8, 1.2), cf * CFrame.new(x + 0.3, 0.4, 0.9), GRASS, Enum.Material.Grass)
	end
	local planks = {
		{ 7.9, 11.2, 0.4, 0.03 }, { 6.8, 10.4, -0.3, -0.02 }, { 5.7, 10.9, 0.2, 0.015 }, { 4.6, 10.2, -0.1, -0.03 },
	}
	for i, pl in ipairs(planks) do
		block(model, "Plank", Vector3.new(pl[2], 1.08, 0.35), cf * CFrame.new(pl[3], pl[1], 0) * CFrame.Angles(0, 0, pl[4]), i % 2 == 0 and WOOD or WOOD_LIGHT, Enum.Material.WoodPlanks)
	end
	local title = block(model, "Title", Vector3.new(6, 1.2, 0.3), cf * CFrame.new(0, 9.2, -0.05), WOOD_DARK, Enum.Material.WoodPlanks)
	local tg = Instance.new("SurfaceGui")
	tg.Face = Enum.NormalId.Front
	tg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	tg.PixelsPerStud = 50
	tg.Parent = title
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Size = UDim2.fromScale(1, 1)
	tl.Font = Enum.Font.Bangers
	tl.TextScaled = true
	tl.TextColor3 = PAPER
	tl.TextStrokeTransparency = 0.4
	tl.Text = "BOUNTIES"
	tl.Parent = tg
	local spots = { { -3.3, 6.5, 0.06 }, { -1.1, 6.9, -0.04 }, { 1.2, 6.4, 0.05 }, { 3.4, 6.8, -0.06 }, { 0, 4.7, 0.02 } }
	for i, sp in ipairs(spots) do
		local poster = block(model, "Poster", Vector3.new(1.8, 2.3, 0.05), cf * CFrame.new(sp[1], sp[2], -0.22) * CFrame.Angles(0, 0, sp[3]), PAPER, Enum.Material.SmoothPlastic)
		block(model, "Nail", Vector3.new(0.14, 0.14, 0.1), poster.CFrame * CFrame.new(0, 1.0, -0.05), NAIL, Enum.Material.Metal)
		posterGuis[i] = posterGui(poster)
	end
	local hit = block(model, "PromptPart", Vector3.new(8, 5, 1), cf * CFrame.new(0, 5.5, -0.6), WOOD)
	hit.Transparency = 1
	hit.CanCollide = false
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "View Bounties"
	prompt.ObjectText = "Bounty Board"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = hit
	model.PrimaryPart = hit
	return model, prompt
end

local function leaderstats(player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
		local cash = Instance.new("IntValue")
		cash.Name = "Cash"
		cash.Value = cfg.StartingCash or 250
		if RunService:IsStudio() and (cfg.StudioCash or 0) > 0 then
			cash.Value = math.max(cash.Value, cfg.StudioCash)
		end
		cash.Parent = ls
		local claimed = Instance.new("IntValue")
		claimed.Name = "Bounties"
		claimed.Value = 0
		claimed.Parent = ls
	end
	return ls
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0
end

local function npcId(model)
	local id = npcIds[model]
	if not id then
		nextNpcId = nextNpcId + 1
		id = "N" .. nextNpcId
		npcIds[model] = id
		npcById[id] = model
	end
	return id
end

local Corpse
local function corpseService()
	if Corpse == nil then
		local ok, mod = pcall(function()
			return __require("CorpseService")
		end)
		Corpse = ok and mod or false
	end
	return Corpse or nil
end

local Arrow
local function arrowService()
	if Arrow == nil then
		local ok, mod = pcall(function()
			return __require("ArrowService")
		end)
		Arrow = ok and mod or false
	end
	return Arrow or nil
end

local function arrowEnabled()
	local A = arrowService()
	return A ~= nil and (TuskConfig.RequiemArrow or {}).Enabled ~= false
end

local function arrowBounty()
	local A = arrowService()
	if not A or not A.isOut() then
		return nil
	end
	return {
		Key = "ARROW",
		Kind = "Arrow",
		Name = "THE REQUIEM ARROW",
		Reward = ((TuskConfig.RequiemArrow or {}).Bounty or 250) + arrowPosted,
		Placed = arrowPosted > 0 and arrowPosted or nil,
		Boost = "Polnareff: Silver Chariot Requiem · Giorno: Gold Experience Requiem · anyone else: a blessing",
	}
end

local Kars
local function karsModule()
	if Kars == nil then
		local ok, mod = pcall(function()
			return __require("Kars")
		end)
		Kars = ok and type(mod) == "table" and mod or false
	end
	return Kars or nil
end

local function stoneBounty()
	local K = karsModule()
	if not K or not K.stone or not K.stone() then
		return nil
	end
	local st = (TuskConfig.Kars or {}).Stone or {}
	return {
		Key = "STONE",
		Kind = "Stone",
		Name = "THE RED STONE OF AJA",
		Reward = st.Bounty or 300,
		Boost = "Kars only: the Ultimate Lifeform · guarded by Hamon guardians in Fort Dust",
	}
end

local function retrieveBounties(viewer)
	local C = corpseService()
	local corpse = TuskConfig.Corpse
	if not C or not corpse or corpse.Enabled == false then
		return {}
	end
	local list = {}
	for _, info in ipairs(C.parts()) do
		local where = C.where(info.Id)
		if where and where.Holder ~= viewer then
			table.insert(list, {
				Key = "C" .. info.Id,
				Kind = "Corpse",
				Part = info.Id,
				Name = "SAINT'S CORPSE: " .. info.Name,
				Reward = ((corpse.RetrieveRewards or {})[info.Id] or corpse.RetrieveReward or 120) + (corpsePosted[info.Id] or 0),
				Placed = (corpsePosted[info.Id] or 0) > 0 and corpsePosted[info.Id] or nil,
				HeldBy = where.Holder and where.Holder.DisplayName or nil,
				Boost = info.Text,
			})
		end
	end
	return list
end

local function listBounties(viewer)
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= viewer and aliveModel(p.Character) then
			local streak = p:GetAttribute("KillStreak") or 0
			local corpse = TuskConfig.Corpse or {}
			local parts = p.Character:GetAttribute("CorpseParts")
			local bonus, names = 0, {}
			if p.Character:GetAttribute("CorpseComplete") then
				bonus = bonus + (corpse.CompleteBounty or 500)
			end
			if p.Character:GetAttribute("TuskAct") == 42 then
				bonus = bonus + (((TuskConfig.Kars or {}).Stone or {}).UltimateBounty or 300)
			end
			for id in string.gmatch(parts or "", "[^,]+") do
				bonus = bonus + ((corpse.BigParts or {})[id] or corpse.PartBounty or 40)
				for _, info in ipairs(corpse.Parts or {}) do
					if info.Id == id then
						table.insert(names, info.Name)
					end
				end
			end
			table.insert(list, {
				Key = "P" .. p.UserId,
				Kind = "Player",
				UserId = p.UserId,
				Name = p.DisplayName,
				Reward = (cfg.BaseReward or 100) + streak * (cfg.StreakReward or 50) + bonus + (p:GetAttribute("PlacedBounty") or 0),
				Streak = streak,
				Placed = (p:GetAttribute("PlacedBounty") or 0) > 0 and p:GetAttribute("PlacedBounty") or nil,
				Act = p.Character:GetAttribute("TuskAct"),
				Corpse = #names > 0 and table.concat(names, ", ") or nil,
			})
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		if aliveModel(model) and not model:GetAttribute("NoBounty") then
			local h = model:FindFirstChildOfClass("Humanoid")
			local corpse = TuskConfig.Corpse or {}
			local bonus, names = 0, {}
			if model:GetAttribute("CorpseComplete") then
				bonus = bonus + (corpse.CompleteBounty or 500)
			end
			for id in string.gmatch(model:GetAttribute("CorpseParts") or "", "[^,]+") do
				bonus = bonus + ((corpse.BigParts or {})[id] or corpse.PartBounty or 40)
				for _, info in ipairs(corpse.Parts or {}) do
					if info.Id == id then
						table.insert(names, info.Name)
					end
				end
			end
			table.insert(list, {
				Key = npcId(model),
				Kind = "NPC",
				Model = model,
				Name = h.DisplayName ~= "" and h.DisplayName or model.Name,
				Reward = (cfg.NPCReward or 75) + bonus + (model:GetAttribute("PlacedBounty") or 0),
				Placed = (model:GetAttribute("PlacedBounty") or 0) > 0 and model:GetAttribute("PlacedBounty") or nil,
				Act = model:GetAttribute("TuskAct"),
				Corpse = #names > 0 and table.concat(names, ", ") or nil,
			})
		end
	end
	for _, entry in ipairs(retrieveBounties(viewer)) do
		table.insert(list, entry)
	end
	local arrow = arrowBounty()
	if arrow then
		table.insert(list, arrow)
	end
	local stoneEntry = stoneBounty()
	if stoneEntry then
		table.insert(list, stoneEntry)
	end
	table.sort(list, function(a, b)
		return a.Reward > b.Reward
	end)
	while #list > (cfg.MaxPosters or 12) + 8 do
		table.remove(list)
	end
	return list
end

local function send(player, kind, data)
	Remote:FireClient(player, kind, data)
end

local function publicBounty(b)
	return { Key = b.Key, Kind = b.Kind, UserId = b.UserId, Model = b.Model, Name = b.Name, Reward = b.Reward, Expires = b.Expires, Act = b.Act, Corpse = b.Corpse, Part = b.Part, HeldBy = b.HeldBy, Boost = b.Boost, Placed = b.Placed }
end

local function cashOf(player)
	local cash = leaderstats(player):FindFirstChild("Cash")
	return cash and cash.Value or 0
end

local function pay(player, amount)
	local cash = leaderstats(player):FindFirstChild("Cash")
	if cash then
		cash.Value = cash.Value + math.floor(amount + 0.5)
	end
end

local CrewService
local function crewShare(hunter, amount)
	if CrewService == nil then
		local ok, mod = pcall(function()
			return __require("CrewService")
		end)
		CrewService = ok and mod or false
	end
	if CrewService and CrewService.onBountyPaid then
		pcall(CrewService.onBountyPaid, hunter, amount)
	end
end

local function spend(player, amount)
	local cash = leaderstats(player):FindFirstChild("Cash")
	if not cash or cash.Value < amount then
		return false
	end
	cash.Value = cash.Value - amount
	return true
end

local function isRealPlayer(p)
	return typeof(p) == "Instance" and p:IsA("Player")
end

local jobs = {} 
local jobsUntil = 0
local progress = setmetatable({}, { __mode = "k" }) 
local jobSerial = 0

local function rollJobs()
	local jc = cfg.Jobs
	if not jc or not jc.Types then
		return
	end
	local pool = table.clone(jc.Types)
	jobs = {}
	for _ = 1, math.min(jc.Count or 3, #pool) do
		local t = table.remove(pool, math.random(1, #pool))
		local goal = math.random(t.Goal[1], t.Goal[2])
		if goal >= 100 then
			goal = math.floor(goal / 50 + 0.5) * 50
		end
		jobSerial = jobSerial + 1
		table.insert(jobs, { Key = "J" .. jobSerial, Type = t.Id, Text = (goal == 1 and t.One) or string.format(t.Text, goal), Goal = goal, Reward = math.max(10, math.floor(goal * t.PayEach + 0.5)) })
	end
	jobsUntil = workspace:GetServerTimeNow() + (jc.RefreshEvery or 600)
	progress = setmetatable({}, { __mode = "k" })
end

local QuestService
local function jobProgress(player, jobType, amount)
	if not isRealPlayer(player) or not amount or amount <= 0 then
		return
	end
	if QuestService == nil then
		local ok, mod = pcall(function()
			return __require("QuestService")
		end)
		QuestService = ok and mod or false
	end
	if QuestService and QuestService.progress then
		pcall(QuestService.progress, player, jobType, amount)
	end
	local p = progress[player]
	if not p then
		p = { Count = {}, Done = {} }
		progress[player] = p
	end
	for _, job in ipairs(jobs) do
		if job.Type == jobType and not p.Done[job.Key] then
			p.Count[job.Key] = math.min(job.Goal, (p.Count[job.Key] or 0) + amount)
			if p.Count[job.Key] >= job.Goal then
				p.Done[job.Key] = true
				pay(player, job.Reward)
				send(player, "JobDone", { Text = job.Text, Reward = job.Reward })
			end
		end
	end
end
BountyService.jobProgress = jobProgress

local function jobsFor(player)
	local p = progress[player] or { Count = {}, Done = {} }
	local list = {}
	for _, job in ipairs(jobs) do
		table.insert(list, { Key = job.Key, Text = job.Text, Goal = job.Goal, Reward = job.Reward, Progress = math.floor(p.Count[job.Key] or 0), Done = p.Done[job.Key] == true })
	end
	return list
end

local function shopItem(id)
	for _, item in ipairs(cfg.Shop or {}) do
		if item.Id == id then
			return item
		end
	end
	return nil
end

local function clearCost(player, item)
	local streak = player:GetAttribute("KillStreak") or 0
	local placed = player:GetAttribute("PlacedBounty") or 0
	if streak <= 0 and placed <= 0 then
		return 0
	end
	return (item.BaseCost or 50) + streak * (item.PerStreak or 50) + placed
end

local function shopFor(player)
	local list = {}
	local character = player.Character
	local t = workspace:GetServerTimeNow()
	for _, item in ipairs(cfg.Shop or {}) do
		local price = item.Id == "ClearName" and clearCost(player, item) or item.Price
		local untilT = character and ({
			Tonic = character:GetAttribute("ShopTonicUntil"),
			Horseshoe = character:GetAttribute("ShopUltUntil"),
			Compass = character:GetAttribute("CompassUntil"),
			Canteen = character:GetAttribute("ShopRegenUntil"),
			Duster = character:GetAttribute("ShopResistUntil"),
			Whiskey = character:GetAttribute("ShopDamageUntil"),
			Badge = character:GetAttribute("ShopBadgeUntil"),
			Smoke = character:GetAttribute("SmokedUntil"),
		})[item.Id]
		table.insert(list, {
			Id = item.Id, Name = item.Name, Text = item.Text, Icon = item.Icon, Price = price,
			Category = item.Category, Emoji = item.Emoji, Tag = item.Tag, Time = item.Time,
			Active = untilT and untilT > t and untilT or nil,
			Clean = item.Id == "ClearName" and price == 0 or nil,
		})
	end
	return list
end

local function buy(player, id)
	local item = typeof(id) == "string" and shopItem(id)
	if not item then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local alive = humanoid and humanoid.Health > 0
	local price = item.Id == "ClearName" and clearCost(player, item) or item.Price
	if item.Id == "ClearName" and price <= 0 then
		send(player, "Denied", { Reason = "Your name is already clean." })
		return
	end
	if item.Id ~= "ClearName" and not alive then
		send(player, "Denied", { Reason = "You can't use that right now." })
		return
	end
	if item.Throwable and character:GetAttribute("HeldThrowable") then
		send(player, "Denied", { Reason = "You're already carrying a ball: throw it first (X)." })
		return
	end
	if item.Heal and humanoid.Health >= humanoid.MaxHealth then
		send(player, "Denied", { Reason = "You're not hurt." })
		return
	end
	if not spend(player, price) then
		send(player, "Denied", { Reason = "Not enough Cash ($" .. price .. ")." })
		return
	end
	local t = workspace:GetServerTimeNow()
	if item.Heal then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + item.Heal)
	elseif item.Regen then
		local token = tostring({})
		character:SetAttribute("ShopRegenUntil", t + item.Time)
		character:SetAttribute("ShopRegenToken", token)
		task.spawn(function()
			for _ = 1, math.floor(item.Time) do
				task.wait(1)
				if not humanoid.Parent or humanoid.Health <= 0 or character:GetAttribute("ShopRegenToken") ~= token then
					return
				end
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + item.Regen)
			end
		end)
	elseif item.Resist then
		character:SetAttribute("ShopResist", item.Resist)
		character:SetAttribute("ShopResistUntil", t + item.Time)
	elseif item.Damage then
		character:SetAttribute("ShopDamage", item.Damage)
		character:SetAttribute("ShopDamageUntil", t + item.Time)
	elseif item.BountyBonus then
		character:SetAttribute("ShopBadge", item.BountyBonus)
		character:SetAttribute("ShopBadgeUntil", t + item.Time)
	elseif item.Id == "Smoke" then
		character:SetAttribute("SmokedUntil", t + item.Time)
	elseif item.Speed then
		local token = tostring({})
		character:SetAttribute("ShopTonicUntil", t + item.Time)
		character:SetAttribute("ShopTonicToken", token)
		Adapter.setMoveModifier(humanoid, "ShopTonic", item.Speed)
		task.delay(item.Time, function()
			if humanoid.Parent and character:GetAttribute("ShopTonicToken") == token then
				Adapter.setMoveModifier(humanoid, "ShopTonic", nil)
				character:SetAttribute("ShopTonicUntil", nil)
			end
		end)
	elseif item.UltGain then
		character:SetAttribute("ShopUltGain", item.UltGain)
		character:SetAttribute("ShopUltUntil", t + item.Time)
	elseif item.Id == "Compass" then
		character:SetAttribute("CompassUntil", t + item.Time)
	elseif item.Throwable then
		character:SetAttribute("HeldThrowable", item.Throwable)
		local act = character:GetAttribute("TuskAct")
		if item.Throwable == "Steel" and act and TuskActRegistry.characterOf(act) == "Gyro" then
			local ok, ShopBalls = pcall(function()
				return __require("ShopBalls")
			end)
			if ok and ShopBalls then
				ShopBalls.gyroBoost(character)
				send(player, "Bought", { Name = item.Name .. " · SPIN BOOST!", Price = price })
				return
			end
		end
	elseif item.Id == "ClearName" then
		player:SetAttribute("KillStreak", 0)
		player:SetAttribute("PlacedBounty", nil)
	end
	send(player, "Bought", { Name = item.Name, Price = price })
end

local hcfg = TuskConfig.Horses or {}

local function owned(player)
	local set = {}
	for id in string.gmatch(player:GetAttribute("HorseOwned") or "", "[^,]+") do
		set[id] = true
	end
	return set
end

local KINDS = {
	{ Kind = "Coat", List = "Coats", Attr = "HorseCoat" },
	{ Kind = "Mane", List = "Manes", Attr = "HorseMane" },
	{ Kind = "Blanket", List = "Blankets", Attr = "HorseBlanket" },
	{ Kind = "Saddle", List = "Saddles", Attr = "HorseSaddle" },
	{ Kind = "Marking", List = "Markings", Attr = "HorseMarking" },
	{ Kind = "Socks", List = "Socks", Attr = "HorseSocks" },
}
local KIND = {}
for _, k in ipairs(KINDS) do
	KIND[k.Kind] = k
end

local function stableFor(player)
	local have = owned(player)
	local out = { Name = player:GetAttribute("HorseName"), NameMax = hcfg.NameMaxLength or 20 }
	for _, k in ipairs(KINDS) do
		local list = hcfg[k.List] or {}
		local current = player:GetAttribute(k.Attr) or (list[1] or {}).Id
		local items = {}
		for _, item in ipairs(list) do
			table.insert(items, {
				Id = item.Id, Name = item.Name, Price = item.Price,
				Body = item.Body, Mane = item.Mane, Color = item.Color, Material = item.Material, Socks = item.Socks, Style = item.Style,
				Owned = item.Price <= 0 or have[k.Kind .. ":" .. item.Id] == true,
				Equipped = item.Id == current,
			})
		end
		out[k.List] = items
	end
	return out
end

local function stableItem(key)
	local kind, id = string.match(tostring(key), "^(%a+):(%w+)$")
	local k = kind and KIND[kind]
	for _, item in ipairs(k and hcfg[k.List] or {}) do
		if item.Id == id then
			return k, item
		end
	end
	return nil
end

local function refreshRide(player)
	local ok, Race = pcall(function()
		return __require("RaceService")
	end)
	if ok and Race and Race.refreshHorse then
		Race.refreshHorse(player)
	end
end

local function buyHorse(player, key)
	local k, item = stableItem(key)
	if not item then
		return
	end
	local have = owned(player)
	if item.Price > 0 and not have[k.Kind .. ":" .. item.Id] then
		if not spend(player, item.Price) then
			send(player, "Denied", { Reason = "Not enough Cash ($" .. item.Price .. ")." })
			return
		end
		local list = player:GetAttribute("HorseOwned")
		player:SetAttribute("HorseOwned", (list and list ~= "" and (list .. ",") or "") .. k.Kind .. ":" .. item.Id)
		send(player, "Bought", { Name = item.Name .. " (" .. string.upper(k.Kind) .. ")", Price = item.Price })
	end
	player:SetAttribute(k.Attr, item.Id)
	refreshRide(player)
end

local TextService = game:GetService("TextService")
local function nameHorse(player, name)
	if typeof(name) ~= "string" then
		return
	end
	name = name:gsub("[%c]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	name = name:sub(1, hcfg.NameMaxLength or 20)
	if name == "" then
		player:SetAttribute("HorseName", nil)
		refreshRide(player)
		return
	end
	local ok, filtered = pcall(function()
		local result = TextService:FilterStringAsync(name, player.UserId)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok or not filtered or filtered == "" then
		send(player, "Denied", { Reason = "Couldn't use that name right now." })
		return
	end
	player:SetAttribute("HorseName", filtered)
	send(player, "Bought", { Name = "NAMED: " .. string.upper(filtered), Price = 0 })
	refreshRide(player)
end

local function place(player, key)
	if typeof(key) ~= "string" or key:sub(1, 1) ~= "P" then
		return
	end
	local target = Players:GetPlayerByUserId(tonumber(key:sub(2)) or 0)
	if not target or target == player then
		send(player, "Denied", { Reason = "You can't do that." })
		return
	end
	local amount = cfg.PlaceAmount or 100
	local placed = target:GetAttribute("PlacedBounty") or 0
	if placed + amount > (cfg.PlaceMax or 2000) then
		send(player, "Denied", { Reason = "There's already a huge price on " .. target.DisplayName .. "'s head." })
		return
	end
	if not spend(player, amount) then
		send(player, "Denied", { Reason = "Not enough Cash ($" .. amount .. ")." })
		return
	end
	target:SetAttribute("PlacedBounty", placed + amount)
	posts["P" .. target.UserId] = posts["P" .. target.UserId] or {}
	table.insert(posts["P" .. target.UserId], { UserId = player.UserId, Amount = amount })
	send(player, "Placed", { Name = target.DisplayName, Amount = amount, Total = placed + amount })
	send(target, "Warned", { By = player.DisplayName, Total = placed + amount })
end

local function bonusPay(player, amount)
	local character = player.Character
	if character and (character:GetAttribute("ShopBadgeUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("ShopBadge") or 1)
	end
	return math.floor(amount + 0.5)
end

local function remember(key, player, amount)
	posts[key] = posts[key] or {}
	table.insert(posts[key], { UserId = player.UserId, Amount = amount })
end

local function settled(key)
	posts[key] = nil
end

local function refund(key, name)
	local list = posts[key]
	posts[key] = nil
	for _, p in ipairs(list or {}) do
		local poster = Players:GetPlayerByUserId(p.UserId)
		if poster then
			pay(poster, p.Amount)
			send(poster, "Refunded", { Name = name, Amount = p.Amount })
		end
	end
end

local function postTargets(viewer)
	local list = {}
	local function add(entry)
		table.insert(list, entry)
	end
	local mine = viewer:GetAttribute("PlacedBounty") or 0
	add({ Key = "P" .. viewer.UserId, Kind = "Player", UserId = viewer.UserId, Name = viewer.DisplayName, Self = true, Posted = mine, Act = viewer.Character and viewer.Character:GetAttribute("TuskAct") })
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= viewer then
			add({ Key = "P" .. p.UserId, Kind = "Player", UserId = p.UserId, Name = p.DisplayName, Posted = p:GetAttribute("PlacedBounty") or 0, Act = p.Character and p.Character:GetAttribute("TuskAct") })
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		if aliveModel(model) and not model:GetAttribute("NoBounty") then
			local h = model:FindFirstChildOfClass("Humanoid")
			add({ Key = npcId(model), Kind = "NPC", Model = model, Name = h.DisplayName ~= "" and h.DisplayName or model.Name, Posted = model:GetAttribute("PlacedBounty") or 0, Act = model:GetAttribute("TuskAct") })
		end
	end
	if arrowEnabled() then
		local out = arrowService().isOut()
		add({ Key = "ARROW", Kind = "Arrow", Name = out and "THE REQUIEM ARROW" or "THE NEXT REQUIEM ARROW", Posted = arrowPosted, Out = out })
	end
	local C = corpseService()
	if C and TuskConfig.Corpse and TuskConfig.Corpse.Enabled ~= false then
		for _, info in ipairs(C.parts()) do
			local where = C.where(info.Id)
			add({ Key = "C" .. info.Id, Kind = "Corpse", Part = info.Id, Name = "SAINT'S CORPSE: " .. info.Name, Posted = corpsePosted[info.Id] or 0, HeldBy = where and where.Holder and where.Holder.DisplayName or nil })
		end
	end
	return list
end

local function post(player, data)
	if typeof(data) ~= "table" then
		return
	end
	local key, amount = data.Key, tonumber(data.Amount)
	if typeof(key) ~= "string" or not amount or amount ~= amount or amount == math.huge then
		return
	end
	amount = math.floor(amount)
	local min, max, cap = pcfg.Min or 25, pcfg.Max or 5000, pcfg.Cap or 10000
	if amount < min then
		send(player, "Denied", { Reason = "The smallest bounty is $" .. min .. "." })
		return
	end
	if amount > max then
		send(player, "Denied", { Reason = "The biggest single bounty is $" .. max .. "." })
		return
	end
	local kind, name, current, apply, targetPlayer
	local head = key:sub(1, 1)
	if key == "ARROW" then
		if not arrowEnabled() then
			send(player, "Denied", { Reason = "There's no Requiem Arrow to post on." })
			return
		end
		kind, name = "Arrow", "THE REQUIEM ARROW"
		current = arrowPosted
		apply = function(total)
			arrowPosted = total
		end
	elseif head == "P" then
		targetPlayer = Players:GetPlayerByUserId(tonumber(key:sub(2)) or 0)
		if not targetPlayer then
			send(player, "Denied", { Reason = "They've left." })
			return
		end
		kind, name = "Player", targetPlayer.DisplayName
		current = targetPlayer:GetAttribute("PlacedBounty") or 0
		apply = function(total)
			targetPlayer:SetAttribute("PlacedBounty", total)
		end
	elseif head == "C" then
		local C = corpseService()
		local partId = key:sub(2)
		local found
		for _, info in ipairs(C and C.parts() or {}) do
			if info.Id == partId then
				found = info
			end
		end
		if not found then
			send(player, "Denied", { Reason = "That part isn't out there." })
			return
		end
		kind, name = "Corpse", "THE SAINT'S " .. string.upper(found.Name)
		current = corpsePosted[partId] or 0
		apply = function(total)
			corpsePosted[partId] = total
		end
	else
		local model = npcById[key]
		if not aliveModel(model) then
			send(player, "Denied", { Reason = "They're gone." })
			return
		end
		local h = model:FindFirstChildOfClass("Humanoid")
		kind, name = "NPC", h.DisplayName ~= "" and h.DisplayName or model.Name
		current = model:GetAttribute("PlacedBounty") or 0
		apply = function(total)
			model:SetAttribute("PlacedBounty", total)
		end
	end
	if current + amount > cap then
		send(player, "Denied", { Reason = "There's already $" .. current .. " on " .. name .. " (the most is $" .. cap .. ")." })
		return
	end
	if not spend(player, amount) then
		send(player, "Denied", { Reason = "Not enough Cash ($" .. amount .. ")." })
		return
	end
	local total = current + amount
	apply(total)
	remember(key, player, amount)
	local self = targetPlayer == player
	send(player, "Posted", { Name = name, Amount = amount, Total = total, Self = self, Mine = true })
	if pcfg.Announce ~= false then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				send(other, "Posted", { By = player.DisplayName, Name = name, Amount = amount, Total = total, Self = self, You = other == targetPlayer, Kind = kind })
			end
		end
	end
end

local function accept(player, key)
	if typeof(key) ~= "string" then
		return
	end
	for _, entry in ipairs(listBounties(player)) do
		if entry.Key == key then
			local b = entry
			b.Expires = workspace:GetServerTimeNow() + (cfg.Duration or 300)
			active[player] = b
			send(player, "Active", publicBounty(b))
			return
		end
	end
	send(player, "Lost", { Reason = "That bounty isn't on the board any more." })
end

local function targetsThis(b, victimPlayer, model)
	if b.Kind == "Player" then
		return victimPlayer ~= nil and victimPlayer.UserId == b.UserId
	end
	return b.Model == model
end

local function onDeath(model)
	local victimPlayer = Players:GetPlayerFromCharacter(model)
	local killerId = model:GetAttribute("LastAttackerId")
	local when = model:GetAttribute("LastAttackTime") or -math.huge
	if workspace:GetServerTimeNow() - when > (cfg.KillCreditTime or 6) then
		killerId = nil
	end
	local killer = killerId and Players:GetPlayerByUserId(killerId)
	if victimPlayer then
		victimPlayer:SetAttribute("KillStreak", 0)
	end
	if killer and killer ~= victimPlayer then
		killer:SetAttribute("KillStreak", (killer:GetAttribute("KillStreak") or 0) + 1)
		jobProgress(killer, victimPlayer and "PlayerKills" or "NPCKills", 1)
	end
	local holder = victimPlayer or model
	local placed = holder:GetAttribute("PlacedBounty") or 0
	if placed > 0 then
		local key = victimPlayer and ("P" .. victimPlayer.UserId) or npcIds[model]
		local name = victimPlayer and victimPlayer.DisplayName or model.Name
		local h = model:FindFirstChildOfClass("Humanoid")
		if h and h.DisplayName ~= "" and not victimPlayer then
			name = h.DisplayName
		end
		if killer and killer ~= victimPlayer then
			holder:SetAttribute("PlacedBounty", nil)
			local paid = bonusPay(killer, placed)
			pay(killer, paid)
			crewShare(killer, paid)
			send(killer, "Complete", { Name = name, Reward = paid, Price = true })
			if key then
				settled(key)
			end
		elseif not victimPlayer then
			holder:SetAttribute("PlacedBounty", nil)
			if key then
				refund(key, name)
			end
		end
	end
	for hunter, b in pairs(active) do
		if targetsThis(b, victimPlayer, model) then
			if killer == hunter then
				local ls = leaderstats(hunter)
				local cash, claimed = ls:FindFirstChild("Cash"), ls:FindFirstChild("Bounties")
				local reward = bonusPay(hunter, math.max(0, b.Reward - (b.Placed or 0)))
				if cash then
					cash.Value = cash.Value + reward
				end
				crewShare(hunter, reward)
				if claimed then
					claimed.Value = claimed.Value + 1
				end
				active[hunter] = nil
				send(hunter, "Complete", { Name = b.Name, Reward = reward })
				jobProgress(hunter, "Bounties", 1)
			elseif b.Kind == "NPC" then
				active[hunter] = nil
				send(hunter, "Lost", { Reason = "Someone else took down " .. b.Name .. "." })
			end
		end
	end
end

local function watchCharacter(model)
	local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.Died:Connect(function()
			onDeath(model)
		end)
	end
end

local shownOn = {} 

local function setFace(photo, model)
	local old = photo:FindFirstChild("Face")
	if old then
		old:Destroy()
	end
	local head = model and model:FindFirstChild("Head")
	if not head then
		return
	end
	local was = model.Archivable
	model.Archivable = true
	local ok, copy = pcall(function()
		return model:Clone()
	end)
	model.Archivable = was
	if not ok or not copy then
		return
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	local view = Instance.new("ViewportFrame")
	view.Name = "Face"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient = Color3.fromRGB(190, 175, 160)
	view.Parent = photo
	copy.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 34
	local copyHead = copy:FindFirstChild("Head") or head
	camera.CFrame = CFrame.lookAt((copyHead.CFrame * CFrame.new(0, 0.25, -3.2)).Position, copyHead.Position + Vector3.new(0, 0.1, 0))
	camera.Parent = view
	view.CurrentCamera = camera
end

local function refreshPosters()
	local list = listBounties(nil)
	for i, gui in ipairs(posterGuis) do
		local e = list[i]
		gui.PosterName.Text = e and string.upper(e.Name) or ""
		gui.Reward.Text = e and ("$" .. e.Reward) or "NO BOUNTY"
		gui.Photo.Image = (e and e.Kind == "Player") and ("rbxthumb://type=AvatarHeadShot&id=" .. e.UserId .. "&w=150&h=150") or ""
		gui.Photo.BackgroundTransparency = e and 0 or 0.6
		local model = e and e.Kind == "NPC" and e.Model or nil
		if shownOn[i] ~= model then
			shownOn[i] = model
			setFace(gui.Photo, model)
		end
	end
end

function BountyService.init()
	if cfg.Enabled == false then
		return
	end
	Remote = Net.get("Bounty")
	local map = workspace:FindFirstChild("SBRMap")
	local base
	if map then
		base = (map:GetAttribute("Origin") or Vector3.new()) + (cfg.BoardOffset or Vector3.new(-20, 0, 140))
	else
		local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
		base = spawn and (spawn.Position + Vector3.new(-14, -0.5, -8)) or Vector3.new(-20, 0, 0)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ground = workspace:Raycast(base + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), params)
	if ground then
		base = ground.Position
	end
	local facing = cfg.BoardFacing or Vector3.new(1, 0, 0.5)
	local model, prompt = buildBoard(CFrame.lookAt(base, base + Vector3.new(facing.X, 0, facing.Z)))
	model.Parent = map or workspace

	rollJobs()
	local function boardData(player)
		return {
			Bounties = listBounties(player),
			Active = active[player] and publicBounty(active[player]) or nil,
			Jobs = jobsFor(player),
			JobsUntil = jobsUntil,
			Shop = shopFor(player),
			Stable = stableFor(player),
			PlaceAmount = cfg.PlaceAmount or 100,
			Targets = postTargets(player),
			Post = { Min = pcfg.Min or 25, Max = pcfg.Max or 5000, Cap = pcfg.Cap or 10000, Quick = pcfg.Quick },
		}
	end
	prompt.Triggered:Connect(function(player)
		send(player, "Open", boardData(player))
	end)
	Adapter.on("Hit", function(attackerPlayer, _, damage)
		jobProgress(attackerPlayer, "Damage", damage)
	end)
	Adapter.on("PerfectBlock", function(defender)
		jobProgress(Players:GetPlayerFromCharacter(defender), "PerfectBlocks", 1)
	end)
	Adapter.on("PerfectDodge", function(dodger)
		jobProgress(Players:GetPlayerFromCharacter(dodger), "PerfectDodges", 1)
	end)
	local C = corpseService()
	if C and C.OnTaken then
		table.insert(C.OnTaken, function(player, partId)
			jobProgress(player, "Corpse", 1)
			local posted = corpsePosted[partId] or 0
			if posted > 0 then
				corpsePosted[partId] = nil
				settled("C" .. partId)
				local paid = bonusPay(player, posted)
				pay(player, paid)
				send(player, "Complete", { Name = "THE SAINT'S CORPSE", Reward = paid, Price = true })
			end
			local b = active[player]
			if b and b.Kind == "Corpse" and b.Part == partId then
				local ls = leaderstats(player)
				local cash, claimed = ls:FindFirstChild("Cash"), ls:FindFirstChild("Bounties")
				local reward = bonusPay(player, math.max(0, b.Reward - (b.Placed or 0)))
				if cash then
					cash.Value = cash.Value + reward
				end
				if claimed then
					claimed.Value = claimed.Value + 1
				end
				active[player] = nil
				send(player, "Complete", { Name = b.Name, Reward = reward })
				jobProgress(player, "Bounties", 1)
			end
		end)
	end
	local A = arrowService()
	if A and A.OnTaken then
		table.insert(A.OnTaken, function(player)
			if arrowPosted > 0 then
				local paid = bonusPay(player, arrowPosted)
				arrowPosted = 0
				settled("ARROW")
				pay(player, paid)
				send(player, "Complete", { Name = "THE REQUIEM ARROW", Reward = paid, Price = true, Arrow = true })
			end
			for hunter, b in pairs(active) do
				if b.Kind == "Arrow" then
					if hunter == player then
						local ls = leaderstats(hunter)
						local cash, claimed = ls:FindFirstChild("Cash"), ls:FindFirstChild("Bounties")
						local reward = bonusPay(hunter, math.max(0, b.Reward - (b.Placed or 0)))
						if cash then
							cash.Value = cash.Value + reward
						end
						if claimed then
							claimed.Value = claimed.Value + 1
						end
						active[hunter] = nil
						send(hunter, "Complete", { Name = b.Name, Reward = reward })
						jobProgress(hunter, "Bounties", 1)
					else
						active[hunter] = nil
						send(hunter, "Lost", { Reason = player.DisplayName .. " took the Requiem Arrow." })
					end
				end
			end
		end)
	end
	local K = karsModule()
	if K and K.OnTaken then
		table.insert(K.OnTaken, function(player)
			for hunter, b in pairs(active) do
				if b.Kind == "Stone" then
					if hunter == player then
						local ls = leaderstats(hunter)
						local cash, claimed = ls:FindFirstChild("Cash"), ls:FindFirstChild("Bounties")
						local reward = bonusPay(hunter, b.Reward)
						if cash then
							cash.Value = cash.Value + reward
						end
						if claimed then
							claimed.Value = claimed.Value + 1
						end
						active[hunter] = nil
						send(hunter, "Complete", { Name = b.Name, Reward = reward })
						jobProgress(hunter, "Bounties", 1)
					else
						active[hunter] = nil
						send(hunter, "Lost", { Reason = player.DisplayName .. " took the Red Stone of Aja." })
					end
				end
			end
		end)
	end
	if A and A.OnSpawned then
		table.insert(A.OnSpawned, function()
			local reward = ((TuskConfig.RequiemArrow or {}).Bounty or 250) + arrowPosted
			for _, p in ipairs(Players:GetPlayers()) do
				send(p, "ArrowBounty", { Reward = reward, Placed = arrowPosted > 0 and arrowPosted or nil })
			end
		end)
	end
	if A and A.OnVanished then
		table.insert(A.OnVanished, function()
			for hunter, b in pairs(active) do
				if b.Kind == "Arrow" then
					active[hunter] = nil
					send(hunter, "Lost", { Reason = "The Requiem Arrow vanished before you found it." })
				end
			end
		end)
	end
	Remote.OnServerEvent:Connect(function(player, action, key)
		if action == "Accept" then
			accept(player, key)
		elseif action == "Abandon" then
			active[player] = nil
			send(player, "Cleared", {})
		elseif action == "Buy" then
			buy(player, key)
			send(player, "Refresh", boardData(player))
		elseif action == "Place" then
			place(player, key)
			send(player, "Refresh", boardData(player))
		elseif action == "Post" then
			post(player, key)
			send(player, "Refresh", boardData(player))
		elseif action == "BuyHorse" then
			buyHorse(player, key)
			send(player, "Refresh", boardData(player))
		elseif action == "NameHorse" then
			nameHorse(player, key)
			send(player, "Refresh", boardData(player))
		end
	end)

	local function onPlayer(player)
		leaderstats(player)
		player.CharacterAdded:Connect(watchCharacter)
		if player.Character then
			task.spawn(watchCharacter, player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		active[player] = nil
		if (player:GetAttribute("PlacedBounty") or 0) > 0 then
			refund("P" .. player.UserId, player.DisplayName)
		end
		for hunter, b in pairs(active) do
			if b.Kind == "Player" and b.UserId == player.UserId then
				active[hunter] = nil
				send(hunter, "Lost", { Reason = b.Name .. " left the game." })
			end
		end
	end)
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		task.spawn(watchCharacter, model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(function(model)
		task.spawn(watchCharacter, model)
	end)
	CollectionService:GetInstanceRemovedSignal("SpinFighter"):Connect(function(model)
		local key = npcIds[model]
		if key and (model:GetAttribute("PlacedBounty") or 0) > 0 then
			model:SetAttribute("PlacedBounty", nil)
			refund(key, model.Name)
		end
	end)

	local acc, posterAcc = 0, 5
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		posterAcc = posterAcc + dt
		if acc >= 1 then
			acc = 0
			local now = workspace:GetServerTimeNow()
			if now >= jobsUntil then
				rollJobs()
			end
			for hunter, b in pairs(active) do
				if now > b.Expires then
					active[hunter] = nil
					send(hunter, "Lost", { Reason = "Your bounty on " .. b.Name .. " ran out." })
				elseif b.Kind == "NPC" and not (b.Model and b.Model.Parent) then
					active[hunter] = nil
					send(hunter, "Lost", { Reason = b.Name .. " is gone." })
				end
			end
		end
		if posterAcc >= 5 then
			posterAcc = 0
			refreshPosters()
		end
	end)
end

return BountyService
end

__modules["CombatAdapter"] = function()


local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Net = __require("Net")
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local FX = Net.get("SpinFX")

local Adapter = {}

Adapter.Settings = {
	FriendlyFire = false, 
	BlockAttribute = "Blocking", 
	BlockDamageMultiplier = 0.35,
	BlockKnockbackMultiplier = 0.3,
	IFrameAttribute = "IFrames", 
	ArmorAttribute = "Armored", 
	MaxKnockback = 90, 
	MaxStun = 1.0, 
	StunAttribute = "Stunned",
	StunWalkSpeedMultiplier = 0.15,
	StunImmunityAfter = 0.5, 
	KnockbackDuration = 0.18,
	KnockbackForce = 3000, 
}

Adapter.Hooks = {
	ApplyDamage = nil, 
	ApplyStun = nil, 
	IsBlocking = nil, 
	CanAct = nil, 
	CanBeHit = nil, 
}

local moveMods = setmetatable({}, { __mode = "k" }) 
local stunState = setmetatable({}, { __mode = "k" }) 

function Adapter.getAlive(player)
	local character = player and player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil
	end
	return character, humanoid, root
end

function Adapter.isStunned(character)
	return character:GetAttribute(Adapter.Settings.StunAttribute) == true
end

function Adapter.canAct(player)
	local character = Adapter.getAlive(player)
	if not character then
		return false
	end
	if Adapter.isStunned(character) then
		return false
	end
	if character:GetAttribute("DinoThrall") then
		return false
	end
	if character:GetAttribute("TimeStopped") then
		return false
	end
	if Adapter.Hooks.CanAct and not Adapter.Hooks.CanAct(player) then
		return false
	end
	return true
end

function Adapter.canBeHit(attackerPlayer, targetCharacter)
	if not targetCharacter or (attackerPlayer and targetCharacter == attackerPlayer.Character) then
		return false
	end
	local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	if targetCharacter:GetAttribute(Adapter.Settings.IFrameAttribute) == true then
		return false
	end
	if targetCharacter:FindFirstChildOfClass("ForceField") then
		return false
	end
	if attackerPlayer and targetCharacter:GetAttribute("DinoThrall") == attackerPlayer.UserId then
		return false
	end
	if not Adapter.Settings.FriendlyFire and attackerPlayer then
		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if targetPlayer and not attackerPlayer.Neutral and not targetPlayer.Neutral and targetPlayer.Team == attackerPlayer.Team then
			return false
		end
	end
	local crewId = targetCharacter:GetAttribute("CrewId")
	if crewId and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("CrewId") == crewId then
			return false
		end
	end
	local team = targetCharacter:GetAttribute("RaidTeam")
	if team and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("RaidTeam") == team then
			return false
		end
	end
	if targetCharacter:GetAttribute("RacePeace") or (attackerPlayer and attackerPlayer.Character and attackerPlayer.Character:GetAttribute("RacePeace")) then
		return false
	end
	if Adapter.Hooks.CanBeHit and not Adapter.Hooks.CanBeHit(attackerPlayer, targetCharacter) then
		return false
	end
	return true
end

function Adapter.setMoveModifier(humanoid, key, multiplier)
	local state = moveMods[humanoid]
	if not state then
		state = { mods = {}, product = 1, base = humanoid.WalkSpeed }
		moveMods[humanoid] = state
	end
	local base = state.base or 16
	if state.product > 1e-3 then
		local derived = humanoid.WalkSpeed / state.product
		if derived == derived and derived < math.huge then
			base = derived
		end
	end
	state.base = base
	state.mods[key] = multiplier
	local product = 1
	for _, m in pairs(state.mods) do
		product = product * m
	end
	state.product = product
	humanoid.WalkSpeed = base * product
end

function Adapter.isFrontal(attackerPlayer, targetCharacter, info)
	local d = TuskConfig.Defense or {}
	if d.FrontOnly == false then
		return true
	end
	local root = targetCharacter:FindFirstChild("HumanoidRootPart")
	local attacker = attackerPlayer and attackerPlayer.Character
	local from = attacker and attacker:FindFirstChild("HumanoidRootPart")
	local source = from and from.Position or (info and info.Position)
	if not root or not source then
		return true
	end
	local offset = Vector3.new(source.X - root.Position.X, 0, source.Z - root.Position.Z)
	if offset.Magnitude < 0.5 then
		return true
	end
	return root.CFrame.LookVector:Dot(offset.Unit) >= -0.1
end

function Adapter.isBlocking(character)
	if Adapter.Hooks.IsBlocking then
		return Adapter.Hooks.IsBlocking(character) == true
	end
	return character:GetAttribute(Adapter.Settings.BlockAttribute) == true
end

function Adapter.applyStun(humanoid, duration)
	duration = math.min(duration, Adapter.Settings.MaxStun)
	if duration <= 0 then
		return false
	end
	if humanoid.Parent and humanoid.Parent:GetAttribute(Adapter.Settings.ArmorAttribute) == true then
		return false
	end
	if Adapter.Hooks.ApplyStun then
		return Adapter.Hooks.ApplyStun(humanoid, duration)
	end
	local character = humanoid.Parent
	local state = stunState[humanoid] or { token = 0, immuneUntil = 0 }
	stunState[humanoid] = state
	local now = os.clock()
	if now < state.immuneUntil and not Adapter.isStunned(character) then
		return false 
	end
	state.token = state.token + 1
	local token = state.token
	character:SetAttribute(Adapter.Settings.StunAttribute, true)
	Adapter.setMoveModifier(humanoid, "Stun", Adapter.Settings.StunWalkSpeedMultiplier)
	task.delay(duration, function()
		if state.token ~= token or not humanoid.Parent then
			return
		end
		character:SetAttribute(Adapter.Settings.StunAttribute, nil)
		Adapter.setMoveModifier(humanoid, "Stun", nil)
		state.immuneUntil = os.clock() + Adapter.Settings.StunImmunityAfter
	end)
	return true
end

function Adapter.clearStun(humanoid, immunity)
	local state = stunState[humanoid] or { token = 0, immuneUntil = 0 }
	stunState[humanoid] = state
	state.token = state.token + 1
	state.immuneUntil = os.clock() + (immunity or 0)
	if humanoid.Parent then
		humanoid.Parent:SetAttribute(Adapter.Settings.StunAttribute, nil)
	end
	Adapter.setMoveModifier(humanoid, "Stun", nil)
end

local function finite(x)
	return type(x) == "number" and x == x and x > -1e7 and x < 1e7
end
Adapter.finite = finite

function Adapter.applyKnockback(character, direction, strength, upward)
	local root = character:FindFirstChild("HumanoidRootPart")
	strength = math.min(strength or 0, Adapter.Settings.MaxKnockback)
	upward = upward or strength * 0.3
	if not root or not finite(strength) or not finite(upward) or (strength <= 0 and upward <= 0) then
		return
	end
	if character:GetAttribute(Adapter.Settings.ArmorAttribute) == true then
		return
	end
	local flat = Vector3.new()
	if typeof(direction) == "Vector3" and finite(direction.X) and finite(direction.Z) then
		flat = Vector3.new(direction.X, 0, direction.Z)
	end
	if flat.Magnitude < 1e-3 then
		local look = root.CFrame.LookVector
		flat = Vector3.new(-look.X, 0, -look.Z)
		if flat.Magnitude < 1e-3 then
			flat = Vector3.new(0, 0, 1)
		end
	end
	for _, old in ipairs(root:GetChildren()) do
		if old.Name == "SpinKnockback" then
			old:Destroy()
		end
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "SpinKnockback"
	attachment.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	local mass = root.AssemblyMass
	velocity.MaxForce = (finite(mass) and mass > 0 and mass or 20) * (Adapter.Settings.KnockbackForce or 3000)
	velocity.VectorVelocity = flat.Unit * strength + Vector3.new(0, math.min(upward, Adapter.Settings.MaxKnockback), 0)
	velocity.Parent = attachment
	Debris:AddItem(attachment, Adapter.Settings.KnockbackDuration)
end


Adapter.DodgeHandlers = {}

Adapter.Listeners = {}
function Adapter.on(name, fn)
	Adapter.Listeners[name] = Adapter.Listeners[name] or {}
	table.insert(Adapter.Listeners[name], fn)
end
function Adapter.emit(name, ...)
	for _, fn in ipairs(Adapter.Listeners[name] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[CombatAdapter] " .. name .. " listener: " .. tostring(err))
		end
	end
end

function Adapter.dealHit(attackerPlayer, targetCharacter, info)
	if targetCharacter and attackerPlayer and targetCharacter ~= attackerPlayer.Character then
		for attribute, handler in pairs(Adapter.DodgeHandlers) do
			if targetCharacter:GetAttribute(attribute) then
				pcall(handler, attackerPlayer, targetCharacter, info)
				return false
			end
		end
	end
	local writer = attackerPlayer and attackerPlayer.Character
	if writer and targetCharacter and (writer:GetAttribute("CantAttackUntil") or 0) > workspace:GetServerTimeNow()
		and writer:GetAttribute("CantAttack") ~= nil and writer:GetAttribute("CantAttack") == targetCharacter:GetAttribute("RohanToken") then
		Adapter.emit("Written", writer, targetCharacter)
		return false
	end
	if attackerPlayer and targetCharacter and targetCharacter ~= attackerPlayer.Character
		and (targetCharacter:GetAttribute("DashDodgeUntil") or 0) > workspace:GetServerTimeNow()
		and not targetCharacter:GetAttribute("DashDodged") then
		targetCharacter:SetAttribute("DashDodged", true)
		Adapter.emit("PerfectDodge", targetCharacter, attackerPlayer)
		return false
	end
	if not Adapter.canBeHit(attackerPlayer, targetCharacter) then
		return false
	end
	local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
	if attackerPlayer and attackerPlayer.Character and (attackerPlayer.Character:GetAttribute("KCResultUntil") or 0) > workspace:GetServerTimeNow() then
		info.Unblockable = true
	end
	local blocked = not info.Unblockable and Adapter.isBlocking(targetCharacter) and Adapter.isFrontal(attackerPlayer, targetCharacter, info)
	local s = Adapter.Settings
	local d = TuskConfig.Defense or {}
	local guardBreak = false
	if blocked then
		local now = workspace:GetServerTimeNow()
		local start = targetCharacter:GetAttribute("BlockStart")
		if attackerPlayer and start and now - start <= (d.ParryWindow or 0.2) and targetCharacter:GetAttribute("BlockCanParry") then
			targetCharacter:SetAttribute("BlockCanParry", nil)
			local attacker = attackerPlayer.Character
			local ah = attacker and attacker:FindFirstChildOfClass("Humanoid")
			if ah then
				Adapter.applyStun(ah, d.ParryStun or 1)
				local ar = attacker:FindFirstChild("HumanoidRootPart")
				local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
				if ar and tr then
					Adapter.applyKnockback(attacker, ar.Position - tr.Position, 22, 6)
				end
			end
			FX:FireAllClients("Parry", { Defender = targetCharacter, Attacker = attacker, Position = info.Position })
			Adapter.emit("PerfectBlock", targetCharacter, attackerPlayer)
			return false
		end
		local meter = (targetCharacter:GetAttribute("BlockMeter") or d.MaxMeter or 100) - info.Damage * (d.MeterPerDamage or 4)
		targetCharacter:SetAttribute("BlockMeter", math.max(meter, 0))
		targetCharacter:SetAttribute("LastBlockHit", now)
		if meter <= 0 then
			guardBreak = true
			blocked = false
			targetCharacter:SetAttribute(s.BlockAttribute, nil)
			targetCharacter:SetAttribute("GuardBrokenUntil", now + (d.GuardBreakLockout or 3))
			Adapter.setMoveModifier(humanoid, "Block", nil)
		end
	end

	local damage = info.Damage * (blocked and s.BlockDamageMultiplier or 1)
	local attackerCharacter = attackerPlayer and attackerPlayer.Character
	if attackerCharacter then
		damage = damage * (attackerCharacter:GetAttribute("CorpseDamage") or 1)
		if (attackerCharacter:GetAttribute("AmbushUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("AmbushUntil", nil)
			damage = damage * ((TuskConfig.Sneak and TuskConfig.Sneak.AmbushMultiplier) or 1.5)
			info.Ambush = true
		end
		if (attackerCharacter:GetAttribute("CounterUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("CounterUntil", nil)
			damage = damage * ((TuskConfig.Defense and TuskConfig.Defense.CounterMultiplier) or 1.4)
			info.Counter = true
		end
	end
	damage = damage * (targetCharacter:GetAttribute("CorpseResist") or 1)
	local shopNow = workspace:GetServerTimeNow()
	if attackerCharacter and (attackerCharacter:GetAttribute("ShopDamageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ShopDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ShopResistUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ShopResist") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ArrowDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ArrowResist") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("PalmDamage") or 1)
	end
	if (targetCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("PalmResist") or 1)
	end
	if attackerCharacter and attackerCharacter:GetAttribute("Awakened") then
		damage = damage * (attackerCharacter:GetAttribute("AwakenDamage") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("SpinBoostUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("SpinBoostDamage") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("ScanBonusUntil") or 0) > shopNow and (targetCharacter:GetAttribute("ScannedUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ScanBonus") or 1)
	end
	if (targetCharacter:GetAttribute("CloudSuitUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("CloudSuitResist") or 1)
	end
	if (targetCharacter:GetAttribute("MisfortuneUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("MisfortuneMultiplier") or 1)
	end
	if (targetCharacter:GetAttribute("HustleResistUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("HustleResist") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("HustleDamageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("HustleDamage") or 1)
	end
	if (targetCharacter:GetAttribute("RelocatedUntil") or 0) > shopNow and info.Source ~= "SmoothRelocate" then
		damage = damage * (targetCharacter:GetAttribute("RelocatedBonus") or 1)
		targetCharacter:SetAttribute("RelocatedUntil", nil)
		info.Relocated = true
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("KCResultUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("KCResultDamage") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("HairRageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("HairRageDamage") or 1)
	end
	local keep = targetCharacter:GetAttribute("LoveTrainKeep")
	if type(keep) == "number" and info.Source ~= "LoveTrainMisfortune" then
		local shed = damage * (1 - math.clamp(keep, 0, 1))
		damage = damage - shed
		if shed > 0 then
			Adapter.emit("LoveTrainShed", attackerPlayer, targetCharacter, shed, info)
		end
	end
	local knockback = info.Knockback * (blocked and s.BlockKnockbackMultiplier or 1)
	if attackerCharacter and (attackerCharacter:GetAttribute("HustleDamageUntil") or 0) > workspace:GetServerTimeNow() then
		knockback = knockback * (attackerCharacter:GetAttribute("HustleKnockback") or 1)
	end
	local finisher = attackerCharacter and not blocked and (attackerCharacter:GetAttribute("BGFinisherUntil") or 0) > workspace:GetServerTimeNow()
		and attackerCharacter:GetAttribute("BGFinisher")
	if finisher == "Uppercut" or finisher == "Downslam" then
		local bg = TuskConfig.BGCombat or {}
		local copy = {}
		for k, v in pairs(info) do
			copy[k] = v
		end
		info = copy
		info.Finisher = finisher
		if finisher == "Uppercut" then
			knockback = bg.UppercutPush or 6
			info.Launch = bg.UppercutLaunch or 62
			info.Stun = math.max(info.Stun or 0, bg.UppercutStun or 1)
		else
			knockback = 0
			info.Launch = nil
			info.Stun = math.max(info.Stun or 0, bg.DownslamStun or 1)
		end
	end
	local untouched = type(keep) == "number" and keep <= 0 and info.Source ~= "LoveTrainMisfortune"
	if untouched then
		knockback = 0
		local copy = {}
		for k, v in pairs(info) do
			copy[k] = v
		end
		info = copy
		info.Stun = 0
		info.Launch = nil
	end

	if attackerPlayer then
		targetCharacter:SetAttribute("LastAttackerId", attackerPlayer.UserId)
		targetCharacter:SetAttribute("LastAttackTime", workspace:GetServerTimeNow())
	end
	if Adapter.Hooks.ApplyDamage then
		Adapter.Hooks.ApplyDamage(attackerPlayer, humanoid, damage, info)
	else
		humanoid:TakeDamage(damage)
	end
	if guardBreak then
		Adapter.applyStun(humanoid, math.max(info.Stun or 0, d.GuardBreakStun or 1))
		FX:FireAllClients("GuardBreak", { Victim = targetCharacter, Position = info.Position })
	elseif not blocked then
		Adapter.applyStun(humanoid, info.Stun or 0)
	end
	local launch = info.Launch and info.Launch * (blocked and s.BlockKnockbackMultiplier or 1) or nil
	local direction = info.Direction
	if typeof(direction) ~= "Vector3" then
		local ar = attackerCharacter and attackerCharacter:FindFirstChild("HumanoidRootPart")
		local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
		direction = (ar and tr) and (tr.Position - ar.Position) or nil
	end
	Adapter.applyKnockback(targetCharacter, direction, knockback, launch)
	if info.Finisher and not untouched then
		local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
		if info.Finisher == "Downslam" and tr and targetCharacter:GetAttribute(s.ArmorAttribute) ~= true then
			for _, old in ipairs(tr:GetChildren()) do
				if old.Name == "SpinKnockback" then
					old:Destroy()
				end
			end
			local attachment = Instance.new("Attachment")
			attachment.Name = "SpinKnockback"
			attachment.Parent = tr
			local velocity = Instance.new("LinearVelocity")
			velocity.Attachment0 = attachment
			velocity.RelativeTo = Enum.ActuatorRelativeTo.World
			local mass = tr.AssemblyMass
			velocity.MaxForce = (finite(mass) and mass > 0 and mass or 20) * (s.KnockbackForce or 3000)
			velocity.VectorVelocity = Vector3.new(0, -((TuskConfig.BGCombat or {}).DownslamSpeed or 90), 0)
			velocity.Parent = attachment
			Debris:AddItem(attachment, s.KnockbackDuration)
		end
		FX:FireAllClients(info.Finisher == "Downslam" and "BGSlam" or "BGUppercut", { Victim = targetCharacter, Attacker = attackerCharacter, Position = tr and tr.Position or info.Position })
	end
	if not blocked and Adapter.BGCombat then
		Adapter.BGCombat.onHitTaken(targetCharacter, damage)
	end

	FX:FireAllClients("Hit", {
		Position = info.Position,
		Level = info.Level,
		Perfect = info.Perfect,
		Blocked = blocked,
		Victim = targetCharacter,
		Source = info.Source,
		AttackerId = attackerPlayer and attackerPlayer.UserId or 0,
	})
	if attackerPlayer and typeof(attackerPlayer) == "Instance" then
		FX:FireClient(attackerPlayer, "Damage", {
			Position = info.Position,
			Amount = math.floor(damage + 0.5),
			Blocked = blocked,
			Perfect = info.Perfect,
		})
	end
	Adapter.emit("Hit", attackerPlayer, targetCharacter, damage, info)
	return true, damage
end

return Adapter
end

__modules["CooldownService"] = function()


local Players = game:GetService("Players")

local CooldownService = {}
local readyAt = {} 

function CooldownService.remaining(player, key)
	local list = readyAt[player]
	local t = list and list[key]
	if not t then
		return 0
	end
	return math.max(0, t - os.clock())
end

function CooldownService.isReady(player, key)
	return CooldownService.remaining(player, key) <= 0
end

function CooldownService.start(player, key, duration)
	local list = readyAt[player]
	if not list then
		list = {}
		readyAt[player] = list
	end
	list[key] = os.clock() + duration
end

function CooldownService.reset(player, key)
	if readyAt[player] then
		readyAt[player][key] = nil
	end
end

Players.PlayerRemoving:Connect(function(player)
	readyAt[player] = nil
end)

return CooldownService
end

__modules["CorpseMoves"] = function()


local Shared = nil 
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Moves = __require("TuskMoves")

local CorpseMoves = {}

local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
CorpseMoves.Names = TuskConfig.Corpse.MoveNames

local WorldFX
local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("CorpseMove", data)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function slow(S, target, key, multiplier, seconds)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	S.Adapter.setMoveModifier(humanoid, key, multiplier)
	local token = tostring({})
	target:SetAttribute(key .. "Token", token)
	task.delay(seconds, function()
		if humanoid.Parent and target:GetAttribute(key .. "Token") == token then
			S.Adapter.setMoveModifier(humanoid, key, nil)
			target:SetAttribute(key .. "Token", nil)
		end
	end)
end

local function around(S, player, center, radius, info, pull)
	local character = player.Character
	local count = 0
	for _, target in ipairs(S.Hitbox.inRadius(character, center, radius, 8)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local hitInfo = table.clone(info)
			hitInfo.Position = tr.Position
			hitInfo.Direction = pull and (center - tr.Position) or (tr.Position - center)
			if S.hit(player, target, hitInfo) then
				count = count + 1
			end
		end
	end
	return count
end

local USE = {}

USE.Johnny = function(S, player, state, character, root, aim)
	local dir = S.aim(aim, root)
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Johnny", Phase = "Cast", Direction = dir })
	task.delay(0.2, function()
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		Moves.nail(S, player, state, {
			Origin = S.origin(char, r, Moves.HAND), Direction = dir, Speed = 210, Radius = 1.7, Range = 220,
			Style = "Spinning", Charge = 1, Damage = 15, Stun = 0.6, Knockback = 45, Launch = 12, Source = "CorpseNail",
		})
	end)
end

USE.Gyro = function(S, player, state, character, root, aim)
	local dir = Moves.flat(S.aim(aim, root))
	S.lock(state, 0.5)
	fx({ Character = character, Who = "Gyro", Phase = "Cast", Position = root.Position, Direction = dir, Length = 34 })
	task.delay(0.25, function()
		local _, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		local mid = r.Position + dir * 17
		Moves.boxHit(S, player, CFrame.lookAt(mid, mid + dir), Vector3.new(7, 7, 34), { Damage = 13, Stun = 0.7, Knockback = 35, Launch = 16, Direction = dir, Source = "CorpseSpin" }, 6)
	end)
end

USE.Diego = function(S, player, state, character, root, aim)
	local dir = Moves.flat(S.aim(aim, root))
	local to = Moves.safeStep(character, root, dir, 30) or root.Position
	S.lock(state, 0.7)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	fx({ Character = character, Who = "Diego", Phase = "Leap", From = root.Position, To = to, Time = 0.45 })
	task.delay(0.45, function()
		character:SetAttribute(iframes, nil)
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		char:PivotTo(CFrame.lookAt(to, to + dir))
		around(S, player, to, 10, { Damage = 12, Stun = 0.7, Knockback = 30, Launch = 18, Source = "CorpseCrash" })
		fx({ Character = char, Who = "Diego", Phase = "Slam", Position = to, Radius = 10 })
	end)
end

USE.PorkPie = function(S, player, state, character, root)
	S.lock(state, 0.5)
	fx({ Character = character, Who = "PorkPie", Phase = "Cast", Position = root.Position, Radius = 20 })
	task.delay(0.3, function()
		local _, _, r = S.Adapter.getAlive(player)
		if r then
			around(S, player, r.Position, 20, { Damage = 11, Stun = 1.0, Knockback = 45, Source = "CorpseHooks" }, true)
		end
	end)
end

USE.Sandman = function(S, player, state, character, root, aim)
	local dir = Moves.flat(S.aim(aim, root))
	local to = Moves.safeStep(character, root, dir, 36)
	if not to then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return false
	end
	local from = root.Position
	S.lock(state, 0.5)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	fx({ Character = character, Who = "Sandman", Phase = "Dash", From = from, To = to })
	task.delay(0.2, function()
		character:SetAttribute(iframes, nil)
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		char:PivotTo(CFrame.lookAt(to, to + dir))
		local mid = (from + to) / 2
		Moves.boxHit(S, player, CFrame.lookAt(mid, to), Vector3.new(7, 7, (to - from).Magnitude + 2), { Damage = 9, Stun = 0.6, Knockback = 10, Direction = dir, Source = "CorpseSound" }, 6)
		task.delay(0.45, function()
			around(S, player, mid, 9, { Damage = 6, Stun = 0.6, Knockback = 30, Launch = 18, Source = "CorpseSound" })
			fx({ Character = char, Who = "Sandman", Phase = "Boom", Position = mid })
		end)
	end)
end

USE.MountainTim = function(S, player, state, character, root)
	S.lock(state, 0.8)
	fx({ Character = character, Who = "MountainTim", Phase = "Spin", Position = root.Position, Radius = 14, Time = 0.8 })
	for i = 1, 3 do
		task.delay(i * 0.25, function()
			local _, _, r = S.Adapter.getAlive(player)
			if r then
				around(S, player, r.Position, 14, { Damage = 4, Stun = 0.5, Knockback = 25, Source = "CorpseLasso" }, true)
			end
		end)
	end
end

USE.HotPants = function(S, player, state, character, root)
	local _, humanoid = S.Adapter.getAlive(player)
	S.lock(state, 0.5)
	character:SetAttribute("Armored", true)
	fx({ Character = character, Who = "HotPants", Phase = "Cocoon", Position = root.Position, Time = 2 })
	for i = 1, 5 do
		task.delay(i * 0.3, function()
			if humanoid.Parent and humanoid.Health > 0 then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 6)
			end
		end)
	end
	task.delay(2, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		local _, _, r = S.Adapter.getAlive(player)
		if r then
			around(S, player, r.Position, 9, { Damage = 7, Stun = 0.6, Knockback = 30, Launch = 10, Source = "CorpseFlesh" })
			fx({ Character = character, Who = "HotPants", Phase = "Burst", Position = r.Position })
		end
	end)
end

USE.Blackmore = function(S, player, state, character, root, aim)
	local dir = Moves.flat(S.aim(aim, root))
	S.lock(state, 0.5)
	fx({ Character = character, Who = "Blackmore", Phase = "Curtain", Position = root.Position, Direction = dir, Range = 26, Cone = 70 })
	task.delay(0.3, function()
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		local cosLimit = math.cos(math.rad(35))
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, 26, 8)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			local off = tr and Vector3.new(tr.Position.X - r.Position.X, 0, tr.Position.Z - r.Position.Z)
			if tr and (off.Magnitude < 1 or off.Unit:Dot(dir) >= cosLimit) then
				if S.hit(player, target, { Damage = 12, Stun = 0.6, Knockback = 12, Direction = dir, Position = tr.Position, Source = "CorpseRain" }) then
					slow(S, target, "CorpseRain", 0.6, 2)
				end
			end
		end
	end)
end

USE.Axl = function(S, player, state, character, root)
	S.lock(state, 0.5)
	fx({ Character = character, Who = "Axl", Phase = "Flood", Position = root.Position, Radius = 22 })
	task.delay(0.3, function()
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, 22, 8)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = 8, Stun = 0.6, Knockback = 8, Direction = tr.Position - r.Position, Position = tr.Position, Source = "CorpseGuilt" }) then
				local g = math.min(5, (target:GetAttribute("Guilt") or 0) + 2)
				target:SetAttribute("Guilt", g)
				target:SetAttribute("GuiltAt", os.clock())
				S.fx("Ability", { Act = 12, Move = "Guilt", Phase = "Mark", Target = target, Stacks = g })
			end
		end
	end)
end

USE.Valentine = function(S, player, state, character, root)
	local _, humanoid = S.Adapter.getAlive(player)
	S.lock(state, 0.3)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 15)
	fx({ Character = character, Who = "Valentine", Phase = "Bless", Position = root.Position, Time = 2.5 })
	task.delay(2.5, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
		end
		local _, _, r = S.Adapter.getAlive(player)
		if r then
			around(S, player, r.Position, 12, { Damage = 9, Stun = 0.6, Knockback = 35, Source = "CorpseLight" })
			fx({ Character = character, Who = "Valentine", Phase = "Pulse", Position = r.Position, Radius = 12 })
		end
	end)
end

USE.DiegoAU = function(S, player, state, character, root, aim)
	local g = TuskConfig.DiegoAU and TuskConfig.DiegoAU.Revolver
	if not S.fireKnife or not g then
		return false
	end
	local total = g.Draw + g.Shots * g.Every
	S.lock(state, total + 0.25)
	local life = state.Life
	fx({ Character = character, Who = "DiegoAU", Phase = "Draw", Draw = g.Draw, Every = g.Every, Shots = g.Shots, Time = total + 0.6 })
	for i = 1, g.Shots do
		task.delay(g.Draw + (i - 1) * g.Every, function()
			local char, _, r = S.Adapter.getAlive(player)
			if not r or state.Life ~= life then
				return
			end
			local dir = S.aim(aim, r)
			dir = (CFrame.lookAt(Vector3.zero, dir) * CFrame.Angles(math.rad((math.random() - 0.5) * 2.5), math.rad((math.random() - 0.5) * 3.5), 0)).LookVector
			local muzzle = S.origin(char, r, CFrame.new(1, 0.6, -2.4))
			local last = i == g.Shots
			S.fireKnife(player, state, {
				Origin = muzzle,
				Direction = dir,
				Speed = g.Speed,
				Radius = 0.5,
				Range = g.Range,
				Style = "Bullet",
				OnHit = function(target, position)
					S.hit(player, target, { Damage = last and g.LastShotDamage or g.Damage, Stun = g.Stun, Knockback = last and 20 or g.Knockback, Direction = dir, Position = position, Source = "DiegoAURevolver" })
				end,
			})
			fx({ Character = char, Who = "DiegoAU", Phase = "Shot", Index = i, Position = muzzle, Direction = dir, Last = last })
		end)
	end
end

USE.Josuke = function(S, player, state, character, root)
	local c = TuskConfig.Josuke and TuskConfig.Josuke.CorpseSilence or { Radius = 20, Time = 3.5, Damage = 5 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Josuke", Phase = "Silence", Position = root.Position, Radius = c.Radius, Time = c.Time })
	task.delay(0.3, function()
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Radius, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = c.Damage, Stun = 0.4, Knockback = 6, Direction = tr.Position - r.Position, Position = tr.Position, Source = "JosukeSound" }) then
				target:SetAttribute("SilencedUntil", workspace:GetServerTimeNow() + c.Time)
			end
		end
	end)
end

USE.Tooru = function(S, player, state, character, root)
	local c = TuskConfig.Tooru and TuskConfig.Tooru.CorpseCalamity or { Radius = 24, Delay = 0.6, Damage = 8, Stun = 0.7, Knockback = 12 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Tooru", Phase = "Calamity", Position = root.Position, Radius = c.Radius })
	local kinds = { "Girder", "Pot", "Sign", "Branch" }
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 8)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local spot = tr.Position
			local kind = kinds[math.random(1, #kinds)]
			S.fx("Ability", { Act = 16, Move = "Debris", Phase = "Lock", Position = spot, Lock = c.Delay })
			task.delay(math.max(0, c.Delay - 0.3), function()
				S.fx("Ability", { Act = 16, Move = "Calamity", Phase = "Fall", Position = spot, Kind = kind, Radius = 5, FallTime = 0.3 })
			end)
			task.delay(c.Delay, function()
				local char = player.Character
				if char and target.Parent and (tr.Position - spot).Magnitude <= 5.5 then
					local away = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = spot, Source = "TooruCorpse" })
				end
				S.fx("Ability", { Act = 16, Move = "Calamity", Phase = "Land", Position = spot, Kind = kind, Radius = 5 })
			end)
		end
	end
end

USE.Jodio = function(S, player, state, character, root)
	local c = TuskConfig.Jodio and TuskConfig.Jodio.CorpseRain or { Radius = 20, Delay = 0.5, Damage = 9, Stun = 0.8 }
	S.lock(state, 0.4)
	local center = root.Position
	S.fx("Ability", { Character = character, Act = 17, Move = "HeavyRain", Phase = "Cloud", Position = center - Vector3.new(0, 3, 0), Radius = c.Radius, Time = c.Delay + 0.4, Windup = c.Delay })
	task.delay(c.Delay, function()
		local char, _, r = S.Adapter.getAlive(player)
		if not r then
			return
		end
		local hits = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, center, c.Radius, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 4, Direction = Vector3.new(0, -1, 0), Position = tr.Position, Source = "JodioCorpse" }) then
				target:SetAttribute("SoakedUntil", workspace:GetServerTimeNow() + 5)
				table.insert(hits, tr.Position)
			end
		end
		S.fx("Ultimate", { Character = char, Act = 17, Phase = "Crush", Position = center, Radius = c.Radius, Hits = hits })
	end)
end

USE.JohnRod = function(S, player, state, character, root)
	local c = TuskConfig.JohnRod and TuskConfig.JohnRod.CorpseSnap or { Radius = 18, Damage = 8, Stun = 0.7 }
	S.lock(state, 0.4)
	local remote = character:GetAttribute("StandRemotePos")
	local center = typeof(remote) == "Vector3" and remote or root.Position
	S.fx("Ultimate", { Character = character, Act = 18, Phase = "Snap", Position = center, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, center, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local away = Vector3.new(tr.Position.X - center.X, 0, tr.Position.Z - center.Z)
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 18, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "JohnRodSnap" })
		end
	end
end

USE.Polnareff = function(S, player, state, character, root)
	local c = TuskConfig.Polnareff and TuskConfig.Polnareff.CorpseWhirl or { Radius = 14, Damage = 9, Stun = 0.7 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Polnareff", Phase = "Whirl", Position = root.Position, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local away = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 20, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "PolnareffCorpse" })
		end
	end
end

USE.Joseph = function(S, player, state, character, root)
	local c = TuskConfig.Joseph and TuskConfig.Joseph.CorpseHamon or { Radius = 16, Damage = 8, Stun = 1.0 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Joseph", Phase = "Hamon", Position = root.Position, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 8, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Source = "JosephCorpse" })
		end
	end
end

USE.YoungJoseph = USE.Joseph
USE.Caesar = USE.Joseph

USE.Dio = function(S, player, state, character, root)
	local c = TuskConfig.Dio and TuskConfig.Dio.CorpseDrain or { Radius = 18, Damage = 7, Stun = 0.6, HealPerDamage = 0.6 }
	S.lock(state, 0.5)
	fx({ Character = character, Who = "Dio", Phase = "Drain", Position = root.Position, Radius = c.Radius })
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local healed = 0
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		local hum = target:FindFirstChildOfClass("Humanoid")
		if tr and hum then
			local before = hum.Health
			if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Source = "DioCorpse" }) then
				healed = healed + math.max(0, before - hum.Health) * c.HealPerDamage
			end
		end
	end
	if humanoid and healed > 0 then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + healed)
	end
end

USE.Jotaro = function(S, player, state, character, root)
	local c = TuskConfig.Jotaro and TuskConfig.Jotaro.CorpseOra or { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }
	S.lock(state, c.Hits * c.Gap + 0.3)
	fx({ Character = character, Who = "Jotaro", Phase = "Barrage", Position = root.Position, Radius = c.Radius, Time = c.Hits * c.Gap })
	for i = 1, c.Hits do
		task.delay((i - 1) * c.Gap, function()
			local char = player.Character
			local r = char and char:FindFirstChild("HumanoidRootPart")
			if not r then
				return
			end
			local last = i == c.Hits
			for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Radius, 10)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr then
					local away = Vector3.new(tr.Position.X - r.Position.X, 0, tr.Position.Z - r.Position.Z)
					S.hit(player, target, { Damage = last and c.FinalDamage or c.Damage, Stun = c.Stun, Knockback = last and 40 or 0, Launch = last and 12 or nil, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "JotaroCorpse" })
				end
			end
		end)
	end
end

USE.Rohan = function(S, player, state, character, root)
	local c = TuskConfig.Rohan and TuskConfig.Rohan.CorpseBook or { Radius = 18, Damage = 7, Stun = 1.2 }
	S.lock(state, 0.4)
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Source = "RohanCorpse", Unblockable = true }) then
			table.insert(hit, target)
		end
	end
	fx({ Character = character, Who = "Rohan", Phase = "Books", Position = root.Position, Radius = c.Radius, Targets = hit })
end

USE.Diavolo = function(S, player, state, character, root)
	local c = TuskConfig.Diavolo and TuskConfig.Diavolo.CorpseSkip or { Distance = 26, Damage = 9, Stun = 0.8, Radius = 5 }
	S.lock(state, 0.3)
	local dir = Moves.flat(root.CFrame.LookVector)
	local from = root.Position
	local to = Moves.safeStep(character, root, dir, c.Distance) or from
	character:PivotTo(CFrame.lookAt(to, to + dir))
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, (from + to) / 2, (to - from).Magnitude / 2 + c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local along = math.clamp((tr.Position - from):Dot(dir), 0, (to - from).Magnitude)
			if (tr.Position - (from + dir * along)).Magnitude <= c.Radius and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 10, Direction = dir, Position = tr.Position, Source = "DiavoloCorpse" }) then
				table.insert(hit, target)
			end
		end
	end
	fx({ Character = character, Who = "Diavolo", Phase = "Skip", From = from, To = to, Targets = hit })
end

USE.Giorno = function(S, player, state, character, root)
	local c = TuskConfig.Giorno and TuskConfig.Giorno.CorpseBloom or { Radius = 18, Damage = 8, Stun = 1.0, Heal = 12 }
	S.lock(state, 0.4)
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Source = "GiornoCorpse" }) then
			table.insert(hit, target)
		end
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + (c.Heal or 0))
	end
	fx({ Character = character, Who = "Giorno", Phase = "Bloom", Position = root.Position, Radius = c.Radius, Targets = hit })
end

USE.Jolyne = function(S, player, state, character, root)
	local c = TuskConfig.Jolyne and TuskConfig.Jolyne.CorpseCage or { Radius = 16, Damage = 8, Stun = 1.4 }
	S.lock(state, 0.4)
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Source = "JolyneCorpse" }) then
			table.insert(hit, target)
		end
	end
	fx({ Character = character, Who = "Jolyne", Phase = "Cage", Position = root.Position, Radius = c.Radius, Targets = hit })
end

USE.Pucci = function(S, player, state, character, root)
	local c = TuskConfig.Pucci and TuskConfig.Pucci.CorpseDream or { Radius = 18, Damage = 6, Stun = 1.2 }
	S.lock(state, 0.4)
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Source = "PucciCorpse" }) then
			table.insert(hit, target)
		end
	end
	fx({ Character = character, Who = "Pucci", Phase = "Dream", Position = root.Position, Radius = c.Radius, Targets = hit })
end

USE.WeatherReport = function(S, player, state, character, root)
	local c = TuskConfig.WeatherReport and TuskConfig.WeatherReport.CorpseStorm or { Radius = 20, Damage = 9, Stun = 1.0 }
	S.lock(state, 0.4)
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 6, Direction = tr.Position - root.Position, Position = tr.Position, Source = "WeatherCorpse" }) then
			table.insert(hit, target)
		end
	end
	fx({ Character = character, Who = "WeatherReport", Phase = "Storm", Position = root.Position, Radius = c.Radius, Targets = hit })
end

USE.Okuyasu = function(S, player, state, character, root)
	local c = TuskConfig.Okuyasu and TuskConfig.Okuyasu.CorpsePull or { Radius = 26, Damage = 6, Stun = 0.8 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Okuyasu", Phase = "Pull", Position = root.Position, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and not tr.Anchored then
			local off = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
			local to = root.Position + (off.Magnitude > 0.1 and off.Unit or Vector3.new(0, 0, -1)) * 4
			target:PivotTo(CFrame.lookAt(to, Vector3.new(root.Position.X, to.Y, root.Position.Z)))
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = to, Source = "OkuyasuCorpse" })
		end
	end
end

USE.Kira = function(S, player, state, character, root)
	local c = TuskConfig.Kira and TuskConfig.Kira.CorpseBlast or { Radius = 15, Damage = 10, Stun = 0.7, Knockback = 40 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Kira", Phase = "Blast", Position = root.Position, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local away = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = 12, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "KiraCorpse" })
		end
	end
end

USE.Josuke4 = function(S, player, state, character, root)
	local c = TuskConfig.Josuke4 and TuskConfig.Josuke4.CorpseDora or { Radius = 16, Hits = 6, Gap = 0.08, Damage = 2, FinalDamage = 6, Stun = 0.6 }
	S.lock(state, c.Hits * c.Gap + 0.3)
	fx({ Character = character, Who = "Josuke4", Phase = "Barrage", Position = root.Position, Radius = c.Radius, Time = c.Hits * c.Gap })
	for i = 1, c.Hits do
		task.delay((i - 1) * c.Gap, function()
			local char = player.Character
			local r = char and char:FindFirstChild("HumanoidRootPart")
			if not r then
				return
			end
			local last = i == c.Hits
			for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Radius, 10)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr then
					local away = Vector3.new(tr.Position.X - r.Position.X, 0, tr.Position.Z - r.Position.Z)
					S.hit(player, target, { Damage = last and c.FinalDamage or c.Damage, Stun = c.Stun, Knockback = last and 40 or 0, Launch = last and 12 or nil, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "Josuke4Corpse" })
				end
			end
		end)
	end
end

USE.Ringo = function(S, player, state, character, root)
	local c = TuskConfig.Ringo and TuskConfig.Ringo.CorpseRewind or { Radius = 20, Damage = 7, Stun = 1.2 }
	S.lock(state, 0.4)
	fx({ Character = character, Who = "Ringo", Phase = "Rewind", Position = root.Position, Radius = c.Radius })
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Radius, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local away = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
			if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 6, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Source = "RingoSecondHand" }) then
				target:SetAttribute("MandomDazedUntil", workspace:GetServerTimeNow() + c.Stun)
			end
		end
	end
end

local function miracle(S, player, state, character, root)
	local m = TuskConfig.Corpse.Miracle
	local _, humanoid = S.Adapter.getAlive(player)
	local center = root.Position
	local iframes = S.Adapter.Settings.IFrameAttribute
	S.lock(state, m.Windup + m.Waves * m.WaveEvery + 0.5)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	humanoid.Health = humanoid.MaxHealth
	fx({ Character = character, Who = "Miracle", Phase = "Start", Position = center, Windup = m.Windup, Range = m.Range, Time = m.Windup + m.Waves * m.WaveEvery })
	for w = 1, m.Waves do
		task.delay(m.Windup + (w - 1) * m.WaveEvery, function()
			local char, _, r = S.Adapter.getAlive(player)
			if not r then
				return
			end
			local struck = {}
			for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, m.Range, 16)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and S.hit(player, target, { Damage = m.Damage, Stun = m.Stun, Knockback = 0, Direction = Vector3.new(0, -1, 0), Position = tr.Position, Source = "CorpseMiracle" }) then
					table.insert(struck, tr.Position)
				end
			end
			fx({ Character = char, Who = "Miracle", Phase = "Pillars", Positions = struck, Wave = w })
		end)
	end
	task.delay(m.Windup + m.Waves * m.WaveEvery, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		local _, _, r = S.Adapter.getAlive(player)
		if r then
			around(S, player, r.Position, m.FinalRadius, { Damage = m.FinalDamage, Stun = 0.9, Knockback = m.FinalKnockback, Launch = m.FinalLaunch, Source = "CorpseMiracle" })
			fx({ Character = character, Who = "Miracle", Phase = "Burst", Position = r.Position, Radius = m.FinalRadius })
		end
		local ok, Corpse = pcall(function()
			return __require("CorpseService")
		end)
		if ok and Corpse then
			Corpse.release(player)
		end
	end)
end

USE.Yasuho = USE.Rohan
USE.Ojiro = USE.Polnareff
USE.Dragona = USE.Rohan
USE.Paco = USE.Okuyasu

function CorpseMoves.use(S, player, state, aim, cfg)
	local character, _, root = S.Adapter.getAlive(player)
	if not character or not state.Act or S.isBusy(state) or state.Charging or not S.Adapter.canAct(player) then
		return
	end
	if (character:GetAttribute("CorpseReadyAt") or 0) > now() then
		S.tell(player, "Denied", { Reason = "Cooldown" })
		return
	end
	if character:GetAttribute("CorpseComplete") then
		miracle(S, player, state, character, root)
		return
	end
	local who = Registry.characterOf(state.Act)
	local fn = USE[who]
	if not fn then
		return
	end
	if fn(S, player, state, character, root, aim) == false then
		return
	end
	character:SetAttribute("CorpseReadyAt", now() + (cfg and cfg.Cooldown or 20))
end

return CorpseMoves
end

__modules["CorpseService"] = function()


local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local CorpseService = {}
CorpseService.OnTaken = {} 

local cfg
local S 
local folder
local WorldFX
local partInfo = {} 
local relics = {} 
local held = {} 
local rng = Random.new()

local MUMMY = Color3.fromRGB(122, 90, 60)
local MUMMY_DARK = Color3.fromRGB(84, 60, 40)
local WRAP = Color3.fromRGB(222, 204, 164)
local GLOW = Color3.fromRGB(255, 214, 110)

local function origin()
	local map = workspace:FindFirstChild("SBRMap")
	return map and map:GetAttribute("Origin") or Vector3.new()
end

local function groundAt(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { folder }
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ex, m)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	params.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(pos + Vector3.new(0, 200, 0), Vector3.new(0, -400, 0), params)
	return hit and hit.Position or pos
end

local function piece(model, size, cf, color, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

local WRAP_DARK = Color3.fromRGB(184, 164, 124)
local BONE = Color3.fromRGB(226, 214, 186)
local SINEW = Color3.fromRGB(96, 52, 40)
local GOLD = Color3.fromRGB(226, 182, 70)

local function band(model, cf, w, d)
	piece(model, Vector3.new(w + 0.06, 0.14, d + 0.06), cf, WRAP)
	piece(model, Vector3.new(w + 0.07, 0.04, d + 0.07), cf * CFrame.new(0, 0.05, 0), WRAP_DARK)
end

local function shape(model, id, at)
	local c = CFrame.new(at)
	if id == "Heart" then
		local h = c * CFrame.Angles(0, 0, 0.25)
		piece(model, Vector3.new(1.2, 1.4, 1.0), h, MUMMY)
		piece(model, Vector3.new(0.7, 0.8, 0.9), h * CFrame.new(-0.45, 0.25, 0), MUMMY) 
		piece(model, Vector3.new(0.6, 0.7, 0.8), h * CFrame.new(0.42, 0.3, 0.05), MUMMY_DARK) 
		piece(model, Vector3.new(0.5, 0.5, 0.6), h * CFrame.new(0.05, -0.75, 0) * CFrame.Angles(0, 0, 0.6), MUMMY_DARK) 
		piece(model, Vector3.new(0.28, 0.5, 0.28), h * CFrame.new(-0.15, 0.9, 0), SINEW)
		piece(model, Vector3.new(0.5, 0.24, 0.24), h * CFrame.new(0.05, 1.15, 0) * CFrame.Angles(0, 0, -0.2), SINEW)
		piece(model, Vector3.new(0.22, 0.4, 0.22), h * CFrame.new(0.32, 0.95, 0), SINEW)
		piece(model, Vector3.new(0.2, 0.35, 0.2), h * CFrame.new(-0.45, 0.8, 0.15), SINEW)
		for i = -1, 1 do
			piece(model, Vector3.new(0.05, 0.7, 0.04), h * CFrame.new(i * 0.25, 0, -0.52) * CFrame.Angles(0, 0, i * 0.4), SINEW)
		end
		piece(model, Vector3.new(1.5, 0.16, 1.1), h * CFrame.new(0, -0.1, 0) * CFrame.Angles(0, 0, 0.5), WRAP)
		piece(model, Vector3.new(1.4, 0.14, 1.08), h * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, -0.6), WRAP_DARK)
	elseif id == "Head" then
		piece(model, Vector3.new(1.3, 1.3, 1.35), c * CFrame.new(0, 0.1, 0), BONE) 
		piece(model, Vector3.new(1.36, 0.16, 0.3), c * CFrame.new(0, 0.32, -0.6), MUMMY) 
		for _, x in ipairs({ -0.3, 0.3 }) do
			piece(model, Vector3.new(0.34, 0.34, 0.12), c * CFrame.new(x, 0.08, -0.66), MUMMY_DARK) 
			piece(model, Vector3.new(0.16, 0.16, 0.06), c * CFrame.new(x, 0.08, -0.7), Color3.fromRGB(30, 20, 16))
			piece(model, Vector3.new(0.3, 0.2, 0.2), c * CFrame.new(x * 1.7, -0.15, -0.5), MUMMY) 
		end
		piece(model, Vector3.new(0.2, 0.3, 0.1), c * CFrame.new(0, -0.15, -0.68), MUMMY_DARK) 
		piece(model, Vector3.new(1.0, 0.3, 0.9), c * CFrame.new(0, -0.68, -0.15) * CFrame.Angles(0.2, 0, 0), MUMMY)
		for i = -2, 2 do
			piece(model, Vector3.new(0.12, 0.16, 0.08), c * CFrame.new(i * 0.16, -0.48, -0.62), BONE)
		end
		band(model, c * CFrame.new(0, 0.55, 0), 1.3, 1.35)
		piece(model, Vector3.new(0.18, 1.5, 1.4), c * CFrame.new(0.55, -0.05, 0) * CFrame.Angles(0, 0, 0.15), WRAP)
		piece(model, Vector3.new(0.5, 0.12, 0.08), c * CFrame.new(0.6, -0.9, -0.3) * CFrame.Angles(0, 0, -0.8), WRAP_DARK) 
	elseif id == "Spine" then
		for i = 0, 6 do
			local v = c * CFrame.new(math.sin(i * 0.7) * 0.08, -1.3 + i * 0.43, 0)
			piece(model, Vector3.new(0.5, 0.3, 0.45), v, BONE) 
			piece(model, Vector3.new(1.0, 0.12, 0.2), v * CFrame.new(0, 0, 0.12), MUMMY) 
			piece(model, Vector3.new(0.14, 0.2, 0.4), v * CFrame.new(0, -0.05, 0.35) * CFrame.Angles(-0.5, 0, 0), MUMMY_DARK) 
			if i < 6 then
				piece(model, Vector3.new(0.42, 0.12, 0.38), v * CFrame.new(0, 0.22, 0), SINEW) 
			end
		end
		band(model, c * CFrame.new(0, 0.1, 0), 0.5, 0.45)
		band(model, c * CFrame.new(0, -0.8, 0), 0.5, 0.45)
	elseif id == "Eyes" then
		piece(model, Vector3.new(1.9, 0.45, 0.4), c * CFrame.new(0, 0, 0.1), WRAP) 
		piece(model, Vector3.new(1.92, 0.06, 0.42), c * CFrame.new(0, 0.12, 0.1), WRAP_DARK)
		for _, x in ipairs({ -0.45, 0.45 }) do
			piece(model, Vector3.new(0.5, 0.5, 0.5), c * CFrame.new(x, 0, -0.2), Color3.fromRGB(236, 228, 214), Enum.PartType.Ball)
			piece(model, Vector3.new(0.24, 0.24, 0.24), c * CFrame.new(x, 0, -0.42), Color3.fromRGB(70, 110, 140), Enum.PartType.Ball) 
			piece(model, Vector3.new(0.12, 0.12, 0.12), c * CFrame.new(x, 0, -0.52), Color3.fromRGB(20, 16, 16), Enum.PartType.Ball) 
			piece(model, Vector3.new(0.08, 0.08, 0.7), c * CFrame.new(x * 0.8, -0.05, 0.4) * CFrame.Angles(0, x * 0.6, 0), SINEW)
		end
	elseif id == "Ears" then
		for _, side in ipairs({ -1, 1 }) do
			local e = c * CFrame.new(side * 0.5, 0, 0) * CFrame.Angles(0, side * 0.3, 0)
			piece(model, Vector3.new(0.2, 0.25, 0.6), e * CFrame.new(0, 0.5, 0), MUMMY)
			piece(model, Vector3.new(0.2, 0.8, 0.25), e * CFrame.new(0, 0.1, 0.28), MUMMY)
			piece(model, Vector3.new(0.2, 0.25, 0.45), e * CFrame.new(0, -0.35, 0.05), MUMMY)
			piece(model, Vector3.new(0.18, 0.3, 0.3), e * CFrame.new(0, -0.55, -0.1), MUMMY_DARK) 
			piece(model, Vector3.new(0.16, 0.45, 0.3), e * CFrame.new(0.02, 0.1, 0.02), MUMMY_DARK) 
		end
		piece(model, Vector3.new(1.4, 0.14, 0.3), c * CFrame.new(0, -0.75, 0), WRAP) 
	elseif id == "Legs" then
		for _, side in ipairs({ -1, 1 }) do
			local l = c * CFrame.new(side * 0.38, 0, 0) * CFrame.Angles(0, 0, side * 0.06)
			piece(model, Vector3.new(0.55, 1.2, 0.55), l * CFrame.new(0, 0.7, 0), MUMMY) 
			piece(model, Vector3.new(0.5, 0.3, 0.55), l * CFrame.new(0, 0.05, -0.05), BONE) 
			piece(model, Vector3.new(0.45, 1.2, 0.45), l * CFrame.new(0, -0.65, 0), MUMMY) 
			piece(model, Vector3.new(0.5, 0.25, 0.85), l * CFrame.new(0, -1.35, -0.2), MUMMY_DARK) 
			for t = -1.5, 1.5 do
				piece(model, Vector3.new(0.1, 0.12, 0.16), l * CFrame.new(t * 0.11, -1.38, -0.68), MUMMY_DARK) 
			end
			band(model, l * CFrame.new(0, 0.9, 0), 0.55, 0.55)
			band(model, l * CFrame.new(0, -0.4, 0), 0.45, 0.45)
		end
	else 
		local side = id == "LeftArm" and -1 or 1
		local upper = c * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, side * 0.3)
		piece(model, Vector3.new(0.5, 1.2, 0.5), upper, MUMMY)
		local elbow = upper * CFrame.new(0, -0.65, 0)
		piece(model, Vector3.new(0.45, 0.3, 0.45), elbow, BONE)
		local fore = elbow * CFrame.Angles(0, 0, side * -0.7) * CFrame.new(0, -0.6, 0)
		piece(model, Vector3.new(0.42, 1.1, 0.42), fore, MUMMY)
		local hand = fore * CFrame.new(0, -0.7, 0)
		piece(model, Vector3.new(0.55, 0.45, 0.25), hand, MUMMY_DARK)
		for f = -1.5, 1.5 do
			piece(model, Vector3.new(0.09, 0.42, 0.09), hand * CFrame.new(f * 0.13, -0.4, 0) * CFrame.Angles(0.25, 0, 0), MUMMY_DARK)
		end
		piece(model, Vector3.new(0.09, 0.3, 0.09), hand * CFrame.new(side * -0.32, -0.1, -0.05) * CFrame.Angles(0, 0, side * 0.6), MUMMY_DARK) 
		band(model, upper * CFrame.new(0, 0.3, 0), 0.5, 0.5)
		band(model, fore * CFrame.new(0, 0.2, 0), 0.42, 0.42)
		piece(model, Vector3.new(0.1, 0.8, 0.06), fore * CFrame.new(0.2, -0.2, 0.22) * CFrame.Angles(0.2, 0, 0.2), WRAP) 
	end
	local halo = piece(model, Vector3.new(0.12, 2.2, 2.2), CFrame.new(at + Vector3.new(0, 1.9, 0)) * CFrame.Angles(0, 0, math.pi / 2), GOLD, Enum.PartType.Cylinder)
	halo.Name = "Halo"
	halo.Material = Enum.Material.Neon
	halo.Transparency = 0.3
	piece(model, Vector3.new(0.14, 1.7, 1.7), CFrame.new(at + Vector3.new(0, 1.9, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.PartType.Cylinder).Transparency = 1
end

local collect 

local function placeRelic(id, position, dropped)
	local old = relics[id]
	if old then
		old:Destroy()
	end
	local info = partInfo[id]
	local ground = groundAt(position)
	local model = Instance.new("Model")
	model.Name = "Corpse" .. id
	local holder = piece(model, Vector3.new(3, 3, 3), CFrame.new(ground + Vector3.new(0, 2.5, 0)), GLOW)
	holder.Name = "Holder"
	holder.Transparency = 1
	model.PrimaryPart = holder
	shape(model, id, ground + Vector3.new(0, 2.5, 0))
	local beam = piece(model, Vector3.new(60, 1.6, 1.6), CFrame.new(ground + Vector3.new(0, 31, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.PartType.Cylinder)
	beam.Name = "Beam"
	beam.Material = Enum.Material.Neon
	beam.Transparency = 0.65
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 14
	light.Brightness = 1.5
	light.Parent = holder
	local motes = Instance.new("ParticleEmitter")
	motes.Color = ColorSequence.new(GLOW)
	motes.LightEmission = 1
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0) })
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	motes.Lifetime = NumberRange.new(1, 1.8)
	motes.Speed = NumberRange.new(1, 2.5)
	motes.SpreadAngle = Vector2.new(40, 40)
	motes.EmissionDirection = Enum.NormalId.Top
	motes.Rate = 8
	motes.Parent = holder
	local highlight = Instance.new("Highlight")
	highlight.FillColor = GLOW
	highlight.FillTransparency = 0.7
	highlight.OutlineColor = GLOW
	highlight.Parent = model
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take"
	prompt.ObjectText = "Saint's Corpse: " .. info.Name
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = holder
	prompt.Triggered:Connect(function(player)
		collect(player, id)
	end)
	model:SetAttribute("PartId", id)
	model:SetAttribute("Dropped", dropped == true)
	model:SetAttribute("LaidAt", workspace:GetServerTimeNow())
	model.Parent = folder
	CollectionService:AddTag(model, "SpinCorpse")
	relics[id] = model
	if dropped then
		local stamp = os.clock()
		model:SetAttribute("DroppedAt", stamp)
		task.delay(cfg.DropDespawn or 60, function()
			if relics[id] == model and model.Parent and model:GetAttribute("DroppedAt") == stamp then
				CorpseService.scatter(id)
			end
		end)
	end
	return model
end

function CorpseService.scatter(id)
	local used = {}
	for otherId, m in pairs(relics) do
		if otherId ~= id and m.Parent then
			used[m:GetAttribute("Spot") or -1] = true
		end
	end
	local free = {}
	for i = 1, #cfg.Spots do
		if not used[i] then
			table.insert(free, i)
		end
	end
	local o = origin()
	local function flatEnough(index)
		return groundAt(o + cfg.Spots[index]).Y - o.Y <= (cfg.MaxSpotHeight or 8)
	end
	local tries = {}
	for k = #free, 1, -1 do
		table.insert(tries, table.remove(free, rng:NextInteger(1, k)))
	end
	local i
	for _, index in ipairs(tries) do
		if flatEnough(index) then
			i = index
			break
		end
	end
	if not i then
		for index = 1, #cfg.Spots do
			if flatEnough(index) then
				i = index
				break
			end
		end
	end
	i = i or rng:NextInteger(1, #cfg.Spots)
	local model = placeRelic(id, o + cfg.Spots[i], false)
	model:SetAttribute("Spot", i)
end

function CorpseService.summon(position)
	local lying = {}
	for id, m in pairs(relics) do
		if m.Parent then
			table.insert(lying, id)
		end
	end
	if #lying == 0 then
		return nil
	end
	local id = lying[rng:NextInteger(1, #lying)]
	placeRelic(id, position, true)
	return id, partInfo[id] and partInfo[id].Name
end

local function apply(player)
	local h = held[player]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid then
		return
	end
	local sum = { Damage = 0, Resist = 0, Cooldown = 0, UltGain = 0, Speed = 0, MaxHealth = 0 }
	local ids = h and h.Ids or {}
	for _, id in ipairs(ids) do
		local info = partInfo[id]
		if info then
			sum[info.Buff] = (sum[info.Buff] or 0) + info.Amount
		end
	end
	local any = #ids > 0
	character:SetAttribute("CorpseParts", any and table.concat(ids, ",") or nil)
	character:SetAttribute("CorpseComplete", (#ids >= #cfg.Parts) or nil)
	character:SetAttribute("CorpseDamage", sum.Damage > 0 and 1 + sum.Damage or nil)
	character:SetAttribute("CorpseResist", sum.Resist > 0 and math.max(0.5, 1 - sum.Resist) or nil)
	character:SetAttribute("CorpseCooldown", sum.Cooldown > 0 and math.max(0.5, 1 - sum.Cooldown) or nil)
	character:SetAttribute("CorpseUltGain", sum.UltGain > 0 and 1 + sum.UltGain or nil)
	S.Adapter.setMoveModifier(humanoid, "Corpse", sum.Speed > 0 and 1 + sum.Speed or nil)
	if h then
		h.BaseMax = h.BaseMax or humanoid.MaxHealth
		local want = h.BaseMax + sum.MaxHealth
		if humanoid.MaxHealth ~= want then
			local gained = want - humanoid.MaxHealth
			humanoid.MaxHealth = want
			if gained > 0 then
				humanoid.Health = math.min(want, humanoid.Health + gained)
			end
		end
	end
end

function collect(player, id)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local model = relics[id]
	if not humanoid or humanoid.Health <= 0 or not model or not model.Parent then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - model:GetPivot().Position).Magnitude > 14 then
		return
	end
	relics[id] = nil
	model:Destroy()
	held[player] = held[player] or { Ids = {} }
	table.insert(held[player].Ids, id)
	apply(player)
	WorldFX:FireAllClients("CorpseTaken", { Player = player.UserId, Name = player.DisplayName, Part = id, Position = root.Position })
	for _, fn in ipairs(CorpseService.OnTaken) do
		task.spawn(fn, player, id)
	end
	if #held[player].Ids >= #cfg.Parts then
		WorldFX:FireAllClients("CorpseComplete", { Player = player.UserId, Name = player.DisplayName, Character = character })
	end
end

function CorpseService.where(id)
	for p, h in pairs(held) do
		for _, heldId in ipairs(h.Ids) do
			if heldId == id then
				return { Holder = p }
			end
		end
	end
	local relic = relics[id]
	if relic and relic.Parent then
		return { Relic = relic }
	end
	return nil
end

function CorpseService.parts()
	return cfg and cfg.Parts or {}
end

local function dropAll(player, position)
	local h = held[player]
	held[player] = nil
	if not h then
		return
	end
	for i, id in ipairs(h.Ids) do
		if position then
			local a = i / #h.Ids * math.pi * 2
			placeRelic(id, position + Vector3.new(math.cos(a) * 3, 0, math.sin(a) * 3), true)
			WorldFX:FireAllClients("CorpseDropped", { Part = id, Position = position, Name = player.DisplayName })
		else
			CorpseService.scatter(id)
		end
	end
end

function CorpseService.release(player)
	local h = held[player]
	if not h then
		return
	end
	local ids = h.Ids
	h.Ids = {}
	apply(player)
	held[player] = nil
	for _, id in ipairs(ids) do
		CorpseService.scatter(id)
	end
	WorldFX:FireAllClients("CorpseScattered", { Name = player.DisplayName })
end

function CorpseService.take(botPlayer, id)
	collect(botPlayer, id)
end

function CorpseService.dropFor(botPlayer, position)
	dropAll(botPlayer, position)
end

function CorpseService.holding(player)
	local h = held[player]
	return h and #h.Ids or 0
end

local function watch(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end
	humanoid.Died:Connect(function()
		local root = character:FindFirstChild("HumanoidRootPart")
		dropAll(player, root and root.Position or nil)
	end)
end

function CorpseService.init(TuskService)
	cfg = TuskConfig.Corpse
	if not cfg or cfg.Enabled == false then
		return
	end
	S = TuskService
	WorldFX = Net.get("WorldFX")
	for _, info in ipairs(cfg.Parts) do
		partInfo[info.Id] = info
	end
	folder = Instance.new("Folder")
	folder.Name = "SaintsCorpse"
	folder.Parent = workspace
	for _, info in ipairs(cfg.Parts) do
		CorpseService.scatter(info.Id)
	end
	local function onPlayer(player)
		player.CharacterAdded:Connect(function(character)
			watch(player, character)
		end)
		if player.Character then
			task.spawn(watch, player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		dropAll(player, nil)
	end)
	local Moves = __require("CorpseMoves")
	TuskService.CorpseMove = function(player, state, aim)
		if CorpseService.holding(player) < 1 then
			TuskService.tell(player, "Denied", { Reason = "NeedCorpse" })
			return
		end
		Moves.use(TuskService, player, state, aim, cfg.Move)
	end
end

return CorpseService
end

__modules["CrewService"] = function()


local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local CrewService = {}
local cfg = TuskConfig.Crews or {}
local Remote
local crews = {} 
local invites = {} 

local function now()
	return os.clock()
end

local function colors()
	return cfg.Colors or { Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 190, 50), Color3.fromRGB(170, 90, 220), Color3.fromRGB(240, 130, 180), Color3.fromRGB(60, 200, 200), Color3.fromRGB(240, 140, 50) }
end
local function colorOf(crew)
	local list = colors()
	return list[crew.Color] or list[1]
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

local function onlineMembers(crew)
	local out = {}
	for userId in pairs(crew.Members) do
		local p = Players:GetPlayerByUserId(userId)
		if p then
			table.insert(out, p)
		end
	end
	return out
end

local function crewOf(player)
	local id = player:GetAttribute("CrewId")
	return id and crews[id] or nil
end
CrewService.crewOf = crewOf

local function save(crew)
	local members = {}
	for userId, name in pairs(crew.Members) do
		members[tostring(userId)] = name
	end
	local data = HttpService:JSONEncode({ Id = crew.Id, Name = crew.Name, Color = crew.Color, Leader = crew.Leader, Members = members })
	for _, p in ipairs(onlineMembers(crew)) do
		p:SetAttribute("Crew", data)
	end
end

local function tagCharacter(player)
	local character = player.Character
	if not character then
		return
	end
	local crew = crewOf(player)
	character:SetAttribute("CrewId", crew and crew.Id or nil)
	local head = character:FindFirstChild("Head")
	local old = head and head:FindFirstChild("CrewTag")
	if old then
		old:Destroy()
	end
	if crew and head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "CrewTag"
		bb.Size = UDim2.fromOffset(200, 26)
		bb.StudsOffset = Vector3.new(0, 3.2, 0)
		bb.MaxDistance = cfg.TagDistance or 90
		bb.AlwaysOnTop = false
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.Text = "[" .. crew.Name .. "]"
		t.TextColor3 = colorOf(crew)
		t.TextStrokeTransparency = 0.3
		t.Parent = bb
		bb.Parent = head
	end
end

local function sync(crew)
	local list = {}
	for userId, name in pairs(crew.Members) do
		table.insert(list, { UserId = userId, Name = name, Leader = userId == crew.Leader, Online = Players:GetPlayerByUserId(userId) ~= nil })
	end
	table.sort(list, function(a, b)
		return (a.Leader and 0 or 1) < (b.Leader and 0 or 1) or ((a.Leader == b.Leader) and a.Name < b.Name)
	end)
	for _, p in ipairs(onlineMembers(crew)) do
		send(p, "Crew", { Id = crew.Id, Name = crew.Name, Color = crew.Color, Leader = crew.Leader, Members = list, Max = cfg.MaxSize or 4 })
		tagCharacter(p)
	end
end

local function count(crew)
	local n = 0
	for _ in pairs(crew.Members) do
		n = n + 1
	end
	return n
end

local function cleanName(player, raw)
	if typeof(raw) ~= "string" then
		return nil, "CrewNameBad"
	end
	local name = raw:gsub("[^%w ]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	if #name < 3 or #name > (cfg.NameMax or 20) then
		return nil, "CrewNameLength"
	end
	local ok, filtered = pcall(function()
		local result = TextService:FilterStringAsync(name, player.UserId)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok or type(filtered) ~= "string" or filtered:find("#") then
		return nil, "CrewNameFiltered"
	end
	return string.upper(filtered)
end

local function leave(player)
	local crew = crewOf(player)
	player:SetAttribute("CrewId", nil)
	player:SetAttribute("Crew", nil)
	tagCharacter(player)
	send(player, "Closed", {})
	if not crew then
		return
	end
	crew.Members[player.UserId] = nil
	if count(crew) == 0 then
		crews[crew.Id] = nil
		return
	end
	if crew.Leader == player.UserId then
		local nextLeader
		for _, p in ipairs(onlineMembers(crew)) do
			nextLeader = p.UserId
			break
		end
		if not nextLeader then
			nextLeader = next(crew.Members)
		end
		crew.Leader = nextLeader
	end
	save(crew)
	sync(crew)
end
CrewService.leave = leave

local function create(player, name, color)
	if crewOf(player) then
		return
	end
	local clean, why = cleanName(player, name)
	if not clean then
		send(player, "Denied", { Reason = why })
		return
	end
	local id = HttpService:GenerateGUID(false)
	local crew = { Id = id, Name = clean, Color = math.clamp(math.floor(tonumber(color) or 1), 1, #colors()), Leader = player.UserId, Members = { [player.UserId] = player.DisplayName } }
	crews[id] = crew
	player:SetAttribute("CrewId", id)
	save(crew)
	sync(crew)
end
CrewService.create = create

local function invite(leader, target)
	local crew = crewOf(leader)
	if not crew or crew.Leader ~= leader.UserId or not target or target == leader or crewOf(target) == crew then
		return
	end
	if count(crew) >= (cfg.MaxSize or 4) then
		send(leader, "Denied", { Reason = "CrewFull" })
		return
	end
	invites[target] = invites[target] or {}
	invites[target][crew.Id] = now() + (cfg.InviteTimeout or 30)
	send(target, "Invite", { Crew = crew.Id, Name = crew.Name, Color = crew.Color, From = leader.DisplayName, Timeout = cfg.InviteTimeout or 30 })
	send(leader, "Invited", { Name = target.DisplayName })
end
CrewService.invite = invite

local function accept(player, crewId)
	local crew = typeof(crewId) == "string" and crews[crewId]
	local mine = invites[player]
	if not crew or not mine or not mine[crewId] or mine[crewId] < now() then
		return
	end
	mine[crewId] = nil
	if count(crew) >= (cfg.MaxSize or 4) then
		send(player, "Denied", { Reason = "CrewFull" })
		return
	end
	if crewOf(player) then
		leave(player)
	end
	crew.Members[player.UserId] = player.DisplayName
	player:SetAttribute("CrewId", crew.Id)
	save(crew)
	sync(crew)
end
CrewService.accept = accept

local function kick(leader, userId)
	local crew = crewOf(leader)
	if not crew or crew.Leader ~= leader.UserId or userId == leader.UserId or not crew.Members[userId] then
		return
	end
	crew.Members[userId] = nil
	local p = Players:GetPlayerByUserId(userId)
	if p then
		p:SetAttribute("CrewId", nil)
		p:SetAttribute("Crew", nil)
		tagCharacter(p)
		send(p, "Closed", { Kicked = true })
	end
	save(crew)
	sync(crew)
end
CrewService.kick = kick

local lastChat = setmetatable({}, { __mode = "k" })
local function chat(player, text)
	local crew = crewOf(player)
	if not crew or typeof(text) ~= "string" or #text == 0 or #text > 200 then
		return
	end
	if (lastChat[player] or 0) > now() then
		return
	end
	lastChat[player] = now() + 0.8
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PrivateChat)
	end)
	if not ok or not result then
		return
	end
	for _, p in ipairs(onlineMembers(crew)) do
		local ok2, msg = pcall(function()
			return result:GetChatForUserAsync(p.UserId)
		end)
		if ok2 and type(msg) == "string" then
			send(p, "Chat", { From = player.DisplayName, Text = msg })
		end
	end
end
CrewService.chat = chat

function CrewService.onBountyPaid(hunter, amount)
	local crew = typeof(hunter) == "Instance" and crewOf(hunter)
	if not crew or type(amount) ~= "number" or amount <= 0 then
		return
	end
	local share = math.floor(amount * (cfg.Share or 0.25) + 0.5)
	if share <= 0 then
		return
	end
	for _, p in ipairs(onlineMembers(crew)) do
		if p ~= hunter then
			local ls = p:FindFirstChild("leaderstats")
			local cash = ls and ls:FindFirstChild("Cash")
			if cash then
				cash.Value = cash.Value + share
				send(p, "Share", { From = hunter.DisplayName, Amount = share })
			end
		end
	end
end

local function restore(player)
	local raw = player:GetAttribute("Crew")
	if typeof(raw) ~= "string" or raw == "" then
		return
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or typeof(data) ~= "table" or typeof(data.Id) ~= "string" or typeof(data.Name) ~= "string" then
		return
	end
	local crew = crews[data.Id]
	if not crew then
		local members = {}
		for k, v in pairs(data.Members or {}) do
			local userId = tonumber(k)
			if userId and typeof(v) == "string" then
				members[userId] = v
			end
		end
		crew = { Id = data.Id, Name = string.sub(data.Name, 1, 24), Color = tonumber(data.Color) or 1, Leader = tonumber(data.Leader) or player.UserId, Members = members }
		crews[crew.Id] = crew
	end
	if not crew.Members[player.UserId] then
		player:SetAttribute("Crew", nil)
		return
	end
	crew.Members[player.UserId] = player.DisplayName
	player:SetAttribute("CrewId", crew.Id)
	sync(crew)
end
CrewService.restore = restore

local started = false
function CrewService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	Remote = Net.get("Crew")
	Remote.OnServerEvent:Connect(function(player, action, a, b)
		if action == "Create" then
			create(player, a, b)
		elseif action == "Invite" then
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if target then
				invite(player, target)
			end
		elseif action == "Accept" then
			accept(player, a)
		elseif action == "Decline" then
			if invites[player] and typeof(a) == "string" then
				invites[player][a] = nil
			end
		elseif action == "Leave" then
			leave(player)
		elseif action == "Kick" then
			if typeof(a) == "number" then
				kick(player, a)
			end
		elseif action == "Chat" then
			chat(player, a)
		elseif action == "Refresh" then
			local crew = crewOf(player)
			if crew then
				sync(crew)
			else
				send(player, "Closed", {})
			end
		end
	end)
	local function onPlayer(player)
		player.CharacterAdded:Connect(function()
			task.wait(0.5)
			tagCharacter(player)
		end)
		task.delay(cfg.RestoreDelay or 3, function()
			if player.Parent then
				restore(player)
			end
		end)
		player:GetAttributeChangedSignal("Crew"):Connect(function()
			if not player:GetAttribute("CrewId") then
				restore(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		invites[player] = nil
		local crew = crewOf(player)
		if crew then
			task.defer(function()
				sync(crew)
			end)
		end
	end)
end

return CrewService
end

__modules["DataService"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local DataService = {}
local cfg = TuskConfig.Save or {}
local store
local loaded = {} 
local VERSION = 1

local HORSE_ATTRS = { "HorseOwned", "HorseCoat", "HorseMane", "HorseBlanket", "HorseSaddle", "HorseMarking", "HorseSocks", "HorseName" }

local function keyFor(player)
	return "Player_" .. player.UserId
end

local function retry(fn)
	local lastErr
	for attempt = 1, (cfg.Retries or 3) do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		task.wait(attempt) 
	end
	return false, lastErr
end

local function statsOf(player)
	local ls = player:FindFirstChild("leaderstats") or player:WaitForChild("leaderstats", 10)
	return ls and ls:FindFirstChild("Cash"), ls and ls:FindFirstChild("Bounties")
end

local function snapshot(player)
	local cash, bounties = statsOf(player)
	local horse = {}
	for _, attr in ipairs(HORSE_ATTRS) do
		local v = player:GetAttribute(attr)
		if typeof(v) == "string" and v ~= "" then
			horse[attr] = v
		end
	end
	local race = {}
	for _, attr in ipairs({ "RaceBest", "RaceWins" }) do
		local v = player:GetAttribute(attr)
		if typeof(v) == "number" then
			race[attr] = v
		end
	end
	local outfits = {}
	for _, attr in ipairs({ "OutfitKOs", "OutfitChoice" }) do
		local v = player:GetAttribute(attr)
		if typeof(v) == "string" and v ~= "" then
			outfits[attr] = v
		end
	end
	local crew = player:GetAttribute("Crew")
	return {
		Crew = (typeof(crew) == "string" and #crew < 4000) and crew or nil, 
		Quest = typeof(player:GetAttribute("SpeedwagonQuest")) == "string" and player:GetAttribute("SpeedwagonQuest") or nil, 
		Outfits = outfits,
		Version = VERSION,
		Cash = cash and cash.Value or 0,
		Bounties = bounties and bounties.Value or 0,
		Horse = horse,
		Race = race,
		SavedAt = os.time(),
	}
end

local function apply(player, data)
	if typeof(data) ~= "table" then
		return
	end
	local cash, bounties = statsOf(player)
	if cash and typeof(data.Cash) == "number" then
		cash.Value = math.max(0, math.floor(data.Cash))
	end
	if bounties and typeof(data.Bounties) == "number" then
		bounties.Value = math.max(0, math.floor(data.Bounties))
	end
	if typeof(data.Race) == "table" then
		for _, attr in ipairs({ "RaceBest", "RaceWins" }) do
			local v = data.Race[attr]
			if typeof(v) == "number" and v == v and v >= 0 then
				player:SetAttribute(attr, v)
			end
		end
	end
	if typeof(data.Quest) == "string" and #data.Quest < 500 then
		player:SetAttribute("SpeedwagonQuest", data.Quest)
	end
	if typeof(data.Crew) == "string" and #data.Crew < 4000 then
		player:SetAttribute("Crew", data.Crew)
	end
	if typeof(data.Outfits) == "table" then
		for _, attr in ipairs({ "OutfitKOs", "OutfitChoice" }) do
			local v = data.Outfits[attr]
			if typeof(v) == "string" and #v < 4000 then
				player:SetAttribute(attr, v)
			end
		end
	end
	if typeof(data.Horse) == "table" then
		for _, attr in ipairs(HORSE_ATTRS) do
			local v = data.Horse[attr]
			if typeof(v) == "string" and v ~= "" then
				player:SetAttribute(attr, v)
			end
		end
	end
end

function DataService.load(player)
	if not store then
		return false
	end
	local ok, data = retry(function()
		return store:GetAsync(keyFor(player))
	end)
	if not player.Parent then
		return false
	end
	if not ok then
		warn("[DataService] couldn't load " .. player.Name .. "'s data (" .. tostring(data) .. "); this session won't be saved.")
		player:SetAttribute("DataLoaded", false)
		return false
	end
	apply(player, data)
	loaded[player] = true
	player:SetAttribute("DataLoaded", true)
	return true
end

function DataService.save(player)
	if not store or not loaded[player] then
		return false
	end
	local data = snapshot(player)
	local ok, err = retry(function()
		return store:UpdateAsync(keyFor(player), function()
			return data
		end)
	end)
	if not ok then
		warn("[DataService] couldn't save " .. player.Name .. "'s data: " .. tostring(err))
	end
	return ok
end

function DataService.init()
	if cfg.Enabled == false then
		return
	end
	if game.PlaceId == 0 then
		warn("[DataService] This place isn't published, so progress won't be saved. Publish it (File > Publish to Roblox) and turn on Game Settings > Security > Enable Studio Access to API Services to test saving.")
		return
	end
	local ok, result = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore(cfg.StoreName or "SpinPlayerData_v1")
	end)
	if not ok then
		warn("[DataService] DataStores aren't available (" .. tostring(result) .. "). Progress won't be saved." .. (RunService:IsStudio() and " In Studio, turn on Game Settings > Security > Enable Studio Access to API Services." or ""))
		return
	end
	store = result
	local function onPlayer(player)
		task.spawn(DataService.load, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		DataService.save(player)
		loaded[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(cfg.AutosaveEvery or 120)
			for _, p in ipairs(Players:GetPlayers()) do
				task.spawn(DataService.save, p)
			end
		end
	end)
	game:BindToClose(function()
		local pending = 0
		for _, p in ipairs(Players:GetPlayers()) do
			pending = pending + 1
			task.spawn(function()
				DataService.save(p)
				pending = pending - 1
			end)
		end
		local started = os.clock()
		while pending > 0 and os.clock() - started < 25 do
			task.wait(0.2)
		end
	end)
end

return DataService
end

__modules["DefenseService"] = function()


local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local DefenseService = {}
local S 
local cfg = TuskConfig.Defense or {}
local lastRelease = setmetatable({}, { __mode = "k" }) 

local function now()
	return workspace:GetServerTimeNow()
end

function DefenseService.isBlocking(character)
	return character ~= nil and character:GetAttribute(S.Adapter.Settings.BlockAttribute) == true
end

function DefenseService.release(player, state)
	local character = state and state.Character or (player and player.Character)
	if not character or not DefenseService.isBlocking(character) then
		return
	end
	character:SetAttribute(S.Adapter.Settings.BlockAttribute, nil)
	character:SetAttribute("BlockCanParry", nil)
	lastRelease[character] = now()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		S.Adapter.setMoveModifier(humanoid, "Block", nil)
	end
end

function DefenseService.block(player, state, on)
	local character, humanoid = S.Adapter.getAlive(player)
	if not character then
		return
	end
	if not on then
		DefenseService.release(player, state)
		return
	end
	if DefenseService.isBlocking(character) then
		return
	end
	if not S.Adapter.canAct(player) or state.Charging or S.isBusy(state) or state.Sneaking then
		return
	end
	if (character:GetAttribute("GuardBrokenUntil") or 0) > now() then
		S.tell(player, "Denied", { Reason = "GuardBroken" })
		return
	end
	local t = now()
	character:SetAttribute("BlockStart", t)
	character:SetAttribute("BlockCanParry", (t - (lastRelease[character] or -math.huge)) >= (cfg.ParryRetry or 0.6) or nil)
	if character:GetAttribute("BlockMeter") == nil then
		character:SetAttribute("BlockMeter", cfg.MaxMeter or 100)
	end
	character:SetAttribute(S.Adapter.Settings.BlockAttribute, true)
	S.Adapter.setMoveModifier(humanoid, "Block", cfg.BlockWalkSpeed or 0.45)
end

local charges = setmetatable({}, { __mode = "k" })

local function chargeList(character)
	local list = charges[character]
	if not list then
		list = {}
		for i = 1, (cfg.DashCharges or 2) do
			list[i] = 0
		end
		charges[character] = list
	end
	return list
end

local function publishCharges(character, list)
	table.sort(list)
	character:SetAttribute("DashReadyAt", list[1])
	character:SetAttribute("DashFullAt", list[#list])
	character:SetAttribute("DashCharges", #list)
end

local function onlyM1Recovery(state)
	return cfg.DashCancelM1 ~= false and state.M1LockUntil ~= nil and state.LockUntil <= state.M1LockUntil
end

function DefenseService.dash(player, state, direction)
	local character, _, root = S.Adapter.getAlive(player)
	if not character or typeof(direction) ~= "Vector3" or direction ~= direction then
		return
	end
	if not S.Adapter.canAct(player) or state.Charging or state.Sneaking then
		return
	end
	local cancel = false
	if S.isBusy(state) then
		if not onlyM1Recovery(state) then
			return
		end
		cancel = true
	end
	local t = now()
	if cancel then
		local bg = TuskConfig.BGCombat or {}
		if t - (character:GetAttribute("LastDashCancelAt") or -math.huge) < (bg.DashCancelCooldown or 2.5) then
			S.tell(player, "Denied", { Reason = "DashCancelCooldown" })
			return
		end
	end
	local list = chargeList(character)
	table.sort(list)
	if list[1] > t then
		S.tell(player, "Denied", { Reason = "DashCooldown" })
		return
	end
	if t - (character:GetAttribute("LastDashAt") or -math.huge) < (cfg.DashGap or 0.3) then
		return
	end
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude < 0.1 then
		flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	flat = flat.Unit
	DefenseService.release(player, state)
	if cancel then
		state.LockUntil = os.clock()
		state.M1LockUntil = nil
		state.Combo = 0
		state.BGCount = 0
		character:SetAttribute("LastDashCancelAt", t)
		character:SetAttribute("BGFinisherUntil", nil) 
	end
	local cooldown = cfg.DashCooldown or 2.2
	table.remove(list, 1)
	table.insert(list, math.max(t, list[#list] or t) + cooldown)
	publishCharges(character, list)
	character:SetAttribute("LastDashAt", t)
	local iframes = S.Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute(iframes, true)
	character:SetAttribute("DashToken", token)
	character:SetAttribute("DashDodgeUntil", t + (cfg.PerfectDodgeWindow or 0.22))
	character:SetAttribute("DashDodged", nil)
	task.delay(cfg.DashIFrames or 0.22, function()
		if character:GetAttribute("DashToken") == token then
			character:SetAttribute(iframes, nil)
		end
	end)
	local speed, time = cfg.DashSpeed or 80, cfg.DashTime or 0.21
	S.fx("Dash", { Character = character, Direction = flat, Speed = speed, Time = time, Cancel = cancel })
	if typeof(player) ~= "Instance" then
		local attachment = Instance.new("Attachment")
		attachment.Name = "SpinDash"
		attachment.Parent = root
		local velocity = Instance.new("LinearVelocity")
		velocity.Attachment0 = attachment
		velocity.RelativeTo = Enum.ActuatorRelativeTo.World
		local mass = root.AssemblyMass
		local force = ((mass == mass and mass > 0) and mass or 20) * 1500
		velocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		velocity.MaxAxesForce = Vector3.new(force, 0, force)
		velocity.VectorVelocity = flat * speed
		velocity.Parent = attachment
		game:GetService("Debris"):AddItem(attachment, time)
	end
end

local function onPerfectDodge(character, attackerPlayer)
	local t = now()
	if cfg.PerfectDodgeRefund ~= false then
		local list = chargeList(character)
		table.sort(list)
		list[#list] = math.min(list[#list], t)
		publishCharges(character, list)
	end
	character:SetAttribute("CounterUntil", t + (cfg.CounterTime or 1.5))
	local owner = Players:GetPlayerFromCharacter(character)
	if not owner then
		for p, st in pairs(S.States or {}) do
			if st.Character == character then
				owner = p
			end
		end
	end
	if owner and S.addUlt then
		S.addUlt(owner, cfg.PerfectDodgeUlt or 8)
	end
	local attacker = attackerPlayer and attackerPlayer.Character
	local ah = attacker and attacker:FindFirstChildOfClass("Humanoid")
	if ah then
		local token = tostring({})
		attacker:SetAttribute("DodgedSlowToken", token)
		S.Adapter.setMoveModifier(ah, "Dodged", cfg.PerfectDodgeSlow or 0.5)
		task.delay(cfg.PerfectDodgeSlowTime or 0.8, function()
			if ah.Parent and attacker:GetAttribute("DodgedSlowToken") == token then
				S.Adapter.setMoveModifier(ah, "Dodged", nil)
				attacker:SetAttribute("DodgedSlowToken", nil)
			end
		end)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	S.fx("PerfectDodge", { Character = character, Attacker = attacker, Position = root and root.Position, Counter = cfg.CounterTime or 1.5 })
end

local function regen(dt)
	local max = cfg.MaxMeter or 100
	local t = now()
	local function tick(character)
		local meter = character and character:GetAttribute("BlockMeter")
		if meter and meter < max and not DefenseService.isBlocking(character) and t - (character:GetAttribute("LastBlockHit") or 0) >= (cfg.RegenDelay or 1.2) then
			local nextValue = math.min(max, meter + (cfg.MeterRegen or 30) * dt)
			character:SetAttribute("BlockMeter", nextValue >= max and nil or nextValue)
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		tick(player.Character)
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		tick(model)
	end
end

function DefenseService.init(TuskService)
	S = TuskService
	if S.Adapter.on then
		S.Adapter.on("PerfectDodge", onPerfectDodge)
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= 0.1 then
			regen(acc)
			acc = 0
		end
	end)
end

return DefenseService
end

__modules["DevilsPalmService"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local DevilsPalmService = {}
local cfg = TuskConfig.DevilsPalm or {}
local S
local rng = Random.new()
local palm 
local WorldFX

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data, player)
	WorldFX = WorldFX or Net.get("WorldFX")
	if player then
		WorldFX:FireClient(player, "DevilsPalm", data)
	else
		WorldFX:FireAllClients("DevilsPalm", data)
	end
end

function DevilsPalmService.current()
	return palm
end

local function findSpot()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local lo, hi = cfg.MinRadius or 150, cfg.MaxRadius or 360
	local r = cfg.Radius or 24
	for _ = 1, 60 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(lo, hi)
		local x, z = origin.X + math.cos(a) * d, origin.Z + math.sin(a) * d
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Instance == workspace.Terrain and hit.Normal.Y > 0.9 and hit.Position.Y < origin.Y + 8 and hit.Material ~= Enum.Material.Water then
			local clear = true
			for k = 0, 7 do
				local ang = k / 8 * math.pi * 2
				local probe = workspace:Raycast(Vector3.new(x + math.cos(ang) * r, origin.Y + 250, z + math.sin(ang) * r), Vector3.new(0, -400, 0), params)
				if not probe or probe.Instance ~= workspace.Terrain or math.abs(probe.Position.Y - hit.Position.Y) > 6 then
					clear = false
					break
				end
			end
			if clear then
				return hit.Position
			end
		end
	end
	return nil
end

local ROCK = Color3.fromRGB(118, 92, 72)
local ROCK_DARK = Color3.fromRGB(84, 64, 52)
local SAND = Color3.fromRGB(168, 132, 94)
local BONE = Color3.fromRGB(226, 216, 196)
local GLOW = Color3.fromRGB(190, 120, 255)

local function buildPalm(at)
	local r = cfg.Radius or 24
	local model = Instance.new("Model")
	model.Name = "DevilsPalm"
	local function part(name, size, cf, color, material, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if props then
			for k, v in pairs(props) do
				p[k] = v
			end
		end
		p.Parent = model
		return p
	end
	local floor = part("Basin", Vector3.new(0.4, r * 2, r * 2), CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), SAND:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Sand, { CanCollide = false })
	floor.Shape = Enum.PartType.Cylinder
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		part("Rim", Vector3.new(6, 1.6 + (k % 3) * 0.6, 3), CFrame.new(at + Vector3.new(math.cos(a) * r, 0.6, math.sin(a) * r)) * CFrame.Angles(0, -a, 0.15 * (k % 2 == 0 and 1 or -1)), k % 2 == 0 and ROCK or ROCK_DARK, Enum.Material.Slate)
	end
	local fingers = { { 0.0, 1.0 }, { 0.9, 1.15 }, { 1.7, 1.25 }, { 2.5, 1.1 }, { 3.3, 0.9 }, { 4.6, 0.75 } }
	for i, f in ipairs(fingers) do
		local a, scale = f[1], f[2]
		local base = CFrame.new(at + Vector3.new(math.cos(a) * (r + 2), 0, math.sin(a) * (r + 2))) * CFrame.lookAt(Vector3.new(), Vector3.new(-math.cos(a), 0, -math.sin(a)))
		local cf = base
		for k = 0, 3 do
			local len = (12 - k * 1.8) * scale
			local thick = (4.2 - k * 0.7) * scale
			cf = cf * CFrame.Angles(math.rad(-22 - k * 6), 0, 0)
			local seg = part("Finger" .. i, Vector3.new(thick, len, thick), cf * CFrame.new(0, len / 2, 0), k % 2 == 0 and ROCK or ROCK_DARK, Enum.Material.Slate)
			seg.CanCollide = k == 0
			part("Knuckle", Vector3.new(thick * 1.15, thick * 0.6, thick * 1.15), cf * CFrame.new(0, len, 0), ROCK_DARK, Enum.Material.Slate, { CanCollide = false })
			cf = cf * CFrame.new(0, len, 0)
		end
		part("Claw", Vector3.new(1.2 * scale, 3 * scale, 1.2 * scale), cf * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 1.2 * scale, 0), BONE, Enum.Material.Marble, { CanCollide = false })
	end
	for k = 1, 8 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(6, r - 4)
		local p = at + Vector3.new(math.cos(a) * d, 0.3, math.sin(a) * d)
		part("Bone", Vector3.new(0.5, 0.5, rng:NextNumber(2, 4)), CFrame.new(p) * CFrame.Angles(0, a, 0.2), BONE, Enum.Material.Marble, { CanCollide = false })
		if k % 3 == 0 then
			local skull = part("Skull", Vector3.new(1.4, 1.2, 1.4), CFrame.new(p + Vector3.new(1.2, 0.3, 0)) * CFrame.Angles(0, a, 0), BONE, Enum.Material.Marble, { CanCollide = false })
			skull.Shape = Enum.PartType.Ball
		end
	end
	local circle = part("Circle", Vector3.new(0.2, 10, 10), CFrame.new(at + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.Material.Neon, { CanCollide = false, Transparency = 0.45 })
	circle.Shape = Enum.PartType.Cylinder
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 30
	light.Brightness = 1.5
	light.Parent = circle
	model:SetAttribute("Radius", r)
	return model
end

local function awaken(player, character)
	local a = cfg.Awakening or {}
	local untilT = now() + (a.Time or 120)
	character:SetAttribute("PalmAwakenUntil", untilT)
	character:SetAttribute("PalmDamage", a.Damage or 1.15)
	character:SetAttribute("PalmResist", a.Resist or 0.9)
	character:SetAttribute("PalmUltGain", a.UltGain or 1.4)
	if S and S.addUlt and a.UltBonus then
		pcall(S.addUlt, player, a.UltBonus)
	end
	local state = S and S.States and S.States[player]
	local tuskUp
	if a.TuskAwaken ~= false and state and type(state.Act) == "number" and state.Act >= 1 and state.Act <= 3 and S.select then
		tuskUp = state.Act + 1
		pcall(S.select, player, tuskUp, true)
	end
	fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character, Time = a.Time or 120, TuskAct = tuskUp })
	task.delay(a.Time or 120, function()
		if character.Parent and character:GetAttribute("PalmAwakenUntil") == untilT then
			character:SetAttribute("PalmAwakenUntil", nil)
			fx({ Phase = "AwakeningOver" }, player)
		end
	end)
end
DevilsPalmService.awaken = awaken

local function inside(position)
	if not palm then
		return false
	end
	local d = Vector3.new(position.X - palm.Position.X, 0, position.Z - palm.Position.Z).Magnitude
	return d <= (cfg.Radius or 24) and math.abs(position.Y - palm.Position.Y) < 12
end
DevilsPalmService.inside = inside

local slowed = setmetatable({}, { __mode = "k" }) 

local function setSlow(humanoid, on)
	if not (S and S.Adapter and S.Adapter.setMoveModifier) then
		return
	end
	if on and not slowed[humanoid] then
		slowed[humanoid] = true
		S.Adapter.setMoveModifier(humanoid, "DevilsPalm", cfg.SlowInside or 0.85)
	elseif not on and slowed[humanoid] then
		slowed[humanoid] = nil
		S.Adapter.setMoveModifier(humanoid, "DevilsPalm", nil)
	end
end

local function step(dt)
	if not palm then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			local isIn = inside(root.Position)
			setSlow(hum, isIn)
			if isIn and not palm.Done[player] then
				local before = palm.Time[player] or 0
				local t = before + dt
				palm.Time[player] = t
				local need = cfg.TrialTime or 15
				if math.floor(t) ~= math.floor(before) then
					fx({ Phase = "Progress", Have = math.floor(t), Need = need }, player)
				end
				if t >= need then
					palm.Done[player] = true
					awaken(player, character)
				end
			end
		end
	end
end
DevilsPalmService.step = step

local function dropRock(token)
	if not palm or palm.Token ~= token then
		return
	end
	local r = (cfg.Radius or 24) - 3
	local a = rng:NextNumber(0, math.pi * 2)
	local d = math.sqrt(rng:NextNumber(0, 1)) * r
	local at = palm.Position + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
	local warnT = cfg.RockWarn or 1
	fx({ Phase = "Rock", Position = at, Delay = warnT, Radius = cfg.RockRadius or 5 })
	task.delay(warnT, function()
		if not palm or palm.Token ~= token then
			return
		end
		local iframes = S and S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0 and not character:GetAttribute(iframes) then
				if Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z).Magnitude <= (cfg.RockRadius or 5) then
					hum:TakeDamage(cfg.RockDamage or 9)
				end
			end
		end
		fx({ Phase = "RockLand", Position = at, Radius = cfg.RockRadius or 5 })
	end)
end

local function close(token)
	if not palm or palm.Token ~= token then
		return
	end
	local old = palm
	palm = nil
	for _, player in ipairs(Players:GetPlayers()) do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			setSlow(hum, false)
		end
	end
	fx({ Phase = "Vanished", Position = old.Position })
	if old.Model and old.Model.Parent then
		old.Model:Destroy()
	end
end

local function open()
	if palm then
		close(palm.Token)
	end
	local at = findSpot()
	if not at then
		warn("[Spin] The Devil's Palm found nowhere open to appear")
		return
	end
	local token = tostring({})
	local model = buildPalm(at)
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	local lasts = cfg.Lasts or 240
	palm = { Model = model, Position = at, Until = now() + lasts, Time = {}, Done = {}, Token = token }
	local partId
	if cfg.DrawCorpse ~= false then
		local ok, Corpse = pcall(function()
			return __require("CorpseService")
		end)
		if ok and Corpse and Corpse.summon then
			local ok2, id = pcall(Corpse.summon, at + Vector3.new(0, 1, 0))
			partId = ok2 and id or nil
		end
	end
	fx({ Phase = "Appeared", Position = at, Radius = cfg.Radius or 24, Until = palm.Until, Lasts = lasts, Corpse = partId })
	task.spawn(function()
		while palm and palm.Token == token do
			task.wait(cfg.RockEvery or 1.4)
			pcall(dropRock, token)
		end
	end)
	task.delay(lasts, function()
		close(token)
	end)
end
DevilsPalmService.open = open
DevilsPalmService.close = function()
	if palm then
		close(palm.Token)
	end
end

local started = false
function DevilsPalmService.init(service)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	S = service
	RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(step, dt)
		if not ok then
			warn("[Spin] Devil's Palm: " .. tostring(err))
		end
	end)
	task.spawn(function()
		task.wait(RunService:IsStudio() and (cfg.StudioFirstAfter or 20) or (cfg.FirstAfter or 120))
		while true do
			pcall(open)
			task.wait(cfg.Every or 480)
		end
	end)
end

return DevilsPalmService
end

__modules["EmoteService"] = function()


local Players = game:GetService("Players")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local EmoteService = {}
local cfg = TuskConfig.Emotes or {}
local last = setmetatable({}, { __mode = "k" })

local function valid(id)
	for _, e in ipairs(cfg.List or {}) do
		if e.Id == id then
			return true
		end
	end
	return false
end

local started = false
function EmoteService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	local Remote = Net.get("Emote")
	Remote.OnServerEvent:Connect(function(player, id)
		if typeof(id) ~= "string" or not valid(id) then
			return
		end
		local t = os.clock()
		if (last[player] or 0) + (cfg.Cooldown or 1) > t then
			return
		end
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or character:GetAttribute("TimeStopped") then
			return
		end
		last[player] = t
		Remote:FireAllClients("Pose", { Character = character, Id = id, UserId = player.UserId })
	end)
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
	end)
end

return EmoteService
end

__modules["HorseModel"] = function()


local HorseModel = {}
HorseModel.HoofDepth = 3.85 
HorseModel.SaddleTop = 1.37 

local function part(model, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = true
	p.Anchored = false
	p.Parent = model
	return p
end

local function weld(model, parent, name, size, color, cf, material)
	local p = part(model, name, size, color, material)
	local w = Instance.new("Weld")
	w.Name = name .. "Weld"
	w.Part0 = parent
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = parent.CFrame * cf
	return p, w
end

local function jointed(model, body, name, size, color, joint, drop, angle)
	local p, w = weld(model, body, name, size, color, CFrame.new(joint) * CFrame.Angles(angle or 0, 0, 0) * CFrame.new(0, -drop, 0))
	p:SetAttribute("Joint", joint)
	p:SetAttribute("Drop", drop)
	p:SetAttribute("Rest", angle or 0)
	return p, w
end

function HorseModel.build(coat, mane, opts)
	opts = opts or {}
	coat = coat or Color3.fromRGB(120, 76, 44)
	mane = mane or Color3.fromRGB(40, 26, 18)
	local W = opts.Width or 1.9
	local k = W / 2.2 
	local shade = coat:Lerp(Color3.new(0, 0, 0), 0.2)
	local white = opts.SockColor or (typeof(opts.Socks) == "Color3" and opts.Socks) or Color3.fromRGB(240, 238, 232)
	local sockStyle = opts.SockStyle or (opts.Socks == false and "None" or "Two")
	local marking = opts.Marking or "Blaze"
	local hoof = Color3.fromRGB(46, 40, 36)
	local leather = opts.Saddle or Color3.fromRGB(96, 58, 32)
	local leatherMaterial = opts.SaddleMaterial
	local blanket = opts.Blanket or Color3.fromRGB(170, 40, 40)
	local metal = Color3.fromRGB(180, 182, 188)
	local coatMaterial = opts.Material

	local model = Instance.new("Model")
	model.Name = "Horse"
	local body = part(model, "Body", Vector3.new(W, 2.0, 5.0), coat, coatMaterial)
	body.CFrame = CFrame.new()
	model.PrimaryPart = body
	weld(model, body, "Chest", Vector3.new(W + 0.1, 2.1, 1.2), coat, CFrame.new(0, 0.05, -2.3))
	weld(model, body, "Rump", Vector3.new(W + 0.1, 2.1, 1.3), coat, CFrame.new(0, 0.12, 2.2))
	weld(model, body, "Belly", Vector3.new(W - 0.3, 0.4, 3.8), shade, CFrame.new(0, -1.05, 0))
	if coatMaterial then
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") and p ~= body then
				p.Material = coatMaterial
			end
		end
	end

	local neck = jointed(model, body, "Neck", Vector3.new(1.1, 2.6, 1.3), coat, Vector3.new(0, 0.6, -2.6), -1.1, -0.55)
	weld(model, neck, "Mane", Vector3.new(0.35, 2.6, 0.5), mane, CFrame.new(0, 0.05, 0.6))
	local head = weld(model, neck, "Head", Vector3.new(1.0, 1.0, 2.1), coat, CFrame.new(0, 1.35, -0.75) * CFrame.Angles(-0.35, 0, 0))
	weld(model, head, "Muzzle", Vector3.new(0.92, 0.75, 0.6), shade, CFrame.new(0, -0.12, -1.2))
	local faceWhite = Color3.fromRGB(240, 238, 232)
	if marking == "Blaze" then
		weld(model, head, "Blaze", Vector3.new(0.3, 0.06, 1.6), faceWhite, CFrame.new(0, 0.52, -0.3))
	elseif marking == "Star" then
		weld(model, head, "Star", Vector3.new(0.32, 0.06, 0.32), faceWhite, CFrame.new(0, 0.52, 0.2) * CFrame.Angles(0, math.pi / 4, 0))
	elseif marking == "Stripe" then
		weld(model, head, "Stripe", Vector3.new(0.14, 0.06, 1.7), faceWhite, CFrame.new(0, 0.52, -0.35))
	elseif marking == "Bald" then
		weld(model, head, "BaldFace", Vector3.new(0.8, 0.06, 1.9), faceWhite, CFrame.new(0, 0.52, -0.3))
		weld(model, head, "BaldMuzzle", Vector3.new(0.94, 0.4, 0.62), faceWhite, CFrame.new(0, 0.12, -1.2))
	end
	weld(model, head, "Forelock", Vector3.new(0.5, 0.2, 0.5), mane, CFrame.new(0, 0.6, 0.45))
	for _, side in ipairs({ -1, 1 }) do
		weld(model, head, "Ear", Vector3.new(0.2, 0.5, 0.22), coat, CFrame.new(side * 0.32, 0.72, 0.75) * CFrame.Angles(0, 0, side * -0.2))
		weld(model, head, "Eye", Vector3.new(0.06, 0.16, 0.16), Color3.fromRGB(20, 16, 14), CFrame.new(side * 0.51, 0.18, -0.1))
		weld(model, head, "Nostril", Vector3.new(0.06, 0.12, 0.12), Color3.fromRGB(30, 22, 18), CFrame.new(side * 0.47, -0.2, -1.42))
		weld(model, head, "Bridle", Vector3.new(0.04, 0.9, 0.08), leather, CFrame.new(side * 0.52, 0.1, 0.1), leatherMaterial)
	end
	weld(model, head, "Noseband", Vector3.new(1.0, 0.1, 0.1), leather, CFrame.new(0, -0.05, -0.85), leatherMaterial)

	local tail = jointed(model, body, "Tail", Vector3.new(0.5, 2.3, 0.5), mane, Vector3.new(0, 0.7, 2.85), 1.1, -0.55)
	weld(model, tail, "TailTip", Vector3.new(0.6, 0.6, 0.6), mane, CFrame.new(0, -1.2, 0.05))

	local socksOn = {
		None = {},
		Two = { LegFL = true, LegBR = true },
		Front = { LegFL = true, LegFR = true },
		Back = { LegBL = true, LegBR = true },
		Four = { LegFL = true, LegFR = true, LegBL = true, LegBR = true },
	}
	local on = socksOn[sockStyle] or socksOn.Two
	local legs = {
		{ "LegFL", Vector3.new(-0.6 * k, -0.75, -1.9) },
		{ "LegFR", Vector3.new(0.6 * k, -0.75, -1.9) },
		{ "LegBL", Vector3.new(-0.6 * k, -0.75, 1.9) },
		{ "LegBR", Vector3.new(0.6 * k, -0.75, 1.9) },
	}
	for _, l in ipairs(legs) do
		local leg = jointed(model, body, l[1], Vector3.new(0.55, 2.8, 0.6), coat, l[2], 1.4, 0)
		weld(model, leg, "Thigh", Vector3.new(0.7, 1.0, 0.75), coat, CFrame.new(0, 0.85, 0))
		if on[l[1]] then
			weld(model, leg, "Sock", Vector3.new(0.6, 0.7, 0.65), white, CFrame.new(0, -0.95, 0))
		end
		weld(model, leg, "Hoof", Vector3.new(0.62, 0.32, 0.7), hoof, CFrame.new(0, -1.5, -0.04))
	end

	weld(model, body, "Blanket", Vector3.new(W + 0.2, 0.14, 2.3), blanket, CFrame.new(0, 1.04, -0.1))
	weld(model, body, "BlanketEdge", Vector3.new(W + 0.3, 0.6, 0.1), blanket:Lerp(Color3.new(1, 1, 1), 0.2), CFrame.new(0, 0.8, -1.25))
	for _, side in ipairs({ -1, 1 }) do
		weld(model, body, "BlanketSide", Vector3.new(0.1, 0.8, 2.2), blanket, CFrame.new(side * (W / 2 + 0.06), 0.6, -0.1))
	end
	weld(model, body, "Saddle", Vector3.new(W - 0.4, 0.3, 1.7), leather, CFrame.new(0, 1.22, -0.1), leatherMaterial)
	weld(model, body, "Cantle", Vector3.new(1.4, 0.35, 0.25), leather, CFrame.new(0, 1.45, 0.65), leatherMaterial)
	weld(model, body, "Horn", Vector3.new(0.25, 0.45, 0.25), leather, CFrame.new(0, 1.55, -0.8), leatherMaterial)
	for _, side in ipairs({ -1, 1 }) do
		weld(model, body, "Strap", Vector3.new(0.05, 1.3, 0.12), leather, CFrame.new(side * (W / 2 + 0.13), 0.55, -0.1), leatherMaterial)
		weld(model, body, "Stirrup", Vector3.new(0.12, 0.12, 0.5), metal, CFrame.new(side * (W / 2 + 0.16), -0.15, -0.1), Enum.Material.Metal)
		weld(model, body, "Rein", Vector3.new(0.05, 0.05, 3.4), leather, CFrame.new(side * 0.45, 2.0, -2.4) * CFrame.Angles(0.33, 0, 0))
	end
	return model
end

local function pick(list, id)
	for _, item in ipairs(list or {}) do
		if item.Id == id then
			return item
		end
	end
	return (list or {})[1]
end

function HorseModel.selectionOf(player)
	return {
		Coat = player and player:GetAttribute("HorseCoat"),
		Mane = player and player:GetAttribute("HorseMane"),
		Blanket = player and player:GetAttribute("HorseBlanket"),
		Saddle = player and player:GetAttribute("HorseSaddle"),
		Marking = player and player:GetAttribute("HorseMarking"),
		Socks = player and player:GetAttribute("HorseSocks"),
	}
end

function HorseModel.lookFrom(cat, sel)
	cat, sel = cat or {}, sel or {}
	local coat = pick(cat.Coats, sel.Coat) or {}
	local maneItem = pick(cat.Manes, sel.Mane)
	local blanket = pick(cat.Blankets, sel.Blanket)
	local saddle = pick(cat.Saddles, sel.Saddle)
	local marking = pick(cat.Markings, sel.Marking)
	local socks = pick(cat.Socks, sel.Socks)
	local mane = (maneItem and maneItem.Color) or coat.Mane
	local opts = {
		Width = 1.9,
		Material = coat.Material and Enum.Material[coat.Material] or nil,
		Blanket = blanket and blanket.Color,
		Saddle = saddle and saddle.Color,
		SaddleMaterial = saddle and saddle.Material and Enum.Material[saddle.Material] or nil,
		Marking = marking and marking.Style or "Blaze",
		SockStyle = coat.Socks == false and (socks and socks.Style == "Two" and "None" or (socks and socks.Style)) or (socks and socks.Style or "Two"),
	}
	return coat.Body, mane, opts
end

return HorseModel
end

__modules["JohnnyOutfit"] = function()


local Players = game:GetService("Players")

local JohnnyOutfit = {}
JohnnyOutfit.Act = 1 

local OutfitVariants = __require("OutfitVariants")
local WHO = "Johnny" 

local C = {
	Cap = Color3.fromRGB(176, 214, 236),
	CapShade = Color3.fromRGB(140, 182, 210),
	Star = Color3.fromRGB(236, 140, 186),
	Gold = Color3.fromRGB(222, 180, 64),
	GoldDark = Color3.fromRGB(170, 130, 40),
	Horse = Color3.fromRGB(26, 24, 28),
	Hair = Color3.fromRGB(232, 206, 140),
	HairDark = Color3.fromRGB(196, 168, 104),
	Scarf = Color3.fromRGB(184, 160, 222),
	Suit = Color3.fromRGB(170, 208, 232),
	SuitShade = Color3.fromRGB(134, 174, 204),
	Chevron = Color3.fromRGB(26, 28, 34),
	Patch = Color3.fromRGB(120, 90, 170),
	Band = Color3.fromRGB(30, 30, 34),
	Shoe = Color3.fromRGB(60, 54, 70),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Size = size
	p.Color = color
	p.CFrame = parent.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = p
	weld.Parent = p
	p.Parent = outfit
	return p
end

local function stars(part, outfit, faceCF, w, h, count, seed)
	for i = 1, count do
		local u = ((i * 37 + seed * 17) % 100) / 100 - 0.5
		local v = ((i * 59 + seed * 31) % 100) / 100 - 0.5
		local cf = faceCF * CFrame.new(u * w * 0.85, v * h * 0.85, 0)
		piece(part, outfit, "Star", Vector3.new(0.12, 0.12, 0.03), C.Star, cf * CFrame.Angles(0, 0, math.pi / 4))
		piece(part, outfit, "Star", Vector3.new(0.2, 0.05, 0.03), C.Star, cf)
	end
end

local function starry(part, outfit, size, cf, count, seed)
	local x, z = size.X / 2 + 0.015, size.Z / 2 + 0.015
	stars(part, outfit, cf * CFrame.new(0, 0, -z), size.X, size.Y, count, seed)
	stars(part, outfit, cf * CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi, 0), size.X, size.Y, count, seed + 1)
	stars(part, outfit, cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), size.Z, size.Y, math.max(1, count - 1), seed + 2)
	stars(part, outfit, cf * CFrame.new(-x, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), size.Z, size.Y, math.max(1, count - 1), seed + 3)
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Hair", Vector3.new(0.18 * s, 1.0 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.3 * s, 0.06 * s))
		piece(head, outfit, "HairWave", Vector3.new(0.22 * s, 0.3 * s, head.Size.Z * 0.5), C.HairDark, CFrame.new(side * (w + 0.12 * s), -0.75 * s, 0.1 * s) * CFrame.Angles(0, 0, side * 0.3))
	end
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.3 * s, 1.0 * s, 0.22 * s), C.Hair, CFrame.new(0, -0.4 * s, d + 0.1 * s))
	piece(head, outfit, "Bangs", Vector3.new(head.Size.X * 0.5, 0.18 * s, 0.1 * s), C.Hair, CFrame.new(0.15 * s, h - 0.42 * s, -d - 0.03 * s) * CFrame.Angles(0, 0, -0.25))
	local capSize = Vector3.new(head.Size.X + 0.2 * s, 0.75 * s, head.Size.Z + 0.2 * s)
	local capCF = CFrame.new(0, h - 0.12 * s, 0.02 * s)
	piece(head, outfit, "Cap", capSize, C.Cap, capCF)
	piece(head, outfit, "CapTop", Vector3.new(head.Size.X * 0.8, 0.2 * s, head.Size.Z * 0.8), C.Cap, CFrame.new(0, h + 0.34 * s, 0.04 * s))
	piece(head, outfit, "CapBand", Vector3.new(head.Size.X + 0.26 * s, 0.18 * s, head.Size.Z + 0.26 * s), C.CapShade, CFrame.new(0, h - 0.42 * s, 0.02 * s))
	starry(head, outfit, capSize, capCF, 3, 4)
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "CapTip", Vector3.new(0.1 * s, 0.3 * s, 0.1 * s), C.CapShade, CFrame.new(side * (w + 0.02 * s), h + 0.24 * s, 0.2 * s) * CFrame.Angles(0, 0, side * -0.5))
	end
	local hf = -d - 0.14 * s
	local hy = h - 0.02 * s
	piece(head, outfit, "Horseshoe", Vector3.new(0.5 * s, 0.1 * s, 0.06 * s), C.Gold, CFrame.new(0, hy - 0.26 * s, hf))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Horseshoe", Vector3.new(0.1 * s, 0.5 * s, 0.06 * s), C.Gold, CFrame.new(side * 0.22 * s, hy, hf) * CFrame.Angles(0, 0, side * 0.08))
		piece(head, outfit, "Nail", Vector3.new(0.04 * s, 0.04 * s, 0.04 * s), C.GoldDark, CFrame.new(side * 0.22 * s, hy + 0.05 * s, hf - 0.04 * s))
	end
	piece(head, outfit, "HorseHead", Vector3.new(0.18 * s, 0.34 * s, 0.04 * s), C.Horse, CFrame.new(0, hy - 0.02 * s, hf + 0.02 * s) * CFrame.Angles(0, 0, 0.3))
	piece(head, outfit, "HorseHead", Vector3.new(0.18 * s, 0.1 * s, 0.04 * s), C.Horse, CFrame.new(0.05 * s, hy + 0.14 * s, hf + 0.02 * s))
end

local function body(character, outfit)
	local headPart = character:FindFirstChild("Head")
	local skin = headPart and headPart.Color or Color3.fromRGB(238, 200, 170)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "Top", s + Vector3.new(0.1, 0.02, 0.1), C.Suit, CFrame.new())
		piece(upper, outfit, "Scarf", Vector3.new(s.X * 0.62, 0.34, s.Z + 0.22), C.Scarf, CFrame.new(0, top + 0.1, 0))
		piece(upper, outfit, "ScarfDrape", Vector3.new(0.5, 0.36, 0.08), C.Scarf, CFrame.new(0.1, top - 0.14, front - 0.06))
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Chevron", Vector3.new(0.22, s.Y * 0.75, 0.05), C.Chevron, CFrame.new(side * s.X * 0.22, top - s.Y * 0.3, front - 0.06) * CFrame.Angles(0, 0, side * -0.9))
			piece(upper, outfit, "Chevron", Vector3.new(0.22, s.Y * 0.75, 0.05), C.Chevron, CFrame.new(side * s.X * 0.22, top - s.Y * 0.3, -front + 0.06) * CFrame.Angles(0, 0, side * 0.9))
		end
		stars(upper, outfit, CFrame.new(0, -s.Y * 0.3, front - 0.06), s.X * 0.9, s.Y * 0.3, 2, 9)
	end
	local waist = lower or upper
	if waist and lower then
		piece(lower, outfit, "Pants", lower.Size + Vector3.new(0.06, 0.02, 0.06), C.Suit, CFrame.new())
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			local tall = as.Y > 1.8
			local out = name:find("Left") and -1 or 1
			if name:find("Upper") or tall then
				local h = tall and as.Y * 0.55 or as.Y
				piece(arm, outfit, "Sleeve", Vector3.new(as.X + 0.12, h, as.Z + 0.12), C.Suit, CFrame.new(0, as.Y / 2 - h / 2, 0))
				piece(arm, outfit, "Cuff", Vector3.new(as.X + 0.18, 0.28, as.Z + 0.18), C.Scarf, CFrame.new(0, as.Y / 2 - h, 0))
				if name:find("Right") or name == "Right Arm" then
					piece(arm, outfit, "Patch", Vector3.new(0.05, 0.36, 0.36), C.Patch, CFrame.new(out * (as.X / 2 + 0.08), as.Y / 2 - 0.4, 0))
				end
			end
			if name:find("Lower") or tall then
				local fh = tall and as.Y * 0.45 or as.Y
				piece(arm, outfit, "Skin", Vector3.new(as.X + 0.04, fh, as.Z + 0.04), skin, CFrame.new(0, -as.Y / 2 + fh / 2, 0))
				piece(arm, outfit, "Wristband", Vector3.new(as.X + 0.12, 0.3, as.Z + 0.12), C.Band, CFrame.new(0, -as.Y / 2 + 0.25, 0))
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local size = leg.Size + Vector3.new(0.06, 0.02, 0.06)
			piece(leg, outfit, "Pants", size, C.Suit, CFrame.new())
			starry(leg, outfit, size, CFrame.new(), leg.Size.Y > 1.8 and 3 or 2, #name)
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.08, 0.06, 0.1), C.Shoe, CFrame.new())
		end
	end
end

function JohnnyOutfit.applyLook(character)
	if character:FindFirstChild("JohnnyOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local store = { Hidden = {} }
	saved[character] = store
	for _, d in ipairs(character:GetChildren()) do
		if d:IsA("Accessory") then
			local handle = d:FindFirstChild("Handle")
			local kind = d.AccessoryType
			if handle and (kind == Enum.AccessoryType.Hat or kind == Enum.AccessoryType.Hair or kind == Enum.AccessoryType.Unknown) then
				store.Hidden[handle] = handle.Transparency
				handle.Transparency = 1
			end
		end
	end
	local outfit = Instance.new("Model")
	outfit.Name = "JohnnyOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

function JohnnyOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return 
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(JohnnyOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[JohnnyOutfit] " .. tostring(err))
	end
end

function JohnnyOutfit.remove(character)
	local outfit = character:FindFirstChild("JohnnyOutfit")
	if outfit then
		outfit:Destroy()
	end
	local store = saved[character]
	if not store then
		return
	end
	saved[character] = nil
	for thing, transparency in pairs(store.Hidden) do
		if thing.Parent then
			thing.Transparency = transparency
		end
	end
end

local function watch(character)
	local function update()
		local function isJohnny()
			local act = character:GetAttribute("TuskAct")
			return type(act) == "number" and act >= 1 and act <= 4
		end
		if isJohnny() then
			task.delay(0.3, function()
				if character.Parent and isJohnny() then
					JohnnyOutfit.apply(character)
				end
			end)
		else
			JohnnyOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		JohnnyOutfit.remove(character)
		update()
	end)
	update()
end

function JohnnyOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return JohnnyOutfit
end

__modules["KillFeedService"] = function()


local Players = game:GetService("Players")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local KillFeedService = {}
local cfg = TuskConfig.BGHud or {}
local lastHit = setmetatable({}, { __mode = "k" }) 
local watched = setmetatable({}, { __mode = "k" })
local streaks = {} 
local Remote

local function now()
	return workspace:GetServerTimeNow()
end

function KillFeedService.prettyMove(name)
	if type(name) ~= "string" or name == "" then
		return nil
	end
	name = name:gsub("_", " "):gsub("(%l)(%u)", "%1 %2")
	return name
end

local function nameOf(model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local p = Players:GetPlayerFromCharacter(model)
	if p then
		return p.DisplayName ~= "" and p.DisplayName or p.Name
	end
	return (humanoid and humanoid.DisplayName ~= "" and humanoid.DisplayName) or model.Name
end

local function attackerName(a)
	if typeof(a) == "Instance" and a:IsA("Player") then
		return a.DisplayName ~= "" and a.DisplayName or a.Name
	end
	return type(a) == "table" and tostring(a.Name or "?") or "?"
end

function KillFeedService.announce(streak)
	local s = (cfg.Streaks or {})[streak]
	if s then
		return s[1], s[2]
	end
	return nil
end

function KillFeedService.onHit(attacker, target, damage, info)
	if not target or not attacker then
		return
	end
	info = type(info) == "table" and info or {}
	lastHit[target] = { Attacker = attacker, Move = KillFeedService.prettyMove(info.Name or info.Source or info.Move), T = now() }
end

function KillFeedService.resolve(model)
	local credit = (TuskConfig.Bounty and TuskConfig.Bounty.KillCreditTime) or 6
	local hit = lastHit[model]
	if hit and now() - hit.T <= credit then
		return hit
	end
	local id = model:GetAttribute("LastAttackerId")
	local when = model:GetAttribute("LastAttackTime") or -math.huge
	local p = id and now() - when <= credit and Players:GetPlayerByUserId(id)
	return p and { Attacker = p } or nil
end

function KillFeedService.onDeath(model)
	local victimPlayer = Players:GetPlayerFromCharacter(model)
	if victimPlayer then
		streaks[victimPlayer] = 0
		victimPlayer:SetAttribute("TrailStreak", 0)
	end
	local inDummies = model:FindFirstAncestor("SpinTestDummies")
	if inDummies and not cfg.FeedDummies then
		return nil
	end
	local hit = KillFeedService.resolve(model)
	if not hit and not victimPlayer then
		return nil 
	end
	local killer = hit and hit.Attacker
	local entry = { Victim = nameOf(model), VictimId = victimPlayer and victimPlayer.UserId or 0, Move = hit and hit.Move }
	if killer then
		entry.Killer = attackerName(killer)
		local isPlayer = typeof(killer) == "Instance" and killer:IsA("Player")
		entry.KillerId = isPlayer and killer.UserId or 0
		if isPlayer and killer ~= victimPlayer then
			local n = (streaks[killer] or 0) + 1
			streaks[killer] = n
			killer:SetAttribute("TrailStreak", n)
			entry.Streak = n
			entry.Announce, entry.AnnounceSub = KillFeedService.announce(n)
			if not entry.Move then
				local act = killer.Character and killer.Character:GetAttribute("TuskAct")
				local info = act and Registry.get(act)
				entry.Move = info and info.Name or nil
			end
		end
	end
	if Remote then
		Remote:FireAllClients("KillFeed", entry)
	end
	return entry
end

local function watch(model)
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if not humanoid or watched[humanoid] then
		return
	end
	watched[humanoid] = true
	humanoid.Died:Connect(function()
		task.wait()
		KillFeedService.onDeath(model)
	end)
end

function KillFeedService.init()
	if cfg.KillFeed == false then
		return
	end
	Remote = Net.get("WorldFX")
	Adapter.on("Hit", KillFeedService.onHit)
	local function onPlayer(p)
		p:SetAttribute("TrailStreak", 0)
		p.CharacterAdded:Connect(function(character)
			character:WaitForChild("Humanoid", 10)
			watch(character)
		end)
		if p.Character then
			watch(p.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		streaks[p] = nil
	end)
	workspace.DescendantAdded:Connect(function(d)
		if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(d.Parent) then
			watch(d.Parent)
		end
	end)
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(d.Parent) then
			watch(d.Parent)
		end
	end
end

return KillFeedService
end

__modules["NPCService"] = function()


local Players = game:GetService("Players")

local Net = __require("Net")

local NPCService = {}

local ROLE_STYLE = {
	Announcer = { Torso = Color3.fromRGB(150, 30, 40), Legs = Color3.fromRGB(40, 35, 30), Speed = 0 },
	Official = { Torso = Color3.fromRGB(40, 50, 80), Legs = Color3.fromRGB(30, 30, 35), Speed = 8 },
	Racer = { Torso = Color3.fromRGB(70, 120, 170), Legs = Color3.fromRGB(110, 80, 50), Speed = 16 },
	Guard = { Torso = Color3.fromRGB(110, 80, 50), Legs = Color3.fromRGB(50, 40, 30), Speed = 9 },
	Spectator = { Torso = Color3.fromRGB(160, 140, 100), Legs = Color3.fromRGB(80, 60, 45), Speed = 7 },
}
local SKIN = { Color3.fromRGB(234, 184, 146), Color3.fromRGB(204, 142, 105), Color3.fromRGB(160, 105, 75), Color3.fromRGB(110, 70, 50) }

local npcs = {}
local WorldFX

local function splitLines(s)
	local lines = {}
	for line in string.gmatch(s or "", "[^|]+") do
		table.insert(lines, line)
	end
	return lines
end

local function say(npc, line, toPlayer)
	local payload = { NPC = npc.Model, Text = line }
	if toPlayer then
		WorldFX:FireClient(toPlayer, "NPCSay", payload)
	else
		WorldFX:FireAllClients("NPCSay", payload)
	end
end

local function spawnNPC(marker, waypoints, index)
	local role = marker:GetAttribute("Role") or "Spectator"
	local style = ROLE_STYLE[role] or ROLE_STYLE.Spectator
	local description = Instance.new("HumanoidDescription")
	local skin = SKIN[(index % #SKIN) + 1]
	description.HeadColor = skin
	description.LeftArmColor = style.Torso
	description.RightArmColor = style.Torso
	description.TorsoColor = style.Torso
	description.LeftLegColor = style.Legs
	description.RightLegColor = style.Legs
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[NPCService] could not create NPC:", model)
		return nil
	end
	local displayName = marker:GetAttribute("DisplayName") or marker.Name
	model.Name = displayName
	model:SetAttribute("NPC", true)
	model:SetAttribute("IFrames", true)
	model:SetAttribute("Role", role)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = displayName
	humanoid.NameDisplayDistance = 40
	humanoid.WalkSpeed = style.Speed
	humanoid.BreakJointsOnDeath = false
	local home = marker.Position + Vector3.new(0, 3, 0)
	model:PivotTo(CFrame.new(home) * CFrame.Angles(0, math.rad(index * 47), 0))
	model.Parent = marker.Parent.Parent:FindFirstChild("NPCs") or marker.Parent.Parent

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = displayName
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = model:WaitForChild("HumanoidRootPart")

	local npc = {
		Model = model,
		Humanoid = humanoid,
		Marker = marker,
		Home = home,
		Role = role,
		Wander = marker:GetAttribute("WanderRadius") or 0,
		Lines = splitLines(marker:GetAttribute("Lines")),
		LineIndex = 0,
		NextMove = os.clock() + math.random() * 4,
		Waypoint = 1,
		Waypoints = waypoints,
		Index = index,
		Talking = 0,
	}
	prompt.Triggered:Connect(function(player)
		if #npc.Lines == 0 then
			return
		end
		npc.LineIndex = npc.LineIndex % #npc.Lines + 1
		npc.Talking = os.clock() + 4
		humanoid:MoveTo(model.HumanoidRootPart.Position) 
		local playerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if playerRoot then
			local pos = model.HumanoidRootPart.Position
			model:PivotTo(CFrame.lookAt(pos, Vector3.new(playerRoot.Position.X, pos.Y, playerRoot.Position.Z)))
		end
		say(npc, npc.Lines[npc.LineIndex], nil)
	end)
	return npc
end

local function think(npc, now)
	local model = npc.Model
	local root = model.Parent and model:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	if root.Position.Y < -60 then
		model:PivotTo(CFrame.new(npc.Home)) 
		return
	end
	if now < npc.Talking or now < npc.NextMove then
		return
	end
	if npc.Role == "Racer" and #npc.Waypoints > 0 then
		local wp = npc.Waypoints[npc.Waypoint]
		npc.Humanoid:MoveTo(wp.Position + Vector3.new(npc.Index % 2 == 0 and 3 or -3, 0, 0))
		if (root.Position - wp.Position).Magnitude < 8 then
			npc.Waypoint = npc.Waypoint % #npc.Waypoints + 1
		end
		npc.NextMove = now + 0.5
	elseif npc.Wander > 0 then
		local angle = math.random() * math.pi * 2
		local dist = math.random() * npc.Wander
		npc.Humanoid:MoveTo(npc.Home + Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist))
		npc.NextMove = now + 4 + math.random() * 5
	else
		npc.NextMove = now + 10
	end
end

local function ambientChatter()
	local candidates = {}
	for _, npc in ipairs(npcs) do
		local root = npc.Model:FindFirstChild("HumanoidRootPart")
		if root and #npc.Lines > 0 then
			for _, player in ipairs(Players:GetPlayers()) do
				local pr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if pr and (pr.Position - root.Position).Magnitude < 45 then
					table.insert(candidates, npc)
					break
				end
			end
		end
	end
	if #candidates > 0 then
		local npc = candidates[math.random(1, #candidates)]
		say(npc, npc.Lines[math.random(1, #npc.Lines)], nil)
	end
end

function NPCService.init()
	WorldFX = Net.get("WorldFX")
	task.spawn(function()
		local map = workspace:FindFirstChild("SBRMap") or workspace:WaitForChild("SBRMap", 10)
		local spawns = map and map:FindFirstChild("NPCSpawns")
		if not spawns then
			return 
		end
		local container = Instance.new("Folder")
		container.Name = "NPCs"
		container.Parent = map
		local waypoints = {}
		local wpFolder = map:FindFirstChild("RacerWaypoints")
		if wpFolder then
			waypoints = wpFolder:GetChildren()
			table.sort(waypoints, function(a, b)
				return (a:GetAttribute("Order") or 0) < (b:GetAttribute("Order") or 0)
			end)
		end
		for i, marker in ipairs(spawns:GetChildren()) do
			local npc = spawnNPC(marker, waypoints, i)
			if npc then
				table.insert(npcs, npc)
			end
		end
		local nextChatter = os.clock() + 20
		while true do
			local now = os.clock()
			for _, npc in ipairs(npcs) do
				think(npc, now)
			end
			if now >= nextChatter then
				nextChatter = now + 20 + math.random() * 20
				ambientChatter()
			end
			task.wait(0.5)
		end
	end)
end

return NPCService
end

__modules["Net"] = function()


local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local REMOTES = { "SpinRequest", "SpinFX", "TuskRequest", "TuskFX", "WorldFX", "Bounty", "Race", "Outfit", "Raid", "Emote", "Crew", "Quest", "ClientCheck" }

local Net = {}
local folder

local function getFolder()
	if folder then
		return folder
	end
	if RunService:IsServer() then
		folder = ReplicatedStorage:FindFirstChild("SpinRemotes")
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "SpinRemotes"
			folder.Parent = ReplicatedStorage
		end
		for _, name in ipairs(REMOTES) do
			if not folder:FindFirstChild(name) then
				local remote = Instance.new("RemoteEvent")
				remote.Name = name
				remote.Parent = folder
			end
		end
	else
		folder = ReplicatedStorage:WaitForChild("SpinRemotes")
	end
	return folder
end

function Net.get(name)
	return getFolder():WaitForChild(name)
end

return Net
end

__modules["OutfitService"] = function()


local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Shared = nil 
local Registry = __require("TuskActRegistry")
local Variants = __require("OutfitVariants")
local Net = __require("Net")

local OutfitService = {}
local S

local function decode(player, attr)
	local raw = player:GetAttribute(attr)
	if typeof(raw) ~= "string" or raw == "" then
		return {}
	end
	local ok, t = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and typeof(t) == "table" and t or {}
end

local function encode(player, attr, t)
	local ok, raw = pcall(HttpService.JSONEncode, HttpService, t)
	if ok then
		player:SetAttribute(attr, raw)
	end
end

local function whoOf(player)
	local state = S and S.States and S.States[player]
	return state and state.Act and Registry.characterOf(state.Act) or nil
end
OutfitService.whoOf = whoOf

function OutfitService.kos(player, who)
	return tonumber(decode(player, "OutfitKOs")[who]) or 0
end

function OutfitService.unlocked(player, who, id)
	local v = Variants.find(who, id)
	return v ~= nil and OutfitService.kos(player, who) >= (v.Need or 0)
end

local function wear(player)
	local character = player.Character
	local who = whoOf(player)
	if not character or not who then
		return
	end
	local id = decode(player, "OutfitChoice")[who]
	if id and not OutfitService.unlocked(player, who, id) then
		id = nil
	end
	if character:GetAttribute("OutfitVariant") ~= id then
		character:SetAttribute("OutfitVariant", id)
	end
end
OutfitService.wear = wear

function OutfitService.choose(player, id)
	local who = whoOf(player)
	if not who or typeof(id) ~= "string" or not OutfitService.unlocked(player, who, id) then
		return false
	end
	local choice = decode(player, "OutfitChoice")
	choice[who] = id ~= "Classic" and id or nil
	encode(player, "OutfitChoice", choice)
	wear(player)
	return true
end

function OutfitService.addKO(player, who)
	local kos = decode(player, "OutfitKOs")
	local before = tonumber(kos[who]) or 0
	kos[who] = before + 1
	encode(player, "OutfitKOs", kos)
	for _, v in ipairs(Variants.list(who)) do
		if (v.Need or 0) > before and (v.Need or 0) <= before + 1 then
			Net.get("WorldFX"):FireClient(player, "OutfitUnlocked", { Who = who, Id = v.Id, Name = v.Name })
		end
	end
end

local started = false
function OutfitService.init(service)
	if started then
		return
	end
	started = true
	S = service
	if S.Adapter and S.Adapter.on then
		S.Adapter.on("Hit", function(attacker, target)
			if typeof(attacker) ~= "Instance" or not attacker:IsA("Player") or typeof(target) ~= "Instance" then
				return
			end
			local hum = target:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health <= 0 and not target:GetAttribute("OutfitKOCounted") then
				target:SetAttribute("OutfitKOCounted", true)
				local who = whoOf(attacker)
				if who then
					OutfitService.addKO(attacker, who)
				end
			end
		end)
	end
	Net.get("Outfit").OnServerEvent:Connect(function(player, action, id)
		if action == "Choose" then
			OutfitService.choose(player, id)
		end
	end)
	task.spawn(function()
		while true do
			for _, player in ipairs(Players:GetPlayers()) do
				pcall(wear, player)
			end
			task.wait(1)
		end
	end)
end

return OutfitService
end

__modules["OutfitVariants"] = function()


local OutfitVariants = {}

OutfitVariants.Generic = {
	{ Id = "Classic", Name = "CLASSIC", Need = 0, Swatch = Color3.fromRGB(200, 190, 170) },
	{ Id = "Midnight", Name = "MIDNIGHT", Need = 5, Transform = "midnight", Swatch = Color3.fromRGB(40, 50, 90) },
	{ Id = "Gilded", Name = "GILDED", Need = 15, Transform = "gilded", Swatch = Color3.fromRGB(230, 190, 80) },
	{ Id = "Requiem", Name = "REQUIEM", Need = 30, Transform = "requiem", Swatch = Color3.fromRGB(150, 90, 210) },
}

local rgb = Color3.fromRGB
OutfitVariants.Special = {
	Johnny = { Id = "Jockey", Name = "JOCKEY SILKS", Need = 10, Swatch = rgb(220, 40, 50), Colors = {
		Suit = rgb(222, 44, 56), SuitShade = rgb(170, 28, 40), Cap = rgb(246, 246, 246), CapShade = rgb(210, 210, 214), Scarf = rgb(30, 60, 150), Star = rgb(250, 210, 60) } },
	Gyro = { Id = "Racing", Name = "RACING COLOURS", Need = 10, Swatch = rgb(40, 140, 80), Colors = {
		Hat = rgb(40, 130, 76), HatShade = rgb(26, 96, 54), Shirt = rgb(240, 236, 220), Pants = rgb(40, 50, 70), HatBand = rgb(230, 190, 70) } },
	Dio = { Id = "Part1", Name = "PHANTOM BLOOD", Need = 10, Swatch = rgb(40, 80, 130), Colors = {
		Jacket = rgb(40, 70, 120), JacketShade = rgb(26, 48, 90), JacketLight = rgb(70, 104, 160), Pants = rgb(230, 226, 214), Boot = rgb(40, 34, 30), BootDark = rgb(26, 22, 20), Belt = rgb(160, 30, 40), BeltDark = rgb(110, 20, 28) } },
	Jotaro = { Id = "Part4", Name = "WHITE COAT (PART 4)", Need = 10, Swatch = rgb(240, 240, 236), Colors = {
		Coat = rgb(240, 240, 236), CoatShade = rgb(206, 206, 204), CoatLight = rgb(252, 252, 250), Lining = rgb(60, 70, 120), Shirt = rgb(40, 40, 46) } },
	Giorno = { Id = "Pink", Name = "PINK SUIT", Need = 10, Swatch = rgb(230, 130, 170), Colors = {
		Suit = rgb(232, 140, 180), SuitShade = rgb(196, 104, 146), SuitDeep = rgb(160, 70, 116) } },
	Kira = { Id = "Kosaku", Name = "KOSAKU'S SUIT", Need = 10, Swatch = rgb(90, 90, 100), Colors = {
		Suit = rgb(86, 86, 96), SuitShade = rgb(64, 64, 74), SuitLight = rgb(116, 116, 128), Tie = rgb(40, 90, 150) } },
	Jolyne = { Id = "Prison", Name = "PRISON UNIFORM", Need = 10, Swatch = rgb(230, 150, 60), Colors = {
		Top = rgb(232, 146, 52), Pants = rgb(232, 146, 52), Grid = rgb(200, 116, 30) } },
	Diavolo = { Id = "Boss", Name = "THE BOSS", Need = 10, Swatch = rgb(30, 30, 36), Colors = {
		Mesh = rgb(30, 30, 36), Pants = rgb(46, 40, 50), PantsShade = rgb(32, 28, 36), Spot = rgb(200, 30, 40) } },
}

local SKIP = { "Skin", "Eye", "Lip", "Teeth", "Brow", "Mouth", "Scar", "Nose", "Lash", "Pupil", "Iris", "Face", "Blush", "Cheek", "Tattoo" }

local function skipped(key)
	for _, s in ipairs(SKIP) do
		if string.find(key, s, 1, true) then
			return true
		end
	end
	return false
end

function OutfitVariants.list(who)
	local out = {}
	for _, v in ipairs(OutfitVariants.Generic) do
		table.insert(out, v)
	end
	local special = OutfitVariants.Special[who]
	if special then
		table.insert(out, 3, special)
	end
	return out
end

function OutfitVariants.find(who, id)
	for _, v in ipairs(OutfitVariants.list(who)) do
		if v.Id == id then
			return v
		end
	end
	return nil
end

local function aroundHue(h, target)
	return (target + ((h * 7) % 1 - 0.5) * 0.05) % 1
end

function OutfitVariants.transform(kind, c)
	local h, s, v = c:ToHSV()
	local white = v > 0.78 and s < 0.25
	if kind == "midnight" then
		if white then
			return Color3.fromHSV(0.6, 0.12, 0.72) 
		end
		return Color3.fromHSV(aroundHue(h, 0.62), math.clamp(s * 0.5 + 0.35, 0, 1), math.clamp(v * 0.45 + 0.08, 0, 1))
	elseif kind == "gilded" then
		if white then
			return Color3.fromHSV(0.12, 0.12, 0.97) 
		end
		return Color3.fromHSV(aroundHue(h, 0.12), math.clamp(s * 0.5 + 0.4, 0, 1), math.clamp(v * 0.7 + 0.28, 0, 1))
	elseif kind == "requiem" then
		if white then
			return Color3.fromHSV(0.7, 0.05, 0.86) 
		end
		return Color3.fromHSV(aroundHue(h, 0.76), math.clamp(s * 0.6 + 0.3, 0, 1), math.clamp(v * 0.8 + 0.05, 0, 1))
	end
	return c
end

function OutfitVariants.push(C, who, character)
	local id = character and character:GetAttribute("OutfitVariant")
	local variant = id and OutfitVariants.find(who, id)
	if not variant or (not variant.Colors and not variant.Transform) then
		return function() end
	end
	local saved = {}
	for k, v in pairs(C) do
		if typeof(v) == "Color3" and not skipped(k) then
			local to = variant.Colors and variant.Colors[k] or (variant.Transform and OutfitVariants.transform(variant.Transform, v))
			if to then
				saved[k] = v
				C[k] = to
			end
		end
	end
	return function()
		for k, v in pairs(saved) do
			C[k] = v
		end
	end
end

return OutfitVariants
end

__modules["ProjectileService"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local FX = Net.get("SpinFX")

local ProjectileService = {}
ProjectileService.MaxActivePerPlayer = 4

local active = {}
local countByPlayer = {}
local nextId = 0

local function characterFromPart(part)
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return nil
end

local function finish(p, position, normal, hitCharacter)
	if not active[p.Id] then
		return
	end
	active[p.Id] = nil
	if p.Owner then
		countByPlayer[p.Owner] = math.max(0, (countByPlayer[p.Owner] or 1) - 1)
	end
	p.HitWall = hitCharacter == nil and normal ~= nil
	if hitCharacter and p.OnHit then
		local ok, err = pcall(p.OnHit, hitCharacter, position, p)
		if not ok then
			warn("[ProjectileService] OnHit error:", err)
		end
	end
	if p.OnEnd then
		local ok, err = pcall(p.OnEnd, position, normal or Vector3.new(0, 1, 0), hitCharacter, p)
		if not ok then
			warn("[ProjectileService] OnEnd error:", err)
		end
	end
	FX:FireAllClients("ProjectileEnd", {
		Id = p.Id,
		Kind = p.Kind,
		Position = position,
		Normal = normal or Vector3.new(0, 1, 0),
		HitCharacter = hitCharacter ~= nil,
		OwnerId = p.OwnerId,
		Visual = p.Visual,
	})
end

local function ignore(p, instance)
	local list = p.Params.FilterDescendantsInstances
	table.insert(list, instance)
	p.Params.FilterDescendantsInstances = list
end

local function overlapAtStart(p)
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = p.Params.FilterDescendantsInstances
	for _, part in ipairs(workspace:GetPartBoundsInRadius(p.Position, p.Radius, overlap)) do
		local character = characterFromPart(part)
		if character and Adapter.canBeHit(p.Owner, character) then
			return character, part.Position
		end
	end
	return nil
end

ProjectileService.OwnFreezeAfter = 5
local zones = {} 

local function flightOf(p)
	return p.Traveled / math.max(p.Speed, 1e-3)
end

local function inZone(p)
	for token, z in pairs(zones) do
		if (p.Position - z.Center).Magnitude <= z.Radius and (p.Owner ~= z.Owner or p.Traveled >= ProjectileService.OwnFreezeAfter) then
			return token
		end
	end
	return nil
end

local function freeze(list, token)
	local ids, flights, spawned = {}, {}, {}
	for _, p in ipairs(list) do
		p.FrozenBy = token
		table.insert(ids, p.Id)
		table.insert(flights, flightOf(p))
		table.insert(spawned, p.SpawnedAt)
	end
	if #ids > 0 then
		FX:FireAllClients("ProjectileFreeze", { Ids = ids, Flights = flights, Spawned = spawned })
	end
end

function ProjectileService.stopTime(token, center, radius, owner)
	zones[token] = { Center = center, Radius = radius, Owner = owner }
	local list = {}
	for _, p in pairs(active) do
		if not p.FrozenBy and inZone(p) == token then
			table.insert(list, p)
		end
	end
	freeze(list, token)
end

function ProjectileService.resumeTime(token)
	zones[token] = nil
	local ids, flights, spawned = {}, {}, {}
	for _, p in pairs(active) do
		if p.FrozenBy == token then
			p.FrozenBy = nil
			table.insert(ids, p.Id)
			table.insert(flights, flightOf(p))
			table.insert(spawned, p.SpawnedAt)
		end
	end
	if #ids > 0 then
		FX:FireAllClients("ProjectileResume", { Ids = ids, Flights = flights, Spawned = spawned })
	end
end

function ProjectileService.isTimeStopped(position)
	for _, z in pairs(zones) do
		if (position - z.Center).Magnitude <= z.Radius then
			return true
		end
	end
	return false
end

function ProjectileService.activeCount(player)
	return countByPlayer[player] or 0
end

function ProjectileService.fire(owner, spec)
	if owner and ProjectileService.activeCount(owner) >= ProjectileService.MaxActivePerPlayer then
		return nil
	end
	nextId = nextId + 1

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	local filter = {}
	if owner and owner.Character then
		table.insert(filter, owner.Character)
	end
	params.FilterDescendantsInstances = filter

	local p = {
		Id = nextId,
		Owner = owner,
		OwnerId = owner and owner.UserId or 0,
		Kind = spec.Kind or "Projectile",
		Position = spec.Origin,
		Direction = spec.Direction.Unit,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Traveled = 0,
		Params = params,
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd, 
		Visual = spec.Visual or {},
		SpawnedAt = workspace:GetServerTimeNow(),
	}
	active[p.Id] = p
	if owner then
		countByPlayer[owner] = (countByPlayer[owner] or 0) + 1
	end

	FX:FireAllClients("ProjectileSpawn", {
		Id = p.Id,
		Kind = p.Kind,
		Origin = p.Position,
		Direction = p.Direction,
		Speed = p.Speed,
		Range = p.Range,
		OwnerId = owner and owner.UserId or 0,
		ServerTime = p.SpawnedAt,
		Visual = p.Visual,
	})

	local character, position = overlapAtStart(p)
	if character then
		finish(p, position, nil, character)
	end
	return p.Id
end

RunService.Heartbeat:Connect(function(dt)
	for _, p in pairs(active) do
		if p.FrozenBy then
			continue 
		end
		local step = math.min(p.Speed * dt, p.Range - p.Traveled)
		if step <= 0.01 then
			finish(p, p.Position, nil, nil)
		else
			local result = workspace:Spherecast(p.Position, p.Radius, p.Direction * step, p.Params)
			if result then
				local character = characterFromPart(result.Instance)
				if character then
					if Adapter.canBeHit(p.Owner, character) then
						finish(p, result.Position, result.Normal, character)
					else
						ignore(p, character) 
					end
				else
					finish(p, result.Position, result.Normal, nil) 
				end
			else
				p.Position = p.Position + p.Direction * step
				p.Traveled = p.Traveled + step
				if next(zones) then
					local token = inZone(p)
					if token then
						freeze({ p }, token)
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	countByPlayer[player] = nil
	for _, p in pairs(active) do
		if p.Owner == player then
			p.Owner = nil
			p.OnHit = nil
			p.OnEnd = nil
			finish(p, p.Position, nil, nil)
		end
	end
end)

return ProjectileService
end

__modules["QuestService"] = function()


local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local QuestService = {}
local cfg = TuskConfig.Quests or {}
local Remote
local npc

local DEFAULT = {
	{ Id = "Welcome", Name = "A GENTLEMAN'S WELCOME", Type = "Damage", Goal = 250, Reward = 150, Text = "Deal 250 damage", Line = "Name's Speedwagon! Show me you can handle yourself out here." },
}
local function quests()
	return (cfg.Speedwagon and cfg.Speedwagon.List) or DEFAULT
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

local function load(player)
	local raw = player:GetAttribute("SpeedwagonQuest")
	if typeof(raw) == "string" and raw ~= "" then
		local ok, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if ok and typeof(data) == "table" then
			return { I = math.max(1, math.floor(tonumber(data.I) or 1)), P = math.max(0, tonumber(data.P) or 0), A = data.A == true }
		end
	end
	return { I = 1, P = 0, A = false }
end

local function save(player, st)
	player:SetAttribute("SpeedwagonQuest", HttpService:JSONEncode({ I = st.I, P = st.P, A = st.A }))
end

local function stateFor(player)
	local st = load(player)
	local list = quests()
	local q = list[st.I]
	return {
		Index = st.I, Total = #list, Accepted = st.A, Progress = st.P,
		Quest = q and { Id = q.Id, Name = q.Name, Text = q.Text, Goal = q.Goal, Reward = q.Reward, Line = q.Line, Done = q.DoneLine } or nil,
		Ready = q ~= nil and st.A and st.P >= q.Goal,
		Finished = q == nil,
	}
end
QuestService.stateFor = stateFor

local function sync(player, kind)
	send(player, kind or "State", stateFor(player))
end

function QuestService.progress(player, kind, amount)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or type(amount) ~= "number" or amount <= 0 then
		return
	end
	local st = load(player)
	local q = quests()[st.I]
	if not q or not st.A or q.Type ~= kind or st.P >= q.Goal then
		return
	end
	st.P = math.min(q.Goal, st.P + amount)
	save(player, st)
	if st.P >= q.Goal then
		sync(player, "Ready")
	else
		sync(player, "Progress")
	end
end

local function accept(player)
	local st = load(player)
	if not quests()[st.I] or st.A then
		return
	end
	st.A = true
	st.P = 0
	save(player, st)
	sync(player, "Accepted")
end

local function turnIn(player)
	local st = load(player)
	local q = quests()[st.I]
	if not q or not st.A or st.P < q.Goal then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local at = npc and npc:FindFirstChild("HumanoidRootPart")
	if root and at and (root.Position - at.Position).Magnitude > (cfg.TurnInRange or 18) then
		send(player, "TooFar", {})
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local cash = ls and ls:FindFirstChild("Cash")
	if cash then
		cash.Value = cash.Value + (q.Reward or 0)
	end
	st.I = st.I + 1
	st.P = 0
	st.A = false
	save(player, st)
	send(player, "TurnedIn", { Name = q.Name, Reward = q.Reward or 0, Line = q.DoneLine })
	sync(player)
end

local C = {
	Skin = Color3.fromRGB(232, 190, 150),
	Hat = Color3.fromRGB(70, 56, 46),
	HatBand = Color3.fromRGB(36, 30, 26),
	Blade = Color3.fromRGB(200, 204, 214),
	Hair = Color3.fromRGB(196, 150, 90),
	Scar = Color3.fromRGB(170, 90, 80),
	Vest = Color3.fromRGB(90, 64, 44),
	Shirt = Color3.fromRGB(226, 222, 206),
	Stripe = Color3.fromRGB(120, 110, 150),
	Scarf = Color3.fromRGB(244, 242, 236),
	Pants = Color3.fromRGB(56, 50, 46),
	Boot = Color3.fromRGB(40, 32, 26),
}

local function dress(model)
	local function add(partName, name, size, offset, color, material, shape)
		local base = model:FindFirstChild(partName)
		if not base then
			return nil
		end
		local p = Instance.new("Part")
		p.Name = "SW" .. name
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		if shape then
			p.Shape = shape
		end
		p.CFrame = base.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = base
		w.Part1 = p
		w.Parent = p
		p.Parent = model
		return p
	end
	for _, acc in ipairs(model:GetChildren()) do
		if acc:IsA("Accessory") then
			acc:Destroy()
		end
	end
	add("Head", "HatCrown", Vector3.new(1.05, 0.62, 1.05), CFrame.new(0, 0.82, 0), C.Hat, Enum.Material.Fabric, Enum.PartType.Ball)
	add("Head", "HatBrim", Vector3.new(1.75, 0.1, 1.75), CFrame.new(0, 0.56, 0), C.Hat, Enum.Material.Fabric)
	add("Head", "HatBand", Vector3.new(1.08, 0.14, 1.08), CFrame.new(0, 0.66, 0), C.HatBand, Enum.Material.Fabric)
	add("Head", "HatBlade", Vector3.new(1.8, 0.03, 0.12), CFrame.new(0, 0.6, -0.84), C.Blade, Enum.Material.Metal)
	add("Head", "Hair", Vector3.new(1.24, 0.5, 0.4), CFrame.new(0, 0.2, 0.5), C.Hair, Enum.Material.Fabric)
	add("Head", "Scar", Vector3.new(0.06, 0.7, 0.04), CFrame.new(-0.18, 0.05, -0.61) * CFrame.Angles(0, 0, 0.6), C.Scar)
	add("UpperTorso", "Shirt", Vector3.new(2.04, 1.62, 1.04), CFrame.new(), C.Shirt)
	for k = -2, 2 do
		add("UpperTorso", "Stripe", Vector3.new(0.08, 1.6, 1.06), CFrame.new(k * 0.3, 0, 0), C.Stripe)
	end
	add("UpperTorso", "VestL", Vector3.new(0.7, 1.64, 1.08), CFrame.new(-0.68, 0, 0), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "VestR", Vector3.new(0.7, 1.64, 1.08), CFrame.new(0.68, 0, 0), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "VestBack", Vector3.new(2.06, 1.64, 0.2), CFrame.new(0, 0, 0.45), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "Scarf", Vector3.new(1.3, 0.34, 1.2), CFrame.new(0, 0.78, 0), C.Scarf, Enum.Material.Fabric)
	add("UpperTorso", "ScarfTail", Vector3.new(0.34, 0.8, 0.08), CFrame.new(0.3, 0.3, -0.56), C.Scarf, Enum.Material.Fabric)
	for _, n in ipairs({ "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = model:FindFirstChild(n)
		if leg then
			add(n, "Pants" .. n, leg.Size + Vector3.new(0.05, 0.02, 0.05), CFrame.new(), C.Pants, Enum.Material.Fabric)
		end
	end
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = model:FindFirstChild(n)
		if foot then
			add(n, "Boot" .. n, foot.Size + Vector3.new(0.08, 0.14, 0.12), CFrame.new(0, 0.05, -0.03), C.Boot, Enum.Material.Leather)
		end
	end
	for _, side in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" }) do
		local arm = model:FindFirstChild(side)
		if arm then
			add(side, "Sleeve" .. side, arm.Size + Vector3.new(0.05, 0.02, 0.05), CFrame.new(), C.Shirt, Enum.Material.Fabric)
		end
	end
end
QuestService.dress = dress

local function standSpot()
	local board = workspace:FindFirstChild("BountyBoard", true)
	if board and board:IsA("Model") then
		local cf = board:GetPivot()
		return cf * CFrame.new(-9, 0, -4) * CFrame.Angles(0, math.rad(20), 0)
	end
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		return spawn.CFrame * CFrame.new(10, 2, 0)
	end
	return CFrame.new(cfg.FallbackPosition or Vector3.new(12, 3, 12))
end

local turnToken = 0
local function turnTo(model, cf, seconds)
	turnToken = turnToken + 1
	local token = turnToken
	local from = model:GetPivot()
	task.spawn(function()
		local t0 = os.clock()
		while token == turnToken and model.Parent do
			local a = math.clamp((os.clock() - t0) / seconds, 0, 1)
			local e = a * a * (3 - 2 * a)
			model:PivotTo(from:Lerp(cf, e))
			if a >= 1 then
				break
			end
			task.wait()
		end
	end)
	return token
end

local function faceTowards(model, position)
	local from = model:GetPivot()
	local flat = Vector3.new(position.X, from.Position.Y, position.Z)
	if (flat - from.Position).Magnitude < 0.1 then
		return nil
	end
	return turnTo(model, CFrame.lookAt(from.Position, flat), 0.3)
end
QuestService.faceTowards = faceTowards

local function spawnSpeedwagon()
	if npc and npc.Parent then
		return npc
	end
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = C.Skin, C.Skin, C.Skin
	desc.TorsoColor, desc.LeftLegColor, desc.RightLegColor = C.Shirt, C.Pants, C.Pants
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[QuestService] couldn't make Speedwagon: " .. tostring(model))
		return nil
	end
	model.Name = "Speedwagon"
	local hum = model:FindFirstChildOfClass("Humanoid")
	hum.DisplayName = "ROBERT E. O. SPEEDWAGON"
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	hum.NameDisplayDistance = 60
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.WalkSpeed = 0
	model:SetAttribute("NPC", true)
	model:SetAttribute("IFrames", true) 
	model:SetAttribute("NoBounty", true)
	model:SetAttribute("QuestGiver", "Speedwagon")
	local root = model:FindFirstChild("HumanoidRootPart")
	local spot = standSpot()
	model:PivotTo(spot + Vector3.new(0, 3, 0))
	if root then
		root.Anchored = true
	end
	dress(model)
	local home 
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, workspace:FindFirstChild("BountyBoard", true) }
	local hit = workspace:Raycast(spot.Position + Vector3.new(0, 8, 0), Vector3.new(0, -80, 0), params)
	if hit then
		local box, size = model:GetBoundingBox()
		local bottom = box.Position.Y - size.Y / 2
		model:PivotTo(model:GetPivot() + Vector3.new(0, hit.Position.Y - bottom, 0))
	end
	home = model:GetPivot()
	local head = model:FindFirstChild("Head")
	if head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "QuestMarker"
		bb.Size = UDim2.fromOffset(60, 60)
		bb.StudsOffset = Vector3.new(0, 3.4, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 140
		local t = Instance.new("TextLabel")
		t.Name = "Mark"
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.Text = "!"
		t.TextColor3 = Color3.fromRGB(255, 205, 90)
		t.TextStrokeTransparency = 0
		t.Parent = bb
		bb.Parent = head
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "TalkPrompt"
		prompt.ActionText = "Talk"
		prompt.ObjectText = "Speedwagon"
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = root or head
		prompt.Triggered:Connect(function(player)
			local char = player.Character
			local theirs = char and char:FindFirstChild("HumanoidRootPart")
			if theirs then
				local token = faceTowards(model, theirs.Position)
				if token then
					task.delay(cfg.FaceBackAfter or 10, function()
						if token == turnToken and model.Parent then
							turnTo(model, home, 0.6)
						end
					end)
				end
			end
			sync(player, "Open")
		end)
	end
	model.Parent = workspace
	CollectionService:AddTag(model, "QuestGiver")
	npc = model
	return model
end
QuestService.spawnSpeedwagon = spawnSpeedwagon

local started = false
function QuestService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	Remote = Net.get("Quest")
	Remote.OnServerEvent:Connect(function(player, action)
		if action == "Accept" then
			accept(player)
		elseif action == "TurnIn" then
			turnIn(player)
		elseif action == "Refresh" then
			sync(player)
		end
	end)
	task.delay(cfg.SpawnDelay or 4, function()
		spawnSpeedwagon()
	end)
	local function onPlayer(player)
		task.delay(4, function()
			if player.Parent then
				sync(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
end

return QuestService
end

__modules["RaceMap"] = function()


local RaceMap = {}

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local cfg = (TuskConfig.Race and TuskConfig.Race.Map) or {}
local ORIGIN = cfg.Origin or Vector3.new(6000, 0, 0)
local rng = Random.new(cfg.Seed or 1907)

RaceMap.ready = false
RaceMap.building = false
local folder
local made = 0

local STAGES = {
	{ Theme = "Beach", Path = { { 0, 0 }, { 500, 20 }, { 1000, 90 } } },
	{ Theme = "Desert", Path = { { 1000, 90 }, { 1450, 300 }, { 1800, 700 }, { 2300, 820 }, { 2700, 620 } } },
	{ Theme = "Rockies", Path = { { 2700, 620 }, { 3100, 820 }, { 3300, 1200 }, { 3200, 1600 }, { 3420, 2000 } } },
	{ Theme = "Plains", Path = { { 3420, 2000 }, { 3020, 2300 }, { 2420, 2360 }, { 1900, 2200 } } },
	{ Theme = "River", Path = { { 1900, 2200 }, { 1500, 2020 }, { 1100, 2120 }, { 720, 2300 } } },
	{ Theme = "Lake", Path = { { 720, 2300 }, { 420, 2620 }, { 520, 3000 }, { 1000, 3220 } } },
	{ Theme = "Town", Path = { { 1000, 3220 }, { 1500, 3260 }, { 2000, 3120 } } },
	{ Theme = "Forest", Path = { { 2000, 3120 }, { 2500, 3320 }, { 3000, 3220 }, { 3420, 3420 } } },
	{ Theme = "City", Path = { { 3420, 3420 }, { 3820, 3320 }, { 4120, 3020 }, { 4220, 2620 } } },
}
local GATE_EVERY = cfg.GateEvery or 260
local ROAD_WIDTH = 24
local BAND_WIDTH = 340

local GROUND = {
	Beach = { Color3.fromRGB(236, 214, 160), Enum.Material.Sand },
	Desert = { Color3.fromRGB(214, 160, 104), Enum.Material.Sand },
	Rockies = { Color3.fromRGB(118, 128, 104), Enum.Material.Slate },
	Plains = { Color3.fromRGB(116, 164, 72), Enum.Material.Grass },
	River = { Color3.fromRGB(100, 150, 70), Enum.Material.Grass },
	Lake = { Color3.fromRGB(150, 170, 110), Enum.Material.Grass },
	Town = { Color3.fromRGB(150, 140, 128), Enum.Material.Cobblestone },
	Forest = { Color3.fromRGB(84, 116, 58), Enum.Material.Grass },
	City = { Color3.fromRGB(96, 96, 102), Enum.Material.Concrete },
}
local ROAD = Color3.fromRGB(150, 116, 80)
local WOOD = Color3.fromRGB(112, 74, 44)
local WOOD_DARK = Color3.fromRGB(78, 50, 30)
local WATER = Color3.fromRGB(58, 132, 196)

local segments = {} 
local water = {} 

local function v2(p)
	return Vector2.new(p[1], p[2])
end

local function world(x, y, z)
	return ORIGIN + Vector3.new(x, y, z)
end

local function pause()
	made = made + 1
	if made % 150 == 0 then
		task.wait()
	end
end

local function part(parent, size, cf, color, material, props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = true
	if props then
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	p.Parent = parent
	pause()
	return p
end

local function deco(parent, size, cf, color, material, props)
	local p = part(parent, size, cf, color, material, props)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false 
	return p
end

local function model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent or folder
	return m
end

local function distToRoute(x, z)
	local p = Vector2.new(x, z)
	local best = math.huge
	for _, s in ipairs(segments) do
		local ab = s.B - s.A
		local t = math.clamp((p - s.A):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
		best = math.min(best, (s.A + ab * t - p).Magnitude)
	end
	return best
end
RaceMap.distToRoute = distToRoute

local function nearestStage(x, z)
	local p = Vector2.new(x, z)
	local best, stage = math.huge, 1
	for _, s in ipairs(segments) do
		local ab = s.B - s.A
		local t = math.clamp((p - s.A):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
		local d = (s.A + ab * t - p).Magnitude
		if d < best then
			best, stage = d, s.Stage
		end
	end
	return stage
end

local function besideStage(stage, near, far, clear)
	local path = STAGES[stage].Path
	for _ = 1, 30 do
		local i = rng:NextInteger(1, #path - 1)
		local a, b = v2(path[i]), v2(path[i + 1])
		local along = a:Lerp(b, rng:NextNumber())
		local dir = (b - a).Unit
		local side = Vector2.new(-dir.Y, dir.X) * (rng:NextNumber() < 0.5 and -1 or 1)
		local p = along + side * rng:NextNumber(near, far)
		if distToRoute(p.X, p.Y) >= (clear or near) then
			return p
		end
	end
	return nil
end

local function buildGround()
	local f = model("Ground")
	for si, st in ipairs(STAGES) do
		local g = GROUND[st.Theme]
		for i = 1, #st.Path - 1 do
			local a, b = v2(st.Path[i]), v2(st.Path[i + 1])
			local mid = (a + b) / 2
			local len = (b - a).Magnitude
			local cf = CFrame.lookAt(world(mid.X, -1, mid.Y), world(b.X, -1, b.Y))
			local roadCf = CFrame.lookAt(world(mid.X, 0.1, mid.Y), world(b.X, 0.1, b.Y))
			part(f, Vector3.new(ROAD_WIDTH, 0.2, len + 2), roadCf, ROAD, Enum.Material.Ground)
			for _, side in ipairs({ -1, 1 }) do
				deco(f, Vector3.new(2.4, 0.22, len + 2), roadCf * CFrame.new(side * (ROAD_WIDTH / 2 - 1.2), 0.01, 0), ROAD:Lerp(g[1], 0.5), Enum.Material.Ground)
				deco(f, Vector3.new(1.2, 0.22, len), roadCf * CFrame.new(side * 3.5, 0.015, 0), ROAD:Lerp(Color3.new(0, 0, 0), 0.18), Enum.Material.Ground)
			end
			local bend = part(f, Vector3.new(0.2, ROAD_WIDTH, ROAD_WIDTH), CFrame.new(world(b.X, 0.1, b.Y)) * CFrame.Angles(0, 0, math.pi / 2), ROAD, Enum.Material.Ground)
			bend.Shape = Enum.PartType.Cylinder
			table.insert(segments, { A = a, B = b, Stage = si })
		end
	end
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, s in ipairs(segments) do
		for _, p in ipairs({ s.A, s.B }) do
			minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
			minZ, maxZ = math.min(minZ, p.Y), math.max(maxZ, p.Y)
		end
	end
	local pad = 420
	minX, maxX, minZ, maxZ = minX - pad, maxX + pad, minZ - pad, maxZ + pad
	local tile = 250
	for x = minX, maxX - 1, tile do
		for z = minZ, maxZ - 1, tile do
			local w, d = math.min(tile, maxX - x), math.min(tile, maxZ - z)
			local cx, cz = x + w / 2, z + d / 2
			local stage = nearestStage(cx, cz)
			local g = GROUND[STAGES[stage].Theme]
			local shade = rng:NextNumber(-0.02, 0.02)
			local color = shade >= 0 and g[1]:Lerp(Color3.new(1, 1, 1), shade) or g[1]:Lerp(Color3.new(0, 0, 0), -shade)
			part(f, Vector3.new(w + 0.05, 2, d + 0.05), CFrame.new(world(cx, -1, cz)), color, g[2])
		end
	end
	local walls = model("Walls")
	local cx, cz = (minX + maxX) / 2, (minZ + maxZ) / 2
	local W, D = maxX - minX, maxZ - minZ
	for _, w in ipairs({
		{ Vector3.new(W, 300, 4), Vector3.new(cx, 150, minZ) },
		{ Vector3.new(W, 300, 4), Vector3.new(cx, 150, maxZ) },
		{ Vector3.new(4, 300, D), Vector3.new(minX, 150, cz) },
		{ Vector3.new(4, 300, D), Vector3.new(maxX, 150, cz) },
	}) do
		part(walls, w[1], CFrame.new(world(w[2].X, w[2].Y, w[2].Z)), Color3.new(1, 1, 1), nil, { Transparency = 1 })
	end
	RaceMap.Bounds = { MinX = minX, MaxX = maxX, MinZ = minZ, MaxZ = maxZ }
end

local function palm(p)
	local m = model("Palm")
	local lean = rng:NextNumber(-0.25, 0.25)
	local h = 0
	for k = 0, 5 do
		deco(m, Vector3.new(1.6 - k * 0.1, 3.2, 1.6 - k * 0.1), CFrame.new(world(p.X + lean * h, h + 1.6, p.Y)) * CFrame.Angles(0, 0, -lean * 0.6), Color3.fromRGB(140, 104, 64), Enum.Material.Wood)
		h = h + 3
	end
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		deco(m, Vector3.new(1, 0.4, 8), CFrame.new(world(p.X + lean * h, h + 0.6, p.Y)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -3.6) * CFrame.Angles(-0.35, 0, 0), Color3.fromRGB(70, 150, 60), Enum.Material.Grass)
	end
end

local function cactus(p)
	local m = model("Cactus")
	local h = rng:NextNumber(6, 11)
	local green = Color3.fromRGB(70, 130, 70)
	deco(m, Vector3.new(1.6, h, 1.6), CFrame.new(world(p.X, h / 2, p.Y)), green, Enum.Material.Grass)
	for _, side in ipairs({ -1, 1 }) do
		if rng:NextNumber() < 0.7 then
			local y = rng:NextNumber(h * 0.35, h * 0.6)
			deco(m, Vector3.new(2, 1, 1), CFrame.new(world(p.X + side * 1.5, y, p.Y)), green, Enum.Material.Grass)
			deco(m, Vector3.new(1, 3.5, 1), CFrame.new(world(p.X + side * 2.2, y + 1.6, p.Y)), green, Enum.Material.Grass)
		end
	end
end

local function rock(p, size, color)
	local s = size or rng:NextNumber(4, 12)
	local r = part(model("Rock"), Vector3.new(s, s * rng:NextNumber(0.5, 0.9), s * rng:NextNumber(0.7, 1.2)), CFrame.new(world(p.X, s * 0.3, p.Y)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6.28), rng:NextNumber(-0.3, 0.3)), color or Color3.fromRGB(140, 120, 100), Enum.Material.Slate)
	return r
end

local function mesa(p)
	local m = model("Mesa")
	local r = rng:NextNumber(40, 80)
	local y = 0
	local colors = { Color3.fromRGB(176, 96, 60), Color3.fromRGB(196, 124, 80), Color3.fromRGB(160, 84, 52), Color3.fromRGB(206, 150, 100) }
	for l = 1, 4 do
		local h = rng:NextNumber(10, 18)
		local rr = r * (1 - (l - 1) * 0.1)
		local c = part(m, Vector3.new(h, rr * 2, rr * 2), CFrame.new(world(p.X, y + h / 2, p.Y)) * CFrame.Angles(0, 0, math.pi / 2), colors[l], Enum.Material.Sandstone)
		c.Shape = Enum.PartType.Cylinder
		y = y + h
	end
end

local function mountain(p)
	local terrain = workspace.Terrain
	local r = rng:NextNumber(90, 170)
	terrain:FillBall(world(p.X, -r * 0.35, p.Y), r, Enum.Material.Rock)
	terrain:FillBall(world(p.X, r * 0.45, p.Y), r * 0.38, Enum.Material.Snow)
	pause()
end

local function pine(p)
	local m = model("Pine")
	local h = rng:NextNumber(14, 24)
	deco(m, Vector3.new(1.4, h * 0.4, 1.4), CFrame.new(world(p.X, h * 0.2, p.Y)), Color3.fromRGB(90, 60, 36), Enum.Material.Wood)
	for k = 0, 2 do
		local w = (3 - k) * h * 0.12
		deco(m, Vector3.new(w, h * 0.26, w), CFrame.new(world(p.X, h * (0.38 + k * 0.2), p.Y)) * CFrame.Angles(0, k * 0.6, 0), Color3.fromRGB(40, 90 + k * 10, 50), Enum.Material.Grass)
	end
end

local function leafTree(p)
	local m = model("Tree")
	local h = rng:NextNumber(12, 20)
	deco(m, Vector3.new(1.6, h * 0.55, 1.6), CFrame.new(world(p.X, h * 0.27, p.Y)), Color3.fromRGB(96, 66, 40), Enum.Material.Wood)
	local leaf = Color3.fromRGB(rng:NextInteger(50, 80), rng:NextInteger(110, 150), rng:NextInteger(40, 70))
	local b = deco(m, Vector3.new(h * 0.6, h * 0.6, h * 0.6), CFrame.new(world(p.X, h * 0.7, p.Y)), leaf, Enum.Material.Grass)
	b.Shape = Enum.PartType.Ball
end

local function house(p, color, roof, w, d, h, facing)
	local m = model("House")
	w, d, h = w or 20, d or 16, h or 12
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, facing or rng:NextNumber(0, 6.28), 0)
	part(m, Vector3.new(w, h, d), cf * CFrame.new(0, h / 2, 0), color, Enum.Material.Brick)
	for _, side in ipairs({ -1, 1 }) do
		local r = part(m, Vector3.new(w + 2, 1, d * 0.62), cf * CFrame.new(0, h + d * 0.2, side * d * 0.25) * CFrame.Angles(side * 0.7, 0, 0), roof, Enum.Material.WoodPlanks)
		r.CanCollide = false
	end
	deco(m, Vector3.new(4, 7, 0.4), cf * CFrame.new(0, 3.5, -d / 2 - 0.2), WOOD_DARK, Enum.Material.Wood)
	for _, x in ipairs({ -w * 0.3, w * 0.3 }) do
		deco(m, Vector3.new(3, 3, 0.4), cf * CFrame.new(x, h * 0.6, -d / 2 - 0.2), Color3.fromRGB(230, 220, 160), Enum.Material.Glass)
	end
end

local function windmill(p)
	local m = model("Windmill")
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	for _, s in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		deco(m, Vector3.new(0.6, 30, 0.6), cf * CFrame.new(s[1] * 2.5, 15, s[2] * 2.5) * CFrame.Angles(s[2] * 0.08, 0, -s[1] * 0.08), Color3.fromRGB(150, 150, 156), Enum.Material.Metal)
	end
	local hub = cf * CFrame.new(0, 30, -1.5)
	for k = 0, 5 do
		deco(m, Vector3.new(1, 9, 0.2), hub * CFrame.Angles(0, 0, k / 6 * math.pi * 2) * CFrame.new(0, 4.5, 0), Color3.fromRGB(230, 230, 226), Enum.Material.Metal)
	end
	deco(m, Vector3.new(1.6, 1.6, 6), hub * CFrame.new(0, 0, 3), Color3.fromRGB(120, 40, 36), Enum.Material.Metal)
end

local function wheat(p)
	local w, d = rng:NextNumber(50, 90), rng:NextNumber(40, 70)
	local cf = CFrame.new(world(p.X, 0.6, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	deco(model("Wheat"), Vector3.new(w, 1.2, d), cf, Color3.fromRGB(224, 190, 90), Enum.Material.Grass)
end

local function lampPost(p)
	local m = model("Lamp")
	deco(m, Vector3.new(0.5, 10, 0.5), CFrame.new(world(p.X, 5, p.Y)), Color3.fromRGB(40, 40, 46), Enum.Material.Metal)
	local lamp = deco(m, Vector3.new(1.4, 1.6, 1.4), CFrame.new(world(p.X, 10.6, p.Y)), Color3.fromRGB(255, 230, 160), Enum.Material.Neon)
	return lamp
end

local function skyscraper(p, h)
	local m = model("Skyscraper")
	local w, d = rng:NextNumber(26, 46), rng:NextNumber(26, 46)
	h = h or rng:NextNumber(60, 200)
	local tone = rng:NextInteger(110, 190)
	local cf = CFrame.new(world(p.X, 0, p.Y))
	part(m, Vector3.new(w, h, d), cf * CFrame.new(0, h / 2, 0), Color3.fromRGB(tone, tone, tone + 8), Enum.Material.Concrete)
	for y = 8, h - 6, 14 do
		deco(m, Vector3.new(w + 0.4, 4, d + 0.4), cf * CFrame.new(0, y, 0), Color3.fromRGB(60, 90, 130), Enum.Material.Glass, { Transparency = 0.15 })
	end
	if rng:NextNumber() < 0.4 then
		deco(m, Vector3.new(1, 24, 1), cf * CFrame.new(0, h + 12, 0), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
	end
end

local function sign(at, facing, text, color)
	local m = model("Sign")
	local cf = CFrame.lookAt(world(at.X, 0, at.Y), world(at.X + facing.X, 0, at.Y + facing.Y))
	for _, x in ipairs({ -5, 5 }) do
		deco(m, Vector3.new(0.8, 12, 0.8), cf * CFrame.new(x, 6, 0), WOOD_DARK, Enum.Material.Wood)
	end
	local board = deco(m, Vector3.new(14, 4.5, 0.6), cf * CFrame.new(0, 10, 0), WOOD, Enum.Material.WoodPlanks)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.Bangers
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color or Color3.fromRGB(255, 220, 120)
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
	gui.Parent = board
	local back = gui:Clone()
	back.Face = Enum.NormalId.Front
	back.Parent = board
end

local function grandstand(at, facing)
	local m = model("Grandstand")
	local cf = CFrame.lookAt(world(at.X, 0, at.Y), world(at.X + facing.X, 0, at.Y + facing.Y))
	for row = 0, 3 do
		part(m, Vector3.new(60, 1.2, 4), cf * CFrame.new(0, 1 + row * 1.6, row * 4), WOOD, Enum.Material.WoodPlanks)
		for k = -6, 6 do
			if rng:NextNumber() < 0.75 then
				local c = Color3.fromHSV(rng:NextNumber(), 0.5, 0.85)
				deco(m, Vector3.new(1.6, 2, 1), cf * CFrame.new(k * 4.3, 2.6 + row * 1.6, row * 4), c)
				deco(m, Vector3.new(1, 1, 1), cf * CFrame.new(k * 4.3, 4.1 + row * 1.6, row * 4), Color3.fromRGB(230, 190, 150))
			end
		end
	end
	deco(m, Vector3.new(62, 0.6, 18), cf * CFrame.new(0, 10, 6) * CFrame.Angles(-0.1, 0, 0), Color3.fromRGB(190, 40, 36), Enum.Material.Fabric)
end

local function waterBox(cfRel, size)
	local cf = CFrame.new(ORIGIN) * cfRel
	part(folder, size, cf, WATER, Enum.Material.Glass, { Transparency = 0.15, Reflectance = 0.2, CanCollide = false, CanQuery = false })
	table.insert(water, { CF = cfRel, Size = size })
end


local HILL = {
	Beach = Enum.Material.Sand, Desert = Enum.Material.Sandstone, Rockies = Enum.Material.Rock, Plains = Enum.Material.Grass,
	River = Enum.Material.Grass, Lake = Enum.Material.Grass, Town = Enum.Material.Grass, Forest = Enum.Material.LeafyGrass, City = Enum.Material.Grass,
}

local function hill(p, theme)
	local r = rng:NextNumber(45, 95)
	workspace.Terrain:FillBall(world(p.X, -r * 0.78, p.Y), r, HILL[theme] or Enum.Material.Grass)
	pause()
end

local function buildBackdrop()
	local b = RaceMap.Bounds
	local terrain = workspace.Terrain
	local function ring(x, z)
		local stage = nearestStage(math.clamp(x, b.MinX + 420, b.MaxX - 420), math.clamp(z, b.MinZ + 420, b.MaxZ - 420))
		local theme = STAGES[stage].Theme
		local r = rng:NextNumber(150, 260)
		local mat = (theme == "Beach" or theme == "Lake") and Enum.Material.Sandstone or (theme == "Desert" and Enum.Material.Sandstone or Enum.Material.Rock)
		terrain:FillBall(world(x, -r * 0.25, z), r, mat)
		if theme == "Rockies" or theme == "Forest" or theme == "Plains" then
			terrain:FillBall(world(x, r * 0.6, z), r * 0.32, Enum.Material.Snow)
		end
		pause()
	end
	for x = b.MinX, b.MaxX, 230 do
		ring(x + rng:NextNumber(-40, 40), b.MaxZ + rng:NextNumber(90, 180))
	end
	for z = b.MinZ + 600, b.MaxZ, 230 do
		ring(b.MaxX + rng:NextNumber(90, 180), z + rng:NextNumber(-40, 40))
	end
	for z = b.MinZ, b.MinZ + 600, 230 do
		ring(b.MaxX + rng:NextNumber(90, 180), z)
	end
	for x = b.MinX + 1500, b.MaxX, 230 do
		ring(x, b.MinZ - rng:NextNumber(90, 180))
	end
	for z = b.MinZ + 300, b.MinZ + 2100, 230 do
		ring(b.MinX - rng:NextNumber(90, 180), z)
	end
	for i, st in ipairs(STAGES) do
		if st.Theme ~= "City" and st.Theme ~= "Town" then
			for _ = 1, 9 do
				local p = besideStage(i, 140, 400, 130)
				if p then
					hill(p, st.Theme)
				end
			end
		end
	end
end

local function fenceAlong(a, b, offset, color)
	local f = model("Fence")
	local dir = (b - a).Unit
	local side = Vector2.new(-dir.Y, dir.X)
	local len = (b - a).Magnitude
	for _, s in ipairs({ -1, 1 }) do
		local base = a + side * s * offset
		for d = 20, len - 20, 16 do
			local p = base + dir * d
			deco(f, Vector3.new(0.6, 4, 0.6), CFrame.new(world(p.X, 2, p.Y)), color or WOOD, Enum.Material.Wood)
		end
		local mid = base + dir * (len / 2)
		for _, y in ipairs({ 1.6, 3.2 }) do
			deco(f, Vector3.new(0.3, 0.4, len - 40), CFrame.lookAt(world(mid.X, y, mid.Y), world(mid.X + dir.X, y, mid.Y + dir.Y)), color or WOOD, Enum.Material.Wood)
		end
	end
end

local function sidewalks(a, b, color)
	local f = model("Sidewalk")
	local dir = (b - a).Unit
	local side = Vector2.new(-dir.Y, dir.X)
	local len = (b - a).Magnitude
	local mid = (a + b) / 2
	for _, s in ipairs({ -1, 1 }) do
		local c = mid + side * s * (ROAD_WIDTH / 2 + 4)
		part(f, Vector3.new(8, 0.6, len), CFrame.lookAt(world(c.X, 0.3, c.Y), world(c.X + dir.X, 0.3, c.Y + dir.Y)), color or Color3.fromRGB(176, 170, 160), Enum.Material.Concrete)
	end
end

local function hut(p)
	local m = model("BeachHut")
	local yaw = rng:NextNumber(0, 6.28)
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, yaw, 0)
	for _, x in ipairs({ -4, 4 }) do
		for _, z in ipairs({ -4, 4 }) do
			deco(m, Vector3.new(0.6, 7, 0.6), cf * CFrame.new(x, 3.5, z), WOOD, Enum.Material.Wood)
		end
	end
	deco(m, Vector3.new(11, 1, 11), cf * CFrame.new(0, 7.2, 0), Color3.fromRGB(214, 190, 120), Enum.Material.Grass)
	deco(m, Vector3.new(9, 0.4, 9), cf * CFrame.new(0, 1, 0), Color3.fromRGB(150, 110, 70), Enum.Material.WoodPlanks)
	deco(m, Vector3.new(6, 2, 0.4), cf * CFrame.new(0, 2.2, -4), Color3.fromHSV(rng:NextNumber(), 0.5, 0.9), Enum.Material.Fabric)
end

local function tumbleweed(p)
	local t = deco(model("Tumbleweed"), Vector3.new(3, 3, 3), CFrame.new(world(p.X, 1.4, p.Y)), Color3.fromRGB(170, 140, 90), Enum.Material.Grass)
	t.Shape = Enum.PartType.Ball
	t.Transparency = 0.15
end

local function wagon(p)
	local m = model("Wagon")
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.15, 0.15))
	part(m, Vector3.new(6, 2, 12), cf * CFrame.new(0, 2.4, 0), Color3.fromRGB(120, 84, 52), Enum.Material.WoodPlanks)
	for _, x in ipairs({ -3.4, 3.4 }) do
		for _, z in ipairs({ -4, 4 }) do
			local w = deco(m, Vector3.new(0.5, 4, 4), cf * CFrame.new(x, 2, z), Color3.fromRGB(90, 60, 36), Enum.Material.Wood)
			w.Shape = Enum.PartType.Cylinder
		end
	end
	for k = -1, 1 do
		deco(m, Vector3.new(0.3, 5, 0.3), cf * CFrame.new(-3, 5, k * 4) * CFrame.Angles(0, 0, 0.5), WOOD_DARK)
		deco(m, Vector3.new(0.3, 5, 0.3), cf * CFrame.new(3, 5, k * 4) * CFrame.Angles(0, 0, -0.5), WOOD_DARK)
	end
	deco(m, Vector3.new(7, 0.2, 9), cf * CFrame.new(0, 7.2, 0), Color3.fromRGB(236, 226, 200), Enum.Material.Fabric)
end

local function rockArch(p)
	local m = model("RockArch")
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local c = Color3.fromRGB(184, 110, 70)
	part(m, Vector3.new(8, 26, 8), cf * CFrame.new(-14, 13, 0), c, Enum.Material.Sandstone)
	part(m, Vector3.new(8, 26, 8), cf * CFrame.new(14, 13, 0), c, Enum.Material.Sandstone)
	part(m, Vector3.new(38, 7, 9), cf * CFrame.new(0, 28, 0), c, Enum.Material.Sandstone)
end

local function cow(p)
	local m = model("Cow")
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local brown = rng:NextNumber() < 0.5
	local body = brown and Color3.fromRGB(120, 76, 50) or Color3.fromRGB(236, 236, 230)
	deco(m, Vector3.new(3, 3, 6), cf * CFrame.new(0, 3.4, 0), body)
	deco(m, Vector3.new(2, 2, 2.4), cf * CFrame.new(0, 4.4, -3.8), body)
	if not brown then
		deco(m, Vector3.new(3.05, 1.6, 2), cf * CFrame.new(0, 3.8, 1), Color3.fromRGB(30, 30, 30))
	end
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -2.2, 2.2 }) do
			deco(m, Vector3.new(0.7, 2.2, 0.7), cf * CFrame.new(x, 1.1, z), body)
		end
	end
end

local function hayBale(p)
	local h = deco(model("HayBale"), Vector3.new(4, 5, 5), CFrame.new(world(p.X, 2.5, p.Y)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), math.pi / 2), Color3.fromRGB(224, 190, 100), Enum.Material.Grass)
	h.Shape = Enum.PartType.Cylinder
end

local function taxi(p, yaw)
	local m = model("Cab")
	local cf = CFrame.new(world(p.X, 0, p.Y)) * CFrame.Angles(0, yaw or rng:NextNumber(0, 6.28), 0)
	local yellow = Color3.fromRGB(240, 200, 40)
	deco(m, Vector3.new(5, 2, 11), cf * CFrame.new(0, 1.8, 0), yellow, Enum.Material.Metal)
	deco(m, Vector3.new(4.6, 2, 6), cf * CFrame.new(0, 3.6, 0.6), Color3.fromRGB(40, 50, 60), Enum.Material.Glass)
	for _, x in ipairs({ -2.6, 2.6 }) do
		for _, z in ipairs({ -3.6, 3.6 }) do
			local w = deco(m, Vector3.new(0.6, 2, 2), cf * CFrame.new(x, 1, z), Color3.fromRGB(20, 20, 20))
			w.Shape = Enum.PartType.Cylinder
		end
	end
end

local function crowd(at, facing, count)
	local m = model("Crowd")
	for _ = 1, count or 8 do
		local p = at + Vector2.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
		local cf = CFrame.lookAt(world(p.X, 0, p.Y), world(p.X + facing.X, 0, p.Y + facing.Y))
		deco(m, Vector3.new(1.8, 2.6, 1), cf * CFrame.new(0, 2.6, 0), Color3.fromHSV(rng:NextNumber(), 0.55, 0.8))
		deco(m, Vector3.new(1.6, 2.4, 1), cf * CFrame.new(0, 0.2 + 1, 0), Color3.fromRGB(60, 56, 70))
		deco(m, Vector3.new(1.2, 1.2, 1.2), cf * CFrame.new(0, 4.5, 0), Color3.fromRGB(rng:NextInteger(150, 240), rng:NextInteger(110, 200), rng:NextInteger(80, 170)))
		if rng:NextNumber() < 0.4 then
			deco(m, Vector3.new(2.4, 0.4, 2.4), cf * CFrame.new(0, 5.3, 0), Color3.fromRGB(110, 76, 48))
		end
	end
end

local function stageArch(at, dir, text, index)
	local m = model("StageArch")
	local cf = CFrame.lookAt(world(at.X, 0, at.Y), world(at.X + dir.X, 0, at.Y + dir.Y))
	local span = ROAD_WIDTH + 10
	for _, x in ipairs({ -span / 2, span / 2 }) do
		deco(m, Vector3.new(2, 22, 2), cf * CFrame.new(x, 11, 0), WOOD_DARK, Enum.Material.Wood)
		deco(m, Vector3.new(0.3, 4, 3), cf * CFrame.new(x, 24, 1.5), Color3.fromHSV((index * 0.11) % 1, 0.7, 0.9), Enum.Material.Fabric)
		deco(m, Vector3.new(0.4, 4, 0.4), cf * CFrame.new(x, 24, 0), WOOD_DARK)
	end
	local board = deco(m, Vector3.new(span + 4, 5, 1), cf * CFrame.new(0, 19, 0), WOOD, Enum.Material.WoodPlanks)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 24
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.Bangers
		label.TextScaled = true
		label.Text = text
		label.TextColor3 = Color3.fromRGB(255, 220, 120)
		label.TextStrokeTransparency = 0.2
		label.Parent = gui
		gui.Parent = board
	end
	for k = 0, 9 do
		local x = -span / 2 + 2 + k * (span - 4) / 9
		local flag = deco(m, Vector3.new(1.6, 1.8, 0.1), cf * CFrame.new(x, 15.2 - math.sin(k / 9 * math.pi) * 1.5, 0) * CFrame.Angles(0, 0, math.pi / 4), Color3.fromHSV((k * 0.13) % 1, 0.7, 0.95), Enum.Material.Fabric)
		flag.Size = Vector3.new(1.4, 1.4, 0.1)
	end
	local side = Vector2.new(-dir.Y, dir.X)
	crowd(at + side * (span / 2 + 9) - dir * 8, -side, 9)
	crowd(at - side * (span / 2 + 9) - dir * 8, side, 9)
end

local function scatter(stage, count, near, far, clear, fn)
	for _ = 1, count do
		local p = besideStage(stage, near, far, clear)
		if p then
			fn(p)
		end
	end
end

local function stageFrom(i)
	return v2(STAGES[i].Path[1]), v2(STAGES[i].Path[2])
end

local function buildScenery()
	waterBox(CFrame.new(500, 0.05, -330), Vector3.new(1700, 0.2, 380))
	scatter(1, 24, 30, 150, 28, palm)
	for k = 1, 8 do
		local x = rng:NextNumber(50, 950)
		local umbrellaAt = Vector2.new(x, rng:NextNumber(-130, -60))
		if distToRoute(umbrellaAt.X, umbrellaAt.Y) > 40 then
			local m = model("Umbrella")
			deco(m, Vector3.new(0.4, 7, 0.4), CFrame.new(world(umbrellaAt.X, 3.5, umbrellaAt.Y)), Color3.new(1, 1, 1))
			local top = deco(m, Vector3.new(1, 9, 9), CFrame.new(world(umbrellaAt.X, 7.2, umbrellaAt.Y)) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHSV(rng:NextNumber(), 0.6, 0.95), Enum.Material.Fabric)
			top.Shape = Enum.PartType.Cylinder
		end
	end
	grandstand(Vector2.new(-10, 60), Vector2.new(0, -1))
	grandstand(Vector2.new(-10, -60), Vector2.new(0, 1))
	scatter(2, 12, 110, 300, 100, mesa)
	scatter(2, 50, 30, 220, 26, cactus)
	scatter(2, 30, 30, 260, 26, function(p)
		rock(p, nil, Color3.fromRGB(176, 120, 80))
	end)
	scatter(3, 14, 200, 380, 190, mountain)
	scatter(3, 60, 30, 190, 28, pine)
	scatter(3, 20, 30, 160, 26, function(p)
		rock(p, rng:NextNumber(6, 14), Color3.fromRGB(120, 120, 124))
	end)
	scatter(4, 16, 60, 260, 50, wheat)
	scatter(4, 6, 60, 220, 50, function(p)
		house(p, Color3.fromRGB(230, 222, 200), Color3.fromRGB(110, 60, 40))
	end)
	scatter(4, 5, 60, 220, 50, function(p)
		house(p, Color3.fromRGB(170, 40, 36), Color3.fromRGB(70, 60, 56), 28, 20, 16)
	end)
	scatter(4, 6, 50, 240, 45, windmill)
	do
		local a, b = v2(STAGES[5].Path[2]), v2(STAGES[5].Path[3])
		local cross = a:Lerp(b, 0.5)
		local dir = (b - a).Unit
		local riverDir = Vector2.new(-dir.Y, dir.X)
		local cf = CFrame.lookAt(Vector3.new(cross.X, 0.05, cross.Y), Vector3.new(cross.X + riverDir.X, 0.05, cross.Y + riverDir.Y))
		waterBox(cf, Vector3.new(80, 0.2, 1400))
		local bcf = CFrame.lookAt(world(cross.X, 0, cross.Y), world(cross.X + dir.X, 0, cross.Y + dir.Y))
		local m = model("Bridge")
		part(m, Vector3.new(30, 1, 110), bcf * CFrame.new(0, 0.6, 0), Color3.fromRGB(130, 90, 56), Enum.Material.WoodPlanks)
		for _, x in ipairs({ -14.5, 14.5 }) do
			deco(m, Vector3.new(1, 10, 110), bcf * CFrame.new(x, 6, 0), Color3.fromRGB(170, 50, 40), Enum.Material.WoodPlanks)
		end
		deco(m, Vector3.new(32, 1, 112), bcf * CFrame.new(0, 13, 0), WOOD_DARK, Enum.Material.WoodPlanks)
		RaceMap.BridgeCF = bcf
		local boatAt = cross + riverDir * 260
		local boat = model("Riverboat")
		local bc = CFrame.lookAt(world(boatAt.X, 0, boatAt.Y), world(boatAt.X + riverDir.X, 0, boatAt.Y + riverDir.Y))
		deco(boat, Vector3.new(20, 5, 60), bc * CFrame.new(0, 2.5, 0), Color3.new(1, 1, 1), Enum.Material.WoodPlanks)
		deco(boat, Vector3.new(16, 6, 36), bc * CFrame.new(0, 8, 0), Color3.fromRGB(240, 236, 226), Enum.Material.WoodPlanks)
		for _, z in ipairs({ -8, 8 }) do
			deco(boat, Vector3.new(2, 14, 2), bc * CFrame.new(0, 18, z), Color3.fromRGB(30, 30, 30), Enum.Material.Metal)
		end
		deco(boat, Vector3.new(4, 12, 12), bc * CFrame.new(0, 6, 34), Color3.fromRGB(170, 40, 36), Enum.Material.Wood)
	end
	scatter(5, 40, 30, 200, 28, leafTree)
	waterBox(CFrame.new(-60, 0.05, 2860), Vector3.new(560, 0.2, 1200))
	do
		local lh = model("Lighthouse")
		local at = Vector2.new(250, 2760)
		for k = 0, 5 do
			local c = deco(lh, Vector3.new(6, 10 - k * 0.6, 10 - k * 0.6), CFrame.new(world(at.X, 3 + k * 6, at.Y)) * CFrame.Angles(0, 0, math.pi / 2), k % 2 == 0 and Color3.new(1, 1, 1) or Color3.fromRGB(190, 40, 36), Enum.Material.Concrete)
			c.Shape = Enum.PartType.Cylinder
		end
		deco(lh, Vector3.new(5, 5, 5), CFrame.new(world(at.X, 39, at.Y)), Color3.fromRGB(255, 230, 140), Enum.Material.Neon)
		for k = 0, 2 do
			deco(model("Dock"), Vector3.new(60, 1, 8), CFrame.new(world(230 - 30, 0.8, 2900 + k * 140)), Color3.fromRGB(130, 96, 60), Enum.Material.WoodPlanks)
			local sail = model("Sailboat")
			local sp = Vector2.new(rng:NextNumber(-250, 120), 2500 + k * 300)
			deco(sail, Vector3.new(6, 3, 18), CFrame.new(world(sp.X, 1.5, sp.Y)), Color3.new(1, 1, 1), Enum.Material.WoodPlanks)
			deco(sail, Vector3.new(0.5, 18, 0.5), CFrame.new(world(sp.X, 12, sp.Y)), WOOD_DARK)
			deco(sail, Vector3.new(0.3, 14, 10), CFrame.new(world(sp.X, 12, sp.Y + 5)), Color3.fromRGB(240, 236, 226), Enum.Material.Fabric)
		end
	end
	scatter(6, 30, 30, 200, 28, function(p)
		if p.X > 260 then
			leafTree(p)
		end
	end)
	do
		local path = STAGES[7].Path
		for i = 1, #path - 1 do
			local a, b = v2(path[i]), v2(path[i + 1])
			local dir = (b - a).Unit
			local side = Vector2.new(-dir.Y, dir.X)
			local len = (b - a).Magnitude
			for d = 40, len - 40, 46 do
				for _, s in ipairs({ -1, 1 }) do
					local at = a + dir * d + side * s * rng:NextNumber(48, 70)
					if distToRoute(at.X, at.Y) > 36 then
						local yaw = math.atan2(-(side.X * -s), -(side.Y * -s))
						house(at, Color3.fromRGB(rng:NextInteger(150, 180), rng:NextInteger(60, 80), rng:NextInteger(50, 64)), Color3.fromRGB(60, 56, 56), 34, 24, rng:NextNumber(16, 26), yaw)
					end
					local lampAt = a + dir * (d + 23) + side * s * 18
					if distToRoute(lampAt.X, lampAt.Y) > 15 then
						lampPost(lampAt)
					end
				end
			end
		end
		local mid = v2(path[2]) + Vector2.new(0, 110)
		if distToRoute(mid.X, mid.Y) > 60 then
			local hall = model("ClockTower")
			part(hall, Vector3.new(60, 24, 30), CFrame.new(world(mid.X, 12, mid.Y)), Color3.fromRGB(160, 70, 56), Enum.Material.Brick)
			part(hall, Vector3.new(14, 30, 14), CFrame.new(world(mid.X, 39, mid.Y)), Color3.fromRGB(160, 70, 56), Enum.Material.Brick)
			deco(hall, Vector3.new(10, 14, 10), CFrame.new(world(mid.X, 61, mid.Y)), Color3.new(1, 1, 1), Enum.Material.WoodPlanks)
			deco(hall, Vector3.new(6, 10, 6), CFrame.new(world(mid.X, 73, mid.Y)), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
			local clock = deco(hall, Vector3.new(0.4, 6, 6), CFrame.new(world(mid.X, 48, mid.Y - 7.2)) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(250, 246, 230), Enum.Material.SmoothPlastic)
			clock.Shape = Enum.PartType.Cylinder
		end
	end
	scatter(8, 140, 26, 240, 24, function(p)
		if rng:NextNumber() < 0.5 then
			pine(p)
		else
			leafTree(p)
		end
	end)
	scatter(8, 5, 60, 200, 50, function(p)
		house(p, Color3.fromRGB(120, 80, 48), Color3.fromRGB(80, 56, 36), 22, 16, 10)
	end)
	do
		local path = STAGES[9].Path
		for i = 1, #path - 1 do
			local a, b = v2(path[i]), v2(path[i + 1])
			local dir = (b - a).Unit
			local side = Vector2.new(-dir.Y, dir.X)
			local len = (b - a).Magnitude
			for d = 30, len - 30, 54 do
				for _, s in ipairs({ -1, 1 }) do
					local at = a + dir * d + side * s * rng:NextNumber(56, 90)
					if distToRoute(at.X, at.Y) > 44 then
						skyscraper(at)
					end
				end
			end
		end
		local fin = v2(path[#path])
		local prev = v2(path[#path - 1])
		local dir = (fin - prev).Unit
		local churchAt = fin + dir * 90
		local church = model("Church")
		local cf = CFrame.lookAt(world(churchAt.X, 0, churchAt.Y), world(fin.X, 0, fin.Y))
		part(church, Vector3.new(40, 30, 70), cf * CFrame.new(0, 15, 0), Color3.fromRGB(120, 100, 90), Enum.Material.Brick)
		part(church, Vector3.new(16, 60, 16), cf * CFrame.new(0, 30, -30), Color3.fromRGB(120, 100, 90), Enum.Material.Brick)
		deco(church, Vector3.new(10, 40, 10), cf * CFrame.new(0, 80, -30), Color3.fromRGB(90, 80, 76), Enum.Material.Slate)
		grandstand(fin + Vector2.new(-dir.Y, dir.X) * 50, Vector2.new(dir.Y, -dir.X))
		grandstand(fin - Vector2.new(-dir.Y, dir.X) * 50, Vector2.new(-dir.Y, dir.X))
	end
	scatter(1, 7, 40, 140, 36, hut)
	do
		local pier = model("Pier")
		part(pier, Vector3.new(10, 1, 160), CFrame.new(world(300, 0.6, -220)), Color3.fromRGB(140, 104, 66), Enum.Material.WoodPlanks)
		for z = -290, -150, 14 do
			for _, x in ipairs({ -4.5, 4.5 }) do
				deco(pier, Vector3.new(0.8, 5, 0.8), CFrame.new(world(300 + x, -1.5, z)), WOOD_DARK, Enum.Material.Wood)
			end
		end
		for x = -200, 1250, 120 do
			deco(model("Surf"), Vector3.new(124, 0.25, 6), CFrame.new(world(x, 0.2, -138 + rng:NextNumber(-3, 3))), Color3.fromRGB(240, 248, 255), Enum.Material.SmoothPlastic, { Transparency = 0.25 })
		end
	end
	scatter(2, 25, 30, 220, 26, tumbleweed)
	scatter(2, 4, 50, 200, 45, wagon)
	scatter(2, 3, 90, 260, 80, rockArch)
	scatter(4, 30, 40, 240, 34, cow)
	scatter(4, 24, 30, 220, 26, hayBale)
	deco(model("Shore"), Vector3.new(40, 0.3, 1200), CFrame.new(world(240, 0.12, 2860)), Color3.fromRGB(196, 186, 160), Enum.Material.Pebble)
	scatter(6, 4, 60, 200, 50, function(p)
		if p.X > 300 then
			house(p, Color3.fromRGB(130, 90, 56), Color3.fromRGB(70, 50, 36), 18, 14, 10)
		end
	end)
	for si, st in ipairs(STAGES) do
		for k = 1, #st.Path - 1 do
			local a, b = v2(st.Path[k]), v2(st.Path[k + 1])
			if st.Theme == "Plains" or st.Theme == "River" or st.Theme == "Beach" then
				fenceAlong(a, b, ROAD_WIDTH / 2 + 5, st.Theme == "Beach" and Color3.fromRGB(200, 180, 140) or WOOD)
			elseif st.Theme == "Town" then
				sidewalks(a, b, Color3.fromRGB(170, 160, 150))
			elseif st.Theme == "City" then
				sidewalks(a, b, Color3.fromRGB(150, 150, 156))
				local dir = (b - a).Unit
				local side = Vector2.new(-dir.Y, dir.X)
				local len = (b - a).Magnitude
				for d = 40, len - 40, 40 do
					for _, s2 in ipairs({ -1, 1 }) do
						lampPost(a + dir * d + side * s2 * (ROAD_WIDTH / 2 + 6))
					end
					if rng:NextNumber() < 0.5 then
						local cab = a + dir * (d + 20) + side * (rng:NextNumber() < 0.5 and -1 or 1) * (ROAD_WIDTH / 2 + 15)
						if distToRoute(cab.X, cab.Y) > 14 then
							taxi(cab, math.atan2(-dir.X, -dir.Y))
						end
					end
				end
			end
		end
		local a, b = stageFrom(si)
		local dir = (b - a).Unit
		local name = (TuskConfig.Race and TuskConfig.Race.Stages and TuskConfig.Race.Stages[si] and TuskConfig.Race.Stages[si].Name) or st.Theme
		stageArch(a + dir * 14, dir, "STAGE " .. si .. ": " .. name, si)
	end
	do
		local path = STAGES[9].Path
		local a, b = v2(path[#path - 1]), v2(path[#path])
		local dir = (b - a).Unit
		local side = Vector2.new(-dir.Y, dir.X)
		for d = 40, (b - a).Magnitude - 10, 30 do
			crowd(a + dir * d + side * (ROAD_WIDTH / 2 + 12), -side, 6)
			crowd(a + dir * d - side * (ROAD_WIDTH / 2 + 12), side, 6)
		end
	end
end

function RaceMap.inWater(pos)
	if not RaceMap.ready then
		return false
	end
	local rel = pos - ORIGIN
	if RaceMap.BridgeCF then
		local b = RaceMap.BridgeCF:Inverse() * pos
		if math.abs(b.X) <= 15 and math.abs(b.Z) <= 55 then
			return false
		end
	end
	for _, w in ipairs(water) do
		local local_ = w.CF:Inverse() * rel
		if math.abs(local_.X) <= w.Size.X / 2 and math.abs(local_.Z) <= w.Size.Z / 2 then
			return true
		end
	end
	return false
end

function RaceMap.contains(pos)
	local b = RaceMap.Bounds
	if not b then
		return false
	end
	local rel = pos - ORIGIN
	return rel.X >= b.MinX - 50 and rel.X <= b.MaxX + 50 and rel.Z >= b.MinZ - 50 and rel.Z <= b.MaxZ + 50 and math.abs(rel.Y) < 600
end

function RaceMap.origin()
	return ORIGIN
end

function RaceMap.stages()
	local list = {}
	local names = TuskConfig.Race and TuskConfig.Race.Stages or {}
	for i, st in ipairs(STAGES) do
		local gates = {}
		local path = st.Path
		for k = 1, #path - 1 do
			local a, b = v2(path[k]), v2(path[k + 1])
			local len = (b - a).Magnitude
			local n = math.max(1, math.floor(len / GATE_EVERY + 0.5))
			for j = 1, n do
				local p = a:Lerp(b, j / n)
				table.insert(gates, Vector3.new(p.X, 0, p.Y))
			end
		end
		local named = names[i] or {}
		list[i] = { Name = named.Name or st.Theme, Tagline = named.Tagline, Start = Vector3.new(path[1][1], 0, path[1][2]), Gates = gates }
	end
	return list
end

function RaceMap.length()
	local total = 0
	for _, s in ipairs(segments) do
		total = total + (s.B - s.A).Magnitude
	end
	return total
end

function RaceMap.build()
	if RaceMap.ready or RaceMap.building then
		return
	end
	RaceMap.building = true
	folder = Instance.new("Folder")
	folder.Name = "SteelBallRunMap"
	folder.Parent = workspace
	local ok, err = pcall(function()
		buildGround()
		buildBackdrop()
		buildScenery()
	end)
	if not ok then
		warn("[RaceMap] building the race map failed: " .. tostring(err))
	end
	RaceMap.building = false
	RaceMap.ready = ok
	return ok
end

return RaceMap
end

__modules["RaceService"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local PlayersService = Players

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")
local Adapter = __require("CombatAdapter")
local HorseModel = __require("HorseModel")
local RaceMap = __require("RaceMap")
local Registry = __require("TuskActRegistry")
local PathfindingService = game:GetService("PathfindingService")

local RaceService = {}
local cfg = TuskConfig.Race or {}
local Remote
local rng = Random.new()

local phase = nil 
local stageIndex = 0
local nextEntryAt = 0
local entryEnds = 0
local raceStart = 0
local winnerAt
local racers = {} 
local finishOrder = {}
local course 
local courseFolder
local startPrompt

local function now()
	return workspace:GetServerTimeNow()
end

local function setAttr(k, v)
	ReplicatedStorage:SetAttribute(k, v)
end

local function origin()
	local map = workspace:FindFirstChild("SBRMap")
	return map and map:GetAttribute("Origin") or Vector3.new()
end

local function groundAt(position)
	local ignore = { courseFolder }
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ignore, m)
	end
	for _, r in pairs(racers) do
		if r.Model then
			table.insert(ignore, r.Model)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(position + Vector3.new(0, 200, 0), Vector3.new(0, -400, 0), params)
	return hit and hit.Position or position
end

local function send(player, kind, data)
	if Remote then
		Remote:FireClient(player, kind, data or {})
	end
end

local function broadcast(kind, data)
	if Remote then
		Remote:FireAllClients(kind, data or {})
	end
end

local function pay(player, amount)
	local ls = player:FindFirstChild("leaderstats")
	local cash = ls and ls:FindFirstChild("Cash")
	if cash and amount > 0 then
		cash.Value = cash.Value + amount
	end
end

local WOOD = Color3.fromRGB(112, 74, 44)
local RED = Color3.fromRGB(176, 40, 36)
local CREAM = Color3.fromRGB(240, 228, 200)

local function block(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Wood
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function bannerText(part, text, color, bg)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 24
		gui.LightInfluence = 0.4
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3 = bg
		label.BackgroundTransparency = 0
		label.Font = Enum.Font.Bangers
		label.TextScaled = true
		label.Text = text
		label.TextColor3 = color
		label.TextStrokeTransparency = 0.5
		label.Parent = gui
		gui.Parent = part
	end
end

local function buildGate(parent, position, facing, text, kind)
	local width = cfg.GateWidth or 30
	local ground = groundAt(position)
	local cf = CFrame.lookAt(ground, ground + Vector3.new(facing.X, 0, facing.Z))
	local gate = Instance.new("Model")
	gate.Name = "Gate_" .. text
	local postColor = kind == "Finish" and Color3.fromRGB(30, 30, 30) or WOOD
	for _, side in ipairs({ -1, 1 }) do
		block(gate, "Post", Vector3.new(1.2, 16, 1.2), cf * CFrame.new(side * width / 2, 8, 0), postColor)
		block(gate, "PostCap", Vector3.new(1.8, 0.6, 1.8), cf * CFrame.new(side * width / 2, 16.2, 0), RED)
		block(gate, "Pennant", Vector3.new(0.1, 1.4, 2.4), cf * CFrame.new(side * width / 2, 17.4, 1.2), kind == "Finish" and Color3.new(1, 1, 1) or RED, Enum.Material.Fabric)
	end
	local banner = block(gate, "Banner", Vector3.new(width - 2, 3.4, 0.3), cf * CFrame.new(0, 13.5, 0), kind == "Finish" and Color3.new(1, 1, 1) or CREAM, Enum.Material.Fabric)
	if kind == "Finish" then
		for i = 0, 13 do
			for j = 0, 1 do
				if (i + j) % 2 == 0 then
					block(gate, "Check", Vector3.new((width - 2) / 14, 1.7, 0.34), cf * CFrame.new(-(width - 2) / 2 + (i + 0.5) * (width - 2) / 14, 13.5 + (j - 0.5) * 1.7, 0), Color3.fromRGB(20, 20, 20), Enum.Material.Fabric)
				end
			end
		end
		local sign = block(gate, "Sign", Vector3.new(12, 3, 0.4), cf * CFrame.new(0, 17.2, 0), Color3.fromRGB(20, 20, 20))
		bannerText(sign, text, Color3.fromRGB(255, 220, 90), Color3.fromRGB(20, 20, 20))
	else
		bannerText(banner, text, RED, CREAM)
	end
	block(gate, "Line", Vector3.new(width, 0.2, 1.2), cf * CFrame.new(0, 0.1, 0), kind == "Finish" and Color3.new(1, 1, 1) or CREAM, Enum.Material.SmoothPlastic)
	gate:SetAttribute("GateIndex", tonumber(text) or 0)
	gate:SetAttribute("Finish", kind == "Finish" or nil)
	gate.Parent = parent
	return gate, ground
end

local entryFolder
function RaceService.makeEntryPrompt()
	if entryFolder and entryFolder.Parent then
		if startPrompt then
			startPrompt.Enabled = phase == "Entry"
		end
		return
	end
	entryFolder = Instance.new("Folder")
	entryFolder.Name = "SteelBallRunEntry"
	entryFolder.Parent = workspace
	local o = origin()
	local at = groundAt(o + (cfg.Start or Vector3.new(0, 0, 118)))
	local marker = block(entryFolder, "EntryMarker", Vector3.new(4, 4, 4), CFrame.new(at + Vector3.new(0, 3, 0)), CREAM)
	marker.Transparency = 1
	startPrompt = Instance.new("ProximityPrompt")
	startPrompt.ActionText = "Enter the Race"
	startPrompt.ObjectText = "STEEL BALL RUN"
	startPrompt.HoldDuration = 0
	startPrompt.MaxActivationDistance = 16
	startPrompt.RequiresLineOfSight = false
	startPrompt.Enabled = phase == "Entry"
	startPrompt.Parent = marker
	startPrompt.Triggered:Connect(function(player)
		RaceService.join(player)
	end)
end

local function useMap()
	return cfg.Map and cfg.Map.Enabled ~= false and RaceMap.ready
end

local mapStages
local function stageList()
	if useMap() then
		mapStages = mapStages or RaceMap.stages()
		return mapStages
	end
	return cfg.Stages
end

local function stageCount()
	local list = stageList()
	return list and #list or 1
end

local function buildCourse(stage)
	stage = stage or 1
	if courseFolder then
		courseFolder:Destroy()
	end
	courseFolder = Instance.new("Folder")
	courseFolder.Name = "SteelBallRunCourse"
	courseFolder.Parent = workspace
	local o = useMap() and RaceMap.origin() or origin()
	local list = stageList()
	local st = list and list[stage]
	local start = groundAt(o + (st and st.Start or cfg.Start or Vector3.new(0, 0, 118)))
	local offsets = st and st.Gates or cfg.Checkpoints or {}
	local facing
	if st and offsets[1] then
		facing = (o + offsets[1]) - start
	else
		facing = cfg.StartFacing or Vector3.new(0, 0, -1)
	end
	facing = Vector3.new(facing.X, 0, facing.Z).Unit
	local gates = {}
	local points = { start }
	for _, offset in ipairs(offsets) do
		table.insert(points, groundAt(o + offset))
	end
	local lastStage = stage >= stageCount()
	if #points >= 2 then
		local finishText = lastStage and "FINISH" or ("STAGE " .. stage .. " FINISH")
		local _, ground = buildGate(courseFolder, points[#points], points[#points] - points[#points - 1], finishText, "Finish")
		table.insert(gates, ground)
	end
	local right = facing:Cross(Vector3.new(0, 1, 0)).Unit
	local lineCf = CFrame.lookAt(start, start + facing)
	block(courseFolder, "StartLine", Vector3.new(24, 0.2, 0.8), lineCf * CFrame.new(0, 0.1, 0), CREAM, Enum.Material.SmoothPlastic)
	RaceService.makeEntryPrompt()
	course = { Start = start, StartFacing = facing, Right = right, Gates = gates, Route = points, Stage = stage, StageName = st and st.Name or "THE STEEL BALL RUN", Tagline = st and st.Tagline }
	RaceService.buildExtras(points)
	return course
end

local hcfg = TuskConfig.Horses or {}

local function catalogue(list, id)
	for _, item in ipairs(list or {}) do
		if item.Id == id then
			return item
		end
	end
	return (list or {})[1]
end

local function lookFor(player)
	local body, mane, opts = HorseModel.lookFrom(hcfg, HorseModel.selectionOf(player))
	return { Body = body, Mane = mane, Opts = opts, Name = player and player:GetAttribute("HorseName") }
end

local function randomLook()
	local coats = cfg.Coats or {}
	local c = coats[rng:NextInteger(1, math.max(#coats, 1))] or {}
	local blankets = hcfg.Blankets or {}
	local b = blankets[rng:NextInteger(1, math.max(#blankets, 1))]
	return { Body = c[1], Mane = c[2], Blanket = b and b.Color, Width = 1.9 }
end

local function seatHeight(character, root)
	local hips = character:FindFirstChild("LowerTorso")
	local joint = hips and hips:FindFirstChild("Root")
	if not hips then
		local torso = character:FindFirstChild("Torso")
		hips = torso
		joint = root:FindFirstChild("RootJoint")
	end
	if hips and joint and joint:IsA("Motor6D") then
		local rest = joint.C0 * joint.C1:Inverse()
		return rest.Position.Y - hips.Size.Y / 2
	end
	if hips then
		return (root.CFrame:Inverse() * hips.Position).Y - hips.Size.Y / 2
	end
	return -1
end

local function fitHorse(character)
	local horse = character and character:FindFirstChild("RaceHorse")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local body = horse and horse.PrimaryPart
	local w = body and body:FindFirstChild("HorseWeld")
	if not w or not humanoid or not root then
		return
	end
	local bodyY = HorseModel.HoofDepth - (humanoid.HipHeight + root.Size.Y / 2)
	w.C0 = CFrame.new(0, bodyY, -0.4)
	horse:SetAttribute("BodyY", bodyY)
	local seat = character:GetAttribute("RideSeat") or -0.25
	character:SetAttribute("RideLift", math.max(0, bodyY + HorseModel.SaddleTop - seat))
end

local function runsOnFoot(character)
	if cfg.SandmanOnFoot == false or not character then
		return false
	end
	local act = character:GetAttribute("TuskAct")
	return act ~= nil and Registry.characterOf(act) == "Sandman"
end
RaceService.runsOnFoot = runsOnFoot

local function footSpeed(character, speed)
	local act = character:GetAttribute("TuskAct")
	local info = act and Registry.get(act)
	return (speed or 3) / ((info and info.WalkSpeed) or 1)
end

local function mount(character, look, speed, kind)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local old = character:FindFirstChild("RaceHorse")
	if old then
		old:Destroy()
	end
	if kind == "Race" and runsOnFoot(character) then
		character:SetAttribute("RideLift", nil)
		character:SetAttribute("RideSeat", nil)
		character:SetAttribute("RaceOnFoot", true)
		Adapter.setMoveModifier(humanoid, "Horse", footSpeed(character, speed))
		character:SetAttribute("Riding", "Race")
		return nil
	end
	character:SetAttribute("RaceOnFoot", nil)
	local oldBase = character:GetAttribute("RaceHipBase")
	if oldBase then
		humanoid.HipHeight = oldBase
		character:SetAttribute("RaceHipBase", nil)
	end
	look = look or {}
	local horse = HorseModel.build(look.Body, look.Mane, look.Opts or { Width = look.Width or 1.9, Blanket = look.Blanket, Socks = look.Socks, Material = look.Material })
	horse.Name = "RaceHorse"
	if look.Name then
		horse:SetAttribute("HorseName", look.Name)
	end
	for _, d in ipairs(horse:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	character:SetAttribute("RideSeat", seatHeight(character, root))
	local body = horse.PrimaryPart
	local w = Instance.new("Weld")
	w.Name = "HorseWeld"
	w.Part0 = root
	w.Part1 = body
	w.Parent = body
	horse.Parent = character
	fitHorse(character)
	body.CFrame = root.CFrame * w.C0
	if not character:GetAttribute("HorseFitHooked") then
		character:SetAttribute("HorseFitHooked", true)
		humanoid:GetPropertyChangedSignal("HipHeight"):Connect(function()
			fitHorse(character)
		end)
	end
	CollectionService:AddTag(horse, "SpinHorse")
	Adapter.setMoveModifier(humanoid, "Horse", speed or 3)
	character:SetAttribute("Riding", kind or "Ride")
	return horse
end

local function dismount(character)
	if not character then
		return
	end
	local horse = character:FindFirstChild("RaceHorse")
	if horse then
		horse:Destroy()
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local base = character:GetAttribute("RaceHipBase")
		if base then
			humanoid.HipHeight = base
		end
		Adapter.setMoveModifier(humanoid, "Horse", nil)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and character:GetAttribute("RaceAnchored") then
		root.Anchored = false
	end
	character:SetAttribute("RaceAnchored", nil)
	character:SetAttribute("RaceHipBase", nil)
	character:SetAttribute("Riding", nil)
	character:SetAttribute("RideLift", nil)
	character:SetAttribute("RaceOnFoot", nil)
end
RaceService.dismount = dismount

local function standAt(character, position, facing)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end
	local ground = groundAt(position)
	local at = ground + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2 + 0.05, 0)
	character:PivotTo(CFrame.lookAt(at, at + facing))
end

local function bringHome(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not RaceMap.contains(root.Position) then
		return
	end
	if character:GetAttribute("RaceAnchored") then
		root.Anchored = false
		character:SetAttribute("RaceAnchored", nil)
	end
	local spawn = workspace:FindFirstChild("SBRSpawn", true) or workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local at = spawn and spawn.Position + Vector3.new(rng:NextNumber(-6, 6), 0, rng:NextNumber(-6, 6)) or origin() + Vector3.new(0, 0, 150)
	standAt(character, at, Vector3.new(0, 0, -1))
end
RaceService.bringHome = bringHome

function RaceService.toggleHorse(player)
	if hcfg.Enabled == false then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local r = racers[player]
	if r and not r.Finished and (phase == "Countdown" or phase == "Racing") then
		send(player, "Denied", { Reason = "You're racing!" })
		return
	end
	local t = now()
	if (player:GetAttribute("HorseReadyAt") or 0) > t then
		return
	end
	player:SetAttribute("HorseReadyAt", t + (hcfg.Cooldown or 2))
	if character:FindFirstChild("RaceHorse") then
		dismount(character)
		send(player, "Horse", { Riding = false })
	else
		if not Adapter.canAct(player) then
			return
		end
		mount(character, lookFor(player), hcfg.RideSpeed or 2.8, "Ride")
		send(player, "Horse", { Riding = true })
	end
end

function RaceService.refreshHorse(player)
	local character = player.Character
	if character and character:FindFirstChild("RaceHorse") then
		local kind = character:GetAttribute("Riding")
		mount(character, lookFor(player), kind == "Race" and (cfg.HorseSpeed or 3.2) or (hcfg.RideSpeed or 2.8), kind)
	end
end

local function charOf(r)
	return r.Player and r.Player.Character or r.Model
end

local function racerCount(playersOnly)
	local n = 0
	for _, r in pairs(racers) do
		if not playersOnly or r.Player then
			n = n + 1
		end
	end
	return n
end

local gcfg = cfg.Gallop or {}
local ccfg = cfg.Carrots or {}
local hucfg = cfg.Hurdles or {}
local ORANGE = Color3.fromRGB(236, 120, 30)
local LEAF = Color3.fromRGB(80, 160, 60)
local HAY = Color3.fromRGB(214, 184, 100)

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local obcfg = cfg.Obstacles or {}

local function buildCarrots(parent, at)
	local m = Instance.new("Model")
	m.Name = "Carrots"
	local cf = CFrame.new(at + Vector3.new(0, 1, 0))
	local parts = {}
	table.insert(parts, block(m, "Bale", Vector3.new(4, 2, 3), cf, HAY, Enum.Material.Fabric))
	for k = -1, 1 do
		local c = block(m, "Carrot", Vector3.new(2.4, 0.5, 0.5), cf * CFrame.new(k * 1.1, 1.4, 0) * CFrame.Angles(0, 0, math.rad(80 + k * 10)), ORANGE, Enum.Material.SmoothPlastic)
		c.Shape = Enum.PartType.Cylinder
		table.insert(parts, c)
		table.insert(parts, block(m, "Leaf", Vector3.new(0.3, 0.9, 0.6), cf * CFrame.new(k * 1.25, 2.75, 0), LEAF, Enum.Material.Grass))
	end
	local glow = Instance.new("PointLight")
	glow.Color = ORANGE
	glow.Range = 10
	glow.Brightness = 1
	glow.Parent = parts[1]
	m.Parent = parent
	CollectionService:AddTag(m, "SpinCarrots")
	return m, parts
end

local function buildHurdle(parent, at, dir)
	local m = Instance.new("Model")
	m.Name = "Hurdle"
	local right = dir:Cross(Vector3.new(0, 1, 0)).Unit
	local cf = CFrame.lookAt(at, at + dir)
	local w = hucfg.Width or 30
	local log = block(m, "Log", Vector3.new(w, 1.1, 1.1), cf * CFrame.new(0, 2.3, 0), Color3.fromRGB(120, 80, 46), Enum.Material.Wood)
	log.Shape = Enum.PartType.Cylinder
	log.CFrame = cf * CFrame.new(0, 2.3, 0)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "Post", Vector3.new(0.6, 3.2, 0.6), cf * CFrame.new(side * w / 2, 1.6, 0), WOOD, Enum.Material.Wood)
		block(m, "Flag", Vector3.new(0.1, 1.2, 1.6), cf * CFrame.new(side * w / 2, 3.6, 0.8), RED, Enum.Material.Fabric)
	end
	for k = -2, 2 do
		block(m, "Brush", Vector3.new(w / 5 - 0.5, 0.9, 1.4), cf * CFrame.new(k * w / 5, 0.45, 0), Color3.fromRGB(110, 120, 60), Enum.Material.Grass)
	end
	m:SetAttribute("Width", w)
	m:SetAttribute("Facing", dir)
	m.Parent = parent
	CollectionService:AddTag(m, "SpinHurdle")
	return m, right
end

local function routeProgress(r, pos)
	local pts = course.Route or {}
	if #pts < 2 then
		return 0
	end
	local seg = r.Seg or 1
	local best, bestT
	for i = math.max(1, seg - 1), math.min(#pts - 1, seg + 6) do
		local a, b = flat(pts[i]), flat(pts[i + 1])
		local ab = b - a
		local len2 = math.max(ab:Dot(ab), 1)
		local tt = math.clamp((flat(pos) - a):Dot(ab) / len2, 0, 1)
		local d = (flat(pos) - (a + ab * tt)).Magnitude
		if d <= (obcfg.OnRoute or 70) then
			best, bestT = i, tt
		end
	end
	if best then
		r.Seg, r.SegT = best, bestT
	end
	seg = r.Seg or 1
	local done = course.Cumulative and course.Cumulative[seg] or 0
	local legLen = course.LegLength and course.LegLength[seg] or 1
	return math.clamp((done + (r.SegT or 0) * legLen) / math.max(course.StageLength or 1, 1), 0, 1)
end

local function nextPoint(r)
	local pts = course.Route or {}
	return pts[math.min(#pts, (r.Seg or 1) + 1)] or course.Gates[1]
end

local function obstacleRng()
	return Random.new((obcfg.Seed or 77) + (course.Stage or 1) * 101)
end

local function buildBoulders(parent, at, right, side)
	local m = Instance.new("Model")
	m.Name = "Boulders"
	local c = at + right * side * 5
	for k = 1, 4 do
		local off = Vector3.new((k - 2.5) * 2.4, 0, (k % 2) * 2.2 - 1)
		local s = 5 + (k % 3) * 1.6
		local rock = block(m, "Boulder", Vector3.new(s, s * 0.8, s), CFrame.new(c + off + Vector3.new(0, s * 0.35, 0)) * CFrame.Angles(k, k * 2, 0), Color3.fromRGB(120 + k * 6, 108 + k * 4, 96), Enum.Material.Slate)
		rock.CanCollide = true
	end
	m.Parent = parent
	return m, c, 8
end

local function buildFallenTree(parent, at, dir, right, side)
	local m = Instance.new("Model")
	m.Name = "FallenTree"
	local c = at + right * side * 5
	local trunk = block(m, "Trunk", Vector3.new(2.2, 2.2, 18), CFrame.lookAt(c + Vector3.new(0, 1.1, 0), c + Vector3.new(0, 1.1, 0) + right) , Color3.fromRGB(96, 66, 40), Enum.Material.Wood)
	trunk.CanCollide = true
	for k = -2, 2 do
		block(m, "Branch", Vector3.new(0.5, 0.5, 4), CFrame.lookAt(c + right * k * 3 + Vector3.new(0, 2.4, 0), c + right * k * 3 + Vector3.new(0, 4, 0) + dir * 2), Color3.fromRGB(96, 66, 40), Enum.Material.Wood)
	end
	block(m, "Roots", Vector3.new(4, 4, 1.5), CFrame.lookAt(c + right * side * 9 + Vector3.new(0, 1.8, 0), c + right * side * 10 + Vector3.new(0, 1.8, 0)), Color3.fromRGB(80, 56, 36), Enum.Material.Wood).CanCollide = true
	m.Parent = parent
	return m, c, 10
end

local function buildWagon(parent, at, dir, side)
	local m = Instance.new("Model")
	m.Name = "BrokenWagon"
	local right = dir:Cross(Vector3.new(0, 1, 0)).Unit
	local c = at + right * side * 6
	local cf = CFrame.lookAt(c, c + dir) * CFrame.Angles(0, 0, side * 0.25)
	block(m, "Bed", Vector3.new(6, 1, 11), cf * CFrame.new(0, 2, 0), WOOD, Enum.Material.Wood).CanCollide = true
	block(m, "Cover", Vector3.new(6.4, 4, 8), cf * CFrame.new(0, 4.4, 0), CREAM, Enum.Material.Fabric).CanCollide = true
	for _, z in ipairs({ -4, 4 }) do
		local w = block(m, "Wheel", Vector3.new(0.6, 4, 4), cf * CFrame.new(-side * 3.2, 2, z) * CFrame.Angles(0, 0, math.pi / 2), WOOD, Enum.Material.Wood)
		w.Shape = Enum.PartType.Cylinder
	end
	m.Parent = parent
	return m, c, 7
end

local function buildCreek(parent, at, dir, width, depth)
	local m = Instance.new("Model")
	m.Name = "Creek"
	local cf = CFrame.lookAt(at, at + dir)
	local water = block(m, "Water", Vector3.new(width, 0.3, depth), cf * CFrame.new(0, 0.15, 0), Color3.fromRGB(60, 130, 196), Enum.Material.Glass)
	water.Transparency = 0.25
	water.CanCollide = false
	block(m, "Bed", Vector3.new(width, 0.2, depth), cf * CFrame.new(0, 0.05, 0), Color3.fromRGB(80, 66, 50), Enum.Material.Mud)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "Bank", Vector3.new(width, 0.6, 1.4), cf * CFrame.new(0, 0.3, side * (depth / 2 + 0.7)), Color3.fromRGB(120, 96, 70), Enum.Material.Ground)
	end
	local ramp = Instance.new("WedgePart")
	ramp.Name = "Ramp"
	ramp.Anchored = true
	ramp.Size = Vector3.new(16, 1.6, 7)
	ramp.CFrame = cf * CFrame.new(0, 0.8, depth / 2 + 5) * CFrame.Angles(0, math.pi, 0)
	ramp.Color = Color3.fromRGB(150, 116, 80)
	ramp.Material = Enum.Material.Ground
	ramp.Parent = m
	m.Parent = parent
	return m
end

local function buildShortcut(parent, a, b, index)
	local dir = flat(b - a)
	local len = dir.Magnitude
	if len < 80 then
		return nil
	end
	dir = dir.Unit
	local mid = (a + b) / 2
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { courseFolder }
	local map = workspace:FindFirstChild("SteelBallRunMap")
	if map and map:FindFirstChild("Ground") then
		table.insert(ignore, map.Ground)
	end
	params.FilterDescendantsInstances = ignore
	local box = CFrame.lookAt(mid + Vector3.new(0, 6, 0), mid + Vector3.new(0, 6, 0) + dir)
	for _, part in ipairs(workspace:GetPartBoundsInBox(box, Vector3.new(18, 10, len), params)) do
		if part.CanCollide and part.Transparency < 1 then
			return nil
		end
	end
	local m = Instance.new("Model")
	m.Name = "Shortcut"
	local trackCf = CFrame.lookAt(mid + Vector3.new(0, 0.12, 0), mid + Vector3.new(0, 0.12, 0) + dir)
	block(m, "Track", Vector3.new(10, 0.2, len), trackCf, Color3.fromRGB(130, 98, 66), Enum.Material.Ground)
	local signAt = a + dir * 8 + dir:Cross(Vector3.new(0, 1, 0)) * 7
	block(m, "SignPost", Vector3.new(0.5, 6, 0.5), CFrame.new(signAt + Vector3.new(0, 3, 0)), WOOD, Enum.Material.Wood)
	local sign = block(m, "Sign", Vector3.new(7, 2, 0.3), CFrame.lookAt(signAt + Vector3.new(0, 5.5, 0), signAt + Vector3.new(0, 5.5, 0) - dir), CREAM, Enum.Material.Wood)
	bannerText(sign, "SHORTCUT!", RED, CREAM)
	local gapAt = mid
	local gap = obcfg.ShortcutGap or 16
	local h = obcfg.ShortcutHeight or 5
	for _, side in ipairs({ -1, 1 }) do
		local deck = block(m, "Ledge", Vector3.new(10, h, 10), CFrame.lookAt(gapAt + dir * side * (gap / 2 + 5) + Vector3.new(0, h / 2, 0), gapAt + dir * side * (gap / 2 + 5) + Vector3.new(0, h / 2, 0) + dir), Color3.fromRGB(150, 110, 76), Enum.Material.Sandstone)
		deck.CanCollide = true
		local ramp = Instance.new("WedgePart")
		ramp.Name = "Ramp"
		ramp.Anchored = true
		ramp.Size = Vector3.new(10, h, 14)
		local rampAt = gapAt + dir * side * (gap / 2 + 10 + 7)
		ramp.CFrame = CFrame.lookAt(rampAt + Vector3.new(0, h / 2, 0), rampAt + Vector3.new(0, h / 2, 0) + dir * side)
		ramp.Color = Color3.fromRGB(150, 110, 76)
		ramp.Material = Enum.Material.Sandstone
		ramp.Parent = m
	end
	local sand = block(m, "Quicksand", Vector3.new(10, 0.3, gap), CFrame.lookAt(gapAt + Vector3.new(0, 0.2, 0), gapAt + Vector3.new(0, 0.2, 0) + dir), Color3.fromRGB(196, 170, 110), Enum.Material.Sand)
	sand.CanCollide = false
	m.Parent = parent
	return { Model = m, Pos = gapAt, Dir = dir, Right = dir:Cross(Vector3.new(0, 1, 0)).Unit, Half = 5, Depth = gap / 2, Slow = obcfg.QuicksandSlow or 0.3, Kind = "Quicksand", From = a, To = b, Index = index }
end

function RaceService.buildExtras(points)
	course.Points = points
	course.LegLength = {}
	course.Carrots = {}
	course.Hurdles = {}
	course.StageLength = 0
	course.Cumulative = {}
	course.Obstacles = {}
	course.Ditches = {}
	course.Shortcuts = {}
	for i = 2, #points do
		course.Cumulative[i - 1] = course.StageLength
		course.StageLength = course.StageLength + flat(points[i] - points[i - 1]).Magnitude
		local a, b = points[i - 1], points[i]
		local len = flat(b - a).Magnitude
		course.LegLength[i - 1] = math.max(len, 1)
		local dir = len > 0.1 and flat(b - a).Unit or course.StartFacing
		local right = dir:Cross(Vector3.new(0, 1, 0)).Unit
		local carrotsHere = math.max(ccfg.PerLeg or 1, math.floor(len / (ccfg.Every or 320)))
		for k = 1, carrotsHere do
			local t = (k / (carrotsHere + 1)) * 0.6 + 0.3
			local at = groundAt(a + (b - a) * t + right * ((i % 2 == 0) and 7 or -7))
			local model, parts = buildCarrots(courseFolder, at)
			table.insert(course.Carrots, { Pos = at, Model = model, Parts = parts, ReadyAt = 0 })
		end
		if i > 2 and len >= 120 then
			local orng = course.ObRng or obstacleRng()
			course.ObRng = orng
			local kinds = { "Boulders", "Tree", "Wagon", "Creek" }
			local count = math.clamp(math.floor(len / (obcfg.Spacing or 160)), 1, 3)
			for k = 1, count do
				local kind = kinds[orng:NextInteger(1, #kinds)]
				local at = groundAt(a + (b - a) * ((k - 0.5) / count * 0.7 + 0.2))
				local side = orng:NextNumber() < 0.5 and -1 or 1
				if kind == "Creek" then
					local width, depth = obcfg.CreekWidth or 44, obcfg.CreekDepth or 12
					buildCreek(courseFolder, at, dir, width, depth)
					table.insert(course.Ditches, { Pos = at, Dir = dir, Right = right, Half = width / 2, Depth = depth / 2, Slow = obcfg.CreekSlow or 0.45, Kind = "Creek" })
				else
					local model, c, half
					if kind == "Boulders" then
						model, c, half = buildBoulders(courseFolder, at, right, side)
					elseif kind == "Tree" then
						model, c, half = buildFallenTree(courseFolder, at, dir, right, side)
					else
						model, c, half = buildWagon(courseFolder, at, dir, side)
					end
					table.insert(course.Obstacles, { Pos = c, Half = half, Side = side, Kind = kind, Model = model, Dir = dir, Right = right })
				end
			end
		end
		if (i > 2 or (course.Stage or 1) > 1) and (i % (hucfg.Every or 2) == 0) and len >= (hucfg.MinLeg or 70) then
			local count = math.max(1, math.floor(len / (hucfg.Spacing or 220)))
			for k = 1, count do
				local at = groundAt(a + (b - a) * (k / (count + 1)))
				local model = buildHurdle(courseFolder, at, dir)
				table.insert(course.Hurdles, { Pos = at, Dir = dir, Right = right, Half = (hucfg.Width or 30) / 2, Model = model, Leg = i - 1 })
			end
		end
	end
	for i = 2, #points - 1 do
		local d1 = flat(points[i] - points[i - 1])
		local d2 = flat(points[i + 1] - points[i])
		if d1.Magnitude > 1 and d2.Magnitude > 1 and d1.Unit:Dot(d2.Unit) < math.cos(math.rad(obcfg.ShortcutBend or 22)) then
			local a = groundAt(points[i - 1]:Lerp(points[i], 0.45))
			local b = groundAt(points[i]:Lerp(points[i + 1], 0.55))
			local sc = buildShortcut(courseFolder, a, b, i)
			if sc then
				table.insert(course.Shortcuts, sc)
				table.insert(course.Ditches, sc)
			end
		end
	end
end

local function humanoidOf(r)
	local c = charOf(r)
	return c and c:FindFirstChildOfClass("Humanoid"), c
end

local function setMod(r, key, mult)
	local hum = humanoidOf(r)
	if hum then
		Adapter.setMoveModifier(hum, key, mult)
	end
end

local function clearExtras(r)
	setMod(r, "Gallop", nil)
	setMod(r, "Stumble", nil)
	setMod(r, "Carrot", nil)
	setMod(r, "CatchUp", nil)
	setMod(r, "Water", nil)
	setMod(r, "Ditch", nil)
	r.Wet = nil
	r.DitchSlow = nil
	local c = charOf(r)
	if c then
		c:SetAttribute("RacePeace", nil)
		c:SetAttribute("HorseStamina", nil)
		c:SetAttribute("HorseWinded", nil)
		c:SetAttribute("Galloping", nil)
	end
end
RaceService.clearExtras = clearExtras

local function initRacer(r)
	r.Stamina = 100
	r.Sprinting = false
	r.Winded = false
	r.Galloping = false
	r.RestAt = 0
	r.Splits = {}
	r.LastPos = nil
	r.JumpPlan = {}
	r.NextReturn = 0
	r.Seg, r.SegT, r.ProgressNow = 1, 0, 0
	r.ObHit = {}
end

function RaceService.setGallop(player, on)
	local r = racers[player]
	if r and phase == "Racing" and not r.Finished then
		r.Galloping = on == true
	end
end

function RaceService.returnToGate(player)
	local r = racers[player]
	if not r or phase ~= "Racing" or r.Finished or now() < (r.NextReturn or 0) then
		return
	end
	local character = charOf(r)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	r.NextReturn = now() + (cfg.ReturnCooldown or 8)
	local lastIndex = 0
	local pts = course.Route or {}
	local seg = r.Seg or 1
	local from = pts[seg] and pts[seg]:Lerp(pts[seg + 1] or pts[seg], r.SegT or 0) or course.Start
	from = groundAt(from)
	local to = pts[seg + 1] or course.Gates[1] or from
	local facing = flat(to - from)
	facing = facing.Magnitude > 0.1 and facing.Unit or course.StartFacing
	standAt(character, from + facing * 4, facing)
	root.Anchored = true
	character:SetAttribute("RaceAnchored", true)
	r.LastPos = nil
	local penalty = cfg.ReturnPenalty or 3
	send(player, "Returned", { Gate = lastIndex, Penalty = penalty })
	task.delay(penalty, function()
		if root.Parent and character:GetAttribute("RaceAnchored") then
			root.Anchored = false
			character:SetAttribute("RaceAnchored", nil)
		end
	end)
end

local function progressOf(r)
	if r.Finished then
		return 1
	end
	return r.ProgressNow or 0
end

local function stepRider(key, r, dt, t)
	local hum, character = humanoidOf(r)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root then
		return
	end
	local speed = flat(root.AssemblyLinearVelocity).Magnitude
	if r.Jockey then
		local jc = cfg.Jockey or {}
		local stretch = r.ProgressNow or 0
		if stretch >= (jc.SprintFrom or 0.85) and (r.Sprinting or r.Stamina >= (jc.SprintAbove or 40)) and not r.Winded then
			r.Sprinting = r.Stamina > 3
			r.Galloping = r.Sprinting
		elseif r.Galloping and r.Stamina < (jc.StopBelow or 18) then
			r.Galloping = false
		elseif not r.Galloping and r.Stamina > (jc.GallopAbove or 55) then
			r.Galloping = true
		end
		r.CarrotTarget = nil
		if r.Stamina < (jc.CarrotBelow or 55) then
			local gate = nextPoint(r)
			local ahead = gate and flat(gate - root.Position)
			local best, bestD
			for _, carrot in ipairs(course.Carrots or {}) do
				if t >= carrot.ReadyAt then
					local off = flat(carrot.Pos - root.Position)
					local d = off.Magnitude
					if d <= (jc.CarrotReach or 35) and (not ahead or ahead.Magnitude < 1 or off:Dot(ahead) > 0) and (not bestD or d < bestD) then
						best, bestD = carrot, d
					end
				end
			end
			r.CarrotTarget = best and best.Pos or nil
		end
		local lead = 0
		for _, other in pairs(racers) do
			if other ~= r and not other.Finished then
				lead = math.max(lead, other.ProgressNow or 0)
			elseif other.Finished then
				lead = 1
			end
		end
		local behind = (lead - (r.ProgressNow or 0)) * (course.StageLength or 600)
		r.CatchUpOn = behind > (jc.CatchUpBehind or 110)
		setMod(r, "CatchUp", r.CatchUpOn and (jc.CatchUp or 1.08) or nil)
		r.FightTarget = nil
		if stageIndex >= (jc.FightFromStage or 2) and not character:GetAttribute("RaceAnchored") then
			local best, bestD, bestRoot
			local g = r.Grudge
			if g and t < g.Until and g.Char and g.Char.Parent then
				local gr = g.Char:FindFirstChild("HumanoidRootPart")
				local gh = g.Char:FindFirstChildOfClass("Humanoid")
				if gr and gh and gh.Health > 0 then
					local d = (gr.Position - root.Position).Magnitude
					if d <= (jc.GrudgeRange or 40) then
						best, bestD, bestRoot = g.Char, d, gr
					end
				end
			elseif g then
				r.Grudge = nil
			end
			if not best and r.Brawler then
				for _, other in pairs(racers) do
					if other ~= r and other.Jockey and not other.Finished then
						local oc = charOf(other)
						local orr = oc and oc:FindFirstChild("HumanoidRootPart")
						local oh = oc and oc:FindFirstChildOfClass("Humanoid")
						if orr and oh and oh.Health > 0 then
							local d = (orr.Position - root.Position).Magnitude
							if d <= (jc.SeekRange or 18) and (not bestD or d < bestD) then
								best, bestD, bestRoot = oc, d, orr
							end
						end
					end
				end
			end
			if best then
				r.FightTarget = bestRoot
				if bestD <= (jc.FightRange or 9) and t >= (r.NextFight or 0) then
					local fe = jc.FightEvery or { 2.5, 4.5 }
					r.NextFight = t + rng:NextNumber(fe[1], fe[2])
					local away = flat(bestRoot.Position - root.Position)
					away = away.Magnitude > 0.1 and away.Unit or root.CFrame.RightVector
					local targetName = best.Name
					local tp = PlayersService:GetPlayerFromCharacter(best)
					Adapter.dealHit(r.BotPlayer, best, { Damage = jc.Damage or 6, Stun = jc.Stun or 0.45, Knockback = jc.Knockback or 26, Direction = away, Position = bestRoot.Position, Source = "JockeyWhip" })
					broadcast("JockeyWhip", { From = root.Position, To = bestRoot.Position, Name = r.Name, Target = tp and tp.DisplayName or targetName, TargetUserId = tp and tp.UserId or nil })
				end
			end
		end
	end
	local galloping = r.Galloping and not r.Winded and r.Stamina > 0 and speed > 4 and not character:GetAttribute("RaceAnchored")
	local jcfg = r.Jockey and (cfg.Jockey or {}) or nil
	if galloping then
		r.Stamina = math.max(0, r.Stamina - (gcfg.Drain or 18) * dt * (jcfg and jcfg.StaminaDrain or 1))
		r.RestAt = t + (gcfg.RegenDelay or 0.8)
		if r.Stamina <= 0 then
			r.Winded = true
			galloping = false
			if r.Player then
				send(r.Player, "Winded", {})
			end
		end
	elseif t >= (r.RestAt or 0) then
		r.Stamina = math.min(100, r.Stamina + (gcfg.Regen or 11) * dt * (jcfg and jcfg.StaminaRegen or 1))
		if r.Winded and r.Stamina >= (gcfg.WindedUntil or 40) then
			r.Winded = false
			if r.Player then
				send(r.Player, "Recovered", {})
			end
		end
	end
	setMod(r, "Gallop", galloping and (gcfg.Speed or 1.35) or nil)
	local wet = RaceMap.inWater(root.Position)
	if wet ~= (r.Wet or false) then
		r.Wet = wet
		setMod(r, "Water", wet and ((cfg.Map and cfg.Map.WaterSlow) or 0.45) or nil)
	end
	if r.Jockey then
		local mult = (cfg.HorseSpeed or 3.2) * (r.Skill or 1)
		if galloping then
			mult = mult * (gcfg.Speed or 1.35)
		end
		if (r.CarrotUntil or 0) > t then
			mult = mult * (ccfg.Boost or 1.2)
		end
		if r.CatchUpOn then
			mult = mult * ((cfg.Jockey or {}).CatchUp or 1.08)
		end
		if (r.StumbleUntil or 0) > t then
			mult = mult * (hucfg.StumbleSlow or 0.4)
		end
		if r.Wet then
			mult = mult * ((cfg.Map and cfg.Map.WaterSlow) or 0.45)
		end
		if r.DitchSlow then
			mult = mult * r.DitchSlow
		end
		if Adapter.isStunned and Adapter.isStunned(character) then
			mult = mult * ((Adapter.Settings and Adapter.Settings.StunWalkSpeedMultiplier) or 0.15)
		end
		local want = 16 * mult
		if math.abs(hum.WalkSpeed - want) > 0.5 then
			hum.WalkSpeed = want
		end
		local v = root.AssemblyLinearVelocity
		local fv = flat(v)
		if fv.Magnitude > want * 1.25 + 8 then
			local capped = fv.Unit * want
			root.AssemblyLinearVelocity = Vector3.new(capped.X, v.Y, capped.Z)
		end
		if t >= (r.NextOwner or 0) and not root.Anchored then
			r.NextOwner = t + 2
			pcall(function()
				root:SetNetworkOwner(nil)
			end)
		end
	end
	character:SetAttribute("Galloping", galloping or nil)
	character:SetAttribute("HorseStamina", math.floor(r.Stamina + 0.5))
	character:SetAttribute("HorseWinded", r.Winded or nil)
	for _, carrot in ipairs(course.Carrots or {}) do
		if t >= carrot.ReadyAt and flat(root.Position - carrot.Pos).Magnitude <= (ccfg.Radius or 7) and math.abs(root.Position.Y - carrot.Pos.Y) < 12 then
			carrot.ReadyAt = t + (ccfg.Respawn or 10)
			for _, p in ipairs(carrot.Parts) do
				p.Transparency = 1
			end
			task.delay(ccfg.Respawn or 10, function()
				for _, p in ipairs(carrot.Parts) do
					if p.Parent then
						p.Transparency = 0
					end
				end
			end)
			r.Stamina = math.min(100, r.Stamina + (ccfg.Refill or 45))
			if r.Winded and r.Stamina >= (gcfg.WindedUntil or 40) then
				r.Winded = false
			end
			local token = {}
			r.CarrotToken = token
			setMod(r, "Carrot", ccfg.Boost or 1.2)
			r.CarrotUntil = t + (ccfg.BoostTime or 1.5)
			task.delay(ccfg.BoostTime or 1.5, function()
				if r.CarrotToken == token then
					setMod(r, "Carrot", nil)
				end
			end)
			broadcast("Carrot", { Position = carrot.Pos, Name = r.Name })
			if r.Player then
				send(r.Player, "CarrotYou", { Stamina = math.floor(r.Stamina) })
			end
		end
	end
	local pos = root.Position
	for hi, h in ipairs(course.Hurdles or {}) do
		local along = (pos - h.Pos):Dot(h.Dir)
		local side = math.abs((pos - h.Pos):Dot(h.Right))
		if r.Jockey and along < -3 and along > -16 and side <= h.Half + 2 and not r.JumpPlan[hi] then
			r.JumpPlan[hi] = rng:NextNumber() < (hucfg.JockeyMiss or 0.15) and "Miss" or "Jump"
			if r.JumpPlan[hi] == "Jump" then
				hum.Jump = true
			end
		end
		if r.LastPos then
			local before = (r.LastPos - h.Pos):Dot(h.Dir)
			if before < 0 and along >= 0 and side <= h.Half then
				local height = pos.Y - h.Pos.Y
				if height < (hucfg.Clearance or 4.2) then
					r.Stamina = math.max(0, r.Stamina - (hucfg.StumbleStamina or 20))
					local token = {}
					r.StumbleToken = token
					setMod(r, "Stumble", hucfg.StumbleSlow or 0.4)
					r.StumbleUntil = t + (hucfg.StumbleTime or 1.2)
					task.delay(hucfg.StumbleTime or 1.2, function()
						if r.StumbleToken == token then
							setMod(r, "Stumble", nil)
						end
					end)
					broadcast("Stumble", { Position = h.Pos + h.Right * (pos - h.Pos):Dot(h.Right), Name = r.Name })
					if r.Player then
						send(r.Player, "StumbleYou", {})
					end
				else
					r.Stamina = math.min(100, r.Stamina + (hucfg.ClearStamina or 5))
					if r.Player then
						send(r.Player, "Cleared", {})
					end
				end
			end
		end
	end
	local inDitch
	for di, d in ipairs(course.Ditches or {}) do
		local rel = pos - d.Pos
		local along = rel:Dot(d.Dir)
		local side = math.abs(rel:Dot(d.Right))
		if r.Jockey and along < -2 and along > -(d.Depth + 14) and side <= d.Half and not r.JumpPlan["d" .. di] then
			r.JumpPlan["d" .. di] = rng:NextNumber() < (obcfg.JockeyMiss or 0.12) and "Miss" or "Jump"
			if r.JumpPlan["d" .. di] == "Jump" then
				hum.Jump = true
			end
		end
		if math.abs(along) <= d.Depth and side <= d.Half and pos.Y - d.Pos.Y < 4.5 then
			inDitch = d
		end
	end
	if (inDitch and inDitch.Slow) ~= r.DitchSlow then
		r.DitchSlow = inDitch and inDitch.Slow or nil
		setMod(r, "Ditch", r.DitchSlow)
		if inDitch and r.Player then
			send(r.Player, inDitch.Kind == "Quicksand" and "Quicksand" or "Splash", {})
		end
	end
	for oi, o in ipairs(course.Obstacles or {}) do
		if flat(pos - o.Pos).Magnitude <= o.Half - 1 and t >= (r.ObHit and r.ObHit[oi] or 0) then
			r.ObHit = r.ObHit or {}
			r.ObHit[oi] = t + 3
			local token = {}
			r.StumbleToken = token
			setMod(r, "Stumble", hucfg.StumbleSlow or 0.4)
			r.StumbleUntil = t + (hucfg.StumbleTime or 1.2)
			r.Stamina = math.max(0, r.Stamina - (hucfg.StumbleStamina or 20))
			task.delay(hucfg.StumbleTime or 1.2, function()
				if r.StumbleToken == token then
					setMod(r, "Stumble", nil)
				end
			end)
			broadcast("Stumble", { Position = pos, Name = r.Name })
			if r.Player then
				send(r.Player, "StumbleYou", {})
			end
		end
	end
	r.LastPos = pos
	r.ProgressNow = routeProgress(r, pos)
end

local function recordFinish(r)
	local player = r.Player
	if not player then
		return false, nil
	end
	local best = player:GetAttribute("RaceBest")
	local newRecord = typeof(best) ~= "number" or r.Time < best
	if newRecord then
		player:SetAttribute("RaceBest", math.floor(r.Time * 10 + 0.5) / 10)
	end
	if r.Place == 1 then
		player:SetAttribute("RaceWins", (player:GetAttribute("RaceWins") or 0) + 1)
	end
	return newRecord, best
end

function RaceService.join(player)
	if phase ~= "Entry" or racers[player] then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	racers[player] = { Player = player, Name = player.DisplayName, UserId = player.UserId, Next = 1 }
	initRacer(racers[player])
	player:SetAttribute("RaceEntered", true)
	send(player, "Joined", { Ends = entryEnds })
	broadcast("Entrants", { Count = racerCount(true) })
end

local function out(key, reason)
	local r = racers[key]
	if not r then
		return
	end
	racers[key] = nil
	clearExtras(r)
	if r.Player then
		r.Player:SetAttribute("RaceEntered", nil)
		dismount(r.Player.Character)
		bringHome(r.Player.Character)
		send(r.Player, "Out", { Reason = reason })
		broadcast("Entrants", { Count = racerCount(true) })
	elseif r.Model then
		local model = r.Model
		task.delay(3, function()
			model:Destroy()
		end)
	end
end

function RaceService.leave(player)
	local r = racers[player]
	if not r then
		return
	end
	if phase == "Entry" then
		out(player, "You left the race.")
	elseif not r.Finished then
		out(player, "You pulled out of the race.")
	end
end

local JOCKEY_SILKS = {
	Color3.fromRGB(200, 50, 50), Color3.fromRGB(50, 90, 200), Color3.fromRGB(240, 200, 60),
	Color3.fromRGB(60, 160, 90), Color3.fromRGB(150, 70, 170), Color3.fromRGB(240, 140, 50),
}

local function spawnJockey(index)
	local names = cfg.NPCNames or { "Jockey" }
	local name = names[((index - 1) % #names) + 1]
	local desc = Instance.new("HumanoidDescription")
	local silk = JOCKEY_SILKS[((index - 1) % #JOCKEY_SILKS) + 1]
	desc.HeadColor = Color3.fromRGB(226, 186, 150)
	desc.LeftArmColor = silk
	desc.RightArmColor = silk
	desc.TorsoColor = silk
	desc.LeftLegColor = Color3.fromRGB(235, 230, 220)
	desc.RightLegColor = Color3.fromRGB(235, 230, 220)
	local ok, model = pcall(function()
		return PlayersService:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		return nil
	end
	model.Name = "Jockey: " .. name
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = "Jockey: " .. name
	humanoid.MaxHealth = cfg.NPCHealth or 120
	humanoid.Health = humanoid.MaxHealth
	model:SetAttribute("RaceJockey", true)
	model.Parent = workspace
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root.SetNetworkOwner then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
	local skill = cfg.NPCSkill or { 0.8, 0.95 }
	local r = { Jockey = true, Model = model, Name = "Jockey: " .. name, UserId = -500 - index, Next = 1, Skill = skill[1] + rng:NextNumber() * (skill[2] - skill[1]) }
	initRacer(r)
	local jc = cfg.Jockey or {}
	r.Lane = (((index - 1) % 5) - 2) * (jc.Lane or 4) / 2
	r.Defender = index <= (jc.Defenders or 3) 
	r.Brawler = not r.Defender and rng:NextNumber() < (jc.Brawlers or 0.5) 
	local attrs = {}
	r.BotPlayer = {
		Name = r.Name, DisplayName = r.Name, UserId = r.UserId, Character = model, Neutral = true, IsBot = true,
		GetAttribute = function(_, k)
			return attrs[k]
		end,
		SetAttribute = function(_, k, v)
			attrs[k] = v
		end,
	}
	humanoid.Died:Connect(function()
		for key, rr in pairs(racers) do
			if rr == r then
				out(key, "down")
			end
		end
	end)
	return r
end

local function runJockey(key, r)
	local model = r.Model
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end
	local path
	pcall(function()
		path = PathfindingService:CreatePath({ AgentRadius = 3, AgentHeight = 9, AgentCanJump = true, WaypointSpacing = 10 })
	end)
	local waypoints, wi, forGate
	local lastPos, lastProgress = root.Position, now()
	local function step()
		if phase ~= "Racing" or racers[key] ~= r or r.Finished or humanoid.Health <= 0 or not model.Parent then
			return
		end
		local gate = nextPoint(r)
		if not gate then
			return
		end
		if forGate ~= (r.Seg or 1) then
			forGate = r.Seg or 1
			waypoints, wi = nil, 1
			if path and not useMap() then
				local ok = pcall(function()
					path:ComputeAsync(root.Position, gate)
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					waypoints, wi = path:GetWaypoints(), 2
				end
			end
		end
		local target = gate
		local jc = cfg.Jockey or {}
		if r.CarrotTarget then
			humanoid:MoveTo(r.CarrotTarget)
			task.delay(0.2, step)
			return
		end
		if r.FightTarget and r.FightTarget.Parent then
			local ahead = flat(gate - r.FightTarget.Position)
			humanoid:MoveTo(r.FightTarget.Position + (ahead.Magnitude > 0.1 and ahead.Unit * 4 or Vector3.new()))
			task.delay(0.2, step)
			return
		end
		if useMap() then
			local toGate = flat(gate - root.Position)
			local dir = toGate.Magnitude > 0.1 and toGate.Unit or course.StartFacing
			target = gate + dir:Cross(Vector3.new(0, 1, 0)) * (r.Lane or 0)
			local nextG = (course.Route or {})[(r.Seg or 1) + 2]
			if nextG and toGate.Magnitude < 35 then
				local on = flat(nextG - gate)
				if on.Magnitude > 0.1 then
					target = gate + on.Unit * (jc.CornerCut or 12)
				end
			end
		end
		do
			local toT = flat(target - root.Position)
			local len = toT.Magnitude
			if len > 0.1 then
				local dir = toT / len
				for _, o in ipairs(course.Obstacles or {}) do
					local rel = flat(o.Pos - root.Position)
					local along = rel:Dot(dir)
					if along > 0 and along < math.min(len, 45) then
						local sideways = rel - dir * along
						if sideways.Magnitude < o.Half + 3 then
							local right = dir:Cross(Vector3.new(0, 1, 0))
							local away = -(o.Side or 1)
							target = o.Pos + o.Right * away * (o.Half + 6) + dir * 6
							local _ = right
							break
						end
					end
				end
			end
		end
		if waypoints and waypoints[wi] then
			target = waypoints[wi].Position
			local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
			if flat.Magnitude < 7 then
				if waypoints[wi].Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				wi = wi + 1
				target = waypoints[wi] and waypoints[wi].Position or gate
			end
		end
		humanoid:MoveTo(target)
		if (root.Position - lastPos).Magnitude > 4 then
			lastPos, lastProgress = root.Position, now()
		elseif now() - lastProgress > 1.5 then
			humanoid.Jump = true
			if now() - lastProgress > 3.5 then
				local dir = Vector3.new(gate.X - root.Position.X, 0, gate.Z - root.Position.Z)
				dir = dir.Magnitude > 0.1 and dir.Unit or course.StartFacing
				standAt(model, root.Position + dir * 12, dir)
				lastPos, lastProgress = root.Position, now()
				forGate = nil
			end
		end
		task.delay(0.2, step)
	end
	step()
end

local function openEntry()
	if cfg.Map and cfg.Map.Enabled ~= false and RaceMap.building then
		nextEntryAt = now() + 5 
		return
	end
	phase = "Entry"
	racers, finishOrder, winnerAt = {}, {}, nil
	buildCourse(1)
	entryEnds = now() + (cfg.EntryTime or 45)
	nextEntryAt = now() + (cfg.Every or 600)
	if startPrompt then
		startPrompt.Enabled = true
	end
	setAttr("SpinRacePhase", "Entry")
	setAttr("SpinRaceEntryEnds", entryEnds)
	setAttr("SpinRaceNext", nextEntryAt)
	broadcast("EntryOpen", { Ends = entryEnds })
end


local function cleanup()
	for key, r in pairs(racers) do
		clearExtras(r)
		if r.Player then
			task.delay(4, function()
				if r.Player.Parent then
					bringHome(r.Player.Character)
				end
			end)
			r.Player:SetAttribute("RaceEntered", nil)
			local character = r.Player.Character
			if character and character:GetAttribute("RaceOnFoot") then
				dismount(character)
			end
			if character and character:FindFirstChild("RaceHorse") then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local root = character:FindFirstChild("HumanoidRootPart")
				if root and character:GetAttribute("RaceAnchored") then
					root.Anchored = false
					character:SetAttribute("RaceAnchored", nil)
				end
				if humanoid then
					Adapter.setMoveModifier(humanoid, "Horse", hcfg.RideSpeed or 2.8)
				end
				character:SetAttribute("Riding", "Ride")
			end
		elseif r.Model then
			local model = r.Model
			task.delay(2, function()
				model:Destroy()
			end)
		end
		racers[key] = nil
	end
	racers, finishOrder, winnerAt = {}, {}, nil
	phase = nil
	setAttr("SpinRacePhase", nil)
	setAttr("SpinRaceGoAt", nil)
	setAttr("SpinRaceStart", nil)
	setAttr("SpinRaceStage", nil)
	setAttr("SpinRaceStageName", nil)
	setAttr("SpinRaceNextStageAt", nil)
	stageIndex = 0
	if courseFolder then
		courseFolder:Destroy()
		courseFolder = nil
	end
	if startPrompt then
		startPrompt.Enabled = false
	end
end

local startStage 

local function lineUp()
	local list = {}
	for key, r in pairs(racers) do
		table.insert(list, { Key = key, R = r })
	end
	table.sort(list, function(a, b)
		local pa, pb = a.R.Player and 0 or 1, b.R.Player and 0 or 1
		if pa ~= pb then
			return pa < pb
		end
		return (a.R.Points or 0) > (b.R.Points or 0)
	end)
	local facing, right = course.StartFacing, course.Right
	local cols = cfg.GridColumns or 4
	for i, e in ipairs(list) do
		local col = (i - 1) % cols
		local row = math.floor((i - 1) / cols)
		local spot = course.Start - facing * (row * (cfg.GridRowGap or 7) + 3) + right * ((col - (cols - 1) / 2) * (cfg.GridSpacing or 4.5))
		local character = charOf(e.R)
		if character then
			local onFoot = runsOnFoot(character)
			if onFoot ~= (character:GetAttribute("RaceOnFoot") == true) or (not onFoot and not character:FindFirstChild("RaceHorse")) or character:GetAttribute("Riding") ~= "Race" then
				local look = e.R.Player and lookFor(e.R.Player) or e.R.Look or randomLook()
				e.R.Look = e.R.Look or look
				mount(character, look, (cfg.HorseSpeed or 3.2) * (e.R.Skill or 1), "Race")
			else
				local hum = character:FindFirstChildOfClass("Humanoid")
				if hum then
					local speed = (cfg.HorseSpeed or 3.2) * (e.R.Skill or 1)
					Adapter.setMoveModifier(hum, "Horse", onFoot and footSpeed(character, speed) or speed)
				end
			end
			standAt(character, spot, facing)
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				root.Anchored = true
				character:SetAttribute("RaceAnchored", true)
			end
		end
	end
	return #list
end

local function startRace()
	if startPrompt then
		startPrompt.Enabled = false
	end
	for key, r in pairs(racers) do
		local player = r.Player
		local h = player and player.Parent and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then
			racers[key] = nil
			if player then
				player:SetAttribute("RaceEntered", nil)
			end
		end
	end
	if racerCount(true) == 0 then
		broadcast("Cancelled", { Reason = "Nobody entered the Steel Ball Run this time." })
		cleanup()
		return
	end
	for i = 1, cfg.NPCRacers or 0 do
		local r = spawnJockey(i)
		if r then
			racers[r] = r
		end
	end
	for _, r in pairs(racers) do
		r.Points = 0
		r.TotalTime = 0
		r.StagesDone = 0
		r.StageWins = 0
	end
	startStage(1)
end

startStage = function(index)
	stageIndex = index
	if index > 1 then
		buildCourse(index)
	end
	finishOrder, winnerAt = {}, nil
	for _, r in pairs(racers) do
		r.Next = 1
		r.Finished = false
		r.Place = nil
		r.Time = nil
		local keepPoints, keepTime, keepDone, keepWins, keepLook = r.Points, r.TotalTime, r.StagesDone, r.StageWins, r.Look
		initRacer(r)
		r.Points, r.TotalTime, r.StagesDone, r.StageWins, r.Look = keepPoints, keepTime, keepDone, keepWins, keepLook
	end
	phase = "Countdown"
	setAttr("SpinRacePhase", "Countdown")
	setAttr("SpinRaceStage", index)
	setAttr("SpinRaceStageName", course.StageName)
	local goAt = now() + (cfg.Countdown or 4)
	setAttr("SpinRaceGoAt", goAt)
	local riders = lineUp()
	local peace = index < ((cfg.Jockey or {}).FightFromStage or 2)
	for _, r in pairs(racers) do
		local character = charOf(r)
		if character then
			character:SetAttribute("RacePeace", peace or nil)
		end
	end
	broadcast("Countdown", { GoAt = goAt, Riders = riders, Total = #course.Gates })
	broadcast("Stage", { Index = index, Count = stageCount(), Name = course.StageName, Tagline = course.Tagline, Gates = #course.Gates, Peace = peace, Length = math.floor(course.StageLength or 0), Shortcuts = #(course.Shortcuts or {}) })
	task.delay(cfg.Countdown or 4, function()
		if phase ~= "Countdown" or stageIndex ~= index then
			return
		end
		phase = "Racing"
		raceStart = now()
		setAttr("SpinRacePhase", "Racing")
		setAttr("SpinRaceStart", raceStart)
		for key, r in pairs(racers) do
			local character = charOf(r)
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				root.Anchored = false
				character:SetAttribute("RaceAnchored", nil)
			end
			if r.Jockey then
				if root then
					pcall(function()
						root:SetNetworkOwner(nil)
					end)
				end
				task.spawn(runJockey, key, r)
			end
		end
		broadcast("Go", { Total = #course.Gates, Stage = index })
	end)
end

local function overall()
	local list = {}
	for _, r in pairs(racers) do
		table.insert(list, r)
	end
	table.sort(list, function(a, b)
		if (a.Points or 0) ~= (b.Points or 0) then
			return (a.Points or 0) > (b.Points or 0)
		end
		return (a.TotalTime or 1e9) < (b.TotalTime or 1e9)
	end)
	local rows = {}
	for i, r in ipairs(list) do
		rows[i] = { Name = r.Name, UserId = r.UserId, Place = i, Points = r.Points or 0, Time = r.TotalTime or 0, Stages = r.StagesDone or 0, Jockey = r.Jockey }
	end
	return rows, list
end

local function endRace(reason)
	local rows, list = overall()
	local playerPlace = 0
	for i, r in ipairs(list) do
		if r.Player and (r.StagesDone or 0) > 0 then
			playerPlace = playerPlace + 1
			local prizes = cfg.Prizes or { 500, 250, 150 }
			local prize = prizes[playerPlace] or cfg.FinishPrize or 50
			pay(r.Player, prize)
			rows[i].Prize = prize
			if i == 1 then
				r.Player:SetAttribute("RaceWins", (r.Player:GetAttribute("RaceWins") or 0) + 1)
				if cfg.WinnerCorpsePart ~= false then
					local ok, C = pcall(function()
						return __require("CorpseService")
					end)
					local root = r.Player.Character and r.Player.Character:FindFirstChild("HumanoidRootPart")
					if ok and C and C.summon and root then
						local at = root.Position + root.CFrame.LookVector * 6
						if RaceMap.contains(root.Position) then
							local spawn = workspace:FindFirstChild("SBRSpawn", true) or workspace:FindFirstChildWhichIsA("SpawnLocation", true)
							at = (spawn and spawn.Position or origin() + Vector3.new(0, 0, 150)) + Vector3.new(0, 0, -10)
						end
						local _, name = C.summon(at)
						rows[i].Part = name
					end
				end
			end
			local newRecord, oldBest = false, r.Player:GetAttribute("RaceBest")
			if (r.StagesDone or 0) >= stageCount() then
				newRecord = typeof(oldBest) ~= "number" or r.TotalTime < oldBest
				if newRecord then
					r.Player:SetAttribute("RaceBest", math.floor(r.TotalTime * 10 + 0.5) / 10)
				end
			end
			send(r.Player, "Record", { Time = r.TotalTime, NewRecord = newRecord, OldBest = oldBest, Wins = r.Player:GetAttribute("RaceWins") or 0, Place = i, Points = r.Points, Prize = prize, Part = rows[i].Part, AllStages = (r.StagesDone or 0) >= stageCount() })
		end
	end
	broadcast("Results", { List = rows, Reason = reason, Final = true })
	cleanup()
end

local function endStage(reason)
	if phase ~= "Racing" then
		return
	end
	local pts = cfg.StagePoints or { 100, 70, 50, 40, 30, 25, 20, 15, 10, 5 }
	local stageRows = {}
	for i, r in ipairs(finishOrder) do
		local got = pts[i] or 0
		r.Points = (r.Points or 0) + got
		table.insert(stageRows, { Name = r.Name, UserId = r.UserId, Place = i, Time = r.Time, Points = got, Jockey = r.Jockey })
	end
	local rows = overall()
	broadcast("StageResults", { Index = stageIndex, Count = stageCount(), Name = course.StageName, List = stageRows, Overall = rows, Reason = reason })
	if stageIndex >= stageCount() or racerCount(true) == 0 then
		phase = "Rest"
		setAttr("SpinRacePhase", "Rest")
		task.delay(2.5, function()
			endRace(racerCount(true) == 0 and "Every rider dropped out." or "The Steel Ball Run is over!")
		end)
		return
	end
	phase = "Rest"
	setAttr("SpinRacePhase", "Rest")
	setAttr("SpinRaceNextStageAt", now() + (cfg.StageRest or 6))
	local nextIndex = stageIndex + 1
	task.delay(cfg.StageRest or 6, function()
		if phase == "Rest" and stageIndex == nextIndex - 1 then
			startStage(nextIndex)
		end
	end)
end

local function finish(r)
	table.insert(finishOrder, r)
	r.Finished = true
	r.Place = #finishOrder
	r.Time = now() - raceStart
	r.TotalTime = (r.TotalTime or 0) + r.Time
	r.StagesDone = (r.StagesDone or 0) + 1
	local pts = (cfg.StagePoints or {})[r.Place] or 0
	local prize = 0
	if r.Place == 1 then
		winnerAt = now()
		r.StageWins = (r.StageWins or 0) + 1
		if r.Player then
			prize = cfg.StageWinnerCash or 50
			pay(r.Player, prize)
		end
	end
	clearExtras(r)
	if r.Player then
		local character = r.Player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and character:FindFirstChild("RaceHorse") then
			Adapter.setMoveModifier(humanoid, "Horse", hcfg.RideSpeed or 2.8)
		elseif humanoid and character:GetAttribute("RaceOnFoot") then
			Adapter.setMoveModifier(humanoid, "Horse", footSpeed(character, hcfg.RideSpeed or 2.8))
		end
	end
	broadcast("Finished", { Name = r.Name, UserId = r.UserId, Place = r.Place, Time = r.Time, Prize = prize, Points = pts, Stage = stageIndex, StageName = course.StageName, Jockey = r.Jockey })
end

local function standings()
	local list = {}
	for _, r in pairs(racers) do
		local character = charOf(r)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local progress = progressOf(r)
		local dist = root and (1 - progress) * (course.StageLength or 0) or 1e6
		table.insert(list, { Name = r.Name, UserId = r.UserId, Next = r.Next, Place = r.Place, Dist = dist, Jockey = r.Jockey, Progress = progress, Points = r.Points or 0 })
	end
	table.sort(list, function(a, b)
		if a.Place or b.Place then
			return (a.Place or 1e6) < (b.Place or 1e6)
		end
		return a.Progress > b.Progress
	end)
	local rows = {}
	for i, e in ipairs(list) do
		table.insert(rows, { Name = e.Name, UserId = e.UserId, Position = i, Next = e.Next, Finished = e.Place ~= nil, Dist = math.floor(e.Dist), Jockey = e.Jockey, Progress = e.Progress, Points = e.Points })
	end
	return rows
end

local lastStandings = 0
local function tick()
	local t = now()
	if not phase then
		if t >= nextEntryAt then
			openEntry()
		end
		return
	end
	if phase == "Entry" then
		if t >= entryEnds then
			startRace()
		end
		return
	end
	if phase ~= "Racing" then
		return
	end
	local total = #course.Gates
	local activePlayers = 0
	for key, r in pairs(racers) do
		if not r.Finished then
			stepRider(key, r, 0.1, t)
		end
	end
	for key, r in pairs(racers) do
		if not r.Finished then
			local character = charOf(r)
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local gate = course.Gates[r.Next]
			if root and gate then
				if r.Player then
					activePlayers = activePlayers + 1
				end
				local d = (Vector3.new(gate.X, 0, gate.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude
				local jumped = false
				if r.Jockey then
					jumped = r.GatePos ~= nil and (root.Position - r.GatePos).Magnitude > 40
					r.GatePos = root.Position
				end
				if not jumped and d <= (cfg.FinishRadius or 24) and math.abs(root.Position.Y - gate.Y) < 40 and (r.ProgressNow or 0) >= (cfg.FinishNeeds or 0.8) then
					r.Next = r.Next + 1
					if r.Next > total then
						finish(r)
					end
				end
			end
		end
	end
	if t - lastStandings >= 0.5 then
		lastStandings = t
		local list = standings()
		for _, r in pairs(racers) do
			if r.Player then
				send(r.Player, "Standings", { List = list, Total = total, Elapsed = t - raceStart, Stage = stageIndex, Points = r.Points or 0 })
			end
		end
	end
	if activePlayers == 0 then
		endStage(#finishOrder > 0 and "Everyone's in." or "Nobody finished the stage.")
	elseif winnerAt and t - winnerAt >= (cfg.StageGrace or cfg.FinishGrace or 15) then
		endStage("Time's up for the stragglers.")
	elseif t - raceStart >= (cfg.StageTimeLimit or cfg.TimeLimit or 75) then
		endStage("Time's up.")
	end
end

local grudgeHooked = false
local function hookGrudges()
	if grudgeHooked or not Adapter.on then
		return
	end
	grudgeHooked = true
	Adapter.on("Hit", function(attackerPlayer, target)
		if phase ~= "Racing" or not target or not target:GetAttribute("RaceJockey") then
			return
		end
		local attackerChar = attackerPlayer and attackerPlayer.Character
		if not attackerChar or attackerChar == target then
			return
		end
		for _, r in pairs(racers) do
			if r.Jockey and r.Model == target and (r.Defender or r.Brawler) then
				r.Grudge = { Char = attackerChar, Until = now() + ((cfg.Jockey or {}).GrudgeTime or 25) }
			end
		end
	end)
end

function RaceService.init()
	hookGrudges()
	if cfg.Enabled == false and hcfg.Enabled == false then
		return
	end
	Remote = Net.get("Race")
	Remote.OnServerEvent:Connect(function(player, action, on)
		if action == "Join" then
			RaceService.join(player)
		elseif action == "Leave" then
			RaceService.leave(player)
		elseif action == "Horse" then
			RaceService.toggleHorse(player)
		elseif action == "Gallop" then
			RaceService.setGallop(player, on == true)
		elseif action == "Return" then
			RaceService.returnToGate(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		racers[player] = nil
	end)
	local function watchDeath(player, character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			humanoid.Died:Connect(function()
				local r = racers[player]
				if r and phase ~= "Entry" and not r.Finished then
					out(player, "You went down: out of the race.")
				end
			end)
		end
	end
	local function hook(player)
		player.CharacterAdded:Connect(function(c)
			task.spawn(watchDeath, player, c)
		end)
		if player.Character then
			task.spawn(watchDeath, player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in ipairs(Players:GetPlayers()) do
		hook(p)
	end
	if cfg.Enabled == false then
		return 
	end
	if cfg.Map and cfg.Map.Enabled ~= false then
		task.spawn(RaceMap.build)
	end
	RaceService.makeEntryPrompt()
	local first = RunService:IsStudio() and (cfg.StudioFirstAfter or 20) or (cfg.FirstAfter or 120)
	nextEntryAt = now() + first
	setAttr("SpinRaceNext", nextEntryAt)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= 0.1 then
			acc = 0
			tick()
		end
	end)
end

function RaceService.openNow()
	if not phase then
		openEntry()
	end
end

return RaceService
end

__modules["RaidArena"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local RaidArena = {}
local cfg = TuskConfig.Raid or {}
local built

local C = {
	Stone = Color3.fromRGB(64, 58, 70),
	StoneLight = Color3.fromRGB(100, 92, 108),
	Roof = Color3.fromRGB(36, 30, 44),
	Trim = Color3.fromRGB(150, 120, 60),
	Window = Color3.fromRGB(255, 196, 110),
	Carpet = Color3.fromRGB(130, 22, 32),
	Marble = Color3.fromRGB(226, 220, 214),
	MarbleDark = Color3.fromRGB(56, 50, 60),
	Iron = Color3.fromRGB(28, 26, 30),
	Ground = Color3.fromRGB(70, 64, 60),
	Gold = Color3.fromRGB(212, 170, 60),
	Hedge = Color3.fromRGB(40, 70, 46),
	Bone = Color3.fromRGB(200, 196, 200),
}

local function build(origin)
	local model = Instance.new("Model")
	model.Name = "RaidMansion"
	local function part(name, size, cf, color, material, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = CFrame.new(origin) * cf
		p.Color = color or C.Stone
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if props then
			for k, v in pairs(props) do
				p[k] = v
			end
		end
		p.Parent = model
		return p
	end
	local function glow(name, size, cf, range)
		local p = part(name, size, cf, C.Window, Enum.Material.Neon)
		if range then
			local l = Instance.new("PointLight")
			l.Color = C.Window
			l.Range = range
			l.Brightness = 1.4
			l.Parent = p
		end
		return p
	end
	local function cyl(name, length, d, cf, color, material)
		local p = part(name, Vector3.new(length, d, d), cf, color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function at(x, y, z)
		return CFrame.new(x, y, z)
	end

	part("Island", Vector3.new(520, 20, 520), at(0, -10, 40), C.Ground, Enum.Material.Cobblestone)
	part("Drive", Vector3.new(30, 0.4, 210), at(0, 0.2, 100), C.StoneLight, Enum.Material.Pavement)
	for k = -26, 26 do
		local x = k * 9.5
		if math.abs(x) > 22 then
			part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, 230), C.Iron, Enum.Material.Metal)
		end
		part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, -160), C.Iron, Enum.Material.Metal)
	end
	for k = -20, 20 do
		local z = 35 + k * 9.75
		for _, x in ipairs({ -250, 250 }) do
			part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, z), C.Iron, Enum.Material.Metal)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		part("GatePillar", Vector3.new(10, 32, 10), at(sx * 22, 16, 230), C.StoneLight)
		glow("GateLamp", Vector3.new(4, 5, 4), at(sx * 22, 34.5, 230), 50)
	end
	for k = 0, 5 do
		local z = 210 - k * 30
		for _, sx in ipairs({ -1, 1 }) do
			part("LampPost", Vector3.new(1.4, 24, 1.4), at(sx * 22, 12, z), C.Iron, Enum.Material.Metal)
			glow("Lamp", Vector3.new(3, 4, 3), at(sx * 22, 25, z), 40)
			if k % 2 == 1 and not (sx == 1 and k == 1) then 
				part("DeadTree", Vector3.new(4, 40, 4), at(sx * 60, 20, z), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
				part("DeadBranch", Vector3.new(22, 2, 2), at(sx * 66, 30, z) * CFrame.Angles(0, 0, sx * 0.5), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
			end
		end
	end
	local fx, fz = 105, 170
	cyl("FountainRim", 4, 60, at(fx, 2, fz) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
	cyl("FountainWater", 3.6, 56, at(fx, 2.4, fz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(60, 100, 130), Enum.Material.Glass)
	part("Pedestal", Vector3.new(10, 14, 10), at(fx, 7, fz), C.Marble, Enum.Material.Marble)
	part("StatueLegs", Vector3.new(6, 9, 3), at(fx, 18.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueBody", Vector3.new(8, 8, 4), at(fx, 27, fz), C.Gold, Enum.Material.Foil)
	part("StatueHead", Vector3.new(4.4, 4.4, 4.4), at(fx, 33.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx - 5.5, 30, fz) * CFrame.Angles(0, 0, -0.7), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx + 5.5, 31, fz) * CFrame.Angles(0, 0, 2.5), C.Gold, Enum.Material.Foil)
	for k = 0, 17 do
		local gx, gz = -190 + (k % 6) * 14, 60 + math.floor(k / 6) * 22
		part("Tombstone", Vector3.new(6, 8 + (k % 3) * 2, 1.6), at(gx, 4.5, gz) * CFrame.Angles(0, 0, (k % 5 - 2) * 0.05), Color3.fromRGB(120, 116, 124), Enum.Material.Granite)
	end
	for k = 0, 5 do
		part("Hedge", Vector3.new(20, 6, 30), at(110 + (k % 3) * 30, 3, 60 + math.floor(k / 3) * 50), C.Hedge, Enum.Material.Grass)
	end

	local hw, hd, hh = 200, 120, 80
	local zb = -hd 
	for i = 0, 9 do
		for j = 0, 5 do
			part("FloorTile", Vector3.new(20, 1, 20), at(-90 + i * 20, 0.5, zb + 10 + j * 20), (i + j) % 2 == 0 and C.Marble or C.MarbleDark, Enum.Material.Marble)
		end
	end
	part("Carpet", Vector3.new(18, 0.3, 110), at(0, 1.15, -55), C.Carpet, Enum.Material.Fabric)
	part("HallBack", Vector3.new(hw, hh, 6), at(0, hh / 2, zb))
	for _, sx in ipairs({ -1, 1 }) do
		part("HallSide", Vector3.new(6, hh, hd), at(sx * hw / 2, hh / 2, -hd / 2))
		part("HallFront", Vector3.new(hw / 2 - 18, hh, 6), at(sx * (hw / 4 + 9), hh / 2, 0))
		for k = 0, 3 do
			glow("Window", Vector3.new(10, 26, 1), at(sx * (30 + k * 18), 30, 3.2))
			glow("WindowHigh", Vector3.new(10, 14, 1), at(sx * (30 + k * 18), 62, 3.2))
			glow("SideWindow", Vector3.new(1, 26, 10), at(sx * (hw / 2 + 3.2), 30, -20 - k * 26))
		end
	end
	part("HallLintel", Vector3.new(36, hh - 44, 6), at(0, 44 + (hh - 44) / 2, 0))
	part("HallCeiling", Vector3.new(hw + 6, 6, hd + 6), at(0, hh + 3, -hd / 2), C.Roof)
	for _, s in ipairs({ -1, 1 }) do
		local w = Instance.new("WedgePart")
		w.Name = "Roof"
		w.Anchored = true
		w.Size = Vector3.new(hw + 12, 40, hd / 2 + 6)
		w.CFrame = CFrame.new(origin) * at(0, hh + 26, -hd / 2 + s * (hd / 4 + 1.5)) * CFrame.Angles(0, s == 1 and math.pi or 0, 0)
		w.Color = C.Roof
		w.Material = Enum.Material.Slate
		w.Parent = model
	end
	cyl("RoseWindow", 1.2, 26, at(0, 60, 3.4) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 40, 50), Enum.Material.Neon)
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 3 do
			cyl("Column", hh - 6, 7, at(sx * 60, (hh - 6) / 2 + 1, -18 - k * 26) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
		end
	end
	local by = 34
	part("Balcony", Vector3.new(hw - 12, 3, 26), at(0, by, zb + 16), C.StoneLight, Enum.Material.Marble)
	part("BalconyRail", Vector3.new(hw - 12, 6, 1.4), at(0, by + 4.5, zb + 29), C.Trim, Enum.Material.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 16 do
			part("GrandStair", Vector3.new(22, 2.2, 5), at(sx * 82, 1.6 + k * 2.05, -20 - k * 4.6), C.Carpet, Enum.Material.Fabric)
		end
	end
	part("ThroneSeat", Vector3.new(14, 4, 12), at(0, by + 3.5, zb + 12), C.Carpet, Enum.Material.Fabric)
	part("ThroneBack", Vector3.new(16, 26, 3), at(0, by + 15, zb + 5), C.Gold, Enum.Material.Foil)
	part("ThroneCrest", Vector3.new(7, 7, 2), at(0, by + 30, zb + 5) * CFrame.Angles(0, 0, math.pi / 4), C.Gold, Enum.Material.Foil)
	for _, x in ipairs({ -50, 0, 50 }) do
		part("Chain", Vector3.new(0.6, 14, 0.6), at(x, hh - 7, -55), C.Iron, Enum.Material.Metal)
		local ch = part("Chandelier", Vector3.new(16, 2, 16), at(x, hh - 15, -55), C.Trim, Enum.Material.Metal)
		local l = Instance.new("PointLight")
		l.Color = C.Window
		l.Range = 60
		l.Brightness = 1.6
		l.Parent = ch
		for k = 0, 7 do
			local a = k / 8 * math.pi * 2
			glow("Candle", Vector3.new(0.8, 2.4, 0.8), at(x + math.cos(a) * 7.5, hh - 12.8, -55 + math.sin(a) * 7.5))
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			part("PortraitFrame", Vector3.new(1, 18, 14), at(sx * (hw / 2 - 3.6), 22, -30 - k * 30), C.Trim, Enum.Material.Metal)
			part("Portrait", Vector3.new(1.1, 15, 11), at(sx * (hw / 2 - 3.7), 22, -30 - k * 30), k % 2 == 0 and Color3.fromRGB(70, 40, 60) or Color3.fromRGB(40, 50, 70), Enum.Material.Fabric)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ 0, zb }) do
			part("Tower", Vector3.new(36, 140, 36), at(sx * (hw / 2 + 14), 70, z), C.Stone)
			for k = 0, 5 do
				local s = 40 - k * 7
				part("Spire", Vector3.new(s, 9, s), at(sx * (hw / 2 + 14), 144 + k * 9, z), C.Roof)
			end
			for y = 20, 120, 25 do
				glow("TowerWindow", Vector3.new(6, 12, 1), at(sx * (hw / 2 + 14), y, z + 18.2))
			end
		end
	end
	cyl("Clock", 2, 28, at(hw / 2 + 14, 100, 19.5) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(236, 226, 196), Enum.Material.SmoothPlastic)
	part("ClockHand", Vector3.new(1.2, 11, 0.6), at(hw / 2 + 14, 105, 20.8), C.Iron, Enum.Material.Metal)
	part("ClockHand", Vector3.new(9, 1.2, 0.6), at(hw / 2 + 18, 100, 20.8), C.Iron, Enum.Material.Metal)
	for k = 0, 3 do
		part("Step", Vector3.new(60 - k * 6, 1.2, 8), at(0, 0.6 + k * 1.2, 22 - k * 5), C.StoneLight)
	end
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	model.Parent = workspace
	return model
end

local T = {
	Sand = Color3.fromRGB(222, 176, 112),
	SandDark = Color3.fromRGB(196, 150, 92),
	Ballast = Color3.fromRGB(150, 128, 104),
	Tie = Color3.fromRGB(96, 66, 42),
	Rail = Color3.fromRGB(70, 70, 76),
	Mesa = Color3.fromRGB(190, 96, 58),
	MesaDark = Color3.fromRGB(150, 70, 44),
	Mountain = Color3.fromRGB(110, 104, 84),
	Iron = Color3.fromRGB(30, 30, 34),
	Wheel = Color3.fromRGB(150, 30, 30),
	Car = Color3.fromRGB(120, 72, 40),
	CarDark = Color3.fromRGB(84, 50, 30),
	Roof = Color3.fromRGB(60, 74, 56),
	Window = Color3.fromRGB(255, 214, 140),
	Brass = Color3.fromRGB(214, 170, 70),
	Canvas = Color3.fromRGB(236, 230, 214),
	Wood = Color3.fromRGB(110, 78, 50),
	Tree = Color3.fromRGB(70, 52, 40),
	Scrub = Color3.fromRGB(120, 130, 70),
	Red = Color3.fromRGB(190, 30, 40),
	White = Color3.fromRGB(240, 240, 236),
	Blue = Color3.fromRGB(30, 50, 120),
}

local function trackX(z)
	return math.sin(z / 260) * 46
end
local function trackCF(origin, z, y)
	local x = trackX(z)
	local dx = math.cos(z / 260) * 46 / 260 
	local here = origin + Vector3.new(x, y, z)
	return CFrame.lookAt(here, here + Vector3.new(dx, 0, 1))
end
RaidArena.trackX = trackX

local function buildTrain(origin)
	local model = Instance.new("Model")
	model.Name = "RaidTrain"
	local function part(name, size, cf, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color or T.Sand
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local function at(x, y, z)
		return CFrame.new(origin + Vector3.new(x, y, z))
	end
	local cyl = Enum.PartType.Cylinder

	part("Desert", Vector3.new(1000, 20, 1000), at(0, -10, 0), T.Sand, Enum.Material.Sand)
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		part("Dune", Vector3.new(90, 6, 50), at(math.cos(a) * 300, 1, math.sin(a) * 300) * CFrame.Angles(0, a, 0.04), T.SandDark, Enum.Material.Sand)
	end
	for z = -460, 460, 3 do
		local cf = trackCF(origin, z, 0)
		part("Ballast", Vector3.new(10, 0.5, 3.1), cf * CFrame.new(0, 0.2, 0), T.Ballast, Enum.Material.Pebble)
		part("Tie", Vector3.new(8, 0.4, 1.3), cf * CFrame.new(0, 0.62, 0), T.Tie, Enum.Material.Wood)
		for _, sx in ipairs({ -2.6, 2.6 }) do
			part("Rail", Vector3.new(0.45, 0.5, 3.05), cf * CFrame.new(sx, 1.05, 0), T.Rail, Enum.Material.Metal)
		end
	end

	local function onTrack(z, y, x)
		return trackCF(origin, z, y) * CFrame.new(x or 0, 0, 0)
	end
	local function wheels(z0, length)
		for _, dz in ipairs({ -length / 2 + 2.5, length / 2 - 2.5 }) do
			for _, sx in ipairs({ -2.6, 2.6 }) do
				part("Wheel", Vector3.new(0.6, 3, 3), onTrack(z0 + dz, 2.6, sx) * CFrame.Angles(0, 0, 0), T.Wheel, Enum.Material.Metal, cyl)
			end
		end
	end
	local lz = -70
	part("Boiler", Vector3.new(18, 6.4, 6.4), onTrack(lz - 2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Iron, Enum.Material.Metal, cyl)
	part("BoilerBand", Vector3.new(0.5, 6.8, 6.8), onTrack(lz - 6, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Brass, Enum.Material.Metal, cyl)
	part("BoilerBand", Vector3.new(0.5, 6.8, 6.8), onTrack(lz + 2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Brass, Enum.Material.Metal, cyl)
	part("Smokebox", Vector3.new(1.6, 6.8, 6.8), onTrack(lz - 11.2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(20, 20, 22), Enum.Material.Metal, cyl)
	local stack = part("Smokestack", Vector3.new(2.4, 7, 2.4), onTrack(lz - 9, 13), T.Iron, Enum.Material.Metal)
	part("StackTop", Vector3.new(4.2, 1.6, 4.2), onTrack(lz - 9, 17.2), T.Iron, Enum.Material.Metal)
	part("Dome", Vector3.new(3, 2.4, 3), onTrack(lz - 1, 11.4), T.Brass, Enum.Material.Metal)
	part("Headlamp", Vector3.new(2, 2, 1.4), onTrack(lz - 12.4, 11.6), T.Window, Enum.Material.Neon)
	part("Cab", Vector3.new(8, 8, 7), onTrack(lz + 10, 9), T.CarDark, Enum.Material.Wood)
	part("CabRoof", Vector3.new(9, 0.6, 8.4), onTrack(lz + 10, 13.3), T.Iron, Enum.Material.Metal)
	part("CabWindow", Vector3.new(8.1, 2.2, 2.4), onTrack(lz + 9, 10.6), T.Window, Enum.Material.Neon)
	part("Frame", Vector3.new(7, 1.2, 28), onTrack(lz, 3.6), T.Iron, Enum.Material.Metal)
	local cow = Instance.new("WedgePart")
	cow.Name = "Cowcatcher"
	cow.Anchored = true
	cow.Size = Vector3.new(7, 3, 4)
	cow.CFrame = onTrack(lz - 15.5, 2.4) * CFrame.Angles(0, math.pi, 0)
	cow.Color = T.Wheel
	cow.Material = Enum.Material.Metal
	cow.Parent = model
	for k = 0, 2 do
		for _, sx in ipairs({ -3.4, 3.4 }) do
			part("DriveWheel", Vector3.new(0.6, 5.2, 5.2), onTrack(lz - 4 + k * 5.4, 3.4, sx), T.Wheel, Enum.Material.Metal, cyl)
		end
	end
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Color = ColorSequence.new(Color3.fromRGB(230, 226, 220), Color3.fromRGB(150, 146, 140))
	smoke.Size = NumberSequence.new(2, 9)
	smoke.Transparency = NumberSequence.new(0.2, 1)
	smoke.Lifetime = NumberRange.new(3, 5)
	smoke.Rate = 6
	smoke.Speed = NumberRange.new(6, 9)
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Acceleration = Vector3.new(4, 1, 6)
	smoke.Parent = stack
	local tz = lz + 22
	part("Tender", Vector3.new(7.4, 5, 12), onTrack(tz, 5.6), T.Iron, Enum.Material.Metal)
	part("Coal", Vector3.new(6.6, 1.4, 10), onTrack(tz, 8.6), Color3.fromRGB(24, 22, 22), Enum.Material.Slate)
	wheels(tz, 12)
	local function car(z0, presidential)
		local len = 30
		part("CarBody", Vector3.new(8, 7, len), onTrack(z0, 7.5), presidential and T.CarDark or T.Car, Enum.Material.Wood)
		part("CarTrim", Vector3.new(8.2, 0.5, len + 0.2), onTrack(z0, 4.4), T.Brass, Enum.Material.Metal)
		part("CarRoof", Vector3.new(9, 1, len + 3), onTrack(z0, 11.5), T.Roof, Enum.Material.Wood)
		part("Clerestory", Vector3.new(5, 1.2, len), onTrack(z0, 12.6), T.Roof, Enum.Material.Wood)
		for k = 0, 7 do
			local wz = z0 - len / 2 + 2.6 + k * 3.55
			for _, sx in ipairs({ -4.05, 4.05 }) do
				part("CarWindow", Vector3.new(0.2, 2.6, 2), onTrack(wz, 8.4, sx), T.Window, Enum.Material.Neon)
			end
		end
		part("CarFrame", Vector3.new(7, 1, len), onTrack(z0, 3.4), T.Iron, Enum.Material.Metal)
		wheels(z0, len)
		for _, e in ipairs({ -1, 1 }) do
			part("Platform", Vector3.new(8, 0.6, 3), onTrack(z0 + e * (len / 2 + 1.5), 4.2), T.Wood, Enum.Material.Wood)
			part("Railing", Vector3.new(8, 2.6, 0.3), onTrack(z0 + e * (len / 2 + 2.9), 5.8), T.Brass, Enum.Material.Metal)
		end
		if presidential then
			local fz = z0 + len / 2 + 3
			part("FlagPole", Vector3.new(0.3, 9, 0.3), onTrack(fz, 9.8, 3.6), T.Brass, Enum.Material.Metal)
			for k = 0, 6 do
				part("FlagStripe", Vector3.new(0.12, 0.6, 5), onTrack(fz + 2.6, 13.8 - k * 0.6, 3.6), k % 2 == 0 and T.Red or T.White, Enum.Material.Fabric)
			end
			part("FlagCanton", Vector3.new(0.14, 2.4, 2.2), onTrack(fz + 1.3, 13.1, 3.6), T.Blue, Enum.Material.Fabric)
			part("PresidentialCrest", Vector3.new(0.3, 2.4, 2.4), onTrack(z0, 8.4, 4.2) * CFrame.Angles(0, 0, math.pi / 2), T.Brass, Enum.Material.Metal, cyl)
		end
	end
	car(tz + 23, false)
	car(tz + 57, false)
	car(tz + 91, true)

	local rocks = {
		{ -220, -260, 70, 46, 60 }, { 160, -300, 90, 64, 40 }, { 280, -120, 40, 70, 46 },
		{ -300, 40, 60, 38, 60 }, { 260, 160, 50, 52, 40 }, { -180, 260, 70, 30, 50 },
		{ 120, 330, 40, 80, 40 }, { -60, -380, 120, 34, 50 }, { 360, 300, 36, 44, 36 },
	}
	for i, m in ipairs(rocks) do
		local x, z, w, h, d = m[1], m[2], m[3], m[4], m[5]
		part("Mesa", Vector3.new(w, h, d), at(x, h / 2, z), T.Mesa, Enum.Material.Sandstone)
		part("MesaCap", Vector3.new(w + 6, 4, d + 6), at(x, h + 2, z), T.MesaDark, Enum.Material.Sandstone)
		part("MesaBase", Vector3.new(w + 18, 8, d + 14), at(x, 4, z) * CFrame.Angles(0, i, 0), T.MesaDark, Enum.Material.Sandstone)
	end
	for _, s in ipairs({ -1, 1 }) do
		local w = Instance.new("WedgePart")
		w.Name = "Mountain"
		w.Anchored = true
		w.Size = Vector3.new(420, 120, 110)
		w.CFrame = CFrame.new(origin + Vector3.new(0, 60, -470 + s * 55)) * CFrame.Angles(0, s == 1 and math.pi or 0, 0)
		w.Color = T.Mountain
		w.Material = Enum.Material.Rock
		w.Parent = model
	end
	for k = 0, 15 do
		local z = -420 + k * 56
		local side = k % 2 == 0 and 1 or -1
		local x = trackX(z) + side * (22 + (k % 3) * 9)
		part("DeadTree", Vector3.new(1.6, 22, 1.6), at(x, 11, z), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(10, 1, 1), at(x + side * 3, 17, z) * CFrame.Angles(0, 0, side * 0.6), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(8, 0.8, 0.8), at(x - side * 2, 20, z) * CFrame.Angles(0, 0.8, -side * 0.7), T.Tree, Enum.Material.Wood)
		part("Scrub", Vector3.new(5, 2.4, 5), at(x - side * 8, 1.2, z + 12), T.Scrub, Enum.Material.Grass)
	end
	for i, z in ipairs({ -40, -12 }) do
		local x = trackX(z) - 26 - i * 3
		part("WagonBed", Vector3.new(6, 2, 11), at(x, 3, z), T.Wood, Enum.Material.Wood)
		part("WagonCover", Vector3.new(11, 7.4, 7.4), at(x, 5.8, z) * CFrame.Angles(0, math.pi / 2, 0), T.Canvas, Enum.Material.Fabric, cyl)
		for _, dz in ipairs({ -4, 4 }) do
			for _, sx in ipairs({ -3.3, 3.3 }) do
				part("WagonWheel", Vector3.new(0.5, 4, 4), at(x + sx, 2, z + dz), T.Wood, Enum.Material.Wood, cyl)
			end
		end
		part("Barrel", Vector3.new(2.4, 2, 2), at(x + 6, 1, z + 2), T.Wood, Enum.Material.Wood, cyl)
	end
	local sun = part("SettingSun", Vector3.new(2, 120, 120), at(0, 40, -495) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(255, 170, 70), Enum.Material.Neon, cyl)
	sun.CanCollide = false
	sun.CastShadow = false
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	model.Parent = workspace
	return model
end

local builtTrain
local function trainSpots()
	local origin = cfg.TrainOrigin or Vector3.new(-6000, 0, -3000)
	if not builtTrain or not builtTrain.Parent then
		builtTrain = workspace:FindFirstChild("RaidTrain") or buildTrain(origin)
	end
	local function row(i, n, z, facingZ)
		local back = math.ceil(n / 2)
		local front = n - back
		local x0 = trackX(z)
		if i <= back then
			return origin + Vector3.new(x0 + (i - (back + 1) / 2) * 6, 4, z), "Back"
		end
		local j = i - back
		return origin + Vector3.new(x0 + (j - (front + 1) / 2) * 6, 4, z + facingZ * 5), "Front"
	end
	local bossZ = 135
	return {
		Kind = "Train",
		Center = origin,
		Facing = Vector3.new(0, 0, -1),
		Entrance = function(i, n)
			return row(i, n, 230, -1)
		end,
		LineupCenter = origin + Vector3.new(trackX(230), 0, 230),
		Boss = origin + Vector3.new(trackX(bossZ), 5, bossZ), 
		AllyStart = origin + Vector3.new(trackX(215) + 8, 4, 215),
		Graveyard = origin + Vector3.new(trackX(60) + 18, 4, 60), 
		Victory = function(i, n)
			return row(i, n, 160, 1)
		end,
		VictoryCenter = origin + Vector3.new(trackX(160), 0, 160),
		Model = builtTrain,
	}
end

function RaidArena.ensure(kind)
	if kind == "Train" then
		return trainSpots()
	end
	local origin = cfg.ArenaOrigin or Vector3.new(-6000, 0, 0)
	if not built or not built.Parent then
		local old = workspace:FindFirstChild("RaidMansion")
		built = old or build(origin)
	end
	local function row(i, n, z, facingZ)
		local back = math.ceil(n / 2)
		local front = n - back
		if i <= back then
			return origin + Vector3.new((i - (back + 1) / 2) * 6, 4, z), "Back"
		end
		local j = i - back
		return origin + Vector3.new((j - (front + 1) / 2) * 6, 4, z + facingZ * 5), "Front"
	end
	return {
		Kind = "Mansion",
		Center = origin,
		LineupCenter = origin + Vector3.new(0, 0, 175),
		VictoryCenter = origin + Vector3.new(0, 0, -30),
		Facing = Vector3.new(0, 0, -1), 
		Entrance = function(i, n)
			return row(i, n, 175, -1)
		end,
		Boss = origin + Vector3.new(0, 5, -60),
		AllyStart = origin + Vector3.new(0, 4, 34), 
		Graveyard = origin + Vector3.new(-155, 4, 80),
		Victory = function(i, n)
			return row(i, n, -30, 1)
		end,
		Model = built,
	}
end

return RaidArena
end

__modules["RaidBoss"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local RaidBoss = {}

local COL = {
	Skin = Color3.fromRGB(242, 228, 214),
	Vest = Color3.fromRGB(34, 74, 52),
	VestDark = Color3.fromRGB(22, 48, 34),
	Legs = Color3.fromRGB(28, 28, 34),
	Hair = Color3.fromRGB(255, 214, 92),
	HairDark = Color3.fromRGB(222, 170, 52),
	Gold = Color3.fromRGB(232, 186, 64),
	Eye = Color3.fromRGB(255, 30, 40),
	Cape = Color3.fromRGB(140, 16, 28),
	Frost = Color3.fromRGB(170, 220, 255),
	Blood = Color3.fromRGB(200, 10, 30),
}
RaidBoss.Look = { Skin = COL.Skin, Torso = COL.Vest, Legs = COL.Legs }

local function cfgBoss()
	return (TuskConfig.Raid or {}).Boss or {}
end

local function scaleOf(model)
	local ok, s = pcall(function()
		return model:GetScale()
	end)
	return (ok and type(s) == "number" and s > 0) and s or 1
end

local function piece(model, k, partName, name, size, offset, color, material, props)
	local base = model:FindFirstChild(partName)
	if not base then
		return nil
	end
	local p = Instance.new("Part")
	p.Name = "Boss" .. name
	p.Size = size * k
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CFrame = base.CFrame * (CFrame.new(offset.Position * k) * (offset - offset.Position))
	if props then
		for key, v in pairs(props) do
			p[key] = v
		end
	end
	local w = Instance.new("WeldConstraint")
	w.Part0 = base
	w.Part1 = p
	w.Parent = p
	p.Parent = model
	return p
end

function RaidBoss.dress(model)
	local k = scaleOf(model)
	for _, acc in ipairs(model:GetChildren()) do
		if acc:IsA("Accessory") then
			acc:Destroy()
		end
	end
	local neon = Enum.Material.Neon
	piece(model, k, "Head", "Hair", Vector3.new(1.3, 0.5, 1.3), CFrame.new(0, 0.52, 0.06), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "HairBack", Vector3.new(1.32, 1.1, 0.45), CFrame.new(0, 0.1, 0.56), COL.Hair, Enum.Material.Fabric)
	for i, x in ipairs({ -0.42, 0, 0.42 }) do
		piece(model, k, "Head", "Spike" .. i, Vector3.new(0.34, 0.75, 0.34), CFrame.new(x, 0.7, 0.42) * CFrame.Angles(-0.7, 0, x * 0.6), COL.HairDark, Enum.Material.Fabric)
	end
	piece(model, k, "Head", "BangL", Vector3.new(0.3, 0.6, 0.18), CFrame.new(-0.36, 0.2, -0.62) * CFrame.Angles(0, 0, 0.25), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "BangR", Vector3.new(0.3, 0.6, 0.18), CFrame.new(0.36, 0.2, -0.62) * CFrame.Angles(0, 0, -0.25), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "Band", Vector3.new(1.26, 0.16, 1.26), CFrame.new(0, 0.3, 0), COL.Gold, Enum.Material.Metal)
	piece(model, k, "Head", "BandHeart", Vector3.new(0.28, 0.28, 0.08), CFrame.new(0, 0.32, -0.64) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	for _, x in ipairs({ -0.2, 0.2 }) do
		local eye = piece(model, k, "Head", "Eye", Vector3.new(0.18, 0.08, 0.05), CFrame.new(x, 0.06, -0.6), COL.Eye, neon)
		if eye then
			local l = Instance.new("PointLight")
			l.Name = "EyeLight"
			l.Color = COL.Eye
			l.Range = 4 * k
			l.Brightness = 2
			l.Parent = eye
		end
	end
	piece(model, k, "UpperTorso", "Collar", Vector3.new(1.6, 0.55, 1.15), CFrame.new(0, 0.95, 0.05), COL.VestDark, Enum.Material.Fabric)
	piece(model, k, "UpperTorso", "Trim", Vector3.new(0.14, 1.5, 0.06), CFrame.new(0, 0, -0.53), COL.Gold, Enum.Material.Metal)
	piece(model, k, "UpperTorso", "ChestHeart", Vector3.new(0.42, 0.42, 0.08), CFrame.new(0, 0.25, -0.56) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	piece(model, k, "LowerTorso", "Belt", Vector3.new(2.04, 0.3, 1.08), CFrame.new(0, 0.1, 0), COL.Gold, Enum.Material.Metal)
	for _, side in ipairs({ "Left", "Right" }) do
		piece(model, k, side .. "LowerLeg", "Knee", Vector3.new(0.55, 0.55, 0.1), CFrame.new(0, 0.45, -0.52) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
		piece(model, k, side .. "UpperArm", "Shoulder", Vector3.new(1.12, 0.32, 1.12), CFrame.new(0, 0.35, 0), COL.VestDark, Enum.Material.Fabric)
	end
	piece(model, k, "UpperTorso", "Cape", Vector3.new(2.3, 4.4, 0.12), CFrame.new(0, -1.3, 0.62) * CFrame.Angles(0.12, 0, 0), COL.Cape, Enum.Material.Fabric)
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then
		local mist = Instance.new("ParticleEmitter")
		mist.Name = "BossMist"
		mist.Color = ColorSequence.new(COL.Blood)
		mist.LightEmission = 0.6
		mist.Transparency = NumberSequence.new(0.6, 1)
		mist.Size = NumberSequence.new(1.5 * k, 3 * k)
		mist.Lifetime = NumberRange.new(0.8, 1.4)
		mist.Rate = 10
		mist.Speed = NumberRange.new(1, 3)
		mist.SpreadAngle = Vector2.new(180, 180)
		mist.Parent = root
		local light = Instance.new("PointLight")
		light.Name = "BossGlow"
		light.Color = COL.Blood
		light.Range = 14 * k
		light.Brightness = 1.2
		light.Parent = root
	end
	model:SetAttribute("RaidBossLook", "VampireDio")
end

function RaidBoss.enrage(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local mist = root and root:FindFirstChild("BossMist")
	if mist then
		mist.Rate = 34
	end
	local glow = root and root:FindFirstChild("BossGlow")
	if glow then
		glow.Brightness = 3
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d.Name == "EyeLight" then
			d.Brightness = 5
			d.Range = d.Range * 2
		end
	end
	model:SetAttribute("Enraged", true)
end

local function fxPart(props, life)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	for key, v in pairs(props) do
		p[key] = v
	end
	p.Parent = workspace
	task.delay(life or 0.5, function()
		p:Destroy()
	end)
	return p
end

local function grow(part, time, goal)
	local ok, TweenService = pcall(function()
		return game:GetService("TweenService")
	end)
	if ok and TweenService and TweenService.Create and TweenInfo then
		TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
end

local function shout(model, text, color)
	local head = model and model:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "BossLine"
	bb.Size = UDim2.fromOffset(380, 46)
	bb.StudsOffset = Vector3.new(0, 4.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 160
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0
	t.Parent = bb
	bb.Parent = head
	task.delay(1.6, function()
		bb:Destroy()
	end)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function toSegment(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (a + ab * t - p).Magnitude
end
RaidBoss.toSegment = toSegment

function RaidBoss.attack(targets, hit, lock)
	local c = cfgBoss()
	return function(bot, target, dist, aim)
		local now = os.clock()
		local model = bot.Model
		local root = model and model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		bot.Moves = bot.Moves or { Eyes = now + 3, Freeze = now + 5, Drain = now + 7 }
		local rate = model:GetAttribute("Enraged") and (c.EnragedCooldown or 0.65) or 1
		local k = scaleOf(model)
		local M = bot.Moves

		if dist <= (c.FreezeRange or 13) and now >= M.Freeze then
			M.Freeze = now + (c.FreezeEvery or 9) * rate
			local windup = c.FreezeWindup or 0.8
			lock(bot, windup + 0.4)
			shout(model, "VAPORIZATION FREEZING!", COL.Frost)
			local radius = c.FreezeRadius or 14
			local ground = root.Position - Vector3.new(0, 2.6 * k, 0)
			local warn = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 2, 2), CFrame = CFrame.new(ground) * CFrame.Angles(0, 0, math.pi / 2), Color = COL.Frost, Transparency = 0.5 }, windup + 0.1)
			grow(warn, windup, { Size = Vector3.new(0.2, radius * 2, radius * 2) })
			task.delay(windup, function()
				if not model.Parent then
					return
				end
				local burst = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(root.Position), Color = COL.Frost, Transparency = 0.3, Material = Enum.Material.Ice }, 0.6)
				grow(burst, 0.4, { Size = Vector3.new(radius * 2, radius * 2, radius * 2), Transparency = 1 })
				for _, ch in ipairs(targets()) do
					local r2 = ch:FindFirstChild("HumanoidRootPart")
					if r2 and (flat(r2.Position) - flat(root.Position)).Magnitude <= radius then
						hit(bot, ch, { Damage = c.FreezeDamage or 20, Stun = c.FreezeStun or 1.8, Knockback = 0, Direction = r2.Position - root.Position, Position = r2.Position, Source = "VampireFreeze" })
						local ice = fxPart({ Size = Vector3.new(3, 5.5, 3), CFrame = r2.CFrame, Color = COL.Frost, Transparency = 0.45, Material = Enum.Material.Ice }, c.FreezeStun or 1.8)
						ice.Name = "FrozenIce"
					end
				end
			end)
			return true
		end

		if dist <= (c.DrainRange or 26) and dist > 6 and now >= M.Drain then
			M.Drain = now + (c.DrainEvery or 11) * rate
			lock(bot, 1.1)
			shout(model, "YOUR BLOOD IS MINE!", COL.Blood)
			local trail = fxPart({ Size = Vector3.new(0.6 * k, 0.6 * k, dist), CFrame = CFrame.lookAt((root.Position + tr.Position) / 2, tr.Position), Color = COL.Blood, Transparency = 0.4 }, 0.35)
			grow(trail, 0.3, { Transparency = 1 })
			task.delay(0.35, function()
				if not model.Parent or not target.Parent or not tr.Parent then
					return
				end
				local to = tr.Position - flat(tr.Position - root.Position).Unit * 3
				model:PivotTo(CFrame.lookAt(to, Vector3.new(tr.Position.X, to.Y, tr.Position.Z)))
				if hit(bot, target, { Damage = c.DrainDamage or 22, Stun = 1, Knockback = 0, Direction = tr.Position - root.Position, Position = tr.Position, Source = "VampireDrain" }) then
					local hum = bot.Humanoid
					if hum and hum.Health > 0 then
						hum.Health = math.min(hum.MaxHealth, hum.Health + (c.DrainHeal or 50))
					end
					for i = 1, 6 do
						local drop = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(tr.Position + Vector3.new(math.random() - 0.5, math.random(), math.random() - 0.5) * 2), Color = COL.Blood }, 0.5)
						grow(drop, 0.45, { CFrame = CFrame.new(root.Position + Vector3.new(0, 1, 0)), Transparency = 1 })
					end
				end
			end)
			return true
		end

		if dist <= (c.EyesRange or 70) and dist > 8 and now >= M.Eyes then
			M.Eyes = now + (c.EyesEvery or 7) * rate
			local windup = c.EyesWindup or 0.75
			lock(bot, windup + 0.5)
			shout(model, "SPACE RIPPER STINGY EYES!", COL.Eye)
			local head = model:FindFirstChild("Head")
			local from = head and head.Position or root.Position
			local dir = (tr.Position - from).Unit
			local length = c.EyesLength or 80
			local to = from + dir * length
			local mid = (flat(from) + flat(to)) / 2 + Vector3.new(0, tr.Position.Y - 2.8, 0)
			fxPart({ Size = Vector3.new(1.2, 0.1, length), CFrame = CFrame.lookAt(mid, mid + flat(dir)), Color = COL.Eye, Transparency = 0.55 }, windup)
			task.delay(windup, function()
				if not model.Parent then
					return
				end
				for _, side in ipairs({ -0.25, 0.25 }) do
					local offset = (head and head.CFrame.RightVector or Vector3.new(1, 0, 0)) * side * k
					local beam = fxPart({ Size = Vector3.new(0.3 * k, 0.3 * k, length), CFrame = CFrame.lookAt(from + offset + dir * length / 2, to + offset), Color = COL.Eye }, 0.3)
					grow(beam, 0.28, { Transparency = 1 })
				end
				for _, ch in ipairs(targets()) do
					local r2 = ch:FindFirstChild("HumanoidRootPart")
					if r2 and toSegment(r2.Position, from, to) <= (c.EyesWidth or 3) then
						hit(bot, ch, { Damage = c.EyesDamage or 28, Stun = 0.6, Knockback = 30, Direction = dir, Position = r2.Position, Unblockable = false, Source = "VampireEyes" })
					end
				end
			end)
			return true
		end
		return false
	end
end

local V = {
	Red = Color3.fromRGB(196, 32, 44),
	White = Color3.fromRGB(244, 244, 240),
	Blue = Color3.fromRGB(34, 56, 132),
	Pink = Color3.fromRGB(240, 120, 190),
	Sky = Color3.fromRGB(120, 170, 255),
	Gold = Color3.fromRGB(255, 214, 110),
}

local function vcfg()
	return (TuskConfig.Raid or {}).Valentine or {}
end

local function flagAt(position, facing, life, scale)
	scale = scale or 1
	local model = Instance.new("Model")
	model.Name = "D4CFlag"
	local base = CFrame.lookAt(position, position + facing)
	local function p(size, cf, color, material)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Size = size * scale
		part.CFrame = base * CFrame.new(cf.Position * scale)
		part.Color = color
		part.Material = material or Enum.Material.Fabric
		part.Parent = model
		return part
	end
	p(Vector3.new(0.3, 9, 0.3), CFrame.new(-2.6, 1.5, 0), Color3.fromRGB(214, 170, 70), Enum.Material.Metal)
	for k = 0, 6 do
		p(Vector3.new(5, 0.55, 0.12), CFrame.new(0, 5.4 - k * 0.55, 0), k % 2 == 0 and V.Red or V.White)
	end
	p(Vector3.new(2.2, 2.2, 0.14), CFrame.new(-1.3, 4.8, 0), V.Blue)
	model.Parent = workspace
	task.delay(life or 1.5, function()
		model:Destroy()
	end)
	return model
end

local function sparkle(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "WorldMotes"
	motes.Color = ColorSequence.new(V.Sky, V.Pink)
	motes.LightEmission = 1
	motes.Size = NumberSequence.new(0.35, 0)
	motes.Lifetime = NumberRange.new(0.8, 1.4)
	motes.Rate = 14
	motes.Speed = NumberRange.new(1, 3)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.Parent = root
	local light = Instance.new("PointLight")
	light.Name = "BossGlow"
	light.Color = V.Sky
	light.Range = 12
	light.Brightness = 1
	light.Parent = root
end

local Valentine = {}
Valentine.Look = nil 

function Valentine.dress(model)
	sparkle(model)
	model:SetAttribute("RaidBossLook", "Valentine")
end

function Valentine.enrage(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local motes = root and root:FindFirstChild("WorldMotes")
	if motes then
		motes.Rate = 40
	end
	model:SetAttribute("Enraged", true)
end

function Valentine.attack(ctx)
	return function(targets, hit, lock)
		local c = vcfg()
		return function(bot, target, dist, aim)
			local now = os.clock()
			local model = bot.Model
			local root = model and model:FindFirstChild("HumanoidRootPart")
			local tr = target and target:FindFirstChild("HumanoidRootPart")
			if not root or not tr then
				return false
			end
			bot.Moves = bot.Moves or { Hop = now + 4, Clones = now + 9, Love = now + 6 }
			local M = bot.Moves
			local rate = model:GetAttribute("Enraged") and (c.EnragedCooldown or 0.65) or 1
			local hum = bot.Humanoid
			local frac = hum and hum.Health / math.max(1, hum.MaxHealth) or 1

			if frac <= 0.66 and now >= M.Love then
				M.Love = now + (c.LoveTrainEvery or 18) * rate
				local time = c.LoveTrainTime or 5
				lock(bot, 0.6)
				shout(model, "LOVE TRAIN!", V.Gold)
				model:SetAttribute("LoveTrainKeep", c.LoveTrainKeep or 0.2)
				local shell = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = root.CFrame, Color = V.Gold, Transparency = 0.55, Material = Enum.Material.ForceField }, time)
				grow(shell, 0.4, { Size = Vector3.new(11, 11, 11) })
				local weld = Instance.new("WeldConstraint")
				shell.Anchored = false
				shell.Massless = true
				weld.Part0 = root
				weld.Part1 = shell
				weld.Parent = shell
				local beam = fxPart({ Size = Vector3.new(2, 200, 2), CFrame = CFrame.new(root.Position + Vector3.new(0, 100, 0)), Color = V.Gold, Transparency = 0.5 }, time)
				beam.Anchored = false
				beam.Massless = true
				local w2 = Instance.new("WeldConstraint")
				w2.Part0 = root
				w2.Part1 = beam
				w2.Parent = beam
				task.delay(time, function()
					if model.Parent then
						model:SetAttribute("LoveTrainKeep", nil)
					end
				end)
				return true
			end

			if now >= M.Clones and ctx and ctx.Spawn then
				M.Clones = now + (c.ClonesEvery or 16) * rate
				lock(bot, 1.2)
				shout(model, "DOJYAAAN~", V.Sky)
				local count = c.ClonesCount or 2
				for k = 1, count do
					local side = (k % 2 == 0) and 1 or -1
					local spot = root.Position + root.CFrame.RightVector * side * (5 + k) - root.CFrame.LookVector * 2
					flagAt(spot - Vector3.new(0, 2.5, 0), root.CFrame.LookVector, 1.4, 1.2)
					task.delay(0.8, function()
						if model.Parent then
							ctx.Spawn(spot)
						end
					end)
				end
				return true
			end

			if dist <= (c.HopRange or 45) and dist > 5 and now >= M.Hop then
				M.Hop = now + (c.HopEvery or 8) * rate
				local windup = c.HopWindup or 0.8
				lock(bot, windup + 0.5)
				shout(model, "D4C!", V.Pink)
				local look = tr.CFrame.LookVector
				local behind = tr.Position - Vector3.new(look.X, 0, look.Z).Unit * 3.5
				flagAt(behind - Vector3.new(0, 2.5, 0), Vector3.new(look.X, 0, look.Z).Unit, windup + 0.8, 1)
				flagAt(root.Position - Vector3.new(0, 2.5, 0), root.CFrame.LookVector, windup + 0.2, 1)
				task.delay(windup, function()
					if not model.Parent or not target.Parent or not tr.Parent then
						return
					end
					local l2 = tr.CFrame.LookVector
					local spot = tr.Position - Vector3.new(l2.X, 0, l2.Z).Unit * 3
					model:PivotTo(CFrame.lookAt(spot, Vector3.new(tr.Position.X, spot.Y, tr.Position.Z)))
					hit(bot, target, { Damage = c.HopDamage or 26, Stun = 0.8, Knockback = 34, Direction = tr.Position - spot, Position = tr.Position, Source = "D4CFlagHop" })
					local flash = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(tr.Position), Color = V.Pink, Transparency = 0.3 }, 0.5)
					grow(flash, 0.4, { Size = Vector3.new(10, 10, 10), Transparency = 1 })
				end)
				return true
			end
			return false
		end
	end
end
RaidBoss.Valentine = Valentine

function RaidBoss.forRaid(id, ctx)
	if id == "Valentine" then
		local make = Valentine.attack(ctx)
		return { Look = Valentine.Look, dress = Valentine.dress, enrage = Valentine.enrage, attack = make }
	end
	return { Look = RaidBoss.Look, dress = RaidBoss.dress, enrage = RaidBoss.enrage, attack = RaidBoss.attack }
end

return RaidBoss
end

__modules["RaidService"] = function()


local Players = game:GetService("Players")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")

local RaidService = {}
local GYRO_LOOK, dressGyro, gyroAttack 
local cfg = TuskConfig.Raid or {}
local S
local Remote
local parties = {} 
local partyOf = {} 
local raid 
local StandBots

local DEFAULT_LIST = {
	{ Id = "Dio", Name = "DIO'S MANSION", Boss = "VAMPIRE DIO", Who = "Dio", Arena = "Mansion", Ally = "Jonathan", AllyName = "JONATHAN JOESTAR", Minion = "Zombie", Tagline = "VAMPIRE DIO AWAITS", Reward = 400, Achievement = "The End?" },
}
local function raidList()
	return cfg.List or DEFAULT_LIST
end
local function raidDef(id)
	for _, d in ipairs(raidList()) do
		if d.Id == id then
			return d
		end
	end
	return raidList()[1]
end
RaidService.raidDef = raidDef

local function now()
	return workspace:GetServerTimeNow()
end

local function standBots()
	if StandBots == nil then
		local ok, mod = pcall(function()
			return __require("StandBots")
		end)
		StandBots = ok and mod or false
	end
	return StandBots or nil
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

local function tell(player, reason)
	if S and S.tell then
		S.tell(player, "Denied", { Reason = reason })
	end
end

local function listOf(party)
	local out = {}
	local n = #party.Members
	local back = math.ceil(n / 2)
	for i, p in ipairs(party.Members) do
		table.insert(out, { UserId = p.UserId, Name = p.DisplayName, Leader = p == party.Leader, Row = i <= back and "Back" or "Front" })
	end
	return out
end

local function sendLobby(party)
	local invited = {}
	for p, expires in pairs(party.Invited) do
		if expires > now() and p.Parent then
			table.insert(invited, p.UserId)
		end
	end
	for _, p in ipairs(party.Members) do
		send(p, "Lobby", { Leader = party.Leader.UserId, Members = listOf(party), Invited = invited, Busy = raid ~= nil and raid.Party ~= party, InRaid = raid ~= nil and raid.Party == party, Phase = party.Phase or "Lobby", Raid = raidDef(party.Raid).Id })
	end
end

local RaidBossMod
local function raidBoss()
	if RaidBossMod == nil then
		local ok, mod = pcall(function()
			return __require("RaidBoss")
		end)
		RaidBossMod = ok and mod or false
		if not ok then
			warn("[RaidService] RaidBoss: " .. tostring(mod))
		end
	end
	return RaidBossMod or nil
end

local RaidArena
local function arena(kind)
	if RaidArena == nil then
		local ok, mod = pcall(function()
			return __require("RaidArena")
		end)
		RaidArena = ok and mod or false
		if not ok then
			warn("[RaidService] RaidArena: " .. tostring(mod))
		end
	end
	return RaidArena and RaidArena.ensure(kind) or nil
end

local function leave(player)
	local party = partyOf[player]
	if not party then
		return
	end
	partyOf[player] = nil
	for i, p in ipairs(party.Members) do
		if p == player then
			table.remove(party.Members, i)
			break
		end
	end
	send(player, "Closed", {})
	if raid and raid.Party == party then
		raid.Alive[player] = nil
		player:SetAttribute("RaidLocked", nil)
	end
	if #party.Members == 0 then
		parties[party.Leader] = nil
		return
	end
	if party.Leader == player then
		parties[player] = nil
		party.Leader = party.Members[1]
		parties[party.Leader] = party
	end
	sendLobby(party)
end
RaidService.leave = leave

local function create(player)
	if partyOf[player] then
		sendLobby(partyOf[player])
		return partyOf[player]
	end
	local party = { Leader = player, Members = { player }, Invited = {}, Phase = "Lobby", Raid = raidList()[1].Id }
	parties[player] = party
	partyOf[player] = party
	sendLobby(party)
	return party
end
RaidService.create = create

local function invite(leader, target)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Lobby" then
		return
	end
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == leader or partyOf[target] == party then
		return
	end
	if #party.Members >= (cfg.MaxParty or 12) then
		return
	end
	party.Invited[target] = now() + (cfg.InviteTimeout or 30)
	send(target, "Invite", { From = leader.UserId, FromName = leader.DisplayName, Count = #party.Members, Timeout = cfg.InviteTimeout or 30, Raid = raidDef(party.Raid).Id })
	sendLobby(party)
end
RaidService.invite = invite

local function accept(player, leader)
	local party = leader and parties[leader]
	if not party or party.Phase ~= "Lobby" or not party.Invited[player] or party.Invited[player] < now() then
		return
	end
	party.Invited[player] = nil
	if partyOf[player] then
		leave(player)
	end
	table.insert(party.Members, player)
	partyOf[player] = party
	sendLobby(party)
end
RaidService.accept = accept


local function bossAct(def)
	local order = { "Dio", "Diavolo", "Pucci", "Jotaro", "Kira", "Johnny" }
	if def and def.Who then
		table.insert(order, 1, def.Who)
	end
	for _, who in ipairs(order) do
		local act = Registry.StartAct[who]
		if act and S.hasAct and S.hasAct(act) then
			return act, who
		end
	end
	return 1, "Johnny"
end

local function allyAct(def)
	local order = { "Joseph", "Jotaro", "Johnny" }
	if def and def.Ally == "Gyro" then
		order = { "Gyro", "Johnny", "Jotaro" }
	end
	for _, who in ipairs(order) do
		local act = Registry.StartAct[who]
		if act and S.hasAct and S.hasAct(act) then
			return act, who
		end
	end
	return nil
end

local JONATHAN = {
	Skin = Color3.fromRGB(234, 196, 160),
	Torso = Color3.fromRGB(30, 38, 70),
	Legs = Color3.fromRGB(34, 32, 44),
	Hair = Color3.fromRGB(26, 30, 56),
	Bracer = Color3.fromRGB(90, 70, 50),
	Belt = Color3.fromRGB(60, 44, 32),
	Hamon = Color3.fromRGB(255, 214, 90),
}
local function dressJonathan(model)
	local function add(name, size, partName, offset, color, material)
		local base = model:FindFirstChild(partName)
		if not base then
			return nil
		end
		local ok, k = pcall(function()
			return model:GetScale()
		end)
		k = (ok and type(k) == "number" and k > 0) and k or 1
		size = size * k
		offset = CFrame.new(offset.Position * k) * (offset - offset.Position)
		local p = Instance.new("Part")
		p.Name = "Jonathan" .. name
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = base.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = base
		w.Part1 = p
		w.Parent = p
		p.Parent = model
		return p
	end
	for _, acc in ipairs(model:GetChildren()) do
		if acc:IsA("Accessory") then
			acc:Destroy()
		end
	end
	add("Hair", Vector3.new(1.35, 0.55, 1.3), "Head", CFrame.new(0, 0.5, 0.05), JONATHAN.Hair, Enum.Material.Fabric)
	add("HairBack", Vector3.new(1.3, 1.0, 0.4), "Head", CFrame.new(0, 0.05, 0.55), JONATHAN.Hair, Enum.Material.Fabric)
	add("HairTuft", Vector3.new(0.5, 0.35, 0.5), "Head", CFrame.new(0.3, 0.75, -0.3) * CFrame.Angles(0.4, 0, 0.3), JONATHAN.Hair, Enum.Material.Fabric)
	add("Belt", Vector3.new(2.05, 0.3, 1.1), "LowerTorso", CFrame.new(0, 0.1, 0), JONATHAN.Belt, Enum.Material.Leather)
	add("Buckle", Vector3.new(0.4, 0.3, 0.1), "LowerTorso", CFrame.new(0, 0.1, -0.56), Color3.fromRGB(200, 170, 80), Enum.Material.Metal)
	for _, side in ipairs({ "Left", "Right" }) do
		add(side .. "Bracer", Vector3.new(1.08, 0.6, 1.08), side .. "LowerArm", CFrame.new(0, -0.1, 0), JONATHAN.Bracer, Enum.Material.Leather)
		local hand = add(side .. "Hamon", Vector3.new(0.9, 0.9, 0.9), side .. "Hand", CFrame.new(), JONATHAN.Hamon, Enum.Material.ForceField)
		if hand then
			hand.Transparency = 0.35
			local l = Instance.new("PointLight")
			l.Color = JONATHAN.Hamon
			l.Range = 8
			l.Brightness = 2
			l.Parent = hand
			local sparks = Instance.new("ParticleEmitter")
			sparks.Color = ColorSequence.new(JONATHAN.Hamon)
			sparks.LightEmission = 1
			sparks.Size = NumberSequence.new(0.25, 0)
			sparks.Lifetime = NumberRange.new(0.2, 0.4)
			sparks.Rate = 18
			sparks.Speed = NumberRange.new(2, 4)
			sparks.SpreadAngle = Vector2.new(180, 180)
			sparks.Parent = hand
		end
	end
	model:SetAttribute("RaidAlly", "Jonathan")
end
RaidService.dressJonathan = dressJonathan

local function ripple(at, size)
	local ring = Instance.new("Part")
	ring.Name = "HamonRipple"
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = JONATHAN.Hamon
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.3, 2, 2)
	ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Parent = workspace
	local ok, TweenService = pcall(function()
		return game:GetService("TweenService")
	end)
	if ok and TweenService and TweenService.Create then
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.3, size, size), Transparency = 1 }):Play()
	end
	task.delay(0.5, function()
		ring:Destroy()
	end)
end

local function overdriveText(model, text, color)
	local head = model and model:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "OverdriveLine"
	bb.Size = UDim2.fromOffset(320, 44)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 120
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text or "SUNLIGHT YELLOW OVERDRIVE!"
	t.TextColor3 = color or JONATHAN.Hamon
	t.TextStrokeTransparency = 0
	t.Parent = bb
	bb.Parent = head
	task.delay(1.4, function()
		bb:Destroy()
	end)
end

local function jonathanAttack(r)
	local c = cfg.Ally or {}
	return function(bot, target, dist, aim)
		local now = os.clock()
		if dist > (c.OverdriveRange or 9) or now < (bot.NextOverdrive or 0) then
			return false
		end
		bot.NextOverdrive = now + (c.OverdriveEvery or 4.5)
		local root = bot.Model and bot.Model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		if S.States and bot.State and S.lock then
			S.lock(bot.State, 0.7)
		end
		overdriveText(bot.Model)
		ripple(root.Position + aim * 2, 10)
		task.delay(0.3, function()
			if raid ~= r or not target.Parent then
				return
			end
			local undead = (r.Boss and target == r.Boss.Model and r.Def.Id == "Dio") or target.Name == "Zombie"
			local damage = (c.OverdriveDamage or 30) * (undead and 2 or 1)
			S.hit(bot.Player, target, { Damage = damage, Stun = 0.8, Knockback = 40, Launch = 8, Direction = aim, Position = tr.Position, Unblockable = true, Source = "JonathanOverdrive" })
			ripple(tr.Position, 16)
			task.delay(0.12, function()
				if tr.Parent then
					ripple(tr.Position, 22)
				end
			end)
		end)
		return true
	end
end

GYRO_LOOK = { Skin = Color3.fromRGB(226, 186, 146), Torso = Color3.fromRGB(110, 70, 150), Legs = Color3.fromRGB(80, 60, 110) }
dressGyro = function(model)
	local head = model:FindFirstChild("Head")
	if not head then
		return
	end
	local function add(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name = "Gyro" .. name
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Fabric
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = head.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = p
		w.Parent = p
		p.Parent = model
	end
	add("HatBrim", Vector3.new(3, 0.18, 3), CFrame.new(0, 0.55, 0), Color3.fromRGB(214, 196, 150))
	add("HatCrown", Vector3.new(1.3, 0.8, 1.3), CFrame.new(0, 0.95, 0), Color3.fromRGB(214, 196, 150))
	add("HatBand", Vector3.new(1.34, 0.18, 1.34), CFrame.new(0, 0.66, 0), Color3.fromRGB(110, 70, 150))
	add("Hair", Vector3.new(1.3, 1, 0.4), CFrame.new(0, -0.1, 0.55), Color3.fromRGB(240, 210, 120))
end

local function steelBall(from, to, time)
	local ball = Instance.new("Part")
	ball.Name = "RaidSteelBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(1.2, 1.2, 1.2)
	ball.Material = Enum.Material.Metal
	ball.Color = Color3.fromRGB(190, 196, 206)
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CFrame = CFrame.new(from)
	ball.Parent = workspace
	local trail = Instance.new("PointLight")
	trail.Color = Color3.fromRGB(120, 230, 110)
	trail.Range = 8
	trail.Parent = ball
	pcall(function()
		game:GetService("TweenService"):Create(ball, TweenInfo.new(time, Enum.EasingStyle.Linear), { CFrame = CFrame.new(to) * CFrame.Angles(0, math.pi * 6, 0) }):Play()
	end)
	task.delay(time + 0.05, function()
		ball:Destroy()
	end)
end

gyroAttack = function(r)
	return function(bot, target, dist, aim)
		local now = os.clock()
		local root = bot.Model and bot.Model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		if dist <= 14 and now >= (bot.NextBreaker or 0) then
			bot.NextBreaker = now + 12
			if S.lock and bot.State then
				S.lock(bot.State, 0.8)
			end
			overdriveText(bot.Model, "BALL BREAKER!", Color3.fromRGB(120, 230, 110))
			task.delay(0.5, function()
				if raid == r and target.Parent then
					S.hit(bot.Player, target, { Damage = 28, Stun = 1.2, Knockback = 45, Launch = 12, Direction = aim, Position = tr.Position, Unblockable = true, Source = "RaidGyroBreaker" })
				end
			end)
			return true
		end
		if dist <= 40 and now >= (bot.NextBall or 0) then
			bot.NextBall = now + 2.2
			if S.lock and bot.State then
				S.lock(bot.State, 0.4)
			end
			local from = root.Position + Vector3.new(0, 1, 0)
			local time = math.clamp(dist / 80, 0.1, 0.6)
			steelBall(from, tr.Position, time)
			task.delay(time, function()
				if raid == r and target.Parent then
					S.hit(bot.Player, target, { Damage = 12, Stun = 0.8, Knockback = 18, Direction = aim, Position = tr.Position, Source = "RaidGyroBall" })
				end
			end)
			return true
		end
		return false
	end
end

local function aliveCount(r)
	local n = 0
	for _ in pairs(r.Alive) do
		n = n + 1
	end
	return n
end

local function tagTeam(model, team)
	if model then
		model:SetAttribute("RaidTeam", team)
	end
end
RaidService.tagTeam = tagTeam

local function raidTargets(r)
	return function()
		local out = {}
		for p in pairs(r.Alive) do
			local c = r.Characters[p]
			if c and c.Parent then
				table.insert(out, c)
			end
		end
		if r.Ally and r.Ally.Model and r.Ally.Model.Parent then
			table.insert(out, r.Ally.Model)
		end
		return out
	end
end

local function streamTo(player, position)
	if typeof(player) == "Instance" and player.RequestStreamAroundAsync then
		pcall(function()
			player:RequestStreamAroundAsync(position, 5)
		end)
	end
end
RaidService.streamTo = streamTo

local function sendHome(r, player)
	local back = r.Return[player]
	r.Return[player] = nil
	local c = player.Parent and player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if back and c and hum and hum.Health > 0 and c == r.Characters[player] then
		streamTo(player, back.Position)
		c:PivotTo(back)
	end
end

local function endRaid(won)
	local r = raid
	if not r then
		return
	end
	raid = nil
	local party = r.Party
	party.Phase = "Lobby"
	local B = standBots()
	if B then
		for _, bot in ipairs({ r.Boss, r.Ally }) do
			if bot then
				B.removeCustom(bot)
			end
		end
		for _, m in ipairs(r.Minions) do
			B.removeCustom(m)
		end
	end
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
	end
	for _, c in pairs(r.Characters) do
		if c.Parent then
			c:SetAttribute("RaidTeam", nil)
		end
	end
	local homeIn = 0
	if won then
		local spot = r.Arena.Victory
		local reward = r.Def.Reward or cfg.Reward or 400
		local order = {}
		for i, p in ipairs(party.Members) do
			local c = p.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local pos, row = spot(i, #party.Members)
			if c and hum and hum.Health > 0 and r.Return[p] then
				c:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(0, 0, 10)))
			end
			table.insert(order, { UserId = p.UserId, Row = row })
			local ls = p:FindFirstChild("leaderstats")
			local cash = ls and ls:FindFirstChild("Cash")
			if cash then
				cash.Value = cash.Value + reward
			end
			pcall(function()
				__require("QuestService").progress(p, "Raids", 1)
			end)
		end
		for _, p in ipairs(party.Members) do
			send(p, "Victory", { Members = order, Center = r.Arena.VictoryCenter or (r.Arena.Center + Vector3.new(0, 0, -30)), Facing = Vector3.new(0, 0, 1), Reward = reward, Names = listOf(party), Raid = r.Def.Id, RaidName = r.Def.Name, Boss = r.Def.Boss, Achievement = r.Def.Achievement })
		end
		homeIn = cfg.VictoryStay or 8
	else
		for _, p in ipairs(party.Members) do
			send(p, "Failed", { Reason = r.FailReason or "THE PARTY FELL" })
		end
		homeIn = 3
	end
	task.delay(homeIn, function()
		for p in pairs(r.Return) do
			task.spawn(function()
				sendHome(r, p)
			end)
		end
	end)
	sendLobby(party)
end
RaidService.endRaid = endRaid

local function npcTargets(r, forAlly)
	return function()
		local out = {}
		if forAlly then
			if r.Boss and r.Boss.Model then
				table.insert(out, r.Boss.Model)
			end
			for _, m in ipairs(r.Minions) do
				if m.Model then
					table.insert(out, m.Model)
				end
			end
		elseif r.Ally and r.Ally.Model then
			table.insert(out, r.Ally.Model)
		end
		return out
	end
end

local function spawnMinions(r, count)
	local B = standBots()
	if not B then
		return
	end
	local act = bossAct(r.Def)
	local valentine = r.Def.Id == "Valentine"
	for k = 1, count do
		local a = k / count * math.pi * 2
		local bot = B.spawnCustom({
			Act = act, Name = r.Def.Minion or "Zombie", Position = r.Arena.Graveyard + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8),
			Health = cfg.MinionHealth or 90, WalkSpeed = valentine and 15 or 13, NoAbilities = true, NoUlt = true,
			Look = valentine and { Skin = Color3.fromRGB(246, 246, 250), Torso = Color3.fromRGB(236, 238, 244), Legs = Color3.fromRGB(226, 228, 236) }
				or { Skin = Color3.fromRGB(120, 150, 110), Torso = Color3.fromRGB(70, 60, 60), Legs = Color3.fromRGB(50, 46, 44) },
			SkipOutfits = true, NoStand = valentine or nil,
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			TargetModels = npcTargets(r, false),
			Aggro = 400, Leash = 600,
		})
		if bot then
			tagTeam(bot.Model, "Boss" .. r.Token)
			table.insert(r.Minions, bot)
		end
	end
	for p in pairs(r.Alive) do
		send(p, "Minions", { Count = count, Raid = r.Def.Id })
	end
end

local function watch(r)
	task.spawn(function()
		while raid == r do
			task.wait(0.5)
			if raid ~= r then
				return
			end
			local boss = r.Boss
			local hum = boss and boss.Humanoid
			if hum and not r.Ending then 
				local frac = hum.Health / math.max(1, hum.MaxHealth)
				local extra = math.max(0, #r.Party.Members - 1)
				local minions = r.Def.Minions or cfg.Minions or { 2, 4 }
				if r.Phase == 1 and frac <= 0.66 then
					r.Phase = 2
					if r.Def.ChargeUlt ~= false then
						standBots().chargeUlt(boss)
					end
					spawnMinions(r, minions[1] + extra)
				elseif r.Phase == 2 and frac <= 0.33 then
					r.Phase = 3
					if r.Def.ChargeUlt ~= false then
						standBots().chargeUlt(boss)
					end
					hum.WalkSpeed = (r.Def.WalkSpeed or cfg.BossWalkSpeed or 17) * 1.2
					local RB = raidBoss()
					local BS = RB and RB.forRaid(r.Def.Id)
					if BS then
						BS.enrage(boss.Model)
					end
					spawnMinions(r, minions[2] + extra)
				end
				local ally = r.Ally and r.Ally.Humanoid
				for p in pairs(r.Alive) do
					send(p, "Boss", {
						Health = hum.Health, MaxHealth = hum.MaxHealth, Phase = r.Phase, Name = r.Def.Boss,
						Ally = ally and { Name = r.Def.AllyName or "JONATHAN", Health = math.max(0, ally.Health), MaxHealth = ally.MaxHealth } or nil,
					})
				end
			end
			for p in pairs(r.Alive) do
				local c = p.Parent and p.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if not h or h.Health <= 0 or c ~= r.Characters[p] then
					r.Alive[p] = nil
					r.Return[p] = nil
					p:SetAttribute("RaidLocked", nil)
					if c then
						c:SetAttribute("RaidTeam", nil)
					end
					send(p, "Out", {})
				end
			end
			if aliveCount(r) == 0 and not r.Ending then
				r.FailReason = "THE PARTY FELL"
				endRaid(false)
				return
			end
			if now() > r.Deadline and not r.Ending then
				r.FailReason = "OUT OF TIME"
				endRaid(false)
				return
			end
		end
	end)
end

function RaidService.spawnClone(r, position)
	local B = standBots()
	if not B or raid ~= r or r.Ending then
		return nil
	end
	local vc = cfg.Valentine or {}
	local act = bossAct(r.Def)
	local bot = B.spawnCustom({
		Act = act, Who = r.Def.Who, Name = "Parallel Valentine", Position = position,
		Health = vc.CloneHealth or 160, WalkSpeed = 16, NoUlt = true, NoStand = true,
		Filter = function(player)
			return raid == r and r.Alive[player] == true
		end,
		TargetModels = npcTargets(r, false),
		Aggro = 400, Leash = 600,
	})
	if bot then
		tagTeam(bot.Model, "Boss" .. r.Token)
		bot.Model:SetAttribute("ParallelClone", true)
		table.insert(r.Minions, bot)
	end
	return bot
end

function RaidService.bossDown(r)
	r.Ending = true
	local B = standBots()
	for _, m in ipairs(r.Minions) do
		if B then
			B.removeCustom(m)
		end
	end
	r.Minions = {}
	local model = r.Boss and r.Boss.Model
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local pos = root and root.Position or r.Arena.Boss
	local time = cfg.DeathCutscene or 5
	for p in pairs(r.Alive) do
		local c = r.Characters[p]
		if c then
			c:SetAttribute(S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames", true)
		end
		local state = S.States and S.States[p]
		if state and S.lock then
			S.lock(state, time)
		end
		send(p, "BossDown", { Boss = model, Position = pos, Time = time, Name = r.Def.Boss, Raid = r.Def.Id })
	end
	task.delay(time, function()
		for p in pairs(r.Alive) do
			local c = r.Characters[p]
			if c then
				c:SetAttribute(S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames", nil)
			end
		end
		if raid == r then
			endRaid(true)
		end
	end)
end

local function begin(party)
	local def = raidDef(party.Raid)
	local spots = arena(def.Arena)
	if not spots then
		party.Phase = "Lobby"
		tell(party.Leader, "RaidBusy")
		sendLobby(party)
		return
	end
	local act, who = bossAct(def)
	local token = tostring({})
	local r = { Def = def, Party = party, Alive = {}, Characters = {}, Return = {}, Minions = {}, Phase = 1, Token = token, Arena = spots, Center = spots.Center, Deadline = now() + (cfg.TimeLimit or 600) }
	raid = r
	party.Phase = "Fight"
	local order = {}
	local n = #party.Members
	for i, p in ipairs(party.Members) do
		local c = p.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if c and hum and root and hum.Health > 0 then
			p:SetAttribute("RaidLocked", true)
			r.Alive[p] = true
			r.Characters[p] = c
			tagTeam(c, "Party" .. token)
			r.Return[p] = root.CFrame + Vector3.new(0, 2, 0)
			hum.Health = hum.MaxHealth
			local pos, row = spots.Entrance(i, n)
			streamTo(p, pos)
			c:PivotTo(CFrame.lookAt(pos, pos + spots.Facing))
			local state = S.States and S.States[p]
			if state and S.lock then
				S.lock(state, cfg.LineupTime or 4)
			end
			table.insert(order, { UserId = p.UserId, Row = row })
		end
	end
	if aliveCount(r) == 0 then
		raid = nil
		party.Phase = "Lobby"
		sendLobby(party)
		return
	end
	local solo = aliveCount(r) == 1 and cfg.SoloAlly ~= false
	local lead = next(r.Alive)
	local B = standBots()
	if solo and B then
		local aAct = allyAct(def)
		local gyro = def.Ally == "Gyro"
		local realGyro = gyro and Registry.StartAct.Gyro and aAct == Registry.StartAct.Gyro
		if gyro and not realGyro then
			warn("[RaidService] The Gyro pack (Gyro_Server / Gyro_Client) isn't installed: the raid's Gyro uses built-in steel balls instead of his full moveset.")
		end
		local pos = spots.AllyStart or (spots.Entrance(1, 1) + Vector3.new(6, 0, 0))
		local ally = aAct and B.spawnCustom({
			Act = aAct, Name = gyro and "Gyro Zeppeli" or "Jonathan Joestar", Position = pos,
			Health = cfg.AllyHealth or 700, Scale = gyro and 1 or 1.12, WalkSpeed = (cfg.Ally or {}).WalkSpeed or 19,
			Look = (not gyro) and JONATHAN or (not realGyro and GYRO_LOOK) or nil,
			SkipOutfits = not realGyro, NoStand = not realGyro,
			NoAbilities = not realGyro, NoUlt = not realGyro, AbilityEvery = realGyro and 1.7 or nil,
			Attack = (not gyro) and jonathanAttack(r) or (not realGyro and gyroAttack(r)) or nil,
			Filter = function()
				return false 
			end,
			TargetModels = npcTargets(r, true),
			Follow = function()
				local boss = r.Boss and r.Boss.Model
				local broot = boss and boss.Parent and boss:FindFirstChild("HumanoidRootPart")
				return broot and broot.Position or spots.Boss
			end,
			Aggro = 600, Leash = 900,
		})
		if ally then
			r.Ally = ally
			tagTeam(ally.Model, "Party" .. token)
			if not gyro then
				dressJonathan(ally.Model)
			else
				ally.Model:SetAttribute("RaidAlly", "Gyro")
				if not realGyro then
					dressGyro(ally.Model)
				end
			end
			ally.Model:PivotTo(CFrame.lookAt(pos, spots.Boss))
		end
	end
	for _, p in ipairs(party.Members) do
		send(p, "Lineup", {
			Members = order, Center = spots.LineupCenter or (spots.Center + Vector3.new(0, 0, 175)), Facing = spots.Facing, Time = cfg.LineupTime or 4,
			Names = listOf(party), Boss = def.Boss, Ally = r.Ally and def.AllyName or nil, Raid = def.Id, RaidName = def.Name, Tagline = def.Tagline,
		})
	end
	sendLobby(party)
	task.delay(cfg.LineupTime or 4, function()
		if raid ~= r then
			return
		end
		local RB = raidBoss()
		local BS = RB and RB.forRaid(def.Id, {
			Spawn = function(position)
				return RaidService.spawnClone(r, position)
			end,
		}) or nil
		local boss = B and B.spawnCustom({
			Act = act, Who = who, Name = def.Boss,
			Position = spots.Boss,
			Health = (def.Health or cfg.BossHealth or 900) + (def.HealthPerPlayer or cfg.HealthPerPlayer or 500) * math.max(0, aliveCount(r) - 1),
			Scale = cfg.BossScale or 1.45, WalkSpeed = def.WalkSpeed or cfg.BossWalkSpeed or 17,
			Look = BS and BS.Look or nil, SkipOutfits = BS ~= nil and BS.Look ~= nil,
			Attack = BS and BS.attack(raidTargets(r), function(bot, character, info)
				return raid == r and S.hit(bot.Player, character, info)
			end, function(bot, seconds)
				if bot.State and S.lock then
					S.lock(bot.State, seconds)
				end
			end) or nil,
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			TargetModels = npcTargets(r, false),
			Aggro = 400, Leash = 600,
			OnDied = function()
				if raid == r and not r.Ending then
					RaidService.bossDown(r)
				end
			end,
		})
		if not boss then
			r.FailReason = "THE BOSS COULDN'T BE SUMMONED (IS A CHARACTER PACK INSTALLED?)"
			endRaid(false)
			return
		end
		r.Boss = boss
		tagTeam(boss.Model, "Boss" .. token)
		if BS then
			BS.dress(boss.Model)
		end
		for p in pairs(r.Alive) do
			send(p, "Started", { Boss = def.Boss, Health = boss.Humanoid.MaxHealth, TimeLimit = cfg.TimeLimit or 600, Ally = r.Ally and def.AllyName or nil, Raid = def.Id })
		end
		watch(r)
	end)
end
RaidService.begin = begin

local function sendPose(party)
	for _, p in ipairs(party.Members) do
		local def = raidDef(party.Raid)
		send(p, "Pose", { Leader = party.Leader.UserId, Members = listOf(party), Busy = raid ~= nil, Solo = #party.Members == 1 and cfg.SoloAlly ~= false, Raid = def.Id, RaidName = def.Name, Boss = def.Boss, Ally = def.Ally, AllyName = def.AllyName })
	end
end
RaidService.sendPose = sendPose

local function watchPose(party)
	task.spawn(function()
		local seen = {}
		while party.Phase == "Pose" and parties[party.Leader] == party do
			local changed = false
			local count = 0
			for _, p in ipairs(party.Members) do
				count = count + 1
				local c = p.Character
				local id = c and (tostring(c) .. ":" .. tostring(p:GetAttribute("TuskAct")) .. ":" .. tostring(p:GetAttribute("OutfitVariant"))) or "none"
				if seen[p] ~= id then
					seen[p] = id
					changed = true
				end
			end
			if count ~= seen.__n then
				seen.__n = count
				changed = true
			end
			if changed and seen.__sent then
				sendPose(party)
			end
			seen.__sent = true
			task.wait(1)
		end
	end)
end

local function start(leader)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Lobby" then
		return
	end
	if raid then
		tell(leader, "RaidBusy")
		return
	end
	party.Phase = "Pose"
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
	end
	sendPose(party)
	sendLobby(party)
	watchPose(party)
end
RaidService.start = start

local function launch(leader)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Pose" then
		return
	end
	if raid then
		tell(leader, "RaidBusy")
		return
	end
	party.Phase = "Countdown"
	local t = cfg.LaunchCountdown or 3
	for _, p in ipairs(party.Members) do
		send(p, "Countdown", { Time = t, Members = listOf(party) })
	end
	sendLobby(party)
	task.delay(t, function()
		if party.Phase ~= "Countdown" or parties[party.Leader] ~= party then
			return
		end
		if raid then
			party.Phase = "Lobby"
			tell(party.Leader, "RaidBusy")
			sendLobby(party)
			return
		end
		begin(party)
	end)
end
RaidService.launch = launch

local function back(leader)
	local party = partyOf[leader]
	if party and party.Leader == leader and party.Phase == "Pose" then
		party.Phase = "Lobby"
		sendLobby(party)
	end
end
RaidService.back = back

function RaidService.current()
	return raid
end

function RaidService.partyOf(player)
	return partyOf[player]
end

local started = false
function RaidService.init(service)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	S = service
	pcall(function()
		if workspace.StreamingEnabled then
			workspace.StreamingIntegrityMode = Enum.StreamingIntegrityMode.Disabled
		end
	end)
	Remote = Net.get("Raid")
	Remote.OnServerEvent:Connect(function(player, action, a)
		if action == "Create" then
			create(player)
		elseif action == "Invite" then
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if target then
				invite(player, target)
			end
		elseif action == "Accept" then
			accept(player, typeof(a) == "number" and Players:GetPlayerByUserId(a) or nil)
		elseif action == "Decline" then
			local leader = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			local party = leader and parties[leader]
			if party then
				party.Invited[player] = nil
				sendLobby(party)
			end
		elseif action == "Leave" then
			if not (raid and raid.Party == partyOf[player] and raid.Alive[player]) then
				leave(player)
			end
		elseif action == "Kick" then
			local party = partyOf[player]
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if party and party.Leader == player and target and target ~= player and partyOf[target] == party and party.Phase == "Lobby" then
				leave(target)
			end
		elseif action == "Start" then
			start(player)
		elseif action == "Raid" then
			local party = partyOf[player]
			if party and party.Leader == player and party.Phase == "Lobby" and typeof(a) == "string" and raidDef(a).Id == a then
				party.Raid = a
				sendLobby(party)
			end
		elseif action == "Launch" then
			launch(player)
		elseif action == "Back" then
			back(player)
		elseif action == "Refresh" then
			local party = partyOf[player]
			if party then
				sendLobby(party)
			else
				send(player, "Closed", { Busy = raid ~= nil })
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		for _, party in pairs(parties) do
			party.Invited[player] = nil
		end
	end)
end

return RaidService
end

__modules["SBRMapBuilder"] = function()


local Lighting = game:GetService("Lighting")

local SBRMapBuilder = {}

local C = {
	Stucco = Color3.fromRGB(214, 198, 170),
	StuccoDark = Color3.fromRGB(176, 158, 128),
	Wood = Color3.fromRGB(122, 84, 52),
	WoodDark = Color3.fromRGB(84, 56, 34),
	WoodLight = Color3.fromRGB(160, 118, 76),
	Canvas = Color3.fromRGB(232, 226, 210),
	Red = Color3.fromRGB(176, 40, 36),
	White = Color3.fromRGB(240, 236, 228),
	Brick = Color3.fromRGB(150, 70, 56),
	Roof = Color3.fromRGB(96, 40, 44),
	Window = Color3.fromRGB(40, 36, 44),
	Green = Color3.fromRGB(70, 120, 50),
	Cactus = Color3.fromRGB(80, 120, 60),
	Gold = Color3.fromRGB(220, 170, 60),
}

local FLAG_PALETTES = {
	{ Color3.fromRGB(200, 30, 40), Color3.fromRGB(245, 245, 240) },
	{ Color3.fromRGB(30, 60, 150), Color3.fromRGB(245, 245, 240), Color3.fromRGB(200, 30, 40) },
	{ Color3.fromRGB(20, 120, 60), Color3.fromRGB(250, 210, 40) },
	{ Color3.fromRGB(245, 245, 240), Color3.fromRGB(30, 110, 60) },
	{ Color3.fromRGB(20, 20, 20), Color3.fromRGB(250, 200, 30), Color3.fromRGB(200, 30, 40) },
	{ Color3.fromRGB(30, 80, 170), Color3.fromRGB(250, 210, 40) },
	{ Color3.fromRGB(200, 30, 40), Color3.fromRGB(30, 60, 150) },
}

local root, origin, rng

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or root
	return f
end

local function block(parent, name, size, cf, color, material, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(origin) * cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function cylinder(parent, name, length, diameter, cf, color, material)
	return block(parent, name, Vector3.new(length, diameter, diameter), cf, color, material, { Shape = Enum.PartType.Cylinder })
end

local function upright(x, y, z)
	return CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2)
end

local function sign(part, face, text, textColor, bg, font)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 1
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = bg or part.Color
	label.BackgroundTransparency = bg and 0 or 1
	label.Font = font or Enum.Font.Fondamento
	label.TextScaled = true
	label.TextColor3 = textColor or Color3.fromRGB(30, 20, 10)
	label.Text = text
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = label
	return gui
end

local function stripedPole(parent, x, z, height)
	local segments = 8
	local seg = height / segments
	for i = 0, segments - 1 do
		cylinder(parent, "PoleStripe", seg, 1.2, upright(x, seg * (i + 0.5), z), i % 2 == 0 and C.Red or C.White)
	end
	block(parent, "PoleCap", Vector3.new(1.5, 1.5, 1.5), CFrame.new(x, height + 0.6, z), C.Gold, Enum.Material.Metal, { Shape = Enum.PartType.Ball })
end

local function flag(parent, x, z, height, palette, yaw)
	cylinder(parent, "FlagPole", height, 0.35, upright(x, height / 2, z), C.WoodLight, Enum.Material.Wood)
	local stripes = #palette
	local w, h = 5, 3.2
	for i, color in ipairs(palette) do
		local stripeH = h / stripes
		block(parent, "Flag", Vector3.new(w, stripeH, 0.12),
			CFrame.new(x, height - 0.4 - stripeH * (i - 0.5), z) * CFrame.Angles(0, yaw or 0, 0) * CFrame.new(w / 2 + 0.2, 0, 0),
			color, Enum.Material.Fabric)
	end
end

local function wedge(parent, name, size, cf, color, material)
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(origin) * cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function tent(parent, x, z, yaw, scale)
	scale = scale or 1
	local m = Instance.new("Model")
	m.Name = "Tent"
	m:SetAttribute("TentAt", Vector3.new(x, 0, z))
	m.Parent = parent
	local W, H, D = 3 * scale, 3.6 * scale, 8 * scale 
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local slant = math.sqrt(W * W + H * H)
	local tilt = math.atan2(W, H)
	local canvas = C.Canvas
	local shade = C.Canvas:Lerp(Color3.new(0, 0, 0), 0.12)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "TentRoof", Vector3.new(0.25, slant, D), base * CFrame.new(side * W / 2, H / 2, 0) * CFrame.Angles(0, 0, side * tilt), side > 0 and canvas or shade, Enum.Material.Fabric)
		for _, endZ in ipairs({ -D / 2 + 0.1, D / 2 - 0.1 }) do
			wedge(m, "TentEnd", Vector3.new(0.2, H, W), base * CFrame.new(side * W / 2, H / 2, endZ) * CFrame.Angles(0, side > 0 and -math.pi / 2 or math.pi / 2, 0), canvas, Enum.Material.Fabric)
		end
	end
	block(m, "TentDoor", Vector3.new(1.6 * scale, 2.4 * scale, 0.1), base * CFrame.new(0, 1.2 * scale, -D / 2 - 0.02), C.WoodDark, Enum.Material.Fabric)
	block(m, "TentFlap", Vector3.new(1.1 * scale, 2.6 * scale, 0.08), base * CFrame.new(0.9 * scale, 1.3 * scale, -D / 2 - 0.25) * CFrame.Angles(0, 0.6, 0.12), shade, Enum.Material.Fabric)
	block(m, "TentRidge", Vector3.new(0.3, 0.3, D + 0.8), base * CFrame.new(0, H + 0.05, 0), C.WoodDark, Enum.Material.Wood)
	block(m, "TentPole", Vector3.new(0.25, H + 0.3, 0.25), base * CFrame.new(0, (H + 0.3) / 2, -D / 2 - 0.35), C.WoodDark, Enum.Material.Wood)
	for _, dir in ipairs({ -1, 1 }) do
		local top = base * CFrame.new(0, H, dir * (D / 2 + 0.4))
		local peg = base * CFrame.new(0, 0.15, dir * (D / 2 + 2.6 * scale))
		local mid = top.Position:Lerp(peg.Position, 0.5)
		block(m, "TentRope", Vector3.new(0.06, 0.06, (top.Position - peg.Position).Magnitude), CFrame.lookAt(mid, peg.Position), Color3.fromRGB(200, 185, 150), Enum.Material.Fabric, { CanCollide = false })
		block(m, "TentPeg", Vector3.new(0.2, 0.5, 0.2), peg * CFrame.new(0, 0.1, 0), C.WoodDark, Enum.Material.Wood)
	end
	return m
end

local function wagon(parent, x, z, yaw)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local function at(cf)
		return base * cf
	end
	local model = Instance.new("Model")
	model.Name = "CoveredWagon"
	model.Parent = parent
	block(model, "Bed", Vector3.new(4.4, 1.6, 9), at(CFrame.new(0, 2.6, 0)), C.Wood, Enum.Material.WoodPlanks)
	block(model, "Canvas", Vector3.new(8.6, 4.6, 4.6), at(CFrame.new(0, 3.3, 0) * CFrame.Angles(0, math.pi / 2, 0)), C.Canvas, Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder })
	for _, wz in ipairs({ -3, 3 }) do
		for _, wx in ipairs({ -2.5, 2.5 }) do
			local d = wz > 0 and 3.6 or 3
			block(model, "Wheel", Vector3.new(0.4, d, d), at(CFrame.new(wx, d / 2, wz)), C.WoodDark, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		end
	end
	block(model, "Tongue", Vector3.new(0.4, 0.4, 5), at(CFrame.new(0, 1.6, -7) * CFrame.Angles(0.15, 0, 0)), C.WoodDark, Enum.Material.Wood)
end

local function fenceLine(parent, x, z0, z1)
	local step = 8
	local count = math.floor(math.abs(z1 - z0) / step)
	local dir = z1 > z0 and 1 or -1
	for i = 0, count do
		local z = z0 + i * step * dir
		block(parent, "FencePost", Vector3.new(0.6, 3.4, 0.6), CFrame.new(x, 1.7, z), C.WoodDark, Enum.Material.Wood)
	end
	local length = count * step
	local mid = z0 + dir * length / 2
	for _, y in ipairs({ 1.4, 2.8 }) do
		block(parent, "FenceRail", Vector3.new(0.35, 0.35, length), CFrame.new(x, y, mid), C.WoodLight, Enum.Material.Wood)
	end
end

local function windowRow(parent, cf, count, spacing, size)
	for i = 1, count do
		local offset = (i - (count + 1) / 2) * spacing
		block(parent, "Window", size, cf * CFrame.new(offset, 0, 0), C.Window, Enum.Material.Glass, { Transparency = 0.1 })
	end
end

local function buildTerrain()
	local terrain = workspace.Terrain
	local o = origin
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -8, 0)), Vector3.new(1400, 16, 1400), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -0.6, -50)), Vector3.new(26, 1.2, 420), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(260, -0.6, -40)), Vector3.new(30, 1.2, 240), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(130, -0.6, 100)), Vector3.new(260, 1.2, 18), Enum.Material.Ground)
	for _ = 1, 26 do
		local p = o + Vector3.new(rng:NextNumber(180, 360), -0.8, rng:NextNumber(-220, 120))
		terrain:FillCylinder(CFrame.new(p), 1, rng:NextNumber(6, 18), Enum.Material.Grass)
	end
	terrain:FillBall(o + Vector3.new(260, -70, -265), 90, Enum.Material.Grass)
	for i = 1, 30 do
		local angle = (i / 30) * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local dist = rng:NextNumber(520, 620)
		local radius = rng:NextNumber(70, 130)
		local p = o + Vector3.new(math.cos(angle) * dist, -radius * 0.45, math.sin(angle) * dist)
		terrain:FillBall(p, radius, i % 3 == 0 and Enum.Material.Rock or Enum.Material.Sandstone)
	end
	for _ = 1, 60 do
		local p = o + Vector3.new(rng:NextNumber(-450, 450), 0, rng:NextNumber(-450, 450))
		if math.abs(p.X - o.X) > 30 or math.abs(p.Z - o.Z + 50) > 220 then
			terrain:FillBall(p, rng:NextNumber(2, 6), Enum.Material.Sandstone)
		end
	end
end

local function buildLighting()
	Lighting.ClockTime = 14.6
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(110, 96, 80)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 135, 115)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.GlobalShadows = true
	local function ensure(class, name)
		local existing = Lighting:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
		local inst = Instance.new(class)
		inst.Name = name
		inst.Parent = Lighting
		return inst
	end
	local atmosphere = ensure("Atmosphere", "SBRAtmosphere")
	atmosphere.Density = 0.32
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(230, 205, 170)
	atmosphere.Decay = Color3.fromRGB(190, 150, 110)
	atmosphere.Glare = 0.4
	atmosphere.Haze = 1.6
	local cc = ensure("ColorCorrectionEffect", "SBRWarmth")
	cc.TintColor = Color3.fromRGB(255, 244, 228)
	cc.Saturation = 0.05
	cc.Contrast = 0.06
	local rays = ensure("SunRaysEffect", "SBRSunRays")
	rays.Intensity = 0.06
	rays.Spread = 0.6
	local bloom = ensure("BloomEffect", "SBRBloom")
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 1.6
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
	clouds.Cover = 0.55
	clouds.Density = 0.6
	clouds.Color = Color3.fromRGB(255, 255, 255)
	clouds.Parent = workspace.Terrain
end

local function buildRaceGrounds()
	local f = folder("RaceGrounds")
	fenceLine(f, -14, 140, -250)
	fenceLine(f, 14, 140, -250)

	local archZ = 110
	stripedPole(f, -16, archZ, 22)
	stripedPole(f, 16, archZ, 22)
	local bannerPart = block(f, "RaceBanner", Vector3.new(30, 6, 0.4), CFrame.new(0, 18, archZ), C.White, Enum.Material.Fabric)
	sign(bannerPart, Enum.NormalId.Front, "★ STEEL BALL RUN ★  START", C.Red, C.White, Enum.Font.Fondamento)
	sign(bannerPart, Enum.NormalId.Back, "★ STEEL BALL RUN ★  GOAL", C.Red, C.White, Enum.Font.Fondamento)
	for _, x in ipairs({ -12.5, 12.5 }) do
		block(f, "BannerStripe", Vector3.new(1, 6, 0.45), CFrame.new(x, 18, archZ), C.Red, Enum.Material.Fabric)
	end

	for i = 0, 11 do
		local z = 120 - i * 32
		flag(f, -22, z, 16, FLAG_PALETTES[(i % #FLAG_PALETTES) + 1], math.pi)
		flag(f, 22, z - 16, 16, FLAG_PALETTES[((i + 3) % #FLAG_PALETTES) + 1], 0)
	end

	for row = 0, 3 do
		block(f, "Bleacher", Vector3.new(4, 1, 40), CFrame.new(-30 - row * 4, 1 + row * 1.6, 70), C.WoodLight, Enum.Material.WoodPlanks)
	end
	block(f, "BleacherRoof", Vector3.new(20, 0.6, 44), CFrame.new(-36, 11, 70) * CFrame.Angles(0, 0, -0.12), C.Red, Enum.Material.Fabric)
	for _, z in ipairs({ 50, 90 }) do
		cylinder(f, "BleacherPost", 10, 0.6, upright(-27, 5, z), C.WoodDark, Enum.Material.Wood)
		cylinder(f, "BleacherPost", 12, 0.6, upright(-45, 6, z), C.WoodDark, Enum.Material.Wood)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SBRSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(origin + Vector3.new(0, 0.5, 150))
	spawn.Material = Enum.Material.WoodPlanks
	spawn.Color = C.WoodLight
	spawn.Duration = 0
	spawn.Parent = f
end

local function buildChurch()
	local f = folder("MissionChurch")
	local z = -300
	block(f, "Nave", Vector3.new(36, 24, 60), CFrame.new(0, 12, z - 20), C.Stucco, Enum.Material.Limestone)
	block(f, "NaveRoof", Vector3.new(38, 2, 62), CFrame.new(0, 25, z - 20), C.StuccoDark, Enum.Material.Limestone)
	local facade = block(f, "Facade", Vector3.new(40, 30, 3), CFrame.new(0, 15, z + 11), C.Stucco, Enum.Material.Limestone)
	block(f, "FacadeGable", Vector3.new(16, 8, 3), CFrame.new(0, 33, z + 11), C.Stucco, Enum.Material.Limestone)
	block(f, "Doorway", Vector3.new(9, 13, 0.4), CFrame.new(0, 6.5, z + 12.6), C.WoodDark, Enum.Material.Wood)
	block(f, "DoorArch", Vector3.new(9, 9, 0.5), CFrame.new(0, 13, z + 12.5) * CFrame.Angles(0, math.pi / 2, 0), C.WoodDark, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
	windowRow(f, CFrame.new(0, 22, z + 12.6), 3, 6, Vector3.new(2, 4, 0.3))
	for _, x in ipairs({ -22, 22 }) do
		block(f, "BellTower", Vector3.new(12, 44, 12), CFrame.new(x, 22, z + 8), C.Stucco, Enum.Material.Limestone)
		block(f, "BellLoft", Vector3.new(9, 8, 9), CFrame.new(x, 48, z + 8), C.StuccoDark, Enum.Material.Limestone)
		block(f, "BellOpening", Vector3.new(4, 5, 9.2), CFrame.new(x, 48, z + 8), C.Window, Enum.Material.SmoothPlastic)
		block(f, "TowerDome", Vector3.new(8, 8, 8), CFrame.new(x, 52, z + 8), C.StuccoDark, Enum.Material.Limestone, { Shape = Enum.PartType.Ball })
		block(f, "CrossV", Vector3.new(0.5, 4, 0.5), CFrame.new(x, 58, z + 8), C.WoodDark, Enum.Material.Wood)
		block(f, "CrossH", Vector3.new(2.2, 0.5, 0.5), CFrame.new(x, 58.6, z + 8), C.WoodDark, Enum.Material.Wood)
		windowRow(f, CFrame.new(x, 30, z + 14.1), 1, 0, Vector3.new(2.2, 4, 0.3))
	end
	block(f, "Dome", Vector3.new(20, 20, 20), CFrame.new(0, 26, z - 26), C.StuccoDark, Enum.Material.Limestone, { Shape = Enum.PartType.Ball })
	block(f, "DomeLantern", Vector3.new(3, 5, 3), CFrame.new(0, 37, z - 26), C.Stucco, Enum.Material.Limestone)
	for _, x in ipairs({ -32, 32 }) do
		block(f, "CourtWall", Vector3.new(20, 8, 2), CFrame.new(x, 4, z + 24), C.Brick, Enum.Material.Brick)
	end
	for _, x in ipairs({ -22, 22 }) do
		block(f, "CourtWallSide", Vector3.new(2, 8, 14), CFrame.new(x * 1.92, 4, z + 17), C.Brick, Enum.Material.Brick)
	end
end

local function buildCamp()
	local f = folder("TentCamp")
	for side = -1, 1, 2 do
		for i = 0, 13 do
			for j = 0, 2 do
				local x = side * (40 + j * 24 + rng:NextNumber(-4, 4))
				local z = 40 - i * 18 + rng:NextNumber(-4, 4)
				if rng:NextNumber() < 0.68 then
					tent(f, x, z, rng:NextNumber(-0.4, 0.4) + (side > 0 and math.pi / 2 or -math.pi / 2), rng:NextNumber(0.85, 1.15))
				elseif rng:NextNumber() < 0.6 then
					wagon(f, x, z, rng:NextNumber(0, math.pi * 2))
				end
			end
		end
	end
	for _ = 1, 8 do
		local x = (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(45, 100)
		local z = rng:NextNumber(-200, 50)
		local fire = block(f, "Campfire", Vector3.new(2.4, 0.6, 2.4), CFrame.new(x, 0.3, z), C.WoodDark, Enum.Material.Wood)
		local emitter = Instance.new("Fire")
		emitter.Size = 4
		emitter.Heat = 6
		emitter.Parent = fire
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 160, 80)
		light.Range = 14
		light.Brightness = 1.5
		light.Parent = fire
	end
end

local TOWN_BUILDINGS = { "SALOON", "GENERAL STORE", "SHERIFF", "HOTEL", "BANK", "STABLES", "POST OFFICE", "BLACKSMITH" }

local function westernBuilding(parent, name, cf, width, depth, height, color)
	local model = Instance.new("Model")
	model.Name = name:gsub(" ", "")
	model.Parent = parent
	local function at(offset)
		return cf * offset
	end
	block(model, "Body", Vector3.new(width, height, depth), at(CFrame.new(0, height / 2, depth / 2)), color, Enum.Material.WoodPlanks)
	block(model, "Roof", Vector3.new(width + 1, 1, depth + 1), at(CFrame.new(0, height + 0.5, depth / 2)), C.Roof, Enum.Material.WoodPlanks)
	local front = block(model, "FalseFront", Vector3.new(width + 1, height + 6, 1), at(CFrame.new(0, (height + 6) / 2, -0.5)), color, Enum.Material.WoodPlanks)
	local board = block(model, "SignBoard", Vector3.new(width - 2, 3.2, 0.3), at(CFrame.new(0, height + 2.5, -1.15)), C.WoodDark, Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	block(model, "Door", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), C.WoodDark, Enum.Material.Wood)
	windowRow(model, at(CFrame.new(0, 4, -1.1)), 2, width * 0.55, Vector3.new(3, 3.6, 0.2))
	windowRow(model, at(CFrame.new(0, height - 3, -1.1)), 3, width * 0.28, Vector3.new(2.4, 3, 0.2))
	block(model, "PorchFloor", Vector3.new(width + 1, 0.6, 6), at(CFrame.new(0, 0.3, -4)), C.WoodLight, Enum.Material.WoodPlanks)
	block(model, "PorchRoof", Vector3.new(width + 1, 0.5, 6.5), at(CFrame.new(0, 8.6, -4) * CFrame.Angles(-0.12, 0, 0)), C.Roof, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -width / 2, 0, width / 2 }) do
		block(model, "PorchPost", Vector3.new(0.5, 8, 0.5), at(CFrame.new(x, 4.3, -6.8)), C.WoodDark, Enum.Material.Wood)
	end
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (width / 4 + 1.5)
		block(model, "Railing", Vector3.new(width / 2 - 3, 0.3, 0.3), at(CFrame.new(x, 3, -6.8)), C.WoodDark, Enum.Material.Wood)
		for k = -1, 1 do
			block(model, "Baluster", Vector3.new(0.2, 2.4, 0.2), at(CFrame.new(x + k * (width / 8), 1.8, -6.8)), C.WoodDark, Enum.Material.Wood).CastShadow = false
		end
		for _, dx in ipairs({ -2, 2 }) do
			block(model, "Shutter", Vector3.new(1, 3.6, 0.15), at(CFrame.new(side * width * 0.275 + dx, 4, -1.25)), Color3.fromRGB(70, 90, 70), Enum.Material.Wood).CastShadow = false
		end
	end
	for k = 1, 4 do
		block(model, "PlankLine", Vector3.new(width + 1.02, 0.12, 0.05), at(CFrame.new(0, height + 6 - k * 1.3, -1.02)), C.WoodDark, Enum.Material.Wood).CastShadow = false
	end
	local hanging = block(model, "HangingSign", Vector3.new(4, 1.4, 0.2), at(CFrame.new(width / 2 - 3, 6.6, -6.6)), C.WoodLight, Enum.Material.Wood)
	sign(hanging, Enum.NormalId.Front, name, Color3.fromRGB(60, 30, 20), nil, Enum.Font.Fondamento)
	block(model, "Bench", Vector3.new(5, 0.4, 1.4), at(CFrame.new(-width / 4, 1.6, -3)), C.WoodLight, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -2, 2 }) do
		block(model, "BenchLeg", Vector3.new(0.3, 1.1, 1.2), at(CFrame.new(-width / 4 + dx, 1.05, -3)), C.WoodDark, Enum.Material.Wood).CastShadow = false
	end
	block(model, "Chimney", Vector3.new(1.6, 4, 1.6), at(CFrame.new(width / 2 - 2.5, height + 2.5, depth - 3)), C.Brick, Enum.Material.Brick)
	block(model, "RoofBarrel", Vector3.new(2.4, 2, 2), at(CFrame.new(-width / 2 + 2.5, height + 1.9, depth - 4)) * CFrame.Angles(0, 0, math.pi / 2), C.Wood, Enum.Material.Wood).Shape = Enum.PartType.Cylinder
	return model
end

local function buildTown()
	local f = folder("WesternTown")
	local streetX = 260
	local colors = { C.Wood, C.WoodLight, Color3.fromRGB(150, 90, 70), Color3.fromRGB(120, 110, 90), C.Brick }
	for i, name in ipairs(TOWN_BUILDINGS) do
		local side = (i % 2 == 1) and -1 or 1
		local row = math.floor((i - 1) / 2)
		local z = 40 - row * 34
		local x = streetX + side * 24
		local cf = CFrame.new(x, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		westernBuilding(f, name, cf, 18, 20, 12 + (i % 3) * 2, colors[(i % #colors) + 1])
	end
	for _, x in ipairs({ streetX - 15, streetX + 15 }) do
		block(f, "ArchPost", Vector3.new(1.4, 20, 1.4), CFrame.new(x, 10, 90), C.WoodDark, Enum.Material.Wood)
	end
	block(f, "ArchBeam", Vector3.new(34, 1.4, 1.4), CFrame.new(streetX, 19.5, 90), C.WoodDark, Enum.Material.Wood)
	local banner = block(f, "TownBanner", Vector3.new(26, 5, 0.3), CFrame.new(streetX, 15.5, 90), Color3.fromRGB(150, 175, 90), Enum.Material.Fabric)
	sign(banner, Enum.NormalId.Front, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	sign(banner, Enum.NormalId.Back, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	for i = 1, 14 do
		local side = i % 2 == 0 and -1 or 1
		local z = 50 - i * 12
		local x = streetX + side * rng:NextNumber(11, 13)
		local roll = rng:NextNumber()
		if roll < 0.35 then
			block(f, "Barrel", Vector3.new(3, 2.4, 2.4), upright(x, 1.5, z), C.Wood, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		elseif roll < 0.6 then
			block(f, "Crate", Vector3.new(2.6, 2.6, 2.6), CFrame.new(x, 1.3, z) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), C.WoodLight, Enum.Material.WoodPlanks)
		elseif roll < 0.8 then
			block(f, "Trough", Vector3.new(2, 1.6, 6), CFrame.new(x, 0.8, z), C.WoodDark, Enum.Material.Wood)
			block(f, "TroughWater", Vector3.new(1.6, 0.2, 5.6), CFrame.new(x, 1.5, z), Color3.fromRGB(70, 110, 130), Enum.Material.Glass, { Transparency = 0.3 })
		else
			block(f, "HitchRail", Vector3.new(0.4, 0.4, 7), CFrame.new(x, 2.8, z), C.WoodDark, Enum.Material.Wood)
			block(f, "HitchPost", Vector3.new(0.4, 3, 0.4), CFrame.new(x, 1.5, z - 3.3), C.WoodDark, Enum.Material.Wood)
			block(f, "HitchPost", Vector3.new(0.4, 3, 0.4), CFrame.new(x, 1.5, z + 3.3), C.WoodDark, Enum.Material.Wood)
		end
	end
	for i = 0, 4 do
		for _, side in ipairs({ -1, 1 }) do
			local x, z = streetX + side * 14, 60 - i * 34
			block(f, "LampPost", Vector3.new(0.4, 10, 0.4), CFrame.new(x, 5, z), Color3.fromRGB(40, 40, 40), Enum.Material.Metal)
			local lamp = block(f, "Lamp", Vector3.new(1, 1.4, 1), CFrame.new(x, 10.4, z), Color3.fromRGB(255, 220, 150), Enum.Material.Neon)
			local light = Instance.new("PointLight")
			light.Range = 16
			light.Brightness = 0.8
			light.Color = Color3.fromRGB(255, 200, 130)
			light.Parent = lamp
		end
	end
end

local function buildHeadquarters()
	local f = folder("RaceHeadquarters")
	local base = CFrame.new(260, 18, -270)
	local function at(cf)
		return base * cf
	end
	block(f, "Foundation", Vector3.new(96, 24, 36), at(CFrame.new(0, -12, 0)), Color3.fromRGB(150, 140, 120), Enum.Material.Cobblestone)
	block(f, "Main", Vector3.new(90, 22, 30), at(CFrame.new(0, 11, 0)), C.Brick, Enum.Material.Brick)
	block(f, "Roof", Vector3.new(92, 3, 32), at(CFrame.new(0, 23.5, 0)), C.Roof, Enum.Material.Slate)
	for _, y in ipairs({ 6, 16 }) do
		windowRow(f, at(CFrame.new(0, y, 15.1)), 11, 7.6, Vector3.new(2.6, 5, 0.3))
	end
	for _, x in ipairs({ -36, 0, 36 }) do
		local h = x == 0 and 18 or 12
		block(f, "Tower", Vector3.new(10, h, 10), at(CFrame.new(x, 22 + h / 2, 2)), C.Brick, Enum.Material.Brick)
		block(f, "Spire", Vector3.new(7, 9, 7), at(CFrame.new(x, 22 + h + 3, 2) * CFrame.Angles(0, math.pi / 4, 0)), C.Roof, Enum.Material.Slate)
		block(f, "SpireTip", Vector3.new(3, 6, 3), at(CFrame.new(x, 22 + h + 9, 2) * CFrame.Angles(0, math.pi / 4, 0)), C.Roof, Enum.Material.Slate)
		block(f, "SpirePole", Vector3.new(0.3, 4, 0.3), at(CFrame.new(x, 22 + h + 13.5, 2)), C.WoodDark, Enum.Material.Wood)
		block(f, "SpireFlag", Vector3.new(2.6, 1.6, 0.1), at(CFrame.new(x + 1.4, 22 + h + 14.6, 2)), Color3.fromRGB(110, 190, 120), Enum.Material.Fabric)
	end
	local billboard = block(f, "RaceSign", Vector3.new(40, 16, 1), at(CFrame.new(0, 2, 34)), C.Red, Enum.Material.WoodPlanks)
	sign(billboard, Enum.NormalId.Front, "STEEL BALL RUN\nRACE HEADQUARTERS", Color3.fromRGB(240, 200, 120), nil, Enum.Font.Fondamento)
	for _, x in ipairs({ -16, 16 }) do
		block(f, "SignLeg", Vector3.new(1, 12, 1), at(CFrame.new(x, -6, 34.8)), C.WoodDark, Enum.Material.Wood)
	end
end

local function cactus(parent, x, z)
	local h = rng:NextNumber(7, 14)
	cylinder(parent, "CactusTrunk", h, 1.6, upright(x, h / 2, z), C.Cactus, Enum.Material.Grass)
	local arms = rng:NextInteger(0, 2)
	for i = 1, arms do
		local side = i == 1 and 1 or -1
		local armY = h * rng:NextNumber(0.4, 0.65)
		local armH = rng:NextNumber(2.5, 4.5)
		block(parent, "CactusArm", Vector3.new(2.2, 1.1, 1.1), CFrame.new(x + side * 1.3, armY, z), C.Cactus, Enum.Material.Grass)
		cylinder(parent, "CactusArm", armH, 1.1, upright(x + side * 2.2, armY + armH / 2, z), C.Cactus, Enum.Material.Grass)
	end
end

local function buildDesert()
	local f = folder("Desert")
	for _ = 1, 55 do
		local x, z = rng:NextNumber(-450, 450), rng:NextNumber(-450, 450)
		local nearTrack = math.abs(x) < 130 and z > -330 and z < 160
		local nearTown = x > 170 and x < 350 and z > -320 and z < 130
		if not nearTrack and not nearTown then
			cactus(f, x, z)
		end
	end
	for _ = 1, 40 do
		local x, z = rng:NextNumber(-450, 450), rng:NextNumber(-450, 450)
		if math.abs(x) > 120 then
			local s = rng:NextNumber(2, 4)
			block(f, "Bush", Vector3.new(s, s * 0.7, s), CFrame.new(x, s * 0.25, z), Color3.fromRGB(110, 120, 70), Enum.Material.Grass, { Shape = Enum.PartType.Ball })
		end
	end
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-400, 400), rng:NextNumber(-400, 400)
		if math.abs(x) > 140 and not (x > 170 and x < 350) then
			local s = rng:NextNumber(5, 10)
			block(f, "Boulder", Vector3.new(s, s * 0.8, s * 1.1), CFrame.new(x, s * 0.3, z) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 6), rng:NextNumber(-0.2, 0.2)), Color3.fromRGB(196, 160, 118), Enum.Material.Sandstone)
		end
	end
end

local CollectionService = game:GetService("CollectionService")

local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function ellipsoid(parent, name, size, cf, color, material)
	local p = block(parent, name, size, cf, color, material or Enum.Material.SmoothPlastic)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function small(p)
	p.CastShadow = false
	return p
end

local HORSE_COATS = {
	Color3.fromRGB(110, 70, 40), Color3.fromRGB(60, 40, 30), Color3.fromRGB(200, 190, 175),
	Color3.fromRGB(150, 100, 60), Color3.fromRGB(35, 30, 30), Color3.fromRGB(170, 120, 80),
}

local function horse(parent, cf, coat)
	local m = model(parent, "Horse")
	local mane = Color3.fromRGB(40, 28, 20)
	local function at(offset)
		return cf * offset
	end
	ellipsoid(m, "Body", Vector3.new(2.4, 2.4, 5), at(CFrame.new(0, 4, 0)), coat)
	ellipsoid(m, "Chest", Vector3.new(2.2, 2.4, 2.2), at(CFrame.new(0, 4.1, -1.9)), coat)
	block(m, "Neck", Vector3.new(1.1, 2.8, 1.4), at(CFrame.new(0, 5.6, -2.7) * CFrame.Angles(-0.55, 0, 0)), coat)
	ellipsoid(m, "Head", Vector3.new(1.1, 1.2, 2.4), at(CFrame.new(0, 6.6, -3.9) * CFrame.Angles(0.5, 0, 0)), coat)
	ellipsoid(m, "Muzzle", Vector3.new(0.9, 0.8, 0.9), at(CFrame.new(0, 6.0, -4.8)), coat:Lerp(Color3.new(0, 0, 0), 0.25))
	for _, side in ipairs({ -1, 1 }) do
		small(block(m, "Ear", Vector3.new(0.2, 0.5, 0.2), at(CFrame.new(side * 0.3, 7.5, -3.4)), coat))
		small(ellipsoid(m, "Eye", Vector3.new(0.15, 0.2, 0.2), at(CFrame.new(side * 0.52, 6.9, -4.1)), Color3.new(0.05, 0.05, 0.05)))
	end
	small(block(m, "Mane", Vector3.new(0.3, 2.8, 0.5), at(CFrame.new(0, 6.0, -2.4) * CFrame.Angles(-0.55, 0, 0)), mane))
	ellipsoid(m, "Tail", Vector3.new(0.5, 2.6, 0.6), at(CFrame.new(0, 3.6, 2.7) * CFrame.Angles(0.35, 0, 0)), mane)
	for _, x in ipairs({ -0.7, 0.7 }) do
		for _, z in ipairs({ -1.8, 1.8 }) do
			local leg = block(m, "Leg", Vector3.new(0.5, 3.2, 0.55), at(CFrame.new(x, 1.6, z)), coat)
			small(block(m, "Hoof", Vector3.new(0.6, 0.35, 0.65), at(CFrame.new(x, 0.18, z)), Color3.fromRGB(30, 25, 20)))
			leg.CastShadow = true
		end
	end
	block(m, "Saddle", Vector3.new(1.6, 0.4, 1.8), at(CFrame.new(0, 5.3, -0.3)), Color3.fromRGB(90, 50, 25), Enum.Material.Leather)
	block(m, "Blanket", Vector3.new(2.6, 0.15, 2.2), at(CFrame.new(0, 5.15, -0.3)), Color3.fromRGB(170, 40, 40), Enum.Material.Fabric)
	return m
end

local function hayBale(parent, x, z, yaw)
	local p = block(parent, "HayBale", Vector3.new(3, 2.4, 2.4), CFrame.new(x, 1.2, z) * CFrame.Angles(0, yaw or 0, 0), Color3.fromRGB(214, 180, 90), Enum.Material.Grass, { Shape = Enum.PartType.Cylinder })
	return p
end

local function stables(parent, x, z, yaw)
	local m = model(parent, "Stables")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local function at(offset)
		return base * offset
	end
	block(m, "Floor", Vector3.new(30, 0.4, 12), at(CFrame.new(0, 0.2, 0)), C.WoodLight, Enum.Material.WoodPlanks)
	block(m, "BackWall", Vector3.new(30, 9, 0.6), at(CFrame.new(0, 4.5, 6)), C.Wood, Enum.Material.WoodPlanks)
	block(m, "Roof", Vector3.new(32, 0.6, 14), at(CFrame.new(0, 9.4, 0) * CFrame.Angles(0.18, 0, 0)), C.Roof, Enum.Material.WoodPlanks)
	for i = 0, 4 do
		local px = -15 + i * 7.5
		block(m, "Post", Vector3.new(0.6, 9, 0.6), at(CFrame.new(px, 4.5, -6)), C.WoodDark, Enum.Material.Wood)
		block(m, "Divider", Vector3.new(0.4, 4, 10), at(CFrame.new(px, 2.2, 0.5)), C.Wood, Enum.Material.WoodPlanks)
	end
	local sign1 = block(m, "Sign", Vector3.new(10, 2, 0.3), at(CFrame.new(0, 10.4, -6.4)), C.WoodDark, Enum.Material.Wood)
	sign(sign1, Enum.NormalId.Front, "RACE STABLES", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for i = 0, 3 do
		horse(m, at(CFrame.new(-11.25 + i * 7.5, 0.4, 0.5) * CFrame.Angles(0, math.pi, 0)), HORSE_COATS[i % #HORSE_COATS + 1])
	end
	local hay = at(CFrame.new(18, 0, -2))
	hayBale(m, hay.X, hay.Z, 0.3)
	return m
end

local function hangingLine(parent, a, b, count, kind)
	local m = model(parent, kind == "lights" and "StringLights" or "Pennants")
	local sag = (b - a).Magnitude * 0.06
	local function pointAt(t)
		return a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
	end
	local anchorA = small(block(m, "RopeA", Vector3.new(0.2, 0.2, 0.2), CFrame.new(a), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	local anchorB = small(block(m, "RopeB", Vector3.new(0.2, 0.2, 0.2), CFrame.new(b), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	local a0 = Instance.new("Attachment")
	a0.Parent = anchorA
	local a1 = Instance.new("Attachment")
	a1.Parent = anchorB
	local rope = Instance.new("Beam")
	rope.Attachment0 = a0
	rope.Attachment1 = a1
	rope.Width0 = 0.08
	rope.Width1 = 0.08
	rope.Color = ColorSequence.new(Color3.fromRGB(50, 40, 30))
	rope.CurveSize0 = -sag * 1.3
	rope.CurveSize1 = sag * 1.3
	rope.Parent = anchorA
	local steps = (count + 1) * 2
	for k = 0, steps - 1 do
		local p0, p1 = pointAt(k / steps), pointAt((k + 1) / steps)
		small(block(m, "Rope", Vector3.new(0.12, 0.12, (p1 - p0).Magnitude + 0.05), CFrame.lookAt((p0 + p1) / 2, p1), Color3.fromRGB(70, 55, 40), Enum.Material.Fabric, { CanCollide = false, CanQuery = false }))
	end
	for i = 1, count do
		local t = i / (count + 1)
		local p = pointAt(t)
		if kind == "lights" then
			local bulb = small(block(m, "Bulb", Vector3.new(0.45, 0.6, 0.45), CFrame.new(p - Vector3.new(0, 0.35, 0)), Color3.fromRGB(255, 215, 140), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CanCollide = false }))
			if i % 3 == 0 then
				local light = Instance.new("PointLight")
				light.Range = 10
				light.Brightness = 0.6
				light.Color = Color3.fromRGB(255, 200, 130)
				light.Parent = bulb
			end
		elseif kind == "laundry" then
			local cloth = ({ Color3.fromRGB(196, 186, 160), Color3.fromRGB(120, 140, 170), Color3.fromRGB(170, 110, 90), Color3.fromRGB(150, 160, 120), Color3.fromRGB(230, 226, 214) })[(i % 5) + 1]
			local dir = (b - a).Unit
			local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.pi / 2, 0)
			if i % 2 == 0 then
				small(block(m, "Shirt", Vector3.new(1.3, 1.4, 0.08), cf * CFrame.new(0, -0.75, 0), cloth, Enum.Material.Fabric, { CanCollide = false }))
				for _, side in ipairs({ -1, 1 }) do
					small(block(m, "Sleeve", Vector3.new(0.5, 0.7, 0.08), cf * CFrame.new(side * 0.85, -0.45, 0) * CFrame.Angles(0, 0, side * 0.5), cloth, Enum.Material.Fabric, { CanCollide = false }))
				end
			else
				for _, side in ipairs({ -1, 1 }) do
					small(block(m, "TrouserLeg", Vector3.new(0.5, 1.8, 0.08), cf * CFrame.new(side * 0.3, -0.95, 0), cloth, Enum.Material.Fabric, { CanCollide = false }))
				end
			end
			small(block(m, "Peg", Vector3.new(0.12, 0.3, 0.12), cf * CFrame.new(0, -0.05, 0), C.WoodDark, Enum.Material.Wood, { CanCollide = false }))
		else
			local palette = FLAG_PALETTES[(i % #FLAG_PALETTES) + 1]
			local dir = (b - a).Unit
			small(block(m, "Pennant", Vector3.new(0.05, 0.9, 0.9), CFrame.lookAt(p, p + dir) * CFrame.new(0, -0.62, 0) * CFrame.Angles(math.pi / 4, 0, 0), palette[1], Enum.Material.Fabric, { CanCollide = false }))
		end
	end
	return m
end

local function palm(parent, x, z)
	local m = model(parent, "PalmTree")
	local lean = rng:NextNumber(-0.25, 0.25)
	local y, px = 0, x
	local segments = 6
	for i = 1, segments do
		local h = 2.6
		cylinder(m, "Trunk", h, 1.3 - i * 0.08, CFrame.new(px, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2 + lean), Color3.fromRGB(130, 100, 70), Enum.Material.Wood)
		y = y + h * 0.97
		px = px - math.sin(lean) * h
	end
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		local leaf = small(block(m, "Leaf", Vector3.new(1.2, 0.15, 7), CFrame.new(px, y + 0.4, z) * CFrame.Angles(0, angle, 0) * CFrame.Angles(0.45, 0, 0) * CFrame.new(0, 0, -3.3), Color3.fromRGB(70, 130, 50), Enum.Material.Grass))
		leaf.CastShadow = true
	end
	for i = 1, 3 do
		small(block(m, "Coconut", Vector3.new(0.8, 0.8, 0.8), CFrame.new(px + math.cos(i * 2) * 0.6, y - 0.3, z + math.sin(i * 2) * 0.6), Color3.fromRGB(90, 60, 30), Enum.Material.Wood, { Shape = Enum.PartType.Ball }))
	end
end

local function deadTree(parent, x, z)
	local m = model(parent, "DeadTree")
	local h = rng:NextNumber(6, 11)
	local bark = Color3.fromRGB(95, 75, 60)
	cylinder(m, "Trunk", h, 0.9, upright(x, h / 2, z), bark, Enum.Material.Wood)
	for i = 1, 4 do
		local y = h * rng:NextNumber(0.45, 0.95)
		local yaw = rng:NextNumber(0, math.pi * 2)
		local len = rng:NextNumber(2.5, 4.5)
		small(block(m, "Branch", Vector3.new(0.35, 0.35, len), CFrame.new(x, y, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0.7, 0, 0) * CFrame.new(0, 0, -len / 2), bark, Enum.Material.Wood))
	end
end

local function skull(parent, x, z)
	local m = model(parent, "CattleSkull")
	local bone = Color3.fromRGB(235, 228, 210)
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0.4, z) * CFrame.Angles(0, yaw, 0)
	small(block(m, "Skull", Vector3.new(1, 0.7, 1.6), base, bone))
	small(block(m, "HornL", Vector3.new(1.6, 0.25, 0.25), base * CFrame.new(-1, 0.2, -0.3) * CFrame.Angles(0, 0, 0.4), bone))
	small(block(m, "HornR", Vector3.new(1.6, 0.25, 0.25), base * CFrame.new(1, 0.2, -0.3) * CFrame.Angles(0, 0, -0.4), bone))
end

local function waterTower(parent, x, z)
	local m = model(parent, "WaterTower")
	for _, dx in ipairs({ -3, 3 }) do
		for _, dz in ipairs({ -3, 3 }) do
			block(m, "Leg", Vector3.new(0.8, 18, 0.8), CFrame.new(x + dx, 9, z + dz) * CFrame.Angles(dz * 0.015, 0, -dx * 0.015), C.WoodDark, Enum.Material.Wood)
		end
	end
	block(m, "Brace", Vector3.new(8.5, 0.4, 0.4), CFrame.new(x, 8, z - 3), C.WoodDark, Enum.Material.Wood)
	block(m, "Brace", Vector3.new(8.5, 0.4, 0.4), CFrame.new(x, 8, z + 3), C.WoodDark, Enum.Material.Wood)
	cylinder(m, "Tank", 9, 10, upright(x, 22.5, z), C.Wood, Enum.Material.WoodPlanks)
	for _, y in ipairs({ 19.5, 25.5 }) do
		cylinder(m, "Band", 0.4, 10.2, upright(x, y, z), Color3.fromRGB(50, 50, 55), Enum.Material.Metal)
	end
	block(m, "Roof", Vector3.new(11, 4, 11), CFrame.new(x, 28.5, z), C.Roof, Enum.Material.WoodPlanks, { Shape = Enum.PartType.Ball })
	small(block(m, "Spout", Vector3.new(0.6, 0.6, 5), CFrame.new(x, 18.5, z - 6) * CFrame.Angles(0.4, 0, 0), Color3.fromRGB(60, 60, 65), Enum.Material.Metal))
end

local function windmill(parent, x, z)
	local m = model(parent, "Windmill")
	local h = 24
	for _, d in ipairs({ { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } }) do
		block(m, "Leg", Vector3.new(0.5, h, 0.5), CFrame.new(x + d[1] * 0.75, h / 2, z + d[2] * 0.75) * CFrame.Angles(d[2] * 0.06, 0, -d[1] * 0.06), Color3.fromRGB(90, 90, 95), Enum.Material.Metal)
	end
	for y = 4, h - 2, 5 do
		block(m, "Rung", Vector3.new(3.4 - y * 0.06, 0.3, 0.3), CFrame.new(x, y, z - 1.6 + y * 0.03), Color3.fromRGB(90, 90, 95), Enum.Material.Metal)
	end
	local hub = block(m, "Hub", Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, h + 1, z - 1.5), Color3.fromRGB(70, 70, 75), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
	CollectionService:AddTag(hub, "SpinWindmill")
	for i = 1, 12 do
		local blade = block(m, "Blade", Vector3.new(0.9, 4.5, 0.1), CFrame.new(), Color3.fromRGB(200, 195, 185), Enum.Material.Metal)
		blade.CFrame = hub.CFrame * CFrame.Angles(0, 0, i / 12 * math.pi * 2) * CFrame.new(0, 3, -0.3) * CFrame.Angles(0, 0.35, 0)
		blade.Anchored = false
		blade.CastShadow = false
		local w = Instance.new("WeldConstraint")
		w.Part0 = hub
		w.Part1 = blade
		w.Parent = blade
	end
	local vane = block(m, "Vane", Vector3.new(0.1, 3, 5), CFrame.new(x, h + 1, z + 2), Color3.fromRGB(200, 60, 50), Enum.Material.Metal)
	vane.CastShadow = false
end

local function telegraphLine(parent, points)
	local m = model(parent, "TelegraphLine")
	local tops = {}
	for i, p in ipairs(points) do
		cylinder(m, "Pole", 16, 0.6, upright(p.X, 8, p.Z), C.WoodDark, Enum.Material.Wood)
		local bar = block(m, "Crossbar", Vector3.new(4, 0.4, 0.4), CFrame.new(p.X, 15, p.Z), C.WoodDark, Enum.Material.Wood)
		tops[i] = bar
	end
	for i = 1, #tops - 1 do
		for _, side in ipairs({ -1.6, 1.6 }) do
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(side, 0.3, 0)
			a0.Parent = tops[i]
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(side, 0.3, 0)
			a1.Parent = tops[i + 1]
			local wire = Instance.new("Beam")
			wire.Attachment0 = a0
			wire.Attachment1 = a1
			wire.Width0 = 0.06
			wire.Width1 = 0.06
			wire.Color = ColorSequence.new(Color3.fromRGB(30, 30, 30))
			wire.CurveSize0 = -1.5
			wire.CurveSize1 = 1.5
			wire.Parent = tops[i]
		end
	end
end

local function railway(parent, x, z0, z1)
	local m = model(parent, "Railway")
	local length = z1 - z0
	for _, dx in ipairs({ -2.4, 2.4 }) do
		local segments = math.ceil(length / 200)
		for i = 0, segments - 1 do
			local a = z0 + i * 200
			local b = math.min(z1, a + 200)
			block(m, "Rail", Vector3.new(0.3, 0.4, b - a), CFrame.new(x + dx, 0.6, (a + b) / 2), Color3.fromRGB(80, 75, 70), Enum.Material.Metal)
		end
	end
	for z = z0, z1, 4 do
		small(block(m, "Sleeper", Vector3.new(7, 0.35, 1), CFrame.new(x, 0.25, z), Color3.fromRGB(85, 60, 40), Enum.Material.Wood))
	end
end

local function locomotive(parent, x, z)
	local m = model(parent, "SteamTrain")
	local black = Color3.fromRGB(30, 30, 34)
	local red = Color3.fromRGB(150, 30, 30)
	local function at(dz, y)
		return CFrame.new(x, y, z + dz)
	end
	block(m, "Frame", Vector3.new(6, 1, 26), at(0, 2.2), black, Enum.Material.Metal)
	block(m, "Boiler", Vector3.new(16, 5, 5), at(-4, 5.2) * CFrame.Angles(0, math.pi / 2, 0), black, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	block(m, "SmokeBox", Vector3.new(1, 5.4, 5.4), at(-12.2, 5.2) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(50, 50, 55), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	local stack = cylinder(m, "Smokestack", 4, 1.8, CFrame.new(x, 9.4, z - 10.5) * CFrame.Angles(0, 0, math.pi / 2), black, Enum.Material.Metal)
	local smoke = Instance.new("Smoke")
	smoke.Color = Color3.fromRGB(200, 200, 200)
	smoke.Opacity = 0.15
	smoke.RiseVelocity = 6
	smoke.Size = 3
	smoke.Parent = stack
	block(m, "Dome", Vector3.new(2, 2, 2), at(-4, 8), Color3.fromRGB(190, 150, 60), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
	block(m, "Cab", Vector3.new(6, 6, 6), at(7, 6), red, Enum.Material.WoodPlanks)
	block(m, "CabRoof", Vector3.new(7, 0.5, 7), at(7, 9.2), black, Enum.Material.Metal)
	windowRow(m, at(7, 6.5) * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 1, 0, Vector3.new(2.5, 2, 0.2))
	block(m, "Cowcatcher", Vector3.new(5.5, 2, 3), at(-14, 1.6) * CFrame.Angles(0.5, 0, 0), red, Enum.Material.Metal)
	local lamp = small(block(m, "Headlamp", Vector3.new(1.2, 1.2, 1), at(-12.9, 7), Color3.fromRGB(255, 240, 190), Enum.Material.Neon))
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Range = 40
	light.Brightness = 2
	light.Parent = lamp
	for _, dz in ipairs({ -9, -5, -1, 3 }) do
		for _, dx in ipairs({ -3.1, 3.1 }) do
			local d = dz > -6 and 4 or 2.6
			block(m, "Wheel", Vector3.new(0.5, d, d), at(dz, d / 2 + 0.6) * CFrame.new(dx, 0, 0), red, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
		end
	end
	for i = 1, 2 do
		local cz = 13 + i * 18
		block(m, "Coach", Vector3.new(6, 6, 16), at(cz, 5), Color3.fromRGB(110, 60, 40), Enum.Material.WoodPlanks)
		block(m, "CoachRoof", Vector3.new(6.6, 0.8, 16.6), at(cz, 8.4), Color3.fromRGB(60, 55, 50), Enum.Material.Metal)
		windowRow(m, at(cz, 5.8) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 5, 3, Vector3.new(1.8, 1.8, 0.2))
		windowRow(m, at(cz, 5.8) * CFrame.Angles(0, -math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 5, 3, Vector3.new(1.8, 1.8, 0.2))
		for _, wz in ipairs({ -5, 5 }) do
			for _, dx in ipairs({ -3.1, 3.1 }) do
				block(m, "Wheel", Vector3.new(0.5, 2.4, 2.4), at(cz + wz, 1.8) * CFrame.new(dx, 0, 0), black, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
			end
		end
	end
end

local function station(parent, x, z)
	local m = model(parent, "TrainStation")
	block(m, "Platform", Vector3.new(10, 1.6, 60), CFrame.new(x, 0.8, z), Color3.fromRGB(150, 130, 105), Enum.Material.WoodPlanks)
	block(m, "Building", Vector3.new(14, 11, 24), CFrame.new(x - 12, 5.5, z), Color3.fromRGB(170, 120, 80), Enum.Material.WoodPlanks)
	block(m, "Roof", Vector3.new(16, 1, 26), CFrame.new(x - 12, 11.5, z) * CFrame.Angles(0, 0, 0.12), C.Roof, Enum.Material.WoodPlanks)
	local board = block(m, "StationSign", Vector3.new(0.4, 3, 16), CFrame.new(x - 4.8, 8.5, z), C.WoodDark, Enum.Material.Wood)
	sign(board, Enum.NormalId.Right, "DESERT JUNCTION", Color3.fromRGB(245, 225, 175), nil, Enum.Font.Fondamento)
	windowRow(m, CFrame.new(x - 4.95, 4.5, z) * CFrame.Angles(0, math.pi / 2, 0), 4, 5, Vector3.new(2.2, 3.2, 0.2))
	block(m, "Canopy", Vector3.new(10, 0.5, 50), CFrame.new(x, 10, z) * CFrame.Angles(0, 0, -0.08), Color3.fromRGB(120, 40, 40), Enum.Material.WoodPlanks)
	for dz = -22, 22, 11 do
		block(m, "CanopyPost", Vector3.new(0.5, 8.6, 0.5), CFrame.new(x + 4, 5.9, z + dz), C.WoodDark, Enum.Material.Wood)
		small(block(m, "Bench", Vector3.new(1.4, 0.4, 5), CFrame.new(x - 3, 2.4, z + dz + 5), C.WoodLight, Enum.Material.WoodPlanks))
	end
	small(block(m, "Clock", Vector3.new(0.3, 2.4, 2.4), CFrame.new(x - 4.7, 12.5, z), Color3.fromRGB(240, 235, 220), nil, { Shape = Enum.PartType.Cylinder }))
end

local function mine(parent, center)
	local m = model(parent, "OldMine")
	local dir = Vector3.new(-center.X, 0, -center.Z).Unit
	local entrance = center + dir * 58
	local base = CFrame.lookAt(Vector3.new(entrance.X, 0, entrance.Z), Vector3.new(entrance.X, 0, entrance.Z) + dir)
	local function at(offset)
		return base * offset
	end
	block(m, "TunnelDark", Vector3.new(10, 10, 6), at(CFrame.new(0, 5, 3)), Color3.fromRGB(10, 8, 6), Enum.Material.SmoothPlastic)
	for _, x in ipairs({ -5.5, 5.5 }) do
		block(m, "Timber", Vector3.new(1.2, 12, 1.2), at(CFrame.new(x, 6, 0)), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Lintel", Vector3.new(13, 1.4, 1.4), at(CFrame.new(0, 12, 0)), C.WoodDark, Enum.Material.Wood)
	local board = block(m, "MineSign", Vector3.new(8, 2, 0.3), at(CFrame.new(0, 14, -0.4)), C.Wood, Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, "SILVER MINE · KEEP OUT", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for _, x in ipairs({ -1.6, 1.6 }) do
		block(m, "MineRail", Vector3.new(0.3, 0.3, 26), at(CFrame.new(x, 0.4, -10)), Color3.fromRGB(80, 75, 70), Enum.Material.Metal)
	end
	for zz = 0, 22, 3 do
		small(block(m, "Sleeper", Vector3.new(4.6, 0.3, 0.8), at(CFrame.new(0, 0.2, -zz)), Color3.fromRGB(85, 60, 40), Enum.Material.Wood))
	end
	block(m, "OreCart", Vector3.new(3.6, 2.4, 4.4), at(CFrame.new(0, 2.1, -9)), Color3.fromRGB(70, 70, 75), Enum.Material.Metal)
	for i = 1, 5 do
		small(block(m, "Ore", Vector3.new(1.1, 1.1, 1.1), at(CFrame.new(rng:NextNumber(-1, 1), 3.4, -9 + rng:NextNumber(-1.4, 1.4))), Color3.fromRGB(160, 165, 175), Enum.Material.Slate, { Shape = Enum.PartType.Ball }))
	end
	for _, x in ipairs({ -5.5, 5.5 }) do
		local lantern = small(block(m, "Lantern", Vector3.new(0.7, 1, 0.7), at(CFrame.new(x, 9, -0.9)), Color3.fromRGB(255, 190, 100), Enum.Material.Neon))
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 180, 90)
		light.Range = 14
		light.Brightness = 1.2
		light.Parent = lantern
	end
end

local function rockArch(parent, x, z)
	local m = model(parent, "RockArch")
	local stone = Color3.fromRGB(190, 120, 80)
	block(m, "PillarL", Vector3.new(8, 26, 9), CFrame.new(x - 14, 13, z) * CFrame.Angles(0, 0, 0.08), stone, Enum.Material.Sandstone)
	block(m, "PillarR", Vector3.new(8, 24, 9), CFrame.new(x + 14, 12, z) * CFrame.Angles(0, 0, -0.08), stone, Enum.Material.Sandstone)
	block(m, "Span", Vector3.new(38, 7, 8), CFrame.new(x, 27, z) * CFrame.Angles(0, 0, 0.03), stone, Enum.Material.Sandstone)
end

local function well(parent, x, z)
	local m = model(parent, "Well")
	cylinder(m, "WellRing", 3, 5, upright(x, 1.5, z), Color3.fromRGB(150, 140, 125), Enum.Material.Cobblestone)
	cylinder(m, "WellWater", 0.2, 4.2, upright(x, 2.5, z), Color3.fromRGB(60, 100, 120), Enum.Material.Glass)
	for _, dx in ipairs({ -2.2, 2.2 }) do
		block(m, "Post", Vector3.new(0.5, 6, 0.5), CFrame.new(x + dx, 4, z), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Roof", Vector3.new(6, 0.5, 4), CFrame.new(x, 7.2, z), C.Roof, Enum.Material.WoodPlanks)
	small(block(m, "Bucket", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, 4.5, z), C.Wood, Enum.Material.Wood))
end

local function wantedBoard(parent, x, z, yaw)
	local m = model(parent, "WantedBoard")
	local board = block(m, "Board", Vector3.new(6, 4, 0.3), CFrame.new(x, 4, z) * CFrame.Angles(0, yaw, 0), C.Wood, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -2.6, 2.6 }) do
		block(m, "Leg", Vector3.new(0.4, 6, 0.4), CFrame.new(x, 3, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(dx, 0, 0.3), C.WoodDark, Enum.Material.Wood)
	end
	for i, text in ipairs({ "WANTED\nGYRO", "WANTED\nDIO", "REWARD\n$5000" }) do
		local poster = small(block(m, "Poster", Vector3.new(1.6, 2.2, 0.05), CFrame.new(x, 4.1, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(-2 + (i - 1) * 2, 0, -0.18), Color3.fromRGB(230, 210, 170), Enum.Material.Fabric))
		sign(poster, Enum.NormalId.Front, text, Color3.fromRGB(60, 30, 15), nil, Enum.Font.Fondamento)
	end
end

local function boardwalk(parent, x, z0, z1)
	block(parent, "Boardwalk", Vector3.new(5, 0.6, math.abs(z1 - z0)), CFrame.new(x, 0.3, (z0 + z1) / 2), C.WoodLight, Enum.Material.WoodPlanks)
end

local function scoreboard(parent, x, z, yaw)
	local m = model(parent, "Scoreboard")
	local board = block(m, "Board", Vector3.new(20, 10, 0.6), CFrame.new(x, 12, z) * CFrame.Angles(0, yaw, 0), Color3.fromRGB(30, 40, 30), Enum.Material.WoodPlanks)
	sign(board, Enum.NormalId.Front, "STAGE 1 — SAN DIEGO BEACH\n1. ???   2. ???   3. ???\n6,000 KM TO NEW YORK", Color3.fromRGB(240, 235, 200), nil, Enum.Font.Fondamento)
	for _, dx in ipairs({ -8, 8 }) do
		block(m, "Leg", Vector3.new(0.8, 12, 0.8), CFrame.new(x, 6, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(dx, 0, 0.6), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Trim", Vector3.new(21, 1, 1), CFrame.new(x, 17.4, z) * CFrame.Angles(0, yaw, 0), C.Gold, Enum.Material.Metal)
end

local function buildLandforms()
	local terrain = workspace.Terrain
	local o = origin
	for _ = 1, 45 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(230, 470)
		local p = Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist)
		local inTown = p.X > 170 and p.X < 470 and p.Z > -340 and p.Z < 140
		if not inTown then
			local r = rng:NextNumber(18, 45)
			terrain:FillBall(o + p - Vector3.new(0, r * 0.78, 0), r, Enum.Material.Sand)
		end
	end
	local mesas = { Vector3.new(-380, 0, 60), Vector3.new(-300, 0, -250), Vector3.new(120, 0, -430), Vector3.new(-120, 0, 400), Vector3.new(330, 0, 380), Vector3.new(-430, 0, 300) }
	for i, p in ipairs(mesas) do
		local radius = 30 + (i % 3) * 10
		local height = 0
		local layers = { Enum.Material.Sandstone, Enum.Material.Rock, Enum.Material.Sandstone, Enum.Material.Slate }
		for l = 1, 4 do
			local h = rng:NextNumber(10, 16)
			local r = radius * (1 - (l - 1) * 0.12)
			terrain:FillCylinder(CFrame.new(o + p + Vector3.new(0, height + h / 2, 0)), h, r, layers[l])
			height = height + h
		end
	end
	local oasis = Vector3.new(-280, 0, 200)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -0.5, 0)), 2, 34, Enum.Material.Grass)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -2, 0)), 4, 20, Enum.Material.Water)
	terrain:FillBall(o + Vector3.new(-360, -30, -380), 70, Enum.Material.Rock)
	terrain:FillBlock(CFrame.new(o + Vector3.new(350, -0.6, 0)), Vector3.new(180, 1.2, 16), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-140, -0.6, 150)), Vector3.new(280, 1.2, 14), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-170, -0.6, -340)) * CFrame.Angles(0, 0.75, 0), Vector3.new(14, 1.2, 240), Enum.Material.Ground)
	return oasis
end

local function buildUpgrades()
	local f = folder("Upgrades")
	local oasis = buildLandforms()

	stables(f, -80, 125, -math.pi / 2)
	for i = 0, 3 do
		horse(f, CFrame.new(26 + (i % 2) * 4, 0, 130 - i * 6) * CFrame.Angles(0, math.pi / 2 + rng:NextNumber(-0.3, 0.3), 0), HORSE_COATS[(i + 2) % #HORSE_COATS + 1])
	end
	for i = 0, 10 do
		local z = 120 - i * 32
		hangingLine(f, Vector3.new(-22, 14.5, z), Vector3.new(-22, 14.5, z - 32), 7, "pennants")
		hangingLine(f, Vector3.new(22, 13.5, z - 16), Vector3.new(22, 13.5, z - 48), 8, "lights")
	end
	hangingLine(f, Vector3.new(-16, 21, 110), Vector3.new(16, 21, 110), 10, "lights")
	scoreboard(f, 44, 118, -math.pi / 2)
	for i = 1, 10 do
		hayBale(f, rng:NextNumber(-18, -12) * (i % 2 == 0 and 1 or -1), 100 - i * 30, rng:NextNumber(0, 3))
	end

	boardwalk(f, 260 - 14.5, -110, 60)
	boardwalk(f, 260 + 14.5, -110, 60)
	well(f, 260, -70)
	wantedBoard(f, 248, 80, math.pi / 2)
	waterTower(f, 300, 70)
	windmill(f, 315, 115)

	railway(f, 440, -600, 600)
	station(f, 432, 0)
	locomotive(f, 440, -20)
	waterTower(f, 420, 50)

	local poles = {}
	for x = 30, 250, 40 do
		table.insert(poles, Vector3.new(x, 0, 92))
	end
	for x = 290, 410, 40 do
		table.insert(poles, Vector3.new(x, 0, -10))
	end
	telegraphLine(f, poles)

	for i = 1, 9 do
		local angle = i / 9 * math.pi * 2
		palm(f, oasis.X + math.cos(angle) * rng:NextNumber(23, 30), oasis.Z + math.sin(angle) * rng:NextNumber(23, 30))
	end
	mine(f, Vector3.new(-360, 0, -380))
	rockArch(f, -150, -440)
	for _ = 1, 22 do
		local x, z = rng:NextNumber(-460, 460), rng:NextNumber(-460, 460)
		if math.abs(x) > 140 and not (x > 170 and x < 470) then
			if rng:NextNumber() < 0.5 then
				deadTree(f, x, z)
			else
				skull(f, x, z)
			end
		end
	end
	wagon(f, -200, -120, 0.7)
end

local RIVER_Z = 290
local function riverZ(x)
	return RIVER_Z + math.sin(x / 90) * 18
end

local function flatten(x, z, radius)
	local terrain = workspace.Terrain
	terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, 20, z)), 40, radius, Enum.Material.Air)
	terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, -0.5, z)), 1, radius, Enum.Material.Sand)
end

local function road(x, z, sizeX, sizeZ, yaw)
	workspace.Terrain:FillBlock(CFrame.new(origin + Vector3.new(x, -0.6, z)) * CFrame.Angles(0, yaw or 0, 0), Vector3.new(sizeX, 1.2, sizeZ), Enum.Material.Ground)
end

local function placeSign(parent, text, x, z, yaw)
	local m = model(parent, "PlaceSign")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw or 0, 0)
	for _, dx in ipairs({ -4.5, 4.5 }) do
		block(m, "Post", Vector3.new(0.7, 9, 0.7), base * CFrame.new(dx, 4.5, 0), C.WoodDark, Enum.Material.Wood)
	end
	local board = block(m, "Board", Vector3.new(11, 3.2, 0.4), base * CFrame.new(0, 7, 0), C.Wood, Enum.Material.WoodPlanks)
	sign(board, Enum.NormalId.Front, text, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	sign(board, Enum.NormalId.Back, text, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	return m
end

local function lanternPost(parent, x, z, y)
	y = y or 0
	block(parent, "LanternPost", Vector3.new(0.5, 7, 0.5), CFrame.new(x, y + 3.5, z), C.WoodDark, Enum.Material.Wood)
	local lantern = small(block(parent, "Lantern", Vector3.new(0.8, 1.1, 0.8), CFrame.new(x, y + 7.4, z), Color3.fromRGB(255, 190, 100), Enum.Material.Neon))
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 180, 90)
	light.Range = 16
	light.Brightness = 1
	light.Parent = lantern
end

local function barrel(parent, x, z, y)
	return cylinder(parent, "Barrel", 2.6, 2, upright(x, (y or 0) + 1.3, z), C.Wood, Enum.Material.Wood)
end

local function crate(parent, x, z, y, s)
	s = s or 2.4
	return block(parent, "Crate", Vector3.new(s, s, s), CFrame.new(x, (y or 0) + s / 2, z) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), C.WoodLight, Enum.Material.WoodPlanks)
end

local function cow(parent, cf)
	local m = model(parent, "Cow")
	local white, black = Color3.fromRGB(235, 232, 225), Color3.fromRGB(35, 32, 30)
	local function at(o)
		return cf * o
	end
	ellipsoid(m, "Body", Vector3.new(2.8, 2.6, 5), at(CFrame.new(0, 3.4, 0)), white)
	for i = 1, 3 do
		small(ellipsoid(m, "Spot", Vector3.new(1.4, 1.2, 1.6), at(CFrame.new((i % 2 == 0 and 1 or -1) * 0.9, 3.7 + (i - 2) * 0.2, (i - 2) * 1.4)), black))
	end
	ellipsoid(m, "Head", Vector3.new(1.3, 1.4, 2), at(CFrame.new(0, 4.2, -3.1) * CFrame.Angles(0.3, 0, 0)), black)
	ellipsoid(m, "Muzzle", Vector3.new(1.1, 0.8, 0.8), at(CFrame.new(0, 3.7, -3.9)), Color3.fromRGB(220, 170, 160))
	for _, side in ipairs({ -1, 1 }) do
		small(block(m, "Horn", Vector3.new(0.6, 0.18, 0.18), at(CFrame.new(side * 0.8, 5, -2.9) * CFrame.Angles(0, 0, side * 0.4)), Color3.fromRGB(230, 220, 190)))
	end
	for _, x in ipairs({ -0.8, 0.8 }) do
		for _, z in ipairs({ -1.6, 1.6 }) do
			block(m, "Leg", Vector3.new(0.55, 2.2, 0.55), at(CFrame.new(x, 1.1, z)), white)
		end
	end
	small(block(m, "Tail", Vector3.new(0.2, 2, 0.2), at(CFrame.new(0, 3, 2.6) * CFrame.Angles(0.2, 0, 0)), black))
	return m
end

local function corral(parent, cx, cz, radius, gapAngle)
	local posts = math.floor(radius * 2 * math.pi / 7)
	for i = 0, posts - 1 do
		local a0 = i / posts * math.pi * 2
		local a1 = (i + 1) / posts * math.pi * 2
		local skip = gapAngle and math.abs(((a0 - gapAngle + math.pi) % (2 * math.pi)) - math.pi) < 0.25
		local p0 = Vector3.new(cx + math.cos(a0) * radius, 0, cz + math.sin(a0) * radius)
		local p1 = Vector3.new(cx + math.cos(a1) * radius, 0, cz + math.sin(a1) * radius)
		block(parent, "CorralPost", Vector3.new(0.6, 4, 0.6), CFrame.new(p0.X, 2, p0.Z), C.WoodDark, Enum.Material.Wood)
		if not skip then
			local mid = (p0 + p1) / 2
			for _, y in ipairs({ 1.5, 3.1 }) do
				block(parent, "CorralRail", Vector3.new(0.3, 0.35, (p1 - p0).Magnitude + 0.4), CFrame.lookAt(Vector3.new(mid.X, y, mid.Z), Vector3.new(p1.X, y, p1.Z)), C.WoodLight, Enum.Material.Wood)
			end
		end
	end
end

local function buildRiver(f)
	local terrain = workspace.Terrain
	local o = origin
	for x = -380, 560, 12 do
		local z = riverZ(x)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, 6, z)), Vector3.new(16, 26, 30), Enum.Material.Air)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -9, z)), Vector3.new(16, 4, 30), Enum.Material.Mud)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -5, z)), Vector3.new(16, 4, 26), Enum.Material.Water)
		for _, side in ipairs({ -1, 1 }) do
			terrain:FillBlock(CFrame.new(o + Vector3.new(x, -0.6, z + side * 17)), Vector3.new(14, 1.2, 4), Enum.Material.Mud)
			if rng:NextNumber() < 0.35 then
				terrain:FillCylinder(CFrame.new(o + Vector3.new(x + rng:NextNumber(-5, 5), -0.5, z + side * rng:NextNumber(19, 24))), 1, rng:NextNumber(3, 6), Enum.Material.Grass)
			end
		end
	end
	local wz = riverZ(-380)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-412, 23, wz)), Vector3.new(24, 48, 30), Enum.Material.Rock)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-412, 47.5, wz)), Vector3.new(24, 1, 10), Enum.Material.Water)
	local fall = model(f, "Waterfall")
	block(fall, "Fall", Vector3.new(2, 50, 10), CFrame.new(-399, 23, wz), Color3.fromRGB(110, 175, 210), Enum.Material.Glass, { Transparency = 0.25, CanCollide = false })
	block(fall, "FallFoam", Vector3.new(1, 50, 6), CFrame.new(-397.6, 23, wz), Color3.fromRGB(230, 245, 255), Enum.Material.SmoothPlastic, { Transparency = 0.45, CanCollide = false })
	local pool = block(fall, "Mist", Vector3.new(10, 3, 18), CFrame.new(-388, -2, wz), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false })
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
	mist.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 8) })
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	mist.Lifetime = NumberRange.new(1.5, 2.5)
	mist.Speed = NumberRange.new(2, 5)
	mist.Rate = 12
	mist.Parent = pool
	terrain:FillBall(o + Vector3.new(-388, -6, wz), 12, Enum.Material.Water)
	placeSign(f, "RATTLESNAKE RIVER", -350, wz - 26, 0)
end

local function coveredBridge(f, x)
	local m = model(f, "CoveredBridge")
	local z = riverZ(x)
	local length, width = 48, 12
	local red = Color3.fromRGB(150, 50, 40)
	block(m, "Deck", Vector3.new(width, 1, length), CFrame.new(x, 0.9, z), C.WoodLight, Enum.Material.WoodPlanks)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "WallLow", Vector3.new(0.6, 3.5, length), CFrame.new(x + side * width / 2, 3.15, z), red, Enum.Material.WoodPlanks)
		block(m, "WallHigh", Vector3.new(0.6, 2.5, length), CFrame.new(x + side * width / 2, 8.3, z), red, Enum.Material.WoodPlanks)
		for zz = -length / 2, length / 2, 6 do
			block(m, "WallPost", Vector3.new(0.7, 9.6, 0.7), CFrame.new(x + side * width / 2, 5.6, z + zz), C.WoodDark, Enum.Material.Wood)
		end
		block(m, "Roof", Vector3.new(width * 0.62, 0.6, length + 2), CFrame.new(x + side * width * 0.26, 11.6, z) * CFrame.Angles(0, 0, side * -0.5), C.Roof, Enum.Material.WoodPlanks)
		block(m, "Pier", Vector3.new(4, 10, 4), CFrame.new(x + side * 4, -4.5, z), Color3.fromRGB(140, 130, 120), Enum.Material.Cobblestone)
	end
	for _, end_ in ipairs({ -1, 1 }) do
		local gable = block(m, "Gable", Vector3.new(width, 2.4, 0.5), CFrame.new(x, 10.8, z + end_ * length / 2), red, Enum.Material.WoodPlanks)
		if end_ == -1 then
			sign(gable, Enum.NormalId.Front, "RIVER CROSSING", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
		end
		block(m, "Ramp", Vector3.new(width, 0.8, 8), CFrame.new(x, 0.45, z + end_ * (length / 2 + 3.6)) * CFrame.Angles(end_ * 0.12, 0, 0), C.WoodLight, Enum.Material.WoodPlanks)
	end
	lanternPost(m, x - width / 2 - 1.5, z - length / 2 - 2)
	lanternPost(m, x + width / 2 + 1.5, z + length / 2 + 2)
end

local function railwayTrestle(f, x)
	local m = model(f, "RailwayTrestle")
	local z = riverZ(x)
	block(m, "TrestleDeck", Vector3.new(8, 0.6, 36), CFrame.new(x, -0.3, z), C.WoodDark, Enum.Material.WoodPlanks)
	for zz = -15, 15, 6 do
		for _, dx in ipairs({ -3, 3 }) do
			block(m, "TrestleLeg", Vector3.new(0.8, 10, 0.8), CFrame.new(x + dx, -5, z + zz) * CFrame.Angles(0, 0, dx > 0 and -0.12 or 0.12), C.WoodDark, Enum.Material.Wood)
		end
		block(m, "Brace", Vector3.new(0.4, 0.4, 8.6), CFrame.new(x, -4.5, z + zz) * CFrame.Angles(0, math.pi / 2, 0.8), C.Wood, Enum.Material.Wood)
		block(m, "Brace", Vector3.new(0.4, 0.4, 8.6), CFrame.new(x, -4.5, z + zz) * CFrame.Angles(0, math.pi / 2, -0.8), C.Wood, Enum.Material.Wood)
	end
end

local function goldCamp(f, x)
	local m = model(f, "GoldPanningCamp")
	local z = riverZ(x) - 26 
	tent(m, x - 12, z - 8, 0.3, 0.9)
	tent(m, x + 10, z - 10, -0.4, 1)
	block(m, "Sluice", Vector3.new(2.4, 1, 18), CFrame.new(x, 1.6, z + 10) * CFrame.Angles(-0.14, 0, 0), C.Wood, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -1.3, 1.3 }) do
		block(m, "SluiceSide", Vector3.new(0.3, 1.4, 18), CFrame.new(x + dx, 2.1, z + 10) * CFrame.Angles(-0.14, 0, 0), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "SluiceWater", Vector3.new(2, 0.2, 17), CFrame.new(x, 2.15, z + 10) * CFrame.Angles(-0.14, 0, 0), Color3.fromRGB(100, 160, 190), Enum.Material.Glass, { Transparency = 0.3, CanCollide = false })
	for i = 1, 3 do
		small(cylinder(m, "GoldPan", 0.25, 2, CFrame.new(x - 5 + i * 2.2, 0.2, z + 4) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(120, 110, 100), Enum.Material.Metal))
	end
	for i = 1, 6 do
		small(block(m, "Nugget", Vector3.new(0.5, 0.4, 0.5), CFrame.new(x - 6 + rng:NextNumber(0, 6), 0.3, z + 3.5 + rng:NextNumber(-0.5, 0.5)), C.Gold, Enum.Material.Metal, { Shape = Enum.PartType.Ball }))
	end
	block(m, "Campfire", Vector3.new(2.4, 0.4, 2.4), CFrame.new(x - 1, 0.2, z - 14), Color3.fromRGB(60, 40, 30), Enum.Material.Slate)
	local fire = small(block(m, "Fire", Vector3.new(1, 1, 1), CFrame.new(x - 1, 0.9, z - 14), Color3.fromRGB(255, 140, 40), Enum.Material.Neon, { Transparency = 0.3, CanCollide = false }))
	local flame = Instance.new("Fire")
	flame.Size = 4
	flame.Heat = 6
	flame.Parent = fire
	barrel(m, x + 4, z - 16)
	crate(m, x + 6.5, z - 15)
	placeSign(m, "GOLD CLAIM · NO JUMPERS", x - 22, z, math.pi / 2)
end

local function ruin(parent, name, cf, width, depth, height, lean)
	local m = model(parent, name:gsub(" ", ""))
	local grey = Color3.fromRGB(128 + rng:NextInteger(-12, 12), 116, 100)
	local function at(o)
		return cf * o
	end
	block(m, "BackWall", Vector3.new(width, height * 0.7, 1), at(CFrame.new(0, height * 0.35, depth)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWall", Vector3.new(1, height, depth), at(CFrame.new(-width / 2, height / 2, depth / 2)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWallStub", Vector3.new(1, height * 0.4, depth * 0.5), at(CFrame.new(width / 2, height * 0.2, depth * 0.75)), grey, Enum.Material.WoodPlanks)
	local front = block(m, "FalseFront", Vector3.new(width + 1, height + 5, 1), at(CFrame.new(0, (height + 5) / 2, -0.5) * CFrame.Angles(lean or 0.06, 0, (lean or 0.06) * 0.5)), grey, Enum.Material.WoodPlanks)
	local board = block(m, "SignBoard", Vector3.new(width - 2, 3, 0.3), at(CFrame.new(0.4, height + 1.8, -1.2) * CFrame.Angles(lean or 0.06, 0, 0.12)), Color3.fromRGB(90, 76, 62), Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(200, 185, 160), nil, Enum.Font.Fondamento)
	block(m, "Doorway", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), Color3.fromRGB(20, 16, 14), Enum.Material.SmoothPlastic)
	for i = -1, 1 do
		block(m, "Board", Vector3.new(4, 0.5, 0.2), at(CFrame.new(0, 3 + i * 1.6, -1.3) * CFrame.Angles(0, 0, i * 0.2)), Color3.fromRGB(110, 92, 70), Enum.Material.Wood)
	end
	for i = 1, 4 do
		block(m, "RoofPlank", Vector3.new(width * 0.5, 0.4, 2), at(CFrame.new(rng:NextNumber(-width / 4, width / 4), height - i * 0.8, depth * i / 5) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.6, 0.6))), C.WoodDark, Enum.Material.WoodPlanks)
	end
	for _ = 1, 3 do
		block(m, "Rubble", Vector3.new(rng:NextNumber(1, 3), 0.5, rng:NextNumber(2, 5)), at(CFrame.new(rng:NextNumber(-width / 3, width / 3), 0.25, depth * rng:NextNumber(0.2, 0.8)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)), grey, Enum.Material.WoodPlanks)
	end
	return m
end

local function ghostTown(f, cx, cz)
	local m = model(f, "GhostTown")
	local names = { "SALOON", "ASSAY OFFICE", "DRY GOODS", "UNDERTAKER", "HOTEL" }
	for i, name in ipairs(names) do
		local side = (i % 2 == 1) and -1 or 1
		local z = cz + 40 - (i - 1) * 20
		local cf = CFrame.new(cx + side * 20, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		ruin(m, name, cf, 16, 18, 13, rng:NextNumber(0.03, 0.12) * (i % 2 == 0 and -1 or 1))
	end
	cylinder(m, "FallenTank", 10, 8, CFrame.new(cx + 6, 3.5, cz - 52) * CFrame.Angles(0, 0.6, 0.15), C.WoodDark, Enum.Material.WoodPlanks)
	local gx, gz = cx - 52, cz - 30
	for i = 0, 8 do
		local x = gx + (i % 3) * 6 + rng:NextNumber(-1, 1)
		local z = gz + math.floor(i / 3) * 7
		local tilt = rng:NextNumber(-0.25, 0.25)
		block(m, "CrossPost", Vector3.new(0.5, 4, 0.5), CFrame.new(x, 1.8, z) * CFrame.Angles(0, 0, tilt), C.WoodDark, Enum.Material.Wood)
		block(m, "CrossBar", Vector3.new(2.2, 0.45, 0.5), CFrame.new(x, 2.8, z) * CFrame.Angles(0, 0, tilt), C.WoodDark, Enum.Material.Wood)
		block(m, "Mound", Vector3.new(2.4, 0.6, 4), CFrame.new(x, 0.2, z + 2.4), Color3.fromRGB(150, 120, 90), Enum.Material.Ground)
	end
	fenceLine(m, gx - 4, gz - 4, gz + 22)
	wagon(m, cx - 4, cz + 8, 2.6)
	barrel(m, cx + 8, cz - 10)
	barrel(m, cx + 9.5, cz - 12)
	placeSign(m, "DUSTWATER · POP. 0", cx, cz + 64, 0)
end

local function ranch(f, cx, cz)
	local m = model(f, "HorseRanch")
	local red = Color3.fromRGB(160, 46, 38)
	local bx, bz = cx + 34, cz + 8
	block(m, "BarnBody", Vector3.new(26, 16, 32), CFrame.new(bx, 8, bz), red, Enum.Material.WoodPlanks)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "BarnRoofLow", Vector3.new(9, 0.8, 34), CFrame.new(bx + side * 10.5, 18.5, bz) * CFrame.Angles(0, 0, side * -1), C.Roof, Enum.Material.WoodPlanks)
		block(m, "BarnRoofHigh", Vector3.new(9, 0.8, 34), CFrame.new(bx + side * 4.4, 23.4, bz) * CFrame.Angles(0, 0, side * -0.35), C.Roof, Enum.Material.WoodPlanks)
	end
	block(m, "BarnDoor", Vector3.new(10, 11, 0.4), CFrame.new(bx, 5.5, bz - 16.1), C.WoodDark, Enum.Material.WoodPlanks)
	for _, ang in ipairs({ 0.75, -0.75 }) do
		block(m, "DoorX", Vector3.new(0.6, 14, 0.2), CFrame.new(bx, 5.5, bz - 16.4) * CFrame.Angles(0, 0, ang), C.White, Enum.Material.Wood)
	end
	local loft = block(m, "LoftSign", Vector3.new(12, 2.6, 0.3), CFrame.new(bx, 14, bz - 16.2), C.White, Enum.Material.Wood)
	sign(loft, Enum.NormalId.Front, "LUCKY HORSESHOE RANCH", red, nil, Enum.Font.Fondamento)
	for i = 1, 6 do
		hayBale(m, bx - 18 + (i % 3) * 3.2, bz - 6 + math.floor(i / 4) * 2.6, math.pi / 2)
	end
	westernBuilding(m, "RANCH HOUSE", CFrame.new(cx - 30, 0, cz - 4), 18, 16, 10, C.WoodLight)
	local kx, kz = cx, cz + 34
	corral(m, kx, kz, 16, -math.pi / 2)
	for i = 1, 3 do
		horse(m, CFrame.new(kx + rng:NextNumber(-8, 8), 0, kz + rng:NextNumber(-6, 8)) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0), HORSE_COATS[i])
	end
	block(m, "Trough", Vector3.new(2.4, 1.6, 7), CFrame.new(kx + 11, 0.8, kz), C.Wood, Enum.Material.WoodPlanks)
	block(m, "TroughWater", Vector3.new(2, 0.2, 6.6), CFrame.new(kx + 11, 1.55, kz), Color3.fromRGB(80, 130, 160), Enum.Material.Glass, { Transparency = 0.2 })
	for i = 1, 4 do
		cow(m, CFrame.new(bx + 22 + rng:NextNumber(-4, 6), 0, bz - 12 + i * 8) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0))
	end
	fenceLine(m, bx + 32, bz - 20, bz + 30)
	windmill(m, cx - 10, cz + 4)
	placeSign(m, "LUCKY HORSESHOE RANCH", cx - 8, cz - 40, 0)
end

local function fort(f, cx, cz)
	local m = model(f, "FortDust")
	local half = 30
	local log = Color3.fromRGB(110, 78, 50)
	for _, wall in ipairs({ { 0, -half, "X" }, { 0, half, "X" }, { -half, 0, "Z" }, { half, 0, "Z" } }) do
		for t = -half, half, 2.2 do
			local x = wall[3] == "X" and cx + t or cx + wall[1]
			local z = wall[3] == "X" and cz + wall[2] or cz + t
			local isGate = wall[3] == "X" and wall[2] > 0 and math.abs(t) < 6
			if not isGate then
				local h = 13 + rng:NextNumber(-0.6, 0.6)
				cylinder(m, "Log", h, 2, upright(x, h / 2, z), log, Enum.Material.Wood)
				small(block(m, "LogTip", Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, h + 0.4, z) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), log, Enum.Material.Wood))
			end
		end
	end
	for _, wall in ipairs({ { 0, -half + 2.5, 2 * half, 3 }, { 0, half - 2.5, 2 * half, 3 }, { -half + 2.5, 0, 3, 2 * half }, { half - 2.5, 0, 3, 2 * half } }) do
		block(m, "Walkway", Vector3.new(wall[3], 0.6, wall[4]), CFrame.new(cx + wall[1], 8.5, cz + wall[2]), C.WoodLight, Enum.Material.WoodPlanks)
	end
	for _, side in ipairs({ -1, 1 }) do
		block(m, "GateDoor", Vector3.new(6, 12, 0.8), CFrame.new(cx + side * 9, 6, cz + half + 3) * CFrame.Angles(0, side * 1.1, 0), C.WoodDark, Enum.Material.WoodPlanks)
	end
	local gateSign = block(m, "GateSign", Vector3.new(14, 3, 0.5), CFrame.new(cx, 15, cz + half + 0.5), C.WoodDark, Enum.Material.Wood)
	sign(gateSign, Enum.NormalId.Back, "FORT DUST", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local tx, tz = cx + sx * half, cz + sz * half
			for _, lx in ipairs({ -2.5, 2.5 }) do
				for _, lz in ipairs({ -2.5, 2.5 }) do
					block(m, "TowerLeg", Vector3.new(0.8, 18, 0.8), CFrame.new(tx + lx, 9, tz + lz), C.WoodDark, Enum.Material.Wood)
				end
			end
			block(m, "TowerFloor", Vector3.new(7, 0.6, 7), CFrame.new(tx, 16, tz), C.WoodLight, Enum.Material.WoodPlanks)
			block(m, "TowerRail", Vector3.new(7, 2, 0.4), CFrame.new(tx, 17.3, tz - 3.3), C.Wood, Enum.Material.WoodPlanks)
			block(m, "TowerRail", Vector3.new(7, 2, 0.4), CFrame.new(tx, 17.3, tz + 3.3), C.Wood, Enum.Material.WoodPlanks)
			block(m, "TowerRoof", Vector3.new(8, 0.6, 8), CFrame.new(tx, 21, tz), C.Roof, Enum.Material.WoodPlanks)
		end
	end
	westernBuilding(m, "BARRACKS", CFrame.new(cx, 0, cz - 10), 22, 14, 10, C.Wood)
	flag(m, cx + 14, cz + 12, 22, FLAG_PALETTES[2], 0)
	for _, side in ipairs({ -1, 1 }) do
		local x, z = cx + side * 12, cz + 18
		cylinder(m, "CannonBarrel", 6, 1.4, CFrame.new(x, 2.3, z) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.15), Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
		for _, dx in ipairs({ -1, 1 }) do
			cylinder(m, "CannonWheel", 0.5, 3, CFrame.new(x + dx * 1.2, 1.5, z + 0.5), C.WoodDark, Enum.Material.Wood)
		end
		for k = 1, 3 do
			small(block(m, "Cannonball", Vector3.new(1, 1, 1), CFrame.new(x + side * 3, 0.5, z - 1 + k * 1.1), Color3.fromRGB(30, 30, 30), Enum.Material.Metal, { Shape = Enum.PartType.Ball }))
		end
	end
	for i = 1, 5 do
		crate(m, cx - 22 + rng:NextNumber(-2, 2), cz + 14 + i * 2.6)
	end
	barrel(m, cx + 22, cz + 18)
	barrel(m, cx + 22, cz + 21)
	lanternPost(m, cx - 7, cz + half + 3)
	lanternPost(m, cx + 7, cz + half + 3)
end

local function crossroads(f, x, z)
	local m = model(f, "Signpost")
	block(m, "Post", Vector3.new(0.8, 14, 0.8), CFrame.new(x, 7, z), C.WoodDark, Enum.Material.Wood)
	local signs = {
		{ "RIVER & BRIDGE", 0, 0 },
		{ "RANCH", 0.5, 1 },
		{ "TOWN · STATION", math.pi / 2, 2 },
		{ "FORT DUST", math.pi, 3 },
		{ "GHOST TOWN", -math.pi / 2 - 0.2, 4 },
		{ "OASIS · MINE", -math.pi / 2 + 0.5, 5 },
	}
	for _, def in ipairs(signs) do
		local cf = CFrame.new(x, 12.5 - def[3] * 1.5, z) * CFrame.Angles(0, -def[2] + math.pi / 2, 0) * CFrame.new(3.2, 0, 0)
		local board = block(m, "Arrow", Vector3.new(6, 1.2, 0.3), cf, C.WoodLight, Enum.Material.WoodPlanks)
		sign(board, Enum.NormalId.Front, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
		sign(board, Enum.NormalId.Back, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
	end
end

local function buildNewPlaces()
	local f = folder("NewPlaces")
	flatten(140, 220, 75) 
	flatten(10, -410, 50) 
	flatten(-170, -40, 70) 
	flatten(-200, riverZ(-200) - 30, 30) 
	buildRiver(f)
	coveredBridge(f, 0)
	railwayTrestle(f, 440)
	goldCamp(f, -200)
	ghostTown(f, -170, -40)
	ranch(f, 140, 215)
	fort(f, 10, -410)
	crossroads(f, 30, 140)
	road(0, 210, 14, 100) 
	road(0, riverZ(0) + 60, 14, 70) 
	road(140, 150, 12, 100) 
	road(-170, -40, 14, 150) 
	road(-170, 92, 14, 116) 
	road(5, -335, 12, 90) 
	road(-200, riverZ(-200) - 60, 12, 70) 
end

local D = {
	Sage = Color3.fromRGB(128, 138, 100),
	SageDark = Color3.fromRGB(100, 112, 80),
	Straw = Color3.fromRGB(214, 190, 120),
	Pad = Color3.fromRGB(96, 138, 70),
	Fruit = Color3.fromRGB(200, 60, 100),
	Bark = Color3.fromRGB(110, 92, 70),
	Spike = Color3.fromRGB(120, 140, 70),
	Bone = Color3.fromRGB(236, 228, 210),
	Rock = Color3.fromRGB(176, 128, 96),
	RockDark = Color3.fromRGB(140, 98, 72),
	Grey = Color3.fromRGB(150, 146, 140),
}

local function decor(p)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

local CELL = 8
local occupied = {}
local function markCircle(x, z, r)
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do
		for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
			occupied[cx .. "," .. cz] = true
		end
	end
end
local function markRect(x, z, sx, sz)
	markCircle(x, z, math.max(sx, sz) / 2) 
end
local function isFree(x, z, r)
	if math.abs(z - riverZ(x)) < 26 + r and x > -400 and x < 580 then
		return false
	end
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do
		for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
			if occupied[cx .. "," .. cz] then
				return false
			end
		end
	end
	return true
end
local function mapOccupied()
	occupied = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			local p = d.Position - origin
			local size = d.Size
			markCircle(p.X, p.Z, math.max(size.X, size.Z) / 2 + 4)
		end
	end
	markRect(0, -50, 40, 440)
	markRect(260, -40, 44, 260)
	markRect(130, 100, 270, 26)
	markRect(0, 210, 24, 110)
	markRect(140, 150, 22, 110)
	markRect(-170, -40, 24, 160)
	markRect(-170, 92, 24, 126)
	markRect(5, -335, 22, 100)
	markCircle(0, 150, 30)
end

local function scatter(n, radius, fn)
	local placed, tries = 0, 0
	while placed < n and tries < n * 12 do
		tries = tries + 1
		local x, z = rng:NextNumber(-470, 470), rng:NextNumber(-470, 470)
		if isFree(x, z, radius) then
			markCircle(x, z, radius)
			fn(x, z)
			placed = placed + 1
		end
	end
	return placed
end

local function sagebrush(parent, x, z)
	local m = model(parent, "Sagebrush")
	for i = 1, 3 do
		local s = rng:NextNumber(1.2, 2.2)
		decor(block(m, "Leaves", Vector3.new(s * 1.2, s * 0.8, s), CFrame.new(x + rng:NextNumber(-0.8, 0.8), s * 0.35, z + rng:NextNumber(-0.8, 0.8)) * CFrame.Angles(0, rng:NextNumber(0, 3), rng:NextNumber(-0.2, 0.2)), i % 2 == 0 and D.Sage or D.SageDark, Enum.Material.Grass))
	end
end

local function grassTuft(parent, x, z)
	local m = model(parent, "GrassTuft")
	for i = 1, 4 do
		local a = i / 4 * math.pi * 2
		decor(block(m, "Blade", Vector3.new(0.18, rng:NextNumber(0.9, 1.6), 0.18), CFrame.new(x + math.cos(a) * 0.25, 0.55, z + math.sin(a) * 0.25) * CFrame.Angles(math.sin(a) * 0.35, 0, -math.cos(a) * 0.35), D.Straw, Enum.Material.Grass))
	end
end

local function pricklyPear(parent, x, z)
	local m = model(parent, "PricklyPear")
	local pads = {
		{ 0, 0.8, 0, 0 }, { -0.7, 1.7, 0.1, 0.4 }, { 0.7, 1.6, -0.1, -0.35 }, { 0.2, 2.6, 0, 0.15 },
	}
	for i, pd in ipairs(pads) do
		local cf = CFrame.new(x + pd[1], pd[2], z + pd[3]) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), pd[4])
		block(m, "Pad", Vector3.new(1.2, 1.4, 0.35), cf, D.Pad, Enum.Material.Grass)
		if i > 1 then
			decor(block(m, "Fruit", Vector3.new(0.3, 0.3, 0.3), cf * CFrame.new(0.3, 0.75, 0), D.Fruit, Enum.Material.SmoothPlastic))
		end
	end
end

local function spikyTuft(parent, cf)
	for _, a in ipairs({ 0, math.pi / 4 }) do
		decor(block(parent, "Spikes", Vector3.new(1.6, 0.25, 0.25), cf * CFrame.Angles(0, a, math.pi / 4), D.Spike, Enum.Material.Grass))
		decor(block(parent, "Spikes", Vector3.new(0.25, 1.6, 0.25), cf * CFrame.Angles(a, 0, 0), D.Spike, Enum.Material.Grass))
	end
end

local function joshuaTree(parent, x, z)
	local m = model(parent, "JoshuaTree")
	local h = rng:NextNumber(7, 10)
	block(m, "Trunk", Vector3.new(1.1, h, 1.1), CFrame.new(x, h / 2, z), D.Bark, Enum.Material.Wood)
	for i = 1, rng:NextInteger(2, 3) do
		local a = i / 3 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local len = rng:NextNumber(2.5, 4)
		local base = CFrame.new(x, h * rng:NextNumber(0.6, 0.9), z) * CFrame.Angles(0, a, 0) * CFrame.Angles(0, 0, 0.8)
		block(m, "Arm", Vector3.new(0.7, len, 0.7), base * CFrame.new(0, len / 2, 0), D.Bark, Enum.Material.Wood)
		spikyTuft(m, base * CFrame.new(0, len + 0.4, 0))
	end
	spikyTuft(m, CFrame.new(x, h + 0.5, z))
end

local function boulders(parent, x, z)
	local m = model(parent, "Boulders")
	for i = 1, rng:NextInteger(2, 4) do
		local s = rng:NextNumber(2, 5.5)
		block(m, "Boulder", Vector3.new(s * rng:NextNumber(0.9, 1.4), s * 0.8, s), CFrame.new(x + rng:NextNumber(-3, 3), s * 0.3, z + rng:NextNumber(-3, 3)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 3), rng:NextNumber(-0.3, 0.3)), i % 2 == 0 and D.Rock or D.RockDark, Enum.Material.Sandstone)
	end
end

local function hoodoo(parent, x, z)
	local m = model(parent, "Hoodoo")
	local y = 0
	local w = rng:NextNumber(5, 7)
	for i = 1, 4 do
		local h = rng:NextNumber(3, 5)
		block(m, "Layer", Vector3.new(w, h, w * 0.9), CFrame.new(x + rng:NextNumber(-0.4, 0.4), y + h / 2, z) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), i % 2 == 0 and D.Rock or D.RockDark, Enum.Material.Sandstone)
		y = y + h
		w = w * rng:NextNumber(0.7, 0.85)
	end
	block(m, "Cap", Vector3.new(w * 2.2, 1.6, w * 2), CFrame.new(x, y + 0.8, z) * CFrame.Angles(0, rng:NextNumber(0, 2), 0.05), D.RockDark, Enum.Material.Slate)
end

local function bones(parent, x, z)
	local m = model(parent, "Bones")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0.3, z) * CFrame.Angles(0, yaw, 0)
	decor(block(m, "Spine", Vector3.new(0.35, 0.35, 4), base, D.Bone, Enum.Material.SmoothPlastic))
	for i = -2, 2 do
		for _, side in ipairs({ -1, 1 }) do
			decor(block(m, "Rib", Vector3.new(0.2, 1.6, 0.2), base * CFrame.new(side * 0.6, 0.6, i * 0.6) * CFrame.Angles(0, 0, side * -0.5), D.Bone, Enum.Material.SmoothPlastic))
		end
	end
	decor(block(m, "Skull", Vector3.new(1, 0.8, 1.6), base * CFrame.new(0, 0.1, 2.8), D.Bone, Enum.Material.SmoothPlastic))
	for _, side in ipairs({ -1, 1 }) do
		decor(block(m, "Horn", Vector3.new(1.2, 0.2, 0.2), base * CFrame.new(side * 0.9, 0.4, 2.6) * CFrame.Angles(0, 0, side * 0.5), D.Bone, Enum.Material.SmoothPlastic))
	end
end

local function brokenWagon(parent, x, z)
	local m = model(parent, "BrokenWagon")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	block(m, "Bed", Vector3.new(5, 0.5, 9), base * CFrame.new(0, 1.1, 0) * CFrame.Angles(0.08, 0, 0.25), C.WoodDark, Enum.Material.WoodPlanks)
	block(m, "Side", Vector3.new(0.4, 1.6, 9), base * CFrame.new(2.4, 1.6, 0) * CFrame.Angles(0, 0, 0.3), C.Wood, Enum.Material.WoodPlanks)
	cylinder(m, "Wheel", 0.5, 4, base * CFrame.new(-2.8, 2, 2.8), C.WoodDark, Enum.Material.Wood)
	cylinder(m, "FallenWheel", 0.5, 4, base * CFrame.new(3.5, 0.3, -3.5) * CFrame.Angles(0, 0, math.pi / 2), C.WoodDark, Enum.Material.Wood)
	for i = 1, 3 do
		decor(block(m, "Plank", Vector3.new(0.5, 0.25, rng:NextNumber(3, 5)), base * CFrame.new(rng:NextNumber(-4, 4), 0.15, rng:NextNumber(-6, 6)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), C.WoodLight, Enum.Material.WoodPlanks))
	end
end

local function oldFence(parent, x, z)
	local m = model(parent, "OldFence")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local n = rng:NextInteger(3, 5)
	for i = 1, n do
		block(m, "Post", Vector3.new(0.5, 4, 0.5), base * CFrame.new(0, 2, (i - 1) * 4) * CFrame.Angles(rng:NextNumber(-0.25, 0.25), 0, rng:NextNumber(-0.25, 0.25)), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Rail", Vector3.new(0.3, 0.3, (n - 1) * 4), base * CFrame.new(0, 3, (n - 1) * 2) * CFrame.Angles(0.05, 0, 0), C.Wood, Enum.Material.Wood)
	block(m, "FallenRail", Vector3.new(0.3, 0.3, 4), base * CFrame.new(0.8, 0.2, (n - 1) * 2) * CFrame.Angles(0, 0.3, 0), C.Wood, Enum.Material.Wood)
end

local function pebbles(parent, x, z)
	local m = model(parent, "Pebbles")
	for _ = 1, 3 do
		local s = rng:NextNumber(0.5, 1.1)
		decor(block(m, "Pebble", Vector3.new(s, s * 0.6, s * 0.8), CFrame.new(x + rng:NextNumber(-1.5, 1.5), s * 0.2, z + rng:NextNumber(-1.5, 1.5)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), D.Grey, Enum.Material.Slate))
	end
end

local function buildDesertDetail()
	local f = folder("DesertDetail")
	mapOccupied()
	local terrain = workspace.Terrain
	scatter(24, 34, function(x, z)
		local r = rng:NextNumber(22, 40)
		terrain:FillBall(origin + Vector3.new(x, -r * 0.86, z), r, Enum.Material.Sand)
	end)
	local mats = { Enum.Material.Ground, Enum.Material.Sandstone, Enum.Material.Ground, Enum.Material.Salt }
	scatter(36, 10, function(x, z)
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, -0.45, z)), 1, rng:NextNumber(5, 14), mats[rng:NextInteger(1, #mats)])
	end)
	if isFree(380, -390, 50) then
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(380, -0.45, -390)), 1, 55, Enum.Material.Salt)
		markCircle(380, -390, 55)
	end
	scatter(8, 8, function(x, z) hoodoo(f, x, z) end)
	scatter(14, 6, function(x, z) joshuaTree(f, x, z) end)
	scatter(45, 5, function(x, z) boulders(f, x, z) end)
	scatter(6, 7, function(x, z) brokenWagon(f, x, z) end)
	scatter(12, 9, function(x, z) oldFence(f, x, z) end)
	scatter(10, 4, function(x, z) bones(f, x, z) end)
	scatter(30, 2, function(x, z) pricklyPear(f, x, z) end)
	scatter(120, 2, function(x, z) sagebrush(f, x, z) end)
	scatter(80, 1, function(x, z) grassTuft(f, x, z) end)
	scatter(60, 2, function(x, z) pebbles(f, x, z) end)
end

local function buildRaceDetail()
	local f = folder("RaceDetail")
	local marks = { "START", "1 FURLONG", "2 FURLONGS", "3 FURLONGS", "4 FURLONGS", "5 FURLONGS", "6 FURLONGS", "7 FURLONGS", "1 MILE" }
	for i, text in ipairs(marks) do
		local z = 120 - (i - 1) * 42
		if z < -250 then
			break
		end
		local post = block(f, "MarkerPost", Vector3.new(0.6, 5, 0.6), CFrame.new(17, 2.5, z - 6), C.White, Enum.Material.Wood)
		local board = block(f, "MarkerBoard", Vector3.new(0.3, 1.6, 4.2), CFrame.new(17, 5.4, z - 6), C.White, Enum.Material.Wood)
		sign(board, Enum.NormalId.Left, text, C.Red, nil, Enum.Font.Fondamento)
		sign(board, Enum.NormalId.Right, text, C.Red, nil, Enum.Font.Fondamento)
		decor(post)
	end
	for i = 0, 5 do
		local z = 96 - i * 64
		hangingLine(f, Vector3.new(-22, 15, z), Vector3.new(22, 15, z - 16), 10, "pennants")
	end
	local tx, tz = 22, 100
	for _, dx in ipairs({ -2.5, 2.5 }) do
		for _, dz in ipairs({ -2.5, 2.5 }) do
			block(f, "TowerLeg", Vector3.new(0.6, 12, 0.6), CFrame.new(tx + dx, 6, tz + dz), C.WoodDark, Enum.Material.Wood)
		end
	end
	block(f, "TowerFloor", Vector3.new(7, 0.6, 7), CFrame.new(tx, 12.3, tz), C.WoodLight, Enum.Material.WoodPlanks)
	block(f, "TowerRail", Vector3.new(7, 2, 0.3), CFrame.new(tx, 13.6, tz - 3.4), C.White, Enum.Material.Wood)
	block(f, "TowerRail", Vector3.new(0.3, 2, 7), CFrame.new(tx - 3.4, 13.6, tz), C.White, Enum.Material.Wood)
	block(f, "TowerRoof", Vector3.new(8, 0.5, 8), CFrame.new(tx, 17, tz) * CFrame.Angles(0.1, 0, 0), C.Red, Enum.Material.Fabric)
	for _, dx in ipairs({ -3.5, 3.5 }) do
		block(f, "RoofPost", Vector3.new(0.4, 4.5, 0.4), CFrame.new(tx + dx, 14.8, tz - 3.5), C.WoodDark, Enum.Material.Wood)
	end
	for i = 0, 5 do
		decor(block(f, "LadderRung", Vector3.new(2, 0.2, 0.2), CFrame.new(tx, 1 + i * 2, tz + 3.4), C.WoodDark, Enum.Material.Wood))
	end
	local judgeBoard = block(f, "JudgesBoard", Vector3.new(6, 1.6, 0.3), CFrame.new(tx, 15.6, tz - 3.6), C.WoodDark, Enum.Material.Wood)
	sign(judgeBoard, Enum.NormalId.Front, "JUDGES", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for i = 0, 7 do
		local a = i / 7 * math.pi
		block(f, "HayBale", Vector3.new(3, 2, 2), CFrame.new(math.cos(a) * 9, 1, -238 - math.sin(a) * 6) * CFrame.Angles(0, -a, 0), Color3.fromRGB(214, 186, 110), Enum.Material.Grass)
	end
	local shirts = { C.Red, Color3.fromRGB(60, 90, 160), Color3.fromRGB(90, 130, 70), Color3.fromRGB(200, 170, 90), C.White, Color3.fromRGB(120, 80, 60) }
	for row = 0, 3 do
		for i = 0, 6 do
			if rng:NextNumber() < 0.75 then
				local x, y, z = -30 - row * 4, 1 + row * 1.6 + 0.5, 54 + i * 5.2 + rng:NextNumber(-1, 1)
				decor(block(f, "Spectator", Vector3.new(1.2, 1.8, 1.6), CFrame.new(x, y + 0.9, z), shirts[rng:NextInteger(1, #shirts)], Enum.Material.Fabric))
				decor(block(f, "SpectatorHead", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, y + 2.25, z), Color3.fromRGB(226, 186, 150), Enum.Material.SmoothPlastic))
				if rng:NextNumber() < 0.6 then
					decor(block(f, "SpectatorHat", Vector3.new(1.6, 0.25, 1.6), CFrame.new(x, y + 2.75, z), C.WoodDark, Enum.Material.Fabric))
				end
			end
		end
	end
	block(f, "WaterTable", Vector3.new(3, 0.4, 8), CFrame.new(-19, 2.6, 30), C.WoodLight, Enum.Material.WoodPlanks)
	for _, dz in ipairs({ -3, 3 }) do
		block(f, "TableLeg", Vector3.new(0.4, 2.4, 0.4), CFrame.new(-19, 1.2, 30 + dz), C.WoodDark, Enum.Material.Wood)
		barrel(f, -21.5, 30 + dz)
	end
	for i = -1, 1 do
		decor(block(f, "Bucket", Vector3.new(0.9, 0.9, 0.9), CFrame.new(-19, 3.25, 30 + i * 2.2), Color3.fromRGB(120, 124, 130), Enum.Material.Metal))
	end
end

local function buildCampDetail()
	local f = folder("CampDetail")
	local camp = root:FindFirstChild("TentCamp")
	if not camp then
		return
	end
	local tents = {}
	for _, d in ipairs(camp:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Campfire" then
			local p = d.Position - origin
			for i = 0, 2 do
				local a = i / 3 * math.pi * 2 + 0.4
				cylinder(f, "Log", 3.4, 0.9, CFrame.new(p.X + math.cos(a) * 3.2, 0.45, p.Z + math.sin(a) * 3.2) * CFrame.Angles(0, -a + math.pi / 2, 0), C.WoodDark, Enum.Material.Wood)
			end
			for i = 0, 2 do
				local a = i / 3 * math.pi * 2
				decor(block(f, "Tripod", Vector3.new(0.15, 3.4, 0.15), CFrame.new(p.X + math.cos(a) * 0.8, 1.6, p.Z + math.sin(a) * 0.8) * CFrame.Angles(math.sin(a) * 0.3, 0, -math.cos(a) * 0.3), C.WoodDark, Enum.Material.Wood))
			end
			decor(block(f, "Pot", Vector3.new(1, 0.8, 1), CFrame.new(p.X, 1.4, p.Z), Color3.fromRGB(50, 48, 46), Enum.Material.Metal))
			local smoke = Instance.new("Smoke")
			smoke.Color = Color3.fromRGB(150, 140, 130)
			smoke.Opacity = 0.08
			smoke.RiseVelocity = 4
			smoke.Size = 2
			smoke.Parent = d
		elseif d:IsA("Model") and d.Name == "Tent" and d:GetAttribute("TentAt") and #tents < 40 then
			table.insert(tents, d:GetAttribute("TentAt"))
		end
	end
	local made = 0
	local used = {}
	for i = 1, #tents, 2 do
		local a = tents[i]
		local b, bestD
		for j, t in ipairs(tents) do
			local d = (t - a).Magnitude
			if j ~= i and not used[j] and d > 10 and d < 30 and (not bestD or d < bestD) then
				b, bestD = t, d
				used.pick = j
			end
		end
		if b and made < 10 then
			used[i], used[used.pick] = true, true
			made = made + 1
			local across = Vector3.new(b.Z - a.Z, 0, a.X - b.X).Unit * 6
			local pa, pb = a + across, b + across
			for _, p in ipairs({ pa, pb }) do
				block(f, "LaundryPost", Vector3.new(0.35, 6.4, 0.35), CFrame.new(p.X, 3.2, p.Z), C.WoodDark, Enum.Material.Wood)
			end
			hangingLine(f, Vector3.new(pa.X, 6.1, pa.Z), Vector3.new(pb.X, 6.1, pb.Z), 5, "laundry")
		end
	end
end

local NPCS = {
	{ "Race Announcer", "Announcer", Vector3.new(-6, 0, 118), 0, "Welcome, riders! The greatest horse race in history starts right here!|Six thousand kilometers of desert, mountains and rivers. Only one can win.|Keep your Spin steady and your eyes on the trail!" },
	{ "Race Official", "Official", Vector3.new(10, 0, 100), 0, "Racers, line up behind the start banner.|No shortcuts through the town, I'm watching you.|Checkpoints are marked with flags. Don't miss one!" },
	{ "Rival Racer", "Racer", Vector3.new(-8, 0, 60), 0, "Think you can keep up? Ha!|I've trained for this race my whole life.|See you at the goal... if you make it." },
	{ "Rookie Racer", "Racer", Vector3.new(8, 0, 20), 0, "My first race! I'm so nervous...|Do you know how to do that spinning thing?|I heard someone can fire their fingernails. Scary!" },
	{ "Camp Cook", "Spectator", Vector3.new(-60, 0, -20), 12, "Beans again tonight, folks.|Eat up, the desert won't wait for you.|Stay away from the cactus juice." },
	{ "Wagon Driver", "Spectator", Vector3.new(70, 0, -80), 14, "These wheels have crossed three states already.|Need a ride? Sorry, wagons are for supplies only.|Dust storm's coming, I can feel it." },
	{ "Sheriff", "Guard", Vector3.new(272, 0, 6), 6, "No fighting on Main Street. Take it outside of town.|I've got my eye on you, stranger.|Strange powers in this race. Strange times." },
	{ "Saloon Owner", "Spectator", Vector3.new(248, 0, 40), 6, "Welcome to the saloon, partner!|Racers drink free... water, that is.|Heard the favourite spins steel balls. Odd fellow." },
	{ "Shopkeeper", "Spectator", Vector3.new(272, 0, 40), 6, "Ropes, canteens, horseshoes, all here.|Prices doubled for the race. Supply and demand!|Come back when you've got more coin." },
	{ "Townsfolk", "Spectator", Vector3.new(260, 0, -40), 30, "The racers came through town at dawn!|My money's on the cowboy with the blue scarf.|Did you see that flash of light out by the church?" },
	{ "Priest", "Spectator", Vector3.new(0, 0, -270), 10, "Peace be with you, traveller.|This mission has stood for a hundred years.|Many racers rest here before the long road." },
	{ "Stable Hand", "Spectator", Vector3.new(-66, 0, 112), 8, "Easy, easy... these horses are nervous before a race.|A good horse is worth more than gold out here.|Feed them, water them, never rush them." },
	{ "Station Master", "Official", Vector3.new(425, 1.6, 10), 10, "Next train to the east leaves at sundown.|Racers ride horses, not trains. Rules are rules!|The telegraph says the leaders passed Arizona already." },
	{ "Old Miner", "Spectator", Vector3.new(-320, 0, -335), 6, "Silver? Nah, the mine's been empty for years.|I heard strange spinning sounds down there last night.|Don't go in without a lantern." },
	{ "Oasis Traveller", "Spectator", Vector3.new(-262, 0, 178), 10, "Fresh water! First I've seen in two days.|Rest here before you cross the dunes.|The mesas make good landmarks. Don't get lost." },
	{ "Headquarters Clerk", "Official", Vector3.new(260, 18, -228), 8, "Registration is closed, I'm afraid.|The sponsors are watching every rider closely.|Prize money is fifty million dollars. Can you believe it?" },
	{ "Bridge Keeper", "Official", Vector3.new(-9, 0, 258), 6, "Toll's free during the race. Lucky you.|This bridge has survived three floods.|Don't fight on my bridge. The river's colder than it looks." },
	{ "Gold Prospector", "Spectator", Vector3.new(-196, 0, 240), 10, "Gold! There's gold in this river, I tell ya!|Keep your hands off my claim.|Found a nugget shaped like a horseshoe this morning." },
	{ "Ranch Owner", "Spectator", Vector3.new(118, 0, 196), 10, "Welcome to the Lucky Horseshoe!|Best horses west of the Mississippi.|Need a fresh mount? Win the race first." },
	{ "Cowhand", "Spectator", Vector3.new(196, 0, 214), 14, "Yee-haw! Watch the cows, they spook easy.|I rope cattle all day. Spinning? That's new.|The barn's got hay if your horse is hungry." },
	{ "Fort Captain", "Guard", Vector3.new(4, 0, -392), 8, "Fort Dust stands guard over the southern trail.|Report any strange powers to me, rider.|My soldiers saw someone fire nails from his fingers!" },
	{ "Fort Soldier", "Guard", Vector3.new(18, 0, -428), 10, "Halt! Oh, a racer. Carry on.|Watch duty again... nothing but sand.|The cannons haven't fired in years." },
	{ "Mysterious Drifter", "Spectator", Vector3.new(-168, 0, -20), 12, "Nobody's lived in Dustwater for twenty years.|The well dried up and the people left.|Some say a Stand user drained it. Who knows." },
	{ "Fisherman", "Spectator", Vector3.new(60, 0, 268), 6, "Shh, you'll scare the fish.|Caught a catfish this big yesterday!|The waterfall's to the west, if you like sightseeing." },
}

local function buildNPCMarkers()
	local f = root:FindFirstChild("NPCSpawns") or folder("NPCSpawns")
	for _, def in ipairs(NPCS) do
		local marker = block(f, def[1]:gsub(" ", ""), Vector3.new(2, 1, 2), CFrame.new(def[3] + Vector3.new(0, 0.5, 0)), Color3.fromRGB(80, 200, 255), Enum.Material.Neon, {
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		})
		marker:SetAttribute("DisplayName", def[1])
		marker:SetAttribute("Role", def[2])
		marker:SetAttribute("WanderRadius", def[4])
		marker:SetAttribute("Lines", def[5])
	end
	local wp = folder("RacerWaypoints")
	for i, z in ipairs({ 100, 0, -100, -200, -100, 0 }) do
		local p = block(wp, "Waypoint" .. i, Vector3.new(1, 1, 1), CFrame.new((i % 2 == 0) and 5 or -5, 0.5, z), Color3.new(1, 1, 1), Enum.Material.Neon, {
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		})
		p:SetAttribute("Order", i)
	end
end

local GY = {
	Stone = Color3.fromRGB(196, 164, 124),
	StoneDark = Color3.fromRGB(150, 120, 90),
	StoneLight = Color3.fromRGB(226, 202, 160),
	Trim = Color3.fromRGB(110, 84, 60),
	Glow = Color3.fromRGB(140, 230, 120),
	Window = Color3.fromRGB(40, 36, 44),
}
local GRAVITY_YARD = Vector3.new(405, 0, -385)

local function buildGravityYard(parent, flattenGround)
	local cx, cz = GRAVITY_YARD.X, GRAVITY_YARD.Z
	if flattenGround then
		pcall(function()
			workspace.Terrain:FillCylinder(CFrame.new(origin + Vector3.new(cx, 30, cz)), 60, 78, Enum.Material.Air)
			workspace.Terrain:FillCylinder(CFrame.new(origin + Vector3.new(cx, -0.5, cz)), 1, 78, Enum.Material.Sandstone)
		end)
	end
	local f = Instance.new("Model")
	f.Name = "GravityDistrict"
	local function at(x, y, z)
		return CFrame.new(cx + x, y, cz + z)
	end
	local function wall(name, size, cf, color)
		return block(f, name, size, cf, color or GY.Stone, Enum.Material.Sandstone)
	end
	wall("Plaza", Vector3.new(150, 1, 150), at(0, 0.4, 0), GY.StoneLight)
	local tw, th = 20, 72
	wall("Tower", Vector3.new(tw, th, tw), at(-40, th / 2, -40))
	for y = 8, th - 6, 10 do
		for _, face in ipairs({ { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }) do
			local off = Vector3.new(face[1] * (tw / 2 + 0.1), 0, face[2] * (tw / 2 + 0.1))
			local size = face[1] == 0 and Vector3.new(4, 5, 0.3) or Vector3.new(0.3, 5, 4)
			for k = -1, 1, 2 do
				local side = face[1] == 0 and Vector3.new(k * 4.5, 0, 0) or Vector3.new(0, 0, k * 4.5)
				block(f, "TowerWindow", size, at(-40 + off.X + side.X, y, -40 + off.Z + side.Z), GY.Window, Enum.Material.Slate)
			end
		end
		wall("TowerBand", Vector3.new(tw + 0.6, 0.6, tw + 0.6), at(-40, y + 4.5, -40), GY.StoneDark)
	end
	wall("TowerTop", Vector3.new(tw + 6, 1.4, tw + 6), at(-40, th + 0.7, -40), GY.StoneDark)
	for _, c in ipairs({ { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }) do
		wall("TowerMerlon", Vector3.new(3, 3, 3), at(-40 + c[1] * (tw / 2 + 1.5), th + 2.9, -40 + c[2] * (tw / 2 + 1.5)), GY.StoneDark)
	end
	for k, l in ipairs({ { -12, 30, -40 }, { -40, 44, -12 }, { -68, 58, -40 }, { -40, 24, -68 } }) do
		wall("FloatingLedge", Vector3.new(10, 1.2, 10), at(l[1], l[2], l[3]), k % 2 == 0 and GY.StoneDark or GY.Stone)
		block(f, "LedgeGlow", Vector3.new(10.2, 0.2, 10.2), at(l[1], l[2] - 0.7, l[3]), GY.Glow, Enum.Material.Neon)
	end
	for _, side in ipairs({ -1, 1 }) do
		wall("CanyonWall", Vector3.new(4, 46, 60), at(30 + side * 10, 23, -40))
		for y = 10, 40, 12 do
			wall("CanyonLedge", Vector3.new(2, 1, 60), at(30 + side * 7.5, y, -40), GY.StoneDark)
		end
	end
	wall("CanyonRoof", Vector3.new(24, 2, 14), at(30, 47, -64), GY.StoneDark)
	for _, z in ipairs({ -10, 50 }) do
		for _, x in ipairs({ -8, 8 }) do
			wall("BridgePillar", Vector3.new(4, 26, 4), at(x - 40, 13, z + 10))
		end
	end
	wall("SkyBridge", Vector3.new(20, 2, 66), at(-40, 27, 30), GY.StoneDark)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-49.5, 29.5, 30), GY.Trim)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-30.5, 29.5, 30), GY.Trim)
	local bx, bz, bs = 32, 32, 32
	wall("BoxFloor", Vector3.new(bs, 1, bs), at(bx, 0.9, bz), GY.StoneDark)
	wall("BoxCeiling", Vector3.new(bs, 2, bs), at(bx, bs, bz))
	wall("BoxBack", Vector3.new(bs, bs, 2), at(bx, bs / 2, bz + bs / 2))
	wall("BoxLeft", Vector3.new(2, bs, bs), at(bx - bs / 2, bs / 2, bz))
	wall("BoxRight", Vector3.new(2, bs, bs), at(bx + bs / 2, bs / 2, bz))
	block(f, "BoxGlowRing", Vector3.new(bs + 0.4, 0.4, 0.4), at(bx, bs - 1.2, bz - bs / 2 - 0.1), GY.Glow, Enum.Material.Neon)
	local sx, sz = 2, 10
	wall("SpiralPillar", Vector3.new(6, 44, 6), at(sx, 22, sz), GY.StoneDark)
	for k = 0, 23 do
		local a = k / 8 * math.pi * 2 * 0.5
		local y = 2 + k * 1.6
		block(f, "SpiralStep", Vector3.new(6, 1, 3), CFrame.new(cx + sx, y, cz + sz) * CFrame.Angles(0, a, 0) * CFrame.new(6, 0, 0), GY.Stone, Enum.Material.Sandstone)
	end
	wall("SpiralTop", Vector3.new(14, 1.2, 14), at(sx, 44.6, sz), GY.Stone)
	wall("OverhangWall", Vector3.new(40, 30, 4), at(40, 15, -2), GY.Stone)
	wall("OverhangRoof", Vector3.new(40, 2, 18), at(40, 31, -10), GY.StoneDark)
	local post = wall("SignStone", Vector3.new(14, 6, 2), at(0, 3, -70), GY.StoneDark)
	sign(post, Enum.NormalId.Front, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	sign(post, Enum.NormalId.Back, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	f.Parent = parent
	return f
end

local XD = {
	Mansion = Vector3.new(-180, 0, 110),
	Colosseum = Vector3.new(100, 0, -260),
	Prison = Vector3.new(-170, 0, -185),
	Launch = Vector3.new(-120, 0, 390),
}
SBRMapBuilder.ExtraDistricts = XD

local MANSION = {
	Stone = Color3.fromRGB(70, 62, 74),
	StoneLight = Color3.fromRGB(104, 94, 110),
	Roof = Color3.fromRGB(40, 34, 48),
	Trim = Color3.fromRGB(150, 120, 60),
	Window = Color3.fromRGB(255, 196, 110),
	Floor = Color3.fromRGB(120, 30, 36),
	Iron = Color3.fromRGB(30, 28, 32),
}

local function npcMarker(parent, name, role, pos, wander, lines)
	local marker = block(parent, name:gsub(" ", ""), Vector3.new(2, 1, 2), CFrame.new(pos + Vector3.new(0, 0.5, 0)), Color3.fromRGB(80, 200, 255), Enum.Material.Neon, {
		Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
	})
	marker:SetAttribute("DisplayName", name)
	marker:SetAttribute("Role", role)
	marker:SetAttribute("WanderRadius", wander)
	marker:SetAttribute("Lines", lines)
end

local function buildMansion(parent, npcs)
	local c = XD.Mansion
	local f = Instance.new("Model")
	f.Name = "DioMansion"
	f:SetAttribute("Version", 2)
	local M = MANSION
	local MARBLE, MARBLE_D = Color3.fromRGB(226, 220, 214), Color3.fromRGB(60, 54, 64)
	local HEDGE, ROSE = Color3.fromRGB(46, 78, 50), Color3.fromRGB(170, 26, 40)
	local BOOKS = { Color3.fromRGB(120, 30, 34), Color3.fromRGB(40, 60, 100), Color3.fromRGB(60, 90, 50), Color3.fromRGB(150, 110, 50), Color3.fromRGB(70, 40, 80) }
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	local function wall(name, size, cf, color, mat)
		return block(f, name, size, cf, color or M.Stone, mat or Enum.Material.Slate)
	end
	local function glow(name, size, cf)
		return block(f, name, size, cf, M.Window, Enum.Material.Neon)
	end
	local function hide(name, x, y, z)
		local p = block(f, "DiaryHide", Vector3.new(1, 1, 1), at(x, y, z), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Spot", name)
		return p
	end
	local function archWindow(x, y, z, w, h, faceX)
		local size = faceX and Vector3.new(0.3, h, w) or Vector3.new(w, h, 0.3)
		glow("Window", size, at(x, y, z))
		local frame = faceX and Vector3.new(0.25, h + 0.6, w + 0.6) or Vector3.new(w + 0.6, h + 0.6, 0.25)
		local back = faceX and Vector3.new(-0.1, 0, 0) or Vector3.new(0, 0, -0.1)
		wall("WindowFrame", frame, at(x + back.X, y, z + back.Z), M.Iron, Enum.Material.Metal)
		local top = cylinder(f, "WindowArch", 0.3, w, at(x, y + h / 2, z) * (faceX and CFrame.new() or CFrame.Angles(0, math.pi / 2, 0)), M.Window, Enum.Material.Neon)
		wall("Sill", faceX and Vector3.new(0.8, 0.4, w + 1) or Vector3.new(w + 1, 0.4, 0.8), at(x, y - h / 2 - 0.3, z), M.StoneLight)
		wall("Mullion", faceX and Vector3.new(0.35, h, 0.2) or Vector3.new(0.2, h, 0.35), at(x, y, z), M.Iron, Enum.Material.Metal)
	end

	wall("Court", Vector3.new(104, 0.8, 100), at(0, 0.3, 0), Color3.fromRGB(84, 80, 88), Enum.Material.Cobblestone)
	wall("Drive", Vector3.new(10, 0.85, 42), at(0, 0.35, 29), M.StoneLight, Enum.Material.Pavement)
	for x = -50, 50, 3 do
		if math.abs(x) > 7 then
			wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, 50), M.Iron, Enum.Material.Metal)
			wall("FenceSpike", Vector3.new(0.5, 0.5, 0.5), at(x, 7.2, 50) * CFrame.Angles(0, math.pi / 4, math.pi / 4), M.Trim, Enum.Material.Metal)
		end
		wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, -50), M.Iron, Enum.Material.Metal)
	end
	for z = -50, 50, 3 do
		for _, x in ipairs({ -52, 52 }) do
			wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, z), M.Iron, Enum.Material.Metal)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		wall("FenceRail", Vector3.new(44, 0.4, 0.4), at(sx * 29, 6.4, 50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(44, 0.4, 0.4), at(sx * 29, 1.2, 50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(104, 0.4, 0.4), at(0, 6.4, -50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(0.4, 0.4, 100), at(sx * 52, 6.4, 0), M.Iron, Enum.Material.Metal)
		wall("GatePillar", Vector3.new(3.4, 11, 3.4), at(sx * 7.5, 5.5, 50), M.StoneLight)
		wall("GatePillarCap", Vector3.new(4.2, 0.8, 4.2), at(sx * 7.5, 11.4, 50), M.Stone)
		local lamp = glow("GateLamp", Vector3.new(1.6, 1.8, 1.6), at(sx * 7.5, 12.7, 50))
		local light = Instance.new("PointLight")
		light.Color = M.Window
		light.Range = 22
		light.Brightness = 1.2
		light.Parent = lamp
		for k = 0, 5 do
			wall("GateBar", Vector3.new(0.3, 9, 0.3), at(sx * (6.5 + k * 0.1), 4.5, 51 + k * 1.1), M.Iron, Enum.Material.Metal)
		end
		wall("GateTop", Vector3.new(0.4, 0.5, 6.4), at(sx * 6.75, 8.6, 53.8), M.Trim, Enum.Material.Metal)
	end
	local arch = wall("GateArch", Vector3.new(18.4, 1.4, 1.2), at(0, 13.6, 50), M.Iron, Enum.Material.Metal)
	sign(arch, Enum.NormalId.Front, "D I O", M.Window, nil, Enum.Font.Fondamento)
	sign(arch, Enum.NormalId.Back, "D I O", M.Window, nil, Enum.Font.Fondamento)
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			wall("Hedge", Vector3.new(2.4, 3, 8), at(sx * 7.5, 1.9, 44 - k * 11), HEDGE, Enum.Material.Grass)
		end
		for _, z in ipairs({ 38, 16 }) do
			wall("LampPost", Vector3.new(0.5, 9, 0.5), at(sx * 6.5, 4.9, z), M.Iron, Enum.Material.Metal)
			wall("LampArm", Vector3.new(1.6, 0.25, 0.25), at(sx * 6.0, 9.2, z), M.Iron, Enum.Material.Metal)
			local l = glow("Lamp", Vector3.new(1, 1.3, 1), at(sx * 5.3, 8.7, z))
			local pl = Instance.new("PointLight")
			pl.Color = M.Window
			pl.Range = 18
			pl.Brightness = 1
			pl.Parent = l
		end
	end
	local fz = 27
	cylinder(f, "FountainRim", 1.6, 16, at(0, 1.2, fz) * CFrame.Angles(0, 0, math.pi / 2), MARBLE, Enum.Material.Marble)
	cylinder(f, "FountainWater", 1.4, 14.4, at(0, 1.4, fz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(70, 110, 140), Enum.Material.Glass).Transparency = 0.3
	cylinder(f, "FountainBowl", 1, 6, at(0, 4, fz) * CFrame.Angles(0, 0, math.pi / 2), MARBLE, Enum.Material.Marble)
	wall("FountainColumn", Vector3.new(1.6, 4, 1.6), at(0, 2.4, fz), MARBLE, Enum.Material.Marble)
	wall("Pedestal", Vector3.new(2.4, 2.4, 2.4), at(0, 5.6, fz), MARBLE, Enum.Material.Marble)
	local GOLDEN = Color3.fromRGB(212, 170, 60)
	wall("StatueLegs", Vector3.new(1.6, 2.2, 0.8), at(0, 7.9, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueBody", Vector3.new(2, 2, 1), at(0, 10, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueHead", Vector3.new(1.1, 1.1, 1.1), at(0, 11.6, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueArm", Vector3.new(0.6, 2.4, 0.6), at(-1.3, 10.6, fz) * CFrame.Angles(0, 0, -0.5), GOLDEN, Enum.Material.Foil)
	wall("StatueArm", Vector3.new(0.6, 2.4, 0.6), at(1.4, 11.2, fz) * CFrame.Angles(0, 0, 2.6), GOLDEN, Enum.Material.Foil)
	for k = 0, 5 do
		local gx, gz = 24 + (k % 3) * 9, 14 + math.floor(k / 3) * 16
		wall("GardenHedge", Vector3.new(6, 2.2, 10), at(gx, 1.5, gz), HEDGE, Enum.Material.Grass)
		for r = 0, 2 do
			local rose = block(f, "Rose", Vector3.new(0.8, 0.8, 0.8), at(gx - 2 + r * 2, 2.9, gz + (r - 1) * 3), ROSE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
			rose.Shape = Enum.PartType.Ball
		end
	end
	wall("Bench", Vector3.new(6, 0.6, 2), at(33, 1.8, 22), M.Iron, Enum.Material.Metal)

	local hw, hd, hh, hz = 60, 32, 26, -16
	local zf, zb = hz + hd / 2, hz - hd / 2 
	for i = 0, 9 do
		for j = 0, 4 do
			wall("FloorTile", Vector3.new(6, 1, 6.4), at(-27 + i * 6, 1, zb + 3.2 + j * 6.4), (i + j) % 2 == 0 and MARBLE or MARBLE_D, Enum.Material.Marble)
		end
	end
	wall("Runner", Vector3.new(6, 0.1, 20), at(0, 1.55, zf - 10), M.Floor, Enum.Material.Fabric)
	wall("RunnerEdge", Vector3.new(6.6, 0.08, 20), at(0, 1.52, zf - 10), M.Trim, Enum.Material.Fabric)
	wall("HallBack", Vector3.new(hw, hh, 2), at(0, hh / 2, zb))
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * hw / 2
		wall("HallSide", Vector3.new(2, hh, 9), at(x, hh / 2, zb + 4.5))
		wall("HallSide", Vector3.new(2, hh, 17), at(x, hh / 2, zf - 8.5))
		wall("SideDoorTop", Vector3.new(2, hh - 10, 6), at(x, 10 + (hh - 10) / 2, zb + 12))
		wall("HallFront", Vector3.new(hw / 2 - 6, hh, 2), at(sx * (hw / 4 + 3), hh / 2, zf))
		for k = 0, 2 do
			archWindow(sx * (9.8 + k * 6.2), 9, zf + 1.1, 3.2, 6)
			archWindow(sx * (9.8 + k * 6.2), 20, zf + 1.1, 3.2, 4.5)
			wall("Pilaster", Vector3.new(1.4, hh, 0.8), at(sx * (6.9 + k * 6.2), hh / 2, zf + 1.3), M.StoneLight)
		end
		wall("PilasterEnd", Vector3.new(1.4, hh, 0.9), at(sx * 25.4, hh / 2, zf + 1.3), M.StoneLight)
	end
	wall("Cornice", Vector3.new(hw + 3, 1.2, 3), at(0, hh + 0.2, zf + 0.5), M.StoneLight)
	wall("Stringcourse", Vector3.new(hw + 1, 0.6, 1.4), at(0, 14.5, zf + 1.2), M.StoneLight)
	wall("HallLintel", Vector3.new(12, hh - 14, 2), at(0, 14 + (hh - 14) / 2, zf))
	cylinder(f, "RoseWindow", 0.4, 8, at(0, 20, zf + 1.1) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 40, 50), Enum.Material.Neon)
	cylinder(f, "RoseRim", 0.3, 9, at(0, 20, zf + 0.95) * CFrame.Angles(0, math.pi / 2, 0), M.StoneLight, Enum.Material.Slate)
	for k = 0, 5 do
		wall("RoseSpoke", Vector3.new(0.3, 8, 0.3), at(0, 20, zf + 1.35) * CFrame.Angles(0, 0, k * math.pi / 6), M.Iron, Enum.Material.Metal)
	end
	wall("HallCeiling", Vector3.new(hw + 2, 2, hd + 2), at(0, hh + 1, hz), M.Roof)
	for _, s in ipairs({ -1, 1 }) do
		wedge(f, "HallRoof", Vector3.new(hw + 4, 10, hd / 2 + 2), at(0, hh + 7, hz + s * (hd / 4 + 0.5)) * CFrame.Angles(0, s == 1 and 0 or math.pi, 0), M.Roof, Enum.Material.Slate)
	end
	wall("RoofRidge", Vector3.new(hw + 4, 0.6, 0.8), at(0, hh + 12.3, hz), M.Trim, Enum.Material.Metal)
	for _, x in ipairs({ -16, 0, 16 }) do
		wall("Dormer", Vector3.new(4, 4, 4), at(x, hh + 5, zf - 4), M.Stone)
		wedge(f, "DormerRoof", Vector3.new(4.6, 2, 4.6), at(x, hh + 8, zf - 4) * CFrame.Angles(0, 0, 0), M.Roof, Enum.Material.Slate)
		glow("DormerWindow", Vector3.new(2, 2.2, 0.3), at(x, hh + 5, zf - 1.95))
	end
	for _, x in ipairs({ -22, 22 }) do
		wall("Chimney", Vector3.new(3, 12, 3), at(x, hh + 8, zb + 6), M.StoneLight)
		wall("ChimneyCap", Vector3.new(3.8, 0.8, 3.8), at(x, hh + 14.4, zb + 6), M.Stone)
	end
	for k = 0, 3 do
		wall("Step", Vector3.new(18 - k * 2, 0.6, 3), at(0, 0.9 + k * 0.5, zf + 7 - k * 1.6), M.StoneLight)
	end
	for _, sx in ipairs({ -1, 1 }) do
		cylinder(f, "Column", 18, 1.8, CFrame.new(sx * 7.6, 10.6, zf + 4) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
		wall("ColumnBase", Vector3.new(2.6, 1, 2.6), at(sx * 7.6, 2, zf + 4), M.StoneLight)
		wall("ColumnCap", Vector3.new(2.6, 0.8, 2.6), at(sx * 7.6, 19.6, zf + 4), M.StoneLight)
		wall("Door", Vector3.new(0.4, 13, 5.6), at(sx * 6, 7.5, zf + 3.2) * CFrame.Angles(0, sx * 0.4, 0), Color3.fromRGB(70, 34, 30), Enum.Material.Wood)
	end
	wall("Portico", Vector3.new(20, 1.4, 7), at(0, 20.6, zf + 3.5), M.Stone)
	wedge(f, "Pediment", Vector3.new(21, 4, 1.6), at(0, 23.3, zf + 6.4) * CFrame.Angles(0, math.pi, 0), M.StoneLight, Enum.Material.Slate)

	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ zf - 8, zf - 20 }) do
			cylinder(f, "HallColumn", 24, 1.6, CFrame.new(sx * 25, 13.5, z) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
		end
		for k = 0, 1 do
			local z = zf - 6 - k * 4.5
			wall("PortraitFrame", Vector3.new(0.3, 4.6, 3.4), at(sx * (hw / 2 - 1.15), 9, z), M.Trim, Enum.Material.Metal)
			wall("Portrait", Vector3.new(0.32, 3.8, 2.6), at(sx * (hw / 2 - 1.2), 9, z), k == 0 and Color3.fromRGB(70, 40, 60) or Color3.fromRGB(40, 50, 70), Enum.Material.Fabric)
		end
	end
	wall("Fireplace", Vector3.new(10, 7, 2), at(0, 4.5, zb + 2), M.StoneLight)
	wall("FireplaceMouth", Vector3.new(6, 4, 1), at(0, 3.5, zb + 2.6), Color3.fromRGB(20, 16, 18), Enum.Material.Slate)
	local fire = block(f, "Fire", Vector3.new(4, 1.6, 0.6), at(0, 2.4, zb + 2.8), Color3.fromRGB(255, 120, 40), Enum.Material.Neon)
	local fl = Instance.new("PointLight")
	fl.Color = Color3.fromRGB(255, 140, 60)
	fl.Range = 20
	fl.Brightness = 1.4
	fl.Parent = fire
	wall("Mantel", Vector3.new(11, 0.6, 2.6), at(0, 8.2, zb + 2.3), M.Trim, Enum.Material.Wood)
	wall("Balcony", Vector3.new(hw - 4, 1.2, 8), at(0, 12, zb + 5), M.StoneLight, Enum.Material.Marble)
	wall("BalconyRail", Vector3.new(hw - 18, 2.5, 0.4), at(-9, 13.8, zb + 9), M.Trim, Enum.Material.Metal)
	for k = 0, 10 do
		wall("GrandStair", Vector3.new(10, 1.1, 2), at(16, 1.6 + k * 1.05, zf - 9 - k * 1.6), M.Floor, Enum.Material.Fabric)
	end
	wall("StairRail", Vector3.new(0.4, 2.2, 18), at(10.8, 7.5, zf - 17) * CFrame.Angles(math.rad(-33), 0, 0), M.Trim, Enum.Material.Metal)
	wall("ThroneSeat", Vector3.new(4, 1.2, 3.4), at(0, 13.6, zb + 4), M.Floor, Enum.Material.Fabric)
	wall("ThroneBack", Vector3.new(4.4, 7, 0.8), at(0, 16.6, zb + 2.2), M.Trim, Enum.Material.Foil)
	wall("ThroneCrest", Vector3.new(2, 2, 0.6), at(0, 20.6, zb + 2.2) * CFrame.Angles(0, 0, math.pi / 4), M.Trim, Enum.Material.Foil)
	for _, sx in ipairs({ -1, 1 }) do
		wall("ThroneArm", Vector3.new(0.7, 1.6, 3.4), at(sx * 2.3, 14.2, zb + 4), M.Trim, Enum.Material.Foil)
	end
	wall("Coffin", Vector3.new(3, 1.4, 7), at(-20, 13.3, zb + 5), Color3.fromRGB(50, 30, 26), Enum.Material.Wood)
	wall("CoffinCross", Vector3.new(0.4, 0.1, 3), at(-20, 14.05, zb + 5), M.Trim, Enum.Material.Metal)
	for _, x in ipairs({ -12, 12 }) do
		local ch = wall("Chandelier", Vector3.new(5, 1, 5), at(x, 21, hz + 2), M.Trim, Enum.Material.Metal)
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			glow("Candle", Vector3.new(0.3, 0.8, 0.3), at(x + math.cos(a) * 2.3, 21.9, hz + 2 + math.sin(a) * 2.3))
		end
		local light = Instance.new("PointLight")
		light.Color = M.Window
		light.Range = 34
		light.Brightness = 1.4
		light.Parent = ch
		wall("ChandelierChain", Vector3.new(0.2, 4, 0.2), at(x, 23.5, hz + 2), M.Iron, Enum.Material.Metal)
	end

	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = sx * 31, sx * 49
		local mx, wz, wd, wh = (x0 + x1) / 2, -22, 24, 18
		wall("WingFloor", Vector3.new(18, 1, wd), at(mx, 1, wz), M.Floor, Enum.Material.WoodPlanks)
		wall("WingOuter", Vector3.new(2, wh, wd), at(x1, wh / 2, wz))
		wall("WingBack", Vector3.new(20, wh, 2), at(mx - sx, wh / 2, wz - wd / 2))
		wall("WingFront", Vector3.new(18, wh, 2), at(mx, wh / 2, wz + wd / 2))
		wall("WingCeiling", Vector3.new(20, 1.6, wd + 2), at(mx, wh + 0.8, wz), M.Roof)
		wedge(f, "WingRoof", Vector3.new(20, 6, wd / 2 + 1), at(mx, wh + 4.6, wz + wd / 4 + 0.5), M.Roof, Enum.Material.Slate)
		wedge(f, "WingRoof", Vector3.new(20, 6, wd / 2 + 1), at(mx, wh + 4.6, wz - wd / 4 - 0.5) * CFrame.Angles(0, math.pi, 0), M.Roof, Enum.Material.Slate)
		for k = -1, 1 do
			archWindow(mx + k * 5.5, 8, wz + wd / 2 + 1.1, 2.6, 5)
			archWindow(x1 + sx * 1.1, 8, wz + k * 6.5, 2.6, 5, true)
		end
		wall("WingCornice", Vector3.new(20, 0.8, 1.4), at(mx, wh - 0.2, wz + wd / 2 + 0.6), M.StoneLight)
	end
	for _, z in ipairs({ -33, -11 }) do
		for k = 0, 2 do
			local x = -35 - k * 5
			wall("Bookshelf", Vector3.new(4.6, 12, 1.6), at(x, 7, z + (z < -20 and 1 or -1)), Color3.fromRGB(70, 44, 30), Enum.Material.Wood)
			for r = 0, 4 do
				wall("Books", Vector3.new(4.2, 1.6, 0.3), at(x, 2.6 + r * 2.2, z + (z < -20 and 1.9 or -1.9)), BOOKS[(k + r) % #BOOKS + 1], Enum.Material.Fabric)
			end
		end
	end
	wall("Ladder", Vector3.new(1.6, 12, 0.3), at(-40, 7, -31) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(110, 76, 44), Enum.Material.Wood)
	wall("Desk", Vector3.new(6, 0.6, 3.4), at(-40, 3.6, -22), Color3.fromRGB(80, 50, 32), Enum.Material.Wood)
	for _, dx in ipairs({ -2.6, 2.6 }) do
		wall("DeskLeg", Vector3.new(0.5, 2.2, 3), at(-40 + dx, 2.3, -22), Color3.fromRGB(64, 40, 26), Enum.Material.Wood)
	end
	glow("Candle", Vector3.new(0.3, 0.9, 0.3), at(-42.2, 4.4, -21.2))
	wall("Globe", Vector3.new(1.6, 1.6, 1.6), at(-46, 2.8, -15), Color3.fromRGB(60, 100, 120), Enum.Material.SmoothPlastic)
	wall("Armchair", Vector3.new(3, 2, 3), at(-36, 2.5, -17), M.Floor, Enum.Material.Fabric)
	wall("Bed", Vector3.new(7, 1.6, 9), at(42, 2.3, -27), Color3.fromRGB(120, 24, 36), Enum.Material.Fabric)
	wall("Pillow", Vector3.new(5, 0.6, 1.6), at(42, 3.4, -31), Color3.fromRGB(236, 230, 220), Enum.Material.Fabric)
	for _, px in ipairs({ -3.3, 3.3 }) do
		for _, pz in ipairs({ -4.3, 4.3 }) do
			wall("BedPost", Vector3.new(0.5, 10, 0.5), at(42 + px, 6, -27 + pz), M.Trim, Enum.Material.Wood)
		end
	end
	wall("Canopy", Vector3.new(7.4, 0.4, 9.4), at(42, 11, -27), Color3.fromRGB(90, 18, 30), Enum.Material.Fabric)
	wall("BedsideTable", Vector3.new(2.4, 2.4, 2.4), at(36.6, 2.7, -31), Color3.fromRGB(70, 44, 30), Enum.Material.Wood)
	wall("Wardrobe", Vector3.new(6, 11, 2.6), at(42, 6.5, -12.6), Color3.fromRGB(60, 38, 26), Enum.Material.Wood)
	wall("Mirror", Vector3.new(0.3, 7, 3), at(47.8, 6, -20), Color3.fromRGB(190, 200, 210), Enum.Material.Glass)
	wall("MirrorFrame", Vector3.new(0.25, 7.6, 3.6), at(47.9, 6, -20), M.Trim, Enum.Material.Metal)

	for _, sx in ipairs({ -1, 1 }) do
		local tx, tz = sx * (hw / 2 + 2), zf - 2
		wall("Tower", Vector3.new(12, 40, 12), at(tx, 20, tz))
		for y = 10, 34, 8 do
			archWindow(tx, y, tz + 6.1, 2, 3.4)
		end
		wall("TowerBand", Vector3.new(12.8, 0.8, 12.8), at(tx, 26, tz), M.StoneLight)
		wall("TowerBalcony", Vector3.new(14, 0.8, 14), at(tx, 40.4, tz), M.StoneLight)
		for k = 0, 4 do
			local s = 13 - k * 2.6
			wall("Spire", Vector3.new(s, 3, s), at(tx, 41.5 + k * 3, tz), M.Roof)
		end
		wall("SpireTip", Vector3.new(0.4, 6, 0.4), at(tx, 57, tz), M.Trim, Enum.Material.Metal)
	end
	cylinder(f, "Clock", 0.6, 8, at(hw / 2 + 2, 31, zf + 4.3) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(236, 226, 196), Enum.Material.SmoothPlastic)
	cylinder(f, "ClockRim", 0.5, 9, at(hw / 2 + 2, 31, zf + 4.15) * CFrame.Angles(0, math.pi / 2, 0), M.Trim, Enum.Material.Metal)
	wall("ClockHand", Vector3.new(0.3, 3.2, 0.2), at(hw / 2 + 2, 32.4, zf + 4.7), M.Iron, Enum.Material.Metal)
	wall("ClockHand", Vector3.new(2.4, 0.3, 0.2), at(hw / 2 + 3, 31, zf + 4.7), M.Iron, Enum.Material.Metal)

	for k = 0, 11 do
		local gx, gz = -44 + (k % 4) * 6, 12 + math.floor(k / 4) * 8
		wall("Tombstone", Vector3.new(2.2, 3 + (k % 3) * 0.6, 0.6), at(gx, 1.8, gz) * CFrame.Angles(0, 0, (k % 5 - 2) * 0.05), Color3.fromRGB(130, 126, 134), Enum.Material.Granite)
		if k % 3 == 0 then
			wall("TombCross", Vector3.new(1.6, 0.4, 0.5), at(gx, 3.6, gz), Color3.fromRGB(130, 126, 134), Enum.Material.Granite)
		end
	end
	for _, z in ipairs({ 6, 38 }) do
		wall("GraveFence", Vector3.new(28, 2, 0.3), at(-34, 1.6, z), M.Iron, Enum.Material.Metal)
	end
	local cx, cz = -40, 44
	wall("CryptFloor", Vector3.new(10, 1, 8), at(cx, 1, cz), MARBLE_D, Enum.Material.Marble)
	wall("CryptBack", Vector3.new(10, 9, 1), at(cx, 5.5, cz + 3.5), M.StoneLight)
	for _, sx in ipairs({ -1, 1 }) do
		wall("CryptSide", Vector3.new(1, 9, 8), at(cx + sx * 4.5, 5.5, cz), M.StoneLight)
		wall("CryptFront", Vector3.new(3, 9, 1), at(cx + sx * 3.5, 5.5, cz - 3.5), M.StoneLight)
		cylinder(f, "CryptColumn", 9, 1, CFrame.new(cx + sx * 2.4, 5.5, cz - 4.6) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
	end
	wall("CryptRoof", Vector3.new(11, 1, 10), at(cx, 10.5, cz - 0.5), M.Stone)
	wedge(f, "CryptPediment", Vector3.new(11, 2.4, 1), at(cx, 12.2, cz - 5) * CFrame.Angles(0, math.pi, 0), M.StoneLight, Enum.Material.Slate)
	wall("Sarcophagus", Vector3.new(3, 2.2, 5), at(cx, 2.6, cz + 0.5), MARBLE, Enum.Material.Marble)
	for _, d in ipairs({ { 38, 22 }, { -48, 4 }, { 46, 46 } }) do
		wall("DeadTree", Vector3.new(1.4, 14, 1.4), at(d[1], 7, d[2]), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
		wall("DeadBranch", Vector3.new(7, 0.7, 0.7), at(d[1] + 2, 11, d[2]) * CFrame.Angles(0, 0, 0.5), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
		wall("DeadBranch", Vector3.new(5, 0.6, 0.6), at(d[1] - 1.5, 9, d[2]) * CFrame.Angles(0, 0.8, -0.6), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
	end
	local post = wall("MansionSign", Vector3.new(14, 3, 1), at(16, 3.5, 52), M.Iron, Enum.Material.Metal)
	sign(post, Enum.NormalId.Front, "DIO'S MANSION", M.Window, nil, Enum.Font.Fondamento)
	sign(post, Enum.NormalId.Back, "DIO'S MANSION", M.Window, nil, Enum.Font.Fondamento)

	hide("Throne", 0, 14.6, zb + 4)
	hide("Library", -40, 4.3, -22)
	hide("Bedside", 36.6, 4.3, -31)
	hide("Crypt", cx, 4.1, cz + 0.5)
	hide("Mantel", 2.5, 8.9, zb + 2.3)
	hide("Coffin", -20, 14.4, zb + 5)
	if npcs then
		npcMarker(npcs, "Mansion Butler", "Spectator", c + Vector3.new(4, 0, 40), 8, "The master is resting. Do not wake him.|He keeps a diary... he hides it somewhere in this house. I dare not look.|They say whoever reads it learns the way to Heaven.")
	end
	f.Parent = parent
	return f
end

local function buildColosseum(parent, npcs)
	local c = XD.Colosseum
	local f = Instance.new("Model")
	f.Name = "Colosseum"
	local STONE, STONE_D, SAND = Color3.fromRGB(214, 190, 150), Color3.fromRGB(176, 150, 112), Color3.fromRGB(226, 204, 156)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Arena", Vector3.new(60, 0.6, 60), at(0, 0.3, 0), SAND, Enum.Material.Sand)
	cylinder(f, "ArenaRound", 0.7, 62, at(0, 0.35, 0) * CFrame.Angles(0, 0, math.pi / 2), SAND, Enum.Material.Sand)
	local N, R = 32, 44
	for k = 0, N - 1 do
		local a = k / N * math.pi * 2
		local gate = k % 8 == 0
		local ruin = (k * 7) % 11
		local tiers = gate and 1 or (ruin < 3 and 1 or (ruin < 6 and 2 or 3))
		local cf = CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0)
		local seg = 2 * math.pi * R / N
		for t = 1, tiers do
			local y0 = (t - 1) * 11
			for _, s in ipairs({ -1, 1 }) do
				block(f, "Pier", Vector3.new(2.2, 9, 3), cf * CFrame.new(s * (seg / 2 - 1.1), y0 + 4.5, -R), STONE, Enum.Material.Sandstone)
			end
			block(f, "Arch", Vector3.new(seg + 0.2, 2, 3), cf * CFrame.new(0, y0 + 10, -R), STONE_D, Enum.Material.Sandstone)
			block(f, "ArchCap", Vector3.new(seg * 0.5, 1, 3), cf * CFrame.new(0, y0 + 8.6, -R), STONE_D, Enum.Material.Sandstone)
		end
		if not gate then
			for row = 0, 3 do
				block(f, "Seat", Vector3.new(seg * (31 + row * 3) / R + 0.4, 1.6, 3), cf * CFrame.new(0, 2.6 + row * 1.6, -(32 + row * 3)), STONE_D, Enum.Material.Sandstone)
			end
		end
	end
	for k = 0, 31 do
		if k % 8 ~= 0 then
			local a = k / 32 * math.pi * 2
			block(f, "Podium", Vector3.new(6.4, 3.2, 1.2), CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1.6, -30.5), STONE, Enum.Material.Sandstone)
		end
	end
	for k = 1, 9 do
		local a = k * 2.1
		block(f, "Rubble", Vector3.new(3, 2, 4), CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1, -(48 + (k % 3) * 2)) * CFrame.Angles(0.3 * (k % 2), k, 0.2), STONE_D, Enum.Material.Sandstone)
	end
	placeSign(f, "THE COLOSSEUM", c.X, c.Z + 54, 0)
	if npcs then
		npcMarker(npcs, "Gladiator Fan", "Spectator", c + Vector3.new(0, 0, 52), 8, "Nobody has fought here in two thousand years... until today.|Step into the sand if you dare.|They say a Requiem was awakened in a place like this.")
	end
	f.Parent = parent
	return f
end

local function buildPrison(parent, npcs)
	local c = XD.Prison
	local f = Instance.new("Model")
	f.Name = "Prison"
	local CONCRETE, CONCRETE_D, ROOF, BAR, LIGHT = Color3.fromRGB(176, 174, 166), Color3.fromRGB(130, 128, 122), Color3.fromRGB(80, 90, 96), Color3.fromRGB(60, 62, 66), Color3.fromRGB(255, 250, 200)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Yard", Vector3.new(88, 0.6, 88), at(0, 0.3, 0), Color3.fromRGB(150, 140, 120), Enum.Material.Concrete)
	local H = 16
	block(f, "WallN", Vector3.new(92, H, 2), at(0, H / 2, -45), CONCRETE, Enum.Material.Concrete)
	block(f, "WallS", Vector3.new(92, H, 2), at(0, H / 2, 45), CONCRETE, Enum.Material.Concrete)
	block(f, "WallW", Vector3.new(2, H, 92), at(-45, H / 2, 0), CONCRETE, Enum.Material.Concrete)
	for _, s in ipairs({ -1, 1 }) do
		block(f, "WallE", Vector3.new(2, H, 38), at(45, H / 2, s * 26), CONCRETE, Enum.Material.Concrete)
	end
	block(f, "GateLintel", Vector3.new(2, 4, 14), at(45, H - 2, 0), CONCRETE_D, Enum.Material.Concrete)
	for z = -6, 6, 1.5 do
		block(f, "GateBar", Vector3.new(0.3, 12, 0.3), at(46.2, 6, z), BAR, Enum.Material.Metal)
	end
	for _, side in ipairs({ { 0, -45, 92, 0.4 }, { 0, 45, 92, 0.4 }, { -45, 0, 0.4, 92 } }) do
		block(f, "Wire", Vector3.new(side[3], 0.3, side[4]), at(side[1], H + 1.2, side[2]), BAR, Enum.Material.Metal)
	end
	for _, cx in ipairs({ -45, 45 }) do
		for _, cz in ipairs({ -45, 45 }) do
			block(f, "TowerLeg", Vector3.new(4, 26, 4), at(cx, 13, cz), CONCRETE_D, Enum.Material.Concrete)
			block(f, "TowerCabin", Vector3.new(9, 6, 9), at(cx, 29, cz), CONCRETE, Enum.Material.Concrete)
			block(f, "TowerWindow", Vector3.new(9.2, 2, 9.2), at(cx, 30, cz), Color3.fromRGB(40, 44, 52), Enum.Material.Glass, { Transparency = 0.3 })
			block(f, "TowerRoof", Vector3.new(11, 1, 11), at(cx, 32.5, cz), ROOF, Enum.Material.Metal)
			local lamp = block(f, "Searchlight", Vector3.new(1.6, 1.6, 2.4), at(cx, 34, cz) * CFrame.Angles(-0.5, math.atan2(-cx, -cz), 0), LIGHT, Enum.Material.Neon)
			local spot = Instance.new("SpotLight")
			spot.Range = 60
			spot.Angle = 30
			spot.Brightness = 3
			spot.Face = Enum.NormalId.Front
			spot.Parent = lamp
		end
	end
	local bw, bd, bh, bz = 56, 16, 18, -26
	block(f, "CellBlock", Vector3.new(bw, bh, bd), at(0, bh / 2, bz), CONCRETE_D, Enum.Material.Concrete)
	block(f, "CellRoof", Vector3.new(bw + 2, 1, bd + 2), at(0, bh + 0.5, bz), ROOF, Enum.Material.Metal)
	for floor = 0, 1 do
		for k = -6, 6 do
			local x, y = k * 4, 5 + floor * 8
			block(f, "CellWindow", Vector3.new(2.2, 3, 0.2), at(x, y, bz + bd / 2 + 0.1), Color3.fromRGB(26, 26, 30), Enum.Material.Slate)
			for b = -1, 1 do
				block(f, "CellBar", Vector3.new(0.15, 3, 0.15), at(x + b * 0.6, y, bz + bd / 2 + 0.3), BAR, Enum.Material.Metal)
			end
		end
	end
	block(f, "Walkway", Vector3.new(bw, 0.6, 3), at(0, 9, bz + bd / 2 + 1.5), CONCRETE, Enum.Material.Metal)
	block(f, "WalkwayRail", Vector3.new(bw, 2, 0.2), at(0, 10.3, bz + bd / 2 + 3), BAR, Enum.Material.Metal)
	local plate = block(f, "PrisonSign", Vector3.new(26, 3.2, 0.4), at(0, bh - 2.5, bz + bd / 2 + 0.25), Color3.fromRGB(30, 60, 50), Enum.Material.Metal)
	sign(plate, Enum.NormalId.Front, "GREEN DOLPHIN STREET PRISON", Color3.fromRGB(230, 240, 220), nil, Enum.Font.Oswald)
	block(f, "HoopPole", Vector3.new(0.6, 10, 0.6), at(-30, 5, 26), BAR, Enum.Material.Metal)
	block(f, "Backboard", Vector3.new(6, 4, 0.3), at(-30, 10, 25.4), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic)
	cylinder(f, "Hoop", 0.3, 2.4, at(-30, 9, 24.2) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(220, 90, 40), Enum.Material.Metal)
	for k = 0, 2 do
		block(f, "Bench", Vector3.new(8, 1, 2), at(10 + k * 10, 1.2, 30), Color3.fromRGB(110, 80, 50), Enum.Material.Wood)
	end
	block(f, "PullUpBar", Vector3.new(6, 0.3, 0.3), at(30, 7, 10), BAR, Enum.Material.Metal)
	for _, s in ipairs({ -1, 1 }) do
		block(f, "PullUpPost", Vector3.new(0.4, 7, 0.4), at(30 + s * 3, 3.5, 10), BAR, Enum.Material.Metal)
	end
	placeSign(f, "GREEN DOLPHIN ST.", c.X + 56, c.Z + 12, math.pi / 2)
	if npcs then
		npcMarker(npcs, "Prison Guard", "Guard", c + Vector3.new(52, 0, 0), 6, "Visiting hours are over.|An inmate went missing from her cell. Again.|The priest walks the yard at night. He gives me the creeps.")
	end
	f.Parent = parent
	return f
end

local function buildLaunchSite(parent, npcs)
	local c = XD.Launch
	local f = Instance.new("Model")
	f.Name = "LaunchSite"
	local PAD, STEEL, RED, WHITE, DARK = Color3.fromRGB(150, 150, 146), Color3.fromRGB(196, 70, 50), Color3.fromRGB(200, 40, 36), Color3.fromRGB(240, 240, 236), Color3.fromRGB(50, 52, 58)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Pad", Vector3.new(50, 1.2, 50), at(0, 0.6, 0), PAD, Enum.Material.Concrete)
	block(f, "FlameTrench", Vector3.new(10, 0.2, 30), at(-8, 1.25, 0), DARK, Enum.Material.Slate)
	local rx, rz = -8, 0
	cylinder(f, "RocketStage1", 22, 7, at(rx, 13, rz) * CFrame.Angles(0, 0, math.pi / 2), WHITE, Enum.Material.SmoothPlastic)
	cylinder(f, "RocketBand", 1.2, 7.2, at(rx, 24, rz) * CFrame.Angles(0, 0, math.pi / 2), DARK, Enum.Material.Metal)
	cylinder(f, "RocketStage2", 14, 6, at(rx, 31.6, rz) * CFrame.Angles(0, 0, math.pi / 2), WHITE, Enum.Material.SmoothPlastic)
	cylinder(f, "RocketBand", 1, 6.2, at(rx, 38.8, rz) * CFrame.Angles(0, 0, math.pi / 2), RED, Enum.Material.SmoothPlastic)
	for k = 0, 4 do
		local d = 5.6 - k * 1.1
		cylinder(f, "NoseCone", 1.6, d, at(rx, 40 + k * 1.6, rz) * CFrame.Angles(0, 0, math.pi / 2), k % 2 == 0 and WHITE or RED, Enum.Material.SmoothPlastic)
	end
	for k = 0, 3 do
		local a = k * math.pi / 2
		wedge(f, "Fin", Vector3.new(0.5, 6, 4), CFrame.new(c.X + rx, 0, c.Z + rz) * CFrame.Angles(0, a, 0) * CFrame.new(0, 5, -5), RED, Enum.Material.SmoothPlastic)
	end
	local tx, tz, TH = 8, 0, 56
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			block(f, "TowerLeg", Vector3.new(1, TH, 1), at(tx + sx * 3, TH / 2 + 1, tz + sz * 3), STEEL, Enum.Material.Metal)
		end
	end
	for y = 6, TH, 6 do
		for _, sz in ipairs({ -1, 1 }) do
			block(f, "Brace", Vector3.new(6.8, 0.5, 0.5), at(tx, y, tz + sz * 3), STEEL, Enum.Material.Metal)
			block(f, "Brace", Vector3.new(0.5, 0.5, 6.8), at(tx + sz * 3, y, tz), STEEL, Enum.Material.Metal)
		end
		block(f, "Cross", Vector3.new(0.4, 8.4, 0.4), at(tx, y - 3, tz + 3) * CFrame.Angles(0, 0, 0.78), STEEL, Enum.Material.Metal)
	end
	for _, y in ipairs({ 20, 36 }) do
		block(f, "SwingArm", Vector3.new(10, 1, 2), at(tx - 7, y, tz), STEEL, Enum.Material.Metal)
		block(f, "Platform", Vector3.new(8, 0.6, 8), at(tx, y - 0.2, tz), DARK, Enum.Material.DiamondPlate)
	end
	block(f, "TowerTop", Vector3.new(8, 0.6, 8), at(tx, TH + 1, tz), DARK, Enum.Material.DiamondPlate)
	local beacon = block(f, "Beacon", Vector3.new(1.2, 1.2, 1.2), at(tx, TH + 2, tz), RED, Enum.Material.Neon)
	local bl = Instance.new("PointLight")
	bl.Color = RED
	bl.Range = 24
	bl.Parent = beacon
	for k, z in ipairs({ -16, 16 }) do
		local tank = block(f, "FuelTank", Vector3.new(9, 9, 9), at(18, 5.5, z), WHITE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
		tank.Shape = Enum.PartType.Ball
		block(f, "TankLegs", Vector3.new(6, 2, 6), at(18, 1.6, z), DARK, Enum.Material.Metal)
		block(f, "Pipe", Vector3.new(10, 0.8, 0.8), at(12, 2, z * (k == 1 and 0.6 or 0.6)), DARK, Enum.Material.Metal)
	end
	block(f, "Bunker", Vector3.new(16, 6, 10), at(0, 3, 38), PAD, Enum.Material.Concrete)
	block(f, "BunkerSlit", Vector3.new(12, 1, 0.4), at(0, 4.4, 32.9), Color3.fromRGB(80, 200, 255), Enum.Material.Neon)
	wedge(f, "Berm", Vector3.new(18, 5, 6), at(0, 2.5, 30) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(194, 168, 120), Enum.Material.Sand)
	local ring = block(f, "NewMoonPad", Vector3.new(10, 0.15, 10), at(-8, 1.3, 16), Color3.fromRGB(150, 220, 140), Enum.Material.Neon, { CanCollide = false, Transparency = 0.5 })
	ring:SetAttribute("HeavenPoint", true)
	placeSign(f, "CAPE CANAVERAL", c.X, c.Z - 32, math.pi)
	if npcs then
		npcMarker(npcs, "Launch Engineer", "Official", c + Vector3.new(6, 0, 30), 6, "T-minus... oh, it's never launching. Out of fuel since 1870.|Strange fellow came by, said gravity is strongest right on that pad.|He kept muttering words. Spiral staircase... fig tart...")
	end
	f.Parent = parent
	return f
end

local EXTRA = {
	{ "DioMansion", buildMansion, 70, 2 },
	{ "Colosseum", buildColosseum, 60 },
	{ "Prison", buildPrison, 62 },
	{ "LaunchSite", buildLaunchSite, 40 },
}
local EXTRA_AT = { DioMansion = "Mansion", Colosseum = "Colosseum", Prison = "Prison", LaunchSite = "Launch" }

local function buildExtras(parent, flattenGround)
	local npcs = parent:FindFirstChild("NPCSpawns")
	if not npcs and parent.Name == "SBRMap" then
		npcs = Instance.new("Folder")
		npcs.Name = "NPCSpawns"
		npcs.Parent = parent
	end
	local made = {}
	for _, e in ipairs(EXTRA) do
		local existing = parent:FindFirstChild(e[1])
		if existing and (existing:GetAttribute("Version") or 1) < (e[4] or 1) then
			existing:Destroy() 
			existing = nil
		end
		if not existing then
			local c = XD[EXTRA_AT[e[1]]]
			if flattenGround then
				pcall(flatten, c.X, c.Z, e[3])
			end
			table.insert(made, e[2](parent, npcs))
		end
	end
	return made
end

function SBRMapBuilder.BuildExtraDistricts(options)
	options = options or {}
	local map = workspace:FindFirstChild("SBRMap")
	origin = options.Origin or (map and map:GetAttribute("Origin")) or Vector3.new(0, 0, 0)
	return buildExtras(map or workspace, options.Flatten ~= false)
end

function SBRMapBuilder.BuildGravityDistrict(options)
	options = options or {}
	local map = workspace:FindFirstChild("SBRMap")
	origin = options.Origin or (map and map:GetAttribute("Origin")) or Vector3.new(0, 0, 0)
	local old = (map or workspace):FindFirstChild("GravityDistrict")
	if old then
		return old
	end
	return buildGravityYard(map or workspace, options.Flatten ~= false)
end

function SBRMapBuilder.Build(options)
	options = options or {}
	origin = options.Origin or Vector3.new(0, 0, 0)
	rng = Random.new(options.Seed or 7)

	local old = workspace:FindFirstChild("SBRMap")
	if old then
		old:Destroy()
	end
	root = Instance.new("Model")
	root.Name = "SBRMap"
	root:SetAttribute("Origin", origin)

	if options.Terrain ~= false then
		buildTerrain()
	end
	if options.Lighting ~= false then
		buildLighting()
	end
	buildRaceGrounds()
	buildChurch()
	buildCamp()
	buildTown()
	buildHeadquarters()
	buildDesert()
	buildUpgrades()
	buildNewPlaces()
	buildGravityYard(root, options.Terrain ~= false)
	buildExtras(root, options.Terrain ~= false) 
	buildRaceDetail()
	buildCampDetail()
	buildDesertDetail() 
	buildNPCMarkers()
	root.Parent = workspace

	local count = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			count = count + 1
		end
	end
	print(("[SBRMapBuilder] Built SBRMap with %d parts at %s. Remember File > Save."):format(count, tostring(origin)))
	return root
end

return SBRMapBuilder
end

__modules["ShopBalls"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Adapter = __require("CombatAdapter")

local Net = __require("Net")

local ShopBalls = {}
local cfg = TuskConfig.ShopBalls or {}
local WorldFX

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("ShopBall", data)
end

local function now()
	return workspace:GetServerTimeNow()
end

function ShopBalls.gyroBoost(character)
	local b = cfg.GyroBoost or {}
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local untilT = now() + (b.Time or 60)
	character:SetAttribute("SpinBoostUntil", untilT)
	character:SetAttribute("SpinBoostDamage", b.Damage or 1.2)
	character:SetAttribute("SpinBoostCooldown", b.Cooldown or 0.75)
	if humanoid then
		Adapter.setMoveModifier(humanoid, "SpinBoost", b.Speed or 1.1)
	end
	task.delay(b.Time or 60, function()
		if character.Parent and character:GetAttribute("SpinBoostUntil") == untilT then
			character:SetAttribute("SpinBoostUntil", nil)
			if humanoid and humanoid.Parent then
				Adapter.setMoveModifier(humanoid, "SpinBoost", nil)
			end
		end
	end)
end

local function throw(S, player, state, aim)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local kind = character and character:GetAttribute("HeldThrowable")
	if not root or not kind or not cfg[kind] then
		S.tell(player, "Denied", { Reason = "NoThrowable" })
		return
	end
	if S.isBusy(state) or state.Charging or not Adapter.canAct(player) then
		return
	end
	local c = cfg[kind]
	character:SetAttribute("HeldThrowable", nil)
	S.lock(state, 0.3)
	local dir = S.aim(aim, root)
	local origin = S.origin(character, root, CFrame.new(1, 1, -1.5))
	fx({ Phase = "Throw", Character = character, Kind = kind })
	local hit = {}
	S.fireBall(player, state, {
		Origin = origin,
		Direction = dir,
		Speed = c.Speed,
		Radius = c.Radius,
		Range = c.Range,
		Style = kind == "Wrecking" and "Wrecking" or "Throw",
		OnHit = function(target, position)
			if hit[target] then
				return
			end
			hit[target] = true
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun or 0.5, Knockback = c.Knockback or 20, Direction = dir, Position = position, Source = kind == "Wrecking" and "ShopWrecking" or "ShopSteel" })
		end,
		OnEnd = function(position)
			if kind ~= "Wrecking" then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(character, position, c.BlastRadius, 10)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr then
					local away = Vector3.new(tr.Position.X - position.X, 0, tr.Position.Z - position.Z)
					S.hit(player, target, { Damage = c.BlastDamage, Stun = c.BlastStun, Knockback = c.BlastKnockback, Launch = c.BlastLaunch, Direction = away.Magnitude > 0.1 and away.Unit or dir, Position = tr.Position, Source = "ShopWrecking" })
				end
			end
			fx({ Phase = "Burst", Kind = "Wrecking", Position = position, Radius = c.BlastRadius })
		end,
	})
end

function ShopBalls.init(S)
	S.ThrowItem = function(player, state, aim)
		throw(S, player, state, aim)
	end
end

return ShopBalls
end

__modules["StandAssetLoader"] = function()


local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local StandAssetLoader = {}

local function assetsFolder()
	local folder = ReplicatedStorage:FindFirstChild("SpinAssets")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "SpinAssets"
		folder.Parent = ReplicatedStorage
	end
	return folder
end

local function sanitize(model)
	local removed = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
			removed = removed + 1
		end
	end
	return removed
end

local function load(act, entry)
	local name = "TuskAct" .. act
	local folder = assetsFolder()
	if folder:FindFirstChild(name) then
		return 
	end
	local ok, container = pcall(function()
		return InsertService:LoadAsset(entry.AssetId)
	end)
	if not ok or not container then
		warn(("[Spin] Could not load Stand model %d for Act %d (%s). Insert it by hand: Toolbox > drag into ReplicatedStorage.SpinAssets > rename %s."):format(entry.AssetId, act, tostring(container), name))
		return
	end
	local model = container:FindFirstChildWhichIsA("Model", true) or container
	local removed = sanitize(model)
	model.Name = name
	if not model:IsA("Model") then
		local wrapper = Instance.new("Model")
		for _, child in ipairs(model:GetChildren()) do
			child.Parent = wrapper
		end
		model = wrapper
		model.Name = name
	end
	model.Parent = folder
	container:Destroy()
	print(("[Spin] Loaded Stand model %d as %s%s"):format(entry.AssetId, name, removed > 0 and (" (removed " .. removed .. " scripts for safety)") or ""))
end

function StandAssetLoader.init()
	for act, entry in pairs(TuskConfig.StandModels or {}) do
		if entry.AssetId and entry.AssetId ~= 0 then
			task.spawn(load, act, entry)
		end
	end
end

return StandAssetLoader
end

__modules["StandBots"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")

local StandBots = {}
local S 
local cfg
local folder
local bots = {}
local nextId = 0

local LOOKS = {
	Johnny = { Skin = Color3.fromRGB(234, 190, 150), Torso = Color3.fromRGB(60, 110, 190), Legs = Color3.fromRGB(40, 40, 60) },
	Gyro = { Skin = Color3.fromRGB(226, 180, 140), Torso = Color3.fromRGB(102, 64, 150), Legs = Color3.fromRGB(70, 46, 110) },
	Diego = { Skin = Color3.fromRGB(240, 200, 165), Torso = Color3.fromRGB(60, 120, 90), Legs = Color3.fromRGB(40, 50, 45) },
	PorkPie = { Skin = Color3.fromRGB(205, 150, 110), Torso = Color3.fromRGB(95, 115, 45), Legs = Color3.fromRGB(95, 115, 45) },
	Sandman = { Skin = Color3.fromRGB(170, 115, 80), Torso = Color3.fromRGB(200, 160, 100), Legs = Color3.fromRGB(120, 85, 55) },
	MountainTim = { Skin = Color3.fromRGB(226, 180, 140), Torso = Color3.fromRGB(70, 90, 130), Legs = Color3.fromRGB(60, 50, 70) },
	HotPants = { Skin = Color3.fromRGB(238, 196, 164), Torso = Color3.fromRGB(96, 60, 120), Legs = Color3.fromRGB(238, 196, 164) },
	Blackmore = { Skin = Color3.fromRGB(220, 196, 176), Torso = Color3.fromRGB(36, 44, 70), Legs = Color3.fromRGB(30, 30, 40) },
	Valentine = { Skin = Color3.fromRGB(240, 210, 190), Torso = Color3.fromRGB(236, 230, 220), Legs = Color3.fromRGB(40, 44, 70) },
	Axl = { Skin = Color3.fromRGB(230, 196, 160), Torso = Color3.fromRGB(110, 116, 128), Legs = Color3.fromRGB(46, 42, 50) },
	DiegoAU = { Skin = Color3.fromRGB(240, 205, 170), Torso = Color3.fromRGB(110, 200, 185), Legs = Color3.fromRGB(196, 170, 110) },
	Josuke = { Skin = Color3.fromRGB(214, 168, 130), Torso = Color3.fromRGB(240, 240, 236), Legs = Color3.fromRGB(236, 236, 232) },
	Polnareff = { Skin = Color3.fromRGB(236, 200, 170), Torso = Color3.fromRGB(30, 32, 44), Legs = Color3.fromRGB(228, 222, 202) },
	Joseph = { Skin = Color3.fromRGB(226, 186, 150), Torso = Color3.fromRGB(40, 52, 84), Legs = Color3.fromRGB(178, 152, 110) },
	YoungJoseph = { Skin = Color3.fromRGB(226, 186, 150), Torso = Color3.fromRGB(28, 28, 32), Legs = Color3.fromRGB(96, 130, 180) },
	Caesar = { Skin = Color3.fromRGB(236, 200, 166), Torso = Color3.fromRGB(60, 160, 170), Legs = Color3.fromRGB(40, 44, 64) },
	Yasuho = { Skin = Color3.fromRGB(240, 206, 176), Torso = Color3.fromRGB(150, 196, 236), Legs = Color3.fromRGB(40, 40, 52) },
	Ojiro = { Skin = Color3.fromRGB(232, 194, 160), Torso = Color3.fromRGB(30, 30, 36), Legs = Color3.fromRGB(30, 30, 36) },
	Dragona = { Skin = Color3.fromRGB(240, 206, 178), Torso = Color3.fromRGB(226, 70, 150), Legs = Color3.fromRGB(36, 34, 48) },
	Paco = { Skin = Color3.fromRGB(196, 146, 108), Torso = Color3.fromRGB(236, 232, 222), Legs = Color3.fromRGB(96, 104, 70) },
	Dio = { Skin = Color3.fromRGB(240, 210, 180), Torso = Color3.fromRGB(26, 26, 30), Legs = Color3.fromRGB(214, 164, 72) },
	Jotaro = { Skin = Color3.fromRGB(214, 170, 130), Torso = Color3.fromRGB(36, 36, 42), Legs = Color3.fromRGB(36, 36, 42) },
	Rohan = { Skin = Color3.fromRGB(240, 210, 184), Torso = Color3.fromRGB(214, 232, 196), Legs = Color3.fromRGB(40, 70, 52) },
	Diavolo = { Skin = Color3.fromRGB(232, 196, 166), Torso = Color3.fromRGB(232, 196, 166), Legs = Color3.fromRGB(130, 90, 190) },
	Pucci = { Skin = Color3.fromRGB(120, 80, 56), Torso = Color3.fromRGB(36, 36, 40), Legs = Color3.fromRGB(36, 36, 40) },
	WeatherReport = { Skin = Color3.fromRGB(238, 196, 160), Torso = Color3.fromRGB(34, 44, 104), Legs = Color3.fromRGB(40, 46, 80) },
	Jolyne = { Skin = Color3.fromRGB(240, 206, 180), Torso = Color3.fromRGB(34, 54, 52), Legs = Color3.fromRGB(30, 46, 44) },
	Giorno = { Skin = Color3.fromRGB(240, 206, 176), Torso = Color3.fromRGB(196, 96, 196), Legs = Color3.fromRGB(196, 96, 196) },
	Okuyasu = { Skin = Color3.fromRGB(226, 184, 150), Torso = Color3.fromRGB(34, 40, 70), Legs = Color3.fromRGB(34, 40, 70) },
	Kira = { Skin = Color3.fromRGB(236, 206, 176), Torso = Color3.fromRGB(150, 116, 180), Legs = Color3.fromRGB(150, 116, 180) },
	Josuke4 = { Skin = Color3.fromRGB(226, 186, 150), Torso = Color3.fromRGB(38, 38, 82), Legs = Color3.fromRGB(38, 38, 82) },
	Ringo = { Skin = Color3.fromRGB(206, 146, 100), Torso = Color3.fromRGB(240, 240, 244), Legs = Color3.fromRGB(240, 240, 244) },
	JohnRod = { Skin = Color3.fromRGB(226, 190, 160), Torso = Color3.fromRGB(90, 96, 110), Legs = Color3.fromRGB(52, 54, 64) },
	Jodio = { Skin = Color3.fromRGB(236, 200, 166), Torso = Color3.fromRGB(34, 34, 64), Legs = Color3.fromRGB(36, 42, 84) },
	Tooru = { Skin = Color3.fromRGB(232, 196, 166), Torso = Color3.fromRGB(120, 60, 170), Legs = Color3.fromRGB(222, 190, 70) },
}

local usedSpots = {} 

local function groundAt(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder }
	local hit = workspace:Raycast(pos + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), params)
	return hit and hit.Position + Vector3.new(0, 3, 0) or pos
end

local function findHome(slot, count)
	local map = workspace:FindFirstChild("SBRMap")
	local spots = cfg.Spots
	if map and spots and #spots > 0 then
		local origin = map:GetAttribute("Origin") or Vector3.new()
		local free = {}
		for i in ipairs(spots) do
			if not usedSpots[i] then
				table.insert(free, i)
			end
		end
		local i = (spots[slot] and not usedSpots[slot]) and slot or free[1]
		if i then
			usedSpots[i] = slot
			return groundAt(origin + spots[i]), i
		end
	end
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = spawn and spawn.CFrame or CFrame.new(0, 5, 0)
	local spread = (slot - (count + 1) / 2) * (cfg.Spacing or 14)
	return groundAt((base * CFrame.new(spread, 0, cfg.Distance or 70)).Position), nil
end

local function playableActs()
	local list = {}
	for _, who in ipairs(cfg.Characters or {}) do
		local act = Registry.StartAct[who]
		if act and S.hasAct(act) then
			table.insert(list, { Who = who, Act = act })
		end
	end
	return list
end

local function newBotPlayer(name, model)
	nextId = nextId + 1
	local attrs = {}
	return {
		Name = name,
		DisplayName = name,
		UserId = -1000 - nextId,
		Character = model,
		Neutral = true,
		IsBot = true,
		GetAttribute = function(_, k)
			return attrs[k]
		end,
		SetAttribute = function(_, k, v)
			attrs[k] = v
		end,
	}
end

local function buildModel(who)
	local look = LOOKS[who] or LOOKS.Johnny
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = look.Skin
	desc.LeftArmColor = look.Skin
	desc.RightArmColor = look.Skin
	desc.TorsoColor = look.Torso
	desc.LeftLegColor = look.Legs
	desc.RightLegColor = look.Legs
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[StandBots] couldn't create an NPC body: " .. tostring(model))
		return nil
	end
	return model
end

local spawnBot 
local corpseService 

local endRainWalk 

local function removeBot(bot)
	endRainWalk(bot, false)
	bots[bot.Slot] = nil
	if bot.Spot and usedSpots[bot.Spot] == bot.Slot then
		usedSpots[bot.Spot] = nil
	end
	S.removeBot(bot.Player)
	if bot.Model then
		bot.Model:Destroy()
	end
end

function spawnBot(slot)
	local choices = playableActs()
	if #choices == 0 then
		return
	end
	local counts = {}
	for _, other in pairs(bots) do
		if other.Slot ~= slot then
			counts[other.Who] = (counts[other.Who] or 0) + 1
		end
	end
	local fewest = math.huge
	for _, c in ipairs(choices) do
		fewest = math.min(fewest, counts[c.Who] or 0)
	end
	local pool = {}
	for _, c in ipairs(choices) do
		if (counts[c.Who] or 0) == fewest then
			table.insert(pool, c)
		end
	end
	local pick = pool[math.random(1, #pool)]
	local model = buildModel(pick.Who)
	if not model then
		return
	end
	local roster
	for _, entry in ipairs(TuskConfig.Roster or {}) do
		if entry.Id == pick.Who then
			roster = entry
		end
	end
	local name = "Stand User: " .. (roster and roster.Name or pick.Who)
	model.Name = name
	local home, spot = findHome(slot, cfg.Count)
	model:PivotTo(CFrame.new(home))
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = name
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.NameDisplayDistance = 80
	humanoid.HealthDisplayDistance = 80
	humanoid.MaxHealth = cfg.Health or 200
	humanoid.Health = humanoid.MaxHealth
	humanoid.WalkSpeed = cfg.WalkSpeed or 15
	model.Parent = folder
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then
		pcall(function()
			root:SetNetworkOwner(nil) 
		end)
	end
	local botPlayer = newBotPlayer(name, model)
	local bot = { Slot = slot, Spot = spot, Player = botPlayer, Model = model, Humanoid = humanoid, Home = home, Who = pick.Who, NextThink = 0, NextAbility = os.clock() + 2, NextUlt = 0, SpawnedAt = os.clock() }
	bots[slot] = bot
	bot.State = S.addBot(botPlayer, pick.Act)
	CollectionService:AddTag(model, "SpinFighter")
	humanoid.Died:Connect(function()
		endRainWalk(bot, false)
		local C = corpseService()
		if C then
			local r = model:FindFirstChild("HumanoidRootPart")
			C.dropFor(botPlayer, r and r.Position or nil)
		end
		task.delay(cfg.RespawnTime or 10, function()
			if bots[slot] == bot then
				removeBot(bot)
				spawnBot(slot)
			end
		end)
	end)
end

local STEP_GROUP, BOT_GROUP = "SpinRainStep", "SpinStandBot"
local groupsReady = false

local function setupGroups()
	if groupsReady then
		return true
	end
	groupsReady = pcall(function()
		for _, g in ipairs({ STEP_GROUP, BOT_GROUP }) do
			if not PhysicsService:IsCollisionGroupRegistered(g) then
				PhysicsService:RegisterCollisionGroup(g)
			end
		end
		for _, g in ipairs(PhysicsService:GetRegisteredCollisionGroups()) do
			PhysicsService:CollisionGroupSetCollidable(STEP_GROUP, g.name, g.name == BOT_GROUP)
		end
	end)
	return groupsReady
end

local function rainingFor(model)
	if game:GetService("ReplicatedStorage"):GetAttribute("SpinRaining") == true then
		return true
	end
	return (model:GetAttribute("RainStormUntil") or 0) > workspace:GetServerTimeNow()
end

local function feetY(bot, root)
	return root.Position.Y - (bot.Humanoid.HipHeight + root.Size.Y / 2)
end

local function walkCfg()
	return (TuskConfig.Blackmore and TuskConfig.Blackmore.RainWalk) or { FloatTime = 6, MaxSteps = 8, Cooldown = 3 }
end

function endRainWalk(bot, cooldown)
	local rw = bot.RainWalk
	if not rw then
		return
	end
	bot.RainWalk = nil
	if rw.Step then
		rw.Step:Destroy()
	end
	if bot.Model and bot.Model.Parent then
		bot.Model:SetAttribute("RainFloating", nil)
	end
	if cooldown then
		bot.RainWalkReady = os.clock() + walkCfg().Cooldown + 2
	end
end

local function rainHop(bot)
	local rw = bot.RainWalk
	if not rw or rw.Steps >= walkCfg().MaxSteps then
		return
	end
	rw.Steps = rw.Steps + 1
	rw.Hopping = true
	bot.Humanoid.Jump = true
	task.delay(0.32, function()
		if bot.RainWalk ~= rw then
			return
		end
		rw.Hopping = false
		local root = bot.Model:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		rw.Y = math.max(feetY(bot, root), rw.Y or -math.huge)
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
	end)
end

local function startRainWalk(bot, root)
	if not setupGroups() then
		return
	end
	for _, d in ipairs(bot.Model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CollisionGroup = BOT_GROUP
		end
	end
	local step = Instance.new("Part")
	step.Name = "RainStep"
	step.Anchored = true
	step.CanCollide = true
	step.CanQuery = false
	step.CanTouch = false
	step.Transparency = 1
	step.Size = Vector3.new(5, 0.4, 5)
	step.CollisionGroup = STEP_GROUP
	step.CFrame = CFrame.new(root.Position.X, -10000, root.Position.Z)
	step.Parent = folder
	local token = tostring({})
	bot.RainWalk = { Step = step, Start = os.clock(), Steps = 0, Token = token }
	bot.Model:SetAttribute("RainFloating", token)
	rainHop(bot)
end

local function stepRainWalks()
	for _, bot in pairs(bots) do
		local rw = bot.RainWalk
		if rw and rw.Step and rw.Y then
			local root = bot.Model and bot.Model:FindFirstChild("HumanoidRootPart")
			if root then
				rw.Step.CFrame = CFrame.new(root.Position.X, rw.Y - 0.2, root.Position.Z)
			end
		end
	end
end

local function thinkRainWalk(bot, root, target)
	if bot.Who ~= "Blackmore" then
		return
	end
	local now = os.clock()
	local rw = bot.RainWalk
	if rw then
		if now - rw.Start > walkCfg().FloatTime or not rainingFor(bot.Model) or bot.Model:GetAttribute("Stunned") or bot.Humanoid.Health <= 0 then
			endRainWalk(bot, true)
			return
		end
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if tr and not rw.Hopping and rw.Y and tr.Position.Y - 1 > feetY(bot, root) + 2 then
			rainHop(bot)
		end
		return
	end
	if not target or now < (bot.RainWalkReady or 0) or not rainingFor(bot.Model) then
		return
	end
	local tr = target:FindFirstChild("HumanoidRootPart")
	local above = tr and tr.Position.Y > root.Position.Y + 4
	if above or math.random() < (cfg.RainWalkChance or 0.05) then
		startRainWalk(bot, root)
	end
end

local function notices(bot, player, character, d)
	local sneak = TuskConfig.Sneak or {}
	bot.Noticed = bot.Noticed or {}
	local now = os.clock()
	local hitMe = bot.Model and bot.Model:GetAttribute("LastAttackerId") == player.UserId
		and workspace:GetServerTimeNow() - (bot.Model:GetAttribute("LastAttackTime") or -math.huge) < 4
	if not character:GetAttribute("TuskSneaking") or d <= (sneak.NoticeRange or 12) or hitMe then
		bot.Noticed[player] = now + (sneak.NoticeMemory or 3)
	end
	return (bot.Noticed[player] or 0) > now
end

local function findTarget(bot, root)
	if bot.Model and (bot.Model:GetAttribute("BlindUntil") or 0) > workspace:GetServerTimeNow() then
		return nil
	end
	local best, bestDist
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local tr = character and character:FindFirstChild("HumanoidRootPart")
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		if tr and hum and hum.Health > 0 and S.Adapter.canBeHit(bot.Player, character) and (not bot.Filter or bot.Filter(player, character)) then
			local d = (tr.Position - root.Position).Magnitude
			local fromHome = (tr.Position - bot.Home).Magnitude
			if d <= (bot.Aggro or cfg.AggroRange or 70) and fromHome <= (bot.Leash or cfg.LeashRange or 120) and (bot.Filter or notices(bot, player, character, d)) and (not bestDist or d < bestDist) then
				best, bestDist = character, d
			end
			local remote = character:GetAttribute("RodPiloting") and character:GetAttribute("StandRemotePos")
			if typeof(remote) == "Vector3" and (remote - root.Position).Magnitude <= (cfg.AggroRange or 70) then
				local pilotRange = (TuskConfig.JohnRod and TuskConfig.JohnRod.Pilot and TuskConfig.JohnRod.Pilot.Range) or 100
				if fromHome <= (cfg.LeashRange or 120) + pilotRange and (not bestDist or d < bestDist or best ~= character) then
					best, bestDist = character, d
					bot.HuntUntil = os.clock() + 6
				end
			elseif bot.HuntUntil and os.clock() < bot.HuntUntil and best == nil then
				local pilotRange = (TuskConfig.JohnRod and TuskConfig.JohnRod.Pilot and TuskConfig.JohnRod.Pilot.Range) or 100
				if fromHome <= (cfg.LeashRange or 120) + pilotRange and character == bot.LastTarget then
					best, bestDist = character, d
				end
			end
		end
	end
	if bot.TargetModels then
		for _, model in ipairs(bot.TargetModels() or {}) do
			local tr = model and model.Parent and model:FindFirstChild("HumanoidRootPart")
			local hum = tr and model:FindFirstChildOfClass("Humanoid")
			if tr and hum and hum.Health > 0 and model ~= bot.Model and S.Adapter.canBeHit(bot.Player, model) then
				local d = (tr.Position - root.Position).Magnitude
				if d <= (bot.Aggro or cfg.AggroRange or 70) and (not bestDist or d < bestDist) then
					best, bestDist = model, d
				end
			end
		end
	end
	if best and best:GetAttribute("TuskSneaking") then
		best:SetAttribute("SpottedUntil", workspace:GetServerTimeNow() + 1)
	end
	return best, bestDist
end

local Corpse
corpseService = function()
	if Corpse == nil then
		local ok, mod = pcall(function()
			return __require("CorpseService")
		end)
		Corpse = ok and mod or false
	end
	return Corpse or nil
end

local function partsHeld(model)
	local list = model and model:GetAttribute("CorpseParts")
	if type(list) ~= "string" or list == "" then
		return 0
	end
	local n = 0
	for _ in string.gmatch(list, "[^,]+") do
		n = n + 1
	end
	return n
end

local function botsHolding()
	local n = 0
	for _, other in pairs(bots) do
		n = n + partsHeld(other.Model)
	end
	return n
end

local function seekCorpse(bot, root)
	local C = corpseService()
	if not C then
		return false
	end
	local now = os.clock()
	local serverNow = workspace:GetServerTimeNow()
	if now - (bot.SpawnedAt or 0) < (cfg.CorpseSeekDelay or 120)
		or partsHeld(bot.Model) >= (cfg.CorpseMaxPerBot or 1)
		or botsHolding() >= (cfg.CorpseMaxForBots or 3) then
		bot.CorpseGoal, bot.PickupStart = nil, nil
		return false
	end
	local goal = bot.CorpseGoal
	if not (goal and goal.Parent) then
		goal = nil
		bot.PickupStart = nil
		if now >= (bot.NextCorpseLook or 0) then
			bot.NextCorpseLook = now + (cfg.CorpseSeekEvery or 15) * (0.7 + math.random() * 0.6)
			if math.random() < (cfg.CorpseSeekChance or 0.3) then
				local best, bestD
				for _, relic in ipairs(CollectionService:GetTagged("SpinCorpse")) do
					local at = relic.Parent and relic:GetPivot().Position
					local fresh = serverNow - (relic:GetAttribute("LaidAt") or 0) < (cfg.CorpseFreshTime or 90)
					if at and not fresh and (at - bot.Home).Magnitude <= (cfg.CorpseSeekRange or 60) then
						local d = (at - root.Position).Magnitude
						if not bestD or d < bestD then
							best, bestD = relic, d
						end
					end
				end
				goal = best
			end
		end
		bot.CorpseGoal = goal
	end
	if not goal then
		return false
	end
	local at = goal:GetPivot().Position
	if (at - root.Position).Magnitude <= 7 then
		bot.Humanoid:MoveTo(root.Position)
		bot.PickupStart = bot.PickupStart or now
		if now - bot.PickupStart >= (cfg.CorpsePickupTime or 2.5) then
			C.take(bot.Player, goal:GetAttribute("PartId"))
			bot.CorpseGoal, bot.PickupStart = nil, nil
		end
	else
		bot.PickupStart = nil
		bot.Humanoid:MoveTo(at)
	end
	return true
end

local function useAbility(bot, module, slot, aim)
	local info = Registry.get(bot.State.Act)
	local kind = info and info.AbilityKinds and info.AbilityKinds[slot] or "Press"
	module.Ability(S, bot.Player, bot.State, slot, "Press", aim)
	if kind == "Hold" then
		local hold = 0.5 + math.random() * 0.9
		task.delay(hold, function()
			if bots[bot.Slot] == bot then
				module.Ability(S, bot.Player, bot.State, slot, "Release", aim)
			end
		end)
	end
end

local function think(bot, now)
	local model, humanoid = bot.Model, bot.Humanoid
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if not root or humanoid.Health <= 0 then
		return
	end
	local state = bot.State
	local module = state.Act and S.actModule(state.Act)
	if not module then
		return
	end
	local target, dist = findTarget(bot, root)
	bot.LastTarget = target or (bot.HuntUntil and os.clock() < bot.HuntUntil and bot.LastTarget) or nil
	if target then
		bot.PickupStart = nil 
	end
	if not target then
		if bot.RainWalk then
			endRainWalk(bot, false)
		end
		if not bot.Custom and seekCorpse(bot, root) then
			return
		end
		local follow = bot.Follow and bot.Follow()
		if follow then
			if (root.Position - follow).Magnitude > 9 then
				humanoid:MoveTo(follow)
			end
			return
		end
		if (root.Position - bot.Home).Magnitude > 6 then
			humanoid:MoveTo(bot.Home)
		end
		return
	end
	thinkRainWalk(bot, root, target)
	local tr = target:FindFirstChild("HumanoidRootPart")
	local flatTarget = Vector3.new(tr.Position.X, root.Position.Y, tr.Position.Z)
	local reach = cfg.AttackRange or 6
	if dist > reach - 1 then
		humanoid:MoveTo(tr.Position - (tr.Position - root.Position).Unit * (reach - 2))
	else
		humanoid:MoveTo(root.Position)
	end
	local Defense = S.Defense
	if Defense and model:GetAttribute("Blocking") then
		if now >= (bot.BlockUntil or 0) then
			Defense.block(bot.Player, state, false)
		end
		return
	end
	if not S.Adapter.canAct(bot.Player) or S.isBusy(state) or state.Charging then
		return
	end
	if Defense then
		local hurt = humanoid.Health < humanoid.MaxHealth * 0.35
		if dist > 14 and dist < 30 and math.random() < (cfg.DashChance or 0.06) then
			Defense.dash(bot.Player, state, tr.Position - root.Position)
			return
		elseif hurt and dist < 8 and math.random() < (cfg.DashChance or 0.06) then
			Defense.dash(bot.Player, state, root.Position - tr.Position)
			return
		end
		if dist < reach + 2 and math.random() < (cfg.BlockChance or 0.05) then
			bot.BlockUntil = now + 0.4 + math.random() * 0.5
			Defense.block(bot.Player, state, true)
			return
		end
	end
	if (flatTarget - root.Position).Magnitude > 0.5 then
		root.CFrame = CFrame.lookAt(root.Position, flatTarget)
	end
	local aim = (tr.Position - root.Position).Unit
	if bot.Attack and bot.Attack(bot, target, dist, aim) then
		return
	end
	local silenced = S.isSilenced and S.isSilenced(model)
	if not bot.NoUlt and not silenced and bot.Player:GetAttribute("TuskUlt") and bot.Player:GetAttribute("TuskUlt") >= TuskConfig.Ultimate.MaxMeter and dist < 22 and now >= bot.NextUlt then
		bot.NextUlt = now + 5
		module.Ultimate(S, bot.Player, state, aim)
		return
	end
	if not bot.Custom and model:GetAttribute("CorpseParts") and dist < 22 and (model:GetAttribute("CorpseReadyAt") or 0) <= workspace:GetServerTimeNow() and math.random() < (cfg.CorpseMoveChance or 0.12) and S.CorpseMove then
		S.CorpseMove(bot.Player, state, aim)
		return
	end
	if not bot.NoAbilities and now >= bot.NextAbility and dist < (cfg.AbilityRange or 35) then
		bot.NextAbility = now + (bot.AbilityEvery or cfg.AbilityEvery or 2.5) * (0.7 + math.random() * 0.6)
		if not silenced then
			useAbility(bot, module, math.random(1, 3), aim)
		end
		return
	end
	if dist <= reach then
		module.M1(S, bot.Player, state, aim)
	end
end

local customId = 0

function StandBots.playable(act)
	return S ~= nil and S.hasAct(act)
end

function StandBots.spawnCustom(opts)
	if not S or not folder then
		return nil
	end
	local act = opts.Act or Registry.StartAct[opts.Who or ""]
	if not act or not S.hasAct(act) then
		return nil
	end
	local who = opts.Who or Registry.characterOf(act)
	if opts.Look then
		LOOKS["__custom"] = opts.Look
	end
	local model = buildModel(opts.Look and "__custom" or who)
	if not model then
		return nil
	end
	local name = opts.Name or who
	model.Name = name
	if opts.Scale and opts.Scale ~= 1 then
		pcall(function()
			model:ScaleTo(opts.Scale)
		end)
	end
	if opts.SkipOutfits then
		model:SetAttribute("SkipOutfits", true)
	end
	if opts.NoStand then
		model:SetAttribute("NoStand", true)
	end
	model:PivotTo(CFrame.new(opts.Position or Vector3.new()))
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = name
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.NameDisplayDistance = 100
	humanoid.HealthDisplayDistance = 100
	humanoid.MaxHealth = opts.Health or 300
	humanoid.Health = humanoid.MaxHealth
	humanoid.WalkSpeed = opts.WalkSpeed or cfg.WalkSpeed or 15
	model.Parent = folder
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
	customId = customId + 1
	local key = "custom" .. customId
	local botPlayer = newBotPlayer(name, model)
	local bot = {
		Slot = key, Player = botPlayer, Model = model, Humanoid = humanoid, Home = opts.Position or Vector3.new(), Who = who,
		NextThink = 0, NextAbility = os.clock() + 1.5, NextUlt = 0, SpawnedAt = os.clock(),
		Custom = true, Filter = opts.Filter, Aggro = opts.Aggro, Leash = opts.Leash, NoAbilities = opts.NoAbilities, NoUlt = opts.NoUlt,
		TargetModels = opts.TargetModels, Follow = opts.Follow, Attack = opts.Attack, AbilityEvery = opts.AbilityEvery,
	}
	bots[key] = bot
	model:SetAttribute("NoBounty", true) 
	bot.State = S.addBot(botPlayer, act)
	CollectionService:AddTag(model, "SpinFighter")
	humanoid.Died:Connect(function()
		if opts.OnDied then
			task.spawn(opts.OnDied, bot)
		end
		task.delay(4, function()
			StandBots.removeCustom(bot)
		end)
	end)
	return bot
end

function StandBots.removeCustom(bot)
	if not bot or bots[bot.Slot] ~= bot then
		return
	end
	bots[bot.Slot] = nil
	pcall(S.removeBot, bot.Player)
	if bot.Model then
		bot.Model:Destroy()
	end
end

function StandBots.chargeUlt(bot)
	if bot and bot.Player then
		bot.Player:SetAttribute("TuskUlt", TuskConfig.Ultimate.MaxMeter)
		bot.NextUlt = 0
	end
end

function StandBots.init(TuskService)
	S = TuskService
	cfg = TuskConfig.StandBots or {}
	folder = Instance.new("Folder")
	folder.Name = "SpinStandBots"
	folder.Parent = workspace
	if cfg.Enabled ~= false and (cfg.Count or 0) > 0 then
		task.delay(cfg.StartDelay or 3, function()
			for slot = 1, cfg.Count do
				spawnBot(slot)
			end
		end)
	end
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt)
		stepRainWalks()
		accumulator = accumulator + dt
		if accumulator < (cfg.ThinkEvery or 0.15) then
			return
		end
		accumulator = 0
		local now = os.clock()
		for _, bot in pairs(bots) do
			local ok, err = pcall(think, bot, now)
			if not ok then
				warn("[StandBots] " .. tostring(err))
			end
		end
	end)
end

return StandBots
end

__modules["TestDummies"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local SpinConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinConfig"))

local TestDummies = {}

local function findSpawn()
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn then
		return spawn.CFrame
	end
	return CFrame.new(0, 5, 0)
end

local BURLAP = Color3.fromRGB(196, 160, 108)
local BURLAP_DARK = Color3.fromRGB(150, 116, 74)
local STRAW = Color3.fromRGB(236, 205, 110)
local ROPE = Color3.fromRGB(120, 85, 50)
local RED = Color3.fromRGB(200, 50, 45)
local WHITE = Color3.fromRGB(245, 240, 230)
local INK = Color3.fromRGB(35, 28, 24)
local WOOD = Color3.fromRGB(110, 75, 45)

local function deco(parent, name, size, color, offset)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.CFrame = parent.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = p
	weld.Parent = p
	p.Parent = parent.Parent
	return p
end

local function dress(dummy)
	local head = dummy:FindFirstChild("Head")
	local torso = dummy:FindFirstChild("UpperTorso") or dummy:FindFirstChild("Torso")
	local lower = dummy:FindFirstChild("LowerTorso")
	for _, part in ipairs(dummy:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Color = BURLAP
			part.Material = Enum.Material.Fabric
		end
	end
	if head then
		local face = head:FindFirstChildOfClass("Decal")
		if face then
			face:Destroy()
		end
		local s = head.Size.Y / 1.2
		local front = -head.Size.Z / 2 - 0.02
		for _, side in ipairs({ -1, 1 }) do
			deco(head, "Button", Vector3.new(0.26, 0.26, 0.06) * s, INK, CFrame.new(side * 0.24 * s, 0.1 * s, front))
			deco(head, "ButtonHole", Vector3.new(0.06, 0.06, 0.04) * s, BURLAP, CFrame.new(side * 0.24 * s, 0.1 * s, front - 0.04 * s))
		end
		deco(head, "Mouth", Vector3.new(0.6, 0.05, 0.04) * s, INK, CFrame.new(0, -0.26 * s, front))
		for i = -2, 2 do
			deco(head, "Stitch", Vector3.new(0.04, 0.16, 0.04) * s, INK, CFrame.new(i * 0.12 * s, -0.26 * s, front - 0.01 * s))
		end
		deco(head, "Seam", Vector3.new(0.05, head.Size.Y + 0.02, 0.05), BURLAP_DARK, CFrame.new(0, 0, front + 0.01))
		for i = 0, 6 do
			local a = i / 7 * math.pi * 2
			deco(head, "Straw", Vector3.new(0.08, 0.6, 0.08) * s, STRAW, CFrame.new(math.cos(a) * 0.25 * s, head.Size.Y / 2 + 0.15 * s, math.sin(a) * 0.25 * s) * CFrame.Angles(math.sin(a) * 0.6, 0, -math.cos(a) * 0.6))
		end
		deco(head, "Tie", Vector3.new(0.5, 0.1, 0.5) * s, ROPE, CFrame.new(0, head.Size.Y / 2 - 0.02, 0))
	end
	if torso then
		local z = -torso.Size.Z / 2 - 0.03
		deco(torso, "Target", Vector3.new(1.3, 1.3, 0.05), RED, CFrame.new(0, 0.1, z))
		deco(torso, "Target", Vector3.new(0.95, 0.95, 0.05), WHITE, CFrame.new(0, 0.1, z - 0.01))
		deco(torso, "Target", Vector3.new(0.6, 0.6, 0.05), RED, CFrame.new(0, 0.1, z - 0.02))
		deco(torso, "Target", Vector3.new(0.25, 0.25, 0.05), WHITE, CFrame.new(0, 0.1, z - 0.03))
		deco(torso, "Patch", Vector3.new(0.5, 0.4, 0.05), BURLAP_DARK, CFrame.new(-0.55, -0.55, z) * CFrame.Angles(0, 0, 0.2))
	end
	local waist = lower or torso
	if waist then
		local y = lower and 0 or -torso.Size.Y / 2 + 0.1
		deco(waist, "Rope", Vector3.new(waist.Size.X + 0.12, 0.2, waist.Size.Z + 0.12), ROPE, CFrame.new(0, y, 0))
		deco(waist, "RopeKnot", Vector3.new(0.3, 0.45, 0.15), ROPE, CFrame.new(0.4, y - 0.15, -waist.Size.Z / 2 - 0.08))
	end
	for _, name in ipairs({ "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local hand = dummy:FindFirstChild(name)
		if hand then
			deco(hand, "Straw", Vector3.new(hand.Size.X + 0.15, 0.2, hand.Size.Z + 0.15), STRAW, CFrame.new(0, hand.Size.Y / 2 - 0.05, 0))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot", "Left Leg", "Right Leg" }) do
		local foot = dummy:FindFirstChild(name)
		if foot then
			deco(foot, "Peg", Vector3.new(foot.Size.X + 0.05, 0.35, foot.Size.Z + 0.05), WOOD, CFrame.new(0, -foot.Size.Y / 2 + 0.15, 0))
		end
	end
	for _, d in ipairs(dummy:GetChildren()) do
		if d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
			d:Destroy()
		end
	end
end

local function spawnDummy(folder, cframe, index)
	local ok, dummy = pcall(function()
		return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	end)
	if not ok or not dummy then
		warn("[TestDummies] could not create dummy:", dummy)
		return
	end
	dummy.Name = "SpinDummy" .. index
	dummy:PivotTo(cframe)
	pcall(dress, dummy)
	local humanoid = dummy:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.DisplayName = "Training Dummy"
	humanoid.MaxHealth = 150
	humanoid.Health = 150
	dummy.Parent = folder
	humanoid.Died:Connect(function()
		task.wait(SpinConfig.Debug.DummyRespawnTime)
		dummy:Destroy()
		spawnDummy(folder, cframe, index)
	end)
end

function TestDummies.init()
	if not RunService:IsStudio() or not SpinConfig.Debug.SpawnTestDummies then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "SpinTestDummies"
	folder.Parent = workspace
	local base = findSpawn()
	for i = 1, SpinConfig.Debug.DummyCount do
		local offset = CFrame.new((i - (SpinConfig.Debug.DummyCount + 1) / 2) * 8, 3, 30)
		spawnDummy(folder, base * offset, i)
	end
end

return TestDummies
end

__modules["TuskAct1"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local Awakening = __require("TuskAwakening")
local Act1 = {}
local cfg = TuskConfig.Act1

local HAND_OFFSET = CFrame.new(0.9, 0.55, -1.5) 

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function nailDamage(state, base)
	return state.Awakened and base * cfg.Ultimate.DamageMultiplier or base
end

local function cooldown(state, base)
	return state.Awakened and base * cfg.Ultimate.CooldownMultiplier or base
end

function Act1.M1(S, player, state, aim)
	local m = cfg.M1
	if S.isBusy(state) or state.Charging then
		return
	end
	local now = os.clock()
	if now - state.LastM1 > m.ResetAfter then
		state.Combo = 0
	end
	local index = state.Combo + 1
	state.Combo = index >= 4 and 0 or index
	state.LastM1 = now
	S.lock(state, index == 4 and m.EndLag or m.Interval)

	local character, _, root = alive(S, player)
	local hit = m.Hits[index]
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("M1", { Character = character, Act = 1, Index = index })

	task.delay(m.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		if hit.Projectile then
			local p = hit.Projectile
			S.fireNail(player, state, {
				Origin = S.origin(char, r, HAND_OFFSET),
				Direction = direction,
				Speed = p.Speed,
				Radius = p.Radius,
				Range = p.Range,
				Style = "M1",
				OnHit = function(target, position)
					S.hit(player, target, {
						Damage = hit.Damage,
						Stun = hit.Stun,
						Knockback = hit.Knockback,
						Direction = direction,
						Position = position,
						Source = "TuskM1",
					})
				end,
			})
			return
		end

		local boxCF = r.CFrame * CFrame.new(0, 0, -m.HitboxForward)
		local targets = S.Hitbox.inBox(char, boxCF, m.HitboxSize, m.MaxTargets)
		local landed = false
		for _, target in ipairs(targets) do
			local targetRoot = target:FindFirstChild("HumanoidRootPart")
			if targetRoot and S.Hitbox.lineOfSight(r.Position, targetRoot.Position, { char, target }) then
				local ok = S.hit(player, target, {
					Damage = hit.Damage,
					Stun = hit.Stun,
					Knockback = hit.Knockback,
					Launch = hit.Launch,
					Direction = targetRoot.Position - r.Position,
					Position = targetRoot.Position,
					Source = "TuskM1",
				})
				landed = landed or ok
			end
		end
		if index == 4 then
			S.fx("M1Finisher", { Character = char, Act = 1, Position = boxCF.Position, Radius = hit.ShockwaveRadius, Hit = landed })
		end
	end)
end

local function nailShot(S, player, state, aim)
	local c = cfg.NailShot
	if S.isBusy(state) or state.Charging or not S.cooldownReady(player, state, "NailShot", 1) then
		return
	end
	S.startCooldown(player, state, "NailShot", cooldown(state, c.Cooldown), 1)
	S.lock(state, c.Startup + 0.2)
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 1, Move = "NailShot", Phase = "Startup", Direction = direction, Startup = c.Startup })

	task.delay(c.Startup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		S.fireNail(player, state, {
			Origin = S.origin(char, r, HAND_OFFSET),
			Direction = direction,
			Speed = c.Speed,
			Radius = c.Radius,
			Range = c.Range,
			Style = "Shot",
			OnHit = function(target, position)
				S.hit(player, target, {
					Damage = nailDamage(state, c.Damage),
					Stun = c.Stun,
					Knockback = c.Knockback,
					Direction = direction,
					Position = position,
					Source = "TuskNailShot",
				})
			end,
		})
	end)
end

local BARRAGE_PATTERN = { { 0, 0 }, { -1, 0.3 }, { 1, -0.2 }, { -0.5, -0.4 }, { 0.6, 0.5 }, { 0, 0.2 }, { -1, -0.3 } }

local function nailBarrage(S, player, state, aim)
	local c = cfg.NailBarrage
	if S.isBusy(state) or state.Charging or not S.cooldownReady(player, state, "NailBarrage", 2) then
		return
	end
	S.startCooldown(player, state, "NailBarrage", cooldown(state, c.Cooldown), 2)
	S.lock(state, c.Startup + c.Count * c.Interval + 0.15)
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 1, Move = "NailBarrage", Phase = "Startup", Direction = direction, Startup = c.Startup, Count = c.Count, Interval = c.Interval })

	for i = 1, c.Count do
		task.delay(c.Startup + (i - 1) * c.Interval, function()
			if not S.stillValid(player, state, life) then
				return
			end
			local char, _, r = alive(S, player)
			local pattern = BARRAGE_PATTERN[(i - 1) % #BARRAGE_PATTERN + 1]
			local spread = math.rad(c.SpreadDegrees)
			local look = CFrame.lookAt(Vector3.new(), direction)
			local dir = (look * CFrame.Angles(pattern[2] * spread * 0.5, pattern[1] * spread, 0)).LookVector
			S.fireNail(player, state, {
				Origin = S.origin(char, r, HAND_OFFSET),
				Direction = dir,
				Speed = c.Speed,
				Radius = c.Radius,
				Range = c.Range,
				Style = "Barrage",
				OnHit = function(target, position)
					S.hit(player, target, {
						Damage = nailDamage(state, c.Damage),
						Stun = c.Stun,
						Knockback = c.Knockback,
						Direction = dir,
						Position = position,
						Source = "TuskNailBarrage",
					})
				end,
			})
		end)
	end
end

local function spinningNailRelease(S, player, state, aim)
	local c = cfg.SpinningNail
	local charge = S.endCharge(player, state)
	if not charge or charge.Move ~= "SpinningNail" then
		return
	end
	local character, _, root = alive(S, player)
	if not character then
		return
	end
	local t = math.clamp((os.clock() - charge.Start) / c.FullChargeAt, 0, 1)
	local full = t >= 1
	local direction = S.aim(aim, root)
	local function lerp(a, b)
		return a + (b - a) * t
	end
	S.startCooldown(player, state, "SpinningNail", cooldown(state, c.Cooldown), 3)
	S.lock(state, 0.3)
	S.fx("Ability", { Character = character, Act = 1, Move = "SpinningNail", Phase = "Release", Charge = t, Full = full, Direction = direction })
	S.fireNail(player, state, {
		Origin = S.origin(character, root, HAND_OFFSET),
		Direction = direction,
		Speed = lerp(c.MinSpeed, c.MaxSpeed),
		Radius = lerp(c.MinRadius, c.MaxRadius),
		Range = c.Range,
		Style = "Spinning",
		Charge = t,
		OnHit = function(target, position)
			S.hit(player, target, {
				Damage = nailDamage(state, lerp(c.MinDamage, c.MaxDamage)),
				Stun = c.Stun * (0.5 + t * 0.5),
				Knockback = c.Knockback * (0.4 + t * 0.6),
				Direction = direction,
				Position = position,
				Source = "TuskSpinningNail",
			})
		end,
	})
end

local function spinningNailPress(S, player, state)
	local c = cfg.SpinningNail
	if S.isBusy(state) or state.Charging or not S.cooldownReady(player, state, "SpinningNail", 3) then
		return
	end
	local charge = S.beginCharge(player, state, "SpinningNail", 3, c.WalkSpeedMultiplier)
	local token = charge.Token
	task.delay(c.MaxHold, function()
		if state.Charging and state.Charging.Token == token then
			spinningNailRelease(S, player, state, nil) 
		end
	end)
end

function Act1.Ability(S, player, state, slot, phase, aim)
	if slot == 1 and phase == "Press" then
		nailShot(S, player, state, aim)
	elseif slot == 2 and phase == "Press" then
		nailBarrage(S, player, state, aim)
	elseif slot == 3 then
		if phase == "Press" then
			spinningNailPress(S, player, state)
		else
			spinningNailRelease(S, player, state, aim)
		end
	end
end

function Act1.CancelCharge(S, player, state)
	local charge = S.endCharge(player, state)
	if charge then
		S.startCooldown(player, state, charge.Move, 1.5, charge.Slot)
		S.fx("Ability", { Character = state.Character, Act = 1, Move = charge.Move, Phase = "Cancel" })
	end
end

local function endAwakening(S, player, state)
	state.Awakened = false
	state.AwakenToken = nil
	if state.Character then
		state.Character:SetAttribute("TuskAwakened", nil)
	end
	S.tell(player, "AwakenEnded", {})
end

function Act1.Ultimate(S, player, state, aim)
	return Awakening.use(S, player, state, aim)
end

function Act1.Cleanup(S, player, state)
	if state.Charging then
		S.endCharge(player, state)
	end
	if state.Awakened then
		endAwakening(S, player, state)
	end
end

return Act1
end

__modules["TuskAct2"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")
local Awakening = __require("TuskAwakening")
local Sneak = __require("TuskSneakService")

local Act2 = {}
local cfg = TuskConfig.Act2

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function Act2.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, 2)
end

local function wormholeNail(S, player, state, aim)
	local c = cfg.WormholeNail
	if not ready(S, player, state, "WormholeNail", 1) then
		return
	end
	S.startCooldown(player, state, "WormholeNail", c.Cooldown, 1)
	S.lock(state, c.Startup + 0.2)
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 2, Move = "WormholeNail", Phase = "Startup", Startup = c.Startup, Direction = direction })
	task.delay(c.Startup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		Moves.nail(S, player, state, {
			Origin = S.origin(char, r, Moves.HAND),
			Direction = direction,
			Speed = c.Speed,
			Radius = c.Radius,
			Range = c.Range,
			Style = "Wormhole",
			Damage = c.Damage,
			Stun = c.Stun,
			Knockback = c.Knockback,
			Source = "TuskWormholeNail",
			OnEnd = function(position, normal)
				S.fx("Portal", { Act = 2, Position = position + normal * 0.5, LookAt = position + normal * 5, Radius = 2.4, Duration = c.ExitDelay + 0.35 })
				local victims = S.Hitbox.inRadius(char, position, c.ExitSearch, 1)
				local victim = victims[1]
				local vr = victim and victim:FindFirstChild("HumanoidRootPart")
				if not vr then
					return
				end
				local exitPos = (vr.CFrame * CFrame.new(0, 1.5, 6)).Position
				if not S.Hitbox.lineOfSight(vr.Position, exitPos, { char, victim }) then
					exitPos = vr.Position + Vector3.new(0, 7, 0)
				end
				S.fx("Portal", { Act = 2, Position = exitPos, LookAt = vr.Position, Radius = 2.2, Duration = c.ExitDelay + 0.45 })
				task.delay(c.ExitDelay, function()
					if state.Life ~= life or not vr.Parent then
						return
					end
					local dir = (vr.Position - exitPos)
					if dir.Magnitude < 0.5 then
						return
					end
					Moves.nail(S, player, state, {
						Origin = exitPos,
						Direction = dir.Unit,
						Speed = c.Speed,
						Radius = c.Radius,
						Range = dir.Magnitude + 6,
						Style = "Wormhole",
						Damage = c.ExitDamage,
						Stun = c.Stun,
						Knockback = c.Knockback,
						Source = "TuskWormholeNail",
					})
				end)
			end,
		})
	end)
end

local function undergroundPursuit(S, player, state, aim)
	local c = cfg.UndergroundPursuit
	if not ready(S, player, state, "UndergroundPursuit", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.ConeDegrees, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "UndergroundPursuit", 1.5, 2)
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	S.startCooldown(player, state, "UndergroundPursuit", c.Cooldown, 2)
	Sneak.burrowStrike(player, state, target, {
		Range = c.Range,
		BurrowTime = c.BurrowTime,
		WarningTime = c.WarningTime,
		EmergeDistance = 3.5,
		MaxTargetDrift = 16,
		HitRadius = c.HitRadius,
		Damage = c.Damage,
		Stun = c.Stun,
		Knockback = c.Knockback,
		Launch = c.Launch,
	}, "TuskUndergroundPursuit")
end

local function nailDimension(S, player, state, aim)
	local c = cfg.NailDimension
	if not ready(S, player, state, "NailDimension", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local target = Moves.findTarget(S, character, root, c.Range, c.ConeDegrees, direction)
	local center
	if target then
		center = target.HumanoidRootPart.Position
	else
		center = Moves.groundBelow(root.Position + Moves.flat(direction) * 35, { character }) + Vector3.new(0, 3, 0)
	end
	S.startCooldown(player, state, "NailDimension", c.Cooldown, 3)
	S.lock(state, 0.6)
	local yaw = math.atan2(direction.Z, direction.X)
	local portals = Moves.ring(center, c.Portals, c.PortalRadius, yaw, 4, 8)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 2, Move = "NailDimension", Phase = "Open", Portals = portals, Center = center, OpenTime = c.OpenTime })
	task.delay(c.OpenTime, function()
		if state.Life ~= life then
			return
		end
		local aimAt = (target and target.Parent and target:FindFirstChild("HumanoidRootPart")) and target.HumanoidRootPart.Position or center
		for _, pos in ipairs(portals) do
			local dir = aimAt - pos
			Moves.nail(S, player, state, {
				Origin = pos,
				Direction = dir.Unit,
				Speed = c.Speed,
				Radius = 0.8,
				Range = dir.Magnitude + 8,
				Style = "Portal",
				Damage = c.Damage,
				Stun = c.Stun,
				Knockback = c.Knockback,
				Source = "TuskNailDimension",
			})
		end
		local travel = (portals[1] - aimAt).Magnitude / c.Speed
		task.delay(travel + 0.05, function()
			if state.Life ~= life then
				return
			end
			Moves.aoe(S, player, aimAt, c.FinalRadius, { Damage = c.FinalDamage, Stun = 0.3, Knockback = 20, Launch = 12, Source = "TuskNailDimension" }, 5)
			S.fx("AbilityImpact", { Act = 2, Move = "NailDimension", Position = aimAt, Radius = c.FinalRadius })
		end)
	end)
end

function Act2.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		wormholeNail(S, player, state, aim)
	elseif slot == 2 then
		undergroundPursuit(S, player, state, aim)
	elseif slot == 3 then
		nailDimension(S, player, state, aim)
	end
end

function Act2.Ultimate(S, player, state, aim)
	return Awakening.use(S, player, state, aim)
end

function Act2.Cleanup(S, player, state)
	if state.Character then
		state.Character:SetAttribute("Armored", nil)
	end
end

return Act2
end

__modules["TuskAct3"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")
local Awakening = __require("TuskAwakening")

local Act3 = {}
local cfg = TuskConfig.Act3

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function Act3.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, 3)
end

local function dimensionalStep(S, player, state, aim)
	local c = cfg.DimensionalStep
	if not ready(S, player, state, "DimensionalStep", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = Moves.flat(S.aim(aim, root))
	local destination = Moves.safeStep(character, root, direction, c.Distance)
	if not destination then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "DimensionalStep", c.Cooldown, 1)
	S.lock(state, 0.25)
	local from = root.Position
	character:SetAttribute(S.Adapter.Settings.IFrameAttribute, true)
	character:PivotTo(CFrame.lookAt(destination, destination + direction))
	S.fx("Ability", { Character = character, Act = 3, Move = "DimensionalStep", From = from, To = destination, Direction = direction })
	task.delay(c.IFrames, function()
		if character.Parent then
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
	end)
end

local function spatialPursuit(S, player, state, aim)
	local c = cfg.SpatialPursuit
	if not ready(S, player, state, "SpatialPursuit", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local target = Moves.findTarget(S, character, root, c.Range, c.ConeDegrees, direction)
	if not target then
		S.startCooldown(player, state, "SpatialPursuit", 1.5, 2)
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	S.startCooldown(player, state, "SpatialPursuit", c.Cooldown, 2)
	S.lock(state, 0.5)
	local tr = target.HumanoidRootPart
	local portals = Moves.ring(tr.Position, c.Portals, c.PortalRadius, math.random() * math.pi * 2, 3, 7)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 3, Move = "SpatialPursuit", Phase = "Open", Portals = portals, Target = target, OpenTime = c.OpenTime, Stagger = c.Stagger })
	for i, pos in ipairs(portals) do
		task.delay(c.OpenTime + (i - 1) * c.Stagger, function()
			if state.Life ~= life or not tr.Parent then
				return
			end
			local dir = tr.Position - pos 
			Moves.nail(S, player, state, {
				Origin = pos,
				Direction = dir.Unit,
				Speed = c.Speed,
				Radius = 0.8,
				Range = dir.Magnitude + 10,
				Style = "Portal",
				Damage = c.Damage,
				Stun = c.Stun,
				Knockback = c.Knockback,
				Source = "TuskSpatialPursuit",
			})
		end)
	end
end

local function dimensionalBreak(S, player, state, aim)
	local c = cfg.DimensionalBreak
	if not ready(S, player, state, "DimensionalBreak", 3) then
		return
	end
	S.startCooldown(player, state, "DimensionalBreak", c.Cooldown, 3)
	S.lock(state, c.Charge + 0.5)
	local character, _, root = alive(S, player)
	local direction = Moves.flat(S.aim(aim, root))
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 3, Move = "DimensionalBreak", Phase = "Charge", Charge = c.Charge, Direction = direction })
	task.delay(c.Charge, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local _, _, r = alive(S, player)
		local origin = r.Position
		local cf = CFrame.lookAt(origin, origin + direction) * CFrame.new(0, 0, -(c.Length / 2 + 1))
		Moves.boxHit(S, player, cf, Vector3.new(c.Width, 9, c.Length), { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = direction, Source = "TuskDimensionalBreak" }, 6)
		S.fx("Ability", { Character = character, Act = 3, Move = "DimensionalBreak", Phase = "Release", Origin = origin, Direction = direction, Length = c.Length, Width = c.Width })
	end)
end

function Act3.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		dimensionalStep(S, player, state, aim)
	elseif slot == 2 then
		spatialPursuit(S, player, state, aim)
	elseif slot == 3 then
		dimensionalBreak(S, player, state, aim)
	end
end

function Act3.Ultimate(S, player, state, aim)
	return Awakening.use(S, player, state, aim)
end

function Act3.Cleanup(S, player, state)
	if state.Character then
		state.Character:SetAttribute("Armored", nil)
		state.Character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
	end
end

return Act3
end

__modules["TuskAct4"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Act4 = {}
local cfg = TuskConfig.Act4

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function Act4.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, 4)
end

local function blastNail(S, player, state, spec, blastRadius, blastDamage, source)
	local directHit = {}
	local base = spec.OnHit
	spec.OnEnd = function(position, _, hitCharacter)
		if hitCharacter then
			directHit[hitCharacter] = true
		end
		Moves.aoe(S, player, position, blastRadius, { Damage = blastDamage, Stun = 0.35, Knockback = 25, Launch = 10, Source = source }, 6, directHit)
	end
	return Moves.nail(S, player, state, spec), base
end

local function goldenSpinNail(S, player, state, aim)
	local c = cfg.GoldenSpinNail
	if not ready(S, player, state, "GoldenSpinNail", 1) then
		return
	end
	S.startCooldown(player, state, "GoldenSpinNail", c.Cooldown, 1)
	S.lock(state, c.Startup + 0.25)
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = 4, Move = "GoldenSpinNail", Phase = "Startup", Startup = c.Startup, Direction = direction })
	task.delay(c.Startup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		blastNail(S, player, state, {
			Origin = S.origin(char, r, Moves.HAND),
			Direction = direction,
			Speed = c.Speed,
			Radius = c.Radius,
			Range = c.Range,
			Style = "Golden",
			Damage = c.Damage,
			Stun = c.Stun,
			Knockback = c.Knockback,
			Source = "TuskGoldenSpinNail",
		}, c.ImpactRadius, c.ImpactDamage, "TuskGoldenSpinNail")
	end)
end

local function infiniteRotationRelease(S, player, state, aim)
	local c = cfg.InfiniteRotation
	local charge = S.endCharge(player, state)
	if not charge or charge.Move ~= "InfiniteRotation" then
		return
	end
	local character, _, root = alive(S, player)
	if not character then
		return
	end
	local held = os.clock() - charge.Start
	local stage = 1
	for i, t in ipairs(c.Stages) do
		if held >= t then
			stage = i
		end
	end
	local direction = S.aim(aim, root)
	S.startCooldown(player, state, "InfiniteRotation", c.Cooldown, 2)
	S.lock(state, 0.4)
	S.fx("Ability", { Character = character, Act = 4, Move = "InfiniteRotation", Phase = "Release", Stage = stage, Direction = direction })
	blastNail(S, player, state, {
		Origin = S.origin(character, root, CFrame.new(0, 1.2, -2.5)),
		Direction = direction,
		Speed = c.Speed[stage],
		Radius = c.Radius[stage],
		Range = c.Range,
		Style = "Rotation",
		Charge = stage / 3,
		Damage = c.Damage[stage],
		Stun = c.Stun,
		Knockback = c.Knockback * (0.5 + stage / 6),
		Source = "TuskInfiniteRotation",
	}, c.ImpactRadius[stage], c.ImpactDamage[stage], "TuskInfiniteRotation")
end

local function infiniteRotationPress(S, player, state)
	local c = cfg.InfiniteRotation
	if not ready(S, player, state, "InfiniteRotation", 2) then
		return
	end
	local charge = S.beginCharge(player, state, "InfiniteRotation", 2, c.WalkSpeedMultiplier)
	local token = charge.Token
	task.delay(c.MaxHold, function()
		if state.Charging and state.Charging.Token == token then
			infiniteRotationRelease(S, player, state, nil)
		end
	end)
end

local function goldenPursuit(S, player, state, aim)
	local c = cfg.GoldenPursuit
	if not ready(S, player, state, "GoldenPursuit", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = Moves.flat(S.aim(aim, root))
	local distance = c.Distance
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, c.Distance + 4, 8)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local offset = tr.Position - root.Position
			local along = offset:Dot(direction)
			local side = (offset - direction * along).Magnitude
			if along > 0 and side < 5 and along - 3 < distance then
				distance = math.max(along - 3, 3)
			end
		end
	end
	local destination = Moves.safeStep(character, root, direction, distance)
	if not destination then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "GoldenPursuit", c.Cooldown, 3)
	local gather = 0.2
	S.lock(state, gather + c.Hits * c.HitInterval + 0.45)
	local life = state.Life
	local from = root.Position
	S.fx("Ability", { Character = character, Act = 4, Move = "GoldenPursuit", Phase = "Gather", Direction = direction })
	task.delay(gather, function()
		if not S.stillValid(player, state, life) then
			return
		end
		character:SetAttribute(S.Adapter.Settings.IFrameAttribute, true)
		character:PivotTo(CFrame.lookAt(destination, destination + direction))
		S.fx("Ability", { Character = character, Act = 4, Move = "GoldenPursuit", Phase = "Dash", From = from, To = destination })
		task.delay(0.15, function()
			if character.Parent then
				character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
			end
		end)
		local front = destination + direction * 3
		for i = 1, c.Hits do
			task.delay(i * c.HitInterval, function()
				if state.Life ~= life then
					return
				end
				Moves.aoe(S, player, front, 6, { Damage = c.HitDamage, Stun = 0.4, Knockback = 3, Direction = direction, Source = "TuskGoldenPursuit" }, 3)
				S.fx("Ability", { Character = character, Act = 4, Move = "GoldenPursuit", Phase = "Hit", Position = front, Index = i })
			end)
		end
		task.delay((c.Hits + 1) * c.HitInterval, function()
			if state.Life ~= life then
				return
			end
			Moves.aoe(S, player, front, c.FinalRadius, { Damage = c.FinalDamage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = direction, Source = "TuskGoldenPursuit" }, 6)
			S.fx("Ability", { Character = character, Act = 4, Move = "GoldenPursuit", Phase = "Final", Position = front, Radius = c.FinalRadius })
		end)
	end)
end

function Act4.Ability(S, player, state, slot, phase, aim)
	if slot == 1 and phase == "Press" then
		goldenSpinNail(S, player, state, aim)
	elseif slot == 2 then
		if phase == "Press" then
			infiniteRotationPress(S, player, state)
		else
			infiniteRotationRelease(S, player, state, aim)
		end
	elseif slot == 3 and phase == "Press" then
		goldenPursuit(S, player, state, aim)
	end
end

function Act4.CancelCharge(S, player, state)
	local charge = S.endCharge(player, state)
	if charge then
		S.startCooldown(player, state, charge.Move, 2, charge.Slot)
		S.fx("Ability", { Character = state.Character, Act = 4, Move = charge.Move, Phase = "Cancel" })
	end
end

function Act4.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.lock(state, u.Windup + 0.6)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = 4, Phase = "Start", Windup = u.Windup, Direction = direction })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		local _, _, r = alive(S, player)
		S.fx("Ultimate", { Character = character, Act = 4, Phase = "Release", Position = r.Position, Direction = direction })
		blastNail(S, player, state, {
			Origin = S.origin(character, r, CFrame.new(0, 2, -4)),
			Direction = direction,
			Speed = u.Speed,
			Radius = u.ProjectileRadius,
			Range = u.Range,
			Style = "InfiniteUlt",
			Charge = 1,
			Damage = u.Damage,
			Stun = u.Stun,
			Knockback = u.Knockback,
			Launch = u.Launch,
			Source = "TuskInfiniteRotationUlt",
		}, u.BlastRadius, u.BlastDamage, "TuskInfiniteRotationUlt")
		S.finishUltimate(player, state) 
	end)
end

function Act4.Cleanup(S, player, state)
	if state.Charging then
		S.endCharge(player, state)
	end
	if state.Character then
		state.Character:SetAttribute("Armored", nil)
		state.Character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
	end
end

return Act4
end

__modules["TuskActRegistry"] = function()


local TuskActRegistry = {}

TuskActRegistry.Acts = {
	[1] = {
		Name = "TUSK ACT 1",
		Tagline = "The beginning of Spin",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(90, 230, 255), Secondary = Color3.fromRGB(40, 120, 255) },
		M1 = "NAIL COMBO",
		Abilities = { "NAIL SHOT", "NAIL BARRAGE", "SPINNING NAIL" },
		AbilityKinds = { "Press", "Press", "Hold" }, 
		Ultimate = "AWAKEN: INFINITE ROTATION",
		Next = 2, 
	},
	[2] = {
		Name = "TUSK ACT 2",
		Tagline = "The Golden Ratio",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(70, 200, 255), Secondary = Color3.fromRGB(30, 80, 220) },
		M1 = "GOLDEN COMBO",
		Abilities = { "GOLDEN RATIO NAIL", "UNDERGROUND PURSUIT", "GOLDEN SPIRAL" },
		AbilityKinds = { "Press", "Press", "Press" },
		Next = 3,
		Ultimate = "AWAKEN: INFINITE ROTATION",
	},
	[3] = {
		Name = "TUSK ACT 3",
		Tagline = "Master of spatial movement",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(60, 140, 255), Secondary = Color3.fromRGB(20, 40, 160) },
		M1 = "WORMHOLE STRIKES",
		Abilities = { "DIMENSIONAL STEP", "SPATIAL PURSUIT", "DIMENSIONAL BREAK" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "AWAKEN: INFINITE ROTATION",
		Next = 4,
	},
	[4] = {
		Name = "TUSK ACT 4",
		Tagline = "Infinite Rotation",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(255, 200, 70), Secondary = Color3.fromRGB(20, 40, 160) },
		M1 = "INFINITE BARRAGE",
		Abilities = { "GOLDEN SPIN NAIL", "INFINITE ROTATION", "GOLDEN PURSUIT" },
		AbilityKinds = { "Press", "Hold", "Press" },
		Ultimate = "INFINITE ROTATION",
		Next = nil, 
	},
	[5] = {
		Name = "GYRO ZEPPELI",
		Character = "Gyro",
		Tagline = "Steel Ball master",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 220, 95), Secondary = Color3.fromRGB(40, 120, 50) },
		M1 = "STEEL BALL COMBO",
		Abilities = { "STEEL BALL THROW", "SPIN TORNADO", "SPIN VIBRATION" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "BALL BREAKER",
		Next = nil,
		Module = "GyroZeppeli", 
		ClientModule = "Gyro", 
		CardTitle = "STAND  ·  BALL BREAKER",
	},
	[6] = {
		Name = "SCARY MONSTERS",
		Character = "Diego",
		Tagline = "Dinosaur Stand",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(80, 210, 220), Secondary = Color3.fromRGB(35, 60, 190) },
		M1 = "CLAW COMBO",
		Abilities = { "RAPTOR POUNCE", "DINO INFECTION", "SCARY MONSTERS" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "RAPTOR PACK",
		Next = nil,
		Module = "DiegoBrando", 
		ClientModule = "Diego", 
		CardTitle = "STAND  ·  SCARY MONSTERS",
		Buffs = {
			{ Slot = 3, Attribute = "DinoModeUntil", Text = "ACTIVE" },
			{ Slot = 2, Attribute = "ThrallUntil", Text = "COMMAND" },
		},
	},
	[7] = {
		Name = "WIRED",
		Character = "PorkPie",
		Tagline = "Hooks from the water",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(165, 215, 80), Secondary = Color3.fromRGB(95, 105, 125) },
		M1 = "HOOK COMBO",
		Abilities = { "WIRED HOOK", "BAIT PAN", "DOUBLE HOOK LIFT" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "WIRED WINCH",
		Next = nil,
		Module = "PorkPieHatKid", 
		ClientModule = "PorkPie", 
		CardTitle = "STAND  ·  WIRED",
		Buffs = {
			{ Slot = 2, Attribute = "BaitPanUntil", Text = "BAITED" },
		},
	},
	[8] = {
		Name = "IN A SILENT WAY",
		Character = "Sandman",
		Tagline = "Sounds made solid",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(245, 185, 80), Secondary = Color3.fromRGB(50, 140, 160) },
		M1 = "SOUND CUT COMBO",
		Abilities = { "SOUND SLASH", "SOUND TRAP", "SAND RUN" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "SILENT SYMPHONY",
		Next = nil,
		Module = "Sandman", 
		WalkSpeed = 1.25, 
		ClientModule = "SandmanVFX", 
		CardTitle = "STAND  ·  IN A SILENT WAY",
	},
	[9] = {
		Name = "OH! LONESOME ME",
		Character = "MountainTim",
		Tagline = "Split along the rope",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(214, 156, 84), Secondary = Color3.fromRGB(96, 62, 38) },
		M1 = "LASSO COMBO",
		Abilities = { "LASSO SNARE", "SPLIT DODGE", "SPLIT BARRAGE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "LONESOME ROUNDUP",
		Next = nil,
		Module = "MountainTim", 
		ClientModule = "MountainTimVFX", 
		CardTitle = "STAND  ·  OH! LONESOME ME",
	},
	[10] = {
		Name = "CREAM STARTER",
		Character = "HotPants",
		Tagline = "Flesh spray",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(242, 140, 172), Secondary = Color3.fromRGB(120, 60, 92) },
		M1 = "SPRAY COMBO",
		Abilities = { "FLESH SPRAY", "FLESH SEAL", "FLESH MEND" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "FLESH STORM",
		Next = nil,
		Module = "HotPants", 
		ClientModule = "HotPantsVFX", 
		CardTitle = "STAND  ·  CREAM STARTER",
		Buffs = {
			{ Slot = 3, Attribute = "FleshMendUntil", Text = "HEALING" },
		},
	},
	[11] = {
		Name = "CATCH THE RAINBOW",
		Character = "Blackmore",
		Tagline = "Raindrops frozen in the air",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(110, 180, 255), Secondary = Color3.fromRGB(40, 50, 90) },
		M1 = "RAINDROP COMBO",
		Abilities = { "RAINDROP BLADES", "RAINDROP STEP", "RAINDROP CAGE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "CATCH THE RAINBOW",
		Next = nil,
		Module = "Blackmore", 
		ClientModule = "BlackmoreVFX", 
		CardTitle = "STAND  ·  CATCH THE RAINBOW",
	},
	[12] = {
		Name = "CIVIL WAR",
		Character = "Axl",
		Tagline = "Guilt made real",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(214, 60, 70), Secondary = Color3.fromRGB(226, 196, 110) },
		M1 = "GUILT COMBO",
		Abilities = { "GUILT SPECTERS", "ABANDONED JUNK", "GUILT MEMBRANE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "CIVIL WAR",
		Next = nil,
		Module = "Axl", 
		ClientModule = "AxlVFX", 
		CardTitle = "STAND  ·  CIVIL WAR",
		Passive = "GUILT: your hits mark them; your moves feed on it",
	},
	[13] = {
		Name = "D4C",
		Character = "Valentine",
		Tagline = "Dirty Deeds Done Dirt Cheap",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 170, 255), Secondary = Color3.fromRGB(236, 120, 170) },
		M1 = "DIRTY DEEDS COMBO",
		Abilities = { "DIMENSION HOP", "PARALLEL VALENTINE", "MENGER SPONGE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "D4C LOVE TRAIN",
		Next = nil,
		Module = "Valentine", 
		ClientModule = "ValentineVFX", 
		CardTitle = "STAND  ·  D4C",
		Buffs = {
			{ Slot = 2, Attribute = "ParallelCloneUntil", Text = "PARALLEL" },
		},
	},
	[14] = {
		Name = "THE WORLD",
		Character = "DiegoAU",
		Tagline = "Diego from another world",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(236, 196, 70), Secondary = Color3.fromRGB(70, 170, 160) },
		M1 = "MUDA COMBO",
		Abilities = { "STAND GRAB", "STAND BARRAGE", "KNIFE THROW" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "THE WORLD: TIME STOP",
		Next = nil,
		Module = "DiegoAU", 
		ClientModule = "DiegoAUVFX", 
		CardTitle = "STAND  ·  THE WORLD",
		Buffs = {
			{ Slot = 2, Attribute = "WorldBarrageUntil", Text = "MUDA" },
		},
	},
	[15] = {
		Name = "SOFT & WET",
		Character = "Josuke",
		Tagline = "Plunder bubbles",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 190, 240), Secondary = Color3.fromRGB(240, 200, 90) },
		M1 = "SOFT & WET COMBO",
		Abilities = { "PLUNDER: FRICTION", "PLUNDER: SIGHT", "BUBBLE MINES" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "GO BEYOND",
		Next = nil,
		Module = "Josuke", 
		ClientModule = "JosukeVFX", 
		CardTitle = "STAND  ·  SOFT & WET",
	},
	[16] = {
		Name = "WONDER OF U",
		Character = "Tooru",
		Tagline = "The flow of calamity",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(150, 40, 50), Secondary = Color3.fromRGB(240, 196, 60) },
		M1 = "WONDER OF U COMBO",
		Abilities = { "CALAMITY: DEBRIS", "THE PURSUER'S CURSE", "WONDER OF U" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "THE FLOW OF CALAMITY",
		Next = nil,
		Module = "Tooru", 
		ClientModule = "TooruVFX", 
		CardTitle = "STAND  ·  WONDER OF U",
	},
	[17] = {
		Name = "NOVEMBER RAIN",
		Character = "Jodio",
		Tagline = "Crushing rain",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(90, 170, 240), Secondary = Color3.fromRGB(240, 120, 190) },
		M1 = "NOVEMBER RAIN COMBO",
		Abilities = { "HEAVY RAIN", "RAIN BULLETS", "RAIN JET" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "NOVEMBER RAIN: TORRENT",
		Next = nil,
		Module = "Jodio", 
		ClientModule = "JodioVFX", 
		CardTitle = "STAND  ·  NOVEMBER RAIN",
	},
	[18] = {
		Name = "JOHN ROD",
		Character = "JohnRod",
		Tagline = "Remote-control rod",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(220, 228, 240), Secondary = Color3.fromRGB(120, 200, 255) },
		M1 = "ROD STRIKES",
		Abilities = { "REMOTE CONTROL", "ROD LASH", "WIRE SNARE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "OUTLINE CAGE",
		Next = nil,
		Module = "JohnRod", 
		ClientModule = "JohnRodVFX", 
		CardTitle = "STAND  ·  JOHN ROD",
	},
	[19] = {
		Name = "MANDOM",
		Character = "Ringo",
		Tagline = "Six seconds back",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(214, 120, 160), Secondary = Color3.fromRGB(240, 200, 70) },
		M1 = "REVOLVER COMBO",
		Abilities = { "SIX SECONDS", "QUICK DRAW", "MANDOM COUNTER" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "THE PATH OF JUSTICE",
		Next = nil,
		Module = "Ringo", 
		ClientModule = "RingoVFX", 
		CardTitle = "STAND  ·  MANDOM",
	},
	[20] = {
		Name = "STAR PLATINUM",
		Character = "Jotaro",
		Tagline = "Ora ora ora",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(130, 110, 220), Secondary = Color3.fromRGB(240, 196, 70) },
		M1 = "ORA COMBO",
		Abilities = { "ORA RUSH", "STAR FINGER", "BEARING SHOT" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "STAR PLATINUM: THE WORLD",
		Next = nil,
		Module = "Jotaro", 
		ClientModule = "JotaroVFX", 
		CardTitle = "STAND  ·  STAR PLATINUM",
	},
	[21] = {
		Name = "THE WORLD",
		Character = "Dio",
		Tagline = "Muda muda muda",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(240, 196, 50), Secondary = Color3.fromRGB(60, 160, 110) },
		M1 = "MUDA COMBO",
		Abilities = { "VAMPIRE DRAIN", "SPACE RIPPER STINGY EYES", "KNIFE VOLLEY" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "ZA WARUDO: ROAD ROLLER",
		Next = nil,
		Module = "Dio", 
		ClientModule = "DioVFX", 
		CardTitle = "STAND  ·  THE WORLD",
	},
	[22] = {
		Name = "HERMIT PURPLE",
		Character = "Joseph",
		Tagline = "Your next line is...",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(150, 80, 200), Secondary = Color3.fromRGB(255, 214, 80) },
		M1 = "HAMON COMBO",
		Abilities = { "HERMIT GRAB", "HAMON VINES", "NIGERUNDAYO!" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "HERMIT WEB OVERDRIVE",
		Next = nil,
		Module = "Joseph", 
		ClientModule = "JosephVFX", 
		CardTitle = "STAND  ·  HERMIT PURPLE",
	},
	[23] = {
		Name = "SILVER CHARIOT",
		Character = "Polnareff",
		Tagline = "Hora hora hora",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(196, 206, 222), Secondary = Color3.fromRGB(110, 170, 230) },
		M1 = "RAPIER COMBO",
		Abilities = { "HORA HORA RUSH", "ARMOR OFF", "RAPIER SHOT" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "AFTERIMAGE STORM",
		Next = nil,
		Module = "Polnareff", 
		ClientModule = "PolnareffVFX", 
		CardTitle = "STAND  ·  SILVER CHARIOT",
	},
	[24] = {
		Name = "SILVER CHARIOT REQUIEM",
		Character = "Polnareff",
		Tagline = "Requiem",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(150, 110, 220), Secondary = Color3.fromRGB(240, 200, 90) },
		M1 = "REQUIEM STRIKES",
		Abilities = { "SOUL SWAP", "REQUIEM'S SLEEP", "SHADOW STEP" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "SOUL REVERSAL",
		Next = nil,
		Module = "ChariotRequiem", 
		ClientModule = "ChariotRequiemVFX", 
		CardTitle = "STAND  ·  SILVER CHARIOT REQUIEM",
	},
	[25] = {
		Name = "CRAZY DIAMOND",
		Character = "Josuke4",
		Tagline = "Dorarara",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(236, 120, 190), Secondary = Color3.fromRGB(150, 220, 240) },
		M1 = "DORA COMBO",
		Abilities = { "DORARARA RUSH", "BREAK & RESTORE", "HOMING SHARD" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "WHAT DID YOU SAY ABOUT MY HAIR?!",
		Next = nil,
		Module = "Josuke4", 
		ClientModule = "Josuke4VFX", 
		CardTitle = "STAND  ·  CRAZY DIAMOND",
	},
	[26] = {
		Name = "KILLER QUEEN",
		Character = "Kira",
		Tagline = "Killer Queen has already touched it",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(214, 140, 210), Secondary = Color3.fromRGB(90, 50, 110) },
		M1 = "KILLER QUEEN COMBO",
		Abilities = { "FIRST BOMB", "SHEER HEART ATTACK", "STRAY CAT AIR BOMBS" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "TOTAL DETONATION",
		Next = nil,
		Module = "Kira", 
		ClientModule = "KiraVFX", 
		CardTitle = "STAND  ·  KILLER QUEEN",
	},
	[27] = {
		Name = "THE HAND",
		Character = "Okuyasu",
		Tagline = "Za Hando!",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(90, 130, 220), Secondary = Color3.fromRGB(236, 190, 70) },
		M1 = "HAND COMBO",
		Abilities = { "SPACE ERASE", "ERASE PULL", "ERASE DASH" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "ZA HANDO: GREAT ERASURE",
		Next = nil,
		Module = "Okuyasu", 
		ClientModule = "OkuyasuVFX", 
		CardTitle = "STAND  ·  THE HAND",
	},
	[28] = {
		Name = "HEAVEN'S DOOR",
		Character = "Rohan",
		Tagline = "I refuse",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(110, 190, 120), Secondary = Color3.fromRGB(240, 220, 170) },
		M1 = "PEN & PAGE COMBO",
		Abilities = { "HEAVEN'S DOOR", "WRITE: CAN'T ATTACK ME", "WRITE: FLY BACKWARDS" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "EVERYONE IS A BOOK",
		Next = nil,
		Module = "Rohan", 
		ClientModule = "RohanVFX", 
		CardTitle = "STAND  ·  HEAVEN'S DOOR",
	},
	[29] = {
		Name = "BALL BREAKER: SAINT'S EYES",
		Character = "Gyro",
		Tagline = "The eyes see everything",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 220, 95), Secondary = Color3.fromRGB(240, 196, 70) },
		M1 = "STEEL BALL COMBO",
		Abilities = { "SCAN SHOT", "SCAN", "EYE RICOCHET" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "SCAN: GOLDEN SPIN",
		Next = nil,
		Module = "GyroEyes", 
		ClientModule = "GyroEyesVFX", 
		CardTitle = "STAND  ·  BALL BREAKER (SAINT'S EYES)",
	},
	[30] = {
		Name = "GOLD EXPERIENCE",
		Character = "Giorno",
		Tagline = "Muda muda muda",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(240, 196, 70), Secondary = Color3.fromRGB(170, 90, 200) },
		M1 = "MUDA COMBO",
		Abilities = { "MUDA MUDA RUSH", "LIFE GIVER: TREE", "SENSE OVERLOAD" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "LIFE BURST",
		Next = nil,
		Module = "Giorno", 
		ClientModule = "GiornoVFX", 
		CardTitle = "STAND  ·  GOLD EXPERIENCE",
	},
	[31] = {
		Name = "GOLD EXPERIENCE REQUIEM",
		Character = "Giorno",
		Tagline = "What you are seeing is certainly the truth",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(250, 214, 90), Secondary = Color3.fromRGB(150, 80, 220) },
		M1 = "REQUIEM MUDA COMBO",
		Abilities = { "MUDA RUSH: REQUIEM", "RETURN TO ZERO", "ZERO PUNCH" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "INFINITE DEATH",
		Next = nil,
		Module = "GoldExperienceRequiem", 
		ClientModule = "GERVFX", 
		CardTitle = "STAND  ·  GOLD EXPERIENCE REQUIEM",
	},
	[32] = {
		Name = "KING CRIMSON",
		Character = "Diavolo",
		Tagline = "Only the result remains",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(210, 50, 80), Secondary = Color3.fromRGB(230, 230, 240) },
		M1 = "KING CRIMSON COMBO",
		Abilities = { "EPITAPH", "TIME ERASE", "HEART PUNCH" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "ONLY THE RESULT REMAINS",
		Next = nil,
		Module = "Diavolo", 
		ClientModule = "DiavoloVFX", 
		CardTitle = "STAND  ·  KING CRIMSON",
	},
	[33] = {
		Name = "D4C -LOVE TRAIN-",
		Character = "Valentine",
		Tagline = "All misfortune goes elsewhere",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(255, 236, 170), Secondary = Color3.fromRGB(236, 120, 170) },
		M1 = "LOVE TRAIN COMBO",
		Abilities = { "LIGHT RAIL", "MISFORTUNE TRANSFER", "DIMENSION HOP: LOVE TRAIN" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "LOVE TRAIN: THE CHOSEN ONE",
		Next = nil,
		Module = "LoveTrain", 
		ClientModule = "LoveTrainVFX", 
		CardTitle = "STAND  ·  D4C -LOVE TRAIN-",
	},
	[34] = {
		Name = "STONE FREE",
		Character = "Jolyne",
		Tagline = "Free from the stone ocean",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(110, 190, 240), Secondary = Color3.fromRGB(110, 200, 110) },
		M1 = "STONE FREE COMBO",
		Abilities = { "STRING LASSO", "STRING WEB", "UNRAVEL" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "ORA ORA STRING RUSH",
		Next = nil,
		Module = "Jolyne", 
		ClientModule = "JolyneVFX", 
		CardTitle = "STAND  ·  STONE FREE",
	},
	[35] = {
		Name = "WEATHER REPORT",
		Character = "WeatherReport",
		Tagline = "Heavy weather is coming",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(170, 200, 235), Secondary = Color3.fromRGB(240, 240, 250) },
		M1 = "WEATHER REPORT COMBO",
		Abilities = { "LIGHTNING", "CLOUD SUIT", "CYCLONE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "HEAVY WEATHER",
		Next = nil,
		Module = "WeatherReport", 
		ClientModule = "WeatherReportVFX", 
		CardTitle = "STAND  ·  WEATHER REPORT",
	},
	[36] = {
		Name = "WHITESNAKE",
		Character = "Pucci",
		Tagline = "Your Stand and your memories are mine",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(176, 172, 200), Secondary = Color3.fromRGB(220, 170, 70) },
		M1 = "WHITESNAKE COMBO",
		Abilities = { "STAND DISC", "MELTING FOG", "COMMAND DISC" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "DISC EXTRACTION",
		Next = nil,
		Module = "Pucci", 
		ClientModule = "PucciVFX", 
		CardTitle = "STAND  ·  WHITESNAKE",
	},
	[37] = {
		Name = "C-MOON",
		Character = "Pucci",
		Tagline = "I am the centre of gravity",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 200, 90), Secondary = Color3.fromRGB(220, 220, 236) },
		M1 = "C-MOON COMBO",
		Abilities = { "GRAVITY FLIP", "SURFACE INVERSION", "CENTER OF GRAVITY" },
		AbilityKinds = { "Press", "Press", "Press" },
		Special = "REMOTE CONTROL (R)",
		Ultimate = "NEW MOON",
		Next = nil,
		Module = "CMoon", 
		ClientModule = "CMoonVFX", 
		CardTitle = "STAND  ·  C-MOON",
	},
	[38] = {
		Name = "MADE IN HEAVEN",
		Character = "Pucci",
		Tagline = "Time accelerates toward the new universe",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(240, 236, 226), Secondary = Color3.fromRGB(80, 200, 220) },
		M1 = "MADE IN HEAVEN COMBO",
		Abilities = { "SPEED BLITZ", "ACCELERATED KNIVES", "TIME ACCELERATION" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "UNIVERSE RESET",
		Next = nil,
		Module = "MadeInHeaven", 
		ClientModule = "MadeInHeavenVFX", 
		CardTitle = "STAND  ·  MADE IN HEAVEN",
	},
	[39] = {
		Name = "THE WORLD OVER HEAVEN",
		Character = "Dio",
		Tagline = "I will overwrite reality itself",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(244, 240, 228), Secondary = Color3.fromRGB(255, 206, 80) },
		M1 = "OVER HEAVEN COMBO",
		Abilities = { "OVERWRITE PUNCH", "HEAVENLY LIGHTNING", "REALITY OVERWRITE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "OVER HEAVEN",
		Next = nil,
		Module = "OverHeaven", 
		ClientModule = "OverHeavenVFX", 
		CardTitle = "STAND  ·  THE WORLD OVER HEAVEN",
	},
	[40] = {
		Name = "KILLER QUEEN: BITES THE DUST",
		Character = "Kira",
		Tagline = "Another one bites the dust",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(224, 120, 200), Secondary = Color3.fromRGB(120, 60, 170) },
		M1 = "KILLER QUEEN COMBO",
		Abilities = { "FIRST BOMB", "BITES THE DUST", "STRAY CAT AIR BOMBS" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "ANOTHER ONE BITES THE DUST",
		Next = nil,
		Module = "BitesTheDust", 
		ClientModule = "BitesTheDustVFX", 
		CardTitle = "STAND  ·  BITES THE DUST",
	},
	[41] = {
		Name = "LIGHT MODE",
		Character = "Kars",
		Tagline = "The one who stands at the top",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(120, 200, 230), Secondary = Color3.fromRGB(230, 220, 190) },
		M1 = "LIGHT MODE COMBO",
		Abilities = { "BRILLIANT BLADE", "FLESH ABSORPTION", "PILLAR MAN'S AMBUSH" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "SHINING BLADE STORM",
		Next = nil,
		Module = "Kars", 
		ClientModule = "KarsVFX", 
		CardTitle = "PILLAR MAN  ·  KARS",
	},
	[42] = {
		Name = "ULTIMATE LIFEFORM",
		Character = "Kars",
		Tagline = "I have become the ultimate being",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(240, 70, 70), Secondary = Color3.fromRGB(250, 210, 90) },
		M1 = "ULTIMATE COMBO",
		Abilities = { "HAMON OF THE ULTIMATE", "FEATHER BLADES", "FLESH SPIKES" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "RED STONE BEAM",
		Next = nil,
		Module = "UltimateKars", 
		ClientModule = "UltimateKarsVFX", 
		CardTitle = "ULTIMATE LIFEFORM  ·  KARS",
	},
	[43] = {
		Name = "HAMON",
		Character = "YoungJoseph",
		Tagline = "Your next line is...!",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(255, 196, 70), Secondary = Color3.fromRGB(60, 60, 70) },
		M1 = "HAMON COMBO",
		Abilities = { "CLACKER VOLLEY", "YOUR NEXT LINE IS...!", "NIGERUNDAYO!" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "I'M CRASHING THIS PLANE!",
		Next = nil,
		Module = "YoungJoseph", 
		ClientModule = "YoungJosephVFX", 
		CardTitle = "HAMON  ·  JOSEPH JOESTAR (PART 2)",
	},
	[44] = {
		Name = "BUBBLE HAMON",
		Character = "Caesar",
		Tagline = "Shabon Launcher!",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(150, 220, 240), Secondary = Color3.fromRGB(240, 130, 180) },
		M1 = "HAMON COMBO",
		Abilities = { "BUBBLE LAUNCHER", "BUBBLE CUTTER", "BUBBLE BARRIER" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "BUBBLE LENS",
		Next = nil,
		Module = "Caesar", 
		ClientModule = "CaesarVFX", 
		CardTitle = "BUBBLE HAMON  ·  CAESAR ZEPPELI",
	},
	[45] = {
		Name = "PAISLEY PARK",
		Character = "Yasuho",
		Tagline = "This way!",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(80, 210, 200), Secondary = Color3.fromRGB(240, 200, 90) },
		M1 = "PAISLEY COMBO",
		Abilities = { "GUIDANCE", "SIGNAL JAM", "SAFE ROUTE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "PAISLEY PARK NAVIGATION",
		Next = nil,
		Module = "PaisleyPark", 
		ClientModule = "PaisleyParkVFX", 
		CardTitle = "PAISLEY PARK  ·  YASUHO HIROSE",
	},
	[46] = {
		Name = "BORN THIS WAY",
		Character = "Ojiro",
		Tagline = "Whoever opens it is mine",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(220, 60, 60), Secondary = Color3.fromRGB(230, 230, 236) },
		M1 = "WIND SLASH COMBO",
		Abilities = { "RIDE BY", "OPEN TRAP", "GALE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "BORN THIS WAY RAMPAGE",
		Next = nil,
		Module = "BornThisWay", 
		ClientModule = "BornThisWayVFX", 
		CardTitle = "BORN THIS WAY  ·  OJIRO SASAME",
	},
	[47] = {
		Name = "SMOOTH OPERATORS",
		Character = "Dragona",
		Tagline = "Let's just move this over here",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(234, 192, 72), Secondary = Color3.fromRGB(130, 130, 138) },
		M1 = "SWARM JABS",
		Abilities = { "SHIFT", "RELOCATE", "SMOOTH SLIDE" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "OPERATORS SWARM",
		Next = nil,
		Module = "SmoothOperators", 
		ClientModule = "SmoothOperatorsVFX", 
		CardTitle = "SMOOTH OPERATORS  ·  DRAGONA JOESTAR",
	},
	[48] = {
		Name = "THE HUSTLE",
		Character = "Paco",
		Tagline = "Pump it up",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(214, 120, 50), Secondary = Color3.fromRGB(170, 178, 190) },
		M1 = "HUSTLE PUNCHES",
		Abilities = { "SHRINK DOWN", "PUMP UP", "HUSTLE RUSH" },
		AbilityKinds = { "Press", "Press", "Press" },
		Ultimate = "THE HUSTLE",
		Next = nil,
		Module = "TheHustle", 
		ClientModule = "TheHustleVFX", 
		CardTitle = "THE HUSTLE  ·  PACO LABURANTES",
	},
}

function TuskActRegistry.characterOf(act)
	local info = TuskActRegistry.Acts[act]
	return info and info.Character or "Johnny"
end

TuskActRegistry.StartAct = { Johnny = 1, Gyro = 5, Diego = 6, PorkPie = 7, Sandman = 8, MountainTim = 9, HotPants = 10, Blackmore = 11, Axl = 12, Valentine = 13, DiegoAU = 14, Josuke = 15, Tooru = 16, Jodio = 17, JohnRod = 18, Ringo = 19, Jotaro = 20, Dio = 21, Joseph = 22, Polnareff = 23, Josuke4 = 25, Kira = 26, Okuyasu = 27, Rohan = 28, Giorno = 30, Diavolo = 32, Jolyne = 34, WeatherReport = 35, Pucci = 36, Kars = 41, YoungJoseph = 43, Caesar = 44, Yasuho = 45, Ojiro = 46, Dragona = 47, Paco = 48 }

function TuskActRegistry.get(act)
	return TuskActRegistry.Acts[act]
end

function TuskActRegistry.isImplemented(act)
	local info = TuskActRegistry.Acts[act]
	return info ~= nil and info.Implemented == true
end

return TuskActRegistry
end

__modules["TuskAwakening"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local TuskAwakening = {}

local function pick(list, act)
	if type(list) ~= "table" then
		return list
	end
	return list[math.clamp(act, 1, #list)]
end

function TuskAwakening.use(S, player, state, aim)
	local cfg = TuskConfig.Awakening
	local act = state.Act or 1
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, _, root = S.Adapter.getAlive(player)
	local direction = S.aim(aim, root)
	local life = state.Life
	local windup = pick(cfg.Windup, act)
	S.lock(state, windup + 0.6)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = 4, Phase = "Start", Windup = windup, Direction = direction, Awakening = act })
	task.delay(windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not S.Adapter.getAlive(player) then
			return
		end
		local _, _, r = S.Adapter.getAlive(player)
		S.fx("Ultimate", { Character = character, Act = 4, Phase = "Release", Position = r.Position, Direction = direction, Awakening = act })
		local directHit = {}
		local blastRadius, blastDamage = pick(cfg.BlastRadius, act), pick(cfg.BlastDamage, act)
		Moves.nail(S, player, state, {
			Origin = S.origin(character, r, CFrame.new(0, 2, -4)),
			Direction = direction,
			Speed = cfg.Speed,
			Radius = pick(cfg.ProjectileRadius, act),
			Range = cfg.Range,
			Style = "InfiniteUlt",
			Charge = 1,
			Damage = pick(cfg.Damage, act),
			Stun = cfg.Stun,
			Knockback = cfg.Knockback,
			Launch = cfg.Launch,
			Source = "TuskAwakening",
			OnEnd = function(position, _, hitCharacter)
				if hitCharacter then
					directHit[hitCharacter] = true
				end
				Moves.aoe(S, player, position, blastRadius, { Damage = blastDamage, Stun = 0.4, Knockback = 30, Launch = 12, Source = "TuskAwakening" }, 6, directHit)
			end,
		})
		S.finishUltimate(player, state)
	end)
end

return TuskAwakening
end

__modules["TuskHitbox"] = function()


local TuskHitbox = {}

local function characterFromPart(part)
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return nil
end
TuskHitbox.characterFromPart = characterFromPart

local function collect(parts, attacker, origin, max)
	local seen, list = {}, {}
	for _, part in ipairs(parts) do
		local character = characterFromPart(part)
		if character and character ~= attacker and not seen[character] then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local root = character:FindFirstChild("HumanoidRootPart")
			if humanoid and root and humanoid.Health > 0 then
				seen[character] = true
				table.insert(list, { Character = character, Distance = (root.Position - origin).Magnitude })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.Distance < b.Distance
	end)
	local out = {}
	for i = 1, math.min(#list, max or #list) do
		out[i] = list[i].Character
	end
	return out
end

local function overlapParams(attacker)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = attacker and { attacker } or {}
	return params
end

function TuskHitbox.inBox(attacker, cframe, size, max)
	local parts = workspace:GetPartBoundsInBox(cframe, size, overlapParams(attacker))
	return collect(parts, attacker, cframe.Position, max)
end

function TuskHitbox.inRadius(attacker, position, radius, max)
	local parts = workspace:GetPartBoundsInRadius(position, radius, overlapParams(attacker))
	return collect(parts, attacker, position, max)
end

function TuskHitbox.lineOfSight(fromPos, toPos, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore or {}
	params.IgnoreWater = true
	local offset = toPos - fromPos
	local result = workspace:Raycast(fromPos, offset, params)
	if not result then
		return true
	end
	return characterFromPart(result.Instance) ~= nil
end

return TuskHitbox
end

__modules["TuskMoves"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local TuskMoves = {}
TuskMoves.HAND = CFrame.new(0.9, 0.55, -1.5)

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return f.Magnitude > 1e-3 and f.Unit or Vector3.new(0, 0, -1)
end
TuskMoves.flat = flat

function TuskMoves.findTarget(S, character, root, range, coneDegrees, direction)
	local look = flat(direction or root.CFrame.LookVector)
	local cosLimit = math.cos(math.rad((coneDegrees or 360) / 2))
	local best, bestDistance
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, range)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.Adapter.canBeHit(nil, target) then
			local offset = tr.Position - root.Position
			local f = Vector3.new(offset.X, 0, offset.Z)
			if f.Magnitude < 0.5 or f.Unit:Dot(look) >= cosLimit then
				if S.Hitbox.lineOfSight(root.Position, tr.Position, { character, target }) then
					if not bestDistance or offset.Magnitude < bestDistance then
						best, bestDistance = target, offset.Magnitude
					end
				end
			end
		end
	end
	return best
end

function TuskMoves.aoe(S, player, center, radius, info, maxTargets, exclude)
	local character = player.Character
	local count = 0
	for _, target in ipairs(S.Hitbox.inRadius(character, center, radius, maxTargets or 8)) do
		if not (exclude and exclude[target]) then
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.Hitbox.lineOfSight(center, tr.Position, { character, target }) then
				local hitInfo = table.clone(info)
				hitInfo.Direction = info.Direction or (tr.Position - center)
				hitInfo.Position = tr.Position
				if S.hit(player, target, hitInfo) then
					count = count + 1
				end
			end
		end
	end
	return count
end

function TuskMoves.boxHit(S, player, cframe, size, info, maxTargets)
	local character, _, root = alive(S, player)
	local count, hitSet = 0, {}
	if not character then
		return 0, hitSet
	end
	for _, target in ipairs(S.Hitbox.inBox(character, cframe, size, maxTargets or 3)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and S.Hitbox.lineOfSight(root.Position, tr.Position, { character, target }) then
			local hitInfo = table.clone(info)
			hitInfo.Direction = info.Direction or (tr.Position - root.Position)
			hitInfo.Position = tr.Position
			if S.hit(player, target, hitInfo) then
				count = count + 1
				hitSet[target] = true
			end
		end
	end
	return count, hitSet
end

function TuskMoves.safeStep(character, root, direction, distance)
	local dir = flat(direction)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, workspace:FindFirstChild("SpinClientFX") }
	local wall = workspace:Raycast(root.Position, dir * distance, params)
	local travel = wall and (wall.Distance - 2.5) or distance
	if travel < 3 then
		return nil
	end
	local groundHere = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params)
	local height = groundHere and (root.Position.Y - groundHere.Position.Y) or 3
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { character }
	local d = travel
	while d >= 3 do
		local probe = root.Position + dir * d
		local ground = workspace:Raycast(probe + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), params)
		if ground then
			local stand = Vector3.new(probe.X, ground.Position.Y + height, probe.Z)
			local blocked = false
			for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(stand), Vector3.new(2, 4.5, 2), overlap)) do
				if part.CanCollide then
					blocked = true
					break
				end
			end
			if not blocked then
				return stand
			end
		end
		d = d - 2
	end
	return nil
end

function TuskMoves.groundBelow(position, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore or {}
	local hit = workspace:Raycast(position + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), params)
	return hit and hit.Position or position
end


function TuskMoves.nail(S, player, state, spec)
	return S.fireNail(player, state, {
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius or 0.7,
		Range = spec.Range,
		Style = spec.Style,
		Charge = spec.Charge,
		OnHit = function(target, position)
			S.hit(player, target, {
				Damage = spec.Damage,
				Stun = spec.Stun,
				Knockback = spec.Knockback,
				Launch = spec.Launch,
				Direction = spec.Direction,
				Position = position,
				Source = spec.Source or "TuskNail",
			})
		end,
		OnEnd = spec.OnEnd,
	})
end


function TuskMoves.m1(S, player, state, aim, m1cfg, act)
	if S.isBusy(state) or state.Charging then
		return
	end
	local now = os.clock()
	if now - state.LastM1 > m1cfg.ResetAfter then
		state.Combo = 0
	end
	local index = state.Combo + 1
	state.Combo = index >= 4 and 0 or index
	state.LastM1 = now
	local hit = m1cfg.Hits[index]
	local repeatTime = (hit.Repeat or 1) > 1 and (hit.Repeat - 1) * (hit.RepeatInterval or 0.08) or 0
	S.lock(state, (index == 4 and m1cfg.EndLag or m1cfg.Interval) + repeatTime)
	state.M1LockUntil = state.LockUntil 

	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("M1", { Character = character, Act = act, Index = index, Portal = hit.Portal == true, Repeat = hit.Repeat })

	local function strike(isLast)
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		if hit.Projectile then
			TuskMoves.nail(S, player, state, {
				Origin = S.origin(char, r, TuskMoves.HAND),
				Direction = direction,
				Speed = hit.Projectile.Speed,
				Radius = hit.Projectile.Radius,
				Range = hit.Projectile.Range,
				Style = "M1",
				Damage = hit.Damage,
				Stun = hit.Stun,
				Knockback = hit.Knockback,
				Source = "TuskM1",
			})
			return
		end
		local boxCF = r.CFrame * CFrame.new(0, 0, -m1cfg.HitboxForward)
		local info = { Damage = hit.Damage, Stun = hit.Stun, Knockback = hit.Knockback, Launch = hit.Launch, Source = "TuskM1" }
		local landed
		if hit.AoeRadius and isLast then
			landed = TuskMoves.aoe(S, player, boxCF.Position, hit.AoeRadius, info, 5) > 0
		else
			landed = TuskMoves.boxHit(S, player, boxCF, m1cfg.HitboxSize, info, m1cfg.MaxTargets) > 0
		end
		if index == 4 and isLast then
			S.fx("M1Finisher", { Character = char, Act = act, Position = boxCF.Position, Radius = hit.ShockwaveRadius or 7, Hit = landed })
		end
	end

	local count = hit.Repeat or 1
	for i = 1, count do
		task.delay(m1cfg.Windup + (i - 1) * (hit.RepeatInterval or 0.08), function()
			strike(i == count)
		end)
	end
end

function TuskMoves.ring(center, count, radius, yaw, heightA, heightB)
	local points = {}
	for i = 1, count do
		local angle = (yaw or 0) + (i - 1) / count * math.pi * 2
		local h = (i % 2 == 0) and (heightB or 6) or (heightA or 4)
		table.insert(points, center + Vector3.new(math.cos(angle) * radius, h, math.sin(angle) * radius))
	end
	return points
end

TuskMoves.Config = TuskConfig
return TuskMoves
end

__modules["TuskService"] = function()


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")
local Cooldowns = __require("CooldownService")
local Projectiles = __require("ProjectileService")
local Hitbox = __require("TuskHitbox")
local BattleAwakening = __require("BattleAwakening")

local Request = Net.get("TuskRequest")
local FX = Net.get("TuskFX")

local TuskService = {}
TuskService.Hitbox = Hitbox
TuskService.Adapter = Adapter
TuskService.Projectiles = Projectiles

local states = {} 
TuskService.States = states 
local rate = {}
local actModules = {}
local Defense 
local BGCombat 
local Sneak 

local RATE_LIMIT = 24 

function TuskService.getState(player)
	return states[player]
end

function TuskService.fx(name, data)
	FX:FireAllClients(name, data)
end

function TuskService.tell(player, kind, data)
	if typeof(player) ~= "Instance" then
		return 
	end
	data = data or {}
	data.Kind = kind
	FX:FireClient(player, "TuskState", data)
end

function TuskService.isBusy(state)
	return os.clock() < state.LockUntil
end

function TuskService.lock(state, seconds)
	state.LockUntil = math.max(state.LockUntil, os.clock() + seconds)
end

local function cooldownKey(state, name)
	return "Tusk" .. state.Act .. "_" .. name
end

function TuskService.cooldownReady(player, state, name, slot)
	local remaining = Cooldowns.remaining(player, cooldownKey(state, name))
	if remaining > 0 then
		TuskService.tell(player, "Denied", { Reason = "Cooldown", Slot = slot, Remaining = remaining })
		return false
	end
	return true
end

function TuskService.startCooldown(player, state, name, seconds, slot)
	local character = player.Character
	seconds = seconds * (character and character:GetAttribute("CorpseCooldown") or 1)
	if character and (character:GetAttribute("SpinBoostUntil") or 0) > workspace:GetServerTimeNow() then
		seconds = seconds * (character:GetAttribute("SpinBoostCooldown") or 1)
	end
	if character and character:GetAttribute("Awakened") then
		seconds = seconds * (character:GetAttribute("AwakenCooldown") or 1)
	end
	Cooldowns.start(player, cooldownKey(state, name), seconds)
	TuskService.tell(player, "Cooldown", { Slot = slot, Duration = seconds })
end

function TuskService.stillValid(player, state, life, allowStunned)
	if states[player] ~= state or state.Life ~= life then
		return false
	end
	if allowStunned then
		return Adapter.getAlive(player) ~= nil
	end
	return Adapter.canAct(player)
end

function TuskService.aim(aim, root)
	local fallback = root.CFrame.LookVector
	if typeof(aim) ~= "Vector3" or aim ~= aim or aim.Magnitude < 1e-3 or aim.Magnitude > 1e4 then
		return fallback
	end
	if aim.X ~= aim.X or aim.Y ~= aim.Y or aim.Z ~= aim.Z then
		return fallback
	end
	local unit = aim.Unit
	local y = math.clamp(unit.Y, -0.8, 0.8)
	local flat = Vector3.new(unit.X, 0, unit.Z)
	if flat.Magnitude < 1e-3 then
		flat = Vector3.new(fallback.X, 0, fallback.Z)
	end
	flat = flat.Unit * math.sqrt(1 - y * y)
	return Vector3.new(flat.X, y, flat.Z).Unit
end

function TuskService.origin(character, root, offset)
	local desired = (root.CFrame * offset).Position
	if Hitbox.lineOfSight(root.Position, desired, { character }) then
		return desired
	end
	return root.Position
end

function TuskService.addUlt(player, amount)
	local max = TuskConfig.Ultimate.MaxMeter
	if typeof(player) == "Instance" and (player:GetAttribute("TuskUltNoGainUntil") or 0) > workspace:GetServerTimeNow() then
		return
	end
	local state = states[player]
	local byAct = TuskConfig.Ultimate.GainByAct
	if state and state.Act and byAct and byAct[state.Act] then
		amount = amount * byAct[state.Act]
	end
	local character = player.Character
	amount = amount * (character and character:GetAttribute("CorpseUltGain") or 1)
	if character and (character:GetAttribute("ArrowBlessUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("ArrowUltGain") or 1)
	end
	if character and (character:GetAttribute("PalmAwakenUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("PalmUltGain") or 1)
	end
	if character and (character:GetAttribute("ShopUltUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("ShopUltGain") or 1)
	end
	local current = player:GetAttribute("TuskUlt") or 0
	player:SetAttribute("TuskUlt", math.clamp(current + amount, 0, max))
end

function TuskService.spendUlt(player)
	if BattleAwakening.takeFinisher(TuskService, player, states[player]) then
		return true
	end
	local max = TuskConfig.Ultimate.MaxMeter
	if (player:GetAttribute("TuskUlt") or 0) < max then
		TuskService.tell(player, "Denied", { Reason = "UltNotReady" })
		return false
	end
	local state = states[player]
	local wait = TuskConfig.Ultimate.MinSecondsPerAct or 0
	if state and state.ActSince and os.clock() - state.ActSince < wait then
		TuskService.tell(player, "Denied", { Reason = "TooSoon", Remaining = wait - (os.clock() - state.ActSince) })
		return false
	end
	player:SetAttribute("TuskUlt", 0)
	player:SetAttribute("TuskUltNoGainUntil", workspace:GetServerTimeNow() + (TuskConfig.Ultimate.NoGainAfterUse or 10))
	return true
end

function TuskService.hit(player, targetCharacter, info)
	local ok, damage = Adapter.dealHit(player, targetCharacter, info)
	if ok then
		TuskService.addUlt(player, (damage or 0) * TuskConfig.Ultimate.GainPerDamage)
	end
	return ok
end

function TuskService.fireNail(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "TuskNail",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = {
			Act = state.Act,
			Style = spec.Style or "Shot",
			Charge = spec.Charge or 0,
			Awakened = state.Awakened == true,
			Stage = spec.Stage,
		},
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireBall(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "GyroBall",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Throw", Scale = spec.Scale, Bounce = spec.Bounce },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireHook(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "WiredHook",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Hook" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireWord(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "SoundWord",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Text = spec.Text or "ZBAAK!", Style = spec.Style or "Slash" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireLasso(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "TimLasso",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Lasso", Character = spec.Character },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireRain(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "RainDrop",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Drop" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireJunk(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "GuiltJunk",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Crate" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireKnife(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "WorldKnife",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Knife" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireDioKnife(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "DioKnife",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Knife" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireBubble(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "PlunderBubble",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Bubble" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.fireRain(player, state, spec)
	return Projectiles.fire(player, {
		Kind = "RainDrop",
		Origin = spec.Origin,
		Direction = spec.Direction,
		Speed = spec.Speed,
		Radius = spec.Radius,
		Range = spec.Range,
		Visual = { Style = spec.Style or "Heavy" },
		OnHit = spec.OnHit,
		OnEnd = spec.OnEnd,
	})
end

function TuskService.isSilenced(character)
	return character ~= nil and (character:GetAttribute("SilencedUntil") or 0) > workspace:GetServerTimeNow()
end

function TuskService.applyCharacterSpeed(state)
	local character = state and state.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local info = state.Act and Registry.get(state.Act)
	local mult = info and info.WalkSpeed or 1
	Adapter.setMoveModifier(humanoid, "CharacterSpeed", mult ~= 1 and mult or nil)
end

function TuskService.beginCharge(player, state, move, slot, multiplier)
	local character, humanoid = Adapter.getAlive(player)
	state.Charging = { Move = move, Slot = slot, Start = os.clock(), Token = {} }
	Adapter.setMoveModifier(humanoid, "TuskCharge", multiplier or 1)
	character:SetAttribute("TuskCharge", workspace:GetServerTimeNow())
	character:SetAttribute("TuskChargeMove", move)
	return state.Charging
end

function TuskService.endCharge(player, state)
	local charge = state.Charging
	state.Charging = nil
	local character = state.Character
	if character then
		character:SetAttribute("TuskCharge", nil)
		character:SetAttribute("TuskChargeMove", nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			Adapter.setMoveModifier(humanoid, "TuskCharge", nil)
		end
	end
	return charge
end

local function cleanupAct(player, state)
	state.Life = state.Life + 1
	BattleAwakening.stop(TuskService, player, state, "Reset")
	if Defense then
		Defense.release(player, state)
	end
	local module = state.Act and actModules[state.Act]
	if module and module.Cleanup then
		pcall(module.Cleanup, TuskService, player, state)
	end
	TuskService.endCharge(player, state)
	if Sneak then
		Sneak.exit(player, state, false)
	end
	if state.Character then
		state.Character:SetAttribute("Armored", nil)
		state.Character:SetAttribute("TuskAwakened", nil)
	end
	state.Awakened = false
	state.Combo = 0
	state.LockUntil = 0
end

local function isUnlocked(player, act)
	local p = TuskConfig.Progression
	if p.Mode == "Awaken" then
		return RunService:IsStudio() and p.StudioMenu == true
	end
	if p.Mode == "Unlock" then
		return p.IsUnlocked ~= nil and p.IsUnlocked(player, act) == true
	end
	return true
end

function TuskService.select(player, act, internal)
	if typeof(act) ~= "number" or act ~= math.floor(act) then
		return
	end
	local state = states[player]
	if not state then
		return
	end
	if act == 0 then
		cleanupAct(player, state)
		state.Act = nil
		if state.Character then
			state.Character:SetAttribute("TuskAct", nil)
		end
		TuskService.tell(player, "Equipped", { Act = 0 })
		return
	end
	if not Registry.isImplemented(act) or not actModules[act] then
		TuskService.tell(player, "Denied", { Reason = "NotAvailable" })
		return
	end
	if not internal and not isUnlocked(player, act) then
		TuskService.tell(player, "Denied", { Reason = "Locked" })
		return
	end
	if state.Act == act then
		return
	end
	if not internal and (os.clock() - state.LastSwitch < TuskConfig.Progression.SwitchCooldown or TuskService.isBusy(state)) then
		TuskService.tell(player, "Denied", { Reason = "SwitchCooldown" })
		return
	end
	cleanupAct(player, state)
	state.Act = act
	state.LastSwitch = os.clock()
	TuskService.markActStart(player, state)
	player:SetAttribute("TuskSelectedAct", act)
	if state.Character then
		state.Character:SetAttribute("TuskAct", act)
	end
	TuskService.applyCharacterSpeed(state)
	TuskService.tell(player, "Equipped", { Act = act })
end

function TuskService.markActStart(player, state)
	state.ActSince = os.clock()
	player:SetAttribute("TuskActSince", workspace:GetServerTimeNow())
end

function TuskService.evolve(player, state, toAct)
	if not Registry.isImplemented(toAct) or not actModules[toAct] then
		return
	end
	local from = state.Act
	cleanupAct(player, state)
	state.Act = toAct
	TuskService.markActStart(player, state)
	player:SetAttribute("TuskSelectedAct", toAct)
	if state.Character then
		state.Character:SetAttribute("TuskAct", toAct)
	end
	TuskService.applyCharacterSpeed(state)
	TuskService.fx("Evolve", { Character = state.Character, From = from, To = toAct })
	TuskService.tell(player, "Evolved", { Act = toAct })
end

function TuskService.finishUltimate(player, state)
	local info = Registry.get(state.Act)
	if TuskConfig.Progression.Mode == "Awaken" and info and info.Next then
		TuskService.evolve(player, state, info.Next)
	end
	if RunService:IsStudio() and TuskConfig.Ultimate.StudioRefill then
		player:SetAttribute("TuskUlt", TuskConfig.Ultimate.MaxMeter)
	end
end

local function rateLimited(player)
	local r = rate[player]
	local now = os.clock()
	if not r or now - r.Start >= 1 then
		rate[player] = { Start = now, Count = 1 }
		return false
	end
	r.Count = r.Count + 1
	return r.Count > RATE_LIMIT
end

local function onRequest(player, action, a, b, c)
	if rateLimited(player) or typeof(action) ~= "string" then
		return
	end
	if (action == "Select" or action == "Character") and typeof(player) == "Instance" and player:GetAttribute("RaidLocked") then
		TuskService.tell(player, "Denied", { Reason = "RaidLocked" })
		return
	end
	if action == "Select" then
		TuskService.select(player, a)
		return
	end
	if action == "Character" then
		local st = states[player]
		local start = typeof(a) == "string" and Registry.StartAct[a]
		if not st or not start then
			return
		end
		if st.Act and Registry.characterOf(st.Act) == a then
			return 
		end
		if TuskService.isBusy(st) or st.Charging or st.Burrowed then
			return
		end
		TuskService.select(player, start, true)
		return
	end
	if action == "ThrowItem" then
		local st = states[player]
		if st and TuskService.ThrowItem then
			TuskService.ThrowItem(player, st, a)
		end
		return
	end
	if action == "CorpseMove" then
		local st = states[player]
		if st and TuskService.CorpseMove then
			TuskService.CorpseMove(player, st, a)
		end
		return
	end
	if action == "RainFloat" then
		local st = states[player]
		local character = player.Character
		if not st or not character or st.Act ~= 11 then
			return
		end
		local raining = game:GetService("ReplicatedStorage"):GetAttribute("SpinRaining") == true
			or (character:GetAttribute("RainStormUntil") or 0) > workspace:GetServerTimeNow()
		if a == true and raining then
			local cfg = TuskConfig.Blackmore and TuskConfig.Blackmore.RainWalk
			local token = tostring({})
			character:SetAttribute("RainFloating", token)
			task.delay((cfg and cfg.FloatTime or 6) + 0.5, function()
				if character:GetAttribute("RainFloating") == token then
					character:SetAttribute("RainFloating", nil)
				end
			end)
		else
			character:SetAttribute("RainFloating", nil)
		end
		return
	end
	local state = states[player]
	if not state or not state.Act or not state.Character then
		return
	end
	local module = actModules[state.Act]

	local isJohnny = Registry.characterOf(state.Act) == "Johnny"
	if action == "Sneak" then
		Sneak.toggle(player, state, a == true)
		return
	end
	if state.Burrowed then
		return
	end
	if action == "Steer" then
		if module and module.Steer then
			module.Steer(TuskService, player, state, a)
		end
		return
	end
	if action == "Special" then
		if module and module.Special and Adapter.canAct(player) then
			if TuskService.isSilenced(state.Character) and not (state.Moon and state.Moon.Piloting) then
				TuskService.tell(player, "Denied", { Reason = "Silenced" })
				return
			end
			module.Special(TuskService, player, state, a)
		end
		return
	end
	if action == "Block" then
		Defense.block(player, state, a == true)
		return
	elseif action == "Dash" then
		Defense.dash(player, state, a)
		return
	elseif action == "Evasive" then
		if BGCombat then
			BGCombat.evasive(player, state)
		end
		return
	end
	if action == "M1" or action == "Ultimate" or (action == "Ability" and b ~= "Release") then
		Defense.release(player, state)
	end

	if action == "Ability" and b == "Release" then
		if typeof(a) == "number" and module.Ability then
			module.Ability(TuskService, player, state, a, "Release", c)
		end
		return
	end
	if not Adapter.canAct(player) then
		return
	end

	if action == "M1" then
		if state.Sneaking and isJohnny then
			Sneak.attack(player, state)
		elseif state.Sneaking then
			Sneak.ambush(player, state)
			module.M1(TuskService, player, state, a)
		elseif BGCombat then
			BGCombat.m1(player, state, b, function()
				module.M1(TuskService, player, state, a)
			end)
		else
			module.M1(TuskService, player, state, a)
		end
	elseif action == "Ability" then
		if typeof(a) ~= "number" or (a ~= 1 and a ~= 2 and a ~= 3) then
			return
		end
		if TuskService.isSilenced(state.Character) then
			TuskService.tell(player, "Denied", { Reason = "Silenced" })
			return
		end
		if state.Sneaking then
			Sneak.ambush(player, state)
		end
		module.Ability(TuskService, player, state, a, "Press", c)
	elseif action == "Ultimate" then
		if TuskService.isSilenced(state.Character) then
			TuskService.tell(player, "Denied", { Reason = "Silenced" })
			return
		end
		if state.Sneaking then
			Sneak.exit(player, state, true)
		end
		if BattleAwakening.onUltimate(TuskService, player, state, a, module) then
			return
		end
		module.Ultimate(TuskService, player, state, a)
	end
end

local function onCharacter(player, character)
	local state = states[player]
	if not state then
		return
	end
	cleanupAct(player, state)
	state.Character = character
	state.Burrowed = false
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or states[player] ~= state or state.Character ~= character then
		return
	end
	local progression = TuskConfig.Progression
	if state.Act and progression.Mode == "Awaken" and progression.ResetOnDeath then
		state.Act = Registry.StartAct[Registry.characterOf(state.Act)] or progression.DefaultAct
		TuskService.markActStart(player, state)
	end
	if state.Act then
		character:SetAttribute("TuskAct", state.Act)
	end
	TuskService.applyCharacterSpeed(state)
	humanoid.Died:Connect(function()
		if state.Character == character then
			cleanupAct(player, state)
		end
	end)
	character:GetAttributeChangedSignal(Adapter.Settings.StunAttribute):Connect(function()
		if not Adapter.isStunned(character) or state.Character ~= character then
			return
		end
		if Defense then
			Defense.release(player, state) 
		end
		if state.Charging then
			local module = state.Act and actModules[state.Act]
			if module and module.CancelCharge then
				module.CancelCharge(TuskService, player, state)
			else
				TuskService.endCharge(player, state)
			end
			TuskService.tell(player, "Interrupted", {})
		end
		if state.Sneaking then
			Sneak.exit(player, state, true)
		end
	end)
end

local function onPlayer(player)
	states[player] = {
		Act = nil,
		Character = nil,
		Life = 0,
		Combo = 0,
		LastM1 = 0,
		LockUntil = 0,
		LastSwitch = -math.huge,
		Charging = nil,
		Sneaking = false,
		Burrowed = false,
		Awakened = false,
	}
	player:SetAttribute("TuskUlt", (RunService:IsStudio() and TuskConfig.Ultimate.StudioStartFull) and TuskConfig.Ultimate.MaxMeter or 0)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	if TuskConfig.Progression.AutoEquip then
		task.defer(TuskService.select, player, TuskConfig.Progression.DefaultAct, true)
	end
end

function TuskService.hasAct(act)
	return actModules[act] ~= nil
end

function TuskService.actModule(act)
	return actModules[act]
end

function TuskService.addBot(bot, act)
	local state = {
		Act = nil,
		Character = bot.Character,
		Life = 0,
		Combo = 0,
		LastM1 = 0,
		LockUntil = 0,
		LastSwitch = -math.huge,
		Charging = nil,
		Sneaking = false,
		Burrowed = false,
		Awakened = false,
		IsBot = true,
	}
	states[bot] = state
	bot:SetAttribute("TuskUlt", 0)
	TuskService.select(bot, act, true)
	local humanoid = bot.Character and bot.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			if states[bot] == state then
				cleanupAct(bot, state)
			end
		end)
	end
	return state
end

function TuskService.removeBot(bot)
	local state = states[bot]
	if state then
		cleanupAct(bot, state)
		states[bot] = nil
	end
end

function TuskService.init()
	for act, info in pairs(Registry.Acts) do
		local name = info.Module or ("TuskAct" .. act)
		if Registry.isImplemented(act) and __hasModule(name) then
			local ok, result = pcall(__require, name)
			if ok then
				actModules[act] = result
			else
				warn("[Spin] Couldn't load " .. name .. " (character " .. tostring(info.Character) .. "): " .. tostring(result))
			end
		end
	end
	for act, module in pairs(actModules) do
		if module.Init then
			local ok, err = pcall(module.Init, TuskService)
			if not ok then
				warn("[TuskService] Init for act " .. tostring(act) .. " failed: " .. tostring(err))
			end
		end
	end
	Sneak = __require("TuskSneakService")
	Sneak.init(TuskService)
	Defense = __require("DefenseService")
	Defense.init(TuskService)
	TuskService.Defense = Defense
	BGCombat = __require("BGCombat")
	BGCombat.init(TuskService)
	local installed, seen = {}, {}
	for act in pairs(actModules) do
		local who = Registry.characterOf(act)
		if not seen[who] then
			seen[who] = true
			table.insert(installed, who)
		end
	end
	table.sort(installed)
	game:GetService("ReplicatedStorage"):SetAttribute("SpinInstalledCharacters", table.concat(installed, ","))
	print("[Spin] Characters installed: " .. table.concat(installed, ", "))

	Request.OnServerEvent:Connect(onRequest)
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local state = states[player]
		if state then
			cleanupAct(player, state)
		end
		states[player] = nil
		rate[player] = nil
	end)
end

return TuskService
end

__modules["TuskSneakService"] = function()


local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Adapter = __require("CombatAdapter")
local Cooldowns = __require("CooldownService")
local Hitbox = __require("TuskHitbox")

local TuskSneakService = {}
local S 

local cfg = TuskConfig.Sneak

function TuskSneakService.init(service)
	S = service
end

function TuskSneakService.exit(player, state, applyCooldown)
	if not state.Sneaking then
		return
	end
	state.Sneaking = false
	state.SneakToken = nil
	local character = state.Character
	if character then
		character:SetAttribute("TuskSneaking", nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			Adapter.setMoveModifier(humanoid, "TuskSneak", nil)
			if state.SneakDisplay then
				humanoid.DisplayDistanceType = state.SneakDisplay
				state.SneakDisplay = nil
			end
		end
	end
	if applyCooldown then
		Cooldowns.start(player, "TuskSneak", cfg.Cooldown)
		S.tell(player, "SneakCooldown", { Duration = cfg.Cooldown })
	end
end

function TuskSneakService.ambush(player, state)
	local character = state.Character
	TuskSneakService.exit(player, state, true)
	if character then
		character:SetAttribute("AmbushUntil", workspace:GetServerTimeNow() + (cfg.AmbushWindow or 1))
	end
end

function TuskSneakService.toggle(player, state, on)
	if not on then
		TuskSneakService.exit(player, state, true)
		return
	end
	if state.Sneaking or state.Charging or S.isBusy(state) or not Adapter.canAct(player) then
		return
	end
	local remaining = Cooldowns.remaining(player, "TuskSneak")
	if remaining > 0 then
		S.tell(player, "Denied", { Reason = "SneakCooldown", Remaining = remaining })
		return
	end
	local character, humanoid = Adapter.getAlive(player)
	state.Sneaking = true
	local token = {}
	state.SneakToken = token
	character:SetAttribute("TuskSneaking", true)
	Adapter.setMoveModifier(humanoid, "TuskSneak", cfg.WalkSpeedMultiplier)
	state.SneakDisplay = humanoid.DisplayDistanceType
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	task.delay(cfg.MaxDuration, function()
		if state.SneakToken == token then
			TuskSneakService.exit(player, state, true)
		end
	end)
end

local function findTarget(character, root, range, coneDegrees)
	range = range or cfg.Attack.Range
	coneDegrees = coneDegrees or cfg.Attack.ConeDegrees
	local best, bestDistance
	local cosLimit = math.cos(math.rad(coneDegrees / 2))
	for _, target in ipairs(Hitbox.inRadius(character, root.Position, range)) do
		local targetRoot = target:FindFirstChild("HumanoidRootPart")
		if targetRoot and Adapter.canBeHit(nil, target) then
			local offset = targetRoot.Position - root.Position
			local flat = Vector3.new(offset.X, 0, offset.Z)
			local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
			if flat.Magnitude > 0.1 and flat.Unit:Dot(look.Unit) >= cosLimit then
				if Hitbox.lineOfSight(root.Position, targetRoot.Position, { character, target }) then
					if not bestDistance or offset.Magnitude < bestDistance then
						best, bestDistance = target, offset.Magnitude
					end
				end
			end
		end
	end
	return best
end

TuskSneakService.findTarget = findTarget

local function emergePoint(attacker, target, distance)
	local targetRoot = target.HumanoidRootPart
	local d = distance or cfg.Attack.EmergeDistance
	local candidates = {
		targetRoot.CFrame * CFrame.new(0, 0, d),
		targetRoot.CFrame * CFrame.new(d, 0, 0),
		targetRoot.CFrame * CFrame.new(-d, 0, 0),
		targetRoot.CFrame * CFrame.new(0, 0, -d),
	}
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { attacker, target }
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { attacker, target }
	for _, cf in ipairs(candidates) do
		local pos = cf.Position
		if Hitbox.lineOfSight(targetRoot.Position, pos, { attacker, target }) then
			local ground = workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), rayParams)
			if ground then
				local standPos = ground.Position + Vector3.new(0, 3, 0)
				local blocking = workspace:GetPartBoundsInBox(CFrame.new(standPos), Vector3.new(2, 4.5, 2), overlap)
				local solid = false
				for _, part in ipairs(blocking) do
					if part.CanCollide then
						solid = true
						break
					end
				end
				if not solid then
					return standPos
				end
			end
		end
	end
	return nil
end

function TuskSneakService.attack(player, state)
	local a = cfg.Attack
	if S.isBusy(state) or state.Charging then
		return
	end
	local remaining = Cooldowns.remaining(player, "TuskSneakAttack")
	if remaining > 0 then
		S.tell(player, "Denied", { Reason = "SneakAttackCooldown", Remaining = remaining })
		return
	end
	local character, _, root = Adapter.getAlive(player)
	local target = findTarget(character, root)
	if not target then
		Cooldowns.start(player, "TuskSneakAttack", a.FailCooldown)
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end

	TuskSneakService.exit(player, state, true)
	Cooldowns.start(player, "TuskSneakAttack", a.Cooldown)
	S.tell(player, "SneakAttackCooldown", { Duration = a.Cooldown })
	TuskSneakService.burrowStrike(player, state, target, a, "TuskSneakAttack")
end


function TuskSneakService.burrowStrike(player, state, target, a, source)
	local character, _, root = Adapter.getAlive(player)
	if not character then
		return
	end
	a = setmetatable(table.clone(a), { __index = cfg.Attack })
	S.lock(state, a.BurrowTime + 0.45)

	local life = state.Life
	local startPos = root.Position
	local targetStart = target.HumanoidRootPart.Position
	state.Burrowed = true
	character:SetAttribute("TuskBurrowed", true)
	character:SetAttribute(Adapter.Settings.IFrameAttribute, true)
	root.Anchored = true

	S.fx("SneakAttack", { Phase = "Burrow", Character = character, Position = startPos - Vector3.new(0, 2.8, 0), Target = target, BurrowTime = a.BurrowTime })

	local function surface()
		state.Burrowed = false
		if character.Parent then
			character:SetAttribute("TuskBurrowed", nil)
			character:SetAttribute(Adapter.Settings.IFrameAttribute, nil)
			if root.Parent then
				root.Anchored = false
			end
		end
	end

	task.delay(a.BurrowTime - a.WarningTime, function()
		if state.Life ~= life or not target.Parent then
			return
		end
		local targetRoot = target:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			S.fx("SneakAttack", { Phase = "Warning", Character = character, Target = target, Position = targetRoot.Position - Vector3.new(0, 2.8, 0), Duration = a.WarningTime })
		end
	end)

	task.delay(a.BurrowTime, function()
		if state.Life ~= life or not Adapter.getAlive(player) then
			surface()
			return
		end
		local targetRoot = target.Parent and target:FindFirstChild("HumanoidRootPart")
		local valid = targetRoot
			and Adapter.canBeHit(player, target)
			and (targetRoot.Position - targetStart).Magnitude <= a.MaxTargetDrift
			and (targetRoot.Position - startPos).Magnitude <= a.Range * 1.4
		local pos = valid and emergePoint(character, target, a.EmergeDistance) or nil

		surface()
		if not pos then
			S.fx("SneakAttack", { Phase = "Emerge", Character = character, Position = startPos - Vector3.new(0, 2.8, 0), Hit = false })
			return
		end
		local facing = Vector3.new(targetRoot.Position.X, pos.Y, targetRoot.Position.Z)
		character:PivotTo(CFrame.lookAt(pos, facing))
		S.fx("SneakAttack", { Phase = "Emerge", Character = character, Position = pos - Vector3.new(0, 2.8, 0), Hit = true })

		local hitAny = false
		for _, victim in ipairs(Hitbox.inRadius(character, pos, a.HitRadius, 3)) do
			local victimRoot = victim:FindFirstChild("HumanoidRootPart")
			if victimRoot and Hitbox.lineOfSight(pos, victimRoot.Position, { character, victim }) then
				local hit = S.hit(player, victim, {
					Damage = a.Damage,
					Stun = a.Stun,
					Knockback = a.Knockback,
					Launch = a.Launch,
					Direction = victimRoot.Position - pos,
					Position = victimRoot.Position,
					Source = source or "TuskSneakAttack",
				})
				hitAny = hitAny or hit
			end
		end
		S.fx("SneakAttack", { Phase = "Shockwave", Character = character, Position = pos - Vector3.new(0, 2.8, 0), Hit = hitAny })
	end)
end

return TuskSneakService
end

__modules["VoidRescue"] = function()


local Players = game:GetService("Players")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local VoidRescue = {}
local cfg = TuskConfig.VoidRescue or {}
local safe = setmetatable({}, { __mode = "k" }) 

local function finite(v)
	return v == v and v > -1e6 and v < 1e6
end

local function broken(pos)
	if not (finite(pos.X) and finite(pos.Y) and finite(pos.Z)) then
		return true
	end
	local floor = workspace.FallenPartsDestroyHeight
	floor = (type(floor) == "number" and floor == floor) and floor or -500
	if pos.Y < math.max(floor + 60, cfg.LowestY or -150) then
		return true
	end
	return math.abs(pos.X) > (cfg.MaxDistance or 20000) or math.abs(pos.Z) > (cfg.MaxDistance or 20000) or pos.Y > (cfg.HighestY or 3000)
end
VoidRescue.broken = broken

local function clearPushes(root)
	for _, child in ipairs(root:GetChildren()) do
		if child:IsA("Attachment") and (child.Name == "SpinKnockback" or child.Name == "SpinDash" or child.Name == "CMoonGravity") then
			child:Destroy()
		end
	end
	pcall(function()
		root.AssemblyLinearVelocity = Vector3.new()
		root.AssemblyAngularVelocity = Vector3.new()
	end)
end

function VoidRescue.check(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local pos = root.Position
	if broken(pos) then
		local back = safe[character]
		if back then
			clearPushes(root)
			character:PivotTo(back)
			clearPushes(root)
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			return true
		end
		return false
	end
	local v = root.AssemblyLinearVelocity
	if humanoid.FloorMaterial ~= Enum.Material.Air and finite(v.X) and finite(v.Y) and finite(v.Z) and v.Magnitude < 60 then
		safe[character] = CFrame.new(pos + Vector3.new(0, 2, 0)) * (root.CFrame - root.CFrame.Position)
	end
	return false
end

local started = false
function VoidRescue.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	task.spawn(function()
		while true do
			task.wait(cfg.Every or 0.25)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, rescued = pcall(VoidRescue.check, player.Character)
				if ok and rescued then
					warn("[Spin] " .. player.Name .. " was thrown out of the map; put back on their last safe spot")
				end
			end
		end
	end)
end

return VoidRescue
end

__modules["WeatherService"] = function()


local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = nil 
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local WeatherService = {}

local function now()
	return workspace:GetServerTimeNow()
end

function WeatherService.isRaining()
	return ReplicatedStorage:GetAttribute("SpinRaining") == true
end

function WeatherService.setRain(on, seconds)
	ReplicatedStorage:SetAttribute("SpinRaining", on and true or nil)
	ReplicatedStorage:SetAttribute("SpinRainEnds", on and (now() + (seconds or 60)) or nil)
end

function WeatherService.init()
	local cfg = TuskConfig.Weather
	if not cfg or cfg.Enabled == false then
		return
	end
	local first = RunService:IsStudio() and (cfg.StudioFirstRainAfter or cfg.FirstRainAfter) or cfg.FirstRainAfter
	task.spawn(function()
		local nextRain = now() + (first or cfg.RainEvery)
		while true do
			ReplicatedStorage:SetAttribute("SpinNextRain", nextRain)
			task.wait(math.max(nextRain - now(), 0.1))
			WeatherService.setRain(true, cfg.RainDuration)
			task.wait(cfg.RainDuration)
			WeatherService.setRain(false)
			nextRain = nextRain + math.max(cfg.RainEvery, cfg.RainDuration + 1)
			if nextRain < now() then
				nextRain = now() + cfg.RainEvery
			end
		end
	end)
end

return WeatherService
end

-- START

if _G.__SpinServerRunning then
	warn("[Spin] Another Spin_Server is already running (" .. tostring(_G.__SpinServerRunning) .. "). This copy (" .. script:GetFullName() .. ") is NOT starting. Delete the extra copy: two copies spawn every NPC twice and lag the game.")
	return
end
_G.__SpinServerRunning = script:GetFullName()

do
	local Players = game:GetService("Players")
	local ok, remote = pcall(function()
		return __require("Net").get("ClientCheck")
	end)
	if ok and remote then
		local started = {}
		local function notice(player, text, color)
			local pg = player:FindFirstChild("PlayerGui")
			if not pg then
				return
			end
			local old = pg:FindFirstChild("SpinClientCheck")
			if old then
				old:Destroy()
			end
			local gui = Instance.new("ScreenGui")
			gui.Name = "SpinClientCheck"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 100
			local box = Instance.new("TextButton")
			box.AnchorPoint = Vector2.new(0.5, 0)
			box.Position = UDim2.new(0.5, 0, 0, 210)
			box.Size = UDim2.fromOffset(700, 110)
			box.BackgroundColor3 = color or Color3.fromRGB(120, 30, 36)
			box.TextColor3 = Color3.fromRGB(255, 240, 210)
			box.Font = Enum.Font.GothamBold
			box.TextWrapped = true
			box.TextSize = 14
			box.Text = text .. "  (click to close)"
			box.Parent = gui
			box.Activated:Connect(function()
				gui:Destroy()
			end)
			gui.Parent = pg
		end
		remote.OnServerEvent:Connect(function(player, kind, info)
			if kind == "Started" then
				started[player] = true
				print("[Spin] " .. player.Name .. "'s Spin_Client started (" .. tostring(info) .. ")")
			elseif kind == "Report" and type(info) == "string" then
				print("[Spin] " .. player.Name .. "'s client report: " .. string.sub(info, 1, 1500))
				if string.find(info, "PROBLEM", 1, true) then
					notice(player, "SPIN CLIENT REPORT: " .. string.sub(info, 1, 400))
				end
			end
		end)
		local function watch(player)
			task.delay(30, function()
				if player.Parent and not started[player] then
					warn("[Spin] " .. player.Name .. "'s Spin_Client never started. Open View > Output and look for a red error mentioning Spin_Client.")
					notice(player, "SPIN_CLIENT IS NOT RUNNING, so there's no UI. Check: Spin_Client is a LocalScript (not a Script or ModuleScript) in StarterPlayer > StarterPlayerScripts, it isn't Disabled, and it holds the whole newest Spin_Client.lua. Then open View > Output and send the red error that mentions Spin_Client.")
				end
			end)
		end
		Players.PlayerAdded:Connect(watch)
		for _, player in ipairs(Players:GetPlayers()) do
			watch(player)
		end
		Players.PlayerRemoving:Connect(function(player)
			started[player] = nil
		end)
	end
end

local __packsLoaded = {}
local __packProblems = {} 
local function __problem(text)
	table.insert(__packProblems, text)
	warn("[Spin] " .. text)
end
local function __loadPacks(side)
	local suffix = side == "server" and "_server" or "_client"
	local roots = side == "server"
		and { game:GetService("ServerScriptService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage") }
		or { game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst") }
	local allowed = {}
	for id in pairs(__require("TuskActRegistry").StartAct) do
		allowed[string.lower(id) .. suffix] = id
	end
	local found = 0
	for _, root in ipairs(roots) do
		for _, pack in ipairs(root:GetDescendants()) do
			local name = string.lower(pack.Name):gsub("%.lua$", ""):gsub("%s", "")
			local builtIn = name == "johnny" .. suffix or name == "map" .. suffix 
			if builtIn and pack:IsA("LuaSourceContainer") and not __packsLoaded[name] then
				__packsLoaded[name] = true
				print("[Spin] " .. pack:GetFullName() .. " isn't needed any more (it's built into Spin_" .. (side == "server" and "Server" or "Client") .. "). You can delete it.")
			elseif not allowed[name] and not __packsLoaded[name] and pack:IsA("ModuleScript")
				and pack.Parent and pack.Parent.Name == "SpinCharacters" and name:match("^%w+" .. suffix .. "$") then
				__packsLoaded[name] = true
				__problem(pack.Name .. " is a character this Spin_" .. (side == "server" and "Server" or "Client")
					.. " doesn't know yet. Replace Spin_" .. (side == "server" and "Server" or "Client") .. " (and TuskConfig) with the newest version.")
			elseif allowed[name] and not __packsLoaded[name] then
				if pack:IsA("ModuleScript") then
					local ok, install = pcall(require, pack)
					if ok and type(install) == "function" then
						local ok2, err = pcall(install, __modules, __require, __hasModule, { Name = allowed[name], Side = side, Script = pack.Name })
						if ok2 then
							__packsLoaded[name] = true
							found = found + 1
						else
							__problem(pack.Name .. ": " .. tostring(err))
						end
					else
						__problem(pack.Name .. " didn't load (is the whole file pasted in, and nothing else?): " .. tostring(install))
					end
				elseif pack:IsA("LuaSourceContainer") then
					__problem(pack.Name .. " is a " .. pack.ClassName .. ". It must be a ModuleScript: delete it, insert a ModuleScript with the same name, and paste the code into that.")
				end
			end
		end
	end
	if side == "server" then
		for _, where in ipairs({ game:GetService("ServerScriptService"), game:GetService("ServerStorage") }) do
			for _, pack in ipairs(where:GetDescendants()) do
				local lname = string.lower(pack.Name):gsub("%.lua$", ""):gsub("%s", "")
				local isPack = false
				for id in pairs(__require("TuskActRegistry").StartAct) do
					if lname == string.lower(id) .. "_client" then
						isPack = true
					end
				end
				if isPack and pack:IsA("LuaSourceContainer") then
					__problem(pack.Name .. " is in " .. where.Name .. ", where players can't see it. Move it to ReplicatedStorage > SpinCharacters.")
				end
			end
		end
	end
	return found
end

__loadPacks("server")
game:GetService("ReplicatedStorage"):SetAttribute("SpinServerProblems", table.concat(__packProblems, "\n"))
local ProjectileService = __require("ProjectileService")
local TuskService = __require("TuskService")
local NPCService = __require("NPCService")
local TestDummies = __require("TestDummies")
__require("StandAssetLoader").init()

ProjectileService.MaxActivePerPlayer = 20
TuskService.init()
for _, outfit in ipairs({ "JohnnyOutfit", "GyroOutfit", "DiegoOutfit", "PorkPieOutfit", "SandmanOutfit", "MountainTimOutfit", "HotPantsOutfit", "BlackmoreOutfit", "AxlOutfit", "ValentineOutfit", "DiegoAUOutfit", "JosukeOutfit", "TooruOutfit", "JodioOutfit", "RingoOutfit", "JotaroOutfit", "DioOutfit", "OverHeavenOutfit", "JosephOutfit", "PolnareffOutfit", "Josuke4Outfit", "KiraOutfit", "OkuyasuOutfit", "RohanOutfit", "GiornoOutfit", "DiavoloOutfit", "JolyneOutfit", "WeatherReportOutfit", "PucciOutfit", "KarsOutfit", "YoungJosephOutfit", "CaesarOutfit", "YasuhoOutfit", "OjiroOutfit", "DragonaOutfit", "PacoOutfit" }) do
	if __hasModule(outfit) then
		__require(outfit).init()
	end
end
if BUILD_MAP_ON_START and __hasModule("SBRMapBuilder") and not workspace:FindFirstChild("SBRMap") then
	local ok, err = pcall(function()
		__require("SBRMapBuilder").Build({ Origin = MAP_ORIGIN })
	end)
	if not ok then
		warn("[Spin] Map build failed: " .. tostring(err))
	end
end
if BUILD_MAP_ON_START and __hasModule("SBRMapBuilder") then
	local ok, err = pcall(function()
		local builder = __require("SBRMapBuilder")
		if builder.BuildGravityDistrict then
			builder.BuildGravityDistrict({ Origin = MAP_ORIGIN })
		end
		if builder.BuildExtraDistricts then
			builder.BuildExtraDistricts({ Origin = MAP_ORIGIN })
		end
	end)
	if not ok then
		warn("[Spin] Spiral Heights build failed: " .. tostring(err))
	end
end
local __starting = {}
local function __start(name, ...)
	local args = table.pack(...)
	__starting[name] = true
	task.spawn(function()
		local ok, err = pcall(function()
			__require(name).init(table.unpack(args, 1, args.n))
		end)
		__starting[name] = nil
		if not ok then
			warn("[Spin] " .. name .. " failed to start: " .. tostring(err))
		end
	end)
end
task.delay(15, function()
	local stuck = {}
	for name in pairs(__starting) do
		table.insert(stuck, name)
	end
	if #stuck > 0 then
		table.sort(stuck)
		warn("[Spin] Still starting after 15 s (stuck waiting on something): " .. table.concat(stuck, ", "))
	end
end)
__start("StandBots", TuskService)
__start("BountyService")
__start("DataService")
__start("WeatherService")
__start("CorpseService", TuskService)
__start("ArrowService", TuskService)
__start("OutfitService", TuskService)
__start("DevilsPalmService", TuskService)
__start("RaidService", TuskService)
__start("EmoteService")
__start("VoidRescue")
__start("CrewService")
__start("QuestService")
__start("KillFeedService")
__start("ShopBalls", TuskService)
__start("RaceService")
__start("NPCService")
__start("TestDummies")
print("[Spin] Server ready")
