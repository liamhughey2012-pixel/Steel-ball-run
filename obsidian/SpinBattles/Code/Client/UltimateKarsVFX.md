---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# UltimateKarsVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `UltimateKarsVFX` (capitals matter) |

**What it does:** THE ULTIMATE LIFEFORM (Kars, Act 42; server: TuskActs/UltimateKars). passive: a faint red shimmer as he heals; feathers drift off him M1: Kars's blades, red-gold HAMON OF THE ULTIMATE: a cone of golden lightning FEATHER BLADES: a fan of razor feathers streaking out FLESH SPIKES: bone spikes bursting from the ground in a line RED STONE BEAM: a cutscene for him (Cutscenes.RedStoneBeam): the stone raised to the sun, then a great red-gold beam Pieces from KarsVFX.

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **UltimateKarsVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.UltimateKarsVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.UltimateKarsVFX)

	THE ULTIMATE LIFEFORM (Kars, Act 42; server: TuskActs/UltimateKars).
	  * passive: a faint red shimmer as he heals; feathers drift off him
	  * M1: Kars's blades, red-gold
	  * HAMON OF THE ULTIMATE: a cone of golden lightning
	  * FEATHER BLADES: a fan of razor feathers streaking out
	  * FLESH SPIKES: bone spikes bursting from the ground in a line
	  * RED STONE BEAM: a cutscene for him (Cutscenes.RedStoneBeam): the
	    stone raised to the sun, then a great red-gold beam
	Pieces from KarsVFX.
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local Common = require(script.Parent.Parent.TuskActCommon)
local Fighters = require(script.Parent.Parent.Fighters)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local KarsVFX = require(script.Parent.KarsVFX)

local UKVFX = {}
local ACT = 42
local sounds = TuskConfig.Sounds
local label, armBlade, slashArc, flare, nearLocal = KarsVFX.label, KarsVFX.armBlade, KarsVFX.slashArc, KarsVFX.flare, KarsVFX.nearLocal
local RED = Color3.fromRGB(230, 40, 40)
local GOLD = Color3.fromRGB(255, 210, 90)
local SUN = Color3.fromRGB(255, 220, 140)
local BONE = Color3.fromRGB(236, 228, 210)
local FEATHER = Color3.fromRGB(246, 244, 240)

