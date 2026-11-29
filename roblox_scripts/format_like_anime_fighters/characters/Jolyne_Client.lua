--[[
	Jolyne_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Jolyne Cujoh (Part 6): Stone Free.
	Its other half is Jolyne_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "jolyne" or __expect.Side ~= "client") then
		error("this is the code for Jolyne_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Jolyne_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: JolyneVFX
-- ======================================================================
__modules["JolyneVFX"] = function()
--[[
	TuskActVFX.JolyneVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.JolyneVFX)

	Client visuals for Jolyne Cujoh / STONE FREE. Blocky.
	  * Stone Free (StoneFreeStand) floats behind her with a blue aura;
	    Jolyne stands in a boxer's guard
	  * STONE FREE COMBO: blue fists ("ORA"); the 4th is a string lash
	    whipping out in front of her
	  * STRING LASSO: a glowing string shoots from her hand. It hooks
	    someone and reels them in (then "ORA!"), or catches a wall and
	    pulls her along it, or falls slack
	  * STRING WEB: strands spread out across the ground in a web (spokes
	    and rings); anyone caught gets coils wrapped round them
	  * UNRAVEL: she comes apart: her body goes see-through and a bundle of
	    strings whips to where she reforms; everyone she passed is wound up
	  * ORA ORA STRING RUSH (ultimate): a short cutscene for her (Stone
	    Free's visor close up, then strings shooting at the target;
	    TuskConfig.Cutscenes.StoneFree), strings wrap the target and reel
	    them in, a storm of fists, "ORA ORA ORA", and a last "ORA!!"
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
local StoneFreeStand = __require("StoneFreeStand")

local JolyneVFX = {}
local ACT = 34
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, StoneFreeStand.build, { Aura = StoneFreeStand.Aura, AuraLight = StoneFreeStand.AuraLight, Offset = StoneFreeStand.Offset })

local BLUE = Color3.fromRGB(120, 190, 240)
local STRING = Color3.fromRGB(170, 225, 255)
local NAVY = Color3.fromRGB(34, 52, 104)
local WHITE = Color3.fromRGB(245, 250, 255)

local stanced = {}
local lastUltCut

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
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

-- Where her string comes from: her right hand (or her root).
local function handPos(character)
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if hand then
		return (hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)).Position
	end
	local root = Common.rootOf(character)
	return root and (root.CFrame * CFrame.new(0.8, 0.2, -1)).Position or nil
end

local function rootPos(model)
	local r = model and model.Parent and model:FindFirstChild("HumanoidRootPart")
	return r and r.Position or nil
end

-- A glowing string between two (moving) points for `time` seconds.
-- `from`/`to` are Vector3s or functions; `grow` = the share of the time it
-- spends shooting out; `sag` makes it hang slack.
local function stringLine(from, to, time, opts)
	opts = opts or {}
	local function get(v)
		if type(v) == "function" then
			return v()
		end
		return v
	end
	local segs = opts.Segments or 6
	local parts = {}
	for k = 1, segs do
		parts[k] = VFXLib.part({ Size = Vector3.new(0.09, 0.09, 1), Color = opts.Color or STRING, Material = Enum.Material.Neon, Transparency = 0.1 })
	end
	local last = {}
	VFXLib.animate(time, function(a)
		local p0, p1 = get(from) or last[1], get(to) or last[2]
		if not p0 or not p1 then
			return
		end
		last[1], last[2] = p0, p1
		local reach = opts.Grow and math.min(1, a / opts.Grow) or 1
		if opts.Retract and a > 1 - opts.Retract then
			reach = math.max(0, (1 - a) / opts.Retract)
		end
		local tip = p0:Lerp(p1, reach)
		local sag = (opts.Sag or 0) * (1 - reach * 0.6)
		local prev = p0
		for k = 1, segs do
			local t = k / segs
			local p = p0:Lerp(tip, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
			local len = (p - prev).Magnitude
			if len > 0.01 then
				parts[k].Size = Vector3.new(0.09, 0.09, len + 0.05)
				parts[k].CFrame = CFrame.lookAt((p + prev) / 2, p)
			end
			parts[k].Transparency = (opts.FadeOut and a > 0.8) and 0.1 + (a - 0.8) / 0.2 * 0.9 or 0.1
			prev = p
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

-- Coils of string wound round someone, following them.
local function coils(target, time)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	local rings = {}
	for ring = 1, 3 do
		for k = 1, 8 do
			table.insert(rings, { Part = VFXLib.part({ Size = Vector3.new(0.1, 0.1, 1.05), Color = ring == 2 and BLUE or STRING, Material = Enum.Material.Neon, Transparency = 0.15 }), Ring = ring, K = k })
		end
	end
	VFXLib.animate(time, function(a)
		if not tr.Parent then
			return
		end
		local wind = math.min(1, a * 5)
		for _, r in ipairs(rings) do
			local ang = (r.K / 8) * math.pi * 2 + a * 2
			local y = (r.Ring - 2) * 0.9
			local rad = 1.35 * (1.4 - 0.4 * wind)
			local cf = tr.CFrame * CFrame.new(0, y, 0) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -rad) * CFrame.Angles(0.15 * (r.Ring - 2), math.pi / 2, 0)
			r.Part.CFrame = cf
			r.Part.Transparency = a > 0.85 and 0.15 + (a - 0.85) / 0.15 * 0.85 or 0.15
		end
	end, function()
		for _, r in ipairs(rings) do
			r.Part:Destroy()
		end
	end)
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.75, 0.7, 0.85) * size, Color = Color3.fromRGB(226, 236, 246), Transparency = 0.1 })
	local cuff = VFXLib.part({ Size = Vector3.new(0.78, 0.72, 0.4) * size, Color = BLUE, Transparency = 0.1 })
	local band = VFXLib.part({ Size = Vector3.new(0.8, 0.12, 0.42) * size, Color = NAVY, Transparency = 0.1 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		cuff.CFrame = cf * CFrame.new(0, 0, 0.55 * size)
		band.CFrame = cuff.CFrame
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		cuff.Transparency = t
		band.Transparency = t
	end, function()
		f:Destroy()
		cuff:Destroy()
		band:Destroy()
	end)
end

local function fade(character, amount)
	local function each(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = amount
			end
		end
	end
	each(character)
	local stand = TuskStand.get(character)
	if stand and stand.Model then
		each(stand.Model)
	end
end

---------------------------------------------------------------------------
-- The ultimate's cutscene (for her)
---------------------------------------------------------------------------
local function ultCutscene(character, target, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.StoneFree == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local function sfHead()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.2, 2.6)).Position
	end
	local half = time / 2
	local ok = Cutscenes.play({
		-- 1. Stone Free's visor, close, pushing in.
		{ From = function()
			local h = sfHead()
			return root.Parent and CFrame.lookAt(h + root.CFrame.LookVector * 3.2 - root.CFrame.RightVector * 0.6 - Vector3.new(0, 0.4, 0), h) or nil
		end, To = function()
			local h = sfHead()
			return root.Parent and CFrame.lookAt(h + root.CFrame.LookVector * 2.2 - root.CFrame.RightVector * 0.4 - Vector3.new(0, 0.3, 0), h) or nil
		end, Time = half, FOV = { 44, 36 }, Title = "STONE FREE", Color = BLUE },
		-- 2. Over her shoulder as the strings shoot at them.
		{ From = function()
			local t = rootPos(target) or (root.Position + root.CFrame.LookVector * 10)
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 4 + root.CFrame.RightVector * 1.8 + Vector3.new(0, 2.2, 0), t) or nil
		end, To = function()
			local t = rootPos(target) or (root.Position + root.CFrame.LookVector * 10)
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 3 + root.CFrame.RightVector * 1.4 + Vector3.new(0, 1.8, 0), t) or nil
		end, Time = half, FOV = { 50, 58 }, Title = "ORA ORA STRING RUSH", Subtitle = "STONE FREE", Color = BLUE },
	}, { Priority = 2, Skippable = true })
	if not ok then
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(-1.0, 1.2, -1.2), Duration = time + 0.2 })
	return true
