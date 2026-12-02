---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# BGCombat

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `BGCombat` (capitals matter) |

**What it does:** Battlegrounds combat feel, shared by every character: FINISHER VARIANTS: the 4th M1 of a combo becomes an UPPERCUT (Space held: launched up and stunned long enough to follow them into the air) or a DOWNSLAM (in the air: driven into the ground and knocked down, with a crater). The client says which ("Up" / "Air"); the server only allows it while the attacker really is jumping or falling. Works for every character without touching their moves: TuskService's M1 call is wrapped here, and CombatAdapter changes the finisher's hits. EVASIVE (E): a 0-100 meter (the "Evasive" attribute) that fills as you take hits, and slowly on its own. When full, E breaks you out of a stun or combo: a moment you can't be hit, nearby attackers pushed off, and the meter empties. NPCs use it too, now and then. Numbers: TuskConfig.BGCombat.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BGCombat**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BGCombat  (ServerScriptService.SpinServer.BGCombat)

	Battlegrounds combat feel, shared by every character:
	  * FINISHER VARIANTS: the 4th M1 of a combo becomes an UPPERCUT (Space
	    held: launched up and stunned long enough to follow them into the air)
	    or a DOWNSLAM (in the air: driven into the ground and knocked down,
	    with a crater). The client says which ("Up" / "Air"); the server only
	    allows it while the attacker really is jumping or falling. Works for
	    every character without touching their moves: TuskService's M1 call is
	    wrapped here, and CombatAdapter changes the finisher's hits.
	  * EVASIVE (E): a 0-100 meter (the "Evasive" attribute) that fills as you
	    take hits, and slowly on its own. When full, E breaks you out of a
	    stun or combo: a moment you can't be hit, nearby attackers pushed off,
	    and the meter empties. NPCs use it too, now and then.
	Numbers: TuskConfig.BGCombat.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local BGCombat = {}
local S -- TuskService
local cfg = TuskConfig.BGCombat or {}
local FX

local function now()
	return workspace:GetServerTimeNow()
end

