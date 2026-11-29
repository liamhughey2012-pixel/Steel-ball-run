--[[
	Dio_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	DIO (Part 3): The World, knives and a road roller; The World Over Heaven from the Saint's Corpse.
	Its other half is Dio_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "dio" or __expect.Side ~= "client") then
		error("this is the code for Dio_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Dio_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: DioVFX
-- ======================================================================
__modules["DioVFX"] = function()
--[[
	TuskActVFX.DioVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.DioVFX)

	Client visuals for DIO (Part 3) / THE WORLD. Blocky. (Diego (AU)'s
	The World is DiegoAUVFX; this one is DIO's own.)
	  * The World (TheWorldDioStand) floats behind him with a golden aura;
	    DIO leans back, one hand at his chest, the other held out
	  * MUDA COMBO: golden fists fly out with him; "MUDA!" on the 4th
	  * VAMPIRE DRAIN: he grabs them; red blood streams from them into his
	    hand, red flashes, "WRYYY"
	  * SPACE RIPPER STINGY EYES: two thin white-hot beams from his eyes
	  * KNIFE VOLLEY: silver knives (server Kind "DioKnife"); thrown in
	    stopped time they hang in the air, then fly
	  * ZA WARUDO: the colours invert, a golden dome spreads, the world
	    inside turns grey and still and frozen fighters go grey. Then a
	    ROAD ROLLER drops out of the sky ("ROAD ROLLER DA!") and crashes
	    down; "TOKI WA UGOKIDASU" and the colour floods back
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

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
local TheWorldDioStand = __require("TheWorldDioStand")
local Cutscenes = __require("Cutscenes")

local DioVFX = {}
local ACT = 21
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, TheWorldDioStand.build, { Aura = TheWorldDioStand.Aura, AuraLight = TheWorldDioStand.AuraLight, Offset = TheWorldDioStand.Offset })

local GOLD = Color3.fromRGB(255, 210, 70)
local FIST = Color3.fromRGB(240, 200, 60)
local GREEN = Color3.fromRGB(56, 156, 112)
local BLOOD = Color3.fromRGB(170, 14, 20)
local BLOOD_LIGHT = Color3.fromRGB(230, 50, 50)
local STEEL = Color3.fromRGB(220, 224, 232)
local VIOLET = GOLD -- (shared time-stop code below uses this name)

local stanced = {}
local stops = {}
local knives = {} -- [projectile id] = flying knife
local roller, crash -- (below)

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function nearLocal(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and (r.Position - pos).Magnitude <= range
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

local function word(at, text, color, big)
	local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at), Transparency = 1 })
	label(anchor, text, color or GOLD, big and 1.2 or 0.6, big and 300 or 140, Vector3.new((math.random() - 0.5) * 3, math.random() * 2, 0))
	task.delay(1.3, function()
		anchor:Destroy()
	end)
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.75, 0.75, 0.9) * size, Color = FIST, Material = Enum.Material.SmoothPlastic, Transparency = 0.15 })
	local band = VFXLib.part({ Size = Vector3.new(0.8, 0.2, 0.8) * size, Color = GREEN, Material = Enum.Material.SmoothPlastic, Transparency = 0.15 })
	local trail = VFXLib.part({ Size = Vector3.new(0.4, 0.4, 2.2) * size, Color = GOLD, Transparency = 0.5 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		band.CFrame = cf * CFrame.new(0, 0, 0.5 * size)
		trail.CFrame = cf * CFrame.new(0, 0, 1.3 * size)
		local t = a < 0.6 and 0.15 or 0.15 + (a - 0.6) / 0.4 * 0.85
		f.Transparency = t
		band.Transparency = t
		trail.Transparency = 0.5 + 0.5 * a
	end, function()
		f:Destroy()
		band:Destroy()
		trail:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Knives (server Kind "DioKnife")
---------------------------------------------------------------------------
local function spawnKnife(data)
	local blade = VFXLib.part({ Size = Vector3.new(0.12, 0.05, 1.1), Color = STEEL, Material = Enum.Material.Metal, Transparency = 0 })
	local handle = VFXLib.part({ Size = Vector3.new(0.14, 0.1, 0.5), Color = Color3.fromRGB(60, 50, 44), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local glint = VFXLib.part({ Size = Vector3.new(0.06, 0.06, 0.9), Color = Color3.new(1, 1, 1), Transparency = 0.4 })
	knives[data.Id] = { Blade = blade, Handle = handle, Glint = glint, Origin = data.Origin, Direction = data.Direction, Speed = data.Speed, Range = data.Range, ServerTime = data.ServerTime, Expire = os.clock() + data.Range / math.max(data.Speed, 1) + 0.5 }
end

local function dropKnife(v)
	v.Blade:Destroy()
	v.Handle:Destroy()
	v.Glint:Destroy()
end

local function endKnife(data)
	local v = knives[data.Id]
	if v then
		knives[data.Id] = nil
		dropKnife(v)
	end
	if data.Position then
		VFXLib.burst(data.Position, { Count = data.HitCharacter and 8 or 4, Color = data.HitCharacter and BLOOD_LIGHT or STEEL, Speed = 10, Lifetime = 0.3 })
		if data.HitCharacter then
			TuskVFX.CreateImpactStar(data.Position, { Size = 1.8, Rays = 5, Color = STEEL, Color2 = GOLD, Duration = 0.1 })
		end
	end
end

local function stepKnives()
	local now = os.clock()
	for id, v in pairs(knives) do
		local t = VFXLib.flight(id, v.ServerTime)
		local dist = math.clamp(v.Speed * t, 0, v.Range)
		local pos = v.Origin + v.Direction * dist
		local cf = CFrame.lookAt(pos, pos + v.Direction)
		v.Blade.CFrame = cf
		v.Handle.CFrame = cf * CFrame.new(0, 0, 0.75)
		v.Glint.CFrame = cf * CFrame.new(0, 0.03, 0)
		if now > v.Expire + VFXLib.held(id, v.ServerTime) then
			knives[id] = nil
			dropKnife(v)
		end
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
	TuskAnimation.play(character, "DIO_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.8 or 0.8, 1, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	Common.swipe(root, index % 2 == 1 and 1 or -1, index % 2 == 1 and pal.Main or pal.Second)
	fist((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, root.CFrame.LookVector, 1.1)
	if index == 4 then
		word((root.CFrame * CFrame.new(0, 2, -3)).Position, "MUDA!", GOLD, true)
	end
end

local function onFinisher(data)
	Common.finisher(data, pal)
end

local drains = {} -- [character] = token

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "VampireDrain" then
		if phase == "Grab" and character and root then
			TuskAnimation.play(character, "DIODrain")
			TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.2, 1.6), Duration = data.Time or 1.6 })
			label(character:FindFirstChild("Head"), "WRYYYYY!", BLOOD_LIGHT, 1.4, 280)
			local token = {}
			drains[character] = token
			local target = data.Target
			-- Blood streams from them into his hand.
			local nextDrop = 0
			VFXLib.animate(data.Time or 1.6, function()
				local r = Common.rootOf(character)
				local tr = target and Common.rootOf(target)
				if drains[character] ~= token or not r or not tr then
					return
				end
				local now = os.clock()
				if now >= nextDrop then
					nextDrop = now + 0.04
					local from = tr.Position + Vector3.new((math.random() - 0.5) * 0.8, 0.5 + math.random() * 0.8, (math.random() - 0.5) * 0.8)
					local to = (r.CFrame * CFrame.new(0.9, 0.5, -1.2)).Position
					local drop = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.25, 0.25, 0.25), Color = BLOOD, Transparency = 0.05 })
					VFXLib.animate(0.28, function(a)
						local arc = from:Lerp(to, a) + Vector3.new(0, math.sin(a * math.pi) * 0.8, 0)
						drop.CFrame = CFrame.new(arc)
						drop.Transparency = a > 0.8 and (a - 0.8) / 0.2 or 0.05
					end, function()
						drop:Destroy()
					end)
				end
			end)
			if target then
				local h = Instance.new("Highlight")
				h.FillColor = BLOOD
				h.FillTransparency = 0.6
				h.OutlineColor = BLOOD_LIGHT
				h.OutlineTransparency = 0.3
				h.Adornee = target
				h.Parent = VFXLib.Folder
				task.delay((data.Time or 1.6) + 0.1, function()
					h:Destroy()
				end)
			end
		elseif phase == "Tick" and data.Target then
			local tr = Common.rootOf(data.Target)
			if tr then
				VFXLib.burst(tr.Position + Vector3.new(0, 0.8, 0), { Count = 6, Color = BLOOD_LIGHT, Speed = 6, Lifetime = 0.35, Acceleration = Vector3.new(0, -30, 0) })
			end
			if character and Common.isLocal(character) then
				CameraFX.impactFrame(Color3.fromRGB(255, 200, 200))
			end
		elseif phase == "End" and character then
			drains[character] = nil
		elseif phase == "Miss" and character and root then
			TuskAnimation.play(character, "DIODrain")
		end
	elseif move == "StingyEyes" then
		if phase == "Wind" and character and root then
			TuskAnimation.play(character, "DIOEyes")
			local head = character:FindFirstChild("Head")
			if head then
				label(head, "SPACE RIPPER STINGY EYES", STEEL, 1.4, 340)
				for _, side in ipairs({ -1, 1 }) do
					local glow = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.25, 0.25, 0.25), Color = Color3.new(1, 1, 1), Transparency = 0.2 })
					VFXLib.animate(data.Windup or 0.35, function(a)
						if head.Parent then
							glow.CFrame = head.CFrame * CFrame.new(side * 0.2, 0.1, -0.62)
							local d = 0.2 + a * 0.3
							glow.Size = Vector3.new(d, d, d)
						end
					end, function()
						glow:Destroy()
					end)
				end
			end
		elseif phase == "Fire" and data.From and data.Direction then
			local dir, length = data.Direction, data.Length or 60
			local right = dir:Cross(Vector3.new(0, 1, 0))
			right = right.Magnitude > 1e-3 and right.Unit or Vector3.new(1, 0, 0)
			for _, side in ipairs({ -1, 1 }) do
				local from = data.From + right * side * 0.2
				local beam = VFXLib.part({ Size = Vector3.new(0.14, 0.14, 1), Color = Color3.fromRGB(235, 250, 255), Transparency = 0 })
				local core = VFXLib.part({ Size = Vector3.new(0.3, 0.3, 1), Color = Color3.fromRGB(150, 220, 255), Transparency = 0.5 })
				VFXLib.animate(0.4, function(a)
					local out = math.min(a / 0.2, 1)
					local l = math.max(length * out, 0.3)
					local cf = CFrame.lookAt(from + dir * (l / 2), from + dir * l)
					beam.Size = Vector3.new(0.14 * (1 - a * 0.6), 0.14 * (1 - a * 0.6), l)
					beam.CFrame = cf
					core.Size = Vector3.new(0.3, 0.3, l)
					core.CFrame = cf
					beam.Transparency = a > 0.6 and (a - 0.6) / 0.4 or 0
					core.Transparency = 0.5 + 0.5 * a
				end, function()
					beam:Destroy()
					core:Destroy()
				end)
			end
			task.delay(0.08, function()
				VFXLib.burst(data.From + dir * length, { Count = 10, Color = Color3.fromRGB(220, 240, 255), Speed = 14, Lifetime = 0.3 })
			end)
			VFXLib.sound(sounds.NailFire, data.From, 0.6, 1.8)
			if character and Common.isLocal(character) then
				CameraFX.shake(0.25, 0.15)
			end
		end
	elseif move == "Knives" and phase == "Throw" and character and root then
		TuskAnimation.play(character, "DIOThrow")
		if data.Stopped then
			label(character:FindFirstChild("Head"), "MUDA MUDA!", GOLD, 1.0, 220)
		end
	end
