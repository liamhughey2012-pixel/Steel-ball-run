--[[
	Diavolo_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Diavolo (Part 5): King Crimson.
	Its other half is Diavolo_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Cutscenes = {
	Enabled = true,
	Intro = true, IntroDelay = 2, -- a fly-over of the map when you first spawn (once a session)
	RaceStages = true, -- a sweep over each Steel Ball Run stage start during its countdown
	RaceWinner = true, -- circle the overall winner at the end of the race
	Ultimates = true, -- a quick close-up with your ultimate's name (under a second)
	CorpseComplete = true, -- a golden orbit when you complete the Saint's Corpse
	LoveTrain = true, -- Funny Valentine completing the Saint's Corpse: the parts fly into him, the wall of light comes down, D4C -LOVE TRAIN-
	JohnnyArm = true, -- Johnny taking the Saint's Corpse LEFT ARM: Tusk Act 1's first appearance, out of his palm (the anime clip)
	RaidLineup = true, -- the raid party lineup shots (start and 'The End?')
	RaidVictory = true, -- DIO's death in the raid: the sun rises and he turns to dust
	DevilsPalm = true, -- the Palm's Awakening: a short cinematic for whoever is awakened
	KarsUlt = true, -- Kars: Shining Blade Storm
	UltimateLifeform = true, -- the Red Stone of Aja: Kars becomes the Ultimate Lifeform
	RedStoneBeam = true, -- the Ultimate Lifeform's Red Stone Beam
	BitesTheDustArrow = true, -- the Requiem Arrow pierces Killer Queen: the clock tower, the loop beginning
	BitesTheDustUlt = true, -- Another One Bites the Dust: the morning repeating
	OverHeaven = true, -- DIO reaching Heaven: the corpse parts, the light, The World turning white
	OverHeavenUlt = true, -- The World Over Heaven's ultimate
	StarPlatinumTheWorld = true, -- Jotaro's ultimate: his face, Star Platinum's eyes, the world inverts and a clock's hands stop, everything frozen: "THE WORLD!"
	ZaWarudo = true, -- DIO's ultimate: the same for The World, "ZA WARUDO! TOKI WO TOMARE!"
	RoadRoller = true, -- DIO's road roller: looking up from the ground as it comes down
	KingCrimsonFinisher = true, -- Diavolo's Heart Punch killing someone: King Crimson's fist through them, Epitaph, "HAS FALLEN" (for him and for them)
	KingCrimson = true, -- Diavolo's ultimate: a close-up of King Crimson with Epitaph on its brow, Diavolo behind it, crimson mist
	ChariotRequiem = true, -- Polnareff taking the Requiem Arrow: the arrow pierces Silver Chariot, its armour shatters into shadow, night falls, Requiem rises
	GER = true, -- Giorno taking the Requiem Arrow: Gold Experience is pierced and becomes Gold Experience Requiem
	MadeInHeaven = true, -- C-Moon after the fourteen words: the new moon rises, gravity spirals, MADE IN HEAVEN gallops out of the light
	MadeInHeavenUlt = true, -- Made in Heaven's ultimate: time races to the end of the universe (the sun streaking across the sky), then the reset
	CMoon = true, -- Pucci taking in the GREEN BABY (10 s): it crawls to him, melts into green DNA that winds into his chest, Whitesnake sheds its skin of letters, C-MOON emerges, rocks fall into the sky under a green crescent moon
	CMoonUlt = true, -- C-Moon's ultimate: a short close-up, "NEW MOON"
	Whitesnake = true, -- Pucci's ultimate: Whitesnake close up with the two discs it just pulled out, "DISC EXTRACTION"
	HeavyWeather = true, -- Weather Report's ultimate: the sky darkens, the rainbow arcs over him, "HEAVY WEATHER"
	StoneFree = true, -- Jolyne's ultimate: strings wrapping round her target, Stone Free close up behind her, "ORA ORA ORA"
	GyroEyes = true, -- Gyro taking the Saint's Eyes: kneeling with the eye, the camera down over his hat, the eye in his cheek
}
TuskConfig.Sounds = {
	Rain = "", -- a looping rain sound id (optional)
	Swing = "", -- tusk_swing.ogg
	Hit = "", -- tusk_hit.ogg
	Finisher = "", -- tusk_finisher.ogg
	NailFire = "", -- tusk_nail_fire.ogg
	NailImpact = "", -- tusk_nail_impact.ogg
	ChargeLoop = "", -- tusk_charge_loop.ogg
	ChargeFull = "", -- tusk_charge_full.ogg
	AwakeningBuild = "", -- tusk_awakening_build.ogg
	AwakeningBurst = "", -- tusk_awakening_burst.ogg
	SneakIn = "", -- tusk_sneak_in.ogg
	Burrow = "", -- tusk_burrow.ogg
	Warning = "", -- tusk_warning.ogg
	Emerge = "", -- tusk_emerge.ogg
}
		return TuskConfig
	end)()
	local warned = false
	__withTuskDefaults = function(cfg)
		if type(cfg) ~= "table" then
			return defaults
		end
		for k, v in pairs(defaults) do
			if cfg[k] == nil then
				cfg[k] = v
				if not warned then
					warned = true
					warn("[Spin] ReplicatedStorage.TuskConfig is older than this script (it has no TuskConfig." .. tostring(k) .. "). Using the defaults built into the script for now: replace TuskConfig with the newest version.")
				end
			end
		end
		return cfg
	end
end
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "diavolo" or __expect.Side ~= "client") then
		error("this is the code for Diavolo_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Diavolo_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: DiavoloVFX
-- ======================================================================
__modules["DiavoloVFX"] = function()
--[[
	TuskActVFX.DiavoloVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.DiavoloVFX)

	Client visuals for Diavolo / KING CRIMSON. Blocky.
	  * King Crimson (KingCrimsonStand) looms behind him with a crimson
	    aura; Diavolo stands with a hand on his hip
	  * KING CRIMSON COMBO: crimson fists and white chop arcs
	  * EPITAPH: Epitaph's face glows pink; Diavolo sees the future (his
	    screen gets a cracked crimson frame, flickering); if someone attacks,
	    he's already behind them: a streak of afterimages and a chop
	  * TIME ERASE: the moment SHATTERS: crimson and black shards of the
	    screen fall away. Everyone else (near) sees the world go crimson
	    while Diavolo all but vanishes, leaving red afterimages; Diavolo
	    sees everyone outlined in red. When time comes back, the shards snap
	    together in a white flash, and "ONLY THE RESULT REMAINS"
	  * HEART PUNCH: King Crimson's crimson fist bursts out through their
	    back; blood; they bleed for a while
	  * ONLY THE RESULT REMAINS (ultimate): a short cutscene for you (King
	    Crimson's face close up, Epitaph on its brow, Diavolo behind it, a
	    crimson mist; TuskConfig.Cutscenes.KingCrimson), then time is
	    erased: he's behind each of them in turn, King Crimson chopping, and
	    when time comes back every blow lands at once
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local KingCrimsonStand = __require("KingCrimsonStand")

local DiavoloVFX = {}
local ACT = 32
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, KingCrimsonStand.build, { Aura = KingCrimsonStand.Aura, AuraLight = KingCrimsonStand.AuraLight, Offset = KingCrimsonStand.Offset })

