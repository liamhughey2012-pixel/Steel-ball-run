--[[
	Pucci_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Enrico Pucci (Part 6): Whitesnake.
	Its other half is Pucci_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "pucci" or __expect.Side ~= "client") then
		error("this is the code for Pucci_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Pucci_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: PucciVFX
-- ======================================================================
__modules["PucciVFX"] = function()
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

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig"))
local TuskStandModels = __require("TuskStandModels")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local Cutscenes = __require("Cutscenes")
local WhitesnakeStand = __require("WhitesnakeStand")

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
end

-- ======================================================================
-- MODULE: WhitesnakeStand
-- ======================================================================
__modules["WhitesnakeStand"] = function()
--[[
	TuskActVFX.WhitesnakeStand  (StarterPlayerScripts.SpinClient.TuskActVFX.WhitesnakeStand)

	WHITESNAKE (Enrico Pucci, Part 6), blocky, matched to the art:
	  * a big, muscular GREY-LAVENDER body written all over with the
	    letters of DNA (A, T, G, C) in darker lines
	  * a black open VEST down the chest and back studded with gold, a
	    black COLLAR with gold spikes, a black belt with gold studs
	  * a black helmet crowned with tall black SPIKES, a black MASK band
	    over its eyes (pale slits), a grey lower face, dark lips
	  * black wristbands; GOLD CLAWS on its fingertips; a shining DISC in
	    one hand; black boots with gold studs
	Registered with TuskStandModels by PucciVFX, so TuskStand floats it
	behind him with a pale aura.
]]

local WhitesnakeStand = {}

local SKIN = Color3.fromRGB(178, 174, 202)
local SKIN_SHADE = Color3.fromRGB(132, 128, 160)
local LETTER = Color3.fromRGB(110, 106, 140)
local BLACK = Color3.fromRGB(26, 22, 36)
local BLACK_LIGHT = Color3.fromRGB(52, 46, 66)
local GOLD = Color3.fromRGB(222, 176, 70)
local FACE = Color3.fromRGB(206, 204, 222)
local EYE = Color3.fromRGB(240, 240, 250)
local DISC = Color3.fromRGB(210, 220, 235)

WhitesnakeStand.Aura = Color3.fromRGB(200, 196, 230)
WhitesnakeStand.AuraLight = Color3.fromRGB(240, 236, 255)
WhitesnakeStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

local function egg(model, parent, name, size, color, cf, material)
	local p, w = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p, w
end

local function ball(model, parent, name, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(d, d, d), color, cf, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- The DNA letters written over a part's faces.
local LETTERS = "A T G C T A G C A T C G\nG C A T G A T C C G T A\nT A C G A T G C T A G C\nC G T A C T A G G C A T"
local function dna(part, faces)
	for _, face in ipairs(faces) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DNA"
		gui.Face = face
		gui.CanvasSize = Vector2.new(200, 200)
		gui.LightInfluence = 1
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Text = LETTERS
		t.TextColor3 = LETTER
		t.TextTransparency = 0.25
		t.Rotation = 0
		t.Parent = gui
		gui.Parent = part
	end
end

local ALL = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }

local function studs(model, parent, cf, count, gap, d)
	for k = 0, count - 1 do
		ball(model, parent, "Stud", d, GOLD, cf * CFrame.new(0, -k * gap, 0), Enum.Material.Metal)
	end
end

function WhitesnakeStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "Whitesnake"
	local rig = { Joints = {} }

	-- A broad, muscular chest written with DNA letters.
	local tsize = Vector3.new(2.3, 1.95, 1.15) * s
	local torso = newPart(model, "Body", tsize, SKIN)
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	dna(torso, ALL)
	local front = -tsize.Z / 2
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "PecLine", Vector3.new(0.75, 0.05, 0.04) * s, SKIN_SHADE, CFrame.new(side * 0.42 * s, 0.05 * s, front - 0.02 * s) * CFrame.Angles(0, 0, side * 0.12))
		-- The black open vest: a panel down each side of the chest and back,
		-- gold studs down its edge.
		box(model, torso, "Vest", Vector3.new(0.7, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.82 * s, 0, front - 0.04 * s))
		box(model, torso, "VestBack", Vector3.new(0.95, 1.97, 0.06) * s, BLACK, CFrame.new(side * 0.68 * s, 0, -front + 0.04 * s))
		box(model, torso, "VestSide", Vector3.new(0.06, 1.97, tsize.Z / s + 0.08) * s, BLACK, CFrame.new(side * (tsize.X / 2 + 0.03 * s), 0, 0))
		studs(model, torso, CFrame.new(side * 0.5 * s, 0.75 * s, front - 0.09 * s), 5, 0.36 * s, 0.1 * s)
	end
	box(model, torso, "AbLine", Vector3.new(0.05, 0.9, 0.04) * s, SKIN_SHADE, CFrame.new(0, -0.45 * s, front - 0.02 * s))
	-- The waist, a black studded belt, black trunks.
	local waist = box(model, torso, "Waist", Vector3.new(1.65, 0.7, 0.95) * s, SKIN, CFrame.new(0, -1.3 * s, 0))
	dna(waist, { Enum.NormalId.Front, Enum.NormalId.Back })
	box(model, torso, "Belt", Vector3.new(1.75, 0.22, 1.02) * s, BLACK, CFrame.new(0, -1.62 * s, 0))
	for k = -3, 3 do
		ball(model, torso, "Stud", 0.09 * s, GOLD, CFrame.new(k * 0.24 * s, -1.62 * s, -0.53 * s), Enum.Material.Metal)
	end
	box(model, torso, "Trunks", Vector3.new(1.7, 0.5, 1.0) * s, BLACK_LIGHT, CFrame.new(0, -1.95 * s, 0))
	-- The black collar with gold spikes.
	box(model, torso, "Neck", Vector3.new(0.6, 0.4, 0.6) * s, SKIN_SHADE, CFrame.new(0, 1.12 * s, 0))
	box(model, torso, "Collar", Vector3.new(1.0, 0.24, 0.85) * s, BLACK, CFrame.new(0, 1.0 * s, 0))
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		box(model, torso, "CollarSpike", Vector3.new(0.08, 0.22, 0.08) * s, GOLD, CFrame.new(math.cos(a) * 0.48 * s, 1.0 * s, math.sin(a) * 0.4 * s) * CFrame.Angles(math.sin(a) * 1.2, 0, -math.cos(a) * 1.2), Enum.Material.Metal)
	end
	-- Rounded shoulders.
	for _, side in ipairs({ -1, 1 }) do
		egg(model, torso, "Shoulder", Vector3.new(0.95, 0.85, 0.95) * s, SKIN, CFrame.new(side * 1.3 * s, 0.68 * s, 0))
	end

	-- The head: a black helmet crowned with tall spikes, a black mask
	-- band over pale slit eyes, a grey lower face.
	local hs = s * 1.2
	local headBase = CFrame.new(0, 1.35 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * hs, 0)
	local hsize = Vector3.new(0.8, 1.0, 0.88) * hs
	local head, headWeld = egg(model, torso, "Head", hsize, FACE, headBase * headOffset)
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -hsize.Z / 2
	egg(model, head, "Helmet", Vector3.new(0.84, 0.6, 0.92) * hs, BLACK, CFrame.new(0, 0.24 * hs, 0.01 * hs))
	box(model, head, "Mask", Vector3.new(0.78, 0.2, 0.1) * hs, BLACK, CFrame.new(0, 0.06 * hs, hf + 0.05 * hs))
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.16, 0.05, 0.05) * hs, EYE, CFrame.new(side * 0.15 * hs, 0.06 * hs, hf - 0.01 * hs) * CFrame.Angles(0, 0, side * -0.15), Enum.Material.Neon)
	end
	box(model, head, "Lips", Vector3.new(0.18, 0.05, 0.04) * hs, BLACK_LIGHT, CFrame.new(0, -0.27 * hs, hf + 0.02 * hs))
	box(model, head, "NoseLine", Vector3.new(0.03, 0.14, 0.04) * hs, SKIN_SHADE, CFrame.new(0, -0.08 * hs, hf + 0.01 * hs))
	-- The crown of spikes, tallest in the middle.
	for k = -2, 2 do
		local tall = 0.75 - math.abs(k) * 0.12
		box(model, head, "CrownSpike", Vector3.new(0.12, tall, 0.12) * hs, BLACK, CFrame.new(k * 0.16 * hs, (0.5 + tall / 2) * hs, -0.1 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
		box(model, head, "CrownTip", Vector3.new(0.07, 0.12, 0.07) * hs, BLACK_LIGHT, CFrame.new(k * 0.16 * hs - k * 0.012 * hs * tall * 8, (0.5 + tall + 0.04) * hs, -0.14 * hs + math.abs(k) * 0.05 * hs) * CFrame.Angles(-0.12, 0, -k * 0.12))
	end

	-- Big DNA-lettered arms: black wristbands, gold claws, a disc in the left hand.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.5 * s, 0.35 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local asize = Vector3.new(0.75, 2.2, 0.75) * s
		local arm, weld = box(model, torso, a[1], asize, SKIN, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		dna(arm, ALL)
		box(model, arm, "Wristband", Vector3.new(0.82, 0.45, 0.82) * s, BLACK, CFrame.new(0, -0.85 * s, 0))
		local hand = box(model, arm, "Hand", Vector3.new(0.68, 0.58, 0.6) * s, SKIN, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			local finger = box(model, hand, "Finger", Vector3.new(0.13, 0.32, 0.13) * s, SKIN, CFrame.new(f * 0.16 * s, -0.42 * s, -0.08 * s))
			box(model, finger, "Claw", Vector3.new(0.09, 0.14, 0.09) * s, GOLD, CFrame.new(0, -0.2 * s, -0.02 * s) * CFrame.Angles(0, math.pi / 4, 0), Enum.Material.Metal)
		end
		if a[1] == "ArmL" then
			local disc = box(model, hand, "Disc", Vector3.new(0.05, 0.75, 0.75) * s, DISC, CFrame.new(0.05 * s, -0.4 * s, -0.25 * s) * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Glass)
			disc.Shape = Enum.PartType.Cylinder
			disc.Reflectance = 0.4
		else
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- DNA-lettered legs, black boots strapped with gold studs.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.5 * s, -2.2 * s, 0)
		local offset = CFrame.new(0, -1.25 * s, 0)
		local lsize = Vector3.new(0.8, 2.5, 0.8) * s
		local leg, weld = box(model, torso, "Leg" .. i, lsize, SKIN, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		dna(leg, ALL)
		egg(model, leg, "Knee", Vector3.new(0.6, 0.5, 0.25) * s, SKIN_SHADE, CFrame.new(0, 0.05 * s, -0.42 * s))
		box(model, leg, "Boot", Vector3.new(0.86, 0.8, 0.92) * s, BLACK, CFrame.new(0, -1.0 * s, -0.04 * s))
		box(model, leg, "BootStrap", Vector3.new(0.88, 0.1, 0.94) * s, BLACK_LIGHT, CFrame.new(0, -0.8 * s, -0.04 * s))
		ball(model, leg, "Stud", 0.1 * s, GOLD, CFrame.new(side * 0.44 * s, -0.8 * s, -0.04 * s), Enum.Material.Metal)
		box(model, leg, "Toe", Vector3.new(0.74, 0.3, 0.4) * s, BLACK, CFrame.new(0, -1.25 * s, -0.55 * s))
	end
	return model, rig
end

return WhitesnakeStand
end
end
