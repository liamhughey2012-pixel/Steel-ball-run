---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# PaisleyPark

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `PaisleyPark` (capitals matter) |

**What it does:** YASUHO HIROSE (Part 8: JoJolion) and PAISLEY PARK, the Stand that guides people the right way and slips through phones and machines. Registered as 45. M1        PAISLEY COMBO: quick, precise strikes Ability 1 GUIDANCE ("THIS WAY!"): Paisley Park marks the nearest enemy with glowing guide arrows. Every hit Yasuho lands on them adds bonus damage, and she runs faster while it lasts Ability 2 SIGNAL JAM: it dives into the electronics round her; a burst of static silences everyone near (no abilities) and scrambles their screen for a moment Ability 3 SAFE ROUTE: she follows the route it shows her: three quick hops in the direction she's aiming, untouchable while hopping Ultimate  PAISLEY PARK NAVIGATION: it maps the whole area. A guide line runs to every enemy in range, and she goes down the route, appearing beside each one in turn and striking them; at the end of the route all of them are stunned Numbers: TuskConfig.PaisleyPark. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PaisleyPark**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	PaisleyPark  (ServerScriptService.SpinServer.TuskActs.PaisleyPark)

	YASUHO HIROSE (Part 8: JoJolion) and PAISLEY PARK, the Stand that guides
	people the right way and slips through phones and machines. Registered
	as 45.
	  M1        PAISLEY COMBO: quick, precise strikes
	  Ability 1 GUIDANCE ("THIS WAY!"): Paisley Park marks the nearest enemy
	            with glowing guide arrows. Every hit Yasuho lands on them adds
	            bonus damage, and she runs faster while it lasts
	  Ability 2 SIGNAL JAM: it dives into the electronics round her; a burst
	            of static silences everyone near (no abilities) and scrambles
	            their screen for a moment
	  Ability 3 SAFE ROUTE: she follows the route it shows her: three quick
	            hops in the direction she's aiming, untouchable while hopping
	  Ultimate  PAISLEY PARK NAVIGATION: it maps the whole area. A guide line
	            runs to every enemy in range, and she goes down the route,
	            appearing beside each one in turn and striking them; at the
	            end of the route all of them are stunned
	Numbers: TuskConfig.PaisleyPark. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local PaisleyPark = {}
local cfg = TuskConfig.PaisleyPark
local ACT = 45

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function idOf(player)
	return typeof(player) == "Instance" and player.UserId or (player and player.UserId) or 0
end

function PaisleyPark.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: GUIDANCE
---------------------------------------------------------------------------
local function guidance(S, player, state, aim)
	local c = cfg.Guidance
	if not ready(S, player, state, "Guidance", 1) then
		return
	end
	local character, humanoid, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "Guidance", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Guidance", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Guidance", c.Cooldown, 1)
	S.lock(state, 0.25)
	local untilT = now() + c.Time
	target:SetAttribute("PaisleyMarkBy", idOf(player))
	target:SetAttribute("PaisleyMarkUntil", untilT)
	local token = tostring({})
	character:SetAttribute("PaisleyGuideToken", token)
	S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", c.Speed)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Guidance", Phase = "Mark", Target = target, Time = c.Time })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("PaisleyGuideToken") == token then
			character:SetAttribute("PaisleyGuideToken", nil)
			S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", nil)
		end
		if target.Parent and target:GetAttribute("PaisleyMarkUntil") == untilT then
			target:SetAttribute("PaisleyMarkBy", nil)
			target:SetAttribute("PaisleyMarkUntil", nil)
		end
	end)
end

---------------------------------------------------------------------------
-- 2: SIGNAL JAM
---------------------------------------------------------------------------
local function signalJam(S, player, state)
	local c = cfg.SignalJam
	if not ready(S, player, state, "SignalJam", 2) then
		return
	end
	S.startCooldown(player, state, "SignalJam", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "SignalJam", Phase = "Dive", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local jammed = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Radius, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = "PaisleyJam" }) then
				local t = now()
				if (target:GetAttribute("SilencedUntil") or 0) < t + c.Silence then
					target:SetAttribute("SilencedUntil", t + c.Silence)
				end
				target:SetAttribute("BlindUntil", t + c.Blind)
				table.insert(jammed, target)
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "SignalJam", Phase = "Burst", Position = r.Position, Radius = c.Radius, Targets = jammed })
	end)
end

