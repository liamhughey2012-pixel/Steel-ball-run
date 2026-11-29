--[[
	Pucci_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Enrico Pucci (Part 6): Whitesnake; C-Moon from the Green Baby; Made in Heaven from the fourteen words.
	Its other half is Pucci_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.CMoon = {
	M1 = { -- C-MOON COMBO: strikes from wherever C-Moon is (even far away while you steer it)
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Reach = 6, Size = Vector3.new(6, 6, 7),
		Hits = {
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.6, Stun = 0.5, Knockback = 6 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 10, Launch = 0 },
		},
		-- The finisher turns their gravity over: they fall UP for Time, then
		-- it snaps back and slams them down.
		Invert = { Time = 0.7, RiseSpeed = 26, SlamSpeed = 110, SlamDamage = 7, SlamStun = 0.9 },
	},
	Gravity = { -- 1: GRAVITY FLIP: a menu (UP / DOWN / LEFT / RIGHT); a zone where gravity points that way, and yours flips too
		Cooldown = 14, Time = 4.5, TickEvery = 0.1,
		Forward = 14, Radius = 13, Height = 40,
		UpSpeed = 12, DownSpeed = 60, SideSpeed = 26, PinnedSpeed = 0.3,
		EnterDamage = 4, EnterStun = 0.4,
		TickDamage = 0.8, TickDamageEvery = 0.5,
		CrashDamage = 9, CrashStun = 0.9, -- when gravity snaps back
		-- YOUR gravity flips the same way (walk on walls, the screen turns):
		SelfTime = 10, SelfMaxFall = 70, SurfaceRange = 150, SelfNoSurfaceTime = 2.5,
	},
	Inversion = { -- 2: SURFACE INVERSION: the nearest enemy (to C-Moon) turned inside out
		Cooldown = 13, MissCooldown = 3, Windup = 0.3,
		Range = 10, Cone = 90,
		Damage = 14, Stun = 1.0, Knockback = 10,
		Slow = 0.6, SlowTime = 3,
		BleedTicks = 3, BleedEvery = 0.7, BleedDamage = 2,
		FlipTime = 3, -- their screen turns upside down this long (they're "inside out")
		DisorientedBonus = 1.4, -- x damage on someone caught in a gravity zone or already inverted
	},
	Repel = { -- 3: CENTER OF GRAVITY: everything near falls TOWARD C-Moon, then it turns and they're flung out
		Cooldown = 11, Radius = 18,
		PullRadius = 26, PullTime = 0.7, PullSpeed = 40, PullDamage = 2,
		Damage = 9, Stun = 0.7, Knockback = 60, Launch = 18,
		PulledBonus = 1.25, -- x damage on the fling for anyone it pulled in
	},
	Pilot = { -- R: REMOTE CONTROL: steer C-Moon at any distance (no range limit)
		Speed = 36, Cooldown = 3,
		HitBreaks = true, -- getting hit while steering snaps it back
	},
	Ultimate = { -- NEW MOON: everyone near C-Moon falls into the sky, then is slammed back down
		Windup = 1.8, Radius = 40,
		LiftDamage = 6, Rise = 1.8, RiseSpeed = 22,
		SlamSpeed = 120, SlamDamage = 22, SlamStun = 1.2,
		CraterRadius = 10, CraterDamage = 6, -- each landing knocks down anyone round it
	},
}
TuskConfig.GreenBaby = {
	Enabled = true,
	Every = 420, -- 7 minutes
	FirstAfter = 90, -- the first one, this long after the server starts
	StudioFirstAfter = 20,
	Radius = 340, -- how far from the map's middle it can turn up
	MaxHeight = 10, -- never up on the mountains
	TakeTime = 1.2, -- hold E this long
	CutsceneTime = 10, -- he's untouchable this long while it plays; then he's C-Moon
}
TuskConfig.Heaven = {
	Enabled = true,
	UseLaunchSite = true, -- the point is the rocket pad at the Launch Site (Cape Canaveral) when the map has it
	MinRadius = 180, MaxRadius = 340, -- otherwise: how far from the map's middle the point is
	MaxHeight = 12,
	PointRadius = 9, -- stay this close while you say the words
	WordEvery = 0.85, -- 14 words: about 12 s
	RetryDelay = 4, -- after the words break
	CutsceneTime = 7.5, -- he's untouchable this long; then he's Made in Heaven
}
TuskConfig.MadeInHeaven = {
	Passive = { Speed = 1.3 }, -- always this much faster
	M1 = { -- MADE IN HEAVEN COMBO: a blur of quick strikes
		Interval = 0.2, ResetAfter = 1.0, EndLag = 0.7, Windup = 0.05,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 50, Launch = 16, ShockwaveRadius = 7, AoeRadius = 7 },
		},
	},
	Blitz = { -- 1: SPEED BLITZ: he streaks far ahead in an instant; everyone on the line is hit
		Cooldown = 7, Distance = 45, Width = 5,
		Damage = 10, Stun = 0.9, Knockback = 20, Launch = 10,
	},
	Knives = { -- 2: ACCELERATED KNIVES: a fan of knives that speed up, all into the nearest enemy in front
		Cooldown = 10, MissCooldown = 2, Windup = 0.2,
		Range = 55, Cone = 70,
		Count = 8, Every = 0.06, Damage = 2.5, Stun = 0.3, FinalKnockback = 20,
	},
	Accel = { -- 3: TIME ACCELERATION: much faster for a while; the combo comes twice as quick
		Cooldown = 18, Time = 6, Speed = 1.6, ComboSpeed = 0.5,
	},
	Ultimate = { -- UNIVERSE RESET: time races to the end of the universe, then everyone near is struck at the reset
		Windup = 3.8, Radius = 60,
		Damage = 30, Stun = 1.5, Knockback = 70, Launch = 30,
	},
}
TuskConfig.Pucci = {
	M1 = { -- WHITESNAKE COMBO: chops and punches; the 4th is a heavy blow that launches
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(5.5, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.0, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 46, Launch = 15, ShockwaveRadius = 6.5, AoeRadius = 6.5 },
		},
	},
	StandDisc = { -- 1: STAND DISC: their Stand disc pulled out: hit, and no abilities / ultimate for Silence seconds
		Cooldown = 16, MissCooldown = 3, Windup = 0.3,
		Range = 10, Cone = 70,
		Damage = 8, Stun = 0.8, Knockback = 12, Silence = 4,
	},
	Fog = { -- 2: MELTING FOG: a hallucination round him; everyone in it is slowed and hurt, their view clouded
		Cooldown = 18, Radius = 16, Time = 5, TickEvery = 0.5,
		TickDamage = 1.5, Slow = 0.6,
	},
	Command = { -- 3: COMMAND DISC: "STOP." pushed into the nearest enemy in front: frozen
		Cooldown = 12, MissCooldown = 3, Windup = 0.25,
		Range = 14, Cone = 70,
		Damage = 7, Stun = 1.8,
	},
	Ultimate = { -- DISC EXTRACTION: both discs taken from the nearest enemy in front: a huge hit, long silence, slowed
		Windup = 0.8, Range = 16, Cone = 90,
		Damage = 22, Stun = 1.2, Knockback = 30, Launch = 10,
		Silence = 8, Slow = 0.55,
	},
	CorpseDream = { Radius = 18, Damage = 6, Stun = 1.2 }, -- corpse move MELTING DREAM: everyone near melts for a moment (stunned)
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "pucci" or __expect.Side ~= "server") then
		error("this is the code for Pucci_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Pucci_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: CMoon
-- ======================================================================
__modules["CMoon"] = function()
--[[
	CMoon  (ServerScriptService.SpinServer.TuskActs.CMoon)

	C-MOON: what Whitesnake becomes when Enrico Pucci takes in the GREEN
	BABY (GreenBabyService). Registered as "Act" 37; back to Whitesnake
	(Act 36) when he goes down. C-Moon makes HIM the centre of gravity.
	  M1        C-MOON COMBO: strikes from wherever C-Moon is
	  Ability 1 GRAVITY FLIP: a zone where gravity points the way YOU aim:
	            aim at the sky and everyone in it falls upward; aim at the
	            ground and they're pinned flat; aim sideways and they fall
	            sideways. When it ends gravity snaps back and they crash
	  Ability 2 SURFACE INVERSION: C-Moon's touch turns the nearest enemy
	            inside out: a big hit, then they bleed and stagger
	  Ability 3 CENTER OF GRAVITY: everything near C-Moon is flung away
	  R         REMOTE CONTROL: send C-Moon off and steer it at ANY
	            distance while you stand still; your camera follows it. Its
	            moves come from where it is. R again brings it back. If YOU
	            are hit while steering, it snaps back
	  Ultimate  NEW MOON: gravity turns upside down round C-Moon: everyone
	            near falls into the sky, then it slams back the right way up
	The server owns C-Moon's position while it's steered (the client only
	sends movement input, "Steer") and publishes it as StandRemotePos /
	StandRemoteYaw, which TuskStand draws everywhere (as for John Rod).
	Numbers: TuskConfig.CMoon. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local CMoon = {}
local cfg = TuskConfig.CMoon
local ACT = 37
local STAND_HEIGHT = 4.2
local SIDE = CFrame.new(2.4, 0, 1.8)

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function unitOr(v, fallback)
	return v.Magnitude > 1e-3 and v.Unit or fallback
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function rayParams(ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	return params
end

local function slow(S, target, key, multiplier, seconds)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	S.Adapter.setMoveModifier(humanoid, key, multiplier)
	local token = tostring({})
	target:SetAttribute(key .. "Token", token)
	task.delay(seconds, function()
		if humanoid.Parent and target:GetAttribute(key .. "Token") == token then
			S.Adapter.setMoveModifier(humanoid, key, nil)
			target:SetAttribute(key .. "Token", nil)
		end
	end)
end

-- Push someone with a constant velocity (gravity pulling them a new way).
local function pushOn(target, velocity)
	local root = target:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local att = Instance.new("Attachment")
	att.Name = "CMoonGravity"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	local mass = root.AssemblyMass
	lv.MaxForce = ((mass == mass and mass > 0) and mass or 20) * 3000 -- (finite: infinite forces fling people into the void)
	lv.VectorVelocity = velocity
	lv.Parent = att
	return att
end

---------------------------------------------------------------------------
-- Where C-Moon is
---------------------------------------------------------------------------
local function moonCFrame(state, root)
	local m = state.Moon
	if m and m.Piloting then
		return CFrame.new(m.Pos) * CFrame.Angles(0, m.Yaw, 0)
	end
	local cf = root.CFrame * SIDE
	return CFrame.new(cf.Position + Vector3.new(0, STAND_HEIGHT - 3, 0)) * (root.CFrame - root.CFrame.Position)
end
CMoon.moonCFrame = moonCFrame

-- Where its moves come from: C-Moon while it's steered, else in front of him.
local function origin(state, root)
	local m = state.Moon
	if m and m.Piloting then
		return m.Pos - Vector3.new(0, STAND_HEIGHT - 3, 0)
	end
	return root.Position
end

local function publish(character, m)
	if m and m.Piloting then
		character:SetAttribute("StandRemotePos", m.Pos)
		character:SetAttribute("StandRemoteYaw", m.Yaw)
	else
		character:SetAttribute("StandRemotePos", nil)
		character:SetAttribute("StandRemoteYaw", nil)
	end
end

---------------------------------------------------------------------------
-- R: REMOTE CONTROL (any distance)
---------------------------------------------------------------------------
local function endPilot(S, player, state, reason)
	local m = state.Moon
	if not m or not m.Piloting then
		return
	end
	m.Piloting = false
	local character = state.Character
	if character then
		publish(character, nil)
		character:SetAttribute("CMoonPiloting", nil)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "CMoonPilot", nil)
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "Pilot", Phase = "Return", From = m.Pos, Reason = reason })
	end
	S.startCooldown(player, state, "Pilot", cfg.Pilot.Cooldown, 4)
end
CMoon.endPilot = endPilot

local function groundAt(pos, ignore)
	local hit = workspace:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -80, 0), rayParams(ignore))
	return hit and Vector3.new(pos.X, hit.Position.Y + STAND_HEIGHT, pos.Z) or pos
