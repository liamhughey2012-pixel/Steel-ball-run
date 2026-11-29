---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# CMoon

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `CMoon` (capitals matter) |

**What it does:** C-MOON: what Whitesnake becomes when Enrico Pucci takes in the GREEN BABY (GreenBabyService). Registered as "Act" 37; back to Whitesnake (Act 36) when he goes down. C-Moon makes HIM the centre of gravity. M1        C-MOON COMBO: strikes from wherever C-Moon is Ability 1 GRAVITY FLIP: a zone where gravity points the way YOU aim: aim at the sky and everyone in it falls upward; aim at the ground and they're pinned flat; aim sideways and they fall sideways. When it ends gravity snaps back and they crash Ability 2 SURFACE INVERSION: C-Moon's touch turns the nearest enemy inside out: a big hit, then they bleed and stagger Ability 3 CENTER OF GRAVITY: everything near C-Moon is flung away R         REMOTE CONTROL: send C-Moon off and steer it at ANY distance while you stand still; your camera follows it. Its moves come from where it is. R again brings it back. If YOU are hit while steering, it snaps back Ultimate  NEW MOON: gravity turns upside down round C-Moon: everyone near falls into the sky, then it slams back the right way up The server owns C-Moon's position while it's steered (the client only sends movement input, "Steer") and publishes it as StandRemotePos / StandRemoteYaw, which TuskStand draws everywhere (as for John Rod). Numbers: TuskConfig.CMoon. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CMoon**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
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

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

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
```
