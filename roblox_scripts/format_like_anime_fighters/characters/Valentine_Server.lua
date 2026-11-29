--[[
	Valentine_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Funny Valentine: D4C (Dirty Deeds Done Dirt Cheap), and D4C -Love Train- with the complete Saint's Corpse.
	Its other half is Valentine_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.LoveTrain = {
	Passive = { -- THE GAP OF LIGHT: he only takes part of every hit; the rest lands on the nearest other enemy
		Keep = 0.45, -- the share of each hit that reaches him
		Share = 0.8, -- how much of the rest lands on someone else
		Range = 80, -- how far away that someone can be
	},
	M1 = { -- LOVE TRAIN COMBO: D4C's chops with light behind them; the 4th is a blow of light that launches
		Interval = 0.27, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 4,
		Hits = {
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.8, Stun = 0.5, Knockback = 6 },
			{ Damage = 9, Stun = 0.65, Knockback = 50, Launch = 18, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	Rail = { -- 1: LIGHT RAIL: glide forward inside the wall of light (untouchable); everyone passed through is struck
		Cooldown = 9, Distance = 34, Time = 0.45,
		Width = 5, Damage = 10, Stun = 0.9, Knockback = 24, Launch = 12,
	},
	Transfer = { -- 2: MISFORTUNE TRANSFER: everything he was hit for lately lands on the nearest enemy in front; he heals
		Cooldown = 15, Windup = 0.35, Range = 45, Cone = 80,
		Window = 8, -- seconds of damage it remembers
		MinDamage = 8, MaxDamage = 45,
		Stun = 1.4, Knockback = 30,
		HealShare = 0.5, -- he gets back this much of it
	},
	Hop = { -- 3: DIMENSION HOP: LOVE TRAIN: gone into the next world (untouchable), out right behind the nearest enemy; D4C strikes three times
		Cooldown = 11, Range = 45, Cone = 80,
		Wrap = 0.35, -- the light wraps him; he's gone this long
		Hits = 3, Gap = 0.2,
		Damage = 6, Stun = 0.5,
		LastDamage = 9, LastStun = 0.9, LastKnockback = 40, LastLaunch = 14,
	},
	Marks = { -- MISFORTUNE: whoever Love Train strikes is marked
		Time = 8,
		DamageTaken = 1.15, -- marked enemies take this much more from everyone
		SeekRange = 150, -- the shed misfortune seeks out marked enemies this far away first (and the ultimate's end strikes them)
		TransferBonus = 1.5, -- Misfortune Transfer on a marked enemy
	},
	Spears = { -- the ultimate opens with these: five spears of light fan out; each strikes the first enemy in its path
		Cooldown = 10, Windup = 0.3,
		Count = 5, Spread = 50, Range = 45, Width = 2.5,
		Damage = 9, Stun = 0.8, Knockback = 20,
	},
	Ultimate = { -- LOVE TRAIN: THE CHOSEN ONE: nothing reaches him at all; light pulses misfortune into everyone near; a burst at the end
		Windup = 0.7, Duration = 7,
		SpeedMultiplier = 1.25,
		PulseEvery = 1, PulseRadius = 22, PulseDamage = 5, PulseStun = 0.5,
		BurstRadius = 22, BurstDamage = 16, BurstStun = 1, BurstKnockback = 50,
		MarkedDamage = 12, MarkedStun = 1.2, -- at the end, every marked enemy within Marks.SeekRange
	},
}
TuskConfig.Valentine = {
	M1 = { -- DIRTY DEEDS COMBO: D4C's chops with him; the 4th wraps them in a flag (a long stun, little knockback: follow up!)
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.08,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 6, Stun = 0.95, Knockback = 6, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	DimensionHop = { -- a flag sweeps over him; he steps out of another world behind the nearest enemy
		Cooldown = 7, Windup = 0.3, -- can't be hit while between worlds
		Range = 40, Cone = 80, -- finds an enemy in front this close
		Distance = 26, -- with nobody to hop to, he goes this far ahead
		Damage = 4, Stun = 0.6, Knockback = 4, StrikeRange = 7,
		SecondDamage = 4, SecondDelay = 0.18, SecondKnockback = 16, -- D4C follows up with a second chop
		ReturnWindow = 4, -- press again within this long to hop back through the flag he left
		FlagSlamRadius = 7, FlagSlamDamage = 6, FlagSlamStun = 0.6, -- hopping back slams the flag shut on whoever's near it
	},
	ParallelClone = { -- a Valentine from another world joins the fight for a while
		Cooldown = 12, Windup = 0.3,
		Duration = 7, Speed = 20, Range = 50,
		PunchRange = 4.5, PunchEvery = 0.75, MaxPunches = 6,
		Damage = 3.5, Stun = 0.45, Knockback = 4,
		SwapAt = 0.25, SwapHeal = 0.3, -- nearly beaten while it's out: they swap places and he's healed (once)
		ManualSwapIFrames = 0.25, -- press 2 again while it's out: trade places with it (once)
	},
	MengerSponge = { -- their other-world self appears beside them: they crumble into cubes
		Cooldown = 13, MissCooldown = 3, Windup = 0.3,
		Range = 18, Cone = 60,
		Damage = 4, Stun = 0.6,
		Time = 3, Tick = 0.4, TickDamage = 1, TickGrowth = 0.08, Slow = 0.55,
		FinalDamage = 6, FinalKnockback = 25, FinalStun = 0.7,
		DoubleOffset = 3.5, Leash = 10, -- they only crumble near their double: run from it to escape
		BurstRadius = 7, BurstDamage = 5, -- the burst hits enemies right next to them too
		SpreadRange = 12, SpreadTime = 1.6, SpreadTickDamage = 1.2, SpreadFinal = 4, -- ...and the cubes start crumbling the nearest other enemy
	},
	Ultimate = { -- D4C LOVE TRAIN: a wall of light; hits on him are cancelled and the misfortune lands on someone else
		Windup = 0.7, Duration = 6,
		RedirectRange = 30, RedirectShare = 0.8, RedirectMin = 3, RedirectEvery = 0.15,
		RedirectHeal = 2, -- each redirected hit heals him
		SpeedMultiplier = 1.2,
		PulseRadius = 14, PulseDamage = 8, PulseKnockback = 40, PulseStun = 0.6,
		PulsePerRedirect = 1.5, PulseBonusMax = 12, -- the end pulse grows with every hit it turned away
	},
}
		return TuskConfig
	end)()
	local warned = false
	__withTuskDefaults = function(cfg)
		if type(cfg) ~= "table" then
			return defaults
		end
		for k, v in pairs(defaults) do
			if cfg[k] == nil then
				cfg[k] = v
				if not warned then
					warned = true
					warn("[Spin] ReplicatedStorage.TuskConfig is older than this script (it has no TuskConfig." .. tostring(k) .. "). Using the defaults built into the script for now: replace TuskConfig with the newest version.")
				end
			end
		end
		return cfg
	end
end
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "valentine" or __expect.Side ~= "server") then
		error("this is the code for Valentine_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Valentine_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: LoveTrain
-- ======================================================================
__modules["LoveTrain"] = function()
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

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Registry = __require("TuskActRegistry")
local Moves = __require("TuskMoves")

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
end

-- ======================================================================
-- MODULE: Valentine
-- ======================================================================
__modules["Valentine"] = function()
--[[
	Valentine  (ServerScriptService.SpinServer.TuskActs.Valentine)

	Funny Valentine: D4C (Dirty Deeds Done Dirt Cheap). Sandwiched between
	two things (a flag wrapped round him) he slips into a parallel world and
	out again somewhere else; he brings people across from other worlds;
	and with Love Train, misfortune can't reach him: it lands on someone
	else. Registered as "Act" 13 so it reuses the Tusk ability system.
	  M1        DIRTY DEEDS COMBO: D4C chops with him; the 4th hit wraps them
	            in a flag (a long stun, little knockback: follow up!)
	  Ability 1 DIMENSION HOP: a flag sweeps over him (he can't be hit while
	            he's between worlds) and he steps out behind the nearest enemy
	            in front, D4C chopping them twice; with nobody there, he hops
	            ahead. He leaves a flag where he was: press again within 4 s
	            to hop back, and the flag slams shut on whoever's near it
	  Ability 2 PARALLEL VALENTINE: a Valentine from another world joins the
	            fight for a few seconds, chasing and punching the nearest enemy.
	            Press 2 again to TRADE PLACES with it (once). If he's nearly
	            beaten while it's out, they swap: he takes its place (healed)
	  Ability 3 MENGER SPONGE: the nearest enemy's other-world self appears
	            beside them: two of the same person can't exist together, so
	            they crumble into cubes (slowed, ticks of damage), then burst,
	            hitting whoever's next to them, and the cubes spread to the
	            nearest other enemy. They only crumble near their double:
	            running away from it ends it
	  Ultimate  D4C LOVE TRAIN: a wall of light: every hit on him is
	            cancelled and the misfortune lands on the nearest enemy
	            instead (healing him a little); he moves faster; it ends with
	            a pulse of light that grows with every hit it turned away
Numbers: TuskConfig.Valentine. All damage goes through S.hit (CombatAdapter).
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Valentine = {}
local cfg = TuskConfig.Valentine
local ACT = 13

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function Valentine.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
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

-- Nearest enemy (optionally only in a cone in front).
local function nearest(S, character, root, range, direction, cone)
	local look = direction and Moves.flat(direction)
	local cosLimit = cone and math.cos(math.rad(cone / 2))
	local best, bestD
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, range, 8)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		local hum = target:FindFirstChildOfClass("Humanoid")
		if tr and hum and hum.Health > 0 and S.Adapter.canBeHit(nil, target) then
			local offset = tr.Position - root.Position
			local f = Vector3.new(offset.X, 0, offset.Z)
			if not look or f.Magnitude < 1 or f.Unit:Dot(look) >= cosLimit then
				if not bestD or offset.Magnitude < bestD then
					best, bestD = target, offset.Magnitude
				end
			end
		end
	end
	return best
end

---------------------------------------------------------------------------
-- DIMENSION HOP
---------------------------------------------------------------------------
-- Step out of another world at `to` (shared by the hop and the hop back).
local function hopThrough(S, player, state, c, to, facing, onArrive)
	local character, _, root = alive(S, player)
	local life = state.Life
	S.lock(state, c.Windup + 0.3)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute(iframes, true)
	S.fx("Ability", { Character = character, Act = ACT, Move = "DimensionHop", Phase = "Wrap", Position = root.Position, Windup = c.Windup })
	task.delay(c.Windup, function()
		character:SetAttribute(iframes, nil)
		if not S.stillValid(player, state, life) then
			return
		end
		local char = alive(S, player)
		local dest, face = to(), facing()
		local flatFace = Vector3.new(face.X, dest.Y, face.Z)
		char:PivotTo((flatFace - dest).Magnitude > 0.1 and CFrame.lookAt(dest, flatFace) or CFrame.new(dest))
		S.fx("Ability", { Character = char, Act = ACT, Move = "DimensionHop", Phase = "Unwrap", Position = dest })
		if onArrive then
			onArrive(char, dest)
		end
	end)
end

local function dimensionHop(S, player, state, aim)
	local c = cfg.DimensionHop
	-- Hop back through the flag he left (doesn't need the cooldown).
	local back = state.HopReturn
	if back and now() < back.Until and not S.isBusy(state) and not state.Charging then
		state.HopReturn = nil
		local character = alive(S, player)
		S.fx("Ability", { Character = character, Act = ACT, Move = "DimensionHop", Phase = "AnchorGone" })
		hopThrough(S, player, state, c, function()
			return back.Pos
		end, function()
			return back.Pos + back.Facing
		end, function(_, dest)
			-- The flag slams shut on whoever's standing near it.
			Moves.aoe(S, player, dest, c.FlagSlamRadius, { Damage = c.FlagSlamDamage, Stun = c.FlagSlamStun, Knockback = 18, Source = "ValentineHop" }, 6)
			S.fx("Ability", { Act = ACT, Move = "DimensionHop", Phase = "FlagSlam", Position = dest, Radius = c.FlagSlamRadius })
		end)
		return
	end
	if not ready(S, player, state, "DimensionHop", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local direction = Moves.flat(S.aim(aim, root))
	-- Where he'll step out: behind the nearest enemy in front, or straight ahead.
	local target = nearest(S, character, root, c.Range, direction, c.Cone)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	local destination, facing
	if tr then
		local behind = -Moves.flat(tr.CFrame.LookVector)
		destination = Moves.safeStep(character, tr, behind, 5) or Moves.safeStep(character, tr, -behind, 5)
		facing = tr.Position
	end
	if not destination then
		target, tr = nil, nil
		destination = Moves.safeStep(character, root, direction, c.Distance)
		facing = destination and destination + direction
	end
	if not destination then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "DimensionHop", c.Cooldown, 1)
	-- He leaves a flag where he was: press again soon to hop back to it.
	local from, fromFacing = root.Position, Moves.flat(root.CFrame.LookVector)
	hopThrough(S, player, state, c, function()
		-- The target may have moved: step out behind where they are now.
		if tr and tr.Parent then
			local behind = -Moves.flat(tr.CFrame.LookVector)
			destination = Moves.safeStep(alive(S, player), tr, behind, 5) or destination
			facing = tr.Position
		end
		return destination
	end, function()
		return facing
	end, function(char, dest)
		state.HopReturn = { Pos = from, Facing = fromFacing, Until = now() + c.ReturnWindow }
		S.fx("Ability", { Character = char, Act = ACT, Move = "DimensionHop", Phase = "Anchor", Position = from, Duration = c.ReturnWindow })
		-- Out of the other world: a strike at whoever he came for.
		if target and tr and (tr.Position - dest).Magnitude <= c.StrikeRange then
			S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = tr.Position - dest, Position = tr.Position, Source = "ValentineHop" })
			-- D4C follows up with a second chop.
			task.delay(c.SecondDelay, function()
				local _, _, r2 = alive(S, player)
				if r2 and tr.Parent and (tr.Position - r2.Position).Magnitude <= c.StrikeRange + 2 then
					S.hit(player, target, { Damage = c.SecondDamage, Stun = c.Stun, Knockback = c.SecondKnockback, Direction = tr.Position - r2.Position, Position = tr.Position, Source = "ValentineHop" })
					S.fx("Ability", { Character = char, Act = ACT, Move = "DimensionHop", Phase = "Chop", Position = tr.Position })
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- PARALLEL VALENTINE: a Valentine from another world fights with him
---------------------------------------------------------------------------
local nextClone = 0

local function parallelClone(S, player, state)
	local c = cfg.ParallelClone
	-- Pressed again while it's out: trade places with it (once).
	local ctl = state.CloneCtl
	if ctl and ctl.Swap and not S.isBusy(state) and not state.Charging then
		ctl.Swap()
		return
	end
	if not ready(S, player, state, "ParallelClone", 2) then
		return
	end
	S.startCooldown(player, state, "ParallelClone", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "ParallelClone", Phase = "Call", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		nextClone = nextClone + 1
		local id = nextClone
		local pos = (r.CFrame * CFrame.new(-3, 0, 0)).Position
		local untilT = now() + c.Duration
		char:SetAttribute("ParallelCloneUntil", untilT)
		S.fx("Ability", { Character = char, Act = ACT, Move = "ParallelClone", Phase = "Arrive", Id = id, From = pos, Duration = c.Duration, Speed = c.Speed })
		local born = now()
		local punches, nextPunch, target = 0, 0, nil
		local step = 0.1
		local swapped = false
		local ctl = {}
		state.CloneCtl = ctl
		ctl.Swap = function()
			local _, _, myRoot = alive(S, player)
			if not myRoot or state.Life ~= life then
				return
			end
			ctl.Swap = nil -- once
			local old = myRoot.Position
			local at = Vector3.new(pos.X, old.Y, pos.Z)
			local iframes = S.Adapter.Settings.IFrameAttribute
			char:SetAttribute(iframes, true)
			task.delay(c.ManualSwapIFrames, function()
				char:SetAttribute(iframes, nil)
			end)
			char:PivotTo(CFrame.lookAt(at, at + Moves.flat(myRoot.CFrame.LookVector)))
			pos = Vector3.new(old.X, pos.Y, old.Z)
			S.fx("Ability", { Character = char, Act = ACT, Move = "ParallelClone", Phase = "Trade", Id = id, From = old, To = at })
		end
		local function finished()
			if state.CloneCtl == ctl then
				state.CloneCtl = nil
			end
		end
		local function tick()
			local _, myHum, myRoot = alive(S, player)
			-- Nearly beaten while his other self is out: they swap places.
			if myHum and myRoot and not swapped and myHum.Health > 0 and myHum.Health <= myHum.MaxHealth * c.SwapAt and state.Life == life then
				swapped = true
				local old = myRoot.Position
				myHum.Health = math.min(myHum.MaxHealth, myHum.Health + myHum.MaxHealth * c.SwapHeal)
				local at = Vector3.new(pos.X, old.Y, pos.Z)
				char:PivotTo(CFrame.lookAt(at, at + Moves.flat(myRoot.CFrame.LookVector)))
				char:SetAttribute("ParallelCloneUntil", nil)
				S.fx("Ability", { Character = char, Act = ACT, Move = "ParallelClone", Phase = "Swap", Id = id, From = old, To = at })
				finished()
				return
			end
			if not myRoot or state.Life ~= life or now() - born > c.Duration or punches >= c.MaxPunches then
				char:SetAttribute("ParallelCloneUntil", nil)
				S.fx("Ability", { Act = ACT, Move = "ParallelClone", Phase = "Leave", Id = id, Position = pos })
				finished()
				return
			end
			-- Pick the enemy nearest to Valentine (re-picked as they move).
			local pick = nearest(S, char, myRoot, c.Range)
			if pick ~= target then
				target = pick
				S.fx("Ability", { Act = ACT, Move = "ParallelClone", Phase = "Chase", Id = id, Target = target, From = pos })
			end
			local tr = target and target:FindFirstChild("HumanoidRootPart")
			local goal = tr and tr.Position or (myRoot.CFrame * CFrame.new(-3, 0, 2)).Position
			local to = goal - pos
			local reach = tr and c.PunchRange or 2
			if to.Magnitude > reach then
				pos = pos + to.Unit * math.min(c.Speed * step, to.Magnitude - reach * 0.8)
			elseif tr and now() >= nextPunch then
				nextPunch = now() + c.PunchEvery
				punches = punches + 1
				S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = to, Position = tr.Position, Source = "ValentineClone" })
				S.fx("Ability", { Act = ACT, Move = "ParallelClone", Phase = "Punch", Id = id, Position = tr.Position, From = pos })
			end
			task.delay(step, tick)
		end
		tick()
	end)
end

---------------------------------------------------------------------------
-- MENGER SPONGE: their other-world self appears and they crumble into cubes
---------------------------------------------------------------------------
local function mengerSponge(S, player, state, aim)
	local c = cfg.MengerSponge
	if not ready(S, player, state, "MengerSponge", 3) then
		return
	end
	S.startCooldown(player, state, "MengerSponge", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.25)
	local character, _, root = alive(S, player)
	local direction = S.aim(aim, root)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "MengerSponge", Phase = "Cast", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local target = nearest(S, char, r, c.Range, direction, c.Cone)
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not tr or not S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = direction, Position = tr.Position, Source = "ValentineMenger" }) then
			S.startCooldown(player, state, "MengerSponge", c.MissCooldown, 3)
			S.fx("Ability", { Character = char, Act = ACT, Move = "MengerSponge", Phase = "Miss", Direction = direction })
			return
		end
		local untilT = now() + c.Time
		local token = tostring({}) -- only this cast's ticks may act (a newer one replaces it)
		target:SetAttribute("MengerUntil", untilT)
		target:SetAttribute("MengerCast", token)
		slow(S, target, "Menger", c.Slow, c.Time)
		-- Their double appears right beside them, and stays put.
		local doublePos = (tr.CFrame * CFrame.new(c.DoubleOffset, 0, 0)).Position
		S.fx("Ability", { Character = char, Act = ACT, Move = "MengerSponge", Phase = "Crumble", Target = target, Duration = c.Time, DoublePos = doublePos, Leash = c.Leash })
		local ticks = math.floor(c.Time / c.Tick)
		for i = 1, ticks do
			task.delay(i * c.Tick, function()
				local t = target:FindFirstChild("HumanoidRootPart")
				if not t or target:GetAttribute("MengerCast") ~= token or not target:GetAttribute("MengerUntil") then
					return
				end
				-- Got away from their double: it's over.
				if (t.Position - doublePos).Magnitude > c.Leash then
					target:SetAttribute("MengerUntil", nil)
					local hum = target:FindFirstChildOfClass("Humanoid")
					if hum then
						S.Adapter.setMoveModifier(hum, "Menger", nil)
					end
					S.fx("Ability", { Act = ACT, Move = "MengerSponge", Phase = "Escape", Position = t.Position, Target = target, DoublePos = doublePos })
					return
				end
				local last = i == ticks
				S.hit(player, target, {
					Damage = c.TickDamage + c.TickGrowth * (i - 1) + (last and c.FinalDamage or 0),
					Stun = last and c.FinalStun or 0.25,
					Knockback = last and c.FinalKnockback or 0,
					Direction = t.Position - r.Position,
					Position = t.Position,
					Source = "ValentineMenger",
				})
				if last then
					target:SetAttribute("MengerUntil", nil)
					-- The burst catches whoever's right next to them.
					Moves.aoe(S, player, t.Position, c.BurstRadius, { Damage = c.BurstDamage, Stun = 0.5, Knockback = 20, Source = "ValentineMenger" }, 6, { [target] = true })
					S.fx("Ability", { Act = ACT, Move = "MengerSponge", Phase = "Burst", Position = t.Position, Target = target, Radius = c.BurstRadius })
					-- ...and the cubes start crumbling the nearest other enemy.
					local myChar = alive(S, player)
					local from = t.Position
					local victim
					if myChar then
						local bestD
						for _, other in ipairs(S.Hitbox.inRadius(myChar, from, c.SpreadRange, 6)) do
							local orr = other:FindFirstChild("HumanoidRootPart")
							if other ~= target and orr and S.Adapter.canBeHit(nil, other) then
								local d = (orr.Position - from).Magnitude
								if not bestD or d < bestD then
									victim, bestD = other, d
								end
							end
						end
					end
					if victim then
						S.fx("Ability", { Act = ACT, Move = "MengerSponge", Phase = "Spread", From = from, Target = victim, Duration = c.SpreadTime })
						local spreadTicks = math.max(1, math.floor(c.SpreadTime / c.Tick))
						for k = 1, spreadTicks do
							task.delay(k * c.Tick, function()
								local vr = victim:FindFirstChild("HumanoidRootPart")
								if vr then
									local fin = k == spreadTicks
									S.hit(player, victim, { Damage = fin and c.SpreadFinal or c.SpreadTickDamage, Stun = fin and 0.5 or 0.2, Knockback = fin and 15 or 0, Direction = vr.Position - from, Position = vr.Position, Source = "ValentineMenger" })
									if fin then
										S.fx("Ability", { Act = ACT, Move = "MengerSponge", Phase = "Burst", Position = vr.Position, Target = victim, Radius = 4 })
									end
								end
							end)
						end
					end
				end
			end)
		end
	end)
end

function Valentine.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		dimensionHop(S, player, state, aim)
	elseif slot == 2 then
		parallelClone(S, player, state)
	elseif slot == 3 then
		mengerSponge(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- D4C LOVE TRAIN (ultimate)
---------------------------------------------------------------------------
local trains = setmetatable({}, { __mode = "k" }) -- [character] = redirect function while it's up

local function registerTrain(S)
	if S.Adapter.DodgeHandlers and not S.Adapter.DodgeHandlers.LoveTrain then
		S.Adapter.DodgeHandlers.LoveTrain = function(attackerPlayer, target, info)
			local f = trains[target]
			if f then
				f(attackerPlayer, info)
			end
		end
	end
end

function Valentine.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	registerTrain(S)
	local character, humanoid = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + 0.2)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Board", Windup = u.Windup, Duration = u.Duration })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		character:SetAttribute("LoveTrain", true)
		S.Adapter.setMoveModifier(humanoid, "LoveTrain", u.SpeedMultiplier)
		local lastRedirect = -math.huge
		local redirects = 0
		-- Misfortune can't reach him: it lands on the nearest enemy instead.
		trains[character] = function(attackerPlayer, info)
			-- (Misfortune already bounced once is just cancelled: no ping-pong
			-- between two Love Trains.)
			if now() - lastRedirect < u.RedirectEvery or (info and info.Source == "ValentineLoveTrain") then
				return
			end
			lastRedirect = now()
			local _, hum, r = alive(S, player)
			if not r then
				return
			end
			-- Each hit it turns away heals him a little and feeds the final pulse.
			redirects = redirects + 1
			hum.Health = math.min(hum.MaxHealth, hum.Health + (u.RedirectHeal or 0))
			local victim = nearest(S, character, r, u.RedirectRange)
			local vr = victim and victim:FindFirstChild("HumanoidRootPart")
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Redirect", From = r.Position, To = vr and vr.Position, Victim = victim })
			if vr then
				local damage = math.max(u.RedirectMin, (tonumber(info and info.Damage) or 0) * u.RedirectShare)
				S.hit(player, victim, { Damage = damage, Stun = 0.5, Knockback = 10, Direction = vr.Position - r.Position, Position = vr.Position, Source = "ValentineLoveTrain" })
			end
		end
		task.delay(u.Duration, function()
			trains[character] = nil
			if character.Parent then
				character:SetAttribute("LoveTrain", nil)
			end
			if humanoid.Parent then
				S.Adapter.setMoveModifier(humanoid, "LoveTrain", nil)
			end
			if state.Life ~= life then
				return
			end
			local _, _, r = alive(S, player)
			if r then
				local bonus = math.min(redirects * (u.PulsePerRedirect or 0), u.PulseBonusMax or 0)
				Moves.aoe(S, player, r.Position, u.PulseRadius, { Damage = u.PulseDamage + bonus, Stun = u.PulseStun, Knockback = u.PulseKnockback, Source = "ValentineLoveTrain" }, 8)
				S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Pulse", Position = r.Position, Radius = u.PulseRadius, Redirects = redirects })
			end
		end)
	end)
end

function Valentine.Cleanup(S, player, state)
	state.HopReturn = nil
	state.CloneCtl = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("LoveTrain", nil)
		character:SetAttribute("ParallelCloneUntil", nil)
		trains[character] = nil
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "LoveTrain", nil)
		end
	end
end

return Valentine
end

-- ======================================================================
-- MODULE: ValentineOutfit
-- ======================================================================
__modules["ValentineOutfit"] = function()
--[[
	ValentineOutfit  (ServerScriptService.SpinServer.ValentineOutfit)

	Gives a character Funny Valentine's look while they play him (TuskAct
	13), built from blocky parts (no catalog asset ids), matched to his art:
	  * long wavy blond hair down to his shoulders with big spiral ringlets
	    at the sides
	  * a pink long coat: a high grey collar, ribbed sleeves with grey
	    ruffled cuffs, the skirt flaring down to his calves
	  * magenta padded trousers with a belt, tall magenta boots
	  * magenta gloves with a lattice pattern
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local ValentineOutfit = {}
ValentineOutfit.Act = 13

local OutfitVariants = __require("OutfitVariants")
local WHO = "Valentine" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(238, 218, 130),
	HairDark = Color3.fromRGB(204, 180, 96),
	Coat = Color3.fromRGB(232, 150, 196),
	CoatShade = Color3.fromRGB(200, 116, 166),
	CoatDark = Color3.fromRGB(170, 86, 136),
	Collar = Color3.fromRGB(120, 116, 124),
	Pants = Color3.fromRGB(196, 96, 210),
	PantsShade = Color3.fromRGB(160, 70, 178),
	Belt = Color3.fromRGB(120, 54, 136),
	Glove = Color3.fromRGB(214, 110, 196),
	GloveLine = Color3.fromRGB(150, 60, 140),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Size = size
	p.Color = color
	p.CFrame = parent.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = p
	weld.Parent = p
	p.Parent = outfit
	return p
end

-- A spiral ringlet: a ring of blocks curling round, facing sideways.
local function ringlet(head, outfit, cf, r, s)
	for k = 0, 6 do
		local a = k / 7 * math.pi * 2
		local rr = r * (1 - k * 0.07)
		piece(head, outfit, "Ringlet", Vector3.new(0.14 * s, 0.2 * s, 0.2 * s), k % 2 == 0 and C.Hair or C.HairDark, cf * CFrame.new(0, math.sin(a) * rr, math.cos(a) * rr) * CFrame.Angles(-a, 0, 0))
	end
	piece(head, outfit, "RingletCore", Vector3.new(0.14 * s, 0.14 * s, 0.14 * s), C.HairDark, cf)
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Long wavy blond hair: over the top, a side part, down past the shoulders at the back.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.18 * s, 0.32 * s, head.Size.Z + 0.18 * s), C.Hair, CFrame.new(0, h - 0.02 * s, 0.02 * s))
	piece(head, outfit, "Bangs", Vector3.new(head.Size.X * 0.7, 0.3 * s, 0.12 * s), C.Hair, CFrame.new(-0.14 * s, h - 0.24 * s, -d - 0.04 * s) * CFrame.Angles(0, 0, 0.25))
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.3 * s, 1.5 * s, 0.26 * s), C.Hair, CFrame.new(0, -0.4 * s, d + 0.1 * s))
	piece(head, outfit, "HairWave", Vector3.new(head.Size.X + 0.34 * s, 0.12 * s, 0.28 * s), C.HairDark, CFrame.new(0, -0.6 * s, d + 0.11 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Hair", Vector3.new(0.18 * s, 1.2 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.2 * s, 0.06 * s))
		-- Big spiral ringlets at the sides, one high and one at the shoulder.
		ringlet(head, outfit, CFrame.new(side * (w + 0.26 * s), 0.05 * s, -0.05 * s), 0.3 * s, s)
		ringlet(head, outfit, CFrame.new(side * (w + 0.22 * s), -0.75 * s, 0.15 * s), 0.26 * s, s)
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "Coat", s + Vector3.new(0.1, 0.02, 0.1), C.Coat, CFrame.new())
		-- High grey collar.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.6, 0.44, s.Z + 0.22), C.Collar, CFrame.new(0, top + 0.16, 0.02))
		piece(upper, outfit, "CollarFold", Vector3.new(s.X * 0.75, 0.2, s.Z + 0.26), C.CoatShade, CFrame.new(0, top - 0.02, 0.02))
		-- The coat closes in a diagonal line across the chest.
		piece(upper, outfit, "Closure", Vector3.new(0.08, s.Y * 1.05, 0.05), C.CoatDark, CFrame.new(0.15, -0.05, front - 0.06) * CFrame.Angles(0, 0, -0.18))
		piece(upper, outfit, "Panel", Vector3.new(s.X * 0.45, s.Y * 0.9, 0.05), C.CoatShade, CFrame.new(-0.42, -0.05, front - 0.05))
	end
	-- Long flaring coat skirt (front split), magenta trousers with a belt.
	local waist = lower or upper
	if waist then
		local ws = waist.Size
		local waistTop = lower and ws.Y / 2 or -upper.Size.Y / 2 + 0.3
		if lower then
			piece(lower, outfit, "Pants", ws + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		end
		piece(waist, outfit, "Belt", Vector3.new(ws.X + 0.1, 0.16, ws.Z + 0.1), C.Belt, CFrame.new(0, waistTop - 0.12, 0))
		local skirtH = lower and 2.4 or 2.0
		for _, side in ipairs({ -1, 1 }) do
			-- Front panels pulled back to the sides (the trousers show in the middle).
			piece(waist, outfit, "Skirt", Vector3.new(ws.X * 0.3, skirtH, 0.12), C.Coat, CFrame.new(side * (ws.X / 2 - 0.1), waistTop - skirtH / 2, -ws.Z / 2 - 0.1) * CFrame.Angles(0, side * 0.35, side * -0.05))
			piece(waist, outfit, "Skirt", Vector3.new(0.12, skirtH, ws.Z + 0.3), C.CoatShade, CFrame.new(side * (ws.X / 2 + 0.16), waistTop - skirtH / 2, 0.06) * CFrame.Angles(0, 0, side * -0.06))
		end
		piece(waist, outfit, "SkirtBack", Vector3.new(ws.X + 0.5, skirtH + 0.1, 0.12), C.Coat, CFrame.new(0, waistTop - skirtH / 2 - 0.05, ws.Z / 2 + 0.14) * CFrame.Angles(0.06, 0, 0))
		piece(waist, outfit, "Hem", Vector3.new(ws.X + 0.56, 0.1, 0.14), C.CoatDark, CFrame.new(0, waistTop - skirtH - 0.02, ws.Z / 2 + 0.22))
	end
	-- Ribbed pink sleeves with grey ruffled cuffs.
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			local tall = as.Y > 1.8
			local h = tall and as.Y - 0.3 or as.Y
			piece(arm, outfit, "Sleeve", Vector3.new(as.X + 0.1, h + 0.02, as.Z + 0.1), C.Coat, CFrame.new(0, as.Y / 2 - h / 2, 0))
			local y = as.Y / 2 - 0.25
			while y > as.Y / 2 - h + 0.15 do
				piece(arm, outfit, "Rib", Vector3.new(as.X + 0.16, 0.08, as.Z + 0.16), C.CoatShade, CFrame.new(0, y, 0))
				y = y - 0.3
			end
			if name:find("Lower") or tall then
				piece(arm, outfit, "Cuff", Vector3.new(as.X + 0.2, 0.26, as.Z + 0.2), C.Collar, CFrame.new(0, as.Y / 2 - h + 0.05, 0))
			end
		end
	end
	-- Magenta lattice gloves.
	for _, name in ipairs({ "LeftHand", "RightHand" }) do
		local hand = character:FindFirstChild(name)
		if hand then
			local hs = hand.Size
			piece(hand, outfit, "Glove", hs + Vector3.new(0.08, 0.06, 0.08), C.Glove, CFrame.new())
			for _, a in ipairs({ 0.7, -0.7 }) do
				piece(hand, outfit, "Lattice", Vector3.new(hs.X * 1.2, 0.04, 0.04), C.GloveLine, CFrame.new(0, 0, -hs.Z / 2 - 0.06) * CFrame.Angles(0, 0, a))
			end
		end
	end
	-- Padded magenta trousers and tall boots.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "Pants", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "Pad", Vector3.new(ls.X * 0.7, ls.Y * 0.4, 0.06), C.PantsShade, CFrame.new(0, ls.Y * 0.12, -ls.Z / 2 - 0.05))
			if name:find("Lower") or ls.Y > 1.8 then
				local bh = ls.Y > 1.8 and 1.0 or ls.Y + 0.05
				piece(leg, outfit, "Boot", Vector3.new(ls.X + 0.12, bh, ls.Z + 0.12), C.Pants, CFrame.new(0, -ls.Y / 2 + bh / 2, 0))
				piece(leg, outfit, "BootTop", Vector3.new(ls.X + 0.16, 0.12, ls.Z + 0.16), C.PantsShade, CFrame.new(0, -ls.Y / 2 + bh, 0))
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.1, 0.06, 0.14), C.PantsShade, CFrame.new(0, 0, -0.03))
		end
	end
