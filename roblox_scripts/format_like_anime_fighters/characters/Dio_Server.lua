--[[
	Dio_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	DIO (Part 3): The World, knives and a road roller; The World Over Heaven from the Saint's Corpse.
	Its other half is Dio_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Dio = {
	M1 = { -- MUDA COMBO: The World punches with him; the 4th is a heavy hook that launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.55, Knockback = 38, Launch = 18, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	VampireDrain = { -- 1: grab the nearest enemy in front and drink their blood: they're held and hurt, he heals
		Cooldown = 12, MissCooldown = 3, Windup = 0.2,
		Range = 9, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.8,
		EndKnockback = 30, EndStun = 0.6,
	},
	StingyEyes = { -- 2: SPACE RIPPER STINGY EYES: two thin beams of fluid from his eyes, long and fast
		Cooldown = 9, Windup = 0.35,
		Length = 70, Width = 2.5,
		Damage = 10, Stun = 0.6, Knockback = 6,
	},
	Knives = { -- 3: a fan of knives; thrown in stopped time they hang in the air until it moves again
		Cooldown = 7, Windup = 0.15,
		Count = 5, Spread = 7, -- degrees between knives
		StoppedCount = 10, StoppedSpread = 9, StoppedCooldown = 2, -- in his own stopped time: a wall of knives, quick
		Speed = 150, Radius = 0.7, Range = 110,
		Damage = 4, Stun = 0.35, Knockback = 5,
	},
	Ultimate = { -- ZA WARUDO: time stops round him... and a ROAD ROLLER comes down
		Windup = 2.8, -- (the time-stop cutscene plays in this; he's untouchable)
		Duration = 5, BotDuration = 3.5,
		Range = 55,
		SpeedMultiplier = 1.2,
		ResetCooldowns = { "Knives", "StingyEyes" },
		RollerAt = 1.3, -- seconds before time moves again: ROAD ROLLER DA!
		RollerRange = 40, -- on the nearest frozen enemy this close (else wherever he's facing)
		RollerRadius = 9, RollerDamage = 22, RollerStun = 1.2, RollerKnockback = 30,
	},
	CorpseDrain = { Radius = 18, Damage = 7, Stun = 0.6, HealPerDamage = 0.6 }, -- corpse move WRYYY: drains everyone round him
}
TuskConfig.OverHeaven = {
	Enabled = true,
	Diary = { -- DIO'S DIARY: hidden in DIO's Mansion; DIO reads it to reach Heaven
		FirstSpawn = 15, -- seconds after the server starts
		Respawn = 240, -- seconds after it's read, it turns up again somewhere else
	},
	CutsceneTime = 8, -- he's untouchable this long; then he's The World Over Heaven
	M1 = { -- OVER HEAVEN COMBO: heavier blows; the 4th crackles with holy light
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.6, Stun = 0.45, Knockback = 5 },
			{ Damage = 8.5, Stun = 0.6, Knockback = 40, Launch = 20, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	OverwritePunch = { -- 1: he's in front of them at once; the punch OVERWRITES them (no abilities for a while)
		Cooldown = 11, MissCooldown = 4, Windup = 0.28,
		Range = 30, Cone = 70, Reach = 9, MissStep = 10,
		Damage = 13, Stun = 1.0, Knockback = 28, Launch = 8,
		Silence = 3, -- seconds they can't use abilities
	},
	HeavenlyLightning = { -- 2: bolts of holy lightning walk out along his aim
		Cooldown = 10, Windup = 0.35, Gap = 0.16,
		Distances = { 8, 15, 22, 30 },
		Radius = 6, Damage = 7, LastDamage = 12,
		Stun = 0.6, Knockback = 8, Launch = 12,
	},
	RealityOverwrite = { -- 3: his wounds close, debuffs vanish, and he's behind the enemy in front
		Cooldown = 15, Heal = 15, IFrames = 0.5,
		Range = 40, Cone = 60, Behind = 3.5,
	},
	Ultimate = { -- OVER HEAVEN: a bigger, longer time stop; then every frozen enemy is OVERWRITTEN
		Windup = 3.2, -- (the cutscene plays in this; he's untouchable)
		Duration = 6, BotDuration = 4,
		Range = 70,
		SpeedMultiplier = 1.3,
		ResetCooldowns = { "OverwritePunch", "HeavenlyLightning" },
		OverwriteAt = 1.0, -- seconds before time moves again
		OverwriteDamage = 20, OverwriteStun = 1.3, OverwriteKnockback = 26, OverwriteSilence = 2.5,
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "dio" or __expect.Side ~= "server") then
		error("this is the code for Dio_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Dio_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: Dio
-- ======================================================================
__modules["Dio"] = function()
--[[
	Dio  (ServerScriptService.SpinServer.TuskActs.Dio)

	DIO (a visitor from another world: Part 3): THE WORLD. Not Diego's
	The World: a vampire with a golden Stand, knives and a road roller.
	Registered as "Act" 21 so it reuses the Tusk ability system.
	  M1        MUDA COMBO: The World punches with him; the 4th is a heavy
	            hook that launches
	  Ability 1 VAMPIRE DRAIN: he grabs the nearest enemy in front and
	            drinks their blood: they're held and hurt for 1.5 s, he heals,
	            then he throws them off
	  Ability 2 SPACE RIPPER STINGY EYES: two thin beams of fluid from his
	            eyes, long and fast (stopped by walls)
	  Ability 3 KNIFE VOLLEY: a fan of five knives. In his own stopped time:
	            a wall of ten, quick to throw again; they hang in the air and
	            fly when time moves
	  Ultimate  ZA WARUDO: ROAD ROLLER: time stops in a zone round him (5 s;
	            everyone inside, and anyone who walks in, freezes; projectiles
	            hang). Just before it moves again, a ROAD ROLLER crashes down
	            on the nearest frozen enemy ("ROAD ROLLER DA!")
	Numbers: TuskConfig.Dio. All damage goes through S.hit (CombatAdapter).
	Frozen characters carry the "TimeStopped" attribute (CombatAdapter.canAct
	refuses them) and have their root anchored by the server.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Dio = {}
local cfg = TuskConfig.Dio
local ACT = 21

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function Dio.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- Pinning (anchoring) a character in place. Counted, so a grab during a
-- time stop doesn't let them go when the grab ends.
---------------------------------------------------------------------------
local pins = setmetatable({}, { __mode = "k" }) -- [root] = { Count, WasAnchored }

local function pin(root)
	local p = pins[root]
	if not p then
		p = { Count = 0, WasAnchored = root.Anchored }
		pins[root] = p
	end
	p.Count = p.Count + 1
	root.Anchored = true
end

local function unpin(root)
	local p = pins[root]
	if not p then
		return
	end
	p.Count = p.Count - 1
	if p.Count <= 0 then
		pins[root] = nil
		if root.Parent then
			root.Anchored = p.WasAnchored
		end
	end
end

-- Frozen in stopped time (counted: two time stops can overlap).
local frozenCount = setmetatable({}, { __mode = "k" }) -- [character] = count

local function freeze(target)
	local tr = target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return false
	end
	frozenCount[target] = (frozenCount[target] or 0) + 1
	target:SetAttribute("TimeStopped", true)
	pin(tr)
	return true
end

local function thaw(target)
	local count = frozenCount[target]
	if not count then
		return
	end
	count = count - 1
	frozenCount[target] = count > 0 and count or nil
	if count <= 0 and target.Parent then
		target:SetAttribute("TimeStopped", nil)
	end
	local tr = target:FindFirstChild("HumanoidRootPart")
	if tr then
		unpin(tr)
	end
end

local stops = setmetatable({}, { __mode = "k" }) -- [character] = the time stop he's holding

local roadRoller -- (below)

local function inStoppedTime(character)
	return (character:GetAttribute("TimeStopper") or 0) > now()
end

---------------------------------------------------------------------------
-- 1: VAMPIRE DRAIN
---------------------------------------------------------------------------
local function vampireDrain(S, player, state, aim)
	local c = cfg.VampireDrain
	if not ready(S, player, state, "VampireDrain", 1) then
		return
	end
	local character, humanoid, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "VampireDrain", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "VampireDrain", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "VampireDrain", c.Cooldown, 1)
	S.lock(state, c.Windup + c.Time + 0.2)
	local life = state.Life
	local tr = target:FindFirstChild("HumanoidRootPart")
	S.fx("Ability", { Character = character, Act = ACT, Move = "VampireDrain", Phase = "Grab", Target = target, Time = c.Time + c.Windup })
	-- Held in front of him while he feeds.
	local hold = root.CFrame * CFrame.new(0, 0, -2.6)
	target:PivotTo(CFrame.lookAt(hold.Position, root.Position))
	pin(tr)
	local released = false
	local function release(push)
		if released then
			return
		end
		released = true
		unpin(tr)
		local _, _, r = alive(S, player)
		if push and r and target.Parent then
			local away = Vector3.new(tr.Position.X - r.Position.X, 0, tr.Position.Z - r.Position.Z)
			S.hit(player, target, { Damage = 1, Stun = c.EndStun, Knockback = c.EndKnockback, Direction = away.Magnitude > 0.1 and away.Unit or r.CFrame.LookVector, Position = tr.Position, Source = "DioDrain" })
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "VampireDrain", Phase = "End", Target = target })
	end
	local ticks = math.max(1, math.floor(c.Time / c.Tick))
	for i = 1, ticks do
		task.delay(c.Windup + i * c.Tick, function()
			if released then
				return
			end
			if not S.stillValid(player, state, life) or not target.Parent then
				release(false)
				return
			end
			local hum = target:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				release(false)
				return
			end
			local before = hum.Health
			if S.hit(player, target, { Damage = c.TickDamage, Stun = c.Tick + 0.15, Knockback = 0, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Source = "DioDrain" }) then
				local taken = math.max(0, before - hum.Health)
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + taken * c.HealPerDamage)
				S.fx("Ability", { Character = character, Act = ACT, Move = "VampireDrain", Phase = "Tick", Target = target, Heal = taken * c.HealPerDamage })
			end
			if i == ticks then
				release(true)
			end
		end)
	end
	-- Never left pinned.
	task.delay(c.Windup + c.Time + 0.5, function()
		release(false)
	end)
end

---------------------------------------------------------------------------
-- 2: SPACE RIPPER STINGY EYES
---------------------------------------------------------------------------
local function stingyEyes(S, player, state, aim)
	local c = cfg.StingyEyes
	if not ready(S, player, state, "StingyEyes", 2) then
		return
	end
	S.startCooldown(player, state, "StingyEyes", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "StingyEyes", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local head = char:FindFirstChild("Head")
		local from = head and head.Position or (r.Position + Vector3.new(0, 1.5, 0))
		local dir = S.aim(aim, r)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local wall = workspace:Raycast(from, dir * c.Length, params)
		local length = c.Length
		if wall and not (wall.Instance.Parent and wall.Instance.Parent:FindFirstChildOfClass("Humanoid")) then
			length = (wall.Position - from).Magnitude
		end
		local mid = from + dir * (length / 2)
		Moves.boxHit(S, player, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, c.Width + 1, length), { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Source = "DioEyes" }, 6)
		S.fx("Ability", { Character = char, Act = ACT, Move = "StingyEyes", Phase = "Fire", From = from, Direction = dir, Length = length })
	end)
end

---------------------------------------------------------------------------
-- 3: KNIFE VOLLEY (a wall of them in stopped time)
---------------------------------------------------------------------------
local function knives(S, player, state, aim)
	local c = cfg.Knives
	if not ready(S, player, state, "Knives", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local stopped = inStoppedTime(character)
	S.startCooldown(player, state, "Knives", stopped and c.StoppedCooldown or c.Cooldown, 3)
	S.lock(state, c.Windup + 0.2)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Knives", Phase = "Throw", Windup = c.Windup, Stopped = stopped })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local base = S.aim(aim, r)
		local count = stopped and c.StoppedCount or c.Count
		local spread = stopped and c.StoppedSpread or c.Spread
		for i = 1, count do
			local yaw = math.rad((i - (count + 1) / 2) * spread * (stopped and 0.5 or 1))
			local pitch = stopped and math.rad(((i % 2) - 0.5) * spread * 0.6) or 0
			local dir = (CFrame.lookAt(Vector3.new(), base) * CFrame.Angles(pitch, yaw, 0)).LookVector
			S.fireDioKnife(player, state, {
				Origin = S.origin(char, r, Moves.HAND),
				Direction = dir,
				Speed = c.Speed,
				Radius = c.Radius,
				Range = c.Range,
				OnHit = function(target, position)
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = position, Source = "DioKnife" })
				end,
			})
		end
	end)
end

function Dio.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		vampireDrain(S, player, state, aim)
	elseif slot == 2 then
		stingyEyes(S, player, state, aim)
	elseif slot == 3 then
		knives(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- ZA WARUDO: ROAD ROLLER (ultimate)
---------------------------------------------------------------------------
-- ROAD ROLLER DA!: it comes down on the nearest frozen enemy.
roadRoller = function(S, player, state, char, stop)
	local u = cfg.Ultimate
	local r = char:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	local best, bestD, bestPos
	for _, target in ipairs(stop.Frozen) do
		local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
		if tr then
			local d = (tr.Position - r.Position).Magnitude
			if d <= u.RollerRange and (not bestD or d < bestD) then
				best, bestD, bestPos = target, d, tr.Position
			end
		end
	end
	local at = bestPos or (r.Position + Moves.flat(r.CFrame.LookVector) * 12)
	at = Moves.groundBelow(at, { char, best })
	local fall = 0.55
	S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Roller", Position = at, Radius = u.RollerRadius, Fall = fall })
	task.delay(fall, function()
		if not char.Parent then
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(char, at + Vector3.new(0, 2.5, 0), u.RollerRadius, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local away = Vector3.new(tr.Position.X - at.X, 0, tr.Position.Z - at.Z)
				S.hit(player, target, { Damage = u.RollerDamage, Stun = u.RollerStun, Knockback = u.RollerKnockback, Direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1), Position = tr.Position, Unblockable = true, Source = "DioRoller" })
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Crash", Position = at, Radius = u.RollerRadius })
	end)
end

local function resume(S, character, token)
	local stop = stops[character]
	if not stop or stop.Token ~= token then
		return
	end
	stops[character] = nil
	for _, target in ipairs(stop.Frozen) do
		thaw(target)
	end
	if character.Parent then
		character:SetAttribute("TimeStopper", nil)
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		S.Adapter.setMoveModifier(humanoid, "TimeStop", nil)
	end
	-- Every knife, bullet and projectile hanging in the zone flies on.
	if S.Projectiles and S.Projectiles.resumeTime then
		S.Projectiles.resumeTime(token)
	end
	S.fx("Ultimate", { Character = character, Act = stop.Act or ACT, Phase = "Resume", Position = stop.Center })
end

function Dio.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + 0.2)
	character:SetAttribute("Armored", true)
	-- (untouchable while the time-stop cutscene plays)
	character:SetAttribute(S.Adapter.Settings.IFrameAttribute, true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		Dio.timeStop(S, player, state, {
			Act = ACT,
			Config = u,
			Slots = { VampireDrain = 1, StingyEyes = 2, Knives = 3 },
			-- ROAD ROLLER DA!: just before time moves again.
			BeforeEnd = u.RollerAt,
			OnBeforeEnd = function(char, stop)
				roadRoller(S, player, state, char, stop)
			end,
		})
	end)
end

--[[ TIME STOP (shared with The World Over Heaven, TuskActs/OverHeaven):
	opts = { Act, Config (Duration, BotDuration, Range, SpeedMultiplier,
	ResetCooldowns), Slots = { moveName = slot }, BeforeEnd = seconds,
	OnBeforeEnd = function(char, stop) } ]]
function Dio.timeStop(S, player, state, opts)
	local u = opts.Config
	local act = opts.Act or ACT
	local life = state.Life
	local char, _, r = alive(S, player)
	if not char or not r then
		return
	end
	local duration = (typeof(player) == "table" and player.IsBot) and u.BotDuration or u.Duration
	local token = tostring({})
	local center, radius = r.Position, u.Range
	local frozen, isFrozen = {}, {}
	-- Everyone inside the zone freezes, and so does anyone who walks in.
	local function sweep()
		for _, target in ipairs(S.Hitbox.inRadius(char, center, radius, 40)) do
			local hum = target:FindFirstChildOfClass("Humanoid")
			if not isFrozen[target] and hum and hum.Health > 0 and target ~= char and freeze(target) then
				isFrozen[target] = true
				table.insert(frozen, target)
			end
		end
	end
	sweep()
	stops[char] = { Token = token, Frozen = frozen, Center = center, Act = act }
	char:SetAttribute("TimeStopper", now() + duration)
	-- In stopped time he's quicker, and some moves are ready at once.
	local _, hum = alive(S, player)
	if hum then
		S.Adapter.setMoveModifier(hum, "TimeStop", u.SpeedMultiplier)
	end
	local slots = opts.Slots or {}
	for _, name in ipairs(u.ResetCooldowns or {}) do
		S.startCooldown(player, state, name, 0, slots[name])
	end
	if S.Projectiles and S.Projectiles.stopTime then
		S.Projectiles.stopTime(token, center, radius, player)
	end
	S.fx("Ultimate", { Character = char, Act = act, Phase = "Stop", Position = center, Range = radius, Duration = duration, Frozen = frozen })
	local function tick()
		local stop = stops[char]
		if not stop or stop.Token ~= token then
			return
		end
		sweep()
		task.delay(0.2, tick)
	end
	task.delay(0.2, tick)
	if opts.OnBeforeEnd then
		task.delay(math.max(0.3, duration - (opts.BeforeEnd or 1)), function()
			local stop = stops[char]
			if stop and stop.Token == token and state.Life == life then
				opts.OnBeforeEnd(char, stop)
			end
		end)
	end
	task.delay(duration, function()
		resume(S, char, token)
	end)
	return token
end

-- (for The World Over Heaven)
Dio.freeze, Dio.thaw, Dio.pin, Dio.unpin = freeze, thaw, pin, unpin
Dio.inStoppedTime = inStoppedTime
function Dio.endTimeStop(S, character)
	local stop = stops[character]
	if stop then
		resume(S, character, stop.Token)
	end
end

function Dio.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		-- He went down (or switched): time moves again.
		local stop = stops[character]
		if stop then
			resume(S, character, stop.Token)
		end
	end
end

return Dio
end

-- ======================================================================
-- MODULE: DioOutfit
-- ======================================================================
__modules["DioOutfit"] = function()
--[[
	DioOutfit  (ServerScriptService.SpinServer.DioOutfit)

	Gives a character the look of DIO (Part 3) while they play him
	(TuskAct 21), built from blocky parts (no catalog asset ids), matched
	to his art (2026-11-26):
	  * wild, spiky BLOND hair; a thin band with a GREEN HEART on his
	    forehead
	  * a tight BLACK bodysuit with the muscles drawn on it, a turtleneck
	    with a silver ring round it, running down over his hips like a
	    leotard
	  * a CROPPED tan-ochre JACKET (it stops at his chest) with long
	    sleeves and big PUFFED shoulders; coiled bracelets at the wrists
	  * a GREEN BELT with a green HEART buckle and a green strap hanging
	    down his leg in a loop
	  * ochre trousers with big GREEN HEART knee pads; ribbed ochre boots
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local DioOutfit = {}
DioOutfit.Act = 21
DioOutfit.Acts = { [21] = true } -- (The World Over Heaven, Act 39, has its own look: OverHeavenOutfit)

local OutfitVariants = __require("OutfitVariants")
local WHO = "Dio" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(246, 216, 96),
	HairShade = Color3.fromRGB(206, 166, 50),
	Band = Color3.fromRGB(150, 160, 70),
	HeartGreen = Color3.fromRGB(80, 176, 96),
	HeartDark = Color3.fromRGB(40, 120, 64),
	Jacket = Color3.fromRGB(214, 164, 72),
	JacketShade = Color3.fromRGB(170, 124, 44),
	JacketLight = Color3.fromRGB(236, 196, 110),
	Suit = Color3.fromRGB(26, 26, 30),
	SuitLine = Color3.fromRGB(52, 52, 60),
	Ring = Color3.fromRGB(186, 188, 196),
	Coil = Color3.fromRGB(196, 168, 90),
	CoilDark = Color3.fromRGB(120, 100, 44),
	Belt = Color3.fromRGB(110, 176, 70),
	BeltDark = Color3.fromRGB(70, 130, 46),
	Pants = Color3.fromRGB(214, 164, 72),
	Boot = Color3.fromRGB(196, 150, 64),
	BootDark = Color3.fromRGB(140, 104, 40),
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

-- A flat disc facing forward (-Z).
local function disc(parent, outfit, name, d, depth, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(depth, d, d), color, offset * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function cyl(parent, outfit, name, a, b, d, color)
	local len = (b - a).Magnitude
	local mid = (a + b) / 2
	local p = piece(parent, outfit, name, Vector3.new(len + d * 0.3, d, d), color, CFrame.lookAt(mid, b) * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A heart facing forward (-Z of `cf`), `h` tall, with a darker rim.
local function heart(parent, outfit, cf, h, color, rim, depth)
	depth = depth or 0.08
	for _, side in ipairs({ -1, 1 }) do
		local lobe = piece(parent, outfit, "HeartLobe", Vector3.new(depth, h * 0.6, h * 0.6), color, cf * CFrame.new(side * h * 0.2, h * 0.14, 0) * CFrame.Angles(0, math.pi / 2, 0))
		lobe.Shape = Enum.PartType.Cylinder
		if rim then
			local r = piece(parent, outfit, "HeartRim", Vector3.new(depth * 0.8, h * 0.7, h * 0.7), rim, cf * CFrame.new(side * h * 0.2, h * 0.14, depth * 0.3) * CFrame.Angles(0, math.pi / 2, 0))
			r.Shape = Enum.PartType.Cylinder
		end
	end
	piece(parent, outfit, "HeartPoint", Vector3.new(h * 0.56, h * 0.56, depth), color, cf * CFrame.new(0, -h * 0.1, 0) * CFrame.Angles(0, 0, math.pi / 4))
	if rim then
		piece(parent, outfit, "HeartPointRim", Vector3.new(h * 0.64, h * 0.64, depth * 0.8), rim, cf * CFrame.new(0, -h * 0.12, depth * 0.3) * CFrame.Angles(0, 0, math.pi / 4))
	end
	-- A shine on the left lobe.
	piece(parent, outfit, "HeartShine", Vector3.new(h * 0.14, h * 0.1, depth * 1.1), Color3.fromRGB(200, 240, 200), cf * CFrame.new(-h * 0.26, h * 0.26, -depth * 0.1))
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Wild, spiky blond hair: a cap, spikes up and back and out to the
	-- sides, longer locks at the back, strands down the forehead.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.12 * s, 0.38 * s, head.Size.Z + 0.14 * s), C.Hair, CFrame.new(0, h - 0.06 * s, 0.03 * s))
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.14 * s, 0.95 * s, 0.26 * s), C.Hair, CFrame.new(0, h - 0.5 * s, d + 0.08 * s))
	local spikes = {
		{ 0, 0.15, 0.0, 0.7, -10, 0 }, { -0.25, 0.1, 0.05, 0.65, -20, 25 }, { 0.25, 0.1, 0.05, 0.65, -20, -25 },
		{ -0.42, 0.0, 0.1, 0.6, -10, 55 }, { 0.42, 0.0, 0.1, 0.6, -10, -55 }, { -0.15, 0.05, 0.3, 0.75, -45, 15 },
		{ 0.15, 0.05, 0.3, 0.75, -45, -15 }, { 0, -0.1, 0.45, 0.8, -70, 0 }, { -0.35, -0.2, 0.4, 0.7, -80, 35 },
		{ 0.35, -0.2, 0.4, 0.7, -80, -35 }, { -0.48, -0.35, 0.1, 0.6, 0, 80 }, { 0.48, -0.35, 0.1, 0.6, 0, -80 },
	}
	for i, sp in ipairs(spikes) do
		local cf = CFrame.new(sp[1] * s, h + sp[2] * s, sp[3] * s) * CFrame.Angles(math.rad(sp[5]), 0, math.rad(sp[6]))
		piece(head, outfit, "Spike", Vector3.new(0.24 * s, sp[4] * s, 0.2 * s), i % 3 == 0 and C.HairShade or C.Hair, cf * CFrame.new(0, sp[4] * 0.45 * s, 0))
		piece(head, outfit, "SpikeTip", Vector3.new(0.12 * s, 0.2 * s, 0.1 * s), C.Hair, cf * CFrame.new(0, sp[4] * 0.92 * s, 0))
	end
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.14 * s, 0.75 * s, head.Size.Z * 0.8), C.Hair, CFrame.new(side * (w + 0.05 * s), h - 0.5 * s, 0.08 * s))
		piece(head, outfit, "Strand", Vector3.new(0.08 * s, 0.45 * s, 0.05 * s), C.Hair, CFrame.new(side * 0.16 * s, h - 0.35 * s, -d - 0.03 * s) * CFrame.Angles(0, 0, side * 0.3))
	end
	-- A thin band with a green heart on his forehead.
	piece(head, outfit, "Headband", Vector3.new(head.Size.X + 0.1 * s, 0.09 * s, head.Size.Z + 0.1 * s), C.Band, CFrame.new(0, h - 0.27 * s, 0))
	heart(head, outfit, CFrame.new(0, h - 0.26 * s, -d - 0.07 * s), 0.3 * s, C.HeartGreen, C.HeartDark, 0.07 * s)
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		-- The black bodysuit with its muscles drawn on.
		piece(upper, outfit, "Suit", s + Vector3.new(0.06, 0.02, 0.06), C.Suit, CFrame.new())
		piece(upper, outfit, "PecLine", Vector3.new(s.X * 0.55, 0.04, 0.04), C.SuitLine, CFrame.new(0, 0.15, front - 0.04))
		piece(upper, outfit, "Sternum", Vector3.new(0.04, 0.5, 0.04), C.SuitLine, CFrame.new(0, 0.35, front - 0.04))
		for k = 0, 2 do
			piece(upper, outfit, "AbLine", Vector3.new(0.45, 0.035, 0.04), C.SuitLine, CFrame.new(0, -0.12 - k * 0.22, front - 0.04))
		end
		piece(upper, outfit, "AbMid", Vector3.new(0.035, 0.7, 0.04), C.SuitLine, CFrame.new(0, -0.35, front - 0.04))
		-- Turtleneck with a silver ring.
		piece(upper, outfit, "Turtleneck", Vector3.new(0.75, 0.4, 0.7), C.Suit, CFrame.new(0, top + 0.17, 0))
		local ring = piece(upper, outfit, "NeckRing", Vector3.new(0.82, 0.1, 0.77), C.Ring, CFrame.new(0, top + 0.12, 0))
		ring.Material = Enum.Material.Metal
		-- The cropped jacket: top half only, open at the front.
		local jh = s.Y * 0.55
		local jy = top - jh / 2 + 0.02
		piece(upper, outfit, "JacketBack", Vector3.new(s.X + 0.16, jh, 0.12), C.Jacket, CFrame.new(0, jy, back + 0.04))
		piece(upper, outfit, "JacketHem", Vector3.new(s.X + 0.18, 0.08, 0.14), C.JacketShade, CFrame.new(0, jy - jh / 2, back + 0.04))
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "JacketSide", Vector3.new(0.14, jh, s.Z + 0.16), C.Jacket, CFrame.new(side * (s.X / 2 + 0.03), jy, 0))
			piece(upper, outfit, "JacketFront", Vector3.new(s.X * 0.22, jh, 0.12), C.Jacket, CFrame.new(side * (s.X / 2 - s.X * 0.1), jy, front - 0.04))
			piece(upper, outfit, "Lapel", Vector3.new(0.12, jh * 0.8, 0.13), C.JacketLight, CFrame.new(side * (s.X / 2 - s.X * 0.2), jy + 0.05, front - 0.05) * CFrame.Angles(0, 0, side * 0.2))
			-- Big puffed shoulders.
			local puff = piece(upper, outfit, "Puff", Vector3.new(1.15, 0.9, 1.25), C.Jacket, CFrame.new(side * (s.X / 2 + 0.38), top - 0.05, 0))
			puff.Shape = Enum.PartType.Ball
			puff.Size = Vector3.new(1.15, 1.15, 1.15)
			piece(upper, outfit, "PuffTop", Vector3.new(1.0, 0.35, 1.05), C.JacketLight, CFrame.new(side * (s.X / 2 + 0.35), top + 0.3, 0) * CFrame.Angles(0, 0, side * -0.3))
		end
		-- A short stand-up collar on the jacket, behind the turtleneck.
		piece(upper, outfit, "JacketCollar", Vector3.new(s.X * 0.7, 0.35, 0.14), C.Jacket, CFrame.new(0, top + 0.12, back - 0.05))
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		-- The bodysuit runs down over his hips like a leotard (a black V).
		for k = 0, 2 do
			local w = ls.X * (0.95 - k * 0.3)
			piece(lower, outfit, "Leotard", Vector3.new(w, 0.16, 0.05), C.Suit, CFrame.new(0, ls.Y / 2 - 0.08 - k * 0.15, -ls.Z / 2 - 0.05))
			piece(lower, outfit, "LeotardBack", Vector3.new(w, 0.16, 0.05), C.Suit, CFrame.new(0, ls.Y / 2 - 0.08 - k * 0.15, ls.Z / 2 + 0.05))
		end
		-- Green belt, green heart buckle, a strap looping down his left leg.
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.18, 0.16, ls.Z + 0.18), C.Belt, CFrame.new(0, ls.Y / 2 + 0.02, 0))
		heart(lower, outfit, CFrame.new(0, ls.Y / 2 + 0.02, -ls.Z / 2 - 0.13), 0.42, C.HeartGreen, C.HeartDark, 0.09)
		local hip = Vector3.new(-ls.X / 2 - 0.08, ls.Y / 2, -0.15)
		local pts = { hip, hip + Vector3.new(-0.12, -0.7, -0.15), hip + Vector3.new(-0.08, -1.5, -0.2), hip + Vector3.new(0.15, -1.9, -0.2), hip + Vector3.new(0.3, -1.4, -0.25), hip + Vector3.new(0.35, -0.6, -0.3) }
		for i = 1, #pts - 1 do
			cyl(lower, outfit, "Strap", pts[i], pts[i + 1], 0.1, i % 2 == 0 and C.BeltDark or C.Belt)
		end
	end
	-- Long tan sleeves, puffy at the top; coiled bracelets at the wrists.
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "Sleeve", as + Vector3.new(0.14, 0.02, 0.14), C.Jacket, CFrame.new())
			if name:find("Upper") then
				piece(arm, outfit, "SleeveFold", Vector3.new(as.X + 0.18, 0.06, as.Z + 0.18), C.JacketShade, CFrame.new(0, -as.Y * 0.1, 0))
			end
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				for k = 0, 4 do
					piece(arm, outfit, "Coil", Vector3.new(as.X + 0.2, 0.07, as.Z + 0.2), k % 2 == 0 and C.Coil or C.CoilDark, CFrame.new(0, -as.Y / 2 + 0.1 + k * 0.08, 0) * CFrame.Angles(0, 0, 0.06))
				end
			end
		end
	end
	-- Ochre trousers, big green heart knee pads, ribbed boots.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				local ky = name:find("Lower") and ls.Y / 2 - 0.05 or 0
				heart(leg, outfit, CFrame.new(0, ky, -ls.Z / 2 - 0.1), 0.85, C.HeartGreen, C.HeartDark, 0.14)
				-- Ribbed boots up to mid-shin.
				for k = 0, 4 do
					piece(leg, outfit, "BootRib", Vector3.new(ls.X + 0.12, 0.1, ls.Z + 0.12), k % 2 == 0 and C.Boot or C.BootDark, CFrame.new(0, -ls.Y / 2 + 0.08 + k * 0.1, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Boot", fs + Vector3.new(0.1, 0.04, 0.16), C.Boot, CFrame.new(0, 0, -0.04))
			piece(foot, outfit, "BootToe", Vector3.new(fs.X * 0.6, fs.Y * 0.7, 0.3), C.Boot, CFrame.new(0, -0.03, -fs.Z / 2 - 0.2))
			piece(foot, outfit, "BootHeel", Vector3.new(fs.X * 0.6, 0.15, 0.3), C.BootDark, CFrame.new(0, -fs.Y / 2 - 0.05, fs.Z / 2 - 0.12))
		end
	end
end

function DioOutfit.applyLook(character)
	if character:FindFirstChild("DioOutfit") then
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
	outfit.Name = "DioOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function DioOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(DioOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[DioOutfit] " .. tostring(err))
	end
end

function DioOutfit.remove(character)
	local outfit = character:FindFirstChild("DioOutfit")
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
		if DioOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
			task.delay(0.3, function()
				if character.Parent and DioOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
					DioOutfit.apply(character)
				end
			end)
		else
			DioOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		DioOutfit.remove(character)
		update()
	end)
	update()
