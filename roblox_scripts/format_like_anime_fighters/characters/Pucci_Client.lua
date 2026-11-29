--[[
	Pucci_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Enrico Pucci (Part 6): Whitesnake; C-Moon from the Green Baby; Made in Heaven from the fourteen words.
	Its other half is Pucci_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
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
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "pucci" or __expect.Side ~= "client") then
		error("this is the code for Pucci_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Pucci_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: CMoonStand
-- ======================================================================
__modules["CMoonStand"] = function()
--[[
	TuskActVFX.CMoonStand  (StarterPlayerScripts.SpinClient.TuskActVFX.CMoonStand)

	C-MOON (Enrico Pucci, after the Green Baby), blocky, matched to the art:
	  * a tall, lean, muscular PALE body (white-grey), deep-cut abs; dark
	    STRIPED BANDS across the upper chest written with DNA letters
	  * a GREEN MANTLE over the shoulders: a collar plate and two straps
	    down the chest in a V, studded with green ARROW-SHAPED SPIKES
	    pointing outward
	  * green GAUNTLETS over the forearms with ragged cuffs; pale hands
	  * a ragged green belt over YELLOW SHORTS with a gold buckle
	  * a long GREEN helmet-head with a horn curling up from the top, red
	    eyes ringed with yellow markings, a yellow sigil on the brow and a
	    wide toothy grin
	Registered with TuskStandModels by CMoonVFX, so TuskStand floats it
	behind him (or wherever he's steering it) with a green aura.
]]

local CMoonStand = {}

local PALE = Color3.fromRGB(222, 224, 234)
local PALE_SHADE = Color3.fromRGB(170, 172, 190)
local STRIPE = Color3.fromRGB(74, 76, 92)
local GREEN = Color3.fromRGB(120, 196, 86)
local GREEN_SHADE = Color3.fromRGB(78, 146, 56)
local GREEN_LIGHT = Color3.fromRGB(170, 226, 120)
local YELLOW = Color3.fromRGB(226, 216, 80)
local GOLD = Color3.fromRGB(210, 170, 70)
local EYE = Color3.fromRGB(240, 70, 90)
local TEETH = Color3.fromRGB(246, 246, 246)
local DARK = Color3.fromRGB(30, 34, 30)

CMoonStand.Aura = Color3.fromRGB(130, 220, 100)
CMoonStand.AuraLight = Color3.fromRGB(220, 255, 200)
CMoonStand.Offset = CFrame.new(2.2, 1.6, 2.8)

local function newPart(model, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Parent = model
	return p
end

local function box(model, parent, name, size, color, cf, material)
	local p = newPart(model, name, size, color, material)
	local w = Instance.new("Weld")
	w.Part0 = parent
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = parent.CFrame * cf
	return p, w
end

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

-- A green arrow-shaped spike pointing out along `cf`'s up (a stem and a head).
local function arrowSpike(model, parent, cf, size)
	box(model, parent, "ArrowStem", Vector3.new(0.1, 0.32, 0.1) * size, GREEN_SHADE, cf * CFrame.new(0, 0.16 * size, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, parent, "ArrowHead", Vector3.new(0.1, 0.26, 0.1) * size, GREEN, cf * CFrame.new(side * 0.08 * size, 0.36 * size, 0) * CFrame.Angles(0, 0, side * 0.75))
	end
end

-- The DNA letters across a striped band.
local function letters(part)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DNA"
		gui.Face = face
		gui.CanvasSize = Vector2.new(400, 40)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Text = "GACTGACT GACTGACT"
		t.TextColor3 = PALE
		t.Parent = gui
		gui.Parent = part
	end
end

function CMoonStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "CMoon"
	local rig = { Joints = {} }

	-- A lean, pale chest; the striped bands across it; abs.
	local tsize = Vector3.new(2.1, 1.95, 1.05) * s
	local torso = newPart(model, "Body", tsize, PALE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	for k = 0, 2 do
		local band = box(model, torso, "Stripe", Vector3.new(tsize.X / s + 0.04, 0.16, tsize.Z / s + 0.04) * s, STRIPE, CFrame.new(0, (0.55 - k * 0.27) * s, 0))
		letters(band)
	end
	for row = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			egg(model, torso, "Ab", Vector3.new(0.42, 0.26, 0.1) * s, PALE_SHADE, CFrame.new(side * 0.24 * s, (-0.35 - row * 0.3) * s, front - 0.02 * s))
		end
	end
	local waist = box(model, torso, "Waist", Vector3.new(1.45, 0.75, 0.88) * s, PALE, CFrame.new(0, -1.3 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, waist, "Ab", Vector3.new(0.36, 0.24, 0.1) * s, PALE_SHADE, CFrame.new(side * 0.2 * s, 0.12 * s, -0.44 * s))
	end
	-- The ragged green belt, yellow shorts, a gold buckle.
	box(model, torso, "Belt", Vector3.new(1.6, 0.26, 1.0) * s, GREEN, CFrame.new(0, -1.72 * s, 0))
	for k = -3, 3 do
		box(model, torso, "BeltFringe", Vector3.new(0.14, 0.18, 0.06) * s, GREEN_SHADE, CFrame.new(k * 0.22 * s, -1.88 * s, -0.52 * s) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * 0.25))
	end
	box(model, torso, "Buckle", Vector3.new(0.3, 0.24, 0.06) * s, GOLD, CFrame.new(0.25 * s, -1.72 * s, -0.53 * s), Enum.Material.Metal)
	box(model, torso, "BuckleHole", Vector3.new(0.16, 0.12, 0.065) * s, GREEN, CFrame.new(0.25 * s, -1.72 * s, -0.535 * s))
	box(model, torso, "Shorts", Vector3.new(1.55, 0.55, 0.95) * s, YELLOW, CFrame.new(0, -2.05 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.5, 0.5, 0.5) * s, PALE_SHADE, CFrame.new(0, 1.15 * s, 0))

	-- The green mantle: a collar plate round the shoulders, two straps down
	-- the chest in a V, arrow spikes all along it.
	box(model, torso, "MantleCollar", Vector3.new(2.5, 0.3, 1.25) * s, GREEN, CFrame.new(0, 0.95 * s, 0))
	box(model, torso, "MantleRim", Vector3.new(2.55, 0.08, 1.3) * s, GREEN_SHADE, CFrame.new(0, 0.8 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "MantleStrap", Vector3.new(0.32, 1.5, 0.08) * s, GREEN, CFrame.new(side * 0.45 * s, 0.25 * s, front - 0.06 * s) * CFrame.Angles(0, 0, side * -0.32))
		box(model, torso, "MantleStrapBack", Vector3.new(0.32, 1.5, 0.08) * s, GREEN, CFrame.new(side * 0.45 * s, 0.25 * s, -front + 0.06 * s) * CFrame.Angles(0, 0, side * -0.32))
		local pad = egg(model, torso, "ShoulderMantle", Vector3.new(1.0, 0.75, 1.15) * s, GREEN, CFrame.new(side * 1.25 * s, 0.75 * s, 0))
		egg(model, torso, "ShoulderShade", Vector3.new(0.9, 0.5, 1.0) * s, GREEN_LIGHT, CFrame.new(side * 1.28 * s, 0.9 * s, -0.05 * s))
		-- Arrow spikes pointing outward round the shoulder.
		for k = 0, 3 do
			local ang = side * (0.4 + k * 0.42)
			arrowSpike(model, pad, CFrame.new(side * 0.25 * s, 0.1 * s, (-0.3 + k * 0.2) * s) * CFrame.Angles(0, 0, -ang), s)
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		arrowSpike(model, torso, CFrame.new(side * 0.85 * s, 1.0 * s, -0.35 * s) * CFrame.Angles(-0.3, 0, side * -0.5), s * 0.9)
	end

	-- The head: a long green helmet with a horn curling up, red eyes ringed
	-- with yellow, a yellow sigil on the brow, a toothy grin.
	local hs = s * 1.15
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.6 * hs, 0)
	local hsize = Vector3.new(0.72, 1.15, 0.82) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, GREEN, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	box(model, head, "Horn", Vector3.new(0.14, 0.45, 0.16) * hs, GREEN_LIGHT, CFrame.new(0, 0.62 * hs, -0.05 * hs) * CFrame.Angles(-0.35, 0, 0))
	box(model, head, "HornTip", Vector3.new(0.1, 0.25, 0.1) * hs, GREEN, CFrame.new(0, 0.86 * hs, -0.18 * hs) * CFrame.Angles(-0.9, 0, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "SideFin", Vector3.new(0.06, 0.4, 0.3) * hs, GREEN_SHADE, CFrame.new(side * 0.3 * hs, 0.5 * hs, 0.1 * hs) * CFrame.Angles(0, 0, side * -0.3))
		local eyeCf = CFrame.new(side * 0.15 * hs, 0.08 * hs, hf + 0.02 * hs)
		egg(model, head, "EyeRing", Vector3.new(0.2, 0.14, 0.05) * hs, YELLOW, eyeCf)
		egg(model, head, "Eye", Vector3.new(0.13, 0.1, 0.06) * hs, EYE, eyeCf * CFrame.new(0, 0, -0.01 * hs), Enum.Material.Neon)
		for k = -1, 1 do
			box(model, head, "EyeMark", Vector3.new(0.12, 0.02, 0.03) * hs, YELLOW, eyeCf * CFrame.new(side * 0.13 * hs, k * 0.045 * hs, 0.01 * hs) * CFrame.Angles(0, 0, side * k * 0.4))
		end
	end
	-- The yellow sigil: a little cluster of rings on the brow.
	for _, p in ipairs({ { 0, 0.32 }, { 0.07, 0.4 }, { -0.06, 0.24 } }) do
		local ring = box(model, head, "Sigil", Vector3.new(0.03, 0.08, 0.08) * hs, YELLOW, CFrame.new(p[1] * hs, p[2] * hs, hf + 0.02 * hs) * CFrame.Angles(0, math.pi / 2, 0))
		ring.Shape = Enum.PartType.Cylinder
	end
	box(model, head, "SigilLine", Vector3.new(0.02, 0.3, 0.03) * hs, YELLOW, CFrame.new(0.02 * hs, 0.15 * hs, hf + 0.015 * hs) * CFrame.Angles(0, 0, 0.2))
	box(model, head, "Mouth", Vector3.new(0.34, 0.12, 0.04) * hs, DARK, CFrame.new(0, -0.3 * hs, hf + 0.04 * hs))
	box(model, head, "Teeth", Vector3.new(0.3, 0.08, 0.045) * hs, TEETH, CFrame.new(0, -0.3 * hs, hf + 0.035 * hs))
	for k = -3, 3 do
		box(model, head, "ToothGap", Vector3.new(0.008, 0.08, 0.05) * hs, DARK, CFrame.new(k * 0.042 * hs, -0.3 * hs, hf + 0.033 * hs))
	end

	-- Lean pale arms; green gauntlets with ragged cuffs; pale hands.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.35 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.62, 2.2, 0.62) * s
		local arm, weld = box(model, torso, a[1], asize, PALE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Gauntlet", Vector3.new(0.72, 1.1, 0.72) * s, GREEN, CFrame.new(0, -0.5 * s, 0))
		for k = 0, 3 do
			box(model, arm, "Cuff", Vector3.new(0.18, 0.22, 0.1) * s, GREEN_SHADE, CFrame.new(math.cos(k * 1.57) * 0.36 * s, 0.07 * s, math.sin(k * 1.57) * 0.36 * s) * CFrame.Angles(0, -k * 1.57, 0.3))
		end
		arrowSpike(model, arm, CFrame.new(side * 0.36 * s, -0.3 * s, 0) * CFrame.Angles(0, 0, side * -1.4), s * 0.8)
		local hand = box(model, arm, "Hand", Vector3.new(0.6, 0.55, 0.55) * s, PALE, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.12, 0.36, 0.12) * s, PALE, CFrame.new(f * 0.14 * s, -0.42 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Pale legs, green boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.45 * s, -2.25 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.7, 2.5, 0.7) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, PALE, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		egg(model, leg, "Knee", Vector3.new(0.5, 0.42, 0.22) * s, PALE_SHADE, CFrame.new(0, 0.05 * s, -0.36 * s))
		box(model, leg, "Boot", Vector3.new(0.78, 0.8, 0.86) * s, GREEN, CFrame.new(0, -1.0 * s, -0.04 * s))
		box(model, leg, "BootCuff", Vector3.new(0.82, 0.12, 0.9) * s, GREEN_SHADE, CFrame.new(0, -0.62 * s, -0.04 * s))
	end
	return model, rig
end

return CMoonStand
end

-- ======================================================================
-- MODULE: CMoonVFX
-- ======================================================================
__modules["CMoonVFX"] = function()
--[[
	TuskActVFX.CMoonVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.CMoonVFX)

	Client side of C-MOON and the GREEN BABY. Blocky.
	THE GREEN BABY (GreenBabyService on the server):
	  * if you're playing Pucci (Whitesnake), every Green Baby on the map
	    is highlighted GREEN through walls and its "hold E" prompt shows;
	    for everyone else it has no highlight and no prompt
	  * when one turns up, Pucci players are told: "A GREEN BABY HAS APPEARED"
	  * taking it plays THE CUTSCENE (for you; TuskConfig.Cutscenes.CMoon):
	      1. low by the baby as it crawls toward you
	      2. you lift it up; it stares
	      3. it melts into green light and sinks into your chest;
	         Whitesnake glows green and twists
	      4. wide and low: C-MOON rises behind you, gravity pulling the dust
	         up round you. "C-MOON"
	C-MOON (Act 37):
	  * C-Moon floats behind him with a green aura; he keeps Pucci's poise
	  * R: REMOTE CONTROL (bound only while you're C-Moon; R is otherwise
	    left alone for other characters). Your camera follows C-Moon and
	    your movement keys steer it, at any distance; a green thread links
	    you; "R: BRING IT BACK"
	  * C-MOON COMBO: green-and-white fists from wherever C-Moon is
	  * GRAVITY FLIP: a green column with arrows showing which way gravity
	    now points; people caught are tinted, "GRAVITY ↑" (and so on); if
	    it's you, your screen tilts and goes green. When it snaps back,
	    "CRASH!"
	  * SURFACE INVERSION: C-Moon's palm; they flash inside-out (red-pink),
	    bleed, and stagger
	  * CENTER OF GRAVITY: a green shockwave throwing everyone back
	  * NEW MOON (ultimate): a short close-up for him (C-Moon's face,
	    TuskConfig.Cutscenes.CMoonUlt); the sky goes dark green, everyone
	    near falls into the sky, then is slammed down
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local Net = __require("Net")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local CMoonStand = __require("CMoonStand")

local CMoonVFX = {}
local ACT, PUCCI = 37, 36
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, CMoonStand.build, { Aura = CMoonStand.Aura, AuraLight = CMoonStand.AuraLight, Offset = CMoonStand.Offset })

local GREEN = Color3.fromRGB(120, 210, 90)
local GREEN_LIGHT = Color3.fromRGB(200, 255, 170)
local PALE = Color3.fromRGB(226, 228, 238)
local INVERT = Color3.fromRGB(230, 90, 120)
local BABY = Color3.fromRGB(130, 170, 100)

local stanced = {}
local lastUltCut
local Request

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function isLocalTarget(target)
	return typeof(target) == "Instance" and Players:GetPlayerFromCharacter(target) == localPlayer
end

local function myAct()
	local c = localPlayer and localPlayer.Character
	return c and c:GetAttribute("TuskAct")
end

local function label(adornee, text, color, duration, size, offset)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 240, (size or 240) / 5)
	bb.StudsOffset = offset or Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	local base = bb.StudsOffset
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

local function banner(text, sub, color, time)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "GreenBabyBanner"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 30
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, 0.16)
	t.Size = UDim2.fromScale(0.7, 0.07)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.2
	t.Parent = gui
	local s = t:Clone()
	s.Position = UDim2.fromScale(0.5, 0.23)
	s.Size = UDim2.fromScale(0.6, 0.035)
	s.Text = sub or ""
	s.TextColor3 = PALE
	s.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time or 4, function(a)
		local f = a > 0.8 and (a - 0.8) / 0.2 or 0
		t.TextTransparency = f
		t.TextStrokeTransparency = 0.2 + 0.8 * f
		s.TextTransparency = f
		s.TextStrokeTransparency = 0.2 + 0.8 * f
	end, function()
		gui:Destroy()
	end)
end

local function remotePos(character)
	local p = character and character:GetAttribute("StandRemotePos")
	return typeof(p) == "Vector3" and p or nil
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.9) * size, Color = PALE, Transparency = 0.1 })
	local g = VFXLib.part({ Size = Vector3.new(0.86, 0.8, 0.5) * size, Color = GREEN, Transparency = 0.1 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		g.CFrame = cf * CFrame.new(0, 0, 0.6 * size)
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		g.Transparency = t
	end, function()
		f:Destroy()
		g:Destroy()
	end)
end

local function ring(at, radius, color, time, thick)
	local segs = {}
	for k = 1, 16 do
		segs[k] = VFXLib.part({ Size = Vector3.new(thick or 0.3, 0.3, 1), Color = color, Material = Enum.Material.Neon, Transparency = 0.2 })
	end
	VFXLib.animate(time, function(a)
		local r = radius * (0.2 + 0.8 * a)
		for k, p in ipairs(segs) do
			local a0, a1 = k / 16 * math.pi * 2, (k + 1) / 16 * math.pi * 2
			local p0 = at + Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = at + Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r)
			p.Size = Vector3.new(thick or 0.3, 0.3, (p1 - p0).Magnitude)
			p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			p.Transparency = 0.2 + 0.8 * a
		end
	end, function()
		for _, p in ipairs(segs) do
			p:Destroy()
		end
	end)
end

-- A small local green baby (for the cutscene: the real one is gone).
local function localBaby(cf)
	local model = Instance.new("Model")
	model.Name = "CutsceneGreenBaby"
	local function piece(name, size, offset, color, material, egg)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CFrame = cf * offset
		if egg then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		end
		p.Parent = model
		return p, offset
	end
	local parts = {}
	local function add(...)
		local p, off = piece(...)
		table.insert(parts, { Part = p, Offset = off })
	end
	add("Body", Vector3.new(1.1, 0.95, 1.5), CFrame.new(0, 0, 0.6), BABY, nil, true)
	add("Head", Vector3.new(1.35, 1.3, 1.35), CFrame.new(0, 0.55, -0.4), BABY, nil, true)
	for _, side in ipairs({ -1, 1 }) do
		add("Eye", Vector3.new(0.24, 0.24, 0.1), CFrame.new(side * 0.26, 0.55, -1.05), Color3.fromRGB(240, 90, 60), Enum.Material.Neon, true)
		add("Lash", Vector3.new(0.34, 0.06, 0.06), CFrame.new(side * 0.26, 0.72, -1.05) * CFrame.Angles(0, 0, side * -0.4), Color3.fromRGB(20, 20, 24))
		add("Ear", Vector3.new(0.12, 0.25, 0.55), CFrame.new(side * 0.7, 0.65, -0.35) * CFrame.Angles(0.5, side * 0.6, side * -0.6), BABY)
		add("Arm", Vector3.new(0.3, 0.8, 0.3), CFrame.new(side * 0.5, -0.3, 0.1), BABY)
	end
	add("Leaf", Vector3.new(0.18, 0.28, 0.06), CFrame.new(0, 0.95, -1.04) * CFrame.Angles(0, 0, math.pi / 4), Color3.fromRGB(64, 92, 50))
	model.Parent = VFXLib.Folder
	return {
		Model = model,
		Move = function(newCf, scale)
			for _, e in ipairs(parts) do
				e.Part.CFrame = newCf * CFrame.new(e.Offset.Position * (scale or 1)) * (e.Offset - e.Offset.Position)
				if not e.Size then
					e.Size = e.Part.Size
				end
				e.Part.Size = e.Size * (scale or 1)
			end
		end,
		Fade = function(t)
			for _, e in ipairs(parts) do
				e.Part.Transparency = t
			end
		end,
	}
end

---------------------------------------------------------------------------
-- THE GREEN BABY: highlight + prompt for Pucci only
---------------------------------------------------------------------------
local babyMarks = {} -- [model] = Highlight

local function stepBabies()
	local pucci = myAct() == PUCCI
	for _, model in ipairs(CollectionService:GetTagged("GreenBaby")) do
		if model.Parent then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					d.Enabled = pucci
				end
			end
			local hl = babyMarks[model]
			if pucci and not hl then
				hl = Instance.new("Highlight")
				hl.Name = "GreenBabyMark"
				hl.Adornee = model
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.FillColor = Color3.fromRGB(90, 230, 90)
				hl.OutlineColor = Color3.fromRGB(200, 255, 190)
				hl.FillTransparency = 0.45
				hl.OutlineTransparency = 0
				hl.Parent = VFXLib.Folder
				babyMarks[model] = hl
			elseif not pucci and hl then
				hl:Destroy()
				babyMarks[model] = nil
			end
		end
	end
	for model, hl in pairs(babyMarks) do
		if not model.Parent then
			hl:Destroy()
			babyMarks[model] = nil
		end
	end
end

---------------------------------------------------------------------------
-- THE CUTSCENE: Pucci takes in the green baby, Whitesnake becomes C-Moon
---------------------------------------------------------------------------
-- A huge green crescent moon in the sky (for everyone near the ultimate).
local function crescent(center, time)
	local at = center + Vector3.new(0, 160, 0) + Vector3.new(60, 0, -120)
	local camera = workspace.CurrentCamera
	local towards = camera and (camera.CFrame.Position - at).Unit or Vector3.new(0, 0, 1)
	local moon = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(60, 60, 60), CFrame = CFrame.new(at), Color = Color3.fromRGB(190, 255, 160), Material = Enum.Material.Neon, Transparency = 1 })
	moon.Shape = Enum.PartType.Ball
	local bite = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(56, 56, 56), CFrame = CFrame.new(at + towards * 18 + Vector3.new(14, 6, 0)), Color = Color3.fromRGB(20, 30, 40), Transparency = 1 })
	bite.Shape = Enum.PartType.Ball
	VFXLib.animate(time, function(a)
		local k = a < 0.2 and a / 0.2 or (a > 0.85 and (1 - a) / 0.15 or 1)
		moon.Transparency = 1 - 0.85 * k
		bite.Transparency = 1 - 1 * k
	end, function()
		moon:Destroy()
		bite:Destroy()
	end)
