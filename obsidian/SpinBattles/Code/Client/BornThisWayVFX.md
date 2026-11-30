---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# BornThisWayVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `BornThisWayVFX` (capitals matter) |

**What it does:** Client visuals for Ojiro Sasame / BORN THIS WAY. Blocky. the wind rider (BornThisWayStand) floats at his shoulder with a pale wind aura WIND SLASH COMBO: pale crescent gusts with wisps of air flicking off RIDE BY: an engine rev and headlight flare, then a ghost motorcycle roars down the line in a streak of wind and tyre sparks OPEN TRAP: a little standing DOOR appears on the ground (red frame, white panel). Walking into it swings it open and the bike bursts out in a blast of wind; it fades if nobody opens it GALE: a cone of streaming wind lines and a dust push BORN THIS WAY RAMPAGE: a ring of whirling wind and a bike circling him faster and faster, then a tornado column that launches everyone

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BornThisWayVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.BornThisWayVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.BornThisWayVFX)

	Client visuals for Ojiro Sasame / BORN THIS WAY. Blocky.
	  * the wind rider (BornThisWayStand) floats at his shoulder with a pale
	    wind aura
	  * WIND SLASH COMBO: pale crescent gusts with wisps of air flicking off
	  * RIDE BY: an engine rev and headlight flare, then a ghost motorcycle
	    roars down the line in a streak of wind and tyre sparks
	  * OPEN TRAP: a little standing DOOR appears on the ground (red frame,
	    white panel). Walking into it swings it open and the bike bursts out
	    in a blast of wind; it fades if nobody opens it
	  * GALE: a cone of streaming wind lines and a dust push
	  * BORN THIS WAY RAMPAGE: a ring of whirling wind and a bike circling
	    him faster and faster, then a tornado column that launches everyone
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local Common = require(script.Parent.Parent.TuskActCommon)
local TuskStand = require(script.Parent.Parent.TuskStand)
local BornThisWayStand = require(script.Parent.BornThisWayStand)

local BornThisWayVFX = {}
local ACT = 46
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds

TuskStandModels.register(ACT, BornThisWayStand.build, { Aura = BornThisWayStand.Aura, AuraLight = BornThisWayStand.AuraLight, Offset = BornThisWayStand.Offset })

local RED = pal.Main
local WHITE = pal.Second
local WIND = Color3.fromRGB(210, 236, 255)
local BLACK = Color3.fromRGB(30, 30, 36)

local doors = {} -- [Id] = { Model, Panel, Hinge }
local rampages = {} -- [character] = { Start, Windup, Time, Radius, Bike, Parts }

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 220, (size or 220) / 5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	VFXLib.animate(duration or 1.1, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
	end, function()
		bb:Destroy()
	end)
end

-- A streak of wind: a thin pale line flying along `dir`.
local function windLine(from, dir, length, time)
	local line = VFXLib.part({ Size = Vector3.new(0.08, 0.08, length or 4), CFrame = CFrame.lookAt(from, from + dir), Color = WIND, Transparency = 0.3 })
	VFXLib.animate(time or 0.3, function(a)
		line.CFrame = CFrame.lookAt(from + dir * a * (length or 4) * 2, from + dir * (1 + a * (length or 4) * 2))
		line.Transparency = 0.3 + 0.7 * a
	end, function()
		line:Destroy()
	end)
end

-- A ghostly motorcycle made of a few neon blocks, facing -Z of cf.
local function ghostBike(cf)
	local parts = {}
	local function add(size, off, color, shape)
		local p = VFXLib.part({ Size = size, CFrame = cf * off, Color = color, Transparency = 0.25, Shape = shape or Enum.PartType.Block })
		table.insert(parts, { Part = p, Offset = off })
	end
	add(Vector3.new(0.6, 0.5, 3.6), CFrame.new(0, 0, 0), BLACK)
	add(Vector3.new(0.9, 0.6, 1.2), CFrame.new(0, 0.5, -0.6), RED)
	add(Vector3.new(0.4, 1.6, 1.6), CFrame.new(0, -0.5, -1.8) * CFrame.Angles(0, math.pi / 2, 0), WHITE, Enum.PartType.Cylinder)
	add(Vector3.new(0.4, 1.6, 1.6), CFrame.new(0, -0.5, 1.6) * CFrame.Angles(0, math.pi / 2, 0), WHITE, Enum.PartType.Cylinder)
	add(Vector3.new(0.9, 1.6, 0.8), CFrame.new(0, 1.2, 0.3), BLACK)
	add(Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, 2.3, 0.1), WHITE, Enum.PartType.Ball)
	return {
		Parts = parts,
		Move = function(self, newCf)
			for _, e in ipairs(self.Parts) do
				e.Part.CFrame = newCf * e.Offset
			end
		end,
		Fade = function(self, a)
			for _, e in ipairs(self.Parts) do
				e.Part.Transparency = 0.25 + 0.75 * a
			end
		end,
		Destroy = function(self)
			for _, e in ipairs(self.Parts) do
				e.Part:Destroy()
			end
		end,
	}
