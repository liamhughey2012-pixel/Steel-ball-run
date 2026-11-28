---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# Pucci

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `Pucci` (capitals matter) |

**What it does:** Enrico Pucci (Part 6, Stone Ocean): WHITESNAKE. Registered as "Act" 36. Whitesnake pulls DISCS out of people: their Stand, their memories, and pushes in discs of commands. M1        WHITESNAKE COMBO: chops and punches; the 4th is a heavy blow that launches Ability 1 STAND DISC: Whitesnake's hand reaches into the nearest enemy in front and pulls out their Stand disc. They're hit and can't use abilities or their ultimate for a while Ability 2 MELTING FOG: a hallucination of fog spreads round him; for a few seconds everyone in it "melts": slowed and hurting, their view clouded Ability 3 COMMAND DISC: a disc with an order on it is pushed into the nearest enemy in front: "STOP." They stand frozen Ultimate  DISC EXTRACTION: Whitesnake seizes the nearest enemy and takes BOTH discs, Stand and memory: a huge hit, no abilities for a long time, and they stagger, slowed Numbers: TuskConfig.Pucci. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **Pucci**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	Pucci  (ServerScriptService.SpinServer.TuskActs.Pucci)

	Enrico Pucci (Part 6, Stone Ocean): WHITESNAKE. Registered as "Act" 36.
	Whitesnake pulls DISCS out of people: their Stand, their memories,
	and pushes in discs of commands.
	  M1        WHITESNAKE COMBO: chops and punches; the 4th is a heavy
	            blow that launches
	  Ability 1 STAND DISC: Whitesnake's hand reaches into the nearest
	            enemy in front and pulls out their Stand disc. They're hit
	            and can't use abilities or their ultimate for a while
	  Ability 2 MELTING FOG: a hallucination of fog spreads round him; for
	            a few seconds everyone in it "melts": slowed and hurting,
	            their view clouded
	  Ability 3 COMMAND DISC: a disc with an order on it is pushed into the
	            nearest enemy in front: "STOP." They stand frozen
	  Ultimate  DISC EXTRACTION: Whitesnake seizes the nearest enemy and
	            takes BOTH discs, Stand and memory: a huge hit, no abilities
	            for a long time, and they stagger, slowed
	Numbers: TuskConfig.Pucci. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local Pucci = {}
local cfg = TuskConfig.Pucci
local ACT = 36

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

-- No abilities or ultimate until then (never shortens a longer silence).
local function silence(target, seconds)
	local untilT = now() + seconds
	if (target:GetAttribute("SilencedUntil") or 0) < untilT then
		target:SetAttribute("SilencedUntil", untilT)
	end
end

function Pucci.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

-- A reach at the nearest enemy in front: windup, then `onHit(target, dir)`
-- if they're still there; misses cost `missCooldown`.
local function reach(S, player, state, aim, c, name, slot, move, onHit)
	if not ready(S, player, state, name, slot) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	S.startCooldown(player, state, name, target and c.Cooldown or c.MissCooldown, slot)
	S.lock(state, c.Windup + 0.3)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = move, Phase = "Wind", Windup = c.Windup, Target = target })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local tr = target and aliveModel(target) and target:FindFirstChild("HumanoidRootPart")
		if not tr or (tr.Position - r.Position).Magnitude > c.Range + 3 then
			S.fx("Ability", { Character = char, Act = ACT, Move = move, Phase = "Miss", Position = (r.CFrame * CFrame.new(0, 0, -4)).Position })
			return
		end
		onHit(char, target, tr, Moves.flat(tr.Position - r.Position))
	end)
end

---------------------------------------------------------------------------
-- 1: STAND DISC (they can't use abilities for a while)
---------------------------------------------------------------------------
local function standDisc(S, player, state, aim)
	local c = cfg.StandDisc
	reach(S, player, state, aim, c, "StandDisc", 1, "StandDisc", function(char, target, tr, dir)
		if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = "PucciDisc" }) then
			silence(target, c.Silence)
			S.fx("Ability", { Character = char, Act = ACT, Move = "StandDisc", Phase = "Pull", Target = target, Time = c.Silence })
		end
	end)
