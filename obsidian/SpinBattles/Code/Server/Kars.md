---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer › TuskActs"
updated: 2026-11-22
---
# Kars

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer › TuskActs` |
| **Exact name** | `Kars` (capitals matter) |

**What it does:** KARS (Part 2): a Pillar Man. No Stand: blades of light grow from his forearms. Registered as "Act" 41. M1        LIGHT MODE COMBO: blade slashes; the 4th is a rising slash Ability 1 BRILLIANT BLADE: he's through them in a flash of light: everyone on the line is cut Ability 2 FLESH ABSORPTION: he grabs the nearest enemy and his flesh absorbs theirs: held and hurt, and he heals; then thrown off Ability 3 PILLAR MAN'S AMBUSH: he melts into the ground and bursts up behind the nearest enemy with an uppercut Ultimate  SHINING BLADE STORM: a whirlwind of light blades round him, pulling people in, then a burst THE RED STONE OF AJA: one is hidden somewhere in Fort Dust, guarded by a HAMON GUARDIAN (an NPC that goes after Kars players). Only Kars sees it glow red (through walls) and can take it: hold E, then hold on to it for 3 s (CHANNEL) while staying close; a real hit from a PLAYER breaks it (8+ damage; guardians and NPCs can't), with a short wait before trying again, and everyone is told where he is. With it he becomes the ULTIMATE LIFEFORM (TuskActs/UltimateKars) after a cutscene. It's on the bounty board (Kars.OnTaken / OnSpawned) and turns up again elsewhere a while later. Numbers: TuskConfig.Kars. All damage goes through S.hit.

## How to add it
1. In Studio's Explorer, find **TuskActs** (ServerScriptService › SpinServer › TuskActs).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **Kars**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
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

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local Moves = require(script.Parent.Parent.TuskMoves)
local Registry = require(Shared.TuskActRegistry)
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
			require(script.Parent.Parent.StandBots).removeCustom(g)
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
		return require(script.Parent.Parent.StandBots)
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
			require(script.Parent.Parent.StandBots).removeCustom(g)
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
```
