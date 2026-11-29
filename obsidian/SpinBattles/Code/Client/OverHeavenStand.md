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

**What it does:** THE WORLD OVER HEAVEN, blocky. DIO's The World (TheWorldDioStand) after Heaven: the same build, but its gold turned PEARL WHITE, and its green trim turned GOLD glowing gold eyes, and gold hearts a gold HALO floating over its head six long white-and-gold WING blades fanning out of its back Registered with TuskStandModels by OverHeavenVFX, so TuskStand floats it behind DIO with a white-gold aura.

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

	THE WORLD OVER HEAVEN, blocky. DIO's The World (TheWorldDioStand) after
	Heaven: the same build, but
	  * its gold turned PEARL WHITE, and its green trim turned GOLD
	  * glowing gold eyes, and gold hearts
	  * a gold HALO floating over its head
	  * six long white-and-gold WING blades fanning out of its back
	Registered with TuskStandModels by OverHeavenVFX, so TuskStand floats it
	behind DIO with a white-gold aura.
]]

local TheWorldDioStand = require(script.Parent.TheWorldDioStand)

local OverHeavenStand = {}

local PEARL = Color3.fromRGB(244, 240, 230)
local PEARL_SHADE = Color3.fromRGB(206, 200, 188)
local PEARL_LIGHT = Color3.fromRGB(255, 253, 246)
local GOLD = Color3.fromRGB(240, 196, 70)
local GOLD_DARK = Color3.fromRGB(190, 140, 40)
local EYE = Color3.fromRGB(255, 214, 90)

OverHeavenStand.Aura = Color3.fromRGB(255, 248, 220)
OverHeavenStand.AuraLight = Color3.fromRGB(255, 226, 140)
OverHeavenStand.Offset = TheWorldDioStand.Offset

local function key(c)
	return math.floor(c.R * 255 + 0.5) * 65536 + math.floor(c.G * 255 + 0.5) * 256 + math.floor(c.B * 255 + 0.5)
end

-- The World's colours -> Heaven's.
local SWAP = {
	[key(Color3.fromRGB(240, 200, 60))] = PEARL, -- GOLD
	[key(Color3.fromRGB(198, 154, 38))] = PEARL_SHADE, -- GOLD_SHADE
	[key(Color3.fromRGB(255, 228, 120))] = PEARL_LIGHT, -- GOLD_LIGHT
	[key(Color3.fromRGB(56, 156, 112))] = GOLD, -- GREEN
	[key(Color3.fromRGB(30, 100, 72))] = GOLD_DARK, -- GREEN_DARK
	[key(Color3.fromRGB(110, 80, 20))] = GOLD_DARK, -- LINE
	[key(Color3.fromRGB(48, 120, 90))] = GOLD, -- HOSE
	[key(Color3.fromRGB(255, 252, 235))] = EYE, -- EYE
}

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

function OverHeavenStand.build(scale)
	local model, rig = TheWorldDioStand.build(scale)
	model.Name = "TheWorldOverHeaven"
	local s = (scale or 1) * 0.9
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			local to = SWAP[key(d.Color)]
			if to then
				d.Color = to
			end
			if d.Name == "Eye" then
				d.Material = Enum.Material.Neon
			elseif d.Name == "HeartLobe" or d.Name == "HeartPoint" then
				d.Color = GOLD
				d.Material = Enum.Material.Neon
			end
		end
	end
	local torso = rig.Body
	local head = model:FindFirstChild("Head")
	-- The halo over its head.
	if head then
		local n = 14
		for k = 1, n do
			local a = k / n * math.pi * 2
			box(model, head, "Halo", Vector3.new(0.34, 0.08, 0.14) * s, GOLD, CFrame.new(math.cos(a) * 0.62 * s, 1.15 * s, math.sin(a) * 0.62 * s + 0.15 * s) * CFrame.Angles(0, -a + math.pi / 2, 0), Enum.Material.Neon)
		end
	end
	-- Four wing blades fanning out of its back, two each side.
	for _, side in ipairs({ -1, 1 }) do
		for k = 1, 3 do
			local len = (3.6 - k * 0.6) * s
			local tilt = side * (0.45 + k * 0.42)
			local root = CFrame.new(side * 0.75 * s, 0.75 * s, 0.7 * s) * CFrame.Angles(0.3, side * 0.35, -tilt)
			box(model, torso, "Wing", Vector3.new(0.62 * s, len, 0.12 * s), PEARL_LIGHT, root * CFrame.new(0, len / 2, 0))
			box(model, torso, "WingEdge", Vector3.new(0.12 * s, len, 0.14 * s), GOLD, root * CFrame.new(side * 0.34 * s, len / 2, 0), Enum.Material.Neon)
			box(model, torso, "WingTip", Vector3.new(0.36, 0.36, 0.13) * s, GOLD, root * CFrame.new(0, len, 0) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
		end
	end
	-- A gold sun disc behind its shoulders.
	box(model, torso, "SunDisc", Vector3.new(1.6, 1.6, 0.08) * s, GOLD, CFrame.new(0, 0.9 * s, 0.75 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon).Transparency = 0.55
	return model, rig
end

return OverHeavenStand
```
