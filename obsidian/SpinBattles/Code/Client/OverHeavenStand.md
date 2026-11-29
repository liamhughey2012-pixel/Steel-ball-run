---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# OverHeavenStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `OverHeavenStand` (capitals matter) |

**What it does:** THE WORLD OVER HEAVEN, blocky, matched to its art (2026-11-29): a tall, muscular LAVENDER body the head: a tall WHITE rectangular mask, flat on top, with a narrow slit for eyes and a short crest; a pale-gold chin two thick, RIBBED YELLOW straps coming over the shoulders and down the front of the chest to the belt, like heavy ropes a WHITE ribcage of curved plates over the chest and stomach ribbed yellow rolls over the shoulders; white forearm guards; yellow wrist cuffs with a round stud; white gloves a white belt with a big round GOLD DISC on its right hip white-silver knee guards; tall YELLOW boots up to the knee with a white band and a yellow "D" tab on the shin; yellow-green feet Registered with TuskStandModels by OverHeavenVFX, so TuskStand floats it behind DIO with a white-gold aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OverHeavenStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.OverHeavenStand  (StarterPlayerScripts.SpinClient.TuskActVFX.OverHeavenStand)

	THE WORLD OVER HEAVEN, blocky, matched to its art (2026-11-29):
	  * a tall, muscular LAVENDER body
	  * the head: a tall WHITE rectangular mask, flat on top, with a
	    narrow slit for eyes and a short crest; a pale-gold chin
	  * two thick, RIBBED YELLOW straps coming over the shoulders and down
	    the front of the chest to the belt, like heavy ropes
	  * a WHITE ribcage of curved plates over the chest and stomach
	  * ribbed yellow rolls over the shoulders; white forearm guards; yellow wrist cuffs with
	    a round stud; white gloves
	  * a white belt with a big round GOLD DISC on its right hip
	  * white-silver knee guards; tall YELLOW boots up to the knee with a
	    white band and a yellow "D" tab on the shin; yellow-green feet
	Registered with TuskStandModels by OverHeavenVFX, so TuskStand floats it
	behind DIO with a white-gold aura.
]]

local OverHeavenStand = {}

local SKIN = Color3.fromRGB(184, 164, 226)
local SKIN_SHADE = Color3.fromRGB(150, 128, 200)
local SKIN_LIGHT = Color3.fromRGB(212, 198, 242)
local WHITE = Color3.fromRGB(244, 244, 248)
local SILVER = Color3.fromRGB(196, 198, 210)
local YELLOW = Color3.fromRGB(236, 228, 96)
local YELLOW_SHADE = Color3.fromRGB(196, 186, 60)
local GOLD = Color3.fromRGB(232, 196, 70)
local GREEN = Color3.fromRGB(196, 224, 110)
local LINE = Color3.fromRGB(110, 96, 150)
local EYE = Color3.fromRGB(255, 236, 140)

OverHeavenStand.Aura = Color3.fromRGB(255, 248, 220)
OverHeavenStand.AuraLight = Color3.fromRGB(255, 226, 140)
OverHeavenStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

