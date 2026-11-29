---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# BitesTheDustVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `BitesTheDustVFX` (capitals matter) |

**What it does:** KILLER QUEEN: BITES THE DUST (Kira, Act 40; server: TuskActs/BitesTheDust). the Stand: Killer Queen (KillerQueenStand) with a violet aura M1 / finisher: Kira's own (KiraVFX); First Bomb and Stray Cat are sent as Act 26 so KiraVFX shows them BITES THE DUST: a tiny pink Killer Queen circles the head of whoever has it ("BITES THE DUST"); a big pink blast when it goes off ANOTHER ONE BITES THE DUST: a cutscene for him (Cutscenes. BitesTheDustUlt); a giant clock over the loop with its hands turning BACKWARD, the world tinted like an old morning; at the rewind, afterimages streak back to where everyone stood, and the hits land again ("FATE") the Requiem Arrow cutscene for Kira (Cutscenes.BitesTheDustArrow)

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BitesTheDustVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.BitesTheDustVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.BitesTheDustVFX)

	KILLER QUEEN: BITES THE DUST (Kira, Act 40; server: TuskActs/BitesTheDust).
	  * the Stand: Killer Queen (KillerQueenStand) with a violet aura
	  * M1 / finisher: Kira's own (KiraVFX); First Bomb and Stray Cat are
	    sent as Act 26 so KiraVFX shows them
	  * BITES THE DUST: a tiny pink Killer Queen circles the head of whoever
	    has it ("BITES THE DUST"); a big pink blast when it goes off
	  * ANOTHER ONE BITES THE DUST: a cutscene for him (Cutscenes.
	    BitesTheDustUlt); a giant clock over the loop with its hands turning
	    BACKWARD, the world tinted like an old morning; at the rewind,
	    afterimages streak back to where everyone stood, and the hits land
	    again ("FATE")
	  * the Requiem Arrow cutscene for Kira (Cutscenes.BitesTheDustArrow)
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local Net = require(Shared.Net)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local Common = require(script.Parent.Parent.TuskActCommon)
local TuskStand = require(script.Parent.Parent.TuskStand)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local KillerQueenStand = require(script.Parent.KillerQueenStand)
local KiraVFX = require(script.Parent.KiraVFX)

local BTDVFX = {}
local ACT = 40
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, KillerQueenStand.build, { Aura = Color3.fromRGB(190, 110, 240), AuraLight = Color3.fromRGB(240, 190, 255), Offset = KillerQueenStand.Offset })

local PINK = Color3.fromRGB(240, 140, 210)
local VIOLET = Color3.fromRGB(170, 100, 230)
local SEPIA = Color3.fromRGB(255, 226, 180)
local FIRE = Color3.fromRGB(255, 150, 60)
local WHITE = Color3.new(1, 1, 1)

local function nearLocal(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and (r.Position - pos).Magnitude <= range
end

local function label(adornee, text, color, duration, size, offset)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 240, (size or 240) / 5)
	bb.StudsOffset = offset or Vector3.new(0, 3, 0)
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
	local base = bb.StudsOffset
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

local function boom(at, size)
	size = size or 1
	local ball = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = FIRE, Material = Enum.Material.Neon, Transparency = 0.05 })
	ball.Shape = Enum.PartType.Ball
	local pink = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = PINK, Material = Enum.Material.ForceField, Transparency = 0.2 })
	pink.Shape = Enum.PartType.Ball
	VFXLib.animate(0.45, function(a)
		local d = 12 * size * VFXLib.easeOut(a)
		ball.Size = Vector3.new(d, d, d) * 0.8
		pink.Size = Vector3.new(d, d, d)
		ball.Transparency = 0.05 + 0.95 * a
		pink.Transparency = 0.2 + 0.8 * a
	end, function()
		ball:Destroy()
		pink:Destroy()
	end)
	TuskVFX.CreateImpactStar(at, { Size = 4 * size, Rays = 8, Color = PINK, Color2 = FIRE, Duration = 0.15 })
	VFXLib.burst(at, { Count = 14, Color = FIRE, Speed = 20 * size, Lifetime = 0.4 })
	if nearLocal(at, 45) then
		CameraFX.shake(0.4 * size, 0.25)
	end
	VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, at, 0.7, 0.8)
end