end

-- Billboarded DNA letters flying off like shed skin.
local function shedLetters(at, count, time)
	local letters = { "G", "A", "T", "C" }
	for k = 1, count do
		local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at + Vector3.new((math.random() - 0.5) * 3, math.random() * 5 - 1, (math.random() - 0.5) * 2)), Transparency = 1 })
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(46, 46)
		bb.AlwaysOnTop = false
		bb.Adornee = anchor
		local tl = Instance.new("TextLabel")
		tl.BackgroundTransparency = 1
		tl.Size = UDim2.fromScale(1, 1)
		tl.Font = Enum.Font.Arcade
		tl.TextScaled = true
		tl.Text = letters[(k % 4) + 1]
		tl.TextColor3 = k % 3 == 0 and GREEN_LIGHT or Color3.fromRGB(220, 214, 240)
		tl.TextStrokeTransparency = 0.3
		tl.Parent = bb
		bb.Parent = anchor
		local start = anchor.Position
		local vel = Vector3.new((math.random() - 0.5) * 14, 6 + math.random() * 8, (math.random() - 0.5) * 14)
		VFXLib.animate(time, function(a)
			anchor.CFrame = CFrame.new(start + vel * a + Vector3.new(0, -4 * a * a, 0))
			tl.TextTransparency = a
			tl.TextStrokeTransparency = 0.3 + 0.7 * a
		end, function()
			anchor:Destroy()
		end)
	end
end

-- Two strands of green beads winding round each other from `from` into `to`.
local function dnaHelix(from, to, time)
	local beads = {}
	for k = 1, 28 do
		local b = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.35, 0.35, 0.35), Color = k % 2 == 0 and GREEN or GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
		b.Shape = Enum.PartType.Ball
		beads[k] = b
	end
	local axis = (to - from)
	local len = axis.Magnitude
	local dir = len > 0.01 and axis / len or Vector3.new(0, 1, 0)
	local side = dir:Cross(Vector3.new(0, 1, 0))
	side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
	local up = side:Cross(dir)
	VFXLib.animate(time, function(a)
		for k, b in ipairs(beads) do
			local strand = k % 2
			local tpos = ((k / #beads) + a * 1.2) % 1
			local ang = tpos * math.pi * 6 + strand * math.pi + a * 10
			local radius = 0.6 * (1 - tpos * 0.6)
			local p = from + dir * (tpos * len) + (side * math.cos(ang) + up * math.sin(ang)) * radius
			b.CFrame = CFrame.new(p)
			b.Transparency = math.min(1, 0.1 + (a > 0.85 and (a - 0.85) / 0.15 or 0))
		end
	end, function()
		for _, b in ipairs(beads) do
			b:Destroy()
		end
	end)
end

local function babyCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.CMoon == false then
		return false
	end
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local total = data.Time or 10
	-- Six beats, as shares of the whole.
	local share = { 0.13, 0.13, 0.16, 0.17, 0.13, 0.28 }
	local T = {}
	for k, s in ipairs(share) do
		T[k] = total * s
	end
	local function at(k) -- when beat k starts
		local s = 0
		for i = 1, k - 1 do
			s = s + T[i]
		end
		return s
	end
	local rcf = root.CFrame
	local fwd = Vector3.new(rcf.LookVector.X, 0, rcf.LookVector.Z).Unit
	local right = Vector3.new(rcf.RightVector.X, 0, rcf.RightVector.Z).Unit
	local feet = root.Position - Vector3.new(0, 2.9, 0)
	local chest = root.Position + Vector3.new(0, 0.8, 0)
	local babyStart = feet + fwd * 7
	local holdAt = root.Position + fwd * 1.5 + Vector3.new(0, 0.6, 0)
	local stand = TuskStand.get(character)
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "CMoonCutscene"
	look.Parent = game:GetService("Lighting")
	local baby = localBaby(CFrame.lookAt(babyStart + Vector3.new(0, 0.6, 0), babyStart + Vector3.new(0, 0.6, 0) - fwd))
	local props = {}
	local function standVisible(on)
		if stand and stand.Model then
			for _, d in ipairs(stand.Model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = on and 0 or 1
				end
			end
		end
	end
	local function cleanup()
		baby.Model:Destroy()
		look:Destroy()
		for _, m in ipairs(props) do
			if m.Parent then
				m:Destroy()
			end
		end
		standVisible(true)
	end
	local standPos = (rcf * CFrame.new(1.6, 1.2, 2.6)).Position
	local ok = Cutscenes.play({
		-- 1. On the ground, the baby crawls toward us: red eyes, green motes.
		{ From = CFrame.lookAt(babyStart - fwd * 2.4 + right * 0.8 + Vector3.new(0, 0.3, 0), babyStart + Vector3.new(0, 0.9, 0)), To = CFrame.lookAt(babyStart - fwd * 4.2 + right * 0.5 + Vector3.new(0, 0.35, 0), babyStart - fwd * 2 + Vector3.new(0, 0.9, 0)), Time = T[1], FOV = { 48, 42 } },
		-- 2. Over his shoulder: he reaches down; it reaches up.
		{ From = CFrame.lookAt(root.Position - fwd * 3 + right * 1.6 + Vector3.new(0, 1.6, 0), feet + fwd * 2.6 + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(root.Position - fwd * 2.4 + right * 1.3 + Vector3.new(0, 1.4, 0), feet + fwd * 2.2 + Vector3.new(0, 1.2, 0)), Time = T[2], FOV = { 50, 44 } },
		-- 3. Close: it melts into green DNA that winds into his chest; his head tips back.
		{ From = CFrame.lookAt(chest + fwd * 3.4 - right * 1.2 + Vector3.new(0, 0.2, 0), chest + Vector3.new(0, 0.4, 0)), To = CFrame.lookAt(chest + fwd * 2.4 - right * 0.8 + Vector3.new(0, 0.5, 0), chest + Vector3.new(0, 0.8, 0)), Time = T[3], FOV = { 46, 38 } },
		-- 4. Whitesnake behind him cracks; its skin of letters peels away.
		{ From = CFrame.lookAt(standPos + fwd * 6 - right * 2 + Vector3.new(0, 0.5, 0), standPos), To = CFrame.lookAt(standPos + fwd * 4.5 - right * 1.4 + Vector3.new(0, 0.8, 0), standPos + Vector3.new(0, 0.6, 0)), Time = T[4], FOV = { 52, 44 } },
		-- 5. A flash: the husk falls apart; C-MOON underneath, turning.
		{ From = CFrame.lookAt(standPos + fwd * 5 + right * 2.2 + Vector3.new(0, 1, 0), standPos + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(standPos + fwd * 4 + right * 1.8 + Vector3.new(0, 1.4, 0), standPos + Vector3.new(0, 1.2, 0)), Time = T[5], FOV = { 46, 40 } },
		-- 6. Wide and low: gravity turns over; rocks fall into the sky; the green moon.
		{ From = CFrame.lookAt(root.Position + fwd * 12 - right * 4 - Vector3.new(0, 2.2, 0), root.Position + Vector3.new(0, 4, 0)), To = CFrame.lookAt(root.Position + fwd * 16 - right * 6 - Vector3.new(0, 2.6, 0), root.Position + Vector3.new(0, 9, 0)), Time = T[6], FOV = { 58, 70 }, Title = "C-MOON", Subtitle = "THE NEW MOON RISES", Color = GREEN },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	-- 1: the sky dims; it crawls; green motes drift up off it.
	VFXLib.animate(T[1] + T[2], function(a)
		look.Brightness = -0.1 * math.min(1, a * 2)
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 230, 200), math.min(1, a * 2))
	end)
	VFXLib.animate(T[1] + T[2] * 0.6, function(a)
		local p = babyStart:Lerp(feet + fwd * 2.4, math.min(1, a * 1.15))
		local bob = math.abs(math.sin(a * 22)) * 0.08
		baby.Move(CFrame.lookAt(p + Vector3.new(0, 0.6 + bob, 0), p + Vector3.new(0, 0.6 + bob, 0) - fwd), 1)
	end)
	for k = 1, 8 do
		task.delay(k * 0.25, function()
			VFXLib.burst(feet + fwd * (6 - k * 0.5) + Vector3.new(0, 1, 0), { Count = 3, Color = GREEN_LIGHT, Speed = 2, Lifetime = 0.8, Acceleration = Vector3.new(0, 3, 0) })
		end)
	end
	-- 2: he reaches down; it's lifted to his chest.
	task.delay(at(2), function()
		TuskAnimation.play(character, "PUReach")
		task.delay(T[2] * 0.5, function()
			VFXLib.animate(T[2] * 0.5, function(a)
				local p = (feet + fwd * 2.4 + Vector3.new(0, 0.6, 0)):Lerp(holdAt, a)
				baby.Move(CFrame.lookAt(p, p + fwd), 1 - a * 0.25)
			end)
		end)
	end)
	-- 3: it melts into DNA strands that wind into him.
	task.delay(at(3), function()
		TuskAnimation.play(character, "PUPray")
		dnaHelix(holdAt, chest, T[3] + 0.3)
		VFXLib.animate(T[3], function(a)
			baby.Move(CFrame.lookAt(holdAt, holdAt + fwd) * CFrame.Angles(0, a * 4, 0), 0.75 * (1 - a * 0.9))
			baby.Fade(a)
			look.TintColor = Color3.fromRGB(200, 230, 200):Lerp(Color3.fromRGB(170, 255, 150), a)
			look.Saturation = 0.25 * a
		end)
		CameraFX.shake(0.25, T[3])
	end)
	-- 4: Whitesnake cracks and sheds its skin of letters.
	task.delay(at(4), function()
		TuskAnimation.play(character, "PUExtract")
		if stand and stand.Model then
			local hl = Instance.new("Highlight")
			hl.FillColor = GREEN
			hl.OutlineColor = GREEN_LIGHT
			hl.FillTransparency = 0.6
			hl.Adornee = stand.Model
			hl.Parent = VFXLib.Folder
			table.insert(props, hl)
			VFXLib.animate(T[4], function(a)
				hl.FillTransparency = 0.6 - 0.5 * a + math.sin(a * 40) * 0.08
			end)
		end
		for k = 1, 14 do
			task.delay(k * T[4] / 14, function()
				local p = standPos + Vector3.new((math.random() - 0.5) * 2.4, (math.random() - 0.3) * 4, (math.random() - 0.5) * 1.5)
				local crack = VFXLib.part({ Size = Vector3.new(0.08, 0.6 + math.random() * 1.2, 0.08), CFrame = CFrame.new(p) * CFrame.Angles(0, math.random() * 3, math.random() * 3), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 0 })
				table.insert(props, crack)
				shedLetters(p, 2, 1.4)
			end)
		end
		CameraFX.shake(0.5, T[4])
	end)
	-- 5: a flash: the husk falls apart; C-Moon underneath, turning.
	task.delay(at(5), function()
		CameraFX.impactFrame(GREEN_LIGHT)
		shedLetters(standPos, 24, 1.6)
		standVisible(false)
		for k = 1, 16 do
			local shard = VFXLib.part({ Size = Vector3.new(0.6, 0.8, 0.3) * (0.6 + math.random()), CFrame = CFrame.new(standPos + Vector3.new((math.random() - 0.5) * 3, (math.random() - 0.3) * 4, (math.random() - 0.5) * 2)), Color = Color3.fromRGB(178, 174, 202), Transparency = 0 })
			local vel = (shard.Position - standPos).Unit * (8 + math.random() * 8) + Vector3.new(0, 4, 0)
			local start = shard.Position
			VFXLib.animate(1.2, function(a)
				shard.CFrame = CFrame.new(start + vel * a + Vector3.new(0, -14 * a * a, 0)) * CFrame.Angles(a * 6, a * 4, 0)
				shard.Transparency = a > 0.7 and (a - 0.7) / 0.3 or 0
			end, function()
				shard:Destroy()
			end)
		end
		local okModel, cm = pcall(TuskStandModels.build, ACT, 1)
		if okModel and cm then
			cm.Parent = VFXLib.Folder
			table.insert(props, cm)
			local base = rcf * CFrame.new(1.6, 1.2, 2.6)
			VFXLib.animate(T[5] + T[6], function(a)
				if not cm.PrimaryPart then
					return
				end
				local k = math.min(1, a * (T[5] + T[6]) / T[5])
				local rise = k * 1.2
				cm:PivotTo(base * CFrame.new(0, rise, 0) * CFrame.Angles(0, (1 - k) * math.pi * 2, 0))
			end)
		end
		ring(feet + Vector3.new(0, 0.2, 0), 10, GREEN, 0.6, 0.5)
	end)
	-- 6: gravity turns over round him: rocks and dust fall UP; the moon.
	task.delay(at(6), function()
		crescent(root.Position, T[6] + 1)
		look.TintColor = Color3.fromRGB(215, 255, 205)
		look.Brightness = 0
		for k = 1, 40 do
			local p = feet + Vector3.new((math.random() - 0.5) * 30, 0.3, (math.random() - 0.5) * 30)
			local rock = VFXLib.part({ Size = Vector3.new(1, 1, 1) * (0.25 + math.random() * 0.8), CFrame = CFrame.new(p), Color = Color3.fromRGB(196, 176, 136), Transparency = 0 })
			local delay = math.random() * T[6] * 0.5
			local speed = 3 + math.random() * 5
			task.delay(delay, function()
				VFXLib.animate(T[6] - delay + 0.4, function(a)
					rock.CFrame = CFrame.new(p + Vector3.new(0, a * a * speed * 8, 0)) * CFrame.Angles(a * 3, a * 2, 0)
					rock.Transparency = a > 0.8 and (a - 0.8) / 0.2 or 0
				end, function()
					rock:Destroy()
				end)
			end)
		end
		for k = 0, 2 do
			task.delay(k * 0.5, function()
				ring(feet + Vector3.new(0, 0.2, 0), 14 + k * 6, k % 2 == 0 and GREEN or GREEN_LIGHT, 0.9, 0.5)
			end)
		end
		CameraFX.shake(0.35, T[6] * 0.6)
	end)
	return true
end
CMoonVFX.babyCutscene = babyCutscene

local function onWorld(kind, data)
	if kind ~= "GreenBaby" or typeof(data) ~= "table" then
		return
	end
	if data.Phase == "Spawned" then
		if myAct() == PUCCI then
			banner("A GREEN BABY HAS APPEARED", "It's highlighted green: only you can see it. Find it and take it in.", GREEN, 5)
		end
	elseif data.Phase == "Taken" then
		local character = data.Character
		if isMe(character) then
			if not babyCutscene(data) then
				banner("C-MOON", "Whitesnake takes in the green baby", GREEN, 3)
			end
		elseif typeof(data.Position) == "Vector3" then
			local r = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - data.Position).Magnitude < 150 then
				ring(data.Position + Vector3.new(0, 0.3, 0), 12, GREEN, 1.2)
				VFXLib.burst(data.Position + Vector3.new(0, 1.5, 0), { Count = 20, Color = GREEN_LIGHT, Speed = 10, Lifetime = 0.8 })
			end
		end
	elseif data.Phase == "Awakened" and not isMe(data.Character) and myAct() then
		banner(string.upper(tostring(data.Name or "SOMEONE")) .. "'S STAND BECAME C-MOON", "Gravity has a new centre", GREEN, 3.5)
	end
end

---------------------------------------------------------------------------
-- R: REMOTE CONTROL (camera + steering, while you're C-Moon)
---------------------------------------------------------------------------
local controls
local function moveVector()
	if controls == nil then
		local ok, result = pcall(function()
			local module = localPlayer:WaitForChild("PlayerScripts"):FindFirstChild("PlayerModule")
			return module and require(module):GetControls()
		end)
		controls = ok and result or false
	end
	if controls then
		local ok, v = pcall(function()
			return controls:GetMoveVector()
		end)
		if ok and typeof(v) == "Vector3" then
			return v
		end
	end
	local character = localPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	return hum and hum.MoveDirection or Vector3.new()
end

local rBound = false
local function onSpecial(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Special")
	end
	return Enum.ContextActionResult.Sink
end

local function stepBinding()
	local want = myAct() == ACT
	if want and not rBound then
		rBound = true
		ContextActionService:BindActionAtPriority("CMoonSpecial", onSpecial, true, 3000, Enum.KeyCode.R, Enum.KeyCode.ButtonL3)
		ContextActionService:SetTitle("CMoonSpecial", "C-MOON")
		ContextActionService:SetPosition("CMoonSpecial", UDim2.new(1, -170, 1, -230))
	elseif not want and rBound then
		rBound = false
		ContextActionService:UnbindAction("CMoonSpecial")
	end
end

local pilot
local function buildHud()
	local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "CMoonPilot"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 0.35
	t.BackgroundColor3 = Color3.fromRGB(20, 40, 20)
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.new(0.5, 0, 0, 70)
	t.Size = UDim2.fromOffset(320, 50)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.TextColor3 = GREEN_LIGHT
	t.Text = "STEERING C-MOON  ·  R: BRING IT BACK"
	t.Parent = gui
	gui.Parent = pg
	return { Gui = gui, Text = t }
end

local function startPilot(character)
	local camera = workspace.CurrentCamera
	local anchor = Instance.new("Part")
	anchor.Name = "CMoonCamera"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	local root = character:FindFirstChild("HumanoidRootPart")
	anchor.CFrame = CFrame.new(remotePos(character) or (root and root.Position) or Vector3.new())
	anchor.Parent = workspace
	pilot = { Character = character, Anchor = anchor, OldSubject = camera and camera.CameraSubject, NextSend = 0, LastMove = Vector3.new(), Hud = buildHud() }
	if camera then
		camera.CameraSubject = anchor
	end
end

local function stopPilot()
	if not pilot then
		return
	end
	local camera = workspace.CurrentCamera
	local hum = pilot.Character and pilot.Character:FindFirstChildOfClass("Humanoid")
	if camera then
		camera.CameraSubject = hum or pilot.OldSubject
	end
	pilot.Anchor:Destroy()
	if pilot.Hud then
		pilot.Hud.Gui:Destroy()
	end
	pilot = nil
end

local function stepPilot(dt)
	local character = localPlayer and localPlayer.Character
	local steering = character and character:GetAttribute("CMoonPiloting") == true and remotePos(character) ~= nil
	if steering and not pilot then
		startPilot(character)
	elseif not steering and pilot then
		stopPilot()
	end
	if not pilot then
		return
	end
	local target = remotePos(character)
	if target then
		pilot.Anchor.CFrame = CFrame.new(pilot.Anchor.Position:Lerp(target, math.clamp(dt * 12, 0, 1)))
	end
	local camera = workspace.CurrentCamera
	local mv = moveVector()
	local move = Vector3.new()
	if camera and mv.Magnitude > 0.05 then
		if controls then
			local lk, rt = camera.CFrame.LookVector, camera.CFrame.RightVector
			local f = Vector3.new(lk.X, 0, lk.Z)
			local r = Vector3.new(rt.X, 0, rt.Z)
			f = f.Magnitude > 0 and f.Unit or Vector3.new(0, 0, -1)
			r = r.Magnitude > 0 and r.Unit or Vector3.new(1, 0, 0)
			move = r * mv.X + f * -mv.Z
		else
			move = Vector3.new(mv.X, 0, mv.Z)
		end
		if move.Magnitude > 1 then
			move = move.Unit
		end
	end
	local t = os.clock()
	if t >= pilot.NextSend and ((move - pilot.LastMove).Magnitude > 0.05 or t >= pilot.NextSend + 0.3) then
		pilot.NextSend = t + 0.08
		pilot.LastMove = move
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Steer", move)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if pilot.Hud and root and target then
		pilot.Hud.Text.Text = string.format("STEERING C-MOON  ·  %dm AWAY  ·  R: BRING IT BACK", math.floor((target - root.Position).Magnitude + 0.5))
	end
end

-- Everyone: a faint green thread from a steering Pucci to C-Moon.
local tethers = {}
local function stepTethers()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local pos = character:GetAttribute("CMoonPiloting") and remotePos(character)
			local root = character:FindFirstChild("HumanoidRootPart")
			if pos and root then
				local line = tethers[character]
				if not line then
					line = VFXLib.part({ Size = Vector3.new(0.06, 0.06, 1), Color = GREEN, Material = Enum.Material.Neon, Transparency = 0.7 })
					tethers[character] = line
				end
				local from = root.Position + Vector3.new(0, 1.5, 0)
				line.Size = Vector3.new(0.06, 0.06, math.max((pos - from).Magnitude, 0.1))
				line.CFrame = CFrame.lookAt((from + pos) / 2, pos)
			elseif tethers[character] then
				tethers[character]:Destroy()
				tethers[character] = nil
			end
		end
	end
	for character, line in pairs(tethers) do
		if not character.Parent then
			line:Destroy()
			tethers[character] = nil
		end
	end
end

---------------------------------------------------------------------------
-- The ultimate's close-up (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.CMoonUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local function head()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.6, 2.8)).Position
	end
	local fwd = root.CFrame.LookVector
	local T = { time * 0.3, time * 0.3, time * 0.4 }
	local ok = Cutscenes.play({
		-- 1. C-Moon's face, close: the grin, the red eyes.
		{ From = function()
			local h = head()
			return root.Parent and CFrame.lookAt(h + fwd * 3.2 - Vector3.new(0, 0.6, 0), h) or nil
		end, To = function()
			local h = head()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 - Vector3.new(0, 0.4, 0), h) or nil
		end, Time = T[1], FOV = { 46, 36 } },
		-- 2. Looking up from the ground: a green crescent moon fills the sky.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position - Vector3.new(0, 2, 0), root.Position + Vector3.new(60, 160, -120)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - Vector3.new(0, 2.4, 0), root.Position + Vector3.new(60, 150, -120)) or nil
		end, Time = T[2], FOV = { 70, 60 } },
		-- 3. Wide and low: C-Moon behind him, gravity about to turn over.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 14 - Vector3.new(0, 2, 0) + root.CFrame.RightVector * 4, root.Position + Vector3.new(0, 4, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 18 - Vector3.new(0, 2.5, 0) + root.CFrame.RightVector * 6, root.Position + Vector3.new(0, 7, 0)) or nil
		end, Time = T[3], FOV = { 60, 72 }, Title = "NEW MOON", Subtitle = "C-MOON · GRAVITY TURNS OVER", Color = GREEN },
	}, { Priority = 2, Skippable = true })
	if ok then
		crescent(root.Position, time + 2.5)
		task.delay(T[1] + T[2], function()
			ring(root.Position - Vector3.new(0, 2.6, 0), 30, GREEN, T[3], 0.6)
			CameraFX.shake(0.4, T[3])
		end)
	end
	return ok
end

local GRAVITY_TEXT = { UP = "GRAVITY ↑", DOWN = "GRAVITY ↓", LEFT = "GRAVITY ←", RIGHT = "GRAVITY →", SIDEWAYS = "GRAVITY →" }

local function gravityView(dir, time)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "CMoonGravityView"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.1 and a / 0.1 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 255, 190), k)
		cc.Contrast = 0.15 * k
	end, function()
		cc:Destroy()
	end)
