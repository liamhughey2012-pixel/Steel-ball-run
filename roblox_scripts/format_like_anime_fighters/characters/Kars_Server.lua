--[[
	Kars_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Kars (Part 2): the Pillar Man's blades of light; the Ultimate Lifeform from the Red Stone of Aja.
	Its other half is Kars_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Kars = {
	M1 = { -- LIGHT MODE COMBO: blades of light from his forearms; the 4th is a rising slash
		Interval = 0.24, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.06,
		HitboxSize = Vector3.new(6, 5, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 3 },
			{ Damage = 4.2, Stun = 0.45, Knockback = 5 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 30, Launch = 22, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	BladeDash = { -- 1: he's through them in a flash of light: everyone on the line is cut
		Cooldown = 9, Windup = 0.18, Distance = 26, Width = 5,
		Damage = 11, Stun = 0.8, Knockback = 14,
	},
	Absorb = { -- 2: grab the nearest enemy; his flesh absorbs theirs (held, hurt, he heals)
		Cooldown = 13, MissCooldown = 3, Windup = 0.2, Range = 8, Cone = 80,
		Time = 1.5, Tick = 0.3, TickDamage = 3, HealPerDamage = 0.9,
		EndKnockback = 32, EndStun = 0.6,
	},
	Ambush = { -- 3: he melts into the ground and bursts up behind the nearest enemy with an uppercut
		Cooldown = 12, MissCooldown = 3, Windup = 0.45, Range = 40, Cone = 80, Behind = 3,
		Damage = 10, Stun = 0.9, Launch = 26, Knockback = 8,
	},
	Ultimate = { -- SHINING BLADE STORM: a whirlwind of light blades round him, then a burst
		Windup = 2.2, -- (a short cutscene; he's untouchable)
		Radius = 13, Time = 3, Tick = 0.25, TickDamage = 2.5, Pull = 6,
		BurstDamage = 14, BurstStun = 1.1, BurstKnockback = 46, BurstLaunch = 18,
	},
	Stone = { -- THE RED STONE OF AJA: hidden in Fort Dust; Kars takes it to become the Ultimate Lifeform
		-- (Made easier 2026-11-29: was a 6 s hold broken by any hit, 2 guardians with 260 HP, back every 4 min.)
		FirstSpawn = 10, Respawn = 150, CutsceneTime = 8,
		Channel = 3, -- seconds Kars must hold it (staying close) to take it
		ChannelRange = 14,
		ChannelSlow = 0.6, -- his walk speed while holding it (x)
		BreakDamage = 8, -- only a hit this big breaks the hold...
		BreakByNPCs = false, -- ...and only from a player (guardians and NPCs can't break it)
		RetryDelay = 2, -- after the hold breaks
		Guardians = 1, GuardianHealth = 150, -- Hamon guardians that attack Kars players near the stone
		GuardianLeash = 45,
		Bounty = 300, -- the bounty board's contract on the stone (paid to the Kars who takes it)
		UltimateBounty = 300, -- the Ultimate Lifeform is worth this much more on the bounty board
	},
}
TuskConfig.UltimateKars = {
	Passive = { Regen = 2, Speed = 1.15 }, -- health per second, and always a little faster
	M1 = { -- ULTIMATE COMBO: heavier blows
		Interval = 0.23, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.05,
		HitboxSize = Vector3.new(6.5, 5.5, 8), HitboxForward = 4.2, MaxTargets = 4,
		Hits = {
			{ Damage = 4.4, Stun = 0.45, Knockback = 4 },
			{ Damage = 4.4, Stun = 0.45, Knockback = 4 },
			{ Damage = 5, Stun = 0.5, Knockback = 6 },
			{ Damage = 9, Stun = 0.65, Knockback = 44, Launch = 22, ShockwaveRadius = 8, AoeRadius = 7.5 },
		},
	},
	Hamon = { -- 1: HAMON OF THE ULTIMATE: a cone of golden Hamon lightning
		Cooldown = 10, Windup = 0.35, Range = 28, Cone = 55,
		Damage = 16, Stun = 1.0, Knockback = 24, Launch = 8,
	},
	Feathers = { -- 2: FEATHER BLADES: a fan of razor feathers from his wings
		Cooldown = 9, Windup = 0.25, Count = 9, Spread = 6, Range = 46, Width = 2.2,
		Damage = 4, MaxPerTarget = 3, Stun = 0.35, Knockback = 6,
	},
	Spikes = { -- 3: FLESH SPIKES: bone spikes burst from the ground in a line
		Cooldown = 11, Windup = 0.3, Gap = 0.08, Distances = { 5, 10, 15, 20, 25, 30, 35 }, Radius = 4.5,
		Damage = 6, Stun = 0.6, Launch = 20, Knockback = 6,
	},
	Ultimate = { -- RED STONE BEAM: the Stone of Aja focuses the sun into a beam
		Windup = 2.8, -- (the cutscene plays in this; he's untouchable)
		Length = 95, Width = 6,
		Damage = 30, Stun = 1.4, Knockback = 40, Launch = 12,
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "kars" or __expect.Side ~= "server") then
		error("this is the code for Kars_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Kars_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: Kars
-- ======================================================================
__modules["Kars"] = function()
--[[
	Kars  (ServerScriptService.SpinServer.TuskActs.Kars)

	KARS (Part 2): a Pillar Man. No Stand: blades of light grow from his
	forearms. Registered as "Act" 41.
	  M1        LIGHT MODE COMBO: blade slashes; the 4th is a rising slash
	  Ability 1 BRILLIANT BLADE: he's through them in a flash of light:
	            everyone on the line is cut
	  Ability 2 FLESH ABSORPTION: he grabs the nearest enemy and his flesh
	            absorbs theirs: held and hurt, and he heals; then thrown off
	  Ability 3 PILLAR MAN'S AMBUSH: he melts into the ground and bursts up
	            behind the nearest enemy with an uppercut
	  Ultimate  SHINING BLADE STORM: a whirlwind of light blades round him,
	            pulling people in, then a burst
	THE RED STONE OF AJA: one is hidden somewhere in Fort Dust, guarded by
	a HAMON GUARDIAN (an NPC that goes after Kars players). Only Kars sees it
	glow red (through walls) and can take it: hold E, then hold on to it
	for 3 s (CHANNEL) while staying close; a real hit from a PLAYER breaks
	it (8+ damage; guardians and NPCs can't), with a short wait before
	trying again, and everyone is told where he is. With it he
	becomes the ULTIMATE LIFEFORM (TuskActs/UltimateKars) after a
	cutscene. It's on the bounty board (Kars.OnTaken / OnSpawned) and turns
	up again elsewhere a while later.
	Numbers: TuskConfig.Kars. All damage goes through S.hit.
]]

local CollectionService = game:GetService("CollectionService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")
local Moves = __require("TuskMoves")
local Registry = __require("TuskActRegistry")
local function TuskActRegistryStart(who)
	return Registry.StartAct[who]
end

local Kars = {}
local cfg = TuskConfig.Kars
local ACT, ULTIMATE = 41, 42

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

function Kars.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: BRILLIANT BLADE
---------------------------------------------------------------------------
local function bladeDash(S, player, state, aim)
	local c = cfg.BladeDash
	if not ready(S, player, state, "BladeDash", 1) then
		return
	end
	S.startCooldown(player, state, "BladeDash", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	S.fx("Ability", { Character = character, Act = ACT, Move = "BladeDash", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local from = r.Position
		local to = Moves.safeStep(char, r, dir, c.Distance) or from
		local len = (to - from).Magnitude
		if len > 1 then
			local mid = (from + to) / 2
			Moves.boxHit(S, player, CFrame.lookAt(mid, to), Vector3.new(c.Width, 6, len + 4), { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Source = "KarsBlade" }, 6)
			r.CFrame = CFrame.lookAt(to, to + dir)
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "BladeDash", Phase = "Cut", From = from, To = to })
	end)
end

---------------------------------------------------------------------------
-- 2: FLESH ABSORPTION
---------------------------------------------------------------------------
local held = setmetatable({}, { __mode = "k" }) -- [root] = count

local function pin(root)
	held[root] = (held[root] or 0) + 1
	root.Anchored = true
end

local function unpin(root)
	local n = (held[root] or 1) - 1
	held[root] = n > 0 and n or nil
	if n <= 0 and root.Parent and not root:GetAttribute("Pinned") then
		local character = root.Parent
		if not (character and character:GetAttribute("TimeStopped")) then
			root.Anchored = false
		end
	end
end

local function absorb(S, player, state, aim)
	local c = cfg.Absorb
	if not ready(S, player, state, "Absorb", 2) then
		return
	end
	local character, humanoid, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "Absorb", c.MissCooldown, 2)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Absorb", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Absorb", c.Cooldown, 2)
	S.lock(state, c.Windup + c.Time + 0.2)
	local tr = target:FindFirstChild("HumanoidRootPart")
	target:PivotTo(CFrame.lookAt((root.CFrame * CFrame.new(0, 0, -2.6)).Position, root.Position))
	pin(tr)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Absorb", Phase = "Grab", Target = target, Time = c.Time + c.Windup })
	local released = false
	local function release(push)
		if released then
			return
		end
		released = true
		unpin(tr)
		local _, _, r = alive(S, player)
		if push and r and target.Parent then
			local away = Moves.flat(tr.Position - r.Position)
			S.hit(player, target, { Damage = 1, Stun = c.EndStun, Knockback = c.EndKnockback, Direction = away, Position = tr.Position, Source = "KarsAbsorb" })
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "Absorb", Phase = "End", Target = target })
	end
	local ticks = math.max(1, math.floor(c.Time / c.Tick))
	local life = state.Life
	for i = 1, ticks do
		task.delay(c.Windup + i * c.Tick, function()
			if released then
				return
			end
			if not S.stillValid(player, state, life) or not aliveModel(target) then
				release(false)
				return
			end
			local hum = target:FindFirstChildOfClass("Humanoid")
			local before = hum.Health
			if S.hit(player, target, { Damage = c.TickDamage, Stun = c.Tick + 0.15, Knockback = 0, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Source = "KarsAbsorb" }) then
				local taken = math.max(0, before - hum.Health)
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + taken * c.HealPerDamage)
				S.fx("Ability", { Character = character, Act = ACT, Move = "Absorb", Phase = "Tick", Target = target, Heal = taken * c.HealPerDamage })
			end
			if i == ticks then
				release(true)
			end
		end)
	end
	task.delay(c.Windup + c.Time + 0.5, function()
		release(false)
	end)
end

---------------------------------------------------------------------------
-- 3: PILLAR MAN'S AMBUSH
---------------------------------------------------------------------------
local function ambush(S, player, state, aim)
	local c = cfg.Ambush
	if not ready(S, player, state, "Ambush", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "Ambush", c.MissCooldown, 3)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Ambush", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Ambush", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.3)
	local life = state.Life
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	character:SetAttribute(iframes, true) -- (inside the ground)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Ambush", Phase = "Sink", From = root.Position, Target = target, Windup = c.Windup })
	task.delay(c.Windup, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
		end
		if not S.stillValid(player, state, life) then
			return
		end
		local _, _, r = alive(S, player)
		local tr = target:FindFirstChild("HumanoidRootPart")
		if not tr or not aliveModel(target) then
			return
		end
		local behind = tr.Position - Moves.flat(tr.CFrame.LookVector) * c.Behind
		r.CFrame = CFrame.lookAt(behind, Vector3.new(tr.Position.X, behind.Y, tr.Position.Z))
		S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = Moves.flat(tr.Position - behind), Position = tr.Position, Source = "KarsAmbush" })
		S.fx("Ability", { Character = character, Act = ACT, Move = "Ambush", Phase = "Burst", Position = behind, Target = target })
	end)
end

function Kars.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		bladeDash(S, player, state, aim)
	elseif slot == 2 then
		absorb(S, player, state, aim)
	elseif slot == 3 then
		ambush(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- SHINING BLADE STORM (ultimate)
---------------------------------------------------------------------------
function Kars.Ultimate(S, player, state, aim)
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
	S.lock(state, u.Windup + u.Time + 0.3)
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Call", Windup = u.Windup })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute(iframes, nil)
		end
		if state.Life ~= life or not alive(S, player) then
			if character.Parent then
				character:SetAttribute("Armored", nil)
			end
			return
		end
		S.finishUltimate(player, state)
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Storm", Radius = u.Radius, Time = u.Time })
		local ticks = math.floor(u.Time / u.Tick)
		for i = 1, ticks do
			task.delay(i * u.Tick, function()
				local char, _, r = alive(S, player)
				if state.Life ~= life or not r then
					return
				end
				for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, 10)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr then
						local toward = Moves.flat(r.Position - tr.Position)
						S.hit(player, target, { Damage = u.TickDamage, Stun = u.Tick + 0.2, Knockback = u.Pull, Direction = toward, Position = tr.Position, Source = "KarsStorm" })
					end
				end
				if i == ticks then
					if char.Parent then
						char:SetAttribute("Armored", nil)
					end
					Moves.aoe(S, player, r.Position, u.Radius + 2, { Damage = u.BurstDamage, Stun = u.BurstStun, Knockback = u.BurstKnockback, Launch = u.BurstLaunch, Source = "KarsStormBurst" }, 10)
					S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Burst", Position = r.Position, Radius = u.Radius })
				end
			end)
		end
	end)
end

function Kars.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

---------------------------------------------------------------------------
-- THE RED STONE OF AJA (hidden in Fort Dust; only Kars can take it)
---------------------------------------------------------------------------
local stone -- { Model, Spot }
local lastSpot
local ascending = setmetatable({}, { __mode = "k" })
local WorldFX

local function fireAll(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("RedStone", data)
end

local SPOTS = { { 0, 0 }, { -16, -14 }, { 16, 14 }, { 17, -15 }, { -17, 15 }, { 0, 20 } }

local function stoneSpots()
	local spots = {}
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local fort = map and map:FindFirstChild("FortDust", true)
	local center = fort and fort:GetPivot().Position or (origin + Vector3.new(10, 0, -410))
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {}
	for k, o in ipairs(SPOTS) do
		local x, z = center.X + o[1], center.Z + o[2]
		local hit = workspace:Raycast(Vector3.new(x, center.Y + 40, z), Vector3.new(0, -80, 0), params)
		local y = hit and hit.Position.Y or origin.Y
		table.insert(spots, { Position = Vector3.new(x, y + 2.2, z), Name = "Fort" .. k })
	end
	return spots
end

local function buildStone(at)
	local model = Instance.new("Model")
	model.Name = "RedStoneOfAja"
	local function part(name, size, cf, color, material, shape)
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
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	-- The stone on a little stone plinth.
	part("Plinth", Vector3.new(1.6, 1.4, 1.6), CFrame.new(at - Vector3.new(0, 1.5, 0)), Color3.fromRGB(150, 130, 104), Enum.Material.Sandstone)
	local gem = part("Stone", Vector3.new(0.9, 1.2, 0.9), CFrame.new(at) * CFrame.Angles(0, math.rad(45), math.rad(15)), Color3.fromRGB(200, 20, 30), Enum.Material.Glass)
	gem.Transparency = 0.15
	part("Core", Vector3.new(0.5, 0.7, 0.5), CFrame.new(at) * CFrame.Angles(0, math.rad(45), math.rad(15)), Color3.fromRGB(255, 70, 60), Enum.Material.Neon)
	model.PrimaryPart = gem
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TakeStone"
	prompt.ActionText = "Take the stone"
	prompt.ObjectText = "THE RED STONE OF AJA"
	prompt.HoldDuration = 1
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false -- (Kars's client turns it on)
	prompt.Parent = gem
	return model, prompt
end

local spawnStone

local function ascend(S, player, character)
	local time = cfg.Stone.CutsceneTime
	ascending[player] = true
	local iframes = S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local token = tostring({})
	character:SetAttribute("UltimateToken", token)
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
		if character.Parent and character:GetAttribute("UltimateToken") == token then
			character:SetAttribute("UltimateToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		local st = S.States[player]
		local hum = character:FindFirstChildOfClass("Humanoid")
		if player.Character == character and hum and hum.Health > 0 and st and st.Act == ACT then
			S.select(player, ULTIMATE, true)
			fireAll({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
		end
	end)
end
Kars.ascend = ascend

Kars.OnTaken = {} -- function(player) when a Kars takes the stone (the bounty board)
Kars.OnSpawned = {}
local channel -- { Player, Character, Token, Until }
local retryAt = setmetatable({}, { __mode = "k" })
local guardians = {}

local function breakChannel(S, reason)
	local ch = channel
	if not ch then
		return
	end
	channel = nil
	retryAt[ch.Player] = workspace:GetServerTimeNow() + cfg.Stone.RetryDelay
	local hum = ch.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "RedStoneChannel", nil)
	end
	if S.tell and reason then
		S.tell(ch.Player, "Denied", { Reason = reason })
	end
	fireAll({ Phase = "ChannelBroken", Player = ch.Player.UserId, Character = ch.Character })
end
Kars.breakChannel = breakChannel

local function finishTake(S, player, character)
	local model = stone and stone.Model
	stone = nil
	if model then
		model:Destroy()
	end
	for _, g in ipairs(guardians) do
		pcall(function()
			__require("StandBots").removeCustom(g)
		end)
	end
	guardians = {}
	fireAll({ Phase = "Taken", Player = player.UserId, Name = player.DisplayName })
	for _, fn in ipairs(Kars.OnTaken) do
		task.spawn(fn, player)
	end
	ascend(S, player, character)
	task.delay(cfg.Stone.Respawn, function()
		spawnStone(S)
	end)
end

-- Hold E: the CHANNEL begins. Stay close, don't get hit.
local function takeStone(S, player)
	if not stone or channel then
		return
	end
	local state = S.States[player]
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not state or state.Act ~= ACT or not hum or hum.Health <= 0 or not root or ascending[player] then
		if S.tell then
			S.tell(player, "Denied", { Reason = "StoneNotKars" })
		end
		return
	end
	if (retryAt[player] or 0) > workspace:GetServerTimeNow() then
		if S.tell then
			S.tell(player, "Denied", { Reason = "StoneRetry" })
		end
		return
	end
	local at = stone.Model:GetPivot().Position
	if (root.Position - at).Magnitude > 12 then
		return
	end
	local token = tostring({})
	local time = cfg.Stone.Channel
	channel = { Player = player, Character = character, Token = token, Until = workspace:GetServerTimeNow() + time }
	S.Adapter.setMoveModifier(hum, "RedStoneChannel", cfg.Stone.ChannelSlow or 0.25)
	-- Everyone is told where he is.
	fireAll({ Phase = "Channel", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Time = time })
	task.spawn(function()
		while channel and channel.Token == token do
			task.wait(0.2)
			if not channel or channel.Token ~= token then
				return
			end
			local h = character:FindFirstChildOfClass("Humanoid")
			local r = character:FindFirstChild("HumanoidRootPart")
			local st = S.States[player]
			if not h or h.Health <= 0 or not r or not st or st.Act ~= ACT or not stone then
				breakChannel(S, nil)
				return
			end
			if (r.Position - at).Magnitude > cfg.Stone.ChannelRange then
				breakChannel(S, "StoneBroken")
				return
			end
			if workspace:GetServerTimeNow() >= channel.Until then
				channel = nil
				S.Adapter.setMoveModifier(h, "RedStoneChannel", nil)
				finishTake(S, player, character)
				return
			end
		end
	end)
end
Kars.takeStone = takeStone

-- The stone's Hamon guardians: they go after Kars players near it.
local function spawnGuardians(S, at)
	local ok, StandBots = pcall(function()
		return __require("StandBots")
	end)
	if not ok or not StandBots or not StandBots.spawnCustom then
		return
	end
	local act
	for _, who in ipairs({ "Joseph", "Jotaro", "Polnareff", "Johnny" }) do
		local a = TuskActRegistryStart(who)
		if a and S.hasAct and S.hasAct(a) then
			act = a
			break
		end
	end
	if not act then
		return
	end
	for k = 1, cfg.Stone.Guardians do
		local ang = k / cfg.Stone.Guardians * math.pi * 2
		local bot = StandBots.spawnCustom({
			Act = act, Name = "Hamon Guardian", Position = at + Vector3.new(math.cos(ang) * 7, 2, math.sin(ang) * 7),
			Health = cfg.Stone.GuardianHealth, Aggro = 50, Leash = cfg.Stone.GuardianLeash,
			Look = { Skin = Color3.fromRGB(226, 190, 150), Torso = Color3.fromRGB(150, 40, 40), Legs = Color3.fromRGB(60, 50, 40) },
			Filter = function(player, character)
				local st = S.States[player]
				return st ~= nil and (st.Act == ACT or st.Act == ULTIMATE)
			end,
		})
		if bot then
			table.insert(guardians, bot)
		end
	end
end

spawnStone = function(S)
	if stone then
		return
	end
	local spots = stoneSpots()
	local choices = {}
	for _, s in ipairs(spots) do
		if s.Name ~= lastSpot then
			table.insert(choices, s)
		end
	end
	if #choices == 0 then
		choices = spots
	end
	local spot = choices[math.random(1, #choices)]
	lastSpot = spot.Name
	local model, prompt = buildStone(spot.Position)
	CollectionService:AddTag(model, "RedStoneOfAja")
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	stone = { Model = model, Spot = spot.Name }
	prompt.Triggered:Connect(function(who)
		takeStone(S, who)
	end)
	for _, g in ipairs(guardians) do
		pcall(function()
			__require("StandBots").removeCustom(g)
		end)
	end
	guardians = {}
	pcall(spawnGuardians, S, spot.Position)
	fireAll({ Phase = "Spawned", Position = spot.Position })
	for _, fn in ipairs(Kars.OnSpawned) do
		task.spawn(fn)
	end
end
Kars.spawnStone = spawnStone
function Kars.stone()
	return stone
end

local started = false
function Kars.Init(S)
	if started then
		return
	end
	started = true
	task.delay(cfg.Stone.FirstSpawn, function()
		pcall(spawnStone, S)
	end)
	-- A hit on the Kars holding the stone breaks his channel.
	if S.Adapter and S.Adapter.on then
		S.Adapter.on("Hit", function(attacker, target, damage)
			if not channel or target ~= channel.Character then
				return
			end
			-- (Only a real hit breaks it: big enough, and, unless BreakByNPCs, from a player.)
			if (damage or 0) < (cfg.Stone.BreakDamage or 0) then
				return
			end
			local fromPlayer = typeof(attacker) == "Instance" and attacker:IsA("Player")
			if not fromPlayer and cfg.Stone.BreakByNPCs == false then
				return
			end
			breakChannel(S, "StoneBroken")
		end)
	end
end

return Kars
end

-- ======================================================================
-- MODULE: KarsOutfit
-- ======================================================================
__modules["KarsOutfit"] = function()
--[[
	KarsOutfit  (ServerScriptService.SpinServer.KarsOutfit)

	Gives a character the look of KARS (Part 2) while they play him and as
	the ULTIMATE LIFEFORM, built from blocky parts, matched to his art
	(2026-11-29):
	  * pale skin and a huge muscled torso (pecs, a line down the middle,
	    eight abs drawn on)
	  * very long, wild PURPLE-BLACK hair: a heavy mass down his back to his
	    waist, locks at the sides, spikes flung back
	  * a LEOPARD-PRINT headwrap (pink-violet, dark spots) trailing back,
	    a pointed ornament on his forehead, gold earrings
	  * a purple SCARF round his neck, an end over his shoulder
	  * big ribbed purple BRACERS on his forearms, purple armlets
	  * a purple LOINCLOTH with a drape; bare legs; ankle wraps and sandals
	  * as the ULTIMATE LIFEFORM: red glowing eyes, small white wings at his
	    temples, glowing streaks in his hair, and a soft light on him
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")
local OutfitVariants = __require("OutfitVariants")
local WHO = "Kars" -- (for its alternate looks)

local KarsOutfit = {}
KarsOutfit.Acts = { [41] = true, [42] = true }

local C = {
	Skin = Color3.fromRGB(238, 208, 182),
	SkinShade = Color3.fromRGB(196, 158, 134),
	Hair = Color3.fromRGB(46, 28, 60),
	HairSheen = Color3.fromRGB(120, 64, 150),
	HairDeep = Color3.fromRGB(28, 18, 38),
	Leopard = Color3.fromRGB(206, 118, 196),
	LeopardSpot = Color3.fromRGB(70, 24, 80),
	Ornament = Color3.fromRGB(222, 190, 236),
	Scarf = Color3.fromRGB(104, 44, 146),
	ScarfShade = Color3.fromRGB(74, 30, 110),
	Bracer = Color3.fromRGB(150, 60, 170),
	BracerRim = Color3.fromRGB(200, 120, 210),
	Loin = Color3.fromRGB(78, 28, 96),
	LoinShade = Color3.fromRGB(54, 18, 70),
	Sandal = Color3.fromRGB(90, 40, 100),
	Earring = Color3.fromRGB(226, 184, 70),
	Feather = Color3.fromRGB(250, 246, 240),
	Glow = Color3.fromRGB(255, 200, 240),
	Eye = Color3.fromRGB(70, 40, 90),
	EyeUltimate = Color3.fromRGB(255, 70, 60),
	Lips = Color3.fromRGB(150, 90, 100),
	Brow = Color3.fromRGB(46, 28, 60),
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

local function ring(parent, outfit, name, d, depth, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(depth, d, d), color, offset * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Leopard spots scattered over one face of a piece.
local function spots(base, outfit, size, face, count, seed)
	local rnd = Random.new(seed)
	for _ = 1, count do
		local u, v = rnd:NextNumber(-0.42, 0.42), rnd:NextNumber(-0.4, 0.4)
		local d = rnd:NextNumber(0.07, 0.13)
		local off
		if face == "Front" then
			off = CFrame.new(u * size.X, v * size.Y, -size.Z / 2 - 0.006)
		elseif face == "Back" then
			off = CFrame.new(u * size.X, v * size.Y, size.Z / 2 + 0.006)
		elseif face == "Top" then
			off = CFrame.new(u * size.X, size.Y / 2 + 0.006, v * size.Z)
		elseif face == "Left" then
			off = CFrame.new(-size.X / 2 - 0.006, v * size.Y, u * size.Z)
		else
			off = CFrame.new(size.X / 2 + 0.006, v * size.Y, u * size.Z)
		end
		local thin = (face == "Front" or face == "Back") and Vector3.new(d, d * 0.8, 0.02) or (face == "Top" and Vector3.new(d, 0.02, d * 0.8) or Vector3.new(0.02, d * 0.8, d))
		piece(base, outfit, "LeopardSpot", thin, C.LeopardSpot, off)
	end
end

local function headPieces(head, outfit, ultimate)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	local zf = -d - 0.012 * s
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Brow", Vector3.new(0.26 * s, 0.06 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.15 * s, zf) * CFrame.Angles(0, 0, side * -0.28))
		piece(head, outfit, "EyeWhite", Vector3.new(0.18 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(250, 246, 236), CFrame.new(side * 0.2 * s, 0.05 * s, zf + 0.004 * s))
		piece(head, outfit, "Eye", Vector3.new(0.07 * s, 0.065 * s, 0.03 * s), ultimate and C.EyeUltimate or C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, zf - 0.002 * s), ultimate and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		piece(head, outfit, "Cheekbone", Vector3.new(0.12 * s, 0.03 * s, 0.03 * s), C.SkinShade, CFrame.new(side * 0.26 * s, -0.12 * s, zf) * CFrame.Angles(0, 0, side * 0.5))
		ring(head, outfit, "Earring", 0.3 * s, 0.05 * s, C.Earring, CFrame.new(side * (w + 0.04 * s), -0.3 * s, 0) * CFrame.Angles(0, math.pi / 2, 0))
	end
	piece(head, outfit, "Nose", Vector3.new(0.06 * s, 0.18 * s, 0.05 * s), C.SkinShade, CFrame.new(0, -0.06 * s, zf - 0.01 * s))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.05 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, zf))
	-- The LEOPARD-PRINT headwrap: a band round his brow and a wrap over the crown that trails back.
	local band = piece(head, outfit, "Headwrap", Vector3.new(head.Size.X + 0.16 * s, 0.32 * s, head.Size.Z + 0.16 * s), C.Leopard, CFrame.new(0, h - 0.14 * s, 0), Enum.Material.Fabric)
	spots(band, outfit, band.Size, "Front", 6, 1)
	spots(band, outfit, band.Size, "Left", 4, 2)
	spots(band, outfit, band.Size, "Right", 4, 3)
	local crown = piece(head, outfit, "WrapCrown", Vector3.new(head.Size.X * 0.85, 0.3 * s, head.Size.Z * 1.05), C.Leopard, CFrame.new(0, h + 0.12 * s, 0.1 * s), Enum.Material.Fabric)
	spots(crown, outfit, crown.Size, "Top", 7, 4)
	local tail = piece(head, outfit, "WrapTail", Vector3.new(0.5 * s, 0.9 * s, 0.22 * s), C.Leopard, CFrame.new(0, h - 0.1 * s, d + 0.3 * s) * CFrame.Angles(math.rad(-35), 0, 0), Enum.Material.Fabric)
	spots(tail, outfit, tail.Size, "Back", 5, 5)
	-- The ornament on his forehead, rising to a point.
	piece(head, outfit, "Ornament", Vector3.new(0.2 * s, 0.34 * s, 0.06 * s), C.Ornament, CFrame.new(0, h + 0.02 * s, -d - 0.1 * s), Enum.Material.Metal)
	piece(head, outfit, "OrnamentTip", Vector3.new(0.14 * s, 0.14 * s, 0.06 * s), C.Ornament, CFrame.new(0, h + 0.2 * s, -d - 0.1 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Metal)
	if ultimate then
		-- Small white wings at his temples, and a glow.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 2 do
				piece(head, outfit, "HeadWing", Vector3.new(0.08 * s, (0.5 - k * 0.1) * s, 0.22 * s), C.Feather, CFrame.new(side * (w + 0.14 * s), h - 0.05 * s + k * 0.12 * s, 0.05 * s + k * 0.08 * s) * CFrame.Angles(math.rad(-20 - k * 15), 0, side * -0.6), Enum.Material.Fabric)
			end
		end
	end
	-- Long, wild hair: a heavy mass behind, locks at the sides, spikes flung back.
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.3 * s, 1.3 * s, 0.4 * s), C.Hair, CFrame.new(0, -0.05 * s, d + 0.18 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.22 * s, 1.15 * s, head.Size.Z * 0.9), C.Hair, CFrame.new(side * (w + 0.1 * s), -0.22 * s, 0.1 * s))
		piece(head, outfit, "HairSheen", Vector3.new(0.05 * s, 0.8 * s, 0.12 * s), C.HairSheen, CFrame.new(side * (w + 0.22 * s), -0.15 * s, 0.25 * s))
		for k = 0, 2 do
			local cf = CFrame.new(side * (0.2 + k * 0.15) * s, h + 0.05 * s, (0.3 + k * 0.1) * s) * CFrame.Angles(math.rad(-55 - k * 10), 0, side * math.rad(20 + k * 15))
			local tip = (ultimate and k == 1) and C.Glow or (k % 2 == 0 and C.Hair or C.HairSheen)
			piece(head, outfit, "HairSpike", Vector3.new(0.26 * s, (0.8 + k * 0.15) * s, 0.22 * s), tip, cf * CFrame.new(0, 0.4 * s, 0), (ultimate and k == 1) and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
	end
end

local function body(character, outfit, ultimate)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		local chest = piece(upper, outfit, "ChestSkin", s + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		-- Muscles drawn on: pecs, a deep line down the middle, eight abs.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "PecLine", Vector3.new(s.X * 0.32, 0.05, 0.03), C.SkinShade, CFrame.new(side * s.X * 0.2, 0.08, front - 0.03) * CFrame.Angles(0, 0, side * 0.18))
			for k = 0, 3 do
				piece(upper, outfit, "Ab", Vector3.new(0.26, 0.04, 0.03), C.SkinShade, CFrame.new(side * 0.16, -0.12 - k * 0.15, front - 0.03))
			end
		end
		piece(upper, outfit, "MidLine", Vector3.new(0.04, s.Y * 0.75, 0.03), C.SkinShade, CFrame.new(0, -0.12, front - 0.03))
		-- The purple SCARF wrapped round his neck, one end over his shoulder.
		piece(upper, outfit, "Scarf", Vector3.new(s.X * 0.62, 0.42, s.Z + 0.24), C.Scarf, CFrame.new(0, top + 0.08, 0), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfFold", Vector3.new(s.X * 0.66, 0.1, s.Z + 0.28), C.ScarfShade, CFrame.new(0, top - 0.08, 0), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfEnd", Vector3.new(0.4, 1.1, 0.08), C.Scarf, CFrame.new(-s.X * 0.28, top - 0.5, back + 0.08) * CFrame.Angles(0, 0, 0.15), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfEnd2", Vector3.new(0.34, 0.7, 0.08), C.ScarfShade, CFrame.new(s.X * 0.2, top - 0.3, front - 0.06) * CFrame.Angles(0, 0, -0.25), Enum.Material.Fabric)
		-- His long hair falling down his back, wild and wide.
		for k = -4, 4 do
			local len = 2.8 - math.abs(k) * 0.22
			local col = math.abs(k) % 2 == 1 and C.HairSheen or (k == 0 and C.HairDeep or C.Hair)
			if ultimate and math.abs(k) == 2 then
				col = C.Glow
			end
			piece(upper, outfit, "LongHair", Vector3.new(0.26, len, 0.16), col, CFrame.new(k * 0.2, top + 0.5, back + 0.26 + math.abs(k) * 0.03) * CFrame.Angles(math.rad(8), 0, math.rad(k * -6)) * CFrame.new(0, -len / 2, 0), (ultimate and math.abs(k) == 2) and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
		-- The MANE: big wild locks spilling out to both sides and back, past his shoulders.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 4 do
				local len = 2.3 - k * 0.12
				local cf = CFrame.new(side * (0.5 + k * 0.07), top + 1.05 - k * 0.08, 0.15 + k * 0.12) * CFrame.Angles(math.rad(-10 + k * 7), 0, side * math.rad(22 + k * 10)) * CFrame.new(0, -len / 2, 0)
				local col = k % 2 == 0 and C.Hair or C.HairSheen
				local glow = ultimate and k == 2
				piece(upper, outfit, "Mane", Vector3.new(0.32, len, 0.46 - k * 0.04), glow and C.Glow or col, cf, glow and Enum.Material.Neon or Enum.Material.SmoothPlastic)
				piece(upper, outfit, "ManeTip", Vector3.new(0.18, 0.4, 0.22), col, cf * CFrame.new(side * 0.05, -len / 2 - 0.14, 0) * CFrame.Angles(0, 0, side * 0.4))
			end
			-- and locks flung up and back over his head, as if in a wind
			for k = 0, 2 do
				local len = 1.4 + k * 0.2
				local cf = CFrame.new(side * (0.25 + k * 0.2), top + 1.4, back + 0.1) * CFrame.Angles(math.rad(-40 - k * 12), 0, side * math.rad(25 + k * 15)) * CFrame.new(0, len / 2, 0)
				piece(upper, outfit, "WindLock", Vector3.new(0.3, len, 0.3), k == 1 and C.HairSheen or C.Hair, cf)
			end
		end
		if ultimate then
			-- The Ultimate Lifeform glows.
			local light = Instance.new("PointLight")
			light.Color = C.Glow
			light.Range = 14
			light.Brightness = 1.6
			light.Parent = chest
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "HipSkin", ls + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		-- The purple loincloth, a drape hanging in front.
		piece(lower, outfit, "Loincloth", Vector3.new(ls.X + 0.1, ls.Y * 0.7, ls.Z + 0.1), C.Loin, CFrame.new(0, -ls.Y * 0.15, 0), Enum.Material.Fabric)
		piece(lower, outfit, "LoinBand", Vector3.new(ls.X + 0.12, 0.08, ls.Z + 0.12), C.LoinShade, CFrame.new(0, ls.Y * 0.18, 0), Enum.Material.Fabric)
		piece(lower, outfit, "Drape", Vector3.new(0.5, 0.9, 0.06), C.Loin, CFrame.new(-ls.X * 0.12, -0.5, -ls.Z / 2 - 0.1) * CFrame.Angles(0, 0, 0.08), Enum.Material.Fabric)
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "ArmSkin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") then
				piece(arm, outfit, "Armlet", Vector3.new(as.X + 0.14, 0.18, as.Z + 0.14), C.Bracer, CFrame.new(0, as.Y * 0.25, 0), Enum.Material.Fabric)
			end
			-- Big ribbed purple bracers on his forearms.
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				local y0 = name:find("Lower") and -as.Y * 0.05 or -as.Y * 0.25
				for k = 0, 4 do
					piece(arm, outfit, "Bracer", Vector3.new(as.X + (k % 2 == 0 and 0.2 or 0.14), 0.12, as.Z + (k % 2 == 0 and 0.2 or 0.14)), k % 2 == 0 and C.BracerRim or C.Bracer, CFrame.new(0, y0 - 0.25 + k * 0.13, 0), Enum.Material.Fabric)
				end
			end
		end
	end
	-- Bare legs; purple ankle wraps and sandals.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "LegSkin", ls + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") then
				piece(leg, outfit, "LoinLeg", Vector3.new(ls.X + 0.08, ls.Y * 0.22, ls.Z + 0.08), C.Loin, CFrame.new(0, ls.Y * 0.38, 0), Enum.Material.Fabric)
			end
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				for k = 0, 1 do
					piece(leg, outfit, "AnkleWrap", Vector3.new(ls.X + 0.08, 0.1, ls.Z + 0.08), C.Sandal, CFrame.new(0, -ls.Y / 2 + 0.12 + k * 0.14, 0), Enum.Material.Fabric)
				end
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Foot", fs + Vector3.new(0.02, 0, 0.02), C.Skin, CFrame.new())
			piece(foot, outfit, "Sandal", Vector3.new(fs.X + 0.08, 0.1, fs.Z + 0.14), C.Sandal, CFrame.new(0, -fs.Y / 2 + 0.03, -0.04))
		end
	end
end

function KarsOutfit.applyLook(character)
	if character:FindFirstChild("KarsOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local ultimate = character:GetAttribute("TuskAct") == 42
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
	local face = head:FindFirstChildOfClass("Decal")
	if face then
		store.Hidden[face] = face.Transparency
		face.Transparency = 1
	end
	local outfit = Instance.new("Model")
	outfit.Name = "KarsOutfit"
	outfit:SetAttribute("Ultimate", ultimate)
	outfit.Parent = character
	headPieces(head, outfit, ultimate)
	body(character, outfit, ultimate)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function KarsOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(KarsOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[KarsOutfit] " .. tostring(err))
	end
end

function KarsOutfit.remove(character)
	local outfit = character:FindFirstChild("KarsOutfit")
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
		local act = character:GetAttribute("TuskAct") or 0
		local current = character:FindFirstChild("KarsOutfit")
		-- (Kars <-> Ultimate Lifeform: rebuild, wings and all)
		if current and current:GetAttribute("Ultimate") ~= (act == 42) then
			KarsOutfit.remove(character)
		end
		if KarsOutfit.Acts[act] then
			task.delay(0.3, function()
				if character.Parent and KarsOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
					KarsOutfit.apply(character)
				end
			end)
		else
			KarsOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		KarsOutfit.remove(character)
		update()
	end)
	update()
end

function KarsOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return KarsOutfit
end

-- ======================================================================
-- MODULE: UltimateKars
-- ======================================================================
__modules["UltimateKars"] = function()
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

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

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
end
end
