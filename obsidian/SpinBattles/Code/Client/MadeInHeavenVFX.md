---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# MadeInHeavenVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `MadeInHeavenVFX` (capitals matter) |

**What it does:** Client side of MADE IN HEAVEN and THE WAY TO HEAVEN (HeavenService). THE WAY (while you're C-Moon): your GRAVITY POINT is marked for you only: a tall green-white beam with rings spiralling up it, and "THE NEW MOON · 240m" over it; its "hold E" prompt only shows for you saying the words: each of the FOURTEEN WORDS appears big on your screen ("7 / 14"), a spiral of light winding up round you. Anyone near sees the words over your head. A hit breaks them: "THE WORDS WERE BROKEN" the fourteenth word: THE CUTSCENE (for you; TuskConfig.Cutscenes.MadeInHeaven): 1. low, looking up: arms raised, the sky darkens, a pale new moon 2. C-Moon behind you spins and cracks with white light 3. a whiteout, and MADE IN HEAVEN gallops out of the light 4. wide and low: it rears behind you; the sun begins to race. "MADE IN HEAVEN" MADE IN HEAVEN (Act 38): the centaur floats behind him; white speed lines when he runs COMBO: white-and-cyan blurs; SPEED BLITZ: a trail of afterimages; ACCELERATED KNIVES: knives that streak in faster and faster; TIME ACCELERATION: a clock ring round him and speed lines UNIVERSE RESET (ultimate): A CUTSCENE for him (TuskConfig.Cutscenes.MadeInHeavenUlt): the speed dial's needle spinning, the sun racing across the sky, day and night flickering, "UNIVERSE RESET". Everyone near sees the sky race day-night-day; then a white flash: "THE UNIVERSE HAS RESET"

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **MadeInHeavenVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.MadeInHeavenVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.MadeInHeavenVFX)

	Client side of MADE IN HEAVEN and THE WAY TO HEAVEN (HeavenService).
	THE WAY (while you're C-Moon):
	  * your GRAVITY POINT is marked for you only: a tall green-white beam
	    with rings spiralling up it, and "THE NEW MOON · 240m" over it; its
	    "hold E" prompt only shows for you
	  * saying the words: each of the FOURTEEN WORDS appears big on your
	    screen ("7 / 14"), a spiral of light winding up round you. Anyone
	    near sees the words over your head. A hit breaks them: "THE WORDS
	    WERE BROKEN"
	  * the fourteenth word: THE CUTSCENE (for you;
	    TuskConfig.Cutscenes.MadeInHeaven):
	      1. low, looking up: arms raised, the sky darkens, a pale new moon
	      2. C-Moon behind you spins and cracks with white light
	      3. a whiteout, and MADE IN HEAVEN gallops out of the light
	      4. wide and low: it rears behind you; the sun begins to race.
	         "MADE IN HEAVEN"
	MADE IN HEAVEN (Act 38):
	  * the centaur floats behind him; white speed lines when he runs
	  * COMBO: white-and-cyan blurs; SPEED BLITZ: a trail of afterimages;
	    ACCELERATED KNIVES: knives that streak in faster and faster;
	    TIME ACCELERATION: a clock ring round him and speed lines
	  * UNIVERSE RESET (ultimate): A CUTSCENE for him
	    (TuskConfig.Cutscenes.MadeInHeavenUlt): the speed dial's needle
	    spinning, the sun racing across the sky, day and night flickering,
	    "UNIVERSE RESET". Everyone near sees the sky race day-night-day;
	    then a white flash: "THE UNIVERSE HAS RESET"
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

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
local MadeInHeavenStand = require(script.Parent.MadeInHeavenStand)

local MadeInHeavenVFX = {}
local ACT, CMOON = 38, 37
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, MadeInHeavenStand.build, { Aura = MadeInHeavenStand.Aura, AuraLight = MadeInHeavenStand.AuraLight, Offset = MadeInHeavenStand.Offset })

local WHITE = Color3.fromRGB(250, 248, 240)
local CYAN = Color3.fromRGB(110, 220, 235)
local GREEN = Color3.fromRGB(150, 230, 120)
local GOLD = Color3.fromRGB(250, 220, 140)

local stanced = {}
local lastUltCut

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function myAct()
	local c = localPlayer and localPlayer.Character
	return c and c:GetAttribute("TuskAct")
