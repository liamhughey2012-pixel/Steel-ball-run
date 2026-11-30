---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# BornThisWayStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `BornThisWayStand` (capitals matter) |

**What it does:** The wind rider for Ojiro's moveset, blocky and an ORIGINAL design (a "gale courier", not a copy of any official artwork): a lean rider fused to a MOTORCYCLE, black and white with red racing stripes. a round racing-helmet head with one wide glowing GOGGLE band and a long red SCARF streaming back in the wind a striped racer body leaning forward over the handlebars, arms gripping them the bike under it: two big wheels (white rims, black tyres), a fuel tank, an exhaust and fins of wind streaming off the back Registered with TuskStandModels by BornThisWayVFX, so TuskStand floats it with a pale wind aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BornThisWayStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.BornThisWayStand  (StarterPlayerScripts.SpinClient.TuskActVFX.BornThisWayStand)

	The wind rider for Ojiro's moveset, blocky and an ORIGINAL design
	(a "gale courier", not a copy of any official artwork): a lean rider
	fused to a MOTORCYCLE, black and white with red racing stripes.
	  * a round racing-helmet head with one wide glowing GOGGLE band and
	    a long red SCARF streaming back in the wind
	  * a striped racer body leaning forward over the handlebars, arms
	    gripping them
	  * the bike under it: two big wheels (white rims, black tyres), a
	    fuel tank, an exhaust and fins of wind streaming off the back
	Registered with TuskStandModels by BornThisWayVFX, so TuskStand floats
	it with a pale wind aura.
]]

local BornThisWayStand = {}

local BLACK = Color3.fromRGB(30, 30, 36)
local BLACK_LIGHT = Color3.fromRGB(64, 64, 74)
local WHITE = Color3.fromRGB(236, 236, 242)
local RED = Color3.fromRGB(214, 52, 52)
local CHROME = Color3.fromRGB(190, 196, 208)
local WIND = Color3.fromRGB(210, 236, 255)

BornThisWayStand.Aura = Color3.fromRGB(220, 236, 255)
BornThisWayStand.AuraLight = Color3.fromRGB(255, 255, 255)
BornThisWayStand.Offset = CFrame.new(2.4, 0.9, 2.8)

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

