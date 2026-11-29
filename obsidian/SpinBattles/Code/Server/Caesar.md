---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# Caesar

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `Caesar` (capitals matter) |

**What it does:** CAESAR ANTONIO ZEPPELI (Part 2: Battle Tendency). No Stand: HAMON through soap bubbles, out of the soap in his gloves. Registered as 44. M1        HAMON COMBO: quick Hamon jabs; the 4th is a Hamon kick that sends them flying Ability 1 BUBBLE LAUNCHER: a fan of five Hamon bubbles; each one that touches someone pops with a Hamon shock Ability 2 BUBBLE CUTTER: two spinning bubble discs rip forward in a line, cutting through everyone in the way Ability 3 BUBBLE BARRIER: a ring of bubbles hangs round him for a while; anyone who comes close pops one (a shock and a stun) Ultimate  BUBBLE LENS: the bubbles line up into a lens, focus the sunlight and fire it in a beam. Double damage on Pillar Men (Kars) and vampires (DIO); the Ultimate Lifeform just shrugs most of it off. Numbers: TuskConfig.Caesar. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **Caesar**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	Caesar  (ServerScriptService.SpinServer.TuskActs.Caesar)

	CAESAR ANTONIO ZEPPELI (Part 2: Battle Tendency). No Stand: HAMON
	through soap bubbles, out of the soap in his gloves. Registered as 44.
	  M1        HAMON COMBO: quick Hamon jabs; the 4th is a Hamon kick
	            that sends them flying
	  Ability 1 BUBBLE LAUNCHER: a fan of five Hamon bubbles; each one
	            that touches someone pops with a Hamon shock
	  Ability 2 BUBBLE CUTTER: two spinning bubble discs rip forward in a
	            line, cutting through everyone in the way
	  Ability 3 BUBBLE BARRIER: a ring of bubbles hangs round him for a
	            while; anyone who comes close pops one (a shock and a stun)
	  Ultimate  BUBBLE LENS: the bubbles line up into a lens, focus the
	            sunlight and fire it in a beam. Double damage on Pillar Men
	            (Kars) and vampires (DIO); the Ultimate Lifeform just shrugs
	            most of it off.
	Numbers: TuskConfig.Caesar. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local Caesar = {}
local cfg = TuskConfig.Caesar
local ACT = 44

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

-- Sunlight hurts the undead more (and the Ultimate Lifeform hardly at all).
local function sunFactor(S, target)
	local states = S.States or {}
	for _, st in pairs(states) do
		if st.Character == target then
			if st.Act == 42 then
				return cfg.Ultimate.LifeformFactor or 0.25
			elseif st.Act == 41 or st.Act == 21 or st.Act == 39 then
				return cfg.Ultimate.UndeadFactor or 2
			end
			return 1
		end
	end
	if target:GetAttribute("RaidBossLook") == "VampireDio" or target.Name == "Zombie" then
		return cfg.Ultimate.UndeadFactor or 2
	end
	return 1
end
Caesar.sunFactor = sunFactor

function Caesar.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: BUBBLE LAUNCHER
---------------------------------------------------------------------------
local function bubbleLauncher(S, player, state, aim)
	local c = cfg.BubbleLauncher
	if not ready(S, player, state, "BubbleLauncher", 1) then
		return
	end
	S.startCooldown(player, state, "BubbleLauncher", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleLauncher", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local hitOnce = {}
		for k = 1, c.Count do
			local spread = (k - (c.Count + 1) / 2) * math.rad(c.Spread)
			local d = (CFrame.Angles(0, spread, 0) * CFrame.lookAt(Vector3.new(), dir)).LookVector
			S.Projectiles.fire(player, {
				Kind = "CaesarBubble",
				Origin = S.origin(char, r, Moves.HAND),
				Direction = d,
				Speed = c.Speed,
				Radius = c.Radius,
				Range = c.Range,
				Visual = { Style = "Launcher", Act = ACT },
				OnHit = function(target, position)
					-- (Each bubble pops on its own; one target takes at most two.)
					hitOnce[target] = (hitOnce[target] or 0) + 1
					if hitOnce[target] <= (c.MaxPerTarget or 2) then
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = d, Position = position, Source = "CaesarBubble" })
					end
				end,
			})
		end
	end)
