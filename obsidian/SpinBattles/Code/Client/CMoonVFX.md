---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# CMoonVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `CMoonVFX` (capitals matter) |

**What it does:** Client side of C-MOON and the GREEN BABY. Blocky. THE GREEN BABY (GreenBabyService on the server): if you're playing Pucci (Whitesnake), every Green Baby on the map is highlighted GREEN through walls and its "hold E" prompt shows; for everyone else it has no highlight and no prompt when one turns up, Pucci players are told: "A GREEN BABY HAS APPEARED" taking it plays THE CUTSCENE (for you; TuskConfig.Cutscenes.CMoon): 1. low by the baby as it crawls toward you 2. you lift it up; it stares 3. it melts into green light and sinks into your chest; Whitesnake glows green and twists 4. wide and low: C-MOON rises behind you, gravity pulling the dust up round you. "C-MOON" C-MOON (Act 37): C-Moon floats behind him with a green aura; he keeps Pucci's poise R: REMOTE CONTROL (bound only while you're C-Moon; R is otherwise left alone for other characters). Your camera follows C-Moon and your movement keys steer it, at any distance; a green thread links you; "R: BRING IT BACK" C-MOON COMBO: green-and-white fists from wherever C-Moon is GRAVITY FLIP: a green column with arrows showing which way gravity now points; people caught are tinted, "GRAVITY ↑" (and so on); if it's you, your screen tilts and goes green. When it snaps back, "CRASH!" SURFACE INVERSION: C-Moon's palm; they flash inside-out (red-pink), bleed, and stagger CENTER OF GRAVITY: a green shockwave throwing everyone back NEW MOON (ultimate): a short close-up for him (C-Moon's face, TuskConfig.Cutscenes.CMoonUlt); the sky goes dark green, everyone near falls into the sky, then is slammed down

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CMoonVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.CMoonVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.CMoonVFX)

	Client side of C-MOON and the GREEN BABY. Blocky.
	THE GREEN BABY (GreenBabyService on the server):
	  * if you're playing Pucci (Whitesnake), every Green Baby on the map
	    is highlighted GREEN through walls and its "hold E" prompt shows;
	    for everyone else it has no highlight and no prompt
	  * when one turns up, Pucci players are told: "A GREEN BABY HAS APPEARED"
	  * taking it plays THE CUTSCENE (for you; TuskConfig.Cutscenes.CMoon):
	      1. low by the baby as it crawls toward you
	      2. you lift it up; it stares
	      3. it melts into green light and sinks into your chest;
	         Whitesnake glows green and twists
	      4. wide and low: C-MOON rises behind you, gravity pulling the dust
	         up round you. "C-MOON"
	C-MOON (Act 37):
	  * C-Moon floats behind him with a green aura; he keeps Pucci's poise
	  * R: REMOTE CONTROL (bound only while you're C-Moon; R is otherwise
	    left alone for other characters). Your camera follows C-Moon and
	    your movement keys steer it, at any distance; a green thread links
	    you; "R: BRING IT BACK"
	  * C-MOON COMBO: green-and-white fists from wherever C-Moon is
	  * GRAVITY FLIP: a green column with arrows showing which way gravity
	    now points; people caught are tinted, "GRAVITY ↑" (and so on); if
	    it's you, your screen tilts and goes green. When it snaps back,
	    "CRASH!"
	  * SURFACE INVERSION: C-Moon's palm; they flash inside-out (red-pink),
	    bleed, and stagger
	  * CENTER OF GRAVITY: a green shockwave throwing everyone back
	  * NEW MOON (ultimate): a short close-up for him (C-Moon's face,
	    TuskConfig.Cutscenes.CMoonUlt); the sky goes dark green, everyone
	    near falls into the sky, then is slammed down
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")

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
local CMoonStand = require(script.Parent.CMoonStand)

local CMoonVFX = {}
local ACT, PUCCI = 37, 36
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, CMoonStand.build, { Aura = CMoonStand.Aura, AuraLight = CMoonStand.AuraLight, Offset = CMoonStand.Offset })

local GREEN = Color3.fromRGB(120, 210, 90)
local GREEN_LIGHT = Color3.fromRGB(200, 255, 170)
local PALE = Color3.fromRGB(226, 228, 238)
local INVERT = Color3.fromRGB(230, 90, 120)
local BABY = Color3.fromRGB(130, 170, 100)

local stanced = {}
local lastUltCut
local Request

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function isLocalTarget(target)
	return typeof(target) == "Instance" and Players:GetPlayerFromCharacter(target) == localPlayer
end

local function myAct()
	local c = localPlayer and localPlayer.Character
	return c and c:GetAttribute("TuskAct")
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

local function banner(text, sub, color, time)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "GreenBabyBanner"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 30
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, 0.16)
	t.Size = UDim2.fromScale(0.7, 0.07)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.2
	t.Parent = gui
	local s = t:Clone()
	s.Position = UDim2.fromScale(0.5, 0.23)
	s.Size = UDim2.fromScale(0.6, 0.035)
	s.Text = sub or ""
	s.TextColor3 = PALE
	s.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time or 4, function(a)
		local f = a > 0.8 and (a - 0.8) / 0.2 or 0
		t.TextTransparency = f
		t.TextStrokeTransparency = 0.2 + 0.8 * f
		s.TextTransparency = f
		s.TextStrokeTransparency = 0.2 + 0.8 * f
	end, function()
		gui:Destroy()
	end)
end

local function remotePos(character)
	local p = character and character:GetAttribute("StandRemotePos")
	return typeof(p) == "Vector3" and p or nil
end

local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.9) * size, Color = PALE, Transparency = 0.1 })
	local g = VFXLib.part({ Size = Vector3.new(0.86, 0.8, 0.5) * size, Color = GREEN, Transparency = 0.1 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		g.CFrame = cf * CFrame.new(0, 0, 0.6 * size)
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		g.Transparency = t
	end, function()
		f:Destroy()
		g:Destroy()
	end)
end

local function ring(at, radius, color, time, thick)
	local segs = {}
	for k = 1, 16 do
		segs[k] = VFXLib.part({ Size = Vector3.new(thick or 0.3, 0.3, 1), Color = color, Material = Enum.Material.Neon, Transparency = 0.2 })
	end
	VFXLib.animate(time, function(a)
		local r = radius * (0.2 + 0.8 * a)
		for k, p in ipairs(segs) do
			local a0, a1 = k / 16 * math.pi * 2, (k + 1) / 16 * math.pi * 2
			local p0 = at + Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = at + Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r)
			p.Size = Vector3.new(thick or 0.3, 0.3, (p1 - p0).Magnitude)
			p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			p.Transparency = 0.2 + 0.8 * a
		end
	end, function()
		for _, p in ipairs(segs) do
			p:Destroy()
		end
	end)
end

-- A small local green baby (for the cutscene: the real one is gone).
local function localBaby(cf)
	local model = Instance.new("Model")
	model.Name = "CutsceneGreenBaby"
	local function piece(name, size, offset, color, material, egg)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CFrame = cf * offset
		if egg then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		end
		p.Parent = model
		return p, offset
	end
	local parts = {}
	local function add(...)
		local p, off = piece(...)
		table.insert(parts, { Part = p, Offset = off })
	end
	add("Body", Vector3.new(1.1, 0.95, 1.5), CFrame.new(0, 0, 0.6), BABY, nil, true)
	add("Head", Vector3.new(1.35, 1.3, 1.35), CFrame.new(0, 0.55, -0.4), BABY, nil, true)
	for _, side in ipairs({ -1, 1 }) do
		add("Eye", Vector3.new(0.24, 0.24, 0.1), CFrame.new(side * 0.26, 0.55, -1.05), Color3.fromRGB(240, 90, 60), Enum.Material.Neon, true)
		add("Lash", Vector3.new(0.34, 0.06, 0.06), CFrame.new(side * 0.26, 0.72, -1.05) * CFrame.Angles(0, 0, side * -0.4), Color3.fromRGB(20, 20, 24))
		add("Ear", Vector3.new(0.12, 0.25, 0.55), CFrame.new(side * 0.7, 0.65, -0.35) * CFrame.Angles(0.5, side * 0.6, side * -0.6), BABY)
		add("Arm", Vector3.new(0.3, 0.8, 0.3), CFrame.new(side * 0.5, -0.3, 0.1), BABY)
	end
	add("Leaf", Vector3.new(0.18, 0.28, 0.06), CFrame.new(0, 0.95, -1.04) * CFrame.Angles(0, 0, math.pi / 4), Color3.fromRGB(64, 92, 50))
	model.Parent = VFXLib.Folder
	return {
		Model = model,
		Move = function(newCf, scale)
			for _, e in ipairs(parts) do
				e.Part.CFrame = newCf * CFrame.new(e.Offset.Position * (scale or 1)) * (e.Offset - e.Offset.Position)
				if not e.Size then
					e.Size = e.Part.Size
				end
				e.Part.Size = e.Size * (scale or 1)
			end
		end,
		Fade = function(t)
			for _, e in ipairs(parts) do
				e.Part.Transparency = t
			end
		end,
	}
