--[[
	Yasuho_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Yasuho Hirose (Part 8): Paisley Park guides the way: marks, signal jams, safe routes, a navigation chain strike.
	Its other half is Yasuho_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "yasuho" or __expect.Side ~= "client") then
		error("this is the code for Yasuho_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Yasuho_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: PaisleyParkStand
-- ======================================================================
__modules["PaisleyParkStand"] = function()
--[[
	TuskActVFX.PaisleyParkStand  (StarterPlayerScripts.SpinClient.TuskActVFX.PaisleyParkStand)

	The guide spirit for Yasuho's moveset, blocky and an ORIGINAL design
	(a "living compass", not a copy of any official artwork):
	  * a round COMPASS-DIAL head: a pale disc face ringed in gold with a
	    glowing red-and-white needle across it, and four little cardinal
	    studs (N/E/S/W) round the rim
	  * MAP-GRID panels across the chest and thighs: thin gold route lines
	    over teal, with a glowing waypoint dot
	  * a narrow waist, white joint rings, long slender legs
	Registered with TuskStandModels by PaisleyParkVFX, so TuskStand floats
	it with a teal aura.
]]

local PaisleyParkStand = {}

local TEAL = Color3.fromRGB(70, 196, 190)
local TEAL_LIGHT = Color3.fromRGB(150, 232, 224)
local TEAL_DARK = Color3.fromRGB(34, 120, 124)
local GOLD = Color3.fromRGB(240, 200, 90)
local WHITE = Color3.fromRGB(236, 244, 244)
local VISOR = Color3.fromRGB(255, 236, 140)
local INK = Color3.fromRGB(26, 40, 50)

PaisleyParkStand.Aura = Color3.fromRGB(90, 230, 220)
PaisleyParkStand.AuraLight = Color3.fromRGB(220, 255, 250)
PaisleyParkStand.Offset = CFrame.new(2.0, 1.4, 2.4)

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

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

local function cyl(model, parent, name, length, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(length, d, d), color, cf, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A little map tile facing -Z of `cf`: a gold route that bends once and
-- ends in a glowing waypoint dot.
local function tile(model, parent, cf, r, color)
	box(model, parent, "Route", Vector3.new(r * 1.6, r * 0.18, 0.05), color, cf * CFrame.new(-r * 0.1, -r * 0.4, 0))
	box(model, parent, "Route", Vector3.new(r * 0.18, r * 1.0, 0.05), color, cf * CFrame.new(r * 0.62, r * 0.05, 0))
	box(model, parent, "Waypoint", Vector3.new(r * 0.45, r * 0.45, 0.06), VISOR, cf * CFrame.new(r * 0.62, r * 0.6, -0.01), Enum.Material.Neon)
end

function PaisleyParkStand.build(scale)
	local s = (scale or 1) * 0.84
	local model = Instance.new("Model")
	model.Name = "PaisleyPark"
	local rig = { Joints = {} }

	local torso = newPart(model, "Body", Vector3.new(1.8, 1.8, 0.95) * s, TEAL)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.48 * s
	-- Circuit panels across the chest.
	box(model, torso, "ChestPlate", Vector3.new(1.4, 1.0, 0.1) * s, TEAL_LIGHT, CFrame.new(0, 0.3 * s, front - 0.03 * s))
	tile(model, torso, CFrame.new(-0.38 * s, 0.35 * s, front - 0.1 * s), 0.24 * s, GOLD)
	tile(model, torso, CFrame.new(0.38 * s, 0.35 * s, front - 0.1 * s), 0.24 * s, GOLD)
	tile(model, torso, CFrame.new(0, -0.15 * s, front - 0.1 * s), 0.2 * s, TEAL_DARK)
	for k = -1, 1 do
		box(model, torso, "Trace", Vector3.new(0.05, 0.5, 0.05) * s, GOLD, CFrame.new(k * 0.32 * s, -0.55 * s, front - 0.06 * s))
	end
	box(model, torso, "Waist", Vector3.new(1.15, 0.8, 0.78) * s, TEAL_DARK, CFrame.new(0, -1.2 * s, 0))
	box(model, torso, "Belt", Vector3.new(1.3, 0.16, 0.86) * s, GOLD, CFrame.new(0, -1.55 * s, 0))
	box(model, torso, "Hips", Vector3.new(1.3, 0.45, 0.82) * s, TEAL, CFrame.new(0, -1.82 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.38, 0.36, 0.38) * s, WHITE, CFrame.new(0, 1.05 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.75, 0.55, 0.75) * s, TEAL_LIGHT, CFrame.new(side * 1.05 * s, 0.75 * s, 0))
		tile(model, torso, CFrame.new(side * 1.05 * s, 0.78 * s, -0.4 * s), 0.18 * s, GOLD)
	end

	-- The head: a compass dial with a glowing needle.
	local hs = s * 1.25
	local headBase = CFrame.new(0, 1.15 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local head, headWeld = egg(model, torso, "Head", Vector3.new(0.9, 0.9, 0.7) * hs, TEAL, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.36 * hs
	local face = CFrame.new(0, 0, hf) * CFrame.Angles(0, math.pi / 2, 0)
	cyl(model, head, "DialRim", 0.08 * hs, 0.96 * hs, GOLD, face, Enum.Material.Metal)
	cyl(model, head, "Dial", 0.1 * hs, 0.82 * hs, WHITE, CFrame.new(0, 0, -0.01 * hs) * face)
	-- The needle: red half points north, white half south.
	box(model, head, "NeedleN", Vector3.new(0.09, 0.36, 0.04) * hs, Color3.fromRGB(230, 70, 70), CFrame.new(0, 0.17 * hs, hf - 0.07 * hs) * CFrame.Angles(0, 0, -0.35), Enum.Material.Neon)
	box(model, head, "NeedleS", Vector3.new(0.09, 0.36, 0.04) * hs, TEAL_LIGHT, CFrame.new(0, -0.17 * hs, hf - 0.07 * hs) * CFrame.Angles(0, 0, -0.35), Enum.Material.Neon)
	ball(model, head, "Pivot", 0.12 * hs, GOLD, CFrame.new(0, 0, hf - 0.08 * hs))
	for k = 0, 3 do
		local a = k * math.pi / 2
		ball(model, head, "Cardinal", 0.11 * hs, k == 0 and VISOR or TEAL_DARK, CFrame.new(math.sin(a) * 0.48 * hs, math.cos(a) * 0.48 * hs, hf + 0.02 * hs))
	end
	-- A little crown loop on top, like the ring of a pocket compass.
	cyl(model, head, "Loop", 0.08 * hs, 0.3 * hs, GOLD, CFrame.new(0, 0.52 * hs, 0) * CFrame.Angles(0, 0, 0), Enum.Material.Metal)

	-- Slender arms with white joint rings.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.12 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.46, 2.0, 0.46) * s, TEAL, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Bicep", Vector3.new(0.54, 0.66, 0.54) * s, TEAL_LIGHT, CFrame.new(0, 0.48 * s, 0))
		cyl(model, arm, "Elbow", 0.58 * s, 0.12 * s, WHITE, CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2))
		tile(model, arm, CFrame.new(0, -0.42 * s, -0.26 * s), 0.13 * s, GOLD)
		local hand = box(model, arm, "Hand", Vector3.new(0.44, 0.42, 0.38) * s, WHITE, CFrame.new(0, -1.15 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.25 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Long slender legs, hex panels on the thighs.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.4 * s, -2.0 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local leg, weld = box(model, torso, "Leg" .. i, Vector3.new(0.5, 2.5, 0.5) * s, TEAL, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.6, 0.95, 0.6) * s, TEAL_LIGHT, CFrame.new(0, 0.65 * s, 0))
		tile(model, leg, CFrame.new(0, 0.62 * s, -0.31 * s), 0.16 * s, GOLD)
		cyl(model, leg, "Knee", 0.62 * s, 0.12 * s, WHITE, CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2))
		box(model, leg, "Shin", Vector3.new(0.55, 0.9, 0.55) * s, TEAL_DARK, CFrame.new(0, -0.62 * s, 0))
		box(model, leg, "Foot", Vector3.new(0.52, 0.28, 0.85) * s, WHITE, CFrame.new(0, -1.3 * s, -0.15 * s))
	end
	return model, rig
end

return PaisleyParkStand
end

-- ======================================================================
-- MODULE: PaisleyParkVFX
-- ======================================================================
__modules["PaisleyParkVFX"] = function()
--[[
	TuskActVFX.PaisleyParkVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.PaisleyParkVFX)

	Client visuals for Yasuho Hirose / PAISLEY PARK. Blocky.
	  * the compass-headed guide spirit (PaisleyParkStand) floats at her
	    shoulder with a teal aura
	  * PAISLEY COMBO: quick teal swipes with little gold waypoint sparks
	  * GUIDANCE: "THIS WAY!"; a glowing guide line runs from her to the
	    marked enemy and gold arrows circle over their head while it lasts
	  * SIGNAL JAM: the spirit dives into the ground; a burst of crackling
	    static and a teal shockwave. Anyone whose screen is jammed sees a
	    flickering static overlay until it clears
	  * SAFE ROUTE: the route lights up as a dotted path; she blinks along
	    it leaving teal afterimages
	  * PAISLEY PARK NAVIGATION: a map grid spreads out under her, a guide
	    line to every target; she flashes from one to the next with a strike
	    star on each, then a gold burst on all of them at the end
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local Common = __require("TuskActCommon")
local TuskStand = __require("TuskStand")
local PaisleyParkStand = __require("PaisleyParkStand")

local PaisleyParkVFX = {}
local ACT = 45
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, PaisleyParkStand.build, { Aura = PaisleyParkStand.Aura, AuraLight = PaisleyParkStand.AuraLight, Offset = PaisleyParkStand.Offset })

local TEAL = pal.Main
local GOLD = pal.Second
local LIGHT = pal.Light

local marks = {} -- [target] = { Parts = {...}, Until = t, From = character }
local jam -- the local static overlay, while jammed

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 220, (size or 220) / 5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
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
	VFXLib.animate(duration or 1.1, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
	end, function()
		bb:Destroy()
	end)
end

-- A thin glowing line between two points that fades out over `time`.
local function guideLine(a, b, color, time, width)
	local d = (b - a).Magnitude
	if d < 0.1 then
		return
	end
	local line = VFXLib.part({ Size = Vector3.new(width or 0.15, width or 0.15, d), CFrame = CFrame.lookAt((a + b) / 2, b), Color = color, Transparency = 0.2 })
	VFXLib.animate(time or 0.6, function(k)
		line.Transparency = 0.2 + 0.8 * k
	end, function()
		line:Destroy()
	end)
end

local function arrowAt(cf, color)
	local p = VFXLib.part({ Size = Vector3.new(0.5, 0.12, 0.9), CFrame = cf, Color = color })
	local wedge = Instance.new("SpecialMesh")
	wedge.MeshType = Enum.MeshType.Wedge
	wedge.Parent = p
	return p
end

local function clearMark(target)
	local m = marks[target]
	if not m then
		return
	end
	marks[target] = nil
	for _, p in ipairs(m.Parts) do
		p:Destroy()
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Guidance" then
		if phase == "Mark" and typeof(data.Target) == "Instance" then
			clearMark(data.Target)
			local parts = {}
			for k = 1, 3 do
				table.insert(parts, arrowAt(CFrame.new(), GOLD))
			end
			marks[data.Target] = { Parts = parts, Until = os.clock() + (data.Time or 8), From = character, Spin = 0 }
			if character then
				label(character:FindFirstChild("Head"), "THIS WAY!", TEAL, 1.1)
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.6, -3), Duration = 0.4 })
			end
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if tr and root then
				guideLine(root.Position, tr.Position, GOLD, 0.8, 0.22)
				VFXLib.flash(tr.Position, GOLD, 3, 14, 0.3)
			end
			VFXLib.sound(sounds.Warning, root or tr, 0.3, 1.7)
		elseif phase == "Miss" and root then
			VFXLib.burst(root.Position + root.CFrame.LookVector * 3, { Count = 6, Color = TEAL, Speed = 8, Lifetime = 0.3 })
		end
	elseif move == "SignalJam" then
		if phase == "Dive" and character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, -2.5, -2), Duration = data.Windup or 0.35 })
			label(character:FindFirstChild("Head"), "SIGNAL JAM", LIGHT, 0.9)
		elseif phase == "Burst" and data.Position then
			local pos = data.Position
			VFXLib.shockwave(CFrame.new(pos - Vector3.new(0, 2.5, 0)), { Color = TEAL, Radius = data.Radius or 16, Width = 0.6, Duration = 0.4 })
			VFXLib.burst(pos, { Count = 30, Color = LIGHT, Speed = 30, Lifetime = 0.35 })
			-- Static crackle: short jagged bolts flicking out.
			for _ = 1, 12 do
				local a = math.random() * math.pi * 2
				local r = (data.Radius or 16) * (0.3 + math.random() * 0.7)
				local p2 = pos + Vector3.new(math.cos(a) * r, (math.random() - 0.3) * 3, math.sin(a) * r)
				guideLine(pos + Vector3.new(0, 0.5, 0), p2, math.random() < 0.5 and TEAL or LIGHT, 0.2, 0.08)
			end
			for _, t in ipairs(data.Targets or {}) do
				local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
				if tr then
					VFXLib.burst(tr.Position, { Count = 8, Color = TEAL, Speed = 6, Lifetime = 0.5 })
				end
			end
			VFXLib.flash(pos, TEAL, 4, 24, 0.3)
			CameraFX.shakeAt(pos, 0.4, 40)
		end
	elseif move == "SafeRoute" and phase == "Route" then
		local points = data.Points or {}
		local prev = root and root.Position
		for k, p in ipairs(points) do
			if prev then
				guideLine(prev, p, TEAL, (data.Gap or 0.14) * #points + 0.3, 0.12)
			end
			local dot = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7), CFrame = CFrame.new(p - Vector3.new(0, 2.6, 0)), Color = GOLD })
			VFXLib.animate((data.Gap or 0.14) * k + 0.25, function(a)
				dot.Transparency = a * a
			end, function()
				dot:Destroy()
			end)
			task.delay((data.Gap or 0.14) * k, function()
				VFXLib.burst(p, { Count = 6, Color = TEAL, Speed = 8, Lifetime = 0.25 })
			end)
			prev = p
		end
		if root then
			VFXLib.afterimage(root.CFrame, Vector3.new(2, 5, 1), TEAL)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Map" and root then
		label(character:FindFirstChild("Head"), "PAISLEY PARK: NAVIGATION", TEAL, 1.6, 340)
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 2.6, 0.5), Duration = data.Windup or 0.8 })
		-- A map grid spreading out under her.
		local base = root.Position - Vector3.new(0, 2.9, 0)
		for k = -4, 4 do
			for _, along in ipairs({ true, false }) do
				local size = along and Vector3.new(0.12, 0.05, 24) or Vector3.new(24, 0.05, 0.12)
				local off = along and Vector3.new(k * 3, 0, 0) or Vector3.new(0, 0, k * 3)
				local line = VFXLib.part({ Size = size, CFrame = CFrame.new(base + off), Color = TEAL, Transparency = 1 })
				VFXLib.animate((data.Windup or 0.8) + (data.Gap or 0.3) * #(data.Targets or {}) + 0.4, function(a)
					line.Transparency = a < 0.15 and (1 - a / 0.15 * 0.6) or (0.4 + 0.6 * math.max(0, (a - 0.7) / 0.3))
				end, function()
					line:Destroy()
				end)
			end
		end
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				guideLine(root.Position, tr.Position, GOLD, (data.Windup or 0.8) + 0.3, 0.18)
			end
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.5, 1.3)
		if Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.5)
		end
	elseif data.Phase == "Strike" and typeof(data.Target) == "Instance" then
		local tr = data.Target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position, { Size = 3, Rays = 7, Color = TEAL, Color2 = GOLD, Duration = 0.18 })
			VFXLib.sound(sounds.Hit, tr, 0.6, 1.1 + (data.Index or 1) * 0.05)
		end
		if character and root then
			VFXLib.afterimage(root.CFrame, Vector3.new(2, 5, 1), TEAL)
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.5, 0.6, -3), Duration = 0.2 })
		end
	elseif data.Phase == "Arrive" then
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				VFXLib.burst(tr.Position, { Count = 16, Color = GOLD, Speed = 18, Lifetime = 0.4 })
				label(t:FindFirstChild("Head"), "ARRIVED", GOLD, 0.9, 160)
			end
		end
		if root then
			VFXLib.flash(root.Position, GOLD, 4, 30, 0.4)
			CameraFX.shakeAt(root.Position, 0.5, 50)
		end
		if character and Common.isLocal(character) then
			CameraFX.impactFrame(LIGHT)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepMarks(dt)
	local t = os.clock()
	for target, m in pairs(marks) do
		local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
		if not tr or t > m.Until then
			clearMark(target)
		else
			m.Spin = m.Spin + dt * 2.5
			for k, p in ipairs(m.Parts) do
				local a = m.Spin + k * math.pi * 2 / #m.Parts
				local at = tr.Position + Vector3.new(math.cos(a) * 1.8, 3.4 + math.sin(m.Spin * 2) * 0.2, math.sin(a) * 1.8)
				p.CFrame = CFrame.lookAt(at, tr.Position + Vector3.new(0, 3.4, 0)) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end
	end