end

function DioOutfit.init()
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

return DioOutfit
end

-- ======================================================================
-- MODULE: OverHeaven
-- ======================================================================
__modules["OverHeaven"] = function()
--[[
	OverHeaven  (ServerScriptService.SpinServer.TuskActs.OverHeaven)

	THE WORLD OVER HEAVEN: DIO who reached Heaven (Act 39; back to The
	World, Act 21, when he goes down). His power: OVERWRITING REALITY.
	THE WAY THERE: DIO'S DIARY is hidden somewhere in DIO's Mansion (one
	of six spots; only DIO sees it glow). DIO (Act 21) holds E to read it:
	a cutscene (he can't be hurt while it plays; WorldFX "OverHeaven"
	Phase "Ascend"), then The World becomes THE WORLD OVER HEAVEN. The
	diary turns up again somewhere else after a while.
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

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")
local Moves = __require("TuskMoves")
local Dio = __require("Dio")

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
-- THE WAY TO HEAVEN: DIO'S DIARY. One copy is hidden in the mansion (one
-- of SBRMapBuilder's DiaryHide spots in DioMansion; somewhere far out if
-- the map has none). Only DIO (Act 21) can see it glow and take it ("hold
-- E: read the diary"); reading it is the ascension. Then it turns up
-- again somewhere else after a while.
---------------------------------------------------------------------------
local CollectionService = game:GetService("CollectionService")
local ascending = setmetatable({}, { __mode = "k" }) -- [player] = true while the cutscene plays
local WorldFX
local diary -- { Model, Spot }
local lastSpot

local function fireAll(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("OverHeaven", data)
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
	fireAll({ Phase = "Ascend", Player = player.UserId, Name = player.DisplayName, Character = character, Position = root and root.Position, Time = time })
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
			fireAll({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
		end
	end)
end
OverHeaven.ascend = ascend

-- The hiding places: the mansion's DiaryHide markers.
local function hidingSpots()
	local spots = {}
	local map = workspace:FindFirstChild("SBRMap")
	local mansion = (map and map:FindFirstChild("DioMansion")) or workspace:FindFirstChild("DioMansion")
	if mansion then
		for _, d in ipairs(mansion:GetDescendants()) do
			if d.Name == "DiaryHide" and d:IsA("BasePart") then
				table.insert(spots, { Position = d.Position, Name = d:GetAttribute("Spot") or "?" })
			end
		end
	end
	if #spots == 0 then
		local origin = map and map:GetAttribute("Origin") or Vector3.new()
		table.insert(spots, { Position = origin + Vector3.new(-180, 3, 110), Name = "Open" })
	end
	return spots
end

-- The book: a dark red leather cover, gold corners and clasp, cream pages.
local function buildBook(at)
	local model = Instance.new("Model")
	model.Name = "DioDiary"
	local function part(name, size, cf, color, material)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	local base = CFrame.new(at) * CFrame.Angles(0, math.rad(20), 0)
	local cover = part("Cover", Vector3.new(1.3, 0.28, 1.7), base, Color3.fromRGB(110, 20, 28), Enum.Material.Fabric)
	part("Pages", Vector3.new(1.18, 0.2, 1.6), base * CFrame.new(0.04, 0, 0), Color3.fromRGB(240, 228, 196))
	part("Spine", Vector3.new(0.12, 0.3, 1.7), base * CFrame.new(-0.62, 0, 0), Color3.fromRGB(80, 14, 20), Enum.Material.Fabric)
	part("Clasp", Vector3.new(0.14, 0.32, 0.3), base * CFrame.new(0.64, 0, 0), Color3.fromRGB(226, 184, 64), Enum.Material.Metal)
	for _, sz in ipairs({ -1, 1 }) do
		part("Corner", Vector3.new(0.24, 0.3, 0.24), base * CFrame.new(0.56, 0, sz * 0.74), Color3.fromRGB(226, 184, 64), Enum.Material.Metal)
	end
	part("Emblem", Vector3.new(0.4, 0.3, 0.4), base * CFrame.new(0.05, 0.01, 0) * CFrame.Angles(0, math.pi / 4, 0), Color3.fromRGB(226, 184, 64), Enum.Material.Metal)
	model.PrimaryPart = cover
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ReadDiary"
	prompt.ActionText = "Read the diary"
	prompt.ObjectText = "DIO'S DIARY"
	prompt.HoldDuration = 1.5
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false -- (DIO's client turns it on)
	prompt.Parent = cover
	return model, prompt
end

local spawnDiary -- (below)

local function takeDiary(S, player)
	if not diary then
		return
	end
	local state = S.States[player]
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not state or state.Act ~= DIO or not hum or hum.Health <= 0 or not root or ascending[player] then
		if S.tell then
			S.tell(player, "Denied", { Reason = "DiaryNotDio" })
		end
		return
	end
	local model = diary.Model
	if (root.Position - model:GetPivot().Position).Magnitude > 12 then
		return
	end
	diary = nil
	model:Destroy()
	fireAll({ Phase = "DiaryTaken", Player = player.UserId, Name = player.DisplayName })
	ascend(S, player, character)
	task.delay(cfg.Diary.Respawn, function()
		spawnDiary(S)
	end)
end

spawnDiary = function(S)
	if diary then
		return
	end
	local spots = hidingSpots()
	local choices = {}
	for _, s in ipairs(spots) do
		if s.Name ~= lastSpot or #spots == 1 then
			table.insert(choices, s)
		end
	end
	local spot = choices[math.random(1, #choices)]
	lastSpot = spot.Name
	local model, prompt = buildBook(spot.Position)
	CollectionService:AddTag(model, "DioDiary")
	local map = workspace:FindFirstChild("SBRMap")
	model.Parent = (map and map:FindFirstChild("DioMansion")) or map or workspace
	diary = { Model = model, Spot = spot.Name }
	prompt.Triggered:Connect(function(who)
		takeDiary(S, who)
	end)
	fireAll({ Phase = "Diary", Position = spot.Position, Spot = spot.Name })
end
OverHeaven.spawnDiary = spawnDiary
OverHeaven.takeDiary = takeDiary
function OverHeaven.diary()
	return diary
end

local started = false
function OverHeaven.Init(S)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	task.delay(cfg.Diary.FirstSpawn, function()
		pcall(spawnDiary, S)
	end)
end

return OverHeaven
end

-- ======================================================================
-- MODULE: OverHeavenOutfit
-- ======================================================================
__modules["OverHeavenOutfit"] = function()
--[[
	OverHeavenOutfit  (ServerScriptService.SpinServer.OverHeavenOutfit)

	DIO's look as THE WORLD OVER HEAVEN (TuskAct 39), built from blocky
	parts, matched to his art (2026-11-29). Not his Part 3 look (DioOutfit):
	  * pale LAVENDER skin all over (head and bare arms)
	  * LONG, flowing BLOND hair: wild on top, falling past his shoulders
	    and down his back to the waist
	  * a GOLD DIADEM across his forehead rising to a point in the
	    middle, and a gold mark down his left cheek; gold eyes
	  * a huge GOLD BROAD COLLAR over his shoulders and chest, ribbed,
	    with a gold "D" hanging at the front
	  * a sleeveless WHITE top, a white sash with a long panel hanging in
	    front, baggy WHITE trousers, and a long WHITE CAPE behind
	  * gold armbands, gold bracelets, gold anklets with a "D", gold shoes
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local OverHeavenOutfit = {}
OverHeavenOutfit.Act = 39

local OutfitVariants = __require("OutfitVariants")
local WHO = "Dio" -- (for its alternate looks)

local C = {
	Skin = Color3.fromRGB(196, 186, 230),
	SkinShade = Color3.fromRGB(160, 148, 206),
	Hair = Color3.fromRGB(240, 206, 96),
	HairShade = Color3.fromRGB(196, 158, 52),
	Gold = Color3.fromRGB(226, 184, 64),
	GoldDark = Color3.fromRGB(160, 120, 36),
	GoldLight = Color3.fromRGB(250, 220, 120),
	White = Color3.fromRGB(246, 244, 240),
	WhiteShade = Color3.fromRGB(214, 210, 214),
	Eye = Color3.fromRGB(250, 210, 80),
	Lips = Color3.fromRGB(110, 70, 120),
	Brow = Color3.fromRGB(150, 110, 40),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset, material)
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
	p.Material = material or Enum.Material.SmoothPlastic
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

-- A gold "D" on the front face of a part.
local function letterD(part, size)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Fondamento
	t.TextScaled = true
	t.Text = "D"
	t.TextColor3 = Color3.fromRGB(120, 84, 20)
	t.Parent = gui
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Pale lavender skin over the head; the face drawn on top.
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	local zf = -d - 0.012 * s
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.16 * s, zf) * CFrame.Angles(0, 0, side * -0.3))
		piece(head, outfit, "EyeWhite", Vector3.new(0.19 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(250, 246, 236), CFrame.new(side * 0.2 * s, 0.05 * s, zf + 0.004 * s))
		piece(head, outfit, "Eye", Vector3.new(0.08 * s, 0.065 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, zf - 0.002 * s), Enum.Material.Neon)
		piece(head, outfit, "LidLine", Vector3.new(0.21 * s, 0.025 * s, 0.03 * s), C.SkinShade, CFrame.new(side * 0.2 * s, 0.095 * s, zf - 0.002 * s))
	end
	piece(head, outfit, "Nose", Vector3.new(0.06 * s, 0.16 * s, 0.05 * s), C.SkinShade, CFrame.new(0, -0.06 * s, zf - 0.01 * s))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.05 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, zf))
	-- The gold mark down his left cheek (and a small one under the right eye).
	piece(head, outfit, "CheekMark", Vector3.new(0.06 * s, 0.34 * s, 0.03 * s), C.Gold, CFrame.new(0.33 * s, -0.12 * s, zf), Enum.Material.Metal)
	piece(head, outfit, "CheekMarkTip", Vector3.new(0.12 * s, 0.05 * s, 0.03 * s), C.Gold, CFrame.new(0.3 * s, 0.04 * s, zf), Enum.Material.Metal)
	-- The diadem: a band across the forehead rising to a point in the middle.
	piece(head, outfit, "Diadem", Vector3.new(head.Size.X + 0.12 * s, 0.09 * s, head.Size.Z + 0.12 * s), C.Gold, CFrame.new(0, h - 0.24 * s, 0), Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "DiademRise", Vector3.new(0.08 * s, 0.34 * s, 0.05 * s), C.Gold, CFrame.new(side * 0.08 * s, h - 0.08 * s, -d - 0.06 * s) * CFrame.Angles(0, 0, side * 0.45), Enum.Material.Metal)
	end
	piece(head, outfit, "DiademGem", Vector3.new(0.1 * s, 0.1 * s, 0.05 * s), C.GoldLight, CFrame.new(0, h + 0.04 * s, -d - 0.07 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
	-- Hair: a wild cap with spikes, long locks at the sides and back.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.14 * s, 0.36 * s, head.Size.Z + 0.16 * s), C.Hair, CFrame.new(0, h - 0.04 * s, 0.04 * s))
	local spikes = {
		{ 0, 0.12, 0.05, 0.6, -15, 0 }, { -0.25, 0.08, 0.05, 0.6, -20, 30 }, { 0.25, 0.08, 0.05, 0.6, -20, -30 },
		{ -0.42, -0.05, 0.1, 0.55, -10, 65 }, { 0.42, -0.05, 0.1, 0.55, -10, -65 }, { 0, 0.0, 0.35, 0.7, -60, 0 },
		{ -0.2, 0.0, 0.32, 0.65, -55, 25 }, { 0.2, 0.0, 0.32, 0.65, -55, -25 },
	}
	for i, sp in ipairs(spikes) do
		local cf = CFrame.new(sp[1] * s, h + sp[2] * s, sp[3] * s) * CFrame.Angles(math.rad(sp[5]), 0, math.rad(sp[6]))
		piece(head, outfit, "Spike", Vector3.new(0.24 * s, sp[4] * s, 0.2 * s), i % 3 == 0 and C.HairShade or C.Hair, cf * CFrame.new(0, sp[4] * 0.45 * s, 0))
	end
	-- Fringe strands falling over the diadem.
	for _, x in ipairs({ -0.3, -0.12, 0.14, 0.32 }) do
		piece(head, outfit, "Fringe", Vector3.new(0.1 * s, 0.36 * s, 0.05 * s), C.Hair, CFrame.new(x * s, h - 0.12 * s, -d - 0.04 * s) * CFrame.Angles(0, 0, x * 0.8))
	end
	-- Long locks at the sides, falling past his jaw.
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideLock", Vector3.new(0.18 * s, 1.15 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.1 * s, 0.08 * s))
		piece(head, outfit, "SideLockTip", Vector3.new(0.14 * s, 0.4 * s, head.Size.Z * 0.5), C.HairShade, CFrame.new(side * (w + 0.12 * s), -0.75 * s, 0.12 * s) * CFrame.Angles(0, 0, side * 0.2))
	end
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.18 * s, 1.1 * s, 0.3 * s), C.Hair, CFrame.new(0, -0.05 * s, d + 0.12 * s))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		-- The sleeveless white top.
		piece(upper, outfit, "Top", s + Vector3.new(0.06, 0.02, 0.06), C.White, CFrame.new())
		piece(upper, outfit, "TopFold", Vector3.new(0.04, s.Y * 0.6, 0.04), C.WhiteShade, CFrame.new(0, -0.15, front - 0.04))
		piece(upper, outfit, "Neck", Vector3.new(0.6, 0.3, 0.55), C.Skin, CFrame.new(0, top + 0.12, 0))
		-- The broad gold collar: plates fanning round the neck over shoulders and chest.
		local n = 9
		for k = 0, n - 1 do
			local a = (k / (n - 1) - 0.5) * math.pi * 0.95
			local r = 0.62
			local cf = CFrame.new(0, top - 0.02, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(math.rad(28), 0, 0)
			piece(upper, outfit, "Collar", Vector3.new(0.36, 0.08, 0.62), k % 2 == 0 and C.Gold or C.GoldLight, cf, Enum.Material.Metal)
			piece(upper, outfit, "CollarRib", Vector3.new(0.38, 0.09, 0.05), C.GoldDark, cf * CFrame.new(0, 0, -0.2), Enum.Material.Metal)
		end
		-- (and across the back and over the shoulders)
		piece(upper, outfit, "CollarBack", Vector3.new(s.X * 0.9, 0.08, 0.6), C.Gold, CFrame.new(0, top + 0.02, back - 0.2) * CFrame.Angles(math.rad(-20), 0, 0), Enum.Material.Metal)
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "CollarShoulder", Vector3.new(0.75, 0.1, s.Z + 0.12), C.Gold, CFrame.new(side * (s.X / 2 - 0.1), top + 0.02, 0) * CFrame.Angles(0, 0, side * -0.3), Enum.Material.Metal)
			piece(upper, outfit, "CollarShoulderRib", Vector3.new(0.05, 0.11, s.Z + 0.14), C.GoldDark, CFrame.new(side * (s.X / 2 + 0.08), top - 0.04, 0) * CFrame.Angles(0, 0, side * -0.3), Enum.Material.Metal)
		end
		piece(upper, outfit, "CollarRim", Vector3.new(s.X * 0.75, 0.07, 0.07), C.GoldDark, CFrame.new(0, top - 0.32, front - 0.12), Enum.Material.Metal)
		-- The gold "D" hanging at the front.
		local dPlate = piece(upper, outfit, "DPlate", Vector3.new(0.34, 0.38, 0.06), C.GoldLight, CFrame.new(0, top - 0.5, front - 0.08), Enum.Material.Metal)
		letterD(dPlate)
		-- The cape: long white panels hanging from the shoulders behind, flaring out.
		for k = -2, 2 do
			local len = 4.6 - math.abs(k) * 0.25
			local cf = CFrame.new(k * 0.42, top - 0.1, back + 0.12) * CFrame.Angles(math.rad(8), math.rad(k * 6), math.rad(k * 3)) * CFrame.new(0, -len / 2, 0.05 * math.abs(k))
			piece(upper, outfit, "Cape", Vector3.new(0.46, len, 0.06), k % 2 == 0 and C.White or C.WhiteShade, cf, Enum.Material.Fabric)
		end
		-- His long hair falling down his back to the waist, over the cape.
		for k = -2, 2 do
			local len = 2.2 - math.abs(k) * 0.25
			local hairCf = CFrame.new(k * 0.22, top + 0.5, back + 0.24) * CFrame.Angles(math.rad(6), 0, math.rad(k * -4)) * CFrame.new(0, -len / 2, 0)
			piece(upper, outfit, "LongHair", Vector3.new(0.26, len, 0.14), math.abs(k) == 1 and C.HairShade or C.Hair, hairCf)
		end
		-- The mane: big locks spilling out to both sides, past his shoulders.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 3 do
				local len = 1.9 - k * 0.15
				local cf = CFrame.new(side * (0.55 + k * 0.08), top + 1.0 - k * 0.1, 0.1 + k * 0.1) * CFrame.Angles(math.rad(-8 + k * 6), 0, side * math.rad(28 + k * 9)) * CFrame.new(0, -len / 2, 0)
				piece(upper, outfit, "Mane", Vector3.new(0.3, len, 0.42 - k * 0.04), k % 2 == 0 and C.Hair or C.HairShade, cf)
				piece(upper, outfit, "ManeTip", Vector3.new(0.16, 0.36, 0.2), C.Hair, cf * CFrame.new(side * 0.04, -len / 2 - 0.12, 0) * CFrame.Angles(0, 0, side * 0.35))
			end
		end
		-- Locks over his shoulders, falling down his chest.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "ShoulderLock", Vector3.new(0.22, 1.1, 0.16), C.Hair, CFrame.new(side * 0.55, top - 0.15, front - 0.18) * CFrame.Angles(math.rad(-6), 0, side * 0.12))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.1, 0.02, 0.1), C.White, CFrame.new(), Enum.Material.Fabric)
		-- The white sash, a gold edge, and the long panel hanging in front.
		piece(lower, outfit, "Sash", Vector3.new(ls.X + 0.2, 0.28, ls.Z + 0.2), C.WhiteShade, CFrame.new(0, ls.Y / 2, 0), Enum.Material.Fabric)
		piece(lower, outfit, "SashEdge", Vector3.new(ls.X + 0.22, 0.05, ls.Z + 0.22), C.Gold, CFrame.new(0, ls.Y / 2 + 0.14, 0), Enum.Material.Metal)
		piece(lower, outfit, "Panel", Vector3.new(0.5, 2.0, 0.06), C.White, CFrame.new(0, ls.Y / 2 - 1.05, -ls.Z / 2 - 0.12), Enum.Material.Fabric)
		piece(lower, outfit, "PanelHem", Vector3.new(0.52, 0.06, 0.07), C.Gold, CFrame.new(0, ls.Y / 2 - 2.03, -ls.Z / 2 - 0.12), Enum.Material.Metal)
	end
	-- Bare lavender arms, gold armbands and bracelets.
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "ArmSkin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") or name == "Left Arm" or name == "Right Arm" then
				local y = name:find("Upper") and -as.Y * 0.05 or as.Y * 0.2
				piece(arm, outfit, "Armband", Vector3.new(as.X + 0.14, 0.2, as.Z + 0.14), C.Gold, CFrame.new(0, y, 0), Enum.Material.Metal)
				piece(arm, outfit, "ArmbandEdge", Vector3.new(as.X + 0.16, 0.05, as.Z + 0.16), C.GoldDark, CFrame.new(0, y + 0.1, 0), Enum.Material.Metal)
			end
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				piece(arm, outfit, "Bracelet", Vector3.new(as.X + 0.14, 0.24, as.Z + 0.14), C.Gold, CFrame.new(0, -as.Y / 2 + 0.14, 0), Enum.Material.Metal)
			end
		end
	end
	-- Baggy white trousers, gold anklets with a "D", gold shoes.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "Trousers", ls + Vector3.new(0.26, 0.02, 0.26), C.White, CFrame.new(), Enum.Material.Fabric)
			piece(leg, outfit, "Fold", Vector3.new(ls.X + 0.28, 0.05, 0.06), C.WhiteShade, CFrame.new(0, ls.Y * 0.1, -ls.Z / 2 - 0.14))
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				local y = -ls.Y / 2 + 0.22
				piece(leg, outfit, "Anklet", Vector3.new(ls.X + 0.32, 0.26, ls.Z + 0.32), C.Gold, CFrame.new(0, y, 0), Enum.Material.Metal)
				local tab = piece(leg, outfit, "AnkletD", Vector3.new(0.3, 0.3, 0.05), C.GoldLight, CFrame.new(0, y, -ls.Z / 2 - 0.19), Enum.Material.Metal)
				letterD(tab)
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Shoe", fs + Vector3.new(0.1, 0.04, 0.14), C.Gold, CFrame.new(0, 0, -0.04), Enum.Material.Metal)
			piece(foot, outfit, "ShoeToe", Vector3.new(fs.X * 0.5, fs.Y * 0.6, 0.3), C.GoldLight, CFrame.new(0, -0.04, -fs.Z / 2 - 0.18), Enum.Material.Metal)
		end
	end
end

function OverHeavenOutfit.applyLook(character)
	if character:FindFirstChild("OverHeavenOutfit") then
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
	-- (the face decal is covered by his skin; hide it so it doesn't show through)
	local face = head:FindFirstChildOfClass("Decal")
	if face then
		store.Hidden[face] = face.Transparency
		face.Transparency = 1
	end
	local outfit = Instance.new("Model")
	outfit.Name = "OverHeavenOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function OverHeavenOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(OverHeavenOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[OverHeavenOutfit] " .. tostring(err))
	end
end

function OverHeavenOutfit.remove(character)
	local outfit = character:FindFirstChild("OverHeavenOutfit")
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
		if character:GetAttribute("TuskAct") == OverHeavenOutfit.Act then
			task.delay(0.35, function()
				if character.Parent and character:GetAttribute("TuskAct") == OverHeavenOutfit.Act then
					OverHeavenOutfit.apply(character)
				end
			end)
		else
			OverHeavenOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		OverHeavenOutfit.remove(character)
		update()
	end)
	update()
end

function OverHeavenOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Stand-user NPCs (StandBots) wear it too.
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return OverHeavenOutfit
end
end
