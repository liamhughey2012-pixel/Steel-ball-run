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

**What it does:** The swarm for Dragona's moveset, blocky and an ORIGINAL design (a cloud of "little operators", not a copy of any official artwork): a dozen tiny figures hovering together, magenta and white. each one: a round magenta head with ONE big white eye (dark pupil), a stubby white body with a magenta belt, two little arms and a tiny antenna stub a "leader" in the middle, a bit bigger, and two squads on the sides that throw themselves forward on a punch (the ArmL / ArmR joints) The core part is invisible: what you see is just the swarm. Registered with TuskStandModels by SmoothOperatorsVFX, so TuskStand floats it with a pink aura.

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

	The swarm for Dragona's moveset, blocky and an ORIGINAL design (a cloud of
	"little operators", not a copy of any official artwork): a dozen tiny
	figures hovering together, magenta and white.
	  * each one: a round magenta head with ONE big white eye (dark pupil),
	    a stubby white body with a magenta belt, two little arms and a tiny
	    antenna stub
	  * a "leader" in the middle, a bit bigger, and two squads on the sides
	    that throw themselves forward on a punch (the ArmL / ArmR joints)
	The core part is invisible: what you see is just the swarm.
	Registered with TuskStandModels by SmoothOperatorsVFX, so TuskStand
	floats it with a pink aura.
]]

local SmoothOperatorsStand = {}

local PINK = Color3.fromRGB(226, 70, 150)
local PINK_DARK = Color3.fromRGB(160, 40, 104)
local WHITE = Color3.fromRGB(245, 240, 246)
local PUPIL = Color3.fromRGB(40, 20, 40)

SmoothOperatorsStand.Aura = Color3.fromRGB(240, 110, 180)
SmoothOperatorsStand.AuraLight = Color3.fromRGB(255, 220, 240)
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

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- A flat disc facing forward (-Z).
local function disc(model, parent, name, d, depth, color, cf, material)
	local p = box(model, parent, name, Vector3.new(depth, d, d), color, cf * CFrame.Angles(0, math.pi / 2, 0), material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- One little operator, its feet at `cf` (facing -Z), `u` studs per unit.
local function operator(model, parent, cf, u)
	local body = box(model, parent, "OpBody", Vector3.new(0.5, 0.5, 0.4) * u, WHITE, cf * CFrame.new(0, 0.35 * u, 0))
	box(model, body, "OpBelt", Vector3.new(0.52, 0.1, 0.42) * u, PINK_DARK, CFrame.new(0, -0.12 * u, 0))
	local head = ball(model, body, "OpHead", 0.78 * u, PINK, CFrame.new(0, 0.6 * u, 0))
	disc(model, head, "OpEye", 0.48 * u, 0.08 * u, WHITE, CFrame.new(0, 0.02 * u, -0.34 * u), Enum.Material.Neon)
	disc(model, head, "OpPupil", 0.22 * u, 0.06 * u, PUPIL, CFrame.new(0, 0.02 * u, -0.39 * u))
	box(model, head, "OpAntenna", Vector3.new(0.08, 0.22, 0.08) * u, PINK_DARK, CFrame.new(0, 0.46 * u, 0))
	ball(model, head, "OpAntennaTip", 0.14 * u, WHITE, CFrame.new(0, 0.6 * u, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, body, "OpArm", Vector3.new(0.14, 0.4, 0.14) * u, PINK, CFrame.new(side * 0.33 * u, 0, -0.04 * u) * CFrame.Angles(0.3, 0, side * 0.35))
		box(model, body, "OpLeg", Vector3.new(0.16, 0.22, 0.16) * u, PINK_DARK, CFrame.new(side * 0.13 * u, -0.34 * u, 0))
	end
	return head
end

function SmoothOperatorsStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "SmoothOperators"
	local rig = { Joints = {} }

	-- The invisible core the swarm hangs off.
	local core = newPart(model, "Body", Vector3.new(1.6, 2.4, 1) * s, PINK)
	core.Transparency = 1
	core.Anchored = true
	core.Massless = false
	core.CFrame = CFrame.new()
	model.PrimaryPart = core
	rig.Body = core

	-- The leader in the middle (its head nods and glances: the Head joint).
	local headBase = CFrame.new(0, -0.6 * s, 0)
	local headOffset = CFrame.new()
	local leaderAnchor, leaderWeld = box(model, core, "Leader", Vector3.new(0.1, 0.1, 0.1) * s, PINK, headBase * headOffset)
	leaderAnchor.Transparency = 1
	rig.Joints.Head = { Weld = leaderWeld, Base = headBase, Offset = headOffset }
	operator(model, leaderAnchor, CFrame.new(), 1.5 * s)

	-- A loose cloud of operators round it, at different heights and turns.
	local cloud = {
		{ -0.9, 0.9, 0.3, 0.9, 0.2 }, { 0.95, 0.75, 0.2, 0.95, -0.25 }, { 0, 1.5, 0.5, 0.8, 0 },
		{ -0.6, -1.5, 0.6, 0.85, 0.4 }, { 0.7, -1.4, 0.5, 0.8, -0.3 }, { -1.5, -0.2, 0.7, 0.75, 0.5 },
		{ 1.55, -0.1, 0.6, 0.75, -0.5 }, { 0.3, 0.3, 1.2, 0.7, 0.1 },
	}
	for _, o in ipairs(cloud) do
		operator(model, core, CFrame.new(o[1] * s, o[2] * s, o[3] * s) * CFrame.Angles(0, o[5], 0), o[4] * s)
	end

	-- Two squads on the sides that throw themselves forward on a punch.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.1 * s, 0.6 * s, -0.2 * s)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local squad, weld = box(model, core, a[1], Vector3.new(0.1, 0.1, 0.1) * s, PINK, base * offset)
		squad.Transparency = 1
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		operator(model, squad, CFrame.new(0, -0.4 * s, 0), 0.9 * s)
		operator(model, squad, CFrame.new(side * 0.5 * s, -0.9 * s, -0.3 * s) * CFrame.Angles(0, -side * 0.3, 0), 0.75 * s)
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.4 * s, -0.4 * s)
			point.Parent = squad
			rig.NailPoint = point
		end
	end
	return model, rig
end

return SmoothOperatorsStand
```
