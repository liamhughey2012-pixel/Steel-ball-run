---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# PaisleyParkVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `PaisleyParkVFX` (capitals matter) |

**What it does:** Client visuals for Yasuho Hirose / PAISLEY PARK. Blocky. the compass-headed guide spirit (PaisleyParkStand) floats at her shoulder with a teal aura PAISLEY COMBO: quick teal swipes with little gold waypoint sparks GUIDANCE: "THIS WAY!"; a glowing guide line runs from her to the marked enemy and gold arrows circle over their head while it lasts SIGNAL JAM: the spirit dives into the ground; a burst of crackling static and a teal shockwave. Anyone whose screen is jammed sees a flickering static overlay until it clears SAFE ROUTE: the route lights up as a dotted path; she blinks along it leaving teal afterimages PAISLEY PARK NAVIGATION: a map grid spreads out under her, a guide line to every target; she flashes from one to the next with a strike star on each, then a gold burst on all of them at the end

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PaisleyParkVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.PaisleyParkVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.PaisleyParkVFX)

	Client visuals for Yasuho Hirose / PAISLEY PARK. Blocky.
	  * the compass-headed guide spirit (PaisleyParkStand) floats at her
	    shoulder with a teal aura
	  * PAISLEY COMBO: quick teal swipes with little gold waypoint sparks
	  * GUIDANCE: "THIS WAY!"; a glowing guide line runs from her to the
	    marked enemy and gold arrows circle over their head while it lasts
	  * SIGNAL JAM: the spirit dives into the ground; a burst of crackling
	    static and a teal shockwave. Anyone whose screen is jammed sees a
	    flickering static overlay until it clears
	  * SAFE ROUTE: the route lights up as a dotted path; she blinks along
	    it leaving teal afterimages
	  * PAISLEY PARK NAVIGATION: a map grid spreads out under her, a guide
	    line to every target; she flashes from one to the next with a strike
	    star on each, then a gold burst on all of them at the end
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local Common = require(script.Parent.Parent.TuskActCommon)
local TuskStand = require(script.Parent.Parent.TuskStand)
local PaisleyParkStand = require(script.Parent.PaisleyParkStand)

local PaisleyParkVFX = {}
local ACT = 45
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, PaisleyParkStand.build, { Aura = PaisleyParkStand.Aura, AuraLight = PaisleyParkStand.AuraLight, Offset = PaisleyParkStand.Offset })

local TEAL = pal.Main
local GOLD = pal.Second
local LIGHT = pal.Light

local marks = {} -- [target] = { Parts = {...}, Until = t, From = character }
local jam -- the local static overlay, while jammed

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

-- A thin glowing line between two points that fades out over `time`.
local function guideLine(a, b, color, time, width)
	local d = (b - a).Magnitude
	if d < 0.1 then
		return
	end
	local line = VFXLib.part({ Size = Vector3.new(width or 0.15, width or 0.15, d), CFrame = CFrame.lookAt((a + b) / 2, b), Color = color, Transparency = 0.2 })
	VFXLib.animate(time or 0.6, function(k)
		line.Transparency = 0.2 + 0.8 * k
	end, function()
		line:Destroy()
	end)
end

local function arrowAt(cf, color)
	local p = VFXLib.part({ Size = Vector3.new(0.5, 0.12, 0.9), CFrame = cf, Color = color })
	local wedge = Instance.new("SpecialMesh")
	wedge.MeshType = Enum.MeshType.Wedge
	wedge.Parent = p
	return p
end

