---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# BornThisWay

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `BornThisWay` (capitals matter) |

**What it does:** OJIRO SASAME (Part 8: JoJolion) and BORN THIS WAY, a Stand that rides a motorcycle on the wind and strikes whoever OPENS something. Registered as 46. M1        WIND SLASH COMBO: cutting gusts; the 4th knocks them back Ability 1 RIDE BY: Born This Way roars down a line on its motorcycle, running over everyone in the way and knocking them up Ability 2 OPEN TRAP: Ojiro sets a door down where he stands. The first enemy to walk into it opens it, and Born This Way bursts out on the bike and runs them down (up to two traps at once) Ability 3 GALE: a blast of wind in front of him that throws enemies back and slows them for a while Ultimate  BORN THIS WAY RAMPAGE: the motorcycle circles him faster and faster, a ring of tornado wind that drags everyone near in and keeps hitting them, then launches them all sky-high Numbers: TuskConfig.BornThisWay. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BornThisWay**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BornThisWay  (ServerScriptService.SpinServer.TuskActs.BornThisWay)

	OJIRO SASAME (Part 8: JoJolion) and BORN THIS WAY, a Stand that rides a
	motorcycle on the wind and strikes whoever OPENS something. Registered
	as 46.
	  M1        WIND SLASH COMBO: cutting gusts; the 4th knocks them back
	  Ability 1 RIDE BY: Born This Way roars down a line on its motorcycle,
	            running over everyone in the way and knocking them up
	  Ability 2 OPEN TRAP: Ojiro sets a door down where he stands. The first
	            enemy to walk into it opens it, and Born This Way bursts out
	            on the bike and runs them down (up to two traps at once)
	  Ability 3 GALE: a blast of wind in front of him that throws enemies
	            back and slows them for a while
	  Ultimate  BORN THIS WAY RAMPAGE: the motorcycle circles him faster and
	            faster, a ring of tornado wind that drags everyone near in and
	            keeps hitting them, then launches them all sky-high
	Numbers: TuskConfig.BornThisWay. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local BornThisWay = {}
local cfg = TuskConfig.BornThisWay
local ACT = 46

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function BornThisWay.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: RIDE BY
---------------------------------------------------------------------------
local function rideBy(S, player, state, aim)
	local c = cfg.RideBy
	if not ready(S, player, state, "RideBy", 1) then
		return
	end
	S.startCooldown(player, state, "RideBy", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.3)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "RideBy", Phase = "Rev", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position - dir * 4
		S.fx("Ability", { Character = char, Act = ACT, Move = "RideBy", Phase = "Ride", From = from, Direction = dir, Range = c.Range, Time = c.Range / c.Speed })
		local hitList = {}
		local steps = 6
		for k = 1, steps do
			task.delay((c.Range / c.Speed) * k / steps, function()
				local a = from + dir * (c.Range * (k - 1) / steps)
				local b = from + dir * (c.Range * k / steps)
				local mid = (a + b) / 2
				for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 1), 8)) do
					if not hitList[target] then
						hitList[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr and tr.Position or mid, Source = "BornRideBy" })
					end
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 2: OPEN TRAP (a door: open it and Born This Way comes out)
---------------------------------------------------------------------------
local traps = setmetatable({}, { __mode = "k" }) -- [state] = { trap... }

local function removeTrap(S, state, trap, why)
	trap.Gone = true
	local list = traps[state]
	if list then
		for i, t in ipairs(list) do
			if t == trap then
				table.remove(list, i)
				break
			end
		end
	end
	S.fx("Ability", { Character = trap.Character, Act = ACT, Move = "OpenTrap", Phase = why or "Fade", Id = trap.Id, Position = trap.Position })
end

