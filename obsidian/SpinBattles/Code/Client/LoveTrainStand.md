---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# LoveTrainStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `LoveTrainStand` (capitals matter) |

**What it does:** D4C -LOVE TRAIN- (Funny Valentine with the complete Saint's Corpse), blocky, matched to the art the user sent: paler and more sculpted than everyday D4C, metallic silver-blue rather than shiny ice-blue: a rounded HELMET head: a dark ring round the face like a visor, a ridge down the middle, two round PINK DOTS on the face, narrow dark eyes, and dark navy RABBIT EARS swept far back a dark collar; a sculpted body (pecs, a segmented stomach) with soft shading, no crosses rounded shoulder caps with pink rims PINK only at the joints: wrist cuffs, knee rings, ankle bands, a pink band at the hips No glow of its own (the light is the gap of light round Valentine). Registered with TuskStandModels by LoveTrainVFX (Act 33).

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **LoveTrainStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.LoveTrainStand  (StarterPlayerScripts.SpinClient.TuskActVFX.LoveTrainStand)

	D4C -LOVE TRAIN- (Funny Valentine with the complete Saint's Corpse),
	blocky, matched to the art the user sent: paler and more sculpted than
	everyday D4C, metallic silver-blue rather than shiny ice-blue:
	  * a rounded HELMET head: a dark ring round the face like a visor, a
	    ridge down the middle, two round PINK DOTS on the face, narrow dark
	    eyes, and dark navy RABBIT EARS swept far back
	  * a dark collar; a sculpted body (pecs, a segmented stomach) with
	    soft shading, no crosses
	  * rounded shoulder caps with pink rims
	  * PINK only at the joints: wrist cuffs, knee rings, ankle bands, a
	    pink band at the hips
	No glow of its own (the light is the gap of light round Valentine).
	Registered with TuskStandModels by LoveTrainVFX (Act 33).
]]

local LoveTrainStand = {}

local BODY = Color3.fromRGB(198, 214, 226)
local BODY_SHADE = Color3.fromRGB(150, 170, 190)
local BODY_DEEP = Color3.fromRGB(116, 134, 158)
local SHINE = Color3.fromRGB(232, 240, 246)
local PINK = Color3.fromRGB(226, 130, 170)
local PINK_DEEP = Color3.fromRGB(186, 92, 136)
local NAVY = Color3.fromRGB(52, 62, 96)
local DARK = Color3.fromRGB(30, 34, 52)

-- Soft, not glaring: a pale lilac haze round it.
LoveTrainStand.Aura = Color3.fromRGB(214, 200, 236)
LoveTrainStand.AuraLight = Color3.fromRGB(236, 230, 246)
LoveTrainStand.Offset = CFrame.new(2.3, 1.6, 2.8)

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