local RED = Color3.fromRGB(220, 46, 82)
local RED_DARK = Color3.fromRGB(110, 14, 36)
local WHITE = Color3.fromRGB(250, 244, 246)
local PINK = Color3.fromRGB(240, 150, 196)
local BLOOD = Color3.fromRGB(170, 10, 30)
local GREEN = Color3.fromRGB(120, 230, 120)

local stanced = {}
local erased = {} -- [character] = token while time is erased by them
local lastUltCut -- (not again within 8 s)

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function nearMe(pos, range)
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

local function worldLabel(at, text, color, duration, size)
	local anchor = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at), Transparency = 1 })
	label(anchor, text, color, duration, size, Vector3.new(0, 0, 0))
	task.delay((duration or 1.2) + 0.1, function()
		anchor:Destroy()
	end)
end

-- A crimson fist (studded with white lattice lines) flying forward.
local function fist(from, dir, size)
	size = size or 1
	local f = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.9) * size, Color = Color3.fromRGB(214, 212, 222), Transparency = 0.1 })
	local cuff = VFXLib.part({ Size = Vector3.new(0.82, 0.77, 0.5) * size, Color = RED, Transparency = 0.1 })
	local trail = VFXLib.part({ Size = Vector3.new(0.4, 0.4, 2.2) * size, Color = RED, Transparency = 0.5 })
	VFXLib.animate(0.16, function(a)
		local p = from + dir * (a * 3.2)
		local cf = CFrame.lookAt(p, p + dir)
		f.CFrame = cf
		cuff.CFrame = cf * CFrame.new(0, 0, 0.6 * size)
		trail.CFrame = cf * CFrame.new(0, 0, 1.6 * size)
		local t = a < 0.6 and 0.1 or 0.1 + (a - 0.6) / 0.4 * 0.9
		f.Transparency = t
		cuff.Transparency = t
		trail.Transparency = 0.5 + 0.5 * a
	end, function()
		f:Destroy()
		cuff:Destroy()
		trail:Destroy()
	end)
end

-- A white chop arc.
local function chop(at, look, size)
	size = size or 1
	local arc = {}
	for k = 1, 6 do
		arc[k] = VFXLib.part({ Size = Vector3.new(0.12, 0.6 * size, 0.7 * size), Color = k % 2 == 0 and WHITE or RED, Material = Enum.Material.Neon, Transparency = 0.2 })
	end
	local base = CFrame.lookAt(at, at + look)
	VFXLib.animate(0.22, function(a)
		for k, p in ipairs(arc) do
			local ang = -1.2 + (k / 6) * 2.4 * math.min(1, a * 1.6)
			p.CFrame = base * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 1.6 * size, 0)
			p.Transparency = 0.2 + 0.8 * a
		end
	end, function()
		for _, p in ipairs(arc) do
			p:Destroy()
		end
	end)
end

local function blood(at, count, speed)
	for _ = 1, count do
		local d = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.18, 0.18, 0.18), Color = BLOOD, CFrame = CFrame.new(at) })
		d.Shape = Enum.PartType.Ball
		local v = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5).Unit * (speed or 10) * (0.5 + math.random() * 0.5)
		VFXLib.animate(0.5, function(a)
			local t = a * 0.5
			d.CFrame = CFrame.new(at + v * t + Vector3.new(0, -20 * t * t, 0))
			d.Transparency = math.max(0, a * 1.5 - 0.5)
		end, function()
			d:Destroy()
		end)
	end
end

-- Afterimages along a line.
local function afterimages(from, to, count, color)
	for k = 0, count - 1 do
		local p = from:Lerp(to, k / math.max(1, count - 1))
		local g = VFXLib.part({ Size = Vector3.new(2, 4.6, 1), CFrame = CFrame.new(p), Color = color or RED, Transparency = 0.5 })
		task.delay(k * 0.02, function()
			VFXLib.animate(0.45, function(t)
				g.Transparency = 0.5 + 0.5 * t
			end, function()
				g:Destroy()
			end)
		end)
	end
end