end

---------------------------------------------------------------------------
-- ZA WARUDO: ROAD ROLLER
---------------------------------------------------------------------------
local function invertFlash()
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "TheWorldInvert"
	cc.Parent = Lighting
	VFXLib.animate(0.45, function(a)
		local k = a < 0.5 and 1 or 1 - (a - 0.5) / 0.5
		cc.Saturation = -1 * k
		cc.Contrast = 0.6 * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 255, 160), k)
		cc.Brightness = 0.15 * k
	end, function()
		cc:Destroy()
	end)
end

local function stillTint(duration)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "TheWorldStill"
	cc.Parent = Lighting
	VFXLib.animate(duration, function(a)
		local k = a < 0.08 and a / 0.08 or (a > 0.92 and (1 - a) / 0.08 or 1)
		cc.Saturation = -0.85 * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(235, 225, 190), k)
		cc.Contrast = 0.1 * k
	end, function()
		cc:Destroy()
	end)
	return cc
end

-- A road roller (blocky): a yellow body, a big grey drum in front, a cab.
local function rollerModel()
	local parts = {}
	local function add(props)
		local p = VFXLib.part(props)
		p.Material = props.Material or Enum.Material.SmoothPlastic
		table.insert(parts, { Part = p, Offset = props.Offset })
		return p
	end
	add({ Size = Vector3.new(7, 4, 9), Color = Color3.fromRGB(236, 190, 40), Offset = CFrame.new(0, 1.5, 1.5) })
	add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(7.4, 5, 5), Color = Color3.fromRGB(120, 124, 130), Material = Enum.Material.Metal, Offset = CFrame.new(0, 0, -4.5) })
	add({ Size = Vector3.new(7.6, 1, 4), Color = Color3.fromRGB(200, 150, 30), Offset = CFrame.new(0, 2.6, -4.5) })
	add({ Size = Vector3.new(4.5, 3.5, 4), Color = Color3.fromRGB(60, 60, 66), Offset = CFrame.new(0, 5, 3) })
	add({ Size = Vector3.new(5, 0.5, 4.6), Color = Color3.fromRGB(236, 190, 40), Offset = CFrame.new(0, 6.9, 3) })
	for _, x in ipairs({ -3.4, 3.4 }) do
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 3.6, 3.6), Color = Color3.fromRGB(30, 30, 34), Offset = CFrame.new(x, -0.6, 4) })
	end
	add({ Size = Vector3.new(6.5, 0.6, 0.2), Color = Color3.fromRGB(40, 40, 40), Offset = CFrame.new(0, 2.2, -2.3) })
	return parts
end

roller = function(character, at, fall)
	local parts = rollerModel()
	local sky = at + Vector3.new(0, 45, 0)
	local spin = math.random() * math.pi * 2
	if character and character:FindFirstChild("Head") then
		label(character:FindFirstChild("Head"), "ROAD ROLLER DA!", GOLD, 2.0, 380)
	end
	-- Its shadow on the ground, growing as it falls.
	local shadow = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 2, 2), Color = Color3.new(0, 0, 0), Material = Enum.Material.SmoothPlastic, Transparency = 0.5, CFrame = CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
	VFXLib.animate(fall + 1.0, function(a)
		local t = math.min(a * (fall + 1.0) / fall, 1)
		local pos = sky:Lerp(at + Vector3.new(0, 3, 0), t * t)
		local cf = CFrame.new(pos) * CFrame.Angles(0, spin, 0) * CFrame.Angles(math.rad(-20 * (1 - t)), 0, math.rad(12 * (1 - t)))
		for _, p in ipairs(parts) do
			p.Part.CFrame = cf * p.Offset
			if t >= 1 then
				local fade = (a * (fall + 1.0) - fall) / 1.0
				p.Part.Transparency = math.clamp(fade, 0, 1)
			end
		end
		local d = 4 + 10 * t
		shadow.Size = Vector3.new(0.1, d, d)
		shadow.Transparency = 0.7 - 0.3 * t
	end, function()
		for _, p in ipairs(parts) do
			p.Part:Destroy()
		end
		shadow:Destroy()
	end)
end

crash = function(character, at, radius)
	TuskVFX.CreateRotationalShockwave(CFrame.new(at), { Radius = radius * 1.4, Layers = 3, Color = GOLD, Color2 = Color3.fromRGB(150, 120, 80), Ground = true, Particles = 2, Width = 0.7 })
	TuskVFX.CreateGroundCracks(at, { Radius = radius, Color = Color3.fromRGB(120, 90, 50), Duration = 2 })
	VFXLib.burst(at + Vector3.new(0, 1, 0), { Count = 30, Color = Color3.fromRGB(180, 160, 120), Speed = 30, Lifetime = 0.8, Acceleration = Vector3.new(0, -50, 0) })
	word(at + Vector3.new(0, 6, 0), "WRYYY!", GOLD, true)
	if nearLocal(at, 80) then
		CameraFX.shake(1.2, 0.6)
	end
	VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, at, 0.8, 0.6)
end

---------------------------------------------------------------------------
-- THE TIME-STOP CUTSCENE (for him, while the ultimate winds up;
-- TuskConfig.Cutscenes.ZaWarudo)
---------------------------------------------------------------------------
local lastStopCut

-- A huge clock face in the air: its hands race, then STOP.
local function stopClock(getAt, facing, time)
	local parts = {}
	local face = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 14, 14), Color = Color3.fromRGB(245, 240, 225), Material = Enum.Material.Neon, Transparency = 1 })
	face.Shape = Enum.PartType.Cylinder
	local rim = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.25, 15, 15), Color = GOLD, Material = Enum.Material.Neon, Transparency = 1 })
	rim.Shape = Enum.PartType.Cylinder
	local ticks = {}
	for k = 1, 12 do
		ticks[k] = VFXLib.part({ Size = Vector3.new(0.4, 1.4, 0.4), Color = Color3.fromRGB(40, 36, 50), Transparency = 1 })
	end
	local hour = VFXLib.part({ Size = Vector3.new(0.5, 4, 0.5), Color = Color3.fromRGB(30, 28, 40), Transparency = 1 })
	local minute = VFXLib.part({ Size = Vector3.new(0.35, 6, 0.35), Color = Color3.fromRGB(30, 28, 40), Transparency = 1 })
	parts = { face, rim, hour, minute }
	for _, tk in ipairs(ticks) do
		table.insert(parts, tk)
	end
	local spin = 0
	VFXLib.animate(time, function(a)
		local at = getAt()
		local base = CFrame.lookAt(at, at - facing)
		local show = math.min(1, a * 5) * (a > 0.88 and (1 - a) / 0.12 or 1)
		face.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
		rim.CFrame = base * CFrame.new(0, 0, 0.05) * CFrame.Angles(0, math.pi / 2, 0)
		face.Transparency = 1 - 0.8 * show
		rim.Transparency = 1 - 0.9 * show
		for k, tk in ipairs(ticks) do
			local ang = k / 12 * math.pi * 2
			tk.CFrame = base * CFrame.new(math.sin(ang) * 6, math.cos(ang) * 6, -0.3) * CFrame.Angles(0, 0, -ang)
			tk.Transparency = 1 - show
		end
		-- The hands race... and stop dead at 60% of the way through.
		if a < 0.6 then
			spin = spin + 0.5 + a * 2
		end
		hour.CFrame = base * CFrame.Angles(0, 0, -spin / 12) * CFrame.new(0, 2, -0.4)
		minute.CFrame = base * CFrame.Angles(0, 0, -spin) * CFrame.new(0, 3, -0.5)
		hour.Transparency = 1 - show
		minute.Transparency = 1 - show
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

-- A sphere of inverted colour bursting out from him.
local function negativeSphere(center, radius, time)
	local ball = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(center), Color = Color3.fromRGB(20, 18, 30), Material = Enum.Material.ForceField, Transparency = 0.1 })
	ball.Shape = Enum.PartType.Ball
	local shell = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(center), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.6 })
	shell.Shape = Enum.PartType.Ball
	VFXLib.animate(time, function(a)
		local d = radius * 2 * VFXLib.easeOut(a)
		ball.Size = Vector3.new(d, d, d)
		shell.Size = Vector3.new(d * 0.98, d * 0.98, d * 0.98)
		ball.Transparency = 0.1 + 0.85 * a
		shell.Transparency = 0.6 + 0.4 * a
	end, function()
		ball:Destroy()
		shell:Destroy()
	end)
end

