---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# WeatherReportStand

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `WeatherReportStand` (capitals matter) |

**What it does:** WEATHER REPORT (the Stand), blocky: a tall, smooth PALE body (white with a lavender tint) with slate blue lines down it like weather fronts soft CLOUD PUFFS piled on its shoulders and round its waist a domed helmet with a crest of cloud on top, a dark faceplate with a glowing pale-blue VISOR slit for eyes a RAINDROP emblem on its chest; small cloud puffs at its wrists and ankles Registered with TuskStandModels by WeatherReportVFX, so TuskStand floats it behind him with a pale aura.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **WeatherReportStand**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.WeatherReportStand  (StarterPlayerScripts.SpinClient.TuskActVFX.WeatherReportStand)

	WEATHER REPORT (the Stand), blocky:
	  * a tall, smooth PALE body (white with a lavender tint) with slate
	    blue lines down it like weather fronts
	  * soft CLOUD PUFFS piled on its shoulders and round its waist
	  * a domed helmet with a crest of cloud on top, a dark faceplate with
	    a glowing pale-blue VISOR slit for eyes
	  * a RAINDROP emblem on its chest; small cloud puffs at its wrists and
	    ankles
	Registered with TuskStandModels by WeatherReportVFX, so TuskStand
	floats it behind him with a pale aura.
]]

local WeatherReportStand = {}

local WHITE = Color3.fromRGB(236, 238, 248)
local LAVENDER = Color3.fromRGB(204, 206, 236)
local SLATE = Color3.fromRGB(80, 96, 150)
local DARK = Color3.fromRGB(40, 46, 76)
local VISOR = Color3.fromRGB(160, 220, 255)
local DROP = Color3.fromRGB(120, 180, 240)
local CLOUD = Color3.fromRGB(250, 250, 255)
local CLOUD_SHADE = Color3.fromRGB(214, 218, 236)

WeatherReportStand.Aura = Color3.fromRGB(190, 210, 245)
WeatherReportStand.AuraLight = Color3.fromRGB(235, 245, 255)
WeatherReportStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

-- A little heap of cloud puffs round `cf`.
local function puffs(model, parent, cf, size, count)
	for k = 1, count do
		local a = k / count * math.pi * 2
		local r = size * 0.35
		ball(model, parent, "CloudPuff", size * (0.55 + (k % 3) * 0.12), k % 2 == 0 and CLOUD_SHADE or CLOUD, cf * CFrame.new(math.cos(a) * r, (k % 2) * size * 0.15, math.sin(a) * r))
	end
end

function WeatherReportStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "WeatherReport"
	local rig = { Joints = {} }

	local tsize = Vector3.new(2.0, 1.9, 1.05) * s
	local torso = newPart(model, "Body", tsize, WHITE)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	-- Weather-front lines down the chest, the raindrop emblem.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "FrontLine", Vector3.new(0.06, 1.8, 0.04) * s, SLATE, CFrame.new(side * 0.55 * s, 0, front - 0.02 * s) * CFrame.Angles(0, 0, side * 0.12))
	end
	box(model, torso, "ChestPlate", Vector3.new(1.4, 0.75, 0.08) * s, LAVENDER, CFrame.new(0, 0.4 * s, front - 0.03 * s))
	ball(model, torso, "Raindrop", 0.34 * s, DROP, CFrame.new(0, -0.05 * s, front - 0.06 * s), Enum.Material.Neon)
	box(model, torso, "RaindropTip", Vector3.new(0.22, 0.22, 0.1) * s, DROP, CFrame.new(0, 0.12 * s, front - 0.06 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
	box(model, torso, "Waist", Vector3.new(1.45, 0.7, 0.9) * s, LAVENDER, CFrame.new(0, -1.25 * s, 0))
	for k = 0, 1 do
		box(model, torso, "WaistLine", Vector3.new(1.47, 0.05, 0.92) * s, SLATE, CFrame.new(0, -1.1 * s - k * 0.3 * s, 0))
	end
	box(model, torso, "Hips", Vector3.new(1.6, 0.55, 0.95) * s, WHITE, CFrame.new(0, -1.85 * s, 0))
	puffs(model, torso, CFrame.new(0, -1.55 * s, 0.35 * s), 0.7 * s, 5)
	box(model, torso, "Neck", Vector3.new(0.5, 0.4, 0.5) * s, LAVENDER, CFrame.new(0, 1.1 * s, 0))
	-- Clouds piled on the shoulders.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.8, 0.7, 0.85) * s, LAVENDER, CFrame.new(side * 1.15 * s, 0.7 * s, 0))
		puffs(model, torso, CFrame.new(side * 1.2 * s, 1.0 * s, 0), 0.75 * s, 6)
	end

	-- The head: a domed helmet, a cloud crest, a dark faceplate with a
	-- glowing visor slit.
	local hs = s * 1.15
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.85, 1.0, 0.9) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, WHITE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Faceplate", Vector3.new(0.6, 0.55, 0.14) * hs, DARK, CFrame.new(0, -0.08 * hs, hf + 0.06 * hs))
	box(model, head, "Visor", Vector3.new(0.5, 0.08, 0.05) * hs, VISOR, CFrame.new(0, 0.0, hf - 0.01 * hs), Enum.Material.Neon)
	box(model, head, "MouthGrille", Vector3.new(0.2, 0.03, 0.05) * hs, SLATE, CFrame.new(0, -0.22 * hs, hf + 0.005 * hs))
	box(model, head, "MouthGrille", Vector3.new(0.16, 0.03, 0.05) * hs, SLATE, CFrame.new(0, -0.28 * hs, hf + 0.01 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "HelmLine", Vector3.new(0.04, 0.6, 0.6) * hs, SLATE, CFrame.new(side * 0.4 * hs, 0.1 * hs, 0.05 * hs))
	end
	puffs(model, head, CFrame.new(0, 0.5 * hs, 0.05 * hs), 0.65 * hs, 6)

	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.3 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.05 * s, 0)
		local asize = Vector3.new(0.6, 2.1, 0.6) * s
		local arm, weld = box(model, torso, a[1], asize, WHITE, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "ArmLine", Vector3.new(0.04, 2.0, 0.04) * s, SLATE, CFrame.new(side * 0.31 * s, 0, 0))
		box(model, arm, "Elbow", Vector3.new(0.66, 0.2, 0.66) * s, LAVENDER, CFrame.new(0, 0, 0))
		puffs(model, arm, CFrame.new(0, -0.85 * s, 0), 0.95 * s, 5)
		local hand = box(model, arm, "Hand", Vector3.new(0.55, 0.5, 0.52) * s, LAVENDER, CFrame.new(0, -1.3 * s, 0))
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.45 * s, -2.1 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local lsize = Vector3.new(0.66, 2.4, 0.66) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, WHITE, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "LegLine", Vector3.new(0.04, 2.3, 0.04) * s, SLATE, CFrame.new(0, 0, -0.34 * s))
		egg(model, leg, "Knee", Vector3.new(0.5, 0.42, 0.24) * s, LAVENDER, CFrame.new(0, 0.05 * s, -0.33 * s))
		puffs(model, leg, CFrame.new(0, -0.8 * s, 0), 1.0 * s, 5)
		box(model, leg, "Boot", Vector3.new(0.7, 0.45, 0.82) * s, LAVENDER, CFrame.new(0, -1.1 * s, -0.06 * s))
	end
	return model, rig
end

return WeatherReportStand
```