-- The moment shattering: crimson and black shards of the screen fall away
-- (`back` = they fly in and snap together instead).
local function shatterScreen(duration, back)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "KingCrimsonShards"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 45
	local shards = {}
	for gx = 0, 5 do
		for gy = 0, 3 do
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.BorderSizePixel = 0
			f.Size = UDim2.fromScale(0.2 + math.random() * 0.06, 0.28 + math.random() * 0.06)
			f.BackgroundColor3 = (gx + gy) % 3 == 0 and Color3.fromRGB(10, 4, 8) or ((gx + gy) % 3 == 1 and RED or RED_DARK)
			f.Rotation = math.random() * 40 - 20
			f.Parent = gui
			local stroke = Instance.new("UIStroke")
			stroke.Color = WHITE
			stroke.Thickness = 2
			stroke.Parent = f
			shards[#shards + 1] = { Frame = f, X = (gx + 0.5) / 6, Y = (gy + 0.5) / 4, VX = (math.random() - 0.5) * 0.6, VY = 0.6 + math.random() * 0.9, Spin = (math.random() - 0.5) * 300, Rot = f.Rotation }
		end
	end
	gui.Parent = pg
	VFXLib.animate(duration, function(a)
		local k = back and (1 - a) or a
		for _, s in ipairs(shards) do
			s.Frame.Position = UDim2.fromScale(s.X + s.VX * k, s.Y + s.VY * k * k)
			s.Frame.Rotation = s.Rot + s.Spin * k
			s.Frame.BackgroundTransparency = back and (a > 0.85 and (a - 0.85) / 0.15 or 0) or math.max(0, k * 1.4 - 0.4)
		end
	end, function()
		gui:Destroy()
	end)
end

-- Diavolo seeing the future: a cracked crimson frame round the screen.
local function futureFrame(duration)
	local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "EpitaphFuture"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 38
	local edges = {}
	for _, e in ipairs({ { 0, 0, 1, 0.06 }, { 0, 0.94, 1, 0.06 }, { 0, 0, 0.04, 1 }, { 0.96, 0, 0.04, 1 } }) do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.Position = UDim2.fromScale(e[1], e[2])
		f.Size = UDim2.fromScale(e[3], e[4])
		f.BackgroundColor3 = RED_DARK
		f.BackgroundTransparency = 0.3
		f.Parent = gui
		table.insert(edges, f)
	end
	for k = 1, 10 do
		local crack = Instance.new("Frame")
		crack.BorderSizePixel = 0
		crack.AnchorPoint = Vector2.new(0.5, 0.5)
		local onSide = k % 2 == 0
		crack.Position = UDim2.fromScale(onSide and (k % 4 == 0 and 0.05 or 0.95) or (0.1 + k * 0.08), onSide and (0.1 + k * 0.07) or (k % 3 == 0 and 0.06 or 0.94))
		crack.Size = UDim2.fromScale(0.08 + math.random() * 0.06, 0.004)
		crack.Rotation = math.random() * 180
		crack.BackgroundColor3 = WHITE
		crack.Parent = gui
		table.insert(edges, crack)
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, 0.08)
	t.Size = UDim2.fromScale(0.5, 0.06)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = "EPITAPH: THE FUTURE"
	t.TextColor3 = PINK
	t.TextStrokeTransparency = 0.2
	t.Parent = gui
	gui.Parent = pg
	VFXLib.animate(duration, function(a)
		local flick = (math.floor(a * duration * 14) % 5 == 0) and 0.6 or 0
		for _, f in ipairs(edges) do
			f.BackgroundTransparency = math.min(1, 0.3 + flick + (a > 0.85 and (a - 0.85) / 0.15 or 0))
		end
		t.TextTransparency = a > 0.8 and (a - 0.8) / 0.2 or 0
	end, function()
		gui:Destroy()
	end)
end

-- Make a character (and its Stand) all but invisible on this screen.
local function fade(character, amount)
	local function each(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = amount
			end
		end
	end
	each(character)
	local stand = TuskStand.get(character)
	if stand and stand.Model then
		each(stand.Model)
	end
end

-- Time erased by `character`, as seen from this screen.
local function eraseView(character, time, ultimate)
	local token = {}
	erased[character] = token
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local mine = isMe(character)
	local seen = mine or nearMe(root.Position, 80)
	if not seen then
		return
	end
	shatterScreen(0.45, false)
	CameraFX.impactFrame(Color3.fromRGB(255, 200, 210))
	local lighting = game:GetService("Lighting")
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "KingCrimsonErase"
	cc.TintColor = mine and Color3.fromRGB(255, 150, 170) or Color3.fromRGB(255, 120, 140)
	cc.Saturation = mine and -0.5 or -0.2
	cc.Contrast = 0.25
	cc.Brightness = mine and -0.1 or -0.05
	cc.Parent = lighting
	local outlines = {}
	if mine then
		-- He sees everyone else outlined in red: where their fate takes them.
		for _, f in ipairs(Fighters.list()) do
			local c = f.Character
			if c and c ~= character then
				local hl = Instance.new("Highlight")
				hl.FillTransparency = 0.85
				hl.FillColor = RED
				hl.OutlineColor = RED
				hl.Adornee = c
				hl.Parent = VFXLib.Folder
				table.insert(outlines, hl)
			end
		end
		label(character:FindFirstChild("Head"), ultimate and "KING CRIMSON!!" or "KING CRIMSON!", RED, 1.2, 280)
	end
	local nextGhost = 0
	VFXLib.animate(time, function(a)
		if erased[character] ~= token then
			return
		end
		if not mine and character.Parent then
			-- Everyone else: he's all but gone, leaving red afterimages.
			fade(character, 0.88)
			local now = os.clock()
			if now >= nextGhost and root.Parent then
				nextGhost = now + 0.12
				local g = VFXLib.part({ Size = Vector3.new(2, 4.6, 1), CFrame = root.CFrame, Color = RED, Transparency = 0.7 })
				VFXLib.animate(0.5, function(b)
					g.Transparency = 0.7 + 0.3 * b
				end, function()
					g:Destroy()
				end)
			end
		end
		cc.Saturation = (mine and -0.5 or -0.2) + math.sin(os.clock() * 20) * 0.04
	end, function()
		cc:Destroy()
		for _, hl in ipairs(outlines) do
			hl:Destroy()
		end
		if character.Parent then
			fade(character, 0)
		end
		if erased[character] == token then
			erased[character] = nil
		end
	end)
end

-- King Crimson close up (your ultimate): its face, Epitaph on its brow,
-- Diavolo behind it, a crimson mist.
-- A crimson void: the sky goes red-black and still, crimson stars.
local function crimsonVoid(center, time)
	local lighting = game:GetService("Lighting")
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "KingCrimsonVoid"
	cc.Parent = lighting
	local stars = {}
	for k = 1, 40 do
		local s = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.2, 1.2, 1.2), Color = k % 4 == 0 and WHITE or RED, Material = Enum.Material.Neon, Transparency = 1 })
		s.Shape = Enum.PartType.Ball
		local a0 = k * 2.4
		stars[k] = { Part = s, P = center + Vector3.new(math.cos(a0) * (50 + (k % 9) * 12), 40 + (k % 7) * 14, math.sin(a0) * (50 + (k % 9) * 12)) }
	end
	VFXLib.animate(time, function(a)
		local k = a < 0.15 and a / 0.15 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 110, 130), k)
		cc.Saturation = -0.6 * k
		cc.Contrast = 0.35 * k
		cc.Brightness = -0.12 * k
		for _, st in ipairs(stars) do
			st.Part.CFrame = CFrame.new(st.P)
			st.Part.Transparency = 1 - 0.8 * k
		end
	end, function()
		cc:Destroy()
		for _, st in ipairs(stars) do
			st.Part:Destroy()
		end
	end)
end