-- Dust and pebbles hanging dead still in the air round him.
local function frozenDebris(center, time)
	for k = 1, 30 do
		local p = center + Vector3.new((math.random() - 0.5) * 24, math.random() * 5 - 1.5, (math.random() - 0.5) * 24)
		local bit = VFXLib.part({ Size = Vector3.new(1, 1, 1) * (0.15 + math.random() * 0.4), CFrame = CFrame.new(p) * CFrame.Angles(k, k * 2, 0), Color = k % 4 == 0 and GOLD or Color3.fromRGB(190, 176, 150), Material = k % 4 == 0 and Enum.Material.Neon or Enum.Material.SmoothPlastic, Transparency = 0.1 })
		VFXLib.animate(time, function(a)
			bit.Transparency = a > 0.85 and 0.1 + (a - 0.85) / 0.15 * 0.9 or 0.1
		end, function()
			bit:Destroy()
		end)
	end
end

local function timeStopCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.ZaWarudo == false or (lastStopCut and os.clock() - lastStopCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root then
		return false
	end
	lastStopCut = os.clock()
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local function standHead()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(1.4, 3.2, 2.2)).Position
	end
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local centre = root.Position
	local T = { time * 0.22, time * 0.22, time * 0.3, time * 0.26 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "TimeStopCutscene"
	look.Parent = game:GetService("Lighting")
	local ok = Cutscenes.play({
		-- 1. His face, close.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.8 + right * 0.7, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2 + right * 0.5, h) or nil
		end, Time = T[1], FOV = { 42, 34 }, Title = "ZA...", Color = GOLD },
		-- 2. The Stand's face, its eyes flaring.
		{ From = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 3 - right * 0.6, s) or nil
		end, To = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 2 - right * 0.4, s) or nil
		end, Time = T[2], FOV = { 40, 32 } },
		-- 3. The stop: the world inverts, the clock's hands race and stop, colour drains away.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 10 + right * 3 + Vector3.new(0, 2, 0), root.Position + Vector3.new(0, 4, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 13 + right * 4 + Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 5, 0)) or nil
		end, Time = T[3], FOV = { 55, 62 }, Title = "ZA WARUDO!", Color = GOLD },
		-- 4. Wide and slow round him: everything frozen, even the dust in the air.
		{ From = CFrame.lookAt(centre + fwd * 16 - right * 10 + Vector3.new(0, 6, 0), centre + Vector3.new(0, 1, 0)), To = CFrame.lookAt(centre + fwd * 6 - right * 18 + Vector3.new(0, 7, 0), centre + Vector3.new(0, 1, 0)), Time = T[4], FOV = { 60, 60 }, Title = "TOKI WO TOMARE!", Subtitle = "THE WORLD · TIME, STOP!", Color = Color3.new(1, 1, 1) },
	}, { Priority = 2, Skippable = true, OnEnd = function()
		look:Destroy()
	end })
	if not ok then
		look:Destroy()
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = time + 0.4 })
	-- 2: the Stand's eyes flare.
	task.delay(T[1], function()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		if h then
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Range = 10
			light.Brightness = 5
			light.Parent = h
			task.delay(T[2] + 0.3, function()
				light:Destroy()
			end)
		end
		CameraFX.shake(0.25, T[2])
	end)
	-- 3: the inversion; the clock; colour draining.
	task.delay(T[1] + T[2], function()
		negativeSphere(root.Position, 40, T[3] * 0.9)
		stopClock(function()
			return root.Position + Vector3.new(0, 9, 0) - fwd * 4
		end, fwd, T[3] + T[4])
		VFXLib.animate(0.25, function(a)
			look.Saturation = -1 * (1 - a) - 0.2 * a
			look.Contrast = 0.6 * (1 - a)
			look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 255, 170), 1 - a)
		end, function()
			VFXLib.animate(T[3], function(b)
				look.Saturation = -0.2 - 0.6 * b
				look.Contrast = 0.15 * b
				look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 200, 230), b)
			end)
		end)
		CameraFX.fovPunch(-12, 0.5)
	end)
	-- 4: dust hanging dead still.
	task.delay(T[1] + T[2] + T[3] * 0.5, function()
		frozenDebris(root.Position - Vector3.new(0, 1, 0), T[3] * 0.5 + T[4] + 0.5)
	end)
	return true
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIOZaWarudo")
		TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = (data.Windup or 0.7) + 0.6 })
		if not (Common.isLocal(character) and timeStopCutscene(character, data.Windup or 2.8)) then
			label(character:FindFirstChild("Head"), "ZA WARUDO!", GOLD, 2.0, 360)
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.6, 0.9)
	elseif data.Phase == "Stop" and data.Position then
		local center, range, duration = data.Position, data.Range or 55, data.Duration or 5
		local stop = { Frozen = {} }
		if character then
			stops[character] = stop
		end
		-- The dome spreads out from him.
		local dome = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(center), Color = GOLD, Material = Enum.Material.ForceField, Transparency = 0.3 })
		stop.Dome = dome
		VFXLib.animate(0.6, function(a)
			local d = range * 2 * VFXLib.easeOut(a)
			dome.Size = Vector3.new(d, d, d)
			dome.Transparency = 0.3 + 0.5 * a
		end)
		VFXLib.animate(duration, function(a)
			if a > 0.9 then
				dome.Transparency = 0.8 + (a - 0.9) / 0.1 * 0.2
			end
		end, function()
			dome:Destroy()
		end)
		-- Everyone frozen turns grey.
		for _, target in ipairs(data.Frozen or {}) do
			if typeof(target) == "Instance" and target.Parent then
				local h = Instance.new("Highlight")
				h.Name = "TheWorldFrozen"
				h.FillColor = Color3.fromRGB(150, 150, 160)
				h.FillTransparency = 0.35
				h.OutlineColor = Color3.fromRGB(90, 90, 110)
				h.OutlineTransparency = 0.4
				h.Adornee = target
				h.Parent = target
				stop.Frozen[target] = h
				task.delay(duration + 0.5, function()
					if h.Parent then
						h:Destroy()
					end
				end)
			end
		end
		if nearLocal(center, range + 10) or (character and Common.isLocal(character)) then
			invertFlash()
			task.delay(0.4, function()
				stop.Tint = stillTint(math.max(0.2, duration - 0.4))
			end)
			CameraFX.fovPunch(-12, 0.6)
		end
		VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, center, 0.7, 0.7)
	elseif data.Phase == "Roller" and data.Position then
		roller(character, data.Position, data.Fall or 0.55)
		-- For DIO: looking up from the ground as it comes down. ROAD ROLLER DA!
		local cc = TuskConfig.Cutscenes or {}
		if character and Common.isLocal(character) and cc.Enabled ~= false and cc.RoadRoller ~= false then
			local at = data.Position
			local r0 = Common.rootOf(character)
			local away = r0 and (Vector3.new(r0.Position.X, at.Y, r0.Position.Z) - at) or Vector3.new(0, 0, 1)
			away = away.Magnitude > 0.5 and away.Unit or Vector3.new(0, 0, 1)
			local fall = data.Fall or 0.55
			Cutscenes.play({
				{ From = CFrame.lookAt(at + away * 9 + Vector3.new(0, 1, 0), at + Vector3.new(0, 40, 0)), To = CFrame.lookAt(at + away * 11 + Vector3.new(0, 1.5, 0), at + Vector3.new(0, 4, 0)), Time = fall + 0.5, FOV = { 70, 60 }, Title = "ROAD ROLLER DA!", Color = GOLD },
			}, { Priority = 2, Skippable = true })
		end
	elseif data.Phase == "Crash" and data.Position then
		crash(character, data.Position, data.Radius or 9)
	elseif data.Phase == "Resume" then
		local stop = character and stops[character]
		if character then
			stops[character] = nil
		end
		if stop then
			for _, h in pairs(stop.Frozen) do
				if h.Parent then
					h:Destroy()
				end
			end
			if stop.Tint and stop.Tint.Parent then
				stop.Tint:Destroy()
			end
			if stop.Dome and stop.Dome.Parent then
				stop.Dome:Destroy()
			end
		end
		-- Colour floods back in a ripple.
		if data.Position then
			local ring = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(data.Position), Color = Color3.fromRGB(255, 244, 200), Material = Enum.Material.ForceField, Transparency = 0.4 })
			VFXLib.animate(0.5, function(a)
				local d = 120 * VFXLib.easeOut(a)
				ring.Size = Vector3.new(d, d, d)
				ring.Transparency = 0.4 + 0.6 * a
			end, function()
				ring:Destroy()
			end)
			if nearLocal(data.Position, 70) then
				CameraFX.shake(0.4, 0.3)
			end
		end
		if character and character:FindFirstChild("Head") then
			label(character:FindFirstChild("Head"), "TOKI WA UGOKIDASU", Color3.new(1, 1, 1), 1.4, 300)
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
				TuskAnimation.hold(character, "DIOStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "DIOStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function DioVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		onFinisher(data)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function DioVFX.step(dt)
	dt = dt or 1 / 60
	stepKnives()
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

Net.get("SpinFX").OnClientEvent:Connect(function(name, data)
	if typeof(data) ~= "table" or data.Kind ~= "DioKnife" then
		return
	end
	if name == "ProjectileSpawn" then
		spawnKnife(data)
	elseif name == "ProjectileEnd" then
		endKnife(data)
	end
end)

return DioVFX
end

-- ======================================================================
-- MODULE: OverHeavenStand
-- ======================================================================
__modules["OverHeavenStand"] = function()
--[[
	TuskActVFX.OverHeavenStand  (StarterPlayerScripts.SpinClient.TuskActVFX.OverHeavenStand)

	THE WORLD OVER HEAVEN, blocky, matched to its art (2026-11-29):
	  * a tall, muscular LAVENDER body
	  * the head: a tall WHITE rectangular mask, flat on top, with a
	    narrow slit for eyes and a short crest; a pale-gold chin
	  * two thick, RIBBED YELLOW straps coming over the shoulders and down
	    the front of the chest to the belt, like heavy ropes
	  * a WHITE ribcage of curved plates over the chest and stomach
	  * ribbed yellow rolls over the shoulders; white forearm guards; yellow wrist cuffs with
	    a round stud; white gloves
	  * a white belt with a big round GOLD DISC on its right hip
	  * white-silver knee guards; tall YELLOW boots up to the knee with a
	    white band and a yellow "D" tab on the shin; yellow-green feet
	Registered with TuskStandModels by OverHeavenVFX, so TuskStand floats it
	behind DIO with a white-gold aura.
]]

local OverHeavenStand = {}

local SKIN = Color3.fromRGB(184, 164, 226)
local SKIN_SHADE = Color3.fromRGB(150, 128, 200)
local SKIN_LIGHT = Color3.fromRGB(212, 198, 242)
local WHITE = Color3.fromRGB(244, 244, 248)
local SILVER = Color3.fromRGB(196, 198, 210)
local YELLOW = Color3.fromRGB(236, 228, 96)
local YELLOW_SHADE = Color3.fromRGB(196, 186, 60)
local GOLD = Color3.fromRGB(232, 196, 70)
local GREEN = Color3.fromRGB(196, 224, 110)
local LINE = Color3.fromRGB(110, 96, 150)
local EYE = Color3.fromRGB(255, 236, 140)

OverHeavenStand.Aura = Color3.fromRGB(255, 248, 220)
OverHeavenStand.AuraLight = Color3.fromRGB(255, 226, 140)
OverHeavenStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

local function disc(model, parent, name, d, depth, color, cf, material)
	local p = box(model, parent, name, Vector3.new(depth, d, d), color, cf * CFrame.Angles(0, math.pi / 2, 0), material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A thick ribbed strap from a to b (local to parent): alternating segments.
local function ribbed(model, parent, name, a, b, thick, count)
	local dir = b - a
	for k = 0, count - 1 do
		local f = (k + 0.5) / count
		local p = a + dir * f
		local len = dir.Magnitude / count
		box(model, parent, name, Vector3.new(thick * (k % 2 == 0 and 1 or 0.86), thick * (k % 2 == 0 and 1 or 0.86), len * 0.98), k % 2 == 0 and YELLOW or YELLOW_SHADE, CFrame.lookAt(p, b))
	end
end

function OverHeavenStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "TheWorldOverHeaven"
	local rig = { Joints = {} }

	local torso = newPart(model, "Body", Vector3.new(2.2, 1.9, 1.1) * s, SKIN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.55 * s
	-- Pecs and the white ribcage over chest and stomach.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Pec", Vector3.new(0.9, 0.55, 0.12) * s, SKIN_LIGHT, CFrame.new(side * 0.48 * s, 0.45 * s, front - 0.03 * s))
		for k = 0, 3 do
			local y = (0.05 - k * 0.3) * s
			local w = (0.62 - k * 0.06) * s
			box(model, torso, "Rib", Vector3.new(w, 0.12 * s, 0.12 * s), WHITE, CFrame.new(side * (0.18 * s + w / 2), y, front - 0.05 * s) * CFrame.Angles(0, 0, side * (0.18 + k * 0.05)))
		end
	end
	box(model, torso, "Sternum", Vector3.new(0.18, 1.2, 0.13) * s, WHITE, CFrame.new(0, -0.3 * s, front - 0.06 * s))
	box(model, torso, "Waist", Vector3.new(1.55, 0.8, 0.9) * s, SKIN_SHADE, CFrame.new(0, -1.3 * s, 0))
	for k = 0, 1 do
		for _, side in ipairs({ -1, 1 }) do
			box(model, torso, "Ab", Vector3.new(0.34, 0.2, 0.06) * s, SKIN_LIGHT, CFrame.new(side * 0.2 * s, (-1.15 - k * 0.24) * s, -0.47 * s))
		end
	end
	-- The white belt and the big gold disc on its right hip.
	box(model, torso, "Belt", Vector3.new(1.7, 0.3, 1.0) * s, WHITE, CFrame.new(0, -1.68 * s, 0))
	box(model, torso, "BeltPlate", Vector3.new(0.5, 0.34, 0.08) * s, SILVER, CFrame.new(0, -1.68 * s, -0.53 * s), Enum.Material.Metal)
	disc(model, torso, "HipDisc", 0.95 * s, 0.22 * s, GOLD, CFrame.new(0.92 * s, -1.75 * s, -0.1 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	for k = 1, 3 do
		disc(model, torso, "HipDiscRing", (0.95 - k * 0.22) * s, (0.24 + k * 0.02) * s, k % 2 == 0 and GOLD or YELLOW_SHADE, CFrame.new(0.92 * s, -1.75 * s, -0.1 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	end
	box(model, torso, "Hips", Vector3.new(1.65, 0.5, 0.92) * s, SKIN, CFrame.new(0, -2.0 * s, 0))
	box(model, torso, "Cup", Vector3.new(0.6, 0.45, 0.1) * s, WHITE, CFrame.new(0, -2.0 * s, -0.48 * s))
	box(model, torso, "Neck", Vector3.new(0.55, 0.45, 0.55) * s, SKIN_SHADE, CFrame.new(0, 1.12 * s, 0))
	-- The two ribbed yellow straps: over the shoulders, down the chest, round the back.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.66
		-- over the shoulder (back to front), then straight down the chest to the belt
		ribbed(model, torso, "Strap", Vector3.new(x, 1.0, 0.62) * s, Vector3.new(x, 1.12, 0) * s, 0.42 * s, 4)
		ribbed(model, torso, "Strap", Vector3.new(x, 1.12, 0) * s, Vector3.new(x, 0.9, -0.72) * s, 0.42 * s, 4)
		ribbed(model, torso, "Strap", Vector3.new(x, 0.9, -0.72) * s, Vector3.new(side * 0.6, -1.55, -0.7) * s, 0.4 * s, 10)
		ribbed(model, torso, "Strap", Vector3.new(x, 1.0, 0.62) * s, Vector3.new(side * 0.6, -1.5, 0.66) * s, 0.36 * s, 8)
	end
	-- Head: a tall white rectangular mask, flat on top, slit eyes, short crest.
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.6 * s, 0)
	local head, headWeld = box(model, torso, "Head", Vector3.new(0.74, 1.15, 0.78) * s, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.39 * s
	box(model, head, "Mask", Vector3.new(0.82, 1.0, 0.1) * s, WHITE, CFrame.new(0, 0.06 * s, hf - 0.04 * s))
	box(model, head, "MaskTop", Vector3.new(0.9, 0.12, 0.9) * s, SILVER, CFrame.new(0, 0.6 * s, 0))
	box(model, head, "EyeSlit", Vector3.new(0.6, 0.06, 0.05) * s, LINE, CFrame.new(0, 0.18 * s, hf - 0.1 * s))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.05, 0.04) * s, EYE, CFrame.new(side * 0.16 * s, 0.18 * s, hf - 0.12 * s), Enum.Material.Neon)
		box(model, head, "Cheek", Vector3.new(0.05, 0.4, 0.05) * s, SILVER, CFrame.new(side * 0.3 * s, -0.12 * s, hf - 0.1 * s))
		box(model, head, "Ear", Vector3.new(0.08, 0.4, 0.3) * s, SILVER, CFrame.new(side * 0.41 * s, 0.05 * s, 0.02 * s))
	end
	box(model, head, "Chin", Vector3.new(0.4, 0.18, 0.2) * s, YELLOW, CFrame.new(0, -0.55 * s, hf + 0.02 * s))
	box(model, head, "MouthLine", Vector3.new(0.3, 0.03, 0.04) * s, LINE, CFrame.new(0, -0.3 * s, hf - 0.1 * s))
	box(model, head, "Crest", Vector3.new(0.22, 0.4, 0.7) * s, SILVER, CFrame.new(0, 0.78 * s, 0.12 * s) * CFrame.Angles(math.rad(-15), 0, 0))
	box(model, head, "CrestTip", Vector3.new(0.12, 0.14, 0.3) * s, YELLOW, CFrame.new(0, 0.92 * s, 0.5 * s) * CFrame.Angles(math.rad(-30), 0, 0))

	-- Arms: white shoulder caps, lavender arms, white forearm guards, yellow cuffs, white gloves.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		-- Ribbed yellow rolls over the shoulders.
		for k = 0, 3 do
			box(model, torso, "ShoulderRoll", Vector3.new(0.86 - k * 0.06, 0.2, 1.0 - k * 0.04) * s, k % 2 == 0 and YELLOW or YELLOW_SHADE, CFrame.new(side * (1.15 + k * 0.12) * s, (0.98 - k * 0.14) * s, 0) * CFrame.Angles(0, 0, side * -(0.25 + k * 0.18)))
		end
		box(model, torso, "ShoulderRim", Vector3.new(0.6, 0.08, 0.9) * s, WHITE, CFrame.new(side * 1.55 * s, 0.45 * s, 0) * CFrame.Angles(0, 0, side * -0.9))
		local base = CFrame.new(side * 1.48 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.66, 2.2, 0.66) * s, SKIN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Bicep", Vector3.new(0.76, 0.75, 0.76) * s, SKIN_LIGHT, CFrame.new(0, 0.5 * s, -0.02 * s))
		box(model, arm, "ForearmGuard", Vector3.new(0.78, 0.7, 0.78) * s, WHITE, CFrame.new(0, -0.5 * s, 0))
		box(model, arm, "GuardLine", Vector3.new(0.8, 0.06, 0.8) * s, SILVER, CFrame.new(0, -0.3 * s, 0), Enum.Material.Metal)
		box(model, arm, "Cuff", Vector3.new(0.84, 0.24, 0.84) * s, YELLOW, CFrame.new(0, -0.92 * s, 0))
		disc(model, arm, "CuffStud", 0.3 * s, 0.08 * s, GOLD, CFrame.new(side * 0.43 * s, -0.92 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
		local hand = box(model, arm, "Hand", Vector3.new(0.62, 0.56, 0.58) * s, WHITE, CFrame.new(0, -1.3 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.12, 0.36, 0.12) * s, SILVER, CFrame.new(f * 0.14 * s, -0.38 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Legs: lavender thighs, white-silver knee guards, tall yellow boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.48 * s, -2.15 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local leg, weld = box(model, torso, "Leg" .. i, Vector3.new(0.72, 2.4, 0.72) * s, SKIN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.84, 0.95, 0.84) * s, SKIN_LIGHT, CFrame.new(0, 0.65 * s, 0))
		box(model, leg, "KneeGuard", Vector3.new(0.6, 0.42, 0.14) * s, WHITE, CFrame.new(0, 0.05 * s, -0.42 * s))
		disc(model, leg, "KneeStud", 0.18 * s, 0.06 * s, SILVER, CFrame.new(0, 0.05 * s, -0.5 * s), Enum.Material.Metal)
		box(model, leg, "Boot", Vector3.new(0.8, 1.05, 0.8) * s, YELLOW, CFrame.new(0, -0.62 * s, 0))
		box(model, leg, "BootBand", Vector3.new(0.84, 0.14, 0.84) * s, WHITE, CFrame.new(0, -0.1 * s, 0))
		box(model, leg, "ShinTab", Vector3.new(0.34, 0.3, 0.08) * s, YELLOW_SHADE, CFrame.new(0, -0.45 * s, -0.43 * s))
		box(model, leg, "ShinTabHole", Vector3.new(0.14, 0.12, 0.09) * s, LINE, CFrame.new(0.02 * s, -0.45 * s, -0.44 * s))
		box(model, leg, "Foot", Vector3.new(0.68, 0.32, 1.05) * s, GREEN, CFrame.new(0, -1.3 * s, -0.17 * s))
		for k = 0, 2 do
			box(model, leg, "FootRib", Vector3.new(0.7, 0.05, 0.3) * s, YELLOW_SHADE, CFrame.new(0, -1.14 * s, (-0.5 + k * 0.18) * s))
		end
	end
	return model, rig
end

return OverHeavenStand
end

-- ======================================================================
-- MODULE: OverHeavenVFX
-- ======================================================================
__modules["OverHeavenVFX"] = function()
--[[
	TuskActVFX.OverHeavenVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.OverHeavenVFX)

	THE WORLD OVER HEAVEN (DIO, Act 39; server: TuskActs/OverHeaven).
	  * the Stand: OverHeavenStand (lavender, ribbed yellow straps, white
	    ribcage and mask, a gold hip disc, yellow boots)
	  * M1 / finisher, and the time stop's dome, grey and "TOKI WA
	    UGOKIDASU": DIO's own (DioVFX), with holy sparks added
	  * OVERWRITE PUNCH: afterimages from where he was; reality cracking
	    into white-gold shards round who he hits ("OVERWRITTEN")
	  * HEAVENLY LIGHTNING: glowing marks, then bolts from the sky
	  * REALITY OVERWRITE: pages of light peel off where he was; he's
	    somewhere else
	  * OVER HEAVEN (ultimate): a cutscene for him (TuskConfig.Cutscenes.
	    OverHeavenUlt), then the time stop; before it ends every frozen
	    enemy is struck by a pillar of light
	  * THE WAY TO HEAVEN: DIO'S DIARY (tagged "DioDiary", in the mansion)
	    glows and has a prompt only for DIO; a hint when it appears; the
	    ascension cutscene for him (Cutscenes.OverHeaven: the diary opens,
	    its pages fly), a pillar of light for everyone else
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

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
local OverHeavenStand = __require("OverHeavenStand")
local DioVFX = __require("DioVFX")

local OverHeavenVFX = {}
local ACT = 39
local DIO = 21
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, OverHeavenStand.build, { Aura = OverHeavenStand.Aura, AuraLight = OverHeavenStand.AuraLight, Offset = OverHeavenStand.Offset })

local WHITE = Color3.fromRGB(255, 252, 240)
local PEARL = Color3.fromRGB(244, 240, 230)
local GOLD = Color3.fromRGB(255, 206, 80)
local HOLY = Color3.fromRGB(255, 240, 180)
local HEAL = Color3.fromRGB(120, 240, 150)

local stanced = {}

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function nearLocal(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and (r.Position - pos).Magnitude <= range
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

local function word(at, text, color, big)
	local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at), Transparency = 1 })
	label(anchor, text, color or GOLD, big and 1.3 or 0.7, big and 320 or 160, Vector3.new(0, 1, 0))
	task.delay(1.4, function()
		anchor:Destroy()
	end)
end

-- Holy sparks round a point.
local function sparks(at, count, speed)
	VFXLib.burst(at, { Count = count or 10, Color = HOLY, Speed = speed or 14, Lifetime = 0.4 })
end

-- Reality cracking: flat white-gold shards flying out and spinning away.
local function shatter(at, count, size)
	size = size or 1
	for k = 1, count or 10 do
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5)
		dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 1, 0)
		local shard = VFXLib.part({ Size = Vector3.new(0.9, 0.9, 0.06) * size * (0.5 + math.random()), Color = k % 3 == 0 and GOLD or WHITE, Material = Enum.Material.Neon, Transparency = 0.1 })
		local spin = Vector3.new(math.random() * 8, math.random() * 8, math.random() * 8)
		VFXLib.animate(0.5 + math.random() * 0.3, function(a)
			local p = at + dir * (VFXLib.easeOut(a) * 7 * size)
			shard.CFrame = CFrame.new(p) * CFrame.Angles(spin.X * a, spin.Y * a, spin.Z * a)
			shard.Transparency = 0.1 + 0.9 * a
		end, function()
			shard:Destroy()
		end)
	end
end

-- A ghost of him left behind (where he WAS, before reality was rewritten).
local function afterimage(at, look, time)
	local body = VFXLib.part({ Size = Vector3.new(2, 2.2, 1), CFrame = CFrame.lookAt(at, at + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	local head = VFXLib.part({ Size = Vector3.new(1.1, 1.1, 1.1), CFrame = CFrame.lookAt(at + Vector3.new(0, 1.7, 0), at + Vector3.new(0, 1.7, 0) + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	local legs = VFXLib.part({ Size = Vector3.new(2, 2, 1), CFrame = CFrame.lookAt(at - Vector3.new(0, 2, 0), at - Vector3.new(0, 2, 0) + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	VFXLib.animate(time or 0.6, function(a)
		body.Transparency = 0.3 + 0.7 * a
		head.Transparency = 0.3 + 0.7 * a
		legs.Transparency = 0.3 + 0.7 * a
	end, function()
		body:Destroy()
		head:Destroy()
		legs:Destroy()
	end)
end

-- A bolt of holy lightning from the sky down onto `at`.
local function bolt(at, width, big)
	local top = at + Vector3.new((math.random() - 0.5) * 6, 60, (math.random() - 0.5) * 6)
	local pts = { top }
	local n = 7
	for k = 1, n - 1 do
		local f = k / n
		table.insert(pts, top:Lerp(at, f) + Vector3.new((math.random() - 0.5) * 4, 0, (math.random() - 0.5) * 4))
	end
	table.insert(pts, at)
	local segs = {}
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		local seg = VFXLib.part({ Size = Vector3.new(width, width, (b - a).Magnitude + width), CFrame = CFrame.lookAt((a + b) / 2, b), Color = k % 2 == 0 and WHITE or HOLY, Material = Enum.Material.Neon, Transparency = 0 })
		table.insert(segs, seg)
	end
	local flash = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.1 })
	flash.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color = HOLY
	light.Range = big and 30 or 18
	light.Brightness = 6
	light.Parent = flash
	VFXLib.animate(big and 0.45 or 0.3, function(a)
		for _, s in ipairs(segs) do
			s.Transparency = a
		end
		local d = (big and 12 or 7) * VFXLib.easeOut(a)
		flash.Size = Vector3.new(d, d, d)
		flash.Transparency = 0.1 + 0.9 * a
		light.Brightness = 6 * (1 - a)
	end, function()
		for _, s in ipairs(segs) do
			s:Destroy()
		end
		flash:Destroy()
	end)
	TuskVFX.CreateGroundCracks(at, { Radius = big and 9 or 6, Color = GOLD })
	sparks(at, big and 16 or 8, 18)
end

-- A pillar of light from the heavens.
local function pillar(at, radius, time, height)
	height = height or 200
	local beam = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, radius * 2, radius * 2), CFrame = CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = HOLY, Material = Enum.Material.Neon, Transparency = 1 })
	beam.Shape = Enum.PartType.Cylinder
	local core = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, radius, radius), CFrame = beam.CFrame, Color = WHITE, Material = Enum.Material.Neon, Transparency = 1 })
	core.Shape = Enum.PartType.Cylinder
	VFXLib.animate(time, function(a)
		local show = math.min(1, a * 6) * (a > 0.8 and (1 - a) / 0.2 or 1)
		beam.Transparency = 1 - 0.55 * show
		core.Transparency = 1 - 0.85 * show
	end, function()
		beam:Destroy()
		core:Destroy()
	end)
	return beam
end

local function setModelTransparency(model, t)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = t
		end
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local move, phase = data.Move, data.Phase
	if move == "OverwritePunch" then
		if phase == "Blink" then
			if data.From and data.To and (data.To - data.From).Magnitude > 2 then
				local dir = data.To - data.From
				for k = 0, 2 do
					afterimage(data.From + dir * (k / 3), dir.Unit, 0.35 + k * 0.12)
				end
				shatter(data.From, 6, 0.7)
			end
			TuskAnimation.play(character, "DIO_M1_4")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.8, 1, -3.6), Duration = (data.Windup or 0.28) + 0.2 })
			VFXLib.sound(sounds.Swing, root, 0.6, 0.8)
		elseif phase == "Hit" and data.Position then
			shatter(data.Position, 16, 1.1)
			TuskVFX.CreateImpactStar(data.Position, { Size = 4, Rays = 8, Color = WHITE, Color2 = GOLD, Duration = 0.18 })
			local head = data.Target and data.Target:FindFirstChild("Head")
			if head then
				label(head, "OVERWRITTEN", GOLD, 1.6, 300)
			end
			word(data.Position + Vector3.new(0, 2, 0), "MUDA!", GOLD, true)
			if nearLocal(data.Position, 40) then
				CameraFX.shake(0.5, 0.25)
			end
			VFXLib.sound(sounds.HeavyHit or sounds.Swing, data.Position, 0.8, 0.8)
		elseif phase == "Whiff" and data.Position then
			sparks(data.Position, 6, 10)
		end
	elseif move == "HeavenlyLightning" then
		if phase == "Mark" then
			TuskAnimation.play(character, "DIOZaWarudo")
			TuskStand.action(character, "Loom", { Target = CFrame.new(1.2, 3.2, 1.5), Duration = (data.Windup or 0.35) + #(data.Spots or {}) * (data.Gap or 0.16) + 0.3 })
			for k, at in ipairs(data.Spots or {}) do
				local r = (data.Radius or 6) * (k == #data.Spots and 1.3 or 1)
				local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, r * 2, r * 2), CFrame = CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.7 })
				ring.Shape = Enum.PartType.Cylinder
				local life = (data.Windup or 0.35) + (k - 1) * (data.Gap or 0.16)
				VFXLib.animate(life, function(a)
					ring.Transparency = 0.7 - 0.4 * a
				end, function()
					ring:Destroy()
				end)
			end
		elseif phase == "Strike" and data.Position then
			bolt(data.Position, data.Last and 1.4 or 0.8, data.Last)
			if nearLocal(data.Position, 50) then
				CameraFX.shake(data.Last and 0.5 or 0.25, 0.2)
			end
			VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, data.Position, data.Last and 0.7 or 0.45, 1.3)
		end
	elseif move == "RealityOverwrite" and phase == "Rewrite" then
		local from, to = data.From or root.Position, data.To or root.Position
		afterimage(from, root.CFrame.LookVector, 0.8)
		-- Pages of light peel away from where he was.
		for k = 1, 12 do
			local page = VFXLib.part({ Size = Vector3.new(1.2, 1.6, 0.05), Color = k % 4 == 0 and GOLD or WHITE, Material = Enum.Material.Neon, Transparency = 0.2 })
			local a0 = k / 12 * math.pi * 2
			VFXLib.animate(0.7, function(a)
				local ang = a0 + a * 3
				local p = from + Vector3.new(math.cos(ang) * (1.5 + a * 3), a * 5, math.sin(ang) * (1.5 + a * 3))
				page.CFrame = CFrame.lookAt(p, from) * CFrame.Angles(0, 0, a * 2)
				page.Transparency = 0.2 + 0.8 * a
			end, function()
				page:Destroy()
			end)
		end
		if (to - from).Magnitude > 2 then
			shatter(to, 10, 0.8)
		end
		sparks(to + Vector3.new(0, 1, 0), 12, 8)
		if data.Heal and data.Heal > 0 then
			local head = character:FindFirstChild("Head")
			label(head, "+" .. math.floor(data.Heal) .. "  REWRITTEN", HEAL, 1.2, 220)
		end
		VFXLib.sound(sounds.AwakeningBuild or sounds.Swing, root, 0.5, 1.4)
	end
end

---------------------------------------------------------------------------
-- OVER HEAVEN: the ultimate's cutscene (for him)
---------------------------------------------------------------------------
local lastUltCut

local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.OverHeavenUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local stand = TuskStand.get and TuskStand.get(character)
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local function standHead()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(1.4, 3.2, 2.2)).Position
	end
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.25, time * 0.25, time * 0.5 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "OverHeavenUltCut"
	look.Parent = Lighting
	local ok = Cutscenes.play({
		-- 1. He looks up; light pours down on him.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3.2 + right * 0.8 - Vector3.new(0, 1, 0), h + Vector3.new(0, 0.4, 0)) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.4 + right * 0.6 - Vector3.new(0, 0.8, 0), h + Vector3.new(0, 0.3, 0)) or nil
		end, Time = T[1], FOV = { 44, 36 }, Title = "THIS IS...", Color = GOLD },
		-- 2. The World Over Heaven's face, its eyes burning gold.
		{ From = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 3 - right * 0.6, s) or nil
		end, To = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 2 - right * 0.3, s) or nil
		end, Time = T[2], FOV = { 40, 30 } },
		-- 3. Pulling far back as the whole world turns white, then stops.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 8 + Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 3, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 22 + right * 6 + Vector3.new(0, 10, 0), root.Position + Vector3.new(0, 4, 0)) or nil
		end, Time = T[3], FOV = { 55, 68 }, Title = "THE WORLD OVER HEAVEN!", Subtitle = "REALITY IS MINE TO OVERWRITE", Color = WHITE },
	}, { Priority = 2, Skippable = true, OnEnd = function()
		look:Destroy()
	end })
	if not ok then
		look:Destroy()
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.8, 2.2), Duration = time + 0.4 })
	pillar(root.Position - Vector3.new(0, 3, 0), 3, T[1] + T[2] + 0.4)
	task.delay(T[1], function()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		if h then
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Range = 12
			light.Brightness = 6
			light.Parent = h
			task.delay(T[2] + 0.3, function()
				light:Destroy()
			end)
		end
		CameraFX.shake(0.3, T[2])
	end)
	task.delay(T[1] + T[2], function()
		-- A white-out, and a halo of light racing outward.
		VFXLib.animate(T[3], function(a)
			local w = a < 0.3 and a / 0.3 or 1 - (a - 0.3) / 0.7 * 0.6
			look.Brightness = 0.5 * w
			look.Saturation = -0.8 * a
			look.Contrast = 0.2 * a
		end)
		local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 2, 2), CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, math.pi / 2), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.2 })
		ring.Shape = Enum.PartType.Cylinder
		VFXLib.animate(T[3], function(a)
			local d = 140 * VFXLib.easeOut(a)
			ring.Size = Vector3.new(0.3, d, d)
			ring.Transparency = 0.2 + 0.8 * a
		end, function()
			ring:Destroy()
		end)
		shatter(root.Position + Vector3.new(0, 3, 0), 20, 1.4)
		CameraFX.fovPunch(-14, 0.5)
	end)
	return true
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIOZaWarudo")
		TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = (data.Windup or 3.2) + 0.6 })
		if not (Common.isLocal(character) and ultCutscene(character, data.Windup or 3.2)) then
			label(character:FindFirstChild("Head"), "THE WORLD OVER HEAVEN!", WHITE, 2.2, 400)
			pillar(root.Position - Vector3.new(0, 3, 0), 3, data.Windup or 3.2)
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.7, 0.8)
	elseif data.Phase == "Stop" or data.Phase == "Resume" then
		-- DIO's own dome, grey and time moving again.
		DioVFX.handle("Ultimate", data)
		if data.Phase == "Stop" and data.Position then
			shatter(data.Position + Vector3.new(0, 3, 0), 14, 1.2)
		end
	elseif data.Phase == "Overwrite" then
		for _, target in ipairs(data.Targets or {}) do
			local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
			if tr then
				pillar(tr.Position - Vector3.new(0, 3, 0), 2.2, 0.9, 120)
				bolt(tr.Position - Vector3.new(0, 2.5, 0), 1.2, true)
				shatter(tr.Position, 12, 1)
				label(target:FindFirstChild("Head"), "OVERWRITE", GOLD, 1.6, 320)
			end
		end
		if data.Position and nearLocal(data.Position, 90) then
			CameraFX.shake(0.6, 0.4)
		end
		if character and character:FindFirstChild("Head") then
			label(character:FindFirstChild("Head"), "REALITY: OVERWRITTEN", WHITE, 1.8, 360)
		end
	end
