---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# TheHustleStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `TheHustleStand` (capitals matter) |

**What it does:** The muscle machine for Paco's moveset, blocky and an ORIGINAL design (a "pressure brawler", not a copy of any official artwork): a hulking, top-heavy torso of rust-orange muscle bolted into steel. a small helmet head sunk between the shoulders, with a slotted steel grille for a face and two glowing amber eyes behind it a steel chest plate with a round PRESSURE GAUGE (white dial, red needle) and rivets pipes arching over both shoulders into the back, with red VALVE wheels, and an exhaust stack venting steam behind huge forearms with piston rods along them and steel knuckle fists a tapering lower body (the Stand floats; no real legs) Registered with TuskStandModels by TheHustleVFX, so TuskStand floats it with an orange aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **TheHustleStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.TheHustleStand  (StarterPlayerScripts.SpinClient.TuskActVFX.TheHustleStand)

	The muscle machine for Paco's moveset, blocky and an ORIGINAL design (a
	"pressure brawler", not a copy of any official artwork): a hulking,
	top-heavy torso of rust-orange muscle bolted into steel.
	  * a small helmet head sunk between the shoulders, with a slotted
	    steel grille for a face and two glowing amber eyes behind it
	  * a steel chest plate with a round PRESSURE GAUGE (white dial, red
	    needle) and rivets
	  * pipes arching over both shoulders into the back, with red VALVE
	    wheels, and an exhaust stack venting steam behind
	  * huge forearms with piston rods along them and steel knuckle fists
	  * a tapering lower body (the Stand floats; no real legs)
	Registered with TuskStandModels by TheHustleVFX, so TuskStand floats it
	with an orange aura.
]]

local TheHustleStand = {}

local RUST = Color3.fromRGB(184, 98, 46)
local RUST_DARK = Color3.fromRGB(120, 62, 32)
local BROWN = Color3.fromRGB(92, 60, 40)
local STEEL = Color3.fromRGB(170, 178, 190)
local STEEL_DARK = Color3.fromRGB(96, 102, 114)
local VALVE = Color3.fromRGB(206, 50, 44)
local GLOW = Color3.fromRGB(255, 190, 80)
local DIAL = Color3.fromRGB(240, 236, 226)

TheHustleStand.Aura = Color3.fromRGB(240, 140, 60)
TheHustleStand.AuraLight = Color3.fromRGB(255, 226, 190)
TheHustleStand.Offset = CFrame.new(2.6, 1.2, 3.0)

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