end

---------------------------------------------------------------------------
-- 2: MELTING FOG (a hallucination round him)
---------------------------------------------------------------------------
local fogs = {}

local function meltingFog(S, player, state)
	local c = cfg.Fog
	if not ready(S, player, state, "Fog", 2) then
		return
	end
	S.startCooldown(player, state, "Fog", c.Cooldown, 2)
	S.lock(state, 0.3)
	local character, _, root = alive(S, player)
	local center = root.Position
	local token = {}
	fogs[player] = token
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Fog", Phase = "Spread", Position = center, Radius = c.Radius, Time = c.Time })
	local ticks = math.floor(c.Time / c.TickEvery)
	for k = 1, ticks do
		task.delay(k * c.TickEvery, function()
			if fogs[player] ~= token or state.Life ~= life then
				return
			end
			local char = alive(S, player)
			if not char then
				return
			end
			local melting = {}
			for _, target in ipairs(S.Hitbox.inRadius(char, center, c.Radius, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr and aliveModel(target) and S.hit(player, target, { Damage = c.TickDamage, Stun = 0.05, Knockback = 0, Position = tr.Position, Source = "PucciFog" }) then
					slow(S, target, "MeltingFog", c.Slow, c.TickEvery + 0.3)
					table.insert(melting, target)
				end
			end
			if #melting > 0 then
				S.fx("Ability", { Character = char, Act = ACT, Move = "Fog", Phase = "Melt", Targets = melting, Time = c.TickEvery + 0.1 })
			end
			if k == ticks then
				fogs[player] = nil
			end
		end)
	end
end

---------------------------------------------------------------------------
-- 3: COMMAND DISC ("STOP.")
---------------------------------------------------------------------------
local function commandDisc(S, player, state, aim)
	local c = cfg.Command
	reach(S, player, state, aim, c, "Command", 3, "Command", function(char, target, tr, dir)
		if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = tr.Position, Source = "PucciCommand" }) then
			S.fx("Ability", { Character = char, Act = ACT, Move = "Command", Phase = "Insert", Target = target, Time = c.Stun })
		end
	end)
end

function Pucci.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		standDisc(S, player, state, aim)
	elseif slot == 2 then
		meltingFog(S, player, state)
	elseif slot == 3 then
		commandDisc(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- DISC EXTRACTION (ultimate)
---------------------------------------------------------------------------
function Pucci.Ultimate(S, player, state, aim)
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
	S.lock(state, u.Windup + 0.5)
	character:SetAttribute("Armored", true)
	-- They're held still while Whitesnake reaches them.
	local tr0 = target:FindFirstChild("HumanoidRootPart")
	S.hit(player, target, { Damage = 0.1, Stun = u.Windup + 0.3, Knockback = 0, Position = tr0 and tr0.Position or root.Position, Source = "PucciGrab", Unblockable = true })
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Seize", Target = target, Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) or not aliveModel(target) then
			return
		end
		S.finishUltimate(player, state)
		local tr = target:FindFirstChild("HumanoidRootPart")
		local _, _, r = alive(S, player)
		if not tr or not r then
			return
		end
		local dir = Moves.flat(tr.Position - r.Position)
		if S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr.Position, Source = "PucciExtract", Unblockable = true }) then
			silence(target, u.Silence)
			slow(S, target, "MemoryStolen", u.Slow, u.Silence)
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Extract", Target = target, Direction = dir, Time = u.Silence })
		end
	end)
end

function Pucci.Cleanup(S, player, state)
	fogs[player] = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

-- The Green Baby (which turns Whitesnake into C-Moon) only exists in games
-- with Pucci installed, so his pack starts it.
function Pucci.Init(S)
	local ok, GreenBaby = pcall(function()
		return require(script.Parent.Parent.GreenBabyService)
	end)
	if ok and GreenBaby then
		GreenBaby.init(S)
	end
	-- (and the way from C-Moon to Made in Heaven)
	local ok2, Heaven = pcall(function()
		return require(script.Parent.Parent.HeavenService)
	end)
	if ok2 and Heaven then
		Heaven.init(S)
	end
end

return Pucci
```
