--[[
	DiegoAU_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Diego Brando from another world: The World.
	Its other half is DiegoAU_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "diegoau" or __expect.Side ~= "client") then
		error("this is the code for DiegoAU_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to DiegoAU_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: DiegoAUVFX
-- ======================================================================
__modules["DiegoAUVFX"] = function()
--[[
	TuskActVFX.DiegoAUVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.DiegoAUVFX)

	Client visuals for Diego Brando from another world / THE WORLD. Blocky.
	  * The World (TheWorldStand) floats behind him with a golden aura and
	    punches with his moves; he stands with two fingers at his temple
	  * STAND GRAB: The World lunges out and grabs; the victim is held up in
	    a golden grip and punched (MUDA stars), then hurled; a crater of
	    cracks on a WALL SLAM, a dust ring where they crash
	  * STAND BARRAGE: The World rushes ahead, a storm of golden fists
	    flying forward, impact stars on the hits, a big last punch
	  * KNIFE THROW: three silver knives with gold guards, fanned out
	  * THE CLOCK: a white clock face with Roman numerals spins over his head
	    as he calls it, hangs huge over the zone with its hands stopped dead
	    (twitching), slams onto the screen of whoever's inside, and lurches
	    on and bursts away when time moves again
	  * THE WORLD: TIME STOP: "THE WORLD!" over his head; a dome bursts out
	    to the zone's edge and STAYS UP for the whole stop (a glowing ring on
	    the ground marks the radius). Inside it the world is grey; outside
	    it isn't. Everyone frozen stops dead (animations too); a countdown
	    for him, TIME HAS STOPPED for whoever's frozen; knives, bullets and
	    other projectiles in it hang in the air (VFXLib projectile clock);
	    when it ends the dome collapses, TIME MOVES AGAIN, and they fly
	  * REVOLVER (his corpse move): brass bullets with bright tracers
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
local Fighters = __require("Fighters")
local TuskStand = __require("TuskStand")
local TheWorldStand = __require("TheWorldStand")

local DiegoAUVFX = {}
local ACT = 14
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

-- The World floats behind him (players and NPCs), like Tusk does.
TuskStandModels.register(ACT, TheWorldStand.build, { Aura = TheWorldStand.Aura, AuraLight = TheWorldStand.AuraLight, Offset = TheWorldStand.Offset })

local GOLD = Color3.fromRGB(238, 196, 64)
local GOLD_LIGHT = Color3.fromRGB(255, 236, 150)
local STEEL = Color3.fromRGB(220, 226, 236)
local HANDLE = Color3.fromRGB(60, 44, 36)
local DUST = Color3.fromRGB(200, 180, 140)
local DOME = Color3.fromRGB(120, 80, 200)

local knives = {} -- [projectile id] = flying knife
local barrages = {} -- [character] = { Until, NextFist }
local grips = {} -- [target] = grip ring while held
local stops = {} -- [stopper character] = { Until, Gui, Cc, Dome }
local frozenTracks = {} -- [character] = { [track] = speed }
local stanced = {}

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function newModel(name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = VFXLib.Folder
	return m
end

local function box(model, size, cf, color, material, transparency)
	local p = VFXLib.part({ Size = size, CFrame = cf, Color = color, Material = material or Enum.Material.SmoothPlastic, Transparency = transparency or 0 })
	p.Parent = model
	return p
end

local function finish(m)
	local item = { Model = m, Parts = {}, Offsets = {} }
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") then
			table.insert(item.Parts, p)
			item.Offsets[p] = p.CFrame
		end
	end
	return item
end

local function place(item, cf)
	for _, p in ipairs(item.Parts) do
		p.CFrame = cf * item.Offsets[p]
	end
end

-- A throwing knife, point along -Z: a silver blade, a gold guard, a dark handle.
local function buildKnife(withTrail)
	local m = newModel("WorldKnife")
	local blade = box(m, Vector3.new(0.1, 0.24, 1.2), CFrame.new(0, 0, -0.55), STEEL, Enum.Material.Metal)
	blade.Reflectance = 0.3
	box(m, Vector3.new(0.06, 0.12, 0.3), CFrame.new(0, -0.04, -1.22), STEEL, Enum.Material.Metal)
	box(m, Vector3.new(0.12, 0.08, 1.0), CFrame.new(0, 0.1, -0.5), Color3.fromRGB(250, 252, 255), Enum.Material.Neon)
	box(m, Vector3.new(0.5, 0.12, 0.12), CFrame.new(0, 0, 0.08), GOLD, Enum.Material.Metal)
	box(m, Vector3.new(0.14, 0.16, 0.5), CFrame.new(0, 0, 0.38), HANDLE)
	box(m, Vector3.new(0.18, 0.18, 0.08), CFrame.new(0, 0, 0.66), GOLD, Enum.Material.Metal)
	local item = finish(m)
	if withTrail then
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.12, 0)
		a1.Position = Vector3.new(0, -0.12, 0)
		a0.Parent, a1.Parent = blade, blade
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a0, a1
		trail.Lifetime = 0.15
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), GOLD_LIGHT)
		trail.Transparency = NumberSequence.new(0.3, 1)
		trail.LightEmission = 1
		trail.FaceCamera = true
		trail.Parent = blade
	end
	return item
end

-- A golden fist flying forward (the barrage).
local function fist(from, direction)
	local m = newModel("WorldFist")
	box(m, Vector3.new(0.7, 0.6, 0.7), CFrame.new(), GOLD, Enum.Material.SmoothPlastic, 0.2)
	box(m, Vector3.new(0.5, 0.5, 1.3), CFrame.new(0, 0, 0.9), GOLD_LIGHT, Enum.Material.Neon, 0.5)
	local item = finish(m)
	local travel = 3 + math.random() * 1.5
	VFXLib.animate(0.12, function(a)
		place(item, CFrame.lookAt(from, from + direction) * CFrame.new(0, 0, -travel * a))
		for _, p in ipairs(item.Parts) do
			p.Transparency = math.max(p.Transparency, a * 0.9)
		end
	end, function()
		m:Destroy()
	end)
end

local function bigText(text, color, duration, size)
	local gui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return nil
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "TheWorldText"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 20
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.3)
	label.Size = UDim2.fromScale(0.8, size or 0.09)
	label.Font = Enum.Font.Bodoni
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.2
	label.TextStrokeColor3 = Color3.fromRGB(40, 20, 0)
	label.Parent = screen
	screen.Parent = gui
	if duration then
		VFXLib.animate(duration, function(a)
			label.TextTransparency = math.max(0, (a - 0.7) / 0.3)
			label.TextStrokeTransparency = 0.2 + 0.8 * math.max(0, (a - 0.7) / 0.3)
			label.Size = UDim2.fromScale(0.8 + a * 0.05, size or 0.09)
		end, function()
			screen:Destroy()
		end)
	end
	return screen, label