end

local function nearMe(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and typeof(pos) == "Vector3" and (r.Position - pos).Magnitude <= range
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

local screens = {} -- [name] = the ScreenGui showing now
local function screenText(name, text, sub, color, time, y)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local old = screens[name]
	if old and old.Parent then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	screens[name] = gui
	gui.Name = name
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 32
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, y or 0.3)
	t.Size = UDim2.fromScale(0.75, 0.09)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.15
	t.Parent = gui
	local s = t:Clone()
	s.Position = UDim2.fromScale(0.5, (y or 0.3) + 0.07)
	s.Size = UDim2.fromScale(0.5, 0.035)
	s.Text = sub or ""
	s.TextColor3 = WHITE
	s.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time or 1, function(a)
		local f = a > 0.75 and (a - 0.75) / 0.25 or 0
		local pop = a < 0.12 and (1 - a / 0.12) * 0.15 or 0
		t.Size = UDim2.fromScale(0.75 * (1 + pop), 0.09 * (1 + pop))
		t.TextTransparency = f
		t.TextStrokeTransparency = 0.15 + 0.85 * f
		s.TextTransparency = f
		s.TextStrokeTransparency = 0.15 + 0.85 * f
	end, function()
		gui:Destroy()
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

-- A spiral of light winding up round a point.
local function spiral(center, radius, height, time, color)
	local n = 24
	local parts = {}
	for k = 1, n do
		parts[k] = VFXLib.part({ Size = Vector3.new(0.35, 0.35, 0.35), Color = color or WHITE, Material = Enum.Material.Neon, Transparency = 1 })
	end
	VFXLib.animate(time, function(a)
		for k, p in ipairs(parts) do
			local t = k / n
			local ang = t * math.pi * 6 + a * 8
			local y = t * height * math.min(1, a * 2)
			p.CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * radius * (1 - t * 0.4), y, math.sin(ang) * radius * (1 - t * 0.4)))
			p.Transparency = math.min(1, 0.2 + (a > 0.85 and (a - 0.85) / 0.15 or 0) + (t > math.min(1, a * 2) and 1 or 0))
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

local function afterimages(from, to, count, color)
	for k = 0, count - 1 do
		local p = from:Lerp(to, k / math.max(1, count - 1))
		local g = VFXLib.part({ Size = Vector3.new(2, 4.6, 1), CFrame = CFrame.lookAt(p, p + (to - from)), Color = color or WHITE, Transparency = 0.45 })
		task.delay(k * 0.015, function()
			VFXLib.animate(0.4, function(t)
				g.Transparency = 0.45 + 0.55 * t
			end, function()
				g:Destroy()
			end)
		end)
	end
end

-- The sky racing: day, night, day... (put back after).
local function timeLapse(time, turns)
	local lighting = game:GetService("Lighting")
	local start = lighting.ClockTime
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "MIHTimeLapse"
	cc.Parent = lighting
	VFXLib.animate(time, function(a)
		local ok = pcall(function()
			lighting.ClockTime = (start + a * a * 24 * (turns or 4)) % 24
		end)
		local _ = ok
		cc.Contrast = 0.15 * math.sin(a * math.pi)
		cc.Brightness = 0.05 * math.sin(a * 60) * math.sin(a * math.pi)
	end, function()
		pcall(function()
			lighting.ClockTime = start
		end)
		cc:Destroy()
	end)
end

local function whiteout(time)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "MIHWhiteout"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 40
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = WHITE
	f.Parent = gui
	gui.Parent = pg
	VFXLib.animate(time, function(a)
		f.BackgroundTransparency = a < 0.2 and 1 - a / 0.2 or (a - 0.2) / 0.8
	end, function()
		gui:Destroy()
	end)
end