end

local function stepJam()
	local character = localPlayer and localPlayer.Character
	local untilT = character and character:GetAttribute("BlindUntil")
	local left = untilT and (untilT - workspace:GetServerTimeNow()) or 0
	-- Only the static look when it was Paisley Park that jammed them.
	if left <= 0 or not character:GetAttribute("SilencedUntil") then
		if jam then
			jam.Gui:Destroy()
			jam = nil
		end
		return
	end
	if not jam then
		local gui = Instance.new("ScreenGui")
		gui.Name = "PaisleyJam"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 39
		local bars = {}
		for k = 1, 14 do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Size = UDim2.fromScale(1, 1 / 14)
			f.Position = UDim2.fromScale(0, (k - 1) / 14)
			f.BackgroundColor3 = Color3.fromRGB(40, 60, 64)
			f.Parent = gui
			bars[k] = f
		end
		local note = Instance.new("TextLabel")
		note.BackgroundTransparency = 1
		note.Size = UDim2.fromScale(1, 0.07)
		note.Position = UDim2.fromScale(0, 0.72)
		note.Font = Enum.Font.Code
		note.TextScaled = true
		note.Text = "NO SIGNAL"
		note.TextColor3 = LIGHT
		note.Parent = gui
		gui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		jam = { Gui = gui, Bars = bars }
	end
	for _, f in ipairs(jam.Bars) do
		local v = 30 + math.random() * 90
		f.BackgroundColor3 = Color3.fromRGB(v * 0.6, v, v)
		f.BackgroundTransparency = 0.25 + math.random() * 0.35
	end
end

function PaisleyParkVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_", Pitch = 1.15 })
		local root = Common.rootOf(data.Character)
		if root then
			VFXLib.burst((root.CFrame * CFrame.new(0, 0.6, -3)).Position, { Count = 4, Color = GOLD, Speed = 8, Lifetime = 0.2 })
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function PaisleyParkVFX.step(dt)
	dt = dt or 1 / 60
	stepMarks(dt)
	slowTimer = slowTimer + dt
	if slowTimer > 0.08 then
		slowTimer = 0
		stepJam()
	end
end

return PaisleyParkVFX
end
end