end

local function stepMoon(S, player, state, dt)
	local m = state.Moon
	local character, _, root = alive(S, player)
	if not root or state.Character ~= character then
		endPilot(S, player, state, "Gone")
		return false
	end
	local move = m.Move
	if move and move.Magnitude > 0.05 then
		local dir = unitOr(flat(move), Vector3.new())
		local want = m.Pos + dir * cfg.Pilot.Speed * dt
		local ignore = { character, workspace:FindFirstChild("SpinClientFX") }
		local wall = workspace:Raycast(m.Pos, flat(want - m.Pos), rayParams(ignore))
		if wall then
			-- It floats up over walls rather than stopping.
			want = m.Pos + Vector3.new(0, cfg.Pilot.Speed * dt, 0)
			m.Pos = want
		else
			local grounded = groundAt(want, ignore)
			m.Pos = grounded.Y < want.Y - 0.5 and Vector3.new(want.X, math.max(grounded.Y, want.Y - cfg.Pilot.Speed * dt), want.Z) or grounded
		end
		m.Yaw = math.atan2(-dir.X, -dir.Z)
	end
	publish(character, m)
	return true
end

local function startPilot(S, player, state)
	local character, _, root = alive(S, player)
	local start = moonCFrame(state, root)
	local look = start.LookVector
	state.Moon = { Piloting = true, Pos = start.Position, Yaw = math.atan2(-look.X, -look.Z), Move = Vector3.new() }
	character:SetAttribute("CMoonPiloting", true)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "CMoonPilot", 0)
	end
	publish(character, state.Moon)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Pilot", Phase = "Send", Position = state.Moon.Pos })
	local m = state.Moon
	local last = now()
	local function tick()
		if state.Moon ~= m or not m.Piloting then
			return
		end
		local t = now()
		local dt = math.clamp(t - last, 0, 0.2)
		last = t
		if stepMoon(S, player, state, dt) then
			task.delay(0.05, tick)
		end
	end
	tick()
end

function CMoon.Steer(S, player, state, move)
	local m = state.Moon
	if not m or not m.Piloting then
		return
	end
	if typeof(move) ~= "Vector3" or move ~= move or move.Magnitude > 2 then
		return
	end
	m.Move = flat(move)
end

function CMoon.Special(S, player, state)
	local m = state.Moon
	if m and m.Piloting then
		endPilot(S, player, state, "Recall")
		return
	end
	if state.IsBot or not ready(S, player, state, "Pilot", 4) then
		return
	end
	startPilot(S, player, state)
end

