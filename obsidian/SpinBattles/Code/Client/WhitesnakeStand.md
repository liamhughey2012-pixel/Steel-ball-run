---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# WhitesnakeStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `WhitesnakeStand` (capitals matter) |

**What it does:** WHITESNAKE (Enrico Pucci, Part 6), blocky, matched to the art: a big, muscular GREY-LAVENDER body written all over with the letters of DNA (A, T, G, C) in darker lines a black open VEST down the chest and back studded with gold, a black COLLAR with gold spikes, a black belt with gold studs a black helmet crowned with tall black SPIKES, a black MASK band over its eyes (pale slits), a grey lower face, dark lips black wristbands; GOLD CLAWS on its fingertips; a shining DISC in one hand; black boots with gold studs Registered with TuskStandModels by PucciVFX, so TuskStand floats it behind him with a pale aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **WhitesnakeStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.WhitesnakeStand  (StarterPlayerScripts.SpinClient.TuskActVFX.WhitesnakeStand)

	WHITESNAKE (Enrico Pucci, Part 6), blocky, matched to the art:
	  * a big, muscular GREY-LAVENDER body written all over with the
	    letters of DNA (A, T, G, C) in darker lines
	  * a black open VEST down the chest and back studded with gold, a
	    black COLLAR with gold spikes, a black belt with gold studs
	  * a black helmet crowned with tall black SPIKES, a black MASK band
	    over its eyes (pale slits), a grey lower face, dark lips
	  * black wristbands; GOLD CLAWS on its fingertips; a shining DISC in
	    one hand; black boots with gold studs
	Registered with TuskStandModels by PucciVFX, so TuskStand floats it
	behind him with a pale aura.
]]

local WhitesnakeStand = {}

local SKIN = Color3.fromRGB(178, 174, 202)
local SKIN_SHADE = Color3.fromRGB(132, 128, 160)
local LETTER = Color3.fromRGB(110, 106, 140)
local BLACK = Color3.fromRGB(26, 22, 36)
local BLACK_LIGHT = Color3.fromRGB(52, 46, 66)
local GOLD = Color3.fromRGB(222, 176, 70)
local FACE = Color3.fromRGB(206, 204, 222)
local EYE = Color3.fromRGB(240, 240, 250)
local DISC = Color3.fromRGB(210, 220, 235)

WhitesnakeStand.Aura = Color3.fromRGB(200, 196, 230)
WhitesnakeStand.AuraLight = Color3.fromRGB(240, 236, 255)
WhitesnakeStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- The DNA letters written over a part's faces.
local LETTERS = "A T G C T A G C A T C G\nG C A T G A T C C G T A\nT A C G A T G C T A G C\nC G T A C T A G G C A T"
local function dna(part, faces)
	for _, face in ipairs(faces) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DNA"
		gui.Face = face
		gui.CanvasSize = Vector2.new(200, 200)
		gui.LightInfluence = 1
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Text = LETTERS
		t.TextColor3 = LETTER
		t.TextTransparency = 0.25
		t.Rotation = 0
		t.Parent = gui
		gui.Parent = part
	end
end

local ALL = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }

local function studs(model, parent, cf, count, gap, d)
	for k = 0, count - 1 do
		ball(model, parent, "Stud", d, GOLD, cf * CFrame.new(0, -k * gap, 0), Enum.Material.Metal)
	end
end

function WhitesnakeStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "Whitesnake"
	local rig = { Joints = {} }

	-- A broad, muscular chest written with DNA letters.
	local tsize = Vector3.new(2.3, 1.95, 1.15) * s
	local torso = newPart(model, "Body", tsize, SKIN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	dna(torso, ALL)
	local front = -tsize.Z / 2
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "PecLine", Vector3.new(0.75, 0.05, 0.04) * s, SKIN_SHADE, CFrame.new(side * 0.42 * s, 0.05 * s, front - 0.02 * s) * CFrame.Angles(0, 0, side * 0.12))
		-- The black open vest: a panel down each side of the chest and back,
		-- gold studs down its edge.
		box(model, torso, "Vest", Vector3.new(0.7, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.82 * s, 0, front - 0.04 * s))
		box(model, torso, "VestBack", Vector3.new(0.95, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.68 * s, 0, -front + 0.04 * s))
		box(model, torso, "VestSide", Vector3.new(0.06, 1.97, tsize.Z / s + 0.08) * s, BLACK, CFrame.new(side * (tsize.X / 2 + 0.03 * s), 0, 0))
		studs(model, torso, CFrame.new(side * 0.5 * s, 0.75 * s, front - 0.09 * s), 5, 0.36 * s, 0.1 * s)
	end
	box(model, torso, "AbLine", Vector3.new(0.05, 0.9, 0.04) * s, SKIN_SHADE, CFrame.new(0, -0.45 * s, front - 0.02 * s))
	-- The waist, a black studded belt, black trunks.
	local waist = box(model, torso, "Waist", Vector3.new(1.65, 0.7, 0.95) * s, SKIN, CFrame.new(0, -1.3 * s, 0))
	dna(waist, { Enum.NormalId.Front, Enum.NormalId.Back })
	box(model, torso, "Belt", Vector3.new(1.75, 0.22, 1.02) * s, BLACK, CFrame.new(0, -1.62 * s, 0))
	for k = -3, 3 do
		ball(model, torso, "Stud", 0.09 * s, GOLD, CFrame.new(k * 0.24 * s, -1.62 * s, -0.53 * s), Enum.Material.Metal)
	end
	box(model, torso, "Trunks", Vector3.new(1.7, 0.5, 1.0) * s, BLACK_LIGHT, CFrame.new(0, -1.95 * s, 0))
	-- The black collar with gold spikes.
	box(model, torso, "Neck", Vector3.new(0.6, 0.4, 0.6) * s, SKIN_SHADE, CFrame.new(0, 1.12 * s, 0))
	box(model, torso, "Collar", Vector3.new(1.0, 0.24, 0.85) * s, BLACK, CFrame.new(0, 1.0 * s, 0))
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		box(model, torso, "CollarSpike", Vector3.new(0.08, 0.22, 0.08) * s, GOLD, CFrame.new(math.cos(a) * 0.48 * s, 1.0 * s, math.sin(a) * 0.4 * s) * CFrame.Angles(math.sin(a) * 1.2, 0, -math.cos(a) * 1.2), Enum.Material.Metal)
	end
	-- Rounded shoulders.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.95, 0.85, 0.95) * s, SKIN, CFrame.new(side * 1.3 * s, 0.68 * s, 0))
	end

	-- The head: a black helmet crowned with tall spikes, a black mask
	-- band over pale slit eyes, a grey lower face.
	local hs = s * 1.2
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.8, 1.0, 0.88) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, FACE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Helmet", Vector3.new(0.84, 0.6, 0.92) * hs, BLACK, CFrame.new(0, 0.24 * hs, 0.01 * hs))
	box(model, head, "Mask", Vector3.new(0.78, 0.2, 0.1) * hs, BLACK, CFrame.new(0, 0.06 * hs, hf + 0.05 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.05, 0.05) * hs, EYE, CFrame.new(side * 0.15 * hs, 0.06 * hs, hf - 0.01 * hs) * CFrame.Angles(0, 0, side * -0.15), Enum.Material.Neon)
	end
	box(model, head, "Lips", Vector3.new(0.18, 0.05, 0.04) * hs, BLACK_LIGHT, CFrame.new(0, -0.27 * hs, hf + 0.02 * hs))
	box(model, head, "NoseLine", Vector3.new(0.03, 0.14, 0.04) * hs, SKIN_SHADE, CFrame.new(0, -0.08 * hs, hf + 0.01 * hs))
	-- The crown of spikes, tallest in the middle.
	for k = -2, 2 do
		local tall = 0.75 - math.abs(k) * 0.12
		box(model, head, "CrownSpike", Vector3.new(0.12, tall, 0.12) * hs, BLACK, CFrame.new(k * 0.16 * hs, (0.5 + tall / 2) * hs, -0.1 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
		box(model, head, "CrownTip", Vector3.new(0.07, 0.12, 0.07) * hs, BLACK_LIGHT, CFrame.new(k * 0.16 * hs - k * 0.012 * hs * tall * 8, (0.5 + tall + 0.04) * hs, -0.14 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
	end

	-- Big DNA-lettered arms: black wristbands, gold claws, a disc in the left hand.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.5 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.75, 2.2, 0.75) * s
		local arm, weld = box(model, torso, a[1], asize, SKIN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		dna(arm, ALL)
		box(model, arm, "Wristband", Vector3.new(0.82, 0.45, 0.82) * s, BLACK, CFrame.new(0, -0.85 * s, 0))
		local hand = box(model, arm, "Hand", Vector3.new(0.68, 0.58, 0.6) * s, SKIN, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			local finger = box(model, hand, "Finger", Vector3.new(0.13, 0.32, 0.13) * s, SKIN, CFrame.new(f * 0.16 * s, -0.42 * s, -0.08 * s))
			box(model, finger, "Claw", Vector3.new(0.09, 0.14, 0.09) * s, GOLD, CFrame.new(0, -0.2 * s, -0.02 * s) * CFrame.Angles(0, math.pi / 4, 0), Enum.Material.Metal)
		end
		if a[1] == "ArmL" then
			local disc = box(model, hand, "Disc", Vector3.new(0.05, 0.75, 0.75) * s, DISC, CFrame.new(0.05 * s, -0.4 * s, -0.25 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Glass)
			disc.Shape = Enum.PartType.Cylinder
			disc.Reflectance = 0.4
		else
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- DNA-lettered legs, black boots strapped with gold studs.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.5 * s, -2.2 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.8, 2.5, 0.8) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, SKIN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		dna(leg, ALL)
		egg(model, leg, "Knee", Vector3.new(0.6, 0.5, 0.25) * s, SKIN_SHADE, CFrame.new(0, 0.05 * s, -0.42 * s))
		box(model, leg, "Boot", Vector3.new(0.86, 0.8, 0.92) * s, BLACK, CFrame.new(0, -1.0 * s, -0.04 * s))
		box(model, leg, "BootStrap", Vector3.new(0.88, 0.1, 0.94) * s, BLACK_LIGHT, CFrame.new(0, -0.8 * s, -0.04 * s))
		ball(model, leg, "Stud", 0.1 * s, GOLD, CFrame.new(side * 0.44 * s, -0.8 * s, -0.04 * s), Enum.Material.Metal)
		box(model, leg, "Toe", Vector3.new(0.74, 0.3, 0.4) * s, BLACK, CFrame.new(0, -1.25 * s, -0.55 * s))
	end
	return model, rig
end

return WhitesnakeStand
```
