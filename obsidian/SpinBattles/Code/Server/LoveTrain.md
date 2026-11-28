---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# LoveTrain

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `LoveTrain` (capitals matter) |

**What it does:** D4C -LOVE TRAIN-: what D4C becomes when Funny Valentine holds the COMPLETE Saint's Corpse (Act 33, Character "Valentine"; back to D4C, Act 13, the moment he doesn't: the corpse scatters, or he goes down). He stands in a gap of light where misfortune can't reach him: it goes somewhere else, to someone else. Passive   THE GAP OF LIGHT: he only takes part of every hit (LoveTrain.Passive.Keep); the rest of the misfortune lands on the nearest other enemy instead M1        LOVE TRAIN COMBO: D4C's chops with light behind them; the 4th is a blow of light that launches Ability 1 LIGHT RAIL: he glides forward inside the wall of light (nothing can touch him); everyone he passes through is struck by misfortune Ability 2 MISFORTUNE TRANSFER: everything he's been hit for lately (even the part that reached him) lands on the nearest enemy in front, all at once, and he gets that much health back Ability 3 DIMENSION HOP: LOVE TRAIN: the light wraps him like a flag and he's gone (nothing can touch him), then out of the next world right behind the nearest enemy in front, D4C striking three times (the last launches) Marks     MISFORTUNE: whoever he strikes is marked for a while: they take more damage from everyone, the misfortune he sheds seeks them out first, Misfortune Transfer hits them harder, and the ultimate's end strikes every marked enemy around Ultimate  LOVE TRAIN: THE CHOSEN ONE: a volley of five spears of light, then for a while nothing reaches him at all (every hit, every stun, all of it goes elsewhere), he moves faster, and the light pulses misfortune into everyone near; it ends in a burst of light The switch (13 <-> 33) is watched here (Init): CorpseComplete. Numbers: TuskConfig.LoveTrain. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **LoveTrain**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	LoveTrain  (ServerScriptService.SpinServer.TuskActs.LoveTrain)

	D4C -LOVE TRAIN-: what D4C becomes when Funny Valentine holds the
	COMPLETE Saint's Corpse (Act 33, Character "Valentine"; back to D4C, Act
	13, the moment he doesn't: the corpse scatters, or he goes down). He
	stands in a gap of light where misfortune can't reach him: it goes
	somewhere else, to someone else.
	  Passive   THE GAP OF LIGHT: he only takes part of every hit
	            (LoveTrain.Passive.Keep); the rest of the misfortune lands on
	            the nearest other enemy instead
	  M1        LOVE TRAIN COMBO: D4C's chops with light behind them; the 4th
	            is a blow of light that launches
	  Ability 1 LIGHT RAIL: he glides forward inside the wall of light
	            (nothing can touch him); everyone he passes through is struck
	            by misfortune
	  Ability 2 MISFORTUNE TRANSFER: everything he's been hit for lately
	            (even the part that reached him) lands on the nearest enemy in
	            front, all at once, and he gets that much health back
	  Ability 3 DIMENSION HOP: LOVE TRAIN: the light wraps him like a flag and
	            he's gone (nothing can touch him), then out of the next world
	            right behind the nearest enemy in front, D4C striking three
	            times (the last launches)
	  Marks     MISFORTUNE: whoever he strikes is marked for a while: they
	            take more damage from everyone, the misfortune he sheds seeks
	            them out first, Misfortune Transfer hits them harder, and
	            the ultimate's end strikes every marked enemy around
	  Ultimate  LOVE TRAIN: THE CHOSEN ONE: a volley of five spears of light,
	            then for a while nothing reaches him
	            at all (every hit, every stun, all of it goes elsewhere), he
	            moves faster, and the light pulses misfortune into everyone
	            near; it ends in a burst of light
	The switch (13 <-> 33) is watched here (Init): CorpseComplete.
	Numbers: TuskConfig.LoveTrain. All damage goes through S.hit.
]]

local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local Moves = require(script.Parent.Parent.TuskMoves)

local LoveTrain = {}
local cfg = TuskConfig.LoveTrain
local ACT = 33
local D4C = 13
local MISFORTUNE = "LoveTrainMisfortune"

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