end

---------------------------------------------------------------------------
-- GRAVITY FLIP: the direction menu, and YOUR gravity
---------------------------------------------------------------------------
-- Press 1 as C-Moon: a menu (UP / DOWN / LEFT / RIGHT: click it, or W A S
-- D / the arrow keys). Your pick goes to the server (the zone flips everyone
-- in it that way) and flips YOUR gravity too: you fall that way and can walk
-- on the wall (or ceiling) you land on, with your screen turned to match,
-- whether you're steering C-Moon or not. DOWN puts your gravity back.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local menu -- { Gui, Aim, Opened }
local myGravity -- { Dir, Up, Until, Parts..., Roll }
local MENU_KEYS = {
	[Enum.KeyCode.W] = "UP", [Enum.KeyCode.Up] = "UP",
	[Enum.KeyCode.S] = "DOWN", [Enum.KeyCode.Down] = "DOWN",
	[Enum.KeyCode.A] = "LEFT", [Enum.KeyCode.Left] = "LEFT",
	[Enum.KeyCode.D] = "RIGHT", [Enum.KeyCode.Right] = "RIGHT",
}

-- The way gravity will point for a pick, from where your camera faces now.
local function directionFor(kind)
	if kind == "UP" then
		return Vector3.new(0, 1, 0)
	elseif kind == "DOWN" then
		return Vector3.new(0, -1, 0)
	end
	local camera = workspace.CurrentCamera
	local right = camera and camera.CFrame.RightVector or Vector3.new(1, 0, 0)
	right = Vector3.new(right.X, 0, right.Z)
	right = right.Magnitude > 0.01 and right.Unit or Vector3.new(1, 0, 0)
	return kind == "LEFT" and -right or right
end
CMoonVFX.directionFor = directionFor

local function closeMenu()
	if not menu then
		return
	end
	ContextActionService:UnbindAction("CMoonGravityMenu")
	if menu.Gui then
		menu.Gui:Destroy()
	end
	menu = nil
end

local function pick(kind)
	if not menu then
		return
	end
	local aimFn = menu.Aim
	closeMenu()
	Request = Request or Net.get("TuskRequest")
	local aimVec = type(aimFn) == "function" and aimFn() or nil
	Request:FireServer("Ability", 1, "Press", { Aim = aimVec, Gravity = directionFor(kind), Kind = kind })
end
CMoonVFX.pick = pick

local function openMenu(aimFn)
	closeMenu()
	menu = { Aim = aimFn, Opened = os.clock() }
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then
		local gui = Instance.new("ScreenGui")
		gui.Name = "CMoonGravityMenu"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 20
		gui.ResetOnSpawn = false
		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0.5, 0.5)
		title.Position = UDim2.new(0.5, 0, 0.5, -150)
		title.Size = UDim2.fromOffset(420, 40)
		title.Font = Enum.Font.Bangers
		title.TextScaled = true
		title.TextColor3 = GREEN_LIGHT
		title.TextStrokeTransparency = 0.2
		title.Text = "GRAVITY FLIP: WHICH WAY?"
		title.Parent = gui
		local hint = title:Clone()
		hint.Position = UDim2.new(0.5, 0, 0.5, 150)
		hint.Size = UDim2.fromOffset(420, 24)
		hint.TextColor3 = PALE
		hint.Text = "CLICK, OR W / A / S / D  ·  1 TO CANCEL"
		hint.Parent = gui
		for _, b in ipairs({ { "UP", 0, -90, "↑  UP" }, { "DOWN", 0, 90, "↓  DOWN" }, { "LEFT", -140, 0, "←  LEFT" }, { "RIGHT", 140, 0, "RIGHT  →" } }) do
			local button = Instance.new("TextButton")
			button.Name = b[1]
			button.AnchorPoint = Vector2.new(0.5, 0.5)
			button.Position = UDim2.new(0.5, b[2], 0.5, b[3])
			button.Size = UDim2.fromOffset(130, 56)
			button.BackgroundColor3 = Color3.fromRGB(30, 60, 30)
			button.BackgroundTransparency = 0.15
			button.BorderSizePixel = 0
			button.Font = Enum.Font.Bangers
			button.TextScaled = true
			button.TextColor3 = GREEN_LIGHT
			button.Text = b[4]
			local stroke = Instance.new("UIStroke")
			stroke.Color = GREEN
			stroke.Thickness = 2
			stroke.Parent = button
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = button
			button.Parent = gui
			if button.Activated then
				button.Activated:Connect(function()
					pick(b[1])
				end)
			end
		end
		gui.Parent = pg
		menu.Gui = gui
	end
	ContextActionService:BindActionAtPriority("CMoonGravityMenu", function(_, inputState, input)
		if inputState == Enum.UserInputState.Begin and input then
			local kind = MENU_KEYS[input.KeyCode]
			if kind then
				pick(kind)
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 4000, Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right)
end
CMoonVFX.openMenu = openMenu
CMoonVFX.closeMenu = closeMenu
CMoonVFX.menuOpen = function()
	return menu ~= nil
end

-- TuskController hands us ability keys first: as C-Moon, 1 opens / closes the menu.
function CMoonVFX.ability(slot, began, aimFn)
	if slot ~= 1 or myAct() ~= ACT then
		return false
	end
	if began then
		if menu then
			closeMenu()
		else
			openMenu(aimFn)
		end
	end
	return true
end

-- The rotation that turns world-up into `up`.
local function rotationTo(up, fallbackAxis)
	local worldUp = Vector3.new(0, 1, 0)
	local d = math.clamp(worldUp:Dot(up), -1, 1)
	if d > 0.9999 then
		return CFrame.new()
	end
	local axis = worldUp:Cross(up)
	if axis.Magnitude < 1e-4 then
		axis = fallbackAxis or Vector3.new(0, 0, 1)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(d))
end

-- `switching`: another gravity takes over straight away (keep the screen
-- turned and stay on the surface; don't stand back upright).
local function stopMyGravity(switching)
	local g = myGravity
	if not g then
		return
	end
	myGravity = nil
	for _, inst in ipairs(g.Parts) do
		inst:Destroy()
	end
	if g.Jump then
		g.Jump:Disconnect()
	end
	if switching then
		return
	end
	pcall(function()
		RunService:UnbindFromRenderStep("CMoonGravityCamBefore")
		RunService:UnbindFromRenderStep("CMoonGravityCamAfter")
	end)
	local camera = workspace.CurrentCamera
	if camera and g.Base then
		camera.CFrame = g.Base
	end
	local character = g.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.PlatformStand = false
	end
	if root and root.Parent then
		-- Back upright, facing the same way.
		local look = root.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		flatLook = flatLook.Magnitude > 0.05 and flatLook.Unit or Vector3.new(0, 0, -1)
		root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 1, 0), root.Position + Vector3.new(0, 1, 0) + flatLook)
	end
end
CMoonVFX.stopMyGravity = stopMyGravity

-- opts.Surface: WALL WALKING (you walked onto a wall): it lasts until you
-- jump off, walk off the edge, or stop being C-Moon.
local function startMyGravity(dir, opts)
	opts = opts or {}
	local prev = myGravity
	local character = localPlayer and localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not hum or dir.Y < -0.9 then
		stopMyGravity()
		return
	end
	stopMyGravity(prev ~= nil)
	local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity or {}
	local time = cfg.SelfTime or 10
	if opts.Surface then
		time = math.huge
	else
		-- Is there anything to stand on that way? If not, only a short float.
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, VFXLib.Folder }
		local surface = workspace:Raycast(root.Position, dir * (cfg.SurfaceRange or 150), params)
		if not surface then
			time = cfg.SelfNoSurfaceTime or 2.5
			banner("NOTHING TO STAND ON THAT WAY", "Your gravity only flips for a moment", PALE, 2)
		end
	end
	local up = -dir
	local att = Instance.new("Attachment")
	att.Name = "CMoonMyGravity"
	att.Parent = root
	local mass = root.AssemblyMass or 10
	local gravity = workspace.Gravity or 196.2
	local vf = Instance.new("VectorForce")
	vf.Attachment0 = att
	vf.RelativeTo = Enum.ActuatorRelativeTo.World
	vf.ApplyAtCenterOfMass = true
	vf.Force = Vector3.new(0, mass * gravity, 0) + dir * mass * gravity -- cancel the world's pull, pull this way instead
	vf.Parent = att
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = math.huge
	ao.Responsiveness = 40
	ao.Parent = att
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.MaxForce = mass * 600
	lv.Parent = att
	hum.PlatformStand = true
	local camera = workspace.CurrentCamera
	local look = camera and camera.CFrame.LookVector or root.CFrame.LookVector
	myGravity = { Dir = dir, Up = up, Until = os.clock() + time, Started = os.clock(), Parts = { att }, Character = character, Root = root, Hum = hum, VF = vf, AO = ao, LV = lv, Facing = prev and prev.LastFacing or look, From = root.Position,
		Surface = opts.Surface, FromRot = prev and prev.Rot or CFrame.new(), Base = prev and prev.Base, LastFacing = prev and prev.LastFacing }
	-- Jump: away from the surface you're on.
	-- Stepping onto a wall: stand off it at your normal height (not inside it).
	if opts.Hit and opts.Hit.Position then
		local standOff = ((hum.HipHeight or 0) > 0 and hum.HipHeight or 2) + root.Size.Y / 2
		root.CFrame = CFrame.new(opts.Hit.Position + up * standOff) * (root.CFrame - root.CFrame.Position)
		root.AssemblyLinearVelocity = Vector3.new()
	end
	myGravity.StandOff = ((hum.HipHeight or 0) > 0 and hum.HipHeight or 2) + root.Size.Y / 2
	myGravity.Mass, myGravity.Gravity = mass, gravity
	myGravity.Jump = UserInputService.JumpRequest:Connect(function()
		local g = myGravity
		if g and g.Root.Parent then
			local v = g.Root.AssemblyLinearVelocity
			if v:Dot(g.Dir) < 5 then
				g.Root.AssemblyLinearVelocity = v + g.Up * 45
				g.JumpedAt = os.clock()
			end
		end
	end)
	-- The screen turns so your new "up" is up (and back after the camera
	-- script has had its turn, so mouse-look keeps working).
	if prev then
		return -- (the screen-turning hooks are still running; they blend to the new "up")
	end
	pcall(function()
		RunService:BindToRenderStep("CMoonGravityCamBefore", Enum.RenderPriority.Camera.Value - 1, function()
			local g = myGravity
			if g and g.Base and camera then
				camera.CFrame = g.Base
			end
		end)
		RunService:BindToRenderStep("CMoonGravityCamAfter", Enum.RenderPriority.Camera.Value + 1, function()
			local g = myGravity
			if not g or not camera then
				return
			end
			g.Base = camera.CFrame
			local blend = math.clamp((os.clock() - g.Started) / 0.4, 0, 1)
			local full = rotationTo(g.Up, camera.CFrame.LookVector)
			local rot = (g.FromRot or CFrame.new()):Lerp(full, blend)
			if g.Until < math.huge and os.clock() > g.Until - 0.4 then
				rot = CFrame.new():Lerp(full, math.clamp((g.Until - os.clock()) / 0.4, 0, 1))
			end
			g.Rot = rot
			local pivot = pilot and pilot.Anchor.Position or (g.Root.Parent and g.Root.Position) or camera.Focus.Position
			local turned = CFrame.new(pivot) * rot * CFrame.new(-pivot) * camera.CFrame
			-- Keep the turned camera out of walls (the camera script's own
			-- wall check only knows about the un-turned camera).
			local back = turned.Position - pivot
			if back.Magnitude > 0.5 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { g.Character, VFXLib.Folder }
				local hit = workspace:Raycast(pivot, back, params)
				if hit then
					local keep = math.max(0.5, (hit.Distance or (hit.Position - pivot).Magnitude) - 0.8)
					turned = turned - back + back.Unit * keep
				end
			end
			camera.CFrame = turned
		end)
	end)