end

---------------------------------------------------------------------------
-- THE GREEN BABY: highlight + prompt for Pucci only
---------------------------------------------------------------------------
local babyMarks = {} -- [model] = Highlight

local function stepBabies()
	local pucci = myAct() == PUCCI
	for _, model in ipairs(CollectionService:GetTagged("GreenBaby")) do
		if model.Parent then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					d.Enabled = pucci
				end
			end
			local hl = babyMarks[model]
			if pucci and not hl then
				hl = Instance.new("Highlight")
				hl.Name = "GreenBabyMark"
				hl.Adornee = model
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.FillColor = Color3.fromRGB(90, 230, 90)
				hl.OutlineColor = Color3.fromRGB(200, 255, 190)
				hl.FillTransparency = 0.45
				hl.OutlineTransparency = 0
				hl.Parent = VFXLib.Folder
				babyMarks[model] = hl
			elseif not pucci and hl then
				hl:Destroy()
				babyMarks[model] = nil
			end
		end
	end
	for model, hl in pairs(babyMarks) do
		if not model.Parent then
			hl:Destroy()
			babyMarks[model] = nil
		end
	end
end

---------------------------------------------------------------------------
-- THE CUTSCENE: Pucci takes in the green baby, Whitesnake becomes C-Moon
---------------------------------------------------------------------------
-- A huge green crescent moon in the sky (for everyone near the ultimate).
local function crescent(center, time)
	local at = center + Vector3.new(0, 160, 0) + Vector3.new(60, 0, -120)
	local camera = workspace.CurrentCamera
	local towards = camera and (camera.CFrame.Position - at).Unit or Vector3.new(0, 0, 1)
	local moon = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(60, 60, 60), CFrame = CFrame.new(at), Color = Color3.fromRGB(190, 255, 160), Material = Enum.Material.Neon, Transparency = 1 })
	moon.Shape = Enum.PartType.Ball
	local bite = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(56, 56, 56), CFrame = CFrame.new(at + towards * 18 + Vector3.new(14, 6, 0)), Color = Color3.fromRGB(20, 30, 40), Transparency = 1 })
	bite.Shape = Enum.PartType.Ball
	VFXLib.animate(time, function(a)
		local k = a < 0.2 and a / 0.2 or (a > 0.85 and (1 - a) / 0.15 or 1)
		moon.Transparency = 1 - 0.85 * k
		bite.Transparency = 1 - 1 * k
	end, function()
		moon:Destroy()
		bite:Destroy()
	end)
end

-- Billboarded DNA letters flying off like shed skin.
local function shedLetters(at, count, time)
	local letters = { "G", "A", "T", "C" }
	for k = 1, count do
		local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at + Vector3.new((math.random() - 0.5) * 3, math.random() * 5 - 1, (math.random() - 0.5) * 2)), Transparency = 1 })
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(46, 46)
		bb.AlwaysOnTop = false
		bb.Adornee = anchor
		local tl = Instance.new("TextLabel")
		tl.BackgroundTransparency = 1
		tl.Size = UDim2.fromScale(1, 1)
		tl.Font = Enum.Font.Arcade
		tl.TextScaled = true
		tl.Text = letters[(k % 4) + 1]
		tl.TextColor3 = k % 3 == 0 and GREEN_LIGHT or Color3.fromRGB(220, 214, 240)
		tl.TextStrokeTransparency = 0.3
		tl.Parent = bb
		bb.Parent = anchor
		local start = anchor.Position
		local vel = Vector3.new((math.random() - 0.5) * 14, 6 + math.random() * 8, (math.random() - 0.5) * 14)
		VFXLib.animate(time, function(a)
			anchor.CFrame = CFrame.new(start + vel * a + Vector3.new(0, -4 * a * a, 0))
			tl.TextTransparency = a
			tl.TextStrokeTransparency = 0.3 + 0.7 * a
		end, function()
			anchor:Destroy()
		end)
	end
end