-- A tiny pink Killer Queen head circling someone's head.
local function tinyQueen(target, time)
	local head = target:FindFirstChild("Head")
	if not head then
		return
	end
	local face = VFXLib.part({ Size = Vector3.new(0.45, 0.5, 0.4), Color = PINK, Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local ear1 = VFXLib.part({ Size = Vector3.new(0.14, 0.22, 0.14), Color = PINK, Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local ear2 = VFXLib.part({ Size = Vector3.new(0.14, 0.22, 0.14), Color = PINK, Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local eye = VFXLib.part({ Size = Vector3.new(0.3, 0.06, 0.05), Color = VIOLET, Material = Enum.Material.Neon, Transparency = 0 })
	local t0 = os.clock()
	VFXLib.animate(time, function(a)
		if not head.Parent then
			return
		end
		local ang = (os.clock() - t0) * 3
		local cf = CFrame.new(head.Position + Vector3.new(math.cos(ang) * 1.3, 0.9 + math.sin(ang * 2) * 0.15, math.sin(ang) * 1.3)) * CFrame.Angles(0, -ang, 0)
		face.CFrame = cf
		ear1.CFrame = cf * CFrame.new(-0.16, 0.3, 0)
		ear2.CFrame = cf * CFrame.new(0.16, 0.3, 0)
		eye.CFrame = cf * CFrame.new(0, 0.06, -0.21)
	end, function()
		face:Destroy()
		ear1:Destroy()
		ear2:Destroy()
		eye:Destroy()
	end)
end

-- A clock face in the sky whose hands turn BACKWARD.
local function backwardClock(center, time)
	local parts = {}
	local face = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 22, 22), Color = SEPIA, Material = Enum.Material.Neon, Transparency = 1 })
	face.Shape = Enum.PartType.Cylinder
	local rim = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 24, 24), Color = VIOLET, Material = Enum.Material.Neon, Transparency = 1 })
	rim.Shape = Enum.PartType.Cylinder
	local hour = VFXLib.part({ Size = Vector3.new(0.7, 6, 0.4), Color = Color3.fromRGB(50, 30, 40), Transparency = 1 })
	local minute = VFXLib.part({ Size = Vector3.new(0.5, 9, 0.4), Color = Color3.fromRGB(50, 30, 40), Transparency = 1 })
	parts = { face, rim, hour, minute }
	local ticks = {}
	for k = 1, 12 do
		ticks[k] = VFXLib.part({ Size = Vector3.new(0.6, 2, 0.4), Color = Color3.fromRGB(60, 40, 50), Transparency = 1 })
		table.insert(parts, ticks[k])
	end
	local at = center + Vector3.new(0, 26, 0)
	local cam = workspace.CurrentCamera
	local spin = 0
	VFXLib.animate(time, function(a)
		local look = cam and cam.CFrame.Position or (at + Vector3.new(0, 0, 30))
		local base = CFrame.lookAt(at, Vector3.new(look.X, at.Y, look.Z))
		local show = math.min(1, a * 5) * (a > 0.9 and (1 - a) / 0.1 or 1)
		face.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
		rim.CFrame = base * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
		face.Transparency = 1 - 0.7 * show
		rim.Transparency = 1 - 0.8 * show
		for k, tk in ipairs(ticks) do
			local ang = k / 12 * math.pi * 2
			tk.CFrame = base * CFrame.new(math.sin(ang) * 9.5, math.cos(ang) * 9.5, -0.4) * CFrame.Angles(0, 0, -ang)
			tk.Transparency = 1 - show
		end
		spin = spin - 0.25 -- (backward)
		hour.CFrame = base * CFrame.Angles(0, 0, -spin / 12) * CFrame.new(0, 3, -0.6)
		minute.CFrame = base * CFrame.Angles(0, 0, -spin) * CFrame.new(0, 4.5, -0.7)
		hour.Transparency = 1 - show
		minute.Transparency = 1 - show
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

local function ghostTrail(from, to)
	for k = 0, 4 do
		local p = from:Lerp(to, k / 4)
		local ghost = VFXLib.part({ Size = Vector3.new(2, 5, 1), CFrame = CFrame.new(p), Color = VIOLET, Material = Enum.Material.ForceField, Transparency = 0.3 })
		VFXLib.animate(0.4 + k * 0.1, function(a)
			ghost.Transparency = 0.3 + 0.7 * a
		end, function()
			ghost:Destroy()
		end)
	end
	local line = VFXLib.part({ Size = Vector3.new(0.3, 0.3, (to - from).Magnitude + 0.1), CFrame = CFrame.lookAt((from + to) / 2, to), Color = PINK, Material = Enum.Material.Neon, Transparency = 0.2 })
	VFXLib.animate(0.5, function(a)
		line.Transparency = 0.2 + 0.8 * a
	end, function()
		line:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Cutscenes
---------------------------------------------------------------------------
local lastCut = {}

local function headOf(character, root)
	local head = character:FindFirstChild("Head")
	return function()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
end

local function standHeadOf(character, root)
	return function()
		local stand = TuskStand.get and TuskStand.get(character)
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(1.4, 3.2, 2.2)).Position
	end
end

-- ANOTHER ONE BITES THE DUST (for Kira, in the windup).
local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.BitesTheDustUlt == false or (lastCut.Ult and os.clock() - lastCut.Ult < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastCut.Ult = os.clock()
	local headPos, standHead = headOf(character, root), standHeadOf(character, root)
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.3, time * 0.3, time * 0.4 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "BTDUltCut"
	look.Parent = Lighting
	local ok = Cutscenes.play({
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3 + right * 0.8, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 + right * 0.5, h) or nil
		end, Time = T[1], FOV = { 42, 34 }, Title = "KILLER QUEEN...", Color = PINK },
		{ From = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 3 - right * 0.6, s) or nil
		end, To = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 2 - right * 0.3, s) or nil
		end, Time = T[2], FOV = { 40, 30 }, Title = "DAISAN NO BAKUDAN", Subtitle = "THE THIRD BOMB", Color = VIOLET },
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 8 + Vector3.new(0, 2, 0), root.Position + Vector3.new(0, 14, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 14 + Vector3.new(0, 4, 0), root.Position + Vector3.new(0, 24, 0)) or nil
		end, Time = T[3], FOV = { 55, 66 }, Title = "BITES THE DUST", Subtitle = "THE MORNING WILL REPEAT", Color = WHITE },
	}, { Priority = 2, Skippable = true, OnEnd = function()
		look:Destroy()
	end })
	if not ok then
		look:Destroy()
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = time + 0.4 })
	VFXLib.animate(time, function(a)
		look.TintColor = Color3.new(1, 1, 1):Lerp(SEPIA, a)
		look.Saturation = -0.4 * a
	end)
	task.delay(T[1] + T[2], function()
		backwardClock(root.Position, T[3] + 0.5)
		CameraFX.fovPunch(-10, 0.4)
	end)
	return true