end
CMoonVFX.startMyGravity = startMyGravity

-- INSIDE OUT: whoever Surface Inversion hits sees their world upside down
-- for a while (CMoonInvertedUntil on their character; any character).
local insideOut -- { Until, Started }
local function stepInsideOut()
	local character = localPlayer and localPlayer.Character
	local untilT = character and character:GetAttribute("CMoonInvertedUntil")
	local now = workspace:GetServerTimeNow()
	local active = typeof(untilT) == "number" and untilT > now and not myGravity
	if active and not insideOut then
		insideOut = { Started = os.clock() }
		banner("INSIDE OUT!", "C-Moon turned you inside out: your world is upside down", INVERT, 1.6)
		pcall(function()
			RunService:BindToRenderStep("CMoonInsideOutBefore", Enum.RenderPriority.Camera.Value - 1, function()
				local camera = workspace.CurrentCamera
				if insideOut and insideOut.Base and camera then
					camera.CFrame = insideOut.Base
				end
			end)
			RunService:BindToRenderStep("CMoonInsideOutAfter", Enum.RenderPriority.Camera.Value + 1, function()
				local camera = workspace.CurrentCamera
				if not insideOut or not camera then
					return
				end
				insideOut.Base = camera.CFrame
				local u = character:GetAttribute("CMoonInvertedUntil") or 0
				local left = u - workspace:GetServerTimeNow()
				local blend = math.min(math.clamp((os.clock() - insideOut.Started) / 0.35, 0, 1), math.clamp(left / 0.35, 0, 1))
				camera.CFrame = camera.CFrame * CFrame.Angles(0, 0, math.pi * blend)
			end)
		end)
	elseif not active and insideOut then
		local camera = workspace.CurrentCamera
		if camera and insideOut.Base then
			camera.CFrame = insideOut.Base
		end
		insideOut = nil
		pcall(function()
			RunService:UnbindFromRenderStep("CMoonInsideOutBefore")
			RunService:UnbindFromRenderStep("CMoonInsideOutAfter")
		end)
	end
end
CMoonVFX.stepInsideOut = stepInsideOut

