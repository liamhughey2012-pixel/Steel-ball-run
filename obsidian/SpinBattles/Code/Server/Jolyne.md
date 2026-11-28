---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# Jolyne

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `Jolyne` (capitals matter) |

**What it does:** Jolyne Cujoh (Part 6, Stone Ocean): STONE FREE. Registered as "Act" 34. Stone Free unravels her body into string: it can stretch, bind, catch, and come back together. M1        STONE FREE COMBO: ORA punches; the 4th is a string lash that reaches further and launches Ability 1 STRING LASSO: a line of string shoots forward. It hooks the first enemy on it and yanks them to her (then a punch); if it hits a wall instead, it pulls HER to the wall Ability 2 STRING WEB: a web of string spreads across the ground in front of her for a few seconds. Anyone in it is caught (stopped for a moment the first time), slowed and cut Ability 3 UNRAVEL: she comes apart into string and whips forward: nothing can touch her while she's string, and everyone she passes through is bound up and hurt Ultimate  ORA ORA STRING RUSH: strings bind the nearest enemy and reel them in; Stone Free beats them with a rush of punches, then one last ORA sends them flying Numbers: TuskConfig.Jolyne. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **Jolyne**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	Jolyne  (ServerScriptService.SpinServer.TuskActs.Jolyne)

	Jolyne Cujoh (Part 6, Stone Ocean): STONE FREE. Registered as "Act" 34.
	Stone Free unravels her body into string: it can stretch, bind, catch,
	and come back together.
	  M1        STONE FREE COMBO: ORA punches; the 4th is a string lash
	            that reaches further and launches
	  Ability 1 STRING LASSO: a line of string shoots forward. It hooks the
	            first enemy on it and yanks them to her (then a punch); if
	            it hits a wall instead, it pulls HER to the wall
	  Ability 2 STRING WEB: a web of string spreads across the ground in
	            front of her for a few seconds. Anyone in it is caught
	            (stopped for a moment the first time), slowed and cut
	  Ability 3 UNRAVEL: she comes apart into string and whips forward:
	            nothing can touch her while she's string, and everyone she
	            passes through is bound up and hurt
	  Ultimate  ORA ORA STRING RUSH: strings bind the nearest enemy and
	            reel them in; Stone Free beats them with a rush of punches,
	            then one last ORA sends them flying
	Numbers: TuskConfig.Jolyne. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local Jolyne = {}
local cfg = TuskConfig.Jolyne
local ACT = 34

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

-- Slowed for a while (only the latest call ends it).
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

-- Drag `target` to just in front of `root` over `time` seconds.
local function reel(S, player, target, time, stopDistance, onDone)
	local tr = target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	local start = tr.Position
	local steps = 7
	for k = 1, steps do
		task.delay(time * k / steps, function()
			local _, _, rr = alive(S, player)
			if not rr or not target.Parent or not tr.Parent or tr.Anchored then
				return
			end
			local stopAt = rr.Position + Moves.flat(rr.CFrame.LookVector) * stopDistance
			local p = start:Lerp(Vector3.new(stopAt.X, start.Y, stopAt.Z), k / steps)
			target:PivotTo(CFrame.lookAt(p, Vector3.new(rr.Position.X, p.Y, rr.Position.Z)))
			tr.AssemblyLinearVelocity = Vector3.new()
			if k == steps and onDone then
				onDone(tr)
			end
		end)
	end
end

