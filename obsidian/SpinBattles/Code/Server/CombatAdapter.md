---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# CombatAdapter

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `CombatAdapter` (capitals matter) |

**What it does:** THE ONE PLACE the Spin system touches combat. If SPIN BATTLEGROUNDS already has a combat framework (damage, stun, block), plug it into the Hooks table below instead of letting this file use its defaults. That way there is never a second, competing combat system.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CombatAdapter**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	CombatAdapter  (ServerScriptService.SpinServer.CombatAdapter)

	THE ONE PLACE the Spin system touches combat. If SPIN BATTLEGROUNDS
	already has a combat framework (damage, stun, block), plug it into the
	Hooks table below instead of letting this file use its defaults. That
	way there is never a second, competing combat system.

	Example (in your own server code, before players join):
		local Adapter = require(ServerScriptService.SpinServer.CombatAdapter)
		Adapter.Hooks.ApplyDamage = function(attacker, humanoid, amount, info)
			YourCombat.Damage(attacker, humanoid, amount)
		end
		Adapter.Hooks.IsBlocking = function(character)
			return YourCombat.IsBlocking(character)
		end
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Net = require(game:GetService("ReplicatedStorage").SpinShared.Net)
local TuskConfig = require(game:GetService("ReplicatedStorage").SpinShared.TuskConfig)
local FX = Net.get("SpinFX")

local Adapter = {}

Adapter.Settings = {
	FriendlyFire = false, -- same-Team players can't hit each other
	BlockAttribute = "Blocking", -- character attribute your block sets
	BlockDamageMultiplier = 0.35,
	BlockKnockbackMultiplier = 0.3,
	IFrameAttribute = "IFrames", -- character attribute = invulnerable (dashes etc.)
	ArmorAttribute = "Armored", -- character attribute = takes damage but no stun/knockback (ult wind-ups)
	MaxKnockback = 90, -- hard cap so no move can fling players across the map
	MaxStun = 1.0, -- hard cap on any single stun
	StunAttribute = "Stunned",
	StunWalkSpeedMultiplier = 0.15,
	StunImmunityAfter = 0.5, -- seconds after a stun ends where no new stun applies
	KnockbackDuration = 0.18,
	KnockbackForce = 3000, -- per unit of body mass: strong, but never infinite
}

-- Optional overrides. Leave nil to use the defaults in this file.
Adapter.Hooks = {
	ApplyDamage = nil, -- function(attackerPlayer, humanoid, amount, info)
	ApplyStun = nil, -- function(humanoid, duration) -> applied:boolean
	IsBlocking = nil, -- function(character) -> boolean
	CanAct = nil, -- function(player) -> boolean (extra checks: ragdoll, menus...)
	CanBeHit = nil, -- function(attackerPlayer, targetCharacter) -> boolean
}

local moveMods = setmetatable({}, { __mode = "k" }) -- humanoid -> { mods = {}, product = 1 }
local stunState = setmetatable({}, { __mode = "k" }) -- humanoid -> { token, immuneUntil }

function Adapter.getAlive(player)
	local character = player and player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil
	end
	return character, humanoid, root
end

function Adapter.isStunned(character)
	return character:GetAttribute(Adapter.Settings.StunAttribute) == true
end

function Adapter.canAct(player)
	local character = Adapter.getAlive(player)
	if not character then
		return false
	end
	if Adapter.isStunned(character) then
		return false
	end
	-- Turned into Diego's dinosaur (Scary Monsters): Diego is in control.
	if character:GetAttribute("DinoThrall") then
		return false
	end
	-- Frozen in stopped time (The World): can't do anything until it moves again.
	if character:GetAttribute("TimeStopped") then
		return false
	end
	if Adapter.Hooks.CanAct and not Adapter.Hooks.CanAct(player) then
		return false
	end
	return true
end

