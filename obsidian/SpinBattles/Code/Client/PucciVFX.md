---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# PucciVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `PucciVFX` (capitals matter) |

**What it does:** Client visuals for Enrico Pucci / WHITESNAKE. Blocky. Whitesnake (WhitesnakeStand) looms behind him with a pale aura; Pucci stands with a hand on his hip, the other raised palm up WHITESNAKE COMBO: grey-lavender fists and a heavy finishing blow STAND DISC: Whitesnake's hand thrusts out; a shining DISC pops out of their head and spins back into its hand; "NO STAND" hangs over them while they can't use abilities MELTING FOG: pale lavender fog rolls out round him. Anyone melting in it drips colour; if it's you, your view goes misty and runny COMMAND DISC: a disc flies into their head: a big "STOP." and they turn pale, frozen DISC EXTRACTION (ultimate): a short cutscene for him (Whitesnake close up over its victim; TuskConfig.Cutscenes.Whitesnake). Then TWO discs burst out of their head (gold: Stand, silver: memory) and fly to Whitesnake. Whoever lost them sees their view drain grey: "YOUR MEMORIES WERE STOLEN"

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PucciVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.PucciVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.PucciVFX)

	Client visuals for Enrico Pucci / WHITESNAKE. Blocky.
	  * Whitesnake (WhitesnakeStand) looms behind him with a pale aura;
	    Pucci stands with a hand on his hip, the other raised palm up
	  * WHITESNAKE COMBO: grey-lavender fists and a heavy finishing blow
	  * STAND DISC: Whitesnake's hand thrusts out; a shining DISC pops out
	    of their head and spins back into its hand; "NO STAND" hangs over
	    them while they can't use abilities
	  * MELTING FOG: pale lavender fog rolls out round him. Anyone melting
	    in it drips colour; if it's you, your view goes misty and runny
	  * COMMAND DISC: a disc flies into their head: a big "STOP." and they
	    turn pale, frozen
	  * DISC EXTRACTION (ultimate): a short cutscene for him (Whitesnake
	    close up over its victim; TuskConfig.Cutscenes.Whitesnake). Then TWO
	    discs burst out of their head (gold: Stand, silver: memory) and fly
	    to Whitesnake. Whoever lost them sees their view drain grey:
	    "YOUR MEMORIES WERE STOLEN"
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local Common = require(script.Parent.Parent.TuskActCommon)
local Fighters = require(script.Parent.Parent.Fighters)
local TuskStand = require(script.Parent.Parent.TuskStand)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local WhitesnakeStand = require(script.Parent.WhitesnakeStand)

local PucciVFX = {}
local ACT = 36
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, WhitesnakeStand.build, { Aura = WhitesnakeStand.Aura, AuraLight = WhitesnakeStand.AuraLight, Offset = WhitesnakeStand.Offset })

local LAVENDER = Color3.fromRGB(190, 180, 230)
local PALE = Color3.fromRGB(236, 232, 250)
local GOLD = Color3.fromRGB(230, 180, 70)
local SILVER = Color3.fromRGB(214, 222, 236)
local FOG = Color3.fromRGB(226, 220, 244)

local stanced = {}
local lastUltCut
local mistUntil = 0 -- (your view is misty from the fog until then)

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function isLocalTarget(target)
	return typeof(target) == "Instance" and Players:GetPlayerFromCharacter(target) == localPlayer
end

local function label(adornee, text, color, duration, size, offset, stay)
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
		if not stay then
			bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		end
		local fade = stay and (a > 0.85 and (a - 0.85) / 0.15 or 0) or math.max(0, a * 1.6 - 0.6)
		t.TextTransparency = fade
		t.TextStrokeTransparency = 0.1 + 0.9 * fade
	end, function()
		bb:Destroy()
	end)
end

