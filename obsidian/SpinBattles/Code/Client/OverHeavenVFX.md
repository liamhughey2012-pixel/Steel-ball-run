---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# OverHeavenVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `OverHeavenVFX` (capitals matter) |

**What it does:** THE WORLD OVER HEAVEN (DIO, Act 39; server: TuskActs/OverHeaven). the Stand: OverHeavenStand (lavender, ribbed yellow straps, white ribcage and mask, a gold hip disc, yellow boots) M1 / finisher, and the time stop's dome, grey and "TOKI WA UGOKIDASU": DIO's own (DioVFX), with holy sparks added OVERWRITE PUNCH: afterimages from where he was; reality cracking into white-gold shards round who he hits ("OVERWRITTEN") HEAVENLY LIGHTNING: glowing marks, then bolts from the sky REALITY OVERWRITE: pages of light peel off where he was; he's somewhere else OVER HEAVEN (ultimate): a cutscene for him (TuskConfig.Cutscenes. OverHeavenUlt), then the time stop; before it ends every frozen enemy is struck by a pillar of light THE WAY TO HEAVEN: DIO'S DIARY (tagged "DioDiary", in the mansion) glows and has a prompt only for DIO; a hint when it appears; the ascension cutscene for him (Cutscenes.OverHeaven: the diary opens, its pages fly), a pillar of light for everyone else

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OverHeavenVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.OverHeavenVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.OverHeavenVFX)

	THE WORLD OVER HEAVEN (DIO, Act 39; server: TuskActs/OverHeaven).
	  * the Stand: OverHeavenStand (lavender, ribbed yellow straps, white
	    ribcage and mask, a gold hip disc, yellow boots)
	  * M1 / finisher, and the time stop's dome, grey and "TOKI WA
	    UGOKIDASU": DIO's own (DioVFX), with holy sparks added
	  * OVERWRITE PUNCH: afterimages from where he was; reality cracking
	    into white-gold shards round who he hits ("OVERWRITTEN")
	  * HEAVENLY LIGHTNING: glowing marks, then bolts from the sky
	  * REALITY OVERWRITE: pages of light peel off where he was; he's
	    somewhere else
	  * OVER HEAVEN (ultimate): a cutscene for him (TuskConfig.Cutscenes.
	    OverHeavenUlt), then the time stop; before it ends every frozen
	    enemy is struck by a pillar of light
	  * THE WAY TO HEAVEN: DIO'S DIARY (tagged "DioDiary", in the mansion)
	    glows and has a prompt only for DIO; a hint when it appears; the
	    ascension cutscene for him (Cutscenes.OverHeaven: the diary opens,
	    its pages fly), a pillar of light for everyone else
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
local Fighters = require(script.Parent.Parent.Fighters)
local TuskStand = require(script.Parent.Parent.TuskStand)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local OverHeavenStand = require(script.Parent.OverHeavenStand)
local DioVFX = require(script.Parent.DioVFX)

local OverHeavenVFX = {}
local ACT = 39
local DIO = 21
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, OverHeavenStand.build, { Aura = OverHeavenStand.Aura, AuraLight = OverHeavenStand.AuraLight, Offset = OverHeavenStand.Offset })

local WHITE = Color3.fromRGB(255, 252, 240)
local PEARL = Color3.fromRGB(244, 240, 230)
local GOLD = Color3.fromRGB(255, 206, 80)
local HOLY = Color3.fromRGB(255, 240, 180)
local HEAL = Color3.fromRGB(120, 240, 150)

local stanced = {}

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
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

local function word(at, text, color, big)
	local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at), Transparency = 1 })
	label(anchor, text, color or GOLD, big and 1.3 or 0.7, big and 320 or 160, Vector3.new(0, 1, 0))
	task.delay(1.4, function()
		anchor:Destroy()
	end)
end

-- Holy sparks round a point.
local function sparks(at, count, speed)
	VFXLib.burst(at, { Count = count or 10, Color = HOLY, Speed = speed or 14, Lifetime = 0.4 })
end