---------------------------------------------------------------------------
-- M1: C-MOON COMBO (from wherever C-Moon is)
---------------------------------------------------------------------------
local function hitBox(S, player, cf, size, info, maxTargets)
	local character = player.Character
	if not character then
		return 0
	end
	local count, hitList = 0, {}
	for _, target in ipairs(S.Hitbox.inBox(character, cf, size, maxTargets or 4)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local hitInfo = {}
			for k, v in pairs(info) do
				hitInfo[k] = v
			end
			hitInfo.Direction = info.Direction or flat(tr.Position - cf.Position)
			hitInfo.Position = tr.Position
			if S.hit(player, target, hitInfo) then
				count = count + 1
				table.insert(hitList, target)
			end
		end
	end
	return count, hitList
end

local function facing(S, state, root, aim)
	local cf = moonCFrame(state, root)
	local dir = typeof(aim) == "Vector3" and flat(aim) or Vector3.new()
	dir = unitOr(dir, flat(state.Moon and state.Moon.Piloting and cf.LookVector or root.CFrame.LookVector))
	if state.Moon and state.Moon.Piloting then
		state.Moon.Yaw = math.atan2(-dir.X, -dir.Z)
	end
	local from = origin(state, root)
	return CFrame.lookAt(from, from + dir), dir
end

function CMoon.M1(S, player, state, aim)
	local c = cfg.M1
	local character, _, root = alive(S, player)
	if not root or S.isBusy(state) then
		return
	end
	local t = os.clock()
	if t - (state.LastM1 or 0) < c.Interval then
		return
	end
	if t - (state.LastM1 or 0) > c.ResetAfter then
		state.Combo = 0
	end
	state.Combo = (state.Combo or 0) % #c.Hits + 1
	state.LastM1 = t
	local index = state.Combo
	local hit = c.Hits[index]
	if index == #c.Hits then
		S.lock(state, c.EndLag)
	end
	local cf, dir = facing(S, state, root, aim)
	local box = cf * CFrame.new(0, 0, -c.Reach / 2 - 1)
	local n, struck = hitBox(S, player, box, c.Size, { Damage = hit.Damage, Stun = hit.Stun, Knockback = hit.Knockback, Launch = hit.Launch, Direction = dir, Source = "CMoonStrike" }, 3)
	S.fx("M1", { Character = character, Act = ACT, Index = index, Position = cf.Position, Direction = dir, Hit = n > 0, Remote = state.Moon and state.Moon.Piloting or nil })
	-- The finisher: their gravity turns over for a moment (they fall UP),
	-- then it snaps back and slams them into the ground.
	if index == #c.Hits and c.Invert then
		for _, target in ipairs(struck or {}) do
			if target:GetAttribute(S.Adapter.Settings.ArmorAttribute) ~= true then
				local att = pushOn(target, Vector3.new(0, c.Invert.RiseSpeed, 0))
				S.fx("Ability", { Character = character, Act = ACT, Move = "M1Invert", Phase = "Up", Target = target, Time = c.Invert.Time })
				task.delay(c.Invert.Time, function()
					if att and att.Parent then
						att:Destroy()
					end
					local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
					if tr and aliveModel(target) then
						local down = pushOn(target, Vector3.new(0, -c.Invert.SlamSpeed, 0))
						task.delay(0.35, function()
							if down and down.Parent then
								down:Destroy()
							end
						end)
						S.hit(player, target, { Damage = c.Invert.SlamDamage, Stun = c.Invert.SlamStun, Knockback = 0, Position = tr.Position, Source = "CMoonSlam" })
						S.fx("Ability", { Character = character, Act = ACT, Move = "M1Invert", Phase = "Slam", Target = target })
					end
				end)
			end
		end
	end
end

---------------------------------------------------------------------------
-- 1: GRAVITY FLIP (gravity points the way you aim, in a zone)
---------------------------------------------------------------------------
-- The way gravity will point: straight up or down if you aim steeply,
-- otherwise flat along your aim.
local function gravityDir(aim, fallback)
	local a = typeof(aim) == "Vector3" and aim.Magnitude > 0.01 and aim.Unit or fallback
	if a.Y > 0.55 then
		return Vector3.new(0, 1, 0), "UP"
	elseif a.Y < -0.75 then
		return Vector3.new(0, -1, 0), "DOWN"
	end
	return unitOr(flat(a), fallback), "SIDEWAYS"
end
CMoon.gravityDir = gravityDir

local zones = {} -- [player] = token

local function gravityFlip(S, player, state, aim)
	local c = cfg.Gravity
	if not ready(S, player, state, "Gravity", 1) then
		return
	end
	S.startCooldown(player, state, "Gravity", c.Cooldown, 1)
	S.lock(state, 0.35)
	local character, _, root = alive(S, player)
	-- From the gravity menu: { Aim, Gravity = a direction, Kind = UP / DOWN /
	-- LEFT / RIGHT }. (NPCs and old clients send just the aim.)
	local choice = typeof(aim) == "table" and aim or nil
	if choice then
		aim = typeof(choice.Aim) == "Vector3" and choice.Aim or nil
	end
	local dir, kind = gravityDir(aim, flat(root.CFrame.LookVector).Unit)
	if choice and typeof(choice.Gravity) == "Vector3" and choice.Gravity == choice.Gravity and choice.Gravity.Magnitude > 0.5 then
		local g = choice.Gravity.Unit
		if g.Y > 0.9 then
			dir, kind = Vector3.new(0, 1, 0), "UP"
		elseif g.Y < -0.9 then
			dir, kind = Vector3.new(0, -1, 0), "DOWN"
		elseif flat(g).Magnitude > 0.5 then
			dir = flat(g).Unit
			kind = (choice.Kind == "LEFT" or choice.Kind == "RIGHT") and choice.Kind or "SIDEWAYS"
		end
	end
	-- Where: round C-Moon if it's out, else in front of him.
	local from = origin(state, root)
	local look = typeof(aim) == "Vector3" and unitOr(flat(aim), flat(root.CFrame.LookVector).Unit) or flat(root.CFrame.LookVector).Unit
	local center = (state.Moon and state.Moon.Piloting) and from or (from + look * c.Forward)
	center = Moves.groundBelow(center, { character })
	local token = {}
	zones[player] = token
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Gravity", Phase = "Zone", Position = center, Radius = c.Radius, Height = c.Height, Time = c.Time, Direction = dir, Kind = kind })
	local caught = {} -- [target] = { Att = attachment }
	local speed = kind == "UP" and c.UpSpeed or (kind == "DOWN" and c.DownSpeed or c.SideSpeed)
	local function inside(tr)
		local d = flat(tr.Position - center).Magnitude
		local y = tr.Position.Y - center.Y
		return d <= c.Radius and y >= -4 and y <= c.Height
	end
	local function release(target, entry)
		if entry.Att and entry.Att.Parent then
			entry.Att:Destroy()
		end
		entry.Att = nil
		if kind == "DOWN" then
			local hum = target:FindFirstChildOfClass("Humanoid")
			if hum then
				S.Adapter.setMoveModifier(hum, "CMoonPinned", nil)
			end
		end
	end
	local ticks = math.floor(c.Time / c.TickEvery)
	for k = 1, ticks do
		task.delay(k * c.TickEvery, function()
			if zones[player] ~= token or state.Life ~= life then
				for target, entry in pairs(caught) do
					release(target, entry)
				end
				return
			end
			local char = alive(S, player)
			if not char then
				return
			end
			local seen = {}
			for _, target in ipairs(S.Hitbox.inRadius(char, center + Vector3.new(0, c.Height / 2, 0), math.max(c.Radius, c.Height) + 2, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and aliveModel(target) and inside(tr) and target:GetAttribute(S.Adapter.Settings.ArmorAttribute) ~= true then
					seen[target] = true
					local entry = caught[target]
					if not entry then
						entry = {}
						caught[target] = entry
						if S.hit(player, target, { Damage = c.EnterDamage, Stun = c.EnterStun, Knockback = 0, Position = tr.Position, Source = "CMoonGravity" }) then
							S.fx("Ability", { Character = char, Act = ACT, Move = "Gravity", Phase = "Caught", Target = target, Direction = dir, Kind = kind })
						end
					end
					if not entry.Att or not entry.Att.Parent then
						entry.Att = pushOn(target, dir * speed)
						if kind == "DOWN" then
							local hum = target:FindFirstChildOfClass("Humanoid")
							if hum then
								S.Adapter.setMoveModifier(hum, "CMoonPinned", c.PinnedSpeed)
							end
						end
					end
					if k % math.max(1, math.floor(c.TickDamageEvery / c.TickEvery)) == 0 then
						S.hit(player, target, { Damage = c.TickDamage, Stun = 0.05, Knockback = 0, Position = tr.Position, Source = "CMoonGravity" })
					end
				end
			end
			-- Out of the zone: gravity is normal again for them.
			for target, entry in pairs(caught) do
				if not seen[target] and entry.Att then
					release(target, entry)
				end
			end
			if k == ticks then
				zones[player] = nil
				-- Gravity snaps back: everyone it caught crashes.
				local crashed = {}
				for target, entry in pairs(caught) do
					release(target, entry)
					local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
					if tr and aliveModel(target) and S.hit(player, target, { Damage = c.CrashDamage, Stun = c.CrashStun, Knockback = 0, Position = tr.Position, Source = "CMoonCrash" }) then
						table.insert(crashed, target)
					end
				end
				S.fx("Ability", { Character = char, Act = ACT, Move = "Gravity", Phase = "Snap", Position = center, Targets = crashed })
			end
		end)
	end
end

---------------------------------------------------------------------------
-- 2: SURFACE INVERSION (turned inside out)
---------------------------------------------------------------------------
local function nearestTo(S, character, pos, range, look, cone)
	local best, bestD
	local cosLimit = math.cos(math.rad((cone or 360) / 2))
	for _, target in ipairs(S.Hitbox.inRadius(character, pos, range, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and aliveModel(target) then
			local off = flat(tr.Position - pos)
			if off.Magnitude < 0.5 or not look or off.Unit:Dot(look) >= cosLimit then
				local d = (tr.Position - pos).Magnitude
				if not bestD or d < bestD then
					best, bestD = target, d
				end
			end
		end
	end
	return best
end

local function inversion(S, player, state, aim)
	local c = cfg.Inversion
	if not ready(S, player, state, "Inversion", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local from = origin(state, root)
	local look = typeof(aim) == "Vector3" and unitOr(flat(aim), flat(root.CFrame.LookVector).Unit) or flat(root.CFrame.LookVector).Unit
	local target = nearestTo(S, character, from, c.Range, look, c.Cone)
	S.startCooldown(player, state, "Inversion", target and c.Cooldown or c.MissCooldown, 2)
	S.lock(state, c.Windup + 0.3)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Inversion", Phase = "Wind", Windup = c.Windup, Target = target, Remote = state.Moon and state.Moon.Piloting or nil })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local f = origin(state, r)
		local tr = target and aliveModel(target) and target:FindFirstChild("HumanoidRootPart")
		if not tr or (tr.Position - f).Magnitude > c.Range + 3 then
			S.fx("Ability", { Character = char, Act = ACT, Move = "Inversion", Phase = "Miss", Position = f + look * 4 })
			return
		end
		local dir = unitOr(flat(tr.Position - f), look)
		-- Caught in a gravity zone (or already inverted)? It tears harder.
		local mult = 1
		if tr:FindFirstChild("CMoonGravity") or (target:GetAttribute("CMoonInvertedUntil") or 0) > now() then
			mult = c.DisorientedBonus or 1.4
		end
		if S.hit(player, target, { Damage = c.Damage * mult, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = "CMoonInversion" }) then
			slow(S, target, "CMoonInverted", c.Slow, c.SlowTime)
			-- Turned inside out: for them, the world is upside down for a while.
			target:SetAttribute("CMoonInvertedUntil", now() + (c.FlipTime or c.SlowTime))
			S.fx("Ability", { Character = char, Act = ACT, Move = "Inversion", Phase = "Invert", Target = target, Time = c.SlowTime })
			for k = 1, c.BleedTicks do
				task.delay(k * c.BleedEvery, function()
					local t2 = target.Parent and target:FindFirstChild("HumanoidRootPart")
					if t2 and aliveModel(target) then
						S.hit(player, target, { Damage = c.BleedDamage, Stun = 0.1, Knockback = 0, Position = t2.Position, Source = "CMoonInverted", Unblockable = true })
					end
				end)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- 3: CENTER OF GRAVITY (everything near is flung away)
---------------------------------------------------------------------------
local function repel(S, player, state)
	local c = cfg.Repel
	if not ready(S, player, state, "Repel", 3) then
		return
	end
	S.startCooldown(player, state, "Repel", c.Cooldown, 3)
	S.lock(state, (c.PullTime or 0.7) + 0.3)
	local character, _, root = alive(S, player)
	local center = origin(state, root)
	local life = state.Life
	-- 1. EVERYTHING FALLS TOWARD C-MOON: everyone near is pulled in.
	S.fx("Ability", { Character = character, Act = ACT, Move = "Repel", Phase = "Pull", Position = center, Radius = c.PullRadius or c.Radius, Time = c.PullTime or 0.7 })
	local pulled = {}
	local steps = 7
	for k = 1, steps do
		task.delay((c.PullTime or 0.7) * (k - 1) / steps, function()
			local char = alive(S, player)
			if not char or state.Life ~= life then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(char, center, c.PullRadius or c.Radius, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and target:GetAttribute(S.Adapter.Settings.ArmorAttribute) ~= true then
					local toward = center - tr.Position
					if toward.Magnitude > 4 then
						local att = pushOn(target, toward.Unit * (c.PullSpeed or 40))
						task.delay((c.PullTime or 0.7) / steps + 0.02, function()
							if att and att.Parent then
								att:Destroy()
							end
						end)
					end
					if not pulled[target] then
						pulled[target] = true
						S.hit(player, target, { Damage = c.PullDamage or 2, Stun = (c.PullTime or 0.7) + 0.2, Knockback = 0, Position = tr.Position, Source = "CMoonPull" })
					end
				end
			end
		end)
	end
	-- 2. ...THEN IT TURNS: they're flung out (harder if they were pulled in).
	task.delay(c.PullTime or 0.7, function()
		local char = alive(S, player)
		if not char or state.Life ~= life then
			return
		end
		local hit = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, center, c.Radius, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local dir = unitOr(flat(tr.Position - center), Vector3.new(0, 0, -1))
				local dmg = c.Damage * (pulled[target] and (c.PulledBonus or 1.25) or 1)
				if S.hit(player, target, { Damage = dmg, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = "CMoonRepel" }) then
					table.insert(hit, target)
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Repel", Phase = "Burst", Position = center, Radius = c.Radius, Targets = hit })
	end)
end

function CMoon.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		gravityFlip(S, player, state, aim)
	elseif slot == 2 then
		inversion(S, player, state, aim)
	elseif slot == 3 then
		repel(S, player, state)
	end
end

---------------------------------------------------------------------------
-- NEW MOON (ultimate): gravity upside down round C-Moon, then slammed back
---------------------------------------------------------------------------
function CMoon.Ultimate(S, player, state)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local center = origin(state, root)
	local targets = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, center, u.Radius, 16)) do
		if aliveModel(target) then
			table.insert(targets, target)
		end
	end
	if #targets == 0 then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	S.lock(state, u.Windup + u.Rise + 0.4)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup, Position = center, Radius = u.Radius })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		local lifted = {}
		for _, target in ipairs(targets) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and aliveModel(target) and target:GetAttribute(S.Adapter.Settings.ArmorAttribute) ~= true then
				S.hit(player, target, { Damage = u.LiftDamage, Stun = u.Rise + 0.6, Knockback = 0, Position = tr.Position, Source = "CMoonNewMoon", Unblockable = true })
				local att = pushOn(target, Vector3.new(0, u.RiseSpeed, 0))
				table.insert(lifted, { Target = target, Att = att })
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rise", Targets = targets, Time = u.Rise, Position = center })
		task.delay(u.Rise, function()
			local slammed = {}
			for _, e in ipairs(lifted) do
				if e.Att and e.Att.Parent then
					e.Att:Destroy()
				end
				-- Slammed back down.
				local tr = e.Target.Parent and e.Target:FindFirstChild("HumanoidRootPart")
				if tr then
					local down = pushOn(e.Target, Vector3.new(0, -u.SlamSpeed, 0))
					task.delay(0.6, function()
						if down and down.Parent then
							down:Destroy()
						end
					end)
					if state.Life == life and aliveModel(e.Target) and S.hit(player, e.Target, { Damage = u.SlamDamage, Stun = u.SlamStun, Knockback = 0, Position = tr.Position, Source = "CMoonNewMoon", Unblockable = true }) then
						table.insert(slammed, e.Target)
					end
				end
			end
			-- Each landing is a crater: anyone near it is knocked flat too.
			for _, e in ipairs(slammed) do
				local tr = e.Parent and e:FindFirstChild("HumanoidRootPart")
				if tr then
					for _, other in ipairs(S.Hitbox.inRadius(character, tr.Position, u.CraterRadius or 10, 8)) do
						if other ~= e then
							local orr = other:FindFirstChild("HumanoidRootPart")
							if orr then
								S.hit(player, other, { Damage = u.CraterDamage or 6, Stun = 0.6, Knockback = 30, Launch = 10, Direction = orr.Position - tr.Position, Position = orr.Position, Source = "CMoonCrater" })
							end
						end
					end
				end
			end
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Slam", Targets = slammed })
		end)
	end)
end

function CMoon.Cleanup(S, player, state)
	endPilot(S, player, state, "Switch")
	state.Moon = nil
	zones[player] = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

---------------------------------------------------------------------------
-- If YOU are hit while steering it, it snaps back.
---------------------------------------------------------------------------
local started = false
function CMoon.Init(S)
	if started then
		return
	end
	started = true
	S.Adapter.on("Hit", function(_, target, _, info)
		if not target or not target:GetAttribute("CMoonPiloting") then
			return
		end
		if info and info.Source and string.sub(info.Source, 1, 5) == "CMoon" then
			return
		end
		for player, state in pairs(S.States) do
			if state.Character == target and state.Moon and state.Moon.Piloting and cfg.Pilot.HitBreaks then
				endPilot(S, player, state, "Hit")
			end
		end
	end)
end

return CMoon
end

-- ======================================================================
-- MODULE: GreenBabyService
-- ======================================================================
__modules["GreenBabyService"] = function()
--[[
	GreenBabyService  (ServerScriptService.SpinServer.GreenBabyService)

	THE GREEN BABY. Every TuskConfig.GreenBaby.Every seconds (7 minutes) a
	small green baby turns up somewhere on open, low ground on the map,
	crawling. Only players playing ENRICO PUCCI (Whitesnake, Act 36) can
	see it highlighted green and take it (their clients draw the highlight
	and show the "hold E" prompt; CMoonVFX); the server refuses anyone else.
	Taking it: the baby is gone, everyone near sees the cutscene start
	(WorldFX "GreenBaby" Phase "Taken"), Pucci is untouchable while it
	plays, then Whitesnake becomes C-MOON (Act 37) until he goes down.
	A baby nobody takes vanishes when the next one turns up.
	Started by the Pucci pack (TuskActs/Pucci Init), so it only runs in
	games that have Pucci installed.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local GreenBabyService = {}
local cfg = TuskConfig.GreenBaby or {}
local S
local current -- { Model, Position, Spawned }
local rng = Random.new()
local WorldFX
local PUCCI, CMOON = 36, 37

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("GreenBaby", data)
end

function GreenBabyService.current()
	return current
end

---------------------------------------------------------------------------
-- The baby (blocky, matched to the art): green all over, a big domed
-- head with ridged plates and a leaf emblem on the brow, pointed ears,
-- red eyes with spiky black lashes, crawling on hands and knees.
---------------------------------------------------------------------------
local GREEN = Color3.fromRGB(130, 170, 100)
local GREEN_SHADE = Color3.fromRGB(96, 134, 74)
local GREEN_LINE = Color3.fromRGB(64, 92, 50)
local RED = Color3.fromRGB(240, 90, 60)
local LASH = Color3.fromRGB(20, 20, 24)

local function part(model, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

local function egg(model, name, size, cf, color)
	local p = part(model, name, size, cf, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- `at` is the ground point; the baby faces `yaw`.
local function buildBaby(at, yaw)
	local model = Instance.new("Model")
	model.Name = "GreenBaby"
	local base = CFrame.new(at) * CFrame.Angles(0, yaw or 0, 0)
	local function c(x, y, z)
		return base * CFrame.new(x, y, z)
	end
	-- Body on hands and knees, tilted forward.
	local body = egg(model, "Body", Vector3.new(1.1, 0.95, 1.5), c(0, 0.95, 0.2) * CFrame.Angles(-0.25, 0, 0), GREEN)
	model.PrimaryPart = body
	egg(model, "Belly", Vector3.new(0.9, 0.6, 1.1), c(0, 0.8, 0.15), GREEN_SHADE)
	egg(model, "Bottom", Vector3.new(1.0, 0.8, 0.8), c(0, 1.0, 0.85), GREEN)
	-- Arms down to the ground, legs folded under.
	for _, side in ipairs({ -1, 1 }) do
		part(model, "Arm", Vector3.new(0.3, 0.9, 0.3), c(side * 0.5, 0.5, -0.45) * CFrame.Angles(0.2, 0, side * 0.1), GREEN)
		egg(model, "Hand", Vector3.new(0.38, 0.16, 0.42), c(side * 0.55, 0.08, -0.6), GREEN_SHADE)
		part(model, "Thigh", Vector3.new(0.36, 0.36, 0.8), c(side * 0.42, 0.45, 0.7) * CFrame.Angles(0.5, 0, 0), GREEN)
		egg(model, "Foot", Vector3.new(0.34, 0.2, 0.5), c(side * 0.45, 0.12, 1.05), GREEN_SHADE)
	end
	-- The big domed head with ridged plates and a leaf emblem.
	local headCf = c(0, 1.55, -0.75)
	local head = egg(model, "Head", Vector3.new(1.35, 1.3, 1.35), headCf, GREEN)
	for k = -1, 1 do
		part(model, "Ridge", Vector3.new(0.05, 0.04, 1.0), headCf * CFrame.new(k * 0.3, 0.6 - math.abs(k) * 0.12, 0.05) * CFrame.Angles(0, 0, k * 0.4), GREEN_LINE)
	end
	part(model, "BrowPlate", Vector3.new(0.9, 0.2, 0.08), headCf * CFrame.new(0, 0.18, -0.64), GREEN_SHADE)
	part(model, "Leaf", Vector3.new(0.18, 0.28, 0.06), headCf * CFrame.new(0, 0.38, -0.64) * CFrame.Angles(0, 0, math.pi / 4), GREEN_LINE)
	part(model, "LeafStem", Vector3.new(0.04, 0.22, 0.06), headCf * CFrame.new(0, 0.18, -0.66), GREEN_LINE)
	for _, side in ipairs({ -1, 1 }) do
		-- Pointed ears.
		part(model, "Ear", Vector3.new(0.12, 0.25, 0.55), headCf * CFrame.new(side * 0.7, 0.1, 0.05) * CFrame.Angles(0.5, side * 0.6, side * -0.6), GREEN)
		-- Red eyes with spiky black lashes.
		local eyeCf = headCf * CFrame.new(side * 0.26, -0.02, -0.62)
		egg(model, "EyeRim", Vector3.new(0.34, 0.24, 0.08), eyeCf, LASH)
		part(model, "Eye", Vector3.new(0.26, 0.18, 0.1), eyeCf * CFrame.new(0, 0, -0.01), RED, Enum.Material.Neon, Enum.PartType.Ball).Size = Vector3.new(0.24, 0.24, 0.24)
		for k = -1, 1 do
			part(model, "Lash", Vector3.new(0.05, 0.16, 0.04), eyeCf * CFrame.new(side * 0.12 + k * 0.08, 0.16, -0.02) * CFrame.Angles(0, 0, side * (0.5 + k * 0.3)), LASH)
		end
	end
	part(model, "Mouth", Vector3.new(0.18, 0.05, 0.04), headCf * CFrame.new(0, -0.35, -0.62), Color3.fromRGB(60, 50, 50))
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p ~= body then
			local w = Instance.new("WeldConstraint")
			w.Part0 = body
			w.Part1 = p
			w.Parent = p
		end
	end
	-- Hold E: only Pucci's client shows it (CMoonVFX); the server checks too.
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TakeGreenBaby"
	prompt.ActionText = "Take in the green baby"
	prompt.ObjectText = "GREEN BABY"
	prompt.HoldDuration = cfg.TakeTime or 1.2
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = head
	CollectionService:AddTag(model, "GreenBaby")
	return model, prompt
end
GreenBabyService.buildBaby = buildBaby

---------------------------------------------------------------------------
-- Where: random open, low ground
---------------------------------------------------------------------------
local function findSpot()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local radius = cfg.Radius or 340
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ignore, m)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber(0.05, 1)) * radius
		local x, z = origin.X + math.cos(a) * r, origin.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Normal.Y > 0.85 and hit.Position.Y < origin.Y + (cfg.MaxHeight or 10) and hit.Material ~= Enum.Material.Water then
			return hit.Position
		end
	end
	return origin
end

---------------------------------------------------------------------------
-- Taking it (Pucci only)
---------------------------------------------------------------------------
local function take(player)
	if not current or not current.Model or not current.Model.Parent then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local state = S and S.States and S.States[player]
	if not state or state.Act ~= PUCCI then
		if S and S.tell then
			S.tell(player, "Denied", { Reason = state and state.Act == CMOON and "AlreadyCMoon" or "OnlyPucci" })
		end
		return
	end
	local at = current.Position
	current.Model:Destroy()
	current = nil
	-- Untouchable while the cutscene plays.
	local iframes = S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local time = cfg.CutsceneTime or 6.5
	local token = tostring({})
	character:SetAttribute("GreenBabyToken", token)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	if S.lock then
		S.lock(state, time)
	end
	fx({ Phase = "Taken", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Time = time })
	task.delay(time, function()
		if character.Parent and character:GetAttribute("GreenBabyToken") == token then
			character:SetAttribute("GreenBabyToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		if player.Character == character and humanoid.Health > 0 and S.select then
			local st = S.States[player]
			if st and st.Act == PUCCI then
				S.select(player, CMOON, true)
				fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
			end
		end
	end)
end
GreenBabyService.take = take

local function spawnBaby()
	if current and current.Model and current.Model.Parent then
		current.Model:Destroy()
		fx({ Phase = "Vanished" })
	end
	local at = findSpot()
	local model, prompt = buildBaby(at, rng:NextNumber(0, math.pi * 2))
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	current = { Model = model, Position = at, Spawned = now() }
	prompt.Triggered:Connect(take)
	fx({ Phase = "Spawned", Position = at })
	-- It crawls slowly round where it turned up.
	local me = current
	local yaw = rng:NextNumber(0, math.pi * 2)
	local pos = at
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	task.spawn(function()
		while current == me and model.Parent do
			task.wait(0.25)
			yaw = yaw + rng:NextNumber(-0.25, 0.35)
			local step = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * 0.35
			local want = pos + step
			if (want - at).Magnitude > 8 then
				yaw = math.atan2(-(at - pos).X, -(at - pos).Z)
				want = pos + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * 0.35
			end
			local hit = workspace:Raycast(want + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), params)
			if hit then
				pos = hit.Position
				model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0.95, 0.2) * CFrame.Angles(-0.25, 0, 0))
				if current == me then
					current.Position = pos
				end
			end
		end
	end)
end
GreenBabyService.spawnNow = spawnBaby

local started = false
function GreenBabyService.init(service)
	if started then
		return
	end
	started = true
	S = service
	if cfg.Enabled == false then
		return
	end
	task.spawn(function()
		local first = RunService:IsStudio() and (cfg.StudioFirstAfter or cfg.FirstAfter) or cfg.FirstAfter
		task.wait(first or 90)
		while true do
			pcall(spawnBaby)
			task.wait(cfg.Every or 420)
		end
	end)
end

return GreenBabyService
end

-- ======================================================================
-- MODULE: HeavenService
-- ======================================================================
__modules["HeavenService"] = function()
--[[
	HeavenService  (ServerScriptService.SpinServer.HeavenService)

	THE WAY TO HEAVEN: how Enrico Pucci's C-MOON becomes MADE IN HEAVEN.
	  1. While he's C-Moon (Act 37), a GRAVITY POINT is chosen for him:
	     the rocket pad at the LAUNCH SITE (Cape Canaveral) on the map, or
	     somewhere far out if the map has none. Only he sees
	     it: a green-white beam and a spiral (HeavenVFX via the character
	     attribute NewMoonPoint), and only he gets its "hold E" prompt.
	  2. At the point he says the FOURTEEN WORDS, one by one, standing still
	     (about 12 s). If he's hit, or steps off the point, or stops being
	     C-Moon, the words break: he has to start again after a moment.
	  3. With the fourteenth word: the cutscene (he can't be hurt while it
	     plays; WorldFX "Heaven" Phase "Ascend"), then C-Moon becomes MADE
	     IN HEAVEN (Act 38) until he goes down. Next time he's C-Moon he
	     gets a new point.
	Started by the Pucci pack (TuskActs/Pucci Init). Numbers:
	TuskConfig.Heaven.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")

local HeavenService = {}
local cfg = TuskConfig.Heaven or {}
local S
local CMOON, HEAVEN = 37, 38
local rng = Random.new()
local WorldFX
local points = {} -- [player] = { Part, Position, Channel = token?, RetryAt }

HeavenService.WORDS = {
	"SPIRAL STAIRCASE", "RHINOCEROS BEETLE", "DESOLATION ROW", "FIG TART",
	"RHINOCEROS BEETLE", "VIA DOLOROSA", "RHINOCEROS BEETLE", "SINGULARITY POINT",
	"GIOTTO", "ANGEL", "HYDRANGEA", "RHINOCEROS BEETLE", "SINGULARITY POINT",
	"SECRET EMPEROR",
}

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("Heaven", data)
end

-- On the launch site's pad (Cape Canaveral, from SBRMapBuilder), if the
-- map has one; otherwise far out on open, low ground.
local function launchPad()
	if cfg.UseLaunchSite == false then
		return nil
	end
	local map = workspace:FindFirstChild("SBRMap")
	local site = (map and map:FindFirstChild("LaunchSite")) or workspace:FindFirstChild("LaunchSite")
	local pad = site and site:FindFirstChild("NewMoonPad")
	if pad and pad:IsA("BasePart") then
		return pad.Position + Vector3.new(0, 0.1, 0)
	end
	return nil
end

local function findSpot()
	local pad = launchPad()
	if pad then
		return pad
	end
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ignore, m)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local lo, hi = cfg.MinRadius or 180, cfg.MaxRadius or 340
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(lo, hi)
		local x, z = origin.X + math.cos(a) * r, origin.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Normal.Y > 0.85 and hit.Position.Y < origin.Y + (cfg.MaxHeight or 12) and hit.Material ~= Enum.Material.Water then
			return hit.Position
		end
	end
	return origin + Vector3.new(lo, 0, 0)
end

local function clearPoint(player)
	local pt = points[player]
	if not pt then
		return
	end
	points[player] = nil
	if pt.Part and pt.Part.Parent then
		pt.Part:Destroy()
	end
	local character = player.Character
	if character then
		character:SetAttribute("NewMoonPoint", nil)
		character:SetAttribute("HeavenChannel", nil)
	end
end

local function breakWords(player, reason)
	local pt = points[player]
	if not pt or not pt.Channel then
		return
	end
	pt.Channel = nil
	pt.RetryAt = now() + (cfg.RetryDelay or 4)
	local character = player.Character
	if character then
		character:SetAttribute("HeavenChannel", nil)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum and S and S.Adapter then
			S.Adapter.setMoveModifier(hum, "HeavenWords", nil)
		end
	end
	fx({ Phase = "Broken", Player = player.UserId, Character = character, Reason = reason })
end
HeavenService.breakWords = breakWords

local function ascend(player, character, pt)
	local time = cfg.CutsceneTime or 7.5
	clearPoint(player)
	local iframes = S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local token = tostring({})
	character:SetAttribute("HeavenToken", token)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	local state = S.States[player]
	if state and S.lock then
		S.lock(state, time)
	end
	fx({ Phase = "Ascend", Player = player.UserId, Name = player.DisplayName, Character = character, Position = pt.Position, Time = time })
	task.delay(time, function()
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "HeavenWords", nil)
		end
		if character.Parent and character:GetAttribute("HeavenToken") == token then
			character:SetAttribute("HeavenToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		local st = S.States[player]
		if player.Character == character and hum and hum.Health > 0 and st and st.Act == CMOON then
			S.select(player, HEAVEN, true)
			fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
		end
	end)
end

-- He holds E at his point: the fourteen words begin.
local function begin(player)
	local pt = points[player]
	local character = player.Character
	local state = S and S.States and S.States[player]
	if not pt or not character or not state or state.Act ~= CMOON or pt.Channel then
		return
	end
	if now() < (pt.RetryAt or 0) then
		S.tell(player, "Denied", { Reason = "HeavenRetry" })
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - pt.Position).Magnitude > (cfg.PointRadius or 9) + 3 then
		return
	end
	local token = tostring({})
	pt.Channel = token
	character:SetAttribute("HeavenChannel", token)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HeavenWords", 0)
	end
	fx({ Phase = "Begin", Player = player.UserId, Character = character, Position = pt.Position, Count = #HeavenService.WORDS, Every = cfg.WordEvery or 0.85 })
	for k, word in ipairs(HeavenService.WORDS) do
		task.delay(k * (cfg.WordEvery or 0.85), function()
			if points[player] ~= pt or pt.Channel ~= token then
				return
			end
			local st = S.States[player]
			local r = character.Parent and character:FindFirstChild("HumanoidRootPart")
			local h = character:FindFirstChildOfClass("Humanoid")
			if not st or st.Act ~= CMOON or not r or not h or h.Health <= 0 then
				breakWords(player, "Gone")
				return
			end
			if (r.Position - pt.Position).Magnitude > (cfg.PointRadius or 9) + 3 then
				breakWords(player, "Moved")
				return
			end
			fx({ Phase = "Word", Player = player.UserId, Character = character, Index = k, Word = word, Count = #HeavenService.WORDS })
			if k == #HeavenService.WORDS then
				pt.Channel = nil
				character:SetAttribute("HeavenChannel", nil)
				ascend(player, character, pt)
			end
		end)
	end
end
HeavenService.begin = begin

local function givePoint(player, character)
	local at = findSpot()
	local part = Instance.new("Part")
	part.Name = "NewMoonPoint"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(2, 2, 2)
	part.CFrame = CFrame.new(at + Vector3.new(0, 2.5, 0))
	part:SetAttribute("OwnerId", player.UserId)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SayTheWords"
	prompt.ActionText = "Say the fourteen words"
	prompt.ObjectText = "THE NEW MOON"
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = (cfg.PointRadius or 9) + 3
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false -- (the owner's client turns it on)
	prompt.Parent = part
	CollectionService:AddTag(part, "NewMoonPoint")
	part.Parent = workspace:FindFirstChild("SBRMap") or workspace
	prompt.Triggered:Connect(function(who)
		if who == player then
			begin(player)
		end
	end)
	points[player] = { Part = part, Position = at }
	character:SetAttribute("NewMoonPoint", at)
	fx({ Phase = "Point", Player = player.UserId, Character = character, Position = at })
end
HeavenService.givePoint = givePoint

-- Every second: C-Moons get a point; anyone who isn't loses theirs.
local function tick()
	for player, state in pairs(S.States) do
		if typeof(player) == "Instance" and player:IsA("Player") then
			local character = player.Character
			if state.Act == CMOON and character and not points[player] and not character:GetAttribute("HeavenToken") then
				givePoint(player, character)
			elseif points[player] and (state.Act ~= CMOON or not character) then
				breakWords(player, "Gone")
				clearPoint(player)
			end
		end
	end
	for player in pairs(points) do
		if not player.Parent then
			clearPoint(player)
		end
	end
end
HeavenService.tick = tick

local started = false
function HeavenService.init(service)
	if started then
		return
	end
	started = true
	S = service
	if cfg.Enabled == false then
		return
	end
	-- A hit breaks the words.
	if S.Adapter and S.Adapter.on then
		S.Adapter.on("Hit", function(_, target)
			if not target or not target:GetAttribute("HeavenChannel") then
				return
			end
			for player in pairs(points) do
				if player.Character == target then
					breakWords(player, "Hit")
				end
			end
		end)
	end
	task.spawn(function()
		while true do
			pcall(tick)
			task.wait(1)
		end
	end)
end

return HeavenService
end

-- ======================================================================
-- MODULE: MadeInHeaven
-- ======================================================================
__modules["MadeInHeaven"] = function()
--[[
	MadeInHeaven  (ServerScriptService.SpinServer.TuskActs.MadeInHeaven)

	MADE IN HEAVEN: what C-Moon becomes when Enrico Pucci says the fourteen
	words at his gravity point (HeavenService). Registered as "Act" 38; back
	to Whitesnake (Act 36) when he goes down. It ACCELERATES TIME: for him
	everything happens faster and faster.
	  Passive   ACCELERATED TIME: he's always faster than everyone
	  M1        MADE IN HEAVEN COMBO: a blur of quick strikes
	  Ability 1 SPEED BLITZ: he streaks far ahead in an instant; everyone
	            on the line is hit
	  Ability 2 ACCELERATED KNIVES: a fan of knives that speed up as they
	            fly, all into the nearest enemy in front
	  Ability 3 TIME ACCELERATION: for a few seconds time runs even faster
	            for him: much faster, and his combo comes twice as quick
	  Ultimate  UNIVERSE RESET: time races to the end of the universe (a
	            cutscene for him; the sun streaks across the sky for
	            everyone near) and everyone near is struck at the reset
	Numbers: TuskConfig.MadeInHeaven. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local MadeInHeaven = {}
local cfg = TuskConfig.MadeInHeaven
local ACT = 38

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function accelerated(character)
	return character and (character:GetAttribute("MIHAccelUntil") or 0) > now()
end

-- The passive: always faster (re-applied when he switches in or respawns).
local function applyPassive(S, character)
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "MIHPassive", cfg.Passive.Speed)
	end
end

---------------------------------------------------------------------------
-- M1: a blur of strikes (twice as quick while time accelerates)
---------------------------------------------------------------------------
function MadeInHeaven.M1(S, player, state, aim)
	local character = alive(S, player)
	if character and character:GetAttribute("TuskAct") == ACT and not state.MIHPassive then
		state.MIHPassive = true
		applyPassive(S, character)
	end
	local m1 = cfg.M1
	if accelerated(character) then
		-- (a copy with the interval halved)
		local fast = {}
		for k, v in pairs(m1) do
			fast[k] = v
		end
		fast.Interval = m1.Interval * cfg.Accel.ComboSpeed
		fast.EndLag = m1.EndLag * cfg.Accel.ComboSpeed
		m1 = fast
	end
	Moves.m1(S, player, state, aim, m1, ACT)
end

---------------------------------------------------------------------------
-- 1: SPEED BLITZ (streak ahead; everyone on the line is hit)
---------------------------------------------------------------------------
local function blitz(S, player, state, aim)
	local c = cfg.Blitz
	if not ready(S, player, state, "Blitz", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position
	local to = Moves.safeStep(character, root, dir, c.Distance)
	if not to then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "Blitz", c.Cooldown, 1)
	S.lock(state, 0.2)
	character:PivotTo(CFrame.lookAt(to, to + dir))
	root.AssemblyLinearVelocity = Vector3.new()
	local len = (to - from).Magnitude
	local hit = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, (from + to) / 2, len / 2 + c.Width, 10)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local along = math.clamp((tr.Position - from):Dot(dir), 0, len)
			if (tr.Position - (from + dir * along)).Magnitude <= c.Width and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = "MIHBlitz" }) then
				table.insert(hit, target)
			end
		end
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "Blitz", Phase = "Streak", From = from, To = to, Targets = hit })
end

---------------------------------------------------------------------------
-- 2: ACCELERATED KNIVES
---------------------------------------------------------------------------
local function knives(S, player, state, aim)
	local c = cfg.Knives
	if not ready(S, player, state, "Knives", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	S.startCooldown(player, state, "Knives", target and c.Cooldown or c.MissCooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Knives", Phase = "Throw", Target = target, Count = c.Count, Windup = c.Windup, Direction = Moves.flat(S.aim(aim, root)) })
	if not target then
		return
	end
	for k = 1, c.Count do
		task.delay(c.Windup + k * c.Every, function()
			if state.Life ~= life or not aliveModel(target) then
				return
			end
			local tr = target:FindFirstChild("HumanoidRootPart")
			local _, _, r = alive(S, player)
			if tr and r and (tr.Position - r.Position).Magnitude <= c.Range + 10 then
				S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = k == c.Count and c.FinalKnockback or 0, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = "MIHKnife" })
			end
		end)
	end
end

---------------------------------------------------------------------------
-- 3: TIME ACCELERATION (much faster; combo twice as quick)
---------------------------------------------------------------------------
local function accel(S, player, state)
	local c = cfg.Accel
	if not ready(S, player, state, "Accel", 3) then
		return
	end
	S.startCooldown(player, state, "Accel", c.Cooldown, 3)
	local character, humanoid = alive(S, player)
	local untilT = now() + c.Time
	character:SetAttribute("MIHAccelUntil", untilT)
	S.Adapter.setMoveModifier(humanoid, "MIHAccel", c.Speed)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Accel", Phase = "On", Time = c.Time })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("MIHAccelUntil") == untilT then
			character:SetAttribute("MIHAccelUntil", nil)
			if humanoid.Parent then
				S.Adapter.setMoveModifier(humanoid, "MIHAccel", nil)
			end
		end
	end)
end

function MadeInHeaven.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	local character = alive(S, player)
	if character and not state.MIHPassive then
		state.MIHPassive = true
		applyPassive(S, character)
	end
	if slot == 1 then
		blitz(S, player, state, aim)
	elseif slot == 2 then
		knives(S, player, state, aim)
	elseif slot == 3 then
		accel(S, player, state)
	end
end

---------------------------------------------------------------------------
-- UNIVERSE RESET (ultimate, with a cutscene)
---------------------------------------------------------------------------
function MadeInHeaven.Ultimate(S, player, state)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local targets = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, u.Radius, 20)) do
		if aliveModel(target) then
			table.insert(targets, target)
		end
	end
	if #targets == 0 then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	local iframes = S.Adapter.Settings.IFrameAttribute
	S.lock(state, u.Windup + 0.4)
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true)
	-- Everyone caught is held while time races (they can't act through it).
	for _, target in ipairs(targets) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		S.hit(player, target, { Damage = 0.1, Stun = u.Windup + 0.3, Knockback = 0, Position = tr and tr.Position or root.Position, Source = "MIHHold", Unblockable = true })
	end
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Accelerate", Windup = u.Windup, Position = root.Position, Radius = u.Radius, Targets = targets })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
			character:SetAttribute(iframes, nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		local _, _, r = alive(S, player)
		local hits = {}
		for _, target in ipairs(targets) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and r and aliveModel(target) then
				local dir = Moves.flat(tr.Position - r.Position)
				if S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr.Position, Source = "MIHReset", Unblockable = true }) then
					table.insert(hits, target)
				end
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Reset", Targets = hits, Position = r and r.Position })
	end)
