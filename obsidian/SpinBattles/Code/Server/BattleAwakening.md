---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# BattleAwakening

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `BattleAwakening` (capitals matter) |

**What it does:** The battlegrounds-style AWAKENING for every character (one shared system): ult meter full + G: no ultimate yet. The fighter AWAKENS: a ~1.2 s shout (armored, can't be hit), then TuskConfig.BattleAwakening.Duration seconds with an aura, more damage, faster cooldowns, a little regen and speed. The meter doesn't charge while awake. G again while awake: the character's own Ultimate fires as the FINISHER (once) and the awakening ends. time runs out: the awakening just ends. Not for Stand-user NPCs (they fire the ult straight away) or the acts in BattleAwakening.Exclude (their ult is already a transformation / ride).

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BattleAwakening**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BattleAwakening  (ServerScriptService.SpinServer.BattleAwakening)

	The battlegrounds-style AWAKENING for every character (one shared system):
	  * ult meter full + G: no ultimate yet. The fighter AWAKENS: a ~1.2 s
	    shout (armored, can't be hit), then TuskConfig.BattleAwakening.Duration
	    seconds with an aura, more damage, faster cooldowns, a little regen
	    and speed. The meter doesn't charge while awake.
	  * G again while awake: the character's own Ultimate fires as the
	    FINISHER (once) and the awakening ends.
	  * time runs out: the awakening just ends.
	Not for Stand-user NPCs (they fire the ult straight away) or the acts in
	BattleAwakening.Exclude (their ult is already a transformation / ride).

	Replicated character attributes (the HUD reads them):
	  Awakened (bool), AwakenUntil (server time), AwakenDamage, AwakenCooldown
	(Not to be confused with TuskAwakening: Johnny's Act 1-3 evolution.)
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)

local BattleAwakening = {}

local function cfg()
	return TuskConfig.BattleAwakening or {}
end

-- Does the awakening flow apply to this player and act?
function BattleAwakening.applies(player, state)
	local c = cfg()
	if c.Enabled == false or typeof(player) ~= "Instance" or state.IsBot or not state.Act then
		return false
	end
	for _, act in ipairs(c.Exclude or {}) do
		if act == state.Act then
			return false
		end
	end
	return true
end

-- Ends the awakening (finisher, timeout, death, reset). Safe to call any time.
function BattleAwakening.stop(S, player, state, reason)
	local a = state.BattleAwake
	if not a then
		return
	end
	state.BattleAwake = nil
	local character = a.Character
	if character then
		for _, name in ipairs({ "Awakened", "AwakenUntil", "AwakenDamage", "AwakenCooldown" }) do
			character:SetAttribute(name, nil)
		end
		if a.SetIFrames and character:GetAttribute("IFrames") == true then
			character:SetAttribute("IFrames", nil)
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "BattleAwaken", nil)
		end
	end
	if typeof(player) == "Instance" and (player:GetAttribute("TuskUltNoGainUntil") or 0) >= (a.Until or 0) - 0.01 then
		player:SetAttribute("TuskUltNoGainUntil", nil)
	end
	S.fx("BattleAwaken", { Phase = "End", Character = character, Reason = reason })
end

-- Starts it (G with a full meter). Returns true if it started.
function BattleAwakening.start(S, player, state)
	local c = cfg()
	if S.isBusy(state) or state.Charging then
		return false
	end
	local character, humanoid = S.Adapter.getAlive(player)
	if not character then
		return false
	end
	if not S.spendUlt(player) then
		return false
	end
	local now = workspace:GetServerTimeNow()
	local shout, duration = c.ShoutTime or 1.2, c.Duration or 45
	local untilT = now + shout + duration
	local token = {}
	local a = { Token = token, Until = untilT, Character = character, Act = state.Act, Life = state.Life }
	state.BattleAwake = a
	player:SetAttribute("TuskUltNoGainUntil", untilT) -- no meter while awake
	character:SetAttribute("Awakened", true)
	character:SetAttribute("AwakenUntil", untilT)
	character:SetAttribute("AwakenDamage", c.DamageMultiplier or 1.2)
	character:SetAttribute("AwakenCooldown", c.CooldownMultiplier or 0.6)
	-- The shout: locked in place, can't be hit.
	S.lock(state, shout)
	if character:GetAttribute("IFrames") ~= true then
		character:SetAttribute("IFrames", true)
		a.SetIFrames = true
	end
	local lines = c.Lines or {}
	S.fx("BattleAwaken", { Phase = "Shout", Character = character, Act = state.Act, Line = lines[state.Act], Shout = shout, Until = untilT })
	task.delay(shout, function()
		if state.BattleAwake ~= a then
			return
		end
		if a.SetIFrames and character:GetAttribute("IFrames") == true then
			character:SetAttribute("IFrames", nil)
		end
		a.SetIFrames = nil
		if humanoid.Parent then
			S.Adapter.setMoveModifier(humanoid, "BattleAwaken", c.SpeedMultiplier or 1.12)
		end
	end)
	-- Regen while awake, and the timeout.
	task.spawn(function()
		local step = 0.5
		while state.BattleAwake == a do
			task.wait(step)
			if state.BattleAwake ~= a then
				return
			end
			if workspace:GetServerTimeNow() >= untilT then
				BattleAwakening.stop(S, player, state, "Timeout")
				return
			end
			if humanoid.Parent and humanoid.Health > 0 then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + (c.RegenPerSecond or 1.5) * step)
			end
		end
	end)
	return true
end

-- spendUlt asks this first: while the finisher is being fired, the meter
-- (already spent on awakening) counts as full, once.
function BattleAwakening.takeFinisher(S, player, state)
	local a = state and state.BattleAwake
	if not (a and a.Finisher) then
		return false
	end
	a.Finisher = nil
	BattleAwakening.stop(S, player, state, "Finisher")
	if typeof(player) == "Instance" then
		player:SetAttribute("TuskUltNoGainUntil", workspace:GetServerTimeNow() + (TuskConfig.Ultimate.NoGainAfterUse or 10))
	end
	return true
end

-- G pressed. Returns true if the awakening handled it (the caller then
-- does nothing more); false = run the act's Ultimate the old way.
function BattleAwakening.onUltimate(S, player, state, aim, module)
	if not BattleAwakening.applies(player, state) then
		return false
	end
	local a = state.BattleAwake
	if not a then
		BattleAwakening.start(S, player, state)
		return true
	end
	if S.isBusy(state) then
		return true
	end
	-- The finisher: the act's own Ultimate.
	a.Finisher = true
	local ok, err = pcall(module.Ultimate, S, player, state, aim)
	if state.BattleAwake == a then
		a.Finisher = nil -- the Ultimate refused (no target, busy...): still awake
	end
	if not ok then
		warn("[Spin] Awakening finisher failed: " .. tostring(err))
	end
	return true
end

return BattleAwakening
```
