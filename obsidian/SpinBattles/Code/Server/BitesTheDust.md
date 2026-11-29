---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# BitesTheDust

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `BitesTheDust` (capitals matter) |

**What it does:** KILLER QUEEN: BITES THE DUST. What the Requiem Arrow makes of Kira's Killer Queen (Act 40; back to Killer Queen, Act 26, when he goes down). The third bomb: time itself loops for his sake. M1        KILLER QUEEN COMBO (Kira's) Ability 1 FIRST BOMB (Kira's: touch them, press again to detonate) Ability 2 BITES THE DUST: a tiny Killer Queen hides in the eye of the nearest enemy (range 35). For a while, if THEY hit Kira, the bomb goes off in them, unblockable, and what they did to him never happened (his health comes back). Left alone, it goes off on its own, smaller Ability 3 STRAY CAT AIR BOMBS (Kira's) Ultimate  ANOTHER ONE BITES THE DUST: the clock starts. For 5 s everyone near is caught in the loop; then time rewinds for everyone but Kira: they're thrown back to where they stood, and every hit Kira landed on them in the loop lands AGAIN ("fate repeats"), unblockable Numbers: TuskConfig.BitesTheDust. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BitesTheDust**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BitesTheDust  (ServerScriptService.SpinServer.TuskActs.BitesTheDust)

	KILLER QUEEN: BITES THE DUST. What the Requiem Arrow makes of Kira's
	Killer Queen (Act 40; back to Killer Queen, Act 26, when he goes down).
	The third bomb: time itself loops for his sake.
	  M1        KILLER QUEEN COMBO (Kira's)
	  Ability 1 FIRST BOMB (Kira's: touch them, press again to detonate)
	  Ability 2 BITES THE DUST: a tiny Killer Queen hides in the eye of the
	            nearest enemy (range 35). For a while, if THEY hit Kira, the
	            bomb goes off in them, unblockable, and what they did to him
	            never happened (his health comes back). Left alone, it goes
	            off on its own, smaller
	  Ability 3 STRAY CAT AIR BOMBS (Kira's)
	  Ultimate  ANOTHER ONE BITES THE DUST: the clock starts. For 5 s
	            everyone near is caught in the loop; then time rewinds for
	            everyone but Kira: they're thrown back to where they stood,
	            and every hit Kira landed on them in the loop lands AGAIN
	            ("fate repeats"), unblockable
	Numbers: TuskConfig.BitesTheDust. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)
local Kira = require(script.Parent.Kira)

local BTD = {}
local cfg = TuskConfig.BitesTheDust
local ACT = 40

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

function BTD.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, TuskConfig.Kira.M1, ACT)
end

---------------------------------------------------------------------------
-- 2: BITES THE DUST (the bomb in their eye)
---------------------------------------------------------------------------
local planted = setmetatable({}, { __mode = "k" }) -- [kira character] = { Target, Token, Until, Player, State }

local function detonate(S, kiraChar, plant, triggered, undo)
	if planted[kiraChar] ~= plant then
		return
	end
	planted[kiraChar] = nil
	local target = plant.Target
	if target.Parent then
		target:SetAttribute("BitesTheDustBomb", nil)
	end
	local tr = target:FindFirstChild("HumanoidRootPart")
	local c = cfg.Plant
	if tr and aliveModel(target) then
		S.hit(plant.Player, target, {
			Damage = triggered and c.TriggerDamage or c.ExpireDamage, Stun = triggered and c.TriggerStun or c.ExpireStun,
			Knockback = c.Knockback, Launch = c.Launch, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Unblockable = true, Source = "BitesTheDust",
		})
	end
	-- What they did to him never happened.
	if triggered and undo and undo > 0 then
		local hum = kiraChar:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum.Health = math.min(hum.MaxHealth, hum.Health + undo)
		end
	end
	S.fx("Ability", { Character = kiraChar, Act = ACT, Move = "BitesTheDust", Phase = triggered and "Trigger" or "Expire", Target = target, Position = tr and tr.Position, Undo = triggered and undo or nil })
end

local function plantBomb(S, player, state, aim)
	local c = cfg.Plant
	if not ready(S, player, state, "BitesTheDust", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "BitesTheDust", c.MissCooldown, 2)
		S.fx("Ability", { Character = character, Act = ACT, Move = "BitesTheDust", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "BitesTheDust", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.1)
	-- (one at a time: an old one goes off now)
	local old = planted[character]
	if old then
		detonate(S, character, old, false)
	end
	local plant = { Target = target, Until = now() + c.Time, Player = player, State = state }
	planted[character] = plant
	target:SetAttribute("BitesTheDustBomb", character.Name)
	S.fx("Ability", { Character = character, Act = ACT, Move = "BitesTheDust", Phase = "Plant", Target = target, Time = c.Time })
	task.delay(c.Time, function()
		detonate(S, character, plant, false)
	end)
end

---------------------------------------------------------------------------
-- ANOTHER ONE BITES THE DUST (ultimate): the loop
---------------------------------------------------------------------------
local loops = setmetatable({}, { __mode = "k" }) -- [kira character] = { Snap = {[target] = CFrame}, Fate = {[target] = damage}, Player }

function BTD.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	S.lock(state, u.Windup + 0.2)
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true) -- (untouchable while the cutscene plays)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
			character:SetAttribute(iframes, nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		local char, _, r = alive(S, player)
		-- Everyone near is caught in the loop: remember where they stand.
		local loop = { Snap = {}, Fate = {}, Player = player, Center = r.Position }
		local caught = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Range, 30)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and aliveModel(target) then
				loop.Snap[target] = tr.CFrame
				table.insert(caught, target)
				target:SetAttribute("BitesTheDustLoop", true)
			end
		end
		loops[char] = loop
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Loop", Position = r.Position, Range = u.Range, Caught = caught, Time = u.LoopTime })
		task.delay(u.LoopTime, function()
			if loops[char] ~= loop then
				return
			end
			loops[char] = nil
			local back, repeats = {}, {}
			for target, cf in pairs(loop.Snap) do
				if target.Parent then
					target:SetAttribute("BitesTheDustLoop", nil)
				end
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and aliveModel(target) then
					local from = tr.Position
					target:PivotTo(cf)
					table.insert(back, { Target = target, From = from, To = cf.Position })
					-- Fate repeats: every hit he landed in the loop lands again.
					local fate = math.min(loop.Fate[target] or 0, u.MaxRepeat)
					if fate > 0 then
						S.hit(player, target, { Damage = fate, Stun = u.RepeatStun, Knockback = u.RepeatKnockback, Launch = u.RepeatLaunch, Direction = Vector3.new(0, 1, 0), Position = cf.Position, Unblockable = true, Source = "BitesTheDustLoop" })
						table.insert(repeats, { Target = target, Damage = fate, Position = cf.Position })
					end
				end
			end
			S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Rewind", Position = loop.Center, Back = back, Repeats = repeats })
		end)
	end)
