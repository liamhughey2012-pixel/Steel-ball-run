---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# RaidArena

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `RaidArena` (capitals matter) |

**What it does:** The BOSS RAID's own place: a HUGE DIO's Mansion, far away from the map (TuskConfig.Raid.ArenaOrigin), built the first time a raid needs it. Nothing else is out there: a dark stone island in the night with an iron fence round it, so only the raid party is ever in it. the court: a long drive lined with lamps and dead trees, a giant fountain with DIO's golden statue, a graveyard (where the zombies climb out) and a rose garden the mansion: a hall 200 wide, 120 deep and 80 high with a red carpet, a checkered marble floor, eight giant columns, two grand staircases up to a balcony with DIO's throne, three chandeliers, a rose window and tall glowing windows; spired towers 160 high at the corners and a giant clock RaidArena.ensure("Train") builds Funny Valentine's: the President's train on a sunset railroad (below). RaidArena.ensure() builds it (once) and returns the spots the raid uses: { Center, Entrance(i, n), Boss, Graveyard, Victory(i, n), Facing }.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **RaidArena**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	RaidArena  (ServerScriptService.SpinServer.RaidArena)

	The BOSS RAID's own place: a HUGE DIO's Mansion, far away from the map
	(TuskConfig.Raid.ArenaOrigin), built the first time a raid needs it.
	Nothing else is out there: a dark stone island in the night with an
	iron fence round it, so only the raid party is ever in it.
	  * the court: a long drive lined with lamps and dead trees, a giant
	    fountain with DIO's golden statue, a graveyard (where the zombies
	    climb out) and a rose garden
	  * the mansion: a hall 200 wide, 120 deep and 80 high with a red
	    carpet, a checkered marble floor, eight giant columns, two grand
	    staircases up to a balcony with DIO's throne, three chandeliers, a
	    rose window and tall glowing windows; spired towers 160 high at the
	    corners and a giant clock
	RaidArena.ensure("Train") builds Funny Valentine's: the President's
	train on a sunset railroad (below).
	RaidArena.ensure() builds it (once) and returns the spots the raid uses:
	{ Center, Entrance(i, n), Boss, Graveyard, Victory(i, n), Facing }.
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)

local RaidArena = {}
local cfg = TuskConfig.Raid or {}
local built

local C = {
	Stone = Color3.fromRGB(64, 58, 70),
	StoneLight = Color3.fromRGB(100, 92, 108),
	Roof = Color3.fromRGB(36, 30, 44),
	Trim = Color3.fromRGB(150, 120, 60),
	Window = Color3.fromRGB(255, 196, 110),
	Carpet = Color3.fromRGB(130, 22, 32),
	Marble = Color3.fromRGB(226, 220, 214),
	MarbleDark = Color3.fromRGB(56, 50, 60),
	Iron = Color3.fromRGB(28, 26, 30),
	Ground = Color3.fromRGB(70, 64, 60),
	Gold = Color3.fromRGB(212, 170, 60),
	Hedge = Color3.fromRGB(40, 70, 46),
	Bone = Color3.fromRGB(200, 196, 200),
}

