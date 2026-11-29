---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# KarsVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `KarsVFX` (capitals matter) |

**What it does:** KARS (Act 41; server: TuskActs/Kars). No Stand: blades of light. M1: a blade of light flashes from his forearm with each slash BRILLIANT BLADE: a streak of light along his dash, cuts in the air FLESH ABSORPTION: veins of light from his hands into them PILLAR MAN'S AMBUSH: he melts into the ground (a dark ripple) and bursts up behind them in a spray of stone SHINING BLADE STORM: a short cutscene for him (Cutscenes.KarsUlt), then a whirlwind of light blades round him and a burst THE RED STONE OF AJA (WorldFX "RedStone"): only Kars sees it glow red (through walls) with a red beam into the sky, and gets its prompt; while a Kars holds it (3 s) everyone sees a red pillar there; the transformation cutscene for him (Cutscenes.UltimateLifeform); a red sun-flare for everyone else Shared pieces (label, blade, flare) are exported for UltimateKarsVFX.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **KarsVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.KarsVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.KarsVFX)

	KARS (Act 41; server: TuskActs/Kars). No Stand: blades of light.
	  * M1: a blade of light flashes from his forearm with each slash
	  * BRILLIANT BLADE: a streak of light along his dash, cuts in the air
	  * FLESH ABSORPTION: veins of light from his hands into them
	  * PILLAR MAN'S AMBUSH: he melts into the ground (a dark ripple) and
	    bursts up behind them in a spray of stone
	  * SHINING BLADE STORM: a short cutscene for him (Cutscenes.KarsUlt),
	    then a whirlwind of light blades round him and a burst
	  * THE RED STONE OF AJA (WorldFX "RedStone"): only Kars sees it glow
	    red (through walls) with a red beam into the sky, and gets its
	    prompt; while a Kars holds it (3 s) everyone sees a red pillar there; the transformation cutscene for him
	    (Cutscenes.UltimateLifeform); a red sun-flare for everyone else
	Shared pieces (label, blade, flare) are exported for UltimateKarsVFX.
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local Common = require(script.Parent.Parent.TuskActCommon)
local Cutscenes = require(script.Parent.Parent.Cutscenes)

local KarsVFX = {}
local ACT = 41
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

local BLADE = Color3.fromRGB(170, 150, 255) -- (a violet-blue blade, as in the art)
local LIGHT = Color3.fromRGB(230, 250, 255)
local RED = Color3.fromRGB(230, 40, 40)
local SUN = Color3.fromRGB(255, 220, 140)
local STONE = Color3.fromRGB(150, 130, 104)
KarsVFX.Colors = { BLADE = BLADE, LIGHT = LIGHT, RED = RED, SUN = SUN }

local function nearLocal(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and (r.Position - pos).Magnitude <= range
end
KarsVFX.nearLocal = nearLocal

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
KarsVFX.label = label

-- A blade of light growing from his forearm for a moment.
local function armBlade(character, side, time, color)
	local arm = character:FindFirstChild(side == 1 and "RightLowerArm" or "LeftLowerArm") or character:FindFirstChild(side == 1 and "Right Arm" or "Left Arm")
	if not arm then
		return
	end
	local blade = VFXLib.part({ Size = Vector3.new(0.12, 2.6, 0.5), Color = color or BLADE, Material = Enum.Material.Neon, Transparency = 0.1 })
	VFXLib.animate(time or 0.3, function(a)
		if arm.Parent then
			blade.CFrame = arm.CFrame * CFrame.new(side * 0.55, -0.3, 0) * CFrame.Angles(0, 0, side * 0.2)
		end
		blade.Transparency = 0.1 + 0.9 * math.max(0, a * 2 - 1)
	end, function()
		blade:Destroy()
	end)
end
KarsVFX.armBlade = armBlade

local function slashArc(cf, size, color)
	local arc = VFXLib.part({ Size = Vector3.new(6 * size, 0.15, 1.2 * size), CFrame = cf, Color = color or LIGHT, Material = Enum.Material.Neon, Transparency = 0.1 })
	VFXLib.animate(0.22, function(a)
		arc.CFrame = cf * CFrame.Angles(0, a * 1.6, 0)
		arc.Transparency = 0.1 + 0.9 * a
	end, function()
		arc:Destroy()
	end)
end
KarsVFX.slashArc = slashArc

-- A flare of red sunlight (the Stone of Aja).
local function flare(at, size, time)
	local ball = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = RED, Material = Enum.Material.Neon, Transparency = 0.1 })
	ball.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color = RED
	light.Range = 24 * size
	light.Brightness = 5
	light.Parent = ball
	VFXLib.animate(time or 0.6, function(a)
		local d = 10 * size * VFXLib.easeOut(a)
		ball.Size = Vector3.new(d, d, d)
		ball.Transparency = 0.1 + 0.9 * a
		light.Brightness = 5 * (1 - a)
	end, function()
		ball:Destroy()
	end)