end

function MadeInHeaven.Cleanup(S, player, state)
	state.MIHPassive = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("MIHAccelUntil", nil)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "MIHPassive", nil)
			S.Adapter.setMoveModifier(hum, "MIHAccel", nil)
		end
	end
end

-- The passive goes on as soon as he's Made in Heaven (switching in, or a
-- respawn while still on Act 38), not only on his first move.
local started = false
function MadeInHeaven.Init(S)
	if started then
		return
	end
	started = true
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, state in pairs(S.States) do
				local character = state.Character
				if state.Act == ACT and character and character.Parent and not state.MIHPassive then
					state.MIHPassive = true
					applyPassive(S, character)
				elseif state.Act ~= ACT and state.MIHPassive then
					state.MIHPassive = nil
				end
			end
		end
	end)
end

return MadeInHeaven
end

-- ======================================================================
-- MODULE: Pucci
-- ======================================================================
__modules["Pucci"] = function()
--[[
	Pucci  (ServerScriptService.SpinServer.TuskActs.Pucci)

	Enrico Pucci (Part 6, Stone Ocean): WHITESNAKE. Registered as "Act" 36.
	Whitesnake pulls DISCS out of people: their Stand, their memories,
	and pushes in discs of commands.
	  M1        WHITESNAKE COMBO: chops and punches; the 4th is a heavy
	            blow that launches
	  Ability 1 STAND DISC: Whitesnake's hand reaches into the nearest
	            enemy in front and pulls out their Stand disc. They're hit
	            and can't use abilities or their ultimate for a while
	  Ability 2 MELTING FOG: a hallucination of fog spreads round him; for
	            a few seconds everyone in it "melts": slowed and hurting,
	            their view clouded
	  Ability 3 COMMAND DISC: a disc with an order on it is pushed into the
	            nearest enemy in front: "STOP." They stand frozen
	  Ultimate  DISC EXTRACTION: Whitesnake seizes the nearest enemy and
	            takes BOTH discs, Stand and memory: a huge hit, no abilities
	            for a long time, and they stagger, slowed
	Numbers: TuskConfig.Pucci. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Pucci = {}
local cfg = TuskConfig.Pucci
local ACT = 36

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function slow(S, target, key, multiplier, seconds)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	S.Adapter.setMoveModifier(humanoid, key, multiplier)
	local token = tostring({})
	target:SetAttribute(key .. "Token", token)
	task.delay(seconds, function()
		if humanoid.Parent and target:GetAttribute(key .. "Token") == token then
			S.Adapter.setMoveModifier(humanoid, key, nil)
			target:SetAttribute(key .. "Token", nil)
		end
	end)
end

-- No abilities or ultimate until then (never shortens a longer silence).
local function silence(target, seconds)
	local untilT = now() + seconds
	if (target:GetAttribute("SilencedUntil") or 0) < untilT then
		target:SetAttribute("SilencedUntil", untilT)
	end
end

function Pucci.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

-- A reach at the nearest enemy in front: windup, then `onHit(target, dir)`
-- if they're still there; misses cost `missCooldown`.
local function reach(S, player, state, aim, c, name, slot, move, onHit)
	if not ready(S, player, state, name, slot) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	S.startCooldown(player, state, name, target and c.Cooldown or c.MissCooldown, slot)
	S.lock(state, c.Windup + 0.3)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = move, Phase = "Wind", Windup = c.Windup, Target = target })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local tr = target and aliveModel(target) and target:FindFirstChild("HumanoidRootPart")
		if not tr or (tr.Position - r.Position).Magnitude > c.Range + 3 then
			S.fx("Ability", { Character = char, Act = ACT, Move = move, Phase = "Miss", Position = (r.CFrame * CFrame.new(0, 0, -4)).Position })
			return
		end
		onHit(char, target, tr, Moves.flat(tr.Position - r.Position))
	end)