local function build(origin)
	local model = Instance.new("Model")
	model.Name = "RaidMansion"
	local function part(name, size, cf, color, material, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = CFrame.new(origin) * cf
		p.Color = color or C.Stone
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if props then
			for k, v in pairs(props) do
				p[k] = v
			end
		end
		p.Parent = model
		return p
	end
	local function glow(name, size, cf, range)
		local p = part(name, size, cf, C.Window, Enum.Material.Neon)
		if range then
			local l = Instance.new("PointLight")
			l.Color = C.Window
			l.Range = range
			l.Brightness = 1.4
			l.Parent = p
		end
		return p
	end
	local function cyl(name, length, d, cf, color, material)
		local p = part(name, Vector3.new(length, d, d), cf, color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function at(x, y, z)
		return CFrame.new(x, y, z)
	end

	-- The island and the fence round it.
	part("Island", Vector3.new(520, 20, 520), at(0, -10, 40), C.Ground, Enum.Material.Cobblestone)
	part("Drive", Vector3.new(30, 0.4, 210), at(0, 0.2, 100), C.StoneLight, Enum.Material.Pavement)
	for k = -26, 26 do
		local x = k * 9.5
		if math.abs(x) > 22 then
			part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, 230), C.Iron, Enum.Material.Metal)
		end
		part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, -160), C.Iron, Enum.Material.Metal)
	end
	for k = -20, 20 do
		local z = 35 + k * 9.75
		for _, x in ipairs({ -250, 250 }) do
			part("FenceBar", Vector3.new(0.8, 18, 0.8), at(x, 9, z), C.Iron, Enum.Material.Metal)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		part("GatePillar", Vector3.new(10, 32, 10), at(sx * 22, 16, 230), C.StoneLight)
		glow("GateLamp", Vector3.new(4, 5, 4), at(sx * 22, 34.5, 230), 50)
	end
	-- Lamps and dead trees along the drive.
	for k = 0, 5 do
		local z = 210 - k * 30
		for _, sx in ipairs({ -1, 1 }) do
			part("LampPost", Vector3.new(1.4, 24, 1.4), at(sx * 22, 12, z), C.Iron, Enum.Material.Metal)
			glow("Lamp", Vector3.new(3, 4, 3), at(sx * 22, 25, z), 40)
			if k % 2 == 1 and not (sx == 1 and k == 1) then -- (none where the fountain is)
				part("DeadTree", Vector3.new(4, 40, 4), at(sx * 60, 20, z), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
				part("DeadBranch", Vector3.new(22, 2, 2), at(sx * 66, 30, z) * CFrame.Angles(0, 0, sx * 0.5), Color3.fromRGB(40, 32, 28), Enum.Material.Wood)
			end
		end
	end
	-- The giant fountain with DIO's golden statue.
	-- (Off to the side of the drive, so nobody has to walk round it.)
	local fx, fz = 105, 170
	cyl("FountainRim", 4, 60, at(fx, 2, fz) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
	cyl("FountainWater", 3.6, 56, at(fx, 2.4, fz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(60, 100, 130), Enum.Material.Glass)
	part("Pedestal", Vector3.new(10, 14, 10), at(fx, 7, fz), C.Marble, Enum.Material.Marble)
	part("StatueLegs", Vector3.new(6, 9, 3), at(fx, 18.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueBody", Vector3.new(8, 8, 4), at(fx, 27, fz), C.Gold, Enum.Material.Foil)
	part("StatueHead", Vector3.new(4.4, 4.4, 4.4), at(fx, 33.5, fz), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx - 5.5, 30, fz) * CFrame.Angles(0, 0, -0.7), C.Gold, Enum.Material.Foil)
	part("StatueArm", Vector3.new(2.4, 10, 2.4), at(fx + 5.5, 31, fz) * CFrame.Angles(0, 0, 2.5), C.Gold, Enum.Material.Foil)
	-- The graveyard (west) and the rose garden (east).
	for k = 0, 17 do
		local gx, gz = -190 + (k % 6) * 14, 60 + math.floor(k / 6) * 22
		part("Tombstone", Vector3.new(6, 8 + (k % 3) * 2, 1.6), at(gx, 4.5, gz) * CFrame.Angles(0, 0, (k % 5 - 2) * 0.05), Color3.fromRGB(120, 116, 124), Enum.Material.Granite)
	end
	for k = 0, 5 do
		part("Hedge", Vector3.new(20, 6, 30), at(110 + (k % 3) * 30, 3, 60 + math.floor(k / 3) * 50), C.Hedge, Enum.Material.Grass)
	end

	-- THE MANSION: the hall (hollow), 200 x 120 x 80, front at z = 0.
	local hw, hd, hh = 200, 120, 80
	local zb = -hd -- the back wall
	-- Checkered marble floor and the red carpet.
	for i = 0, 9 do
		for j = 0, 5 do
			part("FloorTile", Vector3.new(20, 1, 20), at(-90 + i * 20, 0.5, zb + 10 + j * 20), (i + j) % 2 == 0 and C.Marble or C.MarbleDark, Enum.Material.Marble)
		end
	end
	part("Carpet", Vector3.new(18, 0.3, 110), at(0, 1.15, -55), C.Carpet, Enum.Material.Fabric)
	part("HallBack", Vector3.new(hw, hh, 6), at(0, hh / 2, zb))
	for _, sx in ipairs({ -1, 1 }) do
		part("HallSide", Vector3.new(6, hh, hd), at(sx * hw / 2, hh / 2, -hd / 2))
		part("HallFront", Vector3.new(hw / 2 - 18, hh, 6), at(sx * (hw / 4 + 9), hh / 2, 0))
		-- Tall glowing windows on the front and sides.
		for k = 0, 3 do
			glow("Window", Vector3.new(10, 26, 1), at(sx * (30 + k * 18), 30, 3.2))
			glow("WindowHigh", Vector3.new(10, 14, 1), at(sx * (30 + k * 18), 62, 3.2))
			glow("SideWindow", Vector3.new(1, 26, 10), at(sx * (hw / 2 + 3.2), 30, -20 - k * 26))
		end
	end
	part("HallLintel", Vector3.new(36, hh - 44, 6), at(0, 44 + (hh - 44) / 2, 0))
	part("HallCeiling", Vector3.new(hw + 6, 6, hd + 6), at(0, hh + 3, -hd / 2), C.Roof)
	for _, s in ipairs({ -1, 1 }) do
		local w = Instance.new("WedgePart")
		w.Name = "Roof"
		w.Anchored = true
		w.Size = Vector3.new(hw + 12, 40, hd / 2 + 6)
		w.CFrame = CFrame.new(origin) * at(0, hh + 26, -hd / 2 + s * (hd / 4 + 1.5)) * CFrame.Angles(0, s == 1 and math.pi or 0, 0)
		w.Color = C.Roof
		w.Material = Enum.Material.Slate
		w.Parent = model
	end
	-- The rose window over the door.
	cyl("RoseWindow", 1.2, 26, at(0, 60, 3.4) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 40, 50), Enum.Material.Neon)
	-- Inside: eight giant columns.
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 3 do
			cyl("Column", hh - 6, 7, at(sx * 60, (hh - 6) / 2 + 1, -18 - k * 26) * CFrame.Angles(0, 0, math.pi / 2), C.Marble, Enum.Material.Marble)
		end
	end
	-- The balcony across the back, two grand staircases up to it, DIO's throne.
	local by = 34
	part("Balcony", Vector3.new(hw - 12, 3, 26), at(0, by, zb + 16), C.StoneLight, Enum.Material.Marble)
	part("BalconyRail", Vector3.new(hw - 12, 6, 1.4), at(0, by + 4.5, zb + 29), C.Trim, Enum.Material.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 16 do
			part("GrandStair", Vector3.new(22, 2.2, 5), at(sx * 82, 1.6 + k * 2.05, -20 - k * 4.6), C.Carpet, Enum.Material.Fabric)
		end
	end
	part("ThroneSeat", Vector3.new(14, 4, 12), at(0, by + 3.5, zb + 12), C.Carpet, Enum.Material.Fabric)
	part("ThroneBack", Vector3.new(16, 26, 3), at(0, by + 15, zb + 5), C.Gold, Enum.Material.Foil)
	part("ThroneCrest", Vector3.new(7, 7, 2), at(0, by + 30, zb + 5) * CFrame.Angles(0, 0, math.pi / 4), C.Gold, Enum.Material.Foil)
	-- Three chandeliers.
	for _, x in ipairs({ -50, 0, 50 }) do
		part("Chain", Vector3.new(0.6, 14, 0.6), at(x, hh - 7, -55), C.Iron, Enum.Material.Metal)
		local ch = part("Chandelier", Vector3.new(16, 2, 16), at(x, hh - 15, -55), C.Trim, Enum.Material.Metal)
		local l = Instance.new("PointLight")
		l.Color = C.Window
		l.Range = 60
		l.Brightness = 1.6
		l.Parent = ch
		for k = 0, 7 do
			local a = k / 8 * math.pi * 2
			glow("Candle", Vector3.new(0.8, 2.4, 0.8), at(x + math.cos(a) * 7.5, hh - 12.8, -55 + math.sin(a) * 7.5))
		end
	end
	-- Portraits on the walls.
	for _, sx in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			part("PortraitFrame", Vector3.new(1, 18, 14), at(sx * (hw / 2 - 3.6), 22, -30 - k * 30), C.Trim, Enum.Material.Metal)
			part("Portrait", Vector3.new(1.1, 15, 11), at(sx * (hw / 2 - 3.7), 22, -30 - k * 30), k % 2 == 0 and Color3.fromRGB(70, 40, 60) or Color3.fromRGB(40, 50, 70), Enum.Material.Fabric)
		end
	end
	-- Towers at the four corners, with spires; a giant clock on the right front one.
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ 0, zb }) do
			part("Tower", Vector3.new(36, 140, 36), at(sx * (hw / 2 + 14), 70, z), C.Stone)
			for k = 0, 5 do
				local s = 40 - k * 7
				part("Spire", Vector3.new(s, 9, s), at(sx * (hw / 2 + 14), 144 + k * 9, z), C.Roof)
			end
			for y = 20, 120, 25 do
				glow("TowerWindow", Vector3.new(6, 12, 1), at(sx * (hw / 2 + 14), y, z + 18.2))
			end
		end
	end
	cyl("Clock", 2, 28, at(hw / 2 + 14, 100, 19.5) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(236, 226, 196), Enum.Material.SmoothPlastic)
	part("ClockHand", Vector3.new(1.2, 11, 0.6), at(hw / 2 + 14, 105, 20.8), C.Iron, Enum.Material.Metal)
	part("ClockHand", Vector3.new(9, 1.2, 0.6), at(hw / 2 + 18, 100, 20.8), C.Iron, Enum.Material.Metal)
	-- Steps up to the door.
	for k = 0, 3 do
		part("Step", Vector3.new(60 - k * 6, 1.2, 8), at(0, 0.6 + k * 1.2, 22 - k * 5), C.StoneLight)
	end
	-- Always loaded for everyone (with StreamingEnabled the party would
	-- otherwise arrive before it has streamed in).
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	model.Parent = workspace
	return model
end

---------------------------------------------------------------------------
-- FUNNY VALENTINE'S RAID: THE PRESIDENT'S TRAIN. A sunset desert far off
-- the map (TuskConfig.Raid.TrainOrigin): a long railroad curving away
-- through the sand, the President's steam train stopped on it (a black
-- locomotive with a smokestack, its tender, two passenger cars and his
-- private car with the Stars and Stripes on its rear balcony), red mesas
-- and buttes, a mountain behind, dead trees, scrub, and two covered
-- wagons beside the line. Like the manga panels: you ride in down the
-- tracks towards the train.
---------------------------------------------------------------------------
local T = {
	Sand = Color3.fromRGB(222, 176, 112),
	SandDark = Color3.fromRGB(196, 150, 92),
	Ballast = Color3.fromRGB(150, 128, 104),
	Tie = Color3.fromRGB(96, 66, 42),
	Rail = Color3.fromRGB(70, 70, 76),
	Mesa = Color3.fromRGB(190, 96, 58),
	MesaDark = Color3.fromRGB(150, 70, 44),
	Mountain = Color3.fromRGB(110, 104, 84),
	Iron = Color3.fromRGB(30, 30, 34),
	Wheel = Color3.fromRGB(150, 30, 30),
	Car = Color3.fromRGB(120, 72, 40),
	CarDark = Color3.fromRGB(84, 50, 30),
	Roof = Color3.fromRGB(60, 74, 56),
	Window = Color3.fromRGB(255, 214, 140),
	Brass = Color3.fromRGB(214, 170, 70),
	Canvas = Color3.fromRGB(236, 230, 214),
	Wood = Color3.fromRGB(110, 78, 50),
	Tree = Color3.fromRGB(70, 52, 40),
	Scrub = Color3.fromRGB(120, 130, 70),
	Red = Color3.fromRGB(190, 30, 40),
	White = Color3.fromRGB(240, 240, 236),
	Blue = Color3.fromRGB(30, 50, 120),
}

-- Where the track runs: a gentle S-curve along z (x offset by z).
local function trackX(z)
	return math.sin(z / 260) * 46
end
local function trackCF(origin, z, y)
	local x = trackX(z)
	local dx = math.cos(z / 260) * 46 / 260 -- (slope of the curve)
	local here = origin + Vector3.new(x, y, z)
	return CFrame.lookAt(here, here + Vector3.new(dx, 0, 1))
end
RaidArena.trackX = trackX

local function buildTrain(origin)
	local model = Instance.new("Model")
	model.Name = "RaidTrain"
	local function part(name, size, cf, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color or T.Sand
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local function at(x, y, z)
		return CFrame.new(origin + Vector3.new(x, y, z))
	end
	local cyl = Enum.PartType.Cylinder

	-- The desert floor.
	part("Desert", Vector3.new(1000, 20, 1000), at(0, -10, 0), T.Sand, Enum.Material.Sand)
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		part("Dune", Vector3.new(90, 6, 50), at(math.cos(a) * 300, 1, math.sin(a) * 300) * CFrame.Angles(0, a, 0.04), T.SandDark, Enum.Material.Sand)
	end
	-- THE RAILROAD: gravel bed, a tie every 3 studs, two rails, along the curve.
	for z = -460, 460, 3 do
		local cf = trackCF(origin, z, 0)
		part("Ballast", Vector3.new(10, 0.5, 3.1), cf * CFrame.new(0, 0.2, 0), T.Ballast, Enum.Material.Pebble)
		part("Tie", Vector3.new(8, 0.4, 1.3), cf * CFrame.new(0, 0.62, 0), T.Tie, Enum.Material.Wood)
		for _, sx in ipairs({ -2.6, 2.6 }) do
			part("Rail", Vector3.new(0.45, 0.5, 3.05), cf * CFrame.new(sx, 1.05, 0), T.Rail, Enum.Material.Metal)
		end
	end

	-- THE PRESIDENT'S TRAIN, stopped on the line (front towards -z).
	local function onTrack(z, y, x)
		return trackCF(origin, z, y) * CFrame.new(x or 0, 0, 0)
	end
	local function wheels(z0, length)
		for _, dz in ipairs({ -length / 2 + 2.5, length / 2 - 2.5 }) do
			for _, sx in ipairs({ -2.6, 2.6 }) do
				part("Wheel", Vector3.new(0.6, 3, 3), onTrack(z0 + dz, 2.6, sx) * CFrame.Angles(0, 0, 0), T.Wheel, Enum.Material.Metal, cyl)
			end
		end
	end
	-- The locomotive.
	local lz = -70
	part("Boiler", Vector3.new(18, 6.4, 6.4), onTrack(lz - 2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Iron, Enum.Material.Metal, cyl)
	part("BoilerBand", Vector3.new(0.5, 6.8, 6.8), onTrack(lz - 6, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Brass, Enum.Material.Metal, cyl)
	part("BoilerBand", Vector3.new(0.5, 6.8, 6.8), onTrack(lz + 2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), T.Brass, Enum.Material.Metal, cyl)
	part("Smokebox", Vector3.new(1.6, 6.8, 6.8), onTrack(lz - 11.2, 7.2) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(20, 20, 22), Enum.Material.Metal, cyl)
	local stack = part("Smokestack", Vector3.new(2.4, 7, 2.4), onTrack(lz - 9, 13), T.Iron, Enum.Material.Metal)
	part("StackTop", Vector3.new(4.2, 1.6, 4.2), onTrack(lz - 9, 17.2), T.Iron, Enum.Material.Metal)
	part("Dome", Vector3.new(3, 2.4, 3), onTrack(lz - 1, 11.4), T.Brass, Enum.Material.Metal)
	part("Headlamp", Vector3.new(2, 2, 1.4), onTrack(lz - 12.4, 11.6), T.Window, Enum.Material.Neon)
	part("Cab", Vector3.new(8, 8, 7), onTrack(lz + 10, 9), T.CarDark, Enum.Material.Wood)
	part("CabRoof", Vector3.new(9, 0.6, 8.4), onTrack(lz + 10, 13.3), T.Iron, Enum.Material.Metal)
	part("CabWindow", Vector3.new(8.1, 2.2, 2.4), onTrack(lz + 9, 10.6), T.Window, Enum.Material.Neon)
	part("Frame", Vector3.new(7, 1.2, 28), onTrack(lz, 3.6), T.Iron, Enum.Material.Metal)
	local cow = Instance.new("WedgePart")
	cow.Name = "Cowcatcher"
	cow.Anchored = true
	cow.Size = Vector3.new(7, 3, 4)
	cow.CFrame = onTrack(lz - 15.5, 2.4) * CFrame.Angles(0, math.pi, 0)
	cow.Color = T.Wheel
	cow.Material = Enum.Material.Metal
	cow.Parent = model
	for k = 0, 2 do
		for _, sx in ipairs({ -3.4, 3.4 }) do
			part("DriveWheel", Vector3.new(0.6, 5.2, 5.2), onTrack(lz - 4 + k * 5.4, 3.4, sx), T.Wheel, Enum.Material.Metal, cyl)
		end
	end
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Color = ColorSequence.new(Color3.fromRGB(230, 226, 220), Color3.fromRGB(150, 146, 140))
	smoke.Size = NumberSequence.new(2, 9)
	smoke.Transparency = NumberSequence.new(0.2, 1)
	smoke.Lifetime = NumberRange.new(3, 5)
	smoke.Rate = 6
	smoke.Speed = NumberRange.new(6, 9)
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Acceleration = Vector3.new(4, 1, 6)
	smoke.Parent = stack
	-- The tender (coal).
	local tz = lz + 22
	part("Tender", Vector3.new(7.4, 5, 12), onTrack(tz, 5.6), T.Iron, Enum.Material.Metal)
	part("Coal", Vector3.new(6.6, 1.4, 10), onTrack(tz, 8.6), Color3.fromRGB(24, 22, 22), Enum.Material.Slate)
	wheels(tz, 12)
	-- The passenger cars, and the President's car at the back.
	local function car(z0, presidential)
		local len = 30
		part("CarBody", Vector3.new(8, 7, len), onTrack(z0, 7.5), presidential and T.CarDark or T.Car, Enum.Material.Wood)
		part("CarTrim", Vector3.new(8.2, 0.5, len + 0.2), onTrack(z0, 4.4), T.Brass, Enum.Material.Metal)
		part("CarRoof", Vector3.new(9, 1, len + 3), onTrack(z0, 11.5), T.Roof, Enum.Material.Wood)
		part("Clerestory", Vector3.new(5, 1.2, len), onTrack(z0, 12.6), T.Roof, Enum.Material.Wood)
		for k = 0, 7 do
			local wz = z0 - len / 2 + 2.6 + k * 3.55
			for _, sx in ipairs({ -4.05, 4.05 }) do
				part("CarWindow", Vector3.new(0.2, 2.6, 2), onTrack(wz, 8.4, sx), T.Window, Enum.Material.Neon)
			end
		end
		part("CarFrame", Vector3.new(7, 1, len), onTrack(z0, 3.4), T.Iron, Enum.Material.Metal)
		wheels(z0, len)
		-- End platforms with railings.
		for _, e in ipairs({ -1, 1 }) do
			part("Platform", Vector3.new(8, 0.6, 3), onTrack(z0 + e * (len / 2 + 1.5), 4.2), T.Wood, Enum.Material.Wood)
			part("Railing", Vector3.new(8, 2.6, 0.3), onTrack(z0 + e * (len / 2 + 2.9), 5.8), T.Brass, Enum.Material.Metal)
		end
		if presidential then
			-- The Stars and Stripes over the rear balcony.
			local fz = z0 + len / 2 + 3
			part("FlagPole", Vector3.new(0.3, 9, 0.3), onTrack(fz, 9.8, 3.6), T.Brass, Enum.Material.Metal)
			for k = 0, 6 do
				part("FlagStripe", Vector3.new(0.12, 0.6, 5), onTrack(fz + 2.6, 13.8 - k * 0.6, 3.6), k % 2 == 0 and T.Red or T.White, Enum.Material.Fabric)
			end
			part("FlagCanton", Vector3.new(0.14, 2.4, 2.2), onTrack(fz + 1.3, 13.1, 3.6), T.Blue, Enum.Material.Fabric)
			part("PresidentialCrest", Vector3.new(0.3, 2.4, 2.4), onTrack(z0, 8.4, 4.2) * CFrame.Angles(0, 0, math.pi / 2), T.Brass, Enum.Material.Metal, cyl)
		end
	end
	car(tz + 23, false)
	car(tz + 57, false)
	car(tz + 91, true)

	-- Mesas and buttes all round, a mountain behind the train.
	local rocks = {
		{ -220, -260, 70, 46, 60 }, { 160, -300, 90, 64, 40 }, { 280, -120, 40, 70, 46 },
		{ -300, 40, 60, 38, 60 }, { 260, 160, 50, 52, 40 }, { -180, 260, 70, 30, 50 },
		{ 120, 330, 40, 80, 40 }, { -60, -380, 120, 34, 50 }, { 360, 300, 36, 44, 36 },
	}
	for i, m in ipairs(rocks) do
		local x, z, w, h, d = m[1], m[2], m[3], m[4], m[5]
		part("Mesa", Vector3.new(w, h, d), at(x, h / 2, z), T.Mesa, Enum.Material.Sandstone)
		part("MesaCap", Vector3.new(w + 6, 4, d + 6), at(x, h + 2, z), T.MesaDark, Enum.Material.Sandstone)
		part("MesaBase", Vector3.new(w + 18, 8, d + 14), at(x, 4, z) * CFrame.Angles(0, i, 0), T.MesaDark, Enum.Material.Sandstone)
	end
	for _, s in ipairs({ -1, 1 }) do
		local w = Instance.new("WedgePart")
		w.Name = "Mountain"
		w.Anchored = true
		w.Size = Vector3.new(420, 120, 110)
		w.CFrame = CFrame.new(origin + Vector3.new(0, 60, -470 + s * 55)) * CFrame.Angles(0, s == 1 and math.pi or 0, 0)
		w.Color = T.Mountain
		w.Material = Enum.Material.Rock
		w.Parent = model
	end
	-- Dead trees and scrub along the line.
	for k = 0, 15 do
		local z = -420 + k * 56
		local side = k % 2 == 0 and 1 or -1
		local x = trackX(z) + side * (22 + (k % 3) * 9)
		part("DeadTree", Vector3.new(1.6, 22, 1.6), at(x, 11, z), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(10, 1, 1), at(x + side * 3, 17, z) * CFrame.Angles(0, 0, side * 0.6), T.Tree, Enum.Material.Wood)
		part("Branch", Vector3.new(8, 0.8, 0.8), at(x - side * 2, 20, z) * CFrame.Angles(0, 0.8, -side * 0.7), T.Tree, Enum.Material.Wood)
		part("Scrub", Vector3.new(5, 2.4, 5), at(x - side * 8, 1.2, z + 12), T.Scrub, Enum.Material.Grass)
	end
	-- Two covered wagons beside the line (the panel by the train).
	for i, z in ipairs({ -40, -12 }) do
		local x = trackX(z) - 26 - i * 3
		part("WagonBed", Vector3.new(6, 2, 11), at(x, 3, z), T.Wood, Enum.Material.Wood)
		part("WagonCover", Vector3.new(11, 7.4, 7.4), at(x, 5.8, z) * CFrame.Angles(0, math.pi / 2, 0), T.Canvas, Enum.Material.Fabric, cyl)
		for _, dz in ipairs({ -4, 4 }) do
			for _, sx in ipairs({ -3.3, 3.3 }) do
				part("WagonWheel", Vector3.new(0.5, 4, 4), at(x + sx, 2, z + dz), T.Wood, Enum.Material.Wood, cyl)
			end
		end
		part("Barrel", Vector3.new(2.4, 2, 2), at(x + 6, 1, z + 2), T.Wood, Enum.Material.Wood, cyl)
	end
	-- The low sunset sun on the horizon behind the train.
	local sun = part("SettingSun", Vector3.new(2, 120, 120), at(0, 40, -495) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(255, 170, 70), Enum.Material.Neon, cyl)
	sun.CanCollide = false
	sun.CastShadow = false
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	model.Parent = workspace
	return model
end

local builtTrain
local function trainSpots()
	local origin = cfg.TrainOrigin or Vector3.new(-6000, 0, -3000)
	if not builtTrain or not builtTrain.Parent then
		builtTrain = workspace:FindFirstChild("RaidTrain") or buildTrain(origin)
	end
	-- Rows across the track, facing down it towards the train (-z).
	local function row(i, n, z, facingZ)
		local back = math.ceil(n / 2)
		local front = n - back
		local x0 = trackX(z)
		if i <= back then
			return origin + Vector3.new(x0 + (i - (back + 1) / 2) * 6, 4, z), "Back"
		end
		local j = i - back
		return origin + Vector3.new(x0 + (j - (front + 1) / 2) * 6, 4, z + facingZ * 5), "Front"
	end
	local bossZ = 135
	return {
		Kind = "Train",
		Center = origin,
		Facing = Vector3.new(0, 0, -1),
		Entrance = function(i, n)
			return row(i, n, 230, -1)
		end,
		LineupCenter = origin + Vector3.new(trackX(230), 0, 230),
		Boss = origin + Vector3.new(trackX(bossZ), 5, bossZ), -- (off the President's rear balcony)
		AllyStart = origin + Vector3.new(trackX(215) + 8, 4, 215),
		Graveyard = origin + Vector3.new(trackX(60) + 18, 4, 60), -- (beside the cars)
		Victory = function(i, n)
			return row(i, n, 160, 1)
		end,
		VictoryCenter = origin + Vector3.new(trackX(160), 0, 160),
		Model = builtTrain,
	}
end

function RaidArena.ensure(kind)
	if kind == "Train" then
		return trainSpots()
	end
	local origin = cfg.ArenaOrigin or Vector3.new(-6000, 0, 0)
	if not built or not built.Parent then
		local old = workspace:FindFirstChild("RaidMansion")
		built = old or build(origin)
	end
	local function row(i, n, z, facingZ)
		local back = math.ceil(n / 2)
		local front = n - back
		if i <= back then
			return origin + Vector3.new((i - (back + 1) / 2) * 6, 4, z), "Back"
		end
		local j = i - back
		return origin + Vector3.new((j - (front + 1) / 2) * 6, 4, z + facingZ * 5), "Front"
	end
	return {
		Kind = "Mansion",
		Center = origin,
		LineupCenter = origin + Vector3.new(0, 0, 175),
		VictoryCenter = origin + Vector3.new(0, 0, -30),
		Facing = Vector3.new(0, 0, -1), -- (the party faces the mansion)
		Entrance = function(i, n)
			return row(i, n, 175, -1)
		end,
		Boss = origin + Vector3.new(0, 5, -60),
		AllyStart = origin + Vector3.new(0, 4, 34), -- (Jonathan, at the doors)
		Graveyard = origin + Vector3.new(-155, 4, 80),
		Victory = function(i, n)
			return row(i, n, -30, 1)
		end,
		Model = built,
	}
end

return RaidArena
```