end

---------------------------------------------------------------------------
-- 2: BUBBLE CUTTER
---------------------------------------------------------------------------
local function bubbleCutter(S, player, state, aim)
	local c = cfg.BubbleCutter
	if not ready(S, player, state, "BubbleCutter", 2) then
		return
	end
	S.startCooldown(player, state, "BubbleCutter", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.3)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleCutter", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		S.fx("Ability", { Character = char, Act = ACT, Move = "BubbleCutter", Phase = "Fire", From = from, Direction = dir, Range = c.Range, Speed = c.Speed })
		-- The discs travel down the line; whoever's in it is cut as they pass.
		local cut = {}
		local steps = 6
		for k = 1, steps do
			task.delay((c.Range / c.Speed) * (k - 1) / steps, function()
				local a = from + dir * (c.Range * (k - 1) / steps)
				local b = from + dir * (c.Range * k / steps)
				local mid = (a + b) / 2
				for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 1), 8)) do
					if not cut[target] then
						cut[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr and tr.Position or mid, Source = "CaesarCutter" })
					end
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: BUBBLE BARRIER
---------------------------------------------------------------------------
local function bubbleBarrier(S, player, state)
	local c = cfg.BubbleBarrier
	if not ready(S, player, state, "BubbleBarrier", 3) then
		return
	end
	S.startCooldown(player, state, "BubbleBarrier", c.Cooldown, 3)
	S.lock(state, 0.3)
	local character = alive(S, player)
	local life = state.Life
	local token = tostring({})
	character:SetAttribute("CaesarBarrier", token)
	local left = c.Bubbles
	character:SetAttribute("CaesarBarrierLeft", left)
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Up", Count = c.Bubbles, Radius = c.Radius, Time = c.Time })
	local popped = {}
	local ticks = math.floor(c.Time / c.Tick)
	for k = 1, ticks do
		task.delay(k * c.Tick, function()
			if state.Life ~= life or character:GetAttribute("CaesarBarrier") ~= token or left <= 0 then
				return
			end
			local _, _, r = alive(S, player)
			if not r then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(character, r.Position, c.Radius + 1.5, 8)) do
				if left > 0 and (popped[target] or 0) < os.clock() then
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = "CaesarBarrier" }) then
						left = left - 1
						popped[target] = os.clock() + c.PerTargetGap
						character:SetAttribute("CaesarBarrierLeft", left)
						S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Pop", Position = tr.Position, Left = left })
					end
				end
			end
		end)
	end
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("CaesarBarrier") == token then
			character:SetAttribute("CaesarBarrier", nil)
			character:SetAttribute("CaesarBarrierLeft", nil)
			S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Down" })
		end
	end)
end

function Caesar.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		bubbleLauncher(S, player, state, aim)
	elseif slot == 2 then
		bubbleCutter(S, player, state, aim)
	elseif slot == 3 then
		bubbleBarrier(S, player, state)
	end
end

---------------------------------------------------------------------------
-- BUBBLE LENS (ultimate)
---------------------------------------------------------------------------
function Caesar.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	S.lock(state, u.Windup + 0.5)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Lens", Windup = u.Windup, Direction = dir })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		local char, _, r = alive(S, player)
		local from = r.Position + Vector3.new(0, 1.5, 0)
		local mid = from + dir * (u.Range / 2)
		local hits = {}
		for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(u.Width, 8, u.Range), 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local f = sunFactor(S, target)
				if S.hit(player, target, { Damage = u.Damage * f, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr.Position, Unblockable = true, Source = "CaesarLens" }) then
					table.insert(hits, { Target = target, Factor = f })
				end
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Beam", From = from, Direction = dir, Range = u.Range, Width = u.Width, Hits = hits })
	end)
end

function Caesar.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("CaesarBarrier", nil)
		character:SetAttribute("CaesarBarrierLeft", nil)
	end
end

return Caesar
```
