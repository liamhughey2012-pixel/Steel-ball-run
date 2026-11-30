---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# TheHustle

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `TheHustle` (capitals matter) |

**What it does:** Paco Laburantes (Part 9) / THE HUSTLE: a muscle machine of pipes and valves that pumps his body up or squeezes it down. M1        HUSTLE PUNCHES: slow, heavy blows 1         SHRINK DOWN: he shrinks (the model is scaled down when the rig allows it): faster and takes less damage. His next hit pops him back to size with a launching uppercut 2         PUMP UP: swollen muscles: armored for a moment, and his hits land harder with more knockback for a few seconds (CombatAdapter reads HustleDamage / HustleKnockback) 3         HUSTLE RUSH: a shoulder charge that bulldozes through a line Ultimate  THE HUSTLE: he swells huge and slams the ground; a shockwave launches everyone round him, then he shrinks back to size Numbers: TuskConfig.TheHustle. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **TheHustle**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActs.TheHustle  (ServerScriptService.SpinServer.TuskActs.TheHustle)

	Paco Laburantes (Part 9) / THE HUSTLE: a muscle machine of pipes and
	valves that pumps his body up or squeezes it down.
	  M1        HUSTLE PUNCHES: slow, heavy blows
	  1         SHRINK DOWN: he shrinks (the model is scaled down when the
	            rig allows it): faster and takes less damage. His next hit
	            pops him back to size with a launching uppercut
	  2         PUMP UP: swollen muscles: armored for a moment, and his hits
	            land harder with more knockback for a few seconds
	            (CombatAdapter reads HustleDamage / HustleKnockback)
	  3         HUSTLE RUSH: a shoulder charge that bulldozes through a line
	  Ultimate  THE HUSTLE: he swells huge and slams the ground; a shockwave
	            launches everyone round him, then he shrinks back to size
	Numbers: TuskConfig.TheHustle. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local TheHustle = {}
local cfg = TuskConfig.TheHustle
local ACT = 48

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function TheHustle.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- Size: Model:ScaleTo relative to his own scale (saved the first time), in
-- a pcall (a rig that can't be scaled just keeps its size: the speed, the
-- resistance and the client's visuals still sell it). Growing lifts him so
-- his feet don't end up under the floor.
---------------------------------------------------------------------------
local function setSize(character, factor)
	local base = character:GetAttribute("HustleBaseScale")
	if not base then
		local ok, s = pcall(function()
			return character:GetScale()
		end)
		base = (ok and type(s) == "number") and s or 1
		character:SetAttribute("HustleBaseScale", base)
	end
	local old = character:GetAttribute("HustleSize") or 1
	pcall(function()
		character:ScaleTo(base * factor)
		if factor > old then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				character:PivotTo(root.CFrame + Vector3.new(0, (factor - old) * 3, 0))
			end
		end
	end)
	if factor == 1 then
		character:SetAttribute("HustleSize", nil)
		character:SetAttribute("HustleBaseScale", nil)
	else
		character:SetAttribute("HustleSize", factor)
	end
end

local function unshrink(S, character)
	if not character:GetAttribute("HustleShrunkUntil") then
		return false
	end
	character:SetAttribute("HustleShrunkUntil", nil)
	character:SetAttribute("HustleResistUntil", nil)
	character:SetAttribute("HustleResist", nil)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HustleShrink", nil)
	end
	setSize(character, character:GetAttribute("HustlePumpToken") and cfg.PumpUp.Scale or 1)
	return true
end

---------------------------------------------------------------------------
-- 1: SHRINK DOWN
---------------------------------------------------------------------------
local function shrinkDown(S, player, state)
	local c = cfg.ShrinkDown
	if not ready(S, player, state, "ShrinkDown", 1) then
		return
	end
	local character, humanoid = alive(S, player)
	if character:GetAttribute("HustleUltimate") then
		return
	end
	S.startCooldown(player, state, "ShrinkDown", c.Cooldown, 1)
	S.lock(state, 0.25)
	local until_ = now() + c.Time
	character:SetAttribute("HustleShrunkUntil", until_)
	character:SetAttribute("HustleResistUntil", until_)
	character:SetAttribute("HustleResist", c.Resist)
	S.Adapter.setMoveModifier(humanoid, "HustleShrink", c.Speed)
	setSize(character, c.Scale)
	S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Shrink", Time = c.Time, Scale = c.Scale })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("HustleShrunkUntil") == until_ then
			unshrink(S, character)
			S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Grow" })
		end
	end)
end

---------------------------------------------------------------------------
-- 2: PUMP UP
---------------------------------------------------------------------------
local function pumpUp(S, player, state)
	local c = cfg.PumpUp
	if not ready(S, player, state, "PumpUp", 2) then
		return
	end
	local character = alive(S, player)
	if character:GetAttribute("HustleUltimate") then
		return
	end
	S.startCooldown(player, state, "PumpUp", c.Cooldown, 2)
	S.lock(state, 0.35)
	unshrink(S, character)
	local token = tostring({})
	local t = now()
	character:SetAttribute("HustlePumpToken", token)
	character:SetAttribute("HustleDamageUntil", t + c.Time)
	character:SetAttribute("HustleDamage", c.Damage)
	character:SetAttribute("HustleKnockback", c.Knockback)
	character:SetAttribute("Armored", true)
	setSize(character, c.Scale)
	S.fx("Ability", { Character = character, Act = ACT, Move = "PumpUp", Phase = "Pump", Time = c.Time, ArmorTime = c.ArmorTime })
	task.delay(c.ArmorTime, function()
		if character.Parent and character:GetAttribute("HustlePumpToken") == token and not character:GetAttribute("HustleUltimate") then
			character:SetAttribute("Armored", nil)
		end
	end)
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("HustlePumpToken") == token then
			character:SetAttribute("HustlePumpToken", nil)
			character:SetAttribute("HustleDamageUntil", nil)
			character:SetAttribute("HustleDamage", nil)
			character:SetAttribute("HustleKnockback", nil)
			if not character:GetAttribute("HustleUltimate") and not character:GetAttribute("HustleShrunkUntil") then
				setSize(character, 1)
			end
			S.fx("Ability", { Character = character, Act = ACT, Move = "PumpUp", Phase = "Deflate" })
		end
	end)