local function headPos(model)
	local h = model and model.Parent and (model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart"))
	return h and h.Position or nil
end

-- Whitesnake's left hand (where the discs go), or near Pucci.
local function standHand(character)
	local stand = TuskStand.get(character)
	local arm = stand and stand.Model and stand.Model:FindFirstChild("ArmL")
	local hand = arm and arm:FindFirstChild("Hand", true)
	if hand then
		return hand.Position
	end
	local root = Common.rootOf(character)
	return root and (root.CFrame * CFrame.new(-1.2, 1.5, 1)).Position or nil
end

-- A shining disc flying from one (moving) point to another, spinning.
local function flyDisc(from, to, time, color)
	local disc = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 1.1, 1.1), Color = color or SILVER, Material = Enum.Material.Neon, Transparency = 0.05 })
	disc.Shape = Enum.PartType.Cylinder
	local hole = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 0.25, 0.25), Color = Color3.fromRGB(40, 40, 50), Transparency = 0 })
	hole.Shape = Enum.PartType.Cylinder
	local function get(v)
		return type(v) == "function" and v() or v
	end
	local last0, last1
	VFXLib.animate(time, function(a)
		local p0, p1 = get(from) or last0, get(to) or last1
		if not p0 or not p1 then
			return
		end
		last0, last1 = p0, p1
		local p = p0:Lerp(p1, a) + Vector3.new(0, math.sin(a * math.pi) * 2, 0)
		local cf = CFrame.new(p) * CFrame.Angles(0, a * 20, math.pi / 2 + a * 4)
		disc.CFrame = cf
		hole.CFrame = cf
	end, function()
		disc:Destroy()
		hole:Destroy()
	end)
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.9) * size, Color = LAVENDER, Transparency = 0.1 })
	local band = VFXLib.part({ Size = Vector3.new(0.84, 0.79, 0.4) * size, Color = Color3.fromRGB(26, 22, 36), Transparency = 0.1 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		band.CFrame = cf * CFrame.new(0, 0, 0.6 * size)
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		band.Transparency = t
	end, function()
		f:Destroy()
		band:Destroy()
	end)
end

-- Drips of melting colour running off someone.
local function drips(target, count)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	for _ = 1, count do
		local start = tr.Position + Vector3.new((math.random() - 0.5) * 1.8, 1 + math.random() * 1.5, (math.random() - 0.5) * 1)
		local d = VFXLib.part({ Size = Vector3.new(0.18, 0.4, 0.18), CFrame = CFrame.new(start), Color = math.random() < 0.5 and LAVENDER or Color3.fromRGB(240, 170, 220), Transparency = 0.2 })
		VFXLib.animate(0.6, function(a)
			d.CFrame = CFrame.new(start - Vector3.new(0, a * a * 3, 0))
			d.Size = Vector3.new(0.18, 0.4 + a * 0.6, 0.18)
			d.Transparency = 0.2 + 0.8 * a
		end, function()
			d:Destroy()
		end)
	end
end

-- Your view goes misty and runny while you're melting.
local mistGui
local function mist(seconds)
	mistUntil = math.max(mistUntil, os.clock() + seconds)
	if mistGui then
		return
	end
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "WhitesnakeMist"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 36
	local veil = Instance.new("Frame")
	veil.BorderSizePixel = 0
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = FOG
	veil.BackgroundTransparency = 1
	veil.Parent = gui
	local runs = {}
	for k = 1, 8 do
		local r = Instance.new("Frame")
		r.BorderSizePixel = 0
		r.Size = UDim2.fromScale(0.03, 0.2)
		r.Position = UDim2.fromScale(k / 9, 0)
		r.BackgroundColor3 = k % 2 == 0 and LAVENDER or Color3.fromRGB(240, 180, 220)
		r.BackgroundTransparency = 1
		r.Parent = gui
		runs[k] = { Frame = r, Speed = 0.1 + math.random() * 0.15 }
	end
	gui.Parent = pg
	mistGui = gui
	local t0 = os.clock()
	local job
	job = VFXLib.animate(60, function()
		local left = mistUntil - os.clock()
		local k = math.clamp(left / 0.4, 0, 1)
		veil.BackgroundTransparency = 1 - 0.45 * k
		for _, r in ipairs(runs) do
			local len = ((os.clock() - t0) * r.Speed) % 0.6 + 0.1
			r.Frame.Size = UDim2.fromScale(0.03, len)
			r.Frame.BackgroundTransparency = 1 - 0.5 * k
		end
		if left <= 0 and job then
			VFXLib.cancel(job)
			gui:Destroy()
			if mistGui == gui then
				mistGui = nil
			end
		end
	end, function()
		gui:Destroy()
		if mistGui == gui then
			mistGui = nil
		end
	end)
end

local function drain(time, text)
	local lighting = game:GetService("Lighting")
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "WhitesnakeDrain"
	cc.Parent = lighting
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui, words
	if pg and text then
		gui = Instance.new("ScreenGui")
		gui.Name = "WhitesnakeStolen"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 37
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, 0.3)
		t.Size = UDim2.fromScale(0.7, 0.07)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.Text = text
		t.TextColor3 = PALE
		t.TextStrokeTransparency = 0.2
		t.Parent = gui
		words = t
		gui.Parent = pg
	end
	VFXLib.animate(time, function(a)
		local k = a < 0.08 and a / 0.08 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.Saturation = -0.8 * k
		cc.Contrast = 0.1 * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(220, 214, 240), k)
		if words then
			words.TextTransparency = a > 0.3 and math.min(1, (a - 0.3) / 0.2) or 0
			words.TextStrokeTransparency = words.TextTransparency
		end
	end, function()
		cc:Destroy()
		if gui then
			gui:Destroy()
		end
	end)
