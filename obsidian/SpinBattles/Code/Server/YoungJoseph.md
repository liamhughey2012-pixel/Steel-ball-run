---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# YoungJoseph

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `YoungJoseph` (capitals matter) |

**What it does:** JOSEPH JOESTAR (Part 2: Battle Tendency): young, cocky, no Stand, all HAMON and tricks. Registered as 43 (old Joseph, Part 3, is 22). M1        HAMON COMBO: Hamon punches; the 4th is a SUNLIGHT YELLOW OVERDRIVE that launches Ability 1 CLACKER VOLLEY: Hamon clacker balls fly out in a line and swing back to him, hitting everyone on the way out AND back Ability 2 "YOUR NEXT LINE IS...!": he calls it. For a moment, the next attack on him misses and he answers with a Hamon counter that stuns them ("...!? HOW DID YOU KNOW?!") Ability 3 NIGERUNDAYO!: the Joestar family's secret technique: run. Faster for a few seconds, can't be hit for half a second Ultimate  I'M CRASHING THIS PLANE!: a plane drops in and he jumps in. YOU FLY IT: it goes where your camera looks (mouse / drag / stick). Fly it into someone (or anything) and it crashes in a huge explosion; he's thrown clear. Press R (or the ultimate again) to dive straight down. When the fuel runs out it dives on its own. Numbers: TuskConfig.YoungJoseph. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **YoungJoseph**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	YoungJoseph  (ServerScriptService.SpinServer.TuskActs.YoungJoseph)

	JOSEPH JOESTAR (Part 2: Battle Tendency): young, cocky, no Stand, all
	HAMON and tricks. Registered as 43 (old Joseph, Part 3, is 22).
	  M1        HAMON COMBO: Hamon punches; the 4th is a SUNLIGHT YELLOW
	            OVERDRIVE that launches
	  Ability 1 CLACKER VOLLEY: Hamon clacker balls fly out in a line and
	            swing back to him, hitting everyone on the way out AND back
	  Ability 2 "YOUR NEXT LINE IS...!": he calls it. For a moment, the
	            next attack on him misses and he answers with a Hamon
	            counter that stuns them ("...!? HOW DID YOU KNOW?!")
	  Ability 3 NIGERUNDAYO!: the Joestar family's secret technique: run.
	            Faster for a few seconds, can't be hit for half a second
	  Ultimate  I'M CRASHING THIS PLANE!: a plane drops in and he jumps in.
	            YOU FLY IT: it goes where your camera looks (mouse / drag /
	            stick). Fly it into someone (or anything) and it crashes in a
	            huge explosion; he's thrown clear. Press R (or the ultimate
	            again) to dive straight down. When the fuel runs out it
	            dives on its own.
	Numbers: TuskConfig.YoungJoseph. All damage goes through S.hit.
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local YoungJoseph = {}
local cfg = TuskConfig.YoungJoseph
local ACT = 43

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function finite(v)
	return typeof(v) == "Vector3" and v == v and v.Magnitude < 1e6
end

function YoungJoseph.M1(S, player, state, aim)
	if state.Plane then
		return -- (flying)
	end
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: CLACKER VOLLEY (out and back)
---------------------------------------------------------------------------
local function clackers(S, player, state, aim)
	local c = cfg.Clackers
	if not ready(S, player, state, "Clackers", 1) then
		return
	end
	S.startCooldown(player, state, "Clackers", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.3)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Clackers", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		local travel = c.Range / c.Speed
		S.fx("Ability", { Character = char, Act = ACT, Move = "Clackers", Phase = "Throw", From = from, Direction = dir, Range = c.Range, Time = travel })
		-- Out, then back: each pass hits each target once.
		for pass = 1, 2 do
			local hitThisPass = {}
			local steps = 5
			for k = 1, steps do
				task.delay(travel * (pass - 1) + travel * k / steps, function()
					local _, _, rr = alive(S, player)
					local base = (pass == 2 and rr) and rr.Position or from
					local t = pass == 1 and k / steps or 1 - k / steps
					local p = base + dir * c.Range * t
					for _, target in ipairs(S.Hitbox.inRadius(char, p, c.Radius, 6)) do
						if not hitThisPass[target] then
							hitThisPass[target] = true
							local tr = target:FindFirstChild("HumanoidRootPart")
							S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = pass == 1 and c.Knockback or -c.Knockback * 0.5, Direction = dir, Position = tr and tr.Position or p, Source = "JosephClackers" })
						end
					end
				end)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- 2: "YOUR NEXT LINE IS...!" (a called counter)
