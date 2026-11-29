--[[
	WeatherReport_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Weather Report (Part 6): Weather Report.
	Its other half is WeatherReport_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "weatherreport" or __expect.Side ~= "client") then
		error("this is the code for WeatherReport_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to WeatherReport_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: WeatherReportStand
-- ======================================================================
__modules["WeatherReportStand"] = function()
--[[
	TuskActVFX.WeatherReportStand  (StarterPlayerScripts.SpinClient.TuskActVFX.WeatherReportStand)

	WEATHER REPORT (the Stand), blocky:
	  * a tall, smooth PALE body (white with a lavender tint) with slate
	    blue lines down it like weather fronts
	  * soft CLOUD PUFFS piled on its shoulders and round its waist
	  * a domed helmet with a crest of cloud on top, a dark faceplate with
	    a glowing pale-blue VISOR slit for eyes
	  * a RAINDROP emblem on its chest; small cloud puffs at its wrists and
	    ankles
	Registered with TuskStandModels by WeatherReportVFX, so TuskStand
	floats it behind him with a pale aura.
]]

local WeatherReportStand = {}

local WHITE = Color3.fromRGB(236, 238, 248)
local LAVENDER = Color3.fromRGB(204, 206, 236)
local SLATE = Color3.fromRGB(80, 96, 150)
local DARK = Color3.fromRGB(40, 46, 76)
local VISOR = Color3.fromRGB(160, 220, 255)
local DROP = Color3.fromRGB(120, 180, 240)
local CLOUD = Color3.fromRGB(250, 250, 255)
local CLOUD_SHADE = Color3.fromRGB(214, 218, 236)

WeatherReportStand.Aura = Color3.fromRGB(190, 210, 245)
WeatherReportStand.AuraLight = Color3.fromRGB(235, 245, 255)
WeatherReportStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

-- A little heap of cloud puffs round `cf`.
local function puffs(model, parent, cf, size, count)
	for k = 1, count do
		local a = k / count * math.pi * 2
		local r = size * 0.35
		ball(model, parent, "CloudPuff", size * (0.55 + (k % 3) * 0.12), k % 2 == 0 and CLOUD_SHADE or CLOUD, cf * CFrame.new(math.cos(a) * r, (k % 2) * size * 0.15, math.sin(a) * r))
	end
end

function WeatherReportStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "WeatherReport"
	local rig = { Joints = {} }

	local tsize = Vector3.new(2.0, 1.9, 1.05) * s
	local torso = newPart(model, "Body", tsize, WHITE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- Weather-front lines down the chest, the raindrop emblem.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "FrontLine", Vector3.new(0.06, 1.8, 0.04) * s, SLATE, CFrame.new(side * 0.55 * s, 0, front - 0.02 * s) * CFrame.Angles(0, 0, side * 0.12))
	end
	box(model, torso, "ChestPlate", Vector3.new(1.4, 0.75, 0.08) * s, LAVENDER, CFrame.new(0, 0.4 * s, front - 0.03 * s))
	ball(model, torso, "Raindrop", 0.34 * s, DROP, CFrame.new(0, -0.05 * s, front - 0.06 * s), Enum.Material.Neon)
	box(model, torso, "RaindropTip", Vector3.new(0.22, 0.22, 0.1) * s, DROP, CFrame.new(0, 0.12 * s, front - 0.06 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
	box(model, torso, "Waist", Vector3.new(1.45, 0.7, 0.9) * s, LAVENDER, CFrame.new(0, -1.25 * s, 0))
	for k = 0, 1 do
		box(model, torso, "WaistLine", Vector3.new(1.47, 0.05, 0.92) * s, SLATE, CFrame.new(0, -1.1 * s - k * 0.3 * s, 0))
	end
	box(model, torso, "Hips", Vector3.new(1.6, 0.55, 0.95) * s, WHITE, CFrame.new(0, -1.85 * s, 0))
	puffs(model, torso, CFrame.new(0, -1.55 * s, 0.35 * s), 0.7 * s, 5)
	box(model, torso, "Neck", Vector3.new(0.5, 0.4, 0.5) * s, LAVENDER, CFrame.new(0, 1.1 * s, 0))
	-- Clouds piled on the shoulders.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.8, 0.7, 0.85) * s, LAVENDER, CFrame.new(side * 1.15 * s, 0.7 * s, 0))
		puffs(model, torso, CFrame.new(side * 1.2 * s, 1.0 * s, 0), 0.75 * s, 6)
	end

	-- The head: a domed helmet, a cloud crest, a dark faceplate with a
	-- glowing visor slit.
	local hs = s * 1.15
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.85, 1.0, 0.9) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Faceplate", Vector3.new(0.6, 0.55, 0.14) * hs, DARK, CFrame.new(0, -0.08 * hs, hf + 0.06 * hs))
	box(model, head, "Visor", Vector3.new(0.5, 0.08, 0.05) * hs, VISOR, CFrame.new(0, 0.0, hf - 0.01 * hs), Enum.Material.Neon)
	box(model, head, "MouthGrille", Vector3.new(0.2, 0.03, 0.05) * hs, SLATE, CFrame.new(0, -0.22 * hs, hf + 0.005 * hs))
	box(model, head, "MouthGrille", Vector3.new(0.16, 0.03, 0.05) * hs, SLATE, CFrame.new(0, -0.28 * hs, hf + 0.01 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "HelmLine", Vector3.new(0.04, 0.6, 0.6) * hs, SLATE, CFrame.new(side * 0.4 * hs, 0.1 * hs, 0.05 * hs))
	end
	puffs(model, head, CFrame.new(0, 0.5 * hs, 0.05 * hs), 0.65 * hs, 6)

	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.3 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.05 * s, 0)
		local asize = Vector3.new(0.6, 2.1, 0.6) * s
		local arm, weld = box(model, torso, a[1], asize, WHITE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "ArmLine", Vector3.new(0.04, 2.0, 0.04) * s, SLATE, CFrame.new(side * 0.31 * s, 0, 0))
		box(model, arm, "Elbow", Vector3.new(0.66, 0.2, 0.66) * s, LAVENDER, CFrame.new(0, 0, 0))
		puffs(model, arm, CFrame.new(0, -0.85 * s, 0), 0.95 * s, 5)
		local hand = box(model, arm, "Hand", Vector3.new(0.55, 0.5, 0.52) * s, LAVENDER, CFrame.new(0, -1.3 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.45 * s, -2.1 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local lsize = Vector3.new(0.66, 2.4, 0.66) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, WHITE, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "LegLine", Vector3.new(0.04, 2.3, 0.04) * s, SLATE, CFrame.new(0, 0, -0.34 * s))
		egg(model, leg, "Knee", Vector3.new(0.5, 0.42, 0.24) * s, LAVENDER, CFrame.new(0, 0.05 * s, -0.33 * s))
		puffs(model, leg, CFrame.new(0, -0.8 * s, 0), 1.0 * s, 5)
		box(model, leg, "Boot", Vector3.new(0.7, 0.45, 0.82) * s, LAVENDER, CFrame.new(0, -1.1 * s, -0.06 * s))
	end
	return model, rig
end

return WeatherReportStand
end

-- ======================================================================
-- MODULE: WeatherReportVFX
-- ======================================================================
__modules["WeatherReportVFX"] = function()
--[[
	TuskActVFX.WeatherReportVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.WeatherReportVFX)

	Client visuals for WEATHER REPORT. Blocky.
	  * the Stand (WeatherReportStand) floats behind him with a pale aura;
	    he stands tall and calm
	  * WEATHER REPORT COMBO: punches with white gust streaks; the 4th is a
	    GUST: a fan of wind streaks blasting forward
	  * LIGHTNING: a dark thundercloud gathers over the target (it follows
	    them), then a jagged white-blue bolt and a flash. In the rain it's
	    bigger and jumps on to a second enemy
	  * CLOUD SUIT: cloud puffs swirl round him while it lasts
	  * CYCLONE: a spinning funnel of wind rings tears along the ground;
	    anyone it lifts gets a burst of dust
	  * HEAVY WEATHER (ultimate): a short cutscene for him (from behind and
	    below as he raises his arms and the RAINBOW arcs across the sky;
	    TuskConfig.Cutscenes.HeavyWeather). Everyone near sees the sky
	    darken and the rainbow. Those caught get a snail SHELL on their back,
	    a slime trail, and (for them) a slow greenish tint: "SNAIL..."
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
local WeatherReportStand = __require("WeatherReportStand")

local WeatherReportVFX = {}
local ACT = 35
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, WeatherReportStand.build, { Aura = WeatherReportStand.Aura, AuraLight = WeatherReportStand.AuraLight, Offset = WeatherReportStand.Offset })

local WIND = Color3.fromRGB(235, 242, 255)
local BOLT = Color3.fromRGB(220, 236, 255)
local STORM = Color3.fromRGB(70, 76, 96)
local STORM_LIGHT = Color3.fromRGB(110, 116, 136)
local SKY = Color3.fromRGB(170, 200, 235)
local RAINBOW = {
	Color3.fromRGB(240, 70, 70), Color3.fromRGB(250, 150, 60), Color3.fromRGB(250, 230, 80),
	Color3.fromRGB(110, 210, 100), Color3.fromRGB(80, 170, 240), Color3.fromRGB(90, 90, 210), Color3.fromRGB(170, 90, 210),
}
local SHELL = Color3.fromRGB(176, 120, 70)
local SHELL_DARK = Color3.fromRGB(110, 70, 40)

local stanced = {}
local lastUltCut

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function nearMe(pos, range)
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

local function rootPos(model)
	local r = model and model.Parent and model:FindFirstChild("HumanoidRootPart")
	return r and r.Position or nil
end

-- White wind streaks blowing along `dir` from `at`.
local function gust(at, dir, count, length, spread)
	for k = 1, count do
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local off = side * ((math.random() - 0.5) * (spread or 2)) + Vector3.new(0, (math.random() - 0.3) * (spread or 2) * 0.6, 0)
		local p = VFXLib.part({ Size = Vector3.new(0.08, 0.08, length or 3), Color = WIND, Material = Enum.Material.Neon, Transparency = 0.3 })
		local start = at + off
		task.delay(k * 0.015, function()
			VFXLib.animate(0.28, function(a)
				local c = start + dir * (a * (length or 3) * 2.2)
				p.CFrame = CFrame.lookAt(c, c + dir)
				p.Transparency = 0.3 + 0.7 * a
			end, function()
				p:Destroy()
			end)
		end)
	end
end

-- A jagged bolt from `a` to `b`.
local function bolt(a, b, width, time)
	local segs = 7
	local parts = {}
	local prev = a
	for k = 1, segs do
		local t = k / segs
		local p = a:Lerp(b, t)
		if k < segs then
			p = p + Vector3.new((math.random() - 0.5) * 2.2, 0, (math.random() - 0.5) * 2.2)
		end
		local len = (p - prev).Magnitude
		local part = VFXLib.part({ Size = Vector3.new(width, width, len + width), CFrame = CFrame.lookAt((p + prev) / 2, p), Color = BOLT, Material = Enum.Material.Neon, Transparency = 0 })
		table.insert(parts, part)
		prev = p
	end
	local light = Instance.new("PointLight")
	light.Color = BOLT
	light.Range = 24
	light.Brightness = 6
	light.Parent = parts[#parts]
	VFXLib.animate(time or 0.35, function(t)
		local flick = (math.floor(t * 20) % 2 == 0) and 0 or 0.4
		for _, p in ipairs(parts) do
			p.Transparency = math.min(1, t + flick * (1 - t))
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

-- A dark thundercloud (a heap of grey puffs) that follows `getPos`.
local function thundercloud(getPos, time, size)
	local puffs = {}
	for k = 1, 9 do
		local a = k / 9 * math.pi * 2
		local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (size or 3) * (0.6 + (k % 3) * 0.2), Color = k % 2 == 0 and STORM or STORM_LIGHT, Transparency = 1 })
		p.Shape = Enum.PartType.Ball
		puffs[k] = { Part = p, Off = Vector3.new(math.cos(a) * (size or 3) * 0.6, (k % 3) * 0.4, math.sin(a) * (size or 3) * 0.6) }
	end
	local last
	VFXLib.animate(time, function(a)
		local at = getPos() or last
		if not at then
			return
		end
		last = at
		local grow = math.min(1, a * 3)
		for _, q in ipairs(puffs) do
			q.Part.CFrame = CFrame.new(at + Vector3.new(0, 14, 0) + q.Off * (0.5 + 0.5 * grow))
			q.Part.Transparency = a > 0.85 and 0.15 + (a - 0.85) / 0.15 * 0.85 or 1 - 0.85 * grow
		end
	end, function()
		for _, q in ipairs(puffs) do
			q.Part:Destroy()
		end
	end)
end

-- A snail shell on someone's back and a slime trail, for `time` seconds.
local function snailShell(target, time)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	local shell = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.4, 2.4, 2.4), Color = SHELL, Transparency = 1 })
	shell.Shape = Enum.PartType.Ball
	local swirl = {}
	for k = 1, 3 do
		swirl[k] = VFXLib.part({ Size = Vector3.new(0.12, 2.4 - k * 0.6, 2.4 - k * 0.6), Color = SHELL_DARK, Transparency = 1 })
	end
	local nextSlime = 0
	VFXLib.animate(time, function(a)
		if not tr.Parent then
			return
		end
		local grow = math.min(1, a * 4)
		local cf = tr.CFrame * CFrame.new(0, 0.9, 1.0 + 0.3 * grow)
		shell.Size = Vector3.new(2.4, 2.4, 2.4) * (0.3 + 0.7 * grow)
		shell.CFrame = cf
		local fadeOut = a > 0.9 and (a - 0.9) / 0.1 or 0
		shell.Transparency = fadeOut
		for k, s in ipairs(swirl) do
			s.CFrame = cf * CFrame.new(0.05 + k * 0.1, 0, 0) * CFrame.Angles(a * 3, 0, 0)
			s.Size = Vector3.new(0.12, (2.4 - k * 0.6) * (0.3 + 0.7 * grow), (2.4 - k * 0.6) * (0.3 + 0.7 * grow))
			s.Transparency = math.max(0.1, fadeOut)
		end
		if os.clock() >= nextSlime then
			nextSlime = os.clock() + 0.25
			local slime = VFXLib.part({ Size = Vector3.new(1.4, 0.05, 1.4), CFrame = CFrame.new(tr.Position - Vector3.new(0, 2.9, 0)), Color = Color3.fromRGB(200, 230, 180), Material = Enum.Material.Glass, Transparency = 0.4 })
			VFXLib.animate(1.5, function(b)
				slime.Transparency = 0.4 + 0.6 * b
			end, function()
				slime:Destroy()
			end)
		end
	end, function()
		shell:Destroy()
		for _, s in ipairs(swirl) do
			s:Destroy()
		end
	end)