-- A cylinder along X of cf.
local function cyl(model, parent, name, length, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(length, d, d), color, cf, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A valve wheel facing outwards along the X axis of cf.
local function valve(model, parent, cf, d)
	cyl(model, parent, "ValveStem", 0.25 * d, 0.2 * d, STEEL_DARK, cf, Enum.Material.Metal)
	cyl(model, parent, "Valve", 0.12 * d, d, VALVE, cf * CFrame.new(0.15 * d, 0, 0))
	cyl(model, parent, "ValveHub", 0.16 * d, 0.3 * d, STEEL, cf * CFrame.new(0.16 * d, 0, 0), Enum.Material.Metal)
end

function TheHustleStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "TheHustle"
	local rig = { Joints = {} }

	-- A huge, top-heavy torso.
	local torso = newPart(model, "Body", Vector3.new(2.8, 2.0, 1.5) * s, RUST)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	-- Pecs and the steel chest plate with a pressure gauge.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Pec", Vector3.new(1.3, 0.9, 0.5) * s, RUST, CFrame.new(side * 0.62 * s, 0.35 * s, -0.62 * s))
		egg(model, torso, "Delt", Vector3.new(1.2, 1.1, 1.3) * s, RUST_DARK, CFrame.new(side * 1.55 * s, 0.55 * s, 0))
		box(model, torso, "Lat", Vector3.new(0.4, 1.4, 1.2) * s, RUST_DARK, CFrame.new(side * 1.3 * s, -0.25 * s, 0.05 * s))
	end
	box(model, torso, "ChestPlate", Vector3.new(1.0, 1.0, 0.16) * s, STEEL, CFrame.new(0, -0.35 * s, -0.78 * s), Enum.Material.Metal)
	local gaugeCf = CFrame.new(0, -0.3 * s, -0.9 * s) * CFrame.Angles(0, math.pi / 2, 0)
	cyl(model, torso, "Gauge", 0.12 * s, 0.7 * s, STEEL_DARK, gaugeCf, Enum.Material.Metal)
	cyl(model, torso, "GaugeDial", 0.06 * s, 0.56 * s, DIAL, CFrame.new(0, -0.3 * s, -0.96 * s) * CFrame.Angles(0, math.pi / 2, 0))
	box(model, torso, "GaugeNeedle", Vector3.new(0.05, 0.24, 0.04) * s, VALVE, CFrame.new(0.05 * s, -0.24 * s, -1.0 * s) * CFrame.Angles(0, 0, -0.7))
	for _, x in ipairs({ -0.4, 0.4 }) do
		for _, y in ipairs({ 0.05, -0.75 }) do
			ball(model, torso, "Rivet", 0.12 * s, STEEL_DARK, CFrame.new(x * s, y * s, -0.86 * s), Enum.Material.Metal)
		end
	end
	-- Abs into a tapering, floating lower body.
	box(model, torso, "Abs", Vector3.new(1.6, 0.9, 1.1) * s, RUST, CFrame.new(0, -1.35 * s, -0.05 * s))
	for _, x in ipairs({ -0.38, 0.38 }) do
		for _, y in ipairs({ -1.15, -1.55 }) do
			box(model, torso, "Ab", Vector3.new(0.6, 0.32, 0.1) * s, RUST_DARK, CFrame.new(x * s, y * s, -0.62 * s))
		end
	end
	box(model, torso, "Belt", Vector3.new(1.7, 0.3, 1.2) * s, STEEL_DARK, CFrame.new(0, -1.9 * s, -0.05 * s), Enum.Material.Metal)
	box(model, torso, "Hips", Vector3.new(1.3, 0.7, 0.9) * s, BROWN, CFrame.new(0, -2.35 * s, 0))
	egg(model, torso, "Tail", Vector3.new(0.9, 1.0, 0.7) * s, BROWN, CFrame.new(0, -2.9 * s, 0.05 * s))

	-- Pipes over the shoulders into the back, with valve wheels.
	for _, side in ipairs({ -1, 1 }) do
		cyl(model, torso, "Pipe", 1.5 * s, 0.34 * s, STEEL, CFrame.new(side * 1.05 * s, 1.32 * s, 0.25 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
		cyl(model, torso, "PipeRise", 0.9 * s, 0.34 * s, STEEL, CFrame.new(side * 1.05 * s, 0.95 * s, 0.95 * s) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Metal)
		box(model, torso, "PipeJoint", Vector3.new(0.46, 0.46, 0.46) * s, STEEL_DARK, CFrame.new(side * 1.05 * s, 1.32 * s, 0.95 * s), Enum.Material.Metal)
		box(model, torso, "PipeCap", Vector3.new(0.46, 0.46, 0.2) * s, STEEL_DARK, CFrame.new(side * 1.05 * s, 1.32 * s, -0.5 * s), Enum.Material.Metal)
		valve(model, torso, CFrame.new(side * 1.05 * s, 1.75 * s, -0.1 * s) * CFrame.Angles(0, 0, math.pi / 2), 0.62 * s)
	end
	-- An exhaust stack on the back, and a tank.
	box(model, torso, "Tank", Vector3.new(1.3, 1.5, 0.6) * s, STEEL_DARK, CFrame.new(0, 0.1 * s, 0.98 * s), Enum.Material.Metal)
	cyl(model, torso, "Stack", 1.4 * s, 0.4 * s, STEEL, CFrame.new(0.35 * s, 1.15 * s, 1.15 * s) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Metal)
	cyl(model, torso, "StackRim", 0.14 * s, 0.52 * s, STEEL_DARK, CFrame.new(0.35 * s, 1.85 * s, 1.15 * s) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Metal)

	-- A small helmet head sunk between the shoulders.
	local headBase = CFrame.new(0, 1.05 * s, -0.25 * s)
	local headOffset = CFrame.new(0, 0.35 * s, 0)
	local head, headWeld = box(model, torso, "Head", Vector3.new(0.85, 0.8, 0.85) * s, STEEL_DARK, headBase * headOffset, Enum.Material.Metal)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	egg(model, head, "Dome", Vector3.new(0.9, 0.5, 0.9) * s, RUST, CFrame.new(0, 0.32 * s, 0))
	box(model, head, "Grille", Vector3.new(0.7, 0.5, 0.06) * s, STEEL, CFrame.new(0, -0.08 * s, -0.44 * s), Enum.Material.Metal)
	for k = -1, 1 do
		box(model, head, "Slot", Vector3.new(0.6, 0.05, 0.04) * s, STEEL_DARK, CFrame.new(0, (-0.2 + k * 0.1) * s, -0.48 * s))
	end
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.08, 0.04) * s, GLOW, CFrame.new(side * 0.17 * s, 0.1 * s, -0.48 * s), Enum.Material.Neon)
	end
	box(model, torso, "Neck", Vector3.new(1.1, 0.4, 0.9) * s, RUST_DARK, CFrame.new(0, 1.05 * s, -0.15 * s))

	-- Huge arms with piston rods and steel knuckle fists.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.85 * s, 0.6 * s, 0) * CFrame.Angles(0, 0, side * 0.12)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.85, 1.5, 0.85) * s, RUST, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		egg(model, arm, "Bicep", Vector3.new(0.95, 1.0, 0.95) * s, RUST, CFrame.new(0, 0.3 * s, -0.08 * s))
		local fore = box(model, arm, "Forearm", Vector3.new(1.15, 1.3, 1.15) * s, RUST_DARK, CFrame.new(0, -1.05 * s, 0))
		box(model, fore, "Bracer", Vector3.new(1.22, 0.32, 1.22) * s, STEEL, CFrame.new(0, 0.32 * s, 0), Enum.Material.Metal)
		box(model, fore, "Piston", Vector3.new(0.14, 1.2, 0.14) * s, STEEL, CFrame.new(side * 0.36 * s, 0.1 * s, -0.64 * s), Enum.Material.Metal)
		box(model, fore, "PistonSleeve", Vector3.new(0.26, 0.5, 0.26) * s, STEEL_DARK, CFrame.new(side * 0.36 * s, -0.35 * s, -0.64 * s), Enum.Material.Metal)
		box(model, fore, "Cuff", Vector3.new(1.22, 0.26, 1.22) * s, STEEL_DARK, CFrame.new(0, -0.6 * s, 0), Enum.Material.Metal)
		local fist = box(model, fore, "Fist", Vector3.new(1.1, 0.9, 1.1) * s, STEEL_DARK, CFrame.new(0, -1.08 * s, 0), Enum.Material.Metal)
		box(model, fist, "Knuckles", Vector3.new(1.14, 0.34, 0.34) * s, STEEL, CFrame.new(0, -0.12 * s, -0.42 * s), Enum.Material.Metal)
		for k = -1, 1 do
			ball(model, fist, "Stud", 0.16 * s, DIAL, CFrame.new(k * 0.32 * s, -0.12 * s, -0.6 * s), Enum.Material.Metal)
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = fist
			rig.NailPoint = point
		end
	end
	return model, rig
end

return TheHustleStand
```
