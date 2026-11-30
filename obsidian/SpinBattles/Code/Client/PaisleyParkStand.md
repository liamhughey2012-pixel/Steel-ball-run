---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# PaisleyParkStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `PaisleyParkStand` (capitals matter) |

**What it does:** The guide spirit for Yasuho's moveset, blocky and an ORIGINAL design (a "living compass", not a copy of any official artwork): a round COMPASS-DIAL head: a pale disc face ringed in gold with a glowing red-and-white needle across it, and four little cardinal studs (N/E/S/W) round the rim MAP-GRID panels across the chest and thighs: thin gold route lines over teal, with a glowing waypoint dot a narrow waist, white joint rings, long slender legs Registered with TuskStandModels by PaisleyParkVFX, so TuskStand floats it with a teal aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PaisleyParkStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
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
```
