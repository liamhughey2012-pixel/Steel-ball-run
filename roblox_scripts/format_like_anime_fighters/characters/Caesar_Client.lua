--[[
	Caesar_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Caesar Zeppeli (Part 2): Hamon through soap bubbles; the Bubble Lens sunlight beam.
	Its other half is Caesar_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "caesar" or __expect.Side ~= "client") then
		error("this is the code for Caesar_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Caesar_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: CaesarVFX
-- ======================================================================
__modules["CaesarVFX"] = function()
--[[
	TuskActVFX.CaesarVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.CaesarVFX)

	CAESAR ZEPPELI (44; server: TuskActs/Caesar). No Stand: Hamon through
	soap bubbles.
	  * M1: Hamon swipes with pink-gold ripples on each hit
	  * BUBBLE LAUNCHER: bubbles swell on his gloves, then five fly out
	    (server Kind "CaesarBubble"): clear soap bubbles with a rainbow
	    sheen and a Hamon spark inside; they pop in a spray of droplets
	  * BUBBLE CUTTER: two flat spinning bubble discs rip down the line
	  * BUBBLE BARRIER: a ring of bubbles circling him; each one that pops
	    bursts with Hamon
	  * BUBBLE LENS: bubbles line up into a lens in front of him, sunlight
	    gathers in it, then a blinding golden beam ("BUBBLE LENS!")
]]

local Players = game:GetService("Players")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")

local CaesarVFX = {}
local ACT = 44
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds

local SOAP = Color3.fromRGB(200, 236, 250)
local SHEEN = Color3.fromRGB(240, 170, 220)
local HAMON = Color3.fromRGB(255, 214, 110)
local SUN = Color3.fromRGB(255, 236, 170)

local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 260, (size or 260) / 5)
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
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

-- Hamon: rings spreading out and sparks.
local function ripple(at, size, color)
	size = size or 1
	for k = 0, 2 do
		task.delay(k * 0.07, function()
			local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 0.4, 0.4), Color = k == 1 and SHEEN or (color or HAMON), Transparency = 0.15, CFrame = CFrame.new(at) * CFrame.Angles(math.random() * math.pi, math.random() * math.pi, 0) })
			VFXLib.animate(0.3, function(a)
				local d = (0.5 + a * 3.2) * size
				ring.Size = Vector3.new(0.08, d, d)
				ring.Transparency = 0.15 + 0.85 * a
			end, function()
				ring:Destroy()
			end)
		end)
	end
	VFXLib.burst(at, { Count = math.floor(6 * size), Color = color or HAMON, Speed = 10 * size, Lifetime = 0.3 })
end

-- A soap bubble: a clear shell, a rainbow sheen, a glint and a Hamon spark.
local function newBubble(scale)
	scale = scale or 1
	local shell = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.6, 1.6, 1.6) * scale, Color = SOAP, Material = Enum.Material.Glass, Transparency = 0.55 })
	shell.Reflectance = 0.25
	local sheen = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.66, 1.66, 1.66) * scale, Color = SHEEN, Material = Enum.Material.ForceField, Transparency = 0.2 })
	local glint = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.3, 0.3, 0.3) * scale, Color = Color3.new(1, 1, 1), Material = Enum.Material.Neon, Transparency = 0.1 })
	local spark = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.35, 0.35, 0.35) * scale, Color = HAMON, Material = Enum.Material.Neon, Transparency = 0.2 })
	return { Shell = shell, Sheen = sheen, Glint = glint, Spark = spark, Scale = scale, Seed = math.random() * 10 }
end

local function placeBubble(b, pos, t)
	local wob = 1 + math.sin(t * 9 + b.Seed) * 0.06
	b.Shell.CFrame = CFrame.new(pos)
	b.Shell.Size = Vector3.new(1.6, 1.6 * wob, 1.6) * b.Scale
	b.Sheen.CFrame = CFrame.new(pos) * CFrame.Angles(t * 2, t * 3, 0)
	b.Glint.CFrame = CFrame.new(pos + Vector3.new(-0.4, 0.45, -0.3) * b.Scale)
	b.Spark.CFrame = CFrame.new(pos + Vector3.new(math.sin(t * 20 + b.Seed), math.cos(t * 17), math.sin(t * 13)) * 0.25 * b.Scale)
end

local function destroyBubble(b)
	for _, k in ipairs({ "Shell", "Sheen", "Glint", "Spark" }) do
		if b[k] then
			b[k]:Destroy()
		end
	end
end

local function pop(at, scale)
	scale = scale or 1
	VFXLib.burst(at, { Count = math.floor(10 * scale), Color = SOAP, Speed = 14 * scale, Lifetime = 0.35 })
	ripple(at, 0.7 * scale, HAMON)
	VFXLib.sound(sounds.Hit or sounds.Swing, at, 0.4, 1.6)