end

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN (WorldFX "OverHeaven")
---------------------------------------------------------------------------
local function ascendCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.OverHeaven == false then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local centre = root.Position
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local T = { time * 0.18, time * 0.17, time * 0.22, time * 0.2, time * 0.23 }
	local props = {}
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "OverHeavenAscend"
	look.Parent = Lighting
	local function cleanup()
		for _, p in ipairs(props) do
			if p.Parent then
				p:Destroy()
			end
		end
		look:Destroy()
	end
	-- DIO'S DIARY: open in the air before him, its pages tearing loose and circling him.
	local bookAt = centre + fwd * 3 + Vector3.new(0, 2.2, 0)
	local leftCover = VFXLib.part({ Size = Vector3.new(1.3, 0.12, 1.7), Color = Color3.fromRGB(110, 20, 28), Material = Enum.Material.Fabric, Transparency = 0 })
	local rightCover = VFXLib.part({ Size = Vector3.new(1.3, 0.12, 1.7), Color = Color3.fromRGB(110, 20, 28), Material = Enum.Material.Fabric, Transparency = 0 })
	local leftPages = VFXLib.part({ Size = Vector3.new(1.2, 0.1, 1.6), Color = Color3.fromRGB(240, 228, 196), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local rightPages = VFXLib.part({ Size = Vector3.new(1.2, 0.1, 1.6), Color = Color3.fromRGB(240, 228, 196), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local bookGlow = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), Color = GOLD, Material = Enum.Material.ForceField, Transparency = 0.4 })
	bookGlow.Shape = Enum.PartType.Ball
	for _, p in ipairs({ leftCover, rightCover, leftPages, rightPages, bookGlow }) do
		table.insert(props, p)
	end
	VFXLib.animate(T[1] + T[2] + T[3] * 0.6, function(a)
		local open = math.min(1, a * 3) * 0.9
		local base = CFrame.lookAt(bookAt + Vector3.new(0, math.sin(a * 8) * 0.15 + a * 1.5, 0), centre + Vector3.new(0, 1.6, 0)) * CFrame.Angles(math.rad(-60), 0, 0)
		leftCover.CFrame = base * CFrame.Angles(0, 0, open) * CFrame.new(-0.65, 0, 0)
		rightCover.CFrame = base * CFrame.Angles(0, 0, -open) * CFrame.new(0.65, 0, 0)
		leftPages.CFrame = leftCover.CFrame * CFrame.new(0.03, 0.1, 0)
		rightPages.CFrame = rightCover.CFrame * CFrame.new(-0.03, 0.1, 0)
		bookGlow.CFrame = base
		if a > 0.85 then
			local f = (a - 0.85) / 0.15
			for _, p in ipairs({ leftCover, rightCover, leftPages, rightPages }) do
				p.Transparency = f
			end
			bookGlow.Transparency = 0.4 + 0.6 * f
		end
	end)
	for k = 1, 14 do
		local page = VFXLib.part({ Size = Vector3.new(0.9, 0.04, 1.2), Color = Color3.fromRGB(244, 234, 206), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
		table.insert(props, page)
		local a0 = k / 14 * math.pi * 2
		local delay0 = k * 0.08
		VFXLib.animate(T[1] + T[2] + T[3] * 0.6, function(a)
			local u = math.clamp(a * 1.4 - delay0 * 0.3, 0, 1)
			local ang = a0 + u * 7
			local r = 1 + u * 4
			local p = bookAt:Lerp(centre + Vector3.new(math.cos(ang) * r, 1 + u * 6, math.sin(ang) * r), u)
			page.CFrame = CFrame.new(p) * CFrame.Angles(u * 6 + k, ang, u * 3)
			if a > 0.85 then
				page.Transparency = (a - 0.85) / 0.15
			end
		end)
	end
	-- The new Stand, built beside him (it fades in as the old gold fades out).
	local okBuild, model = pcall(OverHeavenStand.build, 1.15)
	if okBuild and model then
		model.Parent = VFXLib.Folder
		model:PivotTo(root.CFrame * CFrame.new(2.4, 2.2, 2.6))
		setModelTransparency(model, 1)
		table.insert(props, model)
	else
		model = nil
	end
	local standAt = (root.CFrame * CFrame.new(2.4, 3.2, 2.6)).Position
	local ok = Cutscenes.play({
		-- 1. Low and wide: the diary opens; its pages wheel round him.
		{ From = CFrame.lookAt(centre + fwd * 14 - right * 6 + Vector3.new(0, -1, 0), centre + Vector3.new(0, 2.5, 0)), To = CFrame.lookAt(centre + fwd * 10 - right * 3 + Vector3.new(0, 0, 0), centre + Vector3.new(0, 3, 0)), Time = T[1], FOV = { 60, 52 }, Title = "DIO'S DIARY", Subtitle = "THE WAY TO HEAVEN IS WRITTEN HERE", Color = GOLD },
		-- 2. His face, lit from above.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3 + Vector3.new(0, -0.8, 0), h + Vector3.new(0, 0.6, 0)) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 + Vector3.new(0, -0.6, 0), h + Vector3.new(0, 0.5, 0)) or nil
		end, Time = T[2], FOV = { 42, 34 }, Title = "...HEAVEN", Subtitle = "I HAVE FOUND THE WAY", Color = HOLY },
		-- 3. The World, turning white.
		{ From = CFrame.lookAt(standAt + fwd * 6 + right * 2, standAt), To = CFrame.lookAt(standAt + fwd * 4.5 + right * 1, standAt), Time = T[3], FOV = { 48, 40 }, Title = "THE WORLD...", Color = PEARL },
		-- 4. Its eyes light: a burst of light.
		{ From = CFrame.lookAt(standAt + fwd * 4.5 - right * 1, standAt + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(standAt + fwd * 8 - right * 3 + Vector3.new(0, 1, 0), standAt + Vector3.new(0, 1, 0)), Time = T[4], FOV = { 46, 58 }, Title = "OVER HEAVEN", Color = GOLD },
		-- 5. A crane up the pillar of light into the sky.
		{ From = CFrame.lookAt(centre + fwd * 16 + right * 8 + Vector3.new(0, 3, 0), centre + Vector3.new(0, 4, 0)), To = CFrame.lookAt(centre + fwd * 26 + right * 12 + Vector3.new(0, 26, 0), centre + Vector3.new(0, 16, 0)), Time = T[5], FOV = { 60, 70 }, Title = "THE WORLD OVER HEAVEN", Subtitle = "REALITY ITSELF IS MINE TO OVERWRITE", Color = WHITE },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	TuskAnimation.play(character, "DIOZaWarudo")
	-- 1-2: warm gold light; a beam comes down on him.
	VFXLib.animate(T[1] + T[2], function(a)
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 236, 190), a)
		look.Brightness = 0.1 * a
	end)
	task.delay(T[1] * 0.6, function()
		table.insert(props, pillar(centre - Vector3.new(0, 3, 0), 4, time - T[1] * 0.6 + 0.3))
		CameraFX.shake(0.2, T[2])
	end)
	-- 3: the new Stand fades in beside him; the old one goes.
	task.delay(T[1] + T[2], function()
		local stand = TuskStand.get and TuskStand.get(character)
		if stand and stand.Model then
			for _, d in ipairs(stand.Model:GetDescendants()) do
				if d:IsA("BasePart") then
					local base = d.Transparency
					VFXLib.animate(T[3] * 0.8, function(a)
						if d.Parent then
							d.Transparency = base + (1 - base) * a
						end
					end)
				end
			end
		end
		if model then
			VFXLib.animate(T[3], function(a)
				if model.Parent then
					setModelTransparency(model, 1 - a)
					model:PivotTo(root.CFrame * CFrame.new(2.4, 2.2 + a * 0.6, 2.6))
				end
			end)
		end
		shatter(standAt, 12, 0.8)
	end)
	-- 4: the burst.
	task.delay(T[1] + T[2] + T[3], function()
		local flash = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(standAt), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0 })
		flash.Shape = Enum.PartType.Ball
		VFXLib.animate(0.6, function(a)
			local d = 2 + 30 * VFXLib.easeOut(a)
			flash.Size = Vector3.new(d, d, d)
			flash.Transparency = a
		end, function()
			flash:Destroy()
		end)
		VFXLib.animate(0.4, function(a)
			look.Brightness = 0.1 + 0.5 * (1 - a)
		end)
		shatter(standAt, 24, 1.5)
		CameraFX.shake(0.6, 0.5)
		CameraFX.fovPunch(-10, 0.5)
		if model then
			VFXLib.animate(T[4] + T[5], function(a)
				if model.Parent then
					model:PivotTo(root.CFrame * CFrame.new(2.4, 2.8 + a * 3, 2.6) * CFrame.Angles(0, a * 0.6, 0))
				end
			end)
		end
	end)
	return true