function Jolyne.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: STRING LASSO (hook an enemy and yank them in, or zip to a wall)
---------------------------------------------------------------------------
local function stringLasso(S, player, state, aim)
	local c = cfg.Lasso
	if not ready(S, player, state, "Lasso", 1) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, c.Windup + c.PullTime + 0.2)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Lasso", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		-- Where the string stops (a wall, not a person).
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local wall = workspace:Raycast(from, dir * c.Range, params)
		local reach = c.Range
		local wallHit = nil
		if wall and not (wall.Instance.Parent and wall.Instance.Parent:FindFirstChildOfClass("Humanoid")) then
			reach = (wall.Position - from).Magnitude
			wallHit = wall.Position
		end
		-- The first enemy along the line.
		local mid = from + dir * (reach / 2)
		local best, bestD, bestRoot
		for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, reach), 8)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local d = (tr.Position - from):Dot(dir)
				if d > 0 and (not bestD or d < bestD) then
					best, bestD, bestRoot = target, d, tr
				end
			end
		end
		if best and S.hit(player, best, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = -dir, Position = bestRoot.Position, Source = "JolyneLasso" }) then
			S.startCooldown(player, state, "Lasso", c.Cooldown, 1)
			S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Hook", Target = best, From = from, PullTime = c.PullTime })
			reel(S, player, best, c.PullTime, c.StopDistance, function(tr)
				local _, _, rr = alive(S, player)
				if not rr or not aliveModel(best) then
					return
				end
				S.hit(player, best, { Damage = c.PunchDamage, Stun = c.PunchStun, Knockback = c.PunchKnockback, Direction = Moves.flat(rr.CFrame.LookVector), Position = tr.Position, Source = "JolyneOra" })
				S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Ora", Target = best })
			end)
			return
		end
		if wallHit and reach > c.MinZip then
			-- Pull herself to the wall.
			S.startCooldown(player, state, "Lasso", c.ZipCooldown, 1)
			local to = Moves.safeStep(char, r, dir, reach - 1) or nil
			S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Zip", From = from, To = wallHit, Time = c.ZipTime })
			if to then
				local steps = 6
				for k = 1, steps do
					task.delay(c.ZipTime * k / steps, function()
						local c2, _, rr = alive(S, player)
						if not rr or state.Life ~= life then
							return
						end
						local p = from:Lerp(to, k / steps)
						c2:PivotTo(CFrame.lookAt(p, p + dir))
						rr.AssemblyLinearVelocity = Vector3.new()
					end)
				end
			end
			return
		end
		S.startCooldown(player, state, "Lasso", c.MissCooldown, 1)
		S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Miss", From = from, To = from + dir * reach })
	end)
end

---------------------------------------------------------------------------
-- 2: STRING WEB (a snare on the ground)
---------------------------------------------------------------------------
local webs = {} -- [player] = token (one web at a time)

