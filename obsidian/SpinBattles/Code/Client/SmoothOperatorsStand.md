---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# SmoothOperatorsStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `SmoothOperatorsStand` (capitals matter) |

**What it does:** The swarm for Dragona's moveset, blocky: a little crew of gold "operators" that crawl on tank treads and reach out with long arms. each one: a rounded gold body leaning forward, a domed head with a visor band and two big round goggle eyes, grey tank treads (wheels at both ends, ridges on top) instead of legs, and two long jointed arms stretched forward, ending in pointed three-finger hands a bigger "leader" in the middle and two side operators that throw themselves forward on a punch (the ArmL / ArmR joints) The core part is invisible: what you see is just the crew. Registered with TuskStandModels by SmoothOperatorsVFX, so TuskStand floats it with a gold aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **SmoothOperatorsStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.SmoothOperatorsStand  (StarterPlayerScripts.SpinClient.TuskActVFX.SmoothOperatorsStand)

	The swarm for Dragona's moveset, blocky: a little crew of gold
	"operators" that crawl on tank treads and reach out with long arms.
	  * each one: a rounded gold body leaning forward, a domed head with a
	    visor band and two big round goggle eyes, grey tank treads (wheels at
	    both ends, ridges on top) instead of legs, and two long jointed arms
	    stretched forward, ending in pointed three-finger hands
	  * a bigger "leader" in the middle and two side operators that throw
	    themselves forward on a punch (the ArmL / ArmR joints)
	The core part is invisible: what you see is just the crew.
	Registered with TuskStandModels by SmoothOperatorsVFX, so TuskStand
	floats it with a gold aura.
]]

local SmoothOperatorsStand = {}

local GOLD = Color3.fromRGB(234, 192, 72)
local GOLD_DARK = Color3.fromRGB(176, 132, 38)
local GOLD_LIGHT = Color3.fromRGB(255, 228, 130)
local TREAD = Color3.fromRGB(128, 128, 136)
local TREAD_DARK = Color3.fromRGB(70, 70, 78)
local RIM = Color3.fromRGB(205, 200, 190)
local PUPIL = Color3.fromRGB(34, 28, 20)

SmoothOperatorsStand.Aura = Color3.fromRGB(246, 206, 90)
SmoothOperatorsStand.AuraLight = Color3.fromRGB(255, 240, 190)
SmoothOperatorsStand.Offset = CFrame.new(2.2, 1.0, 2.4)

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

-- A rounded (egg / dome) part: a block with a sphere mesh fills its size.
local function blob(model, parent, name, size, color, cf, material)
	local p = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- A wheel / disc: Roblox cylinders run along X, so `cf` should turn X to
