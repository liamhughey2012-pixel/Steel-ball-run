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
-- Safety check: this code must be in a Script in ServerScriptService.
if not game:GetService("RunService"):IsServer() or script:IsA("LocalScript") then
	error("[Spin] This is the Spin_SERVER code. It must go in a Script in ServerScriptService, not a LocalScript. Paste Spin_Client.lua into the LocalScript instead.")
end

local BUILD_MAP_ON_START = true -- false = don't build the SBR map
local MAP_ORIGIN = Vector3.new(0, 0, 0) -- move the map away from an existing one, e.g. Vector3.new(1500, 0, 0)

-- Private copies of the built-ins we print with, so nothing loaded later can break them.
local print, warn = print, warn
local __modules = {}
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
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
TuskConfig.Awakening = {
	Windup = { 1.4, 1.6, 1.8 },
	Damage = { 14, 19, 24 },
	ProjectileRadius = { 2, 2.6, 3.2 },
	BlastRadius = { 10, 13, 16 },
	BlastDamage = { 6, 8, 11 },
	Speed = 110, Range = 180,
	Stun = 0.7, Knockback = 55, Launch = 25,
}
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
TuskConfig.BlockyModels = true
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
TuskConfig.Emotes = {
	Enabled = true,
	Key = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonSelect,
	Cooldown = 1,
	List = { -- (clockwise from the top)
		{ Id = "Jotaro", Name = "JOTARO", Line = "YARE YARE DAZE", Seq = "EmoteJotaro", Pose = "PoseJotaro", Color = Color3.fromRGB(150, 120, 255) },
		{ Id = "Josuke4", Name = "JOSUKE (PART 4)", Line = "DON'T TALK ABOUT MY HAIR", Seq = "EmoteJosuke4", Pose = "PoseJosuke4", Color = Color3.fromRGB(150, 110, 220) },
		{ Id = "Josuke8", Name = "JOSUKE (PART 8)", Line = "WHO AM I?", Seq = "EmoteJosuke8", Pose = "PoseJosuke8", Color = Color3.fromRGB(120, 200, 240) },
		{ Id = "Joseph", Name = "JOSEPH", Line = "YOUR NEXT LINE IS...", Seq = "EmoteJoseph", Pose = "PoseJoseph", Color = Color3.fromRGB(160, 90, 200) },
		{ Id = "Kars", Name = "KARS RISES", Line = "THE ULTIMATE BEING", Seq = "KarsRise", Pose = "KarsHeadBack", Color = Color3.fromRGB(230, 50, 60), Rise = true },
		{ Id = "Giorno", Name = "GIORNO", Line = "I HAVE A DREAM", Seq = "EmoteGiorno", Pose = "PoseGiorno", Color = Color3.fromRGB(240, 200, 80) },
		{ Id = "Dio", Name = "DIO", Line = "WRYYYYY!", Seq = "EmoteDio", Pose = "PoseDio", Color = Color3.fromRGB(255, 210, 70) },
		{ Id = "Pucci", Name = "PUCCI", Line = "HEAVEN IS NEAR", Seq = "EmotePucci", Pose = "PosePucci", Color = Color3.fromRGB(176, 172, 200) },
	},
}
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
	StoreName = "SpinPlayerData_v1", -- change the name to start everyone fresh
	AutosaveEvery = 120, -- seconds
	Retries = 3,
}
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
TuskConfig.VoidRescue = {
	Enabled = true,
	Every = 0.25,
	LowestY = -150, -- (below this you're in the void)
	HighestY = 3000,
	MaxDistance = 20000, -- (the race track is at +6000, the raid mansion at -6000)
}
TuskConfig.Weather = {
	Enabled = true,
	RainEvery = 300, -- seconds between the start of one rain and the next (5 minutes)
	RainDuration = 60, -- how long each rain lasts
	FirstRainAfter = 300, -- seconds after the server starts (set lower to test)
	StudioFirstRainAfter = 15, -- in Studio the first rain comes quickly so you can test it
}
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

-- ======================================================================
-- MODULE: ArrowService
-- ======================================================================
__modules["ArrowService"] = function()
--[[
	ArrowService  (ServerScriptService.SpinServer.ArrowService)

	THE REQUIEM ARROW. Every few minutes (TuskConfig.RequiemArrow.Every) an
	arrow turns up at a random spot in the desert: on open, low ground,
	never on the mountains or in water. For its first few seconds
	(HighlightTime) a purple Highlight shows it through walls, then it fades
	and it's an ordinary-looking arrow stuck in the sand: no glow, no beam,
	no light, no map marker. Everyone is told one has appeared (WorldFX "RequiemArrow"), and the
	bounty board posts a contract for it (BountyService).
	Hold E next to it to take it:
	  * playing POLNAREFF (Silver Chariot): it pierces Silver Chariot and it
	    becomes SILVER CHARIOT REQUIEM (Act 24) until he goes down; Giorno's
	    Gold Experience becomes GOLD EXPERIENCE REQUIEM (Act 31); Kira's
	    Killer Queen becomes KILLER QUEEN: BITES THE DUST (Act 40)
	  * anyone else: THE ARROW'S BLESSING (hit harder, take less, faster,
	    quicker ultimate) for a while
	An arrow nobody takes vanishes when the next one turns up somewhere else.
	Hooks: ArrowService.OnTaken = { function(player) ... },
	       ArrowService.OnSpawned / OnVanished = { function() ... }.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local ArrowService = {}
ArrowService.OnTaken = {}
ArrowService.OnSpawned = {}
ArrowService.OnVanished = {}
local cfg = TuskConfig.RequiemArrow or {}
local S -- TuskService
local current -- { Model, Position, Spawned }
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

---------------------------------------------------------------------------
-- The arrow (like the Stand Arrows in the series): an ornate GOLD
-- leaf-shaped head with barbs and a raised ridge, its tip just in the sand;
-- a gold SCARAB clasped at its base (wing cases, legs, a violet gem on its
-- back); a dark wooden shaft with gold bands and a bound grip; three
-- striped feathers; a little mound of disturbed sand and pebbles round it.
-- Nothing glows.
---------------------------------------------------------------------------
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

-- A ring round the shaft (local Y) at height y.
local function band(model, base, y, d, h, color, material)
	return part(model, "Band", Vector3.new(h, d, d), base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), color, material or Enum.Material.Metal, Enum.PartType.Cylinder)
end

local function buildArrow(at)
	local model = Instance.new("Model")
	model.Name = "RequiemArrow"
	-- Stuck in the sand, leaning; a random way round. Local Y runs up the arrow.
	local base = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0) * CFrame.Angles(math.rad(-26), 0, 0) * CFrame.new(0, 0.5, 0)
	local metal = Enum.Material.Metal

	-- The shaft: dark wood, gold bands, a bound grip.
	local shaft = part(model, "Shaft", Vector3.new(0.14, 3.3, 0.14), base * CFrame.new(0, 2.55, 0), WOOD, Enum.Material.Wood, nil)
	model.PrimaryPart = shaft
	band(model, base, 1.0, 0.26, 0.22, GOLD) -- socket
	band(model, base, 1.14, 0.3, 0.05, GOLD_LIGHT)
	band(model, base, 1.5, 0.2, 0.06, GOLD)
	for k = 0, 5 do
		band(model, base, 2.3 + k * 0.1, 0.18, 0.06, BIND, Enum.Material.Fabric)
	end
	band(model, base, 3.35, 0.2, 0.06, GOLD)

	-- The head: a leaf-shaped gold blade (slices, narrow at the tip), a
	-- raised ridge down the middle, two barbs at the back.
	local widths = { 0.1, 0.26, 0.42, 0.56, 0.66, 0.7, 0.64, 0.54 }
	for k, w in ipairs(widths) do
		part(model, "Blade", Vector3.new(w, 0.15, 0.08), base * CFrame.new(0, -0.5 + (k - 1) * 0.14, 0), k % 2 == 0 and GOLD or GOLD_LIGHT, metal)
	end
	part(model, "Ridge", Vector3.new(0.07, 1.0, 0.11), base * CFrame.new(0, 0.05, 0), GOLD_DARK, metal)
	for _, side in ipairs({ -1, 1 }) do
		part(model, "Barb", Vector3.new(0.12, 0.42, 0.08), base * CFrame.new(side * 0.36, 0.58, 0) * CFrame.Angles(0, 0, side * 0.55), GOLD, metal)
		part(model, "Engraving", Vector3.new(0.03, 0.55, 0.075), base * CFrame.new(side * 0.13, 0.12, 0) * CFrame.Angles(0, 0, side * -0.18), GOLD_DARK, metal)
	end

	-- The scarab clasped at the base of the head, on both faces.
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

	-- Three striped feathers at the top, and the nock.
	for k = 0, 2 do
		local spin = base * CFrame.new(0, 3.45, 0) * CFrame.Angles(0, k * math.pi * 2 / 3, 0)
		local profile = { 0.12, 0.2, 0.26, 0.28, 0.26, 0.2 }
		for i, w in ipairs(profile) do
			part(model, "Feather", Vector3.new(0.03, 0.15, w), spin * CFrame.new(0, (i - 1) * 0.14, 0.06 + w / 2), i % 3 == 0 and STRIPE or FEATHER, Enum.Material.Fabric)
		end
	end
	part(model, "Nock", Vector3.new(0.18, 0.14, 0.18), base * CFrame.new(0, 4.25, 0), GOLD, metal)

	-- Disturbed sand and a few pebbles round where it went in.
	part(model, "Sand", Vector3.new(0.08, 1.8, 1.8), CFrame.new(at + Vector3.new(0, 0.02, 0)) * CFrame.Angles(0, 0, math.pi / 2), SAND, Enum.Material.Sand, Enum.PartType.Cylinder)
	egg(model, "Mound", Vector3.new(0.9, 0.3, 0.7), CFrame.new(at + Vector3.new(0, 0.02, 0)), Color3.fromRGB(194, 165, 120), Enum.Material.Sand)
	for k = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0.6, 1.2)
		part(model, "Pebble", Vector3.new(0.14, 0.1, 0.12) * rng:NextNumber(0.8, 1.4), CFrame.new(at + Vector3.new(math.cos(a) * r, 0.1, math.sin(a) * r)) * CFrame.Angles(0, a, 0.3), Color3.fromRGB(150, 126, 96), Enum.Material.Slate)
	end
	-- Hold E to take it (only shows up close).
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take the arrow"
	prompt.ObjectText = "Arrow"
	prompt.HoldDuration = cfg.HoldTime or 1.5
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = shaft
	return model, prompt
end