-- Two strands of green beads winding round each other from `from` into `to`.
local function dnaHelix(from, to, time)
	local beads = {}
	for k = 1, 28 do
		local b = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.35, 0.35, 0.35), Color = k % 2 == 0 and GREEN or GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
		b.Shape = Enum.PartType.Ball
		beads[k] = b
	end
	local axis = (to - from)
	local len = axis.Magnitude
	local dir = len > 0.01 and axis / len or Vector3.new(0, 1, 0)
	local side = dir:Cross(Vector3.new(0, 1, 0))
	side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
	local up = side:Cross(dir)
	VFXLib.animate(time, function(a)
		for k, b in ipairs(beads) do
			local strand = k % 2
			local tpos = ((k / #beads) + a * 1.2) % 1
			local ang = tpos * math.pi * 6 + strand * math.pi + a * 10
			local radius = 0.6 * (1 - tpos * 0.6)
			local p = from + dir * (tpos * len) + (side * math.cos(ang) + up * math.sin(ang)) * radius
			b.CFrame = CFrame.new(p)
			b.Transparency = math.min(1, 0.1 + (a > 0.85 and (a - 0.85) / 0.15 or 0))
		end
	end, function()
		for _, b in ipairs(beads) do
			b:Destroy()
		end
	end)
end

local function babyCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.CMoon == false then
		return false
	end
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local total = data.Time or 10
	-- Six beats, as shares of the whole.
	local share = { 0.13, 0.13, 0.16, 0.17, 0.13, 0.28 }
	local T = {}
	for k, s in ipairs(share) do
		T[k] = total * s
	end
	local function at(k) -- when beat k starts
		local s = 0
		for i = 1, k - 1 do
			s = s + T[i]
		end
		return s
	end
	local rcf = root.CFrame
	local fwd = Vector3.new(rcf.LookVector.X, 0, rcf.LookVector.Z).Unit
	local right = Vector3.new(rcf.RightVector.X, 0, rcf.RightVector.Z).Unit
	local feet = root.Position - Vector3.new(0, 2.9, 0)
	local chest = root.Position + Vector3.new(0, 0.8, 0)
	local babyStart = feet + fwd * 7
	local holdAt = root.Position + fwd * 1.5 + Vector3.new(0, 0.6, 0)
	local stand = TuskStand.get(character)
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "CMoonCutscene"
	look.Parent = game:GetService("Lighting")
	local baby = localBaby(CFrame.lookAt(babyStart + Vector3.new(0, 0.6, 0), babyStart + Vector3.new(0, 0.6, 0) - fwd))
	local props = {}
	local function standVisible(on)
		if stand and stand.Model then
			for _, d in ipairs(stand.Model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = on and 0 or 1
				end
			end
		end
	end
	local function cleanup()
		baby.Model:Destroy()
		look:Destroy()
		for _, m in ipairs(props) do
			if m.Parent then
				m:Destroy()
			end
		end
		standVisible(true)
	end
	local standPos = (rcf * CFrame.new(1.6, 1.2, 2.6)).Position
	local ok = Cutscenes.play({
		-- 1. On the ground, the baby crawls toward us: red eyes, green motes.
		{ From = CFrame.lookAt(babyStart - fwd * 2.4 + right * 0.8 + Vector3.new(0, 0.3, 0), babyStart + Vector3.new(0, 0.9, 0)), To = CFrame.lookAt(babyStart - fwd * 4.2 + right * 0.5 + Vector3.new(0, 0.35, 0), babyStart - fwd * 2 + Vector3.new(0, 0.9, 0)), Time = T[1], FOV = { 48, 42 } },
		-- 2. Over his shoulder: he reaches down; it reaches up.
		{ From = CFrame.lookAt(root.Position - fwd * 3 + right * 1.6 + Vector3.new(0, 1.6, 0), feet + fwd * 2.6 + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(root.Position - fwd * 2.4 + right * 1.3 + Vector3.new(0, 1.4, 0), feet + fwd * 2.2 + Vector3.new(0, 1.2, 0)), Time = T[2], FOV = { 50, 44 } },
		-- 3. Close: it melts into green DNA that winds into his chest; his head tips back.
		{ From = CFrame.lookAt(chest + fwd * 3.4 - right * 1.2 + Vector3.new(0, 0.2, 0), chest + Vector3.new(0, 0.4, 0)), To = CFrame.lookAt(chest + fwd * 2.4 - right * 0.8 + Vector3.new(0, 0.5, 0), chest + Vector3.new(0, 0.8, 0)), Time = T[3], FOV = { 46, 38 } },
		-- 4. Whitesnake behind him cracks; its skin of letters peels away.
		{ From = CFrame.lookAt(standPos + fwd * 6 - right * 2 + Vector3.new(0, 0.5, 0), standPos), To = CFrame.lookAt(standPos + fwd * 4.5 - right * 1.4 + Vector3.new(0, 0.8, 0), standPos + Vector3.new(0, 0.6, 0)), Time = T[4], FOV = { 52, 44 } },
		-- 5. A flash: the husk falls apart; C-MOON underneath, turning.
		{ From = CFrame.lookAt(standPos + fwd * 5 + right * 2.2 + Vector3.new(0, 1, 0), standPos + Vector3.new(0, 0.8, 0)), To = CFrame.lookAt(standPos + fwd * 4 + right * 1.8 + Vector3.new(0, 1.4, 0), standPos + Vector3.new(0, 1.2, 0)), Time = T[5], FOV = { 46, 40 } },
		-- 6. Wide and low: gravity turns over; rocks fall into the sky; the green moon.
		{ From = CFrame.lookAt(root.Position + fwd * 12 - right * 4 - Vector3.new(0, 2.2, 0), root.Position + Vector3.new(0, 4, 0)), To = CFrame.lookAt(root.Position + fwd * 16 - right * 6 - Vector3.new(0, 2.6, 0), root.Position + Vector3.new(0, 9, 0)), Time = T[6], FOV = { 58, 70 }, Title = "C-MOON", Subtitle = "THE NEW MOON RISES", Color = GREEN },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	-- 1: the sky dims; it crawls; green motes drift up off it.
	VFXLib.animate(T[1] + T[2], function(a)
		look.Brightness = -0.1 * math.min(1, a * 2)
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 230, 200), math.min(1, a * 2))
	end)
	VFXLib.animate(T[1] + T[2] * 0.6, function(a)
		local p = babyStart:Lerp(feet + fwd * 2.4, math.min(1, a * 1.15))
		local bob = math.abs(math.sin(a * 22)) * 0.08
		baby.Move(CFrame.lookAt(p + Vector3.new(0, 0.6 + bob, 0), p + Vector3.new(0, 0.6 + bob, 0) - fwd), 1)
	end)
	for k = 1, 8 do
		task.delay(k * 0.25, function()
			VFXLib.burst(feet + fwd * (6 - k * 0.5) + Vector3.new(0, 1, 0), { Count = 3, Color = GREEN_LIGHT, Speed = 2, Lifetime = 0.8, Acceleration = Vector3.new(0, 3, 0) })
		end)
	end
	-- 2: he reaches down; it's lifted to his chest.
	task.delay(at(2), function()
		TuskAnimation.play(character, "PUReach")
		task.delay(T[2] * 0.5, function()
			VFXLib.animate(T[2] * 0.5, function(a)
				local p = (feet + fwd * 2.4 + Vector3.new(0, 0.6, 0)):Lerp(holdAt, a)
				baby.Move(CFrame.lookAt(p, p + fwd), 1 - a * 0.25)
			end)
		end)
	end)
	-- 3: it melts into DNA strands that wind into him.
	task.delay(at(3), function()
		TuskAnimation.play(character, "PUPray")
		dnaHelix(holdAt, chest, T[3] + 0.3)
		VFXLib.animate(T[3], function(a)
			baby.Move(CFrame.lookAt(holdAt, holdAt + fwd) * CFrame.Angles(0, a * 4, 0), 0.75 * (1 - a * 0.9))
			baby.Fade(a)
			look.TintColor = Color3.fromRGB(200, 230, 200):Lerp(Color3.fromRGB(170, 255, 150), a)
			look.Saturation = 0.25 * a
		end)
		CameraFX.shake(0.25, T[3])
	end)
	-- 4: Whitesnake cracks and sheds its skin of letters.
	task.delay(at(4), function()
		TuskAnimation.play(character, "PUExtract")
		if stand and stand.Model then
			local hl = Instance.new("Highlight")
			hl.FillColor = GREEN
			hl.OutlineColor = GREEN_LIGHT
			hl.FillTransparency = 0.6
			hl.Adornee = stand.Model
			hl.Parent = VFXLib.Folder
			table.insert(props, hl)
			VFXLib.animate(T[4], function(a)
				hl.FillTransparency = 0.6 - 0.5 * a + math.sin(a * 40) * 0.08
			end)
		end
		for k = 1, 14 do
			task.delay(k * T[4] / 14, function()
				local p = standPos + Vector3.new((math.random() - 0.5) * 2.4, (math.random() - 0.3) * 4, (math.random() - 0.5) * 1.5)
				local crack = VFXLib.part({ Size = Vector3.new(0.08, 0.6 + math.random() * 1.2, 0.08), CFrame = CFrame.new(p) * CFrame.Angles(0, math.random() * 3, math.random() * 3), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 0 })
				table.insert(props, crack)
				shedLetters(p, 2, 1.4)
			end)
		end
		CameraFX.shake(0.5, T[4])
	end)
	-- 5: a flash: the husk falls apart; C-Moon underneath, turning.
	task.delay(at(5), function()
		CameraFX.impactFrame(GREEN_LIGHT)
		shedLetters(standPos, 24, 1.6)
		standVisible(false)
		for k = 1, 16 do
			local shard = VFXLib.part({ Size = Vector3.new(0.6, 0.8, 0.3) * (0.6 + math.random()), CFrame = CFrame.new(standPos + Vector3.new((math.random() - 0.5) * 3, (math.random() - 0.3) * 4, (math.random() - 0.5) * 2)), Color = Color3.fromRGB(178, 174, 202), Transparency = 0 })
			local vel = (shard.Position - standPos).Unit * (8 + math.random() * 8) + Vector3.new(0, 4, 0)
			local start = shard.Position
			VFXLib.animate(1.2, function(a)
				shard.CFrame = CFrame.new(start + vel * a + Vector3.new(0, -14 * a * a, 0)) * CFrame.Angles(a * 6, a * 4, 0)
				shard.Transparency = a > 0.7 and (a - 0.7) / 0.3 or 0
			end, function()
				shard:Destroy()
			end)
		end
		local okModel, cm = pcall(TuskStandModels.build, ACT, 1)
		if okModel and cm then
			cm.Parent = VFXLib.Folder
			table.insert(props, cm)
			local base = rcf * CFrame.new(1.6, 1.2, 2.6)
			VFXLib.animate(T[5] + T[6], function(a)
				if not cm.PrimaryPart then
					return
				end
				local k = math.min(1, a * (T[5] + T[6]) / T[5])
				local rise = k * 1.2
				cm:PivotTo(base * CFrame.new(0, rise, 0) * CFrame.Angles(0, (1 - k) * math.pi * 2, 0))
			end)
		end
		ring(feet + Vector3.new(0, 0.2, 0), 10, GREEN, 0.6, 0.5)
	end)
	-- 6: gravity turns over round him: rocks and dust fall UP; the moon.
	task.delay(at(6), function()
		crescent(root.Position, T[6] + 1)
		look.TintColor = Color3.fromRGB(215, 255, 205)
		look.Brightness = 0
		for k = 1, 40 do
			local p = feet + Vector3.new((math.random() - 0.5) * 30, 0.3, (math.random() - 0.5) * 30)
			local rock = VFXLib.part({ Size = Vector3.new(1, 1, 1) * (0.25 + math.random() * 0.8), CFrame = CFrame.new(p), Color = Color3.fromRGB(196, 176, 136), Transparency = 0 })
			local delay = math.random() * T[6] * 0.5
			local speed = 3 + math.random() * 5
			task.delay(delay, function()
				VFXLib.animate(T[6] - delay + 0.4, function(a)
					rock.CFrame = CFrame.new(p + Vector3.new(0, a * a * speed * 8, 0)) * CFrame.Angles(a * 3, a * 2, 0)
					rock.Transparency = a > 0.8 and (a - 0.8) / 0.2 or 0
				end, function()
					rock:Destroy()
				end)
			end)
		end
		for k = 0, 2 do
			task.delay(k * 0.5, function()
				ring(feet + Vector3.new(0, 0.2, 0), 14 + k * 6, k % 2 == 0 and GREEN or GREEN_LIGHT, 0.9, 0.5)
			end)
		end
		CameraFX.shake(0.35, T[6] * 0.6)
	end)
	return true
end
CMoonVFX.babyCutscene = babyCutscene

local function onWorld(kind, data)
	if kind ~= "GreenBaby" or typeof(data) ~= "table" then
		return
	end
	if data.Phase == "Spawned" then
		if myAct() == PUCCI then
			banner("A GREEN BABY HAS APPEARED", "It's highlighted green: only you can see it. Find it and take it in.", GREEN, 5)
		end
	elseif data.Phase == "Taken" then
		local character = data.Character
		if isMe(character) then
			if not babyCutscene(data) then
				banner("C-MOON", "Whitesnake takes in the green baby", GREEN, 3)
			end
		elseif typeof(data.Position) == "Vector3" then
			local r = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - data.Position).Magnitude < 150 then
				ring(data.Position + Vector3.new(0, 0.3, 0), 12, GREEN, 1.2)
				VFXLib.burst(data.Position + Vector3.new(0, 1.5, 0), { Count = 20, Color = GREEN_LIGHT, Speed = 10, Lifetime = 0.8 })
			end
		end
	elseif data.Phase == "Awakened" and not isMe(data.Character) and myAct() then
		banner(string.upper(tostring(data.Name or "SOMEONE")) .. "'S STAND BECAME C-MOON", "Gravity has a new centre", GREEN, 3.5)
	end
end

---------------------------------------------------------------------------
-- R: REMOTE CONTROL (camera + steering, while you're C-Moon)
---------------------------------------------------------------------------
local controls
local function moveVector()
	if controls == nil then
		local ok, result = pcall(function()
			local module = localPlayer:WaitForChild("PlayerScripts"):FindFirstChild("PlayerModule")
			return module and require(module):GetControls()
		end)
		controls = ok and result or false
	end
	if controls then
		local ok, v = pcall(function()
			return controls:GetMoveVector()
		end)
		if ok and typeof(v) == "Vector3" then
			return v
		end
	end
	local character = localPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	return hum and hum.MoveDirection or Vector3.new()
end

local rBound = false
local function onSpecial(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Special")
	end
	return Enum.ContextActionResult.Sink
end

local function stepBinding()
	local want = myAct() == ACT
	if want and not rBound then
		rBound = true
		ContextActionService:BindActionAtPriority("CMoonSpecial", onSpecial, true, 3000, Enum.KeyCode.R, Enum.KeyCode.ButtonL3)
		ContextActionService:SetTitle("CMoonSpecial", "C-MOON")
		ContextActionService:SetPosition("CMoonSpecial", UDim2.new(1, -170, 1, -230))
	elseif not want and rBound then
		rBound = false
		ContextActionService:UnbindAction("CMoonSpecial")
	end
end

local pilot
local function buildHud()
	local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "CMoonPilot"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 0.35
	t.BackgroundColor3 = Color3.fromRGB(20, 40, 20)
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.new(0.5, 0, 0, 70)
	t.Size = UDim2.fromOffset(320, 50)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.TextColor3 = GREEN_LIGHT
	t.Text = "STEERING C-MOON  ·  R: BRING IT BACK"
	t.Parent = gui
	gui.Parent = pg
	return { Gui = gui, Text = t }
end

local function startPilot(character)
	local camera = workspace.CurrentCamera
	local anchor = Instance.new("Part")
	anchor.Name = "CMoonCamera"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	local root = character:FindFirstChild("HumanoidRootPart")
	anchor.CFrame = CFrame.new(remotePos(character) or (root and root.Position) or Vector3.new())
	anchor.Parent = workspace
	pilot = { Character = character, Anchor = anchor, OldSubject = camera and camera.CameraSubject, NextSend = 0, LastMove = Vector3.new(), Hud = buildHud() }
	if camera then
		camera.CameraSubject = anchor
	end
end

local function stopPilot()
	if not pilot then
		return
	end
	local camera = workspace.CurrentCamera
	local hum = pilot.Character and pilot.Character:FindFirstChildOfClass("Humanoid")
	if camera then
		camera.CameraSubject = hum or pilot.OldSubject
	end
	pilot.Anchor:Destroy()
	if pilot.Hud then
		pilot.Hud.Gui:Destroy()
	end
	pilot = nil
end

local function stepPilot(dt)
	local character = localPlayer and localPlayer.Character
	local steering = character and character:GetAttribute("CMoonPiloting") == true and remotePos(character) ~= nil
	if steering and not pilot then
		startPilot(character)
	elseif not steering and pilot then
		stopPilot()
	end
	if not pilot then
		return
	end
	local target = remotePos(character)
	if target then
		pilot.Anchor.CFrame = CFrame.new(pilot.Anchor.Position:Lerp(target, math.clamp(dt * 12, 0, 1)))
	end
	local camera = workspace.CurrentCamera
	local mv = moveVector()
	local move = Vector3.new()
	if camera and mv.Magnitude > 0.05 then
		if controls then
			local lk, rt = camera.CFrame.LookVector, camera.CFrame.RightVector
			local f = Vector3.new(lk.X, 0, lk.Z)
			local r = Vector3.new(rt.X, 0, rt.Z)
			f = f.Magnitude > 0 and f.Unit or Vector3.new(0, 0, -1)
			r = r.Magnitude > 0 and r.Unit or Vector3.new(1, 0, 0)
			move = r * mv.X + f * -mv.Z
		else
			move = Vector3.new(mv.X, 0, mv.Z)
		end
		if move.Magnitude > 1 then
			move = move.Unit
		end
	end
	local t = os.clock()
	if t >= pilot.NextSend and ((move - pilot.LastMove).Magnitude > 0.05 or t >= pilot.NextSend + 0.3) then
		pilot.NextSend = t + 0.08
		pilot.LastMove = move
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Steer", move)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if pilot.Hud and root and target then
		pilot.Hud.Text.Text = string.format("STEERING C-MOON  ·  %dm AWAY  ·  R: BRING IT BACK", math.floor((target - root.Position).Magnitude + 0.5))
	end
end

-- Everyone: a faint green thread from a steering Pucci to C-Moon.
local tethers = {}
local function stepTethers()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local pos = character:GetAttribute("CMoonPiloting") and remotePos(character)
			local root = character:FindFirstChild("HumanoidRootPart")
			if pos and root then
				local line = tethers[character]
				if not line then
					line = VFXLib.part({ Size = Vector3.new(0.06, 0.06, 1), Color = GREEN, Material = Enum.Material.Neon, Transparency = 0.7 })
					tethers[character] = line
				end
				local from = root.Position + Vector3.new(0, 1.5, 0)
				line.Size = Vector3.new(0.06, 0.06, math.max((pos - from).Magnitude, 0.1))
				line.CFrame = CFrame.lookAt((from + pos) / 2, pos)
			elseif tethers[character] then
				tethers[character]:Destroy()
				tethers[character] = nil
			end
		end
	end
	for character, line in pairs(tethers) do
		if not character.Parent then
			line:Destroy()
			tethers[character] = nil
		end
	end
end

---------------------------------------------------------------------------
-- The ultimate's close-up (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.CMoonUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local function head()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.6, 2.8)).Position
	end
	local fwd = root.CFrame.LookVector
	local T = { time * 0.3, time * 0.3, time * 0.4 }
	local ok = Cutscenes.play({
		-- 1. C-Moon's face, close: the grin, the red eyes.
		{ From = function()
			local h = head()
			return root.Parent and CFrame.lookAt(h + fwd * 3.2 - Vector3.new(0, 0.6, 0), h) or nil
		end, To = function()
			local h = head()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 - Vector3.new(0, 0.4, 0), h) or nil
		end, Time = T[1], FOV = { 46, 36 } },
		-- 2. Looking up from the ground: a green crescent moon fills the sky.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position - Vector3.new(0, 2, 0), root.Position + Vector3.new(60, 160, -120)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - Vector3.new(0, 2.4, 0), root.Position + Vector3.new(60, 150, -120)) or nil
		end, Time = T[2], FOV = { 70, 60 } },
		-- 3. Wide and low: C-Moon behind him, gravity about to turn over.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 14 - Vector3.new(0, 2, 0) + root.CFrame.RightVector * 4, root.Position + Vector3.new(0, 4, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 18 - Vector3.new(0, 2.5, 0) + root.CFrame.RightVector * 6, root.Position + Vector3.new(0, 7, 0)) or nil
		end, Time = T[3], FOV = { 60, 72 }, Title = "NEW MOON", Subtitle = "C-MOON · GRAVITY TURNS OVER", Color = GREEN },
	}, { Priority = 2, Skippable = true })
	if ok then
		crescent(root.Position, time + 2.5)
		task.delay(T[1] + T[2], function()
			ring(root.Position - Vector3.new(0, 2.6, 0), 30, GREEN, T[3], 0.6)
			CameraFX.shake(0.4, T[3])
		end)
	end
	return ok
end

local GRAVITY_TEXT = { UP = "GRAVITY ↑", DOWN = "GRAVITY ↓", LEFT = "GRAVITY ←", RIGHT = "GRAVITY →", SIDEWAYS = "GRAVITY →" }

local function gravityView(dir, time)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "CMoonGravityView"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.1 and a / 0.1 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 255, 190), k)
		cc.Contrast = 0.15 * k
	end, function()
		cc:Destroy()
	end)
