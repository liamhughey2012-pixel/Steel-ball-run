---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# WeatherReport

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `WeatherReport` (capitals matter) |

**What it does:** Weather Report (Part 6, Stone Ocean): the Stand WEATHER REPORT. Registered as "Act" 35. It controls the weather round him. M1        WEATHER REPORT COMBO: punches carried on gusts of wind; the 4th is a GUST that blasts them away Ability 1 LIGHTNING: a thundercloud forms over the nearest enemy in front and a bolt comes down on them. While it's RAINING (the server's rain, or his ultimate's) it hits harder and jumps to one more enemy nearby Ability 2 CLOUD SUIT: he wraps himself in cloud for a few seconds: every hit on him lands much softer Ability 3 CYCLONE: a whirlwind tears forward along the ground; anyone it reaches is lifted, spun and thrown Ultimate  HEAVY WEATHER: a rainbow spreads across the sky and the rain comes. Everyone near who sees it starts turning into a SNAIL: crawling slowly and hurting for a while Numbers: TuskConfig.WeatherReport. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **WeatherReport**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	WeatherReport  (ServerScriptService.SpinServer.TuskActs.WeatherReport)

	Weather Report (Part 6, Stone Ocean): the Stand WEATHER REPORT.
	Registered as "Act" 35. It controls the weather round him.
	  M1        WEATHER REPORT COMBO: punches carried on gusts of wind; the
	            4th is a GUST that blasts them away
	  Ability 1 LIGHTNING: a thundercloud forms over the nearest enemy in
	            front and a bolt comes down on them. While it's RAINING
	            (the server's rain, or his ultimate's) it hits harder and
	            jumps to one more enemy nearby
	  Ability 2 CLOUD SUIT: he wraps himself in cloud for a few seconds:
	            every hit on him lands much softer
	  Ability 3 CYCLONE: a whirlwind tears forward along the ground; anyone
	            it reaches is lifted, spun and thrown
	  Ultimate  HEAVY WEATHER: a rainbow spreads across the sky and the rain
	            comes. Everyone near who sees it starts turning into a SNAIL:
	            crawling slowly and hurting for a while
	Numbers: TuskConfig.WeatherReport. All damage goes through S.hit.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local WeatherReport = {}
local cfg = TuskConfig.WeatherReport
local ACT = 35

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

local function raining()
	return ReplicatedStorage:GetAttribute("SpinRaining") == true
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