local function knife(from, to, time)
	local blade = VFXLib.part({ Size = Vector3.new(0.12, 0.12, 1.2), Color = Color3.fromRGB(220, 226, 236), Material = Enum.Material.Metal, Transparency = 0 })
	local streak = VFXLib.part({ Size = Vector3.new(0.08, 0.08, 3), Color = CYAN, Material = Enum.Material.Neon, Transparency = 0.4 })
	local function get(v)
		return type(v) == "function" and v() or v
	end
	local last
	VFXLib.animate(time, function(a)
		local p1 = get(to) or last
		if not p1 then
			return
		end
		last = p1
		local e = a * a -- it speeds up as it flies
		local p = from:Lerp(p1, e)
		local dir = (p1 - from).Magnitude > 0.01 and (p1 - from).Unit or Vector3.new(0, 0, -1)
		blade.CFrame = CFrame.lookAt(p, p + dir)
		streak.CFrame = CFrame.lookAt(p - dir * 1.8, p)
		streak.Size = Vector3.new(0.08, 0.08, 1 + 4 * a)
	end, function()
		blade:Destroy()
		streak:Destroy()
	end)
end

local function hideStand(character, on)
	local stand = TuskStand.get(character)
	if stand and stand.Model then
		for _, d in ipairs(stand.Model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = on and 1 or 0
			end
		end
	end
end

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN: the point (for you), the words, the cutscene
---------------------------------------------------------------------------
local beacon -- { Beam, Rings, Gui, At }

local function clearBeacon()
	if beacon then
		beacon.Beam:Destroy()
		for _, r in ipairs(beacon.Rings) do
			r:Destroy()
		end
		beacon.Anchor:Destroy()
		beacon = nil
	end
end

local function stepBeacon()
	local character = localPlayer and localPlayer.Character
	local at = character and myAct() == CMOON and character:GetAttribute("NewMoonPoint")
	if typeof(at) ~= "Vector3" then
		clearBeacon()
	elseif not beacon or beacon.At ~= at then
		clearBeacon()
		local beam = VFXLib.part({ Size = Vector3.new(1.2, 400, 1.2), CFrame = CFrame.new(at + Vector3.new(0, 200, 0)), Color = GREEN, Material = Enum.Material.Neon, Transparency = 0.35 })
		local rings = {}
		for k = 1, 6 do
			rings[k] = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 6, 6), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.4 })
			rings[k].Shape = Enum.PartType.Cylinder
		end
		local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at + Vector3.new(0, 8, 0)), Transparency = 1 })
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(260, 46)
		bb.AlwaysOnTop = true
		bb.Adornee = anchor
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.TextColor3 = GREEN
		t.TextStrokeTransparency = 0.2
		t.Text = "THE NEW MOON"
		t.Parent = bb
		bb.Parent = anchor
		beacon = { Beam = beam, Rings = rings, Anchor = anchor, Text = t, At = at }
	end
	if beacon then
		for k, r in ipairs(beacon.Rings) do
			local y = ((os.clock() * 6 + k * 8) % 48)
			r.CFrame = CFrame.new(beacon.At + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			r.Transparency = 0.3 + y / 48 * 0.7
		end
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			beacon.Text.Text = string.format("THE NEW MOON · %dm", math.floor((root.Position - beacon.At).Magnitude + 0.5))
		end
	end
end

-- Only your own point's prompt shows, and only while you're C-Moon.
local function stepPrompts()
	for _, part in ipairs(CollectionService:GetTagged("NewMoonPoint")) do
		local mine = part:GetAttribute("OwnerId") == (localPlayer and localPlayer.UserId) and myAct() == CMOON
		for _, d in ipairs(part:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				d.Enabled = mine
			end
		end
	end
end

local function ascensionCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.MadeInHeaven == false then
		return false
	end
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	local total = data.Time or 7.5
	local T = { total * 0.24, total * 0.22, total * 0.24, total * 0.3 }
	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
	local right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z).Unit
	local feet = root.Position - Vector3.new(0, 2.9, 0)
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "MIHCutscene"
	look.Parent = game:GetService("Lighting")
	local moon = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(30, 30, 30), CFrame = CFrame.new(root.Position + fwd * 160 + Vector3.new(0, 120, 0)), Color = Color3.fromRGB(230, 240, 220), Material = Enum.Material.Neon, Transparency = 1 })
	moon.Shape = Enum.PartType.Ball
	local props = {}
	local function cleanup()
		look:Destroy()
		moon:Destroy()
		for _, m in ipairs(props) do
			m:Destroy()
		end
		hideStand(character, false)
	end
	local ok = Cutscenes.play({
		-- 1. Low, looking up past him: the sky darkens, a pale new moon.
		{ From = CFrame.lookAt(feet + fwd * 6 + right * 2 + Vector3.new(0, 0.6, 0), root.Position + Vector3.new(0, 3, 0) - fwd * 8), To = CFrame.lookAt(feet + fwd * 7 + right * 2.4 + Vector3.new(0, 0.4, 0), root.Position + Vector3.new(0, 10, 0) - fwd * 10), Time = T[1], FOV = { 60, 70 } },
		-- 2. C-Moon behind him spins and cracks with light.
		{ From = CFrame.lookAt(root.Position - fwd * 1 + right * 4 + Vector3.new(0, 3, 0), root.Position - fwd * 2.8 + Vector3.new(0, 3.2, 0)), To = CFrame.lookAt(root.Position - fwd * 0.5 + right * 3.2 + Vector3.new(0, 3.4, 0), root.Position - fwd * 2.8 + Vector3.new(0, 3.6, 0)), Time = T[2], FOV = { 46, 40 } },
		-- 3. A whiteout: Made in Heaven gallops out of the light.
		{ From = CFrame.lookAt(root.Position + fwd * 5 + Vector3.new(0, 1.5, 0), root.Position - fwd * 30 + Vector3.new(0, 2, 0)), To = CFrame.lookAt(root.Position + fwd * 5.5 + Vector3.new(0, 1.2, 0), root.Position - fwd * 10 + Vector3.new(0, 2.5, 0)), Time = T[3], FOV = { 50, 56 } },
		-- 4. Wide and low: it rears behind him; the sun begins to race.
		{ From = CFrame.lookAt(root.Position + fwd * 10 - right * 3 - Vector3.new(0, 2, 0), root.Position + Vector3.new(0, 4, 0)), To = CFrame.lookAt(root.Position + fwd * 12 - right * 3.5 - Vector3.new(0, 2.3, 0), root.Position + Vector3.new(0, 5.5, 0)), Time = T[4], FOV = { 55, 64 }, Title = "MADE IN HEAVEN", Subtitle = "TIME ACCELERATES", Color = CYAN },
	}, { Priority = 3, Skippable = true, OnEnd = cleanup })
	if not ok then
		cleanup()
		return false
	end
	local t0 = 0
	-- 1: dark sky, the new moon, a spiral of light.
	TuskAnimation.play(character, "PUExtract")
	VFXLib.animate(T[1], function(a)
		look.Brightness = -0.15 * a
		look.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(190, 210, 240), a)
		moon.Transparency = 1 - 0.9 * a
	end)
	spiral(feet, 4, 14, T[1] + T[2], WHITE)
	t0 = t0 + T[1]
	-- 2: C-Moon spins and cracks.
	task.delay(t0, function()
		local ok2, cm = pcall(TuskStandModels.build, CMOON, 1)
		hideStand(character, true)
		if ok2 and cm then
			cm.Parent = VFXLib.Folder
			table.insert(props, cm)
			local base = root.CFrame * CFrame.new(0, 0.8, 2.8)
			VFXLib.animate(T[2], function(a)
				if cm.PrimaryPart then
					cm:PivotTo(base * CFrame.Angles(0, a * a * 12, 0))
				end
			end)
		end
		for k = 1, 10 do
			task.delay(k * T[2] / 10, function()
				local p = (root.CFrame * CFrame.new((math.random() - 0.5) * 2, 1 + math.random() * 3, 2.8)).Position
				local crack = VFXLib.part({ Size = Vector3.new(0.08, 0.8 + math.random(), 0.08), CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.random() * 3), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0 })
				VFXLib.animate(T[2] - k * T[2] / 10 + 0.2, function(a)
					crack.Transparency = a * 0.5
				end, function()
					crack:Destroy()
				end)
			end)
		end
		CameraFX.shake(0.5, T[2])
	end)
	t0 = t0 + T[2]
	-- 3: whiteout; Made in Heaven gallops in from the light.
	task.delay(t0, function()
		whiteout(T[3] * 0.8)
		for _, m in ipairs(props) do
			m:Destroy()
		end
		props = {}
		local ok3, mih = pcall(TuskStandModels.build, ACT, 1)
		if ok3 and mih then
			mih.Parent = VFXLib.Folder
			table.insert(props, mih)
			local from = root.Position - fwd * 34 + Vector3.new(0, 1.5, 0)
			local to = root.Position - fwd * 3 + right * 1.5 + Vector3.new(0, 1.5, 0)
			VFXLib.animate(T[3] + T[4], function(a)
				if not mih.PrimaryPart then
					return
				end
				local k = math.min(1, a * (T[3] + T[4]) / T[3])
				local p = from:Lerp(to, 1 - (1 - k) * (1 - k))
				local rear = k >= 1 and math.sin(math.min(1, (a * (T[3] + T[4]) - T[3]) / 0.6) * math.pi) * 0.4 or 0
				local gallop = k < 1 and math.sin(a * 60) * 0.25 or 0
				mih:PivotTo(CFrame.lookAt(p + Vector3.new(0, gallop, 0), p + fwd) * CFrame.Angles(rear, 0, 0))
			end)
		end
		look.Brightness = 0.05
		look.TintColor = Color3.fromRGB(240, 250, 255)
	end)
	t0 = t0 + T[3]
	-- 4: the sun begins to race; rings of light.
	task.delay(t0, function()
		CameraFX.impactFrame(WHITE)
		timeLapse(T[4], 1.5)
		ring(feet + Vector3.new(0, 0.2, 0), 14, CYAN, 0.8, 0.5)
		task.delay(0.4, function()
			ring(feet + Vector3.new(0, 0.2, 0), 20, WHITE, 0.8, 0.4)
		end)
	end)
	return true