end

local function onWorld(kind, data)
	if kind ~= "OverHeaven" or typeof(data) ~= "table" then
		return
	end
	local character = data.Character
	local mine = localPlayer and data.Player == localPlayer.UserId
	if data.Phase == "Diary" then
		-- DIO hears about it.
		local c = localPlayer and localPlayer.Character
		if c and c:GetAttribute("TuskAct") == DIO then
			label(c:FindFirstChild("Head"), "DIO'S DIARY IS HIDDEN IN THE MANSION", GOLD, 3.5, 440)
		end
	elseif data.Phase == "DiaryTaken" then
		local c = localPlayer and localPlayer.Character
		if not mine and c then
			label(c:FindFirstChild("Head"), string.upper(data.Name or "DIO") .. " HAS READ DIO'S DIARY", HOLY, 3, 400)
		end
	elseif data.Phase == "Ascend" then
		local time = data.Time or 8
		if not (mine and typeof(character) == "Instance" and ascendCutscene(character, time)) and data.Position then
			-- For everyone else: a pillar of light where he stands.
			pillar(data.Position - Vector3.new(0, 3, 0), 5, time)
			if nearLocal(data.Position, 120) and typeof(character) == "Instance" then
				label(character:FindFirstChild("Head"), "DIO IS ASCENDING TO HEAVEN", HOLY, 3, 380)
			end
		end
	elseif data.Phase == "Awakened" and typeof(character) == "Instance" then
		label(character:FindFirstChild("Head"), "THE WORLD OVER HEAVEN", WHITE, 2.6, 420)
		local r = character:FindFirstChild("HumanoidRootPart")
		if r then
			shatter(r.Position + Vector3.new(0, 2, 0), 18, 1.2)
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
				TuskAnimation.hold(character, "DIOStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "DIOStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function OverHeavenVFX.handle(name, data)
	if name == "M1" then
		DioVFX.handle("M1", data)
		local root = Common.rootOf(data.Character)
		if root and (data.Index or 1) == 4 then
			sparks((root.CFrame * CFrame.new(0, 1, -3.5)).Position, 12, 16)
		end
	elseif name == "M1Finisher" then
		DioVFX.handle("M1Finisher", data)
		if data.Position then
			shatter(data.Position, 8, 0.8)
		end
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
-- DIO'S DIARY: only DIO sees it glow, and only DIO gets its prompt.
local CollectionService = game:GetService("CollectionService")
local diaryLit = {}
local toldDiary = false
local function stepDiary()
	local c = localPlayer and localPlayer.Character
	local isDio = c ~= nil and c:GetAttribute("TuskAct") == DIO
	local any = false
	for _, model in ipairs(CollectionService:GetTagged("DioDiary")) do
		any = true
		local prompt = model:FindFirstChild("ReadDiary", true)
		if prompt then
			prompt.Enabled = isDio
		end
		local fx = diaryLit[model]
		if isDio and not fx and model.PrimaryPart then
			local h = Instance.new("Highlight")
			h.FillColor = GOLD
			h.FillTransparency = 0.5
			h.OutlineColor = HOLY
			h.Adornee = model
			h.Parent = VFXLib.Folder
			local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = model.PrimaryPart.CFrame, Transparency = 1 })
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Range = 14
			light.Brightness = 2
			light.Parent = anchor
			diaryLit[model] = { h, anchor }
		elseif not isDio and fx then
			fx[1]:Destroy()
			fx[2]:Destroy()
			diaryLit[model] = nil
		end
	end
	for model, fx in pairs(diaryLit) do
		if not model.Parent then
			fx[1]:Destroy()
			fx[2]:Destroy()
			diaryLit[model] = nil
		end
	end
	-- The first time he's DIO while it's out there: a hint.
	if isDio and any and not toldDiary then
		toldDiary = true
		label(c:FindFirstChild("Head"), "DIO'S DIARY IS HIDDEN IN THE MANSION", GOLD, 3.5, 440)
	elseif not isDio then
		toldDiary = false
	end