-- Ghosts of where everyone WILL be (Epitaph's vision): red see-through copies.
local function futureGhosts(targets, time)
	for _, target in ipairs(targets or {}) do
		local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
		if tr then
			local ahead = tr.CFrame.LookVector
			for k = 1, 3 do
				local g = VFXLib.part({ Size = Vector3.new(2, 4.8, 1), CFrame = tr.CFrame + ahead * (k * 2.5), Color = RED, Material = Enum.Material.Neon, Transparency = 1 })
				VFXLib.animate(time, function(a)
					local fade = a < 0.2 and a / 0.2 or (a > 0.8 and (1 - a) / 0.2 or 1)
					g.Transparency = 1 - (0.55 - k * 0.12) * fade
				end, function()
					g:Destroy()
				end)
			end
		end
	end
end

-- ONLY THE RESULT REMAINS: the cutscene (for Diavolo).
local function ultCloseUp(character, time, targets)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.KingCrimson == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	local stand = TuskStand.get(character)
	if not root or not stand or not stand.Model then
		return false
	end
	lastUltCut = os.clock()
	local head = character:FindFirstChild("Head")
	local function headPos()
		return head and head.Parent and head.Position or root.Position + Vector3.new(0, 1.5, 0)
	end
	local function kcHead()
		local h = stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (root.CFrame * CFrame.new(2, 3.5, 2.8)).Position
	end
	local function epitaph()
		local e = stand.Model:FindFirstChild("Epitaph", true)
		return e and e.Position or kcHead() + Vector3.new(0, 0.5, 0)
	end
	local fwd, right = root.CFrame.LookVector, root.CFrame.RightVector
	local T = { time * 0.18, time * 0.22, time * 0.32, time * 0.28 }
	local ok = Cutscenes.play({
		-- 1. Diavolo, close: the glare.
		{ From = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2.8 - right * 0.6, h) or nil
		end, To = function()
			local h = headPos()
			return root.Parent and CFrame.lookAt(h + fwd * 2 - right * 0.4, h) or nil
		end, Time = T[1], FOV = { 42, 34 }, Title = "KING CRIMSON!", Color = RED },
		-- 2. Epitaph, on King Crimson's brow: it has seen what happens next.
		{ From = function()
			local e = epitaph()
			return root.Parent and CFrame.lookAt(e + fwd * 2.4 + Vector3.new(0, 0.2, 0), e) or nil
		end, To = function()
			local e = epitaph()
			return root.Parent and CFrame.lookAt(e + fwd * 1.4 + Vector3.new(0, 0.1, 0), e) or nil
		end, Time = T[2], FOV = { 40, 30 }, Title = "EPITAPH", Subtitle = "I'VE ALREADY SEEN IT", Color = PINK },
		-- 3. Time is erased: the crimson void, everyone frozen; the camera circles him.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 12 + right * 6 + Vector3.new(0, 5, 0), root.Position + Vector3.new(0, 1, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - fwd * 4 + right * 13 + Vector3.new(0, 6, 0), root.Position + Vector3.new(0, 1, 0)) or nil
		end, Time = T[3], FOV = { 60, 56 } },
		-- 4. Low and wide: King Crimson towers over the field.
		{ From = function()
			local k = kcHead()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 9 - Vector3.new(0, 2.2, 0) - right * 2, k) or nil
		end, To = function()
			local k = kcHead()
			return root.Parent and CFrame.lookAt(root.Position + fwd * 7 - Vector3.new(0, 2.6, 0) - right * 1.5, k + Vector3.new(0, 1, 0)) or nil
		end, Time = T[4], FOV = { 64, 54 }, Title = "ONLY THE RESULT REMAINS", Subtitle = "KING CRIMSON", Color = RED },
	}, { Priority = 2, Skippable = true })
	if not ok then
		return false
	end
	TuskStand.action(character, "Loom", { Target = CFrame.new(-1.2, 1.2, -1.4), Duration = time + 0.2 })
	-- 2: Epitaph glows; the future frame; ghosts of where they'll be.
	task.delay(T[1], function()
		futureFrame(T[2])
		futureGhosts(targets, T[2] + T[3])
		local e = stand.Model:FindFirstChild("Epitaph", true)
		if e then
			local light = Instance.new("PointLight")
			light.Color = PINK
			light.Range = 8
			light.Brightness = 4
			light.Parent = e
			task.delay(T[2] + 0.2, function()
				light:Destroy()
			end)
		end
	end)
	-- 3: the moment shatters; the crimson void; everyone outlined, frozen.
	task.delay(T[1] + T[2], function()
		shatterScreen(0.5, false)
		CameraFX.impactFrame(Color3.fromRGB(255, 200, 210))
		crimsonVoid(root.Position, T[3] + T[4] + 0.4)
		for _, target in ipairs(targets or {}) do
			if typeof(target) == "Instance" then
				local hl = Instance.new("Highlight")
				hl.FillColor = Color3.fromRGB(30, 0, 8)
				hl.FillTransparency = 0.3
				hl.OutlineColor = RED
				hl.Adornee = target
				hl.Parent = VFXLib.Folder
				task.delay(T[3] + T[4] + 0.3, function()
					hl:Destroy()
				end)
			end
		end
		afterimages(root.Position - fwd * 2, root.Position + fwd * 2, 6, RED)
	end)
	-- 4: crimson mist round King Crimson's head as it looms.
	task.delay(T[1] + T[2] + T[3], function()
		for _ = 1, 22 do
			local at = kcHead() + Vector3.new((math.random() - 0.5) * 8, (math.random() - 0.7) * 5, (math.random() - 0.5) * 8)
			local puff = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (1.5 + math.random() * 2), Color = math.random() < 0.6 and Color3.fromRGB(230, 90, 150) or RED, CFrame = CFrame.new(at), Transparency = 1 })
			puff.Shape = Enum.PartType.Ball
			local drift = Vector3.new((math.random() - 0.5) * 2, 1 + math.random(), (math.random() - 0.5) * 2)
			VFXLib.animate(T[4] + 0.4, function(a)
				puff.CFrame = CFrame.new(at + drift * a)
				puff.Transparency = 0.45 + 0.55 * math.abs(a - 0.4) * 1.6
			end, function()
				puff:Destroy()
			end)
		end
		CameraFX.shake(0.4, T[4])
	end)
	return true
end
DiavoloVFX.ultCloseUp = ultCloseUp