-- Reality cracking: flat white-gold shards flying out and spinning away.
local function shatter(at, count, size)
	size = size or 1
	for k = 1, count or 10 do
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5)
		dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 1, 0)
		local shard = VFXLib.part({ Size = Vector3.new(0.9, 0.9, 0.06) * size * (0.5 + math.random()), Color = k % 3 == 0 and GOLD or WHITE, Material = Enum.Material.Neon, Transparency = 0.1 })
		local spin = Vector3.new(math.random() * 8, math.random() * 8, math.random() * 8)
		VFXLib.animate(0.5 + math.random() * 0.3, function(a)
			local p = at + dir * (VFXLib.easeOut(a) * 7 * size)
			shard.CFrame = CFrame.new(p) * CFrame.Angles(spin.X * a, spin.Y * a, spin.Z * a)
			shard.Transparency = 0.1 + 0.9 * a
		end, function()
			shard:Destroy()
		end)
	end
end

-- A ghost of him left behind (where he WAS, before reality was rewritten).
local function afterimage(at, look, time)
	local body = VFXLib.part({ Size = Vector3.new(2, 2.2, 1), CFrame = CFrame.lookAt(at, at + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	local head = VFXLib.part({ Size = Vector3.new(1.1, 1.1, 1.1), CFrame = CFrame.lookAt(at + Vector3.new(0, 1.7, 0), at + Vector3.new(0, 1.7, 0) + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	local legs = VFXLib.part({ Size = Vector3.new(2, 2, 1), CFrame = CFrame.lookAt(at - Vector3.new(0, 2, 0), at - Vector3.new(0, 2, 0) + look), Color = WHITE, Material = Enum.Material.ForceField, Transparency = 0.3 })
	VFXLib.animate(time or 0.6, function(a)
		body.Transparency = 0.3 + 0.7 * a
		head.Transparency = 0.3 + 0.7 * a
		legs.Transparency = 0.3 + 0.7 * a
	end, function()
		body:Destroy()
		head:Destroy()
		legs:Destroy()
	end)
end

-- A bolt of holy lightning from the sky down onto `at`.
local function bolt(at, width, big)
	local top = at + Vector3.new((math.random() - 0.5) * 6, 60, (math.random() - 0.5) * 6)
	local pts = { top }
	local n = 7
	for k = 1, n - 1 do
		local f = k / n
		table.insert(pts, top:Lerp(at, f) + Vector3.new((math.random() - 0.5) * 4, 0, (math.random() - 0.5) * 4))
	end
	table.insert(pts, at)
	local segs = {}
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		local seg = VFXLib.part({ Size = Vector3.new(width, width, (b - a).Magnitude + width), CFrame = CFrame.lookAt((a + b) / 2, b), Color = k % 2 == 0 and WHITE or HOLY, Material = Enum.Material.Neon, Transparency = 0 })
		table.insert(segs, seg)
	end
	local flash = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.1 })
	flash.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color = HOLY
	light.Range = big and 30 or 18
	light.Brightness = 6
	light.Parent = flash
	VFXLib.animate(big and 0.45 or 0.3, function(a)
		for _, s in ipairs(segs) do
			s.Transparency = a
		end
		local d = (big and 12 or 7) * VFXLib.easeOut(a)
		flash.Size = Vector3.new(d, d, d)
		flash.Transparency = 0.1 + 0.9 * a
		light.Brightness = 6 * (1 - a)
	end, function()
		for _, s in ipairs(segs) do
			s:Destroy()
		end
		flash:Destroy()
	end)
	TuskVFX.CreateGroundCracks(at, { Radius = big and 9 or 6, Color = GOLD })
	sparks(at, big and 16 or 8, 18)
end

-- A pillar of light from the heavens.
local function pillar(at, radius, time, height)
	height = height or 200
	local beam = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, radius * 2, radius * 2), CFrame = CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = HOLY, Material = Enum.Material.Neon, Transparency = 1 })
	beam.Shape = Enum.PartType.Cylinder
	local core = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, radius, radius), CFrame = beam.CFrame, Color = WHITE, Material = Enum.Material.Neon, Transparency = 1 })
	core.Shape = Enum.PartType.Cylinder
	VFXLib.animate(time, function(a)
		local show = math.min(1, a * 6) * (a > 0.8 and (1 - a) / 0.2 or 1)
		beam.Transparency = 1 - 0.55 * show
		core.Transparency = 1 - 0.85 * show
	end, function()
		beam:Destroy()
		core:Destroy()
	end)
	return beam
end