local function cyl(model, parent, name, length, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(length, d, d), color, cf, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A pink ring round a limb at height y (limb along its Y).
local function ring(model, parent, size, y, thick, color)
	return box(model, parent, "PinkRing", Vector3.new(size.X + 0.08, thick, size.Z + 0.08), color or PINK, CFrame.new(0, y, 0))
end

function LoveTrainStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "D4CLoveTrain"
	local rig = { Joints = {} }

	-- A sculpted torso (the anchored root).
	local torso = newPart(model, "Body", Vector3.new(2.0, 1.75, 1.0) * s, BODY, Enum.Material.Metal)
	torso.Reflectance = 0.05
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.51 * s
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Pec", Vector3.new(0.95, 0.75, 0.22) * s, SHINE, CFrame.new(side * 0.47 * s, 0.32 * s, front - 0.02 * s))
		box(model, torso, "PecLine", Vector3.new(0.85, 0.04, 0.05) * s, BODY_DEEP, CFrame.new(side * 0.47 * s, -0.06 * s, front - 0.05 * s) * CFrame.Angles(0, 0, side * 0.18))
		box(model, torso, "Flank", Vector3.new(0.12, 1.3, 0.9) * s, BODY_SHADE, CFrame.new(side * 0.98 * s, -0.1 * s, 0))
	end
	box(model, torso, "Sternum", Vector3.new(0.06, 1.0, 0.06) * s, BODY_DEEP, CFrame.new(0, 0.15 * s, front - 0.04 * s))
	box(model, torso, "Collar", Vector3.new(0.9, 0.22, 0.75) * s, DARK, CFrame.new(0, 0.92 * s, 0.02 * s))
	-- A segmented stomach and a narrow waist.
	box(model, torso, "Waist", Vector3.new(1.35, 0.75, 0.8) * s, BODY_SHADE, CFrame.new(0, -1.15 * s, 0), Enum.Material.Metal)
	for k = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			egg(model, torso, "Ab", Vector3.new(0.38, 0.22, 0.1) * s, BODY, CFrame.new(side * 0.21 * s, (-0.85 - k * 0.24) * s, -0.4 * s))
		end
	end
	-- A pink band at the hips.
	box(model, torso, "HipBand", Vector3.new(1.45, 0.2, 0.86) * s, PINK, CFrame.new(0, -1.55 * s, 0))
	box(model, torso, "Hips", Vector3.new(1.4, 0.45, 0.82) * s, BODY_SHADE, CFrame.new(0, -1.82 * s, 0), Enum.Material.Metal)
	box(model, torso, "Neck", Vector3.new(0.42, 0.42, 0.42) * s, BODY_DEEP, CFrame.new(0, 1.05 * s, 0))

	-- Head: a rounded helmet, a dark ring round the face, pink dots, swept-back ears.
	local hs = s * 1.3
	local headBase = CFrame.new(0, 1.18 * s, 0)
	local headOffset = CFrame.new(0, 0.58 * hs, 0)
	local head, headWeld = egg(model, torso, "Head", Vector3.new(0.92, 1.12, 0.98) * hs, BODY, headBase * headOffset, Enum.Material.Metal)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.47 * hs
	-- The visor ring round the face.
	cyl(model, head, "FaceRing", 0.08 * hs, 0.86 * hs, DARK, CFrame.new(0, -0.02 * hs, hf + 0.08 * hs) * CFrame.Angles(0, math.pi / 2, 0))
	egg(model, head, "Face", Vector3.new(0.7, 0.74, 0.12) * hs, SHINE, CFrame.new(0, -0.02 * hs, hf + 0.04 * hs))
	box(model, head, "Ridge", Vector3.new(0.07, 0.62, 0.06) * hs, BODY_DEEP, CFrame.new(0, 0.0, hf - 0.02 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.18, 0.07, 0.04) * hs, DARK, CFrame.new(side * 0.15 * hs, 0.1 * hs, hf - 0.02 * hs) * CFrame.Angles(0, 0, side * 0.18))
		-- The pink dots on the face.
		cyl(model, head, "PinkDot", 0.05 * hs, 0.16 * hs, PINK, CFrame.new(side * 0.2 * hs, -0.12 * hs, hf - 0.01 * hs) * CFrame.Angles(0, math.pi / 2, 0))
		cyl(model, head, "PinkDotRim", 0.04 * hs, 0.2 * hs, PINK_DEEP, CFrame.new(side * 0.2 * hs, -0.12 * hs, hf + 0.005 * hs) * CFrame.Angles(0, math.pi / 2, 0))
		-- Dark navy rabbit ears swept far back.
		local earBase = CFrame.new(side * 0.22 * hs, 0.42 * hs, 0.25 * hs) * CFrame.Angles(-1.05, 0, side * -0.12)
		for k = 0, 2 do
			local w = (0.42 - k * 0.09) * hs
			box(model, head, "Ear", Vector3.new(w, 0.7 * hs, 0.1 * hs), NAVY, earBase * CFrame.new(0, (0.35 + k * 0.66) * hs, 0))
		end
		box(model, head, "EarEdge", Vector3.new(0.05, 1.6, 0.11) * hs, BODY_SHADE, earBase * CFrame.new(side * 0.13 * hs, 1.0 * hs, 0))
	end
	box(model, head, "Mouth", Vector3.new(0.12, 0.04, 0.04) * hs, PINK_DEEP, CFrame.new(0, -0.3 * hs, hf + 0.02 * hs))

	-- Arms: rounded shoulder caps with pink rims, pink wrist cuffs.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local capCF = CFrame.new(side * 1.25 * s, 0.68 * s, 0)
		egg(model, torso, "ShoulderCap", Vector3.new(0.95, 0.8, 0.95) * s, BODY, capCF, Enum.Material.Metal)
		egg(model, torso, "CapRim", Vector3.new(1.0, 0.22, 1.0) * s, PINK, capCF * CFrame.new(0, -0.25 * s, 0))
		local base = CFrame.new(side * 1.35 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local size = Vector3.new(0.5, 2.2, 0.5) * s
		local arm, weld = box(model, torso, a[1], size, BODY, base * offset, Enum.Material.Metal)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		egg(model, arm, "Bicep", Vector3.new(0.6, 0.8, 0.6) * s, SHINE, CFrame.new(0, 0.5 * s, 0))
		box(model, arm, "Forearm", Vector3.new(0.58, 0.85, 0.58) * s, BODY_SHADE, CFrame.new(0, -0.5 * s, 0), Enum.Material.Metal)
		ring(model, arm, Vector3.new(0.58, 0, 0.58) * s, -0.95 * s, 0.16 * s)
		local hand = box(model, arm, "Hand", Vector3.new(0.48, 0.48, 0.42) * s, BODY, CFrame.new(0, -1.3 * s, 0), Enum.Material.Metal)
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.09, 0.42, 0.09) * s, BODY_SHADE, CFrame.new(f * 0.11 * s, -0.42 * s, -0.04 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Legs: sculpted thighs, pink knee rings and ankle bands.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -1.85 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local size = Vector3.new(0.6, 2.5, 0.6) * s
		local leg, weld = box(model, torso, "Leg" .. i, size, BODY, base * offset, Enum.Material.Metal)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		egg(model, leg, "Thigh", Vector3.new(0.72, 1.0, 0.72) * s, SHINE, CFrame.new(0, 0.62 * s, 0))
		ring(model, leg, Vector3.new(0.6, 0, 0.6) * s, 0.05 * s, 0.2 * s)
		egg(model, leg, "KneeCap", Vector3.new(0.4, 0.34, 0.2) * s, PINK, CFrame.new(0, 0.05 * s, -0.33 * s))
		box(model, leg, "Shin", Vector3.new(0.62, 0.9, 0.62) * s, BODY_SHADE, CFrame.new(0, -0.62 * s, 0), Enum.Material.Metal)
		ring(model, leg, Vector3.new(0.62, 0, 0.62) * s, -1.08 * s, 0.14 * s)
		box(model, leg, "Foot", Vector3.new(0.52, 0.28, 0.92) * s, BODY, CFrame.new(0, -1.36 * s, -0.16 * s), Enum.Material.Metal)
	end
	return model, rig
end

return LoveTrainStand
```