-- HEART PUNCH as a finisher (it killed them): a short cutscene for
-- Diavolo and for whoever it killed (TuskConfig.Cutscenes.KingCrimsonFinisher).
--   1. side on, frozen: King Crimson's fist through their chest, crimson
--      and black, red speed lines
--   2. from behind them: the fist bursting out of their back, blood
--   3. over Diavolo's shoulder: King Crimson's face, Epitaph glowing
--   4. wide and low: they fall; "KING CRIMSON · <name> HAS FALLEN"
local lastFinisher
local function finisherCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.KingCrimsonFinisher == false or (lastFinisher and os.clock() - lastFinisher < 6) then
		return false
	end
	local character = data.Character
	local target = typeof(data.Target) == "Instance" and data.Target or nil
	local dR = typeof(data.From) == "CFrame" and data.From or (Common.rootOf(character) and Common.rootOf(character).CFrame)
	local vR = typeof(data.At) == "CFrame" and data.At or (target and target:FindFirstChild("HumanoidRootPart") and target.HumanoidRootPart.CFrame)
	if not dR or not vR then
		return false
	end
	lastFinisher = os.clock()
	local dir = Vector3.new(vR.Position.X - dR.Position.X, 0, vR.Position.Z - dR.Position.Z)
	dir = dir.Magnitude > 0.1 and dir.Unit or dR.LookVector
	local side = dir:Cross(Vector3.new(0, 1, 0)).Unit
	local up = Vector3.new(0, 1, 0)
	local chest = vR.Position + up * 0.6
	local function kcHead()
		local stand = character and TuskStand.get(character)
		local h = stand and stand.Model and stand.Model:FindFirstChild("Head", true)
		return h and h.Position or (dR * CFrame.new(1.8, 3.2, 2.6)).Position
	end
	local T = { 1.0, 0.9, 1.1, 1.5 }
	local shots = {
		{ From = CFrame.lookAt(chest + side * 4.2 - dir * 0.6 - up * 0.3, chest), To = CFrame.lookAt(chest + side * 3.6 - dir * 0.5 - up * 0.3, chest), Time = T[1], FOV = { 40, 36 }, Linear = true },
		{ From = CFrame.lookAt(chest + dir * 3.2 + side * 0.8 + up * 0.3, chest - dir * 1.5), To = CFrame.lookAt(chest + dir * 2.8 + side * 0.7 + up * 0.2, chest - dir * 1.5), Time = T[2], FOV = { 46, 42 }, Linear = true },
		{ From = function()
			local h = kcHead()
			return CFrame.lookAt(h + dir * 3.0 - side * 1.0 - up * 0.2, h)
		end, To = function()
			local h = kcHead()
			return CFrame.lookAt(h + dir * 2.5 - side * 0.8 - up * 0.25, h)
		end, Time = T[3], FOV = { 38, 34 } },
		{ From = CFrame.lookAt(vR.Position + dir * 7 - side * 3 - up * 2, dR.Position + up * 1.5), To = CFrame.lookAt(vR.Position + dir * 8.5 - side * 3.5 - up * 2.2, dR.Position + up * 2), Time = T[4], FOV = { 55, 60 }, Title = "KING CRIMSON", Subtitle = string.upper(tostring(data.VictimName or "THEY")) .. " HAS FALLEN", Color = RED },
	}
	local ended = false
	local look = Instance.new("ColorCorrectionEffect")
	look.Name = "KingCrimsonFinisher"
	look.TintColor = Color3.fromRGB(255, 120, 140)
	look.Brightness = -0.08
	look.Saturation = -0.55
	look.Contrast = 0.35
	look.Parent = game:GetService("Lighting")
	local ok = Cutscenes.play(shots, { Priority = 3, Skippable = true, OnEnd = function()
		ended = true
		if look.Parent then
			look:Destroy()
		end
	end })
	if not ok then
		look:Destroy()
		return false
	end
	local starts = { 0, T[1], T[1] + T[2], T[1] + T[2] + T[3] }
	local function at(time, fn)
		task.delay(time, function()
			if not ended then
				fn()
			end
		end)
	end
	-- 1. The frozen moment.
	CameraFX.impactFrame(Color3.fromRGB(255, 200, 210))
	CameraFX.speedLines(T[1], RED)
	shatterScreen(0.35, false)
	-- 2. Out of their back.
	at(starts[2], function()
		blood(chest + dir * 0.9, 26, 16)
		local arm = VFXLib.part({ Size = Vector3.new(0.7, 0.7, 3.6), Color = RED, CFrame = CFrame.lookAt(chest, chest + dir) * CFrame.new(0, 0, -0.6) })
		local hand = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.8), Color = Color3.fromRGB(214, 212, 222), CFrame = CFrame.lookAt(chest, chest + dir) * CFrame.new(0, 0, -2.4) })
		VFXLib.animate(T[2] + 0.4, function(a)
			local f = a > 0.8 and (a - 0.8) / 0.2 or 0
			arm.Transparency = f
			hand.Transparency = f
		end, function()
			arm:Destroy()
			hand:Destroy()
		end)
		CameraFX.shake(0.7, 0.3)
	end)
	-- 3. Epitaph glowing on King Crimson's brow.
	at(starts[3], function()
		local stand = character and TuskStand.get(character)
		local ep = stand and stand.Model and stand.Model:FindFirstChild("Epitaph", true)
		if ep then
			local light = Instance.new("PointLight")
			light.Color = PINK
			light.Range = 5
			light.Brightness = 2
			light.Parent = ep
			task.delay(T[3], function()
				light:Destroy()
			end)
		end
	end)
	-- 4. The result.
	at(starts[4], function()
		VFXLib.animate(0.5, function(a)
			if look.Parent then
				look.Saturation = -0.55 + 0.35 * a
				look.Brightness = -0.08 - 0.07 * a
			end
		end)
		blood(vR.Position - up * 2.5, 12, 6)
	end)
	return true