end

---------------------------------------------------------------------------
-- 3: HUSTLE RUSH
---------------------------------------------------------------------------
local function hustleRush(S, player, state, aim)
	local c = cfg.HustleRush
	if not ready(S, player, state, "HustleRush", 3) then
		return
	end
	S.startCooldown(player, state, "HustleRush", c.Cooldown, 3)
	S.lock(state, c.Windup + c.Time + 0.15)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "HustleRush", Phase = "Brace", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		local to = Moves.safeStep(char, r, dir, c.Distance) or from
		S.fx("Ability", { Character = char, Act = ACT, Move = "HustleRush", Phase = "Charge", From = from, To = to, Direction = dir, Time = c.Time })
		local hitList = {}
		for k = 1, c.Steps do
			task.delay(c.Time * k / c.Steps, function()
				local ch, _, rr = alive(S, player)
				if ch ~= char or not rr then
					return
				end
				local a = from:Lerp(to, (k - 1) / c.Steps)
				local b = from:Lerp(to, k / c.Steps)
				ch:PivotTo(CFrame.lookAt(b, b + dir))
				rr.AssemblyLinearVelocity = Vector3.new()
				local mid = (a + b) / 2 + dir * 1.5
				for _, target in ipairs(S.Hitbox.inBox(ch, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 4), 8)) do
					if not hitList[target] then
						hitList[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						-- Bulldozed: thrown forward and off to the side of the line.
						local side = tr and Moves.flat(tr.Position - b) or dir
						local push = Moves.flat(dir * 2 + Vector3.new(-dir.Z, 0, dir.X) * (side:Dot(Vector3.new(-dir.Z, 0, dir.X)) >= 0 and 1 or -1))
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = push, Position = tr and tr.Position or mid, Source = "HustleRush" })
					end
				end
			end)
		end
	end)
end

function TheHustle.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		shrinkDown(S, player, state)
	elseif slot == 2 then
		pumpUp(S, player, state)
	elseif slot == 3 then
		hustleRush(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- THE HUSTLE (ultimate)
---------------------------------------------------------------------------
function TheHustle.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + u.Recover + 0.2)
	unshrink(S, character)
	character:SetAttribute("Armored", true)
	character:SetAttribute("HustleUltimate", true)
	setSize(character, u.Scale)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Swell", Windup = u.Windup, Scale = u.Scale, Radius = u.Radius })
	task.delay(u.Windup, function()
		if state.Life ~= life then
			return
		end
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		local ground = Moves.groundBelow(r.Position, { char })
		local launched = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Unblockable = true, Source = "HustleSlam" }) then
				table.insert(launched, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Slam", Position = ground, Radius = u.Radius, Targets = launched })
	end)
	task.delay(u.Windup + u.Recover, function()
		if character.Parent then
			character:SetAttribute("HustleUltimate", nil)
			character:SetAttribute("Armored", nil)
			setSize(character, character:GetAttribute("HustlePumpToken") and cfg.PumpUp.Scale or 1)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Shrink" })
	end)
end

-- SHRINK DOWN's pop: his next landed hit while small puts him back to size
-- with a launching uppercut on whoever he hit.
local started = false
function TheHustle.Init(S)
	if started or not S.Adapter or not S.Adapter.on then
		return
	end
	started = true
	S.Adapter.on("Hit", function(attacker, target, _, info)
		if not attacker or not target or (info and info.Source == "HustlePop") then
			return
		end
		local character = attacker.Character
		if not character or (character:GetAttribute("HustleShrunkUntil") or 0) < now() then
			return
		end
		local c = cfg.ShrinkDown
		unshrink(S, character)
		local root = character:FindFirstChild("HumanoidRootPart")
		local tr = target:FindFirstChild("HumanoidRootPart")
		local dir = (root and tr) and Moves.flat(tr.Position - root.Position) or Vector3.new(0, 0, -1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Pop", Target = target })
		S.hit(attacker, target, { Damage = c.PopDamage, Stun = c.PopStun, Knockback = c.PopKnockback, Launch = c.PopLaunch, Direction = dir, Position = tr and tr.Position, Source = "HustlePop" })
	end)
end

function TheHustle.Cleanup(S, player, state)
	local character = state.Character
	if not character then
		return
	end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HustleShrink", nil)
	end
	for _, k in ipairs({ "HustleShrunkUntil", "HustleResistUntil", "HustleResist", "HustlePumpToken", "HustleDamageUntil", "HustleDamage", "HustleKnockback", "HustleUltimate", "Armored" }) do
		character:SetAttribute(k, nil)
	end
	if character:GetAttribute("HustleSize") then
		setSize(character, 1)
	end
end

return TheHustle
```