end

-- "THE WORLD!" shouted over his head (everyone sees it).
local function shout(character, text)
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Adornee = head
	bb.Size = UDim2.fromOffset(260, 70)
	bb.StudsOffset = Vector3.new(0, 3.2, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 200
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.Bodoni
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = GOLD_LIGHT
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(70, 40, 0)
	label.Parent = bb
	bb.Parent = VFXLib.Folder
	VFXLib.animate(1.4, function(a)
		bb.StudsOffset = Vector3.new(0, 3.2 + a * 0.8, 0)
		label.TextTransparency = math.max(0, (a - 0.75) * 4)
		label.TextStrokeTransparency = math.max(0, (a - 0.75) * 4)
	end, function()
		bb:Destroy()
	end)
end

local function ringAt(position, radius, color, time)
	local ring = VFXLib.part({ Size = Vector3.new(0.4, 1, 1), Color = color, Material = Enum.Material.Neon, Transparency = 0.2, Shape = Enum.PartType.Cylinder })
	VFXLib.animate(time or 0.4, function(a)
		local r = radius * 2 * VFXLib.easeOut(a)
		ring.Size = Vector3.new(0.4, r, r)
		ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2)
		ring.Transparency = 0.2 + 0.8 * a
	end, function()
		ring:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Knives (server Kind "WorldKnife")
---------------------------------------------------------------------------
-- A revolver bullet: a small brass slug with a bright tracer.
local function buildBullet()
	local m = newModel("WorldBullet")
	box(m, Vector3.new(0.16, 0.16, 0.34), CFrame.new(), Color3.fromRGB(214, 170, 80), Enum.Material.Metal)
	box(m, Vector3.new(0.1, 0.1, 2.2), CFrame.new(0, 0, 1.2), Color3.fromRGB(255, 236, 170), Enum.Material.Neon, 0.35)
	return finish(m)
end

local function spawnKnife(data)
	local item = (data.Visual and data.Visual.Style == "Bullet") and buildBullet() or buildKnife(true)
	knives[data.Id] = { Item = item, Origin = data.Origin, Direction = data.Direction, Speed = data.Speed, Range = data.Range, ServerTime = data.ServerTime, Expire = os.clock() + data.Range / math.max(data.Speed, 1) + 0.5 }
end

local function endKnife(data)
	local v = knives[data.Id]
	if v then
		knives[data.Id] = nil
		v.Item.Model:Destroy()
	end
	if data.HitCharacter then
		TuskVFX.CreateImpactStar(data.Position, { Size = 2.2, Rays = 5, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.12 })
	else
		VFXLib.burst(data.Position, { Count = 5, Color = STEEL, Speed = 12, Lifetime = 0.25 })
	end
end

local function stepKnives()
	local now = os.clock()
	local serverNow = workspace:GetServerTimeNow()
	for id, v in pairs(knives) do
		local t = VFXLib.flight(id, v.ServerTime)
		local distance = math.clamp(v.Speed * t, 0, v.Range)
		local pos = v.Origin + v.Direction * distance
		place(v.Item, CFrame.lookAt(pos, pos + v.Direction))
		if now > v.Expire + VFXLib.held(id, v.ServerTime) then
			knives[id] = nil
			v.Item.Model:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- Time stop: grey world, frozen fighters
---------------------------------------------------------------------------
local function freezeTracks(character, on)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if on then
		local store = frozenTracks[character] or {}
		frozenTracks[character] = store
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if store[track] == nil then
					store[track] = track.Speed
					track:AdjustSpeed(0)
				end
			end
		end
	else
		local store = frozenTracks[character]
		frozenTracks[character] = nil
		if store then
			for track, speed in pairs(store) do
				pcall(function()
					track:AdjustSpeed(speed ~= 0 and speed or 1)
				end)
			end
		end
	end
end

local function stepFrozen()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			if character:GetAttribute("TimeStopped") then
				freezeTracks(character, true)
			elseif frozenTracks[character] then
				freezeTracks(character, false)
			end
		end
	end
	for character in pairs(frozenTracks) do
		if not character.Parent then
			frozenTracks[character] = nil
		end
	end
end

---------------------------------------------------------------------------
-- The time-stop CLOCK: a white clock face with black Roman numerals, rings
-- and hands (drawn from GUI frames: no image uploads). It spins over his
-- head as he calls THE WORLD, hangs huge over the zone with its hands
-- stopped dead (twitching, trying to move) while time is stopped, and
-- lurches on and shatters away when time moves again. Those inside also see
-- it slam onto the screen.
---------------------------------------------------------------------------
local CLOCK_DARK = Color3.fromRGB(22, 22, 28)
local CLOCK_WHITE = Color3.fromRGB(250, 250, 252)
local NUMERALS = { "XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI" }

local function guiFrame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundTransparency = 1
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(1, 1)
	for k, v in pairs(props or {}) do
		f[k] = v
	end
	f:SetAttribute("BaseT", f.BackgroundTransparency)
	f.Parent = parent
	return f
end

local function disc(parent, scale, color, transparency, z)
	local f = guiFrame(parent, { Size = UDim2.fromScale(scale, scale), BackgroundColor3 = color, BackgroundTransparency = transparency or 0, ZIndex = z })
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	return f
end

-- A full-size square turned by `deg` (so its children turn round the clock's centre).
local function spoke(parent, deg, z)
	return guiFrame(parent, { Rotation = deg, ZIndex = z })
end

local function buildClockFace(parent)
	local root = guiFrame(parent)
	disc(root, 1.1, CLOCK_DARK, 0.5, 1) -- a dark shadow behind it
	disc(root, 1.0, CLOCK_WHITE, 0, 2) -- rim rings
	disc(root, 0.965, CLOCK_DARK, 0, 3)
	disc(root, 0.95, CLOCK_WHITE, 0, 4)
	disc(root, 0.932, CLOCK_DARK, 0, 5)
	disc(root, 0.918, CLOCK_WHITE, 0, 6) -- the numeral band
	disc(root, 0.71, CLOCK_DARK, 0, 7)
	disc(root, 0.694, CLOCK_WHITE, 0, 8) -- the inner face
	disc(root, 0.66, Color3.fromRGB(238, 238, 242), 0, 8)
	-- Minute marks round the band.
	for i = 0, 59 do
		local s = spoke(root, i * 6, 9)
		local long = i % 5 == 0
		guiFrame(s, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.045), Size = UDim2.fromScale(long and 0.012 or 0.006, long and 0.035 or 0.02), BackgroundColor3 = CLOCK_DARK, BackgroundTransparency = 0, ZIndex = 9 })
	end
	-- Roman numerals, standing out from the centre like the picture.
	for i = 1, 12 do
		local s = spoke(root, (i - 1) * 30, 10)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5 - 0.405)
		label.Size = UDim2.fromScale(0.16, 0.12)
		label.Font = Enum.Font.Bodoni
		label.TextScaled = true
		label.Text = NUMERALS[i]
		label.TextColor3 = CLOCK_DARK
		label.ZIndex = 10
		label.Parent = s
	end
	-- Hands: hour and minute, from the centre, and a cap.
	local hourS = spoke(root, 0, 11)
	guiFrame(hourS, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromScale(0.03, 0.25), BackgroundColor3 = CLOCK_DARK, BackgroundTransparency = 0, ZIndex = 11 })
	local minuteS = spoke(root, 0, 12)
	guiFrame(minuteS, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.018, 0.36), BackgroundColor3 = CLOCK_DARK, BackgroundTransparency = 0, ZIndex = 12 })
	disc(root, 0.05, CLOCK_DARK, 0, 13)
	return { Root = root, HourSpoke = hourS, MinuteSpoke = minuteS, Minute = math.random() * 360, Speed = 0, Alpha = 1, Twitch = 0 }