end

function BTD.Ability(S, player, state, slot, phase, aim)
	if slot == 1 then
		Kira.Ability(S, player, state, 1, phase, aim) -- FIRST BOMB
	elseif slot == 3 then
		Kira.Ability(S, player, state, 3, phase, aim) -- STRAY CAT
	elseif slot == 2 and phase == "Press" then
		plantBomb(S, player, state, aim)
	end
end

function BTD.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		local plant = planted[character]
		if plant then
			planted[character] = nil
			if plant.Target.Parent then
				plant.Target:SetAttribute("BitesTheDustBomb", nil)
			end
		end
		local loop = loops[character]
		if loop then
			loops[character] = nil
			for target in pairs(loop.Snap) do
				if target.Parent then
					target:SetAttribute("BitesTheDustLoop", nil)
				end
			end
		end
	end
	if Kira.Cleanup then
		Kira.Cleanup(S, player, state)
	end
end

-- Hits: the bomb in their eye goes off if they hit Kira; hits in the loop are fate.
local started = false
function BTD.Init(S)
	if started or not (S.Adapter and S.Adapter.on) then
		return
	end
	started = true
	S.Adapter.on("Hit", function(attacker, target, damage)
		if typeof(target) ~= "Instance" then
			return
		end
		local attackerChar = attacker and attacker.Character
		-- Someone with the bomb in their eye hit Kira?
		local plant = planted[target]
		if plant and attackerChar == plant.Target then
			detonate(S, target, plant, true, damage)
		end
		-- Kira landing a hit on someone caught in his loop: remember it.
		if attackerChar then
			local loop = loops[attackerChar]
			if loop and loop.Snap[target] then
				loop.Fate[target] = (loop.Fate[target] or 0) + (damage or 0)
			end
		end
	end)
end

return BTD
```
