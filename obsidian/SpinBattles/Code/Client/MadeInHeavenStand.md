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

**What it does:** MADE IN HEAVEN (Enrico Pucci), blocky, matched to the art: a muscular silver-white RIDER grown out of the back of a white HORSE. the rider: glossy silver-white, muscular; round GAUGES (white dials, cyan rims, gold needles) on its shoulders, forearms and chest side its head: dark, with a GAUGE for a face (gold rim, cyan arc), GREEN WIRE coiled round and round it, and a fan of white FEATHERS with pink tips spread behind its head like a headdress the horse: white-silver, a black stripe slanting across its shoulder, a big GAUGE on its flank; its own long head and ears with a GOLD GEAR gauge on the brow and GOLD PLATES (blinkers) on each side; a RED bridle, and red REINS running back to the rider's hands; GOLD hooves; a long GOLD segmented tail curving up behind The front horse legs are Leg1/Leg2 (they move with TuskStand's animation); the back pair are fixed. Registered with TuskStandModels by MadeInHeavenVFX.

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
```