---------------------------------------------------------------------------
-- Where: random open, low ground in the desert
---------------------------------------------------------------------------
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
	-- Fallback: one of the corpse spots.
	local spots = TuskConfig.Corpse and TuskConfig.Corpse.Spots
	if spots and #spots > 0 then
		local s = spots[rng:NextInteger(1, #spots)]
		local hit = workspace:Raycast(origin + s + Vector3.new(0, 250, 0), Vector3.new(0, -400, 0), params)
		return hit and hit.Position or (origin + s)
	end
	return origin
end

---------------------------------------------------------------------------
-- Taking it
---------------------------------------------------------------------------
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

-- Who the arrow pierces, and what their Stand becomes (until they go down).
local REQUIEM_OF = {
	-- (Polnareff: Silver Chariot changes when its armour shatters in the
	-- cutscene, 3.8 s in; he's protected while the whole 11.4 s cutscene plays.)
	Polnareff = { Act = 24, Stand = "SILVER CHARIOT", Becomes = "SILVER CHARIOT REQUIEM", Delay = 3.8, Protect = 11.4 },
	Giorno = { Act = 31, Stand = "GOLD EXPERIENCE", Becomes = "GOLD EXPERIENCE REQUIEM", Delay = 1.2 },
	-- (Kira: the 7 s Bites the Dust cutscene; he becomes it at the end.)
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
		-- The arrow pierces their Stand.
		fx({ Phase = "Requiem", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Who = who, Stand = requiem.Stand, Becomes = requiem.Becomes, Act = requiem.Act, Time = requiem.Protect })
		if requiem.Protect then
			-- Untouchable (and held) while the transformation plays.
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
	-- A purple highlight, seen through walls, for a few seconds; then it fades.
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
	-- Everyone's told.
	fx({ Phase = "Spawned" })
	for _, f in ipairs(ArrowService.OnSpawned) do
		pcall(f)
	end
end
ArrowService.spawnNow = spawnArrow
ArrowService.buildArrow = buildArrow -- (for previews and tests)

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

-- ======================================================================
-- MODULE: Blockify
-- ======================================================================
__modules["Blockify"] = function()
--[[
	Blockify  (ReplicatedStorage.SpinShared.Blockify)

	Turns a part-built model into a blocky (classic Roblox) look while
	keeping each model recognisable:
	  * small round pieces (eyes, studs, tips) become single boxes
	  * BIG round pieces (Tusk's egg body, heads, shoulder balls) become a
	    "voxel-round" shape: a core box plus three crossing boxes, so the
	    outline is a stepped, pixel-art circle instead of a plain cube
	  * flat discs (Act 2's rings) stay circular the same stepped way
	  * long cylinders become square rods
	Part centres don't move. The extra boxes are welded to the original part,
	so welds, rigs, fades and animations keep working. Models whose parts are
	moved one by one (the raptor) pass { Voxel = false } for single boxes.
	Used by the Tusk Stands and the Scary Monsters raptor when
	TuskConfig.BlockyModels is true. A part with the attribute KeepRound
	is left alone.
]]

local Blockify = {}

local ROUND = 0.82 -- single box vs. sphere diameter (similar silhouette)
local ROD = 0.88 -- square rod vs. cylinder diameter
local BIG = 0.7 -- studs: round pieces at least this big get the voxel-round shape
local CORE, ARM = 0.86, 0.62 -- voxel-round: core box and the thin side of the crossing boxes

-- A box welded on top of `part`, copying its look.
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

-- Stepped round shape for a piece of size s (core + crossing boxes on the axes in `axes`).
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
			-- Cylinder length runs along X; its round face is in Y/Z.
			part.Shape = Enum.PartType.Block
			local s = part.Size
			local diameter = math.min(s.Y, s.Z)
			if canAdd and diameter >= BIG and s.X < diameter * 0.6 then
				-- A disc / wheel / ring: keep it round (stepped) in its face.
				part.Size = Vector3.new(s.X, s.Y * CORE, s.Z * CORE)
				extraBox(part, Vector3.new(s.X, s.Y, s.Z * ARM))
				extraBox(part, Vector3.new(s.X, s.Y * ARM, s.Z))
			else
				part.Size = Vector3.new(s.X, s.Y * ROD, s.Z * ROD)
			end
		end
	end
end

-- opts.Voxel = false: single boxes only (for models whose parts are moved one
-- by one, like the raptor rig).
-- opts.KeepRound = { [partName] = true }: signature round pieces left smooth.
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
	-- (collected first so the boxes added along the way aren't converted again)
	for _, p in ipairs(parts) do
		convert(p, opts)
	end
	return model
end

-- True when the game wants blocky models (TuskConfig.BlockyModels, default on).
function Blockify.enabled(config)
	return not (config and config.BlockyModels == false)
end

return Blockify
end

-- ======================================================================
-- MODULE: BountyService
-- ======================================================================
__modules["BountyService"] = function()
--[[
	BountyService  (ServerScriptService.SpinServer.BountyService)

	The BOUNTY BOARD by the spawn (owner's design):
	  * a blocky board: two brown posts with grass at their feet, a brown
	    plank back, and parchment wanted posters pinned on it. The posters on
	    the board show the faces of the current top bounties.
	  * walk up and press E ("View Bounties"): the client opens the board UI
	    with a wanted poster for every other player and every Stand-user NPC
	  * accept one: you get a bounty tracker and a TARGET marker on them.
	    Land the killing blow (your hit within KillCreditTime) and you're paid
	    in Cash (leaderstats). Players are worth more the longer their kill
	    streak. Bounties run out after Duration seconds.
	  * JOBS tab: a few paid tasks (the same for everyone, new ones every 10
	    minutes): take down NPCs, deal damage, perfect blocks / dodges,
	    claim bounties, take a corpse part... Progress counts on its own;
	    you're paid the moment one's done
	  * SHOP tab: spend Cash on bandages, a speed tonic, a lucky horseshoe
	    (faster ultimate), a corpse compass, or CLEAR YOUR NAME (wipes your
	    streak and any price on your head)
	  * STABLE (in the SHOP): customise your horse: coat, mane & tail,
	    saddle blanket, saddle leather, face marking, socks and its name
	    (filtered). You ride it with M and race on it
	  * PUT A PRICE ON THEIR HEAD: from a player's contract, pay to raise
	    their bounty. Whoever takes them down next is paid it
	  * POST tab: post your own bounty, for as much Cash as you like, on any
	    player (yourself too), any Stand-user NPC or any Saint's Corpse
	    part. Whoever takes them down (or takes the part) is paid it; the
	    whole server hears about it. If the target leaves or vanishes
	    first, everyone who posted gets their Cash back
	Numbers: TuskConfig.Bounty. Remote: Net "Bounty".
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskActRegistry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")

local BountyService = {}
local cfg = TuskConfig.Bounty or {}
local Remote
local active = {} -- [hunter Player] = bounty
local npcIds = setmetatable({}, { __mode = "k" }) -- [model] = id
local npcById = {} -- [id] = model
local nextNpcId = 0
local posterGuis = {} -- the posters on the physical board
local posts = {} -- [target key] = { { UserId, Amount }, ... } who put Cash on it (for refunds)
local corpsePosted = {} -- [part id] = Cash posted on that Saint's Corpse part
local arrowPosted = 0 -- Cash players posted on the Requiem Arrow (carries over to the next one)
local pcfg = cfg.Post or {}

local WOOD = Color3.fromRGB(112, 74, 44)
local WOOD_DARK = Color3.fromRGB(88, 57, 34)
local WOOD_LIGHT = Color3.fromRGB(130, 88, 54)
local GRASS = Color3.fromRGB(88, 125, 52)
local PAPER = Color3.fromRGB(234, 205, 160) -- "skin colour" parchment
local INK = Color3.fromRGB(60, 36, 20)
local NAIL = Color3.fromRGB(60, 58, 62)

---------------------------------------------------------------------------
-- The board model
---------------------------------------------------------------------------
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
	photo.ImageColor3 = Color3.fromRGB(235, 215, 185) -- old-photo tint
	photo.Parent = gui
	text("PosterName", 0.66, 0.12, 1, Enum.Font.GothamBlack, "")
	text("Reward", 0.8, 0.14, 1, Enum.Font.Bangers, "")
	return gui
end

local function buildBoard(cf)
	local model = Instance.new("Model")
	model.Name = "BountyBoard"
	-- Two posts on grassy mounds.
	for _, x in ipairs({ -4.2, 4.2 }) do
		block(model, "Post", Vector3.new(0.9, 8.6, 0.9), cf * CFrame.new(x, 4.3, 0.6), WOOD_DARK)
		block(model, "Grass", Vector3.new(2.2, 0.5, 2.2), cf * CFrame.new(x, 0.25, 0.6), GRASS, Enum.Material.Grass)
		block(model, "Grass", Vector3.new(1.4, 0.8, 1.2), cf * CFrame.new(x + 0.3, 0.4, 0.9), GRASS, Enum.Material.Grass)
	end
	-- Plank back: uneven planks, ends sticking out like the picture.
	local planks = {
		{ 7.9, 11.2, 0.4, 0.03 }, { 6.8, 10.4, -0.3, -0.02 }, { 5.7, 10.9, 0.2, 0.015 }, { 4.6, 10.2, -0.1, -0.03 },
	}
	for i, pl in ipairs(planks) do
		block(model, "Plank", Vector3.new(pl[2], 1.08, 0.35), cf * CFrame.new(pl[3], pl[1], 0) * CFrame.Angles(0, 0, pl[4]), i % 2 == 0 and WOOD or WOOD_LIGHT, Enum.Material.WoodPlanks)
	end
	-- Title board on top.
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
	-- Parchment posters pinned on the front.
	local spots = { { -3.3, 6.5, 0.06 }, { -1.1, 6.9, -0.04 }, { 1.2, 6.4, 0.05 }, { 3.4, 6.8, -0.06 }, { 0, 4.7, 0.02 } }
	for i, sp in ipairs(spots) do
		local poster = block(model, "Poster", Vector3.new(1.8, 2.3, 0.05), cf * CFrame.new(sp[1], sp[2], -0.22) * CFrame.Angles(0, 0, sp[3]), PAPER, Enum.Material.SmoothPlastic)
		block(model, "Nail", Vector3.new(0.14, 0.14, 0.1), poster.CFrame * CFrame.new(0, 1.0, -0.05), NAIL, Enum.Material.Metal)
		posterGuis[i] = posterGui(poster)
	end
	-- The prompt.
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

---------------------------------------------------------------------------
-- Bounties
---------------------------------------------------------------------------
local function leaderstats(player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
		local cash = Instance.new("IntValue")
		cash.Name = "Cash"
		cash.Value = cfg.StartingCash or 250
		-- Testing in Studio: enough Cash to try posting, the shop and the stable.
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

-- RETRIEVE contracts for the Saint's Corpse parts (CorpseService).
local Corpse
local function corpseService()
	if Corpse == nil then
		-- (Wrapped in a function so the bundler can rewrite the require.)
		local ok, mod = pcall(function()
			return __require("CorpseService")
		end)
		Corpse = ok and mod or false
	end
	return Corpse or nil
end

-- The Requiem Arrow (ArrowService): a contract to find it. Where it is
-- is never given away.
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

-- THE RED STONE OF AJA (Kars's pack, TuskActs/Kars): a contract to take it.
-- Only Kars can; whoever takes it is paid. Where it is is in Fort Dust.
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
		-- (Nothing to retrieve if you're the one holding it.)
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

-- Every bounty on offer (optionally hiding the viewer).
local function listBounties(viewer)
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= viewer and aliveModel(p.Character) then
			local streak = p:GetAttribute("KillStreak") or 0
			-- Saint's Corpse holders are worth more (the Heart and Head most of all).
			local corpse = TuskConfig.Corpse or {}
			local parts = p.Character:GetAttribute("CorpseParts")
			local bonus, names = 0, {}
			if p.Character:GetAttribute("CorpseComplete") then
				bonus = bonus + (corpse.CompleteBounty or 500)
			end
			-- The Ultimate Lifeform is worth more.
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
			-- NPCs carrying corpse parts are worth more too.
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

---------------------------------------------------------------------------
-- Cash
---------------------------------------------------------------------------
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

-- CREWS: a claimed bounty pays the hunter's crewmates a share too.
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

---------------------------------------------------------------------------
-- JOBS
---------------------------------------------------------------------------
local jobs = {} -- the current jobs: { Key, Type, Text, Goal, Reward }
local jobsUntil = 0
local progress = setmetatable({}, { __mode = "k" }) -- [player] = { Count = {}, Done = {} }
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
	-- Speedwagon's quests count the same things (QuestService).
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

---------------------------------------------------------------------------
-- SHOP
---------------------------------------------------------------------------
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
		-- A little health every second while it lasts.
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
		-- In your hand until you throw it (X) or die.
		character:SetAttribute("HeldThrowable", item.Throwable)
		-- Gyro and a steel ball: the Spin answers him.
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

---------------------------------------------------------------------------
-- STABLE (in the SHOP): horse coats and saddle blankets. Bought ones are
-- yours for the session; the equipped ones are what you ride (M) and race.
---------------------------------------------------------------------------
local hcfg = TuskConfig.Horses or {}

local function owned(player)
	local set = {}
	for id in string.gmatch(player:GetAttribute("HorseOwned") or "", "[^,]+") do
		set[id] = true
	end
	return set
end

-- Every stable category: its config list, the player attribute holding the
-- equipped one.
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
	-- Riding your horse right now? It changes straight away.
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

-- Name your horse (run through Roblox's text filter; shown above the horse).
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

---------------------------------------------------------------------------
-- PUT A PRICE ON THEIR HEAD
---------------------------------------------------------------------------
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

---------------------------------------------------------------------------
-- POST A BOUNTY: your own Cash on a player (you too), an NPC or a corpse part
---------------------------------------------------------------------------
-- Pinkerton Badge: bounties and prices you claim pay more.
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

-- Paid out: forget who posted.
local function settled(key)
	posts[key] = nil
end

-- The target's gone without being taken down: everyone gets their Cash back.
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

-- Everyone (and everything) you can post a bounty on, you first.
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
	-- The Requiem Arrow: post on it even before one turns up (it waits for the next).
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
	-- Who (or what) it's on, and what's on them already.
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
	-- Kill streaks (they make players worth more on the board).
	if victimPlayer then
		victimPlayer:SetAttribute("KillStreak", 0)
	end
	if killer and killer ~= victimPlayer then
		killer:SetAttribute("KillStreak", (killer:GetAttribute("KillStreak") or 0) + 1)
		jobProgress(killer, victimPlayer and "PlayerKills" or "NPCKills", 1)
	end
	-- A price on their head (posted bounties): whoever took them down gets
	-- it. A player who dies any other way keeps it on; an NPC that does is
	-- gone, so its posters get their Cash back.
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
				-- (The price on their head was paid above, so it's not paid twice.)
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

local shownOn = {} -- [poster index] = model whose face it shows

-- An NPC's face on a poster: the model copied into a ViewportFrame.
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
	-- Board by the spawn (or by any SpawnLocation without the map).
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
	-- Jobs progress from fights.
	Adapter.on("Hit", function(attackerPlayer, _, damage)
		jobProgress(attackerPlayer, "Damage", damage)
	end)
	Adapter.on("PerfectBlock", function(defender)
		jobProgress(Players:GetPlayerFromCharacter(defender), "PerfectBlocks", 1)
	end)
	Adapter.on("PerfectDodge", function(dodger)
		jobProgress(Players:GetPlayerFromCharacter(dodger), "PerfectDodges", 1)
	end)
	-- Retrieve contracts: paid the moment the hunter takes that part.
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
	-- The Requiem Arrow: paid when the hunter takes it; anyone else's contract is lost.
	local A = arrowService()
	if A and A.OnTaken then
		table.insert(A.OnTaken, function(player)
			-- Whatever players posted on it goes to whoever takes it.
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
	-- The Red Stone of Aja: paid to the Kars hunter who takes it; anyone
	-- else hunting it loses the contract.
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
	-- A new arrow: everyone's told there's a bounty on it. One that vanishes
	-- untaken: anyone hunting it loses the contract (posted Cash stays on
	-- for the next one).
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
		-- A price on someone who leaves goes back to whoever posted it.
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
	-- An NPC that vanishes with a price on it (despawned, not taken down).
	CollectionService:GetInstanceRemovedSignal("SpinFighter"):Connect(function(model)
		local key = npcIds[model]
		if key and (model:GetAttribute("PlacedBounty") or 0) > 0 then
			model:SetAttribute("PlacedBounty", nil)
			refund(key, model.Name)
		end
	end)

	-- Expiry, vanished NPC targets, and the posters on the board.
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

-- ======================================================================
-- MODULE: CombatAdapter
-- ======================================================================
__modules["CombatAdapter"] = function()
--[[
	CombatAdapter  (ServerScriptService.SpinServer.CombatAdapter)

	THE ONE PLACE the Spin system touches combat. If SPIN BATTLEGROUNDS
	already has a combat framework (damage, stun, block), plug it into the
	Hooks table below instead of letting this file use its defaults. That
	way there is never a second, competing combat system.

	Example (in your own server code, before players join):
		local Adapter = require(ServerScriptService.SpinServer.CombatAdapter)
		Adapter.Hooks.ApplyDamage = function(attacker, humanoid, amount, info)
			YourCombat.Damage(attacker, humanoid, amount)
		end
		Adapter.Hooks.IsBlocking = function(character)
			return YourCombat.IsBlocking(character)
		end
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Net = __require("Net")
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local FX = Net.get("SpinFX")

local Adapter = {}

Adapter.Settings = {
	FriendlyFire = false, -- same-Team players can't hit each other
	BlockAttribute = "Blocking", -- character attribute your block sets
	BlockDamageMultiplier = 0.35,
	BlockKnockbackMultiplier = 0.3,
	IFrameAttribute = "IFrames", -- character attribute = invulnerable (dashes etc.)
	ArmorAttribute = "Armored", -- character attribute = takes damage but no stun/knockback (ult wind-ups)
	MaxKnockback = 90, -- hard cap so no move can fling players across the map
	MaxStun = 1.0, -- hard cap on any single stun
	StunAttribute = "Stunned",
	StunWalkSpeedMultiplier = 0.15,
	StunImmunityAfter = 0.5, -- seconds after a stun ends where no new stun applies
	KnockbackDuration = 0.18,
	KnockbackForce = 3000, -- per unit of body mass: strong, but never infinite
}

-- Optional overrides. Leave nil to use the defaults in this file.
Adapter.Hooks = {
	ApplyDamage = nil, -- function(attackerPlayer, humanoid, amount, info)
	ApplyStun = nil, -- function(humanoid, duration) -> applied:boolean
	IsBlocking = nil, -- function(character) -> boolean
	CanAct = nil, -- function(player) -> boolean (extra checks: ragdoll, menus...)
	CanBeHit = nil, -- function(attackerPlayer, targetCharacter) -> boolean
}

local moveMods = setmetatable({}, { __mode = "k" }) -- humanoid -> { mods = {}, product = 1 }
local stunState = setmetatable({}, { __mode = "k" }) -- humanoid -> { token, immuneUntil }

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
	-- Turned into Diego's dinosaur (Scary Monsters): Diego is in control.
	if character:GetAttribute("DinoThrall") then
		return false
	end
	-- Frozen in stopped time (The World): can't do anything until it moves again.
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
	-- Diego can't hurt the dinosaur he is commanding.
	if attackerPlayer and targetCharacter:GetAttribute("DinoThrall") == attackerPlayer.UserId then
		return false
	end
	if not Adapter.Settings.FriendlyFire and attackerPlayer then
		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if targetPlayer and not attackerPlayer.Neutral and not targetPlayer.Neutral and targetPlayer.Team == attackerPlayer.Team then
			return false
		end
	end
	-- CREWS: crewmates can't hurt each other (CrewService sets CrewId).
	local crewId = targetCharacter:GetAttribute("CrewId")
	if crewId and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("CrewId") == crewId then
			return false
		end
	end
	-- BOSS RAID: teammates (and their ally Jonathan) share a RaidTeam tag and
	-- can't hurt each other; nor can DIO and his zombies.
	local team = targetCharacter:GetAttribute("RaidTeam")
	if team and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("RaidTeam") == team then
			return false
		end
	end
	-- THE STEEL BALL RUN: no fighting during the first stage (RacePeace on
	-- every racer, players and NPC jockeys alike).
	if targetCharacter:GetAttribute("RacePeace") or (attackerPlayer and attackerPlayer.Character and attackerPlayer.Character:GetAttribute("RacePeace")) then
		return false
	end
	if Adapter.Hooks.CanBeHit and not Adapter.Hooks.CanBeHit(attackerPlayer, targetCharacter) then
		return false
	end
	return true
end

-- Stackable walk-speed multipliers keyed by source ("SpinCharge", "Stun"...).
function Adapter.setMoveModifier(humanoid, key, multiplier)
	local state = moveMods[humanoid]
	if not state then
		state = { mods = {}, product = 1, base = humanoid.WalkSpeed }
		moveMods[humanoid] = state
	end
	-- Work the base speed back out (other scripts may have changed WalkSpeed),
	-- but never from a x0 modifier (0 / 0 would lose it for good: you'd be
	-- stuck at 0 or NaN speed after John Rod's steering or snare ended).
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

-- True when the hit comes from in front of the target (blocks only face forward).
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
		return false -- anti stun-lock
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

-- A number that's real (not NaN, not infinite).
local function finite(x)
	return type(x) == "number" and x == x and x > -1e7 and x < 1e7
end
Adapter.finite = finite

-- Push someone back. ONE push at a time per character (a new hit replaces the
-- old push instead of stacking another on top), with a strong but FINITE
-- force: two infinite-force pushes fighting each other (a barrage landing
-- hits faster than each push lasts) made Roblox's physics blow up and throw
-- players into the void.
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
	-- (No direction given, not a Vector3, or broken: straight back from where they face.)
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

--[[
	dealHit: the only entry point for Spin damage. Server only.
	info = { Damage, Stun, Knockback, Launch?, Direction, Position, Level, Perfect, Source }
	Returns: hit:boolean, damageDealt:number
]]
-- Counter-dodges (e.g. Mountain Tim's Split Dodge): while the target has
-- the attribute, an incoming hit is cancelled and the handler runs instead.
-- Adapter.DodgeHandlers[attributeName] = function(attackerPlayer, target, info)
Adapter.DodgeHandlers = {}

-- Simple events other systems listen to (bounty jobs, the dash):
--   "Hit" (attackerPlayer, target, damage, info)
--   "PerfectBlock" (defenderCharacter, attackerPlayer)
--   "PerfectDodge" (dodgerCharacter, attackerPlayer)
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
	-- HEAVEN'S DOOR: "YOU CAN'T ATTACK KISHIBE ROHAN" written in them.
	local writer = attackerPlayer and attackerPlayer.Character
	if writer and targetCharacter and (writer:GetAttribute("CantAttackUntil") or 0) > workspace:GetServerTimeNow()
		and writer:GetAttribute("CantAttack") ~= nil and writer:GetAttribute("CantAttack") == targetCharacter:GetAttribute("RohanToken") then
		Adapter.emit("Written", writer, targetCharacter)
		return false
	end
	-- PERFECT DODGE: an attack that would have hit lands during a dash's
	-- dodge window (once per dash).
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
	-- KING CRIMSON: in the moment after erased time, only the result remains:
	-- Diavolo's hits can't be blocked (and land harder, below).
	if attackerPlayer and attackerPlayer.Character and (attackerPlayer.Character:GetAttribute("KCResultUntil") or 0) > workspace:GetServerTimeNow() then
		info.Unblockable = true
	end
	-- (info.Unblockable: e.g. Soft & Wet's Go Beyond goes straight through a guard.)
	local blocked = not info.Unblockable and Adapter.isBlocking(targetCharacter) and Adapter.isFrontal(attackerPlayer, targetCharacter, info)
	local s = Adapter.Settings
	local d = TuskConfig.Defense or {}
	local guardBreak = false
	if blocked then
		local now = workspace:GetServerTimeNow()
		local start = targetCharacter:GetAttribute("BlockStart")
		-- PERFECT BLOCK: no damage, the attacker is stunned.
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
		-- The guard bar takes the hit; when it runs out the guard breaks.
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
	-- Saint's Corpse boosts: the attacker's damage, the target's resistance.
	local attackerCharacter = attackerPlayer and attackerPlayer.Character
	if attackerCharacter then
		damage = damage * (attackerCharacter:GetAttribute("CorpseDamage") or 1)
		-- Ambush out of sneak: the first hit lands harder (used up).
		if (attackerCharacter:GetAttribute("AmbushUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("AmbushUntil", nil)
			damage = damage * ((TuskConfig.Sneak and TuskConfig.Sneak.AmbushMultiplier) or 1.5)
			info.Ambush = true
		end
		-- Counter after a perfect dodge: the next hit lands harder (used up).
		if (attackerCharacter:GetAttribute("CounterUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("CounterUntil", nil)
			damage = damage * ((TuskConfig.Defense and TuskConfig.Defense.CounterMultiplier) or 1.4)
			info.Counter = true
		end
	end
	damage = damage * (targetCharacter:GetAttribute("CorpseResist") or 1)
	-- Bounty-board shop: Rye Whiskey (hit harder), Leather Duster (take less).
	local shopNow = workspace:GetServerTimeNow()
	if attackerCharacter and (attackerCharacter:GetAttribute("ShopDamageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ShopDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ShopResistUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ShopResist") or 1)
	end
	-- The Requiem Arrow's blessing.
	if attackerCharacter and (attackerCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ArrowDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ArrowResist") or 1)
	end
	-- The Devil's Palm's awakening.
	if attackerCharacter and (attackerCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("PalmDamage") or 1)
	end
	if (targetCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("PalmResist") or 1)
	end
	-- Gyro's Spin boost (a Steel Ball bought in the shop).
	if attackerCharacter and (attackerCharacter:GetAttribute("SpinBoostUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("SpinBoostDamage") or 1)
	end
	-- Gyro with the Saint's Eyes: his hits on someone he's scanned.
	if attackerCharacter and (attackerCharacter:GetAttribute("ScanBonusUntil") or 0) > shopNow and (targetCharacter:GetAttribute("ScannedUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ScanBonus") or 1)
	end
	-- D4C -Love Train-'s MISFORTUNE mark: they take more from everyone.
	-- Weather Report's Cloud Suit: hits on him land softer.
	if (targetCharacter:GetAttribute("CloudSuitUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("CloudSuitResist") or 1)
	end
	if (targetCharacter:GetAttribute("MisfortuneUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("MisfortuneMultiplier") or 1)
	end
	-- Part 9: Paco's THE HUSTLE (shrunk: takes less; pumped: hits harder) and
	-- Smooth Operators' RELOCATE (the next hit on them lands harder, used up).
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
	-- King Crimson: the hit right after erased time.
	if attackerCharacter and (attackerCharacter:GetAttribute("KCResultUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("KCResultDamage") or 1)
	end
	-- Josuke's rage ("WHAT DID YOU SAY ABOUT MY HAIR?!").
	if attackerCharacter and (attackerCharacter:GetAttribute("HairRageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("HairRageDamage") or 1)
	end
	-- D4C LOVE TRAIN: only part of the misfortune reaches him; the rest is
	-- shed and lands on someone else (TuskActs.LoveTrain). (A hit that IS
	-- shed misfortune isn't shed again, so two of them can't ping-pong.)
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
	local untouched = type(keep) == "number" and keep <= 0 and info.Source ~= "LoveTrainMisfortune"
	if untouched then
		-- (Nothing at all reaches him: no knockback, no stun.)
		knockback = 0
		local copy = {}
		for k, v in pairs(info) do
			copy[k] = v
		end
		info = copy
		info.Stun = 0
		info.Launch = nil
	end

	-- Who hit them last (kill credit for bounties and kill streaks).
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
	-- A hit with no direction is pushed straight away from whoever landed it.
	local direction = info.Direction
	if typeof(direction) ~= "Vector3" then
		local ar = attackerCharacter and attackerCharacter:FindFirstChild("HumanoidRootPart")
		local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
		direction = (ar and tr) and (tr.Position - ar.Position) or nil
	end
	Adapter.applyKnockback(targetCharacter, direction, knockback, launch)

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

-- ======================================================================
-- MODULE: CooldownService
-- ======================================================================
__modules["CooldownService"] = function()
--[[
	CooldownService  (ServerScriptService.SpinServer.CooldownService)
	Server-owned cooldowns. Clients only ever display what the server says.
	Reusable by any ability: CooldownService.start(player, "AbilityKey", seconds)
]]

local Players = game:GetService("Players")

local CooldownService = {}
local readyAt = {} -- [player] = { [key] = os.clock() time when ready }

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

-- ======================================================================
-- MODULE: CorpseMoves
-- ======================================================================
__modules["CorpseMoves"] = function()
--[[
	CorpseMoves  (ServerScriptService.SpinServer.CorpseMoves)

	Every character's CORPSE MOVE (V), unlocked while holding a Saint's
	Corpse part. One shared cooldown (TuskConfig.Corpse.Move.Cooldown); the
	ready time is the character attribute CorpseReadyAt (server time) for
	the HUD. Visuals: CorpseClient, from WorldFX "CorpseMove".
	  Johnny       GOLDEN SPIN NAIL: a huge golden spinning nail
	  Gyro         GOLDEN RECTANGLE: a spinning shockwave straight ahead
	  Diego        DINOSAUR CRASH: leaps to the aim point and slams down
	  Pork Pie     HOOK HARVEST: hooks yank everyone round him in
	  Sandman      SOUND BARRIER: dashes through enemies, then a blast
	  Mountain Tim LASSO CYCLONE: a spinning lasso pulls everyone in
	  Hot Pants    FLESH COCOON: heals and armours herself, then a burst
	  Blackmore    RAIN CURTAIN: a cone of frozen drops that cut and slow
	  Axl RO       GUILT FLOOD: guilt for everyone round him, and a hit
	  Valentine    CORPSE BLESSING: a few seconds untouchable, a heal, a pulse
	  Diego (AU)   REVOLVER: draws a six-shooter, fans six shots where he aims
	  Josuke (8)   PLUNDER: SOUND: everyone round him can't use abilities for a while
	  Tooru        UNAVOIDABLE CALAMITY: something falls on everyone round him
	  Jodio        HEAVY RAINFALL: a storm cloud over him crushes everyone round him
	  John Rod     ROD SNAP: the rod lashes out at everyone round John Rod (wherever it is)
	  Ringo        SECOND HAND: everyone round him loses 6 seconds (hit, dazed)
	  Jotaro       ORA BARRAGE: Star Platinum punches everyone round him, then a big ORA!
	  DIO          WRYYY: drains everyone round him (he heals)
	  Joseph       HAMON BEAT: a Hamon ripple through the ground round him
	  Polnareff    SWORD WHIRL: Silver Chariot's rapier spins round him
	  Rohan        OPEN BOOK: everyone round him flaps open like a book for a moment
	  Diavolo      TIME SKIP: he's suddenly far ahead; everyone he passed is hit
	  Giorno       LIFE BLOOM: flowers and vines burst up round him: they're held and hurt, he heals
	  Pucci        MELTING DREAM: everyone near melts in a hallucination for a moment
	  WeatherReport THUNDERSTORM: lightning strikes everyone near him
	  Jolyne       STRING CAGE: a cage of string snaps shut round her: everyone near is bound and hurt
	  Okuyasu      SPACE PULL: The Hand yanks everyone near in next to him
	  Kira         CONTACT DETONATION: Killer Queen blows up the ground round him
	  Josuke4      DORA BARRAGE: Crazy Diamond punches everyone round him, then a big DORA!
	With the COMPLETE corpse (all 8 parts), V is THE SAINT'S MIRACLE instead
	(TuskConfig.Corpse.Miracle), and afterwards every part scatters.
	All damage goes through S.hit (CombatAdapter).
]]

local Shared = nil -- (bundled: modules are inlined)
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

-- Everyone in range (pulled toward `center` when pull is set).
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
				-- +2 guilt (the same stacks Axl's moves feed on).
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

-- REVOLVER: he draws a six-shooter, aims and fans the hammer: six shots
-- where he's aiming (the last hits hardest), then twirls it and holsters it.
-- (In stopped time the bullets hang in the air like everything else.)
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
			-- A little spread as he fans the hammer.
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

-- PLUNDER: SOUND: Soft & Wet's bubbles steal the sound from everyone round
-- him: for a few seconds they can't use their abilities or ultimate.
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

-- UNAVOIDABLE CALAMITY: Wonder of U's misfortune falls on everyone round
-- him at once (a shadow under each, then the debris: step out of it!).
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
			-- A shadow under each of them (Tooru's visuals), then it lands.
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

-- HEAVY RAINFALL: November Rain drops a storm cloud over him; a moment
-- later the rain comes down all at once on everyone round him.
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

-- ROD SNAP: John Rod's rod lashes out in every direction at once, from
-- wherever John Rod is (even far away while it's being steered).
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

-- SWORD WHIRL: Silver Chariot spins its rapier round Polnareff.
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

-- HAMON BEAT: Joseph slaps the ground and a Hamon ripple runs out.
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

-- Part 2's Hamon users (young Joseph, Caesar) beat the ground the same way.
USE.YoungJoseph = USE.Joseph
USE.Caesar = USE.Joseph

-- WRYYY: DIO drains everyone round him at once; he heals from it.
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

-- ORA BARRAGE: Star Platinum spins round Jotaro punching everyone near,
-- then one big ORA! sends them flying.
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

-- OPEN BOOK: Heaven's Door opens everyone round Rohan like a book for a
-- moment (stuck, hurt).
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

-- TIME SKIP: King Crimson erases the moment: Diavolo is suddenly far ahead,
-- and everyone in the way is hit.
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
			-- Only those near the line he skipped along.
			local along = math.clamp((tr.Position - from):Dot(dir), 0, (to - from).Magnitude)
			if (tr.Position - (from + dir * along)).Magnitude <= c.Radius and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 10, Direction = dir, Position = tr.Position, Source = "DiavoloCorpse" }) then
				table.insert(hit, target)
			end
		end
	end
	fx({ Character = character, Who = "Diavolo", Phase = "Skip", From = from, To = to, Targets = hit })
end

-- LIFE BLOOM: Gold Experience gives life to the ground round Giorno:
-- flowers and vines burst up, holding and hurting everyone near; he heals.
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

-- STRING CAGE: Stone Free unravels into a cage of string round Jolyne;
-- everyone near is bound up and hurt.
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

-- MELTING DREAM: Whitesnake's hallucination: everyone near melts for a moment.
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

-- THUNDERSTORM: Weather Report calls lightning down on everyone near.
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

-- SPACE PULL: The Hand erases the space round Okuyasu: everyone near is
-- yanked in next to him, hurt and dazed.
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

-- CONTACT DETONATION: Killer Queen sets off the ground round Kira.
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

-- DORA BARRAGE: Crazy Diamond spins round Josuke (Part 4) punching
-- everyone near, then one big DORA! sends them flying.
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

-- SECOND HAND: Mandom turns everyone round Ringo back 6 seconds: they're
-- hit and dazed (Ringo remembers; they don't).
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

-- THE SAINT'S MIRACLE: only with the complete corpse (all 8 parts).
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
		-- The corpse leaves them: every part goes back out into the desert.
		local ok, Corpse = pcall(function()
			return __require("CorpseService")
		end)
		if ok and Corpse then
			Corpse.release(player)
		end
	end)
end

-- Part 8's Stand users borrow these: Yasuho (Paisley Park) shows the way
-- like Rohan's pages; Ojiro (Born This Way) whirls wind like Polnareff.
USE.Yasuho = USE.Rohan
USE.Ojiro = USE.Polnareff
-- Part 9: Dragona's swarm moves people round like Rohan's pages; Paco
-- brawls like Okuyasu.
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

-- ======================================================================
-- MODULE: CorpseService
-- ======================================================================
__modules["CorpseService"] = function()
--[[
	CorpseService  (ServerScriptService.SpinServer.CorpseService)

	SAINT'S CORPSE. Eight parts (TuskConfig.Corpse.Parts), each existing
	once, lie around the map: a mummified relic glowing gold with a beam of
	light you can see from far away. Hold E by one to take it.
	  * each part gives its own boost until you die (Damage, Resist, Cooldown,
	    UltGain, Speed, MaxHealth), stacking with any others you hold
	  * when you die your parts drop where you fell for anyone to grab; one
	    nobody takes moves to a new random spot after a while
	  * holding any part unlocks your character's CORPSE MOVE (V), see
	    CorpseMoves
	  * holders are worth more on the bounty board (BountyService)
	  * Stand-user NPCs pick parts up too, use their corpse move, and drop
	    their parts when they die (StandBots uses take / dropFor)
	Boosts are character attributes the combat code reads:
	  CorpseDamage, CorpseResist, CorpseCooldown, CorpseUltGain (multipliers)
	  CorpseParts ("Heart,Spine") for the HUD and the bounty board
	Clients are told about pickups and drops over WorldFX ("Corpse...").
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local CorpseService = {}
CorpseService.OnTaken = {} -- functions(player, partId) called when someone takes a part

local cfg
local S -- TuskService
local folder
local WorldFX
local partInfo = {} -- [id] = config entry
local relics = {} -- [id] = relic model lying in the world
local held = {} -- [player] = { Ids = { ... }, BaseMax = number }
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

---------------------------------------------------------------------------
-- The relics
---------------------------------------------------------------------------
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

-- A bandage band round a box-shaped piece.
local function band(model, cf, w, d)
	piece(model, Vector3.new(w + 0.06, 0.14, d + 0.06), cf, WRAP)
	piece(model, Vector3.new(w + 0.07, 0.04, d + 0.07), cf * CFrame.new(0, 0.05, 0), WRAP_DARK)
end

-- A mummified part, blocky but detailed, built round `at` (the floating centre).
local function shape(model, id, at)
	local c = CFrame.new(at)
	if id == "Heart" then
		local h = c * CFrame.Angles(0, 0, 0.25)
		piece(model, Vector3.new(1.2, 1.4, 1.0), h, MUMMY)
		piece(model, Vector3.new(0.7, 0.8, 0.9), h * CFrame.new(-0.45, 0.25, 0), MUMMY) -- left lobe
		piece(model, Vector3.new(0.6, 0.7, 0.8), h * CFrame.new(0.42, 0.3, 0.05), MUMMY_DARK) -- right lobe
		piece(model, Vector3.new(0.5, 0.5, 0.6), h * CFrame.new(0.05, -0.75, 0) * CFrame.Angles(0, 0, 0.6), MUMMY_DARK) -- apex
		-- The aorta arching over the top, and two vessels.
		piece(model, Vector3.new(0.28, 0.5, 0.28), h * CFrame.new(-0.15, 0.9, 0), SINEW)
		piece(model, Vector3.new(0.5, 0.24, 0.24), h * CFrame.new(0.05, 1.15, 0) * CFrame.Angles(0, 0, -0.2), SINEW)
		piece(model, Vector3.new(0.22, 0.4, 0.22), h * CFrame.new(0.32, 0.95, 0), SINEW)
		piece(model, Vector3.new(0.2, 0.35, 0.2), h * CFrame.new(-0.45, 0.8, 0.15), SINEW)
		-- Veins over the front.
		for i = -1, 1 do
			piece(model, Vector3.new(0.05, 0.7, 0.04), h * CFrame.new(i * 0.25, 0, -0.52) * CFrame.Angles(0, 0, i * 0.4), SINEW)
		end
		-- Crossed bandages.
		piece(model, Vector3.new(1.5, 0.16, 1.1), h * CFrame.new(0, -0.1, 0) * CFrame.Angles(0, 0, 0.5), WRAP)
		piece(model, Vector3.new(1.4, 0.14, 1.08), h * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, -0.6), WRAP_DARK)
	elseif id == "Head" then
		piece(model, Vector3.new(1.3, 1.3, 1.35), c * CFrame.new(0, 0.1, 0), BONE) -- cranium
		piece(model, Vector3.new(1.36, 0.16, 0.3), c * CFrame.new(0, 0.32, -0.6), MUMMY) -- brow ridge
		for _, x in ipairs({ -0.3, 0.3 }) do
			piece(model, Vector3.new(0.34, 0.34, 0.12), c * CFrame.new(x, 0.08, -0.66), MUMMY_DARK) -- eye socket
			piece(model, Vector3.new(0.16, 0.16, 0.06), c * CFrame.new(x, 0.08, -0.7), Color3.fromRGB(30, 20, 16))
			piece(model, Vector3.new(0.3, 0.2, 0.2), c * CFrame.new(x * 1.7, -0.15, -0.5), MUMMY) -- cheekbones
		end
		piece(model, Vector3.new(0.2, 0.3, 0.1), c * CFrame.new(0, -0.15, -0.68), MUMMY_DARK) -- nose
		-- Jaw hanging slightly open, a row of teeth.
		piece(model, Vector3.new(1.0, 0.3, 0.9), c * CFrame.new(0, -0.68, -0.15) * CFrame.Angles(0.2, 0, 0), MUMMY)
		for i = -2, 2 do
			piece(model, Vector3.new(0.12, 0.16, 0.08), c * CFrame.new(i * 0.16, -0.48, -0.62), BONE)
		end
		-- Bandages wound round the top and under the chin.
		band(model, c * CFrame.new(0, 0.55, 0), 1.3, 1.35)
		piece(model, Vector3.new(0.18, 1.5, 1.4), c * CFrame.new(0.55, -0.05, 0) * CFrame.Angles(0, 0, 0.15), WRAP)
		piece(model, Vector3.new(0.5, 0.12, 0.08), c * CFrame.new(0.6, -0.9, -0.3) * CFrame.Angles(0, 0, -0.8), WRAP_DARK) -- loose end
	elseif id == "Spine" then
		for i = 0, 6 do
			local v = c * CFrame.new(math.sin(i * 0.7) * 0.08, -1.3 + i * 0.43, 0)
			piece(model, Vector3.new(0.5, 0.3, 0.45), v, BONE) -- vertebra
			piece(model, Vector3.new(1.0, 0.12, 0.2), v * CFrame.new(0, 0, 0.12), MUMMY) -- side wings
			piece(model, Vector3.new(0.14, 0.2, 0.4), v * CFrame.new(0, -0.05, 0.35) * CFrame.Angles(-0.5, 0, 0), MUMMY_DARK) -- spike
			if i < 6 then
				piece(model, Vector3.new(0.42, 0.12, 0.38), v * CFrame.new(0, 0.22, 0), SINEW) -- disc
			end
		end
		band(model, c * CFrame.new(0, 0.1, 0), 0.5, 0.45)
		band(model, c * CFrame.new(0, -0.8, 0), 0.5, 0.45)
	elseif id == "Eyes" then
		piece(model, Vector3.new(1.9, 0.45, 0.4), c * CFrame.new(0, 0, 0.1), WRAP) -- cloth band
		piece(model, Vector3.new(1.92, 0.06, 0.42), c * CFrame.new(0, 0.12, 0.1), WRAP_DARK)
		for _, x in ipairs({ -0.45, 0.45 }) do
			piece(model, Vector3.new(0.5, 0.5, 0.5), c * CFrame.new(x, 0, -0.2), Color3.fromRGB(236, 228, 214), Enum.PartType.Ball)
			piece(model, Vector3.new(0.24, 0.24, 0.24), c * CFrame.new(x, 0, -0.42), Color3.fromRGB(70, 110, 140), Enum.PartType.Ball) -- iris
			piece(model, Vector3.new(0.12, 0.12, 0.12), c * CFrame.new(x, 0, -0.52), Color3.fromRGB(20, 16, 16), Enum.PartType.Ball) -- pupil
			-- Nerves trailing back.
			piece(model, Vector3.new(0.08, 0.08, 0.7), c * CFrame.new(x * 0.8, -0.05, 0.4) * CFrame.Angles(0, x * 0.6, 0), SINEW)
		end
	elseif id == "Ears" then
		for _, side in ipairs({ -1, 1 }) do
			local e = c * CFrame.new(side * 0.5, 0, 0) * CFrame.Angles(0, side * 0.3, 0)
			-- The outer rim: a C of blocks.
			piece(model, Vector3.new(0.2, 0.25, 0.6), e * CFrame.new(0, 0.5, 0), MUMMY)
			piece(model, Vector3.new(0.2, 0.8, 0.25), e * CFrame.new(0, 0.1, 0.28), MUMMY)
			piece(model, Vector3.new(0.2, 0.25, 0.45), e * CFrame.new(0, -0.35, 0.05), MUMMY)
			piece(model, Vector3.new(0.18, 0.3, 0.3), e * CFrame.new(0, -0.55, -0.1), MUMMY_DARK) -- lobe
			piece(model, Vector3.new(0.16, 0.45, 0.3), e * CFrame.new(0.02, 0.1, 0.02), MUMMY_DARK) -- inner fold
		end
		piece(model, Vector3.new(1.4, 0.14, 0.3), c * CFrame.new(0, -0.75, 0), WRAP) -- tied together
	elseif id == "Legs" then
		for _, side in ipairs({ -1, 1 }) do
			local l = c * CFrame.new(side * 0.38, 0, 0) * CFrame.Angles(0, 0, side * 0.06)
			piece(model, Vector3.new(0.55, 1.2, 0.55), l * CFrame.new(0, 0.7, 0), MUMMY) -- thigh
			piece(model, Vector3.new(0.5, 0.3, 0.55), l * CFrame.new(0, 0.05, -0.05), BONE) -- knee
			piece(model, Vector3.new(0.45, 1.2, 0.45), l * CFrame.new(0, -0.65, 0), MUMMY) -- shin
			piece(model, Vector3.new(0.5, 0.25, 0.85), l * CFrame.new(0, -1.35, -0.2), MUMMY_DARK) -- foot
			for t = -1.5, 1.5 do
				piece(model, Vector3.new(0.1, 0.12, 0.16), l * CFrame.new(t * 0.11, -1.38, -0.68), MUMMY_DARK) -- toes
			end
			band(model, l * CFrame.new(0, 0.9, 0), 0.55, 0.55)
			band(model, l * CFrame.new(0, -0.4, 0), 0.45, 0.45)
		end
	else -- LeftArm / RightArm: bent at the elbow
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
		piece(model, Vector3.new(0.09, 0.3, 0.09), hand * CFrame.new(side * -0.32, -0.1, -0.05) * CFrame.Angles(0, 0, side * 0.6), MUMMY_DARK) -- thumb
		band(model, upper * CFrame.new(0, 0.3, 0), 0.5, 0.5)
		band(model, fore * CFrame.new(0, 0.2, 0), 0.42, 0.42)
		piece(model, Vector3.new(0.1, 0.8, 0.06), fore * CFrame.new(0.2, -0.2, 0.22) * CFrame.Angles(0.2, 0, 0.2), WRAP) -- loose strip
	end
	-- A floating gold halo over every relic.
	local halo = piece(model, Vector3.new(0.12, 2.2, 2.2), CFrame.new(at + Vector3.new(0, 1.9, 0)) * CFrame.Angles(0, 0, math.pi / 2), GOLD, Enum.PartType.Cylinder)
	halo.Name = "Halo"
	halo.Material = Enum.Material.Neon
	halo.Transparency = 0.3
	piece(model, Vector3.new(0.14, 1.7, 1.7), CFrame.new(at + Vector3.new(0, 1.9, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.PartType.Cylinder).Transparency = 1
end

local collect -- (defined below)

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
	-- A pillar of light you can see from far away.
	local beam = piece(model, Vector3.new(60, 1.6, 1.6), CFrame.new(ground + Vector3.new(0, 31, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.PartType.Cylinder)
	beam.Name = "Beam"
	beam.Material = Enum.Material.Neon
	beam.Transparency = 0.65
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 14
	light.Brightness = 1.5
	light.Parent = holder
	-- Golden motes drifting up from it.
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
		-- Nobody takes it: it goes back out into the desert somewhere else.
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

-- Put a part on a random spot (not one another part is already on).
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
	-- Never up a mountain or on top of a mesa: a spot whose ground is well
	-- above the desert floor is skipped (try the others first).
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

-- Bring a part that's lying out in the desert (nobody holding it) to a
-- spot, e.g. the race finish for the winner. Returns its id, or nil when
-- every part is held. It goes back out into the desert if nobody takes it.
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

---------------------------------------------------------------------------
-- Holding parts: boosts
---------------------------------------------------------------------------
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
	-- All of it: everyone hears about it.
	if #held[player].Ids >= #cfg.Parts then
		WorldFX:FireAllClients("CorpseComplete", { Player = player.UserId, Name = player.DisplayName, Character = character })
	end
end

-- Where a part is: { Holder = player } if someone carries it, or
-- { Relic = model } if it's lying in the world (nil if neither).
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

-- Dies (or leaves): their parts fall where they were.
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

-- After THE SAINT'S MIRACLE: the corpse leaves them; every part scatters.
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

-- For Stand-user NPCs (StandBots): take a part, and drop theirs when they die.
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
	-- The CORPSE MOVE goes through TuskService's request handler.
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

-- ======================================================================
-- MODULE: CrewService
-- ======================================================================
__modules["CrewService"] = function()
--[[
	CrewService  (ServerScriptService.SpinServer.CrewService)

	CREWS: band together with up to 3 friends (TuskConfig.Crews.MaxSize = 4).
	The client side is UI/CrewUI (the CREW button); remote "Crew".
	  * MAKE ONE: pick a name (filtered by Roblox's text filter) and a colour.
	    You lead it. Invite anyone in the server (they get ACCEPT / DECLINE),
	    kick, or leave (the next member leads when the leader goes).
	  * EVERYONE SEES IT: "[CREW NAME]" in the crew's colour over each
	    member's head.
	  * NO FRIENDLY FIRE: crewmates can't hurt each other (CombatAdapter
	    refuses a hit between two characters with the same CrewId).
	  * A SHARED BOUNTY POT: when a crewmate claims a bounty, everyone else
	    in the crew who's online gets a share on top (TuskConfig.Crews.Share).
	  * CREW CHAT: a chat box in the crew panel, only for the crew (every
	    message goes through Roblox's text filter, per reader).
	  * SAVED: your crew (its id, name, colour, and who's in it) is saved
	    with your data (DataService, the "Crew" attribute); when crewmates
	    are online together again they're back in the same crew.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local CrewService = {}
local cfg = TuskConfig.Crews or {}
local Remote
local crews = {} -- [id] = { Id, Name, Color (index), Leader (UserId), Members = { [UserId] = name } }
local invites = {} -- [player] = { [crewId] = expires }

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

-- Save it on every online member (DataService saves the "Crew" attribute).
local function save(crew)
	-- (String keys: JSON can't hold a table keyed by scattered numbers.)
	local members = {}
	for userId, name in pairs(crew.Members) do
		members[tostring(userId)] = name
	end
	local data = HttpService:JSONEncode({ Id = crew.Id, Name = crew.Name, Color = crew.Color, Leader = crew.Leader, Members = members })
	for _, p in ipairs(onlineMembers(crew)) do
		p:SetAttribute("Crew", data)
	end
end

-- The tag over their head, and the CrewId the combat check reads.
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

-- A crew name: 3 to 20 letters/numbers/spaces, through Roblox's filter.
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
		-- The next member (online first) leads.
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

-- CREW CHAT: filtered for each reader.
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

-- A crewmate claimed a bounty: everyone else in the crew online gets a share.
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

-- Back in the server: rejoin your saved crew (or bring it back).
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
		-- (The first member back brings it back, as it was saved.)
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
		-- (They were kicked while away.)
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
		-- (DataService loads the saved "Crew" attribute a moment after joining.)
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
			-- (Still in it: the crew just shows them offline.)
			task.defer(function()
				sync(crew)
			end)
		end
	end)
end

return CrewService
end

-- ======================================================================
-- MODULE: DataService
-- ======================================================================
__modules["DataService"] = function()
--[[
	DataService  (ServerScriptService.SpinServer.DataService)

	Saves each player's progress with DataStoreService, so it's still there
	next time they play:
	  * Cash and Bounties (leaderstats)
	  * the STABLE: every horse item they've bought (HorseOwned) and what
	    they have on (coat, mane, blanket, saddle, marking, socks)
	    and their horse's name
	  * Steel Ball Run records: best time (RaceBest) and wins (RaceWins)
	  * alternate outfits: KOs per character and the look chosen (OutfitKOs / OutfitChoice)
	  * their crew (Crew: its id, name, colour and members, as JSON)
	When: it loads when they join; it saves every AutosaveEvery seconds,
	when they leave, and when the server shuts down (BindToClose).
	Safety: if their data can't be loaded (DataStore down, or Studio without
	API access), nothing is saved for them that session, so a failed load can
	never wipe what they had. Saves use UpdateAsync, retried a few times.
	Studio: turn on Game Settings > Security > "Enable Studio Access to API
	Services" (the place must be published) to test saving in Studio.
	Settings: TuskConfig.Save.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local DataService = {}
local cfg = TuskConfig.Save or {}
local store
local loaded = {} -- [player] = true once their data has loaded (only then do we save)
local VERSION = 1

-- Player attributes that make up the stable.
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
		task.wait(attempt) -- 1 s, 2 s, ...
	end
	return false, lastErr
end

local function statsOf(player)
	local ls = player:FindFirstChild("leaderstats") or player:WaitForChild("leaderstats", 10)
	return ls and ls:FindFirstChild("Cash"), ls and ls:FindFirstChild("Bounties")
end

-- What we save for a player.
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
		Crew = (typeof(crew) == "string" and #crew < 4000) and crew or nil, -- (CrewService)
		Quest = typeof(player:GetAttribute("SpeedwagonQuest")) == "string" and player:GetAttribute("SpeedwagonQuest") or nil, -- (QuestService)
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
	-- Where they are in Speedwagon's quests (QuestService).
	if typeof(data.Quest) == "string" and #data.Quest < 500 then
		player:SetAttribute("SpeedwagonQuest", data.Quest)
	end
	-- Their crew (CrewService brings it back).
	if typeof(data.Crew) == "string" and #data.Crew < 4000 then
		player:SetAttribute("Crew", data.Crew)
	end
	-- Alternate outfits: KOs per character and the look chosen (OutfitService).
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
	-- An unpublished place can't use DataStores at all: don't even try (the
	-- call errors, and Studio's debugger stops on it).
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
	-- Autosave.
	task.spawn(function()
		while true do
			task.wait(cfg.AutosaveEvery or 120)
			for _, p in ipairs(Players:GetPlayers()) do
				task.spawn(DataService.save, p)
			end
		end
	end)
	-- Server shutting down: save everyone before it closes.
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

-- ======================================================================
-- MODULE: DefenseService
-- ======================================================================
__modules["DefenseService"] = function()
--[[
	DefenseService  (ServerScriptService.SpinServer.DefenseService)

	BLOCK and DASH for every character (players and Stand-user NPCs).
	  BLOCK (hold F): sets the "Blocking" attribute; CombatAdapter then cuts
	    damage, skips the stun and drains the guard bar (BlockMeter). Hits from
	    behind aren't blocked. Starting a block just before a hit lands is a
	    PERFECT BLOCK (no damage, the attacker is stunned). An empty guard bar
	    is a GUARD BREAK (stunned, can't block for a few seconds). Attacking or
	    dashing drops the block. The bar refills while you aren't blocking.
	  DASH (Q): a short burst in the direction you're moving, with a moment
	    you can't be hit. Two charges (chain them); each comes back after
	    DashCooldown. A dash cancels the recovery after an M1 hit. Dash
	    through an attack (it would have hit you) for a PERFECT DODGE: the
	    charge comes back, the attacker is slowed, you get ultimate meter and
	    your next hit within CounterTime does +40%. The server checks and
	    grants it; the player's own client moves them (smooth, replicates to
	    everyone). NPCs are moved by the server.
	Numbers: TuskConfig.Defense.
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local DefenseService = {}
local S -- TuskService
local cfg = TuskConfig.Defense or {}
local lastRelease = setmetatable({}, { __mode = "k" }) -- [character] = server time of the last block release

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
	-- Perfect blocks only count if this isn't block spam.
	character:SetAttribute("BlockCanParry", (t - (lastRelease[character] or -math.huge)) >= (cfg.ParryRetry or 0.6) or nil)
	if character:GetAttribute("BlockMeter") == nil then
		character:SetAttribute("BlockMeter", cfg.MaxMeter or 100)
	end
	character:SetAttribute(S.Adapter.Settings.BlockAttribute, true)
	S.Adapter.setMoveModifier(humanoid, "Block", cfg.BlockWalkSpeed or 0.45)
end

-- Dash charges per character: the server times each charge is ready again
-- (sorted). Shown to the HUD as DashReadyAt (next) and DashFullAt (all).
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

-- Busy only because of an M1's recovery? Then a dash may cancel it.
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
		-- Dash-cancel: the M1 recovery is over, the combo starts again.
		state.LockUntil = os.clock()
		state.M1LockUntil = nil
		state.Combo = 0
	end
	-- Use a charge: it comes back DashCooldown after the last one queued.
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
	-- NPCs have no client to move them: the server does it.
	if typeof(player) ~= "Instance" then
		-- (Sideways only, with a finite force: an NPC dashing into someone with
		-- infinite force used to launch them into the void.)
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

-- PERFECT DODGE: an attack that would have hit landed during the dash.
local function onPerfectDodge(character, attackerPlayer)
	local t = now()
	-- The dash charge comes back.
	if cfg.PerfectDodgeRefund ~= false then
		local list = chargeList(character)
		table.sort(list)
		list[#list] = math.min(list[#list], t)
		publishCharges(character, list)
	end
	-- The next hit within CounterTime lands harder.
	character:SetAttribute("CounterUntil", t + (cfg.CounterTime or 1.5))
	-- Ultimate meter (players and NPCs).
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
	-- The attacker stumbles: slowed for a moment.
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

-- Guard bars refill while not blocking.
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

-- ======================================================================
-- MODULE: DevilsPalmService
-- ======================================================================
__modules["DevilsPalmService"] = function()
--[[
	DevilsPalmService  (ServerScriptService.SpinServer.DevilsPalmService)

	THE DEVIL'S PALM. In the race, a place in the desert that moves: where
	the Saint's Corpse is found and where Stands awaken. Every few minutes
	(TuskConfig.DevilsPalm.Every) it opens somewhere new on open desert
	ground, far from the middle and from every town and landmark:
	  * a sunken basin ringed by giant curved stone FINGERS, like a hand
	    cupped over it, with bones in the sand and a glowing circle in the
	    middle; everyone is told it has appeared (WorldFX "DevilsPalm")
	  * a SAINT'S CORPSE part lying out in the desert is drawn into its middle
	    (CorpseService.summon)
	  * inside: the sand slows you, and ROCKS fall from the fingers
	    (a warning circle, then 9 damage where it lands)
	  * THE TRIAL: stay inside, alive, for 15 s in all and you're AWAKENED
	    (once per Palm): hit harder, take less, the ultimate charges faster
	    and jumps by 50 at once; and Johnny on Tusk Acts 1-3 awakens Tusk one
	    Act higher, as the corpse did for him
	  * after a few minutes it sinks back into the sand
	Numbers: TuskConfig.DevilsPalm. Damage multipliers are read by
	CombatAdapter (PalmAwakenUntil / PalmDamage / PalmResist) and TuskService
	(PalmUltGain).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local DevilsPalmService = {}
local cfg = TuskConfig.DevilsPalm or {}
local S
local rng = Random.new()
local palm -- { Model, Position, Until, Time = {[player] = seconds}, Done = {[player] = true}, Token }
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

---------------------------------------------------------------------------
-- Where: open desert ground (terrain, not a building or a landmark)
---------------------------------------------------------------------------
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
			-- (and nothing built within its reach)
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

---------------------------------------------------------------------------
-- The Palm: a sunken basin cupped by giant stone fingers
---------------------------------------------------------------------------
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
	-- The dark basin floor and its rim.
	local floor = part("Basin", Vector3.new(0.4, r * 2, r * 2), CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), SAND:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Sand, { CanCollide = false })
	floor.Shape = Enum.PartType.Cylinder
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		part("Rim", Vector3.new(6, 1.6 + (k % 3) * 0.6, 3), CFrame.new(at + Vector3.new(math.cos(a) * r, 0.6, math.sin(a) * r)) * CFrame.Angles(0, -a, 0.15 * (k % 2 == 0 and 1 or -1)), k % 2 == 0 and ROCK or ROCK_DARK, Enum.Material.Slate)
	end
	-- Five giant fingers rising from the rim and curling in over the basin; a thumb.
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
			-- a knuckle at each joint
			part("Knuckle", Vector3.new(thick * 1.15, thick * 0.6, thick * 1.15), cf * CFrame.new(0, len, 0), ROCK_DARK, Enum.Material.Slate, { CanCollide = false })
			cf = cf * CFrame.new(0, len, 0)
		end
		-- the claw at the tip
		part("Claw", Vector3.new(1.2 * scale, 3 * scale, 1.2 * scale), cf * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 1.2 * scale, 0), BONE, Enum.Material.Marble, { CanCollide = false })
	end
	-- Bones half-buried in the sand.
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
	-- The glowing circle in the middle.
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

---------------------------------------------------------------------------
-- The trial and the awakening
---------------------------------------------------------------------------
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
	-- Johnny: Tusk awakens one Act higher.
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

local slowed = setmetatable({}, { __mode = "k" }) -- [humanoid] = true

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
	-- A Saint's Corpse part is drawn into its middle.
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
	-- Rocks fall while it's open.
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

-- ======================================================================
-- MODULE: EmoteService
-- ======================================================================
__modules["EmoteService"] = function()
--[[
	EmoteService  (ServerScriptService.SpinServer.EmoteService)

	The JOJO POSE EMOTE WHEEL's server side: a player asks to pose (remote
	"Emote", an Id from TuskConfig.Emotes.List); if they're alive and not
	posing too often, every client is told to play it on their character
	(EmoteClient does the posing and the ゴゴゴ letters).
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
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

-- ======================================================================
-- MODULE: HorseModel
-- ======================================================================
__modules["HorseModel"] = function()
--[[
	HorseModel  (ReplicatedStorage.SpinShared.HorseModel)

	A blocky racehorse for the Steel Ball Run, built from parts (no uploads):
	a long body, an arched neck with a mane, a head with a white blaze, ears
	and a dark muzzle, a swishing tail, four legs with white socks and
	hooves, and full tack: a red saddle blanket, a brown saddle with a horn,
	stirrups and reins.

	HorseModel.build(coat, mane, opts) -> model (PrimaryPart "Body", facing
	-Z, body centre at the origin, hooves 3.85 studs below it, the top of
	the saddle SaddleTop above it). opts (all optional):
	  Width     body width (default 1.9: slim, so a rider's legs go round it)
	  Blanket   saddle blanket colour      Saddle  saddle / tack colour
	  Material  coat material (e.g. Metal for the Golden Steed)
	  Socks     sock colour (false: no socks)
	The server builds race and ride horses; the shop builds a preview. Every limb is
	joined to the body with a Weld; clients animate the gallop by changing
	those welds' C0 (RaceClient). Each animated part carries attributes:
	  Joint (Vector3, where it pivots on the body) and Drop (studs from the
	  pivot down to the part's centre).
]]

local HorseModel = {}
HorseModel.HoofDepth = 3.85 -- studs from the body centre down to the ground
HorseModel.SaddleTop = 1.37 -- studs from the body centre up to the top of the saddle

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

-- A part that swings round a joint on the body (legs, tail, neck).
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
	local k = W / 2.2 -- how much narrower than the old 2.2-wide body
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
	-- Rounded barrel: chest and rump blocks, a belly.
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

	-- Neck (arched forward), mane along its top, head.
	local neck = jointed(model, body, "Neck", Vector3.new(1.1, 2.6, 1.3), coat, Vector3.new(0, 0.6, -2.6), -1.1, -0.55)
	weld(model, neck, "Mane", Vector3.new(0.35, 2.6, 0.5), mane, CFrame.new(0, 0.05, 0.6))
	local head = weld(model, neck, "Head", Vector3.new(1.0, 1.0, 2.1), coat, CFrame.new(0, 1.35, -0.75) * CFrame.Angles(-0.35, 0, 0))
	weld(model, head, "Muzzle", Vector3.new(0.92, 0.75, 0.6), shade, CFrame.new(0, -0.12, -1.2))
	-- Face marking.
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
		-- Bridle straps.
		weld(model, head, "Bridle", Vector3.new(0.04, 0.9, 0.08), leather, CFrame.new(side * 0.52, 0.1, 0.1), leatherMaterial)
	end
	weld(model, head, "Noseband", Vector3.new(1.0, 0.1, 0.1), leather, CFrame.new(0, -0.05, -0.85), leatherMaterial)

	-- Tail.
	local tail = jointed(model, body, "Tail", Vector3.new(0.5, 2.3, 0.5), mane, Vector3.new(0, 0.7, 2.85), 1.1, -0.55)
	weld(model, tail, "TailTip", Vector3.new(0.6, 0.6, 0.6), mane, CFrame.new(0, -1.2, 0.05))

	-- Legs: thigh-to-hoof, socks by style, hooves.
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

	-- Tack: blanket, saddle with a horn, stirrups, reins.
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

-- The horse a stable selection describes (used by the server and the shop's
-- preview, so they always match). cat = TuskConfig.Horses; sel = { Coat,
-- Mane, Blanket, Saddle, Marking, Socks }.
-- Returns coat colour, mane colour, opts for HorseModel.build.
local function pick(list, id)
	for _, item in ipairs(list or {}) do
		if item.Id == id then
			return item
		end
	end
	return (list or {})[1]
end

-- A player's stable selection, from their attributes (HorseCoat, HorseMane,
-- HorseBlanket, HorseSaddle, HorseMarking, HorseSocks).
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

-- ======================================================================
-- MODULE: JohnnyOutfit
-- ======================================================================
__modules["JohnnyOutfit"] = function()
--[[
	JohnnyOutfit  (ServerScriptService.SpinServer.JohnnyOutfit)

	Gives a character Johnny Joestar's look while they play him (Tusk, Acts
	1-4), built from blocky parts (no catalog asset ids), matched to his art:
	  * a light-blue knit cap covered in pink stars, a gold horseshoe on the
	    front with a black horse head inside it, little frayed tips
	  * wavy blond hair to his shoulders
	  * a lavender scarf round his neck
	  * a light-blue top with a black V across the chest, a purple star
	    patch on the sleeve, sleeves pushed up to lavender cuffs at the elbow,
	    bare forearms and black wristbands
	  * light-blue trousers covered in pink stars
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local JohnnyOutfit = {}
JohnnyOutfit.Act = 1 -- (any Tusk Act: 1-4)

local OutfitVariants = __require("OutfitVariants")
local WHO = "Johnny" -- (for its alternate looks)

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

-- Little pink stars (a diamond and a cross) scattered over one face.
local function stars(part, outfit, faceCF, w, h, count, seed)
	for i = 1, count do
		local u = ((i * 37 + seed * 17) % 100) / 100 - 0.5
		local v = ((i * 59 + seed * 31) % 100) / 100 - 0.5
		local cf = faceCF * CFrame.new(u * w * 0.85, v * h * 0.85, 0)
		piece(part, outfit, "Star", Vector3.new(0.12, 0.12, 0.03), C.Star, cf * CFrame.Angles(0, 0, math.pi / 4))
		piece(part, outfit, "Star", Vector3.new(0.2, 0.05, 0.03), C.Star, cf)
	end
end

-- Stars all round a box laid over a part.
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
	-- Wavy blond hair down to the shoulders.
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Hair", Vector3.new(0.18 * s, 1.0 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.3 * s, 0.06 * s))
		piece(head, outfit, "HairWave", Vector3.new(0.22 * s, 0.3 * s, head.Size.Z * 0.5), C.HairDark, CFrame.new(side * (w + 0.12 * s), -0.75 * s, 0.1 * s) * CFrame.Angles(0, 0, side * 0.3))
	end
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.3 * s, 1.0 * s, 0.22 * s), C.Hair, CFrame.new(0, -0.4 * s, d + 0.1 * s))
	piece(head, outfit, "Bangs", Vector3.new(head.Size.X * 0.5, 0.18 * s, 0.1 * s), C.Hair, CFrame.new(0.15 * s, h - 0.42 * s, -d - 0.03 * s) * CFrame.Angles(0, 0, -0.25))
	-- The knit cap, pulled down low, with a folded band and little frayed tips.
	local capSize = Vector3.new(head.Size.X + 0.2 * s, 0.75 * s, head.Size.Z + 0.2 * s)
	local capCF = CFrame.new(0, h - 0.12 * s, 0.02 * s)
	piece(head, outfit, "Cap", capSize, C.Cap, capCF)
	piece(head, outfit, "CapTop", Vector3.new(head.Size.X * 0.8, 0.2 * s, head.Size.Z * 0.8), C.Cap, CFrame.new(0, h + 0.34 * s, 0.04 * s))
	piece(head, outfit, "CapBand", Vector3.new(head.Size.X + 0.26 * s, 0.18 * s, head.Size.Z + 0.26 * s), C.CapShade, CFrame.new(0, h - 0.42 * s, 0.02 * s))
	starry(head, outfit, capSize, capCF, 3, 4)
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "CapTip", Vector3.new(0.1 * s, 0.3 * s, 0.1 * s), C.CapShade, CFrame.new(side * (w + 0.02 * s), h + 0.24 * s, 0.2 * s) * CFrame.Angles(0, 0, side * -0.5))
	end
	-- Gold horseshoe on the front, opening upward, a black horse head inside.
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
		-- Lavender scarf round the neck.
		piece(upper, outfit, "Scarf", Vector3.new(s.X * 0.62, 0.34, s.Z + 0.22), C.Scarf, CFrame.new(0, top + 0.1, 0))
		piece(upper, outfit, "ScarfDrape", Vector3.new(0.5, 0.36, 0.08), C.Scarf, CFrame.new(0.1, top - 0.14, front - 0.06))
		-- The black V across the chest (and a matching one at the back).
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
	-- Sleeves pushed up to the elbow (lavender cuffs), bare forearms, black wristbands.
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
				-- Bare forearm (covers whatever shirt the avatar wears).
				local fh = tall and as.Y * 0.45 or as.Y
				piece(arm, outfit, "Skin", Vector3.new(as.X + 0.04, fh, as.Z + 0.04), skin, CFrame.new(0, -as.Y / 2 + fh / 2, 0))
				piece(arm, outfit, "Wristband", Vector3.new(as.X + 0.12, 0.3, as.Z + 0.12), C.Band, CFrame.new(0, -as.Y / 2 + 0.25, 0))
			end
		end
	end
	-- Light-blue trousers covered in pink stars.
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

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function JohnnyOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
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
	-- A different look chosen: rebuild in it.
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
	-- Stand-user NPCs (StandBots) wear the outfit too.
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

-- ======================================================================
-- MODULE: NPCService
-- ======================================================================
__modules["NPCService"] = function()
--[[
	NPCService  (ServerScriptService.SpinServer.NPCService)

	Turns the markers in workspace.SBRMap.NPCSpawns (made by SBRMapBuilder)
	into living NPCs:
	  * R15 characters with role-based outfits colours and a name tag
	  * "Talk" ProximityPrompt: cycles through that NPC's lines
	  * Racers jog the track waypoints; others wander near home
	  * occasional ambient lines to nearby players
	  * respawn if they fall out of the world
	NPCs carry the IFrames attribute, so no attack can hurt them, and an
	"NPC" attribute so other systems can recognise them.
	Does nothing if the map isn't in the place.
]]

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
		humanoid:MoveTo(model.HumanoidRootPart.Position) -- stop and chat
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
		model:PivotTo(CFrame.new(npc.Home)) -- fell out of the world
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

-- Ambient line from an NPC close to a player, every so often.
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
			return -- no map in this place: nothing to do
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
		-- One shared low-frequency loop for all NPC brains (no per-NPC Heartbeat).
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

-- ======================================================================
-- MODULE: Net
-- ======================================================================
__modules["Net"] = function()
--[[
	Net  (ReplicatedStorage.SpinShared.Net)

	Creates (server) or waits for (client) the RemoteEvents used by the
	Spin system. All remotes live in ReplicatedStorage.SpinRemotes.

	SpinRequest : client -> server  ("Start" | "Release", aimDirection | "Cancel")
	SpinFX      : server -> client  (eventName, payloadTable)
	              Also carries shared events: ProjectileSpawn/End, Hit, Damage.
	TuskRequest : client -> server  (action, ...)  see TuskService
	TuskFX      : server -> client  (eventName, payloadTable)
	WorldFX     : server -> client  map / NPC events (NPCSay)
	Bounty      : both ways         bounty board (open / accept / tracker)
	Race        : both ways         the Steel Ball Run horse race (join / leave / standings)
]]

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

-- ======================================================================
-- MODULE: OutfitService
-- ======================================================================
__modules["OutfitService"] = function()
--[[
	OutfitService  (ServerScriptService.SpinServer.OutfitService)

	ALTERNATE OUTFITS (the looks are in SpinShared.OutfitVariants).
	  * counts KOs per character: whoever lands the hit that drops someone
	    gets a KO for the character they're playing
	  * the counts and the look chosen for each character are player
	    attributes "OutfitKOs" / "OutfitChoice" (JSON), saved by DataService
	  * the client asks for a look over the "Outfit" remote; if it's
	    unlocked, the character gets the attribute "OutfitVariant", and every
	    outfit module rebuilds itself in that look
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Shared = nil -- (bundled: modules are inlined)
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

-- Put the chosen look for whoever they're playing on their character.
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
	-- A new look unlocked?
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
	-- KOs: the hit that drops them.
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
	-- Keep the look in step with whoever they play.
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

-- ======================================================================
-- MODULE: OutfitVariants
-- ======================================================================
__modules["OutfitVariants"] = function()
--[[
	OutfitVariants  (ReplicatedStorage.SpinShared.OutfitVariants)

	ALTERNATE OUTFITS. Every character's outfit can be worn in other looks,
	unlocked by knockouts with that character (OutfitService counts them
	and saves them):
	  CLASSIC   the normal look (always)
	  MIDNIGHT  dark navy and steel               5 KOs
	  (a hand-made look for some characters)     10 KOs
	  GILDED    gold and ivory                    15 KOs
	  REQUIEM   violet and silver                 30 KOs
	How it works: an outfit module builds from its colour table C; while it
	builds, OutfitVariants.push(C, who, character) swaps C's colours for the
	chosen look (skin, eyes and lips stay) and the returned function puts
	them back. The look chosen is the character attribute "OutfitVariant".
]]

local OutfitVariants = {}

OutfitVariants.Generic = {
	{ Id = "Classic", Name = "CLASSIC", Need = 0, Swatch = Color3.fromRGB(200, 190, 170) },
	{ Id = "Midnight", Name = "MIDNIGHT", Need = 5, Transform = "midnight", Swatch = Color3.fromRGB(40, 50, 90) },
	{ Id = "Gilded", Name = "GILDED", Need = 15, Transform = "gilded", Swatch = Color3.fromRGB(230, 190, 80) },
	{ Id = "Requiem", Name = "REQUIEM", Need = 30, Transform = "requiem", Swatch = Color3.fromRGB(150, 90, 210) },
}

local rgb = Color3.fromRGB
-- Hand-made looks: only the listed colours change.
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

-- Every look for a character, in unlock order.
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

-- A hue near `target`, keeping a little of the original's variety.
local function aroundHue(h, target)
	return (target + ((h * 7) % 1 - 0.5) * 0.05) % 1
end

function OutfitVariants.transform(kind, c)
	local h, s, v = c:ToHSV()
	local white = v > 0.78 and s < 0.25
	if kind == "midnight" then
		if white then
			return Color3.fromHSV(0.6, 0.12, 0.72) -- whites become steel
		end
		return Color3.fromHSV(aroundHue(h, 0.62), math.clamp(s * 0.5 + 0.35, 0, 1), math.clamp(v * 0.45 + 0.08, 0, 1))
	elseif kind == "gilded" then
		if white then
			return Color3.fromHSV(0.12, 0.12, 0.97) -- whites become ivory
		end
		return Color3.fromHSV(aroundHue(h, 0.12), math.clamp(s * 0.5 + 0.4, 0, 1), math.clamp(v * 0.7 + 0.28, 0, 1))
	elseif kind == "requiem" then
		if white then
			return Color3.fromHSV(0.7, 0.05, 0.86) -- whites become silver
		end
		return Color3.fromHSV(aroundHue(h, 0.76), math.clamp(s * 0.6 + 0.3, 0, 1), math.clamp(v * 0.8 + 0.05, 0, 1))
	end
	return c
end

-- Swap C's colours for the chosen look; returns the function that puts them back.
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

-- ======================================================================
-- MODULE: ProjectileService
-- ======================================================================
__modules["ProjectileService"] = function()
--[[
	ProjectileService  (ServerScriptService.SpinServer.ProjectileService)

	Server-simulated projectiles. The server owns position, collision and
	hits; clients only draw a matching visual (told via SpinFX
	"ProjectileSpawn" / "ProjectileEnd"). No physics parts are created on
	the server, so many projectiles at once stay cheap.

	Reusable for nails, wrecking balls, etc.:
		ProjectileService.fire(owner, {
			Kind = "SteelBall", Origin = Vector3, Direction = unit Vector3,
			Speed = 120, Radius = 1, Range = 150,
			Visual = { ...any data the client effect needs... },
			OnHit = function(targetCharacter, position, projectile) end,
		})
]]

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
	-- Tell OnEnd why it stopped: hit a character, hit a wall/ground, or ran out of range.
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

-- Point-blank check: Spherecast misses parts already inside the start sphere.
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

---------------------------------------------------------------------------
-- Stopped time (The World): a zone where projectiles hang in the air. Other
-- people's projectiles stop the moment they're inside; the zone owner's own
-- stop once they've flown OwnFreezeAfter studs. They all fly on when the
-- zone ends. Clients are told ("ProjectileFreeze" / "ProjectileResume") with
-- each projectile's flight time so the visuals stop and restart in step.
---------------------------------------------------------------------------
ProjectileService.OwnFreezeAfter = 5
local zones = {} -- [token] = { Center, Radius, Owner }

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
		OnEnd = spec.OnEnd, -- function(position, normal, hitCharacter, projectile): always called once
		-- (projectile.HitWall is true when it stopped on a wall / the ground)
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
			continue -- hanging in stopped time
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
						ignore(p, character) -- ally / i-frames / dead: pass through
					end
				else
					finish(p, result.Position, result.Normal, nil) -- wall / ground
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

-- ======================================================================
-- MODULE: QuestService
-- ======================================================================
__modules["QuestService"] = function()
--[[
	QuestService  (ServerScriptService.SpinServer.QuestService)

	ROBERT E. O. SPEEDWAGON, the quest giver. He stands by the bounty
	board in his bowler hat (the scar across his face, the striped shirt
	under an open vest, the white scarf). Talk to him (E) and he gives you
	his quests, one after another (TuskConfig.Quests.Speedwagon):
	  accept one -> do it (the tracker on screen counts it) -> go back to
	  him -> TURN IN for the reward -> the next one.
	Quest goals come from what you already do in the game: damage dealt,
	Stand users taken down, perfect blocks and dodges, bounties claimed,
	players taken down, boss raids cleared. (BountyService's job counters
	call QuestService.progress; RaidService calls it on a victory.)
	Progress is saved with your data (the "SpeedwagonQuest" attribute).
	Client: UI/QuestUI. Remote: "Quest".
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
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

---------------------------------------------------------------------------
-- Each player's place in the chain: { I = quest number, P = progress, A = accepted }
---------------------------------------------------------------------------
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

-- Something counted towards a quest goal ("Damage", "NPCKills", ...).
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
	-- Close enough to him to hand it in.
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

---------------------------------------------------------------------------
-- Speedwagon himself
---------------------------------------------------------------------------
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
	-- The bowler hat (with the blade in its brim), the hair under it.
	add("Head", "HatCrown", Vector3.new(1.05, 0.62, 1.05), CFrame.new(0, 0.82, 0), C.Hat, Enum.Material.Fabric, Enum.PartType.Ball)
	add("Head", "HatBrim", Vector3.new(1.75, 0.1, 1.75), CFrame.new(0, 0.56, 0), C.Hat, Enum.Material.Fabric)
	add("Head", "HatBand", Vector3.new(1.08, 0.14, 1.08), CFrame.new(0, 0.66, 0), C.HatBand, Enum.Material.Fabric)
	add("Head", "HatBlade", Vector3.new(1.8, 0.03, 0.12), CFrame.new(0, 0.6, -0.84), C.Blade, Enum.Material.Metal)
	add("Head", "Hair", Vector3.new(1.24, 0.5, 0.4), CFrame.new(0, 0.2, 0.5), C.Hair, Enum.Material.Fabric)
	-- The scar across his face.
	add("Head", "Scar", Vector3.new(0.06, 0.7, 0.04), CFrame.new(-0.18, 0.05, -0.61) * CFrame.Angles(0, 0, 0.6), C.Scar)
	-- Striped shirt, open vest, white scarf.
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

-- Where he stands: by the bounty board (or the map's spawn, or the origin).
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
	model:SetAttribute("IFrames", true) -- (nobody can hurt him)
	model:SetAttribute("NoBounty", true)
	model:SetAttribute("QuestGiver", "Speedwagon")
	local root = model:FindFirstChild("HumanoidRootPart")
	model:PivotTo(standSpot() + Vector3.new(0, 3, 0))
	if root then
		root.Anchored = true
	end
	dress(model)
	-- A quest marker over his head (a gold "!", or "?" when you've done it).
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
	-- (Wait for the map and the bounty board to be built first.)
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

-- ======================================================================
-- MODULE: RaceMap
-- ======================================================================
__modules["RaceMap"] = function()
--[[
	RaceMap  (ServerScriptService.SpinServer.RaceMap)

	A whole separate, GIANT world just for the Steel Ball Run, built far
	away from the main map (TuskConfig.Race.Map.Origin) when the server
	starts. About 12,000 studs of trail through the nine stages of the real
	race, each with its own scenery:
	  1 SAN DIEGO BEACH    sand, the ocean, palms, a grandstand at the start
	  2 ARIZONA DESERT     red sand, layered mesas, cacti, rocks, bones
	  3 ROCKY MOUNTAINS    a pass between snow-capped peaks, pines, boulders
	  4 GREAT PLAINS       grass, wheat fields, farmhouses, barns, windmills
	  5 MISSISSIPPI RIVER  a wide river, a long covered bridge, a riverboat
	  6 LAKE MICHIGAN      a great lake, a lighthouse, docks and sailboats
	  7 PHILADELPHIA       cobbled street, brick rows, the clock tower
	  8 NEW JERSEY         deep forest, log cabins
	  9 NEW YORK           an avenue of skyscrapers to the finish at the church
	The trail is laid down first (a dirt road on a band of the stage's
	ground); every bit of scenery is kept well back from it, so nothing ever
	blocks the route. Water slows riders (RaceMap.inWater); invisible walls
	keep everyone on the map. The race (RaceService) teleports riders here
	for the stages and back to the main map's spawn afterwards.
	Built in batches with short waits, so the server never hitches.
]]

local RaceMap = {}

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local cfg = (TuskConfig.Race and TuskConfig.Race.Map) or {}
local ORIGIN = cfg.Origin or Vector3.new(6000, 0, 0)
local rng = Random.new(cfg.Seed or 1907)

RaceMap.ready = false
RaceMap.building = false
local folder
local made = 0

-- The route: each stage's corners (relative to the origin). Gates are put
-- along it every GateEvery studs.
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

local segments = {} -- every leg of the route: { A, B } (Vector2, relative)
local water = {} -- { CFrame, Size } boxes (relative) that slow riders

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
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
	p.CastShadow = false -- (small decorations: cheaper to draw)
	return p
end

local function model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent or folder
	return m
end

-- Distance (flat) from a relative point to the nearest leg of the route.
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

-- Which stage's trail is nearest to a point (for colouring the ground).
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

-- A random spot beside a stage's route, between `near` and `far` studs out,
-- never closer than `clear` studs to ANY part of the route.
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

---------------------------------------------------------------------------
-- Ground, road, walls
---------------------------------------------------------------------------
local function buildGround()
	local f = model("Ground")
	for si, st in ipairs(STAGES) do
		local g = GROUND[st.Theme]
		for i = 1, #st.Path - 1 do
			local a, b = v2(st.Path[i]), v2(st.Path[i + 1])
			local mid = (a + b) / 2
			local len = (b - a).Magnitude
			local cf = CFrame.lookAt(world(mid.X, -1, mid.Y), world(b.X, -1, b.Y))
			-- The dirt road, with paler packed edges.
			local roadCf = CFrame.lookAt(world(mid.X, 0.1, mid.Y), world(b.X, 0.1, b.Y))
			part(f, Vector3.new(ROAD_WIDTH, 0.2, len + 2), roadCf, ROAD, Enum.Material.Ground)
			for _, side in ipairs({ -1, 1 }) do
				deco(f, Vector3.new(2.4, 0.22, len + 2), roadCf * CFrame.new(side * (ROAD_WIDTH / 2 - 1.2), 0.01, 0), ROAD:Lerp(g[1], 0.5), Enum.Material.Ground)
				-- Wheel ruts down the middle.
				deco(f, Vector3.new(1.2, 0.22, len), roadCf * CFrame.new(side * 3.5, 0.015, 0), ROAD:Lerp(Color3.new(0, 0, 0), 0.18), Enum.Material.Ground)
			end
			local bend = part(f, Vector3.new(0.2, ROAD_WIDTH, ROAD_WIDTH), CFrame.new(world(b.X, 0.1, b.Y)) * CFrame.Angles(0, 0, math.pi / 2), ROAD, Enum.Material.Ground)
			bend.Shape = Enum.PartType.Cylinder
			table.insert(segments, { A = a, B = b, Stage = si })
		end
	end
	-- The whole world's ground, in tiles, each coloured like the stage whose
	-- trail is nearest (with a little natural variation): sand by the sea, red
	-- desert, grey rock, green plains, cobbles, forest floor, city concrete.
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

---------------------------------------------------------------------------
-- Scenery pieces
---------------------------------------------------------------------------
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
	-- Bands of windows.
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

-- A crowd stand: tiered benches with little blocky spectators.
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
	-- (Relative CFrame -> world.) Water is a solid sheet a hair above the
	-- ground; riders in it are slowed (RaceMap.inWater).
	local cf = CFrame.new(ORIGIN) * cfRel
	part(folder, size, cf, WATER, Enum.Material.Glass, { Transparency = 0.15, Reflectance = 0.2, CanCollide = false, CanQuery = false })
	table.insert(water, { CF = cfRel, Size = size })
end


---------------------------------------------------------------------------
-- More scenery pieces (for a fuller, livelier world)
---------------------------------------------------------------------------
local HILL = {
	Beach = Enum.Material.Sand, Desert = Enum.Material.Sandstone, Rockies = Enum.Material.Rock, Plains = Enum.Material.Grass,
	River = Enum.Material.Grass, Lake = Enum.Material.Grass, Town = Enum.Material.Grass, Forest = Enum.Material.LeafyGrass, City = Enum.Material.Grass,
}

-- A gentle rolling hill / dune of terrain (low, wide, never near the trail).
local function hill(p, theme)
	local r = rng:NextNumber(45, 95)
	workspace.Terrain:FillBall(world(p.X, -r * 0.78, p.Y), r, HILL[theme] or Enum.Material.Grass)
	pause()
end

-- The mountains all round the world's edge, so it never just stops.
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
	-- (Not along the beach and the lake: there the water runs to the horizon.)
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
	-- Rolling hills and dunes inside each region.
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

-- A rail fence beside a stretch of road (both sides), posts every 12 studs.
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

-- Sidewalks either side of a town / city street.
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

-- A little crowd of spectators.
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

-- A big wooden welcome arch over the road at a stage start: the stage's
-- name on it, flags on top, a line of bunting, and spectators either side.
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
	-- Bunting: little coloured flags strung across under the board.
	for k = 0, 9 do
		local x = -span / 2 + 2 + k * (span - 4) / 9
		local flag = deco(m, Vector3.new(1.6, 1.8, 0.1), cf * CFrame.new(x, 15.2 - math.sin(k / 9 * math.pi) * 1.5, 0) * CFrame.Angles(0, 0, math.pi / 4), Color3.fromHSV((k * 0.13) % 1, 0.7, 0.95), Enum.Material.Fabric)
		flag.Size = Vector3.new(1.4, 1.4, 0.1)
	end
	local side = Vector2.new(-dir.Y, dir.X)
	crowd(at + side * (span / 2 + 9) - dir * 8, -side, 9)
	crowd(at - side * (span / 2 + 9) - dir * 8, side, 9)
end

---------------------------------------------------------------------------
-- The stages' scenery
---------------------------------------------------------------------------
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
	-- 1 SAN DIEGO BEACH: the ocean to the south, palms, the start grandstands.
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
	-- 2 ARIZONA DESERT: mesas, cacti, rocks, a few bones.
	scatter(2, 12, 110, 300, 100, mesa)
	scatter(2, 50, 30, 220, 26, cactus)
	scatter(2, 30, 30, 260, 26, function(p)
		rock(p, nil, Color3.fromRGB(176, 120, 80))
	end)
	-- 3 ROCKY MOUNTAINS: snow-capped peaks either side of the pass, pines, boulders.
	scatter(3, 14, 200, 380, 190, mountain)
	scatter(3, 60, 30, 190, 28, pine)
	scatter(3, 20, 30, 160, 26, function(p)
		rock(p, rng:NextNumber(6, 14), Color3.fromRGB(120, 120, 124))
	end)
	-- 4 GREAT PLAINS: wheat, farms, barns, windmills.
	scatter(4, 16, 60, 260, 50, wheat)
	scatter(4, 6, 60, 220, 50, function(p)
		house(p, Color3.fromRGB(230, 222, 200), Color3.fromRGB(110, 60, 40))
	end)
	scatter(4, 5, 60, 220, 50, function(p)
		house(p, Color3.fromRGB(170, 40, 36), Color3.fromRGB(70, 60, 56), 28, 20, 16)
	end)
	scatter(4, 6, 50, 240, 45, windmill)
	-- 5 MISSISSIPPI RIVER: a wide river across the route, the bridge over it, a riverboat.
	do
		local a, b = v2(STAGES[5].Path[2]), v2(STAGES[5].Path[3])
		local cross = a:Lerp(b, 0.5)
		local dir = (b - a).Unit
		local riverDir = Vector2.new(-dir.Y, dir.X)
		local cf = CFrame.lookAt(Vector3.new(cross.X, 0.05, cross.Y), Vector3.new(cross.X + riverDir.X, 0.05, cross.Y + riverDir.Y))
		waterBox(cf, Vector3.new(80, 0.2, 1400))
		-- The covered bridge (the road runs straight over it: no slowdown on it).
		local bcf = CFrame.lookAt(world(cross.X, 0, cross.Y), world(cross.X + dir.X, 0, cross.Y + dir.Y))
		local m = model("Bridge")
		part(m, Vector3.new(30, 1, 110), bcf * CFrame.new(0, 0.6, 0), Color3.fromRGB(130, 90, 56), Enum.Material.WoodPlanks)
		for _, x in ipairs({ -14.5, 14.5 }) do
			deco(m, Vector3.new(1, 10, 110), bcf * CFrame.new(x, 6, 0), Color3.fromRGB(170, 50, 40), Enum.Material.WoodPlanks)
		end
		deco(m, Vector3.new(32, 1, 112), bcf * CFrame.new(0, 13, 0), WOOD_DARK, Enum.Material.WoodPlanks)
		RaceMap.BridgeCF = bcf
		-- A paddle steamer moored downstream.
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
	-- 6 LAKE MICHIGAN: a great lake to the west, a lighthouse, docks, sailboats.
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
	-- 7 PHILADELPHIA: brick rows along the street, lamp posts, the clock tower.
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
	-- 8 NEW JERSEY: deep forest and log cabins.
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
	-- 9 NEW YORK: an avenue of skyscrapers, then the church at the finish.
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
	-- Livelier stages.
	-- Beach: huts, a pier into the sea, white surf along the shore.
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
	-- Desert: tumbleweeds, wagon wrecks, rock arches.
	scatter(2, 25, 30, 220, 26, tumbleweed)
	scatter(2, 4, 50, 200, 45, wagon)
	scatter(2, 3, 90, 260, 80, rockArch)
	-- Plains: cattle, hay bales, rail fences along the road.
	scatter(4, 30, 40, 240, 34, cow)
	scatter(4, 24, 30, 220, 26, hayBale)
	-- Lake shore: a pebble beach along the water, cabins.
	deco(model("Shore"), Vector3.new(40, 0.3, 1200), CFrame.new(world(240, 0.12, 2860)), Color3.fromRGB(196, 186, 160), Enum.Material.Pebble)
	scatter(6, 4, 60, 200, 50, function(p)
		if p.X > 300 then
			house(p, Color3.fromRGB(130, 90, 56), Color3.fromRGB(70, 50, 36), 18, 14, 10)
		end
	end)
	-- Fences, sidewalks, street furniture along the road.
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
		-- A welcome arch over the road at every stage start.
		local a, b = stageFrom(si)
		local dir = (b - a).Unit
		local name = (TuskConfig.Race and TuskConfig.Race.Stages and TuskConfig.Race.Stages[si] and TuskConfig.Race.Stages[si].Name) or st.Theme
		stageArch(a + dir * 14, dir, "STAGE " .. si .. ": " .. name, si)
	end
	-- Spectators along the final avenue in New York.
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

---------------------------------------------------------------------------
-- Public
---------------------------------------------------------------------------
-- Is a world position in water (and not on the bridge)?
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

-- Is a world position on the race map at all?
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

-- The stages for RaceService: { Name, Tagline, Start, Gates } with
-- positions relative to RaceMap.origin(), a gate every GATE_EVERY studs.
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

-- The length of the whole route (studs).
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

-- ======================================================================
-- MODULE: RaceService
-- ======================================================================
__modules["RaceService"] = function()
--[[
	RaceService  (ServerScriptService.SpinServer.RaceService)

	THE STEEL BALL RUN: a horse race round the map, every 10 minutes, and
	your own horse (M) to ride anywhere the rest of the time.
	  * ENTRY: every Race.Every seconds entry opens for EntryTime seconds.
	    Everyone gets a banner with a JOIN button (or press E at the
	    starting grid). The numbered gates go up round the course.
	  * START: riders line up 4 abreast inside the map's fenced race track,
	    behind its START arch, on their own horse (coat and blanket from the
	    STABLE) with its hooves on the ground, held for the countdown.
	    NPC JOCKEYS (Race.NPCRacers) line up with them.
	  * THE RACE MAP (RaceMap, TuskConfig.Race.Map): a whole separate giant
	    world for the race, built when the server starts. When the race
	    starts everyone is taken there; afterwards they're brought back to
	    the main map's spawn. You still JOIN on the main map (button, or E at
	    the start of the main map's race track).
	  * THE RACE is run in STAGES like the real Steel Ball Run (TuskConfig.
	    Race.Stages): 1 San Diego Beach, 2 Arizona Desert, 3 Rocky Mountains,
	    4 Great Plains, 5 Mississippi River, 6 Lake Michigan, 7 Philadelphia,
	    8 New Jersey, 9 New York. Each stage is its own race: everyone lines
	    up where the last stage ended, 3-2-1-GO, then ride to its FINISH line
	    (NO checkpoints: ride any way you like; positions are measured
	    along the road, so a SHORTCUT really gains you ground). Placings
	    score points (StagePoints); after the last stage the most points
	    wins (ties: less total time). Between stages there's a short rest
	    with the stage results and the overall points.
	  * FIGHTING: none in the first stage (RacePeace on every racer: no one
	    can hurt anyone). From the second stage on you can fight, dash,
	    block and use your Stand on horseback. Going down puts you out.
	    NPC jockeys: 3 DEFENDERS never start a fight but whip back whoever
	    hits them (players included); BRAWLERS pick fights with other
	    jockeys (never with players unless a player hits them first).
	  * OBSTACLES on every stage: boulders, fallen trees and broken wagons
	    over part of the road (ride round; hit one and you stumble), CREEKS
	    across it (jump off the little ramp, or splash through slowly), log
	    hurdles, and SHORTCUTS across the bends: a narrow track with a gap
	    to jump off a ramp (fall short into the quicksand and you're slowed).
	    Jockeys ride round the obstacles and jump the creeks (now and then
	    they misjudge one).
	  * GALLOP (hold Shift): faster, but it uses your horse's stamina; run
	    it dry and the horse is WINDED for a while. CARROT crates on each
	    leg refill stamina (with a burst of speed). LOG HURDLES across the
	    course: jump them or stumble. Lost? H puts you back on the road where
	    you'd got to (held a few seconds). Every rider shows on a progress strip.
	  * RECORDS: split times at each gate; your best time and wins are
	    saved (player attributes RaceBest / RaceWins, saved by DataService)
	  * PRIZES: Cash for the top 3 players (and a little for every
	    finisher); a Saint's Corpse part appears at the finish for a winning
	    player. Finishers keep their horse to ride on.
	  * YOUR HORSE (M): call it, ride it anywhere, press M again to get off
	    (not during a race you're in; the race gives you yours).
	The rider sits exactly on the saddle: the horse is welded under their
	root with its hooves on the ground, and every client lifts the rider's
	body up onto the saddle (RideLift). HipHeight is never changed (that let
	Roblox's own HipHeight resets send horses floating off).
	Clients: RaceClient (HUD, beacon, gallop, M key). ReplicatedStorage
	attributes: SpinRacePhase, SpinRaceNext, SpinRaceEntryEnds, SpinRaceGoAt,
	SpinRaceStart. Remote: Net "Race" (client: "Join" / "Leave" / "Horse").
	Numbers: TuskConfig.Race and TuskConfig.Horses.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local PlayersService = Players

local Shared = nil -- (bundled: modules are inlined)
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

local phase = nil -- nil (idle) | "Entry" | "Countdown" | "Racing" | "Rest" (between stages)
local stageIndex = 0
local nextEntryAt = 0
local entryEnds = 0
local raceStart = 0
local winnerAt
local racers = {} -- [player] = { Next, Finished, Place, Time }
local finishOrder = {}
local course -- { Start = Vector3, StartFacing = Vector3, Gates = { Vector3 ... } }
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

-- The ground under a point (ignoring characters and the course itself).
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

---------------------------------------------------------------------------
-- The course: numbered gates round the map, a start gate with the entry prompt
---------------------------------------------------------------------------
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

-- A gate across the course at `position`, facing along `facing`.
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
		-- A pennant on each post.
		block(gate, "Pennant", Vector3.new(0.1, 1.4, 2.4), cf * CFrame.new(side * width / 2, 17.4, 1.2), kind == "Finish" and Color3.new(1, 1, 1) or RED, Enum.Material.Fabric)
	end
	local banner = block(gate, "Banner", Vector3.new(width - 2, 3.4, 0.3), cf * CFrame.new(0, 13.5, 0), kind == "Finish" and Color3.new(1, 1, 1) or CREAM, Enum.Material.Fabric)
	if kind == "Finish" then
		-- Chequered.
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
	-- The line on the ground.
	block(gate, "Line", Vector3.new(width, 0.2, 1.2), cf * CFrame.new(0, 0.1, 0), kind == "Finish" and Color3.new(1, 1, 1) or CREAM, Enum.Material.SmoothPlastic)
	gate:SetAttribute("GateIndex", tonumber(text) or 0)
	gate:SetAttribute("Finish", kind == "Finish" or nil)
	gate.Parent = parent
	return gate, ground
end

-- The course gates (the start is the map's own fenced track and arch).
-- The entry prompt (E: "Enter the Race") always sits on the MAIN map, at the
-- start of its race track, on an invisible marker (nothing to bump into).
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
	-- No checkpoints: only the FINISH line. (The points in between are an
	-- invisible route the jockeys follow and positions are measured along.)
	if #points >= 2 then
		local finishText = lastStage and "FINISH" or ("STAGE " .. stage .. " FINISH")
		local _, ground = buildGate(courseFolder, points[#points], points[#points] - points[#points - 1], finishText, "Finish")
		table.insert(gates, ground)
	end
	-- The starting grid: a painted line across the start.
	local right = facing:Cross(Vector3.new(0, 1, 0)).Unit
	local lineCf = CFrame.lookAt(start, start + facing)
	block(courseFolder, "StartLine", Vector3.new(24, 0.2, 0.8), lineCf * CFrame.new(0, 0.1, 0), CREAM, Enum.Material.SmoothPlastic)
	RaceService.makeEntryPrompt()
	course = { Start = start, StartFacing = facing, Right = right, Gates = gates, Route = points, Stage = stage, StageName = st and st.Name or "THE STEEL BALL RUN", Tagline = st and st.Tagline }
	RaceService.buildExtras(points)
	return course
end

---------------------------------------------------------------------------
-- Horses (players' own, race horses, jockeys')
---------------------------------------------------------------------------
local hcfg = TuskConfig.Horses or {}

local function catalogue(list, id)
	for _, item in ipairs(list or {}) do
		if item.Id == id then
			return item
		end
	end
	return (list or {})[1]
end

-- The horse a player set up in the stable (the same look the shop previews).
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

-- Where the rider's seat is (the bottom of their hips), relative to the root,
-- in the rest pose: read from the root joint's C0 / C1 (positions replicated
-- from a player's client include their animation, e.g. the ride lift).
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

-- Place the horse under a rider: welded to their root with its hooves on the
-- ground at the rider's normal height. The rider's HipHeight is NEVER
-- changed (Roblox can reset it, which made horses float away); instead the
-- clients lift the rider's body onto the saddle (RideLift, TuskAnimation).
-- Re-fitted whenever HipHeight changes.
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

-- SANDMAN RUNS THE RACE ON FOOT (like in the story): no horse, and his
-- legs are exactly as fast as one. His usual +25% running speed (Registry
-- WalkSpeed) is divided back out, so he's a horse's speed, not faster.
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
	-- Sandman in the race: on his own two legs, as fast as a horse.
	if kind == "Race" and runsOnFoot(character) then
		character:SetAttribute("RideLift", nil)
		character:SetAttribute("RideSeat", nil)
		character:SetAttribute("RaceOnFoot", true)
		Adapter.setMoveModifier(humanoid, "Horse", footSpeed(character, speed))
		character:SetAttribute("Riding", "Race")
		return nil
	end
	character:SetAttribute("RaceOnFoot", nil)
	-- (An older version raised HipHeight: put it back if it's still raised.)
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

-- Put a (mounted) character standing on the ground at `position`, facing `facing`.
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

-- Bring a rider back from the race map to the main map's spawn.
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

-- M: call your horse / send it away.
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

-- The stable changed: re-saddle anyone riding their own horse.
function RaceService.refreshHorse(player)
	local character = player.Character
	if character and character:FindFirstChild("RaceHorse") then
		local kind = character:GetAttribute("Riding")
		mount(character, lookFor(player), kind == "Race" and (cfg.HorseSpeed or 3.2) or (hcfg.RideSpeed or 2.8), kind)
	end
end

---------------------------------------------------------------------------
-- Racers: players and NPC jockeys. racers[key] = r, where key is the Player
-- (or the jockey's record) and r = { Player?, Jockey?, Name, UserId, Next,
-- Finished, Place, Time }.
---------------------------------------------------------------------------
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

---------------------------------------------------------------------------
-- Race extras: carrots, hurdles, stamina, records
---------------------------------------------------------------------------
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

-- A crate of carrots: a hay bale with carrots sticking out.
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

-- A log hurdle across the course: two posts, a log, a little flag each side.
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

---------------------------------------------------------------------------
-- The route (invisible), how far along it someone is, and the obstacles
---------------------------------------------------------------------------
-- Where a rider is along the stage: the route leg they're on (they can skip
-- legs by taking a shortcut) and how far along the whole stage (0 to 1).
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

-- The next route point a rider should head for (the finish at the end).
local function nextPoint(r)
	local pts = course.Route or {}
	return pts[math.min(#pts, (r.Seg or 1) + 1)] or course.Gates[1]
end

local function obstacleRng()
	return Random.new((obcfg.Seed or 77) + (course.Stage or 1) * 101)
end

-- A cluster of boulders over one side of the road: ride round it.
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

-- A fallen tree across most of the road: go round its top end.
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

-- A broken-down wagon on one side of the road.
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

-- A creek across the road, a little ramp before it: jump it, or splash
-- through slowly.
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

-- A SHORTCUT across a bend: a narrow track with a gap to jump (fall short
-- and you're in the quicksand at the bottom). Built only where the way is clear.
local function buildShortcut(parent, a, b, index)
	local dir = flat(b - a)
	local len = dir.Magnitude
	if len < 80 then
		return nil
	end
	dir = dir.Unit
	local mid = (a + b) / 2
	-- Anything solid in the way? Then no shortcut here.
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
	-- The sign at the entrance.
	local signAt = a + dir * 8 + dir:Cross(Vector3.new(0, 1, 0)) * 7
	block(m, "SignPost", Vector3.new(0.5, 6, 0.5), CFrame.new(signAt + Vector3.new(0, 3, 0)), WOOD, Enum.Material.Wood)
	local sign = block(m, "Sign", Vector3.new(7, 2, 0.3), CFrame.lookAt(signAt + Vector3.new(0, 5.5, 0), signAt + Vector3.new(0, 5.5, 0) - dir), CREAM, Enum.Material.Wood)
	bannerText(sign, "SHORTCUT!", RED, CREAM)
	-- The jump: up a ramp, a gap with quicksand below, land on the far ramp.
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
		-- (rising toward the gap on the near side, falling away on the far side)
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
		-- Carrots, a little off the line, alternating sides.
		local carrotsHere = math.max(ccfg.PerLeg or 1, math.floor(len / (ccfg.Every or 320)))
		for k = 1, carrotsHere do
			local t = (k / (carrotsHere + 1)) * 0.6 + 0.3
			local at = groundAt(a + (b - a) * t + right * ((i % 2 == 0) and 7 or -7))
			local model, parts = buildCarrots(courseFolder, at)
			table.insert(course.Carrots, { Pos = at, Model = model, Parts = parts, ReadyAt = 0 })
		end
		-- Obstacles on the road (never on the first leg: the start's crowded):
		-- boulders, a fallen tree or a broken wagon to ride round, a creek to jump.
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
		-- A log hurdle on some long legs (never on the first: the start's crowded).
		if (i > 2 or (course.Stage or 1) > 1) and (i % (hucfg.Every or 2) == 0) and len >= (hucfg.MinLeg or 70) then
			local count = math.max(1, math.floor(len / (hucfg.Spacing or 220)))
			for k = 1, count do
				local at = groundAt(a + (b - a) * (k / (count + 1)))
				local model = buildHurdle(courseFolder, at, dir)
				table.insert(course.Hurdles, { Pos = at, Dir = dir, Right = right, Half = (hucfg.Width or 30) / 2, Model = model, Leg = i - 1 })
			end
		end
	end
	-- SHORTCUTS across the bends of the route (where the way is clear).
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

-- Everything the race put on a rider (speed changes, stamina) comes off.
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

-- Hold / let go of gallop (players: from the client; jockeys: their AI).
function RaceService.setGallop(player, on)
	local r = racers[player]
	if r and phase == "Racing" and not r.Finished then
		r.Galloping = on == true
	end
end

-- H: back to the last gate you passed, held there a few seconds.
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

-- How far round the course a rider is (0 at the start, 1 at the finish).
local function progressOf(r)
	if r.Finished then
		return 1
	end
	return r.ProgressNow or 0
end

-- Stamina, gallop, carrots and hurdles for one rider (every tick, dt seconds).
local function stepRider(key, r, dt, t)
	local hum, character = humanoidOf(r)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root then
		return
	end
	local speed = flat(root.AssemblyLinearVelocity).Magnitude
	-- Jockeys ride smart: save their horse's breath, sprint the last
	-- stretch of a stage, turn aside for carrots when tired, and dig in when
	-- they've fallen far behind.
	if r.Jockey then
		local jc = cfg.Jockey or {}
		local stretch = r.ProgressNow or 0
		if stretch >= (jc.SprintFrom or 0.85) and (r.Sprinting or r.Stamina >= (jc.SprintAbove or 40)) and not r.Winded then
			-- The final sprint: started only with the breath for it, ridden till spent.
			r.Sprinting = r.Stamina > 3
			r.Galloping = r.Sprinting
		elseif r.Galloping and r.Stamina < (jc.StopBelow or 18) then
			r.Galloping = false
		elseif not r.Galloping and r.Stamina > (jc.GallopAbove or 55) then
			r.Galloping = true
		end
		-- Tired? A carrot crate close by and roughly on the way.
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
		-- Far behind the leader? Dig in.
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
		-- FIGHTING (from FightFromStage on; the first stage is peaceful):
		--  * DEFENDERS (a few jockeys) never start it, but whoever hits them
		--    (a player or another jockey) gets hit back for a while
		--  * BRAWLERS go for other JOCKEYS close by (never players, unless
		--    a player started it with them)
		r.FightTarget = nil
		if stageIndex >= (jc.FightFromStage or 2) and not character:GetAttribute("RaceAnchored") then
			local best, bestD, bestRoot
			-- A grudge first.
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
	-- Water (the ocean, the river, the lake) slows you: take the bridge.
	local wet = RaceMap.inWater(root.Position)
	if wet ~= (r.Wet or false) then
		r.Wet = wet
		setMod(r, "Water", wet and ((cfg.Map and cfg.Map.WaterSlow) or 0.45) or nil)
	end
	-- Jockeys: the server sets their speed from scratch every tick (horse,
	-- gallop, carrots, catch-up, stumble, water, stun), keeps their physics on
	-- the server, and slows them down if they're ever moving faster than they
	-- should, so nothing can ever send them flying round the course.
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
	-- Carrots.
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
	-- Hurdles: did they cross one since last tick, and were they up in the air?
	local pos = root.Position
	for hi, h in ipairs(course.Hurdles or {}) do
		local along = (pos - h.Pos):Dot(h.Dir)
		local side = math.abs((pos - h.Pos):Dot(h.Right))
		-- Jockeys jump when they're close (now and then they misjudge it).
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
	-- Creeks and the shortcuts' quicksand: splash through slowly, or jump it.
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
	-- Ran into an obstacle? The horse stumbles.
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

-- Records: best time and wins, saved by DataService.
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

---------------------------------------------------------------------------
-- NPC jockeys
---------------------------------------------------------------------------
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
	-- Its own lane on the road, and maybe a brawler.
	r.Lane = (((index - 1) % 5) - 2) * (jc.Lane or 4) / 2
	r.Defender = index <= (jc.Defenders or 3) -- never starts a fight, but hits back
	r.Brawler = not r.Defender and rng:NextNumber() < (jc.Brawlers or 0.5) -- picks fights with other jockeys
	-- A stand-in "player" so its whip goes through the normal combat rules
	-- (blocking, dodging, i-frames, stuns, hit effects).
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

-- A jockey rides the course: pathfinding to each gate, hopping free if stuck.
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
			-- On the race map the road is clear by design: no pathfinding needed.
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
			-- Off the line for a carrot crate.
			humanoid:MoveTo(r.CarrotTarget)
			task.delay(0.2, step)
			return
		end
		if r.FightTarget and r.FightTarget.Parent then
			-- Ride at a rival (a little ahead of them, so they stay on course).
			local ahead = flat(gate - r.FightTarget.Position)
			humanoid:MoveTo(r.FightTarget.Position + (ahead.Magnitude > 0.1 and ahead.Unit * 4 or Vector3.new()))
			task.delay(0.2, step)
			return
		end
		if useMap() then
			-- Its own lane; near the gate, already aim on towards the next one.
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
		-- Something in the way? Ride round it (on the side with the room).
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
		-- Stuck? Jump; still stuck? Hop free towards the gate.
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

---------------------------------------------------------------------------
-- Entry, start, race, results
---------------------------------------------------------------------------
local function openEntry()
	if cfg.Map and cfg.Map.Enabled ~= false and RaceMap.building then
		nextEntryAt = now() + 5 -- the race map's still being built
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
			-- A runner (Sandman) is back to his normal speed.
			if character and character:GetAttribute("RaceOnFoot") then
				dismount(character)
			end
			-- Riders keep their horse (now theirs to ride around).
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

local startStage -- (below)

-- Everyone lines up at the stage start, 4 abreast, on their horses, held for the countdown.
local function lineUp()
	local list = {}
	for key, r in pairs(racers) do
		table.insert(list, { Key = key, R = r })
	end
	-- Players at the front; then by points (the leaders start up front, like the real race).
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
	-- Only riders still alive and in the game.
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
	-- NPC jockeys join the field.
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
	-- No fighting until FightFromStage (the first stage is a clean race).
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
				-- Keep the jockey's physics on the server (being held and let go
				-- hands it to whoever's nearest otherwise).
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

-- Overall standings: most points, then least total time.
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
	-- Prizes go by overall place among the players; the overall winner (if a
	-- player) gets a Saint's Corpse part at the finish.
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
						-- On the race map they're about to be taken home: the part
						-- waits for them by the main map's spawn instead.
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
			-- Best total time: only for riding every stage.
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

-- A stage is over: points by placing, the stage results, then the next stage (or the end).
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
		-- Done with this stage: ride around while the rest come in.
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
				-- A jockey that's jumped further than it could ride since last tick
				-- (teleported) doesn't get to count a gate this tick.
				local jumped = false
				if r.Jockey then
					jumped = r.GatePos ~= nil and (root.Position - r.GatePos).Magnitude > 40
					r.GatePos = root.Position
				end
				-- (only the finish line counts; you can't get there without riding the stage)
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
	-- A stage ends when no player is still riding it, StageGrace after its
	-- winner, or at the stage time limit.
	if activePlayers == 0 then
		endStage(#finishOrder > 0 and "Everyone's in." or "Nobody finished the stage.")
	elseif winnerAt and t - winnerAt >= (cfg.StageGrace or cfg.FinishGrace or 15) then
		endStage("Time's up for the stragglers.")
	elseif t - raceStart >= (cfg.StageTimeLimit or cfg.TimeLimit or 75) then
		endStage("Time's up.")
	end
end

-- A jockey that's hit holds a grudge: defenders (and brawlers) hit back.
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
	-- Going down (or resetting) puts you out of the race; the horse goes with the body.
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
		return -- horses only, no races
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

-- For tests / admin: open entry right now.
function RaceService.openNow()
	if not phase then
		openEntry()
	end
end

return RaceService
end

-- ======================================================================
-- MODULE: RaidArena
-- ======================================================================
__modules["RaidArena"] = function()
--[[
	RaidArena  (ServerScriptService.SpinServer.RaidArena)

	The BOSS RAID's own place: a HUGE DIO's Mansion, far away from the map
	(TuskConfig.Raid.ArenaOrigin), built the first time a raid needs it.
	Nothing else is out there: a dark stone island in the night with an
	iron fence round it, so only the raid party is ever in it.
	  * the court: a long drive lined with lamps and dead trees, a giant
	    fountain with DIO's golden statue, a graveyard (where the zombies
	    climb out) and a rose garden
	  * the mansion: a hall 200 wide, 120 deep and 80 high with a red
	    carpet, a checkered marble floor, eight giant columns, two grand
	    staircases up to a balcony with DIO's throne, three chandeliers, a
	    rose window and tall glowing windows; spired towers 160 high at the
	    corners and a giant clock
	RaidArena.ensure("Train") builds Funny Valentine's: the President's
	train on a sunset railroad (below).
	RaidArena.ensure() builds it (once) and returns the spots the raid uses:
	{ Center, Entrance(i, n), Boss, Graveyard, Victory(i, n), Facing }.
]]

local Shared = nil -- (bundled: modules are inlined)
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

	-- The island and the fence round it.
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
	-- Lamps and dead trees along the drive.
	for k = 0, 5 do
		local z = 210 - k * 30
		for _, sx in ipairs({ -1, 1 }) do
			part("LampPost", Vector3.new(1.4, 24, 1.4), at(sx * 22, 12, z), C.Iron, Enum.Material.Metal)
			glow("Lamp", Vector3.new(3, 4, 3), at(sx * 22, 25, z), 40)
			if k % 2 == 1 and not (sx == 1 and k == 1) then -- (none where the fountain is)
				part("DeadTree", Vector3.new(4, 40, 4), at(sx * 60, 20, z), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
				part("DeadBranch", Vector3.new(22, 2, 2), at(sx * 66, 30, z) * CFrame.Angles(0, 0, sx * 0.5), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
			end
		end
	end
	-- The giant fountain with DIO's golden statue.
	-- (Off to the side of the drive, so nobody has to walk round it.)
	local fx, fz = 105, 170
	cyl("FountainRim", 4, 60, at(fx, 2, fz) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
	cyl("FountainWater", 3.6, 56, at(fx, 2.4, fz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(60, 100, 130), Enum.Material.Glass)
	part("Pedestal", Vector3.new(10, 14, 10), at(fx, 7, fz), C.Marble, Enum.Material.Marble)
	part("StatueLegs", Vector3.new(6, 9, 3), at(fx, 18.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueBody", Vector3.new(8, 8, 4), at(fx, 27, fz), C.Gold, Enum.Material.Foil)
	part("StatueHead", Vector3.new(4.4, 4.4, 4.4), at(fx, 33.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx - 5.5, 30, fz) * CFrame.Angles(0, 0, -0.7), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx + 5.5, 31, fz) * CFrame.Angles(0, 0, 2.5), C.Gold, Enum.Material.Foil)
	-- The graveyard (west) and the rose garden (east).
	for k = 0, 17 do
		local gx, gz = -190 + (k % 6) * 14, 60 + math.floor(k / 6) * 22
		part("Tombstone", Vector3.new(6, 8 + (k % 3) * 2, 1.6), at(gx, 4.5, gz) * CFrame.Angles(0, 0, (k % 5 - 2) * 0.05), Color3.fromRGB(120, 116, 124), Enum.Material.Granite)
	end
	for k = 0, 5 do
		part("Hedge", Vector3.new(20, 6, 30), at(110 + (k % 3) * 30, 3, 60 + math.floor(k / 3) * 50), C.Hedge, Enum.Material.Grass)
	end

	-- THE MANSION: the hall (hollow), 200 x 120 x 80, front at z = 0.
	local hw, hd, hh = 200, 120, 80
	local zb = -hd -- the back wall
	-- Checkered marble floor and the red carpet.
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
		-- Tall glowing windows on the front and sides.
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
	-- The rose window over the door.
	cyl("RoseWindow", 1.2, 26, at(0, 60, 3.4) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 40, 50), Enum.Material.Neon)
	-- Inside: eight giant columns.
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 3 do
			cyl("Column", hh - 6, 7, at(sx * 60, (hh - 6) / 2 + 1, -18 - k * 26) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
		end
	end
	-- The balcony across the back, two grand staircases up to it, DIO's throne.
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
	-- Three chandeliers.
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
	-- Portraits on the walls.
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			part("PortraitFrame", Vector3.new(1, 18, 14), at(sx * (hw / 2 - 3.6), 22, -30 - k * 30), C.Trim, Enum.Material.Metal)
			part("Portrait", Vector3.new(1.1, 15, 11), at(sx * (hw / 2 - 3.7), 22, -30 - k * 30), k % 2 == 0 and Color3.fromRGB(70, 40, 60) or Color3.fromRGB(40, 50, 70), Enum.Material.Fabric)
		end
	end
	-- Towers at the four corners, with spires; a giant clock on the right front one.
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
	-- Steps up to the door.
	for k = 0, 3 do
		part("Step", Vector3.new(60 - k * 6, 1.2, 8), at(0, 0.6 + k * 1.2, 22 - k * 5), C.StoneLight)
	end
	-- Always loaded for everyone (with StreamingEnabled the party would
	-- otherwise arrive before it has streamed in).
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	model.Parent = workspace
	return model
end

---------------------------------------------------------------------------
-- FUNNY VALENTINE'S RAID: THE PRESIDENT'S TRAIN. A sunset desert far off
-- the map (TuskConfig.Raid.TrainOrigin): a long railroad curving away
-- through the sand, the President's steam train stopped on it (a black
-- locomotive with a smokestack, its tender, two passenger cars and his
-- private car with the Stars and Stripes on its rear balcony), red mesas
-- and buttes, a mountain behind, dead trees, scrub, and two covered
-- wagons beside the line. Like the manga panels: you ride in down the
-- tracks towards the train.
---------------------------------------------------------------------------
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

-- Where the track runs: a gentle S-curve along z (x offset by z).
local function trackX(z)
	return math.sin(z / 260) * 46
end
local function trackCF(origin, z, y)
	local x = trackX(z)
	local dx = math.cos(z / 260) * 46 / 260 -- (slope of the curve)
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

	-- The desert floor.
	part("Desert", Vector3.new(1000, 20, 1000), at(0, -10, 0), T.Sand, Enum.Material.Sand)
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		part("Dune", Vector3.new(90, 6, 50), at(math.cos(a) * 300, 1, math.sin(a) * 300) * CFrame.Angles(0, a, 0.04), T.SandDark, Enum.Material.Sand)
	end
	-- THE RAILROAD: gravel bed, a tie every 3 studs, two rails, along the curve.
	for z = -460, 460, 3 do
		local cf = trackCF(origin, z, 0)
		part("Ballast", Vector3.new(10, 0.5, 3.1), cf * CFrame.new(0, 0.2, 0), T.Ballast, Enum.Material.Pebble)
		part("Tie", Vector3.new(8, 0.4, 1.3), cf * CFrame.new(0, 0.62, 0), T.Tie, Enum.Material.Wood)
		for _, sx in ipairs({ -2.6, 2.6 }) do
			part("Rail", Vector3.new(0.45, 0.5, 3.05), cf * CFrame.new(sx, 1.05, 0), T.Rail, Enum.Material.Metal)
		end
	end

	-- THE PRESIDENT'S TRAIN, stopped on the line (front towards -z).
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
	-- The locomotive.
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
	-- The tender (coal).
	local tz = lz + 22
	part("Tender", Vector3.new(7.4, 5, 12), onTrack(tz, 5.6), T.Iron, Enum.Material.Metal)
	part("Coal", Vector3.new(6.6, 1.4, 10), onTrack(tz, 8.6), Color3.fromRGB(24, 22, 22), Enum.Material.Slate)
	wheels(tz, 12)
	-- The passenger cars, and the President's car at the back.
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
		-- End platforms with railings.
		for _, e in ipairs({ -1, 1 }) do
			part("Platform", Vector3.new(8, 0.6, 3), onTrack(z0 + e * (len / 2 + 1.5), 4.2), T.Wood, Enum.Material.Wood)
			part("Railing", Vector3.new(8, 2.6, 0.3), onTrack(z0 + e * (len / 2 + 2.9), 5.8), T.Brass, Enum.Material.Metal)
		end
		if presidential then
			-- The Stars and Stripes over the rear balcony.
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

	-- Mesas and buttes all round, a mountain behind the train.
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
	-- Dead trees and scrub along the line.
	for k = 0, 15 do
		local z = -420 + k * 56
		local side = k % 2 == 0 and 1 or -1
		local x = trackX(z) + side * (22 + (k % 3) * 9)
		part("DeadTree", Vector3.new(1.6, 22, 1.6), at(x, 11, z), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(10, 1, 1), at(x + side * 3, 17, z) * CFrame.Angles(0, 0, side * 0.6), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(8, 0.8, 0.8), at(x - side * 2, 20, z) * CFrame.Angles(0, 0.8, -side * 0.7), T.Tree, Enum.Material.Wood)
		part("Scrub", Vector3.new(5, 2.4, 5), at(x - side * 8, 1.2, z + 12), T.Scrub, Enum.Material.Grass)
	end
	-- Two covered wagons beside the line (the panel by the train).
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
	-- The low sunset sun on the horizon behind the train.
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
	-- Rows across the track, facing down it towards the train (-z).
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
		Boss = origin + Vector3.new(trackX(bossZ), 5, bossZ), -- (off the President's rear balcony)
		AllyStart = origin + Vector3.new(trackX(215) + 8, 4, 215),
		Graveyard = origin + Vector3.new(trackX(60) + 18, 4, 60), -- (beside the cars)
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
		Facing = Vector3.new(0, 0, -1), -- (the party faces the mansion)
		Entrance = function(i, n)
			return row(i, n, 175, -1)
		end,
		Boss = origin + Vector3.new(0, 5, -60),
		AllyStart = origin + Vector3.new(0, 4, 34), -- (Jonathan, at the doors)
		Graveyard = origin + Vector3.new(-155, 4, 80),
		Victory = function(i, n)
			return row(i, n, -30, 1)
		end,
		Model = built,
	}
end

return RaidArena
end

-- ======================================================================
-- MODULE: RaidBoss
-- ======================================================================
__modules["RaidBoss"] = function()
--[[
	RaidBoss  (ServerScriptService.SpinServer.RaidBoss)

	The raid bosses (RaidService spawns them; RaidBoss.forRaid(id) gives a
	raid's kit). VAMPIRE DIO for DIO'S MANSION, below; FUNNY VALENTINE for
	THE PRESIDENT'S TRAIN, further down.

	THE LOOK (his own; character outfits skip him): pale skin, glowing red
	eyes, swept-back golden hair with bangs and spikes, a gold heart
	headband, a high-collared dark green vest with gold trim and a heart on
	the chest, gold heart knee pads, a long crimson cape, and a red mist
	round him (it thickens in phase 3).

	THE MOVES (on top of DIO's own: M1s, knives, ZA WARUDO). Each one is
	warned first so it can be dodged:
	  * SPACE RIPPER STINGY EYES: his eyes flare and a red line marks the
	    ground, then two pressurised beams shoot straight down it. Hits
	    everyone on the line.
	  * VAPORIZATION FREEZING: frost creeps out round his feet, then
	    everything close freezes: damage and a long stun.
	  * BLOOD DRAIN: he lunges at someone, grabs them and drinks: damage,
	    and he heals.
	  * PHASE 3 (under 33%): the mist turns thick, his eyes burn brighter
	    and every move comes back faster.
	Numbers: TuskConfig.Raid.Boss.
]]

local Shared = nil -- (bundled: modules are inlined)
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

-- How big the model is (the boss is scaled up).
local function scaleOf(model)
	local ok, s = pcall(function()
		return model:GetScale()
	end)
	return (ok and type(s) == "number" and s > 0) and s or 1
end

-- Weld a piece onto a body part (sizes and offsets in normal-size studs).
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
	-- Hair: swept back and up, bangs over the forehead, spikes behind.
	piece(model, k, "Head", "Hair", Vector3.new(1.3, 0.5, 1.3), CFrame.new(0, 0.52, 0.06), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "HairBack", Vector3.new(1.32, 1.1, 0.45), CFrame.new(0, 0.1, 0.56), COL.Hair, Enum.Material.Fabric)
	for i, x in ipairs({ -0.42, 0, 0.42 }) do
		piece(model, k, "Head", "Spike" .. i, Vector3.new(0.34, 0.75, 0.34), CFrame.new(x, 0.7, 0.42) * CFrame.Angles(-0.7, 0, x * 0.6), COL.HairDark, Enum.Material.Fabric)
	end
	piece(model, k, "Head", "BangL", Vector3.new(0.3, 0.6, 0.18), CFrame.new(-0.36, 0.2, -0.62) * CFrame.Angles(0, 0, 0.25), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "BangR", Vector3.new(0.3, 0.6, 0.18), CFrame.new(0.36, 0.2, -0.62) * CFrame.Angles(0, 0, -0.25), COL.Hair, Enum.Material.Fabric)
	-- The heart headband.
	piece(model, k, "Head", "Band", Vector3.new(1.26, 0.16, 1.26), CFrame.new(0, 0.3, 0), COL.Gold, Enum.Material.Metal)
	piece(model, k, "Head", "BandHeart", Vector3.new(0.28, 0.28, 0.08), CFrame.new(0, 0.32, -0.64) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	-- Glowing red eyes.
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
	-- High collar, vest trim, the heart on the chest.
	piece(model, k, "UpperTorso", "Collar", Vector3.new(1.6, 0.55, 1.15), CFrame.new(0, 0.95, 0.05), COL.VestDark, Enum.Material.Fabric)
	piece(model, k, "UpperTorso", "Trim", Vector3.new(0.14, 1.5, 0.06), CFrame.new(0, 0, -0.53), COL.Gold, Enum.Material.Metal)
	piece(model, k, "UpperTorso", "ChestHeart", Vector3.new(0.42, 0.42, 0.08), CFrame.new(0, 0.25, -0.56) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	piece(model, k, "LowerTorso", "Belt", Vector3.new(2.04, 0.3, 1.08), CFrame.new(0, 0.1, 0), COL.Gold, Enum.Material.Metal)
	-- Gold heart knee pads.
	for _, side in ipairs({ "Left", "Right" }) do
		piece(model, k, side .. "LowerLeg", "Knee", Vector3.new(0.55, 0.55, 0.1), CFrame.new(0, 0.45, -0.52) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
		piece(model, k, side .. "UpperArm", "Shoulder", Vector3.new(1.12, 0.32, 1.12), CFrame.new(0, 0.35, 0), COL.VestDark, Enum.Material.Fabric)
	end
	-- The long crimson cape.
	piece(model, k, "UpperTorso", "Cape", Vector3.new(2.3, 4.4, 0.12), CFrame.new(0, -1.3, 0.62) * CFrame.Angles(0.12, 0, 0), COL.Cape, Enum.Material.Fabric)
	-- The red mist.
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

-- Phase 3: the mist turns thick and his eyes burn.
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

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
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

-- The move's name over his head.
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

-- Distance from a point to a segment (for the eye beams).
local function toSegment(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (a + ab * t - p).Magnitude
end
RaidBoss.toSegment = toSegment

-- bot.Attack for the boss. targets() -> { character... } (the raid party
-- and their ally); hit(bot, character, info) deals the damage.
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

		-- VAPORIZATION FREEZING: someone's right next to him.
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
						-- (Ice on them while they're frozen.)
						local ice = fxPart({ Size = Vector3.new(3, 5.5, 3), CFrame = r2.CFrame, Color = COL.Frost, Transparency = 0.45, Material = Enum.Material.Ice }, c.FreezeStun or 1.8)
						ice.Name = "FrozenIce"
					end
				end
			end)
			return true
		end

		-- BLOOD DRAIN: a lunge at someone in reach.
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

		-- SPACE RIPPER STINGY EYES: down a line, at range.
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
			-- The warning line on the ground.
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

---------------------------------------------------------------------------
-- FUNNY VALENTINE (THE PRESIDENT'S TRAIN raid). He wears his own outfit
-- (ValentineOutfit) and fights with D4C's real moves; on top of those,
-- each warned first:
--   * FLAG HOP: a Stars and Stripes flag unfurls right behind someone; a
--     moment later he steps out of it (between two things, into another
--     world and back) and strikes them from behind.
--   * DOJYAAAN~: two flags drop beside him and parallel-world Valentines
--     step out of them and join the fight.
--   * LOVE TRAIN (from phase 2): a wall of golden light wraps him for a
--     few seconds and he takes only a fifth of the damage ("LOVE TRAIN!").
--   * PHASE 3: every move comes back faster.
-- A shimmer of other worlds (blue and pink motes) always hangs round him.
---------------------------------------------------------------------------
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

-- A Stars and Stripes flag standing at a spot (for a while).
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
Valentine.Look = nil -- (his own ValentineOutfit)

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

			-- LOVE TRAIN (phase 2 and on): almost nothing gets through.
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

			-- DOJYAAAN~: parallel-world selves.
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

			-- FLAG HOP: out of a flag right behind them.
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

-- The boss kit for a raid: { Look, dress(model), attack(targets, hit, lock),
-- enrage(model) }. ctx.Spawn(position) brings in a minion (Valentine's
-- clones).
function RaidBoss.forRaid(id, ctx)
	if id == "Valentine" then
		local make = Valentine.attack(ctx)
		return { Look = Valentine.Look, dress = Valentine.dress, enrage = Valentine.enrage, attack = make }
	end
	return { Look = RaidBoss.Look, dress = RaidBoss.dress, enrage = RaidBoss.enrage, attack = RaidBoss.attack }
end

return RaidBoss
end

-- ======================================================================
-- MODULE: RaidService
-- ======================================================================
__modules["RaidService"] = function()
--[[
	RaidService  (ServerScriptService.SpinServer.RaidService)

	BOSS RAID: DIO'S MANSION. (The client side, the RAID button and its
	board, is UI/RaidUI; remote "Raid".)
	  1. THE PARTY: anyone opens the RAID board and makes a party. The leader
	     invites anyone in the server (they get an ACCEPT / DECLINE card) or
	     goes alone; there's no fixed size (up to TuskConfig.Raid.MaxParty).
	     Everyone in the party is shown on the board.
	  2. PICK YOUR FIGHTER: the leader starts it; everyone has 10 s to pick a
	     character. Then characters are LOCKED for the whole raid (TuskService
	     refuses "Select"/"Character" while the player has RaidLocked).
	  3. THE LINEUP: the party is brought into the Mansion's court and stood
	     in two rows (the front row kneeling) for a lineup shot.
	  0. WHICH RAID: the leader picks on the board (TuskConfig.Raid.List):
	     DIO'S MANSION (Vampire DIO; solo ally Jonathan) or THE PRESIDENT'S
	     TRAIN (Funny Valentine and D4C on a sunset railroad; solo ally
	     Gyro). Everything below is the same for both, with each raid's
	     own boss, place, minions, ally, cutscene and reward.
	  4. THE FIGHT: VAMPIRE DIO, a big DIO NPC (StandBots.spawnCustom, using
	     DIO's real moves plus his vampire moves and look from RaidBoss),
	     fights only the party. Nobody in the party can hurt a teammate or
	     Jonathan (RaidTeam). At 66% and 33% health his
	     ultimate is charged at once (ZA WARUDO / ROAD ROLLER) and zombies
	     climb out of the graveyard.
	  5. THE END: DIO falls -> everyone in the party gets Cash, the "THE END?"
	     lineup and achievement, then they're sent back to where they
	     were on the map. Everyone in it goes down (or time runs out) ->
	     the raid fails. Someone who goes down is out of the raid
	     (and free to switch characters again).
	Only one raid at a time (there's one raid mansion). Numbers: TuskConfig.Raid.
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")

local RaidService = {}
local GYRO_LOOK, dressGyro, gyroAttack -- (the raid's Gyro without his pack; below)
local cfg = TuskConfig.Raid or {}
local S
local Remote
local parties = {} -- [leader] = party { Leader, Members = { player... }, Invited = {[player] = expires} }
local partyOf = {} -- [player] = party
local raid -- the raid under way: { Party, Alive = {[player] = true}, Boss, Minions = {}, Phase, Token, Center }
local StandBots

-- Which raids there are (TuskConfig.Raid.List), and the one a party picked.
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

---------------------------------------------------------------------------
-- Parties
---------------------------------------------------------------------------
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

---------------------------------------------------------------------------
-- The raid
---------------------------------------------------------------------------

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

-- Jonathan fights with Hamon (Joseph's moves); Gyro with his own steel
-- balls; or whoever else is installed.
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

-- JONATHAN JOESTAR's own look (the raid's NPC skips character outfits):
-- blue-black hair, a dark navy sleeveless top, bracers, a belt, dark
-- trousers, and Hamon crackling on his hands.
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

-- Jonathan's own move: SUNLIGHT YELLOW OVERDRIVE. A Hamon punch that sends
-- golden ripples through whoever it hits (double damage on DIO's vampires
-- and zombies). He does it every few seconds when he's close; the rest of
-- the time he throws Hamon punches (Joseph's M1 combo, with no Stand).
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

-- GYRO without his pack: his look, and steel balls (a built-in kit).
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
		-- BALL BREAKER up close every so often; otherwise a steel ball.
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

-- TEAMS: everyone in the raid (and Jonathan) share one RaidTeam tag, and
-- DIO and his zombies share another. CombatAdapter refuses any hit between
-- two characters with the same tag: no hurting your teammates or Jonathan
-- (and DIO's freeze can't hurt his own zombies).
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

-- Teleport someone far away safely: ask Roblox to load the area round the
-- spot first (with Workspace.StreamingEnabled the player would otherwise land
-- in nothing and get "Gameplay Paused" while it loads).
local function streamTo(player, position)
	if typeof(player) == "Instance" and player.RequestStreamAroundAsync then
		pcall(function()
			player:RequestStreamAroundAsync(position, 5)
		end)
	end
end
RaidService.streamTo = streamTo

-- Everyone in the raid goes back to where they were on the map.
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
		-- The lineup in the hall where DIO fell, and the reward.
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
			-- (A raid cleared counts for Speedwagon's quests.)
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
			-- (Zombies; or, for Valentine, the pale white figures from the parallel world.)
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
			-- The boss: phases.
			local boss = r.Boss
			local hum = boss and boss.Humanoid
			if hum and not r.Ending then -- (DIO down: the cutscene, then victory)
				local frac = hum.Health / math.max(1, hum.MaxHealth)
				local extra = math.max(0, #r.Party.Members - 1)
				-- (Each raid can set its own minion counts, speed, and whether a
				-- phase change fills the boss's ultimate.)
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
			-- Party members: who's still in. (Someone who goes down respawns
			-- back on the map, out of the raid.)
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

-- One of Funny Valentine's parallel-world selves (his DOJYAAAN~ move): a
-- weaker Valentine that fights for him until it's beaten or he falls.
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

-- DIO falls: the zombies crumble, the party can't be hurt, and everyone in
-- it sees the death cutscene (the sun rises; he turns to dust). Then the
-- victory lineup.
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
	-- Lock characters; take everyone to the raid's own mansion, in two rows
	-- in its court, facing the doors.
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
	-- Going alone: Jonathan Joestar comes to help.
	local solo = aliveCount(r) == 1 and cfg.SoloAlly ~= false
	local lead = next(r.Alive)
	local B = standBots()
	if solo and B then
		local aAct = allyAct(def)
		local gyro = def.Ally == "Gyro"
		-- Gyro fights with his own pack's moves (Steel Ball Throw, Spin
		-- Tornado, Spin Vibration, Ball Breaker). Without the Gyro pack he
		-- still looks like Gyro and throws steel balls (gyroAttack).
		local realGyro = gyro and Registry.StartAct.Gyro and aAct == Registry.StartAct.Gyro
		if gyro and not realGyro then
			warn("[RaidService] The Gyro pack (Gyro_Server / Gyro_Client) isn't installed: the raid's Gyro uses built-in steel balls instead of his full moveset.")
		end
		-- He starts at the mansion doors and goes straight in after DIO.
		local pos = spots.AllyStart or (spots.Entrance(1, 1) + Vector3.new(6, 0, 0))
		local ally = aAct and B.spawnCustom({
			Act = aAct, Name = gyro and "Gyro Zeppeli" or "Jonathan Joestar", Position = pos,
			Health = cfg.AllyHealth or 700, Scale = gyro and 1 or 1.12, WalkSpeed = (cfg.Ally or {}).WalkSpeed or 19,
			-- Jonathan: his own look, no Stand, Hamon only. Gyro: his own
			-- outfit and steel balls (no ultimate).
			Look = (not gyro) and JONATHAN or (not realGyro and GYRO_LOOK) or nil,
			SkipOutfits = not realGyro, NoStand = not realGyro,
			NoAbilities = not realGyro, NoUlt = not realGyro, AbilityEvery = realGyro and 1.7 or nil,
			Attack = (not gyro) and jonathanAttack(r) or (not realGyro and gyroAttack(r)) or nil,
			Filter = function()
				return false -- (he never fights players)
			end,
			TargetModels = npcTargets(r, true),
			Follow = function()
				-- Nothing to hit yet: head for DIO (or the hall where he waits).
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
	-- Then DIO, in the hall.
	task.delay(cfg.LineupTime or 4, function()
		if raid ~= r then
			return
		end
		local RB = raidBoss()
		local BS = RB and RB.forRaid(def.Id, {
			-- (Valentine's clones: more of him from the parallel world.)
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

-- The team pose: who's in it and what they look like right now. Sent again
-- whenever someone in the party changes fighter.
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

-- The START RAID button: the team pose (nobody goes anywhere yet).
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

-- The START button on the pose: a short countdown, then off to the mansion.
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

-- BACK (on the pose): the leader goes back to the party board.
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
	-- "Gameplay Paused: please wait while the game content loads" comes from
	-- Roblox's content streaming, when a character lands somewhere that hasn't
	-- loaded yet (a big hit, a teleport). Try to turn the pause off; if Roblox
	-- won't let a script set it, set Workspace > StreamingIntegrityMode to
	-- Disabled in Studio (or turn StreamingEnabled off).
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
			-- The leader picks which raid (on the board, before starting).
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

-- ======================================================================
-- MODULE: SBRMapBuilder
-- ======================================================================
__modules["SBRMapBuilder"] = function()
--[[
	SBRMapBuilder  (ServerStorage.SpinTools.SBRMapBuilder — ModuleScript)

	One-time Studio tool that builds an original Steel Ball Run-style
	western map into your place as normal, editable parts + terrain:

	  * race grounds: dirt track, rail fences, START/GOAL arch, flags
	  * mission church at the end of the track
	  * racers' tent camp with covered wagons
	  * western town (saloon, store, sheriff, hotel, bank, stables,
	    post office, blacksmith) with an entrance banner arch
	  * Race Headquarters building on the hill
	  * desert: sand terrain, mountain ring, rocks, cacti, grass patches
	  * desert lighting, atmosphere, clouds, spawn point
	  * NPC spawn markers (NPCService turns them into NPCs at runtime)
	  * more places: DIO's Mansion, the Colosseum, the prison, and the
	    launch site (Pucci's gravity point for Heaven)
	  * new places: Rattlesnake River with a mesa waterfall, covered bridge
	    and railway trestle, gold-panning camp, Dustwater ghost town,
	    Lucky Horseshoe Ranch, Fort Dust, and a signpost at the race start
	  * detail pass: sagebrush, grass tufts, prickly pear, Joshua trees,
	    boulders, hoodoos, bones, broken wagons, old fences, pebbles, dunes,
	    hard-ground and salt patches (only in open ground); town porches with
	    railings, shutters, hanging signs, benches, chimneys; race distance
	    markers, pennant lines, judges' tower, hay bales, a crowd, a water
	    station; logs, cooking pots, smoke and laundry lines at the camp

	HOW TO RUN (Studio, edit mode):
	  View > Command Bar, paste and press Enter:
	    require(game.ServerStorage.SpinTools.SBRMapBuilder).Build()
	  Options:
	    .Build({ Origin = Vector3.new(0, 0, 0), Terrain = true, Lighting = true, Seed = 7 })
	  Running it again replaces the previous "SBRMap" model (terrain is
	  re-filled in the map area only). Tip: try it in a new Baseplate place
	  first, or pass an Origin away from your existing map.
	  Then File > Save.
]]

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

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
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
	-- Cylinder axis is X; callers pass cf with the axis already rotated as needed.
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

-- A triangular-prism piece (a right-angle triangle extruded): two make a
-- tent's end wall.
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

-- A canvas A-frame tent standing ON the ground: two sloped canvas sides,
-- triangular end walls (a dark door flap at the front), a ridge pole, a
-- front pole and guy ropes. (It used to be one block tipped 45 degrees and
-- half buried, which looked sunk into the sand.)
local function tent(parent, x, z, yaw, scale)
	scale = scale or 1
	local m = Instance.new("Model")
	m.Name = "Tent"
	m:SetAttribute("TentAt", Vector3.new(x, 0, z))
	m.Parent = parent
	local W, H, D = 3 * scale, 3.6 * scale, 8 * scale -- half width, height, depth
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local slant = math.sqrt(W * W + H * H)
	local tilt = math.atan2(W, H)
	local canvas = C.Canvas
	local shade = C.Canvas:Lerp(Color3.new(0, 0, 0), 0.12)
	for _, side in ipairs({ -1, 1 }) do
		-- Sloped side.
		block(m, "TentRoof", Vector3.new(0.25, slant, D), base * CFrame.new(side * W / 2, H / 2, 0) * CFrame.Angles(0, 0, side * tilt), side > 0 and canvas or shade, Enum.Material.Fabric)
		-- End walls: two wedges per end (back closed; the front too, with a door flap on it).
		for _, endZ in ipairs({ -D / 2 + 0.1, D / 2 - 0.1 }) do
			wedge(m, "TentEnd", Vector3.new(0.2, H, W), base * CFrame.new(side * W / 2, H / 2, endZ) * CFrame.Angles(0, side > 0 and -math.pi / 2 or math.pi / 2, 0), canvas, Enum.Material.Fabric)
		end
	end
	-- Door flap at the front, a ridge pole, a front pole.
	block(m, "TentDoor", Vector3.new(1.6 * scale, 2.4 * scale, 0.1), base * CFrame.new(0, 1.2 * scale, -D / 2 - 0.02), C.WoodDark, Enum.Material.Fabric)
	block(m, "TentFlap", Vector3.new(1.1 * scale, 2.6 * scale, 0.08), base * CFrame.new(0.9 * scale, 1.3 * scale, -D / 2 - 0.25) * CFrame.Angles(0, 0.6, 0.12), shade, Enum.Material.Fabric)
	block(m, "TentRidge", Vector3.new(0.3, 0.3, D + 0.8), base * CFrame.new(0, H + 0.05, 0), C.WoodDark, Enum.Material.Wood)
	block(m, "TentPole", Vector3.new(0.25, H + 0.3, 0.25), base * CFrame.new(0, (H + 0.3) / 2, -D / 2 - 0.35), C.WoodDark, Enum.Material.Wood)
	-- Guy ropes from the ridge ends down to pegs in the sand.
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
	-- Canvas: long cylinder along Z, lower half hidden inside the bed.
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

---------------------------------------------------------------------------
-- Sections
---------------------------------------------------------------------------
local function buildTerrain()
	local terrain = workspace.Terrain
	local o = origin
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -8, 0)), Vector3.new(1400, 16, 1400), Enum.Material.Sand)
	-- Race track strip and town street (hard-packed ground).
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -0.6, -50)), Vector3.new(26, 1.2, 420), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(260, -0.6, -40)), Vector3.new(30, 1.2, 240), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(130, -0.6, 100)), Vector3.new(260, 1.2, 18), Enum.Material.Ground)
	-- Grass around the town and headquarters hill.
	for _ = 1, 26 do
		local p = o + Vector3.new(rng:NextNumber(180, 360), -0.8, rng:NextNumber(-220, 120))
		terrain:FillCylinder(CFrame.new(p), 1, rng:NextNumber(6, 18), Enum.Material.Grass)
	end
	-- Headquarters hill.
	terrain:FillBall(o + Vector3.new(260, -70, -265), 90, Enum.Material.Grass)
	-- Mountain ring.
	for i = 1, 30 do
		local angle = (i / 30) * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local dist = rng:NextNumber(520, 620)
		local radius = rng:NextNumber(70, 130)
		local p = o + Vector3.new(math.cos(angle) * dist, -radius * 0.45, math.sin(angle) * dist)
		terrain:FillBall(p, radius, i % 3 == 0 and Enum.Material.Rock or Enum.Material.Sandstone)
	end
	-- Rocks scattered in the desert.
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

	-- START / GOAL arch.
	local archZ = 110
	stripedPole(f, -16, archZ, 22)
	stripedPole(f, 16, archZ, 22)
	local bannerPart = block(f, "RaceBanner", Vector3.new(30, 6, 0.4), CFrame.new(0, 18, archZ), C.White, Enum.Material.Fabric)
	sign(bannerPart, Enum.NormalId.Front, "★ STEEL BALL RUN ★  START", C.Red, C.White, Enum.Font.Fondamento)
	sign(bannerPart, Enum.NormalId.Back, "★ STEEL BALL RUN ★  GOAL", C.Red, C.White, Enum.Font.Fondamento)
	for _, x in ipairs({ -12.5, 12.5 }) do
		block(f, "BannerStripe", Vector3.new(1, 6, 0.45), CFrame.new(x, 18, archZ), C.Red, Enum.Material.Fabric)
	end

	-- Flags lining the track.
	for i = 0, 11 do
		local z = 120 - i * 32
		flag(f, -22, z, 16, FLAG_PALETTES[(i % #FLAG_PALETTES) + 1], math.pi)
		flag(f, 22, z - 16, 16, FLAG_PALETTES[((i + 3) % #FLAG_PALETTES) + 1], 0)
	end

	-- Spectator stand near the start.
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
	-- Courtyard wall with gate.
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
	-- Campfires.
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
	-- False front, taller than the building (classic western look).
	local front = block(model, "FalseFront", Vector3.new(width + 1, height + 6, 1), at(CFrame.new(0, (height + 6) / 2, -0.5)), color, Enum.Material.WoodPlanks)
	local board = block(model, "SignBoard", Vector3.new(width - 2, 3.2, 0.3), at(CFrame.new(0, height + 2.5, -1.15)), C.WoodDark, Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	-- Door, windows, porch.
	block(model, "Door", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), C.WoodDark, Enum.Material.Wood)
	windowRow(model, at(CFrame.new(0, 4, -1.1)), 2, width * 0.55, Vector3.new(3, 3.6, 0.2))
	windowRow(model, at(CFrame.new(0, height - 3, -1.1)), 3, width * 0.28, Vector3.new(2.4, 3, 0.2))
	block(model, "PorchFloor", Vector3.new(width + 1, 0.6, 6), at(CFrame.new(0, 0.3, -4)), C.WoodLight, Enum.Material.WoodPlanks)
	block(model, "PorchRoof", Vector3.new(width + 1, 0.5, 6.5), at(CFrame.new(0, 8.6, -4) * CFrame.Angles(-0.12, 0, 0)), C.Roof, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -width / 2, 0, width / 2 }) do
		block(model, "PorchPost", Vector3.new(0.5, 8, 0.5), at(CFrame.new(x, 4.3, -6.8)), C.WoodDark, Enum.Material.Wood)
	end
	-- DETAIL: porch railings, plank lines, shutters, a hanging sign, a bench,
	-- a chimney and a rain barrel on the roof.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (width / 4 + 1.5)
		block(model, "Railing", Vector3.new(width / 2 - 3, 0.3, 0.3), at(CFrame.new(x, 3, -6.8)), C.WoodDark, Enum.Material.Wood)
		for k = -1, 1 do
			block(model, "Baluster", Vector3.new(0.2, 2.4, 0.2), at(CFrame.new(x + k * (width / 8), 1.8, -6.8)), C.WoodDark, Enum.Material.Wood).CastShadow = false
		end
		-- Shutters beside the lower windows.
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
		-- Front faces the street.
		local cf = CFrame.new(x, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		westernBuilding(f, name, cf, 18, 20, 12 + (i % 3) * 2, colors[(i % #colors) + 1])
	end
	-- Entrance arch banner.
	for _, x in ipairs({ streetX - 15, streetX + 15 }) do
		block(f, "ArchPost", Vector3.new(1.4, 20, 1.4), CFrame.new(x, 10, 90), C.WoodDark, Enum.Material.Wood)
	end
	block(f, "ArchBeam", Vector3.new(34, 1.4, 1.4), CFrame.new(streetX, 19.5, 90), C.WoodDark, Enum.Material.Wood)
	local banner = block(f, "TownBanner", Vector3.new(26, 5, 0.3), CFrame.new(streetX, 15.5, 90), Color3.fromRGB(150, 175, 90), Enum.Material.Fabric)
	sign(banner, Enum.NormalId.Front, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	sign(banner, Enum.NormalId.Back, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	-- Props: barrels, crates, troughs, hitching rails, lamp posts.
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
	-- Large sandstone blocks.
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-400, 400), rng:NextNumber(-400, 400)
		if math.abs(x) > 140 and not (x > 170 and x < 350) then
			local s = rng:NextNumber(5, 10)
			block(f, "Boulder", Vector3.new(s, s * 0.8, s * 1.1), CFrame.new(x, s * 0.3, z) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 6), rng:NextNumber(-0.2, 0.2)), Color3.fromRGB(196, 160, 118), Enum.Material.Sandstone)
		end
	end
end

---------------------------------------------------------------------------
-- MAP UPGRADE: props
---------------------------------------------------------------------------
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

-- A standing horse (about 6 studs tall) with saddle and blanket.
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

-- Rope between two points with small hanging pieces (pennants or light bulbs).
local function hangingLine(parent, a, b, count, kind)
	local m = model(parent, kind == "lights" and "StringLights" or "Pennants")
	local sag = (b - a).Magnitude * 0.06
	local function pointAt(t)
		return a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
	end
	local anchorA = small(block(m, "RopeA", Vector3.new(0.2, 0.2, 0.2), CFrame.new(a), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	local anchorB = small(block(m, "RopeB", Vector3.new(0.2, 0.2, 0.2), CFrame.new(b), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	-- block() already offsets by origin; the attachments sit at the parts' centres.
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
	-- A visible rope too (the Beam alone is too thin to see from a distance,
	-- which made the pennants look like they were floating): straight
	-- segments following the sag.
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
			-- Clothes pegged on the line: shirts and trousers in faded colours.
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
			-- Hangs from the rope by its top corner.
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

-- Windmill: the rotor hub is tagged "SpinWindmill"; clients spin it.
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
		-- hub.CFrame is already in world space, so set the blade directly.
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
	-- Two passenger coaches.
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
	-- Faces back into the hill: the tunnel opening is on the local +Z side.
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

---------------------------------------------------------------------------
-- MAP UPGRADE: sections
---------------------------------------------------------------------------
local function buildLandforms()
	local terrain = workspace.Terrain
	local o = origin
	-- Rolling dunes in the open desert.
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
	-- Layered mesas (stratified sandstone and rock).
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
	-- Oasis: pond, grass ring, palms.
	local oasis = Vector3.new(-280, 0, 200)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -0.5, 0)), 2, 34, Enum.Material.Grass)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -2, 0)), 4, 20, Enum.Material.Water)
	-- Mine hill.
	terrain:FillBall(o + Vector3.new(-360, -30, -380), 70, Enum.Material.Rock)
	-- Roads (hard-packed ground).
	terrain:FillBlock(CFrame.new(o + Vector3.new(350, -0.6, 0)), Vector3.new(180, 1.2, 16), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-140, -0.6, 150)), Vector3.new(280, 1.2, 14), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-170, -0.6, -340)) * CFrame.Angles(0, 0.75, 0), Vector3.new(14, 1.2, 240), Enum.Material.Ground)
	return oasis
end

local function buildUpgrades()
	local f = folder("Upgrades")
	local oasis = buildLandforms()

	-- Race grounds: stables, horses, pennants, lights, scoreboard, hay.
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

	-- Town extras: boardwalks, well, wanted board, water tower, windmill.
	boardwalk(f, 260 - 14.5, -110, 60)
	boardwalk(f, 260 + 14.5, -110, 60)
	well(f, 260, -70)
	wantedBoard(f, 248, 80, math.pi / 2)
	waterTower(f, 300, 70)
	windmill(f, 315, 115)

	-- Railway, station and steam train.
	railway(f, 440, -600, 600)
	station(f, 432, 0)
	locomotive(f, 440, -20)
	waterTower(f, 420, 50)

	-- Telegraph line: race start -> town -> station.
	local poles = {}
	for x = 30, 250, 40 do
		table.insert(poles, Vector3.new(x, 0, 92))
	end
	for x = 290, 410, 40 do
		table.insert(poles, Vector3.new(x, 0, -10))
	end
	telegraphLine(f, poles)

	-- Oasis palms, mine, rock arch, desert details.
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
	-- Wrecked wagon out in the desert.
	wagon(f, -200, -120, 0.7)
end

---------------------------------------------------------------------------
-- NEW PLACES: river + waterfall, covered bridge, railway trestle,
-- gold-panning camp, ghost town, horse ranch, Fort Dust, signposts
---------------------------------------------------------------------------
local RIVER_Z = 290
local function riverZ(x)
	return RIVER_Z + math.sin(x / 90) * 18
end

-- Clear dunes/rocks above ground level so a place sits on flat sand.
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

-- A black-and-white cow.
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

-- Round fence (corral).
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
	-- Carve the riverbed, then fill it with water, from the mesa waterfall to the mountains.
	for x = -380, 560, 12 do
		local z = riverZ(x)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, 6, z)), Vector3.new(16, 26, 30), Enum.Material.Air)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -9, z)), Vector3.new(16, 4, 30), Enum.Material.Mud)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -5, z)), Vector3.new(16, 4, 26), Enum.Material.Water)
		-- Muddy banks with reeds of grass.
		for _, side in ipairs({ -1, 1 }) do
			terrain:FillBlock(CFrame.new(o + Vector3.new(x, -0.6, z + side * 17)), Vector3.new(14, 1.2, 4), Enum.Material.Mud)
			if rng:NextNumber() < 0.35 then
				terrain:FillCylinder(CFrame.new(o + Vector3.new(x + rng:NextNumber(-5, 5), -0.5, z + side * rng:NextNumber(19, 24))), 1, rng:NextNumber(3, 6), Enum.Material.Grass)
			end
		end
	end
	-- Waterfall pouring off the mesa into the river.
	local wz = riverZ(-380)
	-- Rock cliff on the mesa's edge for the water to pour down.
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
		-- Side walls with a window strip.
		block(m, "WallLow", Vector3.new(0.6, 3.5, length), CFrame.new(x + side * width / 2, 3.15, z), red, Enum.Material.WoodPlanks)
		block(m, "WallHigh", Vector3.new(0.6, 2.5, length), CFrame.new(x + side * width / 2, 8.3, z), red, Enum.Material.WoodPlanks)
		for zz = -length / 2, length / 2, 6 do
			block(m, "WallPost", Vector3.new(0.7, 9.6, 0.7), CFrame.new(x + side * width / 2, 5.6, z + zz), C.WoodDark, Enum.Material.Wood)
		end
		-- Gable roof.
		block(m, "Roof", Vector3.new(width * 0.62, 0.6, length + 2), CFrame.new(x + side * width * 0.26, 11.6, z) * CFrame.Angles(0, 0, side * -0.5), C.Roof, Enum.Material.WoodPlanks)
		-- Stone piers in the river.
		block(m, "Pier", Vector3.new(4, 10, 4), CFrame.new(x + side * 4, -4.5, z), Color3.fromRGB(140, 130, 120), Enum.Material.Cobblestone)
	end
	for _, end_ in ipairs({ -1, 1 }) do
		local gable = block(m, "Gable", Vector3.new(width, 2.4, 0.5), CFrame.new(x, 10.8, z + end_ * length / 2), red, Enum.Material.WoodPlanks)
		if end_ == -1 then
			sign(gable, Enum.NormalId.Front, "RIVER CROSSING", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
		end
		-- Ramps down to the road.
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
	local z = riverZ(x) - 26 -- south bank
	tent(m, x - 12, z - 8, 0.3, 0.9)
	tent(m, x + 10, z - 10, -0.4, 1)
	-- Sluice box running down into the river.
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

-- A ruined, weathered building for the ghost town.
local function ruin(parent, name, cf, width, depth, height, lean)
	local m = model(parent, name:gsub(" ", ""))
	local grey = Color3.fromRGB(128 + rng:NextInteger(-12, 12), 116, 100)
	local function at(o)
		return cf * o
	end
	-- Walls (one missing side wall, broken back wall).
	block(m, "BackWall", Vector3.new(width, height * 0.7, 1), at(CFrame.new(0, height * 0.35, depth)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWall", Vector3.new(1, height, depth), at(CFrame.new(-width / 2, height / 2, depth / 2)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWallStub", Vector3.new(1, height * 0.4, depth * 0.5), at(CFrame.new(width / 2, height * 0.2, depth * 0.75)), grey, Enum.Material.WoodPlanks)
	-- Leaning false front with a faded sign.
	local front = block(m, "FalseFront", Vector3.new(width + 1, height + 5, 1), at(CFrame.new(0, (height + 5) / 2, -0.5) * CFrame.Angles(lean or 0.06, 0, (lean or 0.06) * 0.5)), grey, Enum.Material.WoodPlanks)
	local board = block(m, "SignBoard", Vector3.new(width - 2, 3, 0.3), at(CFrame.new(0.4, height + 1.8, -1.2) * CFrame.Angles(lean or 0.06, 0, 0.12)), Color3.fromRGB(90, 76, 62), Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(200, 185, 160), nil, Enum.Font.Fondamento)
	-- Boarded-up door and windows.
	block(m, "Doorway", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), Color3.fromRGB(20, 16, 14), Enum.Material.SmoothPlastic)
	for i = -1, 1 do
		block(m, "Board", Vector3.new(4, 0.5, 0.2), at(CFrame.new(0, 3 + i * 1.6, -1.3) * CFrame.Angles(0, 0, i * 0.2)), Color3.fromRGB(110, 92, 70), Enum.Material.Wood)
	end
	-- Collapsed roof: a few planks resting at angles, the rest on the floor.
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
	-- Broken water tower lying on its side.
	cylinder(m, "FallenTank", 10, 8, CFrame.new(cx + 6, 3.5, cz - 52) * CFrame.Angles(0, 0.6, 0.15), C.WoodDark, Enum.Material.WoodPlanks)
	-- Graveyard with crosses.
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
	-- Abandoned wagon and barrels in the street.
	wagon(m, cx - 4, cz + 8, 2.6)
	barrel(m, cx + 8, cz - 10)
	barrel(m, cx + 9.5, cz - 12)
	placeSign(m, "DUSTWATER · POP. 0", cx, cz + 64, 0)
end

local function ranch(f, cx, cz)
	local m = model(f, "HorseRanch")
	local red = Color3.fromRGB(160, 46, 38)
	-- Barn with a two-slope (gambrel) roof and big doors.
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
	-- Ranch house with a porch.
	westernBuilding(m, "RANCH HOUSE", CFrame.new(cx - 30, 0, cz - 4), 18, 16, 10, C.WoodLight)
	-- Corral with horses.
	local kx, kz = cx, cz + 34
	corral(m, kx, kz, 16, -math.pi / 2)
	for i = 1, 3 do
		horse(m, CFrame.new(kx + rng:NextNumber(-8, 8), 0, kz + rng:NextNumber(-6, 8)) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0), HORSE_COATS[i])
	end
	block(m, "Trough", Vector3.new(2.4, 1.6, 7), CFrame.new(kx + 11, 0.8, kz), C.Wood, Enum.Material.WoodPlanks)
	block(m, "TroughWater", Vector3.new(2, 0.2, 6.6), CFrame.new(kx + 11, 1.55, kz), Color3.fromRGB(80, 130, 160), Enum.Material.Glass, { Transparency = 0.2 })
	-- Cows grazing beside the barn.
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
	-- Palisade walls of sharpened logs; the gate opens north toward the church.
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
	-- Walkway along the inside of the walls.
	for _, wall in ipairs({ { 0, -half + 2.5, 2 * half, 3 }, { 0, half - 2.5, 2 * half, 3 }, { -half + 2.5, 0, 3, 2 * half }, { half - 2.5, 0, 3, 2 * half } }) do
		block(m, "Walkway", Vector3.new(wall[3], 0.6, wall[4]), CFrame.new(cx + wall[1], 8.5, cz + wall[2]), C.WoodLight, Enum.Material.WoodPlanks)
	end
	-- Gate doors (open) and a sign above.
	for _, side in ipairs({ -1, 1 }) do
		block(m, "GateDoor", Vector3.new(6, 12, 0.8), CFrame.new(cx + side * 9, 6, cz + half + 3) * CFrame.Angles(0, side * 1.1, 0), C.WoodDark, Enum.Material.WoodPlanks)
	end
	local gateSign = block(m, "GateSign", Vector3.new(14, 3, 0.5), CFrame.new(cx, 15, cz + half + 0.5), C.WoodDark, Enum.Material.Wood)
	sign(gateSign, Enum.NormalId.Back, "FORT DUST", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	-- Corner watchtowers.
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
	-- Inside: barracks, flag, cannons, supplies.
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

-- Signpost at the race start pointing to every place on the map.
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
		-- Arrow board pointing along its yaw (0 = north / +Z).
		local cf = CFrame.new(x, 12.5 - def[3] * 1.5, z) * CFrame.Angles(0, -def[2] + math.pi / 2, 0) * CFrame.new(3.2, 0, 0)
		local board = block(m, "Arrow", Vector3.new(6, 1.2, 0.3), cf, C.WoodLight, Enum.Material.WoodPlanks)
		sign(board, Enum.NormalId.Front, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
		sign(board, Enum.NormalId.Back, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
	end
end

local function buildNewPlaces()
	local f = folder("NewPlaces")
	-- Flat ground for each place first.
	flatten(140, 220, 75) -- ranch
	flatten(10, -410, 50) -- fort
	flatten(-170, -40, 70) -- ghost town
	flatten(-200, riverZ(-200) - 30, 30) -- gold camp
	buildRiver(f)
	coveredBridge(f, 0)
	railwayTrestle(f, 440)
	goldCamp(f, -200)
	ghostTown(f, -170, -40)
	ranch(f, 140, 215)
	fort(f, 10, -410)
	crossroads(f, 30, 140)
	-- Roads linking them up.
	road(0, 210, 14, 100) -- race start -> bridge
	road(0, riverZ(0) + 60, 14, 70) -- across the bridge, north
	road(140, 150, 12, 100) -- town road -> ranch
	road(-170, -40, 14, 150) -- ghost town main street
	road(-170, 92, 14, 116) -- ghost town -> west road
	road(5, -335, 12, 90) -- church -> fort
	road(-200, riverZ(-200) - 60, 12, 70) -- west road -> gold camp
end

---------------------------------------------------------------------------
-- DETAIL PASS: desert flora and clutter in the open ground, more life at
-- the race grounds and the camp, terrain variety. Small props don't
-- collide or cast shadows so they cost very little.
---------------------------------------------------------------------------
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

-- Where things already stand (cells of 8 studs), so scattered detail
-- only goes in open ground: never on a building, road or the river.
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
	markCircle(x, z, math.max(sx, sz) / 2) -- (generous: a square around it)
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
	-- Roads, the track and the town street (terrain, not parts).
	markRect(0, -50, 40, 440)
	markRect(260, -40, 44, 260)
	markRect(130, 100, 270, 26)
	markRect(0, 210, 24, 110)
	markRect(140, 150, 22, 110)
	markRect(-170, -40, 24, 160)
	markRect(-170, 92, 24, 126)
	markRect(5, -335, 22, 100)
	-- Keep the spawn and the arena round it clear.
	markCircle(0, 150, 30)
end

-- n tries at a random open spot inside the map; calls fn(x, z) for each.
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
	-- A wider cap stone balanced on top.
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
	-- Terrain variety first: gentle dunes and patches of hard ground / salt.
	local terrain = workspace.Terrain
	scatter(24, 34, function(x, z)
		local r = rng:NextNumber(22, 40)
		terrain:FillBall(origin + Vector3.new(x, -r * 0.86, z), r, Enum.Material.Sand)
	end)
	local mats = { Enum.Material.Ground, Enum.Material.Sandstone, Enum.Material.Ground, Enum.Material.Salt }
	scatter(36, 10, function(x, z)
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, -0.45, z)), 1, rng:NextNumber(5, 14), mats[rng:NextInteger(1, #mats)])
	end)
	-- A cracked salt flat out in the far desert.
	if isFree(380, -390, 50) then
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(380, -0.45, -390)), 1, 55, Enum.Material.Salt)
		markCircle(380, -390, 55)
	end
	-- Flora and clutter (bigger things first so they get the space).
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

-- Race grounds: distance markers, pennants over the track, a judges' tower,
-- hay bale barriers, a crowd on the bleachers, a water station.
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
	-- Pennant lines strung across the track.
	for i = 0, 5 do
		local z = 96 - i * 64
		hangingLine(f, Vector3.new(-22, 15, z), Vector3.new(22, 15, z - 16), 10, "pennants")
	end
	-- Judges' tower beside the start.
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
	-- Hay bale barriers on the inside of the far end.
	for i = 0, 7 do
		local a = i / 7 * math.pi
		block(f, "HayBale", Vector3.new(3, 2, 2), CFrame.new(math.cos(a) * 9, 1, -238 - math.sin(a) * 6) * CFrame.Angles(0, -a, 0), Color3.fromRGB(214, 186, 110), Enum.Material.Grass)
	end
	-- A blocky crowd on the bleachers.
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
	-- Water station for the horses.
	block(f, "WaterTable", Vector3.new(3, 0.4, 8), CFrame.new(-19, 2.6, 30), C.WoodLight, Enum.Material.WoodPlanks)
	for _, dz in ipairs({ -3, 3 }) do
		block(f, "TableLeg", Vector3.new(0.4, 2.4, 0.4), CFrame.new(-19, 1.2, 30 + dz), C.WoodDark, Enum.Material.Wood)
		barrel(f, -21.5, 30 + dz)
	end
	for i = -1, 1 do
		decor(block(f, "Bucket", Vector3.new(0.9, 0.9, 0.9), CFrame.new(-19, 3.25, 30 + i * 2.2), Color3.fromRGB(120, 124, 130), Enum.Material.Metal))
	end
end

-- Camp: logs round the campfires, cooking pots, laundry lines.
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
	-- Laundry lines between neighbouring tents: a post at each end, the line
	-- at head height, clothes hanging off it (shirts and trousers).
	local made = 0
	local used = {}
	for i = 1, #tents, 2 do
		local a = tents[i]
		-- Its nearest neighbour that isn't already strung up.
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
			-- Posts set a little to the side of each tent (not inside it).
			local across = Vector3.new(b.Z - a.Z, 0, a.X - b.X).Unit * 6
			local pa, pb = a + across, b + across
			for _, p in ipairs({ pa, pb }) do
				block(f, "LaundryPost", Vector3.new(0.35, 6.4, 0.35), CFrame.new(p.X, 3.2, p.Z), C.WoodDark, Enum.Material.Wood)
			end
			hangingLine(f, Vector3.new(pa.X, 6.1, pa.Z), Vector3.new(pb.X, 6.1, pb.Z), 5, "laundry")
		end
	end
end

-- NPC markers: NPCService (runtime) spawns a character at each.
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
	-- Waypoints racers jog between (along the track).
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

---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- SPIRAL HEIGHTS: a district of tall stone buildings in the south-east
-- corner, made for walking on walls and ceilings (C-Moon's gravity): a
-- tower, a canyon of two high walls, a long overhead bridge to walk under,
-- a hollow open-sided box, a spiral stair round a pillar, floating ledges
-- and an overhang. Its own model (GravityDistrict), so it can be added to
-- a place whose map was already saved.
---------------------------------------------------------------------------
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
	-- Paving.
	wall("Plaza", Vector3.new(150, 1, 150), at(0, 0.4, 0), GY.StoneLight)
	-- 1. THE TOWER: 72 high, windows up every face, a lookout on top.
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
	-- Floating ledges round the tower, out of jumping reach: walk the walls to them.
	for k, l in ipairs({ { -12, 30, -40 }, { -40, 44, -12 }, { -68, 58, -40 }, { -40, 24, -68 } }) do
		wall("FloatingLedge", Vector3.new(10, 1.2, 10), at(l[1], l[2], l[3]), k % 2 == 0 and GY.StoneDark or GY.Stone)
		block(f, "LedgeGlow", Vector3.new(10.2, 0.2, 10.2), at(l[1], l[2] - 0.7, l[3]), GY.Glow, Enum.Material.Neon)
	end
	-- 2. THE CANYON: two high walls 16 apart: run up one, flip to the other.
	for _, side in ipairs({ -1, 1 }) do
		wall("CanyonWall", Vector3.new(4, 46, 60), at(30 + side * 10, 23, -40))
		for y = 10, 40, 12 do
			wall("CanyonLedge", Vector3.new(2, 1, 60), at(30 + side * 7.5, y, -40), GY.StoneDark)
		end
	end
	wall("CanyonRoof", Vector3.new(24, 2, 14), at(30, 47, -64), GY.StoneDark)
	-- 3. THE SKY BRIDGE: a long slab on pillars 26 up: walk along its underside.
	for _, z in ipairs({ -10, 50 }) do
		for _, x in ipairs({ -8, 8 }) do
			wall("BridgePillar", Vector3.new(4, 26, 4), at(x - 40, 13, z + 10))
		end
	end
	wall("SkyBridge", Vector3.new(20, 2, 66), at(-40, 27, 30), GY.StoneDark)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-49.5, 29.5, 30), GY.Trim)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-30.5, 29.5, 30), GY.Trim)
	-- 4. THE BOX: a hollow 32-stud cube open on one side: walls, ceiling, all of it.
	local bx, bz, bs = 32, 32, 32
	wall("BoxFloor", Vector3.new(bs, 1, bs), at(bx, 0.9, bz), GY.StoneDark)
	wall("BoxCeiling", Vector3.new(bs, 2, bs), at(bx, bs, bz))
	wall("BoxBack", Vector3.new(bs, bs, 2), at(bx, bs / 2, bz + bs / 2))
	wall("BoxLeft", Vector3.new(2, bs, bs), at(bx - bs / 2, bs / 2, bz))
	wall("BoxRight", Vector3.new(2, bs, bs), at(bx + bs / 2, bs / 2, bz))
	block(f, "BoxGlowRing", Vector3.new(bs + 0.4, 0.4, 0.4), at(bx, bs - 1.2, bz - bs / 2 - 0.1), GY.Glow, Enum.Material.Neon)
	-- 5. THE SPIRAL: steps winding round a pillar to a platform 40 up.
	local sx, sz = 2, 10
	wall("SpiralPillar", Vector3.new(6, 44, 6), at(sx, 22, sz), GY.StoneDark)
	for k = 0, 23 do
		local a = k / 8 * math.pi * 2 * 0.5
		local y = 2 + k * 1.6
		block(f, "SpiralStep", Vector3.new(6, 1, 3), CFrame.new(cx + sx, y, cz + sz) * CFrame.Angles(0, a, 0) * CFrame.new(6, 0, 0), GY.Stone, Enum.Material.Sandstone)
	end
	wall("SpiralTop", Vector3.new(14, 1.2, 14), at(sx, 44.6, sz), GY.Stone)
	-- 6. THE OVERHANG: a wall with a wide roof jutting out: walk up, then under it.
	wall("OverhangWall", Vector3.new(40, 30, 4), at(40, 15, -2), GY.Stone)
	wall("OverhangRoof", Vector3.new(40, 2, 18), at(40, 31, -10), GY.StoneDark)
	-- The sign at the entrance.
	local post = wall("SignStone", Vector3.new(14, 6, 2), at(0, 3, -70), GY.StoneDark)
	sign(post, Enum.NormalId.Front, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	sign(post, Enum.NormalId.Back, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	f.Parent = parent
	return f
end

---------------------------------------------------------------------------
-- MORE PLACES (2026-11-28): four landmarks in the last open ground, each
-- its own model so a place whose map was saved earlier gets them too
-- (SBRMapBuilder.BuildExtraDistricts):
--   * DIO'S MANSION (west): a dark manor (v2): an iron-gated court with a
--     drive, lamps, hedges, a fountain with DIO's golden statue and a rose
--     garden; a marble hall with columns, portraits, a fireplace, a grand
--     stair, a balcony and DIO's throne; a library wing and a bedchamber
--     wing; spired towers and a clock; a graveyard with a crypt. DIO'S
--     DIARY hides in one of six places inside (DiaryHide markers)
--   * THE COLOSSEUM (south): a ruined ring of arches round a sand arena,
--     tiered seats, four gates
--   * THE PRISON (south-west): high walls, four watchtowers with
--     searchlights, a cell block with barred windows, a yard
--   * THE LAUNCH SITE (north, past the river): a rocket on its pad beside
--     a steel launch tower, fuel tanks and a control bunker. Pucci's
--     gravity point for Heaven is on this pad (HeavenService).
---------------------------------------------------------------------------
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
	-- Where DIO's diary can turn up (OverHeaven picks one; invisible markers).
	local function hide(name, x, y, z)
		local p = block(f, "DiaryHide", Vector3.new(1, 1, 1), at(x, y, z), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Spot", name)
		return p
	end
	-- An arched window: a glowing pane with a round top, a dark frame and a sill.
	local function archWindow(x, y, z, w, h, faceX)
		local size = faceX and Vector3.new(0.3, h, w) or Vector3.new(w, h, 0.3)
		glow("Window", size, at(x, y, z))
		local frame = faceX and Vector3.new(0.25, h + 0.6, w + 0.6) or Vector3.new(w + 0.6, h + 0.6, 0.25)
		local back = faceX and Vector3.new(-0.1, 0, 0) or Vector3.new(0, 0, -0.1)
		wall("WindowFrame", frame, at(x + back.X, y, z + back.Z), M.Iron, Enum.Material.Metal)
		local top = cylinder(f, "WindowArch", 0.3, w, at(x, y + h / 2, z) * (faceX and CFrame.new() or CFrame.Angles(0, math.pi / 2, 0)), M.Window, Enum.Material.Neon)
		wall("Sill", faceX and Vector3.new(0.8, 0.4, w + 1) or Vector3.new(w + 1, 0.4, 0.8), at(x, y - h / 2 - 0.3, z), M.StoneLight)
		-- the mullion
		wall("Mullion", faceX and Vector3.new(0.35, h, 0.2) or Vector3.new(0.2, h, 0.35), at(x, y, z), M.Iron, Enum.Material.Metal)
	end

	-------------------------------------------------------------------
	-- The court: paving, the iron fence and gate, the drive, the fountain
	-------------------------------------------------------------------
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
		-- Gate pillars with stone lamps; the gates stand open.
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
	-- Hedges and lamp posts along the drive.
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
	-- The fountain, with DIO's golden statue on top.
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
	-- Rose garden on the east side of the court.
	for k = 0, 5 do
		local gx, gz = 24 + (k % 3) * 9, 14 + math.floor(k / 3) * 16
		wall("GardenHedge", Vector3.new(6, 2.2, 10), at(gx, 1.5, gz), HEDGE, Enum.Material.Grass)
		for r = 0, 2 do
			local rose = block(f, "Rose", Vector3.new(0.8, 0.8, 0.8), at(gx - 2 + r * 2, 2.9, gz + (r - 1) * 3), ROSE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
			rose.Shape = Enum.PartType.Ball
		end
	end
	wall("Bench", Vector3.new(6, 0.6, 2), at(33, 1.8, 22), M.Iron, Enum.Material.Metal)

	-------------------------------------------------------------------
	-- The hall: 60 x 32 x 26, hollow, with a door, side doors to the wings
	-------------------------------------------------------------------
	local hw, hd, hh, hz = 60, 32, 26, -16
	local zf, zb = hz + hd / 2, hz - hd / 2 -- front (0) and back (-32)
	-- A checkered marble floor and a red runner from the door to the stair.
	for i = 0, 9 do
		for j = 0, 4 do
			wall("FloorTile", Vector3.new(6, 1, 6.4), at(-27 + i * 6, 1, zb + 3.2 + j * 6.4), (i + j) % 2 == 0 and MARBLE or MARBLE_D, Enum.Material.Marble)
		end
	end
	wall("Runner", Vector3.new(6, 0.1, 20), at(0, 1.55, zf - 10), M.Floor, Enum.Material.Fabric)
	wall("RunnerEdge", Vector3.new(6.6, 0.08, 20), at(0, 1.52, zf - 10), M.Trim, Enum.Material.Fabric)
	wall("HallBack", Vector3.new(hw, hh, 2), at(0, hh / 2, zb))
	-- Side walls with a doorway into each wing.
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * hw / 2
		wall("HallSide", Vector3.new(2, hh, 9), at(x, hh / 2, zb + 4.5))
		wall("HallSide", Vector3.new(2, hh, 17), at(x, hh / 2, zf - 8.5))
		wall("SideDoorTop", Vector3.new(2, hh - 10, 6), at(x, 10 + (hh - 10) / 2, zb + 12))
		-- The front, either side of the main door, with pilasters and arched windows.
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
	-- The rose window over the door.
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
	-- Dormers and chimneys on the roof.
	for _, x in ipairs({ -16, 0, 16 }) do
		wall("Dormer", Vector3.new(4, 4, 4), at(x, hh + 5, zf - 4), M.Stone)
		wedge(f, "DormerRoof", Vector3.new(4.6, 2, 4.6), at(x, hh + 8, zf - 4) * CFrame.Angles(0, 0, 0), M.Roof, Enum.Material.Slate)
		glow("DormerWindow", Vector3.new(2, 2.2, 0.3), at(x, hh + 5, zf - 1.95))
	end
	for _, x in ipairs({ -22, 22 }) do
		wall("Chimney", Vector3.new(3, 12, 3), at(x, hh + 8, zb + 6), M.StoneLight)
		wall("ChimneyCap", Vector3.new(3.8, 0.8, 3.8), at(x, hh + 14.4, zb + 6), M.Stone)
	end
	-- Porch: steps, columns, a portico, double doors standing open.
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

	-- Inside: columns, portraits, a fireplace, the grand stair, the balcony, the throne.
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
	-- DIO's throne in the middle of the balcony.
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

	-------------------------------------------------------------------
	-- The wings: the LIBRARY (west) and the BEDCHAMBER (east)
	-------------------------------------------------------------------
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
	-- Library: tall shelves of books, a ladder, a reading desk with candles.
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
	-- Bedchamber: a four-poster bed, a wardrobe, a tall mirror.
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

	-------------------------------------------------------------------
	-- Towers at the front corners (the east one has the clock)
	-------------------------------------------------------------------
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

	-------------------------------------------------------------------
	-- The graveyard (west court) and the crypt
	-------------------------------------------------------------------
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
	-- The crypt: a mausoleum with an open door, a sarcophagus inside.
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

	-- The diary's hiding places.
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
			-- Two piers with an arch between them.
			for _, s in ipairs({ -1, 1 }) do
				block(f, "Pier", Vector3.new(2.2, 9, 3), cf * CFrame.new(s * (seg / 2 - 1.1), y0 + 4.5, -R), STONE, Enum.Material.Sandstone)
			end
			block(f, "Arch", Vector3.new(seg + 0.2, 2, 3), cf * CFrame.new(0, y0 + 10, -R), STONE_D, Enum.Material.Sandstone)
			block(f, "ArchCap", Vector3.new(seg * 0.5, 1, 3), cf * CFrame.new(0, y0 + 8.6, -R), STONE_D, Enum.Material.Sandstone)
		end
		-- Seats: rows stepping up and back (none at the gates).
		if not gate then
			for row = 0, 3 do
				block(f, "Seat", Vector3.new(seg * (31 + row * 3) / R + 0.4, 1.6, 3), cf * CFrame.new(0, 2.6 + row * 1.6, -(32 + row * 3)), STONE_D, Enum.Material.Sandstone)
			end
		end
	end
	-- The podium wall round the arena (open at the four gates).
	for k = 0, 31 do
		if k % 8 ~= 0 then
			local a = k / 32 * math.pi * 2
			block(f, "Podium", Vector3.new(6.4, 3.2, 1.2), CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1.6, -30.5), STONE, Enum.Material.Sandstone)
		end
	end
	-- Fallen blocks of the ruin.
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
	-- The outer wall (a gate in the east side, facing the town).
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
	-- Barbed wire along the top.
	for _, side in ipairs({ { 0, -45, 92, 0.4 }, { 0, 45, 92, 0.4 }, { -45, 0, 0.4, 92 } }) do
		block(f, "Wire", Vector3.new(side[3], 0.3, side[4]), at(side[1], H + 1.2, side[2]), BAR, Enum.Material.Metal)
	end
	-- Watchtowers at the corners, searchlights on top.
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
	-- The cell block: two storeys, barred windows, a walkway.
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
	-- The yard: a hoop, benches, a pull-up bar.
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
	-- The rocket: a white body in stages, a nose cone, four fins.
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
	-- The launch tower: four steel legs with cross-braces, two swing arms to the rocket.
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
	-- Fuel tanks and pipes.
	for k, z in ipairs({ -16, 16 }) do
		local tank = block(f, "FuelTank", Vector3.new(9, 9, 9), at(18, 5.5, z), WHITE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
		tank.Shape = Enum.PartType.Ball
		block(f, "TankLegs", Vector3.new(6, 2, 6), at(18, 1.6, z), DARK, Enum.Material.Metal)
		block(f, "Pipe", Vector3.new(10, 0.8, 0.8), at(12, 2, z * (k == 1 and 0.6 or 0.6)), DARK, Enum.Material.Metal)
	end
	-- The control bunker, half sunk behind a berm.
	block(f, "Bunker", Vector3.new(16, 6, 10), at(0, 3, 38), PAD, Enum.Material.Concrete)
	block(f, "BunkerSlit", Vector3.new(12, 1, 0.4), at(0, 4.4, 32.9), Color3.fromRGB(80, 200, 255), Enum.Material.Neon)
	wedge(f, "Berm", Vector3.new(18, 5, 6), at(0, 2.5, 30) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(194, 168, 120), Enum.Material.Sand)
	-- Where Pucci's gravity point is: a painted ring on the pad.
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
			existing:Destroy() -- (an older version: rebuild it)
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

-- Adds the Mansion, Colosseum, Prison and Launch Site to an already-built
-- map (only the ones it doesn't have yet).
function SBRMapBuilder.BuildExtraDistricts(options)
	options = options or {}
	local map = workspace:FindFirstChild("SBRMap")
	origin = options.Origin or (map and map:GetAttribute("Origin")) or Vector3.new(0, 0, 0)
	return buildExtras(map or workspace, options.Flatten ~= false)
end

-- Adds Spiral Heights to an already-built map (or the workspace).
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
	buildExtras(root, options.Terrain ~= false) -- (before the detail pass, so no clutter lands inside)
	buildRaceDetail()
	buildCampDetail()
	buildDesertDetail() -- last: fills only the open ground left over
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

-- ======================================================================
-- MODULE: ShopBalls
-- ======================================================================
__modules["ShopBalls"] = function()
--[[
	ShopBalls  (ServerScriptService.SpinServer.ShopBalls)

	The bounty board's THROWABLES: a STEEL BALL or a WRECKING BALL. Buying
	one (BountyService) puts it in your hand (character attribute
	"HeldThrowable" = "Steel" / "Wrecking"); ThrowItem (X) throws it once.
	  * Steel Ball: fast and spinning; it hits the first one it meets
	  * Wrecking Ball: slower; it bursts where it lands and blasts everyone
	    near it
	  * Gyro buying a Steel Ball also gets a SPIN BOOST for a while (more
	    damage, more speed, quicker cooldowns): ShopBalls.gyroBoost
	One at a time; a ball you're holding is gone when you die.
	Numbers: TuskConfig.ShopBalls. Visuals: the "GyroBall" projectile (Gyro.lua).
]]

local Shared = nil -- (bundled: modules are inlined)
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

-- Gyro's Spin boost.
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
			-- It bursts: everyone near is blasted away.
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

-- ======================================================================
-- MODULE: StandAssetLoader
-- ======================================================================
__modules["StandAssetLoader"] = function()
--[[
	StandAssetLoader  (ServerScriptService.SpinServer.StandAssetLoader)

	Loads the Stand models listed in TuskConfig.StandModels (by asset id)
	into ReplicatedStorage.SpinAssets as "TuskAct1", "TuskAct2"...
	Every client then uses that model instead of the built-in one.

	Safety: every Script, LocalScript and ModuleScript inside a loaded
	model is deleted before anyone can see it (free models sometimes hide
	harmful scripts).

	If Roblox refuses to load an asset (InsertService can only load models
	your account owns, or free models depending on Roblox's rules), the
	Output says so. Then insert the model yourself: Toolbox > search the id
	> drag it into ReplicatedStorage > put it in a Folder named SpinAssets
	> rename it TuskAct1.
]]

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
		return -- already placed by hand: keep it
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

-- ======================================================================
-- MODULE: StandBots
-- ======================================================================
__modules["StandBots"] = function()
--[[
	StandBots  (ServerScriptService.SpinServer.StandBots)

	Enemy NPCs that fight you with a Stand. Each one plays a real character
	(Johnny / Tusk, Gyro, Diego, Pork Pie Hat Kid, Sandman, Mountain Tim, Hot Pants, Blackmore, Axl RO, Funny Valentine, Diego (AU), Josuke (8), Tooru, Jodio, John Rod, Ringo Roadagain, Jotaro, DIO, Joseph, Polnareff, Josuke (4), Kira, Okuyasu, Rohan, Giorno, Diavolo, Jolyne, Weather Report, Pucci:
	whichever are installed) through exactly the same move code as players, so their M1s,
	abilities and ultimates hit, stun and look the same.
	  * they're scattered round the map (TuskConfig.StandBots.Spots), chase
	    any player who comes within AggroRange and walk back to their spot
	    when the player gets away
	  * each NPC has its OWN fixed camp (slot 1 always camps at Spots[1], and
	    so on) and respawns there; camps are kept well away from the Saint's
	    Corpse spots and the race course
	  * M1 combo up close, abilities on cooldown, ultimate when their meter is full
	  * hold abilities are charged and released automatically
	  * they block now and then, dash in to close the gap, and dash away when hurt
	  * a remote Stand (John Rod) steered near them sends them after its USER
	  * a sneaking player isn't noticed until they're close (TuskConfig.Sneak
	    NoticeRange), or they hit the bot; a bot that saw them keeps track for
	    a few seconds
	  * every installed character has an NPC out: a new NPC is whichever
	    character has the fewest right now (TuskConfig.StandBots.Characters)
	  * Blackmore NPCs rain walk while it rains: they step up onto frozen
	    raindrops (an invisible step only NPCs collide with) and climb
	    toward players above them
	  * idle bots walk over and pick up Saint's Corpse parts lying near their
	    camp; bots holding parts use their corpse move and drop them on death
	  * they respawn RespawnTime seconds after dying, as whoever is missing
	Settings: TuskConfig.StandBots (Enabled = false turns them off).
	Tagged "SpinFighter" so every client draws their Stand, outfit and effects.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")

local StandBots = {}
local S -- TuskService
local cfg
local folder
local bots = {}
local nextId = 0

-- Body colours per character so you can tell them apart before they attack.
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

local usedSpots = {} -- [spot index] = slot using it

local function groundAt(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder }
	local hit = workspace:Raycast(pos + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), params)
	return hit and hit.Position + Vector3.new(0, 3, 0) or pos
end

-- A free spot round the map (or, with no map, a camp near the spawn).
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
		-- Each slot always camps at its own spot (the same place every respawn).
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

-- Characters this server can actually play, as their start Acts.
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

-- A table that looks enough like a Player for the move code.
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

local spawnBot -- (defined below; respawn calls it)
local corpseService -- (defined below with the corpse helpers)

local endRainWalk -- (rain walk, below)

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
	-- Whoever has the fewest NPCs out right now, so every character shows up.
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
			root:SetNetworkOwner(nil) -- the server drives NPCs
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

---------------------------------------------------------------------------
-- Blackmore NPCs: RAIN WALK (the server moves NPCs, so the server does it).
-- An invisible step under his feet that only Stand-user NPCs collide with.
---------------------------------------------------------------------------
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

-- Jump, then a frozen raindrop catches his feet near the top of the jump.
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

-- Every frame: keep the step under his feet.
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

-- Each think: start, climb toward a target above him, or end.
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
		-- Climb toward someone above him.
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

-- Can this bot see `player`? Sneaking players are only noticed up close,
-- or if they just hit the bot, or the bot saw them a moment ago.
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

-- Nearest player in range (that the bot has noticed).
local function findTarget(bot, root)
	-- Sight plundered (Soft & Wet): they can't see anyone.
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
			-- A remote Stand (John Rod) being steered near them: they go after
			-- its USER, wherever they're standing (within the Stand's range).
			local remote = character:GetAttribute("RodPiloting") and character:GetAttribute("StandRemotePos")
			if typeof(remote) == "Vector3" and (remote - root.Position).Magnitude <= (cfg.AggroRange or 70) then
				local pilotRange = (TuskConfig.JohnRod and TuskConfig.JohnRod.Pilot and TuskConfig.JohnRod.Pilot.Range) or 100
				if fromHome <= (cfg.LeashRange or 120) + pilotRange and (not bestDist or d < bestDist or best ~= character) then
					best, bestDist = character, d
					bot.HuntUntil = os.clock() + 6
				end
			elseif bot.HuntUntil and os.clock() < bot.HuntUntil and best == nil then
				-- Keep hunting the user a few seconds after the Stand's gone.
				local pilotRange = (TuskConfig.JohnRod and TuskConfig.JohnRod.Pilot and TuskConfig.JohnRod.Pilot.Range) or 100
				if fromHome <= (cfg.LeashRange or 120) + pilotRange and character == bot.LastTarget then
					best, bestDist = character, d
				end
			end
		end
	end
	-- Custom bots can also go after other NPCs (a raid ally after DIO, DIO after the ally).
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
	-- Tell a sneaking target they've been spotted (the HUD shows it).
	if best and best:GetAttribute("TuskSneaking") then
		best:SetAttribute("SpottedUntil", workspace:GetServerTimeNow() + 1)
	end
	return best, bestDist
end

---------------------------------------------------------------------------
-- Saint's Corpse: idle bots go and pick up parts lying near their camp; in a
-- fight, bots holding parts use their corpse move; their parts drop on death.
---------------------------------------------------------------------------
local Corpse
corpseService = function()
	if Corpse == nil then
		-- (Wrapped in a function so the bundler can rewrite the require.)
		local ok, mod = pcall(function()
			return __require("CorpseService")
		end)
		Corpse = ok and mod or false
	end
	return Corpse or nil
end

-- How many parts a model holds (CorpseParts is a comma list of ids).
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
	-- Not straight after spawning, not when already holding enough, and NPCs
	-- together never hoard the corpse.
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
		-- Kneel by it for a moment: a player can still snatch it first.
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
		bot.PickupStart = nil -- a fight interrupts picking up a part
	end
	if not target then
		if bot.RainWalk then
			endRainWalk(bot, false)
		end
		if not bot.Custom and seekCorpse(bot, root) then
			return
		end
		-- An ally with nothing to fight stays by the player it's helping.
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
	-- Holding a block: wait it out.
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
		-- Close in with a dash, or dash away when hurt.
		if dist > 14 and dist < 30 and math.random() < (cfg.DashChance or 0.06) then
			Defense.dash(bot.Player, state, tr.Position - root.Position)
			return
		elseif hurt and dist < 8 and math.random() < (cfg.DashChance or 0.06) then
			Defense.dash(bot.Player, state, root.Position - tr.Position)
			return
		end
		-- Block now and then when someone's right in front of them.
		if dist < reach + 2 and math.random() < (cfg.BlockChance or 0.05) then
			bot.BlockUntil = now + 0.4 + math.random() * 0.5
			Defense.block(bot.Player, state, true)
			return
		end
	end
	-- Face the target and attack.
	if (flatTarget - root.Position).Magnitude > 0.5 then
		root.CFrame = CFrame.lookAt(root.Position, flatTarget)
	end
	local aim = (tr.Position - root.Position).Unit
	-- A custom bot's own special move (the raid's Jonathan: Hamon overdrives).
	if bot.Attack and bot.Attack(bot, target, dist, aim) then
		return
	end
	local silenced = S.isSilenced and S.isSilenced(model)
	if not bot.NoUlt and not silenced and bot.Player:GetAttribute("TuskUlt") and bot.Player:GetAttribute("TuskUlt") >= TuskConfig.Ultimate.MaxMeter and dist < 22 and now >= bot.NextUlt then
		bot.NextUlt = now + 5
		module.Ultimate(S, bot.Player, state, aim)
		return
	end
	-- Holding a corpse part: use the corpse move now and then.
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

---------------------------------------------------------------------------
-- CUSTOM BOTS (raid bosses, raid minions, the Red Stone's guardians): one
-- NPC playing a given character, that only goes after whoever `Filter`
-- allows, never respawns, and tells `OnDied` when it goes down.
--   opts = { Who, Act, Name, Position, Health, Scale, WalkSpeed, Filter =
--            function(player, character) -> bool, Aggro, Leash, NoAbilities,
--            NoUlt, Look = { Skin, Torso, Legs }, OnDied = function(bot),
--            TargetModels = function() -> { models } (NPCs it may also fight),
--            Follow = function() -> Vector3 (where it waits when idle),
--            SkipOutfits = true (no character outfit; build your own),
--            NoStand = true (no Stand shown), Attack = function(bot, target,
--            dist, aim) -> true if it did its own move this think }
-- Returns the bot (bot.Model, bot.Humanoid, bot.Player, bot.State) or nil.
---------------------------------------------------------------------------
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
	model:SetAttribute("NoBounty", true) -- (raid bosses and guardians aren't bounty targets)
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

-- Fill a bot's ultimate meter (a raid boss changing phase).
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
	-- (the think loop below always runs: raids and guardians use custom bots)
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

-- ======================================================================
-- MODULE: TestDummies
-- ======================================================================
__modules["TestDummies"] = function()
--[[
	TestDummies  (ServerScriptService.SpinServer.TestDummies)
	Studio-only practice targets so Spin can be tested solo.
	Never runs in a live server (guarded by RunService:IsStudio()).
	Turn off with SpinConfig.Debug.SpawnTestDummies = false.
]]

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

-- Training-dummy look (blocky, built from parts): burlap sack body, straw
-- sticking out of the head and cuffs, a stitched face with button eyes, a
-- red-and-white target on the chest, rope belt, wooden peg feet.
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
		-- Button eyes, a stitched mouth, a seam down the middle.
		for _, side in ipairs({ -1, 1 }) do
			deco(head, "Button", Vector3.new(0.26, 0.26, 0.06) * s, INK, CFrame.new(side * 0.24 * s, 0.1 * s, front))
			deco(head, "ButtonHole", Vector3.new(0.06, 0.06, 0.04) * s, BURLAP, CFrame.new(side * 0.24 * s, 0.1 * s, front - 0.04 * s))
		end
		deco(head, "Mouth", Vector3.new(0.6, 0.05, 0.04) * s, INK, CFrame.new(0, -0.26 * s, front))
		for i = -2, 2 do
			deco(head, "Stitch", Vector3.new(0.04, 0.16, 0.04) * s, INK, CFrame.new(i * 0.12 * s, -0.26 * s, front - 0.01 * s))
		end
		deco(head, "Seam", Vector3.new(0.05, head.Size.Y + 0.02, 0.05), BURLAP_DARK, CFrame.new(0, 0, front + 0.01))
		-- Straw sticking out of the top.
		for i = 0, 6 do
			local a = i / 7 * math.pi * 2
			deco(head, "Straw", Vector3.new(0.08, 0.6, 0.08) * s, STRAW, CFrame.new(math.cos(a) * 0.25 * s, head.Size.Y / 2 + 0.15 * s, math.sin(a) * 0.25 * s) * CFrame.Angles(math.sin(a) * 0.6, 0, -math.cos(a) * 0.6))
		end
		deco(head, "Tie", Vector3.new(0.5, 0.1, 0.5) * s, ROPE, CFrame.new(0, head.Size.Y / 2 - 0.02, 0))
	end
	if torso then
		local z = -torso.Size.Z / 2 - 0.03
		-- Target on the chest.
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
	-- Straw cuffs at the wrists, wooden pegs for feet.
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
		-- Behind the spawn, on open ground (not on the race track in front of it).
		local offset = CFrame.new((i - (SpinConfig.Debug.DummyCount + 1) / 2) * 8, 3, 30)
		spawnDummy(folder, base * offset, i)
	end
end

return TestDummies
end

-- ======================================================================
-- MODULE: TuskAct1
-- ======================================================================
__modules["TuskAct1"] = function()
--[[
	TuskAct1  (ServerScriptService.SpinServer.TuskActs.TuskAct1)

	Server logic for Tusk Act 1, "the beginning of Spin".
	  M1        NAIL COMBO: jab, nail strike, spinning nail assist, shock finisher
	  Ability 1 NAIL SHOT: one spinning nail
	  Ability 2 NAIL BARRAGE: five nails fanned out
	  Ability 3 SPINNING NAIL: hold to charge, release (golden-blue at full charge)
	  Ultimate  TUSK AWAKENING: armored cinematic burst, then evolves to Act 2
	            (in Menu mode: 20 s Awakened buff instead)

	Every number is in TuskConfig.Act1. All hits go through S.hit()
	(CombatAdapter), all timing and cooldowns live here on the server.
	Visual events are sent with S.fx(); clients choreograph them in
	SpinClient.TuskActVFX.Act1.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local Awakening = __require("TuskAwakening")
local Act1 = {}
local cfg = TuskConfig.Act1

local HAND_OFFSET = CFrame.new(0.9, 0.55, -1.5) -- right-hand fingertip area

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function nailDamage(state, base)
	return state.Awakened and base * cfg.Ultimate.DamageMultiplier or base
end

local function cooldown(state, base)
	return state.Awakened and base * cfg.Ultimate.CooldownMultiplier or base
end

---------------------------------------------------------------------------
-- M1: NAIL COMBO
---------------------------------------------------------------------------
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
		-- Getting stunned during the wind-up cancels the hit (trades are fair).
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

---------------------------------------------------------------------------
-- Abilities
---------------------------------------------------------------------------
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

-- Fixed fan pattern (not random) so the barrage is readable and dodgeable.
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
			spinningNailRelease(S, player, state, nil) -- auto-release forward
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

---------------------------------------------------------------------------
-- Ultimate: TUSK AWAKENING
---------------------------------------------------------------------------
local function endAwakening(S, player, state)
	state.Awakened = false
	state.AwakenToken = nil
	if state.Character then
		state.Character:SetAttribute("TuskAwakened", nil)
	end
	S.tell(player, "AwakenEnded", {})
end

-- G: AWAKENING. Infinite Rotation (TuskAwakening), then Tusk awakens to Act 2.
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

-- ======================================================================
-- MODULE: TuskAct2
-- ======================================================================
__modules["TuskAct2"] = function()
--[[
	TuskAct2  (ServerScriptService.SpinServer.TuskActs.TuskAct2)

	Tusk Act 2: wormhole combat.
	  M1        DIMENSIONAL COMBO: Tusk-assisted hits, portal flashes, dimensional finisher
	  Ability 1 WORMHOLE NAIL: nail opens a wormhole where it lands; a second nail
	            bursts out of an exit portal behind the nearest enemy
	  Ability 2 UNDERGROUND PURSUIT: burrow, travel under the ground, emerge behind the target
	  Ability 3 NAIL DIMENSION: three portals around the target fire converging nails,
	            then a dimensional shockwave
	  Ultimate  DIMENSIONAL STORM: six portals rain nail waves, giant blue burst,
	            then Tusk evolves to Act 3
	Numbers: TuskConfig.Act2.
]]

local Shared = nil -- (bundled: modules are inlined)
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
				-- Entrance wormhole where the nail landed.
				S.fx("Portal", { Act = 2, Position = position + normal * 0.5, LookAt = position + normal * 5, Radius = 2.4, Duration = c.ExitDelay + 0.35 })
				-- Exit portal behind the nearest enemy near the impact.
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

-- Portals around a point fire converging nails, then a shockwave.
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

-- DIMENSIONAL STORM
-- G: AWAKENING. Infinite Rotation (TuskAwakening), then Tusk awakens to Act 3.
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

-- ======================================================================
-- MODULE: TuskAct3
-- ======================================================================
__modules["TuskAct3"] = function()
--[[
	TuskAct3  (ServerScriptService.SpinServer.TuskActs.TuskAct3)

	Tusk Act 3: master of spatial movement.
	  M1        WORMHOLE STRIKES: fast combo with portal flashes, portal uppercut finisher
	  Ability 1 DIMENSIONAL STEP: short validated portal teleport (entrance + exit portals)
	  Ability 2 SPATIAL PURSUIT: four portals around the target fire nails one after
	            another, each re-aimed at where the target is now
	  Ability 3 DIMENSIONAL BREAK: energy gathers, a large portal opens, a long
	            dimensional shockwave tears forward
	  Ultimate  INFINITE DIMENSION: layered portals around the battlefield, a giant
	            dimensional collapse, then Tusk evolves to Act 4
	Numbers: TuskConfig.Act3.
]]

local Shared = nil -- (bundled: modules are inlined)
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
			local dir = tr.Position - pos -- re-aimed at the target's current position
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

-- INFINITE DIMENSION
-- G: AWAKENING. Infinite Rotation (TuskAwakening), then Tusk awakens to Act 4.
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

-- ======================================================================
-- MODULE: TuskAct4
-- ======================================================================
__modules["TuskAct4"] = function()
--[[
	TuskAct4  (ServerScriptService.SpinServer.TuskActs.TuskAct4)

	Tusk Act 4: Infinite Rotation. Gold and deep blue, heavy and majestic.
	  M1        INFINITE BARRAGE: heavy punch, golden spin strike, rapid Stand
	            triple-hit, massive golden rotational finisher (area)
	  Ability 1 GOLDEN SPIN NAIL: big rotating projectile, golden impact blast
	  Ability 2 INFINITE ROTATION (hold): 3 charge stages, bigger projectile and
	            blast per stage
	  Ability 3 GOLDEN PURSUIT: golden rush to the first enemy ahead, rotational
	            strikes, huge golden shockwave
	  Ultimate  INFINITE ROTATION: 10-step cinematic, giant golden rotational
	            projectile, battlefield-wide golden shockwave (final form)
	Numbers: TuskConfig.Act4.
]]

local Shared = nil -- (bundled: modules are inlined)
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

-- Projectile with an area blast where it lands (direct target excluded from the blast).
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
	-- Stop just short of the first enemy along the rush line.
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

-- INFINITE ROTATION (ultimate)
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
		S.finishUltimate(player, state) -- final form: no evolution (Studio refills the meter)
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

-- ======================================================================
-- MODULE: TuskActRegistry
-- ======================================================================
__modules["TuskActRegistry"] = function()
--[[
	TuskActRegistry  (ReplicatedStorage.SpinShared.TuskActRegistry)

	The list of Tusk Acts: names, slot labels, themes and whether each
	Act is implemented. The server refuses to equip an Act whose
	Implemented flag is false, and the menu shows it as IN DEVELOPMENT
	(locked, not a fake button).

	To add an Act: create ServerScriptService.SpinServer.TuskActs.TuskActN,
	add its client choreography in SpinClient.TuskActVFX.ActN, then set
	Implemented = true here.
]]

local TuskActRegistry = {}

TuskActRegistry.Acts = {
	[1] = {
		Name = "TUSK ACT 1",
		Tagline = "The beginning of Spin",
		Implemented = true,
		Theme = { Primary = Color3.fromRGB(90, 230, 255), Secondary = Color3.fromRGB(40, 120, 255) },
		M1 = "NAIL COMBO",
		Abilities = { "NAIL SHOT", "NAIL BARRAGE", "SPINNING NAIL" },
		AbilityKinds = { "Press", "Press", "Hold" }, -- Hold = charge on press, fire on release
		Ultimate = "AWAKEN: INFINITE ROTATION",
		Next = 2, -- the ultimate awakens Tusk to this Act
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
		Next = nil, -- final form
	},
	-- Gyro Zeppeli: a separate character that reuses the same ability system.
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
		Module = "GyroZeppeli", -- server moves
		ClientModule = "Gyro", -- client visuals (TuskActVFX.Gyro)
		CardTitle = "STAND  ·  BALL BREAKER",
	},
	-- Diego Brando: Scary Monsters (dinosaur Stand). Same ability system.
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
		Module = "DiegoBrando", -- server moves
		ClientModule = "Diego", -- client visuals (TuskActVFX.Diego)
		CardTitle = "STAND  ·  SCARY MONSTERS",
		-- The HUD shows a timer on these slots while the attribute (server time) is in the future.
		Buffs = {
			{ Slot = 3, Attribute = "DinoModeUntil", Text = "ACTIVE" },
			{ Slot = 2, Attribute = "ThrallUntil", Text = "COMMAND" },
		},
	},
	-- Pork Pie Hat Kid: WIRED (fish hooks and steel cables from a winch in his mouth).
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
		Module = "PorkPieHatKid", -- server moves
		ClientModule = "PorkPie", -- client visuals (TuskActVFX.PorkPie)
		CardTitle = "STAND  ·  WIRED",
		Buffs = {
			{ Slot = 2, Attribute = "BaitPanUntil", Text = "BAITED" },
		},
	},
	-- Sandman (Soundman): IN A SILENT WAY (sounds written as solid words that
	-- cut, burn and explode when touched).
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
		Module = "Sandman", -- server moves
		WalkSpeed = 1.25, -- he's a runner: 25% faster than everyone else
		ClientModule = "SandmanVFX", -- client visuals (TuskActVFX.SandmanVFX)
		CardTitle = "STAND  ·  IN A SILENT WAY",
	},
	-- Mountain Tim: OH! LONESOME ME (splits his body into pieces that slide
	-- along his lasso rope).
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
		Module = "MountainTim", -- server moves
		ClientModule = "MountainTimVFX", -- client visuals (TuskActVFX.MountainTimVFX)
		CardTitle = "STAND  ·  OH! LONESOME ME",
	},
	-- Hot Pants: CREAM STARTER (a spray can that sprays flesh: seals wounds,
	-- coats and smothers enemies).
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
		Module = "HotPants", -- server moves
		ClientModule = "HotPantsVFX", -- client visuals (TuskActVFX.HotPantsVFX)
		CardTitle = "STAND  ·  CREAM STARTER",
		Buffs = {
			{ Slot = 3, Attribute = "FleshMendUntil", Text = "HEALING" },
		},
	},
	-- Blackmore: CATCH THE RAINBOW (freezes raindrops in mid-air: cuts with
	-- them, walks on them, scatters into them).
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
		Module = "Blackmore", -- server moves
		ClientModule = "BlackmoreVFX", -- client visuals (TuskActVFX.BlackmoreVFX)
		CardTitle = "STAND  ·  CATCH THE RAINBOW",
	},
	-- Axl RO: CIVIL WAR (makes a target's guilt real: specters and the things
	-- they abandoned rise up and engulf them in a crushing membrane; water,
	-- like the rain, washes it away).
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
		Module = "Axl", -- server moves
		ClientModule = "AxlVFX", -- client visuals (TuskActVFX.AxlVFX)
		CardTitle = "STAND  ·  CIVIL WAR",
		Passive = "GUILT: your hits mark them; your moves feed on it",
	},
	-- Funny Valentine: D4C (Dirty Deeds Done Dirt Cheap): slips between
	-- parallel worlds when sandwiched between things (a flag), brings
	-- people from other worlds, and Love Train turns misfortune away.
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
		Module = "Valentine", -- server moves
		ClientModule = "ValentineVFX", -- client visuals (TuskActVFX.ValentineVFX)
		CardTitle = "STAND  ·  D4C",
		Buffs = {
			{ Slot = 2, Attribute = "ParallelCloneUntil", Text = "PARALLEL" },
		},
	},
	-- Diego Brando from another world (AU): THE WORLD (stops time).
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
		Module = "DiegoAU", -- server moves
		ClientModule = "DiegoAUVFX", -- client visuals (TuskActVFX.DiegoAUVFX)
		CardTitle = "STAND  ·  THE WORLD",
		Buffs = {
			{ Slot = 2, Attribute = "WorldBarrageUntil", Text = "MUDA" },
		},
	},
	-- Josuke Higashikata (JoJolion): SOFT & WET (plunder bubbles that steal
	-- things from what they touch: friction, sight, sound...).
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
		Module = "Josuke", -- server moves
		ClientModule = "JosukeVFX", -- client visuals (TuskActVFX.JosukeVFX)
		CardTitle = "STAND  ·  SOFT & WET",
	},
	-- Tooru (JoJolion): WONDER OF U. The "calamity": whoever pursues him is
	-- struck by misfortune (falling debris, trips, accidents).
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
		Module = "Tooru", -- server moves
		ClientModule = "TooruVFX", -- client visuals (TuskActVFX.TooruVFX)
		CardTitle = "STAND  ·  WONDER OF U",
	},
	-- Jodio Joestar (The JOJOLands): NOVEMBER RAIN. Heavy raindrops that
	-- strike with crushing pressure.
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
		Module = "Jodio", -- server moves
		ClientModule = "JodioVFX", -- client visuals (TuskActVFX.JodioVFX)
		CardTitle = "STAND  ·  NOVEMBER RAIN",
	},
	-- JOHN ROD: a Stand that is a single bent metal rod tracing the outline
	-- of a man. Its user can send it off and steer it from far away.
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
		Module = "JohnRod", -- server moves
		ClientModule = "JohnRodVFX", -- client visuals (TuskActVFX.JohnRodVFX)
		CardTitle = "STAND  ·  JOHN ROD",
	},
	-- RINGO ROADAGAIN: MANDOM. Turning his watch rewinds time by exactly 6
	-- seconds, and only he remembers.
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
		Module = "Ringo", -- server moves
		ClientModule = "RingoVFX", -- client visuals (TuskActVFX.RingoVFX)
		CardTitle = "STAND  ·  MANDOM",
	},
	-- JOTARO KUJO: STAR PLATINUM. Precision, speed and power; stops time.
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
		Module = "Jotaro", -- server moves
		ClientModule = "JotaroVFX", -- client visuals (TuskActVFX.JotaroVFX)
		CardTitle = "STAND  ·  STAR PLATINUM",
	},
	-- DIO: THE WORLD (Part 3; not Diego's). A vampire; knives; a road roller.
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
		Module = "Dio", -- server moves
		ClientModule = "DioVFX", -- client visuals (TuskActVFX.DioVFX)
		CardTitle = "STAND  ·  THE WORLD",
	},
	-- JOSEPH JOESTAR: HERMIT PURPLE. Thorny vines, Hamon through them, and running away.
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
		Module = "Joseph", -- server moves
		ClientModule = "JosephVFX", -- client visuals (TuskActVFX.JosephVFX)
		CardTitle = "STAND  ·  HERMIT PURPLE",
	},
	-- JEAN PIERRE POLNAREFF: SILVER CHARIOT. A knight with a rapier.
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
		Module = "Polnareff", -- server moves
		ClientModule = "PolnareffVFX", -- client visuals (TuskActVFX.PolnareffVFX)
		CardTitle = "STAND  ·  SILVER CHARIOT",
	},
	-- SILVER CHARIOT REQUIEM: Silver Chariot pierced by the Requiem Arrow
	-- (Polnareff only, from the arrow; back to Act 23 when he goes down).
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
		Module = "ChariotRequiem", -- server moves
		ClientModule = "ChariotRequiemVFX", -- client visuals (TuskActVFX.ChariotRequiemVFX)
		CardTitle = "STAND  ·  SILVER CHARIOT REQUIEM",
	},
	-- JOSUKE HIGASHIKATA (Part 4): CRAZY DIAMOND. Breaks things and restores them.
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
		Module = "Josuke4", -- server moves
		ClientModule = "Josuke4VFX", -- client visuals (TuskActVFX.Josuke4VFX)
		CardTitle = "STAND  ·  CRAZY DIAMOND",
	},
	-- YOSHIKAGE KIRA: KILLER QUEEN. Anything it touches becomes a bomb.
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
		Module = "Kira", -- server moves
		ClientModule = "KiraVFX", -- client visuals (TuskActVFX.KiraVFX)
		CardTitle = "STAND  ·  KILLER QUEEN",
	},
	-- OKUYASU NIJIMURA: THE HAND. Its right palm erases space.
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
		Module = "Okuyasu", -- server moves
		ClientModule = "OkuyasuVFX", -- client visuals (TuskActVFX.OkuyasuVFX)
		CardTitle = "STAND  ·  THE HAND",
	},
	-- GYRO WITH THE SAINT'S EYES (Gyro only: while he holds the corpse's Eyes;
	-- back to Act 5 when he loses them). Act 28 is Rohan.
	-- ROHAN KISHIBE: HEAVEN'S DOOR. People become books; he writes in them.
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
		Module = "Rohan", -- server moves
		ClientModule = "RohanVFX", -- client visuals (TuskActVFX.RohanVFX)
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
		Module = "GyroEyes", -- server moves
		ClientModule = "GyroEyesVFX", -- client visuals (TuskActVFX.GyroEyesVFX)
		CardTitle = "STAND  ·  BALL BREAKER (SAINT'S EYES)",
	},
	-- GIORNO GIOVANNA (Part 5): GOLD EXPERIENCE. Gives life to what it touches.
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
		Module = "Giorno", -- server moves
		ClientModule = "GiornoVFX", -- client visuals (TuskActVFX.GiornoVFX)
		CardTitle = "STAND  ·  GOLD EXPERIENCE",
	},
	-- GOLD EXPERIENCE REQUIEM: Gold Experience pierced by the Requiem Arrow
	-- (Giorno only, from the arrow; back to Act 30 when he goes down).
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
		Module = "GoldExperienceRequiem", -- server moves
		ClientModule = "GERVFX", -- client visuals (TuskActVFX.GERVFX)
		CardTitle = "STAND  ·  GOLD EXPERIENCE REQUIEM",
	},
	-- DIAVOLO (Part 5): KING CRIMSON. Erases time; Epitaph sees the future.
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
		Module = "Diavolo", -- server moves
		ClientModule = "DiavoloVFX", -- client visuals (TuskActVFX.DiavoloVFX)
		CardTitle = "STAND  ·  KING CRIMSON",
	},
	-- D4C -LOVE TRAIN-: D4C while Valentine holds the COMPLETE Saint's Corpse
	-- (back to Act 13 the moment he doesn't).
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
		Module = "LoveTrain", -- server moves
		ClientModule = "LoveTrainVFX", -- client visuals (TuskActVFX.LoveTrainVFX)
		CardTitle = "STAND  ·  D4C -LOVE TRAIN-",
	},
	-- JOLYNE CUJOH (Part 6): STONE FREE. Her body unravels into string.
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
		Module = "Jolyne", -- server moves
		ClientModule = "JolyneVFX", -- client visuals (TuskActVFX.JolyneVFX)
		CardTitle = "STAND  ·  STONE FREE",
	},
	-- WEATHER REPORT (Part 6): the Stand WEATHER REPORT. Controls the weather.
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
		Module = "WeatherReport", -- server moves
		ClientModule = "WeatherReportVFX", -- client visuals (TuskActVFX.WeatherReportVFX)
		CardTitle = "STAND  ·  WEATHER REPORT",
	},
	-- ENRICO PUCCI (Part 6): WHITESNAKE. Steals Stand and memory discs.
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
		Module = "Pucci", -- server moves
		ClientModule = "PucciVFX", -- client visuals (TuskActVFX.PucciVFX)
		CardTitle = "STAND  ·  WHITESNAKE",
	},
	-- C-MOON: Whitesnake after Pucci takes in the Green Baby (back to Act 36
	-- when he goes down).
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
		Module = "CMoon", -- server moves
		ClientModule = "CMoonVFX", -- client visuals (TuskActVFX.CMoonVFX)
		CardTitle = "STAND  ·  C-MOON",
	},
	-- MADE IN HEAVEN: C-Moon after the fourteen words at Pucci's gravity
	-- point (back to Act 36 when he goes down).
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
		Module = "MadeInHeaven", -- server moves
		ClientModule = "MadeInHeavenVFX", -- client visuals (TuskActVFX.MadeInHeavenVFX)
		CardTitle = "STAND  ·  MADE IN HEAVEN",
	},
	-- THE WORLD OVER HEAVEN: DIO's The World after he gathers enough of the
	-- Saint's Corpse (back to Act 21 when he goes down).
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
		Module = "OverHeaven", -- server moves
		ClientModule = "OverHeavenVFX", -- client visuals (TuskActVFX.OverHeavenVFX)
		CardTitle = "STAND  ·  THE WORLD OVER HEAVEN",
	},
	-- KILLER QUEEN: BITES THE DUST: the Requiem Arrow pierces Kira's Killer
	-- Queen (back to Act 26 when he goes down).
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
		Module = "BitesTheDust", -- server moves
		ClientModule = "BitesTheDustVFX", -- client visuals (TuskActVFX.BitesTheDustVFX)
		CardTitle = "STAND  ·  BITES THE DUST",
	},
	-- KARS (Part 2): the Pillar Man. No Stand: blades of light.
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
		Module = "Kars", -- server moves (and the Red Stone of Aja)
		ClientModule = "KarsVFX", -- client visuals (TuskActVFX.KarsVFX)
		CardTitle = "PILLAR MAN  ·  KARS",
	},
	-- THE ULTIMATE LIFEFORM: Kars with the Red Stone of Aja (back to Act 41
	-- when he goes down).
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
		Module = "UltimateKars", -- server moves
		ClientModule = "UltimateKarsVFX", -- client visuals (TuskActVFX.UltimateKarsVFX)
		CardTitle = "ULTIMATE LIFEFORM  ·  KARS",
	},
	-- JOSEPH JOESTAR (PART 2): young Joseph, no Stand, Hamon and tricks.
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
		Module = "YoungJoseph", -- server moves (and the plane)
		ClientModule = "YoungJosephVFX", -- client visuals (TuskActVFX.YoungJosephVFX)
		CardTitle = "HAMON  ·  JOSEPH JOESTAR (PART 2)",
	},
	-- CAESAR ZEPPELI: no Stand, Hamon through soap bubbles.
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
		Module = "Caesar", -- server moves
		ClientModule = "CaesarVFX", -- client visuals (TuskActVFX.CaesarVFX)
		CardTitle = "BUBBLE HAMON  ·  CAESAR ZEPPELI",
	},
	-- YASUHO HIROSE: PAISLEY PARK (Part 8).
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
		Module = "PaisleyPark", -- server moves
		ClientModule = "PaisleyParkVFX", -- client visuals (TuskActVFX.PaisleyParkVFX)
		CardTitle = "PAISLEY PARK  ·  YASUHO HIROSE",
	},
	-- OJIRO SASAME: BORN THIS WAY (Part 8).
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
		Module = "BornThisWay", -- server moves
		ClientModule = "BornThisWayVFX", -- client visuals (TuskActVFX.BornThisWayVFX)
		CardTitle = "BORN THIS WAY  ·  OJIRO SASAME",
	},
	-- DRAGONA JOESTAR: SMOOTH OPERATORS (Part 9).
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
		Module = "SmoothOperators", -- server moves
		ClientModule = "SmoothOperatorsVFX", -- client visuals (TuskActVFX.SmoothOperatorsVFX)
		CardTitle = "SMOOTH OPERATORS  ·  DRAGONA JOESTAR",
	},
	-- PACO LABURANTES: THE HUSTLE (Part 9).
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
		Module = "TheHustle", -- server moves
		ClientModule = "TheHustleVFX", -- client visuals (TuskActVFX.TheHustleVFX)
		CardTitle = "THE HUSTLE  ·  PACO LABURANTES",
	},
}

-- Which character an Act belongs to ("Johnny" for Tusk Acts 1-4).
function TuskActRegistry.characterOf(act)
	local info = TuskActRegistry.Acts[act]
	return info and info.Character or "Johnny"
end

-- The Act a character starts on.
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

-- ======================================================================
-- MODULE: TuskAwakening
-- ======================================================================
__modules["TuskAwakening"] = function()
--[[
	TuskAwakening  (ServerScriptService.SpinServer.TuskAwakening)

	Johnny's AWAKENING (G on Tusk Acts 1-3): INFINITE ROTATION. A golden
	spinning nail charged with the Golden Rotation fires (stronger each Act),
	blasts where it lands, and Tusk AWAKENS one Act higher (1 -> 2 -> 3 -> 4).
	Act 4's own ultimate is the full Infinite Rotation (TuskAct4).
	You can't pick your Act: awakening is the only way up, and dying sends
	you back to Act 1 (TuskConfig.Progression).
	Numbers: TuskConfig.Awakening (one value per Act 1-3).
]]

local Shared = nil -- (bundled: modules are inlined)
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
	-- The Infinite Rotation visuals (Act 4's), scaled by the Act.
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
		-- ...and Tusk awakens one Act higher.
		S.finishUltimate(player, state)
	end)
end

return TuskAwakening
end

-- ======================================================================
-- MODULE: TuskHitbox
-- ======================================================================
__modules["TuskHitbox"] = function()
--[[
	TuskHitbox  (ServerScriptService.SpinServer.TuskHitbox)
	Server-side spatial queries for melee and area attacks.
	Returns unique characters (models with a Humanoid), nearest first.
]]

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

-- True if nothing but characters blocks the line between the two points.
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

-- ======================================================================
-- MODULE: TuskMoves
-- ======================================================================
__modules["TuskMoves"] = function()
--[[
	TuskMoves  (ServerScriptService.SpinServer.TuskMoves)

	Shared server building blocks for every Tusk Act, so each Act module
	only describes what makes it different:
	  m1(...)          generic 4-hit combo (portals, multi-hits, AoE finisher, nail hits)
	  findTarget(...)  nearest valid enemy in a cone with line of sight
	  aoe(...)         radius hit with line-of-sight checks
	  boxHit(...)      oriented box hit
	  safeStep(...)    validated short teleport / dash destination
	  nail(...)        fire a nail with standard damage handling
	All damage still goes through TuskService.hit -> CombatAdapter.
]]

local Shared = nil -- (bundled: modules are inlined)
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

---------------------------------------------------------------------------
-- Targeting and area damage
---------------------------------------------------------------------------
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

-- Damage everyone in a radius (line of sight from `center`). Returns hit count.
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

---------------------------------------------------------------------------
-- Movement
---------------------------------------------------------------------------
-- Validated destination for a short teleport/dash along a flat direction.
-- Stops before walls, needs ground below, and free space to stand in.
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
	-- Walk back from the furthest point until a valid spot is found.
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

---------------------------------------------------------------------------
-- Nails
---------------------------------------------------------------------------
--[[ spec: Origin, Direction, Speed, Radius, Range, Style, Charge,
          Damage, Stun, Knockback, Launch, Source, OnEnd ]]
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

---------------------------------------------------------------------------
-- Generic M1 combo
---------------------------------------------------------------------------
--[[ m1cfg.Hits[i] fields: Damage, Stun, Knockback, Launch,
     Portal (cosmetic), Repeat + RepeatInterval (multi-hit), AoeRadius
     (finisher hits a radius instead of the box), ShockwaveRadius (visual),
     Projectile = { Speed, Radius, Range } (nail instead of melee) ]]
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
	state.M1LockUntil = state.LockUntil -- (a dash can cancel this recovery)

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

-- Ring of points around a center (portal placement shared by server and client payloads).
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

-- ======================================================================
-- MODULE: TuskService
-- ======================================================================
__modules["TuskService"] = function()
--[[
	TuskService  (ServerScriptService.SpinServer.TuskService)

	Server brain for Tusk (the "TuskController" of the design doc):
	  * equips / switches Acts (validated against TuskActRegistry and
	    TuskConfig.Progression)
	  * routes every TuskRequest to the active Act module or TuskSneakService
	  * owns per-player state, action locks, cooldowns, the ultimate meter
	  * gives Act modules safe helpers: hit(), fireNail(), aim(), origin()...

	Request protocol (client -> server, TuskRequest:FireServer):
	  "Select", act          equip Act n (0 = unequip)
	  "M1", aim              basic attack (sneak attack while sneaking)
	  "Ability", slot, phase, aim   slot 1..3, phase "Press" | "Release"
	  "Ultimate", aim
	  "Sneak", on

	Attributes it sets (replicated; clients render from them):
	  Player.TuskUlt (0..Max)  Character.TuskAct  Character.TuskCharge
	  Character.TuskAwakened   Character.Armored  (Sneak ones: see TuskSneakService)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Net = __require("Net")
local Adapter = __require("CombatAdapter")
local Cooldowns = __require("CooldownService")
local Projectiles = __require("ProjectileService")
local Hitbox = __require("TuskHitbox")

local Request = Net.get("TuskRequest")
local FX = Net.get("TuskFX")

local TuskService = {}
TuskService.Hitbox = Hitbox
TuskService.Adapter = Adapter
TuskService.Projectiles = Projectiles

local states = {} -- [player] = state
TuskService.States = states -- (read-only use: who owns a character, e.g. NPC perfect dodges)
local rate = {}
local actModules = {}
local Defense -- DefenseService (block / dash), loaded in init
local Sneak -- set in init (circular dependency)

local RATE_LIMIT = 24 -- requests per second

---------------------------------------------------------------------------
-- Helpers for Act modules
---------------------------------------------------------------------------
function TuskService.getState(player)
	return states[player]
end

function TuskService.fx(name, data)
	FX:FireAllClients(name, data)
end

function TuskService.tell(player, kind, data)
	if typeof(player) ~= "Instance" then
		return -- a Stand-user NPC (StandBots): nobody to tell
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

-- Returns true if ready; otherwise tells the client how long is left.
function TuskService.cooldownReady(player, state, name, slot)
	local remaining = Cooldowns.remaining(player, cooldownKey(state, name))
	if remaining > 0 then
		TuskService.tell(player, "Denied", { Reason = "Cooldown", Slot = slot, Remaining = remaining })
		return false
	end
	return true
end

function TuskService.startCooldown(player, state, name, seconds, slot)
	-- Saint's Corpse (Eyes): abilities recharge faster.
	local character = player.Character
	seconds = seconds * (character and character:GetAttribute("CorpseCooldown") or 1)
	-- Gyro's Spin boost (a Steel Ball bought in the shop).
	if character and (character:GetAttribute("SpinBoostUntil") or 0) > workspace:GetServerTimeNow() then
		seconds = seconds * (character:GetAttribute("SpinBoostCooldown") or 1)
	end
	Cooldowns.start(player, cooldownKey(state, name), seconds)
	TuskService.tell(player, "Cooldown", { Slot = slot, Duration = seconds })
end

-- A token that changes on death / Act switch, so delayed actions can
-- check they still belong to the same "life".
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

-- Spawn point for attacks, pulled back to the root if a wall is in the way.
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
	-- Saint's Corpse (Ears): the ultimate charges faster.
	local character = player.Character
	amount = amount * (character and character:GetAttribute("CorpseUltGain") or 1)
	-- The Requiem Arrow's blessing.
	if character and (character:GetAttribute("ArrowBlessUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("ArrowUltGain") or 1)
	end
	-- The Devil's Palm's awakening.
	if character and (character:GetAttribute("PalmAwakenUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("PalmUltGain") or 1)
	end
	-- Bounty board shop (Lucky Horseshoe).
	if character and (character:GetAttribute("ShopUltUntil") or 0) > workspace:GetServerTimeNow() then
		amount = amount * (character:GetAttribute("ShopUltGain") or 1)
	end
	local current = player:GetAttribute("TuskUlt") or 0
	player:SetAttribute("TuskUlt", math.clamp(current + amount, 0, max))
end

function TuskService.spendUlt(player)
	local max = TuskConfig.Ultimate.MaxMeter
	if (player:GetAttribute("TuskUlt") or 0) < max then
		TuskService.tell(player, "Denied", { Reason = "UltNotReady" })
		return false
	end
	-- Each Act must be played for a while before the next awakening.
	local state = states[player]
	local wait = TuskConfig.Ultimate.MinSecondsPerAct or 0
	if state and state.ActSince and os.clock() - state.ActSince < wait then
		TuskService.tell(player, "Denied", { Reason = "TooSoon", Remaining = wait - (os.clock() - state.ActSince) })
		return false
	end
	player:SetAttribute("TuskUlt", 0)
	-- Its own hits don't charge the next one.
	player:SetAttribute("TuskUltNoGainUntil", workspace:GetServerTimeNow() + (TuskConfig.Ultimate.NoGainAfterUse or 10))
	return true
end

-- All Tusk damage goes through here: CombatAdapter + ultimate meter.
function TuskService.hit(player, targetCharacter, info)
	local ok, damage = Adapter.dealHit(player, targetCharacter, info)
	if ok then
		TuskService.addUlt(player, (damage or 0) * TuskConfig.Ultimate.GainPerDamage)
	end
	return ok
end

-- Server projectile with a Tusk nail visual.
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

-- Server projectile with a Steel Ball visual (Gyro).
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

-- Server projectile with a Wired fish-hook visual (Pork Pie Hat Kid).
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

-- Server projectile with a written-sound visual (Sandman: In a Silent Way).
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

-- Server projectile with a lasso visual (Mountain Tim).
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

-- Server projectile with a frozen-raindrop visual (Blackmore).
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

-- Server projectile with a piece of abandoned junk as the visual (Axl RO).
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

-- Server projectile with a thrown-knife visual (Diego from another world).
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

-- Server projectile with a silver dinner-knife visual (DIO: The World).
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

-- Server projectile with a plunder-bubble visual (Josuke: Soft & Wet).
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

-- Server projectile with a heavy-raindrop visual (Jodio: November Rain).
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

-- Soft & Wet's PLUNDER: SOUND (and anything like it): no abilities for a while.
function TuskService.isSilenced(character)
	return character ~= nil and (character:GetAttribute("SilencedUntil") or 0) > workspace:GetServerTimeNow()
end

-- Some characters walk faster or slower (Registry WalkSpeed, e.g. Sandman).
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

-- Charge helpers (hold abilities): sets the replicated TuskCharge attribute.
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

---------------------------------------------------------------------------
-- Equip / switch
---------------------------------------------------------------------------
local function cleanupAct(player, state)
	state.Life = state.Life + 1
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
		-- Acts are reached through ultimates; the menu is a Studio testing aid only.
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

-- Remember when the current Act began (the HUD shows the lock timer).
function TuskService.markActStart(player, state)
	state.ActSince = os.clock()
	player:SetAttribute("TuskActSince", workspace:GetServerTimeNow())
end

-- Awakening: move straight to another Act (no menu rules, no switch cooldown).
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

-- Called by every Act's ultimate when its attack has finished.
function TuskService.finishUltimate(player, state)
	local info = Registry.get(state.Act)
	if TuskConfig.Progression.Mode == "Awaken" and info and info.Next then
		TuskService.evolve(player, state, info.Next)
	end
	if RunService:IsStudio() and TuskConfig.Ultimate.StudioRefill then
		player:SetAttribute("TuskUlt", TuskConfig.Ultimate.MaxMeter)
	end
end

---------------------------------------------------------------------------
-- Request routing
---------------------------------------------------------------------------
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
	-- In a raid, characters are locked.
	if (action == "Select" or action == "Character") and typeof(player) == "Instance" and player:GetAttribute("RaidLocked") then
		TuskService.tell(player, "Denied", { Reason = "RaidLocked" })
		return
	end
	if action == "Select" then
		TuskService.select(player, a)
		return
	end
	if action == "Character" then
		-- Character dropdown: "Johnny" (Tusk, starts at Act 1) or "Gyro" (Ball Breaker).
		local st = states[player]
		local start = typeof(a) == "string" and Registry.StartAct[a]
		if not st or not start then
			return
		end
		if st.Act and Registry.characterOf(st.Act) == a then
			return -- already playing that character
		end
		if TuskService.isBusy(st) or st.Charging or st.Burrowed then
			return
		end
		TuskService.select(player, start, true)
		return
	end
	if action == "ThrowItem" then
		-- A Steel Ball or Wrecking Ball bought in the shop.
		local st = states[player]
		if st and TuskService.ThrowItem then
			TuskService.ThrowItem(player, st, a)
		end
		return
	end
	if action == "CorpseMove" then
		-- The character's own move, unlocked by holding a Saint's Corpse part.
		local st = states[player]
		if st and TuskService.CorpseMove then
			TuskService.CorpseMove(player, st, a)
		end
		return
	end
	if action == "RainFloat" then
		-- Blackmore standing on frozen raindrops in mid-air (the movement is the
		-- client's; this only shows the drops to everyone).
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
		-- Every character can sneak (only Johnny's Tusk can burrow out of it).
		Sneak.toggle(player, state, a == true)
		return
	end
	if state.Burrowed then
		return
	end
	-- Steering a remote Stand (John Rod): movement input, sent many times a second.
	if action == "Steer" then
		if module and module.Steer then
			module.Steer(TuskService, player, state, a)
		end
		return
	end
	-- A Stand's special (R), for those that have one (C-Moon: remote control).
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
	-- Block and Dash work for every character.
	if action == "Block" then
		Defense.block(player, state, a == true)
		return
	elseif action == "Dash" then
		Defense.dash(player, state, a)
		return
	end
	-- Attacking drops the block.
	if action == "M1" or action == "Ultimate" or (action == "Ability" and b ~= "Release") then
		Defense.release(player, state)
	end

	-- Releasing a held ability is allowed even mid-lock; everything else needs a free player.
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
			-- Everyone else ambushes: out of sneak, the first hit does extra damage.
			Sneak.ambush(player, state)
			module.M1(TuskService, player, state, a)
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
		module.Ultimate(TuskService, player, state, a)
	end
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------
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
		-- Back to the character's first Act after dying (Johnny -> Act 1; Gyro stays Gyro).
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
	-- Getting stunned interrupts charges and breaks sneak (counterplay).
	character:GetAttributeChangedSignal(Adapter.Settings.StunAttribute):Connect(function()
		if not Adapter.isStunned(character) or state.Character ~= character then
			return
		end
		if Defense then
			Defense.release(player, state) -- a stun knocks you out of your block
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

-- Stand-user NPCs (StandBots): a bot is a table that looks enough like a
-- Player for the move code ({ Name, UserId < 0, Character, Neutral,
-- GetAttribute, SetAttribute }). It gets a normal state and plays an Act.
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
			-- One broken character script must not take the whole game down.
			local ok, result = pcall(__require, name)
			if ok then
				actModules[act] = result
			else
				warn("[Spin] Couldn't load " .. name .. " (character " .. tostring(info.Character) .. "): " .. tostring(result))
			end
		end
	end
	-- Character modules with always-on behaviour (passives) start here.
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
	-- Tell every client which characters this server can actually play (each
	-- non-Johnny character is an optional script), so the menu can say so.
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

-- ======================================================================
-- MODULE: TuskSneakService
-- ======================================================================
__modules["TuskSneakService"] = function()
--[[
	TuskSneakService  (ServerScriptService.SpinServer.TuskSneakService)

	Tusk Sneak (every Act): a crouched, slowed stalking state, plus the
	Sneak Attack (M1 while sneaking):
	  1. Tusk sinks into the ground (Burrow): invisible and briefly untargetable
	  2. a distortion warning appears under the target (WarningTime before emergence)
	  3. Tusk emerges behind the target at a server-validated safe spot
	  4. surprise hit + launch, finished with a blue shockwave

	Counterplay: the warning is visible and audible, a target that moves
	MaxTargetDrift studs away is missed, getting hit breaks sneak, and both
	sneak and the attack have cooldowns.

	Every character can sneak: NPCs don't notice a sneaking player until
	they're close (StandBots), other players see them fade with distance and
	can't see their name (TuskSneakController), and bounty hunters lose
	track of them (BountyUI). Attacking out of sneak as anyone but Johnny is
	an AMBUSH: the first hit within a moment does extra damage (CombatAdapter).

	Character attributes: TuskSneaking, TuskBurrowed, AmbushUntil, SpottedUntil.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Adapter = __require("CombatAdapter")
local Cooldowns = __require("CooldownService")
local Hitbox = __require("TuskHitbox")

local TuskSneakService = {}
local S -- TuskService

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

-- Attacking out of sneak (anyone but Johnny): leave sneak, and the first
-- hit in the next moment is an ambush (extra damage; CombatAdapter).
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
	-- Your name and health bar disappear while you sneak.
	state.SneakDisplay = humanoid.DisplayDistanceType
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	task.delay(cfg.MaxDuration, function()
		if state.SneakToken == token then
			TuskSneakService.exit(player, state, true)
		end
	end)
end

-- Nearest enemy in front, in range, with line of sight.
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

-- Safe emergence point near the target: behind first, then the sides, then in front.
-- Must have clear line of sight from the target, solid ground below and free space.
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

--[[
	Burrow -> warning -> emerge behind the target -> hit + shockwave.
	Shared by the Sneak Attack and Act 2's Underground Pursuit.
	a = { BurrowTime, WarningTime, EmergeDistance, MaxTargetDrift, Range,
	      HitRadius, Damage, Stun, Knockback, Launch }
]]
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
	-- Anchor in place while underground so the hidden body can't wander.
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
			-- Whiff: surface where we went under.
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

-- ======================================================================
-- MODULE: VoidRescue
-- ======================================================================
__modules["VoidRescue"] = function()
--[[
	VoidRescue  (ServerScriptService.SpinServer.VoidRescue)

	A safety net. Every quarter second it looks at each player's character:
	  * it remembers the last spot where they were standing on something
	  * if they've been thrown somewhere broken (a NaN position, miles off
	    the map, or falling into the void below the map), it puts them back
	    on that last safe spot, stops them dead and clears any pushes on them
	    ("RESCUED FROM THE VOID")
	Numbers: TuskConfig.VoidRescue.
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))

local VoidRescue = {}
local cfg = TuskConfig.VoidRescue or {}
local safe = setmetatable({}, { __mode = "k" }) -- [character] = CFrame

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
	-- Standing on something and not flying fast: a safe spot.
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

-- ======================================================================
-- MODULE: WeatherService
-- ======================================================================
__modules["WeatherService"] = function()
--[[
	WeatherService  (ServerScriptService.SpinServer.WeatherService)

	Rain for the whole server: every TuskConfig.Weather.RainEvery seconds it
	rains for RainDuration seconds. Sets these ReplicatedStorage attributes:
	  SpinRaining   true while it rains
	  SpinRainEnds  server time the rain stops
	  SpinNextRain  server time the next rain starts
	Clients draw the rain (WeatherClient). Blackmore can walk on raindrops
	while it rains (TuskActs/Blackmore + BlackmoreVFX).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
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

-- ======================================================================
-- START
-- ======================================================================

-- Only ONE Spin_Server may run. A second copy (an old one left in the game)
-- would spawn every NPC twice (stacked on the same camp: one NPC with two
-- Stands) and double all the work (lag).
if _G.__SpinServerRunning then
	warn("[Spin] Another Spin_Server is already running (" .. tostring(_G.__SpinServerRunning) .. "). This copy (" .. script:GetFullName() .. ") is NOT starting. Delete the extra copy: two copies spawn every NPC twice and lag the game.")
	return
end
_G.__SpinServerRunning = script:GetFullName()

-- Client check: every player's Spin_Client says "started" when it runs. If
-- one never does (it didn't compile, isn't a LocalScript, is in the wrong
-- place, or is disabled), the SERVER puts a notice on that player's screen,
-- since Spin_Client can't. What each client reports is printed here too.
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

-- Character scripts: each character is its own ModuleScript named like
-- "Gyro_Server" / "Gyro_Client". They're found by name anywhere in the usual
-- places (a SpinCharacters folder is tidy but not required), and anything
-- set up wrong is explained in the Output window.
local __packsLoaded = {}
local __packProblems = {} -- plain-English setup problems (shown on screen too)
local function __problem(text)
	table.insert(__packProblems, text)
	warn("[Spin] " .. text)
end
local function __loadPacks(side)
	local suffix = side == "server" and "_server" or "_client"
	local roots = side == "server"
		and { game:GetService("ServerScriptService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage") }
		or { game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst") }
	-- Only the real character scripts are loaded (e.g. "Gyro_Server"); other
	-- scripts in the game that happen to end in _Server / _Client are ignored.
	local allowed = {}
	for id in pairs(__require("TuskActRegistry").StartAct) do
		allowed[string.lower(id) .. suffix] = id
	end
	local found = 0
	for _, root in ipairs(roots) do
		for _, pack in ipairs(root:GetDescendants()) do
			local name = string.lower(pack.Name):gsub("%.lua$", ""):gsub("%s", "")
			local builtIn = name == "johnny" .. suffix or name == "map" .. suffix -- (now inside Spin_Server / Spin_Client)
			if builtIn and pack:IsA("LuaSourceContainer") and not __packsLoaded[name] then
				__packsLoaded[name] = true
				print("[Spin] " .. pack:GetFullName() .. " isn't needed any more (it's built into Spin_" .. (side == "server" and "Server" or "Client") .. "). You can delete it.")
			elseif not allowed[name] and not __packsLoaded[name] and pack:IsA("ModuleScript")
				and pack.Parent and pack.Parent.Name == "SpinCharacters" and name:match("^%w+" .. suffix .. "$") then
				-- A character script this copy of the game doesn't know about:
				-- Spin_Server / Spin_Client is older than the character.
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
		-- A _Client script the server can see but players can't.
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
-- Spiral Heights and the newer places (Mansion, Colosseum, Prison, Launch Site) go into a map saved before they existed.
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
-- Each system starts in its own thread: one that fails OR gets stuck
-- waiting can't stop the rest. A watchdog names any still not started.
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
__start("ShopBalls", TuskService)
__start("RaceService")
__start("NPCService")
__start("TestDummies")
print("[Spin] Server ready")