function Adapter.canBeHit(attackerPlayer, targetCharacter)
	if not targetCharacter or (attackerPlayer and targetCharacter == attackerPlayer.Character) then
		return false
	end
	local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	if targetCharacter:GetAttribute(Adapter.Settings.IFrameAttribute) == true then
		return false
	end
	if targetCharacter:FindFirstChildOfClass("ForceField") then
		return false
	end
	-- Diego can't hurt the dinosaur he is commanding.
	if attackerPlayer and targetCharacter:GetAttribute("DinoThrall") == attackerPlayer.UserId then
		return false
	end
	if not Adapter.Settings.FriendlyFire and attackerPlayer then
		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if targetPlayer and not attackerPlayer.Neutral and not targetPlayer.Neutral and targetPlayer.Team == attackerPlayer.Team then
			return false
		end
	end
	-- CREWS: crewmates can't hurt each other (CrewService sets CrewId).
	local crewId = targetCharacter:GetAttribute("CrewId")
	if crewId and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("CrewId") == crewId then
			return false
		end
	end
	-- BOSS RAID: teammates (and their ally Jonathan) share a RaidTeam tag and
	-- can't hurt each other; nor can DIO and his zombies.
	local team = targetCharacter:GetAttribute("RaidTeam")
	if team and attackerPlayer then
		local ac = attackerPlayer.Character
		if ac and ac.GetAttribute and ac:GetAttribute("RaidTeam") == team then
			return false
		end
	end
	-- THE STEEL BALL RUN: no fighting during the first stage (RacePeace on
	-- every racer, players and NPC jockeys alike).
	if targetCharacter:GetAttribute("RacePeace") or (attackerPlayer and attackerPlayer.Character and attackerPlayer.Character:GetAttribute("RacePeace")) then
		return false
	end
	if Adapter.Hooks.CanBeHit and not Adapter.Hooks.CanBeHit(attackerPlayer, targetCharacter) then
		return false
	end
	return true
end