end

function ValentineOutfit.applyLook(character)
	if character:FindFirstChild("ValentineOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local store = { Hidden = {} }
	saved[character] = store
	for _, d in ipairs(character:GetChildren()) do
		if d:IsA("Accessory") then
			local handle = d:FindFirstChild("Handle")
			local kind = d.AccessoryType
			if handle and (kind == Enum.AccessoryType.Hat or kind == Enum.AccessoryType.Hair or kind == Enum.AccessoryType.Unknown) then
				store.Hidden[handle] = handle.Transparency
				handle.Transparency = 1
			end
		end
	end
	local outfit = Instance.new("Model")
	outfit.Name = "ValentineOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function ValentineOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(ValentineOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[ValentineOutfit] " .. tostring(err))
	end
end

function ValentineOutfit.remove(character)
	local outfit = character:FindFirstChild("ValentineOutfit")
	if outfit then
		outfit:Destroy()
	end
	local store = saved[character]
	if not store then
		return
	end
	saved[character] = nil
	for thing, transparency in pairs(store.Hidden) do
		if thing.Parent then
			thing.Transparency = transparency
		end
	end
end

local function watch(character)
	local function update()
		local act = character:GetAttribute("TuskAct")
		if act == ValentineOutfit.Act or act == 33 then -- (and as D4C -Love Train-)
			task.delay(0.3, function()
				local now = character:GetAttribute("TuskAct")
				if character.Parent and (now == ValentineOutfit.Act or now == 33) then
					ValentineOutfit.apply(character)
				end
			end)
		else
			ValentineOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		ValentineOutfit.remove(character)
		update()
	end)
	update()
end

function ValentineOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Stand-user NPCs (StandBots) wear the outfit too.
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return ValentineOutfit
end
end