end

---------------------------------------------------------------------------
-- 1: STAND DISC (they can't use abilities for a while)
---------------------------------------------------------------------------
local function standDisc(S, player, state, aim)
	local c = cfg.StandDisc
	reach(S, player, state, aim, c, "StandDisc", 1, "StandDisc", function(char, target, tr, dir)
		if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = "PucciDisc" }) then
			silence(target, c.Silence)
			S.fx("Ability", { Character = char, Act = ACT, Move = "StandDisc", Phase = "Pull", Target = target, Time = c.Silence })
		end
	end)
end

---------------------------------------------------------------------------
-- 2: MELTING FOG (a hallucination round him)
---------------------------------------------------------------------------
local fogs = {}

local function meltingFog(S, player, state)
	local c = cfg.Fog
	if not ready(S, player, state, "Fog", 2) then
		return
	end
	S.startCooldown(player, state, "Fog", c.Cooldown, 2)
	S.lock(state, 0.3)
	local character, _, root = alive(S, player)
	local center = root.Position
	local token = {}
	fogs[player] = token
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Fog", Phase = "Spread", Position = center, Radius = c.Radius, Time = c.Time })
	local ticks = math.floor(c.Time / c.TickEvery)
	for k = 1, ticks do
		task.delay(k * c.TickEvery, function()
			if fogs[player] ~= token or state.Life ~= life then
				return
			end
			local char = alive(S, player)
			if not char then
				return
			end
			local melting = {}
			for _, target in ipairs(S.Hitbox.inRadius(char, center, c.Radius, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and aliveModel(target) and S.hit(player, target, { Damage = c.TickDamage, Stun = 0.05, Knockback = 0, Position = tr.Position, Source = "PucciFog" }) then
					slow(S, target, "MeltingFog", c.Slow, c.TickEvery + 0.3)
					table.insert(melting, target)
				end
			end
			if #melting > 0 then
				S.fx("Ability", { Character = char, Act = ACT, Move = "Fog", Phase = "Melt", Targets = melting, Time = c.TickEvery + 0.1 })
			end
			if k == ticks then
				fogs[player] = nil
			end
		end)
	end
end

---------------------------------------------------------------------------
-- 3: COMMAND DISC ("STOP.")
---------------------------------------------------------------------------
local function commandDisc(S, player, state, aim)
	local c = cfg.Command
	reach(S, player, state, aim, c, "Command", 3, "Command", function(char, target, tr, dir)
		if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = tr.Position, Source = "PucciCommand" }) then
			S.fx("Ability", { Character = char, Act = ACT, Move = "Command", Phase = "Insert", Target = target, Time = c.Stun })
		end
	end)
