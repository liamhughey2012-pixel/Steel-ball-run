---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# CMoonStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `CMoonStand` (capitals matter) |

**What it does:** C-MOON (Enrico Pucci, after the Green Baby), blocky, matched to the art: a tall, lean, muscular PALE body (white-grey), deep-cut abs; dark STRIPED BANDS across the upper chest written with DNA letters a GREEN MANTLE over the shoulders: a collar plate and two straps down the chest in a V, studded with green ARROW-SHAPED SPIKES pointing outward green GAUNTLETS over the forearms with ragged cuffs; pale hands a ragged green belt over YELLOW SHORTS with a gold buckle a long GREEN helmet-head with a horn curling up from the top, red eyes ringed with yellow markings, a yellow sigil on the brow and a wide toothy grin Registered with TuskStandModels by CMoonVFX, so TuskStand floats it behind him (or wherever he's steering it) with a green aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CMoonStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.CMoonStand  (StarterPlayerScripts.SpinClient.TuskActVFX.CMoonStand)

	C-MOON (Enrico Pucci, after the Green Baby), blocky, matched to the art:
	  * a tall, lean, muscular PALE body (white-grey), deep-cut abs; dark
	    STRIPED BANDS across the upper chest written with DNA letters
	  * a GREEN MANTLE over the shoulders: a collar plate and two straps
	    down the chest in a V, studded with green ARROW-SHAPED SPIKES
	    pointing outward
	  * green GAUNTLETS over the forearms with ragged cuffs; pale hands
	  * a ragged green belt over YELLOW SHORTS with a gold buckle
	  * a long GREEN helmet-head with a horn curling up from the top, red
	    eyes ringed with yellow markings, a yellow sigil on the brow and a
	    wide toothy grin
	Registered with TuskStandModels by CMoonVFX, so TuskStand floats it
	behind him (or wherever he's steering it) with a green aura.
]]

local CMoonStand = {}

local PALE = Color3.fromRGB(222, 224, 234)
local PALE_SHADE = Color3.fromRGB(170, 172, 190)
local STRIPE = Color3.fromRGB(74, 76, 92)
local GREEN = Color3.fromRGB(120, 196, 86)
local GREEN_SHADE = Color3.fromRGB(78, 146, 56)
local GREEN_LIGHT = Color3.fromRGB(170, 226, 120)
local YELLOW = Color3.fromRGB(226, 216, 80)
local GOLD = Color3.fromRGB(210, 170, 70)
local EYE = Color3.fromRGB(240, 70, 90)
local TEETH = Color3.fromRGB(246, 246, 246)
local DARK = Color3.fromRGB(30, 34, 30)

CMoonStand.Aura = Color3.fromRGB(130, 220, 100)
CMoonStand.AuraLight = Color3.fromRGB(220, 255, 200)
CMoonStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