end

-- How visible the clock is (0 hidden .. 1 solid).
local function clockAlpha(clock, alpha)
	clock.Alpha = alpha
	for _, d in ipairs(clock.Root:GetDescendants()) do
		if d:IsA("Frame") then
			local base = d:GetAttribute("BaseT") or 0
			d.BackgroundTransparency = 1 - (1 - base) * alpha
		elseif d:IsA("TextLabel") then
			d.TextTransparency = 1 - alpha
		end
	end
end

local function stepClock(clock, dt)
	clock.Minute = clock.Minute + clock.Speed * dt
	local twitch = clock.Twitch > 0 and math.sin(os.clock() * 60) * clock.Twitch or 0
	clock.MinuteSpoke.Rotation = clock.Minute + twitch
	clock.HourSpoke.Rotation = clock.Minute / 12 + 120
end

-- A clock floating in the world (always facing the camera), `size` studs across.
local function worldClock(position, size)
	local anchorPart = VFXLib.part({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(position), Transparency = 1 })
	local bb = Instance.new("BillboardGui")
	bb.Name = "TheWorldClock"
	bb.Adornee = anchorPart
	bb.Size = UDim2.new(size, 0, size, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 1000
	bb.Parent = VFXLib.Folder
	local clock = buildClockFace(bb)
	clock.Gui, clock.Anchor, clock.Studs = bb, anchorPart, size
	clock.Destroy = function()
		bb:Destroy()
		anchorPart:Destroy()
	end
	return clock
end

-- The clock slammed onto the screen.
local function screenClock(duration, from, to, stopAt)
	local gui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "TheWorldScreenClock"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 19
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(from, from)
	holder.SizeConstraint = Enum.SizeConstraint.RelativeYY
	holder.Parent = screen
	screen.Parent = gui
	local clock = buildClockFace(holder)
	clock.Speed = 1800
	VFXLib.animate(duration, function(a)
		local scale = from + (to - from) * VFXLib.easeOut(math.min(a * 2, 1))
		holder.Size = UDim2.fromScale(scale, scale)
		-- The hands spin, then stop dead.
		clock.Speed = (stopAt and a * duration >= stopAt) and 0 or 1800 * (1 - a)
		stepClock(clock, 1 / 60)
		clockAlpha(clock, a < 0.6 and 0.85 or 0.85 * (1 - (a - 0.6) / 0.4))
	end, function()
		screen:Destroy()
	end)
end

local calls = {} -- [character] = the little clock spinning over his head while he calls it

local function stepCalls(dt)
	for character, clock in pairs(calls) do
		local root = Common.rootOf(character)
		if not root or os.clock() > clock.Expire then
			calls[character] = nil
			clock.Destroy()
		else
			clock.Anchor.CFrame = CFrame.new(root.Position + Vector3.new(0, 7, 0))
			local grow = math.min((os.clock() - clock.Born) / 0.25, 1)
			clock.Gui.Size = UDim2.new(clock.Studs * grow, 0, clock.Studs * grow, 0)
			stepClock(clock, dt)
		end
	end
end

local function startCallClock(character, windup)
	local root = Common.rootOf(character)
	if not root then
		return
	end
	if calls[character] then
		calls[character].Destroy()
	end
	local clock = worldClock(root.Position + Vector3.new(0, 7, 0), 7)
	clock.Speed = 2160
	clock.Born = os.clock()
	clock.Expire = os.clock() + (windup or 0.8) + 0.4
	calls[character] = clock
end

-- The time-stop zone: a dome that stays up, showing its edge, for as long
-- as time is stopped. Inside it the world is grey.
local function buildDome(center, radius)
	local m = newModel("TimeStopZone")
	local shell = box(m, Vector3.new(1, 1, 1), CFrame.new(center), DOME, Enum.Material.ForceField, 0)
	shell.Shape = Enum.PartType.Ball
	local tint = box(m, Vector3.new(1, 1, 1), CFrame.new(center), Color3.fromRGB(200, 196, 220), Enum.Material.SmoothPlastic, 0.93)
	tint.Shape = Enum.PartType.Ball
	-- A glowing ring on the ground marks the edge.
	local ring = box(m, Vector3.new(0.3, 1, 1), CFrame.new(center - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.pi / 2), GOLD_LIGHT, Enum.Material.Neon, 0.2)
	ring.Shape = Enum.PartType.Cylinder
	local inner = box(m, Vector3.new(0.32, 1, 1), ring.CFrame, Color3.fromRGB(60, 50, 90), Enum.Material.SmoothPlastic, 0)
	inner.Shape = Enum.PartType.Cylinder
	return { Model = m, Shell = shell, Tint = tint, Ring = ring, Inner = inner, Center = center, Radius = radius }
end

local function sizeDome(dome, r, fade)
	local d = r * 2
	dome.Shell.Size = Vector3.new(d, d, d)
	dome.Tint.Size = Vector3.new(d * 0.995, d * 0.995, d * 0.995)
	dome.Ring.Size = Vector3.new(0.3, d, d)
	dome.Inner.Size = Vector3.new(0.32, math.max(d - 1.6, 0.1), math.max(d - 1.6, 0.1))
	dome.Shell.Transparency = 0.35 + 0.65 * fade
	dome.Tint.Transparency = 0.93 + 0.07 * fade
	dome.Ring.Transparency = 0.2 + 0.8 * fade
	dome.Inner.Transparency = 1
end

local function endStop(character)
	local stop = stops[character]
	if not stop then
		return
	end
	stops[character] = nil
	if stop.Gui then
		stop.Gui:Destroy()
	end
	local cc = stop.Cc
	if cc then
		local fromSat, fromTint, fromCon = cc.Saturation, cc.TintColor, cc.Contrast
		VFXLib.animate(0.45, function(a)
			cc.Saturation = fromSat * (1 - a)
			cc.Contrast = fromCon * (1 - a)
			cc.TintColor = fromTint:Lerp(Color3.new(1, 1, 1), a)
		end, function()
			cc:Destroy()
		end)
	end
	local clock = stop.Clock
	if clock then
		stop.Clock = nil
		clock.Twitch = 0
		local startMinute = clock.Minute
		local size = clock.Studs
		VFXLib.animate(0.55, function(a)
			-- The hands lurch on (time moves again), then it bursts away.
			clock.Minute = startMinute + math.min(a / 0.25, 1) * 30
			stepClock(clock, 0)
			local grow = 1 + math.max(0, a - 0.25) * 0.8
			clock.Gui.Size = UDim2.new(size * grow, 0, size * grow, 0)
			clockAlpha(clock, a < 0.25 and 0.75 or 0.75 * (1 - (a - 0.25) / 0.75))
		end, function()
			clock.Destroy()
		end)
		if stop.IsMe or stop.Grey and stop.Grey > 0.5 then
			screenClock(0.6, 0.75, 0.95, nil)
		end
	end
	local dome = stop.Dome
	if dome then
		VFXLib.animate(0.4, function(a)
			sizeDome(dome, dome.Radius * (1 - 0.9 * a * a), a)
		end, function()
			dome.Model:Destroy()
		end)
	end
end

local function stepStops(dt)
	local camera = workspace.CurrentCamera
	local me = localPlayer and localPlayer.Character
	for character, stop in pairs(stops) do
		if os.clock() > stop.Expire then
			endStop(character)
		else
			-- Grey inside the zone (and for him), colour outside it.
			local inside = stop.IsMe or (camera and (camera.CFrame.Position - stop.Center).Magnitude <= stop.Radius)
			local k = stop.Grey or 0
			k = k + ((inside and 1 or 0) - k) * math.min(1, (dt or 1 / 60) * 6)
			stop.Grey = k
			if stop.Cc then
				stop.Cc.Saturation = -k
				stop.Cc.Contrast = 0.24 * k
				stop.Cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(225, 220, 240), k)
			end
			if stop.Clock then
				local c = stop.Clock
				local age = os.clock() - stop.Born
				if age < 0.45 then
					c.Speed = 1440 * (1 - age / 0.45)
					c.Gui.Size = UDim2.new(c.Studs * math.min(age / 0.3, 1), 0, c.Studs * math.min(age / 0.3, 1), 0)
					clockAlpha(c, 0.95)
				else
					-- Stopped dead; the hand twitches, trying to move.
					c.Speed = 0
					c.Twitch = (math.floor(os.clock()) % 2 == 0 and os.clock() % 1 < 0.08) and 2 or 0
					if c.Alpha > 0.62 then
						clockAlpha(c, math.max(0.6, c.Alpha - (dt or 1 / 60) * 1.2))
					end
				end
				stepClock(c, dt or 1 / 60)
			end
			if stop.Dome and stop.Settled then
				-- The edge shimmers slowly.
				stop.Dome.Ring.Transparency = 0.25 + 0.15 * math.sin(os.clock() * 4)
			end
			-- Countdown for him; TIME HAS STOPPED for anyone frozen in it.
			local frozenMe = not stop.IsMe and me and me:GetAttribute("TimeStopped")
			if (stop.IsMe or frozenMe) and not stop.Gui then
				local gui, label = bigText("", stop.IsMe and GOLD_LIGHT or Color3.fromRGB(230, 230, 240), nil, stop.IsMe and 0.06 or 0.07)
				if gui and label then
					label.Position = UDim2.fromScale(0.5, stop.IsMe and 0.14 or 0.22)
					stop.Gui, stop.Label, stop.Format = gui, label, stop.IsMe and "TIME STOPPED  %.1f" or "TIME HAS STOPPED  %.1f"
				end
			elseif stop.Gui and not stop.IsMe and not frozenMe then
				stop.Gui:Destroy()
				stop.Gui, stop.Label = nil, nil
			end
			if stop.Label then
				stop.Label.Text = string.format(stop.Format, math.max(0, stop.Until - workspace:GetServerTimeNow()))
			end
		end
	end