end
DiavoloVFX.finisherCutscene = finisherCutscene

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
	TuskAnimation.play(character, "DI_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	local look = root.CFrame.LookVector
	if index == 3 then
		chop((root.CFrame * CFrame.new(0, 1, -3)).Position, look, 1)
	else
		fist((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, look, index == 4 and 1.6 or 1.1)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Epitaph" then
		if phase == "See" and character and root then
			TuskAnimation.play(character, "DIEpitaph")
			TuskStand.action(character, "Loom", { Target = CFrame.new(0.4, 2.4, 1.4), Duration = data.Window or 1.6 })
			label(character:FindFirstChild("Head"), "EPITAPH", PINK, 1.0, 200)
			if isMe(character) then
				futureFrame(data.Window or 1.6)
			end
			-- Epitaph glows on King Crimson's brow.
			local stand = TuskStand.get(character)
			local ep = stand and stand.Model and stand.Model:FindFirstChild("Epitaph", true)
			if ep then
				local light = Instance.new("PointLight")
				light.Color = PINK
				light.Range = 6
				light.Brightness = 3
				light.Parent = ep
				task.delay(data.Window or 1.6, function()
					light:Destroy()
				end)
			end
		elseif phase == "Counter" then
			if data.From and data.To then
				afterimages(data.From, data.To, 6, RED)
			end
			local target = typeof(data.Target) == "Instance" and data.Target or nil
			local tr = target and target:FindFirstChild("HumanoidRootPart")
			if tr then
				chop(tr.Position + Vector3.new(0, 1, 0), tr.CFrame.LookVector, 1.3)
				blood(tr.Position + Vector3.new(0, 1, 0), 10, 10)
				label(target:FindFirstChild("Head"), "...!? (HE WAS ALREADY BEHIND YOU)", WHITE, 1.4, 320, Vector3.new(0, 3.6, 0))
			end
			if character then
				TuskAnimation.play(character, "DIChop")
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -3), Duration = 0.3 })
				if isMe(character) then
					CameraFX.impactFrame(pal.Light)
				end
			end
		end
	elseif move == "Erase" then
		if phase == "Erase" and character then
			if not data.Ultimate then
				TuskAnimation.play(character, "DIErase")
			end
			eraseView(character, data.Time or 3, data.Ultimate)
		elseif phase == "Resume" and character then
			erased[character] = nil
			fade(character, 0)
			local r = Common.rootOf(character)
			if r and (isMe(character) or nearMe(r.Position, 80)) then
				shatterScreen(0.3, true)
				CameraFX.impactFrame(Color3.new(1, 1, 1))
			end
			if isMe(character) then
				label(character:FindFirstChild("Head"), "ONLY THE RESULT REMAINS", RED, 1.6, 340)
			end
			-- His fists glow while his hits can't be blocked.
			local hl = Instance.new("Highlight")
			hl.FillTransparency = 1
			hl.OutlineColor = RED
			hl.Adornee = character
			hl.Parent = VFXLib.Folder
			task.delay(data.Time or 1.5, function()
				hl:Destroy()
			end)
		end
	elseif move == "HeartPunch" then
		if phase == "Wind" and character and root then
			TuskAnimation.play(character, "DIHeart")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.3, 0.9, -4.2), Duration = (data.Windup or 0.3) + 0.4 })
		elseif phase == "Through" and typeof(data.Target) == "Instance" then
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if tr then
				local dir = data.Direction or tr.CFrame.LookVector
				-- The fist bursting out of their back.
				local arm = VFXLib.part({ Size = Vector3.new(0.7, 0.7, 3.4), Color = RED, CFrame = CFrame.lookAt(tr.Position + Vector3.new(0, 0.6, 0), tr.Position + Vector3.new(0, 0.6, 0) + dir) * CFrame.new(0, 0, -1.2) })
				local hand = VFXLib.part({ Size = Vector3.new(0.8, 0.75, 0.8), Color = Color3.fromRGB(214, 212, 222), CFrame = arm.CFrame * CFrame.new(0, 0, -1.9) })
				VFXLib.animate(0.6, function(a)
					local t = a > 0.7 and (a - 0.7) / 0.3 or 0
					arm.Transparency = t
					hand.Transparency = t
				end, function()
					arm:Destroy()
					hand:Destroy()
				end)
				blood(tr.Position + Vector3.new(0, 0.6, 0) + dir * 1.2, 18, 14)
				TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 0.6, 0), { Size = 4.5, Rays = 10, Color = RED, Color2 = WHITE, Duration = 0.2 })
				CameraFX.shakeAt(tr.Position, 0.8, 50)
				if character and isMe(character) then
					CameraFX.impactFrame(pal.Light)
				end
			end
		elseif phase == "Finisher" then
			-- For Diavolo and for whoever it killed.
			local victim = typeof(data.Target) == "Instance" and data.Target or nil
			if isMe(character) or (victim and Players:GetPlayerFromCharacter(victim) == localPlayer) then
				finisherCutscene(data)
			end
		elseif phase == "Bleed" and typeof(data.Target) == "Instance" then
			local tr = data.Target:FindFirstChild("HumanoidRootPart")
			if tr then
				blood(tr.Position + Vector3.new(0, 0.5, 0), 4, 4)
			end
		elseif phase == "Miss" and data.Position then
			VFXLib.burst(data.Position, { Count = 6, Color = RED, Speed = 8, Lifetime = 0.3 })
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "DIErase")
		if isMe(character) then
			ultCloseUp(character, data.Windup or 2.8, data.Targets)
		else
			label(character:FindFirstChild("Head"), "KING CRIMSON!!", RED, 1.2, 280)
			-- Caught in it (or close by): the moment shatters into the crimson void.
			if nearMe(root.Position, 70) then
				local w = data.Windup or 2.8
				task.delay(w * 0.4, function()
					shatterScreen(0.5, false)
					crimsonVoid(root.Position, w * 0.6 + 0.4)
				end)
			end
		end
	elseif data.Phase == "Chop" and typeof(data.Target) == "Instance" then
		local tr = data.Target:FindFirstChild("HumanoidRootPart")
		if character then
			TuskAnimation.play(character, "DIChop")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -3), Duration = 0.28 })
		end
		if tr then
			chop(tr.Position + Vector3.new(0, 1, 0), tr.CFrame.LookVector, 1.3)
			if data.Position then
				afterimages(data.Position + Vector3.new(0, 0.5, 0), data.Position + Vector3.new(0, 0.5, 0), 1, RED)
			end
		end
	elseif data.Phase == "Result" then
		for _, target in ipairs(data.Targets or {}) do
			local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
			if tr then
				blood(tr.Position + Vector3.new(0, 1, 0), 16, 14)
				TuskVFX.CreateImpactStar(tr.Position + Vector3.new(0, 1, 0), { Size = 5, Rays = 10, Color = RED, Color2 = WHITE, Duration = 0.2 })
				if Players:GetPlayerFromCharacter(target) == localPlayer then
					CameraFX.impactFrame(Color3.fromRGB(255, 180, 190))
					CameraFX.shake(1, 0.4)
				end
			end
		end
		if character and root then
			worldLabel(root.Position + Vector3.new(0, 5, 0), "ONLY THE RESULT REMAINS", RED, 1.8, 380)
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
				TuskAnimation.hold(character, "DIStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "DIStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
	for character in pairs(erased) do
		if not character.Parent then
			erased[character] = nil
		end
	end
end

function DiavoloVFX.handle(name, data)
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
function DiavoloVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return DiavoloVFX
end

-- ======================================================================
-- MODULE: KingCrimsonStand
-- ======================================================================
__modules["KingCrimsonStand"] = function()
--[[
	TuskActVFX.KingCrimsonStand  (StarterPlayerScripts.SpinClient.TuskActVFX.KingCrimsonStand)

	KING CRIMSON (Diavolo, Part 5), blocky, matched to the art:
	  * a big, muscular CRIMSON body criss-crossed all over by a white
	    DIAMOND LATTICE (chest, back, arms, legs, helmet)
	  * huge rounded silver-white SHOULDER PADS; a dark grey V down the
	    chest; a pale ribbed waist; dark grey trunks with a rolled top
	  * a crimson helmet round a pale grey FACE: angry green eyes with dark
	    pupils, heavy brows, clenched teeth
	  * EPITAPH: a small pink face on its forehead
	  * pale grey hands with GREEN NAILS; silver knee pads; white-grey boots
	    with a green band
	Registered with TuskStandModels by DiavoloVFX, so TuskStand floats it
	behind him with a crimson aura.
]]

local KingCrimsonStand = {}

local RED = Color3.fromRGB(206, 40, 72)
local RED_DARK = Color3.fromRGB(160, 26, 54)
local LINE = Color3.fromRGB(246, 236, 240)
local SILVER = Color3.fromRGB(226, 226, 236)
local SILVER_SHADE = Color3.fromRGB(176, 176, 192)
local GREY = Color3.fromRGB(88, 86, 104)
local FACE = Color3.fromRGB(206, 204, 214)
local FACE_SHADE = Color3.fromRGB(150, 148, 166)
local EYE = Color3.fromRGB(110, 230, 120)
local PUPIL = Color3.fromRGB(20, 40, 24)
local NAIL = Color3.fromRGB(120, 220, 110)
local EPITAPH = Color3.fromRGB(226, 140, 186)

KingCrimsonStand.Aura = Color3.fromRGB(230, 50, 90)
KingCrimsonStand.AuraLight = Color3.fromRGB(255, 210, 220)
KingCrimsonStand.Offset = CFrame.new(2.2, 1.6, 2.8)

local function newPart(model, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Parent = model
	return p
end

local function box(model, parent, name, size, color, cf, material)
	local p = newPart(model, name, size, color, material)
	local w = Instance.new("Weld")
	w.Part0 = parent
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = parent.CFrame * cf
	return p, w
end

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

-- A white diamond lattice on one face. `face` is the face's centre (its X
-- and Y span the face, -Z points out); w/h its size; `cell` the diamond size.
local function lattice(model, parent, face, w, h, cell, thick)
	thick = thick or 0.05
	local half = cell / 2
	local nx = math.max(1, math.floor(w / half))
	local ny = math.max(1, math.floor(h / half))
	local ox, oy = -nx * half / 2, -ny * half / 2
	local len = math.sqrt(2) * half
	for i = 0, nx - 1 do
		for j = 0, ny - 1 do
			if (i + j) % 2 == 0 then
				-- "/" from (i, j) to (i+1, j+1)
				local x, y = ox + (i + 0.5) * half, oy + (j + 0.5) * half
				box(model, parent, "Lattice", Vector3.new(len + thick, thick, 0.03), LINE, face * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.pi / 4))
			else
				-- "\\" from (i, j+1) to (i+1, j)
				local x, y = ox + (i + 0.5) * half, oy + (j + 0.5) * half
				box(model, parent, "Lattice", Vector3.new(len + thick, thick, 0.03), LINE, face * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, -math.pi / 4))
			end
		end
	end