---------------------------------------------------------------------------
-- 3: SAFE ROUTE
---------------------------------------------------------------------------
local function safeRoute(S, player, state, aim)
	local c = cfg.SafeRoute
	if not S.cooldownReady(player, state, "SafeRoute", 3) or state.Charging then
		return
	end
	S.startCooldown(player, state, "SafeRoute", c.Cooldown, 3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local iframes = S.Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute("PaisleyRouteToken", token)
	character:SetAttribute(iframes, true)
	S.lock(state, c.Hops * c.Gap + 0.1)
	-- The route: where each hop lands (it stops at walls).
	local points = {}
	local from = root.Position
	for k = 1, c.Hops do
		local side = (k % 2 == 0) and 1 or -1
		local step = (dir * c.Distance + Vector3.new(-dir.Z, 0, dir.X) * side * c.Weave)
		local to = Moves.safeStep(character, { Position = from }, step.Unit, step.Magnitude) or from
		table.insert(points, to)
		from = to
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "SafeRoute", Phase = "Route", Points = points, Gap = c.Gap })
	for k, p in ipairs(points) do
		task.delay(k * c.Gap, function()
			local char, _, r = alive(S, player)
			if char ~= character or not r then
				return
			end
			char:PivotTo(CFrame.lookAt(p, p + dir))
			r.AssemblyLinearVelocity = Vector3.new()
		end)
	end
	task.delay(c.Hops * c.Gap + c.IFramesAfter, function()
		if character.Parent and character:GetAttribute("PaisleyRouteToken") == token then
			character:SetAttribute("PaisleyRouteToken", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function PaisleyPark.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		guidance(S, player, state, aim)
	elseif slot == 2 then
		signalJam(S, player, state)
	elseif slot == 3 then
		safeRoute(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- PAISLEY PARK NAVIGATION (ultimate)
---------------------------------------------------------------------------
function PaisleyPark.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local route = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, u.Range, u.MaxTargets)) do
		if target:FindFirstChild("HumanoidRootPart") then
			table.insert(route, target)
		end
	end
	if #route == 0 then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	-- Nearest first, so the route makes sense.
	local dist = {}
	for _, target in ipairs(route) do
		dist[target] = (target:FindFirstChild("HumanoidRootPart").Position - root.Position).Magnitude
	end
	table.sort(route, function(a, b)
		return dist[a] < dist[b]
	end)
	local life = state.Life
	local total = u.Windup + #route * u.Gap + 0.4
	S.lock(state, total)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Map", Targets = route, Windup = u.Windup, Gap = u.Gap })
	for k, target in ipairs(route) do
		task.delay(u.Windup + (k - 1) * u.Gap, function()
			if state.Life ~= life then
				return
			end
			local char, _, r = alive(S, player)
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if not char or not r or not tr then
				return
			end
			local look = Moves.flat(tr.CFrame.LookVector)
			local spot = tr.Position - look * 3
			char:PivotTo(CFrame.lookAt(spot, Vector3.new(tr.Position.X, spot.Y, tr.Position.Z)))
			S.hit(player, target, { Damage = u.Damage, Stun = u.Gap + 0.3, Knockback = 6, Direction = look, Position = tr.Position, Unblockable = true, Source = "PaisleyNavigation" })
			S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Strike", Target = target, Index = k, Count = #route })
		end)
	end
	task.delay(total - 0.3, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
			character:SetAttribute(iframes, nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		for _, target in ipairs(route) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr then
				S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = 20, Launch = 10, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Unblockable = true, Source = "PaisleyArrival" })
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Arrive", Targets = route })
	end)
end

function PaisleyPark.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("PaisleyRouteToken") then
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
		character:SetAttribute("PaisleyRouteToken", nil)
		character:SetAttribute("PaisleyGuideToken", nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", nil)
		end
	end
end

-- GUIDANCE's bonus: Yasuho's hits on whoever Paisley Park marked hit harder.
local started = false
function PaisleyPark.Init(S)
	if started or not S.Adapter or not S.Adapter.on then
		return
	end
	started = true
	S.Adapter.on("Hit", function(attacker, target, damage, info)
		if not attacker or not target or (info and info.Source == "PaisleyBonus") then
			return
		end
		if target:GetAttribute("PaisleyMarkBy") ~= idOf(attacker) or (target:GetAttribute("PaisleyMarkUntil") or 0) < now() then
			return
		end
		local bonus = (damage or 0) * (cfg.Guidance.Bonus or 0.35)
		if bonus > 0 then
			S.hit(attacker, target, { Damage = bonus, Stun = 0, Knockback = 0, Position = info and info.Position, Source = "PaisleyBonus" })
		end
	end)
end

return PaisleyPark
```