local function setModelTransparency(model, t)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = t
		end
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local move, phase = data.Move, data.Phase
	if move == "OverwritePunch" then
		if phase == "Blink" then
			if data.From and data.To and (data.To - data.From).Magnitude > 2 then
				local dir = data.To - data.From
				for k = 0, 2 do
					afterimage(data.From + dir * (k / 3), dir.Unit, 0.35 + k * 0.12)
				end
				shatter(data.From, 6, 0.7)
			end
			TuskAnimation.play(character, "DIO_M1_4")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.8, 1, -3.6), Duration = (data.Windup or 0.28) + 0.2 })
			VFXLib.sound(sounds.Swing, root, 0.6, 0.8)
		elseif phase == "Hit" and data.Position then
			shatter(data.Position, 16, 1.1)
			TuskVFX.CreateImpactStar(data.Position, { Size = 4, Rays = 8, Color = WHITE, Color2 = GOLD, Duration = 0.18 })
			local head = data.Target and data.Target:FindFirstChild("Head")
			if head then
				label(head, "OVERWRITTEN", GOLD, 1.6, 300)
			end
			word(data.Position + Vector3.new(0, 2, 0), "MUDA!", GOLD, true)
			if nearLocal(data.Position, 40) then
				CameraFX.shake(0.5, 0.25)
			end
			VFXLib.sound(sounds.HeavyHit or sounds.Swing, data.Position, 0.8, 0.8)
		elseif phase == "Whiff" and data.Position then
			sparks(data.Position, 6, 10)
		end
	elseif move == "HeavenlyLightning" then
		if phase == "Mark" then
			TuskAnimation.play(character, "DIOZaWarudo")
			TuskStand.action(character, "Loom", { Target = CFrame.new(1.2, 3.2, 1.5), Duration = (data.Windup or 0.35) + #(data.Spots or {}) * (data.Gap or 0.16) + 0.3 })
			for k, at in ipairs(data.Spots or {}) do
				local r = (data.Radius or 6) * (k == #data.Spots and 1.3 or 1)
				local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, r * 2, r * 2), CFrame = CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.7 })
				ring.Shape = Enum.PartType.Cylinder
				local life = (data.Windup or 0.35) + (k - 1) * (data.Gap or 0.16)
				VFXLib.animate(life, function(a)
					ring.Transparency = 0.7 - 0.4 * a
				end, function()
					ring:Destroy()
				end)
			end
		elseif phase == "Strike" and data.Position then
			bolt(data.Position, data.Last and 1.4 or 0.8, data.Last)
			if nearLocal(data.Position, 50) then
				CameraFX.shake(data.Last and 0.5 or 0.25, 0.2)
			end
			VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, data.Position, data.Last and 0.7 or 0.45, 1.3)
		end
	elseif move == "RealityOverwrite" and phase == "Rewrite" then
		local from, to = data.From or root.Position, data.To or root.Position
		afterimage(from, root.CFrame.LookVector, 0.8)
		-- Pages of light peel away from where he was.
		for k = 1, 12 do
			local page = VFXLib.part({ Size = Vector3.new(1.2, 1.6, 0.05), Color = k % 4 == 0 and GOLD or WHITE, Material = Enum.Material.Neon, Transparency = 0.2 })
			local a0 = k / 12 * math.pi * 2
			VFXLib.animate(0.7, function(a)
				local ang = a0 + a * 3
				local p = from + Vector3.new(math.cos(ang) * (1.5 + a * 3), a * 5, math.sin(ang) * (1.5 + a * 3))
				page.CFrame = CFrame.lookAt(p, from) * CFrame.Angles(0, 0, a * 2)
				page.Transparency = 0.2 + 0.8 * a
			end, function()
				page:Destroy()
			end)
		end
		if (to - from).Magnitude > 2 then
			shatter(to, 10, 0.8)
		end
		sparks(to + Vector3.new(0, 1, 0), 12, 8)
		if data.Heal and data.Heal > 0 then
			local head = character:FindFirstChild("Head")
			label(head, "+" .. math.floor(data.Heal) .. "  REWRITTEN", HEAL, 1.2, 220)
		end
		VFXLib.sound(sounds.AwakeningBuild or sounds.Swing, root, 0.5, 1.4)
	end
end

---------------------------------------------------------------------------
-- OVER HEAVEN: the ultimate's cutscene (for him)
---------------------------------------------------------------------------
local lastUltCut