end

function Pucci.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		standDisc(S, player, state, aim)
	elseif slot == 2 then
		meltingFog(S, player, state)
	elseif slot == 3 then
		commandDisc(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- DISC EXTRACTION (ultimate)
---------------------------------------------------------------------------
function Pucci.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, u.Range, u.Cone, Moves.flat(S.aim(aim, root)))
	if not target then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	S.lock(state, u.Windup + 0.5)
	character:SetAttribute("Armored", true)
	-- They're held still while Whitesnake reaches them.
	local tr0 = target:FindFirstChild("HumanoidRootPart")
	S.hit(player, target, { Damage = 0.1, Stun = u.Windup + 0.3, Knockback = 0, Position = tr0 and tr0.Position or root.Position, Source = "PucciGrab", Unblockable = true })
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Seize", Target = target, Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) or not aliveModel(target) then
			return
		end
		S.finishUltimate(player, state)
		local tr = target:FindFirstChild("HumanoidRootPart")
		local _, _, r = alive(S, player)
		if not tr or not r then
			return
		end
		local dir = Moves.flat(tr.Position - r.Position)
		if S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr.Position, Source = "PucciExtract", Unblockable = true }) then
			silence(target, u.Silence)
			slow(S, target, "MemoryStolen", u.Slow, u.Silence)
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Extract", Target = target, Direction = dir, Time = u.Silence })
		end
	end)