local function stringWeb(S, player, state, aim)
	local c = cfg.Web
	if not ready(S, player, state, "Web", 2) then
		return
	end
	S.startCooldown(player, state, "Web", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Web", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local center = Moves.groundBelow(r.Position + dir * c.Forward, { char })
		local token = {}
		webs[player] = token
		S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Spread", Position = center, Radius = c.Radius, Time = c.Time, Direction = dir })
		local caught = {} -- [target] = true once they've been stopped
		local ticks = math.floor(c.Time / c.TickEvery)
		for k = 1, ticks do
			task.delay(k * c.TickEvery, function()
				if webs[player] ~= token then
					return
				end
				for _, target in ipairs(S.Hitbox.inRadius(char, center + Vector3.new(0, 2.5, 0), c.Radius, 10)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and aliveModel(target) then
						local first = not caught[target]
						caught[target] = true
						if S.hit(player, target, { Damage = first and c.CatchDamage or c.TickDamage, Stun = first and c.CatchStun or 0.05, Knockback = 0, Position = tr.Position, Source = "JolyneWeb" }) then
							slow(S, target, "StoneFreeWeb", c.Slow, c.TickEvery + 0.3)
							if first then
								S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Catch", Target = target, Position = center })
							end
						end
					end
				end
				if k == ticks then
					webs[player] = nil
					S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Fade", Position = center })
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: UNRAVEL (string-form dash; binds everyone she passes through)
---------------------------------------------------------------------------
local function unravel(S, player, state, aim)
	local c = cfg.Unravel
	if not ready(S, player, state, "Unravel", 3) then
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
	S.startCooldown(player, state, "Unravel", c.Cooldown, 3)
	S.lock(state, c.Time + 0.15)
	local life = state.Life
	local iframes = S.Adapter.Settings.IFrameAttribute
	local untilT = now() + c.Time + c.ExtraIFrames
	character:SetAttribute("StringFormUntil", untilT)
	character:SetAttribute(iframes, true)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Unravel", Phase = "Unravel", From = from, To = to, Time = c.Time })
	local steps = 6
	for k = 1, steps do
		task.delay(c.Time * k / steps, function()
			local c2, _, rr = alive(S, player)
			if not rr or state.Life ~= life then
				return
			end
			local p = from:Lerp(to, k / steps)
			c2:PivotTo(CFrame.lookAt(p, p + dir))
			rr.AssemblyLinearVelocity = Vector3.new()
		end)
	end
	task.delay(c.Time, function()
		if state.Life ~= life then
			return
		end
		local char = alive(S, player)
		if not char then
			return
		end
		-- Everyone near the line she whipped along is bound.
		local hit = {}
		local len = (to - from).Magnitude
		for _, target in ipairs(S.Hitbox.inRadius(char, (from + to) / 2, len / 2 + c.Width, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local along = math.clamp((tr.Position - from):Dot(dir), 0, len)
				if (tr.Position - (from + dir * along)).Magnitude <= c.Width and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = "JolyneUnravel" }) then
					table.insert(hit, target)
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Unravel", Phase = "Reform", Position = to, Targets = hit, Stun = c.Stun })
	end)
	task.delay(c.Time + c.ExtraIFrames, function()
		if character.Parent and character:GetAttribute("StringFormUntil") == untilT then
			character:SetAttribute("StringFormUntil", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function Jolyne.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		stringLasso(S, player, state, aim)
	elseif slot == 2 then
		stringWeb(S, player, state, aim)
	elseif slot == 3 then
		unravel(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- ORA ORA STRING RUSH (ultimate)
---------------------------------------------------------------------------
function Jolyne.Ultimate(S, player, state, aim)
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
	local total = u.Windup + u.PullTime + u.Hits * u.HitEvery + 0.5
	S.lock(state, total)
	character:SetAttribute("Armored", true)
	task.delay(total, function()
		if character.Parent and state.Life == life then
			character:SetAttribute("Armored", nil)
		end
	end)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Bind", Target = target, Windup = u.Windup, PullTime = u.PullTime })
	task.delay(u.Windup, function()
		if state.Life ~= life or not alive(S, player) or not aliveModel(target) then
			if character.Parent then
				character:SetAttribute("Armored", nil)
			end
			return
		end
		S.finishUltimate(player, state)
		local tr = target:FindFirstChild("HumanoidRootPart")
		S.hit(player, target, { Damage = u.BindDamage, Stun = u.PullTime + u.Hits * u.HitEvery + 0.2, Knockback = 0, Direction = Vector3.new(0, 0, 0), Position = tr and tr.Position or root.Position, Source = "JolyneBind", Unblockable = true })
		reel(S, player, target, u.PullTime, u.StopDistance, function()
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rush", Target = target, Time = u.Hits * u.HitEvery })
			for k = 1, u.Hits do
				task.delay(k * u.HitEvery, function()
					if state.Life ~= life or not aliveModel(target) then
						return
					end
					local _, _, rr = alive(S, player)
					local t2 = target:FindFirstChild("HumanoidRootPart")
					if not rr or not t2 then
						return
					end
					local dir = Moves.flat(t2.Position - rr.Position)
					if k < u.Hits then
						S.hit(player, target, { Damage = u.HitDamage, Stun = 0.4, Knockback = 0, Direction = dir, Position = t2.Position, Source = "JolyneRush", Unblockable = true })
					else
						S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = u.FinalKnockback, Launch = u.FinalLaunch, Direction = dir, Position = t2.Position, Source = "JolyneRushFinal", Unblockable = true })
						S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Final", Target = target, Direction = dir })
					end
				end)
			end
			task.delay(u.Hits * u.HitEvery + 0.1, function()
				if character.Parent then
					character:SetAttribute("Armored", nil)
				end
			end)
		end)
	end)
end

function Jolyne.Cleanup(S, player, state)
	webs[player] = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("StringFormUntil") then
			character:SetAttribute("StringFormUntil", nil)
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
	end
end

function Jolyne.Init(S) end

return Jolyne
```