local function bolt(a, b, width, color)
	local pts = { a }
	for k = 1, 4 do
		table.insert(pts, a:Lerp(b, k / 5) + Vector3.new((math.random() - 0.5) * 2, (math.random() - 0.5) * 2, (math.random() - 0.5) * 2))
	end
	table.insert(pts, b)
	local segs = {}
	for k = 1, #pts - 1 do
		local p, q = pts[k], pts[k + 1]
		table.insert(segs, VFXLib.part({ Size = Vector3.new(width, width, (q - p).Magnitude + width), CFrame = CFrame.lookAt((p + q) / 2, q), Color = color or GOLD, Material = Enum.Material.Neon, Transparency = 0 }))
	end
	VFXLib.animate(0.25, function(t)
		for _, s in ipairs(segs) do
			s.Transparency = t
		end
	end, function()
		for _, s in ipairs(segs) do
			s:Destroy()
		end
	end)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local move, phase = data.Move, data.Phase
	if move == "Hamon" then
		if phase == "Wind" then
			VFXLib.burst(root.Position + Vector3.new(0, 1, 0), { Count = 10, Color = GOLD, Speed = 6, Lifetime = 0.4 })
		elseif phase == "Fire" and data.From and data.Direction then
			local range, cone = data.Range or 28, math.rad(data.Cone or 55)
			for k = 1, 9 do
				local yaw = (k / 9 - 0.5) * cone
				local dir = (CFrame.lookAt(Vector3.new(), data.Direction) * CFrame.Angles(0, yaw, 0)).LookVector
				bolt(data.From + Vector3.new(0, 1, 0), data.From + dir * range * (0.6 + math.random() * 0.4) + Vector3.new(0, math.random() * 2, 0), 0.3)
			end
			for _, p in ipairs(data.Hits or {}) do
				TuskVFX.CreateImpactStar(p, { Size = 3, Rays = 6, Color = GOLD, Color2 = SUN, Duration = 0.15 })
			end
			label(character:FindFirstChild("Head"), "HAMON!", GOLD, 1.2, 220)
			if nearLocal(data.From, 40) then
				CameraFX.shake(0.35, 0.2)
			end
			VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, root, 0.6, 1.2)
		end
	elseif move == "Feathers" and phase == "Fire" and data.From then
		for _, dir in ipairs(data.Directions or {}) do
			local f = VFXLib.part({ Size = Vector3.new(0.15, 0.5, 1.4), Color = FEATHER, Material = Enum.Material.SmoothPlastic, Transparency = 0 })
			local edge = VFXLib.part({ Size = Vector3.new(0.08, 0.1, 1.4), Color = RED, Material = Enum.Material.Neon, Transparency = 0 })
			local range = data.Range or 46
			VFXLib.animate(0.35, function(a)
				local p = data.From + dir * range * a
				local cf = CFrame.lookAt(p, p + dir)
				f.CFrame = cf
				edge.CFrame = cf * CFrame.new(0, 0.28, 0)
				if a > 0.8 then
					f.Transparency = (a - 0.8) / 0.2
					edge.Transparency = f.Transparency
				end
			end, function()
				f:Destroy()
				edge:Destroy()
			end)
		end
		VFXLib.sound(sounds.Swing, root, 0.6, 1.5)
	elseif move == "Spikes" and phase == "Spike" and data.Position then
		for k = 1, 3 do
			local h = 3 + math.random() * 3
			local spike = VFXLib.part({ Size = Vector3.new(0.8, h, 0.8), Color = BONE, Material = Enum.Material.SmoothPlastic, Transparency = 0 })
			local off = Vector3.new((math.random() - 0.5) * 3, 0, (math.random() - 0.5) * 3)
			local tilt = CFrame.Angles((math.random() - 0.5) * 0.6, 0, (math.random() - 0.5) * 0.6)
			VFXLib.animate(0.6, function(a)
				local up = a < 0.2 and a / 0.2 or (a > 0.75 and 1 - (a - 0.75) / 0.25 or 1)
				spike.CFrame = CFrame.new(data.Position + off + Vector3.new(0, -h / 2 + h * up, 0)) * tilt
			end, function()
				spike:Destroy()
			end)
		end
		VFXLib.burst(data.Position, { Count = 6, Color = RED, Speed = 10, Lifetime = 0.3 })
		if nearLocal(data.Position, 30) then
			CameraFX.shake(0.15, 0.1)
		end
	end
end