local function clearMark(target)
	local m = marks[target]
	if not m then
		return
	end
	marks[target] = nil
	for _, p in ipairs(m.Parts) do
		p:Destroy()
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Guidance" then
		if phase == "Mark" and typeof(data.Target) == "Instance" then
			clearMark(data.Target)
			local parts = {}
			for k = 1, 3 do
				table.insert(parts, arrowAt(CFrame.new(), GOLD))
			end
			marks[data.Target] = { Parts = parts, Until = os.clock() + (data.Time or 8), From = character, Spin = 0 }
			if character then
				label(character:FindFirstChild("Head"), "THIS WAY!", TEAL, 1.1)
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.6, -3), Duration = 0.4 })
			end
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if tr and root then
				guideLine(root.Position, tr.Position, GOLD, 0.8, 0.22)
				VFXLib.flash(tr.Position, GOLD, 3, 14, 0.3)
			end
			VFXLib.sound(sounds.Warning, root or tr, 0.3, 1.7)
		elseif phase == "Miss" and root then
			VFXLib.burst(root.Position + root.CFrame.LookVector * 3, { Count = 6, Color = TEAL, Speed = 8, Lifetime = 0.3 })
		end
	elseif move == "SignalJam" then
		if phase == "Dive" and character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, -2.5, -2), Duration = data.Windup or 0.35 })
			label(character:FindFirstChild("Head"), "SIGNAL JAM", LIGHT, 0.9)
		elseif phase == "Burst" and data.Position then
			local pos = data.Position
			VFXLib.shockwave(CFrame.new(pos - Vector3.new(0, 2.5, 0)), { Color = TEAL, Radius = data.Radius or 16, Width = 0.6, Duration = 0.4 })
			VFXLib.burst(pos, { Count = 30, Color = LIGHT, Speed = 30, Lifetime = 0.35 })
			-- Static crackle: short jagged bolts flicking out.
			for _ = 1, 12 do
				local a = math.random() * math.pi * 2
				local r = (data.Radius or 16) * (0.3 + math.random() * 0.7)
				local p2 = pos + Vector3.new(math.cos(a) * r, (math.random() - 0.3) * 3, math.sin(a) * r)
				guideLine(pos + Vector3.new(0, 0.5, 0), p2, math.random() < 0.5 and TEAL or LIGHT, 0.2, 0.08)
			end
			for _, t in ipairs(data.Targets or {}) do
				local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
				if tr then
					VFXLib.burst(tr.Position, { Count = 8, Color = TEAL, Speed = 6, Lifetime = 0.5 })
				end
			end
			VFXLib.flash(pos, TEAL, 4, 24, 0.3)
			CameraFX.shakeAt(pos, 0.4, 40)
		end
	elseif move == "SafeRoute" and phase == "Route" then
		local points = data.Points or {}
		local prev = root and root.Position
		for k, p in ipairs(points) do
			if prev then
				guideLine(prev, p, TEAL, (data.Gap or 0.14) * #points + 0.3, 0.12)
			end
			local dot = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7), CFrame = CFrame.new(p - Vector3.new(0, 2.6, 0)), Color = GOLD })
			VFXLib.animate((data.Gap or 0.14) * k + 0.25, function(a)
				dot.Transparency = a * a
			end, function()
				dot:Destroy()
			end)
			task.delay((data.Gap or 0.14) * k, function()
				VFXLib.burst(p, { Count = 6, Color = TEAL, Speed = 8, Lifetime = 0.25 })
			end)
			prev = p
		end
		if root then
			VFXLib.afterimage(root.CFrame, Vector3.new(2, 5, 1), TEAL)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Map" and root then
		label(character:FindFirstChild("Head"), "PAISLEY PARK: NAVIGATION", TEAL, 1.6, 340)
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 2.6, 0.5), Duration = data.Windup or 0.8 })
		-- A map grid spreading out under her.
		local base = root.Position - Vector3.new(0, 2.9, 0)
		for k = -4, 4 do
			for _, along in ipairs({ true, false }) do
				local size = along and Vector3.new(0.12, 0.05, 24) or Vector3.new(24, 0.05, 0.12)
				local off = along and Vector3.new(k * 3, 0, 0) or Vector3.new(0, 0, k * 3)
				local line = VFXLib.part({ Size = size, CFrame = CFrame.new(base + off), Color = TEAL, Transparency = 1 })
				VFXLib.animate((data.Windup or 0.8) + (data.Gap or 0.3) * #(data.Targets or {}) + 0.4, function(a)
					line.Transparency = a < 0.15 and (1 - a / 0.15 * 0.6) or (0.4 + 0.6 * math.max(0, (a - 0.7) / 0.3))
				end, function()
					line:Destroy()
				end)
			end
		end
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				guideLine(root.Position, tr.Position, GOLD, (data.Windup or 0.8) + 0.3, 0.18)
			end
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.5, 1.3)
		if Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.5)
		end
	elseif data.Phase == "Strike" and typeof(data.Target) == "Instance" then
		local tr = data.Target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position, { Size = 3, Rays = 7, Color = TEAL, Color2 = GOLD, Duration = 0.18 })
			VFXLib.sound(sounds.Hit, tr, 0.6, 1.1 + (data.Index or 1) * 0.05)
		end
		if character and root then
			VFXLib.afterimage(root.CFrame, Vector3.new(2, 5, 1), TEAL)
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.5, 0.6, -3), Duration = 0.2 })
		end
	elseif data.Phase == "Arrive" then
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				VFXLib.burst(tr.Position, { Count = 16, Color = GOLD, Speed = 18, Lifetime = 0.4 })
				label(t:FindFirstChild("Head"), "ARRIVED", GOLD, 0.9, 160)
			end
		end
		if root then
			VFXLib.flash(root.Position, GOLD, 4, 30, 0.4)
			CameraFX.shakeAt(root.Position, 0.5, 50)
		end
		if character and Common.isLocal(character) then
			CameraFX.impactFrame(LIGHT)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepMarks(dt)
	local t = os.clock()
	for target, m in pairs(marks) do
		local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
		if not tr or t > m.Until then
			clearMark(target)
		else
			m.Spin = m.Spin + dt * 2.5
			for k, p in ipairs(m.Parts) do
				local a = m.Spin + k * math.pi * 2 / #m.Parts
				local at = tr.Position + Vector3.new(math.cos(a) * 1.8, 3.4 + math.sin(m.Spin * 2) * 0.2, math.sin(a) * 1.8)
				p.CFrame = CFrame.lookAt(at, tr.Position + Vector3.new(0, 3.4, 0)) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end
	end
