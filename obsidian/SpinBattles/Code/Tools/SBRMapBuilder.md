---
tags: [code, tools]
type: ModuleScript
location: "ServerStorage › SpinTools"
updated: 2026-11-22
---
# SBRMapBuilder

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerStorage › SpinTools` |
| **Exact name** | `SBRMapBuilder` (capitals matter) |

**What it does:** One-time Studio tool that builds an original Steel Ball Run-style western map into your place as normal, editable parts + terrain:

## How to add it
1. In Studio's Explorer, find **SpinTools** (ServerStorage › SpinTools).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **SBRMapBuilder**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	SBRMapBuilder  (ServerStorage.SpinTools.SBRMapBuilder — ModuleScript)

	One-time Studio tool that builds an original Steel Ball Run-style
	western map into your place as normal, editable parts + terrain:

	  * race grounds: dirt track, rail fences, START/GOAL arch, flags
	  * mission church at the end of the track
	  * racers' tent camp with covered wagons
	  * western town (saloon, store, sheriff, hotel, bank, stables,
	    post office, blacksmith) with an entrance banner arch
	  * Race Headquarters building on the hill
	  * desert: sand terrain, mountain ring, rocks, cacti, grass patches
	  * desert lighting, atmosphere, clouds, spawn point
	  * NPC spawn markers (NPCService turns them into NPCs at runtime)
	  * more places: DIO's Mansion, the Colosseum, the prison, and the
	    launch site (Pucci's gravity point for Heaven)
	  * new places: Rattlesnake River with a mesa waterfall, covered bridge
	    and railway trestle, gold-panning camp, Dustwater ghost town,
	    Lucky Horseshoe Ranch, Fort Dust, and a signpost at the race start
	  * detail pass: sagebrush, grass tufts, prickly pear, Joshua trees,
	    boulders, hoodoos, bones, broken wagons, old fences, pebbles, dunes,
	    hard-ground and salt patches (only in open ground); town porches with
	    railings, shutters, hanging signs, benches, chimneys; race distance
	    markers, pennant lines, judges' tower, hay bales, a crowd, a water
	    station; logs, cooking pots, smoke and laundry lines at the camp

	HOW TO RUN (Studio, edit mode):
	  View > Command Bar, paste and press Enter:
	    require(game.ServerStorage.SpinTools.SBRMapBuilder).Build()
	  Options:
	    .Build({ Origin = Vector3.new(0, 0, 0), Terrain = true, Lighting = true, Seed = 7 })
	  Running it again replaces the previous "SBRMap" model (terrain is
	  re-filled in the map area only). Tip: try it in a new Baseplate place
	  first, or pass an Origin away from your existing map.
	  Then File > Save.
]]

local Lighting = game:GetService("Lighting")

local SBRMapBuilder = {}

local C = {
	Stucco = Color3.fromRGB(214, 198, 170),
	StuccoDark = Color3.fromRGB(176, 158, 128),
	Wood = Color3.fromRGB(122, 84, 52),
	WoodDark = Color3.fromRGB(84, 56, 34),
	WoodLight = Color3.fromRGB(160, 118, 76),
	Canvas = Color3.fromRGB(232, 226, 210),
	Red = Color3.fromRGB(176, 40, 36),
	White = Color3.fromRGB(240, 236, 228),
	Brick = Color3.fromRGB(150, 70, 56),
	Roof = Color3.fromRGB(96, 40, 44),
	Window = Color3.fromRGB(40, 36, 44),
	Green = Color3.fromRGB(70, 120, 50),
	Cactus = Color3.fromRGB(80, 120, 60),
	Gold = Color3.fromRGB(220, 170, 60),
}

local FLAG_PALETTES = {
	{ Color3.fromRGB(200, 30, 40), Color3.fromRGB(245, 245, 240) },
	{ Color3.fromRGB(30, 60, 150), Color3.fromRGB(245, 245, 240), Color3.fromRGB(200, 30, 40) },
	{ Color3.fromRGB(20, 120, 60), Color3.fromRGB(250, 210, 40) },
	{ Color3.fromRGB(245, 245, 240), Color3.fromRGB(30, 110, 60) },
	{ Color3.fromRGB(20, 20, 20), Color3.fromRGB(250, 200, 30), Color3.fromRGB(200, 30, 40) },
	{ Color3.fromRGB(30, 80, 170), Color3.fromRGB(250, 210, 40) },
	{ Color3.fromRGB(200, 30, 40), Color3.fromRGB(30, 60, 150) },
}

local root, origin, rng

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or root
	return f
end

local function block(parent, name, size, cf, color, material, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(origin) * cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function cylinder(parent, name, length, diameter, cf, color, material)
	-- Cylinder axis is X; callers pass cf with the axis already rotated as needed.
	return block(parent, name, Vector3.new(length, diameter, diameter), cf, color, material, { Shape = Enum.PartType.Cylinder })
end

local function upright(x, y, z)
	return CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2)
end

local function sign(part, face, text, textColor, bg, font)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 1
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = bg or part.Color
	label.BackgroundTransparency = bg and 0 or 1
	label.Font = font or Enum.Font.Fondamento
	label.TextScaled = true
	label.TextColor3 = textColor or Color3.fromRGB(30, 20, 10)
	label.Text = text
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = label
	return gui
end

local function stripedPole(parent, x, z, height)
	local segments = 8
	local seg = height / segments
	for i = 0, segments - 1 do
		cylinder(parent, "PoleStripe", seg, 1.2, upright(x, seg * (i + 0.5), z), i % 2 == 0 and C.Red or C.White)
	end
	block(parent, "PoleCap", Vector3.new(1.5, 1.5, 1.5), CFrame.new(x, height + 0.6, z), C.Gold, Enum.Material.Metal, { Shape = Enum.PartType.Ball })
end

local function flag(parent, x, z, height, palette, yaw)
	cylinder(parent, "FlagPole", height, 0.35, upright(x, height / 2, z), C.WoodLight, Enum.Material.Wood)
	local stripes = #palette
	local w, h = 5, 3.2
	for i, color in ipairs(palette) do
		local stripeH = h / stripes
		block(parent, "Flag", Vector3.new(w, stripeH, 0.12),
			CFrame.new(x, height - 0.4 - stripeH * (i - 0.5), z) * CFrame.Angles(0, yaw or 0, 0) * CFrame.new(w / 2 + 0.2, 0, 0),
			color, Enum.Material.Fabric)
	end
end

-- A triangular-prism piece (a right-angle triangle extruded): two make a
-- tent's end wall.
local function wedge(parent, name, size, cf, color, material)
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(origin) * cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A canvas A-frame tent standing ON the ground: two sloped canvas sides,
-- triangular end walls (a dark door flap at the front), a ridge pole, a
-- front pole and guy ropes. (It used to be one block tipped 45 degrees and
-- half buried, which looked sunk into the sand.)
local function tent(parent, x, z, yaw, scale)
	scale = scale or 1
	local m = Instance.new("Model")
	m.Name = "Tent"
	m:SetAttribute("TentAt", Vector3.new(x, 0, z))
	m.Parent = parent
	local W, H, D = 3 * scale, 3.6 * scale, 8 * scale -- half width, height, depth
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local slant = math.sqrt(W * W + H * H)
	local tilt = math.atan2(W, H)
	local canvas = C.Canvas
	local shade = C.Canvas:Lerp(Color3.new(0, 0, 0), 0.12)
	for _, side in ipairs({ -1, 1 }) do
		-- Sloped side.
		block(m, "TentRoof", Vector3.new(0.25, slant, D), base * CFrame.new(side * W / 2, H / 2, 0) * CFrame.Angles(0, 0, side * tilt), side > 0 and canvas or shade, Enum.Material.Fabric)
		-- End walls: two wedges per end (back closed; the front too, with a door flap on it).
		for _, endZ in ipairs({ -D / 2 + 0.1, D / 2 - 0.1 }) do
			wedge(m, "TentEnd", Vector3.new(0.2, H, W), base * CFrame.new(side * W / 2, H / 2, endZ) * CFrame.Angles(0, side > 0 and -math.pi / 2 or math.pi / 2, 0), canvas, Enum.Material.Fabric)
		end
	end
	-- Door flap at the front, a ridge pole, a front pole.
	block(m, "TentDoor", Vector3.new(1.6 * scale, 2.4 * scale, 0.1), base * CFrame.new(0, 1.2 * scale, -D / 2 - 0.02), C.WoodDark, Enum.Material.Fabric)
	block(m, "TentFlap", Vector3.new(1.1 * scale, 2.6 * scale, 0.08), base * CFrame.new(0.9 * scale, 1.3 * scale, -D / 2 - 0.25) * CFrame.Angles(0, 0.6, 0.12), shade, Enum.Material.Fabric)
	block(m, "TentRidge", Vector3.new(0.3, 0.3, D + 0.8), base * CFrame.new(0, H + 0.05, 0), C.WoodDark, Enum.Material.Wood)
	block(m, "TentPole", Vector3.new(0.25, H + 0.3, 0.25), base * CFrame.new(0, (H + 0.3) / 2, -D / 2 - 0.35), C.WoodDark, Enum.Material.Wood)
	-- Guy ropes from the ridge ends down to pegs in the sand.
	for _, dir in ipairs({ -1, 1 }) do
		local top = base * CFrame.new(0, H, dir * (D / 2 + 0.4))
		local peg = base * CFrame.new(0, 0.15, dir * (D / 2 + 2.6 * scale))
		local mid = top.Position:Lerp(peg.Position, 0.5)
		block(m, "TentRope", Vector3.new(0.06, 0.06, (top.Position - peg.Position).Magnitude), CFrame.lookAt(mid, peg.Position), Color3.fromRGB(200, 185, 150), Enum.Material.Fabric, { CanCollide = false })
		block(m, "TentPeg", Vector3.new(0.2, 0.5, 0.2), peg * CFrame.new(0, 0.1, 0), C.WoodDark, Enum.Material.Wood)
	end
	return m
end

local function wagon(parent, x, z, yaw)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local function at(cf)
		return base * cf
	end
	local model = Instance.new("Model")
	model.Name = "CoveredWagon"
	model.Parent = parent
	block(model, "Bed", Vector3.new(4.4, 1.6, 9), at(CFrame.new(0, 2.6, 0)), C.Wood, Enum.Material.WoodPlanks)
	-- Canvas: long cylinder along Z, lower half hidden inside the bed.
	block(model, "Canvas", Vector3.new(8.6, 4.6, 4.6), at(CFrame.new(0, 3.3, 0) * CFrame.Angles(0, math.pi / 2, 0)), C.Canvas, Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder })
	for _, wz in ipairs({ -3, 3 }) do
		for _, wx in ipairs({ -2.5, 2.5 }) do
			local d = wz > 0 and 3.6 or 3
			block(model, "Wheel", Vector3.new(0.4, d, d), at(CFrame.new(wx, d / 2, wz)), C.WoodDark, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		end
	end
	block(model, "Tongue", Vector3.new(0.4, 0.4, 5), at(CFrame.new(0, 1.6, -7) * CFrame.Angles(0.15, 0, 0)), C.WoodDark, Enum.Material.Wood)
end

local function fenceLine(parent, x, z0, z1)
	local step = 8
	local count = math.floor(math.abs(z1 - z0) / step)
	local dir = z1 > z0 and 1 or -1
	for i = 0, count do
		local z = z0 + i * step * dir
		block(parent, "FencePost", Vector3.new(0.6, 3.4, 0.6), CFrame.new(x, 1.7, z), C.WoodDark, Enum.Material.Wood)
	end
	local length = count * step
	local mid = z0 + dir * length / 2
	for _, y in ipairs({ 1.4, 2.8 }) do
		block(parent, "FenceRail", Vector3.new(0.35, 0.35, length), CFrame.new(x, y, mid), C.WoodLight, Enum.Material.Wood)
	end
end

local function windowRow(parent, cf, count, spacing, size)
	for i = 1, count do
		local offset = (i - (count + 1) / 2) * spacing
		block(parent, "Window", size, cf * CFrame.new(offset, 0, 0), C.Window, Enum.Material.Glass, { Transparency = 0.1 })
	end
end

---------------------------------------------------------------------------
-- Sections
---------------------------------------------------------------------------
local function buildTerrain()
	local terrain = workspace.Terrain
	local o = origin
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -8, 0)), Vector3.new(1400, 16, 1400), Enum.Material.Sand)
	-- Race track strip and town street (hard-packed ground).
	terrain:FillBlock(CFrame.new(o + Vector3.new(0, -0.6, -50)), Vector3.new(26, 1.2, 420), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(260, -0.6, -40)), Vector3.new(30, 1.2, 240), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(130, -0.6, 100)), Vector3.new(260, 1.2, 18), Enum.Material.Ground)
	-- Grass around the town and headquarters hill.
	for _ = 1, 26 do
		local p = o + Vector3.new(rng:NextNumber(180, 360), -0.8, rng:NextNumber(-220, 120))
		terrain:FillCylinder(CFrame.new(p), 1, rng:NextNumber(6, 18), Enum.Material.Grass)
	end
	-- Headquarters hill.
	terrain:FillBall(o + Vector3.new(260, -70, -265), 90, Enum.Material.Grass)
	-- Mountain ring.
	for i = 1, 30 do
		local angle = (i / 30) * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local dist = rng:NextNumber(520, 620)
		local radius = rng:NextNumber(70, 130)
		local p = o + Vector3.new(math.cos(angle) * dist, -radius * 0.45, math.sin(angle) * dist)
		terrain:FillBall(p, radius, i % 3 == 0 and Enum.Material.Rock or Enum.Material.Sandstone)
	end
	-- Rocks scattered in the desert.
	for _ = 1, 60 do
		local p = o + Vector3.new(rng:NextNumber(-450, 450), 0, rng:NextNumber(-450, 450))
		if math.abs(p.X - o.X) > 30 or math.abs(p.Z - o.Z + 50) > 220 then
			terrain:FillBall(p, rng:NextNumber(2, 6), Enum.Material.Sandstone)
		end
	end
end

local function buildLighting()
	Lighting.ClockTime = 14.6
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(110, 96, 80)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 135, 115)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.GlobalShadows = true
	local function ensure(class, name)
		local existing = Lighting:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
		local inst = Instance.new(class)
		inst.Name = name
		inst.Parent = Lighting
		return inst
	end
	local atmosphere = ensure("Atmosphere", "SBRAtmosphere")
	atmosphere.Density = 0.32
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(230, 205, 170)
	atmosphere.Decay = Color3.fromRGB(190, 150, 110)
	atmosphere.Glare = 0.4
	atmosphere.Haze = 1.6
	local cc = ensure("ColorCorrectionEffect", "SBRWarmth")
	cc.TintColor = Color3.fromRGB(255, 244, 228)
	cc.Saturation = 0.05
	cc.Contrast = 0.06
	local rays = ensure("SunRaysEffect", "SBRSunRays")
	rays.Intensity = 0.06
	rays.Spread = 0.6
	local bloom = ensure("BloomEffect", "SBRBloom")
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 1.6
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
	clouds.Cover = 0.55
	clouds.Density = 0.6
	clouds.Color = Color3.fromRGB(255, 255, 255)
	clouds.Parent = workspace.Terrain
end

local function buildRaceGrounds()
	local f = folder("RaceGrounds")
	fenceLine(f, -14, 140, -250)
	fenceLine(f, 14, 140, -250)

	-- START / GOAL arch.
	local archZ = 110
	stripedPole(f, -16, archZ, 22)
	stripedPole(f, 16, archZ, 22)
	local bannerPart = block(f, "RaceBanner", Vector3.new(30, 6, 0.4), CFrame.new(0, 18, archZ), C.White, Enum.Material.Fabric)
	sign(bannerPart, Enum.NormalId.Front, "★ STEEL BALL RUN ★  START", C.Red, C.White, Enum.Font.Fondamento)
	sign(bannerPart, Enum.NormalId.Back, "★ STEEL BALL RUN ★  GOAL", C.Red, C.White, Enum.Font.Fondamento)
	for _, x in ipairs({ -12.5, 12.5 }) do
		block(f, "BannerStripe", Vector3.new(1, 6, 0.45), CFrame.new(x, 18, archZ), C.Red, Enum.Material.Fabric)
	end

	-- Flags lining the track.
	for i = 0, 11 do
		local z = 120 - i * 32
		flag(f, -22, z, 16, FLAG_PALETTES[(i % #FLAG_PALETTES) + 1], math.pi)
		flag(f, 22, z - 16, 16, FLAG_PALETTES[((i + 3) % #FLAG_PALETTES) + 1], 0)
	end

	-- Spectator stand near the start.
	for row = 0, 3 do
		block(f, "Bleacher", Vector3.new(4, 1, 40), CFrame.new(-30 - row * 4, 1 + row * 1.6, 70), C.WoodLight, Enum.Material.WoodPlanks)
	end
	block(f, "BleacherRoof", Vector3.new(20, 0.6, 44), CFrame.new(-36, 11, 70) * CFrame.Angles(0, 0, -0.12), C.Red, Enum.Material.Fabric)
	for _, z in ipairs({ 50, 90 }) do
		cylinder(f, "BleacherPost", 10, 0.6, upright(-27, 5, z), C.WoodDark, Enum.Material.Wood)
		cylinder(f, "BleacherPost", 12, 0.6, upright(-45, 6, z), C.WoodDark, Enum.Material.Wood)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SBRSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(origin + Vector3.new(0, 0.5, 150))
	spawn.Material = Enum.Material.WoodPlanks
	spawn.Color = C.WoodLight
	spawn.Duration = 0
	spawn.Parent = f
end

local function buildChurch()
	local f = folder("MissionChurch")
	local z = -300
	block(f, "Nave", Vector3.new(36, 24, 60), CFrame.new(0, 12, z - 20), C.Stucco, Enum.Material.Limestone)
	block(f, "NaveRoof", Vector3.new(38, 2, 62), CFrame.new(0, 25, z - 20), C.StuccoDark, Enum.Material.Limestone)
	local facade = block(f, "Facade", Vector3.new(40, 30, 3), CFrame.new(0, 15, z + 11), C.Stucco, Enum.Material.Limestone)
	block(f, "FacadeGable", Vector3.new(16, 8, 3), CFrame.new(0, 33, z + 11), C.Stucco, Enum.Material.Limestone)
	block(f, "Doorway", Vector3.new(9, 13, 0.4), CFrame.new(0, 6.5, z + 12.6), C.WoodDark, Enum.Material.Wood)
	block(f, "DoorArch", Vector3.new(9, 9, 0.5), CFrame.new(0, 13, z + 12.5) * CFrame.Angles(0, math.pi / 2, 0), C.WoodDark, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
	windowRow(f, CFrame.new(0, 22, z + 12.6), 3, 6, Vector3.new(2, 4, 0.3))
	for _, x in ipairs({ -22, 22 }) do
		block(f, "BellTower", Vector3.new(12, 44, 12), CFrame.new(x, 22, z + 8), C.Stucco, Enum.Material.Limestone)
		block(f, "BellLoft", Vector3.new(9, 8, 9), CFrame.new(x, 48, z + 8), C.StuccoDark, Enum.Material.Limestone)
		block(f, "BellOpening", Vector3.new(4, 5, 9.2), CFrame.new(x, 48, z + 8), C.Window, Enum.Material.SmoothPlastic)
		block(f, "TowerDome", Vector3.new(8, 8, 8), CFrame.new(x, 52, z + 8), C.StuccoDark, Enum.Material.Limestone, { Shape = Enum.PartType.Ball })
		block(f, "CrossV", Vector3.new(0.5, 4, 0.5), CFrame.new(x, 58, z + 8), C.WoodDark, Enum.Material.Wood)
		block(f, "CrossH", Vector3.new(2.2, 0.5, 0.5), CFrame.new(x, 58.6, z + 8), C.WoodDark, Enum.Material.Wood)
		windowRow(f, CFrame.new(x, 30, z + 14.1), 1, 0, Vector3.new(2.2, 4, 0.3))
	end
	block(f, "Dome", Vector3.new(20, 20, 20), CFrame.new(0, 26, z - 26), C.StuccoDark, Enum.Material.Limestone, { Shape = Enum.PartType.Ball })
	block(f, "DomeLantern", Vector3.new(3, 5, 3), CFrame.new(0, 37, z - 26), C.Stucco, Enum.Material.Limestone)
	-- Courtyard wall with gate.
	for _, x in ipairs({ -32, 32 }) do
		block(f, "CourtWall", Vector3.new(20, 8, 2), CFrame.new(x, 4, z + 24), C.Brick, Enum.Material.Brick)
	end
	for _, x in ipairs({ -22, 22 }) do
		block(f, "CourtWallSide", Vector3.new(2, 8, 14), CFrame.new(x * 1.92, 4, z + 17), C.Brick, Enum.Material.Brick)
	end
end

local function buildCamp()
	local f = folder("TentCamp")
	for side = -1, 1, 2 do
		for i = 0, 13 do
			for j = 0, 2 do
				local x = side * (40 + j * 24 + rng:NextNumber(-4, 4))
				local z = 40 - i * 18 + rng:NextNumber(-4, 4)
				if rng:NextNumber() < 0.68 then
					tent(f, x, z, rng:NextNumber(-0.4, 0.4) + (side > 0 and math.pi / 2 or -math.pi / 2), rng:NextNumber(0.85, 1.15))
				elseif rng:NextNumber() < 0.6 then
					wagon(f, x, z, rng:NextNumber(0, math.pi * 2))
				end
			end
		end
	end
	-- Campfires.
	for _ = 1, 8 do
		local x = (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(45, 100)
		local z = rng:NextNumber(-200, 50)
		local fire = block(f, "Campfire", Vector3.new(2.4, 0.6, 2.4), CFrame.new(x, 0.3, z), C.WoodDark, Enum.Material.Wood)
		local emitter = Instance.new("Fire")
		emitter.Size = 4
		emitter.Heat = 6
		emitter.Parent = fire
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 160, 80)
		light.Range = 14
		light.Brightness = 1.5
		light.Parent = fire
	end
end

local TOWN_BUILDINGS = { "SALOON", "GENERAL STORE", "SHERIFF", "HOTEL", "BANK", "STABLES", "POST OFFICE", "BLACKSMITH" }

local function westernBuilding(parent, name, cf, width, depth, height, color)
	local model = Instance.new("Model")
	model.Name = name:gsub(" ", "")
	model.Parent = parent
	local function at(offset)
		return cf * offset
	end
	block(model, "Body", Vector3.new(width, height, depth), at(CFrame.new(0, height / 2, depth / 2)), color, Enum.Material.WoodPlanks)
	block(model, "Roof", Vector3.new(width + 1, 1, depth + 1), at(CFrame.new(0, height + 0.5, depth / 2)), C.Roof, Enum.Material.WoodPlanks)
	-- False front, taller than the building (classic western look).
	local front = block(model, "FalseFront", Vector3.new(width + 1, height + 6, 1), at(CFrame.new(0, (height + 6) / 2, -0.5)), color, Enum.Material.WoodPlanks)
	local board = block(model, "SignBoard", Vector3.new(width - 2, 3.2, 0.3), at(CFrame.new(0, height + 2.5, -1.15)), C.WoodDark, Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	-- Door, windows, porch.
	block(model, "Door", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), C.WoodDark, Enum.Material.Wood)
	windowRow(model, at(CFrame.new(0, 4, -1.1)), 2, width * 0.55, Vector3.new(3, 3.6, 0.2))
	windowRow(model, at(CFrame.new(0, height - 3, -1.1)), 3, width * 0.28, Vector3.new(2.4, 3, 0.2))
	block(model, "PorchFloor", Vector3.new(width + 1, 0.6, 6), at(CFrame.new(0, 0.3, -4)), C.WoodLight, Enum.Material.WoodPlanks)
	block(model, "PorchRoof", Vector3.new(width + 1, 0.5, 6.5), at(CFrame.new(0, 8.6, -4) * CFrame.Angles(-0.12, 0, 0)), C.Roof, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -width / 2, 0, width / 2 }) do
		block(model, "PorchPost", Vector3.new(0.5, 8, 0.5), at(CFrame.new(x, 4.3, -6.8)), C.WoodDark, Enum.Material.Wood)
	end
	-- DETAIL: porch railings, plank lines, shutters, a hanging sign, a bench,
	-- a chimney and a rain barrel on the roof.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (width / 4 + 1.5)
		block(model, "Railing", Vector3.new(width / 2 - 3, 0.3, 0.3), at(CFrame.new(x, 3, -6.8)), C.WoodDark, Enum.Material.Wood)
		for k = -1, 1 do
			block(model, "Baluster", Vector3.new(0.2, 2.4, 0.2), at(CFrame.new(x + k * (width / 8), 1.8, -6.8)), C.WoodDark, Enum.Material.Wood).CastShadow = false
		end
		-- Shutters beside the lower windows.
		for _, dx in ipairs({ -2, 2 }) do
			block(model, "Shutter", Vector3.new(1, 3.6, 0.15), at(CFrame.new(side * width * 0.275 + dx, 4, -1.25)), Color3.fromRGB(70, 90, 70), Enum.Material.Wood).CastShadow = false
		end
	end
	for k = 1, 4 do
		block(model, "PlankLine", Vector3.new(width + 1.02, 0.12, 0.05), at(CFrame.new(0, height + 6 - k * 1.3, -1.02)), C.WoodDark, Enum.Material.Wood).CastShadow = false
	end
	local hanging = block(model, "HangingSign", Vector3.new(4, 1.4, 0.2), at(CFrame.new(width / 2 - 3, 6.6, -6.6)), C.WoodLight, Enum.Material.Wood)
	sign(hanging, Enum.NormalId.Front, name, Color3.fromRGB(60, 30, 20), nil, Enum.Font.Fondamento)
	block(model, "Bench", Vector3.new(5, 0.4, 1.4), at(CFrame.new(-width / 4, 1.6, -3)), C.WoodLight, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -2, 2 }) do
		block(model, "BenchLeg", Vector3.new(0.3, 1.1, 1.2), at(CFrame.new(-width / 4 + dx, 1.05, -3)), C.WoodDark, Enum.Material.Wood).CastShadow = false
	end
	block(model, "Chimney", Vector3.new(1.6, 4, 1.6), at(CFrame.new(width / 2 - 2.5, height + 2.5, depth - 3)), C.Brick, Enum.Material.Brick)
	block(model, "RoofBarrel", Vector3.new(2.4, 2, 2), at(CFrame.new(-width / 2 + 2.5, height + 1.9, depth - 4)) * CFrame.Angles(0, 0, math.pi / 2), C.Wood, Enum.Material.Wood).Shape = Enum.PartType.Cylinder
	return model
end

local function buildTown()
	local f = folder("WesternTown")
	local streetX = 260
	local colors = { C.Wood, C.WoodLight, Color3.fromRGB(150, 90, 70), Color3.fromRGB(120, 110, 90), C.Brick }
	for i, name in ipairs(TOWN_BUILDINGS) do
		local side = (i % 2 == 1) and -1 or 1
		local row = math.floor((i - 1) / 2)
		local z = 40 - row * 34
		local x = streetX + side * 24
		-- Front faces the street.
		local cf = CFrame.new(x, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		westernBuilding(f, name, cf, 18, 20, 12 + (i % 3) * 2, colors[(i % #colors) + 1])
	end
	-- Entrance arch banner.
	for _, x in ipairs({ streetX - 15, streetX + 15 }) do
		block(f, "ArchPost", Vector3.new(1.4, 20, 1.4), CFrame.new(x, 10, 90), C.WoodDark, Enum.Material.Wood)
	end
	block(f, "ArchBeam", Vector3.new(34, 1.4, 1.4), CFrame.new(streetX, 19.5, 90), C.WoodDark, Enum.Material.Wood)
	local banner = block(f, "TownBanner", Vector3.new(26, 5, 0.3), CFrame.new(streetX, 15.5, 90), Color3.fromRGB(150, 175, 90), Enum.Material.Fabric)
	sign(banner, Enum.NormalId.Front, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	sign(banner, Enum.NormalId.Back, "★ STEEL BALL RUN RACE ★", Color3.fromRGB(25, 25, 20), nil, Enum.Font.Fondamento)
	-- Props: barrels, crates, troughs, hitching rails, lamp posts.
	for i = 1, 14 do
		local side = i % 2 == 0 and -1 or 1
		local z = 50 - i * 12
		local x = streetX + side * rng:NextNumber(11, 13)
		local roll = rng:NextNumber()
		if roll < 0.35 then
			block(f, "Barrel", Vector3.new(3, 2.4, 2.4), upright(x, 1.5, z), C.Wood, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		elseif roll < 0.6 then
			block(f, "Crate", Vector3.new(2.6, 2.6, 2.6), CFrame.new(x, 1.3, z) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), C.WoodLight, Enum.Material.WoodPlanks)
		elseif roll < 0.8 then
			block(f, "Trough", Vector3.new(2, 1.6, 6), CFrame.new(x, 0.8, z), C.WoodDark, Enum.Material.Wood)
			block(f, "TroughWater", Vector3.new(1.6, 0.2, 5.6), CFrame.new(x, 1.5, z), Color3.fromRGB(70, 110, 130), Enum.Material.Glass, { Transparency = 0.3 })
		else
			block(f, "HitchRail", Vector3.new(0.4, 0.4, 7), CFrame.new(x, 2.8, z), C.WoodDark, Enum.Material.Wood)
			block(f, "HitchPost", Vector3.new(0.4, 3, 0.4), CFrame.new(x, 1.5, z - 3.3), C.WoodDark, Enum.Material.Wood)
			block(f, "HitchPost", Vector3.new(0.4, 3, 0.4), CFrame.new(x, 1.5, z + 3.3), C.WoodDark, Enum.Material.Wood)
		end
	end
	for i = 0, 4 do
		for _, side in ipairs({ -1, 1 }) do
			local x, z = streetX + side * 14, 60 - i * 34
			block(f, "LampPost", Vector3.new(0.4, 10, 0.4), CFrame.new(x, 5, z), Color3.fromRGB(40, 40, 40), Enum.Material.Metal)
			local lamp = block(f, "Lamp", Vector3.new(1, 1.4, 1), CFrame.new(x, 10.4, z), Color3.fromRGB(255, 220, 150), Enum.Material.Neon)
			local light = Instance.new("PointLight")
			light.Range = 16
			light.Brightness = 0.8
			light.Color = Color3.fromRGB(255, 200, 130)
			light.Parent = lamp
		end
	end
end

local function buildHeadquarters()
	local f = folder("RaceHeadquarters")
	local base = CFrame.new(260, 18, -270)
	local function at(cf)
		return base * cf
	end
	block(f, "Foundation", Vector3.new(96, 24, 36), at(CFrame.new(0, -12, 0)), Color3.fromRGB(150, 140, 120), Enum.Material.Cobblestone)
	block(f, "Main", Vector3.new(90, 22, 30), at(CFrame.new(0, 11, 0)), C.Brick, Enum.Material.Brick)
	block(f, "Roof", Vector3.new(92, 3, 32), at(CFrame.new(0, 23.5, 0)), C.Roof, Enum.Material.Slate)
	for _, y in ipairs({ 6, 16 }) do
		windowRow(f, at(CFrame.new(0, y, 15.1)), 11, 7.6, Vector3.new(2.6, 5, 0.3))
	end
	for _, x in ipairs({ -36, 0, 36 }) do
		local h = x == 0 and 18 or 12
		block(f, "Tower", Vector3.new(10, h, 10), at(CFrame.new(x, 22 + h / 2, 2)), C.Brick, Enum.Material.Brick)
		block(f, "Spire", Vector3.new(7, 9, 7), at(CFrame.new(x, 22 + h + 3, 2) * CFrame.Angles(0, math.pi / 4, 0)), C.Roof, Enum.Material.Slate)
		block(f, "SpireTip", Vector3.new(3, 6, 3), at(CFrame.new(x, 22 + h + 9, 2) * CFrame.Angles(0, math.pi / 4, 0)), C.Roof, Enum.Material.Slate)
		block(f, "SpirePole", Vector3.new(0.3, 4, 0.3), at(CFrame.new(x, 22 + h + 13.5, 2)), C.WoodDark, Enum.Material.Wood)
		block(f, "SpireFlag", Vector3.new(2.6, 1.6, 0.1), at(CFrame.new(x + 1.4, 22 + h + 14.6, 2)), Color3.fromRGB(110, 190, 120), Enum.Material.Fabric)
	end
	local billboard = block(f, "RaceSign", Vector3.new(40, 16, 1), at(CFrame.new(0, 2, 34)), C.Red, Enum.Material.WoodPlanks)
	sign(billboard, Enum.NormalId.Front, "STEEL BALL RUN\nRACE HEADQUARTERS", Color3.fromRGB(240, 200, 120), nil, Enum.Font.Fondamento)
	for _, x in ipairs({ -16, 16 }) do
		block(f, "SignLeg", Vector3.new(1, 12, 1), at(CFrame.new(x, -6, 34.8)), C.WoodDark, Enum.Material.Wood)
	end
end

local function cactus(parent, x, z)
	local h = rng:NextNumber(7, 14)
	cylinder(parent, "CactusTrunk", h, 1.6, upright(x, h / 2, z), C.Cactus, Enum.Material.Grass)
	local arms = rng:NextInteger(0, 2)
	for i = 1, arms do
		local side = i == 1 and 1 or -1
		local armY = h * rng:NextNumber(0.4, 0.65)
		local armH = rng:NextNumber(2.5, 4.5)
		block(parent, "CactusArm", Vector3.new(2.2, 1.1, 1.1), CFrame.new(x + side * 1.3, armY, z), C.Cactus, Enum.Material.Grass)
		cylinder(parent, "CactusArm", armH, 1.1, upright(x + side * 2.2, armY + armH / 2, z), C.Cactus, Enum.Material.Grass)
	end
end

local function buildDesert()
	local f = folder("Desert")
	for _ = 1, 55 do
		local x, z = rng:NextNumber(-450, 450), rng:NextNumber(-450, 450)
		local nearTrack = math.abs(x) < 130 and z > -330 and z < 160
		local nearTown = x > 170 and x < 350 and z > -320 and z < 130
		if not nearTrack and not nearTown then
			cactus(f, x, z)
		end
	end
	for _ = 1, 40 do
		local x, z = rng:NextNumber(-450, 450), rng:NextNumber(-450, 450)
		if math.abs(x) > 120 then
			local s = rng:NextNumber(2, 4)
			block(f, "Bush", Vector3.new(s, s * 0.7, s), CFrame.new(x, s * 0.25, z), Color3.fromRGB(110, 120, 70), Enum.Material.Grass, { Shape = Enum.PartType.Ball })
		end
	end
	-- Large sandstone blocks.
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-400, 400), rng:NextNumber(-400, 400)
		if math.abs(x) > 140 and not (x > 170 and x < 350) then
			local s = rng:NextNumber(5, 10)
			block(f, "Boulder", Vector3.new(s, s * 0.8, s * 1.1), CFrame.new(x, s * 0.3, z) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 6), rng:NextNumber(-0.2, 0.2)), Color3.fromRGB(196, 160, 118), Enum.Material.Sandstone)
		end
	end
end

---------------------------------------------------------------------------
-- MAP UPGRADE: props
---------------------------------------------------------------------------
local CollectionService = game:GetService("CollectionService")

local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function ellipsoid(parent, name, size, cf, color, material)
	local p = block(parent, name, size, cf, color, material or Enum.Material.SmoothPlastic)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function small(p)
	p.CastShadow = false
	return p
end

local HORSE_COATS = {
	Color3.fromRGB(110, 70, 40), Color3.fromRGB(60, 40, 30), Color3.fromRGB(200, 190, 175),
	Color3.fromRGB(150, 100, 60), Color3.fromRGB(35, 30, 30), Color3.fromRGB(170, 120, 80),
}

-- A standing horse (about 6 studs tall) with saddle and blanket.
local function horse(parent, cf, coat)
	local m = model(parent, "Horse")
	local mane = Color3.fromRGB(40, 28, 20)
	local function at(offset)
		return cf * offset
	end
	ellipsoid(m, "Body", Vector3.new(2.4, 2.4, 5), at(CFrame.new(0, 4, 0)), coat)
	ellipsoid(m, "Chest", Vector3.new(2.2, 2.4, 2.2), at(CFrame.new(0, 4.1, -1.9)), coat)
	block(m, "Neck", Vector3.new(1.1, 2.8, 1.4), at(CFrame.new(0, 5.6, -2.7) * CFrame.Angles(-0.55, 0, 0)), coat)
	ellipsoid(m, "Head", Vector3.new(1.1, 1.2, 2.4), at(CFrame.new(0, 6.6, -3.9) * CFrame.Angles(0.5, 0, 0)), coat)
	ellipsoid(m, "Muzzle", Vector3.new(0.9, 0.8, 0.9), at(CFrame.new(0, 6.0, -4.8)), coat:Lerp(Color3.new(0, 0, 0), 0.25))
	for _, side in ipairs({ -1, 1 }) do
		small(block(m, "Ear", Vector3.new(0.2, 0.5, 0.2), at(CFrame.new(side * 0.3, 7.5, -3.4)), coat))
		small(ellipsoid(m, "Eye", Vector3.new(0.15, 0.2, 0.2), at(CFrame.new(side * 0.52, 6.9, -4.1)), Color3.new(0.05, 0.05, 0.05)))
	end
	small(block(m, "Mane", Vector3.new(0.3, 2.8, 0.5), at(CFrame.new(0, 6.0, -2.4) * CFrame.Angles(-0.55, 0, 0)), mane))
	ellipsoid(m, "Tail", Vector3.new(0.5, 2.6, 0.6), at(CFrame.new(0, 3.6, 2.7) * CFrame.Angles(0.35, 0, 0)), mane)
	for _, x in ipairs({ -0.7, 0.7 }) do
		for _, z in ipairs({ -1.8, 1.8 }) do
			local leg = block(m, "Leg", Vector3.new(0.5, 3.2, 0.55), at(CFrame.new(x, 1.6, z)), coat)
			small(block(m, "Hoof", Vector3.new(0.6, 0.35, 0.65), at(CFrame.new(x, 0.18, z)), Color3.fromRGB(30, 25, 20)))
			leg.CastShadow = true
		end
	end
	block(m, "Saddle", Vector3.new(1.6, 0.4, 1.8), at(CFrame.new(0, 5.3, -0.3)), Color3.fromRGB(90, 50, 25), Enum.Material.Leather)
	block(m, "Blanket", Vector3.new(2.6, 0.15, 2.2), at(CFrame.new(0, 5.15, -0.3)), Color3.fromRGB(170, 40, 40), Enum.Material.Fabric)
	return m
end

local function hayBale(parent, x, z, yaw)
	local p = block(parent, "HayBale", Vector3.new(3, 2.4, 2.4), CFrame.new(x, 1.2, z) * CFrame.Angles(0, yaw or 0, 0), Color3.fromRGB(214, 180, 90), Enum.Material.Grass, { Shape = Enum.PartType.Cylinder })
	return p
end

local function stables(parent, x, z, yaw)
	local m = model(parent, "Stables")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local function at(offset)
		return base * offset
	end
	block(m, "Floor", Vector3.new(30, 0.4, 12), at(CFrame.new(0, 0.2, 0)), C.WoodLight, Enum.Material.WoodPlanks)
	block(m, "BackWall", Vector3.new(30, 9, 0.6), at(CFrame.new(0, 4.5, 6)), C.Wood, Enum.Material.WoodPlanks)
	block(m, "Roof", Vector3.new(32, 0.6, 14), at(CFrame.new(0, 9.4, 0) * CFrame.Angles(0.18, 0, 0)), C.Roof, Enum.Material.WoodPlanks)
	for i = 0, 4 do
		local px = -15 + i * 7.5
		block(m, "Post", Vector3.new(0.6, 9, 0.6), at(CFrame.new(px, 4.5, -6)), C.WoodDark, Enum.Material.Wood)
		block(m, "Divider", Vector3.new(0.4, 4, 10), at(CFrame.new(px, 2.2, 0.5)), C.Wood, Enum.Material.WoodPlanks)
	end
	local sign1 = block(m, "Sign", Vector3.new(10, 2, 0.3), at(CFrame.new(0, 10.4, -6.4)), C.WoodDark, Enum.Material.Wood)
	sign(sign1, Enum.NormalId.Front, "RACE STABLES", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for i = 0, 3 do
		horse(m, at(CFrame.new(-11.25 + i * 7.5, 0.4, 0.5) * CFrame.Angles(0, math.pi, 0)), HORSE_COATS[i % #HORSE_COATS + 1])
	end
	local hay = at(CFrame.new(18, 0, -2))
	hayBale(m, hay.X, hay.Z, 0.3)
	return m
end

-- Rope between two points with small hanging pieces (pennants or light bulbs).
local function hangingLine(parent, a, b, count, kind)
	local m = model(parent, kind == "lights" and "StringLights" or "Pennants")
	local sag = (b - a).Magnitude * 0.06
	local function pointAt(t)
		return a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
	end
	local anchorA = small(block(m, "RopeA", Vector3.new(0.2, 0.2, 0.2), CFrame.new(a), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	local anchorB = small(block(m, "RopeB", Vector3.new(0.2, 0.2, 0.2), CFrame.new(b), Color3.new(0, 0, 0), nil, { Transparency = 1, CanCollide = false }))
	-- block() already offsets by origin; the attachments sit at the parts' centres.
	local a0 = Instance.new("Attachment")
	a0.Parent = anchorA
	local a1 = Instance.new("Attachment")
	a1.Parent = anchorB
	local rope = Instance.new("Beam")
	rope.Attachment0 = a0
	rope.Attachment1 = a1
	rope.Width0 = 0.08
	rope.Width1 = 0.08
	rope.Color = ColorSequence.new(Color3.fromRGB(50, 40, 30))
	rope.CurveSize0 = -sag * 1.3
	rope.CurveSize1 = sag * 1.3
	rope.Parent = anchorA
	-- A visible rope too (the Beam alone is too thin to see from a distance,
	-- which made the pennants look like they were floating): straight
	-- segments following the sag.
	local steps = (count + 1) * 2
	for k = 0, steps - 1 do
		local p0, p1 = pointAt(k / steps), pointAt((k + 1) / steps)
		small(block(m, "Rope", Vector3.new(0.12, 0.12, (p1 - p0).Magnitude + 0.05), CFrame.lookAt((p0 + p1) / 2, p1), Color3.fromRGB(70, 55, 40), Enum.Material.Fabric, { CanCollide = false, CanQuery = false }))
	end
	for i = 1, count do
		local t = i / (count + 1)
		local p = pointAt(t)
		if kind == "lights" then
			local bulb = small(block(m, "Bulb", Vector3.new(0.45, 0.6, 0.45), CFrame.new(p - Vector3.new(0, 0.35, 0)), Color3.fromRGB(255, 215, 140), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CanCollide = false }))
			if i % 3 == 0 then
				local light = Instance.new("PointLight")
				light.Range = 10
				light.Brightness = 0.6
				light.Color = Color3.fromRGB(255, 200, 130)
				light.Parent = bulb
			end
		elseif kind == "laundry" then
			-- Clothes pegged on the line: shirts and trousers in faded colours.
			local cloth = ({ Color3.fromRGB(196, 186, 160), Color3.fromRGB(120, 140, 170), Color3.fromRGB(170, 110, 90), Color3.fromRGB(150, 160, 120), Color3.fromRGB(230, 226, 214) })[(i % 5) + 1]
			local dir = (b - a).Unit
			local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.pi / 2, 0)
			if i % 2 == 0 then
				small(block(m, "Shirt", Vector3.new(1.3, 1.4, 0.08), cf * CFrame.new(0, -0.75, 0), cloth, Enum.Material.Fabric, { CanCollide = false }))
				for _, side in ipairs({ -1, 1 }) do
					small(block(m, "Sleeve", Vector3.new(0.5, 0.7, 0.08), cf * CFrame.new(side * 0.85, -0.45, 0) * CFrame.Angles(0, 0, side * 0.5), cloth, Enum.Material.Fabric, { CanCollide = false }))
				end
			else
				for _, side in ipairs({ -1, 1 }) do
					small(block(m, "TrouserLeg", Vector3.new(0.5, 1.8, 0.08), cf * CFrame.new(side * 0.3, -0.95, 0), cloth, Enum.Material.Fabric, { CanCollide = false }))
				end
			end
			small(block(m, "Peg", Vector3.new(0.12, 0.3, 0.12), cf * CFrame.new(0, -0.05, 0), C.WoodDark, Enum.Material.Wood, { CanCollide = false }))
		else
			local palette = FLAG_PALETTES[(i % #FLAG_PALETTES) + 1]
			local dir = (b - a).Unit
			-- Hangs from the rope by its top corner.
			small(block(m, "Pennant", Vector3.new(0.05, 0.9, 0.9), CFrame.lookAt(p, p + dir) * CFrame.new(0, -0.62, 0) * CFrame.Angles(math.pi / 4, 0, 0), palette[1], Enum.Material.Fabric, { CanCollide = false }))
		end
	end
	return m
end

local function palm(parent, x, z)
	local m = model(parent, "PalmTree")
	local lean = rng:NextNumber(-0.25, 0.25)
	local y, px = 0, x
	local segments = 6
	for i = 1, segments do
		local h = 2.6
		cylinder(m, "Trunk", h, 1.3 - i * 0.08, CFrame.new(px, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2 + lean), Color3.fromRGB(130, 100, 70), Enum.Material.Wood)
		y = y + h * 0.97
		px = px - math.sin(lean) * h
	end
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		local leaf = small(block(m, "Leaf", Vector3.new(1.2, 0.15, 7), CFrame.new(px, y + 0.4, z) * CFrame.Angles(0, angle, 0) * CFrame.Angles(0.45, 0, 0) * CFrame.new(0, 0, -3.3), Color3.fromRGB(70, 130, 50), Enum.Material.Grass))
		leaf.CastShadow = true
	end
	for i = 1, 3 do
		small(block(m, "Coconut", Vector3.new(0.8, 0.8, 0.8), CFrame.new(px + math.cos(i * 2) * 0.6, y - 0.3, z + math.sin(i * 2) * 0.6), Color3.fromRGB(90, 60, 30), Enum.Material.Wood, { Shape = Enum.PartType.Ball }))
	end
end

local function deadTree(parent, x, z)
	local m = model(parent, "DeadTree")
	local h = rng:NextNumber(6, 11)
	local bark = Color3.fromRGB(95, 75, 60)
	cylinder(m, "Trunk", h, 0.9, upright(x, h / 2, z), bark, Enum.Material.Wood)
	for i = 1, 4 do
		local y = h * rng:NextNumber(0.45, 0.95)
		local yaw = rng:NextNumber(0, math.pi * 2)
		local len = rng:NextNumber(2.5, 4.5)
		small(block(m, "Branch", Vector3.new(0.35, 0.35, len), CFrame.new(x, y, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0.7, 0, 0) * CFrame.new(0, 0, -len / 2), bark, Enum.Material.Wood))
	end
end

local function skull(parent, x, z)
	local m = model(parent, "CattleSkull")
	local bone = Color3.fromRGB(235, 228, 210)
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0.4, z) * CFrame.Angles(0, yaw, 0)
	small(block(m, "Skull", Vector3.new(1, 0.7, 1.6), base, bone))
	small(block(m, "HornL", Vector3.new(1.6, 0.25, 0.25), base * CFrame.new(-1, 0.2, -0.3) * CFrame.Angles(0, 0, 0.4), bone))
	small(block(m, "HornR", Vector3.new(1.6, 0.25, 0.25), base * CFrame.new(1, 0.2, -0.3) * CFrame.Angles(0, 0, -0.4), bone))
end

local function waterTower(parent, x, z)
	local m = model(parent, "WaterTower")
	for _, dx in ipairs({ -3, 3 }) do
		for _, dz in ipairs({ -3, 3 }) do
			block(m, "Leg", Vector3.new(0.8, 18, 0.8), CFrame.new(x + dx, 9, z + dz) * CFrame.Angles(dz * 0.015, 0, -dx * 0.015), C.WoodDark, Enum.Material.Wood)
		end
	end
	block(m, "Brace", Vector3.new(8.5, 0.4, 0.4), CFrame.new(x, 8, z - 3), C.WoodDark, Enum.Material.Wood)
	block(m, "Brace", Vector3.new(8.5, 0.4, 0.4), CFrame.new(x, 8, z + 3), C.WoodDark, Enum.Material.Wood)
	cylinder(m, "Tank", 9, 10, upright(x, 22.5, z), C.Wood, Enum.Material.WoodPlanks)
	for _, y in ipairs({ 19.5, 25.5 }) do
		cylinder(m, "Band", 0.4, 10.2, upright(x, y, z), Color3.fromRGB(50, 50, 55), Enum.Material.Metal)
	end
	block(m, "Roof", Vector3.new(11, 4, 11), CFrame.new(x, 28.5, z), C.Roof, Enum.Material.WoodPlanks, { Shape = Enum.PartType.Ball })
	small(block(m, "Spout", Vector3.new(0.6, 0.6, 5), CFrame.new(x, 18.5, z - 6) * CFrame.Angles(0.4, 0, 0), Color3.fromRGB(60, 60, 65), Enum.Material.Metal))
end

-- Windmill: the rotor hub is tagged "SpinWindmill"; clients spin it.
local function windmill(parent, x, z)
	local m = model(parent, "Windmill")
	local h = 24
	for _, d in ipairs({ { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } }) do
		block(m, "Leg", Vector3.new(0.5, h, 0.5), CFrame.new(x + d[1] * 0.75, h / 2, z + d[2] * 0.75) * CFrame.Angles(d[2] * 0.06, 0, -d[1] * 0.06), Color3.fromRGB(90, 90, 95), Enum.Material.Metal)
	end
	for y = 4, h - 2, 5 do
		block(m, "Rung", Vector3.new(3.4 - y * 0.06, 0.3, 0.3), CFrame.new(x, y, z - 1.6 + y * 0.03), Color3.fromRGB(90, 90, 95), Enum.Material.Metal)
	end
	local hub = block(m, "Hub", Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, h + 1, z - 1.5), Color3.fromRGB(70, 70, 75), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
	CollectionService:AddTag(hub, "SpinWindmill")
	for i = 1, 12 do
		local blade = block(m, "Blade", Vector3.new(0.9, 4.5, 0.1), CFrame.new(), Color3.fromRGB(200, 195, 185), Enum.Material.Metal)
		-- hub.CFrame is already in world space, so set the blade directly.
		blade.CFrame = hub.CFrame * CFrame.Angles(0, 0, i / 12 * math.pi * 2) * CFrame.new(0, 3, -0.3) * CFrame.Angles(0, 0.35, 0)
		blade.Anchored = false
		blade.CastShadow = false
		local w = Instance.new("WeldConstraint")
		w.Part0 = hub
		w.Part1 = blade
		w.Parent = blade
	end
	local vane = block(m, "Vane", Vector3.new(0.1, 3, 5), CFrame.new(x, h + 1, z + 2), Color3.fromRGB(200, 60, 50), Enum.Material.Metal)
	vane.CastShadow = false
end

local function telegraphLine(parent, points)
	local m = model(parent, "TelegraphLine")
	local tops = {}
	for i, p in ipairs(points) do
		cylinder(m, "Pole", 16, 0.6, upright(p.X, 8, p.Z), C.WoodDark, Enum.Material.Wood)
		local bar = block(m, "Crossbar", Vector3.new(4, 0.4, 0.4), CFrame.new(p.X, 15, p.Z), C.WoodDark, Enum.Material.Wood)
		tops[i] = bar
	end
	for i = 1, #tops - 1 do
		for _, side in ipairs({ -1.6, 1.6 }) do
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(side, 0.3, 0)
			a0.Parent = tops[i]
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(side, 0.3, 0)
			a1.Parent = tops[i + 1]
			local wire = Instance.new("Beam")
			wire.Attachment0 = a0
			wire.Attachment1 = a1
			wire.Width0 = 0.06
			wire.Width1 = 0.06
			wire.Color = ColorSequence.new(Color3.fromRGB(30, 30, 30))
			wire.CurveSize0 = -1.5
			wire.CurveSize1 = 1.5
			wire.Parent = tops[i]
		end
	end
end

local function railway(parent, x, z0, z1)
	local m = model(parent, "Railway")
	local length = z1 - z0
	for _, dx in ipairs({ -2.4, 2.4 }) do
		local segments = math.ceil(length / 200)
		for i = 0, segments - 1 do
			local a = z0 + i * 200
			local b = math.min(z1, a + 200)
			block(m, "Rail", Vector3.new(0.3, 0.4, b - a), CFrame.new(x + dx, 0.6, (a + b) / 2), Color3.fromRGB(80, 75, 70), Enum.Material.Metal)
		end
	end
	for z = z0, z1, 4 do
		small(block(m, "Sleeper", Vector3.new(7, 0.35, 1), CFrame.new(x, 0.25, z), Color3.fromRGB(85, 60, 40), Enum.Material.Wood))
	end
end

local function locomotive(parent, x, z)
	local m = model(parent, "SteamTrain")
	local black = Color3.fromRGB(30, 30, 34)
	local red = Color3.fromRGB(150, 30, 30)
	local function at(dz, y)
		return CFrame.new(x, y, z + dz)
	end
	block(m, "Frame", Vector3.new(6, 1, 26), at(0, 2.2), black, Enum.Material.Metal)
	block(m, "Boiler", Vector3.new(16, 5, 5), at(-4, 5.2) * CFrame.Angles(0, math.pi / 2, 0), black, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	block(m, "SmokeBox", Vector3.new(1, 5.4, 5.4), at(-12.2, 5.2) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(50, 50, 55), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	local stack = cylinder(m, "Smokestack", 4, 1.8, CFrame.new(x, 9.4, z - 10.5) * CFrame.Angles(0, 0, math.pi / 2), black, Enum.Material.Metal)
	local smoke = Instance.new("Smoke")
	smoke.Color = Color3.fromRGB(200, 200, 200)
	smoke.Opacity = 0.15
	smoke.RiseVelocity = 6
	smoke.Size = 3
	smoke.Parent = stack
	block(m, "Dome", Vector3.new(2, 2, 2), at(-4, 8), Color3.fromRGB(190, 150, 60), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
	block(m, "Cab", Vector3.new(6, 6, 6), at(7, 6), red, Enum.Material.WoodPlanks)
	block(m, "CabRoof", Vector3.new(7, 0.5, 7), at(7, 9.2), black, Enum.Material.Metal)
	windowRow(m, at(7, 6.5) * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 1, 0, Vector3.new(2.5, 2, 0.2))
	block(m, "Cowcatcher", Vector3.new(5.5, 2, 3), at(-14, 1.6) * CFrame.Angles(0.5, 0, 0), red, Enum.Material.Metal)
	local lamp = small(block(m, "Headlamp", Vector3.new(1.2, 1.2, 1), at(-12.9, 7), Color3.fromRGB(255, 240, 190), Enum.Material.Neon))
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Range = 40
	light.Brightness = 2
	light.Parent = lamp
	for _, dz in ipairs({ -9, -5, -1, 3 }) do
		for _, dx in ipairs({ -3.1, 3.1 }) do
			local d = dz > -6 and 4 or 2.6
			block(m, "Wheel", Vector3.new(0.5, d, d), at(dz, d / 2 + 0.6) * CFrame.new(dx, 0, 0), red, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
		end
	end
	-- Two passenger coaches.
	for i = 1, 2 do
		local cz = 13 + i * 18
		block(m, "Coach", Vector3.new(6, 6, 16), at(cz, 5), Color3.fromRGB(110, 60, 40), Enum.Material.WoodPlanks)
		block(m, "CoachRoof", Vector3.new(6.6, 0.8, 16.6), at(cz, 8.4), Color3.fromRGB(60, 55, 50), Enum.Material.Metal)
		windowRow(m, at(cz, 5.8) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 5, 3, Vector3.new(1.8, 1.8, 0.2))
		windowRow(m, at(cz, 5.8) * CFrame.Angles(0, -math.pi / 2, 0) * CFrame.new(0, 0, -3.05), 5, 3, Vector3.new(1.8, 1.8, 0.2))
		for _, wz in ipairs({ -5, 5 }) do
			for _, dx in ipairs({ -3.1, 3.1 }) do
				block(m, "Wheel", Vector3.new(0.5, 2.4, 2.4), at(cz + wz, 1.8) * CFrame.new(dx, 0, 0), black, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
			end
		end
	end
end

local function station(parent, x, z)
	local m = model(parent, "TrainStation")
	block(m, "Platform", Vector3.new(10, 1.6, 60), CFrame.new(x, 0.8, z), Color3.fromRGB(150, 130, 105), Enum.Material.WoodPlanks)
	block(m, "Building", Vector3.new(14, 11, 24), CFrame.new(x - 12, 5.5, z), Color3.fromRGB(170, 120, 80), Enum.Material.WoodPlanks)
	block(m, "Roof", Vector3.new(16, 1, 26), CFrame.new(x - 12, 11.5, z) * CFrame.Angles(0, 0, 0.12), C.Roof, Enum.Material.WoodPlanks)
	local board = block(m, "StationSign", Vector3.new(0.4, 3, 16), CFrame.new(x - 4.8, 8.5, z), C.WoodDark, Enum.Material.Wood)
	sign(board, Enum.NormalId.Right, "DESERT JUNCTION", Color3.fromRGB(245, 225, 175), nil, Enum.Font.Fondamento)
	windowRow(m, CFrame.new(x - 4.95, 4.5, z) * CFrame.Angles(0, math.pi / 2, 0), 4, 5, Vector3.new(2.2, 3.2, 0.2))
	block(m, "Canopy", Vector3.new(10, 0.5, 50), CFrame.new(x, 10, z) * CFrame.Angles(0, 0, -0.08), Color3.fromRGB(120, 40, 40), Enum.Material.WoodPlanks)
	for dz = -22, 22, 11 do
		block(m, "CanopyPost", Vector3.new(0.5, 8.6, 0.5), CFrame.new(x + 4, 5.9, z + dz), C.WoodDark, Enum.Material.Wood)
		small(block(m, "Bench", Vector3.new(1.4, 0.4, 5), CFrame.new(x - 3, 2.4, z + dz + 5), C.WoodLight, Enum.Material.WoodPlanks))
	end
	small(block(m, "Clock", Vector3.new(0.3, 2.4, 2.4), CFrame.new(x - 4.7, 12.5, z), Color3.fromRGB(240, 235, 220), nil, { Shape = Enum.PartType.Cylinder }))
end

local function mine(parent, center)
	local m = model(parent, "OldMine")
	local dir = Vector3.new(-center.X, 0, -center.Z).Unit
	local entrance = center + dir * 58
	-- Faces back into the hill: the tunnel opening is on the local +Z side.
	local base = CFrame.lookAt(Vector3.new(entrance.X, 0, entrance.Z), Vector3.new(entrance.X, 0, entrance.Z) + dir)
	local function at(offset)
		return base * offset
	end
	block(m, "TunnelDark", Vector3.new(10, 10, 6), at(CFrame.new(0, 5, 3)), Color3.fromRGB(10, 8, 6), Enum.Material.SmoothPlastic)
	for _, x in ipairs({ -5.5, 5.5 }) do
		block(m, "Timber", Vector3.new(1.2, 12, 1.2), at(CFrame.new(x, 6, 0)), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Lintel", Vector3.new(13, 1.4, 1.4), at(CFrame.new(0, 12, 0)), C.WoodDark, Enum.Material.Wood)
	local board = block(m, "MineSign", Vector3.new(8, 2, 0.3), at(CFrame.new(0, 14, -0.4)), C.Wood, Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, "SILVER MINE · KEEP OUT", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	for _, x in ipairs({ -1.6, 1.6 }) do
		block(m, "MineRail", Vector3.new(0.3, 0.3, 26), at(CFrame.new(x, 0.4, -10)), Color3.fromRGB(80, 75, 70), Enum.Material.Metal)
	end
	for zz = 0, 22, 3 do
		small(block(m, "Sleeper", Vector3.new(4.6, 0.3, 0.8), at(CFrame.new(0, 0.2, -zz)), Color3.fromRGB(85, 60, 40), Enum.Material.Wood))
	end
	block(m, "OreCart", Vector3.new(3.6, 2.4, 4.4), at(CFrame.new(0, 2.1, -9)), Color3.fromRGB(70, 70, 75), Enum.Material.Metal)
	for i = 1, 5 do
		small(block(m, "Ore", Vector3.new(1.1, 1.1, 1.1), at(CFrame.new(rng:NextNumber(-1, 1), 3.4, -9 + rng:NextNumber(-1.4, 1.4))), Color3.fromRGB(160, 165, 175), Enum.Material.Slate, { Shape = Enum.PartType.Ball }))
	end
	for _, x in ipairs({ -5.5, 5.5 }) do
		local lantern = small(block(m, "Lantern", Vector3.new(0.7, 1, 0.7), at(CFrame.new(x, 9, -0.9)), Color3.fromRGB(255, 190, 100), Enum.Material.Neon))
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 180, 90)
		light.Range = 14
		light.Brightness = 1.2
		light.Parent = lantern
	end
end

local function rockArch(parent, x, z)
	local m = model(parent, "RockArch")
	local stone = Color3.fromRGB(190, 120, 80)
	block(m, "PillarL", Vector3.new(8, 26, 9), CFrame.new(x - 14, 13, z) * CFrame.Angles(0, 0, 0.08), stone, Enum.Material.Sandstone)
	block(m, "PillarR", Vector3.new(8, 24, 9), CFrame.new(x + 14, 12, z) * CFrame.Angles(0, 0, -0.08), stone, Enum.Material.Sandstone)
	block(m, "Span", Vector3.new(38, 7, 8), CFrame.new(x, 27, z) * CFrame.Angles(0, 0, 0.03), stone, Enum.Material.Sandstone)
end

local function well(parent, x, z)
	local m = model(parent, "Well")
	cylinder(m, "WellRing", 3, 5, upright(x, 1.5, z), Color3.fromRGB(150, 140, 125), Enum.Material.Cobblestone)
	cylinder(m, "WellWater", 0.2, 4.2, upright(x, 2.5, z), Color3.fromRGB(60, 100, 120), Enum.Material.Glass)
	for _, dx in ipairs({ -2.2, 2.2 }) do
		block(m, "Post", Vector3.new(0.5, 6, 0.5), CFrame.new(x + dx, 4, z), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Roof", Vector3.new(6, 0.5, 4), CFrame.new(x, 7.2, z), C.Roof, Enum.Material.WoodPlanks)
	small(block(m, "Bucket", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, 4.5, z), C.Wood, Enum.Material.Wood))
end

local function wantedBoard(parent, x, z, yaw)
	local m = model(parent, "WantedBoard")
	local board = block(m, "Board", Vector3.new(6, 4, 0.3), CFrame.new(x, 4, z) * CFrame.Angles(0, yaw, 0), C.Wood, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -2.6, 2.6 }) do
		block(m, "Leg", Vector3.new(0.4, 6, 0.4), CFrame.new(x, 3, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(dx, 0, 0.3), C.WoodDark, Enum.Material.Wood)
	end
	for i, text in ipairs({ "WANTED\nGYRO", "WANTED\nDIO", "REWARD\n$5000" }) do
		local poster = small(block(m, "Poster", Vector3.new(1.6, 2.2, 0.05), CFrame.new(x, 4.1, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(-2 + (i - 1) * 2, 0, -0.18), Color3.fromRGB(230, 210, 170), Enum.Material.Fabric))
		sign(poster, Enum.NormalId.Front, text, Color3.fromRGB(60, 30, 15), nil, Enum.Font.Fondamento)
	end
end

local function boardwalk(parent, x, z0, z1)
	block(parent, "Boardwalk", Vector3.new(5, 0.6, math.abs(z1 - z0)), CFrame.new(x, 0.3, (z0 + z1) / 2), C.WoodLight, Enum.Material.WoodPlanks)
end

local function scoreboard(parent, x, z, yaw)
	local m = model(parent, "Scoreboard")
	local board = block(m, "Board", Vector3.new(20, 10, 0.6), CFrame.new(x, 12, z) * CFrame.Angles(0, yaw, 0), Color3.fromRGB(30, 40, 30), Enum.Material.WoodPlanks)
	sign(board, Enum.NormalId.Front, "STAGE 1 — SAN DIEGO BEACH\n1. ???   2. ???   3. ???\n6,000 KM TO NEW YORK", Color3.fromRGB(240, 235, 200), nil, Enum.Font.Fondamento)
	for _, dx in ipairs({ -8, 8 }) do
		block(m, "Leg", Vector3.new(0.8, 12, 0.8), CFrame.new(x, 6, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(dx, 0, 0.6), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Trim", Vector3.new(21, 1, 1), CFrame.new(x, 17.4, z) * CFrame.Angles(0, yaw, 0), C.Gold, Enum.Material.Metal)
end

---------------------------------------------------------------------------
-- MAP UPGRADE: sections
---------------------------------------------------------------------------
local function buildLandforms()
	local terrain = workspace.Terrain
	local o = origin
	-- Rolling dunes in the open desert.
	for _ = 1, 45 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(230, 470)
		local p = Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist)
		local inTown = p.X > 170 and p.X < 470 and p.Z > -340 and p.Z < 140
		if not inTown then
			local r = rng:NextNumber(18, 45)
			terrain:FillBall(o + p - Vector3.new(0, r * 0.78, 0), r, Enum.Material.Sand)
		end
	end
	-- Layered mesas (stratified sandstone and rock).
	local mesas = { Vector3.new(-380, 0, 60), Vector3.new(-300, 0, -250), Vector3.new(120, 0, -430), Vector3.new(-120, 0, 400), Vector3.new(330, 0, 380), Vector3.new(-430, 0, 300) }
	for i, p in ipairs(mesas) do
		local radius = 30 + (i % 3) * 10
		local height = 0
		local layers = { Enum.Material.Sandstone, Enum.Material.Rock, Enum.Material.Sandstone, Enum.Material.Slate }
		for l = 1, 4 do
			local h = rng:NextNumber(10, 16)
			local r = radius * (1 - (l - 1) * 0.12)
			terrain:FillCylinder(CFrame.new(o + p + Vector3.new(0, height + h / 2, 0)), h, r, layers[l])
			height = height + h
		end
	end
	-- Oasis: pond, grass ring, palms.
	local oasis = Vector3.new(-280, 0, 200)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -0.5, 0)), 2, 34, Enum.Material.Grass)
	terrain:FillCylinder(CFrame.new(o + oasis + Vector3.new(0, -2, 0)), 4, 20, Enum.Material.Water)
	-- Mine hill.
	terrain:FillBall(o + Vector3.new(-360, -30, -380), 70, Enum.Material.Rock)
	-- Roads (hard-packed ground).
	terrain:FillBlock(CFrame.new(o + Vector3.new(350, -0.6, 0)), Vector3.new(180, 1.2, 16), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-140, -0.6, 150)), Vector3.new(280, 1.2, 14), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-170, -0.6, -340)) * CFrame.Angles(0, 0.75, 0), Vector3.new(14, 1.2, 240), Enum.Material.Ground)
	return oasis
end

local function buildUpgrades()
	local f = folder("Upgrades")
	local oasis = buildLandforms()

	-- Race grounds: stables, horses, pennants, lights, scoreboard, hay.
	stables(f, -80, 125, -math.pi / 2)
	for i = 0, 3 do
		horse(f, CFrame.new(26 + (i % 2) * 4, 0, 130 - i * 6) * CFrame.Angles(0, math.pi / 2 + rng:NextNumber(-0.3, 0.3), 0), HORSE_COATS[(i + 2) % #HORSE_COATS + 1])
	end
	for i = 0, 10 do
		local z = 120 - i * 32
		hangingLine(f, Vector3.new(-22, 14.5, z), Vector3.new(-22, 14.5, z - 32), 7, "pennants")
		hangingLine(f, Vector3.new(22, 13.5, z - 16), Vector3.new(22, 13.5, z - 48), 8, "lights")
	end
	hangingLine(f, Vector3.new(-16, 21, 110), Vector3.new(16, 21, 110), 10, "lights")
	scoreboard(f, 44, 118, -math.pi / 2)
	for i = 1, 10 do
		hayBale(f, rng:NextNumber(-18, -12) * (i % 2 == 0 and 1 or -1), 100 - i * 30, rng:NextNumber(0, 3))
	end

	-- Town extras: boardwalks, well, wanted board, water tower, windmill.
	boardwalk(f, 260 - 14.5, -110, 60)
	boardwalk(f, 260 + 14.5, -110, 60)
	well(f, 260, -70)
	wantedBoard(f, 248, 80, math.pi / 2)
	waterTower(f, 300, 70)
	windmill(f, 315, 115)

	-- Railway, station and steam train.
	railway(f, 440, -600, 600)
	station(f, 432, 0)
	locomotive(f, 440, -20)
	waterTower(f, 420, 50)

	-- Telegraph line: race start -> town -> station.
	local poles = {}
	for x = 30, 250, 40 do
		table.insert(poles, Vector3.new(x, 0, 92))
	end
	for x = 290, 410, 40 do
		table.insert(poles, Vector3.new(x, 0, -10))
	end
	telegraphLine(f, poles)

	-- Oasis palms, mine, rock arch, desert details.
	for i = 1, 9 do
		local angle = i / 9 * math.pi * 2
		palm(f, oasis.X + math.cos(angle) * rng:NextNumber(23, 30), oasis.Z + math.sin(angle) * rng:NextNumber(23, 30))
	end
	mine(f, Vector3.new(-360, 0, -380))
	rockArch(f, -150, -440)
	for _ = 1, 22 do
		local x, z = rng:NextNumber(-460, 460), rng:NextNumber(-460, 460)
		if math.abs(x) > 140 and not (x > 170 and x < 470) then
			if rng:NextNumber() < 0.5 then
				deadTree(f, x, z)
			else
				skull(f, x, z)
			end
		end
	end
	-- Wrecked wagon out in the desert.
	wagon(f, -200, -120, 0.7)
end

---------------------------------------------------------------------------
-- NEW PLACES: river + waterfall, covered bridge, railway trestle,
-- gold-panning camp, ghost town, horse ranch, Fort Dust, signposts
---------------------------------------------------------------------------
local RIVER_Z = 290
local function riverZ(x)
	return RIVER_Z + math.sin(x / 90) * 18
end

-- Clear dunes/rocks above ground level so a place sits on flat sand.
local function flatten(x, z, radius)
	local terrain = workspace.Terrain
	terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, 20, z)), 40, radius, Enum.Material.Air)
	terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, -0.5, z)), 1, radius, Enum.Material.Sand)
end

local function road(x, z, sizeX, sizeZ, yaw)
	workspace.Terrain:FillBlock(CFrame.new(origin + Vector3.new(x, -0.6, z)) * CFrame.Angles(0, yaw or 0, 0), Vector3.new(sizeX, 1.2, sizeZ), Enum.Material.Ground)
end

local function placeSign(parent, text, x, z, yaw)
	local m = model(parent, "PlaceSign")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw or 0, 0)
	for _, dx in ipairs({ -4.5, 4.5 }) do
		block(m, "Post", Vector3.new(0.7, 9, 0.7), base * CFrame.new(dx, 4.5, 0), C.WoodDark, Enum.Material.Wood)
	end
	local board = block(m, "Board", Vector3.new(11, 3.2, 0.4), base * CFrame.new(0, 7, 0), C.Wood, Enum.Material.WoodPlanks)
	sign(board, Enum.NormalId.Front, text, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	sign(board, Enum.NormalId.Back, text, Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	return m
end

local function lanternPost(parent, x, z, y)
	y = y or 0
	block(parent, "LanternPost", Vector3.new(0.5, 7, 0.5), CFrame.new(x, y + 3.5, z), C.WoodDark, Enum.Material.Wood)
	local lantern = small(block(parent, "Lantern", Vector3.new(0.8, 1.1, 0.8), CFrame.new(x, y + 7.4, z), Color3.fromRGB(255, 190, 100), Enum.Material.Neon))
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 180, 90)
	light.Range = 16
	light.Brightness = 1
	light.Parent = lantern
end

local function barrel(parent, x, z, y)
	return cylinder(parent, "Barrel", 2.6, 2, upright(x, (y or 0) + 1.3, z), C.Wood, Enum.Material.Wood)
end

local function crate(parent, x, z, y, s)
	s = s or 2.4
	return block(parent, "Crate", Vector3.new(s, s, s), CFrame.new(x, (y or 0) + s / 2, z) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), C.WoodLight, Enum.Material.WoodPlanks)
end

-- A black-and-white cow.
local function cow(parent, cf)
	local m = model(parent, "Cow")
	local white, black = Color3.fromRGB(235, 232, 225), Color3.fromRGB(35, 32, 30)
	local function at(o)
		return cf * o
	end
	ellipsoid(m, "Body", Vector3.new(2.8, 2.6, 5), at(CFrame.new(0, 3.4, 0)), white)
	for i = 1, 3 do
		small(ellipsoid(m, "Spot", Vector3.new(1.4, 1.2, 1.6), at(CFrame.new((i % 2 == 0 and 1 or -1) * 0.9, 3.7 + (i - 2) * 0.2, (i - 2) * 1.4)), black))
	end
	ellipsoid(m, "Head", Vector3.new(1.3, 1.4, 2), at(CFrame.new(0, 4.2, -3.1) * CFrame.Angles(0.3, 0, 0)), black)
	ellipsoid(m, "Muzzle", Vector3.new(1.1, 0.8, 0.8), at(CFrame.new(0, 3.7, -3.9)), Color3.fromRGB(220, 170, 160))
	for _, side in ipairs({ -1, 1 }) do
		small(block(m, "Horn", Vector3.new(0.6, 0.18, 0.18), at(CFrame.new(side * 0.8, 5, -2.9) * CFrame.Angles(0, 0, side * 0.4)), Color3.fromRGB(230, 220, 190)))
	end
	for _, x in ipairs({ -0.8, 0.8 }) do
		for _, z in ipairs({ -1.6, 1.6 }) do
			block(m, "Leg", Vector3.new(0.55, 2.2, 0.55), at(CFrame.new(x, 1.1, z)), white)
		end
	end
	small(block(m, "Tail", Vector3.new(0.2, 2, 0.2), at(CFrame.new(0, 3, 2.6) * CFrame.Angles(0.2, 0, 0)), black))
	return m
end

-- Round fence (corral).
local function corral(parent, cx, cz, radius, gapAngle)
	local posts = math.floor(radius * 2 * math.pi / 7)
	for i = 0, posts - 1 do
		local a0 = i / posts * math.pi * 2
		local a1 = (i + 1) / posts * math.pi * 2
		local skip = gapAngle and math.abs(((a0 - gapAngle + math.pi) % (2 * math.pi)) - math.pi) < 0.25
		local p0 = Vector3.new(cx + math.cos(a0) * radius, 0, cz + math.sin(a0) * radius)
		local p1 = Vector3.new(cx + math.cos(a1) * radius, 0, cz + math.sin(a1) * radius)
		block(parent, "CorralPost", Vector3.new(0.6, 4, 0.6), CFrame.new(p0.X, 2, p0.Z), C.WoodDark, Enum.Material.Wood)
		if not skip then
			local mid = (p0 + p1) / 2
			for _, y in ipairs({ 1.5, 3.1 }) do
				block(parent, "CorralRail", Vector3.new(0.3, 0.35, (p1 - p0).Magnitude + 0.4), CFrame.lookAt(Vector3.new(mid.X, y, mid.Z), Vector3.new(p1.X, y, p1.Z)), C.WoodLight, Enum.Material.Wood)
			end
		end
	end
end

local function buildRiver(f)
	local terrain = workspace.Terrain
	local o = origin
	-- Carve the riverbed, then fill it with water, from the mesa waterfall to the mountains.
	for x = -380, 560, 12 do
		local z = riverZ(x)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, 6, z)), Vector3.new(16, 26, 30), Enum.Material.Air)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -9, z)), Vector3.new(16, 4, 30), Enum.Material.Mud)
		terrain:FillBlock(CFrame.new(o + Vector3.new(x, -5, z)), Vector3.new(16, 4, 26), Enum.Material.Water)
		-- Muddy banks with reeds of grass.
		for _, side in ipairs({ -1, 1 }) do
			terrain:FillBlock(CFrame.new(o + Vector3.new(x, -0.6, z + side * 17)), Vector3.new(14, 1.2, 4), Enum.Material.Mud)
			if rng:NextNumber() < 0.35 then
				terrain:FillCylinder(CFrame.new(o + Vector3.new(x + rng:NextNumber(-5, 5), -0.5, z + side * rng:NextNumber(19, 24))), 1, rng:NextNumber(3, 6), Enum.Material.Grass)
			end
		end
	end
	-- Waterfall pouring off the mesa into the river.
	local wz = riverZ(-380)
	-- Rock cliff on the mesa's edge for the water to pour down.
	terrain:FillBlock(CFrame.new(o + Vector3.new(-412, 23, wz)), Vector3.new(24, 48, 30), Enum.Material.Rock)
	terrain:FillBlock(CFrame.new(o + Vector3.new(-412, 47.5, wz)), Vector3.new(24, 1, 10), Enum.Material.Water)
	local fall = model(f, "Waterfall")
	block(fall, "Fall", Vector3.new(2, 50, 10), CFrame.new(-399, 23, wz), Color3.fromRGB(110, 175, 210), Enum.Material.Glass, { Transparency = 0.25, CanCollide = false })
	block(fall, "FallFoam", Vector3.new(1, 50, 6), CFrame.new(-397.6, 23, wz), Color3.fromRGB(230, 245, 255), Enum.Material.SmoothPlastic, { Transparency = 0.45, CanCollide = false })
	local pool = block(fall, "Mist", Vector3.new(10, 3, 18), CFrame.new(-388, -2, wz), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false })
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
	mist.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 8) })
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	mist.Lifetime = NumberRange.new(1.5, 2.5)
	mist.Speed = NumberRange.new(2, 5)
	mist.Rate = 12
	mist.Parent = pool
	terrain:FillBall(o + Vector3.new(-388, -6, wz), 12, Enum.Material.Water)
	placeSign(f, "RATTLESNAKE RIVER", -350, wz - 26, 0)
end

local function coveredBridge(f, x)
	local m = model(f, "CoveredBridge")
	local z = riverZ(x)
	local length, width = 48, 12
	local red = Color3.fromRGB(150, 50, 40)
	block(m, "Deck", Vector3.new(width, 1, length), CFrame.new(x, 0.9, z), C.WoodLight, Enum.Material.WoodPlanks)
	for _, side in ipairs({ -1, 1 }) do
		-- Side walls with a window strip.
		block(m, "WallLow", Vector3.new(0.6, 3.5, length), CFrame.new(x + side * width / 2, 3.15, z), red, Enum.Material.WoodPlanks)
		block(m, "WallHigh", Vector3.new(0.6, 2.5, length), CFrame.new(x + side * width / 2, 8.3, z), red, Enum.Material.WoodPlanks)
		for zz = -length / 2, length / 2, 6 do
			block(m, "WallPost", Vector3.new(0.7, 9.6, 0.7), CFrame.new(x + side * width / 2, 5.6, z + zz), C.WoodDark, Enum.Material.Wood)
		end
		-- Gable roof.
		block(m, "Roof", Vector3.new(width * 0.62, 0.6, length + 2), CFrame.new(x + side * width * 0.26, 11.6, z) * CFrame.Angles(0, 0, side * -0.5), C.Roof, Enum.Material.WoodPlanks)
		-- Stone piers in the river.
		block(m, "Pier", Vector3.new(4, 10, 4), CFrame.new(x + side * 4, -4.5, z), Color3.fromRGB(140, 130, 120), Enum.Material.Cobblestone)
	end
	for _, end_ in ipairs({ -1, 1 }) do
		local gable = block(m, "Gable", Vector3.new(width, 2.4, 0.5), CFrame.new(x, 10.8, z + end_ * length / 2), red, Enum.Material.WoodPlanks)
		if end_ == -1 then
			sign(gable, Enum.NormalId.Front, "RIVER CROSSING", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
		end
		-- Ramps down to the road.
		block(m, "Ramp", Vector3.new(width, 0.8, 8), CFrame.new(x, 0.45, z + end_ * (length / 2 + 3.6)) * CFrame.Angles(end_ * 0.12, 0, 0), C.WoodLight, Enum.Material.WoodPlanks)
	end
	lanternPost(m, x - width / 2 - 1.5, z - length / 2 - 2)
	lanternPost(m, x + width / 2 + 1.5, z + length / 2 + 2)
end

local function railwayTrestle(f, x)
	local m = model(f, "RailwayTrestle")
	local z = riverZ(x)
	block(m, "TrestleDeck", Vector3.new(8, 0.6, 36), CFrame.new(x, -0.3, z), C.WoodDark, Enum.Material.WoodPlanks)
	for zz = -15, 15, 6 do
		for _, dx in ipairs({ -3, 3 }) do
			block(m, "TrestleLeg", Vector3.new(0.8, 10, 0.8), CFrame.new(x + dx, -5, z + zz) * CFrame.Angles(0, 0, dx > 0 and -0.12 or 0.12), C.WoodDark, Enum.Material.Wood)
		end
		block(m, "Brace", Vector3.new(0.4, 0.4, 8.6), CFrame.new(x, -4.5, z + zz) * CFrame.Angles(0, math.pi / 2, 0.8), C.Wood, Enum.Material.Wood)
		block(m, "Brace", Vector3.new(0.4, 0.4, 8.6), CFrame.new(x, -4.5, z + zz) * CFrame.Angles(0, math.pi / 2, -0.8), C.Wood, Enum.Material.Wood)
	end
end

local function goldCamp(f, x)
	local m = model(f, "GoldPanningCamp")
	local z = riverZ(x) - 26 -- south bank
	tent(m, x - 12, z - 8, 0.3, 0.9)
	tent(m, x + 10, z - 10, -0.4, 1)
	-- Sluice box running down into the river.
	block(m, "Sluice", Vector3.new(2.4, 1, 18), CFrame.new(x, 1.6, z + 10) * CFrame.Angles(-0.14, 0, 0), C.Wood, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -1.3, 1.3 }) do
		block(m, "SluiceSide", Vector3.new(0.3, 1.4, 18), CFrame.new(x + dx, 2.1, z + 10) * CFrame.Angles(-0.14, 0, 0), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "SluiceWater", Vector3.new(2, 0.2, 17), CFrame.new(x, 2.15, z + 10) * CFrame.Angles(-0.14, 0, 0), Color3.fromRGB(100, 160, 190), Enum.Material.Glass, { Transparency = 0.3, CanCollide = false })
	for i = 1, 3 do
		small(cylinder(m, "GoldPan", 0.25, 2, CFrame.new(x - 5 + i * 2.2, 0.2, z + 4) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(120, 110, 100), Enum.Material.Metal))
	end
	for i = 1, 6 do
		small(block(m, "Nugget", Vector3.new(0.5, 0.4, 0.5), CFrame.new(x - 6 + rng:NextNumber(0, 6), 0.3, z + 3.5 + rng:NextNumber(-0.5, 0.5)), C.Gold, Enum.Material.Metal, { Shape = Enum.PartType.Ball }))
	end
	block(m, "Campfire", Vector3.new(2.4, 0.4, 2.4), CFrame.new(x - 1, 0.2, z - 14), Color3.fromRGB(60, 40, 30), Enum.Material.Slate)
	local fire = small(block(m, "Fire", Vector3.new(1, 1, 1), CFrame.new(x - 1, 0.9, z - 14), Color3.fromRGB(255, 140, 40), Enum.Material.Neon, { Transparency = 0.3, CanCollide = false }))
	local flame = Instance.new("Fire")
	flame.Size = 4
	flame.Heat = 6
	flame.Parent = fire
	barrel(m, x + 4, z - 16)
	crate(m, x + 6.5, z - 15)
	placeSign(m, "GOLD CLAIM · NO JUMPERS", x - 22, z, math.pi / 2)
end

-- A ruined, weathered building for the ghost town.
local function ruin(parent, name, cf, width, depth, height, lean)
	local m = model(parent, name:gsub(" ", ""))
	local grey = Color3.fromRGB(128 + rng:NextInteger(-12, 12), 116, 100)
	local function at(o)
		return cf * o
	end
	-- Walls (one missing side wall, broken back wall).
	block(m, "BackWall", Vector3.new(width, height * 0.7, 1), at(CFrame.new(0, height * 0.35, depth)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWall", Vector3.new(1, height, depth), at(CFrame.new(-width / 2, height / 2, depth / 2)), grey, Enum.Material.WoodPlanks)
	block(m, "SideWallStub", Vector3.new(1, height * 0.4, depth * 0.5), at(CFrame.new(width / 2, height * 0.2, depth * 0.75)), grey, Enum.Material.WoodPlanks)
	-- Leaning false front with a faded sign.
	local front = block(m, "FalseFront", Vector3.new(width + 1, height + 5, 1), at(CFrame.new(0, (height + 5) / 2, -0.5) * CFrame.Angles(lean or 0.06, 0, (lean or 0.06) * 0.5)), grey, Enum.Material.WoodPlanks)
	local board = block(m, "SignBoard", Vector3.new(width - 2, 3, 0.3), at(CFrame.new(0.4, height + 1.8, -1.2) * CFrame.Angles(lean or 0.06, 0, 0.12)), Color3.fromRGB(90, 76, 62), Enum.Material.Wood)
	sign(board, Enum.NormalId.Front, name, Color3.fromRGB(200, 185, 160), nil, Enum.Font.Fondamento)
	-- Boarded-up door and windows.
	block(m, "Doorway", Vector3.new(3.2, 6.5, 0.3), at(CFrame.new(0, 3.25, -1.1)), Color3.fromRGB(20, 16, 14), Enum.Material.SmoothPlastic)
	for i = -1, 1 do
		block(m, "Board", Vector3.new(4, 0.5, 0.2), at(CFrame.new(0, 3 + i * 1.6, -1.3) * CFrame.Angles(0, 0, i * 0.2)), Color3.fromRGB(110, 92, 70), Enum.Material.Wood)
	end
	-- Collapsed roof: a few planks resting at angles, the rest on the floor.
	for i = 1, 4 do
		block(m, "RoofPlank", Vector3.new(width * 0.5, 0.4, 2), at(CFrame.new(rng:NextNumber(-width / 4, width / 4), height - i * 0.8, depth * i / 5) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.6, 0.6))), C.WoodDark, Enum.Material.WoodPlanks)
	end
	for _ = 1, 3 do
		block(m, "Rubble", Vector3.new(rng:NextNumber(1, 3), 0.5, rng:NextNumber(2, 5)), at(CFrame.new(rng:NextNumber(-width / 3, width / 3), 0.25, depth * rng:NextNumber(0.2, 0.8)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)), grey, Enum.Material.WoodPlanks)
	end
	return m
end

local function ghostTown(f, cx, cz)
	local m = model(f, "GhostTown")
	local names = { "SALOON", "ASSAY OFFICE", "DRY GOODS", "UNDERTAKER", "HOTEL" }
	for i, name in ipairs(names) do
		local side = (i % 2 == 1) and -1 or 1
		local z = cz + 40 - (i - 1) * 20
		local cf = CFrame.new(cx + side * 20, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		ruin(m, name, cf, 16, 18, 13, rng:NextNumber(0.03, 0.12) * (i % 2 == 0 and -1 or 1))
	end
	-- Broken water tower lying on its side.
	cylinder(m, "FallenTank", 10, 8, CFrame.new(cx + 6, 3.5, cz - 52) * CFrame.Angles(0, 0.6, 0.15), C.WoodDark, Enum.Material.WoodPlanks)
	-- Graveyard with crosses.
	local gx, gz = cx - 52, cz - 30
	for i = 0, 8 do
		local x = gx + (i % 3) * 6 + rng:NextNumber(-1, 1)
		local z = gz + math.floor(i / 3) * 7
		local tilt = rng:NextNumber(-0.25, 0.25)
		block(m, "CrossPost", Vector3.new(0.5, 4, 0.5), CFrame.new(x, 1.8, z) * CFrame.Angles(0, 0, tilt), C.WoodDark, Enum.Material.Wood)
		block(m, "CrossBar", Vector3.new(2.2, 0.45, 0.5), CFrame.new(x, 2.8, z) * CFrame.Angles(0, 0, tilt), C.WoodDark, Enum.Material.Wood)
		block(m, "Mound", Vector3.new(2.4, 0.6, 4), CFrame.new(x, 0.2, z + 2.4), Color3.fromRGB(150, 120, 90), Enum.Material.Ground)
	end
	fenceLine(m, gx - 4, gz - 4, gz + 22)
	-- Abandoned wagon and barrels in the street.
	wagon(m, cx - 4, cz + 8, 2.6)
	barrel(m, cx + 8, cz - 10)
	barrel(m, cx + 9.5, cz - 12)
	placeSign(m, "DUSTWATER · POP. 0", cx, cz + 64, 0)
end

local function ranch(f, cx, cz)
	local m = model(f, "HorseRanch")
	local red = Color3.fromRGB(160, 46, 38)
	-- Barn with a two-slope (gambrel) roof and big doors.
	local bx, bz = cx + 34, cz + 8
	block(m, "BarnBody", Vector3.new(26, 16, 32), CFrame.new(bx, 8, bz), red, Enum.Material.WoodPlanks)
	for _, side in ipairs({ -1, 1 }) do
		block(m, "BarnRoofLow", Vector3.new(9, 0.8, 34), CFrame.new(bx + side * 10.5, 18.5, bz) * CFrame.Angles(0, 0, side * -1), C.Roof, Enum.Material.WoodPlanks)
		block(m, "BarnRoofHigh", Vector3.new(9, 0.8, 34), CFrame.new(bx + side * 4.4, 23.4, bz) * CFrame.Angles(0, 0, side * -0.35), C.Roof, Enum.Material.WoodPlanks)
	end
	block(m, "BarnDoor", Vector3.new(10, 11, 0.4), CFrame.new(bx, 5.5, bz - 16.1), C.WoodDark, Enum.Material.WoodPlanks)
	for _, ang in ipairs({ 0.75, -0.75 }) do
		block(m, "DoorX", Vector3.new(0.6, 14, 0.2), CFrame.new(bx, 5.5, bz - 16.4) * CFrame.Angles(0, 0, ang), C.White, Enum.Material.Wood)
	end
	local loft = block(m, "LoftSign", Vector3.new(12, 2.6, 0.3), CFrame.new(bx, 14, bz - 16.2), C.White, Enum.Material.Wood)
	sign(loft, Enum.NormalId.Front, "LUCKY HORSESHOE RANCH", red, nil, Enum.Font.Fondamento)
	for i = 1, 6 do
		hayBale(m, bx - 18 + (i % 3) * 3.2, bz - 6 + math.floor(i / 4) * 2.6, math.pi / 2)
	end
	-- Ranch house with a porch.
	westernBuilding(m, "RANCH HOUSE", CFrame.new(cx - 30, 0, cz - 4), 18, 16, 10, C.WoodLight)
	-- Corral with horses.
	local kx, kz = cx, cz + 34
	corral(m, kx, kz, 16, -math.pi / 2)
	for i = 1, 3 do
		horse(m, CFrame.new(kx + rng:NextNumber(-8, 8), 0, kz + rng:NextNumber(-6, 8)) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0), HORSE_COATS[i])
	end
	block(m, "Trough", Vector3.new(2.4, 1.6, 7), CFrame.new(kx + 11, 0.8, kz), C.Wood, Enum.Material.WoodPlanks)
	block(m, "TroughWater", Vector3.new(2, 0.2, 6.6), CFrame.new(kx + 11, 1.55, kz), Color3.fromRGB(80, 130, 160), Enum.Material.Glass, { Transparency = 0.2 })
	-- Cows grazing beside the barn.
	for i = 1, 4 do
		cow(m, CFrame.new(bx + 22 + rng:NextNumber(-4, 6), 0, bz - 12 + i * 8) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0))
	end
	fenceLine(m, bx + 32, bz - 20, bz + 30)
	windmill(m, cx - 10, cz + 4)
	placeSign(m, "LUCKY HORSESHOE RANCH", cx - 8, cz - 40, 0)
end

local function fort(f, cx, cz)
	local m = model(f, "FortDust")
	local half = 30
	local log = Color3.fromRGB(110, 78, 50)
	-- Palisade walls of sharpened logs; the gate opens north toward the church.
	for _, wall in ipairs({ { 0, -half, "X" }, { 0, half, "X" }, { -half, 0, "Z" }, { half, 0, "Z" } }) do
		for t = -half, half, 2.2 do
			local x = wall[3] == "X" and cx + t or cx + wall[1]
			local z = wall[3] == "X" and cz + wall[2] or cz + t
			local isGate = wall[3] == "X" and wall[2] > 0 and math.abs(t) < 6
			if not isGate then
				local h = 13 + rng:NextNumber(-0.6, 0.6)
				cylinder(m, "Log", h, 2, upright(x, h / 2, z), log, Enum.Material.Wood)
				small(block(m, "LogTip", Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, h + 0.4, z) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), log, Enum.Material.Wood))
			end
		end
	end
	-- Walkway along the inside of the walls.
	for _, wall in ipairs({ { 0, -half + 2.5, 2 * half, 3 }, { 0, half - 2.5, 2 * half, 3 }, { -half + 2.5, 0, 3, 2 * half }, { half - 2.5, 0, 3, 2 * half } }) do
		block(m, "Walkway", Vector3.new(wall[3], 0.6, wall[4]), CFrame.new(cx + wall[1], 8.5, cz + wall[2]), C.WoodLight, Enum.Material.WoodPlanks)
	end
	-- Gate doors (open) and a sign above.
	for _, side in ipairs({ -1, 1 }) do
		block(m, "GateDoor", Vector3.new(6, 12, 0.8), CFrame.new(cx + side * 9, 6, cz + half + 3) * CFrame.Angles(0, side * 1.1, 0), C.WoodDark, Enum.Material.WoodPlanks)
	end
	local gateSign = block(m, "GateSign", Vector3.new(14, 3, 0.5), CFrame.new(cx, 15, cz + half + 0.5), C.WoodDark, Enum.Material.Wood)
	sign(gateSign, Enum.NormalId.Back, "FORT DUST", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	-- Corner watchtowers.
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local tx, tz = cx + sx * half, cz + sz * half
			for _, lx in ipairs({ -2.5, 2.5 }) do
				for _, lz in ipairs({ -2.5, 2.5 }) do
					block(m, "TowerLeg", Vector3.new(0.8, 18, 0.8), CFrame.new(tx + lx, 9, tz + lz), C.WoodDark, Enum.Material.Wood)
				end
			end
			block(m, "TowerFloor", Vector3.new(7, 0.6, 7), CFrame.new(tx, 16, tz), C.WoodLight, Enum.Material.WoodPlanks)
			block(m, "TowerRail", Vector3.new(7, 2, 0.4), CFrame.new(tx, 17.3, tz - 3.3), C.Wood, Enum.Material.WoodPlanks)
			block(m, "TowerRail", Vector3.new(7, 2, 0.4), CFrame.new(tx, 17.3, tz + 3.3), C.Wood, Enum.Material.WoodPlanks)
			block(m, "TowerRoof", Vector3.new(8, 0.6, 8), CFrame.new(tx, 21, tz), C.Roof, Enum.Material.WoodPlanks)
		end
	end
	-- Inside: barracks, flag, cannons, supplies.
	westernBuilding(m, "BARRACKS", CFrame.new(cx, 0, cz - 10), 22, 14, 10, C.Wood)
	flag(m, cx + 14, cz + 12, 22, FLAG_PALETTES[2], 0)
	for _, side in ipairs({ -1, 1 }) do
		local x, z = cx + side * 12, cz + 18
		cylinder(m, "CannonBarrel", 6, 1.4, CFrame.new(x, 2.3, z) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.15), Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
		for _, dx in ipairs({ -1, 1 }) do
			cylinder(m, "CannonWheel", 0.5, 3, CFrame.new(x + dx * 1.2, 1.5, z + 0.5), C.WoodDark, Enum.Material.Wood)
		end
		for k = 1, 3 do
			small(block(m, "Cannonball", Vector3.new(1, 1, 1), CFrame.new(x + side * 3, 0.5, z - 1 + k * 1.1), Color3.fromRGB(30, 30, 30), Enum.Material.Metal, { Shape = Enum.PartType.Ball }))
		end
	end
	for i = 1, 5 do
		crate(m, cx - 22 + rng:NextNumber(-2, 2), cz + 14 + i * 2.6)
	end
	barrel(m, cx + 22, cz + 18)
	barrel(m, cx + 22, cz + 21)
	lanternPost(m, cx - 7, cz + half + 3)
	lanternPost(m, cx + 7, cz + half + 3)
end

-- Signpost at the race start pointing to every place on the map.
local function crossroads(f, x, z)
	local m = model(f, "Signpost")
	block(m, "Post", Vector3.new(0.8, 14, 0.8), CFrame.new(x, 7, z), C.WoodDark, Enum.Material.Wood)
	local signs = {
		{ "RIVER & BRIDGE", 0, 0 },
		{ "RANCH", 0.5, 1 },
		{ "TOWN · STATION", math.pi / 2, 2 },
		{ "FORT DUST", math.pi, 3 },
		{ "GHOST TOWN", -math.pi / 2 - 0.2, 4 },
		{ "OASIS · MINE", -math.pi / 2 + 0.5, 5 },
	}
	for _, def in ipairs(signs) do
		-- Arrow board pointing along its yaw (0 = north / +Z).
		local cf = CFrame.new(x, 12.5 - def[3] * 1.5, z) * CFrame.Angles(0, -def[2] + math.pi / 2, 0) * CFrame.new(3.2, 0, 0)
		local board = block(m, "Arrow", Vector3.new(6, 1.2, 0.3), cf, C.WoodLight, Enum.Material.WoodPlanks)
		sign(board, Enum.NormalId.Front, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
		sign(board, Enum.NormalId.Back, def[1], Color3.fromRGB(50, 30, 15), nil, Enum.Font.Fondamento)
	end
end

local function buildNewPlaces()
	local f = folder("NewPlaces")
	-- Flat ground for each place first.
	flatten(140, 220, 75) -- ranch
	flatten(10, -410, 50) -- fort
	flatten(-170, -40, 70) -- ghost town
	flatten(-200, riverZ(-200) - 30, 30) -- gold camp
	buildRiver(f)
	coveredBridge(f, 0)
	railwayTrestle(f, 440)
	goldCamp(f, -200)
	ghostTown(f, -170, -40)
	ranch(f, 140, 215)
	fort(f, 10, -410)
	crossroads(f, 30, 140)
	-- Roads linking them up.
	road(0, 210, 14, 100) -- race start -> bridge
	road(0, riverZ(0) + 60, 14, 70) -- across the bridge, north
	road(140, 150, 12, 100) -- town road -> ranch
	road(-170, -40, 14, 150) -- ghost town main street
	road(-170, 92, 14, 116) -- ghost town -> west road
	road(5, -335, 12, 90) -- church -> fort
	road(-200, riverZ(-200) - 60, 12, 70) -- west road -> gold camp
end

---------------------------------------------------------------------------
-- DETAIL PASS: desert flora and clutter in the open ground, more life at
-- the race grounds and the camp, terrain variety. Small props don't
-- collide or cast shadows so they cost very little.
---------------------------------------------------------------------------
local D = {
	Sage = Color3.fromRGB(128, 138, 100),
	SageDark = Color3.fromRGB(100, 112, 80),
	Straw = Color3.fromRGB(214, 190, 120),
	Pad = Color3.fromRGB(96, 138, 70),
	Fruit = Color3.fromRGB(200, 60, 100),
	Bark = Color3.fromRGB(110, 92, 70),
	Spike = Color3.fromRGB(120, 140, 70),
	Bone = Color3.fromRGB(236, 228, 210),
	Rock = Color3.fromRGB(176, 128, 96),
	RockDark = Color3.fromRGB(140, 98, 72),
	Grey = Color3.fromRGB(150, 146, 140),
}

local function decor(p)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

-- Where things already stand (cells of 8 studs), so scattered detail
-- only goes in open ground: never on a building, road or the river.
local CELL = 8
local occupied = {}
local function markCircle(x, z, r)
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do
		for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
			occupied[cx .. "," .. cz] = true
		end
	end
end
local function markRect(x, z, sx, sz)
	markCircle(x, z, math.max(sx, sz) / 2) -- (generous: a square around it)
end
local function isFree(x, z, r)
	if math.abs(z - riverZ(x)) < 26 + r and x > -400 and x < 580 then
		return false
	end
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do
		for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
			if occupied[cx .. "," .. cz] then
				return false
			end
		end
	end
	return true
end
local function mapOccupied()
	occupied = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			local p = d.Position - origin
			local size = d.Size
			markCircle(p.X, p.Z, math.max(size.X, size.Z) / 2 + 4)
		end
	end
	-- Roads, the track and the town street (terrain, not parts).
	markRect(0, -50, 40, 440)
	markRect(260, -40, 44, 260)
	markRect(130, 100, 270, 26)
	markRect(0, 210, 24, 110)
	markRect(140, 150, 22, 110)
	markRect(-170, -40, 24, 160)
	markRect(-170, 92, 24, 126)
	markRect(5, -335, 22, 100)
	-- Keep the spawn and the arena round it clear.
	markCircle(0, 150, 30)
end

-- n tries at a random open spot inside the map; calls fn(x, z) for each.
local function scatter(n, radius, fn)
	local placed, tries = 0, 0
	while placed < n and tries < n * 12 do
		tries = tries + 1
		local x, z = rng:NextNumber(-470, 470), rng:NextNumber(-470, 470)
		if isFree(x, z, radius) then
			markCircle(x, z, radius)
			fn(x, z)
			placed = placed + 1
		end
	end
	return placed
end

local function sagebrush(parent, x, z)
	local m = model(parent, "Sagebrush")
	for i = 1, 3 do
		local s = rng:NextNumber(1.2, 2.2)
		decor(block(m, "Leaves", Vector3.new(s * 1.2, s * 0.8, s), CFrame.new(x + rng:NextNumber(-0.8, 0.8), s * 0.35, z + rng:NextNumber(-0.8, 0.8)) * CFrame.Angles(0, rng:NextNumber(0, 3), rng:NextNumber(-0.2, 0.2)), i % 2 == 0 and D.Sage or D.SageDark, Enum.Material.Grass))
	end
end

local function grassTuft(parent, x, z)
	local m = model(parent, "GrassTuft")
	for i = 1, 4 do
		local a = i / 4 * math.pi * 2
		decor(block(m, "Blade", Vector3.new(0.18, rng:NextNumber(0.9, 1.6), 0.18), CFrame.new(x + math.cos(a) * 0.25, 0.55, z + math.sin(a) * 0.25) * CFrame.Angles(math.sin(a) * 0.35, 0, -math.cos(a) * 0.35), D.Straw, Enum.Material.Grass))
	end
end

local function pricklyPear(parent, x, z)
	local m = model(parent, "PricklyPear")
	local pads = {
		{ 0, 0.8, 0, 0 }, { -0.7, 1.7, 0.1, 0.4 }, { 0.7, 1.6, -0.1, -0.35 }, { 0.2, 2.6, 0, 0.15 },
	}
	for i, pd in ipairs(pads) do
		local cf = CFrame.new(x + pd[1], pd[2], z + pd[3]) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), pd[4])
		block(m, "Pad", Vector3.new(1.2, 1.4, 0.35), cf, D.Pad, Enum.Material.Grass)
		if i > 1 then
			decor(block(m, "Fruit", Vector3.new(0.3, 0.3, 0.3), cf * CFrame.new(0.3, 0.75, 0), D.Fruit, Enum.Material.SmoothPlastic))
		end
	end
end

local function spikyTuft(parent, cf)
	for _, a in ipairs({ 0, math.pi / 4 }) do
		decor(block(parent, "Spikes", Vector3.new(1.6, 0.25, 0.25), cf * CFrame.Angles(0, a, math.pi / 4), D.Spike, Enum.Material.Grass))
		decor(block(parent, "Spikes", Vector3.new(0.25, 1.6, 0.25), cf * CFrame.Angles(a, 0, 0), D.Spike, Enum.Material.Grass))
	end
end

local function joshuaTree(parent, x, z)
	local m = model(parent, "JoshuaTree")
	local h = rng:NextNumber(7, 10)
	block(m, "Trunk", Vector3.new(1.1, h, 1.1), CFrame.new(x, h / 2, z), D.Bark, Enum.Material.Wood)
	for i = 1, rng:NextInteger(2, 3) do
		local a = i / 3 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local len = rng:NextNumber(2.5, 4)
		local base = CFrame.new(x, h * rng:NextNumber(0.6, 0.9), z) * CFrame.Angles(0, a, 0) * CFrame.Angles(0, 0, 0.8)
		block(m, "Arm", Vector3.new(0.7, len, 0.7), base * CFrame.new(0, len / 2, 0), D.Bark, Enum.Material.Wood)
		spikyTuft(m, base * CFrame.new(0, len + 0.4, 0))
	end
	spikyTuft(m, CFrame.new(x, h + 0.5, z))
end

local function boulders(parent, x, z)
	local m = model(parent, "Boulders")
	for i = 1, rng:NextInteger(2, 4) do
		local s = rng:NextNumber(2, 5.5)
		block(m, "Boulder", Vector3.new(s * rng:NextNumber(0.9, 1.4), s * 0.8, s), CFrame.new(x + rng:NextNumber(-3, 3), s * 0.3, z + rng:NextNumber(-3, 3)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 3), rng:NextNumber(-0.3, 0.3)), i % 2 == 0 and D.Rock or D.RockDark, Enum.Material.Sandstone)
	end
end

local function hoodoo(parent, x, z)
	local m = model(parent, "Hoodoo")
	local y = 0
	local w = rng:NextNumber(5, 7)
	for i = 1, 4 do
		local h = rng:NextNumber(3, 5)
		block(m, "Layer", Vector3.new(w, h, w * 0.9), CFrame.new(x + rng:NextNumber(-0.4, 0.4), y + h / 2, z) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), i % 2 == 0 and D.Rock or D.RockDark, Enum.Material.Sandstone)
		y = y + h
		w = w * rng:NextNumber(0.7, 0.85)
	end
	-- A wider cap stone balanced on top.
	block(m, "Cap", Vector3.new(w * 2.2, 1.6, w * 2), CFrame.new(x, y + 0.8, z) * CFrame.Angles(0, rng:NextNumber(0, 2), 0.05), D.RockDark, Enum.Material.Slate)
end

local function bones(parent, x, z)
	local m = model(parent, "Bones")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0.3, z) * CFrame.Angles(0, yaw, 0)
	decor(block(m, "Spine", Vector3.new(0.35, 0.35, 4), base, D.Bone, Enum.Material.SmoothPlastic))
	for i = -2, 2 do
		for _, side in ipairs({ -1, 1 }) do
			decor(block(m, "Rib", Vector3.new(0.2, 1.6, 0.2), base * CFrame.new(side * 0.6, 0.6, i * 0.6) * CFrame.Angles(0, 0, side * -0.5), D.Bone, Enum.Material.SmoothPlastic))
		end
	end
	decor(block(m, "Skull", Vector3.new(1, 0.8, 1.6), base * CFrame.new(0, 0.1, 2.8), D.Bone, Enum.Material.SmoothPlastic))
	for _, side in ipairs({ -1, 1 }) do
		decor(block(m, "Horn", Vector3.new(1.2, 0.2, 0.2), base * CFrame.new(side * 0.9, 0.4, 2.6) * CFrame.Angles(0, 0, side * 0.5), D.Bone, Enum.Material.SmoothPlastic))
	end
end

local function brokenWagon(parent, x, z)
	local m = model(parent, "BrokenWagon")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	block(m, "Bed", Vector3.new(5, 0.5, 9), base * CFrame.new(0, 1.1, 0) * CFrame.Angles(0.08, 0, 0.25), C.WoodDark, Enum.Material.WoodPlanks)
	block(m, "Side", Vector3.new(0.4, 1.6, 9), base * CFrame.new(2.4, 1.6, 0) * CFrame.Angles(0, 0, 0.3), C.Wood, Enum.Material.WoodPlanks)
	cylinder(m, "Wheel", 0.5, 4, base * CFrame.new(-2.8, 2, 2.8), C.WoodDark, Enum.Material.Wood)
	cylinder(m, "FallenWheel", 0.5, 4, base * CFrame.new(3.5, 0.3, -3.5) * CFrame.Angles(0, 0, math.pi / 2), C.WoodDark, Enum.Material.Wood)
	for i = 1, 3 do
		decor(block(m, "Plank", Vector3.new(0.5, 0.25, rng:NextNumber(3, 5)), base * CFrame.new(rng:NextNumber(-4, 4), 0.15, rng:NextNumber(-6, 6)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), C.WoodLight, Enum.Material.WoodPlanks))
	end
end

local function oldFence(parent, x, z)
	local m = model(parent, "OldFence")
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local n = rng:NextInteger(3, 5)
	for i = 1, n do
		block(m, "Post", Vector3.new(0.5, 4, 0.5), base * CFrame.new(0, 2, (i - 1) * 4) * CFrame.Angles(rng:NextNumber(-0.25, 0.25), 0, rng:NextNumber(-0.25, 0.25)), C.WoodDark, Enum.Material.Wood)
	end
	block(m, "Rail", Vector3.new(0.3, 0.3, (n - 1) * 4), base * CFrame.new(0, 3, (n - 1) * 2) * CFrame.Angles(0.05, 0, 0), C.Wood, Enum.Material.Wood)
	block(m, "FallenRail", Vector3.new(0.3, 0.3, 4), base * CFrame.new(0.8, 0.2, (n - 1) * 2) * CFrame.Angles(0, 0.3, 0), C.Wood, Enum.Material.Wood)
end

local function pebbles(parent, x, z)
	local m = model(parent, "Pebbles")
	for _ = 1, 3 do
		local s = rng:NextNumber(0.5, 1.1)
		decor(block(m, "Pebble", Vector3.new(s, s * 0.6, s * 0.8), CFrame.new(x + rng:NextNumber(-1.5, 1.5), s * 0.2, z + rng:NextNumber(-1.5, 1.5)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), D.Grey, Enum.Material.Slate))
	end
end

local function buildDesertDetail()
	local f = folder("DesertDetail")
	mapOccupied()
	-- Terrain variety first: gentle dunes and patches of hard ground / salt.
	local terrain = workspace.Terrain
	scatter(24, 34, function(x, z)
		local r = rng:NextNumber(22, 40)
		terrain:FillBall(origin + Vector3.new(x, -r * 0.86, z), r, Enum.Material.Sand)
	end)
	local mats = { Enum.Material.Ground, Enum.Material.Sandstone, Enum.Material.Ground, Enum.Material.Salt }
	scatter(36, 10, function(x, z)
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(x, -0.45, z)), 1, rng:NextNumber(5, 14), mats[rng:NextInteger(1, #mats)])
	end)
	-- A cracked salt flat out in the far desert.
	if isFree(380, -390, 50) then
		terrain:FillCylinder(CFrame.new(origin + Vector3.new(380, -0.45, -390)), 1, 55, Enum.Material.Salt)
		markCircle(380, -390, 55)
	end
	-- Flora and clutter (bigger things first so they get the space).
	scatter(8, 8, function(x, z) hoodoo(f, x, z) end)
	scatter(14, 6, function(x, z) joshuaTree(f, x, z) end)
	scatter(45, 5, function(x, z) boulders(f, x, z) end)
	scatter(6, 7, function(x, z) brokenWagon(f, x, z) end)
	scatter(12, 9, function(x, z) oldFence(f, x, z) end)
	scatter(10, 4, function(x, z) bones(f, x, z) end)
	scatter(30, 2, function(x, z) pricklyPear(f, x, z) end)
	scatter(120, 2, function(x, z) sagebrush(f, x, z) end)
	scatter(80, 1, function(x, z) grassTuft(f, x, z) end)
	scatter(60, 2, function(x, z) pebbles(f, x, z) end)
end

-- Race grounds: distance markers, pennants over the track, a judges' tower,
-- hay bale barriers, a crowd on the bleachers, a water station.
local function buildRaceDetail()
	local f = folder("RaceDetail")
	local marks = { "START", "1 FURLONG", "2 FURLONGS", "3 FURLONGS", "4 FURLONGS", "5 FURLONGS", "6 FURLONGS", "7 FURLONGS", "1 MILE" }
	for i, text in ipairs(marks) do
		local z = 120 - (i - 1) * 42
		if z < -250 then
			break
		end
		local post = block(f, "MarkerPost", Vector3.new(0.6, 5, 0.6), CFrame.new(17, 2.5, z - 6), C.White, Enum.Material.Wood)
		local board = block(f, "MarkerBoard", Vector3.new(0.3, 1.6, 4.2), CFrame.new(17, 5.4, z - 6), C.White, Enum.Material.Wood)
		sign(board, Enum.NormalId.Left, text, C.Red, nil, Enum.Font.Fondamento)
		sign(board, Enum.NormalId.Right, text, C.Red, nil, Enum.Font.Fondamento)
		decor(post)
	end
	-- Pennant lines strung across the track.
	for i = 0, 5 do
		local z = 96 - i * 64
		hangingLine(f, Vector3.new(-22, 15, z), Vector3.new(22, 15, z - 16), 10, "pennants")
	end
	-- Judges' tower beside the start.
	local tx, tz = 22, 100
	for _, dx in ipairs({ -2.5, 2.5 }) do
		for _, dz in ipairs({ -2.5, 2.5 }) do
			block(f, "TowerLeg", Vector3.new(0.6, 12, 0.6), CFrame.new(tx + dx, 6, tz + dz), C.WoodDark, Enum.Material.Wood)
		end
	end
	block(f, "TowerFloor", Vector3.new(7, 0.6, 7), CFrame.new(tx, 12.3, tz), C.WoodLight, Enum.Material.WoodPlanks)
	block(f, "TowerRail", Vector3.new(7, 2, 0.3), CFrame.new(tx, 13.6, tz - 3.4), C.White, Enum.Material.Wood)
	block(f, "TowerRail", Vector3.new(0.3, 2, 7), CFrame.new(tx - 3.4, 13.6, tz), C.White, Enum.Material.Wood)
	block(f, "TowerRoof", Vector3.new(8, 0.5, 8), CFrame.new(tx, 17, tz) * CFrame.Angles(0.1, 0, 0), C.Red, Enum.Material.Fabric)
	for _, dx in ipairs({ -3.5, 3.5 }) do
		block(f, "RoofPost", Vector3.new(0.4, 4.5, 0.4), CFrame.new(tx + dx, 14.8, tz - 3.5), C.WoodDark, Enum.Material.Wood)
	end
	for i = 0, 5 do
		decor(block(f, "LadderRung", Vector3.new(2, 0.2, 0.2), CFrame.new(tx, 1 + i * 2, tz + 3.4), C.WoodDark, Enum.Material.Wood))
	end
	local judgeBoard = block(f, "JudgesBoard", Vector3.new(6, 1.6, 0.3), CFrame.new(tx, 15.6, tz - 3.6), C.WoodDark, Enum.Material.Wood)
	sign(judgeBoard, Enum.NormalId.Front, "JUDGES", Color3.fromRGB(240, 220, 170), nil, Enum.Font.Fondamento)
	-- Hay bale barriers on the inside of the far end.
	for i = 0, 7 do
		local a = i / 7 * math.pi
		block(f, "HayBale", Vector3.new(3, 2, 2), CFrame.new(math.cos(a) * 9, 1, -238 - math.sin(a) * 6) * CFrame.Angles(0, -a, 0), Color3.fromRGB(214, 186, 110), Enum.Material.Grass)
	end
	-- A blocky crowd on the bleachers.
	local shirts = { C.Red, Color3.fromRGB(60, 90, 160), Color3.fromRGB(90, 130, 70), Color3.fromRGB(200, 170, 90), C.White, Color3.fromRGB(120, 80, 60) }
	for row = 0, 3 do
		for i = 0, 6 do
			if rng:NextNumber() < 0.75 then
				local x, y, z = -30 - row * 4, 1 + row * 1.6 + 0.5, 54 + i * 5.2 + rng:NextNumber(-1, 1)
				decor(block(f, "Spectator", Vector3.new(1.2, 1.8, 1.6), CFrame.new(x, y + 0.9, z), shirts[rng:NextInteger(1, #shirts)], Enum.Material.Fabric))
				decor(block(f, "SpectatorHead", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, y + 2.25, z), Color3.fromRGB(226, 186, 150), Enum.Material.SmoothPlastic))
				if rng:NextNumber() < 0.6 then
					decor(block(f, "SpectatorHat", Vector3.new(1.6, 0.25, 1.6), CFrame.new(x, y + 2.75, z), C.WoodDark, Enum.Material.Fabric))
				end
			end
		end
	end
	-- Water station for the horses.
	block(f, "WaterTable", Vector3.new(3, 0.4, 8), CFrame.new(-19, 2.6, 30), C.WoodLight, Enum.Material.WoodPlanks)
	for _, dz in ipairs({ -3, 3 }) do
		block(f, "TableLeg", Vector3.new(0.4, 2.4, 0.4), CFrame.new(-19, 1.2, 30 + dz), C.WoodDark, Enum.Material.Wood)
		barrel(f, -21.5, 30 + dz)
	end
	for i = -1, 1 do
		decor(block(f, "Bucket", Vector3.new(0.9, 0.9, 0.9), CFrame.new(-19, 3.25, 30 + i * 2.2), Color3.fromRGB(120, 124, 130), Enum.Material.Metal))
	end
end

-- Camp: logs round the campfires, cooking pots, laundry lines.
local function buildCampDetail()
	local f = folder("CampDetail")
	local camp = root:FindFirstChild("TentCamp")
	if not camp then
		return
	end
	local tents = {}
	for _, d in ipairs(camp:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Campfire" then
			local p = d.Position - origin
			for i = 0, 2 do
				local a = i / 3 * math.pi * 2 + 0.4
				cylinder(f, "Log", 3.4, 0.9, CFrame.new(p.X + math.cos(a) * 3.2, 0.45, p.Z + math.sin(a) * 3.2) * CFrame.Angles(0, -a + math.pi / 2, 0), C.WoodDark, Enum.Material.Wood)
			end
			for i = 0, 2 do
				local a = i / 3 * math.pi * 2
				decor(block(f, "Tripod", Vector3.new(0.15, 3.4, 0.15), CFrame.new(p.X + math.cos(a) * 0.8, 1.6, p.Z + math.sin(a) * 0.8) * CFrame.Angles(math.sin(a) * 0.3, 0, -math.cos(a) * 0.3), C.WoodDark, Enum.Material.Wood))
			end
			decor(block(f, "Pot", Vector3.new(1, 0.8, 1), CFrame.new(p.X, 1.4, p.Z), Color3.fromRGB(50, 48, 46), Enum.Material.Metal))
			local smoke = Instance.new("Smoke")
			smoke.Color = Color3.fromRGB(150, 140, 130)
			smoke.Opacity = 0.08
			smoke.RiseVelocity = 4
			smoke.Size = 2
			smoke.Parent = d
		elseif d:IsA("Model") and d.Name == "Tent" and d:GetAttribute("TentAt") and #tents < 40 then
			table.insert(tents, d:GetAttribute("TentAt"))
		end
	end
	-- Laundry lines between neighbouring tents: a post at each end, the line
	-- at head height, clothes hanging off it (shirts and trousers).
	local made = 0
	local used = {}
	for i = 1, #tents, 2 do
		local a = tents[i]
		-- Its nearest neighbour that isn't already strung up.
		local b, bestD
		for j, t in ipairs(tents) do
			local d = (t - a).Magnitude
			if j ~= i and not used[j] and d > 10 and d < 30 and (not bestD or d < bestD) then
				b, bestD = t, d
				used.pick = j
			end
		end
		if b and made < 10 then
			used[i], used[used.pick] = true, true
			made = made + 1
			-- Posts set a little to the side of each tent (not inside it).
			local across = Vector3.new(b.Z - a.Z, 0, a.X - b.X).Unit * 6
			local pa, pb = a + across, b + across
			for _, p in ipairs({ pa, pb }) do
				block(f, "LaundryPost", Vector3.new(0.35, 6.4, 0.35), CFrame.new(p.X, 3.2, p.Z), C.WoodDark, Enum.Material.Wood)
			end
			hangingLine(f, Vector3.new(pa.X, 6.1, pa.Z), Vector3.new(pb.X, 6.1, pb.Z), 5, "laundry")
		end
	end
end

-- NPC markers: NPCService (runtime) spawns a character at each.
local NPCS = {
	{ "Race Announcer", "Announcer", Vector3.new(-6, 0, 118), 0, "Welcome, riders! The greatest horse race in history starts right here!|Six thousand kilometers of desert, mountains and rivers. Only one can win.|Keep your Spin steady and your eyes on the trail!" },
	{ "Race Official", "Official", Vector3.new(10, 0, 100), 0, "Racers, line up behind the start banner.|No shortcuts through the town, I'm watching you.|Checkpoints are marked with flags. Don't miss one!" },
	{ "Rival Racer", "Racer", Vector3.new(-8, 0, 60), 0, "Think you can keep up? Ha!|I've trained for this race my whole life.|See you at the goal... if you make it." },
	{ "Rookie Racer", "Racer", Vector3.new(8, 0, 20), 0, "My first race! I'm so nervous...|Do you know how to do that spinning thing?|I heard someone can fire their fingernails. Scary!" },
	{ "Camp Cook", "Spectator", Vector3.new(-60, 0, -20), 12, "Beans again tonight, folks.|Eat up, the desert won't wait for you.|Stay away from the cactus juice." },
	{ "Wagon Driver", "Spectator", Vector3.new(70, 0, -80), 14, "These wheels have crossed three states already.|Need a ride? Sorry, wagons are for supplies only.|Dust storm's coming, I can feel it." },
	{ "Sheriff", "Guard", Vector3.new(272, 0, 6), 6, "No fighting on Main Street. Take it outside of town.|I've got my eye on you, stranger.|Strange powers in this race. Strange times." },
	{ "Saloon Owner", "Spectator", Vector3.new(248, 0, 40), 6, "Welcome to the saloon, partner!|Racers drink free... water, that is.|Heard the favourite spins steel balls. Odd fellow." },
	{ "Shopkeeper", "Spectator", Vector3.new(272, 0, 40), 6, "Ropes, canteens, horseshoes, all here.|Prices doubled for the race. Supply and demand!|Come back when you've got more coin." },
	{ "Townsfolk", "Spectator", Vector3.new(260, 0, -40), 30, "The racers came through town at dawn!|My money's on the cowboy with the blue scarf.|Did you see that flash of light out by the church?" },
	{ "Priest", "Spectator", Vector3.new(0, 0, -270), 10, "Peace be with you, traveller.|This mission has stood for a hundred years.|Many racers rest here before the long road." },
	{ "Stable Hand", "Spectator", Vector3.new(-66, 0, 112), 8, "Easy, easy... these horses are nervous before a race.|A good horse is worth more than gold out here.|Feed them, water them, never rush them." },
	{ "Station Master", "Official", Vector3.new(425, 1.6, 10), 10, "Next train to the east leaves at sundown.|Racers ride horses, not trains. Rules are rules!|The telegraph says the leaders passed Arizona already." },
	{ "Old Miner", "Spectator", Vector3.new(-320, 0, -335), 6, "Silver? Nah, the mine's been empty for years.|I heard strange spinning sounds down there last night.|Don't go in without a lantern." },
	{ "Oasis Traveller", "Spectator", Vector3.new(-262, 0, 178), 10, "Fresh water! First I've seen in two days.|Rest here before you cross the dunes.|The mesas make good landmarks. Don't get lost." },
	{ "Headquarters Clerk", "Official", Vector3.new(260, 18, -228), 8, "Registration is closed, I'm afraid.|The sponsors are watching every rider closely.|Prize money is fifty million dollars. Can you believe it?" },
	{ "Bridge Keeper", "Official", Vector3.new(-9, 0, 258), 6, "Toll's free during the race. Lucky you.|This bridge has survived three floods.|Don't fight on my bridge. The river's colder than it looks." },
	{ "Gold Prospector", "Spectator", Vector3.new(-196, 0, 240), 10, "Gold! There's gold in this river, I tell ya!|Keep your hands off my claim.|Found a nugget shaped like a horseshoe this morning." },
	{ "Ranch Owner", "Spectator", Vector3.new(118, 0, 196), 10, "Welcome to the Lucky Horseshoe!|Best horses west of the Mississippi.|Need a fresh mount? Win the race first." },
	{ "Cowhand", "Spectator", Vector3.new(196, 0, 214), 14, "Yee-haw! Watch the cows, they spook easy.|I rope cattle all day. Spinning? That's new.|The barn's got hay if your horse is hungry." },
	{ "Fort Captain", "Guard", Vector3.new(4, 0, -392), 8, "Fort Dust stands guard over the southern trail.|Report any strange powers to me, rider.|My soldiers saw someone fire nails from his fingers!" },
	{ "Fort Soldier", "Guard", Vector3.new(18, 0, -428), 10, "Halt! Oh, a racer. Carry on.|Watch duty again... nothing but sand.|The cannons haven't fired in years." },
	{ "Mysterious Drifter", "Spectator", Vector3.new(-168, 0, -20), 12, "Nobody's lived in Dustwater for twenty years.|The well dried up and the people left.|Some say a Stand user drained it. Who knows." },
	{ "Fisherman", "Spectator", Vector3.new(60, 0, 268), 6, "Shh, you'll scare the fish.|Caught a catfish this big yesterday!|The waterfall's to the west, if you like sightseeing." },
}

local function buildNPCMarkers()
	local f = root:FindFirstChild("NPCSpawns") or folder("NPCSpawns")
	for _, def in ipairs(NPCS) do
		local marker = block(f, def[1]:gsub(" ", ""), Vector3.new(2, 1, 2), CFrame.new(def[3] + Vector3.new(0, 0.5, 0)), Color3.fromRGB(80, 200, 255), Enum.Material.Neon, {
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		})
		marker:SetAttribute("DisplayName", def[1])
		marker:SetAttribute("Role", def[2])
		marker:SetAttribute("WanderRadius", def[4])
		marker:SetAttribute("Lines", def[5])
	end
	-- Waypoints racers jog between (along the track).
	local wp = folder("RacerWaypoints")
	for i, z in ipairs({ 100, 0, -100, -200, -100, 0 }) do
		local p = block(wp, "Waypoint" .. i, Vector3.new(1, 1, 1), CFrame.new((i % 2 == 0) and 5 or -5, 0.5, z), Color3.new(1, 1, 1), Enum.Material.Neon, {
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		})
		p:SetAttribute("Order", i)
	end
end

---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- SPIRAL HEIGHTS: a district of tall stone buildings in the south-east
-- corner, made for walking on walls and ceilings (C-Moon's gravity): a
-- tower, a canyon of two high walls, a long overhead bridge to walk under,
-- a hollow open-sided box, a spiral stair round a pillar, floating ledges
-- and an overhang. Its own model (GravityDistrict), so it can be added to
-- a place whose map was already saved.
---------------------------------------------------------------------------
local GY = {
	Stone = Color3.fromRGB(196, 164, 124),
	StoneDark = Color3.fromRGB(150, 120, 90),
	StoneLight = Color3.fromRGB(226, 202, 160),
	Trim = Color3.fromRGB(110, 84, 60),
	Glow = Color3.fromRGB(140, 230, 120),
	Window = Color3.fromRGB(40, 36, 44),
}
local GRAVITY_YARD = Vector3.new(405, 0, -385)

local function buildGravityYard(parent, flattenGround)
	local cx, cz = GRAVITY_YARD.X, GRAVITY_YARD.Z
	if flattenGround then
		pcall(function()
			workspace.Terrain:FillCylinder(CFrame.new(origin + Vector3.new(cx, 30, cz)), 60, 78, Enum.Material.Air)
			workspace.Terrain:FillCylinder(CFrame.new(origin + Vector3.new(cx, -0.5, cz)), 1, 78, Enum.Material.Sandstone)
		end)
	end
	local f = Instance.new("Model")
	f.Name = "GravityDistrict"
	local function at(x, y, z)
		return CFrame.new(cx + x, y, cz + z)
	end
	local function wall(name, size, cf, color)
		return block(f, name, size, cf, color or GY.Stone, Enum.Material.Sandstone)
	end
	-- Paving.
	wall("Plaza", Vector3.new(150, 1, 150), at(0, 0.4, 0), GY.StoneLight)
	-- 1. THE TOWER: 72 high, windows up every face, a lookout on top.
	local tw, th = 20, 72
	wall("Tower", Vector3.new(tw, th, tw), at(-40, th / 2, -40))
	for y = 8, th - 6, 10 do
		for _, face in ipairs({ { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }) do
			local off = Vector3.new(face[1] * (tw / 2 + 0.1), 0, face[2] * (tw / 2 + 0.1))
			local size = face[1] == 0 and Vector3.new(4, 5, 0.3) or Vector3.new(0.3, 5, 4)
			for k = -1, 1, 2 do
				local side = face[1] == 0 and Vector3.new(k * 4.5, 0, 0) or Vector3.new(0, 0, k * 4.5)
				block(f, "TowerWindow", size, at(-40 + off.X + side.X, y, -40 + off.Z + side.Z), GY.Window, Enum.Material.Slate)
			end
		end
		wall("TowerBand", Vector3.new(tw + 0.6, 0.6, tw + 0.6), at(-40, y + 4.5, -40), GY.StoneDark)
	end
	wall("TowerTop", Vector3.new(tw + 6, 1.4, tw + 6), at(-40, th + 0.7, -40), GY.StoneDark)
	for _, c in ipairs({ { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }) do
		wall("TowerMerlon", Vector3.new(3, 3, 3), at(-40 + c[1] * (tw / 2 + 1.5), th + 2.9, -40 + c[2] * (tw / 2 + 1.5)), GY.StoneDark)
	end
	-- Floating ledges round the tower, out of jumping reach: walk the walls to them.
	for k, l in ipairs({ { -12, 30, -40 }, { -40, 44, -12 }, { -68, 58, -40 }, { -40, 24, -68 } }) do
		wall("FloatingLedge", Vector3.new(10, 1.2, 10), at(l[1], l[2], l[3]), k % 2 == 0 and GY.StoneDark or GY.Stone)
		block(f, "LedgeGlow", Vector3.new(10.2, 0.2, 10.2), at(l[1], l[2] - 0.7, l[3]), GY.Glow, Enum.Material.Neon)
	end
	-- 2. THE CANYON: two high walls 16 apart: run up one, flip to the other.
	for _, side in ipairs({ -1, 1 }) do
		wall("CanyonWall", Vector3.new(4, 46, 60), at(30 + side * 10, 23, -40))
		for y = 10, 40, 12 do
			wall("CanyonLedge", Vector3.new(2, 1, 60), at(30 + side * 7.5, y, -40), GY.StoneDark)
		end
	end
	wall("CanyonRoof", Vector3.new(24, 2, 14), at(30, 47, -64), GY.StoneDark)
	-- 3. THE SKY BRIDGE: a long slab on pillars 26 up: walk along its underside.
	for _, z in ipairs({ -10, 50 }) do
		for _, x in ipairs({ -8, 8 }) do
			wall("BridgePillar", Vector3.new(4, 26, 4), at(x - 40, 13, z + 10))
		end
	end
	wall("SkyBridge", Vector3.new(20, 2, 66), at(-40, 27, 30), GY.StoneDark)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-49.5, 29.5, 30), GY.Trim)
	wall("BridgeRail", Vector3.new(1, 3, 66), at(-30.5, 29.5, 30), GY.Trim)
	-- 4. THE BOX: a hollow 32-stud cube open on one side: walls, ceiling, all of it.
	local bx, bz, bs = 32, 32, 32
	wall("BoxFloor", Vector3.new(bs, 1, bs), at(bx, 0.9, bz), GY.StoneDark)
	wall("BoxCeiling", Vector3.new(bs, 2, bs), at(bx, bs, bz))
	wall("BoxBack", Vector3.new(bs, bs, 2), at(bx, bs / 2, bz + bs / 2))
	wall("BoxLeft", Vector3.new(2, bs, bs), at(bx - bs / 2, bs / 2, bz))
	wall("BoxRight", Vector3.new(2, bs, bs), at(bx + bs / 2, bs / 2, bz))
	block(f, "BoxGlowRing", Vector3.new(bs + 0.4, 0.4, 0.4), at(bx, bs - 1.2, bz - bs / 2 - 0.1), GY.Glow, Enum.Material.Neon)
	-- 5. THE SPIRAL: steps winding round a pillar to a platform 40 up.
	local sx, sz = 2, 10
	wall("SpiralPillar", Vector3.new(6, 44, 6), at(sx, 22, sz), GY.StoneDark)
	for k = 0, 23 do
		local a = k / 8 * math.pi * 2 * 0.5
		local y = 2 + k * 1.6
		block(f, "SpiralStep", Vector3.new(6, 1, 3), CFrame.new(cx + sx, y, cz + sz) * CFrame.Angles(0, a, 0) * CFrame.new(6, 0, 0), GY.Stone, Enum.Material.Sandstone)
	end
	wall("SpiralTop", Vector3.new(14, 1.2, 14), at(sx, 44.6, sz), GY.Stone)
	-- 6. THE OVERHANG: a wall with a wide roof jutting out: walk up, then under it.
	wall("OverhangWall", Vector3.new(40, 30, 4), at(40, 15, -2), GY.Stone)
	wall("OverhangRoof", Vector3.new(40, 2, 18), at(40, 31, -10), GY.StoneDark)
	-- The sign at the entrance.
	local post = wall("SignStone", Vector3.new(14, 6, 2), at(0, 3, -70), GY.StoneDark)
	sign(post, Enum.NormalId.Front, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	sign(post, Enum.NormalId.Back, "SPIRAL HEIGHTS", Color3.fromRGB(250, 236, 190), nil, Enum.Font.Fondamento)
	f.Parent = parent
	return f
end

---------------------------------------------------------------------------
-- MORE PLACES (2026-11-28): four landmarks in the last open ground, each
-- its own model so a place whose map was saved earlier gets them too
-- (SBRMapBuilder.BuildExtraDistricts):
--   * DIO'S MANSION (west): a dark manor (v2): an iron-gated court with a
--     drive, lamps, hedges, a fountain with DIO's golden statue and a rose
--     garden; a marble hall with columns, portraits, a fireplace, a grand
--     stair, a balcony and DIO's throne; a library wing and a bedchamber
--     wing; spired towers and a clock; a graveyard with a crypt. DIO'S
--     DIARY hides in one of six places inside (DiaryHide markers)
--   * THE COLOSSEUM (south): a ruined ring of arches round a sand arena,
--     tiered seats, four gates
--   * THE PRISON (south-west): high walls, four watchtowers with
--     searchlights, a cell block with barred windows, a yard
--   * THE LAUNCH SITE (north, past the river): a rocket on its pad beside
--     a steel launch tower, fuel tanks and a control bunker. Pucci's
--     gravity point for Heaven is on this pad (HeavenService).
---------------------------------------------------------------------------
local XD = {
	Mansion = Vector3.new(-180, 0, 110),
	Colosseum = Vector3.new(100, 0, -260),
	Prison = Vector3.new(-170, 0, -185),
	Launch = Vector3.new(-120, 0, 390),
}
SBRMapBuilder.ExtraDistricts = XD

local MANSION = {
	Stone = Color3.fromRGB(70, 62, 74),
	StoneLight = Color3.fromRGB(104, 94, 110),
	Roof = Color3.fromRGB(40, 34, 48),
	Trim = Color3.fromRGB(150, 120, 60),
	Window = Color3.fromRGB(255, 196, 110),
	Floor = Color3.fromRGB(120, 30, 36),
	Iron = Color3.fromRGB(30, 28, 32),
}

local function npcMarker(parent, name, role, pos, wander, lines)
	local marker = block(parent, name:gsub(" ", ""), Vector3.new(2, 1, 2), CFrame.new(pos + Vector3.new(0, 0.5, 0)), Color3.fromRGB(80, 200, 255), Enum.Material.Neon, {
		Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
	})
	marker:SetAttribute("DisplayName", name)
	marker:SetAttribute("Role", role)
	marker:SetAttribute("WanderRadius", wander)
	marker:SetAttribute("Lines", lines)
end

local function buildMansion(parent, npcs)
	local c = XD.Mansion
	local f = Instance.new("Model")
	f.Name = "DioMansion"
	f:SetAttribute("Version", 2)
	local M = MANSION
	local MARBLE, MARBLE_D = Color3.fromRGB(226, 220, 214), Color3.fromRGB(60, 54, 64)
	local HEDGE, ROSE = Color3.fromRGB(46, 78, 50), Color3.fromRGB(170, 26, 40)
	local BOOKS = { Color3.fromRGB(120, 30, 34), Color3.fromRGB(40, 60, 100), Color3.fromRGB(60, 90, 50), Color3.fromRGB(150, 110, 50), Color3.fromRGB(70, 40, 80) }
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	local function wall(name, size, cf, color, mat)
		return block(f, name, size, cf, color or M.Stone, mat or Enum.Material.Slate)
	end
	local function glow(name, size, cf)
		return block(f, name, size, cf, M.Window, Enum.Material.Neon)
	end
	-- Where DIO's diary can turn up (OverHeaven picks one; invisible markers).
	local function hide(name, x, y, z)
		local p = block(f, "DiaryHide", Vector3.new(1, 1, 1), at(x, y, z), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Spot", name)
		return p
	end
	-- An arched window: a glowing pane with a round top, a dark frame and a sill.
	local function archWindow(x, y, z, w, h, faceX)
		local size = faceX and Vector3.new(0.3, h, w) or Vector3.new(w, h, 0.3)
		glow("Window", size, at(x, y, z))
		local frame = faceX and Vector3.new(0.25, h + 0.6, w + 0.6) or Vector3.new(w + 0.6, h + 0.6, 0.25)
		local back = faceX and Vector3.new(-0.1, 0, 0) or Vector3.new(0, 0, -0.1)
		wall("WindowFrame", frame, at(x + back.X, y, z + back.Z), M.Iron, Enum.Material.Metal)
		local top = cylinder(f, "WindowArch", 0.3, w, at(x, y + h / 2, z) * (faceX and CFrame.new() or CFrame.Angles(0, math.pi / 2, 0)), M.Window, Enum.Material.Neon)
		wall("Sill", faceX and Vector3.new(0.8, 0.4, w + 1) or Vector3.new(w + 1, 0.4, 0.8), at(x, y - h / 2 - 0.3, z), M.StoneLight)
		-- the mullion
		wall("Mullion", faceX and Vector3.new(0.35, h, 0.2) or Vector3.new(0.2, h, 0.35), at(x, y, z), M.Iron, Enum.Material.Metal)
	end

	-------------------------------------------------------------------
	-- The court: paving, the iron fence and gate, the drive, the fountain
	-------------------------------------------------------------------
	wall("Court", Vector3.new(104, 0.8, 100), at(0, 0.3, 0), Color3.fromRGB(84, 80, 88), Enum.Material.Cobblestone)
	wall("Drive", Vector3.new(10, 0.85, 42), at(0, 0.35, 29), M.StoneLight, Enum.Material.Pavement)
	for x = -50, 50, 3 do
		if math.abs(x) > 7 then
			wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, 50), M.Iron, Enum.Material.Metal)
			wall("FenceSpike", Vector3.new(0.5, 0.5, 0.5), at(x, 7.2, 50) * CFrame.Angles(0, math.pi / 4, math.pi / 4), M.Trim, Enum.Material.Metal)
		end
		wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, -50), M.Iron, Enum.Material.Metal)
	end
	for z = -50, 50, 3 do
		for _, x in ipairs({ -52, 52 }) do
			wall("FenceBar", Vector3.new(0.3, 7, 0.3), at(x, 3.5, z), M.Iron, Enum.Material.Metal)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		wall("FenceRail", Vector3.new(44, 0.4, 0.4), at(sx * 29, 6.4, 50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(44, 0.4, 0.4), at(sx * 29, 1.2, 50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(104, 0.4, 0.4), at(0, 6.4, -50), M.Iron, Enum.Material.Metal)
		wall("FenceRail", Vector3.new(0.4, 0.4, 100), at(sx * 52, 6.4, 0), M.Iron, Enum.Material.Metal)
		-- Gate pillars with stone lamps; the gates stand open.
		wall("GatePillar", Vector3.new(3.4, 11, 3.4), at(sx * 7.5, 5.5, 50), M.StoneLight)
		wall("GatePillarCap", Vector3.new(4.2, 0.8, 4.2), at(sx * 7.5, 11.4, 50), M.Stone)
		local lamp = glow("GateLamp", Vector3.new(1.6, 1.8, 1.6), at(sx * 7.5, 12.7, 50))
		local light = Instance.new("PointLight")
		light.Color = M.Window
		light.Range = 22
		light.Brightness = 1.2
		light.Parent = lamp
		for k = 0, 5 do
			wall("GateBar", Vector3.new(0.3, 9, 0.3), at(sx * (6.5 + k * 0.1), 4.5, 51 + k * 1.1), M.Iron, Enum.Material.Metal)
		end
		wall("GateTop", Vector3.new(0.4, 0.5, 6.4), at(sx * 6.75, 8.6, 53.8), M.Trim, Enum.Material.Metal)
	end
	local arch = wall("GateArch", Vector3.new(18.4, 1.4, 1.2), at(0, 13.6, 50), M.Iron, Enum.Material.Metal)
	sign(arch, Enum.NormalId.Front, "D I O", M.Window, nil, Enum.Font.Fondamento)
	sign(arch, Enum.NormalId.Back, "D I O", M.Window, nil, Enum.Font.Fondamento)
	-- Hedges and lamp posts along the drive.
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			wall("Hedge", Vector3.new(2.4, 3, 8), at(sx * 7.5, 1.9, 44 - k * 11), HEDGE, Enum.Material.Grass)
		end
		for _, z in ipairs({ 38, 16 }) do
			wall("LampPost", Vector3.new(0.5, 9, 0.5), at(sx * 6.5, 4.9, z), M.Iron, Enum.Material.Metal)
			wall("LampArm", Vector3.new(1.6, 0.25, 0.25), at(sx * 6.0, 9.2, z), M.Iron, Enum.Material.Metal)
			local l = glow("Lamp", Vector3.new(1, 1.3, 1), at(sx * 5.3, 8.7, z))
			local pl = Instance.new("PointLight")
			pl.Color = M.Window
			pl.Range = 18
			pl.Brightness = 1
			pl.Parent = l
		end
	end
	-- The fountain, with DIO's golden statue on top.
	local fz = 27
	cylinder(f, "FountainRim", 1.6, 16, at(0, 1.2, fz) * CFrame.Angles(0, 0, math.pi / 2), MARBLE, Enum.Material.Marble)
	cylinder(f, "FountainWater", 1.4, 14.4, at(0, 1.4, fz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(70, 110, 140), Enum.Material.Glass).Transparency = 0.3
	cylinder(f, "FountainBowl", 1, 6, at(0, 4, fz) * CFrame.Angles(0, 0, math.pi / 2), MARBLE, Enum.Material.Marble)
	wall("FountainColumn", Vector3.new(1.6, 4, 1.6), at(0, 2.4, fz), MARBLE, Enum.Material.Marble)
	wall("Pedestal", Vector3.new(2.4, 2.4, 2.4), at(0, 5.6, fz), MARBLE, Enum.Material.Marble)
	local GOLDEN = Color3.fromRGB(212, 170, 60)
	wall("StatueLegs", Vector3.new(1.6, 2.2, 0.8), at(0, 7.9, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueBody", Vector3.new(2, 2, 1), at(0, 10, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueHead", Vector3.new(1.1, 1.1, 1.1), at(0, 11.6, fz), GOLDEN, Enum.Material.Foil)
	wall("StatueArm", Vector3.new(0.6, 2.4, 0.6), at(-1.3, 10.6, fz) * CFrame.Angles(0, 0, -0.5), GOLDEN, Enum.Material.Foil)
	wall("StatueArm", Vector3.new(0.6, 2.4, 0.6), at(1.4, 11.2, fz) * CFrame.Angles(0, 0, 2.6), GOLDEN, Enum.Material.Foil)
	-- Rose garden on the east side of the court.
	for k = 0, 5 do
		local gx, gz = 24 + (k % 3) * 9, 14 + math.floor(k / 3) * 16
		wall("GardenHedge", Vector3.new(6, 2.2, 10), at(gx, 1.5, gz), HEDGE, Enum.Material.Grass)
		for r = 0, 2 do
			local rose = block(f, "Rose", Vector3.new(0.8, 0.8, 0.8), at(gx - 2 + r * 2, 2.9, gz + (r - 1) * 3), ROSE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
			rose.Shape = Enum.PartType.Ball
		end
	end
	wall("Bench", Vector3.new(6, 0.6, 2), at(33, 1.8, 22), M.Iron, Enum.Material.Metal)

	-------------------------------------------------------------------
	-- The hall: 60 x 32 x 26, hollow, with a door, side doors to the wings
	-------------------------------------------------------------------
	local hw, hd, hh, hz = 60, 32, 26, -16
	local zf, zb = hz + hd / 2, hz - hd / 2 -- front (0) and back (-32)
	-- A checkered marble floor and a red runner from the door to the stair.
	for i = 0, 9 do
		for j = 0, 4 do
			wall("FloorTile", Vector3.new(6, 1, 6.4), at(-27 + i * 6, 1, zb + 3.2 + j * 6.4), (i + j) % 2 == 0 and MARBLE or MARBLE_D, Enum.Material.Marble)
		end
	end
	wall("Runner", Vector3.new(6, 0.1, 20), at(0, 1.55, zf - 10), M.Floor, Enum.Material.Fabric)
	wall("RunnerEdge", Vector3.new(6.6, 0.08, 20), at(0, 1.52, zf - 10), M.Trim, Enum.Material.Fabric)
	wall("HallBack", Vector3.new(hw, hh, 2), at(0, hh / 2, zb))
	-- Side walls with a doorway into each wing.
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * hw / 2
		wall("HallSide", Vector3.new(2, hh, 9), at(x, hh / 2, zb + 4.5))
		wall("HallSide", Vector3.new(2, hh, 17), at(x, hh / 2, zf - 8.5))
		wall("SideDoorTop", Vector3.new(2, hh - 10, 6), at(x, 10 + (hh - 10) / 2, zb + 12))
		-- The front, either side of the main door, with pilasters and arched windows.
		wall("HallFront", Vector3.new(hw / 2 - 6, hh, 2), at(sx * (hw / 4 + 3), hh / 2, zf))
		for k = 0, 2 do
			archWindow(sx * (9.8 + k * 6.2), 9, zf + 1.1, 3.2, 6)
			archWindow(sx * (9.8 + k * 6.2), 20, zf + 1.1, 3.2, 4.5)
			wall("Pilaster", Vector3.new(1.4, hh, 0.8), at(sx * (6.9 + k * 6.2), hh / 2, zf + 1.3), M.StoneLight)
		end
		wall("PilasterEnd", Vector3.new(1.4, hh, 0.9), at(sx * 25.4, hh / 2, zf + 1.3), M.StoneLight)
	end
	wall("Cornice", Vector3.new(hw + 3, 1.2, 3), at(0, hh + 0.2, zf + 0.5), M.StoneLight)
	wall("Stringcourse", Vector3.new(hw + 1, 0.6, 1.4), at(0, 14.5, zf + 1.2), M.StoneLight)
	wall("HallLintel", Vector3.new(12, hh - 14, 2), at(0, 14 + (hh - 14) / 2, zf))
	-- The rose window over the door.
	cylinder(f, "RoseWindow", 0.4, 8, at(0, 20, zf + 1.1) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 40, 50), Enum.Material.Neon)
	cylinder(f, "RoseRim", 0.3, 9, at(0, 20, zf + 0.95) * CFrame.Angles(0, math.pi / 2, 0), M.StoneLight, Enum.Material.Slate)
	for k = 0, 5 do
		wall("RoseSpoke", Vector3.new(0.3, 8, 0.3), at(0, 20, zf + 1.35) * CFrame.Angles(0, 0, k * math.pi / 6), M.Iron, Enum.Material.Metal)
	end
	wall("HallCeiling", Vector3.new(hw + 2, 2, hd + 2), at(0, hh + 1, hz), M.Roof)
	for _, s in ipairs({ -1, 1 }) do
		wedge(f, "HallRoof", Vector3.new(hw + 4, 10, hd / 2 + 2), at(0, hh + 7, hz + s * (hd / 4 + 0.5)) * CFrame.Angles(0, s == 1 and 0 or math.pi, 0), M.Roof, Enum.Material.Slate)
	end
	wall("RoofRidge", Vector3.new(hw + 4, 0.6, 0.8), at(0, hh + 12.3, hz), M.Trim, Enum.Material.Metal)
	-- Dormers and chimneys on the roof.
	for _, x in ipairs({ -16, 0, 16 }) do
		wall("Dormer", Vector3.new(4, 4, 4), at(x, hh + 5, zf - 4), M.Stone)
		wedge(f, "DormerRoof", Vector3.new(4.6, 2, 4.6), at(x, hh + 8, zf - 4) * CFrame.Angles(0, 0, 0), M.Roof, Enum.Material.Slate)
		glow("DormerWindow", Vector3.new(2, 2.2, 0.3), at(x, hh + 5, zf - 1.95))
	end
	for _, x in ipairs({ -22, 22 }) do
		wall("Chimney", Vector3.new(3, 12, 3), at(x, hh + 8, zb + 6), M.StoneLight)
		wall("ChimneyCap", Vector3.new(3.8, 0.8, 3.8), at(x, hh + 14.4, zb + 6), M.Stone)
	end
	-- Porch: steps, columns, a portico, double doors standing open.
	for k = 0, 3 do
		wall("Step", Vector3.new(18 - k * 2, 0.6, 3), at(0, 0.9 + k * 0.5, zf + 7 - k * 1.6), M.StoneLight)
	end
	for _, sx in ipairs({ -1, 1 }) do
		cylinder(f, "Column", 18, 1.8, CFrame.new(sx * 7.6, 10.6, zf + 4) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
		wall("ColumnBase", Vector3.new(2.6, 1, 2.6), at(sx * 7.6, 2, zf + 4), M.StoneLight)
		wall("ColumnCap", Vector3.new(2.6, 0.8, 2.6), at(sx * 7.6, 19.6, zf + 4), M.StoneLight)
		wall("Door", Vector3.new(0.4, 13, 5.6), at(sx * 6, 7.5, zf + 3.2) * CFrame.Angles(0, sx * 0.4, 0), Color3.fromRGB(70, 34, 30), Enum.Material.Wood)
	end
	wall("Portico", Vector3.new(20, 1.4, 7), at(0, 20.6, zf + 3.5), M.Stone)
	wedge(f, "Pediment", Vector3.new(21, 4, 1.6), at(0, 23.3, zf + 6.4) * CFrame.Angles(0, math.pi, 0), M.StoneLight, Enum.Material.Slate)

	-- Inside: columns, portraits, a fireplace, the grand stair, the balcony, the throne.
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ zf - 8, zf - 20 }) do
			cylinder(f, "HallColumn", 24, 1.6, CFrame.new(sx * 25, 13.5, z) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
		end
		for k = 0, 1 do
			local z = zf - 6 - k * 4.5
			wall("PortraitFrame", Vector3.new(0.3, 4.6, 3.4), at(sx * (hw / 2 - 1.15), 9, z), M.Trim, Enum.Material.Metal)
			wall("Portrait", Vector3.new(0.32, 3.8, 2.6), at(sx * (hw / 2 - 1.2), 9, z), k == 0 and Color3.fromRGB(70, 40, 60) or Color3.fromRGB(40, 50, 70), Enum.Material.Fabric)
		end
	end
	wall("Fireplace", Vector3.new(10, 7, 2), at(0, 4.5, zb + 2), M.StoneLight)
	wall("FireplaceMouth", Vector3.new(6, 4, 1), at(0, 3.5, zb + 2.6), Color3.fromRGB(20, 16, 18), Enum.Material.Slate)
	local fire = block(f, "Fire", Vector3.new(4, 1.6, 0.6), at(0, 2.4, zb + 2.8), Color3.fromRGB(255, 120, 40), Enum.Material.Neon)
	local fl = Instance.new("PointLight")
	fl.Color = Color3.fromRGB(255, 140, 60)
	fl.Range = 20
	fl.Brightness = 1.4
	fl.Parent = fire
	wall("Mantel", Vector3.new(11, 0.6, 2.6), at(0, 8.2, zb + 2.3), M.Trim, Enum.Material.Wood)
	wall("Balcony", Vector3.new(hw - 4, 1.2, 8), at(0, 12, zb + 5), M.StoneLight, Enum.Material.Marble)
	wall("BalconyRail", Vector3.new(hw - 18, 2.5, 0.4), at(-9, 13.8, zb + 9), M.Trim, Enum.Material.Metal)
	for k = 0, 10 do
		wall("GrandStair", Vector3.new(10, 1.1, 2), at(16, 1.6 + k * 1.05, zf - 9 - k * 1.6), M.Floor, Enum.Material.Fabric)
	end
	wall("StairRail", Vector3.new(0.4, 2.2, 18), at(10.8, 7.5, zf - 17) * CFrame.Angles(math.rad(-33), 0, 0), M.Trim, Enum.Material.Metal)
	-- DIO's throne in the middle of the balcony.
	wall("ThroneSeat", Vector3.new(4, 1.2, 3.4), at(0, 13.6, zb + 4), M.Floor, Enum.Material.Fabric)
	wall("ThroneBack", Vector3.new(4.4, 7, 0.8), at(0, 16.6, zb + 2.2), M.Trim, Enum.Material.Foil)
	wall("ThroneCrest", Vector3.new(2, 2, 0.6), at(0, 20.6, zb + 2.2) * CFrame.Angles(0, 0, math.pi / 4), M.Trim, Enum.Material.Foil)
	for _, sx in ipairs({ -1, 1 }) do
		wall("ThroneArm", Vector3.new(0.7, 1.6, 3.4), at(sx * 2.3, 14.2, zb + 4), M.Trim, Enum.Material.Foil)
	end
	wall("Coffin", Vector3.new(3, 1.4, 7), at(-20, 13.3, zb + 5), Color3.fromRGB(50, 30, 26), Enum.Material.Wood)
	wall("CoffinCross", Vector3.new(0.4, 0.1, 3), at(-20, 14.05, zb + 5), M.Trim, Enum.Material.Metal)
	for _, x in ipairs({ -12, 12 }) do
		local ch = wall("Chandelier", Vector3.new(5, 1, 5), at(x, 21, hz + 2), M.Trim, Enum.Material.Metal)
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			glow("Candle", Vector3.new(0.3, 0.8, 0.3), at(x + math.cos(a) * 2.3, 21.9, hz + 2 + math.sin(a) * 2.3))
		end
		local light = Instance.new("PointLight")
		light.Color = M.Window
		light.Range = 34
		light.Brightness = 1.4
		light.Parent = ch
		wall("ChandelierChain", Vector3.new(0.2, 4, 0.2), at(x, 23.5, hz + 2), M.Iron, Enum.Material.Metal)
	end

	-------------------------------------------------------------------
	-- The wings: the LIBRARY (west) and the BEDCHAMBER (east)
	-------------------------------------------------------------------
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = sx * 31, sx * 49
		local mx, wz, wd, wh = (x0 + x1) / 2, -22, 24, 18
		wall("WingFloor", Vector3.new(18, 1, wd), at(mx, 1, wz), M.Floor, Enum.Material.WoodPlanks)
		wall("WingOuter", Vector3.new(2, wh, wd), at(x1, wh / 2, wz))
		wall("WingBack", Vector3.new(20, wh, 2), at(mx - sx, wh / 2, wz - wd / 2))
		wall("WingFront", Vector3.new(18, wh, 2), at(mx, wh / 2, wz + wd / 2))
		wall("WingCeiling", Vector3.new(20, 1.6, wd + 2), at(mx, wh + 0.8, wz), M.Roof)
		wedge(f, "WingRoof", Vector3.new(20, 6, wd / 2 + 1), at(mx, wh + 4.6, wz + wd / 4 + 0.5), M.Roof, Enum.Material.Slate)
		wedge(f, "WingRoof", Vector3.new(20, 6, wd / 2 + 1), at(mx, wh + 4.6, wz - wd / 4 - 0.5) * CFrame.Angles(0, math.pi, 0), M.Roof, Enum.Material.Slate)
		for k = -1, 1 do
			archWindow(mx + k * 5.5, 8, wz + wd / 2 + 1.1, 2.6, 5)
			archWindow(x1 + sx * 1.1, 8, wz + k * 6.5, 2.6, 5, true)
		end
		wall("WingCornice", Vector3.new(20, 0.8, 1.4), at(mx, wh - 0.2, wz + wd / 2 + 0.6), M.StoneLight)
	end
	-- Library: tall shelves of books, a ladder, a reading desk with candles.
	for _, z in ipairs({ -33, -11 }) do
		for k = 0, 2 do
			local x = -35 - k * 5
			wall("Bookshelf", Vector3.new(4.6, 12, 1.6), at(x, 7, z + (z < -20 and 1 or -1)), Color3.fromRGB(70, 44, 30), Enum.Material.Wood)
			for r = 0, 4 do
				wall("Books", Vector3.new(4.2, 1.6, 0.3), at(x, 2.6 + r * 2.2, z + (z < -20 and 1.9 or -1.9)), BOOKS[(k + r) % #BOOKS + 1], Enum.Material.Fabric)
			end
		end
	end
	wall("Ladder", Vector3.new(1.6, 12, 0.3), at(-40, 7, -31) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(110, 76, 44), Enum.Material.Wood)
	wall("Desk", Vector3.new(6, 0.6, 3.4), at(-40, 3.6, -22), Color3.fromRGB(80, 50, 32), Enum.Material.Wood)
	for _, dx in ipairs({ -2.6, 2.6 }) do
		wall("DeskLeg", Vector3.new(0.5, 2.2, 3), at(-40 + dx, 2.3, -22), Color3.fromRGB(64, 40, 26), Enum.Material.Wood)
	end
	glow("Candle", Vector3.new(0.3, 0.9, 0.3), at(-42.2, 4.4, -21.2))
	wall("Globe", Vector3.new(1.6, 1.6, 1.6), at(-46, 2.8, -15), Color3.fromRGB(60, 100, 120), Enum.Material.SmoothPlastic)
	wall("Armchair", Vector3.new(3, 2, 3), at(-36, 2.5, -17), M.Floor, Enum.Material.Fabric)
	-- Bedchamber: a four-poster bed, a wardrobe, a tall mirror.
	wall("Bed", Vector3.new(7, 1.6, 9), at(42, 2.3, -27), Color3.fromRGB(120, 24, 36), Enum.Material.Fabric)
	wall("Pillow", Vector3.new(5, 0.6, 1.6), at(42, 3.4, -31), Color3.fromRGB(236, 230, 220), Enum.Material.Fabric)
	for _, px in ipairs({ -3.3, 3.3 }) do
		for _, pz in ipairs({ -4.3, 4.3 }) do
			wall("BedPost", Vector3.new(0.5, 10, 0.5), at(42 + px, 6, -27 + pz), M.Trim, Enum.Material.Wood)
		end
	end
	wall("Canopy", Vector3.new(7.4, 0.4, 9.4), at(42, 11, -27), Color3.fromRGB(90, 18, 30), Enum.Material.Fabric)
	wall("BedsideTable", Vector3.new(2.4, 2.4, 2.4), at(36.6, 2.7, -31), Color3.fromRGB(70, 44, 30), Enum.Material.Wood)
	wall("Wardrobe", Vector3.new(6, 11, 2.6), at(42, 6.5, -12.6), Color3.fromRGB(60, 38, 26), Enum.Material.Wood)
	wall("Mirror", Vector3.new(0.3, 7, 3), at(47.8, 6, -20), Color3.fromRGB(190, 200, 210), Enum.Material.Glass)
	wall("MirrorFrame", Vector3.new(0.25, 7.6, 3.6), at(47.9, 6, -20), M.Trim, Enum.Material.Metal)

	-------------------------------------------------------------------
	-- Towers at the front corners (the east one has the clock)
	-------------------------------------------------------------------
	for _, sx in ipairs({ -1, 1 }) do
		local tx, tz = sx * (hw / 2 + 2), zf - 2
		wall("Tower", Vector3.new(12, 40, 12), at(tx, 20, tz))
		for y = 10, 34, 8 do
			archWindow(tx, y, tz + 6.1, 2, 3.4)
		end
		wall("TowerBand", Vector3.new(12.8, 0.8, 12.8), at(tx, 26, tz), M.StoneLight)
		wall("TowerBalcony", Vector3.new(14, 0.8, 14), at(tx, 40.4, tz), M.StoneLight)
		for k = 0, 4 do
			local s = 13 - k * 2.6
			wall("Spire", Vector3.new(s, 3, s), at(tx, 41.5 + k * 3, tz), M.Roof)
		end
		wall("SpireTip", Vector3.new(0.4, 6, 0.4), at(tx, 57, tz), M.Trim, Enum.Material.Metal)
	end
	cylinder(f, "Clock", 0.6, 8, at(hw / 2 + 2, 31, zf + 4.3) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(236, 226, 196), Enum.Material.SmoothPlastic)
	cylinder(f, "ClockRim", 0.5, 9, at(hw / 2 + 2, 31, zf + 4.15) * CFrame.Angles(0, math.pi / 2, 0), M.Trim, Enum.Material.Metal)
	wall("ClockHand", Vector3.new(0.3, 3.2, 0.2), at(hw / 2 + 2, 32.4, zf + 4.7), M.Iron, Enum.Material.Metal)
	wall("ClockHand", Vector3.new(2.4, 0.3, 0.2), at(hw / 2 + 3, 31, zf + 4.7), M.Iron, Enum.Material.Metal)

	-------------------------------------------------------------------
	-- The graveyard (west court) and the crypt
	-------------------------------------------------------------------
	for k = 0, 11 do
		local gx, gz = -44 + (k % 4) * 6, 12 + math.floor(k / 4) * 8
		wall("Tombstone", Vector3.new(2.2, 3 + (k % 3) * 0.6, 0.6), at(gx, 1.8, gz) * CFrame.Angles(0, 0, (k % 5 - 2) * 0.05), Color3.fromRGB(130, 126, 134), Enum.Material.Granite)
		if k % 3 == 0 then
			wall("TombCross", Vector3.new(1.6, 0.4, 0.5), at(gx, 3.6, gz), Color3.fromRGB(130, 126, 134), Enum.Material.Granite)
		end
	end
	for _, z in ipairs({ 6, 38 }) do
		wall("GraveFence", Vector3.new(28, 2, 0.3), at(-34, 1.6, z), M.Iron, Enum.Material.Metal)
	end
	-- The crypt: a mausoleum with an open door, a sarcophagus inside.
	local cx, cz = -40, 44
	wall("CryptFloor", Vector3.new(10, 1, 8), at(cx, 1, cz), MARBLE_D, Enum.Material.Marble)
	wall("CryptBack", Vector3.new(10, 9, 1), at(cx, 5.5, cz + 3.5), M.StoneLight)
	for _, sx in ipairs({ -1, 1 }) do
		wall("CryptSide", Vector3.new(1, 9, 8), at(cx + sx * 4.5, 5.5, cz), M.StoneLight)
		wall("CryptFront", Vector3.new(3, 9, 1), at(cx + sx * 3.5, 5.5, cz - 3.5), M.StoneLight)
		cylinder(f, "CryptColumn", 9, 1, CFrame.new(cx + sx * 2.4, 5.5, cz - 4.6) * CFrame.Angles(0, 0, math.pi / 2) + Vector3.new(c.X, 0, c.Z), MARBLE, Enum.Material.Marble)
	end
	wall("CryptRoof", Vector3.new(11, 1, 10), at(cx, 10.5, cz - 0.5), M.Stone)
	wedge(f, "CryptPediment", Vector3.new(11, 2.4, 1), at(cx, 12.2, cz - 5) * CFrame.Angles(0, math.pi, 0), M.StoneLight, Enum.Material.Slate)
	wall("Sarcophagus", Vector3.new(3, 2.2, 5), at(cx, 2.6, cz + 0.5), MARBLE, Enum.Material.Marble)
	for _, d in ipairs({ { 38, 22 }, { -48, 4 }, { 46, 46 } }) do
		wall("DeadTree", Vector3.new(1.4, 14, 1.4), at(d[1], 7, d[2]), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
		wall("DeadBranch", Vector3.new(7, 0.7, 0.7), at(d[1] + 2, 11, d[2]) * CFrame.Angles(0, 0, 0.5), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
		wall("DeadBranch", Vector3.new(5, 0.6, 0.6), at(d[1] - 1.5, 9, d[2]) * CFrame.Angles(0, 0.8, -0.6), Color3.fromRGB(46, 36, 30), Enum.Material.Wood)
	end
	local post = wall("MansionSign", Vector3.new(14, 3, 1), at(16, 3.5, 52), M.Iron, Enum.Material.Metal)
	sign(post, Enum.NormalId.Front, "DIO'S MANSION", M.Window, nil, Enum.Font.Fondamento)
	sign(post, Enum.NormalId.Back, "DIO'S MANSION", M.Window, nil, Enum.Font.Fondamento)

	-- The diary's hiding places.
	hide("Throne", 0, 14.6, zb + 4)
	hide("Library", -40, 4.3, -22)
	hide("Bedside", 36.6, 4.3, -31)
	hide("Crypt", cx, 4.1, cz + 0.5)
	hide("Mantel", 2.5, 8.9, zb + 2.3)
	hide("Coffin", -20, 14.4, zb + 5)
	if npcs then
		npcMarker(npcs, "Mansion Butler", "Spectator", c + Vector3.new(4, 0, 40), 8, "The master is resting. Do not wake him.|He keeps a diary... he hides it somewhere in this house. I dare not look.|They say whoever reads it learns the way to Heaven.")
	end
	f.Parent = parent
	return f
end

local function buildColosseum(parent, npcs)
	local c = XD.Colosseum
	local f = Instance.new("Model")
	f.Name = "Colosseum"
	local STONE, STONE_D, SAND = Color3.fromRGB(214, 190, 150), Color3.fromRGB(176, 150, 112), Color3.fromRGB(226, 204, 156)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Arena", Vector3.new(60, 0.6, 60), at(0, 0.3, 0), SAND, Enum.Material.Sand)
	cylinder(f, "ArenaRound", 0.7, 62, at(0, 0.35, 0) * CFrame.Angles(0, 0, math.pi / 2), SAND, Enum.Material.Sand)
	local N, R = 32, 44
	for k = 0, N - 1 do
		local a = k / N * math.pi * 2
		local gate = k % 8 == 0
		local ruin = (k * 7) % 11
		local tiers = gate and 1 or (ruin < 3 and 1 or (ruin < 6 and 2 or 3))
		local cf = CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0)
		local seg = 2 * math.pi * R / N
		for t = 1, tiers do
			local y0 = (t - 1) * 11
			-- Two piers with an arch between them.
			for _, s in ipairs({ -1, 1 }) do
				block(f, "Pier", Vector3.new(2.2, 9, 3), cf * CFrame.new(s * (seg / 2 - 1.1), y0 + 4.5, -R), STONE, Enum.Material.Sandstone)
			end
			block(f, "Arch", Vector3.new(seg + 0.2, 2, 3), cf * CFrame.new(0, y0 + 10, -R), STONE_D, Enum.Material.Sandstone)
			block(f, "ArchCap", Vector3.new(seg * 0.5, 1, 3), cf * CFrame.new(0, y0 + 8.6, -R), STONE_D, Enum.Material.Sandstone)
		end
		-- Seats: rows stepping up and back (none at the gates).
		if not gate then
			for row = 0, 3 do
				block(f, "Seat", Vector3.new(seg * (31 + row * 3) / R + 0.4, 1.6, 3), cf * CFrame.new(0, 2.6 + row * 1.6, -(32 + row * 3)), STONE_D, Enum.Material.Sandstone)
			end
		end
	end
	-- The podium wall round the arena (open at the four gates).
	for k = 0, 31 do
		if k % 8 ~= 0 then
			local a = k / 32 * math.pi * 2
			block(f, "Podium", Vector3.new(6.4, 3.2, 1.2), CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1.6, -30.5), STONE, Enum.Material.Sandstone)
		end
	end
	-- Fallen blocks of the ruin.
	for k = 1, 9 do
		local a = k * 2.1
		block(f, "Rubble", Vector3.new(3, 2, 4), CFrame.new(c.X, 0, c.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1, -(48 + (k % 3) * 2)) * CFrame.Angles(0.3 * (k % 2), k, 0.2), STONE_D, Enum.Material.Sandstone)
	end
	placeSign(f, "THE COLOSSEUM", c.X, c.Z + 54, 0)
	if npcs then
		npcMarker(npcs, "Gladiator Fan", "Spectator", c + Vector3.new(0, 0, 52), 8, "Nobody has fought here in two thousand years... until today.|Step into the sand if you dare.|They say a Requiem was awakened in a place like this.")
	end
	f.Parent = parent
	return f
end

local function buildPrison(parent, npcs)
	local c = XD.Prison
	local f = Instance.new("Model")
	f.Name = "Prison"
	local CONCRETE, CONCRETE_D, ROOF, BAR, LIGHT = Color3.fromRGB(176, 174, 166), Color3.fromRGB(130, 128, 122), Color3.fromRGB(80, 90, 96), Color3.fromRGB(60, 62, 66), Color3.fromRGB(255, 250, 200)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Yard", Vector3.new(88, 0.6, 88), at(0, 0.3, 0), Color3.fromRGB(150, 140, 120), Enum.Material.Concrete)
	-- The outer wall (a gate in the east side, facing the town).
	local H = 16
	block(f, "WallN", Vector3.new(92, H, 2), at(0, H / 2, -45), CONCRETE, Enum.Material.Concrete)
	block(f, "WallS", Vector3.new(92, H, 2), at(0, H / 2, 45), CONCRETE, Enum.Material.Concrete)
	block(f, "WallW", Vector3.new(2, H, 92), at(-45, H / 2, 0), CONCRETE, Enum.Material.Concrete)
	for _, s in ipairs({ -1, 1 }) do
		block(f, "WallE", Vector3.new(2, H, 38), at(45, H / 2, s * 26), CONCRETE, Enum.Material.Concrete)
	end
	block(f, "GateLintel", Vector3.new(2, 4, 14), at(45, H - 2, 0), CONCRETE_D, Enum.Material.Concrete)
	for z = -6, 6, 1.5 do
		block(f, "GateBar", Vector3.new(0.3, 12, 0.3), at(46.2, 6, z), BAR, Enum.Material.Metal)
	end
	-- Barbed wire along the top.
	for _, side in ipairs({ { 0, -45, 92, 0.4 }, { 0, 45, 92, 0.4 }, { -45, 0, 0.4, 92 } }) do
		block(f, "Wire", Vector3.new(side[3], 0.3, side[4]), at(side[1], H + 1.2, side[2]), BAR, Enum.Material.Metal)
	end
	-- Watchtowers at the corners, searchlights on top.
	for _, cx in ipairs({ -45, 45 }) do
		for _, cz in ipairs({ -45, 45 }) do
			block(f, "TowerLeg", Vector3.new(4, 26, 4), at(cx, 13, cz), CONCRETE_D, Enum.Material.Concrete)
			block(f, "TowerCabin", Vector3.new(9, 6, 9), at(cx, 29, cz), CONCRETE, Enum.Material.Concrete)
			block(f, "TowerWindow", Vector3.new(9.2, 2, 9.2), at(cx, 30, cz), Color3.fromRGB(40, 44, 52), Enum.Material.Glass, { Transparency = 0.3 })
			block(f, "TowerRoof", Vector3.new(11, 1, 11), at(cx, 32.5, cz), ROOF, Enum.Material.Metal)
			local lamp = block(f, "Searchlight", Vector3.new(1.6, 1.6, 2.4), at(cx, 34, cz) * CFrame.Angles(-0.5, math.atan2(-cx, -cz), 0), LIGHT, Enum.Material.Neon)
			local spot = Instance.new("SpotLight")
			spot.Range = 60
			spot.Angle = 30
			spot.Brightness = 3
			spot.Face = Enum.NormalId.Front
			spot.Parent = lamp
		end
	end
	-- The cell block: two storeys, barred windows, a walkway.
	local bw, bd, bh, bz = 56, 16, 18, -26
	block(f, "CellBlock", Vector3.new(bw, bh, bd), at(0, bh / 2, bz), CONCRETE_D, Enum.Material.Concrete)
	block(f, "CellRoof", Vector3.new(bw + 2, 1, bd + 2), at(0, bh + 0.5, bz), ROOF, Enum.Material.Metal)
	for floor = 0, 1 do
		for k = -6, 6 do
			local x, y = k * 4, 5 + floor * 8
			block(f, "CellWindow", Vector3.new(2.2, 3, 0.2), at(x, y, bz + bd / 2 + 0.1), Color3.fromRGB(26, 26, 30), Enum.Material.Slate)
			for b = -1, 1 do
				block(f, "CellBar", Vector3.new(0.15, 3, 0.15), at(x + b * 0.6, y, bz + bd / 2 + 0.3), BAR, Enum.Material.Metal)
			end
		end
	end
	block(f, "Walkway", Vector3.new(bw, 0.6, 3), at(0, 9, bz + bd / 2 + 1.5), CONCRETE, Enum.Material.Metal)
	block(f, "WalkwayRail", Vector3.new(bw, 2, 0.2), at(0, 10.3, bz + bd / 2 + 3), BAR, Enum.Material.Metal)
	local plate = block(f, "PrisonSign", Vector3.new(26, 3.2, 0.4), at(0, bh - 2.5, bz + bd / 2 + 0.25), Color3.fromRGB(30, 60, 50), Enum.Material.Metal)
	sign(plate, Enum.NormalId.Front, "GREEN DOLPHIN STREET PRISON", Color3.fromRGB(230, 240, 220), nil, Enum.Font.Oswald)
	-- The yard: a hoop, benches, a pull-up bar.
	block(f, "HoopPole", Vector3.new(0.6, 10, 0.6), at(-30, 5, 26), BAR, Enum.Material.Metal)
	block(f, "Backboard", Vector3.new(6, 4, 0.3), at(-30, 10, 25.4), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic)
	cylinder(f, "Hoop", 0.3, 2.4, at(-30, 9, 24.2) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(220, 90, 40), Enum.Material.Metal)
	for k = 0, 2 do
		block(f, "Bench", Vector3.new(8, 1, 2), at(10 + k * 10, 1.2, 30), Color3.fromRGB(110, 80, 50), Enum.Material.Wood)
	end
	block(f, "PullUpBar", Vector3.new(6, 0.3, 0.3), at(30, 7, 10), BAR, Enum.Material.Metal)
	for _, s in ipairs({ -1, 1 }) do
		block(f, "PullUpPost", Vector3.new(0.4, 7, 0.4), at(30 + s * 3, 3.5, 10), BAR, Enum.Material.Metal)
	end
	placeSign(f, "GREEN DOLPHIN ST.", c.X + 56, c.Z + 12, math.pi / 2)
	if npcs then
		npcMarker(npcs, "Prison Guard", "Guard", c + Vector3.new(52, 0, 0), 6, "Visiting hours are over.|An inmate went missing from her cell. Again.|The priest walks the yard at night. He gives me the creeps.")
	end
	f.Parent = parent
	return f
end

local function buildLaunchSite(parent, npcs)
	local c = XD.Launch
	local f = Instance.new("Model")
	f.Name = "LaunchSite"
	local PAD, STEEL, RED, WHITE, DARK = Color3.fromRGB(150, 150, 146), Color3.fromRGB(196, 70, 50), Color3.fromRGB(200, 40, 36), Color3.fromRGB(240, 240, 236), Color3.fromRGB(50, 52, 58)
	local function at(x, y, z)
		return CFrame.new(c.X + x, y, c.Z + z)
	end
	block(f, "Pad", Vector3.new(50, 1.2, 50), at(0, 0.6, 0), PAD, Enum.Material.Concrete)
	block(f, "FlameTrench", Vector3.new(10, 0.2, 30), at(-8, 1.25, 0), DARK, Enum.Material.Slate)
	-- The rocket: a white body in stages, a nose cone, four fins.
	local rx, rz = -8, 0
	cylinder(f, "RocketStage1", 22, 7, at(rx, 13, rz) * CFrame.Angles(0, 0, math.pi / 2), WHITE, Enum.Material.SmoothPlastic)
	cylinder(f, "RocketBand", 1.2, 7.2, at(rx, 24, rz) * CFrame.Angles(0, 0, math.pi / 2), DARK, Enum.Material.Metal)
	cylinder(f, "RocketStage2", 14, 6, at(rx, 31.6, rz) * CFrame.Angles(0, 0, math.pi / 2), WHITE, Enum.Material.SmoothPlastic)
	cylinder(f, "RocketBand", 1, 6.2, at(rx, 38.8, rz) * CFrame.Angles(0, 0, math.pi / 2), RED, Enum.Material.SmoothPlastic)
	for k = 0, 4 do
		local d = 5.6 - k * 1.1
		cylinder(f, "NoseCone", 1.6, d, at(rx, 40 + k * 1.6, rz) * CFrame.Angles(0, 0, math.pi / 2), k % 2 == 0 and WHITE or RED, Enum.Material.SmoothPlastic)
	end
	for k = 0, 3 do
		local a = k * math.pi / 2
		wedge(f, "Fin", Vector3.new(0.5, 6, 4), CFrame.new(c.X + rx, 0, c.Z + rz) * CFrame.Angles(0, a, 0) * CFrame.new(0, 5, -5), RED, Enum.Material.SmoothPlastic)
	end
	-- The launch tower: four steel legs with cross-braces, two swing arms to the rocket.
	local tx, tz, TH = 8, 0, 56
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			block(f, "TowerLeg", Vector3.new(1, TH, 1), at(tx + sx * 3, TH / 2 + 1, tz + sz * 3), STEEL, Enum.Material.Metal)
		end
	end
	for y = 6, TH, 6 do
		for _, sz in ipairs({ -1, 1 }) do
			block(f, "Brace", Vector3.new(6.8, 0.5, 0.5), at(tx, y, tz + sz * 3), STEEL, Enum.Material.Metal)
			block(f, "Brace", Vector3.new(0.5, 0.5, 6.8), at(tx + sz * 3, y, tz), STEEL, Enum.Material.Metal)
		end
		block(f, "Cross", Vector3.new(0.4, 8.4, 0.4), at(tx, y - 3, tz + 3) * CFrame.Angles(0, 0, 0.78), STEEL, Enum.Material.Metal)
	end
	for _, y in ipairs({ 20, 36 }) do
		block(f, "SwingArm", Vector3.new(10, 1, 2), at(tx - 7, y, tz), STEEL, Enum.Material.Metal)
		block(f, "Platform", Vector3.new(8, 0.6, 8), at(tx, y - 0.2, tz), DARK, Enum.Material.DiamondPlate)
	end
	block(f, "TowerTop", Vector3.new(8, 0.6, 8), at(tx, TH + 1, tz), DARK, Enum.Material.DiamondPlate)
	local beacon = block(f, "Beacon", Vector3.new(1.2, 1.2, 1.2), at(tx, TH + 2, tz), RED, Enum.Material.Neon)
	local bl = Instance.new("PointLight")
	bl.Color = RED
	bl.Range = 24
	bl.Parent = beacon
	-- Fuel tanks and pipes.
	for k, z in ipairs({ -16, 16 }) do
		local tank = block(f, "FuelTank", Vector3.new(9, 9, 9), at(18, 5.5, z), WHITE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
		tank.Shape = Enum.PartType.Ball
		block(f, "TankLegs", Vector3.new(6, 2, 6), at(18, 1.6, z), DARK, Enum.Material.Metal)
		block(f, "Pipe", Vector3.new(10, 0.8, 0.8), at(12, 2, z * (k == 1 and 0.6 or 0.6)), DARK, Enum.Material.Metal)
	end
	-- The control bunker, half sunk behind a berm.
	block(f, "Bunker", Vector3.new(16, 6, 10), at(0, 3, 38), PAD, Enum.Material.Concrete)
	block(f, "BunkerSlit", Vector3.new(12, 1, 0.4), at(0, 4.4, 32.9), Color3.fromRGB(80, 200, 255), Enum.Material.Neon)
	wedge(f, "Berm", Vector3.new(18, 5, 6), at(0, 2.5, 30) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(194, 168, 120), Enum.Material.Sand)
	-- Where Pucci's gravity point is: a painted ring on the pad.
	local ring = block(f, "NewMoonPad", Vector3.new(10, 0.15, 10), at(-8, 1.3, 16), Color3.fromRGB(150, 220, 140), Enum.Material.Neon, { CanCollide = false, Transparency = 0.5 })
	ring:SetAttribute("HeavenPoint", true)
	placeSign(f, "CAPE CANAVERAL", c.X, c.Z - 32, math.pi)
	if npcs then
		npcMarker(npcs, "Launch Engineer", "Official", c + Vector3.new(6, 0, 30), 6, "T-minus... oh, it's never launching. Out of fuel since 1870.|Strange fellow came by, said gravity is strongest right on that pad.|He kept muttering words. Spiral staircase... fig tart...")
	end
	f.Parent = parent
	return f
end

local EXTRA = {
	{ "DioMansion", buildMansion, 70, 2 },
	{ "Colosseum", buildColosseum, 60 },
	{ "Prison", buildPrison, 62 },
	{ "LaunchSite", buildLaunchSite, 40 },
}
local EXTRA_AT = { DioMansion = "Mansion", Colosseum = "Colosseum", Prison = "Prison", LaunchSite = "Launch" }

local function buildExtras(parent, flattenGround)
	local npcs = parent:FindFirstChild("NPCSpawns")
	if not npcs and parent.Name == "SBRMap" then
		npcs = Instance.new("Folder")
		npcs.Name = "NPCSpawns"
		npcs.Parent = parent
	end
	local made = {}
	for _, e in ipairs(EXTRA) do
		local existing = parent:FindFirstChild(e[1])
		if existing and (existing:GetAttribute("Version") or 1) < (e[4] or 1) then
			existing:Destroy() -- (an older version: rebuild it)
			existing = nil
		end
		if not existing then
			local c = XD[EXTRA_AT[e[1]]]
			if flattenGround then
				pcall(flatten, c.X, c.Z, e[3])
			end
			table.insert(made, e[2](parent, npcs))
		end
	end
	return made
end

-- Adds the Mansion, Colosseum, Prison and Launch Site to an already-built
-- map (only the ones it doesn't have yet).
function SBRMapBuilder.BuildExtraDistricts(options)
	options = options or {}
	local map = workspace:FindFirstChild("SBRMap")
	origin = options.Origin or (map and map:GetAttribute("Origin")) or Vector3.new(0, 0, 0)
	return buildExtras(map or workspace, options.Flatten ~= false)
end

-- Adds Spiral Heights to an already-built map (or the workspace).
function SBRMapBuilder.BuildGravityDistrict(options)
	options = options or {}
	local map = workspace:FindFirstChild("SBRMap")
	origin = options.Origin or (map and map:GetAttribute("Origin")) or Vector3.new(0, 0, 0)
	local old = (map or workspace):FindFirstChild("GravityDistrict")
	if old then
		return old
	end
	return buildGravityYard(map or workspace, options.Flatten ~= false)
end

function SBRMapBuilder.Build(options)
	options = options or {}
	origin = options.Origin or Vector3.new(0, 0, 0)
	rng = Random.new(options.Seed or 7)

	local old = workspace:FindFirstChild("SBRMap")
	if old then
		old:Destroy()
	end
	root = Instance.new("Model")
	root.Name = "SBRMap"
	root:SetAttribute("Origin", origin)

	if options.Terrain ~= false then
		buildTerrain()
	end
	if options.Lighting ~= false then
		buildLighting()
	end
	buildRaceGrounds()
	buildChurch()
	buildCamp()
	buildTown()
	buildHeadquarters()
	buildDesert()
	buildUpgrades()
	buildNewPlaces()
	buildGravityYard(root, options.Terrain ~= false)
	buildExtras(root, options.Terrain ~= false) -- (before the detail pass, so no clutter lands inside)
	buildRaceDetail()
	buildCampDetail()
	buildDesertDetail() -- last: fills only the open ground left over
	buildNPCMarkers()
	root.Parent = workspace

	local count = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			count = count + 1
		end
	end
	print(("[SBRMapBuilder] Built SBRMap with %d parts at %s. Remember File > Save."):format(count, tostring(origin)))
	return root
end

return SBRMapBuilder
```
