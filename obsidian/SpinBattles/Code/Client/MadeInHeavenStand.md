---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# MadeInHeavenStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `MadeInHeavenStand` (capitals matter) |

**What it does:** MADE IN HEAVEN (Enrico Pucci), blocky: a CENTAUR. a lean WHITE human upper body with black STRIPES round the arms and a cyan band at the waist; on its chest a SPEED DIAL (a white face, tick marks, a red needle) a rounded white helmet-head with a black eye band (cyan eyes), two swept-back fins and a long white MANE streaming down its back below the waist, the body of a white HORSE (black spots, a long white tail) on four striped legs with dark hooves The front pair of legs are Leg1/Leg2 (they move with TuskStand's animation); the back pair are fixed. Registered with TuskStandModels by MadeInHeavenVFX.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **MadeInHeavenStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.MadeInHeavenStand  (StarterPlayerScripts.SpinClient.TuskActVFX.MadeInHeavenStand)

	MADE IN HEAVEN (Enrico Pucci), blocky: a CENTAUR.
	  * a lean WHITE human upper body with black STRIPES round the arms
	    and a cyan band at the waist; on its chest a SPEED DIAL (a white
	    face, tick marks, a red needle)
	  * a rounded white helmet-head with a black eye band (cyan eyes), two
	    swept-back fins and a long white MANE streaming down its back
	  * below the waist, the body of a white HORSE (black spots, a long
	    white tail) on four striped legs with dark hooves
	The front pair of legs are Leg1/Leg2 (they move with TuskStand's
	animation); the back pair are fixed. Registered with TuskStandModels by
	MadeInHeavenVFX.
]]

local MadeInHeavenStand = {}

local WHITE = Color3.fromRGB(242, 240, 232)
local WHITE_SHADE = Color3.fromRGB(196, 196, 204)
local BLACK = Color3.fromRGB(28, 28, 34)
local CYAN = Color3.fromRGB(80, 210, 225)
local RED = Color3.fromRGB(220, 50, 50)
local HOOF = Color3.fromRGB(60, 56, 64)

MadeInHeavenStand.Aura = Color3.fromRGB(150, 230, 245)
MadeInHeavenStand.AuraLight = Color3.fromRGB(255, 255, 240)
MadeInHeavenStand.Offset = CFrame.new(2.4, 1.8, 3.2)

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

local function stripes(model, part, size, count)
	for k = 1, count do
		local y = -size.Y / 2 + size.Y * (k - 0.5) / count
		box(model, part, "Stripe", Vector3.new(size.X + 0.04, 0.07, size.Z + 0.04), BLACK, CFrame.new(0, y, 0))
	end
end

-- A horse leg: upper, striped lower, hoof.
local function horseLeg(model, parent, name, base, s)
	local offset = CFrame.new(0, -1.0 * s, 0)
	local size = Vector3.new(0.45, 2.0, 0.5) * s
	local leg, weld = box(model, parent, name, size, WHITE, base * offset)
	stripes(model, leg, size, 4)
	box(model, leg, "Hoof", Vector3.new(0.5, 0.3, 0.6) * s, HOOF, CFrame.new(0, -1.05 * s, -0.04 * s))
	return leg, weld, offset
end

function MadeInHeavenStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "MadeInHeaven"
	local rig = { Joints = {} }

	-- The human upper body.
	local tsize = Vector3.new(1.8, 1.7, 0.95) * s
	local torso = newPart(model, "Body", tsize, WHITE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- The speed dial on its chest.
	local dial = box(model, torso, "Dial", Vector3.new(0.08, 0.8, 0.8) * s, WHITE_SHADE, CFrame.new(0, 0.25 * s, front - 0.04 * s) * CFrame.Angles(0, math.pi / 2, 0))
	dial.Shape = Enum.PartType.Cylinder
	local face = box(model, torso, "DialFace", Vector3.new(0.09, 0.66, 0.66) * s, WHITE, CFrame.new(0, 0.25 * s, front - 0.05 * s) * CFrame.Angles(0, math.pi / 2, 0))
	face.Shape = Enum.PartType.Cylinder
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		box(model, torso, "DialTick", Vector3.new(0.03, 0.09, 0.03) * s, BLACK, CFrame.new(math.cos(a) * 0.26 * s, 0.25 * s + math.sin(a) * 0.26 * s, front - 0.1 * s) * CFrame.Angles(0, 0, a + math.pi / 2))
	end
	box(model, torso, "DialNeedle", Vector3.new(0.04, 0.3, 0.03) * s, RED, CFrame.new(0.07 * s, 0.33 * s, front - 0.11 * s) * CFrame.Angles(0, 0, -0.7), Enum.Material.Neon)
	box(model, torso, "Waist", Vector3.new(1.35, 0.6, 0.8) * s, WHITE, CFrame.new(0, -1.1 * s, 0))
	box(model, torso, "WaistBand", Vector3.new(1.4, 0.12, 0.84) * s, CYAN, CFrame.new(0, -0.85 * s, 0), Enum.Material.Neon)
	box(model, torso, "Neck", Vector3.new(0.45, 0.4, 0.45) * s, WHITE_SHADE, CFrame.new(0, 1.05 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.7, 0.6, 0.75) * s, WHITE, CFrame.new(side * 1.05 * s, 0.65 * s, 0))
		box(model, torso, "ShoulderStripe", Vector3.new(0.72, 0.07, 0.77) * s, BLACK, CFrame.new(side * 1.05 * s, 0.6 * s, 0))
	end

	-- The head: helmet, black eye band with cyan eyes, swept-back fins, a mane.
	local hs = s * 1.1
	local headBase = CFrame.new(0, 1.2 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.78, 0.98, 0.88) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	box(model, head, "EyeBand", Vector3.new(0.74, 0.18, 0.1) * hs, BLACK, CFrame.new(0, 0.06 * hs, hf + 0.06 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.06, 0.05) * hs, CYAN, CFrame.new(side * 0.16 * hs, 0.06 * hs, hf + 0.005 * hs), Enum.Material.Neon)
		box(model, head, "Fin", Vector3.new(0.06, 0.25, 0.55) * hs, WHITE_SHADE, CFrame.new(side * 0.36 * hs, 0.3 * hs, 0.2 * hs) * CFrame.Angles(-0.5, 0, side * -0.2))
	end
	box(model, head, "Mouth", Vector3.new(0.16, 0.03, 0.03) * hs, BLACK, CFrame.new(0, -0.24 * hs, hf + 0.03 * hs))
	for k = 0, 4 do
		box(model, head, "Mane", Vector3.new(0.5 - k * 0.06, 0.4, 0.2) * hs, k % 2 == 0 and WHITE or WHITE_SHADE, CFrame.new(0, 0.35 * hs - k * 0.38 * hs, 0.45 * hs + k * 0.12 * hs) * CFrame.Angles(0.35, 0, 0))
	end

	-- Striped human arms.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.2 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local asize = Vector3.new(0.5, 2.0, 0.5) * s
		local arm, weld = box(model, torso, a[1], asize, WHITE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		stripes(model, arm, asize, 5)
		box(model, arm, "Cuff", Vector3.new(0.56, 0.18, 0.56) * s, CYAN, CFrame.new(0, -0.9 * s, 0), Enum.Material.Neon)
		local hand = box(model, arm, "Hand", Vector3.new(0.48, 0.45, 0.46) * s, WHITE_SHADE, CFrame.new(0, -1.2 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- The horse body behind and below: barrel, spots, tail; four legs.
	local barrel = egg(model, torso, "HorseBody", Vector3.new(1.6, 1.4, 3.4) * s, WHITE, CFrame.new(0, -1.85 * s, 1.35 * s))
	for _, sp in ipairs({ { 0.5, 0.3, 0.6 }, { -0.55, 0.1, 1.6 }, { 0.3, -0.2, 2.4 }, { -0.4, 0.4, 2.6 }, { 0.6, 0.2, 1.9 } }) do
		egg(model, barrel, "Spot", Vector3.new(0.3, 0.26, 0.4) * s, BLACK, CFrame.new(sp[1] * s, sp[2] * s, (sp[3] - 1.35) * s))
	end
	for k = 0, 3 do
		box(model, barrel, "Tail", Vector3.new(0.22, 0.6, 0.22) * s, k % 2 == 0 and WHITE or WHITE_SHADE, CFrame.new(0, 0.1 * s - k * 0.42 * s, 1.75 * s + k * 0.12 * s) * CFrame.Angles(0.5 - k * 0.15, 0, 0))
	end
	for i, side in ipairs({ -1, 1 }) do
		-- Front legs (animated).
		local base = CFrame.new(side * 0.45 * s, -2.4 * s, 0.2 * s)
		local leg, weld, offset = horseLeg(model, torso, "Leg" .. i, base, s)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		-- Back legs (fixed).
		horseLeg(model, torso, "BackLeg" .. i, CFrame.new(side * 0.45 * s, -2.4 * s, 2.6 * s), s)
	end
	return model, rig
end

return MadeInHeavenStand
```