-- the axle (wheels) or to -Z (eyes).
local function cyl(model, parent, name, length, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(length, d, d), color, cf, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local FACE = CFrame.Angles(0, math.pi / 2, 0) -- cylinder axis pointing forward

-- One operator crawling forward (-Z), the bottom of its treads at `cf`,
-- `u` studs per unit. `lite` skips the small details (for far-off ones).
local function operator(model, parent, cf, u, lite)
	-- Tank treads instead of legs.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.42 * u
		box(model, parent, "OpTread", Vector3.new(0.3, 0.42, 1.1) * u, TREAD, cf * CFrame.new(x, 0.21 * u, 0.05 * u))
		for _, z in ipairs({ -0.52, 0.62 }) do
			cyl(model, parent, "OpWheel", 0.31 * u, 0.44 * u, TREAD_DARK, cf * CFrame.new(x, 0.21 * u, z * u))
		end
		if not lite then
			for _, z in ipairs({ -0.3, 0.05, 0.4 }) do
				box(model, parent, "OpRidge", Vector3.new(0.34, 0.07, 0.1) * u, TREAD_DARK, cf * CFrame.new(x, 0.43 * u, z * u))
			end
		end
	end
	-- Hips between the treads, then the body leaning forward.
	box(model, parent, "OpHips", Vector3.new(0.6, 0.22, 0.5) * u, GOLD_DARK, cf * CFrame.new(0, 0.34 * u, 0.1 * u))
	local lean = cf * CFrame.new(0, 0.42 * u, 0.15 * u) * CFrame.Angles(-0.55, 0, 0)
	local torso = blob(model, parent, "OpBody", Vector3.new(0.72, 0.95, 0.62) * u, GOLD, lean * CFrame.new(0, 0.42 * u, 0))
	-- The domed head, sitting forward on the top of the body.
	local head = blob(model, torso, "OpHead", Vector3.new(0.78, 0.6, 0.72) * u, GOLD, CFrame.new(0, 0.42 * u, -0.08 * u) * CFrame.Angles(0.35, 0, 0))
	box(model, head, "OpVisor", Vector3.new(0.7, 0.12, 0.2) * u, GOLD_DARK, CFrame.new(0, 0.1 * u, -0.26 * u))
	for _, side in ipairs({ -1, 1 }) do
		local eyeCf = CFrame.new(side * 0.17 * u, -0.06 * u, -0.32 * u)
		cyl(model, head, "OpEye", 0.08 * u, 0.3 * u, RIM, eyeCf * FACE)
		cyl(model, head, "OpPupil", 0.06 * u, 0.15 * u, PUPIL, eyeCf * CFrame.new(0, 0, -0.04 * u) * FACE)
	end
	if not lite then
		box(model, torso, "OpPlate", Vector3.new(0.3, 0.3, 0.06) * u, GOLD_LIGHT, CFrame.new(0, -0.05 * u, -0.3 * u))
	end
	-- Two long arms stretched forward, with pointed fingers.
	for _, side in ipairs({ -1, 1 }) do
		local shoulder = lean * CFrame.new(side * 0.4 * u, 0.55 * u, -0.05 * u)
		local reach = CFrame.Angles(0.55 - 1.85, side * -0.12, 0) -- swing the arm out in front
		local upper = shoulder * reach
		box(model, parent, "OpUpperArm", Vector3.new(0.12, 0.62, 0.12) * u, GOLD, upper * CFrame.new(0, 0.3 * u, 0))
		local elbow = upper * CFrame.new(0, 0.6 * u, 0) * CFrame.Angles(-0.15, 0, 0)
		box(model, parent, "OpForearm", Vector3.new(0.11, 0.6, 0.11) * u, GOLD, elbow * CFrame.new(0, 0.3 * u, 0))
		if not lite then
			blob(model, parent, "OpElbow", Vector3.new(0.18, 0.18, 0.18) * u, GOLD_DARK, elbow)
		end
		local wrist = elbow * CFrame.new(0, 0.62 * u, 0)
		box(model, parent, "OpHand", Vector3.new(0.22, 0.14, 0.1) * u, GOLD, wrist)
		for _, f in ipairs({ -1, 0, 1 }) do
			box(model, parent, "OpFinger", Vector3.new(0.05, 0.24, 0.05) * u, GOLD_DARK, wrist * CFrame.new(f * 0.08 * u, 0.16 * u, 0) * CFrame.Angles(0, 0, -f * 0.2))
		end
	end
	return head
end

function SmoothOperatorsStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "SmoothOperators"
	local rig = { Joints = {} }

	-- The invisible core the swarm hangs off.
	local core = newPart(model, "Body", Vector3.new(1.6, 2.4, 1) * s, GOLD)
	core.Transparency = 1
	core.Anchored = true
	core.Massless = false
	core.CFrame = CFrame.new()
	model.PrimaryPart = core
	rig.Body = core

	-- The leader in the middle (its head nods and glances: the Head joint).
	local headBase = CFrame.new(0, -0.6 * s, 0)
	local headOffset = CFrame.new()
	local leaderAnchor, leaderWeld = box(model, core, "Leader", Vector3.new(0.1, 0.1, 0.1) * s, GOLD, headBase * headOffset)
	leaderAnchor.Transparency = 1
	rig.Joints.Head = { Weld = leaderWeld, Base = headBase, Offset = headOffset }
	operator(model, leaderAnchor, CFrame.new(0, 0, 0.2 * s), 1.35 * s)

	-- A couple more crawling round it, at different heights and turns.
	local cloud = {
		{ -1.3, 1.2, 0.9, 0.85, 0.25 }, { 1.25, -1.35, 1.0, 0.8, -0.3 }, { 0.2, 1.55, 1.6, 0.65, 0.05 },
	}
	for _, o in ipairs(cloud) do
		operator(model, core, CFrame.new(o[1] * s, o[2] * s, o[3] * s) * CFrame.Angles(0, o[5], 0), o[4] * s, true)
	end

	-- Two on the sides that throw themselves forward on a punch.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.35 * s, 0.4 * s, -0.2 * s)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local squad, weld = box(model, core, a[1], Vector3.new(0.1, 0.1, 0.1) * s, GOLD, base * offset)
		squad.Transparency = 1
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		operator(model, squad, CFrame.new(0, -0.4 * s, 0) * CFrame.Angles(0, -side * 0.15, 0), 0.9 * s)
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, 0.3 * s, -1.6 * s)
			point.Parent = squad
			rig.NailPoint = point
		end
	end
	return model, rig
end

return SmoothOperatorsStand
```
