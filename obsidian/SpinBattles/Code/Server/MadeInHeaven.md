---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# MadeInHeaven

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `MadeInHeaven` (capitals matter) |

**What it does:** MADE IN HEAVEN: what C-Moon becomes when Enrico Pucci says the fourteen words at his gravity point (HeavenService). Registered as "Act" 38; back to Whitesnake (Act 36) when he goes down. It ACCELERATES TIME: for him everything happens faster and faster. Passive   ACCELERATED TIME: he's always faster than everyone M1        MADE IN HEAVEN COMBO: a blur of quick strikes Ability 1 SPEED BLITZ: he streaks far ahead in an instant; everyone on the line is hit Ability 2 ACCELERATED KNIVES: a fan of knives that speed up as they fly, all into the nearest enemy in front Ability 3 TIME ACCELERATION: for a few seconds time runs even faster for him: much faster, and his combo comes twice as quick Ultimate  UNIVERSE RESET: time races to the end of the universe (a cutscene for him; the sun streaks across the sky for everyone near) and everyone near is struck at the reset Numbers: TuskConfig.MadeInHeaven. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **MadeInHeaven**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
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

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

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
```