end

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, target, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.Whitesnake == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local function wsHead()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.6, 2.8)).Position
	end
	local function shot(a)
		local h = wsHead()
		local t = headPos(target) or (root.Position + root.CFrame.LookVector * 8)
		-- Low, beside the victim, looking up at Whitesnake over them.
		local side = root.CFrame.RightVector
		return CFrame.lookAt(t + side * (2.4 - a * 0.6) - root.CFrame.LookVector * (-1.5) - Vector3.new(0, 1.2, 0), h:Lerp(t, 0.3))
	end
	return Cutscenes.play({
		{ From = function()
			return root.Parent and shot(0) or nil
		end, To = function()
			return root.Parent and shot(1) or nil
		end, Time = time, FOV = { 52, 42 }, Title = "DISC EXTRACTION", Subtitle = "WHITESNAKE", Color = LAVENDER },
	}, { Priority = 2, Skippable = true })
end
PucciVFX.ultCutscene = ultCutscene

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
	TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	fist((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, root.CFrame.LookVector, index == 4 and 1.6 or 1.1)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	local move, phase = data.Move, data.Phase
	if (move == "StandDisc" or move == "Command") and phase == "Wind" and character then
		TuskAnimation.play(character, move == "Command" and "PUCommand" or "PUReach")
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 1, -4), Duration = (data.Windup or 0.3) + 0.35 })
	elseif phase == "Miss" and data.Position then
		VFXLib.burst(data.Position, { Count = 6, Color = LAVENDER, Speed = 8, Lifetime = 0.3 })
	elseif move == "StandDisc" and phase == "Pull" and target then
		flyDisc(function()
			return headPos(target)
		end, function()
			return standHand(character)
		end, 0.5, GOLD)
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1.5, 0), { Size = 3.6, Rays = 8, Color = LAVENDER, Color2 = GOLD, Duration = 0.18 })
		end
		if character then
			label(character:FindFirstChild("Head"), "STAND DISC!", GOLD, 0.9, 200)
		end
		label(target:FindFirstChild("Head"), "NO STAND", PALE, data.Time or 4, 170, Vector3.new(0, 3.2, 0), true)
		if isMe(character) or isLocalTarget(target) then
			CameraFX.impactFrame(pal.Light)
		end
	elseif move == "Fog" then
		if phase == "Spread" and data.Position and character then
			TuskAnimation.play(character, "PUFog")
			label(character:FindFirstChild("Head"), "MELTING FOG", LAVENDER, 1.0, 200)
			local c, r, time = data.Position, data.Radius or 16, data.Time or 5
			local puffs = {}
			for k = 1, 22 do
				local a = k / 22 * math.pi * 2
				local dist = r * (0.25 + (k % 4) * 0.22)
				local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (4 + (k % 3) * 1.5), Color = k % 3 == 0 and LAVENDER or FOG, Transparency = 1 })
				p.Shape = Enum.PartType.Ball
				puffs[k] = { Part = p, At = c + Vector3.new(math.cos(a) * dist, -1.5 + (k % 2), math.sin(a) * dist), Drift = a }
			end
			VFXLib.animate(time, function(a)
				local grow = math.min(1, a * 5)
				local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
				for _, q in ipairs(puffs) do
					q.Part.CFrame = CFrame.new(q.At + Vector3.new(math.cos(q.Drift + a * 3), 0, math.sin(q.Drift + a * 3)) * 0.8)
					q.Part.Transparency = math.min(1, 1 - 0.55 * grow + 0.55 * fadeOut)
				end
			end, function()
				for _, q in ipairs(puffs) do
					q.Part:Destroy()
				end
			end)
		elseif phase == "Melt" then
			for _, t in ipairs(data.Targets or {}) do
				if typeof(t) == "Instance" then
					drips(t, 3)
					if isLocalTarget(t) then
						mist((data.Time or 0.6) + 0.1)
					end
				end
			end
		end
	elseif move == "Command" and phase == "Insert" and target then
		flyDisc(function()
			return standHand(character)
		end, function()
			return headPos(target)
		end, 0.3, SILVER)
		label(target:FindFirstChild("Head"), "STOP.", PALE, data.Time or 1.8, 240, Vector3.new(0, 3.4, 0), true)
		local hl = Instance.new("Highlight")
		hl.FillColor = PALE
		hl.FillTransparency = 0.5
		hl.OutlineColor = LAVENDER
		hl.Adornee = target
		hl.Parent = VFXLib.Folder
		task.delay(data.Time or 1.8, function()
			hl:Destroy()
		end)
		if isLocalTarget(target) then
			CameraFX.impactFrame(PALE)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	if data.Phase == "Seize" and character and root then
		TuskAnimation.play(character, "PUExtract")
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.2, -4.5), Duration = (data.Windup or 0.8) + 0.4 })
		if isMe(character) then
			ultCutscene(character, target, data.Windup or 0.8)
		else
			label(character:FindFirstChild("Head"), "WHITESNAKE!", LAVENDER, 1.2, 260)
		end
		if target then
			drips(target, 8)
		end
	elseif data.Phase == "Extract" and target then
		-- Two discs: the Stand (gold) and the memory (silver).
		for k, color in ipairs({ GOLD, SILVER }) do
			task.delay((k - 1) * 0.12, function()
				flyDisc(function()
					return headPos(target)
				end, function()
					return standHand(character)
				end, 0.6, color)
			end)
		end
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1.5, 0), { Size = 6, Rays = 12, Color = LAVENDER, Color2 = GOLD, Duration = 0.25 })
			CameraFX.shakeAt(tr.Position, 0.8, 50)
		end
		label(target:FindFirstChild("Head"), "NO STAND · NO MEMORY", PALE, data.Time or 8, 260, Vector3.new(0, 3.2, 0), true)
		if isLocalTarget(target) then
			drain(data.Time or 8, "YOUR MEMORIES WERE STOLEN")
			CameraFX.impactFrame(PALE)
		elseif isMe(character) then
			CameraFX.impactFrame(pal.Light)
			label(character:FindFirstChild("Head"), "DISC EXTRACTION", GOLD, 1.4, 280)
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepStance()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local want = character:GetAttribute("TuskAct") == ACT
			if want and not stanced[character] then
				stanced[character] = true
				TuskAnimation.hold(character, "PUStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "PUStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function PucciVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function PucciVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return PucciVFX
```