end
MadeInHeavenVFX.ascensionCutscene = ascensionCutscene

local function onWorld(kind, data)
	if kind ~= "Heaven" or typeof(data) ~= "table" then
		return
	end
	local character = data.Character
	if data.Phase == "Begin" and isMe(character) then
		screenText("MIHWords", "SAY THE FOURTEEN WORDS", "Stand still. If you're hit, the words break.", GREEN, 1.4, 0.3)
	elseif data.Phase == "Word" and typeof(character) == "Instance" then
		local root = Common.rootOf(character)
		if isMe(character) then
			screenText("MIHWords", tostring(data.Word), string.format("%d / %d", data.Index or 0, data.Count or 14), data.Index == data.Count and CYAN or WHITE, 0.9, 0.3)
		elseif root and nearMe(root.Position, 90) then
			label(character:FindFirstChild("Head"), tostring(data.Word), WHITE, 0.9, 220, Vector3.new(0, 3.5, 0))
		end
		if root then
			spiral(root.Position - Vector3.new(0, 2.9, 0), 3.5, 4 + (data.Index or 1) * 0.7, 0.9, (data.Index or 0) % 2 == 0 and GREEN or WHITE)
		end
	elseif data.Phase == "Broken" and isMe(character) then
		screenText("MIHWords", "THE WORDS WERE BROKEN", data.Reason == "Hit" and "You were hit. Say them again." or (data.Reason == "Moved" and "You stepped off the point. Say them again." or "Say them again."), Color3.fromRGB(240, 90, 90), 2.2, 0.3)
	elseif data.Phase == "Ascend" then
		if isMe(character) then
			if not ascensionCutscene(data) then
				screenText("MIHWords", "MADE IN HEAVEN", "Time accelerates", CYAN, 3, 0.3)
			end
		elseif nearMe(data.Position, 200) then
			local p = data.Position
			local pillar = VFXLib.part({ Size = Vector3.new(6, 300, 6), CFrame = CFrame.new(p + Vector3.new(0, 150, 0)), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.3 })
			VFXLib.animate(data.Time or 7.5, function(a)
				pillar.Transparency = 0.3 + 0.7 * a
			end, function()
				pillar:Destroy()
			end)
		end
	elseif data.Phase == "Awakened" and not isMe(character) and myAct() then
		screenText("MIHNews", string.upper(tostring(data.Name or "SOMEONE")) .. "'S STAND BECAME MADE IN HEAVEN", "Time is accelerating", CYAN, 3.5, 0.18)
	end