---------------------------------------------------------------------------
local predicting = setmetatable({}, { __mode = "k" }) -- [character] = { Player, State, S, Token }

local function nextLine(S, player, state)
	local c = cfg.NextLine
	if not ready(S, player, state, "NextLine", 2) then
		return
	end
	S.startCooldown(player, state, "NextLine", c.Cooldown, 2)
	local character = alive(S, player)
	local token = tostring({})
	predicting[character] = { Player = player, State = state, S = S, Token = token }
	character:SetAttribute("JosephNextLine", token)
	S.fx("Ability", { Character = character, Act = ACT, Move = "NextLine", Phase = "Call", Time = c.Window })
	task.delay(c.Window, function()
		if character.Parent and character:GetAttribute("JosephNextLine") == token then
			character:SetAttribute("JosephNextLine", nil)
			predicting[character] = nil
			S.fx("Ability", { Character = character, Act = ACT, Move = "NextLine", Phase = "Miss" })
		end
	end)
end

-- Someone attacked him while he'd called it: it misses; he counters.
local function onPredicted(attackerPlayer, character)
	local p = predicting[character]
	if not p then
		return
	end
	predicting[character] = nil
	character:SetAttribute("JosephNextLine", nil)
	local S, player = p.S, p.Player
	local c = cfg.NextLine
	local attacker = attackerPlayer and attackerPlayer.Character
	local ar = attacker and attacker:FindFirstChild("HumanoidRootPart")
	local r = character:FindFirstChild("HumanoidRootPart")
	S.fx("Ability", { Character = character, Act = ACT, Move = "NextLine", Phase = "Called", Target = attacker })
	if ar and r then
		-- Steps in and answers with Hamon.
		local to = ar.Position + Moves.flat(r.Position - ar.Position) * 3
		if finite(to) then
			character:PivotTo(CFrame.lookAt(to, Vector3.new(ar.Position.X, to.Y, ar.Position.Z)))
		end
		task.delay(c.CounterDelay, function()
			if attacker.Parent then
				S.hit(player, attacker, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(ar.Position - r.Position), Position = ar.Position, Unblockable = true, Source = "JosephNextLine" })
			end
		end)
	end
	S.addUlt(player, c.UltGain or 0)
end

---------------------------------------------------------------------------
-- 3: NIGERUNDAYO!
---------------------------------------------------------------------------
local function nigerundayo(S, player, state)
	local c = cfg.Nigerundayo
	if not S.cooldownReady(player, state, "Nigerundayo", 3) or state.Charging then
		return
	end
	S.startCooldown(player, state, "Nigerundayo", c.Cooldown, 3)
	local character, humanoid = alive(S, player)
	local token = tostring({})
	character:SetAttribute("JosephRunToken", token)
	character:SetAttribute("JosephRunUntil", now() + c.Time)
	S.Adapter.setMoveModifier(humanoid, "Nigerundayo", c.Speed)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Nigerundayo", Phase = "Run", Time = c.Time })
	task.delay(c.IFrames, function()
		if character.Parent and character:GetAttribute("JosephRunToken") == token then
			character:SetAttribute(iframes, nil)
		end
	end)
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("JosephRunToken") == token then
			character:SetAttribute("JosephRunToken", nil)
			character:SetAttribute("JosephRunUntil", nil)
			S.Adapter.setMoveModifier(humanoid, "Nigerundayo", nil)
		end
	end)
end

---------------------------------------------------------------------------
-- THE PLANE
---------------------------------------------------------------------------
local PLANE = {
	Body = Color3.fromRGB(96, 110, 70),
	BodyDark = Color3.fromRGB(70, 80, 52),
	Nose = Color3.fromRGB(190, 40, 40),
	Glass = Color3.fromRGB(170, 210, 230),
	Prop = Color3.fromRGB(40, 36, 32),
	Mark = Color3.fromRGB(240, 240, 236),
	Wheel = Color3.fromRGB(30, 30, 30),
}