local function openTrap(S, player, state, aim)
	local c = cfg.OpenTrap
	if not ready(S, player, state, "OpenTrap", 2) then
		return
	end
	S.startCooldown(player, state, "OpenTrap", c.Cooldown, 2)
	S.lock(state, 0.3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local at = (Moves.groundBelow and Moves.groundBelow(root.Position + dir * c.Ahead, { character })) or (root.Position - Vector3.new(0, 3, 0))
	if typeof(at) ~= "Vector3" then
		at = root.Position - Vector3.new(0, 3, 0)
	end
	traps[state] = traps[state] or {}
	local list = traps[state]
	if #list >= c.Max then
		removeTrap(S, state, list[1], "Fade")
	end
	local trap = { Id = tostring({}):sub(8), Position = at, Facing = dir, Character = character, Life = state.Life }
	table.insert(list, trap)
	S.fx("Ability", { Character = character, Act = ACT, Move = "OpenTrap", Phase = "Place", Id = trap.Id, Position = at, Facing = dir, Life = c.Life })
	local born = workspace:GetServerTimeNow()
	local function check()
		if trap.Gone then
			return
		end
		if state.Life ~= trap.Life or workspace:GetServerTimeNow() - born > c.Life then
			removeTrap(S, state, trap, "Fade")
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(character, at + Vector3.new(0, 3, 0), c.Radius, 4)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				-- They opened it: out comes Born This Way.
				removeTrap(S, state, trap, "Open")
				S.fx("Ability", { Character = character, Act = ACT, Move = "OpenTrap", Phase = "Burst", Position = at, Target = target, Direction = Moves.flat(tr.Position - at) })
				S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = Moves.flat(tr.Position - at), Position = tr.Position, Unblockable = true, Source = "BornOpenTrap" })
				return
			end
		end
		task.delay(c.Tick, check)
	end
	task.delay(c.ArmTime, check)
end

---------------------------------------------------------------------------
-- 3: GALE
---------------------------------------------------------------------------
local function gale(S, player, state, aim)
	local c = cfg.Gale
	if not ready(S, player, state, "Gale", 3) then
		return
	end
	S.startCooldown(player, state, "Gale", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Gale", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local cosLimit = math.cos(math.rad(c.Cone / 2))
		local hit = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Range, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			local hum = target:FindFirstChildOfClass("Humanoid")
			if tr then
				local f = Moves.flat(tr.Position - r.Position)
				if (tr.Position - r.Position).Magnitude < 3 or f:Dot(dir) >= cosLimit then
					if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = f, Position = tr.Position, Source = "BornGale" }) then
						table.insert(hit, target)
						if hum then
							local token = tostring({})
							target:SetAttribute("BornGaleToken", token)
							S.Adapter.setMoveModifier(hum, "BornGale", c.Slow)
							task.delay(c.SlowTime, function()
								if target.Parent and target:GetAttribute("BornGaleToken") == token then
									target:SetAttribute("BornGaleToken", nil)
									S.Adapter.setMoveModifier(hum, "BornGale", nil)
								end
							end)
						end
					end
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Gale", Phase = "Blast", From = r.Position, Direction = dir, Range = c.Range, Cone = c.Cone, Targets = hit })
	end)
end

function BornThisWay.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		rideBy(S, player, state, aim)
	elseif slot == 2 then
		openTrap(S, player, state, aim)
	elseif slot == 3 then
		gale(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- BORN THIS WAY RAMPAGE (ultimate)
---------------------------------------------------------------------------
function BornThisWay.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + u.Time + 0.3)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rampage", Windup = u.Windup, Time = u.Time, Radius = u.Radius })
	local ticks = math.floor(u.Time / u.Tick)
	for k = 1, ticks do
		task.delay(u.Windup + k * u.Tick, function()
			if state.Life ~= life then
				return
			end
			local char, _, r = alive(S, player)
			if not r then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr then
					-- Dragged in towards the eye of the wind.
					local toward = Moves.flat(r.Position - tr.Position)
					S.hit(player, target, { Damage = u.TickDamage, Stun = u.Tick + 0.15, Knockback = u.Pull, Direction = toward, Position = tr.Position, Source = "BornRampage" })
				end
			end
		end)
	end
	task.delay(u.Windup + u.Time, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		local launched = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius + 3, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = u.FinalKnockback, Launch = u.FinalLaunch, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Unblockable = true, Source = "BornRampageEnd" }) then
				table.insert(launched, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Launch", Position = r.Position, Radius = u.Radius, Targets = launched })
	end)
end

function BornThisWay.Cleanup(S, player, state)
	local list = traps[state]
	if list then
		for i = #list, 1, -1 do
			removeTrap(S, state, list[i], "Fade")
		end
	end
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

return BornThisWay
```