end

---------------------------------------------------------------------------
-- GRAVITY FLIP: the direction menu, and YOUR gravity
---------------------------------------------------------------------------
-- Press 1 as C-Moon: a menu (UP / DOWN / LEFT / RIGHT: click it, or W A S
-- D / the arrow keys). Your pick goes to the server (the zone flips everyone
-- in it that way) and flips YOUR gravity too: you fall that way and can walk
-- on the wall (or ceiling) you land on, with your screen turned to match,
-- whether you're steering C-Moon or not. DOWN puts your gravity back.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local menu -- { Gui, Aim, Opened }
local myGravity -- { Dir, Up, Until, Parts..., Roll }
local MENU_KEYS = {
	[Enum.KeyCode.W] = "UP", [Enum.KeyCode.Up] = "UP",
	[Enum.KeyCode.S] = "DOWN", [Enum.KeyCode.Down] = "DOWN",
	[Enum.KeyCode.A] = "LEFT", [Enum.KeyCode.Left] = "LEFT",
	[Enum.KeyCode.D] = "RIGHT", [Enum.KeyCode.Right] = "RIGHT",
}

-- The way gravity will point for a pick, from where your camera faces now.
local function directionFor(kind)
	if kind == "UP" then
		return Vector3.new(0, 1, 0)
	elseif kind == "DOWN" then
		return Vector3.new(0, -1, 0)
	end
	local camera = workspace.CurrentCamera
	local right = camera and camera.CFrame.RightVector or Vector3.new(1, 0, 0)
	right = Vector3.new(right.X, 0, right.Z)
	right = right.Magnitude > 0.01 and right.Unit or Vector3.new(1, 0, 0)
	return kind == "LEFT" and -right or right