end

function OverHeavenVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepDiary()
	end
end

Net.get("WorldFX").OnClientEvent:Connect(onWorld)

return OverHeavenVFX
end

-- ======================================================================
-- MODULE: TheWorldDioStand
-- ======================================================================
__modules["TheWorldDioStand"] = function()
--[[
	TuskActVFX.TheWorldDioStand  (StarterPlayerScripts.SpinClient.TuskActVFX.TheWorldDioStand)

	THE WORLD (DIO, Part 3), blocky. A different Stand from Diego's The
	World (TheWorldStand, the padded knight from Part 7):
	  * a tall, muscular GOLDEN body with sharp green trim lines
	  * the head: a helmet with a crest sweeping back to a point, a
	    FACEPLATE over the mouth (green seams), narrow white eyes, small
	    fins at the ears
	  * two HOSES running from the back of its head down into its back
	  * rounded gold shoulder guards rimmed in green; green wrist and
	    ankle bands; a gold belt with a green buckle
	  * HEART-shaped guards on both knees, and a heart on its chest
	Registered with TuskStandModels by DioVFX, so TuskStand floats it
	behind DIO with a golden aura.
]]

local TheWorldDioStand = {}

local GOLD = Color3.fromRGB(240, 200, 60)
local GOLD_SHADE = Color3.fromRGB(198, 154, 38)
local GOLD_LIGHT = Color3.fromRGB(255, 228, 120)
local GREEN = Color3.fromRGB(56, 156, 112)
local GREEN_DARK = Color3.fromRGB(30, 100, 72)
local LINE = Color3.fromRGB(110, 80, 20)
local EYE = Color3.fromRGB(255, 252, 235)
local HOSE = Color3.fromRGB(48, 120, 90)

