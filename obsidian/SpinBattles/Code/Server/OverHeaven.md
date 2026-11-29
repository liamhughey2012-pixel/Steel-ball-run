---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# OverHeaven

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `OverHeaven` (capitals matter) |

**What it does:** THE WORLD OVER HEAVEN: DIO who reached Heaven (Act 39; back to The World, Act 21, when he goes down). His power: OVERWRITING REALITY. THE WAY THERE: DIO (Act 21) gathers parts of the SAINT'S CORPSE (TuskConfig.OverHeaven.CorpseParts, 3). With the last one, a cutscene (he can't be hurt while it plays; WorldFX "OverHeaven" Phase "Ascend"), then The World becomes THE WORLD OVER HEAVEN. M1        OVER HEAVEN COMBO: heavier blows; the 4th crackles with holy light and launches Ability 1 OVERWRITE PUNCH: he's in front of the nearest enemy at once with a punch that OVERWRITES them: hurt, stunned, and their abilities are gone for a while (Silenced) Ability 2 HEAVENLY LIGHTNING: bolts of holy lightning walk out along his aim, one after another Ability 3 REALITY OVERWRITE: reality is rewritten round him: his wounds close, what holds him back is cleared, and if an enemy is in front he's suddenly behind them Ultimate  OVER HEAVEN: a bigger, longer time stop (DIO's, shared from TuskActs/Dio), and just before it ends every frozen enemy is OVERWRITTEN at once: unblockable, and Silenced Numbers: TuskConfig.OverHeaven. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OverHeaven**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OverHeaven  (ServerScriptService.SpinServer.TuskActs.OverHeaven)

	THE WORLD OVER HEAVEN: DIO who reached Heaven (Act 39; back to The
	World, Act 21, when he goes down). His power: OVERWRITING REALITY.
	THE WAY THERE: DIO (Act 21) gathers parts of the SAINT'S CORPSE
	(TuskConfig.OverHeaven.CorpseParts, 3). With the last one, a cutscene
	(he can't be hurt while it plays; WorldFX "OverHeaven" Phase "Ascend"),
	then The World becomes THE WORLD OVER HEAVEN.
	  M1        OVER HEAVEN COMBO: heavier blows; the 4th crackles with
	            holy light and launches
	  Ability 1 OVERWRITE PUNCH: he's in front of the nearest enemy at once
	            with a punch that OVERWRITES them: hurt, stunned, and their
	            abilities are gone for a while (Silenced)
	  Ability 2 HEAVENLY LIGHTNING: bolts of holy lightning walk out along
	            his aim, one after another
	  Ability 3 REALITY OVERWRITE: reality is rewritten round him: his
	            wounds close, what holds him back is cleared, and if an enemy
	            is in front he's suddenly behind them
	  Ultimate  OVER HEAVEN: a bigger, longer time stop (DIO's, shared from
	            TuskActs/Dio), and just before it ends every frozen enemy is
	            OVERWRITTEN at once: unblockable, and Silenced
	Numbers: TuskConfig.OverHeaven. All damage goes through S.hit.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local Moves = require(script.Parent.Parent.TuskMoves)
local Dio = require(script.Parent.Dio)

local OverHeaven = {}
local cfg = TuskConfig.OverHeaven
local ACT, DIO = 39, 21

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function silence(target, seconds)
	local s = now() + seconds
	if (target:GetAttribute("SilencedUntil") or 0) < s then
		target:SetAttribute("SilencedUntil", s)
	end
end

local function face(root, at)
	local flat = Vector3.new(at.X, root.Position.Y, at.Z)
	if (flat - root.Position).Magnitude > 0.1 then
		root.CFrame = CFrame.lookAt(root.Position, flat)
	end
end

function OverHeaven.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: OVERWRITE PUNCH
---------------------------------------------------------------------------
local function overwritePunch(S, player, state, aim)
	local c = cfg.OverwritePunch
	if not ready(S, player, state, "OverwritePunch", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local dir = S.aim(aim, root)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, dir)
	S.startCooldown(player, state, "OverwritePunch", target and c.Cooldown or c.MissCooldown, 1)
	S.lock(state, c.Windup + 0.3)
	local life = state.Life
	local from = root.Position
	-- He's simply there: in front of them (or a short step ahead on a miss).
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	local dest
	if tr then
		local back = Vector3.new(from.X - tr.Position.X, 0, from.Z - tr.Position.Z)
		back = back.Magnitude > 0.1 and back.Unit or -Moves.flat(dir)
		dest = tr.Position + back * 3
	else
		dest = Moves.safeStep(character, root, dir, c.MissStep)
	end
	if dest then
		root.CFrame = CFrame.lookAt(dest, Vector3.new((tr and tr.Position or dest + Moves.flat(dir)).X, dest.Y, (tr and tr.Position or dest + Moves.flat(dir)).Z))
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "OverwritePunch", Phase = "Blink", From = from, To = root.Position, Target = target, Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local _, _, r = alive(S, player)
		if target and target.Parent and tr then
			face(r, tr.Position)
			local d = Moves.flat(tr.Position - r.Position)
			if (tr.Position - r.Position).Magnitude <= c.Reach and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = d, Position = tr.Position, Source = "OverwritePunch" }) then
				silence(target, c.Silence)
				S.fx("Ability", { Character = character, Act = ACT, Move = "OverwritePunch", Phase = "Hit", Target = target, Position = tr.Position, Silence = c.Silence })
				return
			end
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "OverwritePunch", Phase = "Whiff", Position = r.Position + r.CFrame.LookVector * 3 })
	end)