end
MadeInHeavenVFX.onWorld = onWorld

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
-- The sun streaking across the sky, leaving a trail (faster and faster).
local function sunStreak(center, time)
	local trail = {}
	local sun = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(16, 16, 16), Color = Color3.fromRGB(255, 240, 180), Material = Enum.Material.Neon, Transparency = 0 })
	sun.Shape = Enum.PartType.Ball
	local laps = 3
	local last
	VFXLib.animate(time, function(a)
		local ang = (a * a) * laps * math.pi * 2
		local p = center + Vector3.new(math.cos(ang) * 220, 120 + math.sin(ang) * 90, math.sin(ang) * 60 - 150)
		sun.CFrame = CFrame.new(p)
		if last and (p - last).Magnitude > 4 then
			local seg = VFXLib.part({ Size = Vector3.new(6, 6, (p - last).Magnitude), CFrame = CFrame.lookAt((p + last) / 2, p), Color = Color3.fromRGB(255, 220, 140), Material = Enum.Material.Neon, Transparency = 0.3 })
			table.insert(trail, seg)
			VFXLib.animate(0.6, function(b)
				seg.Transparency = 0.3 + 0.7 * b
			end, function()
				seg:Destroy()
			end)
		end
		last = p
	end, function()
		sun:Destroy()
	end)