end
JolyneVFX.ultCutscene = ultCutscene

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
	TuskAnimation.play(character, "JL_M1_" .. math.clamp(index, 1, 4))
	VFXLib.sound(sounds.Swing, root, 0.5, 1.05 + index * 0.05)
	local look = root.CFrame.LookVector
	if index == 4 then
		-- The string lash: whipped out in front of her.
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0.5, 0.9, -3.6), Duration = 0.3 })
		local from = handPos(character)
		if from then
			stringLine(from, root.Position + look * 8 + Vector3.new(0, 0.6, 0), 0.32, { Grow = 0.4, Retract = 0.35, Sag = 0.8 })
		end
		label(character:FindFirstChild("Head"), "ORA!", BLUE, 0.7, 150)
	else
		TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.5 or 0.5, 0.9, -3.2), Duration = 0.26 })
		fist((root.CFrame * CFrame.new(index % 2 == 0 and -0.5 or 0.5, 0.8, -1.8)).Position, look, 1.05)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Lasso" then
		if phase == "Wind" and character then
			TuskAnimation.play(character, "JLLasso")
		elseif phase == "Hook" and typeof(data.Target) == "Instance" then
			local target = data.Target
			local t = (data.PullTime or 0.4) + 0.15
			stringLine(function()
				return handPos(character)
			end, function()
				local p = rootPos(target)
				return p and p + Vector3.new(0, 0.5, 0)
			end, t, { Grow = 0.25 })
			coils(target, t)
			label(target:FindFirstChild("Head"), "HOOKED!", STRING, 0.9, 180)
			if isMe(character) then
				CameraFX.impactFrame(pal.Light)
			end
		elseif phase == "Ora" and typeof(data.Target) == "Instance" then
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if character then
				TuskAnimation.play(character, "JL_M1_1")
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0.4, 0.9, -3.4), Duration = 0.3 })
				label(character:FindFirstChild("Head"), "ORA!", BLUE, 0.8, 170)
			end
			if tr then
				TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 0.8, 0), { Size = 3.6, Rays = 8, Color = BLUE, Color2 = WHITE, Duration = 0.18 })
				CameraFX.shakeAt(tr.Position, 0.5, 40)
			end
		elseif phase == "Zip" and data.To then
			stringLine(function()
				return handPos(character)
			end, data.To, (data.Time or 0.35) + 0.1, { Grow = 0.25 })
			VFXLib.burst(data.To, { Count = 8, Color = STRING, Speed = 8, Lifetime = 0.3 })
		elseif phase == "Miss" and data.From and data.To then
			stringLine(function()
				return handPos(character)
			end, data.To + Vector3.new(0, 0.5, 0), 0.5, { Grow = 0.35, Retract = 0.4, Sag = 1.5 })
		end
	elseif move == "Web" then
		if phase == "Wind" and character then
			TuskAnimation.play(character, "JLWeb")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.2, -3), Duration = (data.Windup or 0.3) + 0.3 })
		elseif phase == "Spread" and data.Position then
			local c, r, time = data.Position + Vector3.new(0, 0.12, 0), data.Radius or 9, data.Time or 5
			-- Spokes out from the middle, then rings joining them.
			local spokes = 10
			for k = 1, spokes do
				local a = k / spokes * math.pi * 2
				local tip = c + Vector3.new(math.cos(a), 0, math.sin(a)) * r
				stringLine(c, tip, time, { Grow = 0.06, FadeOut = true, Segments = 3 })
			end
			for ring = 1, 3 do
				local rr = r * ring / 3
				for k = 1, spokes do
					local a0, a1 = k / spokes * math.pi * 2, (k + 1) / spokes * math.pi * 2
					local p0 = c + Vector3.new(math.cos(a0), 0, math.sin(a0)) * rr
					local p1 = c + Vector3.new(math.cos(a1), 0, math.sin(a1)) * rr
					task.delay(0.05 + ring * 0.05, function()
						stringLine(p0, p1, time - 0.1 - ring * 0.05, { Grow = 0.05, FadeOut = true, Segments = 1, Color = ring == 2 and BLUE or STRING })
					end)
				end
			end
			if root and character and isMe(character) then
				label(character:FindFirstChild("Head"), "STRING WEB", BLUE, 1.0, 200)
			end
		elseif phase == "Catch" and typeof(data.Target) == "Instance" then
			local cfg = TuskConfig.Jolyne and TuskConfig.Jolyne.Web
			coils(data.Target, cfg and cfg.CatchStun or 1.2)
			label(data.Target:FindFirstChild("Head"), "CAUGHT!", STRING, 0.9, 180)
		end
	elseif move == "Unravel" then
		if phase == "Unravel" and character and data.From and data.To then
			TuskAnimation.play(character, "JLUnravel")
			local time = data.Time or 0.35
			fade(character, 0.85)
			-- A bundle of strings whipping from where she was to where she'll be.
			for k = 1, 6 do
				local off = Vector3.new((math.random() - 0.5) * 1.6, (math.random() - 0.2) * 2.4, (math.random() - 0.5) * 1.6)
				stringLine(data.From + off, data.To + off * 0.4, time + 0.25, { Grow = 0.6, FadeOut = true, Sag = (math.random() - 0.5) * 1.2, Color = k % 3 == 0 and BLUE or STRING })
			end
			task.delay(time, function()
				if character.Parent then
					fade(character, 0)
				end
			end)
		elseif phase == "Reform" and data.Position then
			VFXLib.burst(data.Position, { Count = 14, Color = STRING, Speed = 10, Lifetime = 0.35 })
			for _, target in ipairs(data.Targets or {}) do
				if typeof(target) == "Instance" then
					coils(target, data.Stun or 1.3)
					label(target:FindFirstChild("Head"), "BOUND!", STRING, 0.9, 170)
				end
			end
			if character and #(data.Targets or {}) > 0 and isMe(character) then
				CameraFX.impactFrame(pal.Light)
			end
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	if data.Phase == "Bind" and character and root then
		TuskAnimation.play(character, "JLBind")
		local time = (data.Windup or 0.5) + (data.PullTime or 0.45)
		if isMe(character) then
			ultCutscene(character, target, time)
		else
			label(character:FindFirstChild("Head"), "STONE FREE!", BLUE, 1.1, 260)
		end
		if target then
			-- Several strings shooting out and wrapping them, then reeling in.
			for k = 1, 4 do
				local off = Vector3.new((k - 2.5) * 0.25, (k % 2) * 0.4, 0)
				stringLine(function()
					local p = handPos(character)
					return p and p + off
				end, function()
					local p = rootPos(target)
					return p and p + off + Vector3.new(0, 0.3, 0)
				end, time + 0.2, { Grow = (data.Windup or 0.5) / (time + 0.2), Color = k % 2 == 0 and BLUE or STRING })
			end
			task.delay(data.Windup or 0.5, function()
				coils(target, 2.4)
			end)
		end
	elseif data.Phase == "Rush" and character and root then
		TuskAnimation.play(character, "JLRush")
		local time = data.Time or 1.3
		label(character:FindFirstChild("Head"), "ORA ORA ORA ORA!", BLUE, time, 320)
		local n = math.floor(time / 0.06)
		for k = 1, n do
			task.delay(k * 0.06, function()
				local r = Common.rootOf(character)
				if not r then
					return
				end
				local side = (math.random() - 0.5) * 2.4
				local look = r.CFrame.LookVector
				fist((r.CFrame * CFrame.new(side, 0.4 + (math.random() - 0.5) * 1.6, -1.6)).Position, look, 0.9 + math.random() * 0.3)
				if k % 3 == 0 then
					TuskStand.action(character, "Lunge", { Target = CFrame.new(side * 0.3, 0.9, -3), Duration = 0.12 })
				end
			end)
		end
		if target and isMe(character) then
			CameraFX.shake(0.6, time)
		end
	elseif data.Phase == "Final" and target then
		local tr = target:FindFirstChild("HumanoidRootPart")
		if character then
			TuskAnimation.play(character, "JLFinal")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 1, -4), Duration = 0.4 })
			label(character:FindFirstChild("Head"), "ORA!!", BLUE, 1.2, 280)
		end
		if tr then
			TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1, 0), { Size = 6, Rays = 12, Color = BLUE, Color2 = WHITE, Duration = 0.25 })
			VFXLib.burst(tr.Position, { Count = 18, Color = STRING, Speed = 18, Lifetime = 0.45 })
			CameraFX.shakeAt(tr.Position, 1, 60)
			if isMe(character) or Players:GetPlayerFromCharacter(target) == localPlayer then
				CameraFX.impactFrame(pal.Light)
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
				TuskAnimation.hold(character, "JLStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "JLStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function JolyneVFX.handle(name, data)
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
function JolyneVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return JolyneVFX
end

-- ======================================================================
-- MODULE: StoneFreeStand
-- ======================================================================
__modules["StoneFreeStand"] = function()
--[[
	TuskActVFX.StoneFreeStand  (StarterPlayerScripts.SpinClient.TuskActVFX.StoneFreeStand)

	STONE FREE (Jolyne Cujoh, Part 6), blocky, matched to the art:
	  * a slim, glossy CYAN body studded all over with small dark RIVETS,
	    a seam line down the middle of the chest and stomach, a smooth chest
	  * big round slate-grey SHOULDER PADS with a pale diamond pattern
	  * grey STRIPED sections at the elbows, forearms and knees, and striped
	    grey hands with GOLD RINGS on the fingers
	  * a riveted helmet with three tall RIDGES running back over the top,
	    GREEN SUNGLASSES, a narrow pale face with a dark mouth line
	  * loose strands of string unravelling from the fingertips
	Registered with TuskStandModels by JolyneVFX, so TuskStand floats it
	behind her with a blue aura.
]]

local StoneFreeStand = {}

local CYAN = Color3.fromRGB(112, 196, 228)
local CYAN_SHADE = Color3.fromRGB(70, 150, 200)
local CYAN_LIGHT = Color3.fromRGB(170, 226, 244)
local RIVET = Color3.fromRGB(36, 70, 118)
local SLATE = Color3.fromRGB(88, 92, 122)
local SLATE_LIGHT = Color3.fromRGB(176, 180, 204)
local STRIPE = Color3.fromRGB(150, 156, 176)
local STRIPE_DARK = Color3.fromRGB(70, 74, 96)
local GLASS = Color3.fromRGB(90, 220, 110)
local FRAME = Color3.fromRGB(40, 110, 60)
local GOLD = Color3.fromRGB(232, 190, 70)
local STRING = Color3.fromRGB(170, 220, 250)

StoneFreeStand.Aura = Color3.fromRGB(110, 190, 245)
StoneFreeStand.AuraLight = Color3.fromRGB(210, 240, 255)
StoneFreeStand.Offset = CFrame.new(2, 1.4, 2.6)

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
	p.Reflectance = 0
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

-- Small dark rivets in a staggered grid over one face (`face` = the
-- face's centre, X/Y spanning it, -Z out).
local function rivets(model, parent, face, w, h, gap, d)
	local nx = math.max(1, math.floor(w / gap))
	local ny = math.max(1, math.floor(h / gap))
	for i = 0, nx - 1 do
		for j = 0, ny - 1 do
			local x = -w / 2 + (i + 0.5 + (j % 2) * 0.5) * (w / nx)
			if x < w / 2 then
				local y = -h / 2 + (j + 0.5) * (h / ny)
				ball(model, parent, "Rivet", d, RIVET, face * CFrame.new(x, y, 0))
			end
		end
	end
end

-- Rivets on the front and back of a limb, and one line down each side.
local function limbRivets(model, part, size, gap, d)
	rivets(model, part, CFrame.new(0, 0, -size.Z / 2), size.X * 0.7, size.Y * 0.85, gap, d)
	rivets(model, part, CFrame.new(0, 0, size.Z / 2), size.X * 0.7, size.Y * 0.85, gap, d)
	for _, side in ipairs({ -1, 1 }) do
		rivets(model, part, CFrame.new(side * size.X / 2, 0, 0), 0.01, size.Y * 0.85, gap, d)
	end
end

-- A grey striped sleeve round part of a limb (centred at y, `len` long).
local function striped(model, part, size, y, len, count)
	for k = 0, count - 1 do
		local yy = y - len / 2 + (k + 0.5) * len / count
		box(model, part, "Stripe", Vector3.new(size.X + 0.06, len / count, size.Z + 0.06), k % 2 == 0 and STRIPE or STRIPE_DARK, CFrame.new(0, yy, 0))
	end
end

function StoneFreeStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "StoneFree"
	local rig = { Joints = {} }

	-- A slim, smooth cyan chest.
	local tsize = Vector3.new(1.85, 1.75, 0.95) * s
	local torso = newPart(model, "Body", tsize, CYAN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- The chest, a little rounded, and the seam down the middle.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Chest", Vector3.new(0.72, 0.5, 0.12) * s, CYAN, CFrame.new(side * 0.4 * s, 0.32 * s, front - 0.01 * s))
	end
	box(model, torso, "Seam", Vector3.new(0.05, 3.4, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.9 * s, front - 0.02 * s))
	box(model, torso, "ChestLine", Vector3.new(1.5, 0.04, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.05 * s, front - 0.02 * s))
	rivets(model, torso, CFrame.new(0, -0.45 * s, front - 0.01 * s), 1.5 * s, 0.5 * s, 0.3 * s, 0.1 * s)
	rivets(model, torso, CFrame.new(0, 0, -front + 0.01 * s), 1.6 * s, 1.5 * s, 0.32 * s, 0.1 * s)
	-- A narrow waist and hips, riveted, with the seam running on down.
	local waist = box(model, torso, "Waist", Vector3.new(1.3, 0.75, 0.8) * s, CYAN, CFrame.new(0, -1.25 * s, 0))
	rivets(model, waist, CFrame.new(0, 0, -0.4 * s), 1.0 * s, 0.6 * s, 0.3 * s, 0.1 * s)
	for _, side in ipairs({ -1, 1 }) do
		box(model, waist, "AbLine", Vector3.new(0.04, 0.7, 0.04) * s, CYAN_SHADE, CFrame.new(side * 0.4 * s, 0, -0.41 * s) * CFrame.Angles(0, 0, side * 0.15))
	end
	box(model, torso, "Hips", Vector3.new(1.5, 0.55, 0.88) * s, CYAN, CFrame.new(0, -1.85 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.45, 0.4, 0.45) * s, CYAN_SHADE, CFrame.new(0, 1.05 * s, 0))
	box(model, torso, "Collar", Vector3.new(0.7, 0.12, 0.6) * s, CYAN_LIGHT, CFrame.new(0, 0.9 * s, 0))

	-- Big round slate shoulder pads with a pale diamond pattern.
	for _, side in ipairs({ -1, 1 }) do
		local cf = CFrame.new(side * 1.15 * s, 0.62 * s, 0)
		local pad = egg(model, torso, "ShoulderPad", Vector3.new(0.95, 0.95, 0.95) * s, SLATE, cf)
		for k = -1, 1 do
			for _, ang in ipairs({ math.pi / 4, -math.pi / 4 }) do
				box(model, pad, "PadPattern", Vector3.new(0.5, 0.05, 0.03) * s, SLATE_LIGHT, CFrame.new(0, k * 0.22 * s, -0.47 * s) * CFrame.Angles(0, 0, ang))
				box(model, pad, "PadPattern", Vector3.new(0.03, 0.05, 0.5) * s, SLATE_LIGHT, CFrame.new(side * 0.47 * s, k * 0.22 * s, 0) * CFrame.Angles(ang, 0, 0))
			end
		end
	end

	-- The head: a riveted helmet with three ridges back over the top,
	-- green sunglasses, a narrow pale face.
	local hs = s * 1.1
	local headBase = CFrame.new(0, 1.2 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.78, 1.05, 0.9) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, CYAN, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	for k = -1, 1 do
		box(model, head, "Ridge", Vector3.new(0.09, 0.3, 0.75) * hs, k == 0 and CYAN_LIGHT or CYAN_SHADE, CFrame.new(k * 0.18 * hs, 0.44 * hs, 0) * CFrame.Angles(0, 0, k * 0.12))
		box(model, head, "RidgeTip", Vector3.new(0.09, 0.3, 0.1) * hs, CYAN_LIGHT, CFrame.new(k * 0.19 * hs, 0.56 * hs, hf + 0.16 * hs) * CFrame.Angles(0.25, 0, k * 0.12))
	end
	for _, side in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			ball(model, head, "Rivet", 0.06 * hs, RIVET, CFrame.new(side * 0.37 * hs, 0.15 * hs - k * 0.17 * hs, -0.05 * hs))
		end
	end
	egg(model, head, "Face", Vector3.new(0.46, 0.55, 0.12) * hs, CYAN_LIGHT, CFrame.new(0, -0.15 * hs, hf + 0.06 * hs))
	box(model, head, "Nose", Vector3.new(0.04, 0.16, 0.05) * hs, CYAN_SHADE, CFrame.new(0, -0.1 * hs, hf - 0.01 * hs))
	box(model, head, "Mouth", Vector3.new(0.14, 0.03, 0.03) * hs, RIVET, CFrame.new(0, -0.3 * hs, hf + 0.01 * hs))
	-- The green sunglasses.
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Lens", Vector3.new(0.27, 0.15, 0.05) * hs, GLASS, CFrame.new(side * 0.17 * hs, 0.08 * hs, hf - 0.03 * hs), Enum.Material.Glass)
		box(model, head, "LensShine", Vector3.new(0.08, 0.03, 0.055) * hs, Color3.fromRGB(220, 255, 220), CFrame.new(side * 0.17 * hs - 0.06 * hs, 0.12 * hs, hf - 0.035 * hs) * CFrame.Angles(0, 0, 0.4), Enum.Material.Neon)
		box(model, head, "Temple", Vector3.new(0.03, 0.04, 0.5) * hs, FRAME, CFrame.new(side * 0.38 * hs, 0.1 * hs, hf + 0.22 * hs))
	end
	box(model, head, "FrameTop", Vector3.new(0.72, 0.035, 0.05) * hs, FRAME, CFrame.new(0, 0.16 * hs, hf - 0.035 * hs))
	box(model, head, "Bridge", Vector3.new(0.08, 0.04, 0.05) * hs, FRAME, CFrame.new(0, 0.1 * hs, hf - 0.035 * hs))

	-- Slim cyan arms: striped grey elbows and forearms, striped hands with
	-- gold rings, strands off the fingertips.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.2 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local asize = Vector3.new(0.5, 2.0, 0.5) * s
		local arm, weld = box(model, torso, a[1], asize, CYAN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		rivets(model, arm, CFrame.new(0, 0.45 * s, -asize.Z / 2), 0.01, 0.8 * s, 0.26 * s, 0.09 * s)
		rivets(model, arm, CFrame.new(side * asize.X / 2, 0.45 * s, 0), 0.01, 0.8 * s, 0.26 * s, 0.09 * s)
		-- (the striped ribbing at the elbow and down the forearm)
		striped(model, arm, asize, -0.05 * s, 0.35 * s, 5)
		striped(model, arm, asize, -0.65 * s, 0.5 * s, 6)
		local hand = box(model, arm, "Hand", Vector3.new(0.5, 0.45, 0.46) * s, STRIPE, CFrame.new(0, -1.22 * s, 0))
		for k = 0, 2 do
			box(model, hand, "HandStripe", Vector3.new(0.52, 0.04, 0.48) * s, STRIPE_DARK, CFrame.new(0, 0.15 * s - k * 0.14 * s, 0))
		end
		for f = -1.5, 1.5 do
			local finger = box(model, hand, "Finger", Vector3.new(0.1, 0.36, 0.1) * s, STRIPE, CFrame.new(f * 0.12 * s, -0.38 * s, -0.05 * s))
			ball(model, finger, "Ring", 0.12 * s, GOLD, CFrame.new(0, 0.05 * s, 0), Enum.Material.Metal)
			box(model, finger, "Strand", Vector3.new(0.025, 0.45, 0.025) * s, STRING, CFrame.new(0, -0.38 * s, -0.04 * s) * CFrame.Angles(0.35, 0, f * 0.12), Enum.Material.Neon)
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Long riveted legs, striped knees, cyan boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -2.05 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local lsize = Vector3.new(0.62, 2.4, 0.62) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, CYAN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		limbRivets(model, leg, lsize, 0.3 * s, 0.095 * s)
		striped(model, leg, lsize, 0.05 * s, 0.4 * s, 5)
		box(model, leg, "ShinLine", Vector3.new(0.04, 0.9, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.6 * s, -lsize.Z / 2 - 0.02 * s))
		box(model, leg, "Boot", Vector3.new(0.68, 0.5, 0.82) * s, CYAN_SHADE, CFrame.new(0, -1.1 * s, -0.08 * s))
		box(model, leg, "BootTop", Vector3.new(0.7, 0.08, 0.84) * s, CYAN_LIGHT, CFrame.new(0, -0.86 * s, -0.08 * s))
	end
	return model, rig
end

return StoneFreeStand
end
end
