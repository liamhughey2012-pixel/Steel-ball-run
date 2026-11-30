--[[
	Dragona_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Dragona Joestar (Part 9): Smooth Operators, a swarm of tiny operators that moves people: shift, relocate, slide, a swarm pile-up.
	Its other half is Dragona_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "dragona" or __expect.Side ~= "client") then
		error("this is the code for Dragona_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Dragona_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: SmoothOperatorsStand
-- ======================================================================
__modules["SmoothOperatorsStand"] = function()
--[[
	TuskActVFX.SmoothOperatorsStand  (StarterPlayerScripts.SpinClient.TuskActVFX.SmoothOperatorsStand)

	The swarm for Dragona's moveset, blocky: a little crew of gold
	"operators" that crawl on tank treads and reach out with long arms.
	  * each one: a rounded gold body leaning forward, a domed head with a
	    visor band and two big round goggle eyes, grey tank treads (wheels at
	    both ends, ridges on top) instead of legs, and two long jointed arms
	    stretched forward, ending in pointed three-finger hands
	  * a bigger "leader" in the middle and two side operators that throw
	    themselves forward on a punch (the ArmL / ArmR joints)
	The core part is invisible: what you see is just the crew.
	Registered with TuskStandModels by SmoothOperatorsVFX, so TuskStand
	floats it with a gold aura.
]]

local SmoothOperatorsStand = {}

local GOLD = Color3.fromRGB(234, 192, 72)
local GOLD_DARK = Color3.fromRGB(176, 132, 38)
local GOLD_LIGHT = Color3.fromRGB(255, 228, 130)
local TREAD = Color3.fromRGB(128, 128, 136)
local TREAD_DARK = Color3.fromRGB(70, 70, 78)
local RIM = Color3.fromRGB(205, 200, 190)
local PUPIL = Color3.fromRGB(34, 28, 20)

SmoothOperatorsStand.Aura = Color3.fromRGB(246, 206, 90)
SmoothOperatorsStand.AuraLight = Color3.fromRGB(255, 240, 190)
SmoothOperatorsStand.Offset = CFrame.new(2.2, 1.0, 2.4)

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

-- A rounded (egg / dome) part: a block with a sphere mesh fills its size.
local function blob(model, parent, name, size, color, cf, material)
	local p = box(model, parent, name, size, color, cf, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- A wheel / disc: Roblox cylinders run along X, so `cf` should turn X to
-- the axle (wheels) or to -Z (eyes).
local function cyl(model, parent, name, length, d, color, cf, material)
	local p = box(model, parent, name, Vector3.new(length, d, d), color, cf, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local FACE = CFrame.Angles(0, math.pi / 2, 0) -- cylinder axis pointing forward

-- One operator crawling forward (-Z), the bottom of its treads at `cf`,
-- `u` studs per unit. `lite` skips the small details (for far-off ones).
local function operator(model, parent, cf, u, lite)
	-- Tank treads instead of legs.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.42 * u
		box(model, parent, "OpTread", Vector3.new(0.3, 0.42, 1.1) * u, TREAD, cf * CFrame.new(x, 0.21 * u, 0.05 * u))
		for _, z in ipairs({ -0.52, 0.62 }) do
			cyl(model, parent, "OpWheel", 0.31 * u, 0.44 * u, TREAD_DARK, cf * CFrame.new(x, 0.21 * u, z * u))
		end
		if not lite then
			for _, z in ipairs({ -0.3, 0.05, 0.4 }) do
				box(model, parent, "OpRidge", Vector3.new(0.34, 0.07, 0.1) * u, TREAD_DARK, cf * CFrame.new(x, 0.43 * u, z * u))
			end
		end
	end
	-- Hips between the treads, then the body leaning forward.
	box(model, parent, "OpHips", Vector3.new(0.6, 0.22, 0.5) * u, GOLD_DARK, cf * CFrame.new(0, 0.34 * u, 0.1 * u))
	local lean = cf * CFrame.new(0, 0.42 * u, 0.15 * u) * CFrame.Angles(-0.55, 0, 0)
	local torso = blob(model, parent, "OpBody", Vector3.new(0.72, 0.95, 0.62) * u, GOLD, lean * CFrame.new(0, 0.42 * u, 0))
	-- The domed head, sitting forward on the top of the body.
	local head = blob(model, torso, "OpHead", Vector3.new(0.78, 0.6, 0.72) * u, GOLD, CFrame.new(0, 0.42 * u, -0.08 * u) * CFrame.Angles(0.35, 0, 0))
	box(model, head, "OpVisor", Vector3.new(0.7, 0.12, 0.2) * u, GOLD_DARK, CFrame.new(0, 0.1 * u, -0.26 * u))
	for _, side in ipairs({ -1, 1 }) do
		local eyeCf = CFrame.new(side * 0.17 * u, -0.06 * u, -0.32 * u)
		cyl(model, head, "OpEye", 0.08 * u, 0.3 * u, RIM, eyeCf * FACE)
		cyl(model, head, "OpPupil", 0.06 * u, 0.15 * u, PUPIL, eyeCf * CFrame.new(0, 0, -0.04 * u) * FACE)
	end
	if not lite then
		box(model, torso, "OpPlate", Vector3.new(0.3, 0.3, 0.06) * u, GOLD_LIGHT, CFrame.new(0, -0.05 * u, -0.3 * u))
	end
	-- Two long arms stretched forward, with pointed fingers.
	for _, side in ipairs({ -1, 1 }) do
		local shoulder = lean * CFrame.new(side * 0.4 * u, 0.55 * u, -0.05 * u)
		local reach = CFrame.Angles(0.55 - 1.85, side * -0.12, 0) -- swing the arm out in front
		local upper = shoulder * reach
		box(model, parent, "OpUpperArm", Vector3.new(0.12, 0.62, 0.12) * u, GOLD, upper * CFrame.new(0, 0.3 * u, 0))
		local elbow = upper * CFrame.new(0, 0.6 * u, 0) * CFrame.Angles(-0.15, 0, 0)
		box(model, parent, "OpForearm", Vector3.new(0.11, 0.6, 0.11) * u, GOLD, elbow * CFrame.new(0, 0.3 * u, 0))
		if not lite then
			blob(model, parent, "OpElbow", Vector3.new(0.18, 0.18, 0.18) * u, GOLD_DARK, elbow)
		end
		local wrist = elbow * CFrame.new(0, 0.62 * u, 0)
		box(model, parent, "OpHand", Vector3.new(0.22, 0.14, 0.1) * u, GOLD, wrist)
		for _, f in ipairs({ -1, 0, 1 }) do
			box(model, parent, "OpFinger", Vector3.new(0.05, 0.24, 0.05) * u, GOLD_DARK, wrist * CFrame.new(f * 0.08 * u, 0.16 * u, 0) * CFrame.Angles(0, 0, -f * 0.2))
		end
	end
	return head
end

function SmoothOperatorsStand.build(scale)
	local s = (scale or 1) * 0.9
	local model = Instance.new("Model")
	model.Name = "SmoothOperators"
	local rig = { Joints = {} }

	-- The invisible core the swarm hangs off.
	local core = newPart(model, "Body", Vector3.new(1.6, 2.4, 1) * s, GOLD)
	core.Transparency = 1
	core.Anchored = true
	core.Massless = false
	core.CFrame = CFrame.new()
	model.PrimaryPart = core
	rig.Body = core

	-- The leader in the middle (its head nods and glances: the Head joint).
	local headBase = CFrame.new(0, -0.6 * s, 0)
	local headOffset = CFrame.new()
	local leaderAnchor, leaderWeld = box(model, core, "Leader", Vector3.new(0.1, 0.1, 0.1) * s, GOLD, headBase * headOffset)
	leaderAnchor.Transparency = 1
	rig.Joints.Head = { Weld = leaderWeld, Base = headBase, Offset = headOffset }
	operator(model, leaderAnchor, CFrame.new(0, 0, 0.2 * s), 1.35 * s)

	-- A couple more crawling round it, at different heights and turns.
	local cloud = {
		{ -1.3, 1.2, 0.9, 0.85, 0.25 }, { 1.25, -1.35, 1.0, 0.8, -0.3 }, { 0.2, 1.55, 1.6, 0.65, 0.05 },
	}
	for _, o in ipairs(cloud) do
		operator(model, core, CFrame.new(o[1] * s, o[2] * s, o[3] * s) * CFrame.Angles(0, o[5], 0), o[4] * s, true)
	end

	-- Two on the sides that throw themselves forward on a punch.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		local base = CFrame.new(side * 1.35 * s, 0.4 * s, -0.2 * s)
		local offset = CFrame.new(0, -1.0 * s, 0)
		local squad, weld = box(model, core, a[1], Vector3.new(0.1, 0.1, 0.1) * s, GOLD, base * offset)
		squad.Transparency = 1
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		operator(model, squad, CFrame.new(0, -0.4 * s, 0) * CFrame.Angles(0, -side * 0.15, 0), 0.9 * s)
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, 0.3 * s, -1.6 * s)
			point.Parent = squad
			rig.NailPoint = point
		end
	end
	return model, rig
end

return SmoothOperatorsStand
end

-- ======================================================================
-- MODULE: SmoothOperatorsVFX
-- ======================================================================
__modules["SmoothOperatorsVFX"] = function()
--[[
	TuskActVFX.SmoothOperatorsVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.SmoothOperatorsVFX)

	Client visuals for Dragona Joestar / SMOOTH OPERATORS. Blocky.
	  * the crew (SmoothOperatorsStand) floats at her shoulder with a gold
	    aura
	  * SWARM JABS: little gold operators on tank treads pop off each punch
	  * SHIFT: a stream of operators grabs the target and carries them
	    across the ground, and "SHIFT" pops over them
	  * RELOCATE: a gold cracked-shield sign spins over the target while
	    their guard is gone ("RELOCATED!")
	  * SMOOTH SLIDE: a gold glide streak with fading afterimages and
	    operators skating along behind
	  * OPERATORS SWARM: the swarm pours out in a ring, carries everyone to
	    one heap, then slams it with a gold shockwave
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local TuskStandModels = __require("TuskStandModels")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local Common = __require("TuskActCommon")
local TuskStand = __require("TuskStand")
local SmoothOperatorsStand = __require("SmoothOperatorsStand")

local SmoothOperatorsVFX = {}
local ACT = 47
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds

TuskStandModels.register(ACT, SmoothOperatorsStand.build, { Aura = SmoothOperatorsStand.Aura, AuraLight = SmoothOperatorsStand.AuraLight, Offset = SmoothOperatorsStand.Offset })

local PINK = pal.Main
local WHITE = pal.Second
local DARK = Color3.fromRGB(34, 28, 20)
local TREAD = Color3.fromRGB(110, 110, 118)

local marks = {} -- [target] = { Until, Parts }

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 220, (size or 220) / 5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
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
	VFXLib.animate(duration or 1.1, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
	end, function()
		bb:Destroy()
	end)
end

-- A tiny operator (gold, on tank treads, with two goggle eyes).
local function miniOp(cf, size)
	local u = size or 1
	local parts = {}
	local function add(sz, off, color, shape)
		local p = VFXLib.part({ Size = sz * u, CFrame = cf * off, Color = color, Shape = shape or Enum.PartType.Block, Material = Enum.Material.SmoothPlastic })
		table.insert(parts, { Part = p, Offset = off })
	end
	-- grey tank treads, a gold body leaning forward, two goggle eyes, two arms reaching out
	add(Vector3.new(0.18, 0.22, 0.6), CFrame.new(-0.24 * u, -0.2 * u, 0), TREAD)
	add(Vector3.new(0.18, 0.22, 0.6), CFrame.new(0.24 * u, -0.2 * u, 0), TREAD)
	add(Vector3.new(0.4, 0.5, 0.36), CFrame.new(0, 0.12 * u, 0) * CFrame.Angles(-0.5, 0, 0), PINK)
	add(Vector3.new(0.42, 0.42, 0.42), CFrame.new(0, 0.42 * u, -0.12 * u), PINK, Enum.PartType.Ball)
	add(Vector3.new(0.13, 0.13, 0.05), CFrame.new(-0.1 * u, 0.42 * u, -0.32 * u), WHITE)
	add(Vector3.new(0.13, 0.13, 0.05), CFrame.new(0.1 * u, 0.42 * u, -0.32 * u), WHITE)
	add(Vector3.new(0.06, 0.06, 0.04), CFrame.new(-0.1 * u, 0.42 * u, -0.35 * u), DARK)
	add(Vector3.new(0.06, 0.06, 0.04), CFrame.new(0.1 * u, 0.42 * u, -0.35 * u), DARK)
	add(Vector3.new(0.06, 0.06, 0.5), CFrame.new(-0.22 * u, 0.12 * u, -0.38 * u) * CFrame.Angles(0.3, 0, 0), PINK)
	add(Vector3.new(0.06, 0.06, 0.5), CFrame.new(0.22 * u, 0.12 * u, -0.38 * u) * CFrame.Angles(0.3, 0, 0), PINK)
	return {
		Move = function(_, newCf)
			for _, e in ipairs(parts) do
				e.Part.CFrame = newCf * e.Offset
			end
		end,
		Fade = function(_, a)
			for _, e in ipairs(parts) do
				e.Part.Transparency = a
			end
		end,
		Destroy = function()
			for _, e in ipairs(parts) do
				e.Part:Destroy()
			end
		end,
	}
end

-- An operator flying from a to b in an arc, then fading.
local function opFly(a, b, time, size, arc)
	local op = miniOp(CFrame.new(a), size)
	local h = arc or 2
	VFXLib.animate(time or 0.4, function(t)
		local p = a:Lerp(b, t) + Vector3.new(0, math.sin(t * math.pi) * h, 0)
		local dir = b - a
		op:Move(dir.Magnitude > 0.01 and CFrame.lookAt(p, p + Vector3.new(dir.X, 0, dir.Z) + Vector3.new(0, 0, 1e-3)) or CFrame.new(p))
		op:Fade(math.max(0, t * 3 - 2))
	end, function()
		op:Destroy()
	end)
end

local function rootPos(target)
	local tr = typeof(target) == "Instance" and target:FindFirstChild("HumanoidRootPart")
	return tr and tr.Position, tr
end

-- The cracked-shield sign over a relocated target.
local function makeMark(target, time)
	local old = marks[target]
	if old then
		for _, p in ipairs(old.Parts) do
			p:Destroy()
		end
	end
	local parts = {}
	local function add(size, color)
		local p = VFXLib.part({ Size = size, Color = color, Transparency = 0.1 })
		table.insert(parts, p)
		return p
	end
	add(Vector3.new(1.2, 1.4, 0.15), PINK)
	add(Vector3.new(0.18, 1.5, 0.2), WHITE)
	add(Vector3.new(1.5, 0.12, 0.2), WHITE)
	marks[target] = { Until = os.clock() + (time or 4), Parts = parts, Spin = 0 }
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if phase == "Miss" then
		if character then
			label(character:FindFirstChild("Head"), "NOBODY TO MOVE", WHITE, 0.7, 180)
		end
		return
	end
	if move == "Shift" and data.From and data.To then
		if character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.4, -3), Duration = 0.3 })
		end
		local time = data.Time or 0.35
		-- Operators run from her to the target, then carry them along.
		if root then
			for k = 1, 5 do
				task.delay(k * 0.03, function()
					opFly(root.Position + Vector3.new((math.random() - 0.5) * 2, 0, 0), data.From + Vector3.new((math.random() - 0.5) * 2, -1, (math.random() - 0.5) * 2), 0.18, 0.8, 1)
				end)
			end
		end
		for k = 1, 6 do
			local side = Vector3.new(math.cos(k), 0, math.sin(k)) * 1.3
			task.delay(0.15, function()
				opFly(data.From + side - Vector3.new(0, 2, 0), data.To + side - Vector3.new(0, 2, 0), time, 0.8, 0.4)
			end)
		end
		VFXLib.burst(data.From - Vector3.new(0, 2, 0), { Count = 10, Color = PINK, Speed = 10, Lifetime = 0.4 })
		local tr = typeof(data.Target) == "Instance" and data.Target:FindFirstChild("Head")
		label(tr, data.Phase == "Yank" and "SHIFT! (ASIDE)" or "SHIFT!", PINK, 0.9)
		VFXLib.sound(sounds.Swing, data.From, 0.6, 1.3)
	elseif move == "Relocate" and phase == "Mark" then
		local p = rootPos(data.Target)
		if p then
			makeMark(data.Target, data.Time)
			VFXLib.shockwave(CFrame.new(p - Vector3.new(0, 2.5, 0)), { Color = PINK, Radius = 4, Width = 0.4, Duration = 0.35 })
			for k = 1, 4 do
				opFly(p + Vector3.new(0, 0.5, 0), p + Vector3.new(math.cos(k * 1.6) * 5, -2, math.sin(k * 1.6) * 5), 0.35, 0.7, 2)
			end
			label(data.Target:FindFirstChild("Head"), "RELOCATED! NO GUARD", PINK, 1.2, 260)
		end
		if character then
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.6, -2.5), Duration = 0.3 })
		end
	elseif move == "SmoothSlide" and phase == "Glide" and data.From and data.To then
		local from, to, time = data.From, data.To, data.Time or 0.3
		local dir = to - from
		local look = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, 0, -1)
		local streak = VFXLib.part({ Size = Vector3.new(1.4, 0.12, math.max(1, dir.Magnitude)), CFrame = CFrame.lookAt((from + to) / 2 - Vector3.new(0, 2.6, 0), (from + to) / 2 - Vector3.new(0, 2.6, 0) + look), Color = PINK, Transparency = 0.3 })
		VFXLib.animate(time + 0.4, function(a)
			streak.Transparency = 0.3 + 0.7 * a
		end, function()
			streak:Destroy()
		end)
		for k = 0, 5 do
			task.delay(time * k / 5, function()
				local p = from:Lerp(to, k / 5)
				local ghost = VFXLib.part({ Size = Vector3.new(2, 5, 1), CFrame = CFrame.lookAt(p, p + look), Color = PINK, Transparency = 0.5 })
				VFXLib.animate(0.3, function(a)
					ghost.Transparency = 0.5 + 0.5 * a
				end, function()
					ghost:Destroy()
				end)
				if k % 2 == 0 then
					opFly(p - Vector3.new(0, 2, 0), p - look * 3 - Vector3.new(0, 2.4, 0), 0.3, 0.6, 0.3)
				end
			end)
		end
		if character and Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.3)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Swarm" and root then
		label(character:FindFirstChild("Head"), "OPERATORS SWARM", PINK, 1.6, 320)
		TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -3), Duration = data.Windup or 0.5 })
		-- The swarm pours out in every direction.
		local r = data.Radius or 28
		for k = 1, 16 do
			local a = k / 16 * math.pi * 2
			task.delay(k * 0.015, function()
				opFly(root.Position, root.Position + Vector3.new(math.cos(a) * r * 0.7, -2, math.sin(a) * r * 0.7), data.Windup or 0.5, 0.9, 3)
			end)
		end
		VFXLib.shockwave(CFrame.new(root.Position - Vector3.new(0, 2.5, 0)), { Color = PINK, Radius = r, Width = 0.5, Duration = data.Windup or 0.5 })
		VFXLib.sound(sounds.AwakeningBuild, root, 0.5, 1.5)
		if Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.5)
		end
	elseif data.Phase == "Carry" and data.Pile then
		for _, t in ipairs(data.Targets or {}) do
			local p = rootPos(t)
			if p then
				for k = 1, 3 do
					local off = Vector3.new(math.cos(k * 2.1), 0, math.sin(k * 2.1)) * 1.2
					opFly(p + off - Vector3.new(0, 2, 0), data.Pile + off - Vector3.new(0, 2, 0), data.Time or 0.7, 0.9, 1.5)
				end
			end
		end
		VFXLib.burst(data.Pile, { Count = 16, Color = PINK, Speed = 12, Lifetime = 0.5 })
	elseif data.Phase == "Slam" and data.Position then
		local p = data.Position
		-- Operators drop out of the sky onto the heap.
		for k = 1, 10 do
			local off = Vector3.new((math.random() - 0.5) * 6, 0, (math.random() - 0.5) * 6)
			opFly(p + off + Vector3.new(0, 14, 0), p + off - Vector3.new(0, 1, 0), 0.18, 1.2, 0)
		end
		task.delay(0.15, function()
			for k = 1, 3 do
				VFXLib.shockwave(CFrame.new(p - Vector3.new(0, 2.5, 0)), { Color = k == 2 and WHITE or PINK, Radius = 6 + k * 4, Width = 0.6, Duration = 0.3 + k * 0.1 })
			end
			VFXLib.burst(p, { Count = 30, Color = PINK, Speed = 36, Lifetime = 0.6, Direction = Vector3.new(0, 1, 0), Spread = 40 })
			VFXLib.flash(p, PINK, 6, 24, 0.4)
			for _, t in ipairs(data.Targets or {}) do
				local tp = rootPos(t)
				if tp then
					TuskVFX.CreateImpactStar(tp, { Size = 3.6, Rays = 8, Color = PINK, Color2 = WHITE, Duration = 0.22 })
				end
			end
			VFXLib.sound(sounds.Finisher, p, 0.9, 0.9)
			CameraFX.shakeAt(p, 0.9, 60)
			if character and Common.isLocal(character) then
				CameraFX.impactFrame(PINK)
			end
		end)
	end