end

local function rainbowArc(center, radius, time, right)
	right = right or Vector3.new(1, 0, 0)
	local bands = {}
	local segs = 18
	for b, color in ipairs(RAINBOW) do
		local r = radius * 0.9 - (b - 1) * 1.6
		for k = 1, segs do
			local a0, a1 = (k - 1) / segs * math.pi, k / segs * math.pi
			local p0 = center + right * (math.cos(a0) * r) + Vector3.new(0, math.sin(a0) * r * 0.55, 0)
			local p1 = center + right * (math.cos(a1) * r) + Vector3.new(0, math.sin(a1) * r * 0.55, 0)
			local part = VFXLib.part({ Size = Vector3.new(1.6, 1.6, (p1 - p0).Magnitude + 0.3), CFrame = CFrame.lookAt((p0 + p1) / 2, p1), Color = color, Material = Enum.Material.Neon, Transparency = 1 })
			table.insert(bands, { Part = part, K = k })
		end
	end
	VFXLib.animate(time, function(a)
		local grow = math.min(1, a * 3)
		for _, q in ipairs(bands) do
			local shown = q.K / segs <= grow
			local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
			q.Part.Transparency = shown and (0.35 + 0.65 * fadeOut) or 1
		end
	end, function()
		for _, q in ipairs(bands) do
			q.Part:Destroy()
		end
	end)