-- The nearest enemy to `pos` (not `exclude`), within `range`.
local function nearestOther(S, character, pos, range, exclude)
	local best, bestD
	for _, target in ipairs(S.Hitbox.inRadius(character, pos, range, 30)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and target ~= exclude and aliveModel(target) then
			local d = (tr.Position - pos).Magnitude
			if not bestD or d < bestD then
				best, bestD = target, d
			end
		end
	end
	return best
end

-- MISFORTUNE MARKS: whoever Love Train strikes is marked for a while: they
-- take more damage from everyone (CombatAdapter reads "MisfortuneUntil"),
-- the shed misfortune seeks them out, and the ultimate's end strikes them.
local function mark(target)
	local untilT = now() + cfg.Marks.Time
	if (target:GetAttribute("MisfortuneUntil") or 0) < untilT then
		target:SetAttribute("MisfortuneUntil", untilT)
		target:SetAttribute("MisfortuneMultiplier", cfg.Marks.DamageTaken)
	end
end

local function marked(target)
	return (target:GetAttribute("MisfortuneUntil") or 0) > now()
end

-- The nearest MARKED enemy within `range` (not `exclude`).
local function nearestMarked(S, character, pos, range, exclude)
	local best, bestD
	for _, target in ipairs(S.Hitbox.inRadius(character, pos, range, 40)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and target ~= exclude and aliveModel(target) and marked(target) then
			local d = (tr.Position - pos).Magnitude
			if not bestD or d < bestD then
				best, bestD = target, d
			end
		end
	end
	return best
end

-- What he's been hit for lately: { { T, Damage } }, per character.
local recent = setmetatable({}, { __mode = "k" })
local function recentDamage(character, window)
	local list = recent[character]
	if not list then
		return 0
	end
	local total, cutoff, keep = 0, now() - window, {}
	for _, e in ipairs(list) do
		if e.T >= cutoff then
			total = total + e.Damage
			table.insert(keep, e)
		end
	end
	recent[character] = keep
	return total
end

function LoveTrain.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: LIGHT RAIL
---------------------------------------------------------------------------
local function lightRail(S, player, state, aim)
	local c = cfg.Rail
	if not ready(S, player, state, "Rail", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local to = Moves.safeStep(character, root, dir, c.Distance)
	if not to then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "Rail", c.Cooldown, 1)
	S.lock(state, c.Time + 0.1)
	local from = root.Position
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Rail", Phase = "Glide", From = from, To = to, Time = c.Time })
	local life = state.Life
	local steps = 6
	local struck = {}
	for k = 1, steps do
		task.delay(c.Time * k / steps, function()
			if state.Life ~= life or not character.Parent then
				return
			end
			local p = from:Lerp(to, k / steps)
			character:PivotTo(CFrame.lookAt(p, p + dir))
			for _, target in ipairs(S.Hitbox.inRadius(character, p, c.Width, 8)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and not struck[target] then
					struck[target] = true
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = MISFORTUNE })
				end
			end
			if k == steps then
				character:SetAttribute(iframes, nil)
				local hits = {}
				for t in pairs(struck) do
					table.insert(hits, t)
				end
				S.fx("Ability", { Character = character, Act = ACT, Move = "Rail", Phase = "Arrive", Position = p, Targets = hits })
			end
		end)
	end
	task.delay(c.Time + 0.3, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
		end
	end)
end

---------------------------------------------------------------------------
-- 2: MISFORTUNE TRANSFER
---------------------------------------------------------------------------
local function transfer(S, player, state, aim)
	local c = cfg.Transfer
	if not ready(S, player, state, "Transfer", 2) then
		return
	end
	local character, humanoid, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	if not target then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	S.startCooldown(player, state, "Transfer", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local life = state.Life
	local stored = math.clamp(recentDamage(character, c.Window), c.MinDamage, c.MaxDamage)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Transfer", Phase = "Gather", Target = target, Windup = c.Windup, Amount = stored })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) or not aliveModel(target) then
			return
		end
		local tr = target:FindFirstChild("HumanoidRootPart")
		if not tr then
			return
		end
		if marked(target) then
			stored = stored * (cfg.Marks.TransferBonus or 1)
		end
		local landed = S.hit(player, target, { Damage = stored, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(tr.Position - root.Position), Position = tr.Position, Source = MISFORTUNE, Unblockable = true })
		if landed then
			recent[character] = {}
			if humanoid.Parent and humanoid.Health > 0 then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + stored * c.HealShare)
			end
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "Transfer", Phase = "Land", Target = target, Amount = stored, Hit = landed })
	end)
end