end

---------------------------------------------------------------------------
-- Every frame: the relocate signs
---------------------------------------------------------------------------
local function stepMarks(dt)
	local t = os.clock()
	for target, m in pairs(marks) do
		local p = rootPos(target)
		if not p or not target.Parent or t > m.Until then
			marks[target] = nil
			for _, part in ipairs(m.Parts) do
				part:Destroy()
			end
		else
			m.Spin = m.Spin + dt * 2.5
			local cf = CFrame.new(p + Vector3.new(0, 4.6 + math.sin(t * 4) * 0.2, 0)) * CFrame.Angles(0, m.Spin, 0)
			m.Parts[1].CFrame = cf
			m.Parts[2].CFrame = cf * CFrame.new(0, 0, -0.05) * CFrame.Angles(0, 0, 0.5)
			m.Parts[3].CFrame = cf * CFrame.new(0, 0.15, -0.05) * CFrame.Angles(0, 0, -0.3)
		end
	end
end

function SmoothOperatorsVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root then
			local from = (root.CFrame * CFrame.new((math.random() - 0.5) * 2, 0.5, -1)).Position
			opFly(from, from + root.CFrame.LookVector * 4, 0.2, 0.6, 0.6)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function SmoothOperatorsVFX.step(dt)
	stepMarks(dt or 1 / 60)
end

return SmoothOperatorsVFX
end
end