local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.OverHeavenUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local stand = TuskStand.get and TuskStand.get(character)
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local function standHead()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(1.4, 3.2, 2.2)).Position
	end
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.25, time * 0.25, time * 0.5 }
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "OverHeavenUltCut"
	look.Parent = Lighting
	local ok = Cutscenes.play({
		-- 1. He looks up; light pours down on him.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3.2 + right * 0.8 - Vector3.new(0, 1, 0), h + Vector3.new(0, 0.4, 0)) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.4 + right * 0.6 - Vector3.new(0, 0.8, 0), h + Vector3.new(0, 0.3, 0)) or nil
		end, Time = T[1], FOV = { 44, 36 }, Title = "THIS IS...", Color = GOLD },
		-- 2. The World Over Heaven's face, its eyes burning gold.
		{ From = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 3 - right * 0.6, s) or nil
		end, To = function()
			local s = standHead()
			return root.Parent and CFrame.lookAt(s + fwd * 2 - right * 0.3, s) or nil
		end, Time = T[2], FOV = { 40, 30 } },
		-- 3. Pulling far back as the whole world turns white, then stops.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 8 + Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 3, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 22 + right * 6 + Vector3.new(0, 10, 0), root.Position + Vector3.new(0, 4, 0)) or nil
		end, Time = T[3], FOV = { 55, 68 }, Title = "THE WORLD OVER HEAVEN!", Subtitle = "REALITY IS MINE TO OVERWRITE", Color = WHITE },
	}, { Priority = 2, Skippable = true, OnEnd = function()
		look:Destroy()
	end })
	if not ok then
		look:Destroy()
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.8, 2.2), Duration = time + 0.4 })
	pillar(root.Position - Vector3.new(0, 3, 0), 3, T[1] + T[2] + 0.4)
	task.delay(T[1], function()
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		if h then
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Range = 12
			light.Brightness = 6
			light.Parent = h
			task.delay(T[2] + 0.3, function()
				light:Destroy()
			end)
		end
		CameraFX.shake(0.3, T[2])
	end)
	task.delay(T[1] + T[2], function()
		-- A white-out, and a halo of light racing outward.
		VFXLib.animate(T[3], function(a)
			local w = a < 0.3 and a / 0.3 or 1 - (a - 0.3) / 0.7 * 0.6
			look.Brightness = 0.5 * w
			look.Saturation = -0.8 * a
			look.Contrast = 0.2 * a
		end)
		local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 2, 2), CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, math.pi / 2), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.2 })
		ring.Shape = Enum.PartType.Cylinder
		VFXLib.animate(T[3], function(a)
			local d = 140 * VFXLib.easeOut(a)
			ring.Size = Vector3.new(0.3, d, d)
			ring.Transparency = 0.2 + 0.8 * a
		end, function()
			ring:Destroy()
		end)
		shatter(root.Position + Vector3.new(0, 3, 0), 20, 1.4)
		CameraFX.fovPunch(-14, 0.5)
	end)
	return true
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIOZaWarudo")
		TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.6, 2.2), Duration = (data.Windup or 3.2) + 0.6 })
		if not (Common.isLocal(character) and ultCutscene(character, data.Windup or 3.2)) then
			label(character:FindFirstChild("Head"), "THE WORLD OVER HEAVEN!", WHITE, 2.2, 400)
			pillar(root.Position - Vector3.new(0, 3, 0), 3, data.Windup or 3.2)
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.7, 0.8)
	elseif data.Phase == "Stop" or data.Phase == "Resume" then
		-- DIO's own dome, grey and time moving again.
		DioVFX.handle("Ultimate", data)
		if data.Phase == "Stop" and data.Position then
			shatter(data.Position + Vector3.new(0, 3, 0), 14, 1.2)
		end
	elseif data.Phase == "Overwrite" then
		for _, target in ipairs(data.Targets or {}) do
			local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
			if tr then
				pillar(tr.Position - Vector3.new(0, 3, 0), 2.2, 0.9, 120)
				bolt(tr.Position - Vector3.new(0, 2.5, 0), 1.2, true)
				shatter(tr.Position, 12, 1)
				label(target:FindFirstChild("Head"), "OVERWRITE", GOLD, 1.6, 320)
			end
		end
		if data.Position and nearLocal(data.Position, 90) then
			CameraFX.shake(0.6, 0.4)
		end
		if character and character:FindFirstChild("Head") then
			label(character:FindFirstChild("Head"), "REALITY: OVERWRITTEN", WHITE, 1.8, 360)
		end
	end