end
CMoonVFX.directionFor = directionFor

local function closeMenu()
	if not menu then
		return
	end
	ContextActionService:UnbindAction("CMoonGravityMenu")
	if menu.Gui then
		menu.Gui:Destroy()
	end
	menu = nil
end

local function pick(kind)
	if not menu then
		return
	end
	local aimFn = menu.Aim
	closeMenu()
	Request = Request or Net.get("TuskRequest")
	local aimVec = type(aimFn) == "function" and aimFn() or nil
	Request:FireServer("Ability", 1, "Press", { Aim = aimVec, Gravity = directionFor(kind), Kind = kind })
end
CMoonVFX.pick = pick

local function openMenu(aimFn)
	closeMenu()
	menu = { Aim = aimFn, Opened = os.clock() }
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then
		local gui = Instance.new("ScreenGui")
		gui.Name = "CMoonGravityMenu"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 20
		gui.ResetOnSpawn = false
		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0.5, 0.5)
		title.Position = UDim2.new(0.5, 0, 0.5, -150)
		title.Size = UDim2.fromOffset(420, 40)
		title.Font = Enum.Font.Bangers
		title.TextScaled = true
		title.TextColor3 = GREEN_LIGHT
		title.TextStrokeTransparency = 0.2
		title.Text = "GRAVITY FLIP: WHICH WAY?"
		title.Parent = gui
		local hint = title:Clone()
		hint.Position = UDim2.new(0.5, 0, 0.5, 150)
		hint.Size = UDim2.fromOffset(420, 24)
		hint.TextColor3 = PALE
		hint.Text = "CLICK, OR W / A / S / D  ·  1 TO CANCEL"
		hint.Parent = gui
		for _, b in ipairs({ { "UP", 0, -90, "↑  UP" }, { "DOWN", 0, 90, "↓  DOWN" }, { "LEFT", -140, 0, "←  LEFT" }, { "RIGHT", 140, 0, "RIGHT  →" } }) do
			local button = Instance.new("TextButton")
			button.Name = b[1]
			button.AnchorPoint = Vector2.new(0.5, 0.5)
			button.Position = UDim2.new(0.5, b[2], 0.5, b[3])
			button.Size = UDim2.fromOffset(130, 56)
			button.BackgroundColor3 = Color3.fromRGB(30, 60, 30)
			button.BackgroundTransparency = 0.15
			button.BorderSizePixel = 0
			button.Font = Enum.Font.Bangers
			button.TextScaled = true
			button.TextColor3 = GREEN_LIGHT
			button.Text = b[4]
			local stroke = Instance.new("UIStroke")
			stroke.Color = GREEN
			stroke.Thickness = 2
			stroke.Parent = button
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = button
			button.Parent = gui
			if button.Activated then
				button.Activated:Connect(function()
					pick(b[1])
				end)
			end
		end
		gui.Parent = pg
		menu.Gui = gui
	end
	ContextActionService:BindActionAtPriority("CMoonGravityMenu", function(_, inputState, input)
		if inputState == Enum.UserInputState.Begin and input then
			local kind = MENU_KEYS[input.KeyCode]
			if kind then
				pick(kind)
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 4000, Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right)
end
CMoonVFX.openMenu = openMenu
CMoonVFX.closeMenu = closeMenu
CMoonVFX.menuOpen = function()
	return menu ~= nil
end

-- TuskController hands us ability keys first: as C-Moon, 1 opens / closes the menu.
function CMoonVFX.ability(slot, began, aimFn)
	if slot ~= 1 or myAct() ~= ACT then
		return false
	end
	if began then
		if menu then
			closeMenu()
		else
			openMenu(aimFn)
		end
	end
	return true
end

-- The rotation that turns world-up into `up`.
local function rotationTo(up, fallbackAxis)
	local worldUp = Vector3.new(0, 1, 0)
	local d = math.clamp(worldUp:Dot(up), -1, 1)
	if d > 0.9999 then
		return CFrame.new()
	end
	local axis = worldUp:Cross(up)
	if axis.Magnitude < 1e-4 then
		axis = fallbackAxis or Vector3.new(0, 0, 1)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(d))
end

-- `switching`: another gravity takes over straight away (keep the screen
-- turned and stay on the surface; don't stand back upright).
local function stopMyGravity(switching)
	local g = myGravity
	if not g then
		return
	end
	myGravity = nil
	for _, inst in ipairs(g.Parts) do
		inst:Destroy()
	end
	if g.Jump then
		g.Jump:Disconnect()
	end
	if switching then
		return
	end
	pcall(function()
		RunService:UnbindFromRenderStep("CMoonGravityCamBefore")
		RunService:UnbindFromRenderStep("CMoonGravityCamAfter")
	end)
	local camera = workspace.CurrentCamera
	if camera and g.Base then
		camera.CFrame = g.Base
	end
	local character = g.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.PlatformStand = false
	end
	if root and root.Parent then
		-- Back upright, facing the same way.
		local look = root.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		flatLook = flatLook.Magnitude > 0.05 and flatLook.Unit or Vector3.new(0, 0, -1)
		root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 1, 0), root.Position + Vector3.new(0, 1, 0) + flatLook)
	end
end
CMoonVFX.stopMyGravity = stopMyGravity