end

---------------------------------------------------------------------------
-- 2: HEAVENLY LIGHTNING
---------------------------------------------------------------------------
local function heavenlyLightning(S, player, state, aim)
	local c = cfg.HeavenlyLightning
	if not ready(S, player, state, "HeavenlyLightning", 2) then
		return
	end
	S.startCooldown(player, state, "HeavenlyLightning", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	local spots = {}
	for k, d in ipairs(c.Distances) do
		spots[k] = Moves.groundBelow(root.Position + dir * d, { character })
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "HeavenlyLightning", Phase = "Mark", Spots = spots, Windup = c.Windup, Gap = c.Gap, Radius = c.Radius })
	for k, at in ipairs(spots) do
		task.delay(c.Windup + (k - 1) * c.Gap, function()
			if state.Life ~= life or not character.Parent then
				return
			end
			local last = k == #spots
			Moves.aoe(S, player, at + Vector3.new(0, 2, 0), last and c.Radius * 1.3 or c.Radius, {
				Damage = last and c.LastDamage or c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Source = "HeavenlyLightning",
			}, 6)
			S.fx("Ability", { Character = character, Act = ACT, Move = "HeavenlyLightning", Phase = "Strike", Position = at, Index = k, Last = last, Radius = last and c.Radius * 1.3 or c.Radius })
		end)
	end
end

---------------------------------------------------------------------------
-- 3: REALITY OVERWRITE
---------------------------------------------------------------------------
local function realityOverwrite(S, player, state, aim)
	local c = cfg.RealityOverwrite
	if not ready(S, player, state, "RealityOverwrite", 3) then
		return
	end
	S.startCooldown(player, state, "RealityOverwrite", c.Cooldown, 3)
	S.lock(state, 0.25)
	local character, humanoid, root = alive(S, player)
	local from = root.Position
	-- His wounds never happened; whatever was holding him back is gone.
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + c.Heal)
	character:SetAttribute("SilencedUntil", nil)
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local token = tostring({})
	character:SetAttribute(iframes, true)
	character:SetAttribute("OverwriteToken", token)
	task.delay(c.IFrames, function()
		if character.Parent and character:GetAttribute("OverwriteToken") == token then
			character:SetAttribute("OverwriteToken", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
	-- ...and if an enemy is in front, he was always standing behind them.
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, S.aim(aim, root))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if tr then
		local behind = tr.Position - Moves.flat(tr.CFrame.LookVector) * c.Behind
		root.CFrame = CFrame.lookAt(behind, Vector3.new(tr.Position.X, behind.Y, tr.Position.Z))
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "RealityOverwrite", Phase = "Rewrite", From = from, To = root.Position, Target = target, Heal = c.Heal })
end