TheWorldDioStand.Aura = Color3.fromRGB(255, 214, 70)
TheWorldDioStand.AuraLight = Color3.fromRGB(255, 244, 190)
TheWorldDioStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- A rod from a to b in the parent's space.
local function rod(model, parent, name, a, b, d, color)
	local len = (b - a).Magnitude
	local mid = (a + b) / 2
	local p = box(model, parent, name, Vector3.new(len + d * 0.4, d, d), color, CFrame.lookAt(mid, b) * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A heart facing forward (-Z of `cf`): two lobes and a point, green rim.
local function heart(model, parent, cf, size, s)
	local h = size * s
	for _, side in ipairs({ -1, 1 }) do
		box(model, parent, "HeartLobe", Vector3.new(0.09 * s, h * 0.6, h * 0.6), GOLD_LIGHT, cf * CFrame.new(side * h * 0.2, h * 0.14, -0.01 * s) * CFrame.Angles(0, math.pi / 2, 0)).Shape = Enum.PartType.Cylinder
		box(model, parent, "HeartLobeRim", Vector3.new(0.07 * s, h * 0.72, h * 0.72), GREEN, cf * CFrame.new(side * h * 0.2, h * 0.14, 0.02 * s) * CFrame.Angles(0, math.pi / 2, 0)).Shape = Enum.PartType.Cylinder
	end
	box(model, parent, "HeartPoint", Vector3.new(h * 0.56, h * 0.56, 0.09 * s), GOLD_LIGHT, cf * CFrame.new(0, -h * 0.1, -0.01 * s) * CFrame.Angles(0, 0, math.pi / 4))
	box(model, parent, "HeartRim", Vector3.new(h * 0.74, h * 0.74, 0.06 * s), GREEN, cf * CFrame.new(0, -h * 0.1, 0.02 * s) * CFrame.Angles(0, 0, math.pi / 4))
end

function TheWorldDioStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "TheWorldDio"
	local rig = { Joints = {} }

	local torso = newPart(model, "Body", Vector3.new(2.3, 1.9, 1.12) * s, GOLD)
	torso.Reflectance = 0.12
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.56 * s
	-- Chest plates with green trim lines, a heart in the middle.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Pec", Vector3.new(0.95, 0.6, 0.12) * s, GOLD_LIGHT, CFrame.new(side * 0.5 * s, 0.42 * s, front - 0.03 * s))
		box(model, torso, "Trim", Vector3.new(0.06, 1.5, 0.13) * s, GREEN, CFrame.new(side * 0.98 * s, -0.05 * s, front - 0.04 * s) * CFrame.Angles(0, 0, side * 0.12))
		box(model, torso, "TrimV", Vector3.new(0.06, 0.9, 0.13) * s, GREEN, CFrame.new(side * 0.32 * s, -0.75 * s, front - 0.04 * s) * CFrame.Angles(0, 0, side * -0.35))
	end
	heart(model, torso, CFrame.new(0, 0.1 * s, front - 0.08 * s), 0.5, s)
	box(model, torso, "Waist", Vector3.new(1.6, 0.85, 0.92) * s, GOLD_SHADE, CFrame.new(0, -1.3 * s, 0))
	for k = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			box(model, torso, "Ab", Vector3.new(0.36, 0.22, 0.06) * s, GOLD_LIGHT, CFrame.new(side * 0.21 * s, (-0.38 - k * 0.28) * s, front - 0.02 * s))
		end
	end
	box(model, torso, "Belt", Vector3.new(1.72, 0.28, 1.0) * s, GOLD_SHADE, CFrame.new(0, -1.68 * s, 0))
	box(model, torso, "Buckle", Vector3.new(0.42, 0.3, 0.08) * s, GREEN, CFrame.new(0, -1.68 * s, -0.52 * s))
	box(model, torso, "Hips", Vector3.new(1.7, 0.5, 0.95) * s, GOLD, CFrame.new(0, -2.0 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.55, 0.45, 0.55) * s, GOLD_SHADE, CFrame.new(0, 1.12 * s, 0))

	-- Head: crest sweeping back, faceplate over the mouth, narrow eyes.
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.52 * s, 0)
	local head, headWeld = box(model, torso, "Head", Vector3.new(0.78, 0.95, 0.82) * s, GOLD, headBase * headOffset)
	head.Reflectance = 0.1
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.41 * s
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.22, 0.07, 0.05) * s, EYE, CFrame.new(side * 0.17 * s, 0.1 * s, hf - 0.02 * s) * CFrame.Angles(0, 0, side * -0.2), Enum.Material.Neon)
		box(model, head, "Brow", Vector3.new(0.28, 0.07, 0.07) * s, LINE, CFrame.new(side * 0.17 * s, 0.17 * s, hf - 0.03 * s) * CFrame.Angles(0, 0, side * -0.2))
		box(model, head, "Fin", Vector3.new(0.08, 0.45, 0.4) * s, GOLD_LIGHT, CFrame.new(side * 0.43 * s, 0.05 * s, 0.05 * s) * CFrame.Angles(0, 0, side * -0.3))
	end
	-- The faceplate: a mask over the lower face with green seams.
	box(model, head, "Faceplate", Vector3.new(0.7, 0.38, 0.1) * s, GOLD_LIGHT, CFrame.new(0, -0.24 * s, hf - 0.04 * s))
	for _, x in ipairs({ -0.18, 0, 0.18 }) do
		box(model, head, "Seam", Vector3.new(0.03, 0.34, 0.11) * s, GREEN_DARK, CFrame.new(x * s, -0.24 * s, hf - 0.045 * s))
	end
	box(model, head, "Nose", Vector3.new(0.1, 0.18, 0.08) * s, GOLD_SHADE, CFrame.new(0, 0.0, hf - 0.04 * s))
	-- Helmet cap and the crest sweeping back to a point.
	box(model, head, "Helmet", Vector3.new(0.86, 0.28, 0.9) * s, GOLD_SHADE, CFrame.new(0, 0.42 * s, 0.02 * s))
	box(model, head, "HelmetRim", Vector3.new(0.88, 0.07, 0.92) * s, GREEN, CFrame.new(0, 0.29 * s, 0.02 * s))
	for k = 0, 3 do
		local f = k / 3
		box(model, head, "Crest", Vector3.new((0.5 - f * 0.3) * s, (0.22 - f * 0.08) * s, (0.5 + f * 0.1) * s), k % 2 == 0 and GOLD_LIGHT or GOLD, CFrame.new(0, (0.58 + f * 0.25) * s, (0.05 + f * 0.45) * s) * CFrame.Angles(math.rad(-25 - f * 15), 0, 0))
	end
	box(model, head, "CrestTip", Vector3.new(0.12, 0.12, 0.4) * s, GREEN, CFrame.new(0, 0.86 * s, 0.75 * s) * CFrame.Angles(math.rad(-40), 0, 0))
	-- Two hoses from the back of the head down into its back.
	for _, side in ipairs({ -1, 1 }) do
		local a = Vector3.new(side * 0.22, 1.8, 0.42) * s
		local m = Vector3.new(side * 0.32, 1.4, 0.85) * s
		local b = Vector3.new(side * 0.45, 0.7, 0.6) * s
		rod(model, torso, "Hose", a, m, 0.14 * s, HOSE)
		rod(model, torso, "Hose", m, b, 0.14 * s, HOSE)
		ball(model, torso, "HoseBend", 0.14 * s, HOSE, CFrame.new(m))
		ball(model, torso, "HosePlug", 0.22 * s, GREEN_DARK, CFrame.new(b))
	end

	-- Arms: rounded shoulder guards rimmed in green, green wrist bands.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		box(model, torso, "ShoulderGuard", Vector3.new(0.95, 0.55, 1.0) * s, GOLD_LIGHT, CFrame.new(side * 1.45 * s, 0.78 * s, 0) * CFrame.Angles(0, 0, side * -0.25))
		box(model, torso, "ShoulderRim", Vector3.new(0.98, 0.08, 1.03) * s, GREEN, CFrame.new(side * 1.47 * s, 0.55 * s, 0) * CFrame.Angles(0, 0, side * -0.25))
		local base = CFrame.new(side * 1.5 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.68, 2.2, 0.68) * s, GOLD, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Bicep", Vector3.new(0.76, 0.7, 0.76) * s, GOLD_LIGHT, CFrame.new(0, 0.5 * s, -0.02 * s))
		box(model, arm, "ArmLine", Vector3.new(0.05, 1.6, 0.05) * s, GREEN, CFrame.new(side * 0.36 * s, 0.1 * s, 0))
		box(model, arm, "Forearm", Vector3.new(0.76, 0.75, 0.76) * s, GOLD_SHADE, CFrame.new(0, -0.5 * s, 0))
		box(model, arm, "WristBand", Vector3.new(0.82, 0.18, 0.82) * s, GREEN, CFrame.new(0, -0.88 * s, 0))
		local hand = box(model, arm, "Hand", Vector3.new(0.62, 0.56, 0.58) * s, GOLD, CFrame.new(0, -1.3 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.12, 0.36, 0.12) * s, GOLD_SHADE, CFrame.new(f * 0.14 * s, -0.38 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Legs: heart-shaped knee guards, green ankle bands.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.48 * s, -2.15 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local leg, weld = box(model, torso, "Leg" .. i, Vector3.new(0.72, 2.4, 0.72) * s, GOLD, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.82, 0.9, 0.82) * s, GOLD_LIGHT, CFrame.new(0, 0.68 * s, 0))
		heart(model, leg, CFrame.new(0, 0.0, -0.42 * s), 0.6, s)
		box(model, leg, "Shin", Vector3.new(0.7, 0.75, 0.74) * s, GOLD_SHADE, CFrame.new(0, -0.6 * s, 0))
		box(model, leg, "AnkleBand", Vector3.new(0.78, 0.16, 0.78) * s, GREEN, CFrame.new(0, -1.05 * s, 0))
		box(model, leg, "Foot", Vector3.new(0.66, 0.3, 1.0) * s, GOLD_SHADE, CFrame.new(0, -1.3 * s, -0.17 * s))
	end
	return model, rig
end

return TheWorldDioStand
end
end