end

local function darkenSky(time, amount)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "HeavyWeatherSky"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.15 and a / 0.15 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.Brightness = -0.12 * amount * k
		cc.Saturation = -0.3 * amount * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 210, 240), k * amount)
	end, function()
		cc:Destroy()
	end)
end

local function snailTint(time)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "HeavyWeatherSnail"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.1 and a / 0.1 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(210, 235, 190), k)
		cc.Saturation = -0.2 * k
	end, function()
		cc:Destroy()
	end)
end

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.HeavyWeather == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local ok = Cutscenes.play({
		-- From behind and below, looking up past him at the sky.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 7 + root.CFrame.RightVector * 2 - Vector3.new(0, 1.5, 0), root.Position + root.CFrame.LookVector * 10 + Vector3.new(0, 14, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 9 + root.CFrame.RightVector * 2.6 - Vector3.new(0, 1.8, 0), root.Position + root.CFrame.LookVector * 10 + Vector3.new(0, 18, 0)) or nil
		end, Time = time, FOV = { 60, 72 }, Title = "HEAVY WEATHER", Subtitle = "WEATHER REPORT", Color = SKY },
	}, { Priority = 2, Skippable = true })
	return ok
end
WeatherReportVFX.ultCutscene = ultCutscene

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
	TuskAnimation.play(character, "WR_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	local look = root.CFrame.LookVector
	if index == 4 then
		gust((root.CFrame * CFrame.new(0, 0.6, -1.5)).Position, look, 14, 3.5, 4)
		label(character:FindFirstChild("Head"), "GUST!", WIND, 0.7, 150)
	else
		gust((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, look, 4, 2, 1.2)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Lightning" then
		local target = typeof(data.Target) == "Instance" and data.Target or nil
		if phase == "Cloud" and target then
			if character then
				TuskAnimation.play(character, "WRLightning")
			end
			thundercloud(function()
				return rootPos(target)
			end, (data.Windup or 0.45) + 0.6, data.Rain and 4 or 3)
			if character then
				label(character:FindFirstChild("Head"), data.Rain and "THUNDERSTORM!" or "LIGHTNING!", BOLT, 1.0, 220)
			end
		elseif phase == "Strike" and target then
			local p = rootPos(target)
			if p then
				bolt(p + Vector3.new(0, 14, 0), p + Vector3.new(0, -2.5, 0), data.Rain and 0.6 or 0.4, 0.35)
				TuskVFX.CreateImpactStar(p, { Size = data.Rain and 5 or 4, Rays = 10, Color = BOLT, Color2 = SKY, Duration = 0.2 })
				VFXLib.burst(p - Vector3.new(0, 2.5, 0), { Count = 10, Color = BOLT, Speed = 14, Lifetime = 0.3 })
				CameraFX.shakeAt(p, 0.6, 50)
				if isMe(character) or Players:GetPlayerFromCharacter(target) == localPlayer then
					CameraFX.impactFrame(Color3.new(1, 1, 1))
				end
				local chain = typeof(data.Chain) == "Instance" and data.Chain or nil
				local cp = chain and rootPos(chain)
				if cp then
					bolt(p + Vector3.new(0, 0.5, 0), cp + Vector3.new(0, 0.5, 0), 0.3, 0.3)
					TuskVFX.CreateImpactStar(cp, { Size = 3.5, Rays = 8, Color = BOLT, Color2 = SKY, Duration = 0.18 })
				end
			end
		elseif phase == "Miss" and data.Position then
			bolt(data.Position + Vector3.new(0, 14, 0), data.Position - Vector3.new(0, 2.5, 0), 0.3, 0.25)
		end
	elseif move == "CloudSuit" then
		if phase == "On" and character and root then
			TuskAnimation.play(character, "WRCloud")
			label(character:FindFirstChild("Head"), "CLOUD SUIT", WIND, 1.0, 200)
			local time = data.Time or 5
			local puffs = {}
			for k = 1, 10 do
				local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (1.2 + (k % 3) * 0.4), Color = k % 2 == 0 and Color3.fromRGB(250, 250, 255) or Color3.fromRGB(220, 224, 240), Transparency = 1 })
				p.Shape = Enum.PartType.Ball
				puffs[k] = p
			end
			VFXLib.animate(time, function(a)
				local r = Common.rootOf(character)
				if not r then
					return
				end
				local grow = math.min(1, a * 6)
				local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
				for k, p in ipairs(puffs) do
					local ang = k / #puffs * math.pi * 2 + a * time * 1.6
					local y = -1.8 + (k % 5) * 0.9
					p.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(ang) * 1.9, y, math.sin(ang) * 1.9))
					p.Transparency = math.min(1, 1 - 0.6 * grow + 0.6 * fadeOut)
				end
			end, function()
				for _, p in ipairs(puffs) do
					p:Destroy()
				end
			end)
		end
	elseif move == "Cyclone" then
		if phase == "Wind" and character then
			TuskAnimation.play(character, "WRCyclone")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.6, -3), Duration = (data.Windup or 0.25) + 0.3 })
		elseif phase == "Go" and data.From and data.Direction then
			local from, dir = data.From, data.Direction
			local dist, time, radius = data.Distance or 32, data.Time or 1.1, data.Radius or 5.5
			local rings = {}
			for k = 1, 6 do
				local segs = {}
				for j = 1, 8 do
					segs[j] = VFXLib.part({ Size = Vector3.new(0.18, 0.18, 1), Color = WIND, Material = Enum.Material.Neon, Transparency = 0.3 })
				end
				rings[k] = segs
			end
			local ground = Vector3.new(0, -2.6, 0)
			VFXLib.animate(time + 0.2, function(a)
				local at = from + dir * dist * math.min(1, a * (time + 0.2) / time) + ground
				for k, segs in ipairs(rings) do
					local r = radius * (0.35 + k * 0.13)
					local y = k * 1.2
					for j, p in ipairs(segs) do
						local a0 = j / 8 * math.pi * 2 + a * 30 + k
						local a1 = a0 + math.pi / 4
						local p0 = at + Vector3.new(math.cos(a0) * r, y, math.sin(a0) * r)
						local p1 = at + Vector3.new(math.cos(a1) * r, y, math.sin(a1) * r)
						p.Size = Vector3.new(0.18, 0.18, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = a > 0.8 and 0.3 + (a - 0.8) / 0.2 * 0.7 or 0.3
					end
				end
			end, function()
				for _, segs in ipairs(rings) do
					for _, p in ipairs(segs) do
						p:Destroy()
					end
				end
			end)
			if character and isMe(character) then
				label(character:FindFirstChild("Head"), "CYCLONE!", WIND, 1.0, 200)
			end
		elseif phase == "Lift" and typeof(data.Target) == "Instance" then
			local p = rootPos(data.Target)
			if p then
				VFXLib.burst(p - Vector3.new(0, 2, 0), { Count = 12, Color = Color3.fromRGB(220, 200, 160), Speed = 12, Lifetime = 0.5, Acceleration = Vector3.new(0, 20, 0) })
			end
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Rainbow" and character and root then
		TuskAnimation.play(character, "WRHeavy")
		local seen = isMe(character) or nearMe(root.Position, (data.Radius or 55) + 30)
		if isMe(character) then
			ultCutscene(character, data.Windup or 1.0)
		else
			label(character:FindFirstChild("Head"), "HEAVY WEATHER", SKY, 1.4, 280)
		end
		if seen then
			darkenSky((data.Windup or 1) + 7, isMe(character) and 0.7 or 1)
			local center = root.Position + root.CFrame.LookVector * 18 + Vector3.new(0, 4, 0)
			rainbowArc(center, data.Radius or 55, (data.Windup or 1) + 7, root.CFrame.RightVector)
		end
	elseif data.Phase == "Snails" then
		for _, target in ipairs(data.Targets or {}) do
			if typeof(target) == "Instance" then
				snailShell(target, data.Time or 6)
				label(target:FindFirstChild("Head"), "SNAIL...", Color3.fromRGB(200, 230, 170), 1.6, 200)
				if Players:GetPlayerFromCharacter(target) == localPlayer then
					snailTint(data.Time or 6)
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
				TuskAnimation.hold(character, "WRStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "WRStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function WeatherReportVFX.handle(name, data)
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
function WeatherReportVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return WeatherReportVFX
end
end