function BornThisWayStand.build(scale)
	local s = (scale or 1) * 0.84
	local model = Instance.new("Model")
	model.Name = "BornThisWay"
	local rig = { Joints = {} }

	-- The rider's body, leaning forward over the bars.
	local torso = newPart(model, "Body", Vector3.new(1.7, 1.7, 0.95) * s, BLACK)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local lean = CFrame.Angles(math.rad(-22), 0, 0)
	box(model, torso, "Stripe", Vector3.new(0.3, 1.72, 0.97) * s, WHITE, lean * CFrame.new(0, 0, 0))
	box(model, torso, "StripeRed", Vector3.new(0.12, 1.74, 0.99) * s, RED, CFrame.new(0, 0, 0))
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.7, 0.5, 0.7) * s, BLACK_LIGHT, CFrame.new(side * 0.98 * s, 0.7 * s, 0))
		box(model, torso, "Number", Vector3.new(0.05, 0.5, 0.4) * s, WHITE, CFrame.new(side * 0.86 * s, 0, 0))
	end
	box(model, torso, "Waist", Vector3.new(1.2, 0.7, 0.8) * s, BLACK_LIGHT, CFrame.new(0, -1.1 * s, 0.1 * s))

	-- A round racing helmet with one wide goggle band and a streaming scarf.
	local hs = s * 1.2
	local headBase = CFrame.new(0, 1.05 * s, -0.25 * s)
	local headOffset = CFrame.new(0, 0.5 * hs, 0)
	local head, headWeld = egg(model, torso, "Head", Vector3.new(0.9, 0.9, 0.95) * hs, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.44 * hs
	egg(model, head, "HelmetStripe", Vector3.new(0.16, 0.5, 0.9) * hs, RED, CFrame.new(0, 0.24 * hs, 0.02 * hs))
	box(model, head, "Goggle", Vector3.new(0.6, 0.18, 0.08) * hs, WIND, CFrame.new(0, 0.06 * hs, hf - 0.02 * hs), Enum.Material.Neon)
	box(model, head, "GoggleFrame", Vector3.new(0.68, 0.26, 0.06) * hs, BLACK, CFrame.new(0, 0.06 * hs, hf + 0.02 * hs))
	box(model, head, "Chin", Vector3.new(0.5, 0.2, 0.1) * hs, BLACK_LIGHT, CFrame.new(0, -0.3 * hs, hf + 0.06 * hs))
	box(model, torso, "Scarf", Vector3.new(1.0, 0.3, 0.9) * s, RED, CFrame.new(0, 1.05 * s, -0.1 * s))
	for k = 0, 2 do
		local tail = box(model, torso, "ScarfTail", Vector3.new(0.36 - k * 0.06, 0.08, 0.9) * s, RED, CFrame.new(0.15 * s, (1.1 + k * 0.12) * s, (0.8 + k * 0.85) * s) * CFrame.Angles(math.rad(-8 - k * 6), 0.1 * k, 0))
		tail.Transparency = k * 0.15
	end

	-- Arms reaching forward to the handlebars.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.0 * s, 0.4 * s, 0) * CFrame.Angles(math.rad(58), 0, 0)
		local offset = CFrame.new(0, -0.95 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.45, 1.9, 0.45) * s, BLACK, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Sleeve", Vector3.new(0.5, 0.5, 0.5) * s, RED, CFrame.new(0, -0.2 * s, 0))
		local hand = box(model, arm, "Glove", Vector3.new(0.46, 0.4, 0.42) * s, WHITE, CFrame.new(0, -1.05 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.2 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end
	-- Legs folded onto the bike.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Thigh", Vector3.new(0.5, 0.5, 1.3) * s, BLACK, CFrame.new(side * 0.45 * s, -1.45 * s, -0.4 * s))
		box(model, torso, "Shin", Vector3.new(0.48, 1.1, 0.48) * s, BLACK_LIGHT, CFrame.new(side * 0.55 * s, -2.0 * s, -0.95 * s) * CFrame.Angles(math.rad(-20), 0, 0))
		box(model, torso, "Boot", Vector3.new(0.5, 0.3, 0.7) * s, WHITE, CFrame.new(side * 0.55 * s, -2.55 * s, -1.15 * s))
	end

	-- The motorcycle under it.
	local bikeY = -2.2 * s
	box(model, torso, "Frame", Vector3.new(0.5, 0.4, 3.4) * s, BLACK_LIGHT, CFrame.new(0, bikeY, -0.3 * s))
	egg(model, torso, "Tank", Vector3.new(0.9, 0.6, 1.2) * s, RED, CFrame.new(0, bikeY + 0.45 * s, -0.8 * s))
	box(model, torso, "TankStripe", Vector3.new(0.2, 0.62, 1.22) * s, WHITE, CFrame.new(0, bikeY + 0.45 * s, -0.8 * s))
	box(model, torso, "Seat", Vector3.new(0.8, 0.22, 1.2) * s, BLACK, CFrame.new(0, bikeY + 0.4 * s, 0.4 * s))
	box(model, torso, "Fork", Vector3.new(0.12, 1.6, 0.12) * s, CHROME, CFrame.new(0, bikeY - 0.2 * s, -1.85 * s) * CFrame.Angles(math.rad(-20), 0, 0), Enum.Material.Metal)
	box(model, torso, "Bars", Vector3.new(1.6, 0.12, 0.12) * s, CHROME, CFrame.new(0, bikeY + 0.8 * s, -1.6 * s), Enum.Material.Metal)
	egg(model, torso, "Headlight", Vector3.new(0.4, 0.4, 0.2) * s, WIND, CFrame.new(0, bikeY + 0.55 * s, -1.95 * s), Enum.Material.Neon)
	for _, z in ipairs({ -2.1, 1.3 }) do
		cyl(model, torso, "Tyre", 0.36 * s, 1.5 * s, BLACK, CFrame.new(0, bikeY - 0.55 * s, z * s), Enum.Material.Rubber)
		cyl(model, torso, "Rim", 0.38 * s, 0.9 * s, WHITE, CFrame.new(0, bikeY - 0.55 * s, z * s), Enum.Material.Metal)
		cyl(model, torso, "Hub", 0.4 * s, 0.3 * s, RED, CFrame.new(0, bikeY - 0.55 * s, z * s), Enum.Material.Metal)
	end
	cyl(model, torso, "Exhaust", 1.4 * s, 0.22 * s, CHROME, CFrame.new(0.4 * s, bikeY - 0.15 * s, 1.0 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	-- Fins of wind streaming off the back.
	for k = 0, 2 do
		local fin = box(model, torso, "WindFin", Vector3.new(0.06, 0.5 - k * 0.1, 1.2 - k * 0.25) * s, WIND, CFrame.new((k - 1) * 0.4 * s, bikeY + 0.6 * s + k * 0.2 * s, 2.0 * s + k * 0.3 * s) * CFrame.Angles(math.rad(-15), 0, 0), Enum.Material.Neon)
		fin.Transparency = 0.35
	end
	return model, rig
end

return BornThisWayStand
```
