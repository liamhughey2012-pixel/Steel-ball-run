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

**What it does:** STONE FREE (Jolyne Cujoh, Part 6), blocky, matched to the art: a slim, glossy CYAN body studded all over with small dark RIVETS, a seam line down the middle of the chest and stomach, a smooth chest big round slate-grey SHOULDER PADS with a pale diamond pattern grey STRIPED sections at the elbows, forearms and knees, and striped grey hands with GOLD RINGS on the fingers a riveted helmet with three tall RIDGES running back over the top, GREEN SUNGLASSES, a narrow pale face with a dark mouth line loose strands of string unravelling from the fingertips Registered with TuskStandModels by JolyneVFX, so TuskStand floats it behind her with a blue aura.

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

	STONE FREE (Jolyne Cujoh, Part 6), blocky, matched to the art:
	  * a slim, glossy CYAN body studded all over with small dark RIVETS,
	    a seam line down the middle of the chest and stomach, a smooth chest
	  * big round slate-grey SHOULDER PADS with a pale diamond pattern
	  * grey STRIPED sections at the elbows, forearms and knees, and striped
	    grey hands with GOLD RINGS on the fingers
	  * a riveted helmet with three tall RIDGES running back over the top,
	    GREEN SUNGLASSES, a narrow pale face with a dark mouth line
	  * loose strands of string unravelling from the fingertips
	Registered with TuskStandModels by JolyneVFX, so TuskStand floats it
	behind her with a blue aura.
]]

local StoneFreeStand = {}

local CYAN = Color3.fromRGB(112, 196, 228)
local CYAN_SHADE = Color3.fromRGB(70, 150, 200)
local CYAN_LIGHT = Color3.fromRGB(170, 226, 244)
local RIVET = Color3.fromRGB(36, 70, 118)
local SLATE = Color3.fromRGB(88, 92, 122)
local SLATE_LIGHT = Color3.fromRGB(176, 180, 204)
local STRIPE = Color3.fromRGB(150, 156, 176)
local STRIPE_DARK = Color3.fromRGB(70, 74, 96)
local GLASS = Color3.fromRGB(90, 220, 110)
local FRAME = Color3.fromRGB(40, 110, 60)
local GOLD = Color3.fromRGB(232, 190, 70)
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
	p.Reflectance = 0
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

