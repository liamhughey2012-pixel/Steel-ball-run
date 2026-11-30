---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# SmoothOperators

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `SmoothOperators` (capitals matter) |

**What it does:** Dragona Joestar (Part 9) / SMOOTH OPERATORS: a swarm of tiny operators that pick things up and set them down somewhere else. M1        SWARM JABS: a flurry of little fists 1         SHIFT: the swarm grabs the nearest enemy, slides them a few studs (pulled in towards her, or yanked sideways when they're already close) and turns them round to face away 2         RELOCATE: their guard is carried off: they can't block for a few seconds and the next hit on them lands harder (CombatAdapter reads RelocatedUntil / RelocatedBonus) 3         SMOOTH SLIDE: a fast glide straight through enemies, nicking each one; untouchable while gliding Ultimate  OPERATORS SWARM: everyone in range is carried into one pile in front of her, then the whole swarm slams it down Numbers: TuskConfig.SmoothOperators. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **SmoothOperators**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActs.SmoothOperators  (ServerScriptService.SpinServer.TuskActs.SmoothOperators)

	Dragona Joestar (Part 9) / SMOOTH OPERATORS: a swarm of tiny operators
	that pick things up and set them down somewhere else.
	  M1        SWARM JABS: a flurry of little fists
	  1         SHIFT: the swarm grabs the nearest enemy, slides them a few
	            studs (pulled in towards her, or yanked sideways when
	            they're already close) and turns them round to face away
	  2         RELOCATE: their guard is carried off: they can't block for a
	            few seconds and the next hit on them lands harder
	            (CombatAdapter reads RelocatedUntil / RelocatedBonus)
	  3         SMOOTH SLIDE: a fast glide straight through enemies, nicking
	            each one; untouchable while gliding
	  Ultimate  OPERATORS SWARM: everyone in range is carried into one pile
	            in front of her, then the whole swarm slams it down
	Numbers: TuskConfig.SmoothOperators. All damage goes through S.hit.
]]

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Moves = require(script.Parent.Parent.TuskMoves)

local SmoothOperators = {}
local cfg = TuskConfig.SmoothOperators
local ACT = 47

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function SmoothOperators.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

-- Slide a character from A to B over `time` (a few pivots), facing `face`.
local function carry(target, from, to, face, time, steps)
	steps = steps or 5
	for k = 1, steps do
		task.delay(time * k / steps, function()
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if not tr then
				return
			end
			local p = from:Lerp(to, k / steps)
			target:PivotTo(CFrame.lookAt(p, p + face))
			tr.AssemblyLinearVelocity = Vector3.new()
		end)
	end
end

---------------------------------------------------------------------------
-- 1: SHIFT
---------------------------------------------------------------------------
local function shift(S, player, state, aim)
	local c = cfg.Shift
	if not ready(S, player, state, "Shift", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		S.startCooldown(player, state, "Shift", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Shift", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Shift", c.Cooldown, 1)
	S.lock(state, c.SlideTime + 0.15)
	local from = tr.Position
	local toMe = Moves.flat(root.Position - from)
	local gap = Vector3.new(root.Position.X - from.X, 0, root.Position.Z - from.Z).Magnitude
	local dir, mode
	if gap - c.Slide >= c.MinGap then
		dir, mode = toMe, "Pull" -- pulled in towards her
	else
		dir, mode = Vector3.new(-toMe.Z, 0, toMe.X) * (math.random() < 0.5 and -1 or 1), "Yank" -- yanked aside
	end
	local to = Moves.safeStep(target, tr, dir, c.Slide) or from
	-- Facing away from Dragona when they land.
	local away = Moves.flat(to - root.Position)
	if not S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = from, Source = "SmoothShift" }) then
		return -- (blocked by a perfect block, a teammate, untouchable...)
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "Shift", Phase = mode, Target = target, From = from, To = to, Time = c.SlideTime })
	carry(target, from, to, away, c.SlideTime)
	target:SetAttribute("SmoothTurnedUntil", now() + c.TurnTime)
end