local function inAir(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	local st = humanoid:GetState()
	return st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping or humanoid.FloorMaterial == Enum.Material.Air
end

-- Space held: the jump has started (or is about to: Humanoid.Jump is set
-- by the jump key and the mobile jump button, and replicates).
local function jumping(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and (humanoid.Jump == true or inAir(character))
end
BGCombat.inAir, BGCombat.jumping = inAir, jumping

---------------------------------------------------------------------------
-- Finishers
---------------------------------------------------------------------------
-- Was this accepted M1 the 4th of the combo? Most characters keep the count
-- in state.Combo (1 -> 2 -> 3 -> 0, or 1..4); the rest are counted here.
local function wasFinisher(state, before, after)
	if type(after) == "number" and after ~= before then
		state.BGComboAct = state.Act
	end
	if state.BGComboAct == state.Act then
		return after ~= before and ((before == 3 and after == 0) or (type(after) == "number" and after >= 4))
	end
	local t = os.clock()
	if t - (state.BGLast or 0) > (cfg.ComboReset or 1.2) then
		state.BGCount = 0
	end
	state.BGCount = (state.BGCount or 0) + 1
	state.BGLast = t
	if state.BGCount >= 4 then
		state.BGCount = 0
		return true
	end
	return false
end

-- Wraps the character's own M1. `modifier` ("Up" / "Air") comes from the
-- client; it's only used if the attacker's body agrees.
function BGCombat.m1(player, state, modifier, call)
	local before, lockBefore = state.Combo, state.LockUntil
	call()
	if state.LockUntil == lockBefore then
		return nil -- the M1 didn't start (busy, charging...)
	end
	if not wasFinisher(state, before, state.Combo) then
		return nil
	end
	local character = state.Character
	local kind
	if modifier == "Up" and jumping(character) then
		kind = "Uppercut"
	elseif modifier == "Air" and inAir(character) then
		kind = "Downslam"
	end
	if character and character.Parent then
		character:SetAttribute("BGFinisher", kind)
		character:SetAttribute("BGFinisherUntil", kind and now() + (cfg.FinisherWindow or 0.8) or nil)
	end
	return kind
end

---------------------------------------------------------------------------
-- Evasive
---------------------------------------------------------------------------
local function ownerOf(character)
	local owner = Players:GetPlayerFromCharacter(character)
	if owner then
		return owner
	end
	for p, st in pairs(S and S.States or {}) do
		if st.Character == character then
			return p
		end
	end
	return nil
end

local function fighters()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		if not Players:GetPlayerFromCharacter(model) then
			table.insert(list, model)
		end
	end
	return list
end

-- Break out of a stun / combo. Returns true if it went off.
function BGCombat.burst(character, player)
	local Adapter = S.Adapter
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return false
	end
	if (character:GetAttribute("Evasive") or 0) < (cfg.EvasiveMax or 100) then
		if typeof(player) == "Instance" then
			S.tell(player, "Denied", { Reason = "EvasiveNotReady" })
		end
		return false
	end
	local t = now()
	local inCombo = Adapter.isStunned(character) or t - (character:GetAttribute("LastHitTakenAt") or -math.huge) <= (cfg.EvasiveComboWindow or 1.2)
	if not inCombo then
		return false
	end
	character:SetAttribute("Evasive", 0)
	Adapter.clearStun(humanoid, cfg.EvasiveStunImmunity or 0.8)
	for _, old in ipairs(root:GetChildren()) do
		if old.Name == "SpinKnockback" then
			old:Destroy()
		end
	end
	root.AssemblyLinearVelocity = Vector3.new()
	-- A moment nobody can hit them.
	local iframes = Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute(iframes, true)
	character:SetAttribute("EvasiveToken", token)
	task.delay(cfg.EvasiveIFrames or 0.6, function()
		if character:GetAttribute("EvasiveToken") == token then
			character:SetAttribute(iframes, nil)
			character:SetAttribute("EvasiveToken", nil)
		end
	end)
	-- Everyone close is pushed off (no damage).
	local radius = cfg.EvasiveRadius or 12
	for _, other in ipairs(fighters()) do
		local orr = other ~= character and other:FindFirstChild("HumanoidRootPart")
		if orr and (orr.Position - root.Position).Magnitude <= radius and Adapter.canBeHit(player, other) then
			Adapter.applyKnockback(other, orr.Position - root.Position, cfg.EvasivePush or 45, cfg.EvasiveLift or 12)
		end
	end
	if FX then
		FX:FireAllClients("Evasive", { Character = character, Position = root.Position, Radius = radius })
	end
	Adapter.emit("Evasive", character)
	return true
end

function BGCombat.evasive(player, state)
	local character = state and state.Character
	if typeof(player) == "Instance" then
		character = player.Character
	end
	return BGCombat.burst(character, player)
end

-- Meter: slow refill on its own; NPCs sometimes break out when they can.
local carry = setmetatable({}, { __mode = "k" }) -- [character] = fractional meter
local function tick(dt)
	local max = cfg.EvasiveMax or 100
	for _, character in ipairs(fighters()) do
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			local meter = character:GetAttribute("Evasive")
			if meter == nil then
				meter = 0
				character:SetAttribute("Evasive", 0)
			end
			if meter < max then
				-- (The attribute holds whole numbers; the fraction is kept here.
				-- If something else changed the meter, start from that.)
				local v = carry[character]
				if v == nil or math.floor(v) ~= math.floor(meter) then
					v = meter
				end
				v = math.min(max, v + (cfg.EvasiveRegen or 1.5) * dt)
				carry[character] = v
				if math.floor(v) ~= math.floor(meter) then
					character:SetAttribute("Evasive", math.floor(v))
				end
			elseif not Players:GetPlayerFromCharacter(character) and S.Adapter.isStunned(character)
				and math.random() < (cfg.NPCEvasiveChance or 0.2) then
				BGCombat.burst(character, ownerOf(character))
			end
		end
	end
end

-- A hit was taken (CombatAdapter): the meter fills.
function BGCombat.onHitTaken(target, damage)
	if damage <= 0 then
		return
	end
	local meter = target:GetAttribute("Evasive") or 0
	local max = cfg.EvasiveMax or 100
	target:SetAttribute("LastHitTakenAt", now())
	if meter < max then
		target:SetAttribute("Evasive", math.min(max, math.floor(meter) + (cfg.EvasivePerHit or 8)))
	end
end

function BGCombat.init(TuskService)
	S = TuskService
	FX = Net.get("SpinFX")
	S.Adapter.BGCombat = BGCombat
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= 0.25 then
			tick(acc)
			acc = 0
		end
	end)
end

return BGCombat
```