end

local function bikeRun(from, dir, range, time)
	local bike = ghostBike(CFrame.lookAt(from, from + dir))
	VFXLib.animate(time, function(a)
		local p = from + dir * range * a
		bike:Move(CFrame.lookAt(p, p + dir))
		if math.random() < 0.7 then
			windLine(p + Vector3.new((math.random() - 0.5) * 3, math.random() * 2, (math.random() - 0.5) * 3), -dir, 3, 0.25)
		end
		if math.random() < 0.3 then
			VFXLib.burst(p - Vector3.new(0, 1.2, 0), { Count = 3, Color = Color3.fromRGB(255, 200, 120), Speed = 10, Lifetime = 0.2 })
		end
	end, function()
		VFXLib.animate(0.2, function(a)
			bike:Fade(a)
		end, function()
			bike:Destroy()
		end)
	end)
end

-- A door standing on the ground: red frame, white panel on a hinge.
local function makeDoor(id, pos, facing)
	local f = (typeof(facing) == "Vector3" and facing.Magnitude > 0.01) and facing or Vector3.new(0, 0, -1)
	local base = CFrame.lookAt(pos + Vector3.new(0, 2.5, 0), pos + Vector3.new(0, 2.5, 0) - f)
	local parts = {}
	local function add(size, off, color)
		local p = VFXLib.part({ Size = size, CFrame = base * off, Color = color, Material = Enum.Material.SmoothPlastic })
		table.insert(parts, p)
		return p
	end
	add(Vector3.new(0.3, 5, 0.3), CFrame.new(-1.4, 0, 0), RED)
	add(Vector3.new(0.3, 5, 0.3), CFrame.new(1.4, 0, 0), RED)
	add(Vector3.new(3.1, 0.3, 0.3), CFrame.new(0, 2.5, 0), RED)
	local panel = add(Vector3.new(2.5, 4.7, 0.15), CFrame.new(0, -0.1, 0), WHITE)
	local knob = add(Vector3.new(0.2, 0.2, 0.3), CFrame.new(0.9, -0.2, -0.1), Color3.fromRGB(240, 200, 90))
	doors[id] = { Parts = parts, Panel = panel, Knob = knob, Base = base }
	VFXLib.burst(pos + Vector3.new(0, 1, 0), { Count = 10, Color = WIND, Speed = 8, Lifetime = 0.4 })
end