-- WALL WALKING (C-Moon's passive, on unless you turn it off with Z): walk
-- into a wall (or, on a wall, into the next wall or a ceiling) and your
-- gravity turns to it: you walk up it with the screen turned to match.
-- Jump off, or walk off its edge, and gravity's back to normal. Works
-- whether you're steering C-Moon or not (your body stays where it is while
-- you steer; walk on walls once you're back in control of it).
local wallWalkOn = true
local zBound = false
local function onToggleWallWalk(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		wallWalkOn = not wallWalkOn
		banner(wallWalkOn and "WALL WALKING ON" or "WALL WALKING OFF", wallWalkOn and "Walk into a wall to walk up it (Z to turn off)" or "Z to turn it back on", wallWalkOn and GREEN_LIGHT or PALE, 2)
		if not wallWalkOn and myGravity and myGravity.Surface then
			stopMyGravity()
		end
	end
	return Enum.ContextActionResult.Sink
end
CMoonVFX.toggleWallWalk = function()
	onToggleWallWalk(nil, Enum.UserInputState.Begin)
end
CMoonVFX.wallWalkOn = function()
	return wallWalkOn
end

local surfaceParams
local function stepWallWalk(dt)
	local want = myAct() == ACT
	if want ~= zBound then
		zBound = want
		if want then
			ContextActionService:BindActionAtPriority("CMoonWallWalk", onToggleWallWalk, false, 3000, Enum.KeyCode.Z, Enum.KeyCode.DPadRight)
		else
			ContextActionService:UnbindAction("CMoonWallWalk")
		end
	end
	if not want or not wallWalkOn or pilot then
		return
	end
	local character = localPlayer and localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then
		return
	end
	surfaceParams = surfaceParams or RaycastParams.new()
	surfaceParams.FilterType = Enum.RaycastFilterType.Exclude
	surfaceParams.FilterDescendantsInstances = { character, VFXLib.Folder }
	local g = myGravity
	local up = g and g.Up or Vector3.new(0, 1, 0)
	-- Which way you're walking (along the surface you're on).
	local moving
	if g then
		local mv = moveVector()
		moving = mv.Magnitude > 0.05 and g.LastFacing or nil
	else
		local md = hum.MoveDirection or Vector3.new()
		moving = md.Magnitude > 0.1 and md.Unit or nil
	end
	if moving then
		local hit = workspace:Raycast(root.Position, moving * 2.6, surfaceParams)
		local n = hit and hit.Normal
		local solid = hit and (not hit.Instance:IsA("BasePart") or hit.Instance.CanCollide)
		if n and solid then
			local steepEnough
			if g then
				steepEnough = n:Dot(up) < 0.5
			else
				steepEnough = math.abs(n.Y) < 0.35 -- a wall, not a slope
			end
			if steepEnough then
				if n.Y > 0.9 then
					stopMyGravity() -- walked onto level ground: normal gravity
				else
					startMyGravity(-n, { Surface = true, Hit = hit })
				end
				return
			end
		end
	end
	if g and g.Surface then
		-- Jumped off, or walked off the edge: back to normal gravity.
		if g.JumpedAt and os.clock() - g.JumpedAt > 0.35 then
			stopMyGravity()
			return
		end
		local below = workspace:Raycast(root.Position, g.Dir * 4.5, surfaceParams)
		if below then
			g.AirTime = 0
		else
			g.AirTime = (g.AirTime or 0) + (dt or 1 / 60)
			if g.AirTime > 0.5 then
				stopMyGravity()
			end
		end
	end
end

-- Every frame while your gravity is flipped: face along the surface, walk
-- along it (camera-relative), cap the fall.
local function stepMyGravity()
	local g = myGravity
	if not g then
		return
	end
	local character = localPlayer and localPlayer.Character
	if character ~= g.Character or not g.Root.Parent or g.Hum.Health <= 0 or myAct() ~= ACT or os.clock() >= g.Until
		or (not g.Surface and (g.Root.Position - g.From).Magnitude > 400) then
		stopMyGravity()
		return
	end
	local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity or {}
	local up = g.Up
	local camera = workspace.CurrentCamera
	-- Forward along the surface: the (turned) camera's look, flattened onto it.
	local look = camera and camera.CFrame.LookVector or g.Facing
	local f = look - up * look:Dot(up)
	if f.Magnitude < 0.05 then
		f = g.Facing - up * g.Facing:Dot(up)
	end
	f = f.Magnitude > 0.05 and f.Unit or (math.abs(up.Y) < 0.9 and Vector3.new(0, 1, 0):Cross(up).Unit or Vector3.new(0, 0, -1))
	local r = f:Cross(up)
	local mv = pilot and Vector3.new() or moveVector()
	local speed = (g.Hum.WalkSpeed or 0) > 0 and g.Hum.WalkSpeed or 16
	g.LV.PrimaryTangentAxis = r
	g.LV.SecondaryTangentAxis = f
	g.LV.PlaneVelocity = Vector2.new(mv.X * speed, -mv.Z * speed)
	local facing = (mv.Magnitude > 0.05) and (r * mv.X + f * -mv.Z).Unit or (g.LastFacing or f)
	g.LastFacing = facing
	g.AO.CFrame = CFrame.fromMatrix(Vector3.new(), facing:Cross(up), up, -facing)
	-- Stand on your legs: hold the right height off the surface under you, so
	-- you don't sink into walls and ceilings (or push through them).
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { g.Character, VFXLib.Folder }
	local standOff = g.StandOff or 3
	local below = workspace:Raycast(g.Root.Position, g.Dir * (standOff + 1.5), params)
	local vNow = g.Root.AssemblyLinearVelocity
	local into = vNow:Dot(g.Dir)
	if below and not (g.JumpedAt and os.clock() - g.JumpedAt < 0.25) then
		local d = below.Distance or (below.Position - g.Root.Position):Dot(g.Dir)
		if d < standOff - 0.05 then
			g.Root.CFrame = g.Root.CFrame + g.Up * (standOff - d)
		end
		if d < standOff + 0.4 then
			if into > 0 then
				g.Root.AssemblyLinearVelocity = vNow - g.Dir * into
			end
			-- On the surface: weightless (no pull into it).
			g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0)
		else
			g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0) + g.Dir * (g.Mass or 10) * (g.Gravity or 196.2)
		end
	else
		g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0) + g.Dir * (g.Mass or 10) * (g.Gravity or 196.2)
	end
	-- Don't walk straight through something ahead (fast moves can tunnel).
	if mv.Magnitude > 0.05 then
		local ahead = workspace:Raycast(g.Root.Position, facing * 1.6, params)
		if ahead then
			local v = g.Root.AssemblyLinearVelocity
			local fwd = v:Dot(facing)
			if fwd > 0 then
				g.Root.AssemblyLinearVelocity = v - facing * fwd
			end
		end
	end
	-- Don't fall forever.
	local v = g.Root.AssemblyLinearVelocity
	local along = v:Dot(g.Dir)
	local cap = cfg.SelfMaxFall or 70
	if along > cap then
		g.Root.AssemblyLinearVelocity = v - g.Dir * (along - cap)
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	if not data.Remote then
		TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
		TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	end
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	local from = typeof(data.Position) == "Vector3" and data.Position or root.Position
	local dir = typeof(data.Direction) == "Vector3" and data.Direction or root.CFrame.LookVector
	fist(from + Vector3.new(0, 0.8, 0) + dir * 1.5, dir, index == 4 and 1.6 or 1.1)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	local move, phase = data.Move, data.Phase
	if move == "Pilot" then
		if phase == "Send" and character then
			label(character:FindFirstChild("Head"), "C-MOON!", GREEN, 1.0, 200)
			if typeof(data.Position) == "Vector3" then
				VFXLib.burst(data.Position, { Count = 10, Color = GREEN_LIGHT, Speed = 8, Lifetime = 0.4 })
			end
		elseif phase == "Return" and typeof(data.From) == "Vector3" then
			VFXLib.burst(data.From, { Count = 8, Color = GREEN, Speed = 6, Lifetime = 0.3 })
		end
	elseif move == "Gravity" then
		if phase == "Zone" and typeof(data.Position) == "Vector3" then
			if character then
				TuskAnimation.play(character, "PUFog")
				label(character:FindFirstChild("Head"), GRAVITY_TEXT[data.Kind] or "GRAVITY FLIP", GREEN, 1.2, 220)
			end
			-- Your own gravity flips the same way (DOWN puts it back).
			if isMe(character) and typeof(data.Direction) == "Vector3" then
				if data.Kind == "DOWN" then
					stopMyGravity()
				else
					startMyGravity(data.Direction)
				end
			end
			local c, r, h, time = data.Position, data.Radius or 13, data.Height or 40, data.Time or 4.5
			local dir = typeof(data.Direction) == "Vector3" and data.Direction or Vector3.new(0, 1, 0)
			-- The column: rings up its height, and arrows showing which way is "down" now.
			local rings = {}
			for k = 0, 4 do
				local y = k / 4 * math.min(h, 24)
				local segs = {}
				for j = 1, 16 do
					segs[j] = VFXLib.part({ Size = Vector3.new(0.25, 0.25, 1), Color = GREEN, Material = Enum.Material.Neon, Transparency = 1 })
				end
				rings[k + 1] = { Segs = segs, Y = y }
			end
			local arrows = {}
			for k = 1, 8 do
				local a = k / 8 * math.pi * 2
				local p = c + Vector3.new(math.cos(a) * r * 0.55, 3 + (k % 3) * 3, math.sin(a) * r * 0.55)
				local shaft = VFXLib.part({ Size = Vector3.new(0.3, 0.3, 2.4), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
				local head = VFXLib.part({ Size = Vector3.new(0.8, 0.8, 0.8), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
				arrows[k] = { Shaft = shaft, Head = head, P = p }
			end
			VFXLib.animate(time, function(a)
				local show = math.min(1, a * 6)
				local fadeOut = a > 0.9 and (a - 0.9) / 0.1 or 0
				for _, rg in ipairs(rings) do
					for j, p in ipairs(rg.Segs) do
						local a0, a1 = j / 16 * math.pi * 2 + a * 2, (j + 1) / 16 * math.pi * 2 + a * 2
						local p0 = c + Vector3.new(math.cos(a0) * r, rg.Y, math.sin(a0) * r)
						local p1 = c + Vector3.new(math.cos(a1) * r, rg.Y, math.sin(a1) * r)
						p.Size = Vector3.new(0.25, 0.25, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = math.min(1, 1 - 0.6 * show + 0.6 * fadeOut)
					end
				end
				for _, ar in ipairs(arrows) do
					local slide = ((a * 4 + ar.P.Y * 0.1) % 1) * 4
					local p = ar.P + dir * slide
					ar.Shaft.CFrame = CFrame.lookAt(p, p + dir)
					ar.Head.CFrame = CFrame.lookAt(p + dir * 1.4, p + dir * 2) * CFrame.Angles(0, 0, math.pi / 4)
					ar.Shaft.Transparency = math.min(1, 1 - 0.7 * show + 0.7 * fadeOut)
					ar.Head.Transparency = ar.Shaft.Transparency
				end
			end, function()
				for _, rg in ipairs(rings) do
					for _, p in ipairs(rg.Segs) do
						p:Destroy()
					end
				end
				for _, ar in ipairs(arrows) do
					ar.Shaft:Destroy()
					ar.Head:Destroy()
				end
			end)
		elseif phase == "Caught" and target then
			label(target:FindFirstChild("Head"), GRAVITY_TEXT[data.Kind] or "GRAVITY!", GREEN_LIGHT, 1.2, 200)
			if isLocalTarget(target) then
				local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity
				gravityView(data.Direction, cfg and cfg.Time or 4.5)
				CameraFX.shake(0.4, 0.4)
			end
		elseif phase == "Snap" and typeof(data.Position) == "Vector3" then
			ring(data.Position + Vector3.new(0, 0.3, 0), 14, GREEN, 0.5)
			for _, t in ipairs(data.Targets or {}) do
				if typeof(t) == "Instance" then
					local tr = t:FindFirstChild("HumanoidRootPart")
					if tr then
						TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = GREEN, Color2 = PALE, Duration = 0.18 })
						label(t:FindFirstChild("Head"), "CRASH!", PALE, 0.9, 170)
					end
				end
			end
		end
	elseif move == "Inversion" then
		if phase == "Wind" and character then
			if not data.Remote then
				TuskAnimation.play(character, "PUReach")
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 1, -4), Duration = (data.Windup or 0.3) + 0.3 })
			end
		elseif phase == "Invert" and target then
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1, 0), { Size = 4.6, Rays = 10, Color = INVERT, Color2 = GREEN, Duration = 0.22 })
				VFXLib.burst(tr.Position + Vector3.new(0, 1, 0), { Count = 16, Color = Color3.fromRGB(180, 20, 40), Speed = 12, Lifetime = 0.5 })
			end
			label(target:FindFirstChild("Head"), "INSIDE OUT", INVERT, 1.2, 200)
			local hl = Instance.new("Highlight")
			hl.FillColor = INVERT
			hl.FillTransparency = 0.25
			hl.OutlineColor = Color3.fromRGB(120, 10, 30)
			hl.Adornee = target
			hl.Parent = VFXLib.Folder
			VFXLib.animate(data.Time or 3, function(a)
				hl.FillTransparency = 0.25 + 0.75 * a + math.sin(a * 40) * 0.05
			end, function()
				hl:Destroy()
			end)
			if isMe(character) or isLocalTarget(target) then
				CameraFX.impactFrame(INVERT)
			end
		elseif phase == "Miss" and typeof(data.Position) == "Vector3" then
			VFXLib.burst(data.Position, { Count = 6, Color = GREEN, Speed = 8, Lifetime = 0.3 })
		end
	elseif move == "M1Invert" and target then
		local tr = target:FindFirstChild("HumanoidRootPart")
		if phase == "Up" then
			label(target:FindFirstChild("Head"), "GRAVITY ↑", GREEN_LIGHT, data.Time or 0.7, 160)
			if tr then
				for k = 0, 2 do
					task.delay(k * 0.12, function()
						if tr.Parent then
							ring(tr.Position - Vector3.new(0, 2, 0), 5, GREEN, 0.45, 0.25)
						end
					end)
				end
			end
		elseif phase == "Slam" and tr then
			TuskVFX.CreateImpactStar(tr.Position - Vector3.new(0, 2, 0), { Size = 4.5, Rays = 10, Color = GREEN, Color2 = PALE, Duration = 0.2 })
			ring(tr.Position - Vector3.new(0, 2.6, 0), 9, GREEN_LIGHT, 0.4, 0.4)
			VFXLib.burst(tr.Position - Vector3.new(0, 2.5, 0), { Count = 12, Color = Color3.fromRGB(200, 180, 140), Speed = 14, Lifetime = 0.4 })
			if isLocalTarget(target) or isMe(character) then
				CameraFX.shake(0.6, 0.25)
			end
		end
	elseif move == "Repel" and phase == "Pull" and typeof(data.Position) == "Vector3" then
		if character then
			TuskAnimation.play(character, "PUExtract")
			label(character:FindFirstChild("Head"), "CENTER OF GRAVITY", GREEN, 1.0, 230)
		end
		-- Rings closing in, and streaks of dust falling toward C-Moon.
		local c, r, time = data.Position, data.Radius or 26, data.Time or 0.7
		for k = 0, 2 do
			task.delay(k * time / 3, function()
				local segs = {}
				for s = 1, 16 do
					segs[s] = VFXLib.part({ Size = Vector3.new(0.4, 0.4, 1), Color = k % 2 == 0 and GREEN or GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 0.2 })
				end
				VFXLib.animate(time * 0.7, function(a)
					local rr = r * (1 - a * 0.9)
					for s, p in ipairs(segs) do
						local a0, a1 = s / 16 * math.pi * 2 + a * 2, (s + 1) / 16 * math.pi * 2 + a * 2
						local p0 = c + Vector3.new(math.cos(a0) * rr, -1.5, math.sin(a0) * rr)
						local p1 = c + Vector3.new(math.cos(a1) * rr, -1.5, math.sin(a1) * rr)
						p.Size = Vector3.new(0.4, 0.4, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = 0.2 + 0.6 * a
					end
				end, function()
					for _, p in ipairs(segs) do
						p:Destroy()
					end
				end)
			end)
		end
		for k = 1, 14 do
			local a0 = k / 14 * math.pi * 2
			local from = c + Vector3.new(math.cos(a0) * r, (k % 3) * 1.5 - 1, math.sin(a0) * r)
			local streak = VFXLib.part({ Size = Vector3.new(0.15, 0.15, 3), Color = Color3.fromRGB(210, 190, 150), Material = Enum.Material.Neon, Transparency = 0.3 })
			VFXLib.animate(time, function(a)
				local p = from:Lerp(c, a * a)
				streak.CFrame = CFrame.lookAt(p, c)
				streak.Transparency = 0.3 + 0.7 * a
			end, function()
				streak:Destroy()
			end)
		end
	elseif move == "Repel" and phase == "Burst" and typeof(data.Position) == "Vector3" then
		if character then
			TuskAnimation.play(character, "PUFog")
			label(character:FindFirstChild("Head"), "CENTER OF GRAVITY", GREEN, 1.0, 230)
		end
		ring(data.Position - Vector3.new(0, 2.5, 0), data.Radius or 18, GREEN, 0.45, 0.5)
		ring(data.Position, (data.Radius or 18) * 0.7, GREEN_LIGHT, 0.35)
		VFXLib.burst(data.Position, { Count = 20, Color = GREEN_LIGHT, Speed = 22, Lifetime = 0.4 })
		CameraFX.shakeAt(data.Position, 0.6, 50)
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "PUExtract")
		if isMe(character) then
			ultCutscene(character, data.Windup or 0.8)
		else
			label(character:FindFirstChild("Head"), "C-MOON!!", GREEN, 1.2, 260)
		end
	elseif data.Phase == "Rise" then
		if not isMe(character) and typeof(data.Position) == "Vector3" then
			local me = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if me and (me.Position - data.Position).Magnitude < 150 then
				crescent(data.Position, (data.Time or 1.8) + 1)
			end
		end
		local me = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if me and typeof(data.Position) == "Vector3" and (me.Position - data.Position).Magnitude < 120 then
			gravityView(Vector3.new(0, 1, 0), (data.Time or 1.8) + 0.6)
		end
		for _, t in ipairs(data.Targets or {}) do
			if typeof(t) == "Instance" then
				label(t:FindFirstChild("Head"), "GRAVITY ↑", GREEN_LIGHT, data.Time or 1.8, 200)
			end
		end
		if typeof(data.Position) == "Vector3" then
			ring(data.Position - Vector3.new(0, 2.5, 0), 40, GREEN, 0.8, 0.6)
		end
	elseif data.Phase == "Slam" then
		for _, tt in ipairs(data.Targets or {}) do
			local tr = typeof(tt) == "Instance" and tt:FindFirstChild("HumanoidRootPart")
			if tr then
				-- A crater where they land.
				for k = 0, 1 do
					ring(tr.Position - Vector3.new(0, 2.6, 0), 10 + k * 4, k == 0 and GREEN_LIGHT or GREEN, 0.5 + k * 0.2, 0.5)
				end
				VFXLib.burst(tr.Position - Vector3.new(0, 2.5, 0), { Count = 18, Color = Color3.fromRGB(200, 180, 140), Speed = 18, Lifetime = 0.6, Acceleration = Vector3.new(0, -40, 0) })
			end
		end
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 6, Rays = 12, Color = GREEN, Color2 = PALE, Duration = 0.25 })
				ring(tr.Position - Vector3.new(0, 2.5, 0), 6, GREEN_LIGHT, 0.4)
				if isLocalTarget(t) then
					CameraFX.impactFrame(GREEN_LIGHT)
					CameraFX.shake(1, 0.4)
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepStance()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local want = character:GetAttribute("TuskAct") == ACT
			if want and not stanced[character] then
				stanced[character] = true
				TuskAnimation.hold(character, "PUStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "PUStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function CMoonVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local worldHooked = false
local function hookWorld()
	if worldHooked then
		return
	end
	worldHooked = true
	local ok, WorldFX = pcall(Net.get, "WorldFX")
	if ok and WorldFX then
		WorldFX.OnClientEvent:Connect(onWorld)
	end
end
CMoonVFX.onWorld = onWorld

local slowTimer = 0
function CMoonVFX.step(dt)
	dt = dt or 1 / 60
	hookWorld()
	stepPilot(dt)
	stepWallWalk(dt)
	stepMyGravity()
	stepInsideOut()
	if menu and (myAct() ~= ACT or os.clock() - menu.Opened > 6) then
		closeMenu()
	end
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepBinding()
		stepBabies()
		stepTethers()
	end
end

return CMoonVFX
end

-- ======================================================================
-- MODULE: MadeInHeavenStand
-- ======================================================================
__modules["MadeInHeavenStand"] = function()
--[[
	TuskActVFX.MadeInHeavenStand  (StarterPlayerScripts.SpinClient.TuskActVFX.MadeInHeavenStand)

	MADE IN HEAVEN (Enrico Pucci), blocky, matched to the art: a muscular
	silver-white RIDER grown out of the back of a white HORSE.
	  * the rider: glossy silver-white, muscular; round GAUGES (white dials,
	    cyan rims, gold needles) on its shoulders, forearms and chest side
	  * its head: dark, with a GAUGE for a face (gold rim, cyan arc), GREEN
	    WIRE coiled round and round it, and a fan of white FEATHERS with
	    pink tips spread behind its head like a headdress
	  * the horse: white-silver, a black stripe slanting across its
	    shoulder, a big GAUGE on its flank; its own long head and ears with
	    a GOLD GEAR gauge on the brow and GOLD PLATES (blinkers) on each
	    side; a RED bridle, and red REINS running back to the rider's hands;
	    GOLD hooves; a long GOLD segmented tail curving up behind
	The front horse legs are Leg1/Leg2 (they move with TuskStand's
	animation); the back pair are fixed. Registered with TuskStandModels by
	MadeInHeavenVFX.
]]

local MadeInHeavenStand = {}

local SILVER = Color3.fromRGB(232, 232, 240)
local SILVER_SHADE = Color3.fromRGB(176, 178, 196)
local DARK = Color3.fromRGB(40, 40, 52)
local BLACK = Color3.fromRGB(22, 22, 28)
local CYAN = Color3.fromRGB(70, 190, 230)
local GOLD = Color3.fromRGB(236, 190, 60)
local GOLD_DARK = Color3.fromRGB(170, 120, 30)
local RED = Color3.fromRGB(200, 40, 50)
local WIRE = Color3.fromRGB(120, 210, 120)
local FEATHER = Color3.fromRGB(246, 242, 246)
local PINK = Color3.fromRGB(236, 140, 190)
local DIAL = Color3.fromRGB(250, 250, 244)

MadeInHeavenStand.Aura = Color3.fromRGB(190, 200, 255)
MadeInHeavenStand.AuraLight = Color3.fromRGB(255, 250, 255)
MadeInHeavenStand.Offset = CFrame.new(2.4, 1.6, 3.4)

local function newPart(model, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Parent = model
	return p
end

local function box(model, parent, name, size, color, cf, material)
	local p = newPart(model, name, size, color, material)
	local w = Instance.new("Weld")
	w.Part0 = parent
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = parent.CFrame * cf
	return p, w
end

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

local function disc(model, parent, name, d, thick, color, cf, material)
	local p = box(model, parent, name, Vector3.new(thick, d, d), color, cf * CFrame.Angles(0, math.pi / 2, 0), material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A round gauge facing out along `cf`'s -Z: a cyan rim, a white face, ticks,
-- a gold needle. `d` is its size.
local function gauge(model, parent, cf, d, rim)
	disc(model, parent, "GaugeRim", d, 0.08 * d, rim or CYAN, cf)
	disc(model, parent, "GaugeFace", d * 0.8, 0.1 * d, DIAL, cf * CFrame.new(0, 0, -0.01 * d))
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		box(model, parent, "GaugeTick", Vector3.new(0.03, 0.09, 0.03) * d, BLACK, cf * CFrame.new(math.cos(a) * 0.3 * d, math.sin(a) * 0.3 * d, -0.07 * d) * CFrame.Angles(0, 0, a + math.pi / 2))
	end
	box(model, parent, "GaugeNeedle", Vector3.new(0.04, 0.32, 0.03) * d, GOLD, cf * CFrame.new(0.06 * d, 0.1 * d, -0.08 * d) * CFrame.Angles(0, 0, -0.6), Enum.Material.Neon)
end

-- A horse leg: thigh-shank, a gold hoof.
local function horseLeg(model, parent, name, base, s, bend)
	local offset = CFrame.new(0, -1.0 * s, 0)
	local size = Vector3.new(0.42, 2.0, 0.5) * s
	local leg, weld = box(model, parent, name, size, SILVER, base * offset * CFrame.Angles(bend or 0, 0, 0))
	egg(model, leg, "Thigh", Vector3.new(0.55, 0.9, 0.7) * s, SILVER, CFrame.new(0, 0.6 * s, 0))
	box(model, leg, "Fetlock", Vector3.new(0.38, 0.2, 0.42) * s, SILVER_SHADE, CFrame.new(0, -0.75 * s, 0))
	box(model, leg, "Hoof", Vector3.new(0.5, 0.3, 0.58) * s, GOLD, CFrame.new(0, -1.05 * s, -0.04 * s), Enum.Material.Metal)
	return leg, weld, offset
end

function MadeInHeavenStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "MadeInHeaven"
	local rig = { Joints = {} }

	-------------------------------------------------------------------
	-- The rider: a muscular silver-white torso
	-------------------------------------------------------------------
	local tsize = Vector3.new(1.85, 1.7, 0.95) * s
	local torso = newPart(model, "Body", tsize, SILVER, Enum.Material.SmoothPlastic)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Pec", Vector3.new(0.85, 0.55, 0.16) * s, SILVER_SHADE, CFrame.new(side * 0.45 * s, 0.35 * s, front - 0.02 * s))
		-- Gauges on the shoulders.
		egg(model, torso, "Shoulder", Vector3.new(0.75, 0.7, 0.8) * s, SILVER, CFrame.new(side * 1.05 * s, 0.6 * s, 0))
		gauge(model, torso, CFrame.new(side * 1.12 * s, 0.62 * s, -0.3 * s) * CFrame.Angles(0, side * -0.6, 0), 0.5 * s)
	end
	for row = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			egg(model, torso, "Ab", Vector3.new(0.38, 0.24, 0.1) * s, SILVER_SHADE, CFrame.new(side * 0.22 * s, (-0.25 - row * 0.27) * s, front - 0.02 * s))
		end
	end
	box(model, torso, "Waist", Vector3.new(1.3, 0.6, 0.8) * s, SILVER, CFrame.new(0, -1.1 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.5, 0.45, 0.5) * s, SILVER_SHADE, CFrame.new(0, 1.05 * s, 0))

	-- The head: dark, a gauge for a face, green wire coiled round it.
	local hs = s * 1.05
	local headBase = CFrame.new(0, 1.2 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.78, 0.98, 0.86) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, DARK, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	gauge(model, head, CFrame.new(0, -0.05 * hs, hf + 0.02 * hs), 0.58 * hs, GOLD)
	box(model, head, "FaceArc", Vector3.new(0.4, 0.06, 0.04) * hs, CYAN, CFrame.new(0, -0.3 * hs, hf - 0.02 * hs), Enum.Material.Neon)
	-- Green wire coiled round and round it (bands crossing the dome).
	for k = 0, 4 do
		box(model, head, "WireBand", Vector3.new(0.86, 0.05, 0.05) * hs, WIRE, CFrame.new(0, 0.4 * hs - k * 0.09 * hs, hf + 0.12 * hs - k * 0.02 * hs) * CFrame.Angles(0, 0, (k - 1.5) * 0.15), Enum.Material.Neon)
		box(model, head, "WireBandSide", Vector3.new(0.05, 0.05, 0.8) * hs, WIRE, CFrame.new((k % 2 == 0 and 1 or -1) * 0.38 * hs, 0.3 * hs - k * 0.06 * hs, 0.05 * hs) * CFrame.Angles(0.3, 0, 0), Enum.Material.Neon)
	end
	-- The feather headdress fanned out behind its head and shoulders.
	for k = -4, 4 do
		-- (fanned out wide to each side and swept back, like wings)
		local a = k * 0.36
		local base = CFrame.new(0, 0.0, 0.4 * hs) * CFrame.Angles(0, 0, -a) * CFrame.Angles(0.95 - math.abs(k) * 0.06, 0, 0)
		local len = (1.6 - math.abs(k) * 0.08) * hs
		box(model, head, "Feather", Vector3.new(0.1, len, 0.34) * hs, FEATHER, base * CFrame.new(0, 0.5 * hs + len / 2, 0))
		box(model, head, "FeatherTip", Vector3.new(0.11, len * 0.35, 0.36) * hs, PINK, base * CFrame.new(0, 0.5 * hs + len * 0.85, 0))
		box(model, head, "FeatherQuill", Vector3.new(0.03, len, 0.03) * hs, SILVER_SHADE, base * CFrame.new(0, 0.5 * hs + len / 2, -0.18 * hs))
	end

	-- Muscular arms, gauges on the forearms.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.2 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local asize = Vector3.new(0.55, 2.0, 0.55) * s
		local arm, weld = box(model, torso, a[1], asize, SILVER, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		egg(model, arm, "Bicep", Vector3.new(0.62, 0.8, 0.62) * s, SILVER, CFrame.new(0, 0.45 * s, 0))
		gauge(model, arm, CFrame.new(side * 0.29 * s, -0.5 * s, 0) * CFrame.Angles(0, side * -math.pi / 2, 0), 0.38 * s)
		local hand = box(model, arm, "Hand", Vector3.new(0.5, 0.5, 0.5) * s, SILVER_SHADE, CFrame.new(0, -1.2 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-------------------------------------------------------------------
	-- The horse: body, neck and head in front, tail behind
	-------------------------------------------------------------------
	local barrel = egg(model, torso, "HorseBody", Vector3.new(1.5, 1.45, 3.7) * s, SILVER, CFrame.new(0, -1.95 * s, 0.55 * s))
	-- The black stripe slanting across its shoulder, a gauge on its flank.
	for _, side in ipairs({ -1, 1 }) do
		box(model, barrel, "Stripe", Vector3.new(0.05, 1.2, 0.28) * s, BLACK, CFrame.new(side * 0.72 * s, 0.05 * s, -0.9 * s) * CFrame.Angles(0.6, 0, 0))
		gauge(model, barrel, CFrame.new(side * 0.74 * s, -0.05 * s, 0.75 * s) * CFrame.Angles(0, side * -math.pi / 2, 0), 0.75 * s)
	end
	-- The neck rising forward, the long head, ears.
	local neck = box(model, torso, "HorseNeck", Vector3.new(0.6, 1.5, 0.75) * s, SILVER, CFrame.new(0, -1.25 * s, -1.65 * s) * CFrame.Angles(-0.55, 0, 0))
	local hhead = box(model, torso, "HorseHead", Vector3.new(0.55, 0.62, 1.35) * s, SILVER, CFrame.new(0, -0.55 * s, -2.55 * s) * CFrame.Angles(0.35, 0, 0))
	box(model, hhead, "Muzzle", Vector3.new(0.5, 0.45, 0.4) * s, SILVER_SHADE, CFrame.new(0, -0.08 * s, -0.75 * s))
	box(model, hhead, "Nostril", Vector3.new(0.4, 0.06, 0.05) * s, BLACK, CFrame.new(0, -0.05 * s, -0.96 * s))
	for _, side in ipairs({ -1, 1 }) do
		box(model, hhead, "Ear", Vector3.new(0.12, 0.42, 0.16) * s, SILVER, CFrame.new(side * 0.18 * s, 0.45 * s, 0.4 * s) * CFrame.Angles(0.2, 0, side * -0.25))
		box(model, hhead, "Eye", Vector3.new(0.05, 0.08, 0.12) * s, BLACK, CFrame.new(side * 0.28 * s, 0.12 * s, 0.05 * s))
		-- Gold plates (blinkers) with a little dial on each side.
		local plate = box(model, hhead, "GoldPlate", Vector3.new(0.06, 0.4, 0.42) * s, GOLD, CFrame.new(side * 0.31 * s, 0.1 * s, -0.1 * s), Enum.Material.Metal)
		gauge(model, hhead, CFrame.new(side * 0.35 * s, 0.1 * s, -0.1 * s) * CFrame.Angles(0, side * -math.pi / 2, 0), 0.26 * s)
		local _ = plate
		-- The red bridle straps.
		box(model, hhead, "Bridle", Vector3.new(0.05, 0.06, 1.1) * s, RED, CFrame.new(side * 0.29 * s, -0.12 * s, -0.25 * s))
	end
	box(model, hhead, "NoseBand", Vector3.new(0.6, 0.08, 0.06) * s, RED, CFrame.new(0, -0.1 * s, -0.62 * s))
	box(model, hhead, "BrowBand", Vector3.new(0.6, 0.08, 0.06) * s, RED, CFrame.new(0, 0.3 * s, 0.2 * s))
	-- The gold gear gauge on its brow.
	disc(model, hhead, "Gear", 0.42 * s, 0.06 * s, GOLD_DARK, CFrame.new(0, 0.32 * s, -0.2 * s) * CFrame.Angles(-math.pi / 2 + 0.35, 0, 0))
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		box(model, hhead, "GearTooth", Vector3.new(0.08, 0.04, 0.08) * s, GOLD_DARK, CFrame.new(math.cos(a) * 0.22 * s, 0.33 * s, -0.2 * s + math.sin(a) * 0.22 * s))
	end
	local _ = neck
	-- The reins: from its mouth back to the rider's hands.
	for _, side in ipairs({ -1, 1 }) do
		local mouth = Vector3.new(side * 0.2 * s, -0.75 * s, -3.15 * s)
		local hands = Vector3.new(side * 0.5 * s, -0.7 * s, -0.45 * s)
		local mid = (mouth + hands) / 2
		box(model, torso, "Rein", Vector3.new(0.05 * s, 0.05 * s, (hands - mouth).Magnitude), RED, CFrame.lookAt(mid, hands))
	end
	-- The long gold tail: a smooth tube from its rump, back and up in a loop.
	local points = {}
	for k = 0, 9 do
		local a = k / 9 * math.pi * 1.1
		points[k + 1] = Vector3.new(0, -1.7 * s + math.sin(a) * 1.6 * s, 2.3 * s + (1 - math.cos(a)) * 0.9 * s)
	end
	for k = 1, #points - 1 do
		local p0, p1 = points[k], points[k + 1]
		box(model, torso, "Tail", Vector3.new(0.2 * s, 0.2 * s, (p1 - p0).Magnitude + 0.05 * s), k % 2 == 0 and GOLD or GOLD_DARK, CFrame.lookAt((p0 + p1) / 2, p1), Enum.Material.Metal)
	end
	-- Four legs: the front pair animated, the back pair fixed.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -2.45 * s, -0.75 * s)
		local _, weld, offset = horseLeg(model, torso, "Leg" .. i, base, s)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		horseLeg(model, torso, "BackLeg" .. i, CFrame.new(side * 0.42 * s, -2.45 * s, 1.9 * s), s, 0.15)
	end
	return model, rig
end

return MadeInHeavenStand
end

-- ======================================================================
-- MODULE: MadeInHeavenVFX
-- ======================================================================
__modules["MadeInHeavenVFX"] = function()
--[[
	TuskActVFX.MadeInHeavenVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.MadeInHeavenVFX)

	Client side of MADE IN HEAVEN and THE WAY TO HEAVEN (HeavenService).
	THE WAY (while you're C-Moon):
	  * your GRAVITY POINT is marked for you only: a tall green-white beam
	    with rings spiralling up it, and "THE NEW MOON · 240m" over it; its
	    "hold E" prompt only shows for you
	  * saying the words: each of the FOURTEEN WORDS appears big on your
	    screen ("7 / 14"), a spiral of light winding up round you. Anyone
	    near sees the words over your head. A hit breaks them: "THE WORDS
	    WERE BROKEN"
	  * the fourteenth word: THE CUTSCENE (for you;
	    TuskConfig.Cutscenes.MadeInHeaven):
	      1. low, looking up: arms raised, the sky darkens, a pale new moon
	      2. C-Moon behind you spins and cracks with white light
	      3. a whiteout, and MADE IN HEAVEN gallops out of the light
	      4. wide and low: it rears behind you; the sun begins to race.
	         "MADE IN HEAVEN"
	MADE IN HEAVEN (Act 38):
	  * the centaur floats behind him; white speed lines when he runs
	  * COMBO: white-and-cyan blurs; SPEED BLITZ: a trail of afterimages;
	    ACCELERATED KNIVES: knives that streak in faster and faster;
	    TIME ACCELERATION: a clock ring round him and speed lines
	  * UNIVERSE RESET (ultimate): A CUTSCENE for him
	    (TuskConfig.Cutscenes.MadeInHeavenUlt): the speed dial's needle
	    spinning, the sun racing across the sky, day and night flickering,
	    "UNIVERSE RESET". Everyone near sees the sky race day-night-day;
	    then a white flash: "THE UNIVERSE HAS RESET"
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local Net = __require("Net")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local MadeInHeavenStand = __require("MadeInHeavenStand")

local MadeInHeavenVFX = {}
local ACT, CMOON = 38, 37
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, MadeInHeavenStand.build, { Aura = MadeInHeavenStand.Aura, AuraLight = MadeInHeavenStand.AuraLight, Offset = MadeInHeavenStand.Offset })

local WHITE = Color3.fromRGB(250, 248, 240)
local CYAN = Color3.fromRGB(110, 220, 235)
local GREEN = Color3.fromRGB(150, 230, 120)
local GOLD = Color3.fromRGB(250, 220, 140)

local stanced = {}
local lastUltCut

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function myAct()
	local c = localPlayer and localPlayer.Character
	return c and c:GetAttribute("TuskAct")
end

local function nearMe(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and typeof(pos) == "Vector3" and (r.Position - pos).Magnitude <= range
end

local function label(adornee, text, color, duration, size, offset)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 240, (size or 240) / 5)
	bb.StudsOffset = offset or Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	local base = bb.StudsOffset
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

local screens = {} -- [name] = the ScreenGui showing now
local function screenText(name, text, sub, color, time, y)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local old = screens[name]
	if old and old.Parent then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	screens[name] = gui
	gui.Name = name
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 32
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, y or 0.3)
	t.Size = UDim2.fromScale(0.75, 0.09)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.15
	t.Parent = gui
	local s = t:Clone()
	s.Position = UDim2.fromScale(0.5, (y or 0.3) + 0.07)
	s.Size = UDim2.fromScale(0.5, 0.035)
	s.Text = sub or ""
	s.TextColor3 = WHITE
	s.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time or 1, function(a)
		local f = a > 0.75 and (a - 0.75) / 0.25 or 0
		local pop = a < 0.12 and (1 - a / 0.12) * 0.15 or 0
		t.Size = UDim2.fromScale(0.75 * (1 + pop), 0.09 * (1 + pop))
		t.TextTransparency = f
		t.TextStrokeTransparency = 0.15 + 0.85 * f
		s.TextTransparency = f
		s.TextStrokeTransparency = 0.15 + 0.85 * f
	end, function()
		gui:Destroy()
	end)
end

local function ring(at, radius, color, time, thick)
	local segs = {}
	for k = 1, 16 do
		segs[k] = VFXLib.part({ Size = Vector3.new(thick or 0.3, 0.3, 1), Color = color, Material = Enum.Material.Neon, Transparency = 0.2 })
	end
	VFXLib.animate(time, function(a)
		local r = radius * (0.2 + 0.8 * a)
		for k, p in ipairs(segs) do
			local a0, a1 = k / 16 * math.pi * 2, (k + 1) / 16 * math.pi * 2
			local p0 = at + Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = at + Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r)
			p.Size = Vector3.new(thick or 0.3, 0.3, (p1 - p0).Magnitude)
			p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			p.Transparency = 0.2 + 0.8 * a
		end
	end, function()
		for _, p in ipairs(segs) do
			p:Destroy()
		end
	end)
end

-- A spiral of light winding up round a point.
local function spiral(center, radius, height, time, color)
	local n = 24
	local parts = {}
	for k = 1, n do
		parts[k] = VFXLib.part({ Size = Vector3.new(0.35, 0.35, 0.35), Color = color or WHITE, Material = Enum.Material.Neon, Transparency = 1 })
	end
	VFXLib.animate(time, function(a)
		for k, p in ipairs(parts) do
			local t = k / n
			local ang = t * math.pi * 6 + a * 8
			local y = t * height * math.min(1, a * 2)
			p.CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * radius * (1 - t * 0.4), y, math.sin(ang) * radius * (1 - t * 0.4)))
			p.Transparency = math.min(1, 0.2 + (a > 0.85 and (a - 0.85) / 0.15 or 0) + (t > math.min(1, a * 2) and 1 or 0))
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

local function afterimages(from, to, count, color)
	for k = 0, count - 1 do
		local p = from:Lerp(to, k / math.max(1, count - 1))
		local g = VFXLib.part({ Size = Vector3.new(2, 4.6, 1), CFrame = CFrame.lookAt(p, p + (to - from)), Color = color or WHITE, Transparency = 0.45 })
		task.delay(k * 0.015, function()
			VFXLib.animate(0.4, function(t)
				g.Transparency = 0.45 + 0.55 * t
			end, function()
				g:Destroy()
			end)
		end)
	end
end

-- The sky racing: day, night, day... (put back after).
local function timeLapse(time, turns)
	local lighting = game:GetService("Lighting")
	local start = lighting.ClockTime
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "MIHTimeLapse"
	cc.Parent = lighting
	VFXLib.animate(time, function(a)
		local ok = pcall(function()
			lighting.ClockTime = (start + a * a * 24 * (turns or 4)) % 24
		end)
		local _ = ok
		cc.Contrast = 0.15 * math.sin(a * math.pi)
		cc.Brightness = 0.05 * math.sin(a * 60) * math.sin(a * math.pi)
	end, function()
		pcall(function()
			lighting.ClockTime = start
		end)
		cc:Destroy()
	end)
end

local function whiteout(time)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "MIHWhiteout"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 40
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = WHITE
	f.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time, function(a)
		f.BackgroundTransparency = a < 0.2 and 1 - a / 0.2 or (a - 0.2) / 0.8
	end, function()
		gui:Destroy()
	end)
end

local function knife(from, to, time)
	local blade = VFXLib.part({ Size = Vector3.new(0.12, 0.12, 1.2), Color = Color3.fromRGB(220, 226, 236), Material = Enum.Material.Metal, Transparency = 0 })
	local streak = VFXLib.part({ Size = Vector3.new(0.08, 0.08, 3), Color = CYAN, Material = Enum.Material.Neon, Transparency = 0.4 })
	local function get(v)
		return type(v) == "function" and v() or v
	end
	local last
	VFXLib.animate(time, function(a)
		local p1 = get(to) or last
		if not p1 then
			return
		end
		last = p1
		local e = a * a -- it speeds up as it flies
		local p = from:Lerp(p1, e)
		local dir = (p1 - from).Magnitude > 0.01 and (p1 - from).Unit or Vector3.new(0, 0, -1)
		blade.CFrame = CFrame.lookAt(p, p + dir)
		streak.CFrame = CFrame.lookAt(p - dir * 1.8, p)
		streak.Size = Vector3.new(0.08, 0.08, 1 + 4 * a)
	end, function()
		blade:Destroy()
		streak:Destroy()
	end)
end

local function hideStand(character, on)
	local stand = TuskStand.get(character)
	if stand and stand.Model then
		for _, d in ipairs(stand.Model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = on and 1 or 0
			end
		end
	end
end

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN: the point (for you), the words, the cutscene
---------------------------------------------------------------------------
local beacon -- { Beam, Rings, Gui, At }

local function clearBeacon()
	if beacon then
		beacon.Beam:Destroy()
		for _, r in ipairs(beacon.Rings) do
			r:Destroy()
		end
		beacon.Anchor:Destroy()
		beacon = nil
	end
end

local function stepBeacon()
	local character = localPlayer and localPlayer.Character
	local at = character and myAct() == CMOON and character:GetAttribute("NewMoonPoint")
	if typeof(at) ~= "Vector3" then
		clearBeacon()
	elseif not beacon or beacon.At ~= at then
		clearBeacon()
		local beam = VFXLib.part({ Size = Vector3.new(1.2, 400, 1.2), CFrame = CFrame.new(at + Vector3.new(0, 200, 0)), Color = GREEN, Material = Enum.Material.Neon, Transparency = 0.35 })
		local rings = {}
		for k = 1, 6 do
			rings[k] = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 6, 6), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.4 })
			rings[k].Shape = Enum.PartType.Cylinder
		end
		local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at + Vector3.new(0, 8, 0)), Transparency = 1 })
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(260, 46)
		bb.AlwaysOnTop = true
		bb.Adornee = anchor
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.TextColor3 = GREEN
		t.TextStrokeTransparency = 0.2
		t.Text = "THE NEW MOON"
		t.Parent = bb
		bb.Parent = anchor
		beacon = { Beam = beam, Rings = rings, Anchor = anchor, Text = t, At = at }
	end
	if beacon then
		for k, r in ipairs(beacon.Rings) do
			local y = ((os.clock() * 6 + k * 8) % 48)
			r.CFrame = CFrame.new(beacon.At + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			r.Transparency = 0.3 + y / 48 * 0.7
		end
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			beacon.Text.Text = string.format("THE NEW MOON · %dm", math.floor((root.Position - beacon.At).Magnitude + 0.5))
		end
	end
end

-- Only your own point's prompt shows, and only while you're C-Moon.
local function stepPrompts()
	for _, part in ipairs(CollectionService:GetTagged("NewMoonPoint")) do
		local mine = part:GetAttribute("OwnerId") == (localPlayer and localPlayer.UserId) and myAct() == CMOON
		for _, d in ipairs(part:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				d.Enabled = mine
			end
		end
	end
end

local function ascensionCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.MadeInHeaven == false then
		return false
	end
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local total = data.Time or 7.5
	local T = { total * 0.24, total * 0.22, total * 0.24, total * 0.3 }
	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
	local right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z).Unit
	local feet = root.Position - Vector3.new(0, 2.9, 0)
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "MIHCutscene"
	look.Parent = game:GetService("Lighting")
	local moon = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(30, 30, 30), CFrame = CFrame.new(root.Position + fwd * 160 + Vector3.new(0, 120, 0)), Color = Color3.fromRGB(230, 240, 220), Material = Enum.Material.Neon, Transparency = 1 })
	moon.Shape = Enum.PartType.Ball
	local props = {}
	local function cleanup()
		look:Destroy()
		moon:Destroy()
		for _, m in ipairs(props) do
			m:Destroy()
		end
		hideStand(character, false)
	end
	local ok = Cutscenes.play({
		-- 1. Low, looking up past him: the sky darkens, a pale new moon.
		{ From = CFrame.lookAt(feet + fwd * 6 + right * 2 + Vector3.new(0, 0.6, 0), root.Position + Vector3.new(0, 3, 0) - fwd * 8), To = CFrame.lookAt(feet + fwd * 7 + right * 2.4 + Vector3.new(0, 0.4, 0), root.Position + Vector3.new(0, 10, 0) - fwd * 10), Time = T[1], FOV = { 60, 70 } },
		-- 2. C-Moon behind him spins and cracks with light.
		{ From = CFrame.lookAt(root.Position - fwd * 1 + right * 4 + Vector3.new(0, 3, 0), root.Position - fwd * 2.8 + Vector3.new(0, 3.2, 0)), To = CFrame.lookAt(root.Position - fwd * 0.5 + right * 3.2 + Vector3.new(0, 3.4, 0), root.Position - fwd * 2.8 + Vector3.new(0, 3.6, 0)), Time = T[2], FOV = { 46, 40 } },
		-- 3. A whiteout: Made in Heaven gallops out of the light.
		{ From = CFrame.lookAt(root.Position + fwd * 5 + Vector3.new(0, 1.5, 0), root.Position - fwd * 30 + Vector3.new(0, 2, 0)), To = CFrame.lookAt(root.Position + fwd * 5.5 + Vector3.new(0, 1.2, 0), root.Position - fwd * 10 + Vector3.new(0, 2.5, 0)), Time = T[3], FOV = { 50, 56 } },
		-- 4. Wide and low: it rears behind him; the sun begins to race.
		{ From = CFrame.lookAt(root.Position + fwd * 10 - right * 3 - Vector3.new(0, 2, 0), root.Position + Vector3.new(0, 4, 0)), To = CFrame.lookAt(root.Position + fwd * 12 - right * 3.5 - Vector3.new(0, 2.3, 0), root.Position + Vector3.new(0, 5.5, 0)), Time = T[4], FOV = { 55, 64 }, Title = "MADE IN HEAVEN", Subtitle = "TIME ACCELERATES", Color = CYAN },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	local t0 = 0
	-- 1: dark sky, the new moon, a spiral of light.
	TuskAnimation.play(character, "PUExtract")
	VFXLib.animate(T[1], function(a)
		look.Brightness = -0.15 * a
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(190, 210, 240), a)
		moon.Transparency = 1 - 0.9 * a
	end)
	spiral(feet, 4, 14, T[1] + T[2], WHITE)
	t0 = t0 + T[1]
	-- 2: C-Moon spins and cracks.
	task.delay(t0, function()
		local ok2, cm = pcall(TuskStandModels.build, CMOON, 1)
		hideStand(character, true)
		if ok2 and cm then
			cm.Parent = VFXLib.Folder
			table.insert(props, cm)
			local base = root.CFrame * CFrame.new(0, 0.8, 2.8)
			VFXLib.animate(T[2], function(a)
				if cm.PrimaryPart then
					cm:PivotTo(base * CFrame.Angles(0, a * a * 12, 0))
				end
			end)
		end
		for k = 1, 10 do
			task.delay(k * T[2] / 10, function()
				local p = (root.CFrame * CFrame.new((math.random() - 0.5) * 2, 1 + math.random() * 3, 2.8)).Position
				local crack = VFXLib.part({ Size = Vector3.new(0.08, 0.8 + math.random(), 0.08), CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.random() * 3), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0 })
				VFXLib.animate(T[2] - k * T[2] / 10 + 0.2, function(a)
					crack.Transparency = a * 0.5
				end, function()
					crack:Destroy()
				end)
			end)
		end
		CameraFX.shake(0.5, T[2])
	end)
	t0 = t0 + T[2]
	-- 3: whiteout; Made in Heaven gallops in from the light.
	task.delay(t0, function()
		whiteout(T[3] * 0.8)
		for _, m in ipairs(props) do
			m:Destroy()
		end
		props = {}
		local ok3, mih = pcall(TuskStandModels.build, ACT, 1)
		if ok3 and mih then
			mih.Parent = VFXLib.Folder
			table.insert(props, mih)
			local from = root.Position - fwd * 34 + Vector3.new(0, 1.5, 0)
			local to = root.Position - fwd * 3 + right * 1.5 + Vector3.new(0, 1.5, 0)
			VFXLib.animate(T[3] + T[4], function(a)
				if not mih.PrimaryPart then
					return
				end
				local k = math.min(1, a * (T[3] + T[4]) / T[3])
				local p = from:Lerp(to, 1 - (1 - k) * (1 - k))
				local rear = k >= 1 and math.sin(math.min(1, (a * (T[3] + T[4]) - T[3]) / 0.6) * math.pi) * 0.4 or 0
				local gallop = k < 1 and math.sin(a * 60) * 0.25 or 0
				mih:PivotTo(CFrame.lookAt(p + Vector3.new(0, gallop, 0), p + fwd) * CFrame.Angles(rear, 0, 0))
			end)
		end
		look.Brightness = 0.05
		look.TintColor = Color3.fromRGB(240, 250, 255)
	end)
	t0 = t0 + T[3]
	-- 4: the sun begins to race; rings of light.
	task.delay(t0, function()
		CameraFX.impactFrame(WHITE)
		timeLapse(T[4], 1.5)
		ring(feet + Vector3.new(0, 0.2, 0), 14, CYAN, 0.8, 0.5)
		task.delay(0.4, function()
			ring(feet + Vector3.new(0, 0.2, 0), 20, WHITE, 0.8, 0.4)
		end)
	end)
	return true