end

local function startStop(character, data)
	endStop(character)
	local duration = data.Duration or 6
	local center = data.Position or (Common.rootOf(character) and Common.rootOf(character).Position) or Vector3.zero
	local radius = data.Range or 60
	local stop = { Until = workspace:GetServerTimeNow() + duration, Expire = os.clock() + duration + 2, Center = center, Radius = radius, IsMe = Common.isLocal(character) }
	stops[character] = stop
	for _, c in ipairs(data.Frozen or {}) do
		freezeTracks(c, true)
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "TheWorldTimeStop"
	cc.Parent = Lighting
	stop.Cc = cc
	-- The dome bursts out to the zone's edge and stays there.
	local dome = buildDome(center, radius)
	stop.Dome = dome
	VFXLib.animate(0.5, function(a)
		sizeDome(dome, radius * VFXLib.easeOut(a), 0)
		dome.Shell.Transparency = 0.35 * a -- a bright flash as it bursts out
	end, function()
		if stops[character] == stop then
			stop.Settled = true
			sizeDome(dome, radius, 0)
		end
	end)
	VFXLib.flash(center, GOLD_LIGHT, 6, 40, 0.4)
	-- The little clock over his head becomes a huge one hanging over the zone.
	if calls[character] then
		calls[character].Destroy()
		calls[character] = nil
	end
	stop.Born = os.clock()
	local studs = math.clamp(radius * 0.75, 18, 60)
	stop.Clock = worldClock(center + Vector3.new(0, math.clamp(radius * 0.45, 12, 34), 0), studs)
	stop.Clock.Speed = 1440
	local camera = workspace.CurrentCamera
	if stop.IsMe or (camera and (camera.CFrame.Position - center).Magnitude <= radius + 10) then
		CameraFX.fovPunch(-8, 0.4)
		CameraFX.shake(0.4, 0.25)
		VFXLib.sound(sounds.AwakeningBurst, camera, 0.6, 0.7)
		screenClock(1.1, 1.3, 0.8, 0.35)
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
	local index = data.Index
	TuskAnimation.play(character, "DW_M1_" .. index)
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.8 or 0.8, 1, -3.2), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	Common.swipe(root, index % 2 == 1 and 1 or -1, index % 2 == 1 and pal.Main or pal.Second)
end