end
KarsVFX.flare = flare

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	TuskAnimation.play(character, "DIO_M1_" .. math.clamp(index, 1, 4))
	local side = index % 2 == 1 and 1 or -1
	armBlade(character, side, 0.3)
	slashArc(root.CFrame * CFrame.new(0, 0.6, -3) * CFrame.Angles(0, 0, side * 0.5), index == 4 and 1.4 or 1)
	VFXLib.sound(sounds.Swing, root, 0.5, 1.2 + index * 0.05)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local move, phase = data.Move, data.Phase
	if move == "BladeDash" then
		if phase == "Wind" then
			armBlade(character, 1, 0.6)
			armBlade(character, -1, 0.6)
		elseif phase == "Cut" and data.From and data.To then
			local from, to = data.From, data.To
			local streak = VFXLib.part({ Size = Vector3.new(0.6, 0.6, math.max(1, (to - from).Magnitude)), CFrame = CFrame.lookAt((from + to) / 2, to), Color = LIGHT, Material = Enum.Material.Neon, Transparency = 0.05 })
			VFXLib.animate(0.4, function(a)
				streak.Size = Vector3.new(0.6 * (1 - a) + 0.05, 0.6 * (1 - a) + 0.05, streak.Size.Z)
				streak.Transparency = 0.05 + 0.95 * a
			end, function()
				streak:Destroy()
			end)
			for k = 1, 4 do
				local p = from:Lerp(to, k / 5)
				slashArc(CFrame.new(p) * CFrame.Angles(0, k, (k % 2 == 0 and 1 or -1) * 0.8), 0.8, BLADE)
			end
			if nearLocal(to, 40) then
				CameraFX.shake(0.25, 0.15)
			end
			VFXLib.sound(sounds.Swing, root, 0.7, 0.8)
		end
	elseif move == "Absorb" then
		if phase == "Grab" and typeof(data.Target) == "Instance" then
			TuskAnimation.play(character, "DIOGrab")
			label(data.Target:FindFirstChild("Head"), "ABSORBED", BLADE, 1.4, 220)
		elseif phase == "Tick" and typeof(data.Target) == "Instance" then
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if tr then
				for k = 1, 3 do
					local vein = VFXLib.part({ Size = Vector3.new(0.12, 0.12, (tr.Position - root.Position).Magnitude), CFrame = CFrame.lookAt((tr.Position + root.Position) / 2 + Vector3.new(0, (k - 2) * 0.4, 0), tr.Position), Color = BLADE, Material = Enum.Material.Neon, Transparency = 0.2 })
					VFXLib.animate(0.25, function(a)
						vein.Transparency = 0.2 + 0.8 * a
					end, function()
						vein:Destroy()
					end)
				end
				VFXLib.burst(tr.Position, { Count = 5, Color = RED, Speed = 6, Lifetime = 0.3 })
			end
		end
	elseif move == "Ambush" then
		if phase == "Sink" and data.From then
			local ripple = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 2, 2), CFrame = CFrame.new(data.From - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(40, 30, 30), Material = Enum.Material.SmoothPlastic, Transparency = 0.2 })
			ripple.Shape = Enum.PartType.Cylinder
			VFXLib.animate(data.Windup or 0.45, function(a)
				local d = 2 + 6 * a
				ripple.Size = Vector3.new(0.2, d, d)
				ripple.Transparency = 0.2 + 0.8 * a
			end, function()
				ripple:Destroy()
			end)
		elseif phase == "Burst" and data.Position then
			VFXLib.burst(data.Position - Vector3.new(0, 2, 0), { Count = 16, Color = STONE, Speed = 22, Lifetime = 0.5 })
			TuskVFX.CreateGroundCracks(data.Position - Vector3.new(0, 2.8, 0), { Radius = 6, Color = STONE })
			armBlade(character, 1, 0.4, LIGHT)
			label(character:FindFirstChild("Head"), "FROM BELOW!", BLADE, 1.2, 220)
			if nearLocal(data.Position, 40) then
				CameraFX.shake(0.4, 0.2)
			end
		end
	end
end