end
MadeInHeavenVFX.ascensionCutscene = ascensionCutscene

local function onWorld(kind, data)
	if kind ~= "Heaven" or typeof(data) ~= "table" then
		return
	end
	local character = data.Character
	if data.Phase == "Begin" and isMe(character) then
		screenText("MIHWords", "SAY THE FOURTEEN WORDS", "Stand still. If you're hit, the words break.", GREEN, 1.4, 0.3)
	elseif data.Phase == "Word" and typeof(character) == "Instance" then
		local root = Common.rootOf(character)
		if isMe(character) then
			screenText("MIHWords", tostring(data.Word), string.format("%d / %d", data.Index or 0, data.Count or 14), data.Index == data.Count and CYAN or WHITE, 0.9, 0.3)
		elseif root and nearMe(root.Position, 90) then
			label(character:FindFirstChild("Head"), tostring(data.Word), WHITE, 0.9, 220, Vector3.new(0, 3.5, 0))
		end
		if root then
			spiral(root.Position - Vector3.new(0, 2.9, 0), 3.5, 4 + (data.Index or 1) * 0.7, 0.9, (data.Index or 0) % 2 == 0 and GREEN or WHITE)
		end
	elseif data.Phase == "Broken" and isMe(character) then
		screenText("MIHWords", "THE WORDS WERE BROKEN", data.Reason == "Hit" and "You were hit. Say them again." or (data.Reason == "Moved" and "You stepped off the point. Say them again." or "Say them again."), Color3.fromRGB(240, 90, 90), 2.2, 0.3)
	elseif data.Phase == "Ascend" then
		if isMe(character) then
			if not ascensionCutscene(data) then
				screenText("MIHWords", "MADE IN HEAVEN", "Time accelerates", CYAN, 3, 0.3)
			end
		elseif nearMe(data.Position, 200) then
			local p = data.Position
			local pillar = VFXLib.part({ Size = Vector3.new(6, 300, 6), CFrame = CFrame.new(p + Vector3.new(0, 150, 0)), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.3 })
			VFXLib.animate(data.Time or 7.5, function(a)
				pillar.Transparency = 0.3 + 0.7 * a
			end, function()
				pillar:Destroy()
			end)
		end
	elseif data.Phase == "Awakened" and not isMe(character) and myAct() then
		screenText("MIHNews", string.upper(tostring(data.Name or "SOMEONE")) .. "'S STAND BECAME MADE IN HEAVEN", "Time is accelerating", CYAN, 3.5, 0.18)
	end