-- A green arrow-shaped spike pointing out along `cf`'s up (a stem and a head).
local function arrowSpike(model, parent, cf, size)
	box(model, parent, "ArrowStem", Vector3.new(0.1, 0.32, 0.1) * size, GREEN_SHADE, cf * CFrame.new(0, 0.16 * size, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, parent, "ArrowHead", Vector3.new(0.1, 0.26, 0.1) * size, GREEN, cf * CFrame.new(side * 0.08 * size, 0.36 * size, 0) * CFrame.Angles(0, 0, side * 0.75))
	end
end

-- The DNA letters across a striped band.
local function letters(part)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DNA"
		gui.Face = face
		gui.CanvasSize = Vector2.new(400, 40)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Text = "GACTGACT GACTGACT"
		t.TextColor3 = PALE
		t.Parent = gui
		gui.Parent = part
	end
end

function CMoonStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "CMoon"
	local rig = { Joints = {} }

	-- A lean, pale chest; the striped bands across it; abs.
	local tsize = Vector3.new(2.1, 1.95, 1.05) * s
	local torso = newPart(model, "Body", tsize, PALE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	for k = 0, 2 do
		local band = box(model, torso, "Stripe", Vector3.new(tsize.X / s + 0.04, 0.16, tsize.Z / s + 0.04) * s, STRIPE, CFrame.new(0, (0.55 - k * 0.27) * s, 0))
		letters(band)
	end
	for row = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			egg(model, torso, "Ab", Vector3.new(0.42, 0.26, 0.1) * s, PALE_SHADE, CFrame.new(side * 0.24 * s, (-0.35 - row * 0.3) * s, front - 0.02 * s))
		end
	end
	local waist = box(model, torso, "Waist", Vector3.new(1.45, 0.75, 0.88) * s, PALE, CFrame.new(0, -1.3 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, waist, "Ab", Vector3.new(0.36, 0.24, 0.1) * s, PALE_SHADE, CFrame.new(side * 0.2 * s, 0.12 * s, -0.44 * s))
	end
	-- The ragged green belt, yellow shorts, a gold buckle.
	box(model, torso, "Belt", Vector3.new(1.6, 0.26, 1.0) * s, GREEN, CFrame.new(0, -1.72 * s, 0))
	for k = -3, 3 do
		box(model, torso, "BeltFringe", Vector3.new(0.14, 0.18, 0.06) * s, GREEN_SHADE, CFrame.new(k * 0.22 * s, -1.88 * s, -0.52 * s) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * 0.25))
	end
	box(model, torso, "Buckle", Vector3.new(0.3, 0.24, 0.06) * s, GOLD, CFrame.new(0.25 * s, -1.72 * s, -0.53 * s), Enum.Material.Metal)
	box(model, torso, "BuckleHole", Vector3.new(0.16, 0.12, 0.065) * s, GREEN, CFrame.new(0.25 * s, -1.72 * s, -0.535 * s))
	box(model, torso, "Shorts", Vector3.new(1.55, 0.55, 0.95) * s, YELLOW, CFrame.new(0, -2.05 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.5, 0.5, 0.5) * s, PALE_SHADE, CFrame.new(0, 1.15 * s, 0))

	-- The green mantle: a collar plate round the shoulders, two straps down
	-- the chest in a V, arrow spikes all along it.
	box(model, torso, "MantleCollar", Vector3.new(2.5, 0.3, 1.25) * s, GREEN, CFrame.new(0, 0.95 * s, 0))
	box(model, torso, "MantleRim", Vector3.new(2.55, 0.08, 1.3) * s, GREEN_SHADE, CFrame.new(0, 0.8 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "MantleStrap", Vector3.new(0.32, 1.5, 0.08) * s, GREEN, CFrame.new(side * 0.45 * s, 0.25 * s, front - 0.06 * s) * CFrame.Angles(0, 0, side * -0.32))
		box(model, torso, "MantleStrapBack", Vector3.new(0.32, 1.5, 0.08) * s, GREEN, CFrame.new(side * 0.45 * s, 0.25 * s, -front + 0.06 * s) * CFrame.Angles(0, 0, side * -0.32))
		local pad = egg(model, torso, "ShoulderMantle", Vector3.new(1.0, 0.75, 1.15) * s, GREEN, CFrame.new(side * 1.25 * s, 0.75 * s, 0))
		egg(model, torso, "ShoulderShade", Vector3.new(0.9, 0.5, 1.0) * s, GREEN_LIGHT, CFrame.new(side * 1.28 * s, 0.9 * s, -0.05 * s))
		-- Arrow spikes pointing outward round the shoulder.
		for k = 0, 3 do
			local ang = side * (0.4 + k * 0.42)
			arrowSpike(model, pad, CFrame.new(side * 0.25 * s, 0.1 * s, (-0.3 + k * 0.2) * s) * CFrame.Angles(0, 0, -ang), s)
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		arrowSpike(model, torso, CFrame.new(side * 0.85 * s, 1.0 * s, -0.35 * s) * CFrame.Angles(-0.3, 0, side * -0.5), s * 0.9)
	end

	-- The head: a long green helmet with a horn curling up, red eyes ringed
	-- with yellow, a yellow sigil on the brow, a toothy grin.
	local hs = s * 1.15
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.6 * hs, 0)
	local hsize = Vector3.new(0.72, 1.15, 0.82) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, GREEN, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	box(model, head, "Horn", Vector3.new(0.14, 0.45, 0.16) * hs, GREEN_LIGHT, CFrame.new(0, 0.62 * hs, -0.05 * hs) * CFrame.Angles(-0.35, 0, 0))
	box(model, head, "HornTip", Vector3.new(0.1, 0.25, 0.1) * hs, GREEN, CFrame.new(0, 0.86 * hs, -0.18 * hs) * CFrame.Angles(-0.9, 0, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "SideFin", Vector3.new(0.06, 0.4, 0.3) * hs, GREEN_SHADE, CFrame.new(side * 0.3 * hs, 0.5 * hs, 0.1 * hs) * CFrame.Angles(0, 0, side * -0.3))
		local eyeCf = CFrame.new(side * 0.15 * hs, 0.08 * hs, hf + 0.02 * hs)
		egg(model, head, "EyeRing", Vector3.new(0.2, 0.14, 0.05) * hs, YELLOW, eyeCf)
		egg(model, head, "Eye", Vector3.new(0.13, 0.1, 0.06) * hs, EYE, eyeCf * CFrame.new(0, 0, -0.01 * hs), Enum.Material.Neon)
		for k = -1, 1 do
			box(model, head, "EyeMark", Vector3.new(0.12, 0.02, 0.03) * hs, YELLOW, eyeCf * CFrame.new(side * 0.13 * hs, k * 0.045 * hs, 0.01 * hs) * CFrame.Angles(0, 0, side * k * 0.4))
		end
	end
	-- The yellow sigil: a little cluster of rings on the brow.
	for _, p in ipairs({ { 0, 0.32 }, { 0.07, 0.4 }, { -0.06, 0.24 } }) do
		local ring = box(model, head, "Sigil", Vector3.new(0.03, 0.08, 0.08) * hs, YELLOW, CFrame.new(p[1] * hs, p[2] * hs, hf + 0.02 * hs) * CFrame.Angles(0, math.pi / 2, 0))
		ring.Shape = Enum.PartType.Cylinder
	end
	box(model, head, "SigilLine", Vector3.new(0.02, 0.3, 0.03) * hs, YELLOW, CFrame.new(0.02 * hs, 0.15 * hs, hf + 0.015 * hs) * CFrame.Angles(0, 0, 0.2))
	box(model, head, "Mouth", Vector3.new(0.34, 0.12, 0.04) * hs, DARK, CFrame.new(0, -0.3 * hs, hf + 0.04 * hs))
	box(model, head, "Teeth", Vector3.new(0.3, 0.08, 0.045) * hs, TEETH, CFrame.new(0, -0.3 * hs, hf + 0.035 * hs))
	for k = -3, 3 do
		box(model, head, "ToothGap", Vector3.new(0.008, 0.08, 0.05) * hs, DARK, CFrame.new(k * 0.042 * hs, -0.3 * hs, hf + 0.033 * hs))
	end

	-- Lean pale arms; green gauntlets with ragged cuffs; pale hands.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.35 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.62, 2.2, 0.62) * s
		local arm, weld = box(model, torso, a[1], asize, PALE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Gauntlet", Vector3.new(0.72, 1.1, 0.72) * s, GREEN, CFrame.new(0, -0.5 * s, 0))
		for k = 0, 3 do
			box(model, arm, "Cuff", Vector3.new(0.18, 0.22, 0.1) * s, GREEN_SHADE, CFrame.new(math.cos(k * 1.57) * 0.36 * s, 0.07 * s, math.sin(k * 1.57) * 0.36 * s) * CFrame.Angles(0, -k * 1.57, 0.3))
		end
		arrowSpike(model, arm, CFrame.new(side * 0.36 * s, -0.3 * s, 0) * CFrame.Angles(0, 0, side * -1.4), s * 0.8)
		local hand = box(model, arm, "Hand", Vector3.new(0.6, 0.55, 0.55) * s, PALE, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.12, 0.36, 0.12) * s, PALE, CFrame.new(f * 0.14 * s, -0.42 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Pale legs, green boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.45 * s, -2.25 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.7, 2.5, 0.7) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, PALE, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		egg(model, leg, "Knee", Vector3.new(0.5, 0.42, 0.22) * s, PALE_SHADE, CFrame.new(0, 0.05 * s, -0.36 * s))
		box(model, leg, "Boot", Vector3.new(0.78, 0.8, 0.86) * s, GREEN, CFrame.new(0, -1.0 * s, -0.04 * s))
		box(model, leg, "BootCuff", Vector3.new(0.82, 0.12, 0.9) * s, GREEN_SHADE, CFrame.new(0, -0.62 * s, -0.04 * s))
	end
	return model, rig
end

return CMoonStand
```
