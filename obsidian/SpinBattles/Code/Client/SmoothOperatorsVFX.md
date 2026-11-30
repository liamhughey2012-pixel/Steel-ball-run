---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# SmoothOperatorsVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `SmoothOperatorsVFX` (capitals matter) |

**What it does:** Client visuals for Dragona Joestar / SMOOTH OPERATORS. Blocky. the crew (SmoothOperatorsStand) floats at her shoulder with a gold aura SWARM JABS: little gold operators on tank treads pop off each punch SHIFT: a stream of operators grabs the target and carries them across the ground, and "SHIFT" pops over them RELOCATE: a gold cracked-shield sign spins over the target while their guard is gone ("RELOCATED!") SMOOTH SLIDE: a gold glide streak with fading afterimages and operators skating along behind OPERATORS SWARM: the swarm pours out in a ring, carries everyone to one heap, then slams it with a gold shockwave

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **SmoothOperatorsVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.SmoothOperatorsVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.SmoothOperatorsVFX)

	Client visuals for Dragona Joestar / SMOOTH OPERATORS. Blocky.
	  * the crew (SmoothOperatorsStand) floats at her shoulder with a gold
	    aura
	  * SWARM JABS: little gold operators on tank treads pop off each punch
	  * SHIFT: a stream of operators grabs the target and carries them
	    across the ground, and "SHIFT" pops over them
	  * RELOCATE: a gold cracked-shield sign spins over the target while
	    their guard is gone ("RELOCATED!")
	  * SMOOTH SLIDE: a gold glide streak with fading afterimages and
	    operators skating along behind
	  * OPERATORS SWARM: the swarm pours out in a ring, carries everyone to
	    one heap, then slams it with a gold shockwave
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local Common = require(script.Parent.Parent.TuskActCommon)
local TuskStand = require(script.Parent.Parent.TuskStand)
local SmoothOperatorsStand = require(script.Parent.SmoothOperatorsStand)

local SmoothOperatorsVFX = {}
local ACT = 47
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds

TuskStandModels.register(ACT, SmoothOperatorsStand.build, { Aura = SmoothOperatorsStand.Aura, AuraLight = SmoothOperatorsStand.AuraLight, Offset = SmoothOperatorsStand.Offset })

local PINK = pal.Main
local WHITE = pal.Second
local DARK = Color3.fromRGB(34, 28, 20)
local TREAD = Color3.fromRGB(110, 110, 118)

local marks = {} -- [target] = { Until, Parts }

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

-- A tiny operator (gold, on tank treads, with two goggle eyes).
local function miniOp(cf, size)
	local u = size or 1
	local parts = {}
	local function add(sz, off, color, shape)
		local p = VFXLib.part({ Size = sz * u, CFrame = cf * off, Color = color, Shape = shape or Enum.PartType.Block, Material = Enum.Material.SmoothPlastic })
		table.insert(parts, { Part = p, Offset = off })
	end
	-- grey tank treads, a gold body leaning forward, two goggle eyes, two arms reaching out
	add(Vector3.new(0.18, 0.22, 0.6), CFrame.new(-0.24 * u, -0.2 * u, 0), TREAD)
	add(Vector3.new(0.18, 0.22, 0.6), CFrame.new(0.24 * u, -0.2 * u, 0), TREAD)
	add(Vector3.new(0.4, 0.5, 0.36), CFrame.new(0, 0.12 * u, 0) * CFrame.Angles(-0.5, 0, 0), PINK)
	add(Vector3.new(0.42, 0.42, 0.42), CFrame.new(0, 0.42 * u, -0.12 * u), PINK, Enum.PartType.Ball)
	add(Vector3.new(0.13, 0.13, 0.05), CFrame.new(-0.1 * u, 0.42 * u, -0.32 * u), WHITE)
	add(Vector3.new(0.13, 0.13, 0.05), CFrame.new(0.1 * u, 0.42 * u, -0.32 * u), WHITE)
	add(Vector3.new(0.06, 0.06, 0.04), CFrame.new(-0.1 * u, 0.42 * u, -0.35 * u), DARK)
	add(Vector3.new(0.06, 0.06, 0.04), CFrame.new(0.1 * u, 0.42 * u, -0.35 * u), DARK)
	add(Vector3.new(0.06, 0.06, 0.5), CFrame.new(-0.22 * u, 0.12 * u, -0.38 * u) * CFrame.Angles(0.3, 0, 0), PINK)
	add(Vector3.new(0.06, 0.06, 0.5), CFrame.new(0.22 * u, 0.12 * u, -0.38 * u) * CFrame.Angles(0.3, 0, 0), PINK)
	return {
		Move = function(_, newCf)
			for _, e in ipairs(parts) do
				e.Part.CFrame = newCf * e.Offset
			end
		end,
		Fade = function(_, a)
			for _, e in ipairs(parts) do
				e.Part.Transparency = a
			end
		end,
		Destroy = function()
			for _, e in ipairs(parts) do
				e.Part:Destroy()
			end
		end,
	}