end

-- Stars wheeling round the sky, then spiralling into one white point.
local function galaxy(center, time, collapseFrom)
	local stars = {}
	for k = 1, 60 do
		local s = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Color = k % 5 == 0 and CYAN or WHITE, Material = Enum.Material.Neon, Transparency = 1 })
		s.Shape = Enum.PartType.Ball
		stars[k] = { Part = s, R = 60 + (k % 12) * 14, A = k * 2.4, Y = 70 + (k % 7) * 18 }
	end
	VFXLib.animate(time, function(a)
		local collapse = a > collapseFrom and (a - collapseFrom) / (1 - collapseFrom) or 0
		for _, st in ipairs(stars) do
			local r = st.R * (1 - collapse * collapse)
			local ang = st.A + a * 6 + collapse * 8
			st.Part.CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * r, st.Y * (1 - collapse * 0.6), math.sin(ang) * r))
			st.Part.Transparency = math.min(1, 1 - math.min(1, a * 4) + collapse * 0.2)
		end
	end, function()
		for _, st in ipairs(stars) do
			st.Part:Destroy()
		end
	end)
end

-- Made in Heaven's afterimages racing round everyone it's holding.
local function raceRing(center, radius, time)
	local n = 0
	local step = 0.035
	local count = math.floor(time / step)
	for k = 1, count do
		task.delay(k * step, function()
			n = n + 1
			local ang = k * 0.55
			local p = center + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius)
			local g = VFXLib.part({ Size = Vector3.new(2.4, 5, 4), CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, math.cos(ang))), Color = k % 3 == 0 and CYAN or WHITE, Material = Enum.Material.Neon, Transparency = 0.45 })
			VFXLib.animate(0.35, function(b)
				g.Transparency = 0.45 + 0.55 * b
			end, function()
				g:Destroy()
			end)
		end)
	end
end