end

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN (WorldFX "OverHeaven")
---------------------------------------------------------------------------
local function ascendCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.OverHeaven == false then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local centre = root.Position
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local T = { time * 0.18, time * 0.17, time * 0.22, time * 0.2, time * 0.23 }
	local props = {}
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "OverHeavenAscend"
	look.Parent = Lighting
	local function cleanup()
		for _, p in ipairs(props) do
			if p.Parent then
				p:Destroy()
			end
		end
		look:Destroy()
	end
	-- DIO'S DIARY: open in the air before him, its pages tearing loose and circling him.
	local bookAt = centre + fwd * 3 + Vector3.new(0, 2.2, 0)
	local leftCover = VFXLib.part({ Size = Vector3.new(1.3, 0.12, 1.7), Color = Color3.fromRGB(110, 20, 28), Material = Enum.Material.Fabric, Transparency = 0 })
	local rightCover = VFXLib.part({ Size = Vector3.new(1.3, 0.12, 1.7), Color = Color3.fromRGB(110, 20, 28), Material = Enum.Material.Fabric, Transparency = 0 })
	local leftPages = VFXLib.part({ Size = Vector3.new(1.2, 0.1, 1.6), Color = Color3.fromRGB(240, 228, 196), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local rightPages = VFXLib.part({ Size = Vector3.new(1.2, 0.1, 1.6), Color = Color3.fromRGB(240, 228, 196), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
	local bookGlow = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), Color = GOLD, Material = Enum.Material.ForceField, Transparency = 0.4 })
	bookGlow.Shape = Enum.PartType.Ball
	for _, p in ipairs({ leftCover, rightCover, leftPages, rightPages, bookGlow }) do
		table.insert(props, p)
	end
	VFXLib.animate(T[1] + T[2] + T[3] * 0.6, function(a)
		local open = math.min(1, a * 3) * 0.9
		local base = CFrame.lookAt(bookAt + Vector3.new(0, math.sin(a * 8) * 0.15 + a * 1.5, 0), centre + Vector3.new(0, 1.6, 0)) * CFrame.Angles(math.rad(-60), 0, 0)
		leftCover.CFrame = base * CFrame.Angles(0, 0, open) * CFrame.new(-0.65, 0, 0)
		rightCover.CFrame = base * CFrame.Angles(0, 0, -open) * CFrame.new(0.65, 0, 0)
		leftPages.CFrame = leftCover.CFrame * CFrame.new(0.03, 0.1, 0)
		rightPages.CFrame = rightCover.CFrame * CFrame.new(-0.03, 0.1, 0)
		bookGlow.CFrame = base
		if a > 0.85 then
			local f = (a - 0.85) / 0.15
			for _, p in ipairs({ leftCover, rightCover, leftPages, rightPages }) do
				p.Transparency = f
			end
			bookGlow.Transparency = 0.4 + 0.6 * f
		end
	end)
	for k = 1, 14 do
		local page = VFXLib.part({ Size = Vector3.new(0.9, 0.04, 1.2), Color = Color3.fromRGB(244, 234, 206), Material = Enum.Material.SmoothPlastic, Transparency = 0 })
		table.insert(props, page)
		local a0 = k / 14 * math.pi * 2
		local delay0 = k * 0.08
		VFXLib.animate(T[1] + T[2] + T[3] * 0.6, function(a)
			local u = math.clamp(a * 1.4 - delay0 * 0.3, 0, 1)
			local ang = a0 + u * 7
			local r = 1 + u * 4
			local p = bookAt:Lerp(centre + Vector3.new(math.cos(ang) * r, 1 + u * 6, math.sin(ang) * r), u)
			page.CFrame = CFrame.new(p) * CFrame.Angles(u * 6 + k, ang, u * 3)
			if a > 0.85 then
				page.Transparency = (a - 0.85) / 0.15
			end
		end)
	end
	-- The new Stand, built beside him (it fades in as the old gold fades out).
	local okBuild, model = pcall(OverHeavenStand.build, 1.15)
	if okBuild and model then
		model.Parent = VFXLib.Folder
		model:PivotTo(root.CFrame * CFrame.new(2.4, 2.2, 2.6))
		setModelTransparency(model, 1)
		table.insert(props, model)
	else
		model = nil
	end
	local standAt = (root.CFrame * CFrame.new(2.4, 3.2, 2.6)).Position
	local ok = Cutscenes.play({
		-- 1. Low and wide: the diary opens; its pages wheel round him.
		{ From = CFrame.lookAt(centre + fwd * 14 - right * 6 + Vector3.new(0, -1, 0), centre + Vector3.new(0, 2.5, 0)), To = CFrame.lookAt(centre + fwd * 10 - right * 3 + Vector3.new(0, 0, 0), centre + Vector3.new(0, 3, 0)), Time = T[1], FOV = { 60, 52 }, Title = "DIO'S DIARY", Subtitle = "THE WAY TO HEAVEN IS WRITTEN HERE", Color = GOLD },
		-- 2. His face, lit from above.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3 + Vector3.new(0, -0.8, 0), h + Vector3.new(0, 0.6, 0)) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 + Vector3.new(0, -0.6, 0), h + Vector3.new(0, 0.5, 0)) or nil
		end, Time = T[2], FOV = { 42, 34 }, Title = "...HEAVEN", Subtitle = "I HAVE FOUND THE WAY", Color = HOLY },
		-- 3. The World, turning white.
		{ From = CFrame.lookAt(standAt + fwd * 6 + right * 2, standAt), To = CFrame.lookAt(standAt + fwd * 4.5 + right * 1, standAt), Time = T[3], FOV = { 48, 40 }, Title = "THE WORLD...", Color = PEARL },
		-- 4. Its eyes light: a burst of light.
		{ From = CFrame.lookAt(standAt + fwd * 4.5 - right * 1, standAt + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(standAt + fwd * 8 - right * 3 + Vector3.new(0, 1, 0), standAt + Vector3.new(0, 1, 0)), Time = T[4], FOV = { 46, 58 }, Title = "OVER HEAVEN", Color = GOLD },
		-- 5. A crane up the pillar of light into the sky.
		{ From = CFrame.lookAt(centre + fwd * 16 + right * 8 + Vector3.new(0, 3, 0), centre + Vector3.new(0, 4, 0)), To = CFrame.lookAt(centre + fwd * 26 + right * 12 + Vector3.new(0, 26, 0), centre + Vector3.new(0, 16, 0)), Time = T[5], FOV = { 60, 70 }, Title = "THE WORLD OVER HEAVEN", Subtitle = "REALITY ITSELF IS MINE TO OVERWRITE", Color = WHITE },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	TuskAnimation.play(character, "DIOZaWarudo")
	-- 1-2: warm gold light; a beam comes down on him.
	VFXLib.animate(T[1] + T[2], function(a)
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 236, 190), a)
		look.Brightness = 0.1 * a
	end)
	task.delay(T[1] * 0.6, function()
		table.insert(props, pillar(centre - Vector3.new(0, 3, 0), 4, time - T[1] * 0.6 + 0.3))
		CameraFX.shake(0.2, T[2])
	end)
	-- 3: the new Stand fades in beside him; the old one goes.
	task.delay(T[1] + T[2], function()
		local stand = TuskStand.get and TuskStand.get(character)
		if stand and stand.Model then
			for _, d in ipairs(stand.Model:GetDescendants()) do
				if d:IsA("BasePart") then
					local base = d.Transparency
					VFXLib.animate(T[3] * 0.8, function(a)
						if d.Parent then
							d.Transparency = base + (1 - base) * a
						end
					end)
				end
			end
		end
		if model then
			VFXLib.animate(T[3], function(a)
				if model.Parent then
					setModelTransparency(model, 1 - a)
					model:PivotTo(root.CFrame * CFrame.new(2.4, 2.2 + a * 0.6, 2.6))
				end
			end)
		end
		shatter(standAt, 12, 0.8)
	end)
	-- 4: the burst.
	task.delay(T[1] + T[2] + T[3], function()
		local flash = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(standAt), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0 })
		flash.Shape = Enum.PartType.Ball
		VFXLib.animate(0.6, function(a)
			local d = 2 + 30 * VFXLib.easeOut(a)
			flash.Size = Vector3.new(d, d, d)
			flash.Transparency = a
		end, function()
			flash:Destroy()
		end)
		VFXLib.animate(0.4, function(a)
			look.Brightness = 0.1 + 0.5 * (1 - a)
		end)
		shatter(standAt, 24, 1.5)
		CameraFX.shake(0.6, 0.5)
		CameraFX.fovPunch(-10, 0.5)
		if model then
			VFXLib.animate(T[4] + T[5], function(a)
				if model.Parent then
					model:PivotTo(root.CFrame * CFrame.new(2.4, 2.8 + a * 3, 2.6) * CFrame.Angles(0, a * 0.6, 0))
				end
			end)
		end
	end)
	return true