local function onFinisher(data)
	Common.finisher(data, pal)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "StandGrab" then
		if phase == "Reach" and character and root then
			TuskAnimation.play(character, "DWGrab")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.4, -4.8), Duration = (data.Windup or 0.2) + 0.7 })
			VFXLib.sound(sounds.Swing, root, 0.6, 0.8)
		elseif phase == "Hold" and data.Target then
			local tr = Common.rootOf(data.Target)
			if tr then
				local ring = VFXLib.part({ Size = Vector3.new(0.3, 3.2, 3.2), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.35, Shape = Enum.PartType.Cylinder })
				grips[data.Target] = ring
				local started = os.clock()
				VFXLib.animate((data.Duration or 0.55) + 0.1, function()
					local t = Common.rootOf(data.Target)
					if t and ring.Parent then
						ring.CFrame = t.CFrame * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles((os.clock() - started) * 8, 0, 0)
					end
				end, function()
					if grips[data.Target] == ring then
						grips[data.Target] = nil
					end
					ring:Destroy()
				end)
				TuskVFX.CreateImpactStar(tr.Position, { Size = 2.4, Rays = 6, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.12 })
			end
		elseif phase == "Throw" then
			if data.Position then
				TuskVFX.CreateImpactStar(data.Position, { Size = 3.4, Rays = 8, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.16 })
				VFXLib.burst(data.Position, { Count = 14, Color = GOLD_LIGHT, Speed = 26, Lifetime = 0.3, Direction = data.Direction, Spread = 40 })
			end
			if character and Common.isLocal(character) then
				CameraFX.shake(0.4, 0.15)
			end
		elseif phase == "Punch" and data.Position then
			-- MUDA: The World punches them while it holds them up.
			if character then
				TuskStand.action(character, "Lunge", { Target = CFrame.new((data.Index or 1) % 2 == 0 and -0.7 or 0.7, 2.2, -4.4), Duration = 0.12 })
			end
			TuskVFX.CreateImpactStar(data.Position + Vector3.new((math.random() - 0.5) * 1.5, (math.random() - 0.5) * 1.5, 0), { Size = 2.6, Rays = 6, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.1 })
			VFXLib.burst(data.Position, { Count = 6, Color = GOLD_LIGHT, Speed = 18, Lifetime = 0.2 })
		elseif phase == "WallSlam" and data.Position then
			-- Slammed into a wall: a crater of cracks and dust.
			local normal = data.Normal or Vector3.new(0, 0, 1)
			for k = 0, 7 do
				local a = k / 8 * math.pi * 2 + math.random() * 0.3
				local crack = VFXLib.part({ Size = Vector3.new(0.18, 0.18, 2 + math.random() * 1.5), Color = Color3.fromRGB(60, 50, 40), Material = Enum.Material.SmoothPlastic })
				local cf = CFrame.lookAt(data.Position, data.Position + normal) * CFrame.Angles(0, 0, a) * CFrame.new(0, 1, 0.05) * CFrame.Angles(math.pi / 2, 0, 0)
				crack.CFrame = cf
				VFXLib.animate(1.2, function(t)
					crack.Transparency = math.max(0, (t - 0.6) / 0.4)
				end, function()
					crack:Destroy()
				end)
			end
			VFXLib.burst(data.Position, { Count = 24, Color = DUST, Speed = 20, Lifetime = 0.5, Direction = normal, Spread = 70 })
			TuskVFX.CreateImpactStar(data.Position, { Size = 4, Rays = 8, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.16 })
			CameraFX.shakeAt(data.Position, 0.6, 50)
		elseif phase == "Crash" and data.Position then
			ringAt(data.Position, data.Radius or 7, DUST, 0.45)
			VFXLib.burst(data.Position, { Count = 20, Color = DUST, Speed = 18, Lifetime = 0.5 })
			CameraFX.shakeAt(data.Position, 0.5, 40)
		elseif (phase == "Miss" or phase == "Drop") and root then
			VFXLib.burst((root.CFrame * CFrame.new(0, 1, -4)).Position, { Count = 6, Color = GOLD_LIGHT, Speed = 8, Lifetime = 0.25 })
		end
	elseif move == "StandBarrage" then
		if phase == "Start" and character then
			TuskAnimation.play(character, "DWBarrage")
			barrages[character] = { Until = os.clock() + (data.Windup or 0.15) + (data.Duration or 1.6), NextFist = os.clock() + (data.Windup or 0.15), Side = 1 }
			if Common.isLocal(character) then
				CameraFX.fovPunch(4, 0.2)
			end
		elseif phase == "Hit" and data.Position then
			TuskVFX.CreateImpactStar(data.Position + Vector3.new((math.random() - 0.5) * 2, (math.random() - 0.5) * 2, 0), { Size = 1.8, Rays = 5, Color = GOLD, Color2 = Color3.new(1, 1, 1), Duration = 0.08 })
		elseif phase == "Finish" and character then
			barrages[character] = nil
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1, -5), Duration = 0.3 })
			Common.finisher({ Character = character, Position = data.Position, Hit = true }, pal, { Size = 1.2, Layers = 2, Shake = 0.5 })
			-- The last punch's shockwave rolls out in front.
			if data.Direction and data.Position then
				local wave = VFXLib.part({ Size = Vector3.new(0.4, 1, 1), Color = GOLD_LIGHT, Material = Enum.Material.Neon, Transparency = 0.2, Shape = Enum.PartType.Cylinder })
				local dir = data.Direction
				VFXLib.animate(0.35, function(a)
					local d = (data.Radius or 8) * 2 * VFXLib.easeOut(a)
					wave.Size = Vector3.new(0.4, d, d)
					wave.CFrame = CFrame.lookAt(data.Position + dir * a * 5, data.Position + dir * (a * 5 + 1)) * CFrame.Angles(0, math.pi / 2, 0)
					wave.Transparency = 0.2 + 0.8 * a
				end, function()
					wave:Destroy()
				end)
			end
		elseif phase == "Stop" and character then
			barrages[character] = nil
		end
	elseif move == "KnifeThrow" then
		if phase == "Wind" and character then
			TuskAnimation.play(character, "DWKnife")
		elseif phase == "Throw" and root then
			VFXLib.sound(sounds.NailFire, root, 0.5, 1.4)
			if data.Wall then
				-- KNIFE WALL: a golden arc of glints where the fan of knives leaves his hand.
				TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 1.4, -3), Duration = 0.25 })
				for k = -3, 3 do
					local dir = (CFrame.Angles(0, math.rad(k * 9), 0) * CFrame.new(Vector3.zero, data.Direction or root.CFrame.LookVector)).LookVector
					VFXLib.burst(root.Position + dir * 3 + Vector3.new(0, 1, 0), { Count = 2, Color = GOLD_LIGHT, Speed = 10, Lifetime = 0.25, Direction = dir, Spread = 15 })
				end
			end
		end
	end