local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.MadeInHeavenUlt == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local function dialPos()
		local d = stand and stand.Model and stand.Model:FindFirstChild("GaugeFace", true)
		return d and d.Position or (root.CFrame * CFrame.new(2.4, 2.6, 3)).Position
	end
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local fwd = root.CFrame.LookVector
	local right = root.CFrame.RightVector
	local centre = root.Position
	local T = { time * 0.18, time * 0.18, time * 0.22, time * 0.22, time * 0.2 }
	local ok = Cutscenes.play({
		-- 1. Pucci, close: "Made in Heaven!"
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 3 + right * 0.8, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.2 + right * 0.6, h) or nil
		end, Time = T[1], FOV = { 44, 36 }, Title = "MADE IN HEAVEN", Color = CYAN },
		-- 2. The speed dial: the needle spinning up.
		{ From = function()
			local d = dialPos()
			return root.Parent and CFrame.lookAt(d + fwd * 2.4 + Vector3.new(0, 0.3, 0), d) or nil
		end, To = function()
			local d = dialPos()
			return root.Parent and CFrame.lookAt(d + fwd * 1.5 + Vector3.new(0, 0.2, 0), d) or nil
		end, Time = T[2], FOV = { 44, 32 } },
		-- 3. Looking up: the sun races round the sky, faster and faster.
		{ From = CFrame.lookAt(centre + Vector3.new(0, 1, 0), centre + Vector3.new(0, 120, -150)), To = CFrame.lookAt(centre + Vector3.new(0, 1.5, 0), centre + Vector3.new(0, 140, -110)), Time = T[3], FOV = { 75, 85 } },
		-- 4. Wide round him: everyone frozen, Made in Heaven a blur racing round them.
		{ From = CFrame.lookAt(centre + fwd * 26 + right * 10 + Vector3.new(0, 10, 0), centre), To = CFrame.lookAt(centre - fwd * 4 + right * 28 + Vector3.new(0, 14, 0), centre), Time = T[4], FOV = { 60, 66 } },
		-- 5. The end of the universe: the stars spiral in to a white point.
		{ From = CFrame.lookAt(centre + Vector3.new(0, 2, 0), centre + Vector3.new(0, 90, 1)), To = CFrame.lookAt(centre + Vector3.new(0, 4, 0), centre + Vector3.new(0, 60, 1)), Time = T[5], FOV = { 80, 50 }, Title = "UNIVERSE RESET", Subtitle = "TIME HAS REACHED ITS END", Color = CYAN },
	}, { Priority = 2, Skippable = true })
	if not ok then
		return false
	end
	-- 2: the needle (a local one over the dial), spinning up.
	task.delay(T[1], function()
		local needle = VFXLib.part({ Size = Vector3.new(0.05, 0.32, 0.04), Color = Color3.fromRGB(240, 60, 60), Material = Enum.Material.Neon, Transparency = 0 })
		local spin = 0
		VFXLib.animate(T[2] + 0.1, function(a)
			spin = spin + a * 1.4
			local d = dialPos()
			needle.CFrame = CFrame.lookAt(d + fwd * 0.12, d + fwd) * CFrame.Angles(0, 0, spin) * CFrame.new(0, 0.12, 0)
		end, function()
			needle:Destroy()
		end)
	end)
	-- 3: the sun streaking; stars come out behind it.
	task.delay(T[1] + T[2], function()
		sunStreak(centre, T[3] + T[4])
	end)
	galaxy(centre, time + 0.3, (T[1] + T[2] + T[3] + T[4]) / (time + 0.3))
	-- 4: afterimages racing round everyone.
	task.delay(T[1] + T[2] + T[3], function()
		raceRing(centre, 14, T[4])
		raceRing(centre, 22, T[4])
	end)
	-- 5: the whiteout as everything collapses.
	task.delay(T[1] + T[2] + T[3] + T[4] + T[5] * 0.5, function()
		whiteout(T[5] * 0.5 + 0.8)
	end)
	return true
end
MadeInHeavenVFX.ultCutscene = ultCutscene

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.75, 0.7, 0.85) * size, Color = WHITE, Transparency = 0.1 })
	local s = VFXLib.part({ Size = Vector3.new(0.3, 0.3, 2.4) * size, Color = CYAN, Material = Enum.Material.Neon, Transparency = 0.5 })
	VFXLib.animate(0.13, function(a)
		local p = from + dir * (a * 3.4)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		s.CFrame = cf * CFrame.new(0, 0, 1.4 * size)
		f.Transparency = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		s.Transparency = 0.5 + 0.5 * a
	end, function()
		f:Destroy()
		s:Destroy()
	end)
end