function OverHeaven.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		overwritePunch(S, player, state, aim)
	elseif slot == 2 then
		heavenlyLightning(S, player, state, aim)
	elseif slot == 3 then
		realityOverwrite(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- OVER HEAVEN (ultimate): the time stop, then reality overwritten
---------------------------------------------------------------------------
function OverHeaven.Ultimate(S, player, state, aim)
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
	-- (untouchable while the cutscene plays)
	character:SetAttribute(iframes, true)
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
		Dio.timeStop(S, player, state, {
			Act = ACT,
			Config = u,
			Slots = { OverwritePunch = 1, HeavenlyLightning = 2, RealityOverwrite = 3 },
			BeforeEnd = u.OverwriteAt,
			-- OVERWRITE: every frozen enemy, all at once.
			OnBeforeEnd = function(char, stop)
				local hits = {}
				for _, target in ipairs(stop.Frozen) do
					local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
					local hum = target.Parent and target:FindFirstChildOfClass("Humanoid")
					if tr and hum and hum.Health > 0 then
						local away = Moves.flat(tr.Position - stop.Center)
						if S.hit(player, target, { Damage = u.OverwriteDamage, Stun = u.OverwriteStun, Knockback = u.OverwriteKnockback, Direction = away, Position = tr.Position, Unblockable = true, Source = "OverHeaven" }) then
							silence(target, u.OverwriteSilence)
							table.insert(hits, target)
						end
					end
				end
				S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Overwrite", Position = stop.Center, Targets = hits })
			end,
		})
	end)
end

function OverHeaven.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		Dio.endTimeStop(S, character)
	end
end

---------------------------------------------------------------------------
-- THE WAY TO HEAVEN: DIO with enough of the Saint's Corpse ascends.
---------------------------------------------------------------------------
local ascending = setmetatable({}, { __mode = "k" }) -- [player] = true while the cutscene plays
local told = setmetatable({}, { __mode = "k" }) -- [player] = parts count last told
local WorldFX

local function tell(player, data)
	WorldFX = WorldFX or Net.get("WorldFX")
	if typeof(player) == "Instance" then
		WorldFX:FireClient(player, "OverHeaven", data)
	end
end

local function ascend(S, player, character)
	local time = cfg.CutsceneTime
	ascending[player] = true
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local token = tostring({})
	character:SetAttribute("OverHeavenToken", token)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	local state = S.States[player]
	if state and S.lock then
		S.lock(state, time)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("OverHeaven", { Phase = "Ascend", Player = player.UserId, Name = player.DisplayName, Character = character, Position = root and root.Position, Time = time })
	task.delay(time, function()
		ascending[player] = nil
		if character.Parent and character:GetAttribute("OverHeavenToken") == token then
			character:SetAttribute("OverHeavenToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		local st = S.States[player]
		local hum = character:FindFirstChildOfClass("Humanoid")
		if player.Character == character and hum and hum.Health > 0 and st and st.Act == DIO then
			S.select(player, ACT, true)
			WorldFX:FireAllClients("OverHeaven", { Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
		end
	end)
end
OverHeaven.ascend = ascend

function OverHeaven.check(S, Corpse)
	local need = cfg.CorpseParts
	for player, state in pairs(S.States) do
		if typeof(player) == "Instance" and player:IsA("Player") and not ascending[player] then
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			local have = Corpse.holding(player)
			if state.Act == DIO and hum and hum.Health > 0 then
				if have >= need then
					told[player] = nil
					ascend(S, player, character)
				elseif have > 0 and told[player] ~= have then
					told[player] = have
					tell(player, { Phase = "Progress", Have = have, Need = need })
				end
			end
		end
	end
	for player in pairs(told) do
		if not player.Parent then
			told[player] = nil
		end
	end
end

local started = false
function OverHeaven.Init(S)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	local ok, Corpse = pcall(function()
		return require(script.Parent.Parent.CorpseService)
	end)
	if not ok or not Corpse or not Corpse.holding then
		warn("[OverHeaven] no CorpseService: DIO can't reach Heaven")
		return
	end
	task.spawn(function()
		while true do
			pcall(OverHeaven.check, S, Corpse)
			task.wait(1)
		end
	end)
end

return OverHeaven
```