-- opts.Surface: WALL WALKING (you walked onto a wall): it lasts until you
-- jump off, walk off the edge, or stop being C-Moon.
local function startMyGravity(dir, opts)
	opts = opts or {}
	local prev = myGravity
	local character = localPlayer and localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not hum or dir.Y < -0.9 then
		stopMyGravity()
		return
	end
	stopMyGravity(prev ~= nil)
	local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity or {}
	local time = cfg.SelfTime or 10
	if opts.Surface then
		time = math.huge
	else
		-- Is there anything to stand on that way? If not, only a short float.
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, VFXLib.Folder }
		local surface = workspace:Raycast(root.Position, dir * (cfg.SurfaceRange or 150), params)
		if not surface then
			time = cfg.SelfNoSurfaceTime or 2.5
			banner("NOTHING TO STAND ON THAT WAY", "Your gravity only flips for a moment", PALE, 2)
		end
	end
	local up = -dir
	local att = Instance.new("Attachment")
	att.Name = "CMoonMyGravity"
	att.Parent = root
	local mass = root.AssemblyMass or 10
	local gravity = workspace.Gravity or 196.2
	local vf = Instance.new("VectorForce")
	vf.Attachment0 = att
	vf.RelativeTo = Enum.ActuatorRelativeTo.World
	vf.ApplyAtCenterOfMass = true
	vf.Force = Vector3.new(0, mass * gravity, 0) + dir * mass * gravity -- cancel the world's pull, pull this way instead
	vf.Parent = att
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = math.huge
	ao.Responsiveness = 40
	ao.Parent = att
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.MaxForce = mass * 600
	lv.Parent = att
	hum.PlatformStand = true
	local camera = workspace.CurrentCamera
	local look = camera and camera.CFrame.LookVector or root.CFrame.LookVector
	myGravity = { Dir = dir, Up = up, Until = os.clock() + time, Started = os.clock(), Parts = { att }, Character = character, Root = root, Hum = hum, VF = vf, AO = ao, LV = lv, Facing = prev and prev.LastFacing or look, From = root.Position,
		Surface = opts.Surface, FromRot = prev and prev.Rot or CFrame.new(), Base = prev and prev.Base, LastFacing = prev and prev.LastFacing }
	-- Jump: away from the surface you're on.
	-- Stepping onto a wall: stand off it at your normal height (not inside it).
	if opts.Hit and opts.Hit.Position then
		local standOff = ((hum.HipHeight or 0) > 0 and hum.HipHeight or 2) + root.Size.Y / 2
		root.CFrame = CFrame.new(opts.Hit.Position + up * standOff) * (root.CFrame - root.CFrame.Position)
		root.AssemblyLinearVelocity = Vector3.new()
	end
	myGravity.StandOff = ((hum.HipHeight or 0) > 0 and hum.HipHeight or 2) + root.Size.Y / 2
	myGravity.Mass, myGravity.Gravity = mass, gravity
	myGravity.Jump = UserInputService.JumpRequest:Connect(function()
		local g = myGravity
		if g and g.Root.Parent then
			local v = g.Root.AssemblyLinearVelocity
			if v:Dot(g.Dir) < 5 then
				g.Root.AssemblyLinearVelocity = v + g.Up * 45
				g.JumpedAt = os.clock()
			end
		end
	end)
	-- The screen turns so your new "up" is up (and back after the camera
	-- script has had its turn, so mouse-look keeps working).
	if prev then
		return -- (the screen-turning hooks are still running; they blend to the new "up")
	end
	pcall(function()
		RunService:BindToRenderStep("CMoonGravityCamBefore", Enum.RenderPriority.Camera.Value - 1, function()
			local g = myGravity
			if g and g.Base and camera then
				camera.CFrame = g.Base
			end
		end)
		RunService:BindToRenderStep("CMoonGravityCamAfter", Enum.RenderPriority.Camera.Value + 1, function()
			local g = myGravity
			if not g or not camera then
				return
			end
			g.Base = camera.CFrame
			local blend = math.clamp((os.clock() - g.Started) / 0.4, 0, 1)
			local full = rotationTo(g.Up, camera.CFrame.LookVector)
			local rot = (g.FromRot or CFrame.new()):Lerp(full, blend)
			if g.Until < math.huge and os.clock() > g.Until - 0.4 then
				rot = CFrame.new():Lerp(full, math.clamp((g.Until - os.clock()) / 0.4, 0, 1))
			end
			g.Rot = rot
			local pivot = pilot and pilot.Anchor.Position or (g.Root.Parent and g.Root.Position) or camera.Focus.Position
			local turned = CFrame.new(pivot) * rot * CFrame.new(-pivot) * camera.CFrame
			-- Keep the turned camera out of walls (the camera script's own
			-- wall check only knows about the un-turned camera).
			local back = turned.Position - pivot
			if back.Magnitude > 0.5 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { g.Character, VFXLib.Folder }
				local hit = workspace:Raycast(pivot, back, params)
				if hit then
					local keep = math.max(0.5, (hit.Distance or (hit.Position - pivot).Magnitude) - 0.8)
					turned = turned - back + back.Unit * keep
				end
			end
			camera.CFrame = turned
		end)
	end)
end
CMoonVFX.startMyGravity = startMyGravity

-- INSIDE OUT: whoever Surface Inversion hits sees their world upside down
-- for a while (CMoonInvertedUntil on their character; any character).
local insideOut -- { Until, Started }
local function stepInsideOut()
	local character = localPlayer and localPlayer.Character
	local untilT = character and character:GetAttribute("CMoonInvertedUntil")
	local now = workspace:GetServerTimeNow()
	local active = typeof(untilT) == "number" and untilT > now and not myGravity
	if active and not insideOut then
		insideOut = { Started = os.clock() }
		banner("INSIDE OUT!", "C-Moon turned you inside out: your world is upside down", INVERT, 1.6)
		pcall(function()
			RunService:BindToRenderStep("CMoonInsideOutBefore", Enum.RenderPriority.Camera.Value - 1, function()
				local camera = workspace.CurrentCamera
				if insideOut and insideOut.Base and camera then
					camera.CFrame = insideOut.Base
				end
			end)
			RunService:BindToRenderStep("CMoonInsideOutAfter", Enum.RenderPriority.Camera.Value + 1, function()
				local camera = workspace.CurrentCamera
				if not insideOut or not camera then
					return
				end
				insideOut.Base = camera.CFrame
				local u = character:GetAttribute("CMoonInvertedUntil") or 0
				local left = u - workspace:GetServerTimeNow()
				local blend = math.min(math.clamp((os.clock() - insideOut.Started) / 0.35, 0, 1), math.clamp(left / 0.35, 0, 1))
				camera.CFrame = camera.CFrame * CFrame.Angles(0, 0, math.pi * blend)
			end)
		end)
	elseif not active and insideOut then
		local camera = workspace.CurrentCamera
		if camera and insideOut.Base then
			camera.CFrame = insideOut.Base
		end
		insideOut = nil
		pcall(function()
			RunService:UnbindFromRenderStep("CMoonInsideOutBefore")
			RunService:UnbindFromRenderStep("CMoonInsideOutAfter")
		end)
	end
end
CMoonVFX.stepInsideOut = stepInsideOut

-- WALL WALKING (C-Moon's passive, on unless you turn it off with Z): walk
-- into a wall (or, on a wall, into the next wall or a ceiling) and your
-- gravity turns to it: you walk up it with the screen turned to match.
-- Jump off, or walk off its edge, and gravity's back to normal. Works
-- whether you're steering C-Moon or not (your body stays where it is while
-- you steer; walk on walls once you're back in control of it).
local wallWalkOn = true
local zBound = false
local function onToggleWallWalk(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		wallWalkOn = not wallWalkOn
		banner(wallWalkOn and "WALL WALKING ON" or "WALL WALKING OFF", wallWalkOn and "Walk into a wall to walk up it (Z to turn off)" or "Z to turn it back on", wallWalkOn and GREEN_LIGHT or PALE, 2)
		if not wallWalkOn and myGravity and myGravity.Surface then
			stopMyGravity()
		end
	end
	return Enum.ContextActionResult.Sink
end
CMoonVFX.toggleWallWalk = function()
	onToggleWallWalk(nil, Enum.UserInputState.Begin)
end
CMoonVFX.wallWalkOn = function()
	return wallWalkOn
end

local surfaceParams
local function stepWallWalk(dt)
	local want = myAct() == ACT
	if want ~= zBound then
		zBound = want
		if want then
			ContextActionService:BindActionAtPriority("CMoonWallWalk", onToggleWallWalk, false, 3000, Enum.KeyCode.Z, Enum.KeyCode.DPadRight)
		else
			ContextActionService:UnbindAction("CMoonWallWalk")
		end
	end
	if not want or not wallWalkOn or pilot then
		return
	end
	local character = localPlayer and localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then
		return
	end
	surfaceParams = surfaceParams or RaycastParams.new()
	surfaceParams.FilterType = Enum.RaycastFilterType.Exclude
	surfaceParams.FilterDescendantsInstances = { character, VFXLib.Folder }
	local g = myGravity
	local up = g and g.Up or Vector3.new(0, 1, 0)
	-- Which way you're walking (along the surface you're on).
	local moving
	if g then
		local mv = moveVector()
		moving = mv.Magnitude > 0.05 and g.LastFacing or nil
	else
		local md = hum.MoveDirection or Vector3.new()
		moving = md.Magnitude > 0.1 and md.Unit or nil
	end
	if moving then
		local hit = workspace:Raycast(root.Position, moving * 2.6, surfaceParams)
		local n = hit and hit.Normal
		local solid = hit and (not hit.Instance:IsA("BasePart") or hit.Instance.CanCollide)
		if n and solid then
			local steepEnough
			if g then
				steepEnough = n:Dot(up) < 0.5
			else
				steepEnough = math.abs(n.Y) < 0.35 -- a wall, not a slope
			end
			if steepEnough then
				if n.Y > 0.9 then
					stopMyGravity() -- walked onto level ground: normal gravity
				else
					startMyGravity(-n, { Surface = true, Hit = hit })
				end
				return
			end
		end
	end
	if g and g.Surface then
		-- Jumped off, or walked off the edge: back to normal gravity.
		if g.JumpedAt and os.clock() - g.JumpedAt > 0.35 then
			stopMyGravity()
			return
		end
		local below = workspace:Raycast(root.Position, g.Dir * 4.5, surfaceParams)
		if below then
			g.AirTime = 0
		else
			g.AirTime = (g.AirTime or 0) + (dt or 1 / 60)
			if g.AirTime > 0.5 then
				stopMyGravity()
			end
		end
	end
end

-- Every frame while your gravity is flipped: face along the surface, walk
-- along it (camera-relative), cap the fall.
local function stepMyGravity()
	local g = myGravity
	if not g then
		return
	end
	local character = localPlayer and localPlayer.Character
	if character ~= g.Character or not g.Root.Parent or g.Hum.Health <= 0 or myAct() ~= ACT or os.clock() >= g.Until
		or (not g.Surface and (g.Root.Position - g.From).Magnitude > 400) then
		stopMyGravity()
		return
	end
	local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity or {}
	local up = g.Up
	local camera = workspace.CurrentCamera
	-- Forward along the surface: the (turned) camera's look, flattened onto it.
	local look = camera and camera.CFrame.LookVector or g.Facing
	local f = look - up * look:Dot(up)
	if f.Magnitude < 0.05 then
		f = g.Facing - up * g.Facing:Dot(up)
	end
	f = f.Magnitude > 0.05 and f.Unit or (math.abs(up.Y) < 0.9 and Vector3.new(0, 1, 0):Cross(up).Unit or Vector3.new(0, 0, -1))
	local r = f:Cross(up)
	local mv = pilot and Vector3.new() or moveVector()
	local speed = (g.Hum.WalkSpeed or 0) > 0 and g.Hum.WalkSpeed or 16
	g.LV.PrimaryTangentAxis = r
	g.LV.SecondaryTangentAxis = f
	g.LV.PlaneVelocity = Vector2.new(mv.X * speed, -mv.Z * speed)
	local facing = (mv.Magnitude > 0.05) and (r * mv.X + f * -mv.Z).Unit or (g.LastFacing or f)
	g.LastFacing = facing
	g.AO.CFrame = CFrame.fromMatrix(Vector3.new(), facing:Cross(up), up, -facing)
	-- Stand on your legs: hold the right height off the surface under you, so
	-- you don't sink into walls and ceilings (or push through them).
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { g.Character, VFXLib.Folder }
	local standOff = g.StandOff or 3
	local below = workspace:Raycast(g.Root.Position, g.Dir * (standOff + 1.5), params)
	local vNow = g.Root.AssemblyLinearVelocity
	local into = vNow:Dot(g.Dir)
	if below and not (g.JumpedAt and os.clock() - g.JumpedAt < 0.25) then
		local d = below.Distance or (below.Position - g.Root.Position):Dot(g.Dir)
		if d < standOff - 0.05 then
			g.Root.CFrame = g.Root.CFrame + g.Up * (standOff - d)
		end
		if d < standOff + 0.4 then
			if into > 0 then
				g.Root.AssemblyLinearVelocity = vNow - g.Dir * into
			end
			-- On the surface: weightless (no pull into it).
			g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0)
		else
			g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0) + g.Dir * (g.Mass or 10) * (g.Gravity or 196.2)
		end
	else
		g.VF.Force = Vector3.new(0, (g.Mass or 10) * (g.Gravity or 196.2), 0) + g.Dir * (g.Mass or 10) * (g.Gravity or 196.2)
	end
	-- Don't walk straight through something ahead (fast moves can tunnel).
	if mv.Magnitude > 0.05 then
		local ahead = workspace:Raycast(g.Root.Position, facing * 1.6, params)
		if ahead then
			local v = g.Root.AssemblyLinearVelocity
			local fwd = v:Dot(facing)
			if fwd > 0 then
				g.Root.AssemblyLinearVelocity = v - facing * fwd
			end
		end
	end
	-- Don't fall forever.
	local v = g.Root.AssemblyLinearVelocity
	local along = v:Dot(g.Dir)
	local cap = cfg.SelfMaxFall or 70
	if along > cap then
		g.Root.AssemblyLinearVelocity = v - g.Dir * (along - cap)
	end