end

function Pucci.Cleanup(S, player, state)
	fogs[player] = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

-- The Green Baby (which turns Whitesnake into C-Moon) only exists in games
-- with Pucci installed, so his pack starts it.
function Pucci.Init(S)
	local ok, GreenBaby = pcall(function()
		return __require("GreenBabyService")
	end)
	if ok and GreenBaby then
		GreenBaby.init(S)
	end
	-- (and the way from C-Moon to Made in Heaven)
	local ok2, Heaven = pcall(function()
		return __require("HeavenService")
	end)
	if ok2 and Heaven then
		Heaven.init(S)
	end
end

return Pucci
end

-- ======================================================================
-- MODULE: PucciOutfit
-- ======================================================================
__modules["PucciOutfit"] = function()
--[[
	PucciOutfit  (ServerScriptService.SpinServer.PucciOutfit)

	Gives a character the look of Enrico Pucci (Part 6) while they play him
	(TuskAct 36), built from blocky parts (no catalog asset ids), matched to
	his art:
	  * short WHITE hair, cropped close with dark lines shaved into it
	  * brown skin, a scar line down the middle of his forehead, sharp brows
	  * a long charcoal-black PRIEST'S ROBE to his ankles, with a silver
	    clerical COLLAR, an ornate GOLD CROSS across his chest, two gold
	    stripes running down the front to the hem, and a gold cuff band
	    on one wrist
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local PucciOutfit = {}
PucciOutfit.Act = 36
-- He keeps the robe as C-Moon (37) and Made in Heaven (38) too.
PucciOutfit.Acts = { [36] = true, [37] = true, [38] = true }

local OutfitVariants = __require("OutfitVariants")
local WHO = "Pucci" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(232, 230, 244),
	HairLine = Color3.fromRGB(150, 148, 168),
	Skin = Color3.fromRGB(150, 98, 72),
	Scar = Color3.fromRGB(96, 56, 40),
	Brow = Color3.fromRGB(60, 50, 50),
	Robe = Color3.fromRGB(34, 34, 38),
	RobeShade = Color3.fromRGB(22, 22, 26),
	Gold = Color3.fromRGB(226, 164, 78),
	GoldLight = Color3.fromRGB(244, 214, 140),
	Collar = Color3.fromRGB(196, 200, 206),
	Eye = Color3.fromRGB(70, 60, 60),
	Lips = Color3.fromRGB(110, 66, 56),
	Shoe = Color3.fromRGB(26, 26, 30),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = material or Enum.Material.SmoothPlastic
	p.Size = size
	p.Color = color
	p.CFrame = parent.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = p
	weld.Parent = p
	p.Parent = outfit
	return p
end

local function ball(parent, outfit, name, d, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(d, d, d), color, offset)
	p.Shape = Enum.PartType.Ball
	return p
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- His brown skin over the head (the face is drawn on top of it).
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	-- Short white hair cropped close, a flat top with lines shaved in.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.06 * s, 0.32 * s, head.Size.Z + 0.08 * s), C.Hair, CFrame.new(0, h + 0.06 * s, 0.03 * s))
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.06 * s, head.Size.Y * 0.55, 0.08 * s), C.Hair, CFrame.new(0, h * 0.35, d + 0.03 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.06 * s, head.Size.Y * 0.45, head.Size.Z * 0.8), C.Hair, CFrame.new(side * (w + 0.02 * s), h * 0.45, 0.06 * s))
		-- The shaved lines: curving back from his temples.
		for k = 0, 1 do
			piece(head, outfit, "HairLine", Vector3.new(0.08 * s, 0.03 * s, head.Size.Z * 0.6), C.HairLine, CFrame.new(side * (w + 0.05 * s), h * 0.6 - k * 0.12 * s, 0.1 * s) * CFrame.Angles(side * 0.25, 0, 0))
		end
		piece(head, outfit, "TopLine", Vector3.new(0.03 * s, 0.03 * s, head.Size.Z * 0.7), C.HairLine, CFrame.new(side * 0.2 * s, h + 0.23 * s, 0.05 * s))
		-- Sharp brows, hooded eyes.
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.18 * s, -d - 0.01 * s) * CFrame.Angles(0, 0, side * -0.25))
		piece(head, outfit, "EyeWhite", Vector3.new(0.18 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(240, 236, 230), CFrame.new(side * 0.2 * s, 0.06 * s, -d - 0.008 * s))
		piece(head, outfit, "Eye", Vector3.new(0.07 * s, 0.065 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.055 * s, -d - 0.012 * s))
	end
	-- The scar down the middle of his forehead.
	piece(head, outfit, "Scar", Vector3.new(0.035 * s, 0.32 * s, 0.03 * s), C.Scar, CFrame.new(0, 0.32 * s, -d - 0.01 * s))
	piece(head, outfit, "ScarFork", Vector3.new(0.03 * s, 0.14 * s, 0.03 * s), C.Scar, CFrame.new(0.05 * s, 0.42 * s, -d - 0.01 * s) * CFrame.Angles(0, 0, -0.6))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.06 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.26 * s, -d - 0.01 * s))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		local tsize = s + Vector3.new(0.08, 0.02, 0.08)
		piece(upper, outfit, "Robe", tsize, C.Robe, CFrame.new())
		local zf = -tsize.Z / 2 - 0.012
		-- The silver clerical collar, standing up round his neck.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.45, 0.3, s.Z * 0.75), C.Robe, CFrame.new(0, hy + 0.12, 0))
		piece(upper, outfit, "CollarBand", Vector3.new(0.3, 0.2, 0.04), C.Collar, CFrame.new(0, hy + 0.12, -s.Z * 0.375 - 0.02), Enum.Material.Metal)
		-- Two gold stripes down the front.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Stripe", Vector3.new(0.08, s.Y + 0.02, 0.02), C.Gold, CFrame.new(side * 0.08, 0, zf))
		end
		-- The ornate gold cross across his chest: a bar with curled, forked
		-- ends, and a short upright.
		local cy = hy * 0.35
		piece(upper, outfit, "CrossBar", Vector3.new(s.X * 0.75, 0.12, 0.025), C.Gold, CFrame.new(0, cy, zf - 0.004))
		piece(upper, outfit, "CrossUp", Vector3.new(0.12, 0.42, 0.025), C.Gold, CFrame.new(0, cy + 0.12, zf - 0.004))
		for _, side in ipairs({ -1, 1 }) do
			local ex = side * s.X * 0.375
			piece(upper, outfit, "CrossEnd", Vector3.new(0.12, 0.3, 0.025), C.Gold, CFrame.new(ex, cy, zf - 0.004))
			piece(upper, outfit, "CrossCurlUp", Vector3.new(0.18, 0.08, 0.025), C.Gold, CFrame.new(ex - side * 0.06, cy + 0.17, zf - 0.004) * CFrame.Angles(0, 0, side * 0.6))
			piece(upper, outfit, "CrossCurlDown", Vector3.new(0.18, 0.08, 0.025), C.Gold, CFrame.new(ex - side * 0.06, cy - 0.17, zf - 0.004) * CFrame.Angles(0, 0, side * -0.6))
			piece(upper, outfit, "CrossBead", Vector3.new(0.08, 0.08, 0.03), C.GoldLight, CFrame.new(side * 0.2, cy, zf - 0.008) * CFrame.Angles(0, 0, math.pi / 4))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Robe", ls + Vector3.new(0.08, 0.02, 0.08), C.Robe, CFrame.new())
		-- The long skirt of the robe, flaring a little to his ankles, with the
		-- gold stripes running on down it and a slit at the front.
		local skirtH = 2.0
		local skirt = piece(lower, outfit, "RobeSkirt", Vector3.new(ls.X + 0.25, skirtH, ls.Z + 0.3), C.Robe, CFrame.new(0, -skirtH / 2 + ls.Y / 2 - 0.1, 0.02))
		piece(lower, outfit, "RobeHem", Vector3.new(ls.X + 0.35, 0.15, ls.Z + 0.4), C.RobeShade, CFrame.new(0, -skirtH + ls.Y / 2 - 0.05, 0.02))
		local zf = -(ls.Z + 0.3) / 2 - 0.01 + 0.02
		for _, side in ipairs({ -1, 1 }) do
			piece(lower, outfit, "Stripe", Vector3.new(0.08, skirtH + ls.Y, 0.02), C.Gold, CFrame.new(side * 0.08, -skirtH / 2 + 0.1, zf))
		end
		piece(lower, outfit, "Slit", Vector3.new(0.06, skirtH * 0.35, 0.02), C.RobeShade, CFrame.new(0.32, -skirtH + ls.Y / 2 + skirtH * 0.17, zf))
		piece(lower, outfit, "SlitGold", Vector3.new(0.04, skirtH * 0.35, 0.025), C.Gold, CFrame.new(0.36, -skirtH + ls.Y / 2 + skirtH * 0.17, zf - 0.003))
		skirt.Name = "RobeSkirt"
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "Sleeve", as + Vector3.new(0.08, 0.01, 0.08), C.Robe, CFrame.new())
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				-- A wide cuff; a gold band on his right wrist.
				piece(arm, outfit, "Cuff", Vector3.new(as.X + 0.16, 0.26, as.Z + 0.16), C.Robe, CFrame.new(0, -as.Y / 2 + 0.18, 0))
				if name:find("Right") then
					piece(arm, outfit, "GoldCuff", Vector3.new(as.X + 0.18, 0.14, as.Z + 0.18), C.Gold, CFrame.new(0, -as.Y / 2 + 0.38, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftHand", "RightHand" }) do
		local hand = character:FindFirstChild(name)
		if hand then
			piece(hand, outfit, "Skin", hand.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Robe", leg.Size + Vector3.new(0.1, 0.02, 0.1), C.Robe, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.06, 0.06, 0.14), C.Shoe, CFrame.new(0, 0, -0.04))
		end
	end
end

function PucciOutfit.applyLook(character)
	if character:FindFirstChild("PucciOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local store = { Hidden = {} }
	saved[character] = store
	for _, d in ipairs(character:GetChildren()) do
		if d:IsA("Accessory") then
			local handle = d:FindFirstChild("Handle")
			local kind = d.AccessoryType
			if handle and (kind == Enum.AccessoryType.Hat or kind == Enum.AccessoryType.Hair or kind == Enum.AccessoryType.Unknown) then
				store.Hidden[handle] = handle.Transparency
				handle.Transparency = 1
			end
		end
	end
	local outfit = Instance.new("Model")
	outfit.Name = "PucciOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function PucciOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(PucciOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[PucciOutfit] " .. tostring(err))
	end
end

function PucciOutfit.remove(character)
	local outfit = character:FindFirstChild("PucciOutfit")
	if outfit then
		outfit:Destroy()
	end
	local store = saved[character]
	if not store then
		return
	end
	saved[character] = nil
	for thing, transparency in pairs(store.Hidden) do
		if thing.Parent then
			thing.Transparency = transparency
		end
	end
end

local function watch(character)
	local function update()
		if PucciOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
			task.delay(0.3, function()
				if character.Parent and PucciOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
					PucciOutfit.apply(character)
				end
			end)
		else
			PucciOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		PucciOutfit.remove(character)
		update()
	end)
	update()
end

function PucciOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Stand-user NPCs (StandBots) wear the outfit too.
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return PucciOutfit
end
end