-- Stackable walk-speed multipliers keyed by source ("SpinCharge", "Stun"...).
function Adapter.setMoveModifier(humanoid, key, multiplier)
	local state = moveMods[humanoid]
	if not state then
		state = { mods = {}, product = 1, base = humanoid.WalkSpeed }
		moveMods[humanoid] = state
	end
	-- Work the base speed back out (other scripts may have changed WalkSpeed),
	-- but never from a x0 modifier (0 / 0 would lose it for good: you'd be
	-- stuck at 0 or NaN speed after John Rod's steering or snare ended).
	local base = state.base or 16
	if state.product > 1e-3 then
		local derived = humanoid.WalkSpeed / state.product
		if derived == derived and derived < math.huge then
			base = derived
		end
	end
	state.base = base
	state.mods[key] = multiplier
	local product = 1
	for _, m in pairs(state.mods) do
		product = product * m
	end
	state.product = product
	humanoid.WalkSpeed = base * product
end

-- True when the hit comes from in front of the target (blocks only face forward).
function Adapter.isFrontal(attackerPlayer, targetCharacter, info)
	local d = TuskConfig.Defense or {}
	if d.FrontOnly == false then
		return true
	end
	local root = targetCharacter:FindFirstChild("HumanoidRootPart")
	local attacker = attackerPlayer and attackerPlayer.Character
	local from = attacker and attacker:FindFirstChild("HumanoidRootPart")
	local source = from and from.Position or (info and info.Position)
	if not root or not source then
		return true
	end
	local offset = Vector3.new(source.X - root.Position.X, 0, source.Z - root.Position.Z)
	if offset.Magnitude < 0.5 then
		return true
	end
	return root.CFrame.LookVector:Dot(offset.Unit) >= -0.1
end

function Adapter.isBlocking(character)
	if Adapter.Hooks.IsBlocking then
		return Adapter.Hooks.IsBlocking(character) == true
	end
	return character:GetAttribute(Adapter.Settings.BlockAttribute) == true
end

function Adapter.applyStun(humanoid, duration)
	duration = math.min(duration, Adapter.Settings.MaxStun)
	if duration <= 0 then
		return false
	end
	if humanoid.Parent and humanoid.Parent:GetAttribute(Adapter.Settings.ArmorAttribute) == true then
		return false
	end
	if Adapter.Hooks.ApplyStun then
		return Adapter.Hooks.ApplyStun(humanoid, duration)
	end
	local character = humanoid.Parent
	local state = stunState[humanoid] or { token = 0, immuneUntil = 0 }
	stunState[humanoid] = state
	local now = os.clock()
	if now < state.immuneUntil and not Adapter.isStunned(character) then
		return false -- anti stun-lock
	end
	state.token = state.token + 1
	local token = state.token
	character:SetAttribute(Adapter.Settings.StunAttribute, true)
	Adapter.setMoveModifier(humanoid, "Stun", Adapter.Settings.StunWalkSpeedMultiplier)
	task.delay(duration, function()
		if state.token ~= token or not humanoid.Parent then
			return
		end
		character:SetAttribute(Adapter.Settings.StunAttribute, nil)
		Adapter.setMoveModifier(humanoid, "Stun", nil)
		state.immuneUntil = os.clock() + Adapter.Settings.StunImmunityAfter
	end)
	return true
end

-- End a stun now (EVASIVE), with a moment where no new stun can land.
function Adapter.clearStun(humanoid, immunity)
	local state = stunState[humanoid] or { token = 0, immuneUntil = 0 }
	stunState[humanoid] = state
	state.token = state.token + 1
	state.immuneUntil = os.clock() + (immunity or 0)
	if humanoid.Parent then
		humanoid.Parent:SetAttribute(Adapter.Settings.StunAttribute, nil)
	end
	Adapter.setMoveModifier(humanoid, "Stun", nil)
end

-- A number that's real (not NaN, not infinite).
local function finite(x)
	return type(x) == "number" and x == x and x > -1e7 and x < 1e7
end
Adapter.finite = finite

-- Push someone back. ONE push at a time per character (a new hit replaces the
-- old push instead of stacking another on top), with a strong but FINITE
-- force: two infinite-force pushes fighting each other (a barrage landing
-- hits faster than each push lasts) made Roblox's physics blow up and throw
-- players into the void.
function Adapter.applyKnockback(character, direction, strength, upward)
	local root = character:FindFirstChild("HumanoidRootPart")
	strength = math.min(strength or 0, Adapter.Settings.MaxKnockback)
	upward = upward or strength * 0.3
	if not root or not finite(strength) or not finite(upward) or (strength <= 0 and upward <= 0) then
		return
	end
	if character:GetAttribute(Adapter.Settings.ArmorAttribute) == true then
		return
	end
	-- (No direction given, not a Vector3, or broken: straight back from where they face.)
	local flat = Vector3.new()
	if typeof(direction) == "Vector3" and finite(direction.X) and finite(direction.Z) then
		flat = Vector3.new(direction.X, 0, direction.Z)
	end
	if flat.Magnitude < 1e-3 then
		local look = root.CFrame.LookVector
		flat = Vector3.new(-look.X, 0, -look.Z)
		if flat.Magnitude < 1e-3 then
			flat = Vector3.new(0, 0, 1)
		end
	end
	for _, old in ipairs(root:GetChildren()) do
		if old.Name == "SpinKnockback" then
			old:Destroy()
		end
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "SpinKnockback"
	attachment.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	local mass = root.AssemblyMass
	velocity.MaxForce = (finite(mass) and mass > 0 and mass or 20) * (Adapter.Settings.KnockbackForce or 3000)
	velocity.VectorVelocity = flat.Unit * strength + Vector3.new(0, math.min(upward, Adapter.Settings.MaxKnockback), 0)
	velocity.Parent = attachment
	Debris:AddItem(attachment, Adapter.Settings.KnockbackDuration)
end

--[[
	dealHit: the only entry point for Spin damage. Server only.
	info = { Damage, Stun, Knockback, Launch?, Direction, Position, Level, Perfect, Source }
	Returns: hit:boolean, damageDealt:number
]]
-- Counter-dodges (e.g. Mountain Tim's Split Dodge): while the target has
-- the attribute, an incoming hit is cancelled and the handler runs instead.
-- Adapter.DodgeHandlers[attributeName] = function(attackerPlayer, target, info)
Adapter.DodgeHandlers = {}

-- Simple events other systems listen to (bounty jobs, the dash):
--   "Hit" (attackerPlayer, target, damage, info)
--   "PerfectBlock" (defenderCharacter, attackerPlayer)
--   "PerfectDodge" (dodgerCharacter, attackerPlayer)
Adapter.Listeners = {}
function Adapter.on(name, fn)
	Adapter.Listeners[name] = Adapter.Listeners[name] or {}
	table.insert(Adapter.Listeners[name], fn)
end
function Adapter.emit(name, ...)
	for _, fn in ipairs(Adapter.Listeners[name] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[CombatAdapter] " .. name .. " listener: " .. tostring(err))
		end
	end
end

function Adapter.dealHit(attackerPlayer, targetCharacter, info)
	if targetCharacter and attackerPlayer and targetCharacter ~= attackerPlayer.Character then
		for attribute, handler in pairs(Adapter.DodgeHandlers) do
			if targetCharacter:GetAttribute(attribute) then
				pcall(handler, attackerPlayer, targetCharacter, info)
				return false
			end
		end
	end
	-- HEAVEN'S DOOR: "YOU CAN'T ATTACK KISHIBE ROHAN" written in them.
	local writer = attackerPlayer and attackerPlayer.Character
	if writer and targetCharacter and (writer:GetAttribute("CantAttackUntil") or 0) > workspace:GetServerTimeNow()
		and writer:GetAttribute("CantAttack") ~= nil and writer:GetAttribute("CantAttack") == targetCharacter:GetAttribute("RohanToken") then
		Adapter.emit("Written", writer, targetCharacter)
		return false
	end
	-- PERFECT DODGE: an attack that would have hit lands during a dash's
	-- dodge window (once per dash).
	if attackerPlayer and targetCharacter and targetCharacter ~= attackerPlayer.Character
		and (targetCharacter:GetAttribute("DashDodgeUntil") or 0) > workspace:GetServerTimeNow()
		and not targetCharacter:GetAttribute("DashDodged") then
		targetCharacter:SetAttribute("DashDodged", true)
		Adapter.emit("PerfectDodge", targetCharacter, attackerPlayer)
		return false
	end
	if not Adapter.canBeHit(attackerPlayer, targetCharacter) then
		return false
	end
	local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
	-- KING CRIMSON: in the moment after erased time, only the result remains:
	-- Diavolo's hits can't be blocked (and land harder, below).
	if attackerPlayer and attackerPlayer.Character and (attackerPlayer.Character:GetAttribute("KCResultUntil") or 0) > workspace:GetServerTimeNow() then
		info.Unblockable = true
	end
	-- (info.Unblockable: e.g. Soft & Wet's Go Beyond goes straight through a guard.)
	local blocked = not info.Unblockable and Adapter.isBlocking(targetCharacter) and Adapter.isFrontal(attackerPlayer, targetCharacter, info)
	local s = Adapter.Settings
	local d = TuskConfig.Defense or {}
	local guardBreak = false
	if blocked then
		local now = workspace:GetServerTimeNow()
		local start = targetCharacter:GetAttribute("BlockStart")
		-- PERFECT BLOCK: no damage, the attacker is stunned.
		if attackerPlayer and start and now - start <= (d.ParryWindow or 0.2) and targetCharacter:GetAttribute("BlockCanParry") then
			targetCharacter:SetAttribute("BlockCanParry", nil)
			local attacker = attackerPlayer.Character
			local ah = attacker and attacker:FindFirstChildOfClass("Humanoid")
			if ah then
				Adapter.applyStun(ah, d.ParryStun or 1)
				local ar = attacker:FindFirstChild("HumanoidRootPart")
				local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
				if ar and tr then
					Adapter.applyKnockback(attacker, ar.Position - tr.Position, 22, 6)
				end
			end
			FX:FireAllClients("Parry", { Defender = targetCharacter, Attacker = attacker, Position = info.Position })
			Adapter.emit("PerfectBlock", targetCharacter, attackerPlayer)
			return false
		end
		-- The guard bar takes the hit; when it runs out the guard breaks.
		local meter = (targetCharacter:GetAttribute("BlockMeter") or d.MaxMeter or 100) - info.Damage * (d.MeterPerDamage or 4)
		targetCharacter:SetAttribute("BlockMeter", math.max(meter, 0))
		targetCharacter:SetAttribute("LastBlockHit", now)
		if meter <= 0 then
			guardBreak = true
			blocked = false
			targetCharacter:SetAttribute(s.BlockAttribute, nil)
			targetCharacter:SetAttribute("GuardBrokenUntil", now + (d.GuardBreakLockout or 3))
			Adapter.setMoveModifier(humanoid, "Block", nil)
		end
	end

	local damage = info.Damage * (blocked and s.BlockDamageMultiplier or 1)
	-- Saint's Corpse boosts: the attacker's damage, the target's resistance.
	local attackerCharacter = attackerPlayer and attackerPlayer.Character
	if attackerCharacter then
		damage = damage * (attackerCharacter:GetAttribute("CorpseDamage") or 1)
		-- Ambush out of sneak: the first hit lands harder (used up).
		if (attackerCharacter:GetAttribute("AmbushUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("AmbushUntil", nil)
			damage = damage * ((TuskConfig.Sneak and TuskConfig.Sneak.AmbushMultiplier) or 1.5)
			info.Ambush = true
		end
		-- Counter after a perfect dodge: the next hit lands harder (used up).
		if (attackerCharacter:GetAttribute("CounterUntil") or 0) > workspace:GetServerTimeNow() then
			attackerCharacter:SetAttribute("CounterUntil", nil)
			damage = damage * ((TuskConfig.Defense and TuskConfig.Defense.CounterMultiplier) or 1.4)
			info.Counter = true
		end
	end
	damage = damage * (targetCharacter:GetAttribute("CorpseResist") or 1)
	-- Bounty-board shop: Rye Whiskey (hit harder), Leather Duster (take less).
	local shopNow = workspace:GetServerTimeNow()
	if attackerCharacter and (attackerCharacter:GetAttribute("ShopDamageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ShopDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ShopResistUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ShopResist") or 1)
	end
	-- The Requiem Arrow's blessing.
	if attackerCharacter and (attackerCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ArrowDamage") or 1)
	end
	if (targetCharacter:GetAttribute("ArrowBlessUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("ArrowResist") or 1)
	end
	-- The Devil's Palm's awakening.
	if attackerCharacter and (attackerCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("PalmDamage") or 1)
	end
	if (targetCharacter:GetAttribute("PalmAwakenUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("PalmResist") or 1)
	end
	-- Battle awakening (G at full meter): more damage.
	if attackerCharacter and attackerCharacter:GetAttribute("Awakened") then
		damage = damage * (attackerCharacter:GetAttribute("AwakenDamage") or 1)
	end
	-- Gyro's Spin boost (a Steel Ball bought in the shop).
	if attackerCharacter and (attackerCharacter:GetAttribute("SpinBoostUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("SpinBoostDamage") or 1)
	end
	-- Gyro with the Saint's Eyes: his hits on someone he's scanned.
	if attackerCharacter and (attackerCharacter:GetAttribute("ScanBonusUntil") or 0) > shopNow and (targetCharacter:GetAttribute("ScannedUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("ScanBonus") or 1)
	end
	-- D4C -Love Train-'s MISFORTUNE mark: they take more from everyone.
	-- Weather Report's Cloud Suit: hits on him land softer.
	if (targetCharacter:GetAttribute("CloudSuitUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("CloudSuitResist") or 1)
	end
	if (targetCharacter:GetAttribute("MisfortuneUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("MisfortuneMultiplier") or 1)
	end
	-- Part 9: Paco's THE HUSTLE (shrunk: takes less; pumped: hits harder) and
	-- Smooth Operators' RELOCATE (the next hit on them lands harder, used up).
	if (targetCharacter:GetAttribute("HustleResistUntil") or 0) > shopNow then
		damage = damage * (targetCharacter:GetAttribute("HustleResist") or 1)
	end
	if attackerCharacter and (attackerCharacter:GetAttribute("HustleDamageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("HustleDamage") or 1)
	end
	if (targetCharacter:GetAttribute("RelocatedUntil") or 0) > shopNow and info.Source ~= "SmoothRelocate" then
		damage = damage * (targetCharacter:GetAttribute("RelocatedBonus") or 1)
		targetCharacter:SetAttribute("RelocatedUntil", nil)
		info.Relocated = true
	end
	-- King Crimson: the hit right after erased time.
	if attackerCharacter and (attackerCharacter:GetAttribute("KCResultUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("KCResultDamage") or 1)
	end
	-- Josuke's rage ("WHAT DID YOU SAY ABOUT MY HAIR?!").
	if attackerCharacter and (attackerCharacter:GetAttribute("HairRageUntil") or 0) > shopNow then
		damage = damage * (attackerCharacter:GetAttribute("HairRageDamage") or 1)
	end
	-- D4C LOVE TRAIN: only part of the misfortune reaches him; the rest is
	-- shed and lands on someone else (TuskActs.LoveTrain). (A hit that IS
	-- shed misfortune isn't shed again, so two of them can't ping-pong.)
	local keep = targetCharacter:GetAttribute("LoveTrainKeep")
	if type(keep) == "number" and info.Source ~= "LoveTrainMisfortune" then
		local shed = damage * (1 - math.clamp(keep, 0, 1))
		damage = damage - shed
		if shed > 0 then
			Adapter.emit("LoveTrainShed", attackerPlayer, targetCharacter, shed, info)
		end
	end
	local knockback = info.Knockback * (blocked and s.BlockKnockbackMultiplier or 1)
	if attackerCharacter and (attackerCharacter:GetAttribute("HustleDamageUntil") or 0) > workspace:GetServerTimeNow() then
		knockback = knockback * (attackerCharacter:GetAttribute("HustleKnockback") or 1)
	end
	-- Battlegrounds finishers (BGCombat): the 4th M1 with Space held is an
	-- UPPERCUT (launched up, stunned: follow them), in the air a DOWNSLAM
	-- (driven into the ground). Blocked hits stay normal.
	local finisher = attackerCharacter and not blocked and (attackerCharacter:GetAttribute("BGFinisherUntil") or 0) > workspace:GetServerTimeNow()
		and attackerCharacter:GetAttribute("BGFinisher")
	if finisher == "Uppercut" or finisher == "Downslam" then
		local bg = TuskConfig.BGCombat or {}
		local copy = {}
		for k, v in pairs(info) do
			copy[k] = v
		end
		info = copy
		info.Finisher = finisher
		if finisher == "Uppercut" then
			knockback = bg.UppercutPush or 6
			info.Launch = bg.UppercutLaunch or 62
			info.Stun = math.max(info.Stun or 0, bg.UppercutStun or 1)
		else
			knockback = 0
			info.Launch = nil
			info.Stun = math.max(info.Stun or 0, bg.DownslamStun or 1)
		end
	end
	local untouched = type(keep) == "number" and keep <= 0 and info.Source ~= "LoveTrainMisfortune"
	if untouched then
		-- (Nothing at all reaches him: no knockback, no stun.)
		knockback = 0
		local copy = {}
		for k, v in pairs(info) do
			copy[k] = v
		end
		info = copy
		info.Stun = 0
		info.Launch = nil
	end

	-- Who hit them last (kill credit for bounties and kill streaks).
	if attackerPlayer then
		targetCharacter:SetAttribute("LastAttackerId", attackerPlayer.UserId)
		targetCharacter:SetAttribute("LastAttackTime", workspace:GetServerTimeNow())
	end
	if Adapter.Hooks.ApplyDamage then
		Adapter.Hooks.ApplyDamage(attackerPlayer, humanoid, damage, info)
	else
		humanoid:TakeDamage(damage)
	end
	if guardBreak then
		Adapter.applyStun(humanoid, math.max(info.Stun or 0, d.GuardBreakStun or 1))
		FX:FireAllClients("GuardBreak", { Victim = targetCharacter, Position = info.Position })
	elseif not blocked then
		Adapter.applyStun(humanoid, info.Stun or 0)
	end
	local launch = info.Launch and info.Launch * (blocked and s.BlockKnockbackMultiplier or 1) or nil
	-- A hit with no direction is pushed straight away from whoever landed it.
	local direction = info.Direction
	if typeof(direction) ~= "Vector3" then
		local ar = attackerCharacter and attackerCharacter:FindFirstChild("HumanoidRootPart")
		local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
		direction = (ar and tr) and (tr.Position - ar.Position) or nil
	end
	Adapter.applyKnockback(targetCharacter, direction, knockback, launch)
	if info.Finisher and not untouched then
		local tr = targetCharacter:FindFirstChild("HumanoidRootPart")
		if info.Finisher == "Downslam" and tr and targetCharacter:GetAttribute(s.ArmorAttribute) ~= true then
			-- Straight down, hard (one push, finite force, like a knockback).
			for _, old in ipairs(tr:GetChildren()) do
				if old.Name == "SpinKnockback" then
					old:Destroy()
				end
			end
			local attachment = Instance.new("Attachment")
			attachment.Name = "SpinKnockback"
			attachment.Parent = tr
			local velocity = Instance.new("LinearVelocity")
			velocity.Attachment0 = attachment
			velocity.RelativeTo = Enum.ActuatorRelativeTo.World
			local mass = tr.AssemblyMass
			velocity.MaxForce = (finite(mass) and mass > 0 and mass or 20) * (s.KnockbackForce or 3000)
			velocity.VectorVelocity = Vector3.new(0, -((TuskConfig.BGCombat or {}).DownslamSpeed or 90), 0)
			velocity.Parent = attachment
			Debris:AddItem(attachment, s.KnockbackDuration)
		end
		FX:FireAllClients(info.Finisher == "Downslam" and "BGSlam" or "BGUppercut", { Victim = targetCharacter, Attacker = attackerCharacter, Position = tr and tr.Position or info.Position })
	end
	-- EVASIVE meter (BGCombat): fills as you take hits.
	if not blocked and Adapter.BGCombat then
		Adapter.BGCombat.onHitTaken(targetCharacter, damage)
	end

	FX:FireAllClients("Hit", {
		Position = info.Position,
		Level = info.Level,
		Perfect = info.Perfect,
		Blocked = blocked,
		Victim = targetCharacter,
		Source = info.Source,
		AttackerId = attackerPlayer and attackerPlayer.UserId or 0,
	})
	if attackerPlayer and typeof(attackerPlayer) == "Instance" then
		FX:FireClient(attackerPlayer, "Damage", {
			Position = info.Position,
			Amount = math.floor(damage + 0.5),
			Blocked = blocked,
			Perfect = info.Perfect,
		})
	end
	Adapter.emit("Hit", attackerPlayer, targetCharacter, damage, info)
	return true, damage
end

return Adapter
```