end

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
	if not data.Remote then
		TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
		TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	end
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	local from = typeof(data.Position) == "Vector3" and data.Position or root.Position
	local dir = typeof(data.Direction) == "Vector3" and data.Direction or root.CFrame.LookVector
	fist(from + Vector3.new(0, 0.8, 0) + dir * 1.5, dir, index == 4 and 1.6 or 1.1)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	local move, phase = data.Move, data.Phase
	if move == "Pilot" then
		if phase == "Send" and character then
			label(character:FindFirstChild("Head"), "C-MOON!", GREEN, 1.0, 200)
			if typeof(data.Position) == "Vector3" then
				VFXLib.burst(data.Position, { Count = 10, Color = GREEN_LIGHT, Speed = 8, Lifetime = 0.4 })
			end
		elseif phase == "Return" and typeof(data.From) == "Vector3" then
			VFXLib.burst(data.From, { Count = 8, Color = GREEN, Speed = 6, Lifetime = 0.3 })
		end
	elseif move == "Gravity" then
		if phase == "Zone" and typeof(data.Position) == "Vector3" then
			if character then
				TuskAnimation.play(character, "PUFog")
				label(character:FindFirstChild("Head"), GRAVITY_TEXT[data.Kind] or "GRAVITY FLIP", GREEN, 1.2, 220)
			end
			-- Your own gravity flips the same way (DOWN puts it back).
			if isMe(character) and typeof(data.Direction) == "Vector3" then
				if data.Kind == "DOWN" then
					stopMyGravity()
				else
					startMyGravity(data.Direction)
				end
			end
			local c, r, h, time = data.Position, data.Radius or 13, data.Height or 40, data.Time or 4.5
			local dir = typeof(data.Direction) == "Vector3" and data.Direction or Vector3.new(0, 1, 0)
			-- The column: rings up its height, and arrows showing which way is "down" now.
			local rings = {}
			for k = 0, 4 do
				local y = k / 4 * math.min(h, 24)
				local segs = {}
				for j = 1, 16 do
					segs[j] = VFXLib.part({ Size = Vector3.new(0.25, 0.25, 1), Color = GREEN, Material = Enum.Material.Neon, Transparency = 1 })
				end
				rings[k + 1] = { Segs = segs, Y = y }
			end
			local arrows = {}
			for k = 1, 8 do
				local a = k / 8 * math.pi * 2
				local p = c + Vector3.new(math.cos(a) * r * 0.55, 3 + (k % 3) * 3, math.sin(a) * r * 0.55)
				local shaft = VFXLib.part({ Size = Vector3.new(0.3, 0.3, 2.4), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
				local head = VFXLib.part({ Size = Vector3.new(0.8, 0.8, 0.8), Color = GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 1 })
				arrows[k] = { Shaft = shaft, Head = head, P = p }
			end
			VFXLib.animate(time, function(a)
				local show = math.min(1, a * 6)
				local fadeOut = a > 0.9 and (a - 0.9) / 0.1 or 0
				for _, rg in ipairs(rings) do
					for j, p in ipairs(rg.Segs) do
						local a0, a1 = j / 16 * math.pi * 2 + a * 2, (j + 1) / 16 * math.pi * 2 + a * 2
						local p0 = c + Vector3.new(math.cos(a0) * r, rg.Y, math.sin(a0) * r)
						local p1 = c + Vector3.new(math.cos(a1) * r, rg.Y, math.sin(a1) * r)
						p.Size = Vector3.new(0.25, 0.25, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = math.min(1, 1 - 0.6 * show + 0.6 * fadeOut)
					end
				end
				for _, ar in ipairs(arrows) do
					local slide = ((a * 4 + ar.P.Y * 0.1) % 1) * 4
					local p = ar.P + dir * slide
					ar.Shaft.CFrame = CFrame.lookAt(p, p + dir)
					ar.Head.CFrame = CFrame.lookAt(p + dir * 1.4, p + dir * 2) * CFrame.Angles(0, 0, math.pi / 4)
					ar.Shaft.Transparency = math.min(1, 1 - 0.7 * show + 0.7 * fadeOut)
					ar.Head.Transparency = ar.Shaft.Transparency
				end
			end, function()
				for _, rg in ipairs(rings) do
					for _, p in ipairs(rg.Segs) do
						p:Destroy()
					end
				end
				for _, ar in ipairs(arrows) do
					ar.Shaft:Destroy()
					ar.Head:Destroy()
				end
			end)
		elseif phase == "Caught" and target then
			label(target:FindFirstChild("Head"), GRAVITY_TEXT[data.Kind] or "GRAVITY!", GREEN_LIGHT, 1.2, 200)
			if isLocalTarget(target) then
				local cfg = TuskConfig.CMoon and TuskConfig.CMoon.Gravity
				gravityView(data.Direction, cfg and cfg.Time or 4.5)
				CameraFX.shake(0.4, 0.4)
			end
		elseif phase == "Snap" and typeof(data.Position) == "Vector3" then
			ring(data.Position + Vector3.new(0, 0.3, 0), 14, GREEN, 0.5)
			for _, t in ipairs(data.Targets or {}) do
				if typeof(t) == "Instance" then
					local tr = t:FindFirstChild("HumanoidRootPart")
					if tr then
						TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = GREEN, Color2 = PALE, Duration = 0.18 })
						label(t:FindFirstChild("Head"), "CRASH!", PALE, 0.9, 170)
					end
				end
			end
		end
	elseif move == "Inversion" then
		if phase == "Wind" and character then
			if not data.Remote then
				TuskAnimation.play(character, "PUReach")
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 1, -4), Duration = (data.Windup or 0.3) + 0.3 })
			end
		elseif phase == "Invert" and target then
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1, 0), { Size = 4.6, Rays = 10, Color = INVERT, Color2 = GREEN, Duration = 0.22 })
				VFXLib.burst(tr.Position + Vector3.new(0, 1, 0), { Count = 16, Color = Color3.fromRGB(180, 20, 40), Speed = 12, Lifetime = 0.5 })
			end
			label(target:FindFirstChild("Head"), "INSIDE OUT", INVERT, 1.2, 200)
			local hl = Instance.new("Highlight")
			hl.FillColor = INVERT
			hl.FillTransparency = 0.25
			hl.OutlineColor = Color3.fromRGB(120, 10, 30)
			hl.Adornee = target
			hl.Parent = VFXLib.Folder
			VFXLib.animate(data.Time or 3, function(a)
				hl.FillTransparency = 0.25 + 0.75 * a + math.sin(a * 40) * 0.05
			end, function()
				hl:Destroy()
			end)
			if isMe(character) or isLocalTarget(target) then
				CameraFX.impactFrame(INVERT)
			end
		elseif phase == "Miss" and typeof(data.Position) == "Vector3" then
			VFXLib.burst(data.Position, { Count = 6, Color = GREEN, Speed = 8, Lifetime = 0.3 })
		end
	elseif move == "M1Invert" and target then
		local tr = target:FindFirstChild("HumanoidRootPart")
		if phase == "Up" then
			label(target:FindFirstChild("Head"), "GRAVITY ↑", GREEN_LIGHT, data.Time or 0.7, 160)
			if tr then
				for k = 0, 2 do
					task.delay(k * 0.12, function()
						if tr.Parent then
							ring(tr.Position - Vector3.new(0, 2, 0), 5, GREEN, 0.45, 0.25)
						end
					end)
				end
			end
		elseif phase == "Slam" and tr then
			TuskVFX.CreateImpactStar(tr.Position - Vector3.new(0, 2, 0), { Size = 4.5, Rays = 10, Color = GREEN, Color2 = PALE, Duration = 0.2 })
			ring(tr.Position - Vector3.new(0, 2.6, 0), 9, GREEN_LIGHT, 0.4, 0.4)
			VFXLib.burst(tr.Position - Vector3.new(0, 2.5, 0), { Count = 12, Color = Color3.fromRGB(200, 180, 140), Speed = 14, Lifetime = 0.4 })
			if isLocalTarget(target) or isMe(character) then
				CameraFX.shake(0.6, 0.25)
			end
		end
	elseif move == "Repel" and phase == "Pull" and typeof(data.Position) == "Vector3" then
		if character then
			TuskAnimation.play(character, "PUExtract")
			label(character:FindFirstChild("Head"), "CENTER OF GRAVITY", GREEN, 1.0, 230)
		end
		-- Rings closing in, and streaks of dust falling toward C-Moon.
		local c, r, time = data.Position, data.Radius or 26, data.Time or 0.7
		for k = 0, 2 do
			task.delay(k * time / 3, function()
				local segs = {}
				for s = 1, 16 do
					segs[s] = VFXLib.part({ Size = Vector3.new(0.4, 0.4, 1), Color = k % 2 == 0 and GREEN or GREEN_LIGHT, Material = Enum.Material.Neon, Transparency = 0.2 })
				end
				VFXLib.animate(time * 0.7, function(a)
					local rr = r * (1 - a * 0.9)
					for s, p in ipairs(segs) do
						local a0, a1 = s / 16 * math.pi * 2 + a * 2, (s + 1) / 16 * math.pi * 2 + a * 2
						local p0 = c + Vector3.new(math.cos(a0) * rr, -1.5, math.sin(a0) * rr)
						local p1 = c + Vector3.new(math.cos(a1) * rr, -1.5, math.sin(a1) * rr)
						p.Size = Vector3.new(0.4, 0.4, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = 0.2 + 0.6 * a
					end
				end, function()
					for _, p in ipairs(segs) do
						p:Destroy()
					end
				end)
			end)
		end
		for k = 1, 14 do
			local a0 = k / 14 * math.pi * 2
			local from = c + Vector3.new(math.cos(a0) * r, (k % 3) * 1.5 - 1, math.sin(a0) * r)
			local streak = VFXLib.part({ Size = Vector3.new(0.15, 0.15, 3), Color = Color3.fromRGB(210, 190, 150), Material = Enum.Material.Neon, Transparency = 0.3 })
			VFXLib.animate(time, function(a)
				local p = from:Lerp(c, a * a)
				streak.CFrame = CFrame.lookAt(p, c)
				streak.Transparency = 0.3 + 0.7 * a
			end, function()
				streak:Destroy()
			end)
		end
	elseif move == "Repel" and phase == "Burst" and typeof(data.Position) == "Vector3" then
		if character then
			TuskAnimation.play(character, "PUFog")
			label(character:FindFirstChild("Head"), "CENTER OF GRAVITY", GREEN, 1.0, 230)
		end
		ring(data.Position - Vector3.new(0, 2.5, 0), data.Radius or 18, GREEN, 0.45, 0.5)
		ring(data.Position, (data.Radius or 18) * 0.7, GREEN_LIGHT, 0.35)
		VFXLib.burst(data.Position, { Count = 20, Color = GREEN_LIGHT, Speed = 22, Lifetime = 0.4 })
		CameraFX.shakeAt(data.Position, 0.6, 50)
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "PUExtract")
		if isMe(character) then
			ultCutscene(character, data.Windup or 0.8)
		else
			label(character:FindFirstChild("Head"), "C-MOON!!", GREEN, 1.2, 260)
		end
	elseif data.Phase == "Rise" then
		if not isMe(character) and typeof(data.Position) == "Vector3" then
			local me = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if me and (me.Position - data.Position).Magnitude < 150 then
				crescent(data.Position, (data.Time or 1.8) + 1)
			end
		end
		local me = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if me and typeof(data.Position) == "Vector3" and (me.Position - data.Position).Magnitude < 120 then
			gravityView(Vector3.new(0, 1, 0), (data.Time or 1.8) + 0.6)
		end
		for _, t in ipairs(data.Targets or {}) do
			if typeof(t) == "Instance" then
				label(t:FindFirstChild("Head"), "GRAVITY ↑", GREEN_LIGHT, data.Time or 1.8, 200)
			end
		end
		if typeof(data.Position) == "Vector3" then
			ring(data.Position - Vector3.new(0, 2.5, 0), 40, GREEN, 0.8, 0.6)
		end
	elseif data.Phase == "Slam" then
		for _, tt in ipairs(data.Targets or {}) do
			local tr = typeof(tt) == "Instance" and tt:FindFirstChild("HumanoidRootPart")
			if tr then
				-- A crater where they land.
				for k = 0, 1 do
					ring(tr.Position - Vector3.new(0, 2.6, 0), 10 + k * 4, k == 0 and GREEN_LIGHT or GREEN, 0.5 + k * 0.2, 0.5)
				end
				VFXLib.burst(tr.Position - Vector3.new(0, 2.5, 0), { Count = 18, Color = Color3.fromRGB(200, 180, 140), Speed = 18, Lifetime = 0.6, Acceleration = Vector3.new(0, -40, 0) })
			end
		end
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 6, Rays = 12, Color = GREEN, Color2 = PALE, Duration = 0.25 })
				ring(tr.Position - Vector3.new(0, 2.5, 0), 6, GREEN_LIGHT, 0.4)
				if isLocalTarget(t) then
					CameraFX.impactFrame(GREEN_LIGHT)
					CameraFX.shake(1, 0.4)
				end
			end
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

function CMoonVFX.handle(name, data)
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

local worldHooked = false
local function hookWorld()
	if worldHooked then
		return
	end
	worldHooked = true
	local ok, WorldFX = pcall(Net.get, "WorldFX")
	if ok and WorldFX then
		WorldFX.OnClientEvent:Connect(onWorld)
	end
end
CMoonVFX.onWorld = onWorld

local slowTimer = 0
function CMoonVFX.step(dt)
	dt = dt or 1 / 60
	hookWorld()
	stepPilot(dt)
	stepWallWalk(dt)
	stepMyGravity()
	stepInsideOut()
	if menu and (myAct() ~= ACT or os.clock() - menu.Opened > 6) then
		closeMenu()
	end
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepBinding()
		stepBabies()
		stepTethers()
	end
end

return CMoonVFX
```