end

-- An operator flying from a to b in an arc, then fading.
local function opFly(a, b, time, size, arc)
	local op = miniOp(CFrame.new(a), size)
	local h = arc or 2
	VFXLib.animate(time or 0.4, function(t)
		local p = a:Lerp(b, t) + Vector3.new(0, math.sin(t * math.pi) * h, 0)
		local dir = b - a
		op:Move(dir.Magnitude > 0.01 and CFrame.lookAt(p, p + Vector3.new(dir.X, 0, dir.Z) + Vector3.new(0, 0, 1e-3)) or CFrame.new(p))
		op:Fade(math.max(0, t * 3 - 2))
	end, function()
		op:Destroy()
	end)
end

local function rootPos(target)
	local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
	return tr and tr.Position, tr
end

-- The cracked-shield sign over a relocated target.
local function makeMark(target, time)
	local old = marks[target]
	if old then
		for _, p in ipairs(old.Parts) do
			p:Destroy()
		end
	end
	local parts = {}
	local function add(size, color)
		local p = VFXLib.part({ Size = size, Color = color, Transparency = 0.1 })
		table.insert(parts, p)
		return p
	end
	add(Vector3.new(1.2, 1.4, 0.15), PINK)
	add(Vector3.new(0.18, 1.5, 0.2), WHITE)
	add(Vector3.new(1.5, 0.12, 0.2), WHITE)
	marks[target] = { Until = os.clock() + (time or 4), Parts = parts, Spin = 0 }
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if phase == "Miss" then
		if character then
			label(character:FindFirstChild("Head"), "NOBODY TO MOVE", WHITE, 0.7, 180)
		end
		return
	end
	if move == "Shift" and data.From and data.To then
		if character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.4, -3), Duration = 0.3 })
		end
		local time = data.Time or 0.35
		-- Operators run from her to the target, then carry them along.
		if root then
			for k = 1, 5 do
				task.delay(k * 0.03, function()
					opFly(root.Position + Vector3.new((math.random() - 0.5) * 2, 0, 0), data.From + Vector3.new((math.random() - 0.5) * 2, -1, (math.random() - 0.5) * 2), 0.18, 0.8, 1)
				end)
			end
		end
		for k = 1, 6 do
			local side = Vector3.new(math.cos(k), 0, math.sin(k)) * 1.3
			task.delay(0.15, function()
				opFly(data.From + side - Vector3.new(0, 2, 0), data.To + side - Vector3.new(0, 2, 0), time, 0.8, 0.4)
			end)
		end
		VFXLib.burst(data.From - Vector3.new(0, 2, 0), { Count = 10, Color = PINK, Speed = 10, Lifetime = 0.4 })
		local tr = typeof(data.Target) == "Instance" and data.Target:FindFirstChild("Head")
		label(tr, data.Phase == "Yank" and "SHIFT! (ASIDE)" or "SHIFT!", PINK, 0.9)
		VFXLib.sound(sounds.Swing, data.From, 0.6, 1.3)
	elseif move == "Relocate" and phase == "Mark" then
		local p = rootPos(data.Target)
		if p then
			makeMark(data.Target, data.Time)
			VFXLib.shockwave(CFrame.new(p - Vector3.new(0, 2.5, 0)), { Color = PINK, Radius = 4, Width = 0.4, Duration = 0.35 })
			for k = 1, 4 do
				opFly(p + Vector3.new(0, 0.5, 0), p + Vector3.new(math.cos(k * 1.6) * 5, -2, math.sin(k * 1.6) * 5), 0.35, 0.7, 2)
			end
			label(data.Target:FindFirstChild("Head"), "RELOCATED! NO GUARD", PINK, 1.2, 260)
		end
		if character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.6, -2.5), Duration = 0.3 })
		end
	elseif move == "SmoothSlide" and phase == "Glide" and data.From and data.To then
		local from, to, time = data.From, data.To, data.Time or 0.3
		local dir = to - from
		local look = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, 0, -1)
		local streak = VFXLib.part({ Size = Vector3.new(1.4, 0.12, math.max(1, dir.Magnitude)), CFrame = CFrame.lookAt((from + to) / 2 - Vector3.new(0, 2.6, 0), (from + to) / 2 - Vector3.new(0, 2.6, 0) + look), Color = PINK, Transparency = 0.3 })
		VFXLib.animate(time + 0.4, function(a)
			streak.Transparency = 0.3 + 0.7 * a
		end, function()
			streak:Destroy()
		end)
		for k = 0, 5 do
			task.delay(time * k / 5, function()
				local p = from:Lerp(to, k / 5)
				local ghost = VFXLib.part({ Size = Vector3.new(2, 5, 1), CFrame = CFrame.lookAt(p, p + look), Color = PINK, Transparency = 0.5 })
				VFXLib.animate(0.3, function(a)
					ghost.Transparency = 0.5 + 0.5 * a
				end, function()
					ghost:Destroy()
				end)
				if k % 2 == 0 then
					opFly(p - Vector3.new(0, 2, 0), p - look * 3 - Vector3.new(0, 2.4, 0), 0.3, 0.6, 0.3)
				end
			end)
		end
		if character and Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.3)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Swarm" and root then
		label(character:FindFirstChild("Head"), "OPERATORS SWARM", PINK, 1.6, 320)
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -3), Duration = data.Windup or 0.5 })
		-- The swarm pours out in every direction.
		local r = data.Radius or 28
		for k = 1, 16 do
			local a = k / 16 * math.pi * 2
			task.delay(k * 0.015, function()
				opFly(root.Position, root.Position + Vector3.new(math.cos(a) * r * 0.7, -2, math.sin(a) * r * 0.7), data.Windup or 0.5, 0.9, 3)
			end)
		end
		VFXLib.shockwave(CFrame.new(root.Position - Vector3.new(0, 2.5, 0)), { Color = PINK, Radius = r, Width = 0.5, Duration = data.Windup or 0.5 })
		VFXLib.sound(sounds.AwakeningBuild, root, 0.5, 1.5)
		if Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.5)
		end
	elseif data.Phase == "Carry" and data.Pile then
		for _, t in ipairs(data.Targets or {}) do
			local p = rootPos(t)
			if p then
				for k = 1, 3 do
					local off = Vector3.new(math.cos(k * 2.1), 0, math.sin(k * 2.1)) * 1.2
					opFly(p + off - Vector3.new(0, 2, 0), data.Pile + off - Vector3.new(0, 2, 0), data.Time or 0.7, 0.9, 1.5)
				end
			end
		end
		VFXLib.burst(data.Pile, { Count = 16, Color = PINK, Speed = 12, Lifetime = 0.5 })
	elseif data.Phase == "Slam" and data.Position then
		local p = data.Position
		-- Operators drop out of the sky onto the heap.
		for k = 1, 10 do
			local off = Vector3.new((math.random() - 0.5) * 6, 0, (math.random() - 0.5) * 6)
			opFly(p + off + Vector3.new(0, 14, 0), p + off - Vector3.new(0, 1, 0), 0.18, 1.2, 0)
		end
		task.delay(0.15, function()
			for k = 1, 3 do
				VFXLib.shockwave(CFrame.new(p - Vector3.new(0, 2.5, 0)), { Color = k == 2 and WHITE or PINK, Radius = 6 + k * 4, Width = 0.6, Duration = 0.3 + k * 0.1 })
			end
			VFXLib.burst(p, { Count = 30, Color = PINK, Speed = 36, Lifetime = 0.6, Direction = Vector3.new(0, 1, 0), Spread = 40 })
			VFXLib.flash(p, PINK, 6, 24, 0.4)
			for _, t in ipairs(data.Targets or {}) do
				local tp = rootPos(t)
				if tp then
					TuskVFX.CreateImpactStar(tp, { Size = 3.6, Rays = 8, Color = PINK, Color2 = WHITE, Duration = 0.22 })
				end
			end
			VFXLib.sound(sounds.Finisher, p, 0.9, 0.9)
			CameraFX.shakeAt(p, 0.9, 60)
			if character and Common.isLocal(character) then
				CameraFX.impactFrame(PINK)
			end
		end)
	end