---------------------------------------------------------------------------
-- LIGHT SPEARS (the ultimate opens with a volley of them)
---------------------------------------------------------------------------
local function fireSpears(S, player, char, r, look)
	local c = cfg.Spears
	local lines = {}
	local struck = {} -- (each enemy is struck by one spear only)
	for k = 1, c.Count do
		local ang = math.rad(-c.Spread / 2 + c.Spread * (k - 1) / math.max(1, c.Count - 1))
		local cs, sn = math.cos(ang), math.sin(ang)
		local dir = Vector3.new(look.X * cs - look.Z * sn, 0, look.X * sn + look.Z * cs)
		local from = r.Position + Vector3.new(0, 0.5, 0)
		-- The first enemy along this line.
		local best, bestAlong
		for _, target in ipairs(S.Hitbox.inRadius(char, from + dir * c.Range / 2, c.Range / 2 + 2, 20)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and not struck[target] then
				local off = tr.Position - from
				local along = off:Dot(dir)
				if along > 0 and along <= c.Range and (off - dir * along).Magnitude <= c.Width and (not bestAlong or along < bestAlong) then
					best, bestAlong = target, along
				end
			end
		end
		local endAt = from + dir * (bestAlong or c.Range)
		if best then
			struck[best] = true
			local tr = best:FindFirstChild("HumanoidRootPart")
			S.hit(player, best, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = MISFORTUNE })
		end
		table.insert(lines, { From = from, To = endAt, Hit = best ~= nil })
	end
	S.fx("Ability", { Character = char, Act = ACT, Move = "Spears", Phase = "Fire", Lines = lines })
end

