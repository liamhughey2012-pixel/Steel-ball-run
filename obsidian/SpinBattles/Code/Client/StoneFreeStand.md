---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# StoneFreeStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `StoneFreeStand` (capitals matter) |

**What it does:** STONE FREE (Jolyne Cujoh, Part 6), blocky: a slim, athletic SKY-BLUE body wound all over with darker navy STRING BANDS (round the chest, waist, arms and legs) a pale chest plate with a spool of string on it; a navy belt a rounded helmet with a dark VISOR across the eyes (two pale lenses glinting through), a pale lower face and a navy mouth line coils of string round the wrists and ankles; loose strands unravelling from the fingertips Registered with TuskStandModels by JolyneVFX, so TuskStand floats it behind her with a blue aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **StoneFreeStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.StoneFreeStand  (StarterPlayerScripts.SpinClient.TuskActVFX.StoneFreeStand)

	STONE FREE (Jolyne Cujoh, Part 6), blocky:
	  * a slim, athletic SKY-BLUE body wound all over with darker navy
	    STRING BANDS (round the chest, waist, arms and legs)
	  * a pale chest plate with a spool of string on it; a navy belt
	  * a rounded helmet with a dark VISOR across the eyes (two pale
	    lenses glinting through), a pale lower face and a navy mouth line
	  * coils of string round the wrists and ankles; loose strands
	    unravelling from the fingertips
	Registered with TuskStandModels by JolyneVFX, so TuskStand floats it
	behind her with a blue aura.
]]

local StoneFreeStand = {}

local BLUE = Color3.fromRGB(120, 186, 232)
local BLUE_SHADE = Color3.fromRGB(86, 148, 206)
local NAVY = Color3.fromRGB(34, 52, 104)
local PALE = Color3.fromRGB(226, 236, 246)
local PALE_SHADE = Color3.fromRGB(176, 192, 214)
local VISOR = Color3.fromRGB(26, 30, 54)
local LENS = Color3.fromRGB(170, 236, 255)
local STRING = Color3.fromRGB(170, 220, 250)

StoneFreeStand.Aura = Color3.fromRGB(110, 190, 245)
StoneFreeStand.AuraLight = Color3.fromRGB(210, 240, 255)
StoneFreeStand.Offset = CFrame.new(2, 1.4, 2.6)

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

-- Navy string bands wound round a limb (`size` its box size), tilted a
-- little, like string wrapped round it.
local function bands(model, part, size, count, tilt)
	for k = 1, count do
		local y = -size.Y / 2 + size.Y * (k - 0.5) / count
		box(model, part, "StringBand", Vector3.new(size.X + 0.04, 0.06, size.Z + 0.04), NAVY, CFrame.new(0, y, 0) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * (tilt or 0.12)))
	end
end

function StoneFreeStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "StoneFree"
	local rig = { Joints = {} }

	-- A slim chest, narrowing to the waist.
	local tsize = Vector3.new(1.9, 1.8, 0.95) * s
	local torso = newPart(model, "Body", tsize, BLUE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- The pale chest plate with a spool of string on it.
	box(model, torso, "ChestPlate", Vector3.new(1.3, 0.9, 0.08) * s, PALE, CFrame.new(0, 0.35 * s, front - 0.03 * s))
	box(model, torso, "ChestPlateEdge", Vector3.new(1.34, 0.06, 0.1) * s, NAVY, CFrame.new(0, -0.12 * s, front - 0.03 * s))
	local spool = box(model, torso, "Spool", Vector3.new(0.12, 0.34, 0.34) * s, NAVY, CFrame.new(0, 0.38 * s, front - 0.1 * s) * CFrame.Angles(0, math.pi / 2, 0))
	spool.Shape = Enum.PartType.Cylinder
	box(model, torso, "SpoolThread", Vector3.new(0.26, 0.24, 0.06) * s, STRING, CFrame.new(0, 0.38 * s, front - 0.12 * s), Enum.Material.Neon)
	-- String bands round the ribs, crossing at the back.
	for k = 0, 2 do
		box(model, torso, "StringBand", Vector3.new(tsize.X + 0.04 * s, 0.06 * s, tsize.Z + 0.04 * s), NAVY, CFrame.new(0, -0.35 * s - k * 0.2 * s, 0) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * 0.1))
	end
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "BackCross", Vector3.new(0.08, 1.9, 0.04) * s, NAVY, CFrame.new(0, 0, -front + 0.02 * s) * CFrame.Angles(0, 0, side * 0.55))
		-- Rounded shoulders.
		egg(model, torso, "Shoulder", Vector3.new(0.75, 0.6, 0.8) * s, BLUE_SHADE, CFrame.new(side * 1.05 * s, 0.7 * s, 0))
	end
	-- A narrow waist, a navy belt, hips.
	box(model, torso, "Waist", Vector3.new(1.35, 0.6, 0.8) * s, BLUE_SHADE, CFrame.new(0, -1.15 * s, 0))
	box(model, torso, "Belt", Vector3.new(1.45, 0.16, 0.86) * s, NAVY, CFrame.new(0, -1.42 * s, 0))
	box(model, torso, "Hips", Vector3.new(1.55, 0.55, 0.88) * s, BLUE, CFrame.new(0, -1.75 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.45, 0.35, 0.45) * s, PALE_SHADE, CFrame.new(0, 1.05 * s, 0))

	-- The head: a rounded helmet, a dark visor with two pale lenses, a pale
	-- lower face.
	local hs = s * 1.15
	local headBase = CFrame.new(0, 1.2 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.85, 1.0, 0.9) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, BLUE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Face", Vector3.new(0.56, 0.5, 0.14) * hs, PALE, CFrame.new(0, -0.17 * hs, hf + 0.07 * hs))
	box(model, head, "Visor", Vector3.new(0.78, 0.2, 0.12) * hs, VISOR, CFrame.new(0, 0.07 * hs, hf + 0.04 * hs))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, head, "Lens", Vector3.new(0.2, 0.1, 0.05) * hs, LENS, CFrame.new(side * 0.17 * hs, 0.07 * hs, hf - 0.02 * hs), Enum.Material.Neon)
		-- Ear guards with string coiled round them.
		local ear = box(model, head, "EarGuard", Vector3.new(0.14, 0.34, 0.34) * hs, NAVY, CFrame.new(side * 0.43 * hs, 0, 0) * CFrame.Angles(0, math.pi / 2, 0))
		ear.Shape = Enum.PartType.Cylinder
	end
	box(model, head, "Mouth", Vector3.new(0.18, 0.03, 0.03) * hs, NAVY, CFrame.new(0, -0.27 * hs, hf - 0.01 * hs))
	-- A ridge over the top of the helmet.
	box(model, head, "Crest", Vector3.new(0.12, 0.1, 0.8) * hs, NAVY, CFrame.new(0, 0.48 * hs, 0.02 * hs))

	-- Slim arms wound with string, coils at the wrists, strands off the fingers.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.2 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local asize = Vector3.new(0.52, 2.0, 0.52) * s
		local arm, weld = box(model, torso, a[1], asize, BLUE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		bands(model, arm, asize, 5, 0.15)
		box(model, arm, "WristCoil", Vector3.new(0.6, 0.22, 0.6) * s, STRING, CFrame.new(0, -0.9 * s, 0), Enum.Material.Neon)
		local hand = box(model, arm, "Hand", Vector3.new(0.5, 0.45, 0.48) * s, PALE, CFrame.new(0, -1.22 * s, 0))
		for f = -1, 1 do
			box(model, hand, "Strand", Vector3.new(0.03, 0.5 + math.abs(f) * 0.12, 0.03) * s, STRING, CFrame.new(f * 0.13 * s, -0.45 * s, -0.12 * s) * CFrame.Angles(0.3, 0, f * 0.2), Enum.Material.Neon)
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Long legs, banded, coils at the ankles, pale boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -2.0 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local lsize = Vector3.new(0.6, 2.4, 0.6) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, BLUE, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		bands(model, leg, lsize, 6, 0.12)
		egg(model, leg, "Knee", Vector3.new(0.48, 0.42, 0.24) * s, PALE_SHADE, CFrame.new(0, 0.05 * s, -0.32 * s))
		box(model, leg, "AnkleCoil", Vector3.new(0.68, 0.2, 0.68) * s, STRING, CFrame.new(0, -0.85 * s, 0), Enum.Material.Neon)
		box(model, leg, "Boot", Vector3.new(0.64, 0.5, 0.76) * s, PALE, CFrame.new(0, -1.1 * s, -0.06 * s))
	end
	return model, rig
end

return StoneFreeStand
```