local lastCut = {}

local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.KarsUlt == false or (lastCut.Ult and os.clock() - lastCut.Ult < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastCut.Ult = os.clock()
	local head = character:FindFirstChild("Head")
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local function h()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local ok = Cutscenes.play({
		{ From = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 2.8 + right * 0.6, h()) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 2 + right * 0.4, h()) or nil
		end, Time = time * 0.45, FOV = { 42, 34 }, Title = "KAGAYAKU YAIBA", Subtitle = "THE SHINING BLADES", Color = BLADE },
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 7 - right * 4 + Vector3.new(0, 1, 0), root.Position + Vector3.new(0, 1, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 11 + right * 4 + Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 1.5, 0)) or nil
		end, Time = time * 0.55, FOV = { 55, 64 }, Title = "SHINING BLADE STORM", Color = LIGHT },
	}, { Priority = 2, Skippable = true })
	if ok then
		task.delay(time * 0.3, function()
			armBlade(character, 1, time * 0.7, LIGHT)
			armBlade(character, -1, time * 0.7, LIGHT)
		end)
	end
	return ok
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIOZaWarudo")
		if not (Common.isLocal(character) and ultCutscene(character, data.Windup or 2.2)) then
			label(character:FindFirstChild("Head"), "SHINING BLADE STORM", BLADE, 2, 360)
		end
	elseif data.Phase == "Storm" and root then
		local time, radius = data.Time or 3, data.Radius or 13
		local blades = {}
		for k = 1, 10 do
			blades[k] = VFXLib.part({ Size = Vector3.new(0.15, 0.8, 4), Color = k % 2 == 0 and BLADE or LIGHT, Material = Enum.Material.Neon, Transparency = 0.1 })
		end
		local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, radius * 2, radius * 2), Color = BLADE, Material = Enum.Material.ForceField, Transparency = 0.6 })
		ring.Shape = Enum.PartType.Cylinder
		local t0 = os.clock()
		VFXLib.animate(time, function(a)
			if not root.Parent then
				return
			end
			local spin = (os.clock() - t0) * 9
			for k, b in ipairs(blades) do
				local ang = spin + k / #blades * math.pi * 2
				local r = radius * (0.4 + 0.5 * ((k % 3) / 2))
				b.CFrame = CFrame.new(root.Position + Vector3.new(math.cos(ang) * r, (k % 4) * 0.8 - 1, math.sin(ang) * r)) * CFrame.Angles(0, -ang, 0.3)
			end
			ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		end, function()
			for _, b in ipairs(blades) do
				b:Destroy()
			end
			ring:Destroy()
		end)
		if nearLocal(root.Position, 40) then
			CameraFX.shake(0.2, time)
		end
	elseif data.Phase == "Burst" and data.Position then
		local burst = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(data.Position), Color = LIGHT, Material = Enum.Material.Neon, Transparency = 0.1 })
		burst.Shape = Enum.PartType.Ball
		VFXLib.animate(0.5, function(a)
			local d = 2 + (data.Radius or 13) * 2.2 * VFXLib.easeOut(a)
			burst.Size = Vector3.new(d, d, d)
			burst.Transparency = 0.1 + 0.9 * a
		end, function()
			burst:Destroy()
		end)
		TuskVFX.CreateGroundCracks(data.Position - Vector3.new(0, 2.8, 0), { Radius = (data.Radius or 13), Color = BLADE })
		if nearLocal(data.Position, 50) then
			CameraFX.shake(0.6, 0.35)
		end
	end
end