---------------------------------------------------------------------------
-- 3: DIMENSION HOP: LOVE TRAIN
---------------------------------------------------------------------------
local function dimensionHop(S, player, state, aim)
	local c = cfg.Hop
	if not ready(S, player, state, "Hop", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	S.startCooldown(player, state, "Hop", c.Cooldown, 3)
	S.lock(state, c.Wrap + c.Hits * c.Gap + 0.2)
	local life = state.Life
	local iframes = S.Adapter.Settings.IFrameAttribute
	local from = root.Position
	character:SetAttribute(iframes, true)
	-- The light wraps him like a flag; he's gone into the next world.
	S.fx("Ability", { Character = character, Act = ACT, Move = "Hop", Phase = "Wrap", Position = from, Wrap = c.Wrap })
	task.delay(c.Wrap, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
		end
		if not S.stillValid(player, state, life) or not aliveModel(target) or not tr.Parent then
			return
		end
		-- ...and out of it right behind them.
		local back = -tr.CFrame.LookVector
		back = Vector3.new(back.X, 0, back.Z)
		back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
		local spot = tr.Position + back * 3.2
		character:PivotTo(CFrame.lookAt(spot, Vector3.new(tr.Position.X, spot.Y, tr.Position.Z)))
		S.fx("Ability", { Character = character, Act = ACT, Move = "Hop", Phase = "Appear", From = from, Position = spot, Target = target })
		for k = 1, c.Hits do
			task.delay((k - 1) * c.Gap, function()
				if state.Life ~= life or not aliveModel(target) or not tr.Parent then
					return
				end
				local last = k == c.Hits
				local dir = Moves.flat(tr.Position - spot)
				S.hit(player, target, { Damage = last and c.LastDamage or c.Damage, Stun = last and c.LastStun or c.Stun, Knockback = last and c.LastKnockback or 2, Launch = last and c.LastLaunch or nil, Direction = dir, Position = tr.Position, Source = MISFORTUNE })
				S.fx("Ability", { Character = character, Act = ACT, Move = "Hop", Phase = "Chop", Target = target, Index = k, Last = last })
			end)
		end
	end)
end

function LoveTrain.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		lightRail(S, player, state, aim)
	elseif slot == 2 then
		transfer(S, player, state, aim)
	elseif slot == 3 then
		dimensionHop(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- LOVE TRAIN: THE CHOSEN ONE (ultimate)
---------------------------------------------------------------------------
function LoveTrain.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, humanoid = alive(S, player)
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
		local untilT = now() + u.Duration
		character:SetAttribute("LoveTrainChosenUntil", untilT)
		character:SetAttribute("LoveTrainKeep", 0) -- nothing reaches him at all
		S.Adapter.setMoveModifier(humanoid, "LoveTrainChosen", u.SpeedMultiplier)
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Chosen", Time = u.Duration, Radius = u.PulseRadius })
		-- It opens with a volley of spears of light.
		local _, _, r0 = alive(S, player)
		if r0 then
			fireSpears(S, player, character, r0, Moves.flat(S.aim(aim, r0)))
		end
		local pulses = math.floor(u.Duration / u.PulseEvery)
		for k = 1, pulses do
			task.delay(k * u.PulseEvery, function()
				if state.Life ~= life or character:GetAttribute("LoveTrainChosenUntil") ~= untilT then
					return
				end
				local _, _, r = alive(S, player)
				if not r then
					return
				end
				local hits = {}
				for _, target in ipairs(S.Hitbox.inRadius(character, r.Position, u.PulseRadius, 12)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and S.hit(player, target, { Damage = u.PulseDamage, Stun = u.PulseStun, Knockback = 6, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = MISFORTUNE }) then
						table.insert(hits, target)
					end
				end
				S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Pulse", Position = r.Position, Radius = u.PulseRadius, Targets = hits })
			end)
		end
		task.delay(u.Duration, function()
			if humanoid.Parent then
				S.Adapter.setMoveModifier(humanoid, "LoveTrainChosen", nil)
			end
			if not character.Parent or character:GetAttribute("LoveTrainChosenUntil") ~= untilT then
				return
			end
			character:SetAttribute("LoveTrainChosenUntil", nil)
			-- Back to the everyday gap of light (if he's still Love Train).
			character:SetAttribute("LoveTrainKeep", character:GetAttribute("TuskAct") == ACT and cfg.Passive.Keep or nil)
			if state.Life ~= life then
				return
			end
			local _, _, r = alive(S, player)
			if r then
				Moves.aoe(S, player, r.Position, u.BurstRadius, { Damage = u.BurstDamage, Stun = u.BurstStun, Knockback = u.BurstKnockback, Launch = 16, Source = MISFORTUNE }, 10)
				S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Burst", Position = r.Position, Radius = u.BurstRadius })
				-- ...and the world's misfortune falls on every marked enemy, wherever they are.
				local struck = {}
				for _, target in ipairs(S.Hitbox.inRadius(character, r.Position, cfg.Marks.SeekRange, 40)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and marked(target) and aliveModel(target) then
						S.hit(player, target, { Damage = u.MarkedDamage, Stun = u.MarkedStun, Knockback = 0, Position = tr.Position, Source = MISFORTUNE, Unblockable = true })
						table.insert(struck, target)
					end
				end
				if #struck > 0 then
					S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Doom", Targets = struck })
				end
			end
		end)
	end)
end

function LoveTrain.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("LoveTrainChosenUntil", nil)
		character:SetAttribute("LoveTrainKeep", nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "LoveTrainChosen", nil)
		end
	end
end

function LoveTrain.Init(S)
	-- The shed misfortune lands on someone else: the nearest other enemy
	-- (not whoever hit him, if there's anyone else), wherever they are.
	S.Adapter.on("LoveTrainShed", function(attackerPlayer, target, shed, info)
		if target:GetAttribute("TuskAct") ~= ACT then
			return
		end
		local r = target:FindFirstChild("HumanoidRootPart")
		local owner
		for who, state in pairs(S.States or {}) do
			if state.Character == target then
				owner = who
			end
		end
		if not r or not owner then
			return
		end
		local attacker = attackerPlayer and attackerPlayer.Character
		local victim = nearestMarked(S, target, r.Position, cfg.Marks.SeekRange, nil)
			or nearestOther(S, target, r.Position, cfg.Passive.Range, attacker)
			or (attacker and aliveModel(attacker) and attacker) or nil
		if victim then
			local vr = victim:FindFirstChild("HumanoidRootPart")
			if vr then
				S.hit(owner, victim, { Damage = shed * cfg.Passive.Share, Stun = 0.25, Knockback = 4, Direction = Moves.flat(vr.Position - r.Position), Position = vr.Position, Source = MISFORTUNE })
				S.fx("Ability", { Character = target, Act = ACT, Move = "Gap", Phase = "Redirect", From = r.Position, To = vr.Position, Victim = victim })
			end
		end
	end)
	-- Remember what he's been hit for (Misfortune Transfer).
	S.Adapter.on("Hit", function(attackerPlayer, target, damage)
		local attacker = attackerPlayer and attackerPlayer.Character
		if attacker and target and attacker ~= target and attacker:GetAttribute("TuskAct") == ACT then
			mark(target)
		end
		if target and target:GetAttribute("TuskAct") == ACT and type(damage) == "number" then
			recent[target] = recent[target] or {}
			table.insert(recent[target], { T = now(), Damage = damage })
		end
	end)
	-- The switch: holding the complete corpse makes D4C into Love Train.
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		timer = timer + dt
		if timer < 0.5 then
			return
		end
		timer = 0
		for who, state in pairs(S.States or {}) do
			local character = state.Character
			local act = state.Act
			if character and character.Parent and (act == D4C or act == ACT) and not S.isBusy(state) and not state.Charging then
				local want = character:GetAttribute("CorpseComplete") and ACT or D4C
				if want ~= act and Registry.isImplemented(want) then
					pcall(S.select, who, want, true)
				end
			end
			-- The everyday gap of light is on whenever he's Love Train.
			if character and character.Parent and not character:GetAttribute("LoveTrainChosenUntil") then
				local keep = state.Act == ACT and cfg.Passive.Keep or nil
				if character:GetAttribute("LoveTrainKeep") ~= keep then
					character:SetAttribute("LoveTrainKeep", keep)
				end
			end
		end
	end)
end

return LoveTrain
```