end

---------------------------------------------------------------------------
-- Every frame: the relocate signs
---------------------------------------------------------------------------
local function stepMarks(dt)
	local t = os.clock()
	for target, m in pairs(marks) do
		local p = rootPos(target)
		if not p or not target.Parent or t > m.Until then
			marks[target] = nil
			for _, part in ipairs(m.Parts) do
				part:Destroy()
			end
		else
			m.Spin = m.Spin + dt * 2.5
			local cf = CFrame.new(p + Vector3.new(0, 4.6 + math.sin(t * 4) * 0.2, 0)) * CFrame.Angles(0, m.Spin, 0)
			m.Parts[1].CFrame = cf
			m.Parts[2].CFrame = cf * CFrame.new(0, 0, -0.05) * CFrame.Angles(0, 0, 0.5)
			m.Parts[3].CFrame = cf * CFrame.new(0, 0.15, -0.05) * CFrame.Angles(0, 0, -0.3)
		end
	end
end

function SmoothOperatorsVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root then
			local from = (root.CFrame * CFrame.new((math.random() - 0.5) * 2, 0.5, -1)).Position
			opFly(from, from + root.CFrame.LookVector * 4, 0.2, 0.6, 0.6)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function SmoothOperatorsVFX.step(dt)
	stepMarks(dt or 1 / 60)
end

return SmoothOperatorsVFX
```