---------------------------------------------------------------------------
-- THE RED STONE OF AJA
---------------------------------------------------------------------------
local function ascendCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.UltimateLifeform == false then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local head = character:FindFirstChild("Head")
	local function h()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local centre = root.Position
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.2, time * 0.2, time * 0.25, time * 0.35 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "UltimateLifeformCut"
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
	-- The stone mask, and the Red Stone set into it.
	local mask = VFXLib.part({ Size = Vector3.new(1.3, 1.5, 0.3), Color = Color3.fromRGB(200, 196, 180), Material = Enum.Material.Slate, Transparency = 0 })
	local gem = VFXLib.part({ Size = Vector3.new(0.4, 0.5, 0.25), Color = RED, Material = Enum.Material.Neon, Transparency = 0 })
	table.insert(props, mask)
	table.insert(props, gem)
	VFXLib.animate(T[1] + T[2], function(a)
		local hp = h()
		local cf = CFrame.lookAt(hp + fwd * (2.5 - 1.8 * VFXLib.easeOut(math.min(1, a * 1.3))) + Vector3.new(0, 0.1, 0), hp + fwd * 5)
		mask.CFrame = cf
		gem.CFrame = cf * CFrame.new(0, 0.45, -0.15)
		if a > 0.9 then
			mask.Transparency = (a - 0.9) / 0.1
		end
	end)
	local ok = Cutscenes.play({
		{ From = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 4 + right * 1.2, h()) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 3 + right * 0.6, h()) or nil
		end, Time = T[1], FOV = { 44, 38 }, Title = "THE RED STONE OF AJA", Color = RED },
		{ From = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 2, h()) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 1.4, h()) or nil
		end, Time = T[2], FOV = { 38, 30 }, Title = "THE STONE MASK", Color = SUN },
		{ From = CFrame.lookAt(centre + fwd * 10 + Vector3.new(0, 1, 0), centre + Vector3.new(0, 30, 0)), To = CFrame.lookAt(centre + fwd * 12 + Vector3.new(0, 2, 0), centre + Vector3.new(0, 6, 0)), Time = T[3], FOV = { 60, 55 }, Title = "THE SUN...", Subtitle = "HAS NO POWER OVER ME", Color = SUN },
		{ From = CFrame.lookAt(centre + fwd * 14 - right * 8 + Vector3.new(0, 3, 0), centre + Vector3.new(0, 3, 0)), To = CFrame.lookAt(centre + fwd * 8 - right * 14 + Vector3.new(0, 8, 0), centre + Vector3.new(0, 4, 0)), Time = T[4], FOV = { 60, 58 }, Title = "THE ULTIMATE LIFEFORM", Subtitle = "KARS", Color = RED },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	TuskAnimation.play(character, "DIOZaWarudo")
	-- 3: a beam of sunlight from the sky into the stone; it blazes.
	task.delay(T[1] + T[2], function()
		local beam = VFXLib.part({ Size = Vector3.new(2, 120, 2), CFrame = CFrame.new(centre + Vector3.new(0, 62, 0)), Color = SUN, Material = Enum.Material.Neon, Transparency = 1 })
		table.insert(props, beam)
		VFXLib.animate(T[3] + 0.4, function(a)
			beam.Transparency = 1 - 0.6 * math.min(1, a * 5)
			if look.Parent then
				look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 200, 170), a)
				look.Brightness = 0.25 * a
			end
		end, function()
			beam:Destroy() -- (even if the cutscene was skipped before it appeared)
		end)
	end)
	-- 4: the flare, and he's changed.
	task.delay(T[1] + T[2] + T[3], function()
		flare(h(), 2.4, 0.9)
		CameraFX.shake(0.7, 0.6)
		VFXLib.animate(0.6, function(a)
			look.Brightness = 0.25 + 0.4 * (1 - a)
			look.TintColor = Color3.fromRGB(255, 200, 170):Lerp(Color3.new(1, 1, 1), a)
		end)
	end)
	return true
end

local channelFx -- the red pillar while someone holds the stone