end

---------------------------------------------------------------------------
-- Flying bubbles (server Kind "CaesarBubble")
---------------------------------------------------------------------------
local flying = {}

local function spawnFlying(data)
	flying[data.Id] = { B = newBubble(1), Origin = data.Origin, Direction = data.Direction, Speed = data.Speed, Range = data.Range, ServerTime = data.ServerTime, Expire = os.clock() + data.Range / math.max(data.Speed, 1) + 0.5 }
end

local function endFlying(data)
	local v = flying[data.Id]
	if v then
		flying[data.Id] = nil
		destroyBubble(v.B)
	end
	if typeof(data.Position) == "Vector3" then
		pop(data.Position, data.HitCharacter and 1.3 or 0.8)
	end
end

local function stepFlying()
	local now = os.clock()
	for id, v in pairs(flying) do
		local t = VFXLib.flight(id, v.ServerTime)
		local d = math.clamp(v.Speed * t, 0, v.Range)
		placeBubble(v.B, v.Origin + v.Direction * d + Vector3.new(0, math.sin(t * 5 + v.B.Seed) * 0.35, 0), now)
		if now > v.Expire + VFXLib.held(id, v.ServerTime) then
			flying[id] = nil
			destroyBubble(v.B)
		end
	end
end

---------------------------------------------------------------------------
-- The barrier: a ring of bubbles circling him
---------------------------------------------------------------------------
local barriers = {} -- [character] = { Bubbles = { b... }, Radius, Born, Until }

local function clearBarrier(character)
	local set = barriers[character]
	barriers[character] = nil
	if set then
		for _, b in ipairs(set.Bubbles) do
			if b then
				pop(b.Shell.Position, 0.6)
				destroyBubble(b)
			end
		end
	end
end