end
MadeInHeavenVFX.onWorld = onWorld

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
-- The sun streaking across the sky, leaving a trail (faster and faster).
local function sunStreak(center, time)
	local trail = {}
	local sun = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(16, 16, 16), Color = Color3.fromRGB(255, 240, 180), Material = Enum.Material.Neon, Transparency = 0 })
	sun.Shape = Enum.PartType.Ball
	local laps = 3
	local last
	VFXLib.animate(time, function(a)
		local ang = (a * a) * laps * math.pi * 2
		local p = center + Vector3.new(math.cos(ang) * 220, 120 + math.sin(ang) * 90, math.sin(ang) * 60 - 150)
		sun.CFrame = CFrame.new(p)
		if last and (p - last).Magnitude > 4 then
			local seg = VFXLib.part({ Size = Vector3.new(6, 6, (p - last).Magnitude), CFrame = CFrame.lookAt((p + last) / 2, p), Color = Color3.fromRGB(255, 220, 140), Material = Enum.Material.Neon, Transparency = 0.3 })
			table.insert(trail, seg)
			VFXLib.animate(0.6, function(b)
				seg.Transparency = 0.3 + 0.7 * b
			end, function()
				seg:Destroy()
			end)
		end
		last = p
	end, function()
		sun:Destroy()
	end)
end

-- Stars wheeling round the sky, then spiralling into one white point.
local function galaxy(center, time, collapseFrom)
	local stars = {}
	for k = 1, 60 do
		local s = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Color = k % 5 == 0 and CYAN or WHITE, Material = Enum.Material.Neon, Transparency = 1 })
		s.Shape = Enum.PartType.Ball
		stars[k] = { Part = s, R = 60 + (k % 12) * 14, A = k * 2.4, Y = 70 + (k % 7) * 18 }
	end
	VFXLib.animate(time, function(a)
		local collapse = a > collapseFrom and (a - collapseFrom) / (1 - collapseFrom) or 0
		for _, st in ipairs(stars) do
			local r = st.R * (1 - collapse * collapse)
			local ang = st.A + a * 6 + collapse * 8
			st.Part.CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * r, st.Y * (1 - collapse * 0.6), math.sin(ang) * r))
			st.Part.Transparency = math.min(1, 1 - math.min(1, a * 4) + collapse * 0.2)
		end
	end, function()
		for _, st in ipairs(stars) do
			st.Part:Destroy()
		end
	end)
end

-- Made in Heaven's afterimages racing round everyone it's holding.
local function raceRing(center, radius, time)
	local n = 0
	local step = 0.035
	local count = math.floor(time / step)
	for k = 1, count do
		task.delay(k * step, function()
			n = n + 1
			local ang = k * 0.55
			local p = center + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius)
			local g = VFXLib.part({ Size = Vector3.new(2.4, 5, 4), CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, math.cos(ang))), Color = k % 3 == 0 and CYAN or WHITE, Material = Enum.Material.Neon, Transparency = 0.45 })
			VFXLib.animate(0.35, function(b)
				g.Transparency = 0.45 + 0.55 * b
			end, function()
				g:Destroy()
			end)
		end)
	end
end

local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.MadeInHeavenUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local function dialPos()
		local d = stand and stand.Model and stand.Model:FindFirstChild("GaugeFace", true)
		return d and d.Position or (root.CFrame * CFrame.new(2.4, 2.6, 3)).Position
	end
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local fwd = root.CFrame.LookVector
	local right = root.CFrame.RightVector
	local centre = root.Position
	local T = { time * 0.18, time * 0.18, time * 0.22, time * 0.22, time * 0.2 }
	local ok = Cutscenes.play({
		-- 1. Pucci, close: "Made in Heaven!"
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3 + right * 0.8, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 + right * 0.6, h) or nil
		end, Time = T[1], FOV = { 44, 36 }, Title = "MADE IN HEAVEN", Color = CYAN },
		-- 2. The speed dial: the needle spinning up.
		{ From = function()
			local d = dialPos()
			return root.Parent and CFrame.lookAt(d + fwd * 2.4 + Vector3.new(0, 0.3, 0), d) or nil
		end, To = function()
			local d = dialPos()
			return root.Parent and CFrame.lookAt(d + fwd * 1.5 + Vector3.new(0, 0.2, 0), d) or nil
		end, Time = T[2], FOV = { 44, 32 } },
		-- 3. Looking up: the sun races round the sky, faster and faster.
		{ From = CFrame.lookAt(centre + Vector3.new(0, 1, 0), centre + Vector3.new(0, 120, -150)), To = CFrame.lookAt(centre + Vector3.new(0, 1.5, 0), centre + Vector3.new(0, 140, -110)), Time = T[3], FOV = { 75, 85 } },
		-- 4. Wide round him: everyone frozen, Made in Heaven a blur racing round them.
		{ From = CFrame.lookAt(centre + fwd * 26 + right * 10 + Vector3.new(0, 10, 0), centre), To = CFrame.lookAt(centre - fwd * 4 + right * 28 + Vector3.new(0, 14, 0), centre), Time = T[4], FOV = { 60, 66 } },
		-- 5. The end of the universe: the stars spiral in to a white point.
		{ From = CFrame.lookAt(centre + Vector3.new(0, 2, 0), centre + Vector3.new(0, 90, 1)), To = CFrame.lookAt(centre + Vector3.new(0, 4, 0), centre + Vector3.new(0, 60, 1)), Time = T[5], FOV = { 80, 50 }, Title = "UNIVERSE RESET", Subtitle = "TIME HAS REACHED ITS END", Color = CYAN },
	}, { Priority = 2, Skippable = true })
	if not ok then
		return false
	end
	-- 2: the needle (a local one over the dial), spinning up.
	task.delay(T[1], function()
		local needle = VFXLib.part({ Size = Vector3.new(0.05, 0.32, 0.04), Color = Color3.fromRGB(240, 60, 60), Material = Enum.Material.Neon, Transparency = 0 })
		local spin = 0
		VFXLib.animate(T[2] + 0.1, function(a)
			spin = spin + a * 1.4
			local d = dialPos()
			needle.CFrame = CFrame.lookAt(d + fwd * 0.12, d + fwd) * CFrame.Angles(0, 0, spin) * CFrame.new(0, 0.12, 0)
		end, function()
			needle:Destroy()
		end)
	end)
	-- 3: the sun streaking; stars come out behind it.
	task.delay(T[1] + T[2], function()
		sunStreak(centre, T[3] + T[4])
	end)
	galaxy(centre, time + 0.3, (T[1] + T[2] + T[3] + T[4]) / (time + 0.3))
	-- 4: afterimages racing round everyone.
	task.delay(T[1] + T[2] + T[3], function()
		raceRing(centre, 14, T[4])
		raceRing(centre, 22, T[4])
	end)
	-- 5: the whiteout as everything collapses.
	task.delay(T[1] + T[2] + T[3] + T[4] + T[5] * 0.5, function()
		whiteout(T[5] * 0.5 + 0.8)
	end)
	return true
end
MadeInHeavenVFX.ultCutscene = ultCutscene

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.75, 0.7, 0.85) * size, Color = WHITE, Transparency = 0.1 })
	local s = VFXLib.part({ Size = Vector3.new(0.3, 0.3, 2.4) * size, Color = CYAN, Material = Enum.Material.Neon, Transparency = 0.5 })
	VFXLib.animate(0.13, function(a)
		local p = from + dir * (a * 3.4)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		s.CFrame = cf * CFrame.new(0, 0, 1.4 * size)
		f.Transparency = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		s.Transparency = 0.5 + 0.5 * a
	end, function()
		f:Destroy()
		s:Destroy()
	end)
end

local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 1.2, -3.6), Duration = 0.22 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.2 + index * 0.05)
	for k = 0, 1 do
		fist((root.CFrame * CFrame.new((index + k) % 2 == 0 and -0.6 or 0.6, 0.7 + k * 0.3, -1.8)).Position, root.CFrame.LookVector, index == 4 and 1.5 or 1)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Blitz" and phase == "Streak" and data.From and data.To then
		afterimages(data.From, data.To, 10, WHITE)
		afterimages(data.From + Vector3.new(0, 0.2, 0), data.To, 5, CYAN)
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = CYAN, Color2 = WHITE, Duration = 0.16 })
			end
		end
		if isMe(character) then
			CameraFX.impactFrame(pal.Light)
		end
	elseif move == "Knives" and phase == "Throw" and character and root then
		TuskAnimation.play(character, "PUReach")
		local target = typeof(data.Target) == "Instance" and data.Target or nil
		local count = data.Count or 8
		for k = 1, count do
			task.delay((data.Windup or 0.2) + k * 0.05, function()
				local from = (root.CFrame * CFrame.new((k - count / 2) * 0.35, 1 + (k % 3) * 0.3, -1.4)).Position
				if target then
					knife(from, function()
						local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
						return tr and tr.Position
					end, 0.12)
				else
					knife(from, from + (data.Direction or root.CFrame.LookVector) * 50, 0.2)
				end
			end)
		end
		label(character:FindFirstChild("Head"), "ACCELERATED KNIVES", CYAN, 0.9, 220)
	elseif move == "Accel" and phase == "On" and character and root then
		TuskAnimation.play(character, "PUFog")
		label(character:FindFirstChild("Head"), "TIME ACCELERATION", CYAN, 1.2, 240)
		local time = data.Time or 6
		-- A clock ring round his feet, its hand sweeping, and speed lines.
		local rim = {}
		for k = 1, 12 do
			rim[k] = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 1.1), Color = k % 3 == 0 and WHITE or CYAN, Material = Enum.Material.Neon, Transparency = 0.3 })
		end
		local hand = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 2.6), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.2 })
		local nextLine = 0
		VFXLib.animate(time, function(a)
			local r = Common.rootOf(character)
			if not r then
				return
			end
			local c = r.Position - Vector3.new(0, 2.8, 0)
			local fade = a > 0.9 and (a - 0.9) / 0.1 or 0
			for k, p in ipairs(rim) do
				local a0, a1 = k / 12 * math.pi * 2, (k + 1) / 12 * math.pi * 2
				local p0 = c + Vector3.new(math.cos(a0) * 3, 0, math.sin(a0) * 3)
				local p1 = c + Vector3.new(math.cos(a1) * 3, 0, math.sin(a1) * 3)
				p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				p.Transparency = 0.3 + 0.7 * fade
			end
			local ha = a * time * 6
			hand.CFrame = CFrame.lookAt(c, c + Vector3.new(math.cos(ha), 0, math.sin(ha))) * CFrame.new(0, 0, -1.3)
			hand.Transparency = 0.2 + 0.8 * fade
			if os.clock() >= nextLine then
				nextLine = os.clock() + 0.05
				local p = r.Position + Vector3.new((math.random() - 0.5) * 3, (math.random() - 0.5) * 4, (math.random() - 0.5) * 3)
				local line = VFXLib.part({ Size = Vector3.new(0.06, 0.06, 3), CFrame = CFrame.lookAt(p, p - r.CFrame.LookVector), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.4 })
				VFXLib.animate(0.25, function(b)
					line.Transparency = 0.4 + 0.6 * b
				end, function()
					line:Destroy()
				end)
			end
		end, function()
			for _, p in ipairs(rim) do
				p:Destroy()
			end
			hand:Destroy()
		end)
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Accelerate" and character and root then
		TuskAnimation.play(character, "PUExtract")
		local time = data.Windup or 3
		if isMe(character) then
			ultCutscene(character, time)
		else
			label(character:FindFirstChild("Head"), "MADE IN HEAVEN!!", CYAN, 1.4, 280)
		end
		-- Everyone near: the sky races day-night-day.
		if isMe(character) or nearMe(data.Position, (data.Radius or 60) + 40) then
			timeLapse(time, 5)
		end
		for _, t in ipairs(data.Targets or {}) do
			if typeof(t) == "Instance" then
				label(t:FindFirstChild("Head"), "TIME IS ACCELERATING...", WHITE, time, 230)
			end
		end
	elseif data.Phase == "Reset" then
		local me = localPlayer and localPlayer.Character
		local hitMe = false
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 6, Rays = 12, Color = CYAN, Color2 = WHITE, Duration = 0.25 })
				if t == me then
					hitMe = true
				end
			end
		end
		if isMe(character) or hitMe or nearMe(data.Position, 100) then
			whiteout(1.2)
			screenText("MIHReset", "THE UNIVERSE HAS RESET", nil, CYAN, 2, 0.32)
			CameraFX.shake(0.8, 0.4)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepStance()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local want = character:GetAttribute("TuskAct") == ACT
			if want and not stanced[character] then
				stanced[character] = true
				TuskAnimation.hold(character, "PUStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "PUStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function MadeInHeavenVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local worldHooked = false
local slowTimer = 0
function MadeInHeavenVFX.step(dt)
	dt = dt or 1 / 60
	if not worldHooked then
		worldHooked = true
		local ok, WorldFX = pcall(Net.get, "WorldFX")
		if ok and WorldFX then
			WorldFX.OnClientEvent:Connect(onWorld)
		end
	end
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepPrompts()
	end
	stepBeacon()
end

return MadeInHeavenVFX
end

-- ======================================================================
-- MODULE: PucciVFX
-- ======================================================================
__modules["PucciVFX"] = function()
--[[
	TuskActVFX.PucciVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.PucciVFX)

	Client visuals for Enrico Pucci / WHITESNAKE. Blocky.
	  * Whitesnake (WhitesnakeStand) looms behind him with a pale aura;
	    Pucci stands with a hand on his hip, the other raised palm up
	  * WHITESNAKE COMBO: grey-lavender fists and a heavy finishing blow
	  * STAND DISC: Whitesnake's hand thrusts out; a shining DISC pops out
	    of their head and spins back into its hand; "NO STAND" hangs over
	    them while they can't use abilities
	  * MELTING FOG: pale lavender fog rolls out round him. Anyone melting
	    in it drips colour; if it's you, your view goes misty and runny
	  * COMMAND DISC: a disc flies into their head: a big "STOP." and they
	    turn pale, frozen
	  * DISC EXTRACTION (ultimate): a short cutscene for him (Whitesnake
	    close up over its victim; TuskConfig.Cutscenes.Whitesnake). Then TWO
	    discs burst out of their head (gold: Stand, silver: memory) and fly
	    to Whitesnake. Whoever lost them sees their view drain grey:
	    "YOUR MEMORIES WERE STOLEN"
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local WhitesnakeStand = __require("WhitesnakeStand")

local PucciVFX = {}
local ACT = 36
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, WhitesnakeStand.build, { Aura = WhitesnakeStand.Aura, AuraLight = WhitesnakeStand.AuraLight, Offset = WhitesnakeStand.Offset })

local LAVENDER = Color3.fromRGB(190, 180, 230)
local PALE = Color3.fromRGB(236, 232, 250)
local GOLD = Color3.fromRGB(230, 180, 70)
local SILVER = Color3.fromRGB(214, 222, 236)
local FOG = Color3.fromRGB(226, 220, 244)

local stanced = {}
local lastUltCut
local mistUntil = 0 -- (your view is misty from the fog until then)

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function isLocalTarget(target)
	return typeof(target) == "Instance" and Players:GetPlayerFromCharacter(target) == localPlayer
end

local function label(adornee, text, color, duration, size, offset, stay)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 240, (size or 240) / 5)
	bb.StudsOffset = offset or Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	local base = bb.StudsOffset
	VFXLib.animate(duration or 1.2, function(a)
		if not stay then
			bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		end
		local fade = stay and (a > 0.85 and (a - 0.85) / 0.15 or 0) or math.max(0, a * 1.6 - 0.6)
		t.TextTransparency = fade
		t.TextStrokeTransparency = 0.1 + 0.9 * fade
	end, function()
		bb:Destroy()
	end)
end

local function headPos(model)
	local h = model and model.Parent and (model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart"))
	return h and h.Position or nil
end

-- Whitesnake's left hand (where the discs go), or near Pucci.
local function standHand(character)
	local stand = TuskStand.get(character)
	local arm = stand and stand.Model and stand.Model:FindFirstChild("ArmL")
	local hand = arm and arm:FindFirstChild("Hand", true)
	if hand then
		return hand.Position
	end
	local root = Common.rootOf(character)
	return root and (root.CFrame * CFrame.new(-1.2, 1.5, 1)).Position or nil
end

-- A shining disc flying from one (moving) point to another, spinning.
local function flyDisc(from, to, time, color)
	local disc = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 1.1, 1.1), Color = color or SILVER, Material = Enum.Material.Neon, Transparency = 0.05 })
	disc.Shape = Enum.PartType.Cylinder
	local hole = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 0.25, 0.25), Color = Color3.fromRGB(40, 40, 50), Transparency = 0 })
	hole.Shape = Enum.PartType.Cylinder
	local function get(v)
		return type(v) == "function" and v() or v
	end
	local last0, last1
	VFXLib.animate(time, function(a)
		local p0, p1 = get(from) or last0, get(to) or last1
		if not p0 or not p1 then
			return
		end
		last0, last1 = p0, p1
		local p = p0:Lerp(p1, a) + Vector3.new(0, math.sin(a * math.pi) * 2, 0)
		local cf = CFrame.new(p) * CFrame.Angles(0, a * 20, math.pi / 2 + a * 4)
		disc.CFrame = cf
		hole.CFrame = cf
	end, function()
		disc:Destroy()
		hole:Destroy()
	end)
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.9) * size, Color = LAVENDER, Transparency = 0.1 })
	local band = VFXLib.part({ Size = Vector3.new(0.84, 0.79, 0.4) * size, Color = Color3.fromRGB(26, 22, 36), Transparency = 0.1 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		band.CFrame = cf * CFrame.new(0, 0, 0.6 * size)
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		band.Transparency = t
	end, function()
		f:Destroy()
		band:Destroy()
	end)
end

-- Drips of melting colour running off someone.
local function drips(target, count)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	for _ = 1, count do
		local start = tr.Position + Vector3.new((math.random() - 0.5) * 1.8, 1 + math.random() * 1.5, (math.random() - 0.5) * 1)
		local d = VFXLib.part({ Size = Vector3.new(0.18, 0.4, 0.18), CFrame = CFrame.new(start), Color = math.random() < 0.5 and LAVENDER or Color3.fromRGB(240, 170, 220), Transparency = 0.2 })
		VFXLib.animate(0.6, function(a)
			d.CFrame = CFrame.new(start - Vector3.new(0, a * a * 3, 0))
			d.Size = Vector3.new(0.18, 0.4 + a * 0.6, 0.18)
			d.Transparency = 0.2 + 0.8 * a
		end, function()
			d:Destroy()
		end)
	end
end

-- Your view goes misty and runny while you're melting.
local mistGui
local function mist(seconds)
	mistUntil = math.max(mistUntil, os.clock() + seconds)
	if mistGui then
		return
	end
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "WhitesnakeMist"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 36
	local veil = Instance.new("Frame")
	veil.BorderSizePixel = 0
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = FOG
	veil.BackgroundTransparency = 1
	veil.Parent = gui
	local runs = {}
	for k = 1, 8 do
		local r = Instance.new("Frame")
		r.BorderSizePixel = 0
		r.Size = UDim2.fromScale(0.03, 0.2)
		r.Position = UDim2.fromScale(k / 9, 0)
		r.BackgroundColor3 = k % 2 == 0 and LAVENDER or Color3.fromRGB(240, 180, 220)
		r.BackgroundTransparency = 1
		r.Parent = gui
		runs[k] = { Frame = r, Speed = 0.1 + math.random() * 0.15 }
	end
	gui.Parent = pg
	mistGui = gui
	local t0 = os.clock()
	local job
	job = VFXLib.animate(60, function()
		local left = mistUntil - os.clock()
		local k = math.clamp(left / 0.4, 0, 1)
		veil.BackgroundTransparency = 1 - 0.45 * k
		for _, r in ipairs(runs) do
			local len = ((os.clock() - t0) * r.Speed) % 0.6 + 0.1
			r.Frame.Size = UDim2.fromScale(0.03, len)
			r.Frame.BackgroundTransparency = 1 - 0.5 * k
		end
		if left <= 0 and job then
			VFXLib.cancel(job)
			gui:Destroy()
			if mistGui == gui then
				mistGui = nil
			end
		end
	end, function()
		gui:Destroy()
		if mistGui == gui then
			mistGui = nil
		end
	end)
end

local function drain(time, text)
	local lighting = game:GetService("Lighting")
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "WhitesnakeDrain"
	cc.Parent = lighting
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui, words
	if pg and text then
		gui = Instance.new("ScreenGui")
		gui.Name = "WhitesnakeStolen"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 37
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, 0.3)
		t.Size = UDim2.fromScale(0.7, 0.07)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.Text = text
		t.TextColor3 = PALE
		t.TextStrokeTransparency = 0.2
		t.Parent = gui
		words = t
		gui.Parent = pg
	end
	VFXLib.animate(time, function(a)
		local k = a < 0.08 and a / 0.08 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.Saturation = -0.8 * k
		cc.Contrast = 0.1 * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(220, 214, 240), k)
		if words then
			words.TextTransparency = a > 0.3 and math.min(1, (a - 0.3) / 0.2) or 0
			words.TextStrokeTransparency = words.TextTransparency
		end
	end, function()
		cc:Destroy()
		if gui then
			gui:Destroy()
		end
	end)
