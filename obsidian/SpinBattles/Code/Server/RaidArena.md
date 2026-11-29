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

**What it does:** The BOSS RAID's own place: a HUGE DIO's Mansion, far away from the map (TuskConfig.Raid.ArenaOrigin), built the first time a raid needs it. Nothing else is out there: a dark stone island in the night with an iron fence round it, so only the raid party is ever in it. the court: a long drive lined with lamps and dead trees, a giant fountain with DIO's golden statue, a graveyard (where the zombies climb out) and a rose garden the mansion: a hall 200 wide, 120 deep and 80 high with a red carpet, a checkered marble floor, eight giant columns, two grand staircases up to a balcony with DIO's throne, three chandeliers, a rose window and tall glowing windows; spired towers 160 high at the corners and a giant clock RaidArena.ensure() builds it (once) and returns the spots the raid uses: { Center, Entrance(i, n), Boss, Graveyard, Victory(i, n), Facing }.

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

function RaidArena.ensure()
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
		Center = origin,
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