-- Small dark rivets in a staggered grid over one face (`face` = the
-- face's centre, X/Y spanning it, -Z out).
local function rivets(model, parent, face, w, h, gap, d)
	local nx = math.max(1, math.floor(w / gap))
	local ny = math.max(1, math.floor(h / gap))
	for i = 0, nx - 1 do
		for j = 0, ny - 1 do
			local x = -w / 2 + (i + 0.5 + (j % 2) * 0.5) * (w / nx)
			if x < w / 2 then
				local y = -h / 2 + (j + 0.5) * (h / ny)
				ball(model, parent, "Rivet", d, RIVET, face * CFrame.new(x, y, 0))
			end
		end
	end
end

-- Rivets on the front and back of a limb, and one line down each side.
local function limbRivets(model, part, size, gap, d)
	rivets(model, part, CFrame.new(0, 0, -size.Z / 2), size.X * 0.7, size.Y * 0.85, gap, d)
	rivets(model, part, CFrame.new(0, 0, size.Z / 2), size.X * 0.7, size.Y * 0.85, gap, d)
	for _, side in ipairs({ -1, 1 }) do
		rivets(model, part, CFrame.new(side * size.X / 2, 0, 0), 0.01, size.Y * 0.85, gap, d)
	end
end

-- A grey striped sleeve round part of a limb (centred at y, `len` long).
local function striped(model, part, size, y, len, count)
	for k = 0, count - 1 do
		local yy = y - len / 2 + (k + 0.5) * len / count
		box(model, part, "Stripe", Vector3.new(size.X + 0.06, len / count, size.Z + 0.06), k % 2 == 0 and STRIPE or STRIPE_DARK, CFrame.new(0, yy, 0))
	end
end

function StoneFreeStand.build(scale)
	local s = (scale or 1) * 0.85
	local model = Instance.new("Model")
	model.Name = "StoneFree"
	local rig = { Joints = {} }

	-- A slim, smooth cyan chest.
	local tsize = Vector3.new(1.85, 1.75, 0.95) * s
	local torso = newPart(model, "Body", tsize, CYAN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- The chest, a little rounded, and the seam down the middle.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Chest", Vector3.new(0.72, 0.5, 0.12) * s, CYAN, CFrame.new(side * 0.4 * s, 0.32 * s, front - 0.01 * s))
	end
	box(model, torso, "Seam", Vector3.new(0.05, 3.4, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.9 * s, front - 0.02 * s))
	box(model, torso, "ChestLine", Vector3.new(1.5, 0.04, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.05 * s, front - 0.02 * s))
	rivets(model, torso, CFrame.new(0, -0.45 * s, front - 0.01 * s), 1.5 * s, 0.5 * s, 0.3 * s, 0.1 * s)
	rivets(model, torso, CFrame.new(0, 0, -front + 0.01 * s), 1.6 * s, 1.5 * s, 0.32 * s, 0.1 * s)
	-- A narrow waist and hips, riveted, with the seam running on down.
	local waist = box(model, torso, "Waist", Vector3.new(1.3, 0.75, 0.8) * s, CYAN, CFrame.new(0, -1.25 * s, 0))
	rivets(model, waist, CFrame.new(0, 0, -0.4 * s), 1.0 * s, 0.6 * s, 0.3 * s, 0.1 * s)
	for _, side in ipairs({ -1, 1 }) do
		box(model, waist, "AbLine", Vector3.new(0.04, 0.7, 0.04) * s, CYAN_SHADE, CFrame.new(side * 0.4 * s, 0, -0.41 * s) * CFrame.Angles(0, 0, side * 0.15))
	end
	box(model, torso, "Hips", Vector3.new(1.5, 0.55, 0.88) * s, CYAN, CFrame.new(0, -1.85 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.45, 0.4, 0.45) * s, CYAN_SHADE, CFrame.new(0, 1.05 * s, 0))
	box(model, torso, "Collar", Vector3.new(0.7, 0.12, 0.6) * s, CYAN_LIGHT, CFrame.new(0, 0.9 * s, 0))

	-- Big round slate shoulder pads with a pale diamond pattern.
	for _, side in ipairs({ -1, 1 }) do
		local cf = CFrame.new(side * 1.15 * s, 0.62 * s, 0)
		local pad = egg(model, torso, "ShoulderPad", Vector3.new(0.95, 0.95, 0.95) * s, SLATE, cf)
		for k = -1, 1 do
			for _, ang in ipairs({ math.pi / 4, -math.pi / 4 }) do
				box(model, pad, "PadPattern", Vector3.new(0.5, 0.05, 0.03) * s, SLATE_LIGHT, CFrame.new(0, k * 0.22 * s, -0.47 * s) * CFrame.Angles(0, 0, ang))
				box(model, pad, "PadPattern", Vector3.new(0.03, 0.05, 0.5) * s, SLATE_LIGHT, CFrame.new(side * 0.47 * s, k * 0.22 * s, 0) * CFrame.Angles(ang, 0, 0))
			end
		end
	end

	-- The head: a riveted helmet with three ridges back over the top,
	-- green sunglasses, a narrow pale face.
	local hs = s * 1.1
	local headBase = CFrame.new(0, 1.2 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.78, 1.05, 0.9) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, CYAN, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	for k = -1, 1 do
		box(model, head, "Ridge", Vector3.new(0.09, 0.3, 0.75) * hs, k == 0 and CYAN_LIGHT or CYAN_SHADE, CFrame.new(k * 0.18 * hs, 0.44 * hs, 0) * CFrame.Angles(0, 0, k * 0.12))
		box(model, head, "RidgeTip", Vector3.new(0.09, 0.3, 0.1) * hs, CYAN_LIGHT, CFrame.new(k * 0.19 * hs, 0.56 * hs, hf + 0.16 * hs) * CFrame.Angles(0.25, 0, k * 0.12))
	end
	for _, side in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			ball(model, head, "Rivet", 0.06 * hs, RIVET, CFrame.new(side * 0.37 * hs, 0.15 * hs - k * 0.17 * hs, -0.05 * hs))
		end
	end
	egg(model, head, "Face", Vector3.new(0.46, 0.55, 0.12) * hs, CYAN_LIGHT, CFrame.new(0, -0.15 * hs, hf + 0.06 * hs))
	box(model, head, "Nose", Vector3.new(0.04, 0.16, 0.05) * hs, CYAN_SHADE, CFrame.new(0, -0.1 * hs, hf - 0.01 * hs))
	box(model, head, "Mouth", Vector3.new(0.14, 0.03, 0.03) * hs, RIVET, CFrame.new(0, -0.3 * hs, hf + 0.01 * hs))
	-- The green sunglasses.
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Lens", Vector3.new(0.27, 0.15, 0.05) * hs, GLASS, CFrame.new(side * 0.17 * hs, 0.08 * hs, hf - 0.03 * hs), Enum.Material.Glass)
		box(model, head, "LensShine", Vector3.new(0.08, 0.03, 0.055) * hs, Color3.fromRGB(220, 255, 220), CFrame.new(side * 0.17 * hs - 0.06 * hs, 0.12 * hs, hf - 0.035 * hs) * CFrame.Angles(0, 0, 0.4), Enum.Material.Neon)
		box(model, head, "Temple", Vector3.new(0.03, 0.04, 0.5) * hs, FRAME, CFrame.new(side * 0.38 * hs, 0.1 * hs, hf + 0.22 * hs))
	end
	box(model, head, "FrameTop", Vector3.new(0.72, 0.035, 0.05) * hs, FRAME, CFrame.new(0, 0.16 * hs, hf - 0.035 * hs))
	box(model, head, "Bridge", Vector3.new(0.08, 0.04, 0.05) * hs, FRAME, CFrame.new(0, 0.1 * hs, hf - 0.035 * hs))

	-- Slim cyan arms: striped grey elbows and forearms, striped hands with
	-- gold rings, strands off the fingertips.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.2 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local asize = Vector3.new(0.5, 2.0, 0.5) * s
		local arm, weld = box(model, torso, a[1], asize, CYAN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		rivets(model, arm, CFrame.new(0, 0.45 * s, -asize.Z / 2), 0.01, 0.8 * s, 0.26 * s, 0.09 * s)
		rivets(model, arm, CFrame.new(side * asize.X / 2, 0.45 * s, 0), 0.01, 0.8 * s, 0.26 * s, 0.09 * s)
		-- (the striped ribbing at the elbow and down the forearm)
		striped(model, arm, asize, -0.05 * s, 0.35 * s, 5)
		striped(model, arm, asize, -0.65 * s, 0.5 * s, 6)
		local hand = box(model, arm, "Hand", Vector3.new(0.5, 0.45, 0.46) * s, STRIPE, CFrame.new(0, -1.22 * s, 0))
		for k = 0, 2 do
			box(model, hand, "HandStripe", Vector3.new(0.52, 0.04, 0.48) * s, STRIPE_DARK, CFrame.new(0, 0.15 * s - k * 0.14 * s, 0))
		end
		for f = -1.5, 1.5 do
			local finger = box(model, hand, "Finger", Vector3.new(0.1, 0.36, 0.1) * s, STRIPE, CFrame.new(f * 0.12 * s, -0.38 * s, -0.05 * s))
			ball(model, finger, "Ring", 0.12 * s, GOLD, CFrame.new(0, 0.05 * s, 0), Enum.Material.Metal)
			box(model, finger, "Strand", Vector3.new(0.025, 0.45, 0.025) * s, STRING, CFrame.new(0, -0.38 * s, -0.04 * s) * CFrame.Angles(0.35, 0, f * 0.12), Enum.Material.Neon)
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Long riveted legs, striped knees, cyan boots.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -2.05 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local lsize = Vector3.new(0.62, 2.4, 0.62) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, CYAN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		limbRivets(model, leg, lsize, 0.3 * s, 0.095 * s)
		striped(model, leg, lsize, 0.05 * s, 0.4 * s, 5)
		box(model, leg, "ShinLine", Vector3.new(0.04, 0.9, 0.04) * s, CYAN_SHADE, CFrame.new(0, -0.6 * s, -lsize.Z / 2 - 0.02 * s))
		box(model, leg, "Boot", Vector3.new(0.68, 0.5, 0.82) * s, CYAN_SHADE, CFrame.new(0, -1.1 * s, -0.08 * s))
		box(model, leg, "BootTop", Vector3.new(0.7, 0.08, 0.84) * s, CYAN_LIGHT, CFrame.new(0, -0.86 * s, -0.08 * s))
	end
	return model, rig
end

return StoneFreeStand
```