end

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, target, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.Whitesnake == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local function wsHead()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.6, 2.8)).Position
	end
	local function shot(a)
		local h = wsHead()
		local t = headPos(target) or (root.Position + root.CFrame.LookVector * 8)
		-- Low, beside the victim, looking up at Whitesnake over them.
		local side = root.CFrame.RightVector
		return CFrame.lookAt(t + side * (2.4 - a * 0.6) - root.CFrame.LookVector * (-1.5) - Vector3.new(0, 1.2, 0), h:Lerp(t, 0.3))
	end
	return Cutscenes.play({
		{ From = function()
			return root.Parent and shot(0) or nil
		end, To = function()
			return root.Parent and shot(1) or nil
		end, Time = time, FOV = { 52, 42 }, Title = "DISC EXTRACTION", Subtitle = "WHITESNAKE", Color = LAVENDER },
	}, { Priority = 2, Skippable = true })
end
PucciVFX.ultCutscene = ultCutscene

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	fist((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, root.CFrame.LookVector, index == 4 and 1.6 or 1.1)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	local move, phase = data.Move, data.Phase
	if (move == "StandDisc" or move == "Command") and phase == "Wind" and character then
		TuskAnimation.play(character, move == "Command" and "PUCommand" or "PUReach")
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 1, -4), Duration = (data.Windup or 0.3) + 0.35 })
	elseif phase == "Miss" and data.Position then
		VFXLib.burst(data.Position, { Count = 6, Color = LAVENDER, Speed = 8, Lifetime = 0.3 })
	elseif move == "StandDisc" and phase == "Pull" and target then
		flyDisc(function()
			return headPos(target)
		end, function()
			return standHand(character)
		end, 0.5, GOLD)
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1.5, 0), { Size = 3.6, Rays = 8, Color = LAVENDER, Color2 = GOLD, Duration = 0.18 })
		end
		if character then
			label(character:FindFirstChild("Head"), "STAND DISC!", GOLD, 0.9, 200)
		end
		label(target:FindFirstChild("Head"), "NO STAND", PALE, data.Time or 4, 170, Vector3.new(0, 3.2, 0), true)
		if isMe(character) or isLocalTarget(target) then
			CameraFX.impactFrame(pal.Light)
		end
	elseif move == "Fog" then
		if phase == "Spread" and data.Position and character then
			TuskAnimation.play(character, "PUFog")
			label(character:FindFirstChild("Head"), "MELTING FOG", LAVENDER, 1.0, 200)
			local c, r, time = data.Position, data.Radius or 16, data.Time or 5
			local puffs = {}
			for k = 1, 22 do
				local a = k / 22 * math.pi * 2
				local dist = r * (0.25 + (k % 4) * 0.22)
				local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (4 + (k % 3) * 1.5), Color = k % 3 == 0 and LAVENDER or FOG, Transparency = 1 })
				p.Shape = Enum.PartType.Ball
				puffs[k] = { Part = p, At = c + Vector3.new(math.cos(a) * dist, -1.5 + (k % 2), math.sin(a) * dist), Drift = a }
			end
			VFXLib.animate(time, function(a)
				local grow = math.min(1, a * 5)
				local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
				for _, q in ipairs(puffs) do
					q.Part.CFrame = CFrame.new(q.At + Vector3.new(math.cos(q.Drift + a * 3), 0, math.sin(q.Drift + a * 3)) * 0.8)
					q.Part.Transparency = math.min(1, 1 - 0.55 * grow + 0.55 * fadeOut)
				end
			end, function()
				for _, q in ipairs(puffs) do
					q.Part:Destroy()
				end
			end)
		elseif phase == "Melt" then
			for _, t in ipairs(data.Targets or {}) do
				if typeof(t) == "Instance" then
					drips(t, 3)
					if isLocalTarget(t) then
						mist((data.Time or 0.6) + 0.1)
					end
				end
			end
		end
	elseif move == "Command" and phase == "Insert" and target then
		flyDisc(function()
			return standHand(character)
		end, function()
			return headPos(target)
		end, 0.3, SILVER)
		label(target:FindFirstChild("Head"), "STOP.", PALE, data.Time or 1.8, 240, Vector3.new(0, 3.4, 0), true)
		local hl = Instance.new("Highlight")
		hl.FillColor = PALE
		hl.FillTransparency = 0.5
		hl.OutlineColor = LAVENDER
		hl.Adornee = target
		hl.Parent = VFXLib.Folder
		task.delay(data.Time or 1.8, function()
			hl:Destroy()
		end)
		if isLocalTarget(target) then
			CameraFX.impactFrame(PALE)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	if data.Phase == "Seize" and character and root then
		TuskAnimation.play(character, "PUExtract")
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.2, -4.5), Duration = (data.Windup or 0.8) + 0.4 })
		if isMe(character) then
			ultCutscene(character, target, data.Windup or 0.8)
		else
			label(character:FindFirstChild("Head"), "WHITESNAKE!", LAVENDER, 1.2, 260)
		end
		if target then
			drips(target, 8)
		end
	elseif data.Phase == "Extract" and target then
		-- Two discs: the Stand (gold) and the memory (silver).
		for k, color in ipairs({ GOLD, SILVER }) do
			task.delay((k - 1) * 0.12, function()
				flyDisc(function()
					return headPos(target)
				end, function()
					return standHand(character)
				end, 0.6, color)
			end)
		end
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1.5, 0), { Size = 6, Rays = 12, Color = LAVENDER, Color2 = GOLD, Duration = 0.25 })
			CameraFX.shakeAt(tr.Position, 0.8, 50)
		end
		label(target:FindFirstChild("Head"), "NO STAND · NO MEMORY", PALE, data.Time or 8, 260, Vector3.new(0, 3.2, 0), true)
		if isLocalTarget(target) then
			drain(data.Time or 8, "YOUR MEMORIES WERE STOLEN")
			CameraFX.impactFrame(PALE)
		elseif isMe(character) then
			CameraFX.impactFrame(pal.Light)
			label(character:FindFirstChild("Head"), "DISC EXTRACTION", GOLD, 1.4, 280)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepStance()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local want = character:GetAttribute("TuskAct") == ACT
			if want and not stanced[character] then
				stanced[character] = true
				TuskAnimation.hold(character, "PUStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "PUStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function PucciVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function PucciVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return PucciVFX
end

-- ======================================================================
-- MODULE: WhitesnakeStand
-- ======================================================================
__modules["WhitesnakeStand"] = function()
--[[
	TuskActVFX.WhitesnakeStand  (StarterPlayerScripts.SpinClient.TuskActVFX.WhitesnakeStand)

	WHITESNAKE (Enrico Pucci, Part 6), blocky, matched to the art:
	  * a big, muscular GREY-LAVENDER body written all over with the
	    letters of DNA (A, T, G, C) in darker lines
	  * a black open VEST down the chest and back studded with gold, a
	    black COLLAR with gold spikes, a black belt with gold studs
	  * a black helmet crowned with tall black SPIKES, a black MASK band
	    over its eyes (pale slits), a grey lower face, dark lips
	  * black wristbands; GOLD CLAWS on its fingertips; a shining DISC in
	    one hand; black boots with gold studs
	Registered with TuskStandModels by PucciVFX, so TuskStand floats it
	behind him with a pale aura.
]]

local WhitesnakeStand = {}

local SKIN = Color3.fromRGB(178, 174, 202)
local SKIN_SHADE = Color3.fromRGB(132, 128, 160)
local LETTER = Color3.fromRGB(110, 106, 140)
local BLACK = Color3.fromRGB(26, 22, 36)
local BLACK_LIGHT = Color3.fromRGB(52, 46, 66)
local GOLD = Color3.fromRGB(222, 176, 70)
local FACE = Color3.fromRGB(206, 204, 222)
local EYE = Color3.fromRGB(240, 240, 250)
local DISC = Color3.fromRGB(210, 220, 235)

WhitesnakeStand.Aura = Color3.fromRGB(200, 196, 230)
WhitesnakeStand.AuraLight = Color3.fromRGB(240, 236, 255)
WhitesnakeStand.Offset = CFrame.new(2.2, 1.6, 2.8)

local function newPart(model, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Parent = model
	return p
end

local function box(model, parent, name, size, color, cf, material)
	local p = newPart(model, name, size, color, material)
	local w = Instance.new("Weld")
	w.Part0 = parent
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = parent.CFrame * cf
	return p, w
end

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- The DNA letters written over a part's faces.
local LETTERS = "A T G C T A G C A T C G\nG C A T G A T C C G T A\nT A C G A T G C T A G C\nC G T A C T A G G C A T"
local function dna(part, faces)
	for _, face in ipairs(faces) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DNA"
		gui.Face = face
		gui.CanvasSize = Vector2.new(200, 200)
		gui.LightInfluence = 1
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Text = LETTERS
		t.TextColor3 = LETTER
		t.TextTransparency = 0.25
		t.Rotation = 0
		t.Parent = gui
		gui.Parent = part
	end
end

local ALL = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }

local function studs(model, parent, cf, count, gap, d)
	for k = 0, count - 1 do
		ball(model, parent, "Stud", d, GOLD, cf * CFrame.new(0, -k * gap, 0), Enum.Material.Metal)
	end
end

function WhitesnakeStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "Whitesnake"
	local rig = { Joints = {} }

	-- A broad, muscular chest written with DNA letters.
	local tsize = Vector3.new(2.3, 1.95, 1.15) * s
	local torso = newPart(model, "Body", tsize, SKIN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	dna(torso, ALL)
	local front = -tsize.Z / 2
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "PecLine", Vector3.new(0.75, 0.05, 0.04) * s, SKIN_SHADE, CFrame.new(side * 0.42 * s, 0.05 * s, front - 0.02 * s) * CFrame.Angles(0, 0, side * 0.12))
		-- The black open vest: a panel down each side of the chest and back,
		-- gold studs down its edge.
		box(model, torso, "Vest", Vector3.new(0.7, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.82 * s, 0, front - 0.04 * s))
		box(model, torso, "VestBack", Vector3.new(0.95, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.68 * s, 0, -front + 0.04 * s))
		box(model, torso, "VestSide", Vector3.new(0.06, 1.97, tsize.Z / s + 0.08) * s, BLACK, CFrame.new(side * (tsize.X / 2 + 0.03 * s), 0, 0))
		studs(model, torso, CFrame.new(side * 0.5 * s, 0.75 * s, front - 0.09 * s), 5, 0.36 * s, 0.1 * s)
	end
	box(model, torso, "AbLine", Vector3.new(0.05, 0.9, 0.04) * s, SKIN_SHADE, CFrame.new(0, -0.45 * s, front - 0.02 * s))
	-- The waist, a black studded belt, black trunks.
	local waist = box(model, torso, "Waist", Vector3.new(1.65, 0.7, 0.95) * s, SKIN, CFrame.new(0, -1.3 * s, 0))
	dna(waist, { Enum.NormalId.Front, Enum.NormalId.Back })
	box(model, torso, "Belt", Vector3.new(1.75, 0.22, 1.02) * s, BLACK, CFrame.new(0, -1.62 * s, 0))
	for k = -3, 3 do
		ball(model, torso, "Stud", 0.09 * s, GOLD, CFrame.new(k * 0.24 * s, -1.62 * s, -0.53 * s), Enum.Material.Metal)
	end
	box(model, torso, "Trunks", Vector3.new(1.7, 0.5, 1.0) * s, BLACK_LIGHT, CFrame.new(0, -1.95 * s, 0))
	-- The black collar with gold spikes.
	box(model, torso, "Neck", Vector3.new(0.6, 0.4, 0.6) * s, SKIN_SHADE, CFrame.new(0, 1.12 * s, 0))
	box(model, torso, "Collar", Vector3.new(1.0, 0.24, 0.85) * s, BLACK, CFrame.new(0, 1.0 * s, 0))
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		box(model, torso, "CollarSpike", Vector3.new(0.08, 0.22, 0.08) * s, GOLD, CFrame.new(math.cos(a) * 0.48 * s, 1.0 * s, math.sin(a) * 0.4 * s) * CFrame.Angles(math.sin(a) * 1.2, 0, -math.cos(a) * 1.2), Enum.Material.Metal)
	end
	-- Rounded shoulders.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.95, 0.85, 0.95) * s, SKIN, CFrame.new(side * 1.3 * s, 0.68 * s, 0))
	end

	-- The head: a black helmet crowned with tall spikes, a black mask
	-- band over pale slit eyes, a grey lower face.
	local hs = s * 1.2
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.8, 1.0, 0.88) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, FACE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Helmet", Vector3.new(0.84, 0.6, 0.92) * hs, BLACK, CFrame.new(0, 0.24 * hs, 0.01 * hs))
	box(model, head, "Mask", Vector3.new(0.78, 0.2, 0.1) * hs, BLACK, CFrame.new(0, 0.06 * hs, hf + 0.05 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.05, 0.05) * hs, EYE, CFrame.new(side * 0.15 * hs, 0.06 * hs, hf - 0.01 * hs) * CFrame.Angles(0, 0, side * -0.15), Enum.Material.Neon)
	end
	box(model, head, "Lips", Vector3.new(0.18, 0.05, 0.04) * hs, BLACK_LIGHT, CFrame.new(0, -0.27 * hs, hf + 0.02 * hs))
	box(model, head, "NoseLine", Vector3.new(0.03, 0.14, 0.04) * hs, SKIN_SHADE, CFrame.new(0, -0.08 * hs, hf + 0.01 * hs))
	-- The crown of spikes, tallest in the middle.
	for k = -2, 2 do
		local tall = 0.75 - math.abs(k) * 0.12
		box(model, head, "CrownSpike", Vector3.new(0.12, tall, 0.12) * hs, BLACK, CFrame.new(k * 0.16 * hs, (0.5 + tall / 2) * hs, -0.1 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
		box(model, head, "CrownTip", Vector3.new(0.07, 0.12, 0.07) * hs, BLACK_LIGHT, CFrame.new(k * 0.16 * hs - k * 0.012 * hs * tall * 8, (0.5 + tall + 0.04) * hs, -0.14 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
	end

	-- Big DNA-lettered arms: black wristbands, gold claws, a disc in the left hand.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.5 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.75, 2.2, 0.75) * s
		local arm, weld = box(model, torso, a[1], asize, SKIN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		dna(arm, ALL)
		box(model, arm, "Wristband", Vector3.new(0.82, 0.45, 0.82) * s, BLACK, CFrame.new(0, -0.85 * s, 0))
		local hand = box(model, arm, "Hand", Vector3.new(0.68, 0.58, 0.6) * s, SKIN, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			local finger = box(model, hand, "Finger", Vector3.new(0.13, 0.32, 0.13) * s, SKIN, CFrame.new(f * 0.16 * s, -0.42 * s, -0.08 * s))
			box(model, finger, "Claw", Vector3.new(0.09, 0.14, 0.09) * s, GOLD, CFrame.new(0, -0.2 * s, -0.02 * s) * CFrame.Angles(0, math.pi / 4, 0), Enum.Material.Metal)
		end
		if a[1] == "ArmL" then
			local disc = box(model, hand, "Disc", Vector3.new(0.05, 0.75, 0.75) * s, DISC, CFrame.new(0.05 * s, -0.4 * s, -0.25 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Glass)
			disc.Shape = Enum.PartType.Cylinder
			disc.Reflectance = 0.4
		else
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- DNA-lettered legs, black boots strapped with gold studs.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.5 * s, -2.2 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.8, 2.5, 0.8) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, SKIN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		dna(leg, ALL)
		egg(model, leg, "Knee", Vector3.new(0.6, 0.5, 0.25) * s, SKIN_SHADE, CFrame.new(0, 0.05 * s, -0.42 * s))
		box(model, leg, "Boot", Vector3.new(0.86, 0.8, 0.92) * s, BLACK, CFrame.new(0, -1.0 * s, -0.04 * s))
		box(model, leg, "BootStrap", Vector3.new(0.88, 0.1, 0.94) * s, BLACK_LIGHT, CFrame.new(0, -0.8 * s, -0.04 * s))
		ball(model, leg, "Stud", 0.1 * s, GOLD, CFrame.new(side * 0.44 * s, -0.8 * s, -0.04 * s), Enum.Material.Metal)
		box(model, leg, "Toe", Vector3.new(0.74, 0.3, 0.4) * s, BLACK, CFrame.new(0, -1.25 * s, -0.55 * s))
	end
	return model, rig
end

return WhitesnakeStand
end
end