-- A small propeller fighter, nose towards -Z. Returns the model and the
-- propeller parts (they spin).
local function buildPlane()
	local model = Instance.new("Model")
	model.Name = "JosephPlane"
	local props = {}
	local function part(name, size, rel, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.CFrame = rel
		p.Parent = model
		return p, rel
	end
	local cyl = Enum.PartType.Cylinder
	local along = CFrame.Angles(0, math.pi / 2, 0) -- (a cylinder lying along Z)
	local body = part("Body", Vector3.new(14, 3, 3), along, PLANE.Body, Enum.Material.Metal, cyl)
	part("Nose", Vector3.new(1.8, 3.3, 3.3), CFrame.new(0, 0, -7.6) * along, PLANE.Nose, Enum.Material.Metal, cyl)
	part("Spinner", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 0, -8.8), PLANE.Nose, Enum.Material.Metal, Enum.PartType.Ball)
	for k = 0, 1 do
		local blade = part("PropBlade", Vector3.new(0.3, 6, 0.5), CFrame.new(0, 0, -8.9) * CFrame.Angles(0, 0, k * math.pi / 2), PLANE.Prop, Enum.Material.Wood)
		table.insert(props, { Part = blade, Base = k * math.pi / 2 })
	end
	part("Wing", Vector3.new(24, 0.45, 4.2), CFrame.new(0, -0.7, -1.8), PLANE.Body, Enum.Material.Metal)
	part("WingTrim", Vector3.new(24.2, 0.5, 0.5), CFrame.new(0, -0.7, -3.8), PLANE.BodyDark, Enum.Material.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		part("Roundel", Vector3.new(0.1, 2.6, 2.6), CFrame.new(sx * 8, -0.44, -1.8) * CFrame.Angles(0, 0, math.pi / 2), PLANE.Mark, Enum.Material.SmoothPlastic, cyl)
		part("RoundelCore", Vector3.new(0.12, 1.2, 1.2), CFrame.new(sx * 8, -0.42, -1.8) * CFrame.Angles(0, 0, math.pi / 2), PLANE.Nose, Enum.Material.SmoothPlastic, cyl)
		part("Strut", Vector3.new(0.3, 2.2, 0.3), CFrame.new(sx * 2.2, -2, -2.4), PLANE.Wheel, Enum.Material.Metal)
		part("Wheel", Vector3.new(0.6, 1.6, 1.6), CFrame.new(sx * 2.2, -3, -2.4), PLANE.Wheel, Enum.Material.Rubber, cyl)
	end
	part("TailWing", Vector3.new(8, 0.3, 2.2), CFrame.new(0, 0.3, 6.4), PLANE.Body, Enum.Material.Metal)
	part("TailFin", Vector3.new(0.3, 3, 2.6), CFrame.new(0, 1.8, 6.4), PLANE.BodyDark, Enum.Material.Metal)
	part("FinStripe", Vector3.new(0.34, 0.6, 2.62), CFrame.new(0, 2.6, 6.4), PLANE.Nose, Enum.Material.Metal)
	part("Windshield", Vector3.new(1.8, 1.1, 0.2), CFrame.new(0, 1.9, -0.4) * CFrame.Angles(math.rad(-25), 0, 0), PLANE.Glass, Enum.Material.Glass).Transparency = 0.4
	part("CockpitRim", Vector3.new(2.4, 0.3, 3), CFrame.new(0, 1.55, 1), PLANE.BodyDark, Enum.Material.Metal)
	-- Each part's offset from the plane's centre (they're all built at the origin).
	local rel = {}
	for _, p in ipairs(model:GetChildren()) do
		rel[p] = p.CFrame
	end
	model.PrimaryPart = body
	return model, rel, props
end
YoungJoseph.buildPlane = buildPlane

local SEAT = CFrame.new(0, 1.3, 1.2) -- (where he sits, from the plane's centre)

local function placePlane(plane, cf)
	for p, rel in pairs(plane.Rel) do
		if p.Parent then
			p.CFrame = cf * rel
		end
	end
end

local function crash(S, player, state, plane, at, direct)
	if plane.Crashed then
		return
	end
	plane.Crashed = true
	if plane.Conn then
		plane.Conn:Disconnect()
		plane.Conn = nil
	end
	state.Plane = nil
	local u = cfg.Ultimate
	local character = plane.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	-- Thrown clear, and safe for a moment.
	if character then
		character:SetAttribute("PlaneFlying", nil)
		local link = character:FindFirstChild("PilotPlane")
		if link then
			link:Destroy()
		end
		local iframes = S.Adapter.Settings.IFrameAttribute
		character:SetAttribute(iframes, true)
		task.delay(u.EjectIFrames, function()
			if character.Parent then
				character:SetAttribute(iframes, nil)
			end
		end)
	end
	if root then
		root.Anchored = false
		local back = Moves.flat(plane.CF.LookVector)
		back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
		local land = at - back * u.EjectDistance + Vector3.new(0, 4, 0)
		local ground = Moves.groundBelow and Moves.groundBelow(land + Vector3.new(0, 30, 0), { character, plane.Model })
		if typeof(ground) == "Vector3" then
			land = Vector3.new(land.X, ground.Y + 4, land.Z)
		end
		if finite(land) then
			character:PivotTo(CFrame.lookAt(land, land + back))
		end
		root.AssemblyLinearVelocity = Vector3.new()
	end
	-- Hitting the ground right next to someone still counts as hitting them.
	if not direct then
		local best, bestD
		for _, target in ipairs(S.Hitbox.inRadius(character, at, u.HitRadius + 4, 4)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			local d = tr and (tr.Position - at).Magnitude
			if d and (not bestD or d < bestD) then
				best, bestD = target, d
			end
		end
		direct = best
	end
	-- The explosion.
	local hits = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, at, u.Radius, 16)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr then
			local dmg = u.Damage + (target == direct and u.DirectBonus or 0)
			local away = Moves.flat(tr.Position - at)
			if S.hit(player, target, { Damage = dmg, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = away.Magnitude > 0.1 and away or Vector3.new(0, 0, 1), Position = tr.Position, Unblockable = true, Source = "JosephPlaneCrash" }) then
				table.insert(hits, target)
			end
		end
	end
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Crash", Position = at, Radius = u.Radius, Hits = hits, Direct = direct })
	-- The wreck: nose down in the ground, burning, then gone.
	local model = plane.Model
	if model and model.Parent then
		local dir = plane.CF.LookVector
		local flatDir = Moves.flat(dir)
		flatDir = flatDir.Magnitude > 0.1 and flatDir.Unit or Vector3.new(0, 0, -1)
		local wreckCF = CFrame.lookAt(at + Vector3.new(0, 2, 0), at + Vector3.new(0, 2, 0) + flatDir) * CFrame.Angles(math.rad(-35), 0, math.rad(25))
		placePlane(plane, wreckCF)
		for p in pairs(plane.Rel) do
			if p.Parent then
				p.Color = p.Color:Lerp(Color3.fromRGB(30, 26, 24), 0.7)
				if p.Name == "PropBlade" or p.Name == "Windshield" then
					p:Destroy()
				end
			end
		end
		local body = model:FindFirstChild("Body")
		if body then
			local fire = Instance.new("Fire")
			fire.Size = 12
			fire.Heat = 14
			fire.Parent = body
			local smoke = Instance.new("Smoke")
			smoke.Size = 10
			smoke.RiseVelocity = 10
			smoke.Color = Color3.fromRGB(40, 38, 36)
			smoke.Parent = body
		end
		task.delay(u.WreckTime, function()
			model:Destroy()
		end)
	end
end

local function startFlight(S, player, state, aim)
	local u = cfg.Ultimate
	local character, humanoid, root = alive(S, player)
	if not root then
		return
	end
	local model, rel, props = buildPlane()
	local look = Moves.flat(S.aim(aim, root))
	look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
	local start = root.Position + Vector3.new(0, u.StartHeight, 0)
	local plane = {
		Model = model, Rel = rel, Props = props, Character = character,
		CF = CFrame.lookAt(start, start + look), Desired = look,
		Born = os.clock(), Until = os.clock() + u.FlyTime, Diving = false,
	}
	state.Plane = plane
	placePlane(plane, plane.CF)
	model.Parent = workspace
	local link = Instance.new("ObjectValue")
	link.Name = "PilotPlane"
	link.Value = model
	link.Parent = character
	character:SetAttribute("PlaneFlying", workspace:GetServerTimeNow() + u.FlyTime)
	root.Anchored = true
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Takeoff", Plane = model, Time = u.FlyTime })
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, model }
	local spin = 0
	plane.Conn = RunService.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 0.1)
		if plane.Crashed then
			return
		end
		local hum = character:FindFirstChildOfClass("Humanoid")
		if not character.Parent or not hum or hum.Health <= 0 or state.Plane ~= plane then
			crash(S, player, state, plane, plane.CF.Position, nil)
			return
		end
		local t = os.clock() - plane.Born
		-- Where it's trying to go: the pilot's camera, an NPC's target, or down.
		local desired = plane.Desired
		if state.IsBot or typeof(player) ~= "Instance" then
			local best
			for _, target in ipairs(S.Hitbox.inRadius(character, plane.CF.Position, 160, 8)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and (not best or (tr.Position - plane.CF.Position).Magnitude < (best - plane.CF.Position).Magnitude) then
					best = tr.Position
				end
			end
			if best then
				desired = (best - plane.CF.Position).Unit
			end
		end
		if os.clock() > plane.Until then
			plane.Diving = true
		end
		if plane.Diving then
			desired = (Moves.flat(plane.CF.LookVector) * 0.35 + Vector3.new(0, -1, 0)).Unit
		end
		if t < u.Takeoff then
			desired = (Moves.flat(desired) + Vector3.new(0, 0.6, 0)).Unit
		end
		-- Turn towards it (limited), no straight up or down.
		local fwd = plane.CF.LookVector
		local turn = math.clamp(u.TurnRate * dt, 0, 1)
		local new = fwd:Lerp(desired, turn)
		if new.Magnitude < 0.01 then
			new = fwd
		end
		new = new.Unit
		new = Vector3.new(new.X, math.clamp(new.Y, plane.Diving and -0.95 or -0.75, 0.6), new.Z).Unit
		-- Bank into turns.
		local side = fwd:Cross(new).Y
		plane.Bank = (plane.Bank or 0) + (math.clamp(-side * 25, -0.9, 0.9) - (plane.Bank or 0)) * math.clamp(dt * 4, 0, 1)
		local speed = plane.Diving and u.DiveSpeed or u.Speed
		local step = new * speed * dt
		local pos = plane.CF.Position
		-- Crashing: into a fighter, or into anything solid ahead.
		for _, target in ipairs(S.Hitbox.inRadius(character, pos + new * 6, u.HitRadius, 4)) do
			crash(S, player, state, plane, target:FindFirstChild("HumanoidRootPart") and target.HumanoidRootPart.Position or pos, target)
			return
		end
		local hit = workspace:Raycast(pos, new * (step.Magnitude + 8), params)
		if hit and hit.Instance and hit.Instance.CanCollide ~= false then
			crash(S, player, state, plane, hit.Position, nil)
			return
		end
		if os.clock() > plane.Until + u.DiveLimit then
			crash(S, player, state, plane, pos, nil)
			return
		end
		pos = pos + step
		plane.CF = CFrame.lookAt(pos, pos + new) * CFrame.Angles(0, 0, plane.Bank)
		-- Spin the propeller.
		spin = spin + dt * 40
		for _, pr in ipairs(plane.Props) do
			plane.Rel[pr.Part] = CFrame.new(0, 0, -8.9) * CFrame.Angles(0, 0, pr.Base + spin)
		end
		placePlane(plane, plane.CF)
		-- He sits in the cockpit.
		local root2 = character:FindFirstChild("HumanoidRootPart")
		if root2 then
			root2.CFrame = plane.CF * SEAT
		end
	end)
end

-- The pilot steers: the direction his camera looks (a unit Vector3).
function YoungJoseph.Steer(S, player, state, dir)
	local plane = state.Plane
	if not plane or plane.Crashed then
		return
	end
	if not finite(dir) or dir.Magnitude < 0.5 or dir.Magnitude > 1.5 then
		return
	end
	plane.Desired = dir.Unit
end

-- R while flying: dive straight down at whatever's below.
function YoungJoseph.Special(S, player, state)
	local plane = state.Plane
	if plane and not plane.Crashed then
		plane.Diving = true
		plane.Until = math.min(plane.Until, os.clock())
		S.fx("Ultimate", { Character = plane.Character, Act = ACT, Phase = "Dive" })
	end
end

function YoungJoseph.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" or state.Plane then
		return
	end
	if slot == 1 then
		clackers(S, player, state, aim)
	elseif slot == 2 then
		nextLine(S, player, state)
	elseif slot == 3 then
		nigerundayo(S, player, state)
	end
end

function YoungJoseph.Ultimate(S, player, state, aim)
	-- Already flying: the ultimate key dives.
	if state.Plane then
		YoungJoseph.Special(S, player, state)
		return
	end
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + 0.2)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		startFlight(S, player, state, aim)
	end)
end

function YoungJoseph.Cleanup(S, player, state)
	local plane = state.Plane
	if plane and not plane.Crashed then
		crash(S, player, state, plane, plane.CF.Position, nil)
	end
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("JosephRunToken", nil)
		character:SetAttribute("JosephRunUntil", nil)
		character:SetAttribute("JosephNextLine", nil)
		character:SetAttribute("PlaneFlying", nil)
		predicting[character] = nil
		local root = character:FindFirstChild("HumanoidRootPart")
		if root and root.Anchored and not character:GetAttribute("TimeStopped") then
			root.Anchored = false
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "Nigerundayo", nil)
		end
	end
end

local started = false
function YoungJoseph.Init(S)
	if started then
		return
	end
	started = true
	-- "YOUR NEXT LINE IS...": an attack on him while he's called it misses.
	S.Adapter.DodgeHandlers = S.Adapter.DodgeHandlers or {}
	S.Adapter.DodgeHandlers.JosephNextLine = function(attackerPlayer, character)
		onPredicted(attackerPlayer, character)
	end
end

return YoungJoseph
```