end

-- The Requiem Arrow pierces Killer Queen (for Kira).
local function arrowCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.BitesTheDustArrow == false then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local headPos, standHead = headOf(character, root), standHeadOf(character, root)
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local centre = root.Position
	local T = { time * 0.22, time * 0.2, time * 0.22, time * 0.36 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "BTDArrowCut"
	look.Parent = Lighting
	local props = {}
	local function cleanup()
		for _, p in ipairs(props) do
			if p.Parent then
				p:Destroy()
			end
		end
		look:Destroy()
	end
	local ok = Cutscenes.play({
		{ From = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 6 + right * 2, s) or nil
		end, To = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 3 + right * 1, s) or nil
		end, Time = T[1], FOV = { 50, 40 }, Title = "THE ARROW...", Color = VIOLET },
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.6, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 1.8, h) or nil
		end, Time = T[2], FOV = { 40, 32 }, Title = "I JUST WANT TO LIVE QUIETLY", Color = PINK },
		{ From = CFrame.lookAt(centre + Vector3.new(0, 1, 0) - fwd * 6, centre + Vector3.new(0, 40, 0) + fwd * 30), To = CFrame.lookAt(centre + Vector3.new(0, 2, 0) - fwd * 7, centre + Vector3.new(0, 60, 0) + fwd * 30), Time = T[3], FOV = { 60, 70 }, Title = "THE MORNING...", Subtitle = "...REPEATS", Color = SEPIA },
		{ From = CFrame.lookAt(centre + fwd * 12 - right * 8 + Vector3.new(0, 3, 0), centre + Vector3.new(0, 3, 0)), To = CFrame.lookAt(centre + fwd * 6 - right * 14 + Vector3.new(0, 6, 0), centre + Vector3.new(0, 3, 0)), Time = T[4], FOV = { 60, 56 }, Title = "KILLER QUEEN", Subtitle = "BITES THE DUST", Color = PINK },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = time })
	-- 1: violet crackling round the Stand.
	task.delay(0.3, function()
		VFXLib.burst(standHead(), { Count = 24, Color = VIOLET, Speed = 14, Lifetime = 0.6 })
		CameraFX.shake(0.4, 0.4)
	end)
	-- 3: the sky turns morning-gold; the clock turns back.
	task.delay(T[1] + T[2], function()
		VFXLib.animate(T[3], function(a)
			look.TintColor = Color3.new(1, 1, 1):Lerp(SEPIA, a)
			look.Brightness = 0.1 * a
		end)
		backwardClock(centre + fwd * 30 + Vector3.new(0, 14, 0), T[3] + T[4])
	end)
	-- 4: a pink flash, and he's changed.
	task.delay(T[1] + T[2] + T[3], function()
		boom(standHead(), 0.8)
		VFXLib.animate(0.5, function(a)
			look.TintColor = SEPIA:Lerp(Color3.new(1, 1, 1), a)
			look.Brightness = 0.1 * (1 - a)
		end)
	end)
	return true
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root or data.Move ~= "BitesTheDust" then
		return
	end
	if data.Phase == "Plant" and typeof(data.Target) == "Instance" then
		TuskAnimation.play(character, "KiraClick")
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0.6, 1, -3), Duration = 0.3 })
		tinyQueen(data.Target, data.Time or 10)
		label(data.Target:FindFirstChild("Head"), "BITES THE DUST", PINK, 2, 260)
		VFXLib.sound(sounds.Swing, root, 0.5, 1.4)
	elseif (data.Phase == "Trigger" or data.Phase == "Expire") and data.Position then
		local big = data.Phase == "Trigger"
		boom(data.Position, big and 1.2 or 0.7)
		if big then
			label(typeof(data.Target) == "Instance" and data.Target:FindFirstChild("Head") or nil, "YOU TOUCHED HIM", PINK, 1.6, 300)
			if data.Undo and data.Undo > 0 then
				label(character:FindFirstChild("Head"), "+" .. math.floor(data.Undo) .. " · NEVER HAPPENED", Color3.fromRGB(150, 240, 170), 1.6, 260)
			end
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "KiraClick")
		if not (Common.isLocal(character) and ultCutscene(character, data.Windup or 3)) then
			label(character:FindFirstChild("Head"), "ANOTHER ONE BITES THE DUST", PINK, 2.2, 420)
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.6, 0.9)
	elseif data.Phase == "Loop" and data.Position then
		local time = data.Time or 5
		backwardClock(data.Position, time)
		local ring = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(data.Position), Color = VIOLET, Material = Enum.Material.ForceField, Transparency = 0.4 })
		ring.Shape = Enum.PartType.Ball
		VFXLib.animate(0.6, function(a)
			local d = (data.Range or 60) * 2 * VFXLib.easeOut(a)
			ring.Size = Vector3.new(d, d, d)
			ring.Transparency = 0.4 + 0.5 * a
		end, function()
			VFXLib.animate(time - 0.6, function(b)
				ring.Transparency = 0.9 + 0.1 * b
			end, function()
				ring:Destroy()
			end)
		end)
		for _, target in ipairs(data.Caught or {}) do
			if typeof(target) == "Instance" then
				label(target:FindFirstChild("Head"), "CAUGHT IN THE LOOP", VIOLET, 1.6, 260)
			end
		end
		-- An old-morning tint for anyone inside.
		if nearLocal(data.Position, (data.Range or 60) + 5) then
			local tint = Instance.new("ColorCorrectionEffect")
			tint.Name = "BTDLoop"
			tint.Parent = Lighting
			VFXLib.animate(time, function(a)
				local s = math.min(1, a * 6) * (a > 0.9 and (1 - a) / 0.1 or 1)
				tint.TintColor = Color3.new(1, 1, 1):Lerp(SEPIA, s)
				tint.Saturation = -0.5 * s
			end, function()
				tint:Destroy()
			end)
		end
	elseif data.Phase == "Rewind" then
		for _, b in ipairs(data.Back or {}) do
			if b.From and b.To then
				ghostTrail(b.From, b.To)
			end
		end
		for _, r in ipairs(data.Repeats or {}) do
			if r.Position then
				boom(r.Position, 0.9)
				local target = r.Target
				label(typeof(target) == "Instance" and target:FindFirstChild("Head") or nil, "FATE · " .. math.floor(r.Damage or 0), PINK, 1.6, 240)
			end
		end
		if data.Position and nearLocal(data.Position, 80) then
			TuskVFX.ScreenTint(0.5, { Tint = Color3.fromRGB(200, 160, 255), Brightness = 0.2, Saturation = -0.6, Contrast = 0.3, Release = 0.05, FadeOut = 0.4 })
			CameraFX.shake(0.5, 0.3)
		end
		if character and character:FindFirstChild("Head") then
			label(character:FindFirstChild("Head"), "BITES THE DUST", WHITE, 1.8, 360)
		end
	end
end

function BTDVFX.handle(name, data)
	if name == "M1" or name == "M1Finisher" then
		KiraVFX.handle(name, data)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function BTDVFX.step() end

-- The Requiem Arrow pierces Killer Queen.
Net.get("WorldFX").OnClientEvent:Connect(function(kind, data)
	if kind == "RequiemArrow" and typeof(data) == "table" and data.Phase == "Requiem" and data.Who == "Kira" then
		local character = data.Character
		if typeof(character) == "Instance" and localPlayer and data.Player == localPlayer.UserId then
			arrowCutscene(character, data.Time or 7)
		end
	end
end)

return BTDVFX
```