end

-- Lattice on all four sides of a limb (size = its box size).
local function limbLattice(model, part, size, cell)
	lattice(model, part, CFrame.new(0, 0, -size.Z / 2 - 0.016), size.X, size.Y, cell)
	lattice(model, part, CFrame.new(0, 0, size.Z / 2 + 0.016) * CFrame.Angles(0, math.pi, 0), size.X, size.Y, cell)
	lattice(model, part, CFrame.new(size.X / 2 + 0.016, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), size.Z, size.Y, cell)
	lattice(model, part, CFrame.new(-size.X / 2 - 0.016, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), size.Z, size.Y, cell)
end

function KingCrimsonStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "KingCrimson"
	local rig = { Joints = {} }

	-- The big crimson chest, latticed front and back.
	local tsize = Vector3.new(2.3, 1.9, 1.15) * s
	local torso = newPart(model, "Body", tsize, RED)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -tsize.Z / 2
	lattice(model, torso, CFrame.new(0, 0, front - 0.016), tsize.X, tsize.Y, 0.62 * s)
	lattice(model, torso, CFrame.new(0, 0, -front + 0.016) * CFrame.Angles(0, math.pi, 0), tsize.X, tsize.Y, 0.62 * s)
	-- The dark grey V down the chest, a silver collar.
	box(model, torso, "ChestV", Vector3.new(0.55, 0.9, 0.1) * s, GREY, CFrame.new(0, 0.5 * s, front - 0.06 * s))
	box(model, torso, "ChestVTip", Vector3.new(0.4, 0.4, 0.1) * s, GREY, CFrame.new(0, 0.05 * s, front - 0.06 * s) * CFrame.Angles(0, 0, math.pi / 4))
	box(model, torso, "Collar", Vector3.new(1.2, 0.28, 1.0) * s, SILVER, CFrame.new(0, 1.0 * s, 0.02 * s))
	-- The pale ribbed waist.
	box(model, torso, "Waist", Vector3.new(1.75, 0.85, 0.95) * s, FACE, CFrame.new(0, -1.35 * s, 0))
	for k = 0, 2 do
		box(model, torso, "Rib", Vector3.new(1.77, 0.05, 0.97) * s, FACE_SHADE, CFrame.new(0, -1.05 * s - k * 0.24 * s, 0))
	end
	-- Dark grey trunks with a rolled silver top.
	box(model, torso, "TrunksRoll", Vector3.new(1.9, 0.22, 1.05) * s, SILVER_SHADE, CFrame.new(0, -1.82 * s, 0))
	box(model, torso, "Trunks", Vector3.new(1.85, 0.6, 1.0) * s, GREY, CFrame.new(0, -2.15 * s, 0))
	box(model, torso, "Neck", Vector3.new(0.6, 0.4, 0.6) * s, RED_DARK, CFrame.new(0, 1.15 * s, 0))

	-- Huge rounded shoulder pads.
	for _, side in ipairs({ -1, 1 }) do
		local cf = CFrame.new(side * 1.45 * s, 0.75 * s, 0.05 * s) * CFrame.Angles(0, 0, side * -0.3)
		egg(model, torso, "ShoulderPad", Vector3.new(1.35, 1.0, 1.4) * s, SILVER, cf)
		egg(model, torso, "PadRim", Vector3.new(1.38, 0.3, 1.43) * s, SILVER_SHADE, cf * CFrame.new(0, -0.3 * s, 0))
	end

	-- The head: crimson helmet with lattice lines, a pale angry face, Epitaph.
	local hs = s * 1.35
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.6 * hs, 0)
	local hsize = Vector3.new(0.9, 1.1, 0.95) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, RED, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	-- White lines over the helmet (a few, curving with it).
	for k = -1, 1 do
		box(model, head, "HelmLine", Vector3.new(0.04, 0.9, 0.04) * hs, LINE, CFrame.new(k * 0.22 * hs, 0.1 * hs, (hf + 0.12 * hs) * (1 - math.abs(k) * 0.2)) * CFrame.Angles(0, 0, k * 0.5))
	end
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "HelmLine", Vector3.new(0.04, 0.7, 0.04) * hs, LINE, CFrame.new(side * 0.44 * hs, 0, 0) * CFrame.Angles(0.6, 0, 0))
	end
	-- The face plate.
	local faceAt = CFrame.new(0, -0.12 * hs, hf + 0.06 * hs)
	egg(model, head, "Face", Vector3.new(0.6, 0.62, 0.14) * hs, FACE, faceAt)
	for _, side in ipairs({ -1, 1 }) do
		egg(model, head, "Eye", Vector3.new(0.17, 0.15, 0.05) * hs, EYE, faceAt * CFrame.new(side * 0.14 * hs, 0.1 * hs, -0.07 * hs), Enum.Material.Neon)
		ball(model, head, "Pupil", 0.07 * hs, PUPIL, faceAt * CFrame.new(side * 0.14 * hs, 0.1 * hs, -0.095 * hs))
		box(model, head, "Brow", Vector3.new(0.22, 0.05, 0.04) * hs, FACE_SHADE, faceAt * CFrame.new(side * 0.14 * hs, 0.2 * hs, -0.08 * hs) * CFrame.Angles(0, 0, side * -0.4))
	end
	-- Clenched teeth.
	box(model, head, "Mouth", Vector3.new(0.3, 0.1, 0.04) * hs, GREY, faceAt * CFrame.new(0, -0.16 * hs, -0.07 * hs))
	box(model, head, "Teeth", Vector3.new(0.27, 0.07, 0.045) * hs, LINE, faceAt * CFrame.new(0, -0.16 * hs, -0.075 * hs))
	for k = -2, 2 do
		box(model, head, "ToothGap", Vector3.new(0.01, 0.07, 0.05) * hs, GREY, faceAt * CFrame.new(k * 0.05 * hs, -0.16 * hs, -0.078 * hs))
	end
	-- EPITAPH: a small pink face on its forehead.
	local ep = CFrame.new(0, 0.38 * hs, hf + 0.04 * hs) * CFrame.Angles(-0.35, 0, 0)
	egg(model, head, "Epitaph", Vector3.new(0.3, 0.24, 0.1) * hs, EPITAPH, ep)
	for _, side in ipairs({ -1, 1 }) do
		ball(model, head, "EpitaphEye", 0.05 * hs, PUPIL, ep * CFrame.new(side * 0.06 * hs, 0.03 * hs, -0.05 * hs))
	end
	box(model, head, "EpitaphMouth", Vector3.new(0.08, 0.025, 0.02) * hs, RED_DARK, ep * CFrame.new(0, -0.05 * hs, -0.05 * hs))

	-- Big latticed arms: silver elbows, pale hands with green nails.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.55 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.72, 2.2, 0.72) * s
		local arm, weld = box(model, torso, a[1], asize, RED, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		limbLattice(model, arm, asize, 0.5 * s)
		box(model, arm, "Elbow", Vector3.new(0.78, 0.22, 0.78) * s, SILVER, CFrame.new(0, 0, 0))
		box(model, arm, "ElbowSpike", Vector3.new(0.2, 0.3, 0.2) * s, SILVER_SHADE, CFrame.new(0, 0.05 * s, 0.42 * s) * CFrame.Angles(0.5, 0, 0))
		local hand = box(model, arm, "Hand", Vector3.new(0.7, 0.6, 0.62) * s, FACE, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.14, 0.32, 0.14) * s, FACE, CFrame.new(f * 0.16 * s, -0.42 * s, -0.08 * s))
			box(model, hand, "Nail", Vector3.new(0.12, 0.1, 0.06) * s, NAIL, CFrame.new(f * 0.16 * s, -0.55 * s, -0.16 * s), Enum.Material.Neon)
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Latticed legs: silver knee pads, white-grey boots with a green band.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.5 * s, -2.3 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.78, 2.5, 0.78) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, RED, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		limbLattice(model, leg, lsize, 0.52 * s)
		egg(model, leg, "KneePad", Vector3.new(0.6, 0.55, 0.3) * s, SILVER, CFrame.new(0, 0.05 * s, -0.42 * s))
		box(model, leg, "Boot", Vector3.new(0.84, 0.7, 0.9) * s, SILVER, CFrame.new(0, -1.05 * s, -0.04 * s))
		box(model, leg, "BootBand", Vector3.new(0.86, 0.1, 0.92) * s, NAIL, CFrame.new(0, -1.3 * s, -0.04 * s))
		box(model, leg, "Toe", Vector3.new(0.7, 0.3, 0.4) * s, SILVER_SHADE, CFrame.new(0, -1.25 * s, -0.55 * s))
	end
	return model, rig
end

return KingCrimsonStand
end
end