local function onWorld(kind, data)
	if kind ~= "RedStone" or typeof(data) ~= "table" then
		return
	end
	local character = data.Character
	local mine = localPlayer and data.Player == localPlayer.UserId
	if data.Phase == "Spawned" then
		local c = localPlayer and localPlayer.Character
		if c and c:GetAttribute("TuskAct") == ACT then
			label(c:FindFirstChild("Head"), "THE RED STONE OF AJA IS IN FORT DUST", RED, 3.5, 440)
		end
	elseif data.Phase == "Channel" and data.Position then
		-- Everyone sees where he is: a red pillar over the stone while he holds it.
		local time = data.Time or 6
		local beam = VFXLib.part({ Size = Vector3.new(4, 200, 4), CFrame = CFrame.new(data.Position + Vector3.new(0, 100, 0)), Color = RED, Material = Enum.Material.Neon, Transparency = 0.4 })
		channelFx = { Beam = beam, Character = character, Until = os.clock() + time, Time = time }
		VFXLib.animate(time, function(a)
			if channelFx and channelFx.Beam == beam then
				beam.Transparency = 0.4 + 0.2 * math.sin(a * 30)
			end
		end, function()
			beam:Destroy()
		end)
		local c = localPlayer and localPlayer.Character
		if mine then
			label(character and character:FindFirstChild("Head"), "HOLD ON TO IT · DON'T GET HIT", RED, 2, 360)
		elseif c then
			label(c:FindFirstChild("Head"), string.upper(data.Name or "KARS") .. " IS TAKING THE RED STONE (FORT DUST)", RED, 3, 440)
		end
	elseif data.Phase == "ChannelBroken" then
		if channelFx and channelFx.Beam then
			channelFx.Beam:Destroy()
		end
		channelFx = nil
		if typeof(character) == "Instance" then
			label(character:FindFirstChild("Head"), "THE STONE SLIPPED AWAY", RED, 1.6, 300)
		end
	elseif data.Phase == "Taken" then
		if channelFx and channelFx.Beam then
			channelFx.Beam:Destroy()
		end
		channelFx = nil
		local c = localPlayer and localPlayer.Character
		if not mine and c then
			label(c:FindFirstChild("Head"), string.upper(data.Name or "KARS") .. " TOOK THE RED STONE OF AJA", RED, 3, 420)
		end
	elseif data.Phase == "Ascend" then
		if not (mine and typeof(character) == "Instance" and ascendCutscene(character, data.Time or 8)) and data.Position then
			flare(data.Position + Vector3.new(0, 2, 0), 3, 1.2)
			local beam = VFXLib.part({ Size = Vector3.new(3, 160, 3), CFrame = CFrame.new(data.Position + Vector3.new(0, 80, 0)), Color = SUN, Material = Enum.Material.Neon, Transparency = 0.5 })
			VFXLib.animate(data.Time or 8, function(a)
				beam.Transparency = 0.5 + 0.5 * a
			end, function()
				beam:Destroy()
			end)
		end
	elseif data.Phase == "Awakened" and typeof(character) == "Instance" then
		label(character:FindFirstChild("Head"), "THE ULTIMATE LIFEFORM", RED, 2.6, 420)
		local r = character:FindFirstChild("HumanoidRootPart")
		if r then
			flare(r.Position, 1.6, 0.8)
		end
	end
end

-- Only Kars sees the stone glow and gets its prompt.
local lit = {}
local toldStone = false
local function stepStone()
	local c = localPlayer and localPlayer.Character
	local isKars = c ~= nil and c:GetAttribute("TuskAct") == ACT
	local any = false
	for _, model in ipairs(CollectionService:GetTagged("RedStoneOfAja")) do
		any = true
		local prompt = model:FindFirstChild("TakeStone", true)
		if prompt then
			prompt.Enabled = isKars
		end
		local fx = lit[model]
		if isKars and not fx and model.PrimaryPart then
			-- Red, through walls, and a red beam into the sky so Kars can find it.
			local hl = Instance.new("Highlight")
			hl.FillColor = RED
			hl.FillTransparency = 0.25
			hl.OutlineColor = Color3.fromRGB(255, 90, 90)
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Adornee = model
			hl.Parent = VFXLib.Folder
			local anchor = VFXLib.part({ Size = Vector3.new(1.2, 220, 1.2), CFrame = model.PrimaryPart.CFrame * CFrame.new(0, 111, 0), Color = RED, Material = Enum.Material.Neon, Transparency = 0.55 })
			local light = Instance.new("PointLight")
			light.Color = RED
			light.Range = 18
			light.Brightness = 3
			light.Parent = anchor
			lit[model] = { hl, anchor }
		elseif not isKars and fx then
			fx[1]:Destroy()
			fx[2]:Destroy()
			lit[model] = nil
		end
	end
	for model, fx in pairs(lit) do
		if not model.Parent then
			fx[1]:Destroy()
			fx[2]:Destroy()
			lit[model] = nil
		end
	end
	if isKars and any and not toldStone then
		toldStone = true
		label(c:FindFirstChild("Head"), "THE RED STONE OF AJA IS IN FORT DUST", RED, 3.5, 440)
	elseif not isKars then
		toldStone = false
	end
end

function KarsVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, Common.palette(ACT))
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slow = 0
local lastShown
local function stepChannel()
	if not channelFx then
		return
	end
	local left = math.ceil(channelFx.Until - os.clock())
	if left < 0 then
		channelFx = nil
		return
	end
	if left ~= lastShown and typeof(channelFx.Character) == "Instance" then
		lastShown = left
		label(channelFx.Character:FindFirstChild("Head"), "THE RED STONE · " .. math.max(0, left), RED, 0.9, 240)
	end
end

function KarsVFX.step(dt)
	stepChannel()
	slow = slow + (dt or 1 / 60)
	if slow > 0.1 then
		slow = 0
		stepStone()
	end
end

Net.get("WorldFX").OnClientEvent:Connect(onWorld)

return KarsVFX
```