end

local function stepBarrages()
	local now = os.clock()
	for character, b in pairs(barrages) do
		local root = Common.rootOf(character)
		if not root or now > b.Until or not character.Parent then
			barrages[character] = nil
		elseif now >= b.NextFist then
			b.NextFist = now + 0.05
			b.Side = -b.Side
			TuskStand.action(character, "Lunge", { Target = CFrame.new(b.Side * 0.7, 1 + (math.random() - 0.5) * 0.6, -3.6), Duration = 0.09 })
			local from = (root.CFrame * CFrame.new(b.Side * (0.4 + math.random() * 1.4), 0.8 + (math.random() - 0.3) * 1.6, -2.2)).Position
			fist(from, root.CFrame.LookVector)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Call" and character then
		TuskAnimation.play(character, "DWTimeStop")
		TuskStand.action(character, "Manifest", { Duration = 0.8 })
		shout(character, "THE WORLD!")
		startCallClock(character, data.Windup)
		if root then
			VFXLib.sound(sounds.AwakeningBuild, root, 0.6, 0.9)
			VFXLib.burst(root.Position, { Count = 20, Color = GOLD_LIGHT, Speed = 10, Lifetime = 0.6 })
		end
		if Common.isLocal(character) then
			CameraFX.fovPunch(6, 0.4)
		end
	elseif data.Phase == "Stop" and character then
		startStop(character, data)
	elseif data.Phase == "Resume" and character then
		local hadStop = stops[character] ~= nil
		local me = localPlayer and localPlayer.Character
		endStop(character)
		for _, c in ipairs(Fighters.list()) do
			local ch = c.Character
			if ch and frozenTracks[ch] and not ch:GetAttribute("TimeStopped") then
				freezeTracks(ch, false)
			end
		end
		if data.Position then
			ringAt(data.Position, 10, GOLD_LIGHT, 0.4)
		end
		if hadStop and (Common.isLocal(character) or (me and data.Position and Common.rootOf(me) and (Common.rootOf(me).Position - data.Position).Magnitude < 170)) then
			bigText("TIME MOVES AGAIN", GOLD_LIGHT, 1.2, 0.06)
			CameraFX.fovPunch(4, 0.25)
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
				TuskAnimation.hold(character, "DWStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "DWStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function DiegoAUVFX.handle(name, data)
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
function DiegoAUVFX.step(dt)
	dt = dt or 1 / 60
	stepKnives()
	stepBarrages()
	stepStops(dt)
	stepCalls(dt)
	slowTimer = slowTimer + dt
	if slowTimer > 0.15 then
		slowTimer = 0
		stepStance()
		stepFrozen()
	end
end

Net.get("SpinFX").OnClientEvent:Connect(function(name, data)
	if typeof(data) ~= "table" or data.Kind ~= "WorldKnife" then
		return
	end
	if name == "ProjectileSpawn" then
		spawnKnife(data)
	elseif name == "ProjectileEnd" then
		endKnife(data)
	end
end)

return DiegoAUVFX
end

-- ======================================================================
-- MODULE: TheWorldStand
-- ======================================================================
__modules["TheWorldStand"] = function()
--[[
	TuskActVFX.TheWorldStand  (StarterPlayerScripts.SpinClient.TuskActVFX.TheWorldStand)

	THE WORLD (Diego Brando from another world), blocky, matched to the art:
	  * a muscular, shiny golden body
	  * a tall wedge helmet: wide at the brow, tapering up to a flat top, a
	    sharp ridge down the front, the sides coming down round a small face
	    like a hood (narrow eyes, full lips)
	  * big pillow-like padded rolls looping over both shoulders, down the
	    chest to the hips and round the back
	  * round clock-like dials on the wrists and hips, a belt of round studs
	  * boots with a "D" on each shin
	Registered with TuskStandModels by DiegoAUVFX, so TuskStand floats it
	behind Diego (players and NPCs) with a golden aura. A custom model at
	ReplicatedStorage.SpinAssets.TuskAct14 replaces it.
]]

local TheWorldStand = {}

local GOLD = Color3.fromRGB(244, 204, 48)
local GOLD_SHADE = Color3.fromRGB(214, 160, 34)
local GOLD_LIGHT = Color3.fromRGB(255, 230, 120)
local PAD = Color3.fromRGB(226, 204, 120)
local PAD_SHADE = Color3.fromRGB(190, 160, 80)
local LINE = Color3.fromRGB(110, 72, 22)
local LIP = Color3.fromRGB(196, 120, 56)
local EYE = Color3.fromRGB(255, 250, 230)

TheWorldStand.Aura = Color3.fromRGB(255, 210, 80)
TheWorldStand.AuraLight = Color3.fromRGB(255, 240, 190)
TheWorldStand.Offset = CFrame.new(2.2, 1.6, 2.8)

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

-- A clock-like dial on a wrist: a round face with two hands.
local function dial(model, parent, cf, s)
	local face = box(model, parent, "Dial", Vector3.new(0.12, 0.62, 0.62) * s, GOLD_LIGHT, cf)
	face.Shape = Enum.PartType.Cylinder
	box(model, parent, "DialRim", Vector3.new(0.1, 0.72, 0.72) * s, GOLD_SHADE, cf * CFrame.new(0.02 * s, 0, 0)).Shape = Enum.PartType.Cylinder
	box(model, parent, "DialHand", Vector3.new(0.05, 0.24, 0.04) * s, LINE, cf * CFrame.new(-0.07 * s, 0.1 * s, 0))
	box(model, parent, "DialHand", Vector3.new(0.05, 0.04, 0.2) * s, LINE, cf * CFrame.new(-0.07 * s, 0, 0.08 * s))
end

-- A "D" in blocks on a flat face (facing -Z of `cf`).
local function letterD(model, parent, cf, h, s)
	local t = 0.07 * s
	box(model, parent, "D", Vector3.new(t, h, 0.04), LINE, cf * CFrame.new(-h * 0.3, 0, 0))
	box(model, parent, "D", Vector3.new(h * 0.4, t, 0.04), LINE, cf * CFrame.new(-h * 0.12, h / 2 - t / 2, 0))
	box(model, parent, "D", Vector3.new(h * 0.4, t, 0.04), LINE, cf * CFrame.new(-h * 0.12, -h / 2 + t / 2, 0))
	box(model, parent, "D", Vector3.new(t, h * 0.62, 0.04), LINE, cf * CFrame.new(h * 0.17, 0, 0))
	box(model, parent, "D", Vector3.new(t, h * 0.24, 0.04), LINE, cf * CFrame.new(h * 0.1, h * 0.36, 0) * CFrame.Angles(0, 0, 0.7))
	box(model, parent, "D", Vector3.new(t, h * 0.24, 0.04), LINE, cf * CFrame.new(h * 0.1, -h * 0.36, 0) * CFrame.Angles(0, 0, -0.7))
end

-- A padded roll: a row of fat pillow segments from a to b (torso space),
-- each with a darker seam between it and the next.
local function roll(model, torso, a, b, thick, s)
	local length = (b - a).Magnitude
	local count = math.max(2, math.floor(length / (0.5 * s)))
	local seg = length / count
	for i = 0, count - 1 do
		local p = a:Lerp(b, (i + 0.5) / count)
		local cf = CFrame.lookAt(p, b)
		box(model, torso, "Pad", Vector3.new(thick, thick, seg * 0.84), i % 2 == 0 and PAD or GOLD_LIGHT, cf)
		box(model, torso, "PadCore", Vector3.new(thick * 0.82, thick * 0.82, seg * 1.02), PAD_SHADE, cf)
	end
end

function TheWorldStand.build(scale)
	local s = (scale or 1) * 0.88
	local model = Instance.new("Model")
	model.Name = "TheWorld"
	local rig = { Joints = {} }

	-- Broad, muscular torso (the anchored root the Stand is moved by).
	local torso = newPart(model, "Body", Vector3.new(2.3, 1.9, 1.15) * s, GOLD, Enum.Material.SmoothPlastic)
	torso.Reflectance = 0.15
	torso.Anchored = true
	torso.Massless = false
	torso.CFrame = CFrame.new()
	model.PrimaryPart = torso
	rig.Body = torso
	local front = -0.58 * s
	-- Pecs and abs.
	for _, side in ipairs({ -1, 1 }) do
		box(model, torso, "Pec", Vector3.new(0.95, 0.6, 0.1) * s, GOLD_LIGHT, CFrame.new(side * 0.5 * s, 0.45 * s, front - 0.03 * s))
	end
	box(model, torso, "Waist", Vector3.new(1.6, 0.8, 0.9) * s, GOLD_SHADE, CFrame.new(0, -1.25 * s, 0))
	for k = 0, 2 do
		for _, side in ipairs({ -1, 1 }) do
			box(model, torso, "Ab", Vector3.new(0.4, 0.24, 0.06) * s, GOLD_LIGHT, CFrame.new(side * 0.23 * s, (-0.2 - k * 0.3) * s, front - 0.02 * s))
		end
	end
	-- A belt of round studs.
	box(model, torso, "Belt", Vector3.new(1.7, 0.3, 0.98) * s, GOLD_SHADE, CFrame.new(0, -1.62 * s, 0))
	for k = -2, 2 do
		box(model, torso, "Stud", Vector3.new(0.12, 0.26, 0.26) * s, GOLD_LIGHT, CFrame.new(k * 0.34 * s, -1.62 * s, -0.5 * s) * CFrame.Angles(0, math.pi / 2, 0)).Shape = Enum.PartType.Cylinder
	end
	box(model, torso, "Hips", Vector3.new(1.7, 0.5, 0.95) * s, GOLD, CFrame.new(0, -1.95 * s, 0))
	for _, side in ipairs({ -1, 1 }) do
		dial(model, torso, CFrame.new(side * 0.9 * s, -1.85 * s, 0) * CFrame.Angles(0, side > 0 and 0 or math.pi, 0), s)
	end
	box(model, torso, "Neck", Vector3.new(0.55, 0.45, 0.55) * s, GOLD_SHADE, CFrame.new(0, 1.12 * s, 0))

	-- The padded rolls: a fat loop over each shoulder, down the front of the
	-- chest to the hips, and down the back; joined behind the neck.
	local t = 0.62 * s
	for _, side in ipairs({ -1, 1 }) do
		local neck = Vector3.new(side * 0.5, 1.15, 0.1) * s
		local shoulder = Vector3.new(side * 1.25, 1.1, 0) * s
		roll(model, torso, neck, shoulder, t, s)
		roll(model, torso, shoulder + Vector3.new(0, -0.05, -0.4) * s, Vector3.new(side * 0.95, -0.3, -0.7) * s, t, s)
		roll(model, torso, Vector3.new(side * 0.95, -0.3, -0.7) * s, Vector3.new(side * 0.75, -1.55, -0.62) * s, t, s)
		roll(model, torso, shoulder + Vector3.new(0, -0.05, 0.4) * s, Vector3.new(side * 0.8, -1.4, 0.68) * s, t, s)
	end
	roll(model, torso, Vector3.new(-0.5, 1.2, 0.45) * s, Vector3.new(0.5, 1.2, 0.45) * s, t, s)

	-- Head: a tall wedge helmet, wide at the brow and tapering up to a flat
	-- top, with a sharp ridge down the front; its sides come down round a
	-- small face like a hood.
	local headBase = CFrame.new(0, 1.3 * s, 0)
	local headOffset = CFrame.new(0, 0.55 * s, 0)
	local head, headWeld = box(model, torso, "Head", Vector3.new(0.75, 0.9, 0.8) * s, GOLD, headBase * headOffset)
	head.Reflectance = 0.12
	rig.Joints.Head = { Weld = headWeld, Base = headBase, Offset = headOffset }
	local hf = -0.4 * s
	-- The face: narrow eyes, a nose, full lips, a strong chin.
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Eye", Vector3.new(0.22, 0.07, 0.05) * s, EYE, CFrame.new(side * 0.17 * s, 0.1 * s, hf - 0.02 * s) * CFrame.Angles(0, 0, side * -0.22), Enum.Material.Neon)
		box(model, head, "Lid", Vector3.new(0.26, 0.06, 0.06) * s, LINE, CFrame.new(side * 0.17 * s, 0.16 * s, hf - 0.03 * s) * CFrame.Angles(0, 0, side * -0.22))
	end
	box(model, head, "Nose", Vector3.new(0.09, 0.26, 0.1) * s, GOLD_SHADE, CFrame.new(0, -0.04 * s, hf - 0.04 * s))
	box(model, head, "Lips", Vector3.new(0.3, 0.12, 0.08) * s, LIP, CFrame.new(0, -0.27 * s, hf - 0.02 * s))
	box(model, head, "Chin", Vector3.new(0.42, 0.18, 0.2) * s, GOLD_SHADE, CFrame.new(0, -0.44 * s, hf + 0.08 * s))
	-- The hood sides, down past the jaw.
	for _, side in ipairs({ -1, 1 }) do
		box(model, head, "Hood", Vector3.new(0.18, 1.1, 0.95) * s, GOLD_SHADE, CFrame.new(side * 0.46 * s, -0.05 * s, 0.06 * s) * CFrame.Angles(0, 0, side * 0.08))
	end
	box(model, head, "HoodBack", Vector3.new(1.0, 1.2, 0.2) * s, GOLD_SHADE, CFrame.new(0, 0, 0.48 * s))
	-- The wedge: slabs from a wide brim narrowing to a flat top, leaning back.
	local layers = 6
	for k = 0, layers - 1 do
		local f = k / (layers - 1)
		local w = (1.25 - f * 0.7) * s
		local d = (1.1 - f * 0.45) * s
		box(model, head, "Wedge", Vector3.new(w, 0.3 * s, d), k % 2 == 0 and GOLD or GOLD_LIGHT, CFrame.new(0, (0.5 + k * 0.27) * s, (0.08 + f * 0.25) * s))
	end
	box(model, head, "WedgeTop", Vector3.new(0.6, 0.12, 0.7) * s, GOLD_LIGHT, CFrame.new(0, (0.5 + layers * 0.27) * s, 0.36 * s))
	-- The brim over the eyes and the sharp ridge up the front.
	box(model, head, "Brim", Vector3.new(1.2, 0.16, 0.3) * s, GOLD_SHADE, CFrame.new(0, 0.36 * s, hf - 0.1 * s))
	box(model, head, "Ridge", Vector3.new(0.14, 1.5, 0.14) * s, GOLD_LIGHT, CFrame.new(0, 1.17 * s, -0.25 * s) * CFrame.Angles(0.34, 0, 0) * CFrame.Angles(0, math.pi / 4, 0))
	for _, side in ipairs({ -1, 1 }) do
		-- Shading on the two slanted faces either side of the ridge.
		box(model, head, "WedgeShade", Vector3.new(0.05, 1.3, 0.5) * s, GOLD_SHADE, CFrame.new(side * (0.5 - 0.15) * s, 1.1 * s, 0.05 * s) * CFrame.Angles(0.34, 0, side * 0.22))
	end

	-- Thick arms with dials on the wrists.
	for _, a in ipairs({ { "ArmL", -1 }, { "ArmR", 1 } }) do
		local side = a[2]
		box(model, torso, "Shoulder", Vector3.new(0.9, 0.8, 0.9) * s, GOLD_LIGHT, CFrame.new(side * 1.45 * s, 0.6 * s, 0))
		local base = CFrame.new(side * 1.5 * s, 0.4 * s, 0)
		local offset = CFrame.new(0, -1.1 * s, 0)
		local size = Vector3.new(0.65, 2.2, 0.65) * s
		local arm, weld = box(model, torso, a[1], size, GOLD, base * offset)
		rig.Joints[a[1]] = { Weld = weld, Base = base, Offset = offset }
		box(model, arm, "Bicep", Vector3.new(0.72, 0.7, 0.72) * s, GOLD_LIGHT, CFrame.new(0, 0.55 * s, -0.02 * s))
		box(model, arm, "Forearm", Vector3.new(0.74, 0.8, 0.74) * s, GOLD_SHADE, CFrame.new(0, -0.5 * s, 0))
		dial(model, arm, CFrame.new(side * 0.4 * s, -0.55 * s, 0), s)
		local hand = box(model, arm, "Hand", Vector3.new(0.6, 0.55, 0.55) * s, GOLD, CFrame.new(0, -1.35 * s, 0))
		for f = -1.5, 1.5 do
			box(model, hand, "Finger", Vector3.new(0.11, 0.38, 0.11) * s, GOLD_SHADE, CFrame.new(f * 0.13 * s, -0.4 * s, -0.06 * s))
		end
		if a[1] == "ArmR" then
			local point = Instance.new("Attachment")
			point.Name = "NailPoint"
			point.Position = Vector3.new(0, -0.3 * s, 0)
			point.Parent = hand
			rig.NailPoint = point
		end
	end

	-- Legs: a "D" on each shin, heavy feet.
	for i, side in ipairs({ -1, 1 }) do
		local base = CFrame.new(side * 0.48 * s, -2.1 * s, 0)
		local offset = CFrame.new(0, -1.2 * s, 0)
		local size = Vector3.new(0.72, 2.4, 0.72) * s
		local leg, weld = box(model, torso, "Leg" .. i, size, GOLD, base * offset)
		rig.Joints["Leg" .. i] = { Weld = weld, Base = base, Offset = offset }
		box(model, leg, "Thigh", Vector3.new(0.8, 0.9, 0.8) * s, GOLD_LIGHT, CFrame.new(0, 0.7 * s, 0))
		box(model, leg, "Knee", Vector3.new(0.6, 0.36, 0.12) * s, GOLD_SHADE, CFrame.new(0, 0.05 * s, -0.4 * s))
		local shin = box(model, leg, "Shin", Vector3.new(0.66, 0.8, 0.1) * s, GOLD_LIGHT, CFrame.new(0, -0.55 * s, -0.4 * s))
		letterD(model, shin, CFrame.new(0, 0, -0.06 * s), 0.6 * s, s)
		box(model, leg, "Foot", Vector3.new(0.66, 0.3, 1.0) * s, GOLD_SHADE, CFrame.new(0, -1.3 * s, -0.17 * s))
	end
	return model, rig
end

return TheWorldStand
end
end