end

local function stepJam()
	local character = localPlayer and localPlayer.Character
	local untilT = character and character:GetAttribute("BlindUntil")
	local left = untilT and (untilT - workspace:GetServerTimeNow()) or 0
	-- Only the static look when it was Paisley Park that jammed them.
	if left <= 0 or not character:GetAttribute("SilencedUntil") then
		if jam then
			jam.Gui:Destroy()
			jam = nil
		end
		return
	end
	if not jam then
		local gui = Instance.new("ScreenGui")
		gui.Name = "PaisleyJam"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 39
		local bars = {}
		for k = 1, 14 do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Size = UDim2.fromScale(1, 1 / 14)
			f.Position = UDim2.fromScale(0, (k - 1) / 14)
			f.BackgroundColor3 = Color3.fromRGB(40, 60, 64)
			f.Parent = gui
			bars[k] = f
		end
		local note = Instance.new("TextLabel")
		note.BackgroundTransparency = 1
		note.Size = UDim2.fromScale(1, 0.07)
		note.Position = UDim2.fromScale(0, 0.72)
		note.Font = Enum.Font.Code
		note.TextScaled = true
		note.Text = "NO SIGNAL"
		note.TextColor3 = LIGHT
		note.Parent = gui
		gui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		jam = { Gui = gui, Bars = bars }
	end
	for _, f in ipairs(jam.Bars) do
		local v = 30 + math.random() * 90
		f.BackgroundColor3 = Color3.fromRGB(v * 0.6, v, v)
		f.BackgroundTransparency = 0.25 + math.random() * 0.35
	end
end

function PaisleyParkVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_", Pitch = 1.15 })
		local root = Common.rootOf(data.Character)
		if root then
			VFXLib.burst((root.CFrame * CFrame.new(0, 0.6, -3)).Position, { Count = 4, Color = GOLD, Speed = 8, Lifetime = 0.2 })
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function PaisleyParkVFX.step(dt)
	dt = dt or 1 / 60
	stepMarks(dt)
	slowTimer = slowTimer + dt
	if slowTimer > 0.08 then
		slowTimer = 0
		stepJam()
	end
end

return PaisleyParkVFX
```
