---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# UltimateKars

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `UltimateKars` (capitals matter) |

**What it does:** THE ULTIMATE LIFEFORM: Kars with the Red Stone of Aja (Act 42; back to Kars, Act 41, when he goes down). Wings, Hamon of his own, and a body that heals itself. Passive   ULTIMATE BODY: he heals a little every second and is always a bit faster M1        ULTIMATE COMBO: heavier blade blows Ability 1 HAMON OF THE ULTIMATE: a cone of golden Hamon lightning Ability 2 FEATHER BLADES: a fan of razor feathers from his wings Ability 3 FLESH SPIKES: bone spikes burst from the ground in a line Ultimate  RED STONE BEAM: the Stone of Aja focuses the sun into a great beam along his aim (unblockable) Numbers: TuskConfig.UltimateKars. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **UltimateKars**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	UltimateKars  (ServerScriptService.SpinServer.TuskActs.UltimateKars)

	THE ULTIMATE LIFEFORM: Kars with the Red Stone of Aja (Act 42; back to
	Kars, Act 41, when he goes down). Wings, Hamon of his own, and a body
	that heals itself.
	  Passive   ULTIMATE BODY: he heals a little every second and is always
	            a bit faster
	  M1        ULTIMATE COMBO: heavier blade blows
	  Ability 1 HAMON OF THE ULTIMATE: a cone of golden Hamon lightning
	  Ability 2 FEATHER BLADES: a fan of razor feathers from his wings
	  Ability 3 FLESH SPIKES: bone spikes burst from the ground in a line
	  Ultimate  RED STONE BEAM: the Stone of Aja focuses the sun into a
	            great beam along his aim (unblockable)
	Numbers: TuskConfig.UltimateKars. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local UK = {}
local cfg = TuskConfig.UltimateKars
local ACT = 42

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function UK.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: HAMON OF THE ULTIMATE
---------------------------------------------------------------------------
local function hamon(S, player, state, aim)
	local c = cfg.Hamon
	if not ready(S, player, state, "UltimateHamon", 1) then
		return
	end
	S.startCooldown(player, state, "UltimateHamon", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	S.fx("Ability", { Character = character, Act = ACT, Move = "Hamon", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local cosLimit = math.cos(math.rad(c.Cone / 2))
		local hits = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Range, 8)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local off = Moves.flat(tr.Position - r.Position)
				if off:Dot(dir) >= cosLimit then
					if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = "UltimateHamon" }) then
						table.insert(hits, tr.Position)
					end
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Hamon", Phase = "Fire", From = r.Position, Direction = dir, Range = c.Range, Cone = c.Cone, Hits = hits })
	end)
end

---------------------------------------------------------------------------
-- 2: FEATHER BLADES
---------------------------------------------------------------------------
local function feathers(S, player, state, aim)
	local c = cfg.Feathers
	if not ready(S, player, state, "Feathers", 2) then
		return
	end
	S.startCooldown(player, state, "Feathers", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local base = S.aim(aim, root)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Feathers", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local from = r.Position + Vector3.new(0, 1.5, 0)
		local count = {}
		local dirs = {}
		for i = 1, c.Count do
			local yaw = math.rad((i - (c.Count + 1) / 2) * c.Spread)
			local dir = (CFrame.lookAt(Vector3.new(), base) * CFrame.Angles(0, yaw, 0)).LookVector
			table.insert(dirs, dir)
			local mid = from + dir * (c.Range / 2)
			for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, c.Width + 2, c.Range), 4)) do
				if (count[target] or 0) < c.MaxPerTarget then
					count[target] = (count[target] or 0) + 1
					local tr = target:FindFirstChild("HumanoidRootPart")
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr and tr.Position, Source = "UltimateFeathers" })
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Feathers", Phase = "Fire", From = from, Directions = dirs, Range = c.Range })
	end)
end

---------------------------------------------------------------------------
-- 3: FLESH SPIKES
---------------------------------------------------------------------------
local function spikes(S, player, state, aim)
	local c = cfg.Spikes
	if not ready(S, player, state, "Spikes", 3) then
		return
	end
	S.startCooldown(player, state, "Spikes", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	local spots = {}
	for k, d in ipairs(c.Distances) do
		spots[k] = Moves.groundBelow(root.Position + dir * d, { character })
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "Spikes", Phase = "Wind", Windup = c.Windup })
	local hitAlready = {}
	for k, at in ipairs(spots) do
		task.delay(c.Windup + (k - 1) * c.Gap, function()
			if state.Life ~= life or not character.Parent then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(character, at + Vector3.new(0, 2, 0), c.Radius, 6)) do
				if not hitAlready[target] then
					hitAlready[target] = true
					local tr = target:FindFirstChild("HumanoidRootPart")
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr and tr.Position, Source = "UltimateSpikes" })
				end
			end
			S.fx("Ability", { Character = character, Act = ACT, Move = "Spikes", Phase = "Spike", Position = at, Index = k })
		end)
	end
end

function UK.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		hamon(S, player, state, aim)
	elseif slot == 2 then
		feathers(S, player, state, aim)
	elseif slot == 3 then
		spikes(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- RED STONE BEAM (ultimate)
---------------------------------------------------------------------------
function UK.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = S.aim(aim, root)
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	S.lock(state, u.Windup + 0.4)
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup, Direction = dir })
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
		local from = r.Position + Vector3.new(0, 1.5, 0)
		local mid = from + dir * (u.Length / 2)
		for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(u.Width, u.Width + 2, u.Length), 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr and tr.Position, Unblockable = true, Source = "RedStoneBeam" })
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Beam", From = from, Direction = dir, Length = u.Length, Width = u.Width })
	end)
end

function UK.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "UltimateBody", nil)
		end
	end
end

-- The passive: every half-second, everyone who's the Ultimate Lifeform heals and stays quick.
local started = false
function UK.Init(S)
	if started then
		return
	end
	started = true
	task.spawn(function()
		while true do
			task.wait(0.5)
			pcall(function()
				for player, state in pairs(S.States) do
					if state.Act == ACT then
						local character, hum = S.Adapter.getAlive(player)
						if character and hum and hum.Health > 0 then
							hum.Health = math.min(hum.MaxHealth, hum.Health + cfg.Passive.Regen * 0.5)
							if not state.UltimateBody or state.UltimateBody ~= character then
								state.UltimateBody = character
								S.Adapter.setMoveModifier(hum, "UltimateBody", cfg.Passive.Speed)
							end
						end
					elseif state.UltimateBody then
						local c = state.UltimateBody
						state.UltimateBody = nil
						local h = c and c.Parent and c:FindFirstChildOfClass("Humanoid")
						if h then
							S.Adapter.setMoveModifier(h, "UltimateBody", nil)
						end
					end
				end
			end)
		end
	end)
end

return UK
```