local function disc(model, parent, name, d, depth, color, cf, material)
	local p = box(model, parent, name, Vector3.new(depth, d, d), color, cf * CFrame.Angles(0, math.pi / 2, 0), material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A thick ribbed strap from a to b (local to parent): alternating segments.
local function ribbed(model, parent, name, a, b, thick, count)
	local dir = b - a
	for k = 0, count - 1 do
		local f = (k + 0.5) / count
		local p = a + dir * f
		local len = dir.Magnitude / count
		box(model, parent, name, Vector3.new(thick * (k % 2 == 0 and 1 or 0.86), thick * (k % 2 == 0 and 1 or 0.86), len * 0.98), k % 2 == 0 and YELLOW or YELLOW_SHADE, CFrame.lookAt(p, b))
	end
end

function OverHeavenStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "TheWorldOverHeaven"
	local rig = { Joints = {} }

	local torso = newPart(model, "Body", Vector3.new(2.2, 1.9, 1.1) * s, SKIN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.55 * s
	-- Pecs and the white ribcage over chest and stomach.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Pec", Vector3.new(0.9, 0.55, 0.12) * s, SKIN_LIGHT, CFrame.new(side * 0.48 * s, 0.45 * s, front - 0.03 * s))
		for k = 0, 3 do
			local y = (0.05 - k * 0.3) * s
			local w = (0.62 - k * 0.06) * s
			box(model, torso, "Rib", Vector3.new(w, 0.12 * s, 0.12 * s), WHITE, CFrame.new(side * (0.18 * s + w / 2), y, front - 0.05 * s) * CFrame.Angles(0, 0, side * (0.18 + k * 0.05)))
		end
	end
	box(model, torso, "Sternum", Vector3.new(0.18, 1.2, 0.13) * s, WHITE, CFrame.new(0, -0.3 * s, front - 0.06 * s))
	box(model, torso, "Waist", Vector3.new(1.55, 0.8, 0.9) * s, SKIN_SHADE, CFrame.new(0, -1.3 * s, 0))
	for k = 0, 1 do
		for _, side in ipairs({ -1, 1 }) do
			box(model, torso, "Ab", Vector3.new(0.34, 0.2, 0.06) * s, SKIN_LIGHT, CFrame.new(side * 0.2 * s, (-1.15 - k * 0.24) * s, -0.47 * s))
		end
	end
	-- The white belt and the big gold disc on its right hip.
	box(model, torso, "Belt", Vector3.new(1.7, 0.3, 1.0) * s, WHITE, CFrame.new(0, -1.68 * s, 0))
	box(model, torso, "BeltPlate", Vector3.new(0.5, 0.34, 0.08) * s, SILVER, CFrame.new(0, -1.68 * s, -0.53 * s), Enum.Material.Metal)
	disc(model, torso, "HipDisc", 0.95 * s, 0.22 * s, GOLD, CFrame.new(0.92 * s, -1.75 * s, -0.1 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	for k = 1, 3 do
		disc(model, torso, "HipDiscRing", (0.95 - k * 0.22) * s, (0.24 + k * 0.02) * s, k % 2 == 0 and GOLD or YELLOW_SHADE, CFrame.new(0.92 * s, -1.75 * s, -0.1 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	end
	box(model, torso, "Hips", Vector3.new(1.65, 0.5, 0.92) * s, SKIN, CFrame.new(0, -2.0 * s, 0))
	box(model, torso, "Cup", Vector3.new(0.6, 0.45, 0.1) * s, WHITE, CFrame.new(0, -2.0 * s, -0.48 * s))
	box(model, torso, "Neck", Vector3.new(0.55, 0.45, 0.55) * s, SKIN_SHADE, CFrame.new(0, 1.12 * s, 0))
	-- The two ribbed yellow straps: over the shoulders, down the chest, round the back.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.66
		-- over the shoulder (back to front), then straight down the chest to the belt
		ribbed(model, torso, "Strap", Vector3.new(x, 1.0, 0.62) * s, Vector3.new(x, 1.12, 0) * s, 0.42 * s, 4)
		ribbed(model, torso, "Strap", Vector3.new(x, 1.12, 0) * s, Vector3.new(x, 0.9, -0.72) * s, 0.42 * s, 4)
		ribbed(model, torso, "Strap", Vector3.new(x, 0.9, -0.72) * s, Vector3.new(side * 0.6, -1.55, -0.7) * s, 0.4 * s, 10)
		ribbed(model, torso, "Strap", Vector3.new(x, 1.0, 0.62) * s, Vector3.new(side * 0.6, -1.5, 0.66) * s, 0.36 * s, 8)
	end
	-- Head: a tall white rectangular mask, flat on top, slit eyes, short crest.
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.6 * s, 0)
	local head, headWeld = box(model, torso, "Head", Vector3.new(0.74, 1.15, 0.78) * s, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.39 * s
	box(model, head, "Mask", Vector3.new(0.82, 1.0, 0.1) * s, WHITE, CFrame.new(0, 0.06 * s, hf - 0.04 * s))
	box(model, head, "MaskTop", Vector3.new(0.9, 0.12, 0.9) * s, SILVER, CFrame.new(0, 0.6 * s, 0))
	box(model, head, "EyeSlit", Vector3.new(0.6, 0.06, 0.05) * s, LINE, CFrame.new(0, 0.18 * s, hf - 0.1 * s))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.05, 0.04) * s, EYE, CFrame.new(side * 0.16 * s, 0.18 * s, hf - 0.12 * s), Enum.Material.Neon)
		box(model, head, "Cheek", Vector3.new(0.05, 0.4, 0.05) * s, SILVER, CFrame.new(side * 0.3 * s, -0.12 * s, hf - 0.1 * s))
		box(model, head, "Ear", Vector3.new(0.08, 0.4, 0.3) * s, SILVER, CFrame.new(side * 0.41 * s, 0.05 * s, 0.02 * s))
	end
	box(model, head, "Chin", Vector3.new(0.4, 0.18, 0.2) * s, YELLOW, CFrame.new(0, -0.55 * s, hf + 0.02 * s))
	box(model, head, "MouthLine", Vector3.new(0.3, 0.03, 0.04) * s, LINE, CFrame.new(0, -0.3 * s, hf - 0.1 * s))
	box(model, head, "Crest", Vector3.new(0.22, 0.4, 0.7) * s, SILVER, CFrame.new(0, 0.78 * s, 0.12 * s) * CFrame.Angles(math.rad(-15), 0, 0))
	box(model, head, "CrestTip", Vector3.new(0.12, 0.14, 0.3) * s, YELLOW, CFrame.new(0, 0.92 * s, 0.5 * s) * CFrame.Angles(math.rad(-30), 0, 0))

	-- Arms: white shoulder caps, lavender arms, white forearm guards, yellow cuffs, white gloves.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		-- Ribbed yellow rolls over the shoulders.
		for k = 0, 3 do
			box(model, torso, "ShoulderRoll", Vector3.new(0.86 - k * 0.06, 0.2, 1.0 - k * 0.04) * s, k % 2 == 0 and YELLOW or YELLOW_SHADE, CFrame.new(side * (1.15 + k * 0.12) * s, (0.98 - k * 0.14) * s, 0) * CFrame.Angles(0, 0, side * -(0.25 + k * 0.18)))
		end
		box(model, torso, "ShoulderRim", Vector3.new(0.6, 0.08, 0.9) * s, WHITE, CFrame.new(side * 1.55 * s, 0.45 * s, 0) * CFrame.Angles(0, 0, side * -0.9))
		local base = CFrame.new(side * 1.48 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.66, 2.2, 0.66) * s, SKIN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Bicep", Vector3.new(0.76, 0.75, 0.76) * s, SKIN_LIGHT, CFrame.new(0, 0.5 * s, -0.02 * s))
		box(model, arm, "ForearmGuard", Vector3.new(0.78, 0.7, 0.78) * s, WHITE, CFrame.new(0, -0.5 * s, 0))
		box(model, arm, "GuardLine", Vector3.new(0.8, 0.06, 0.8) * s, SILVER, CFrame.new(0, -0.3 * s, 0), Enum.Material.Metal)
		box(model, arm, "Cuff", Vector3.new(0.84, 0.24, 0.84) * s, YELLOW, CFrame.new(0, -0.92 * s, 0))
		disc(model, arm, "CuffStud", 0.3 * s, 0.08 * s, GOLD, CFrame.new(side * 0.43 * s, -0.92 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
		local hand = box(model, arm, "Hand", Vector3.new(0.62, 0.56, 0.58) * s, WHITE, CFrame.new(0, -1.3 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.12, 0.36, 0.12) * s, SILVER, CFrame.new(f * 0.14 * s, -0.38 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Legs: lavender thighs, white-silver knee guards, tall yellow boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.48 * s, -2.15 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local leg, weld = box(model, torso, "Leg" .. i, Vector3.new(0.72, 2.4, 0.72) * s, SKIN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.84, 0.95, 0.84) * s, SKIN_LIGHT, CFrame.new(0, 0.65 * s, 0))
		box(model, leg, "KneeGuard", Vector3.new(0.6, 0.42, 0.14) * s, WHITE, CFrame.new(0, 0.05 * s, -0.42 * s))
		disc(model, leg, "KneeStud", 0.18 * s, 0.06 * s, SILVER, CFrame.new(0, 0.05 * s, -0.5 * s), Enum.Material.Metal)
		box(model, leg, "Boot", Vector3.new(0.8, 1.05, 0.8) * s, YELLOW, CFrame.new(0, -0.62 * s, 0))
		box(model, leg, "BootBand", Vector3.new(0.84, 0.14, 0.84) * s, WHITE, CFrame.new(0, -0.1 * s, 0))
		box(model, leg, "ShinTab", Vector3.new(0.34, 0.3, 0.08) * s, YELLOW_SHADE, CFrame.new(0, -0.45 * s, -0.43 * s))
		box(model, leg, "ShinTabHole", Vector3.new(0.14, 0.12, 0.09) * s, LINE, CFrame.new(0.02 * s, -0.45 * s, -0.44 * s))
		box(model, leg, "Foot", Vector3.new(0.68, 0.32, 1.05) * s, GREEN, CFrame.new(0, -1.3 * s, -0.17 * s))
		for k = 0, 2 do
			box(model, leg, "FootRib", Vector3.new(0.7, 0.05, 0.3) * s, YELLOW_SHADE, CFrame.new(0, -1.14 * s, (-0.5 + k * 0.18) * s))
		end
	end
	return model, rig
end

return OverHeavenStand
```
