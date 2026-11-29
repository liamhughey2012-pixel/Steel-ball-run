--[[
	Kira_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Yoshikage Kira (Part 4): Killer Queen.
	Its other half is Kira_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "kira" or __expect.Side ~= "client") then
		error("this is the code for Kira_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Kira_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: BitesTheDustVFX
-- ======================================================================
__modules["BitesTheDustVFX"] = function()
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

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local Net = __require("Net")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local KillerQueenStand = __require("KillerQueenStand")
local KiraVFX = __require("KiraVFX")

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
end

-- ======================================================================
-- MODULE: KillerQueenStand
-- ======================================================================
__modules["KillerQueenStand"] = function()
--[[
	TuskActVFX.KillerQueenStand  (StarterPlayerScripts.SpinClient.TuskActVFX.KillerQueenStand)

	KILLER QUEEN (Yoshikage Kira, Part 4), blocky, matched to the art:
	  * a lean, muscular light PINK body: segmented arms, a six-pack, a
	    crease running diagonally across the chest
	  * a cat-like head: tall pointed CAT EARS, big pink eyes, a plain face
	    with a small mouth
	  * studded NAVY BRACERS on both forearms with a GOLD SKULL on each, and
	    a gold skull-in-a-SUN emblem on its left upper arm
	  * a wide navy belt with silver studs and a big oval GOLD SKULL BUCKLE,
	    over navy shorts
	  * pink legs
	Registered with TuskStandModels by KiraVFX, so TuskStand floats it behind
	Kira with a pink aura.
]]

local KillerQueenStand = {}

local PINK = Color3.fromRGB(238, 172, 226)
local PINK_SHADE = Color3.fromRGB(204, 130, 196)
local PINK_LIGHT = Color3.fromRGB(252, 210, 244)
local DARK = Color3.fromRGB(42, 38, 74) -- navy
local GOLD = Color3.fromRGB(236, 184, 60)
local GOLD_DARK = Color3.fromRGB(170, 116, 30)
local STUD = Color3.fromRGB(214, 216, 232)
local EYE = Color3.fromRGB(246, 196, 250)

KillerQueenStand.Aura = Color3.fromRGB(214, 150, 230)
KillerQueenStand.AuraLight = Color3.fromRGB(250, 226, 255)
KillerQueenStand.Offset = CFrame.new(2.2, 1.5, 2.6)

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

-- A tube from a to b (in parent space).
local function tube(model, parent, a, b, d, color)
	local len = (b - a).Magnitude
	local p = box(model, parent, "Tube", Vector3.new(len + d * 0.4, d, d), color, CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

-- A gold medallion with a skull on it, facing forward (-Z).
local function skull(model, parent, cf, size)
	local disc = box(model, parent, "Medallion", Vector3.new(0.06, size * 1.25, size), GOLD, cf * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	disc.Shape = Enum.PartType.Cylinder
	box(model, parent, "MedallionRim", Vector3.new(0.05, size * 1.35, size * 1.1), GOLD_DARK, cf * CFrame.new(0, 0, 0.02) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal).Shape = Enum.PartType.Cylinder
	egg(model, parent, "Skull", Vector3.new(size * 0.6, size * 0.6, 0.08), GOLD_DARK, cf * CFrame.new(0, size * 0.08, -0.04), Enum.Material.Metal)
	box(model, parent, "SkullJaw", Vector3.new(size * 0.34, size * 0.2, 0.08), GOLD_DARK, cf * CFrame.new(0, -size * 0.25, -0.04), Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		egg(model, parent, "SkullEye", Vector3.new(size * 0.16, size * 0.18, 0.05), GOLD, cf * CFrame.new(side * size * 0.12, size * 0.1, -0.08), Enum.Material.Metal)
	end
end

-- A gold sun (a ring of rays) with a skull in the middle, facing forward (-Z).
local function sunSkull(model, parent, cf, size)
	for k = 0, 9 do
		local a = k / 10 * math.pi * 2
		box(model, parent, "SunRay", Vector3.new(size * 0.18, size * 0.3, 0.05), GOLD, cf * CFrame.Angles(0, 0, a) * CFrame.new(0, size * 0.55, 0) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Metal)
	end
	skull(model, parent, cf * CFrame.new(0, 0, -0.01), size * 0.8)
end

-- A band of studs round a limb.
local function studBand(model, parent, y, w, d, count)
	box(model, parent, "Band", Vector3.new(w, 0.16, d), DARK, CFrame.new(0, y, 0))
	for k = 0, count - 1 do
		local a = k / count * math.pi * 2
		ball(model, parent, "Stud", 0.09, STUD, CFrame.new(math.sin(a) * w * 0.52, y, math.cos(a) * d * 0.52), Enum.Material.Metal)
	end
end

function KillerQueenStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "KillerQueen"
	local rig = { Joints = {} }

	-- A slim, athletic torso.
	local torso = newPart(model, "Body", Vector3.new(2.0, 1.8, 1.0) * s, PINK)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.5 * s
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Pec", Vector3.new(0.85, 0.55, 0.1) * s, PINK_LIGHT, CFrame.new(side * 0.45 * s, 0.4 * s, front - 0.03 * s))
		box(model, torso, "Side", Vector3.new(0.16, 1.2, 0.8) * s, PINK_SHADE, CFrame.new(side * 1.0 * s, -0.1 * s, 0))
	end
	-- The crease running diagonally across the chest, and a six-pack.
	box(model, torso, "Crease", Vector3.new(2.0, 0.06, 0.12) * s, PINK_SHADE, CFrame.new(0, 0.3 * s, front - 0.06 * s) * CFrame.Angles(0, 0, -0.4))
	for k = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			box(model, torso, "Ab", Vector3.new(0.34, 0.22, 0.08) * s, PINK_LIGHT, CFrame.new(side * 0.2 * s, (-0.25 - k * 0.3) * s, front - 0.01 * s))
		end
	end
	box(model, torso, "AbLine", Vector3.new(0.05, 0.9, 0.09) * s, PINK_SHADE, CFrame.new(0, -0.55 * s, front - 0.02 * s))
	box(model, torso, "Waist", Vector3.new(1.5, 0.8, 0.88) * s, PINK, CFrame.new(0, -1.25 * s, 0))
	-- The studded belt with a skull buckle.
	box(model, torso, "Belt", Vector3.new(1.66, 0.36, 1.0) * s, DARK, CFrame.new(0, -1.62 * s, 0))
	for k = -3, 3 do
		if math.abs(k) > 1 then
			ball(model, torso, "Stud", 0.11 * s, STUD, CFrame.new(k * 0.2 * s, -1.62 * s, -0.5 * s), Enum.Material.Metal)
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			ball(model, torso, "Stud", 0.11 * s, STUD, CFrame.new(side * 0.83 * s, -1.62 * s, (-0.3 + k * 0.3) * s), Enum.Material.Metal)
		end
	end
	skull(model, torso, CFrame.new(0, -1.66 * s, -0.53 * s), 0.5 * s)
	box(model, torso, "Shorts", Vector3.new(1.6, 0.55, 0.94) * s, DARK, CFrame.new(0, -2.0 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "ShortsLeg", Vector3.new(0.72, 0.35, 0.82) * s, DARK, CFrame.new(side * 0.42 * s, -2.3 * s, 0))
		for k = 0, 2 do
			ball(model, torso, "Stud", 0.08 * s, STUD, CFrame.new(side * (0.18 + k * 0.22) * s, -2.42 * s, -0.42 * s), Enum.Material.Metal)
		end
	end
	box(model, torso, "Neck", Vector3.new(0.5, 0.45, 0.5) * s, PINK_SHADE, CFrame.new(0, 1.1 * s, 0))

	-- A cat-like head: pointed ears, big slanted eyes, a dark crest.
	local headBase = CFrame.new(0, 1.25 * s, 0)
	local headOffset = CFrame.new(0, 0.5 * s, 0)
	local head, headWeld = egg(model, torso, "Head", Vector3.new(0.82, 0.98, 0.86) * s, PINK, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.42 * s
	for _, side in ipairs({ -1, 1 }) do
		-- Tall, pointed cat ears.
		local ear = CFrame.new(side * 0.24 * s, 0.55 * s, 0.05 * s) * CFrame.Angles(0, 0, side * -0.12)
		box(model, head, "Ear", Vector3.new(0.36, 0.3, 0.14) * s, PINK, ear)
		box(model, head, "EarMid", Vector3.new(0.24, 0.2, 0.14) * s, PINK, ear * CFrame.new(side * 0.03 * s, 0.2 * s, 0))
		box(model, head, "EarTip", Vector3.new(0.12, 0.14, 0.14) * s, PINK, ear * CFrame.new(side * 0.06 * s, 0.34 * s, 0))
		box(model, head, "EarInner", Vector3.new(0.16, 0.3, 0.15) * s, PINK_SHADE, ear * CFrame.new(side * 0.02 * s, 0.08 * s, -0.01 * s))
		-- Big pink eyes.
		local eye = CFrame.new(side * 0.19 * s, 0.06 * s, hf + 0.03 * s) * CFrame.Angles(0, 0, side * -0.22)
		egg(model, head, "Eye", Vector3.new(0.28, 0.2, 0.08) * s, EYE, eye, Enum.Material.Neon)
		egg(model, head, "Pupil", Vector3.new(0.1, 0.12, 0.09) * s, PINK_SHADE, eye)
		box(model, head, "EyeLine", Vector3.new(0.32, 0.035, 0.09) * s, PINK_SHADE, eye * CFrame.new(0, 0.1 * s, 0))
	end
	box(model, head, "Mouth", Vector3.new(0.16, 0.04, 0.06) * s, PINK_SHADE, CFrame.new(0, -0.3 * s, hf + 0.05 * s))
	box(model, head, "Nose", Vector3.new(0.05, 0.14, 0.06) * s, PINK_SHADE, CFrame.new(0, -0.1 * s, hf + 0.03 * s))

	-- Slim arms: dark stripes, studded wristbands, a skull on the right hand.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		egg(model, torso, "Shoulder", Vector3.new(0.75, 0.62, 0.75) * s, PINK_LIGHT, CFrame.new(side * 1.12 * s, 0.72 * s, 0))
		box(model, torso, "ShoulderLine", Vector3.new(0.06, 0.06, 0.7) * s, DARK, CFrame.new(side * 1.2 * s, 0.9 * s, 0))
		local base = CFrame.new(side * 1.2 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.05 * s, 0)
		local arm, weld = box(model, torso, a[1], Vector3.new(0.5, 2.1, 0.5) * s, PINK, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		-- Segmented upper arm.
		for k = 0, 2 do
			box(model, arm, "Segment", Vector3.new(0.54, 0.04, 0.54) * s, PINK_SHADE, CFrame.new(0, (0.75 - k * 0.25) * s, 0))
		end
		-- A studded navy bracer with a gold skull.
		box(model, arm, "Bracer", Vector3.new(0.62, 0.8, 0.62) * s, DARK, CFrame.new(0, -0.6 * s, 0))
		for row = 0, 1 do
			studBand(model, arm, (-0.32 - row * 0.56) * s, 0.64 * s, 0.64 * s, 6)
		end
		skull(model, arm, CFrame.new(0, -0.6 * s, -0.33 * s), 0.3 * s)
		if a[1] == "ArmL" then
			sunSkull(model, arm, CFrame.new(-0.27 * s, 0.55 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), 0.36 * s)
		end
		local hand = box(model, arm, "Hand", Vector3.new(0.5, 0.48, 0.42) * s, PINK, CFrame.new(0, -1.25 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.1, 0.3, 0.12) * s, PINK_SHADE, CFrame.new(f * 0.12 * s, -0.34 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Pink legs, dark-rimmed knee pads, a stripe down each shin.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.42 * s, -2.1 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local leg, weld = box(model, torso, "Leg" .. i, Vector3.new(0.58, 2.4, 0.58) * s, PINK, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.66, 1.0, 0.66) * s, PINK_LIGHT, CFrame.new(0, 0.62 * s, 0))
		box(model, leg, "KneePad", Vector3.new(0.48, 0.42, 0.14) * s, PINK_LIGHT, CFrame.new(0, 0.0, -0.33 * s))
		box(model, leg, "Shin", Vector3.new(0.6, 0.8, 0.6) * s, PINK_SHADE, CFrame.new(0, -0.65 * s, 0.02 * s))
		box(model, leg, "Foot", Vector3.new(0.58, 0.28, 0.9) * s, PINK_SHADE, CFrame.new(0, -1.3 * s, -0.15 * s))
	end
	return model, rig
end

return KillerQueenStand
end

-- ======================================================================
-- MODULE: KiraVFX
-- ======================================================================
__modules["KiraVFX"] = function()
--[[
	TuskActVFX.KiraVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.KiraVFX)

	Client visuals for Yoshikage Kira / KILLER QUEEN. Blocky.
	  * Killer Queen (KillerQueenStand) floats behind him with a lilac aura;
	    Kira stands calm and composed
	  * KILLER QUEEN COMBO: pink strikes; the 4th is a reaching chop
	  * FIRST BOMB: Killer Queen's hand reaches out; whoever it touches gets
	    a pulsing pink outline and a skull over their head ("KILLER QUEEN
	    HAS ALREADY TOUCHED IT"). The "click": his thumb comes up, "CLICK",
	    and they explode (a flash, a fireball, smoke, debris)
	  * SHEER HEART ATTACK: a little grey tank with a skull face and treads
	    rolls after its target, "LOOK HERE!" popping up as it goes, then
	    explodes
	  * STRAY CAT AIR BOMBS: three faint, wobbling air bubbles drift out and
	    burst
	  * BITES THE DUST: "BITES THE DUST" over his head; everyone marked gets
	    a skull; they explode; then the world tints, a clock ring sweeps
	    backwards and he's back where he stood
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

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
local KillerQueenStand = __require("KillerQueenStand")

local KiraVFX = {}
local ACT = 26
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, KillerQueenStand.build, { Aura = KillerQueenStand.Aura, AuraLight = KillerQueenStand.AuraLight, Offset = KillerQueenStand.Offset })

local PINK = Color3.fromRGB(240, 150, 210)
local LILAC = Color3.fromRGB(200, 150, 240)
local FIRE = Color3.fromRGB(255, 150, 60)
local FIRE_HOT = Color3.fromRGB(255, 236, 160)
local SMOKE = Color3.fromRGB(90, 84, 92)
local TANK = Color3.fromRGB(150, 156, 170)
local TANK_DARK = Color3.fromRGB(70, 74, 86)

local stanced = {}
local bombs = {} -- [target] = { Highlight, Label }
local tanks = {} -- [id] = { Model parts, Target cframe }
local bubbles = {} -- [id] = { Part }
local marks = {} -- [target] = billboard

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function label(adornee, text, color, duration, size, offset, font)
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
	t.Font = font or Enum.Font.Bangers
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
	return bb
end

-- A Killer Queen explosion: a white flash, an orange fireball, smoke, debris.
local function explosion(at, radius)
	radius = radius or 6
	VFXLib.flash(at, FIRE_HOT, radius * 1.5, 20, 0.12)
	local ball = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = FIRE, Transparency = 0.1 })
	local core = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = FIRE_HOT, Transparency = 0 })
	VFXLib.animate(0.45, function(a)
		local d = radius * 1.6 * VFXLib.easeOut(a)
		ball.Size = Vector3.new(d, d, d)
		core.Size = Vector3.new(d * 0.6, d * 0.6, d * 0.6)
		ball.Transparency = 0.1 + 0.9 * a
		core.Transparency = a
		ball.Color = FIRE:Lerp(SMOKE, a)
	end, function()
		ball:Destroy()
		core:Destroy()
	end)
	for _ = 1, 8 do
		local puff = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(at), Color = SMOKE, Transparency = 0.3, Material = Enum.Material.SmoothPlastic })
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8 + 0.2, math.random() - 0.5).Unit
		local dist = radius * (0.5 + math.random() * 0.6)
		VFXLib.animate(0.9 + math.random() * 0.4, function(a)
			local e = VFXLib.easeOut(a)
			puff.CFrame = CFrame.new(at + dir * dist * e + Vector3.new(0, a * 2, 0))
			local d = 2 + a * radius * 0.6
			puff.Size = Vector3.new(d, d, d)
			puff.Transparency = 0.3 + 0.7 * a
		end, function()
			puff:Destroy()
		end)
	end
	VFXLib.burst(at, { Count = 14, Color = FIRE, Speed = 22, Lifetime = 0.5 })
	TuskVFX.CreateRotationalShockwave(CFrame.new(at) * CFrame.Angles(0, 0, 0), { Radius = radius, Layers = 2, Color = FIRE, Color2 = PINK, Particles = 1, Width = 0.5 })
	VFXLib.sound(sounds.AwakeningBurst or sounds.Swing, at, 0.8, 0.8)
	CameraFX.shakeAt(at, 1.0, 60)
end

-- Clear a primed bomb's markings.
local function unmark(target)
	local b = bombs[target]
	bombs[target] = nil
	if b then
		if b.Highlight.Parent then
			b.Highlight:Destroy()
		end
		if b.Label and b.Label.Parent then
			b.Label:Destroy()
		end
	end
end

-- A skull hanging over someone's head until removed (or `time` runs out).
local function skullOver(target, time, color)
	local head = target:FindFirstChild("Head")
	if not head then
		return nil
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(60, 60)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = head
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.Text = "☠"
	t.TextColor3 = color or PINK
	t.TextStrokeTransparency = 0.2
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	VFXLib.animate(time or 8, function()
		if t.Parent then
			t.TextTransparency = 0.15 + 0.25 * math.sin(os.clock() * 6)
		end
	end, function()
		if bb.Parent then
			bb:Destroy()
		end
	end)
	return bb
end

---------------------------------------------------------------------------
-- Sheer Heart Attack: a little tank with a skull face and treads
---------------------------------------------------------------------------
local function buildTank()
	local parts = {}
	local function add(name, size, offset, color, material)
		local p = VFXLib.part({ Size = size, Color = color, Material = material or Enum.Material.Metal })
		p.Name = name
		table.insert(parts, { Part = p, Offset = offset })
	end
	add("Hull", Vector3.new(1.5, 0.9, 1.7), CFrame.new(0, 0.75, 0), TANK)
	add("Dome", Vector3.new(1.1, 0.6, 1.1), CFrame.new(0, 1.35, 0.1), TANK)
	for _, side in ipairs({ -1, 1 }) do
		add("Tread", Vector3.new(0.4, 0.6, 1.9), CFrame.new(side * 0.88, 0.32, 0), TANK_DARK, Enum.Material.SmoothPlastic)
		for k = -1, 1 do
			add("Wheel", Vector3.new(0.42, 0.3, 0.3), CFrame.new(side * 0.88, 0.32, k * 0.6), Color3.fromRGB(40, 42, 50), Enum.Material.SmoothPlastic)
		end
	end
	-- The skull face on the front.
	add("Face", Vector3.new(0.9, 0.7, 0.1), CFrame.new(0, 0.85, -0.88), Color3.fromRGB(236, 232, 238), Enum.Material.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		add("Eye", Vector3.new(0.22, 0.22, 0.12), CFrame.new(side * 0.2, 0.95, -0.9), Color3.fromRGB(40, 20, 50), Enum.Material.SmoothPlastic)
	end
	add("Teeth", Vector3.new(0.5, 0.06, 0.12), CFrame.new(0, 0.62, -0.9), Color3.fromRGB(40, 20, 50), Enum.Material.SmoothPlastic)
	add("Antenna", Vector3.new(0.06, 0.6, 0.06), CFrame.new(0.3, 1.8, 0.2), TANK_DARK)
	return parts
end

local function placeTank(job)
	local cf = job.CFrame
	for _, e in ipairs(job.Parts) do
		e.Part.CFrame = cf * e.Offset
	end
end

local function spawnTank(data)
	local dir = data.Direction or Vector3.new(0, 0, -1)
	local job = { Parts = buildTank(), CFrame = CFrame.lookAt(data.Position, data.Position + dir), Goal = CFrame.lookAt(data.Position, data.Position + dir), NextShout = os.clock() + 1.2 }
	tanks[data.Id] = job
	placeTank(job)
	local anchor = job.Parts[1].Part
	label(anchor, "LOOK HERE!", FIRE_HOT, 1.2, 200, Vector3.new(0, 2.5, 0))
	-- Never left behind.
	task.delay(12, function()
		if tanks[data.Id] == job then
			tanks[data.Id] = nil
			for _, e in ipairs(job.Parts) do
				e.Part:Destroy()
			end
		end
	end)
end

local function stepTanks(dt)
	for _, job in pairs(tanks) do
		job.CFrame = job.CFrame:Lerp(job.Goal, math.min(1, dt * 10))
		placeTank(job)
		if os.clock() >= job.NextShout then
			job.NextShout = os.clock() + 1.6
			label(job.Parts[1].Part, "LOOK HERE!", FIRE_HOT, 1.0, 170, Vector3.new(0, 2.5, 0))
		end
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
	TuskAnimation.play(character, "KR_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.8 or 0.8, 1, -3.2), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.05 + index * 0.05)
	Common.swipe(root, index % 2 == 1 and 1 or -1, index % 2 == 1 and pal.Main or pal.Second)
end

local function onFinisher(data)
	Common.finisher(data, pal)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "FirstBomb" then
		if phase == "Reach" and character and root then
			TuskAnimation.play(character, "KRReach")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.5, 1, -3.2), Duration = (data.Windup or 0.2) + 0.35 })
		elseif phase == "Touch" and typeof(data.Target) == "Instance" then
			local target = data.Target
			unmark(target)
			local h = Instance.new("Highlight")
			h.Name = "KillerQueenBomb"
			h.FillColor = PINK
			h.FillTransparency = 0.8
			h.OutlineColor = PINK
			h.Adornee = target
			h.Parent = target
			local bb = skullOver(target, data.Time or 8, PINK)
			bombs[target] = { Highlight = h, Label = bb }
			VFXLib.animate(data.Time or 8, function()
				if h.Parent then
					h.OutlineTransparency = 0.2 + 0.4 * (0.5 + 0.5 * math.sin(os.clock() * 7))
				end
			end, function()
				if bombs[target] and bombs[target].Highlight == h then
					unmark(target)
				end
			end)
			if data.Position then
				TuskVFX.CreateImpactStar(data.Position, { Size = 2, Rays = 5, Color = PINK, Color2 = Color3.new(1, 1, 1), Duration = 0.12 })
			end
			label(target:FindFirstChild("Head"), "KILLER QUEEN HAS ALREADY TOUCHED IT", PINK, 1.8, 360, Vector3.new(0, 4, 0))
		elseif phase == "Click" and character and root then
			TuskAnimation.play(character, "KRClick")
			label(character:FindFirstChild("Head"), "CLICK", Color3.new(1, 1, 1), 0.8, 140, Vector3.new(1.5, 1.5, 0))
		elseif phase == "Boom" and data.Position then
			for target in pairs(bombs) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and (tr.Position - data.Position).Magnitude < 6 then
					unmark(target)
				end
			end
			explosion(data.Position, data.Radius or 7)
		elseif phase == "Fizzle" and typeof(data.Target) == "Instance" then
			unmark(data.Target)
		elseif phase == "Miss" and data.Position then
			VFXLib.burst(data.Position, { Count = 5, Color = PINK, Speed = 8, Lifetime = 0.25 })
		end
	elseif move == "SheerHeartAttack" then
		if phase == "Summon" and character and root then
			TuskAnimation.play(character, "KRSummon")
			label(character:FindFirstChild("Head"), "SHEER HEART ATTACK", LILAC, 1.4, 300)
		elseif phase == "Spawn" and data.Position and data.Id then
			spawnTank(data)
		elseif phase == "Move" and data.Id and tanks[data.Id] and data.Position then
			local dir = data.Direction or Vector3.new(0, 0, -1)
			tanks[data.Id].Goal = CFrame.lookAt(data.Position, data.Position + dir)
		elseif phase == "Explode" and data.Position then
			local job = data.Id and tanks[data.Id]
			if job then
				tanks[data.Id] = nil
				for _, e in ipairs(job.Parts) do
					e.Part:Destroy()
				end
			end
			explosion(data.Position + Vector3.new(0, 1, 0), data.Radius or 9)
		end
	elseif move == "StrayCat" then
		if phase == "Blow" and character and root then
			TuskAnimation.play(character, "KRBlow")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0.6, 1, -2.6), Duration = (data.Windup or 0.25) + 0.3 })
		elseif phase == "Fire" and data.From then
			for k, dir in ipairs(data.Directions or {}) do
				local id = data.Ids and data.Ids[k]
				local b = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(data.From), Color = Color3.fromRGB(220, 235, 255), Material = Enum.Material.Glass, Transparency = 0.75 })
				local job = { Part = b }
				if id then
					bubbles[id] = job
				end
				local from, speed = data.From, data.Speed or 18
				VFXLib.animate(data.Life or 3, function(a)
					if not b.Parent then
						return
					end
					local t = a * (data.Life or 3)
					local wobble = 1 + 0.08 * math.sin(os.clock() * 9 + k)
					b.Size = Vector3.new(2 * wobble, 2 / wobble, 2 * wobble)
					b.CFrame = CFrame.new(from + dir * speed * t + Vector3.new(0, math.sin(t * 3 + k) * 0.3, 0))
				end, function()
					if b.Parent then
						b:Destroy()
					end
					if id and bubbles[id] == job then
						bubbles[id] = nil
					end
				end)
			end
		elseif phase == "Pop" then
			local job = data.Id and bubbles[data.Id]
			if job then
				bubbles[data.Id] = nil
				if job.Part.Parent then
					job.Part:Destroy()
				end
			end
			if data.Position then
				if data.Hit then
					explosion(data.Position, 6)
				else
					VFXLib.burst(data.Position, { Count = 6, Color = Color3.fromRGB(220, 235, 255), Speed = 8, Lifetime = 0.25 })
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- BITES THE DUST
---------------------------------------------------------------------------
local function clockRing(at, backwards)
	local ring = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(at), Color = LILAC, Material = Enum.Material.ForceField, Transparency = 0.4 })
	VFXLib.animate(0.7, function(a)
		local k = backwards and (1 - a) or a
		local d = 80 * VFXLib.easeOut(k)
		ring.Size = Vector3.new(d, d, d)
		ring.Transparency = 0.4 + 0.6 * a
	end, function()
		ring:Destroy()
	end)
	-- A clock hand sweeping anticlockwise.
	local hand = VFXLib.part({ Size = Vector3.new(0.3, 0.1, 8), Color = Color3.fromRGB(240, 220, 255), Transparency = 0.2 })
	VFXLib.animate(0.9, function(a)
		local ang = (backwards and -1 or 1) * a * math.pi * 4
		hand.CFrame = CFrame.new(at + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -4)
		hand.Transparency = 0.2 + 0.8 * a
	end, function()
		hand:Destroy()
	end)
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character and root then
		TuskAnimation.play(character, "KRBTD")
		TuskStand.action(character, "Loom", { Target = CFrame.new(1.4, 2.4, 2.2), Duration = (data.Windup or 0.8) + 0.6 })
		label(character:FindFirstChild("Head"), "KILLER QUEEN: BITES THE DUST", LILAC, 2.2, 400)
		VFXLib.sound(sounds.AwakeningBuild, root, 0.6, 0.85)
	elseif data.Phase == "Set" then
		for _, target in ipairs(data.Marked or {}) do
			if typeof(target) == "Instance" and target.Parent then
				local old = marks[target]
				if old and old.Parent then
					old:Destroy()
				end
				marks[target] = skullOver(target, (data.Delay or 3) + 0.3, Color3.fromRGB(255, 120, 150))
			end
		end
		if data.Position then
			clockRing(data.Position, false)
		end
	elseif data.Phase == "Boom" then
		for target, bb in pairs(marks) do
			if bb.Parent then
				bb:Destroy()
			end
			marks[target] = nil
		end
		for _, at in ipairs(data.Positions or {}) do
			explosion(at, 6)
		end
	elseif data.Phase == "Rewind" and data.Position then
		-- Time goes back (for him).
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "BitesTheDust"
		cc.Parent = Lighting
		VFXLib.animate(0.8, function(a)
			local k = 1 - a
			cc.Saturation = -0.7 * k
			cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(220, 190, 255), k)
		end, function()
			cc:Destroy()
		end)
		clockRing(data.Position, true)
		if character then
			label(character:FindFirstChild("Head"), "TIME REWINDS", Color3.new(1, 1, 1), 1.4, 240)
			if character == (localPlayer and localPlayer.Character) then
				CameraFX.fovPunch(-10, 0.5)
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
				TuskAnimation.hold(character, "KiraStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "KiraStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
	for target in pairs(bombs) do
		if not target.Parent then
			unmark(target)
		end
	end
end

function KiraVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		onFinisher(data)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function KiraVFX.step(dt)
	dt = dt or 1 / 60
	stepTanks(dt)
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return KiraVFX
end
end