function WeatherReport.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: LIGHTNING (stronger in the rain, and it jumps)
---------------------------------------------------------------------------
local function lightning(S, player, state, aim)
	local c = cfg.Lightning
	if not ready(S, player, state, "Lightning", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	if not target then
		S.startCooldown(player, state, "Lightning", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Lightning", Phase = "Miss", Position = (root.CFrame * CFrame.new(0, 0, -12)).Position })
		return
	end
	S.startCooldown(player, state, "Lightning", c.Cooldown, 1)
	S.lock(state, 0.3)
	local wet = raining()
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Lightning", Phase = "Cloud", Target = target, Windup = c.Windup, Rain = wet })
	task.delay(c.Windup, function()
		if state.Life ~= life or not aliveModel(target) then
			return
		end
		local mult = wet and c.RainMultiplier or 1
		local tr = target:FindFirstChild("HumanoidRootPart")
		if not tr then
			return
		end
		local struck = { target }
		S.hit(player, target, { Damage = c.Damage * mult, Stun = c.Stun, Knockback = c.Knockback, Launch = 4, Direction = Moves.flat(tr.Position - root.Position), Position = tr.Position, Source = "WeatherLightning" })
		-- In the rain it jumps to the nearest other enemy.
		local chained
		if wet then
			local char = alive(S, player)
			local best, bestD
			for _, other in ipairs(S.Hitbox.inRadius(char, tr.Position, c.ChainRange, 8)) do
				local orr = other:FindFirstChild("HumanoidRootPart")
				if other ~= target and orr and aliveModel(other) then
					local d = (orr.Position - tr.Position).Magnitude
					if not bestD or d < bestD then
						best, bestD = other, d
					end
				end
			end
			if best then
				local orr = best:FindFirstChild("HumanoidRootPart")
				if S.hit(player, best, { Damage = c.ChainDamage, Stun = c.Stun, Knockback = c.Knockback * 0.5, Direction = Moves.flat(orr.Position - tr.Position), Position = orr.Position, Source = "WeatherLightning" }) then
					chained = best
					table.insert(struck, best)
				end
			end
		end
		S.fx("Ability", { Character = alive(S, player), Act = ACT, Move = "Lightning", Phase = "Strike", Target = target, Chain = chained, Rain = wet })
	end)
end

---------------------------------------------------------------------------
-- 2: CLOUD SUIT (hits on him land softer)
---------------------------------------------------------------------------
local function cloudSuit(S, player, state)
	local c = cfg.CloudSuit
	if not ready(S, player, state, "CloudSuit", 2) then
		return
	end
	S.startCooldown(player, state, "CloudSuit", c.Cooldown, 2)
	S.lock(state, 0.2)
	local character = alive(S, player)
	local untilT = now() + c.Time
	character:SetAttribute("CloudSuitUntil", untilT)
	character:SetAttribute("CloudSuitResist", c.Resist)
	S.fx("Ability", { Character = character, Act = ACT, Move = "CloudSuit", Phase = "On", Time = c.Time })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("CloudSuitUntil") == untilT then
			character:SetAttribute("CloudSuitUntil", nil)
			character:SetAttribute("CloudSuitResist", nil)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: CYCLONE (a whirlwind along the ground)
---------------------------------------------------------------------------
local function cyclone(S, player, state, aim)
	local c = cfg.Cyclone
	if not ready(S, player, state, "Cyclone", 3) then
		return
	end
	S.startCooldown(player, state, "Cyclone", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position + dir * 3
	S.fx("Ability", { Character = character, Act = ACT, Move = "Cyclone", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if state.Life ~= life then
			return
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "Cyclone", Phase = "Go", From = from, Direction = dir, Distance = c.Distance, Time = c.Time, Radius = c.Radius })
		local caught = {}
		local steps = 8
		for k = 1, steps do
			task.delay(c.Time * k / steps, function()
				local char = alive(S, player)
				if not char or state.Life ~= life then
					return
				end
				local at = from + dir * (c.Distance * k / steps)
				for _, target in ipairs(S.Hitbox.inRadius(char, at, c.Radius, 8)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and not caught[target] then
						caught[target] = true
						if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = "WeatherCyclone" }) then
							S.fx("Ability", { Act = ACT, Move = "Cyclone", Phase = "Lift", Target = target })
						end
					end
				end
			end)
		end
	end)
end

function WeatherReport.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		lightning(S, player, state, aim)
	elseif slot == 2 then
		cloudSuit(S, player, state)
	elseif slot == 3 then
		cyclone(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- HEAVY WEATHER (ultimate): the rainbow; everyone near turns into snails
---------------------------------------------------------------------------
local rainToken -- the rain his ultimate started (so it only ends its own)

function WeatherReport.Ultimate(S, player, state)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local targets = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, u.Radius, 20)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and aliveModel(target) and S.Hitbox.lineOfSight(root.Position + Vector3.new(0, 3, 0), tr.Position, { character, target }) then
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
	S.lock(state, u.Windup + 0.3)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rainbow", Windup = u.Windup, Position = root.Position, Radius = u.Radius })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		-- The rain comes (if it isn't raining already).
		if not raining() then
			local ends = now() + u.RainTime
			local token = tostring({})
			rainToken = token
			ReplicatedStorage:SetAttribute("SpinRaining", true)
			ReplicatedStorage:SetAttribute("SpinRainEnds", ends)
			task.delay(u.RainTime, function()
				if rainToken == token and ReplicatedStorage:GetAttribute("SpinRainEnds") == ends then
					rainToken = nil
					ReplicatedStorage:SetAttribute("SpinRaining", nil)
					ReplicatedStorage:SetAttribute("SpinRainEnds", nil)
				end
			end)
		end
		local snails = {}
		for _, target in ipairs(targets) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and aliveModel(target) and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = 0, Position = tr.Position, Source = "WeatherHeavy", Unblockable = true }) then
				table.insert(snails, target)
				slow(S, target, "HeavyWeather", u.Slow, u.Time)
				target:SetAttribute("SnailUntil", now() + u.Time)
				local ticks = math.floor(u.Time / u.TickEvery)
				for k = 1, ticks do
					task.delay(k * u.TickEvery, function()
						local t2 = target.Parent and target:FindFirstChild("HumanoidRootPart")
						if t2 and aliveModel(target) then
							S.hit(player, target, { Damage = u.TickDamage, Stun = 0.05, Knockback = 0, Position = t2.Position, Source = "WeatherSnail", Unblockable = true })
						end
					end)
				end
				task.delay(u.Time, function()
					if target.Parent and (target:GetAttribute("SnailUntil") or 0) <= now() + 0.05 then
						target:SetAttribute("SnailUntil", nil)
					end
				end)
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Snails", Targets = snails, Time = u.Time })
	end)
end

function WeatherReport.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("CloudSuitUntil", nil)
		character:SetAttribute("CloudSuitResist", nil)
	end
end

function WeatherReport.Init(S) end

return WeatherReport
```