local lastCut
local function beamCutscene(character, time, dir)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.RedStoneBeam == false or (lastCut and os.clock() - lastCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastCut = os.clock()
	local head = character:FindFirstChild("Head")
	local function h()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.35, time * 0.3, time * 0.35 }
	local stone = VFXLib.part({ Size = Vector3.new(0.6, 0.8, 0.6), Color = RED, Material = Enum.Material.Neon, Transparency = 0 })
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "RedStoneBeamCut"
	look.Parent = Lighting
	VFXLib.animate(time, function(a)
		local hp = h()
		stone.CFrame = CFrame.new(hp + Vector3.new(0, 1.6 + a * 0.6, 0) + fwd * 0.6) * CFrame.Angles(0, a * 6, 0.3)
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 190, 160), a)
	end, function()
		stone:Destroy()
	end)
	local ok = Cutscenes.play({
		{ From = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 3 - Vector3.new(0, 1, 0), h() + Vector3.new(0, 1.8, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(h() + fwd * 2.2 - Vector3.new(0, 0.8, 0), h() + Vector3.new(0, 2.2, 0)) or nil
		end, Time = T[1], FOV = { 46, 38 }, Title = "THE STONE OF AJA...", Color = RED },
		{ From = CFrame.lookAt(root.Position + Vector3.new(0, 2, 0) - fwd * 4, root.Position + Vector3.new(0, 60, 0)), To = CFrame.lookAt(root.Position + Vector3.new(0, 2, 0) - fwd * 5, root.Position + Vector3.new(0, 80, 0) + fwd * 10), Time = T[2], FOV = { 60, 70 }, Title = "...FOCUSES THE SUN", Color = SUN },
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position - fwd * 6 + right * 3 + Vector3.new(0, 3, 0), root.Position + fwd * 30) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - fwd * 9 + right * 5 + Vector3.new(0, 4, 0), root.Position + fwd * 40) or nil
		end, Time = T[3], FOV = { 60, 66 }, Title = "RED STONE BEAM", Color = GOLD },
	}, { Priority = 2, Skippable = true, OnEnd = function()
		look:Destroy()
	end })
	if not ok then
		look:Destroy()
	end
	return ok
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIOZaWarudo")
		if not (Common.isLocal(character) and beamCutscene(character, data.Windup or 2.8, data.Direction)) then
			label(character:FindFirstChild("Head"), "RED STONE BEAM", RED, 2.2, 380)
		end
		flare(root.Position + Vector3.new(0, 3.5, 0), 0.6, data.Windup or 2.8)
	elseif data.Phase == "Beam" and data.From and data.Direction then
		local len, w = data.Length or 95, data.Width or 6
		local mid = data.From + data.Direction * (len / 2)
		local core = VFXLib.part({ Size = Vector3.new(w * 0.5, w * 0.5, len), CFrame = CFrame.lookAt(mid, mid + data.Direction), Color = SUN, Material = Enum.Material.Neon, Transparency = 0 })
		local shell = VFXLib.part({ Size = Vector3.new(w, w, len), CFrame = core.CFrame, Color = RED, Material = Enum.Material.Neon, Transparency = 0.4 })
		VFXLib.animate(0.8, function(a)
			local s = 1 - a * 0.7
			core.Size = Vector3.new(w * 0.5 * s, w * 0.5 * s, len)
			shell.Size = Vector3.new(w * s, w * s, len)
			core.Transparency = a
			shell.Transparency = 0.4 + 0.6 * a
		end, function()
			core:Destroy()
			shell:Destroy()
		end)
		flare(data.From, 1.2, 0.6)
		for k = 1, 6 do
			local p = data.From + data.Direction * (len * k / 6)
			VFXLib.burst(p, { Count = 4, Color = GOLD, Speed = 12, Lifetime = 0.4 })
		end
		if nearLocal(mid, len) then
			CameraFX.shake(0.7, 0.5)
		end
		VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, root or data.From, 0.9, 0.6)
	end
end

-- Passive: a red shimmer and drifting feathers.
local nextShimmer = 0
local function stepPassive()
	if os.clock() < nextShimmer then
		return
	end
	nextShimmer = os.clock() + 0.35
	for _, f in ipairs(Fighters.list()) do
		local character = f.Character
		local r = character and character:FindFirstChild("HumanoidRootPart")
		if r and character:GetAttribute("TuskAct") == ACT then
			local p = r.Position + Vector3.new((math.random() - 0.5) * 3, math.random() * 3, (math.random() - 0.5) * 3)
			local feather = VFXLib.part({ Size = Vector3.new(0.08, 0.25, 0.6), CFrame = CFrame.new(p) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), Color = FEATHER, Material = Enum.Material.SmoothPlastic, Transparency = 0.1 })
			VFXLib.animate(1.4, function(a)
				feather.CFrame = CFrame.new(p + Vector3.new(math.sin(a * 6) * 0.5, -a * 2.5, 0)) * CFrame.Angles(a * 4, a * 2, 0)
				feather.Transparency = 0.1 + 0.9 * a
			end, function()
				feather:Destroy()
			end)
		end
	end
end

function UKVFX.handle(name, data)
	local character = data.Character
	if name == "M1" then
		local root = Common.rootOf(character)
		if root then
			local index = data.Index or 1
			TuskAnimation.play(character, "DIO_M1_" .. math.clamp(index, 1, 4))
			local side = index % 2 == 1 and 1 or -1
			armBlade(character, side, 0.3, RED)
			slashArc(root.CFrame * CFrame.new(0, 0.6, -3.2) * CFrame.Angles(0, 0, side * 0.5), index == 4 and 1.6 or 1.15, GOLD)
			VFXLib.sound(sounds.Swing, root, 0.55, 1.1 + index * 0.05)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, Common.palette(ACT))
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function UKVFX.step()
	stepPassive()
end

return UKVFX
```