---------------------------------------------------------------------------
-- 2: RELOCATE (their guard is moved somewhere else)
---------------------------------------------------------------------------
local function relocate(S, player, state, aim)
	local c = cfg.Relocate
	if not ready(S, player, state, "Relocate", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		S.startCooldown(player, state, "Relocate", c.MissCooldown, 2)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Relocate", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Relocate", c.Cooldown, 2)
	S.lock(state, 0.3)
	if not S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Unblockable = true, Source = "SmoothRelocate" }) then
		return
	end
	local t = now()
	-- No guard: drop any block they're holding and lock it out.
	local blockAttr = S.Adapter.Settings.BlockAttribute or "Blocking"
	if target:GetAttribute(blockAttr) then
		target:SetAttribute(blockAttr, nil)
		local hum = target:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "Block", nil)
		end
	end
	if (target:GetAttribute("GuardBrokenUntil") or 0) < t + c.Time then
		target:SetAttribute("GuardBrokenUntil", t + c.Time)
	end
	target:SetAttribute("RelocatedUntil", t + c.Time)
	target:SetAttribute("RelocatedBonus", c.Bonus)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Relocate", Phase = "Mark", Target = target, Time = c.Time })
end

---------------------------------------------------------------------------
-- 3: SMOOTH SLIDE
---------------------------------------------------------------------------
local function smoothSlide(S, player, state, aim)
	local c = cfg.SmoothSlide
	if not S.cooldownReady(player, state, "SmoothSlide", 3) or state.Charging then
		return
	end
	S.startCooldown(player, state, "SmoothSlide", c.Cooldown, 3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position
	local to = Moves.safeStep(character, root, dir, c.Distance) or from
	local iframes = S.Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute("SmoothSlideToken", token)
	character:SetAttribute(iframes, true)
	S.lock(state, c.Time + 0.05)
	S.fx("Ability", { Character = character, Act = ACT, Move = "SmoothSlide", Phase = "Glide", From = from, To = to, Time = c.Time })
	local hitList = {}
	for k = 1, c.Steps do
		task.delay(c.Time * k / c.Steps, function()
			local char, _, r = alive(S, player)
			if char ~= character or not r then
				return
			end
			local a = from:Lerp(to, (k - 1) / c.Steps)
			local b = from:Lerp(to, k / c.Steps)
			char:PivotTo(CFrame.lookAt(b, b + dir))
			r.AssemblyLinearVelocity = Vector3.new()
			local mid = (a + b) / 2
			local len = (b - a).Magnitude + 2
			for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, len), 8)) do
				if not hitList[target] then
					hitList[target] = true
					local tr = target:FindFirstChild("HumanoidRootPart")
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = tr and tr.Position or mid, Source = "SmoothSlide" })
				end
			end
		end)
	end
	task.delay(c.Time + c.IFramesAfter, function()
		if character.Parent and character:GetAttribute("SmoothSlideToken") == token then
			character:SetAttribute("SmoothSlideToken", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function SmoothOperators.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		shift(S, player, state, aim)
	elseif slot == 2 then
		relocate(S, player, state, aim)
	elseif slot == 3 then
		smoothSlide(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- OPERATORS SWARM (ultimate)
---------------------------------------------------------------------------
function SmoothOperators.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	if #S.Hitbox.inRadius(character, root.Position, u.Radius, u.MaxTargets) == 0 then
		if S.tell then
			S.tell(player, "Denied", { Reason = "NoTargets" })
		end
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	local total = u.Windup + u.Carry + u.Hold
	S.lock(state, total + 0.3)
	character:SetAttribute("Armored", true)
	local dir = Moves.flat(S.aim(aim, root))
	local pile = Moves.groundBelow(root.Position + dir * u.Ahead, { character }) + Vector3.new(0, 3, 0)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Swarm", Windup = u.Windup, Carry = u.Carry, Hold = u.Hold, Radius = u.Radius, Pile = pile })
	local carried = {}
	task.delay(u.Windup, function()
		if state.Life ~= life then
			return
		end
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, u.MaxTargets)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = 1, Stun = u.Carry + u.Hold + 0.2, Knockback = 0, Position = tr.Position, Unblockable = true, Source = "SmoothCarry" }) then
				table.insert(carried, target)
				-- Stacked into a heap: a little ring, rising as it fills.
				local n = #carried
				local a = n * 2.4
				local spot = pile + Vector3.new(math.cos(a) * 1.4, (n - 1) * 1.1, math.sin(a) * 1.4)
				carry(target, tr.Position, spot, Moves.flat(r.Position - spot), u.Carry, 6)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Carry", Pile = pile, Targets = carried, Time = u.Carry })
	end)
	task.delay(total, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		local char = alive(S, player)
		local slammed = {}
		for _, target in ipairs(carried) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = Moves.flat(tr.Position - pile), Position = tr.Position, Unblockable = true, Source = "SmoothSwarm" }) then
				table.insert(slammed, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Slam", Position = pile, Radius = 8, Targets = slammed })
	end)
end

function SmoothOperators.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("SmoothSlideToken") then
			character:SetAttribute("SmoothSlideToken", nil)
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
	end
end

return SmoothOperators
```