local function stepBarriers()
	local now = os.clock()
	for character, set in pairs(barriers) do
		local root = Common.rootOf(character)
		if not root or now > set.Until then
			clearBarrier(character)
		else
			local n = #set.Bubbles
			for i, b in ipairs(set.Bubbles) do
				if b then
					local a = (i / n) * math.pi * 2 + (now - set.Born) * 1.4
					placeBubble(b, root.Position + Vector3.new(math.cos(a) * set.Radius, 0.6 + math.sin(now * 2 + i) * 0.6, math.sin(a) * set.Radius), now)
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function gloveBubbles(character, time)
	for _, side in ipairs({ "RightHand", "LeftHand" }) do
		local hand = character:FindFirstChild(side)
		if hand then
			local b = newBubble(0.45)
			VFXLib.animate(time, function(a)
				if hand.Parent then
					b.Scale = 0.3 + a * 0.6
					placeBubble(b, (hand.CFrame * CFrame.new(0, -0.6, -0.4)).Position, os.clock())
				end
			end, function()
				destroyBubble(b)
			end)
		end
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "BubbleLauncher" and phase == "Wind" and root then
		TuskAnimation.play(character, "DIO_M1_2")
		gloveBubbles(character, data.Windup or 0.25)
		label(character:FindFirstChild("Head"), "SHABON LAUNCHER!", SOAP, 1.2)
	elseif move == "BubbleCutter" and phase == "Wind" and root then
		TuskAnimation.play(character, "DIO_M1_4")
		label(character:FindFirstChild("Head"), "SHABON CUTTER!", SHEEN, 1.2)
	elseif move == "BubbleCutter" and phase == "Fire" then
		local from, dir = data.From, data.Direction
		if typeof(from) ~= "Vector3" or typeof(dir) ~= "Vector3" then
			return
		end
		local range, speed = data.Range or 40, data.Speed or 90
		for k, side in ipairs({ -1, 1 }) do
			local disc = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.25, 3, 3), Color = SOAP, Material = Enum.Material.ForceField, Transparency = 0.1 })
			local rim = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 3.2, 3.2), Color = HAMON, Material = Enum.Material.Neon, Transparency = 0.6 })
			local right = Vector3.new(-dir.Z, 0, dir.X)
			VFXLib.animate(range / speed, function(a)
				local p = from + dir * range * a + right * side * 1.2 + Vector3.new(0, 0.5 + k * 0.4, 0)
				local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(a * 60, 0, 0)
				disc.CFrame = cf
				rim.CFrame = cf
			end, function()
				pop(disc.Position, 0.8)
				disc:Destroy()
				rim:Destroy()
			end)
		end
		VFXLib.sound(sounds.Swing, from, 0.6, 1.5)
	elseif move == "BubbleBarrier" and phase == "Up" and root then
		clearBarrier(character)
		local set = { Bubbles = {}, Radius = data.Radius or 7, Born = os.clock(), Until = os.clock() + (data.Time or 7) }
		for i = 1, data.Count or 8 do
			set.Bubbles[i] = newBubble(1.1)
		end
		barriers[character] = set
		label(character:FindFirstChild("Head"), "SHABON BARRIER!", SOAP, 1.2)
	elseif move == "BubbleBarrier" and phase == "Pop" then
		local set = barriers[character]
		if set then
			for i, b in ipairs(set.Bubbles) do
				if b then
					destroyBubble(b)
					set.Bubbles[i] = false
					break
				end
			end
		end
		if typeof(data.Position) == "Vector3" then
			pop(data.Position, 1.2)
		end
	elseif move == "BubbleBarrier" and phase == "Down" then
		clearBarrier(character)
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Lens" and root then
		local dir = typeof(data.Direction) == "Vector3" and data.Direction or root.CFrame.LookVector
		local time = data.Windup or 0.9
		TuskAnimation.play(character, "DIO_M1_3")
		label(character:FindFirstChild("Head"), "BUBBLE LENS!", SUN, 1.6, 320)
		-- Bubbles line up in an arc in front of him: the lens.
		local lens = {}
		for i = 1, 7 do
			lens[i] = newBubble(1.3)
		end
		local glow = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), Color = SUN, Material = Enum.Material.Neon, Transparency = 0.2 })
		VFXLib.animate(time + 0.3, function(a)
			if not root.Parent then
				return
			end
			local c = root.Position + Vector3.new(0, 1.6, 0) + dir * 4
			local right = Vector3.new(-dir.Z, 0, dir.X)
			for i, b in ipairs(lens) do
				local ang = (i - 4) / 3.5 * math.pi / 2
				local tgt = c + right * math.sin(ang) * 2.4 + Vector3.new(0, math.cos(ang) * 2.4 - 1.6, 0)
				placeBubble(b, root.Position:Lerp(tgt, math.min(1, a * 2)), os.clock())
			end
			local d = 0.5 + 3 * math.min(1, a)
			glow.Size = Vector3.new(d, d, d)
			glow.CFrame = CFrame.new(c)
		end, function()
			for _, b in ipairs(lens) do
				pop(b.Shell.Position, 0.6)
				destroyBubble(b)
			end
			glow:Destroy()
		end)
		if Common.isLocal(character) then
			CameraFX.fovPunch(-6, time)
		end
	elseif data.Phase == "Beam" then
		local from, dir = data.From, data.Direction
		if typeof(from) ~= "Vector3" or typeof(dir) ~= "Vector3" then
			return
		end
		local range, width = data.Range or 70, data.Width or 5
		local beam = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(range, width, width), CFrame = CFrame.lookAt(from + dir * range / 2, from + dir * range) * CFrame.Angles(0, math.pi / 2, 0), Color = SUN, Material = Enum.Material.Neon, Transparency = 0.05 })
		local fringe = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(range, width * 1.6, width * 1.6), CFrame = beam.CFrame, Color = SHEEN, Material = Enum.Material.ForceField, Transparency = 0.3 })
		VFXLib.flash(from + dir * 6, SUN, 6, 50, 0.5)
		VFXLib.animate(0.7, function(a)
			local w = width * (1 - a * 0.8)
			beam.Size = Vector3.new(range, w, w)
			beam.Transparency = 0.05 + 0.95 * a
			fringe.Size = Vector3.new(range, w * 1.6, w * 1.6)
			fringe.Transparency = 0.3 + 0.7 * a
		end, function()
			beam:Destroy()
			fringe:Destroy()
		end)
		for _, h in ipairs(data.Hits or {}) do
			local tr = typeof(h.Target) == "Instance" and h.Target:FindFirstChild("HumanoidRootPart")
			if tr then
				ripple(tr.Position, 1.6, SUN)
				if (h.Factor or 1) > 1 then
					label(h.Target:FindFirstChild("Head"), "THE SUN BURNS!", SUN, 1.2)
				elseif (h.Factor or 1) < 1 then
					label(h.Target:FindFirstChild("Head"), "...USELESS", Color3.fromRGB(240, 70, 70), 1.2)
				end
			end
		end
		CameraFX.shakeAt(from, 0.6, 60)
		VFXLib.sound(sounds.Ultimate or sounds.Swing, from, 0.8, 1.1)
	end
end

function CaesarVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root then
			ripple((root.CFrame * CFrame.new(0, 0.6, -2.6)).Position, data.Index == 4 and 1.6 or 0.6, data.Index % 2 == 0 and SHEEN or HAMON)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function CaesarVFX.step()
	stepFlying()
	stepBarriers()
end

Net.get("SpinFX").OnClientEvent:Connect(function(name, data)
	if typeof(data) ~= "table" or data.Kind ~= "CaesarBubble" then
		return
	end
	if name == "ProjectileSpawn" then
		spawnFlying(data)
	elseif name == "ProjectileEnd" then
		endFlying(data)
	end
end)

return CaesarVFX
end
end