end

local function onWorld(kind, data)
	if kind ~= "OverHeaven" or typeof(data) ~= "table" then
		return
	end
	local character = data.Character
	local mine = localPlayer and data.Player == localPlayer.UserId
	if data.Phase == "Diary" then
		-- DIO hears about it.
		local c = localPlayer and localPlayer.Character
		if c and c:GetAttribute("TuskAct") == DIO then
			label(c:FindFirstChild("Head"), "DIO'S DIARY IS HIDDEN IN THE MANSION", GOLD, 3.5, 440)
		end
	elseif data.Phase == "DiaryTaken" then
		local c = localPlayer and localPlayer.Character
		if not mine and c then
			label(c:FindFirstChild("Head"), string.upper(data.Name or "DIO") .. " HAS READ DIO'S DIARY", HOLY, 3, 400)
		end
	elseif data.Phase == "Ascend" then
		local time = data.Time or 8
		if not (mine and typeof(character) == "Instance" and ascendCutscene(character, time)) and data.Position then
			-- For everyone else: a pillar of light where he stands.
			pillar(data.Position - Vector3.new(0, 3, 0), 5, time)
			if nearLocal(data.Position, 120) and typeof(character) == "Instance" then
				label(character:FindFirstChild("Head"), "DIO IS ASCENDING TO HEAVEN", HOLY, 3, 380)
			end
		end
	elseif data.Phase == "Awakened" and typeof(character) == "Instance" then
		label(character:FindFirstChild("Head"), "THE WORLD OVER HEAVEN", WHITE, 2.6, 420)
		local r = character:FindFirstChild("HumanoidRootPart")
		if r then
			shatter(r.Position + Vector3.new(0, 2, 0), 18, 1.2)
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
				TuskAnimation.hold(character, "DIOStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "DIOStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function OverHeavenVFX.handle(name, data)
	if name == "M1" then
		DioVFX.handle("M1", data)
		local root = Common.rootOf(data.Character)
		if root and (data.Index or 1) == 4 then
			sparks((root.CFrame * CFrame.new(0, 1, -3.5)).Position, 12, 16)
		end
	elseif name == "M1Finisher" then
		DioVFX.handle("M1Finisher", data)
		if data.Position then
			shatter(data.Position, 8, 0.8)
		end
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
-- DIO'S DIARY: only DIO sees it glow, and only DIO gets its prompt.
local CollectionService = game:GetService("CollectionService")
local diaryLit = {}
local toldDiary = false
local function stepDiary()
	local c = localPlayer and localPlayer.Character
	local isDio = c ~= nil and c:GetAttribute("TuskAct") == DIO
	local any = false
	for _, model in ipairs(CollectionService:GetTagged("DioDiary")) do
		any = true
		local prompt = model:FindFirstChild("ReadDiary", true)
		if prompt then
			prompt.Enabled = isDio
		end
		local fx = diaryLit[model]
		if isDio and not fx and model.PrimaryPart then
			local h = Instance.new("Highlight")
			h.FillColor = GOLD
			h.FillTransparency = 0.5
			h.OutlineColor = HOLY
			h.Adornee = model
			h.Parent = VFXLib.Folder
			local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = model.PrimaryPart.CFrame, Transparency = 1 })
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Range = 14
			light.Brightness = 2
			light.Parent = anchor
			diaryLit[model] = { h, anchor }
		elseif not isDio and fx then
			fx[1]:Destroy()
			fx[2]:Destroy()
			diaryLit[model] = nil
		end
	end
	for model, fx in pairs(diaryLit) do
		if not model.Parent then
			fx[1]:Destroy()
			fx[2]:Destroy()
			diaryLit[model] = nil
		end
	end
	-- The first time he's DIO while it's out there: a hint.
	if isDio and any and not toldDiary then
		toldDiary = true
		label(c:FindFirstChild("Head"), "DIO'S DIARY IS HIDDEN IN THE MANSION", GOLD, 3.5, 440)
	elseif not isDio then
		toldDiary = false
	end
end

function OverHeavenVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepDiary()
	end
end

Net.get("WorldFX").OnClientEvent:Connect(onWorld)

return OverHeavenVFX
```