local function removeDoor(id, opened)
	local d = doors[id]
	if not d then
		return
	end
	doors[id] = nil
	if opened then
		-- The panel swings open on its left hinge, then all of it fades.
		local hinge = d.Base * CFrame.new(-1.25, -0.1, 0)
		VFXLib.animate(0.45, function(a)
			local swing = hinge * CFrame.Angles(0, -math.rad(110) * VFXLib.easeOut(math.min(1, a * 2)), 0)
			d.Panel.CFrame = swing * CFrame.new(1.25, 0, 0)
			d.Knob.CFrame = swing * CFrame.new(2.15, -0.1, -0.1)
			for _, p in ipairs(d.Parts) do
				p.Transparency = math.max(0, a * 2 - 1)
			end
		end, function()
			for _, p in ipairs(d.Parts) do
				p:Destroy()
			end
		end)
	else
		VFXLib.animate(0.4, function(a)
			for _, p in ipairs(d.Parts) do
				p.Transparency = a
			end
		end, function()
			for _, p in ipairs(d.Parts) do
				p:Destroy()
			end
		end)
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "RideBy" then
		if phase == "Rev" and root then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.4, -2.5), Duration = data.Windup or 0.3 })
			VFXLib.flash(root.Position + root.CFrame.LookVector * 3, WIND, 4, 14, 0.3)
			VFXLib.burst(root.Position - Vector3.new(0, 2.5, 0), { Count = 10, Color = Color3.fromRGB(180, 170, 160), Speed = 10, Lifetime = 0.4 })
		elseif phase == "Ride" and data.From and data.Direction then
			bikeRun(data.From, data.Direction, data.Range or 40, data.Time or 0.45)
			if character then
				label(character:FindFirstChild("Head"), "RIDE BY", RED, 0.8)
			end
			CameraFX.shakeAt(data.From, 0.4, 40)
		end
	elseif move == "OpenTrap" then
		if phase == "Place" and data.Id and data.Position then
			makeDoor(data.Id, data.Position, data.Facing)
		elseif (phase == "Open" or phase == "Fade") and data.Id then
			removeDoor(data.Id, phase == "Open")
		elseif phase == "Burst" and data.Position then
			local dir = data.Direction or Vector3.new(0, 0, -1)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			bikeRun(data.Position + Vector3.new(0, 1.5, 0) - dir * 2, dir, 10, 0.25)
			VFXLib.shockwave(CFrame.new(data.Position), { Color = WIND, Radius = 7, Width = 0.5, Duration = 0.3 })
			VFXLib.burst(data.Position + Vector3.new(0, 2, 0), { Count = 20, Color = WIND, Speed = 26, Lifetime = 0.35 })
			local tr = typeof(data.Target) == "Instance" and data.Target:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = RED, Color2 = WHITE, Duration = 0.2 })
				label(data.Target:FindFirstChild("Head"), "IT OPENED!", RED, 1.0)
			end
			VFXLib.sound(sounds.Hit, data.Position, 0.8, 0.8)
			CameraFX.shakeAt(data.Position, 0.5, 40)
		end
	elseif move == "Gale" then
		if phase == "Wind" and character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -2.4), Duration = data.Windup or 0.25 })
		elseif phase == "Blast" and data.From and data.Direction then
			local dir = data.Direction
			local cone = math.rad((data.Cone or 75) / 2)
			for _ = 1, 22 do
				local a = (math.random() * 2 - 1) * cone
				local d = (CFrame.Angles(0, a, 0) * CFrame.lookAt(Vector3.new(), dir)).LookVector
				local start = data.From + d * (1 + math.random() * 3) + Vector3.new(0, (math.random() - 0.4) * 3, 0)
				windLine(start, d, 3 + math.random() * 3, 0.35)
			end
			VFXLib.burst(data.From + dir * 4 - Vector3.new(0, 2, 0), { Count = 18, Color = Color3.fromRGB(190, 180, 170), Speed = 30, Lifetime = 0.5, Direction = dir, Spread = 35 })
			CameraFX.shakeAt(data.From, 0.3, 30)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Rampage" and character and root then
		label(character:FindFirstChild("Head"), "BORN THIS WAY: RAMPAGE", RED, 1.6, 340)
		local bike = ghostBike(root.CFrame)
		rampages[character] = { Start = os.clock(), Windup = data.Windup or 0.6, Time = data.Time or 3, Radius = data.Radius or 18, Bike = bike, Angle = 0 }
		VFXLib.sound(sounds.AwakeningBuild, root, 0.5, 1.4)
		if Common.isLocal(character) then
			CameraFX.fovPunch(8, 0.6)
		end
	elseif data.Phase == "Launch" and data.Position then
		local r = rampages[character]
		if r then
			rampages[character] = nil
			r.Bike:Destroy()
		end
		-- A tornado column twisting up.
		for k = 1, 8 do
			task.delay(k * 0.03, function()
				VFXLib.shockwave(CFrame.new(data.Position + Vector3.new(0, k * 2 - 2, 0)), { Color = k % 2 == 0 and WIND or WHITE, Radius = 4 + k * 1.2, Width = 0.5, Duration = 0.45 })
			end)
		end
		VFXLib.burst(data.Position, { Count = 30, Color = WIND, Speed = 40, Lifetime = 0.6, Direction = Vector3.new(0, 1, 0), Spread = 30 })
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 3.2, Rays = 8, Color = WIND, Color2 = RED, Duration = 0.2 })
			end
		end
		CameraFX.shakeAt(data.Position, 0.8, 60)
		if character and Common.isLocal(character) then
			CameraFX.impactFrame(WIND)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame: the rampage ring
---------------------------------------------------------------------------
local function stepRampage(dt)
	local t = os.clock()
	for character, r in pairs(rampages) do
		local root = Common.rootOf(character)
		local age = t - r.Start
		if not root or not character.Parent or age > r.Windup + r.Time + 1 then
			rampages[character] = nil
			r.Bike:Destroy()
		else
			-- Faster and faster as it goes.
			local speed = 3 + 6 * math.clamp(age / (r.Windup + r.Time), 0, 1)
			r.Angle = r.Angle + dt * speed
			local radius = r.Radius * 0.6
			local c = root.Position - Vector3.new(0, 1.5, 0)
			local p = c + Vector3.new(math.cos(r.Angle) * radius, 0, math.sin(r.Angle) * radius)
			local tangent = Vector3.new(-math.sin(r.Angle), 0, math.cos(r.Angle))
			r.Bike:Move(CFrame.lookAt(p, p + tangent) * CFrame.Angles(0, 0, -0.35))
			if math.random() < 0.8 then
				local a = math.random() * math.pi * 2
				local rr = r.Radius * (0.3 + math.random() * 0.7)
				local at = c + Vector3.new(math.cos(a) * rr, math.random() * 6, math.sin(a) * rr)
				windLine(at, Vector3.new(-math.sin(a), 0.15, math.cos(a)), 4, 0.3)
			end
		end
	end
end

function BornThisWayVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root then
			windLine((root.CFrame * CFrame.new(0, 0.5, -1.5)).Position, root.CFrame.LookVector, 3, 0.25)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function BornThisWayVFX.step(dt)
	stepRampage(dt or 1 / 60)
end

return BornThisWayVFX
```