local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	TuskAnimation.play(character, "PU_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 1.2, -3.6), Duration = 0.22 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.2 + index * 0.05)
	for k = 0, 1 do
		fist((root.CFrame * CFrame.new((index + k) % 2 == 0 and -0.6 or 0.6, 0.7 + k * 0.3, -1.8)).Position, root.CFrame.LookVector, index == 4 and 1.5 or 1)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Blitz" and phase == "Streak" and data.From and data.To then
		afterimages(data.From, data.To, 10, WHITE)
		afterimages(data.From + Vector3.new(0, 0.2, 0), data.To, 5, CYAN)
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = CYAN, Color2 = WHITE, Duration = 0.16 })
			end
		end
		if isMe(character) then
			CameraFX.impactFrame(pal.Light)
		end
	elseif move == "Knives" and phase == "Throw" and character and root then
		TuskAnimation.play(character, "PUReach")
		local target = typeof(data.Target) == "Instance" and data.Target or nil
		local count = data.Count or 8
		for k = 1, count do
			task.delay((data.Windup or 0.2) + k * 0.05, function()
				local from = (root.CFrame * CFrame.new((k - count / 2) * 0.35, 1 + (k % 3) * 0.3, -1.4)).Position
				if target then
					knife(from, function()
						local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
						return tr and tr.Position
					end, 0.12)
				else
					knife(from, from + (data.Direction or root.CFrame.LookVector) * 50, 0.2)
				end
			end)
		end
		label(character:FindFirstChild("Head"), "ACCELERATED KNIVES", CYAN, 0.9, 220)
	elseif move == "Accel" and phase == "On" and character and root then
		TuskAnimation.play(character, "PUFog")
		label(character:FindFirstChild("Head"), "TIME ACCELERATION", CYAN, 1.2, 240)
		local time = data.Time or 6
		-- A clock ring round his feet, its hand sweeping, and speed lines.
		local rim = {}
		for k = 1, 12 do
			rim[k] = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 1.1), Color = k % 3 == 0 and WHITE or CYAN, Material = Enum.Material.Neon, Transparency = 0.3 })
		end
		local hand = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 2.6), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.2 })
		local nextLine = 0
		VFXLib.animate(time, function(a)
			local r = Common.rootOf(character)
			if not r then
				return
			end
			local c = r.Position - Vector3.new(0, 2.8, 0)
			local fade = a > 0.9 and (a - 0.9) / 0.1 or 0
			for k, p in ipairs(rim) do
				local a0, a1 = k / 12 * math.pi * 2, (k + 1) / 12 * math.pi * 2
				local p0 = c + Vector3.new(math.cos(a0) * 3, 0, math.sin(a0) * 3)
				local p1 = c + Vector3.new(math.cos(a1) * 3, 0, math.sin(a1) * 3)
				p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				p.Transparency = 0.3 + 0.7 * fade
			end
			local ha = a * time * 6
			hand.CFrame = CFrame.lookAt(c, c + Vector3.new(math.cos(ha), 0, math.sin(ha))) * CFrame.new(0, 0, -1.3)
			hand.Transparency = 0.2 + 0.8 * fade
			if os.clock() >= nextLine then
				nextLine = os.clock() + 0.05
				local p = r.Position + Vector3.new((math.random() - 0.5) * 3, (math.random() - 0.5) * 4, (math.random() - 0.5) * 3)
				local line = VFXLib.part({ Size = Vector3.new(0.06, 0.06, 3), CFrame = CFrame.lookAt(p, p - r.CFrame.LookVector), Color = WHITE, Material = Enum.Material.Neon, Transparency = 0.4 })
				VFXLib.animate(0.25, function(b)
					line.Transparency = 0.4 + 0.6 * b
				end, function()
					line:Destroy()
				end)
			end
		end, function()
			for _, p in ipairs(rim) do
				p:Destroy()
			end
			hand:Destroy()
		end)
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Accelerate" and character and root then
		TuskAnimation.play(character, "PUExtract")
		local time = data.Windup or 3
		if isMe(character) then
			ultCutscene(character, time)
		else
			label(character:FindFirstChild("Head"), "MADE IN HEAVEN!!", CYAN, 1.4, 280)
		end
		-- Everyone near: the sky races day-night-day.
		if isMe(character) or nearMe(data.Position, (data.Radius or 60) + 40) then
			timeLapse(time, 5)
		end
		for _, t in ipairs(data.Targets or {}) do
			if typeof(t) == "Instance" then
				label(t:FindFirstChild("Head"), "TIME IS ACCELERATING...", WHITE, time, 230)
			end
		end
	elseif data.Phase == "Reset" then
		local me = localPlayer and localPlayer.Character
		local hitMe = false
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 6, Rays = 12, Color = CYAN, Color2 = WHITE, Duration = 0.25 })
				if t == me then
					hitMe = true
				end
			end
		end
		if isMe(character) or hitMe or nearMe(data.Position, 100) then
			whiteout(1.2)
			screenText("MIHReset", "THE UNIVERSE HAS RESET", nil, CYAN, 2, 0.32)
			CameraFX.shake(0.8, 0.4)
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

function MadeInHeavenVFX.handle(name, data)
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
local slowTimer = 0
function MadeInHeavenVFX.step(dt)
	dt = dt or 1 / 60
	if not worldHooked then
		worldHooked = true
		local ok, WorldFX = pcall(Net.get, "WorldFX")
		if ok and WorldFX then
			WorldFX.OnClientEvent:Connect(onWorld)
		end
	end
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
		stepPrompts()
	end
	stepBeacon()
end

return MadeInHeavenVFX
```
