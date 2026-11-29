---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# RaidService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `RaidService` (capitals matter) |

**What it does:** BOSS RAID: DIO'S MANSION. (The client side, the RAID button and its board, is UI/RaidUI; remote "Raid".) 1. THE PARTY: anyone opens the RAID board and makes a party. The leader invites anyone in the server (they get an ACCEPT / DECLINE card) or goes alone; there's no fixed size (up to TuskConfig.Raid.MaxParty). Everyone in the party is shown on the board. 2. PICK YOUR FIGHTER: the leader starts it; everyone has 10 s to pick a character. Then characters are LOCKED for the whole raid (TuskService refuses "Select"/"Character" while the player has RaidLocked). 3. THE LINEUP: the party is brought into the Mansion's court and stood in two rows (the front row kneeling) for a lineup shot. 0. WHICH RAID: the leader picks on the board (TuskConfig.Raid.List): DIO'S MANSION (Vampire DIO; solo ally Jonathan) or THE PRESIDENT'S TRAIN (Funny Valentine and D4C on a sunset railroad; solo ally Gyro). Everything below is the same for both, with each raid's own boss, place, minions, ally, cutscene and reward. 4. THE FIGHT: VAMPIRE DIO, a big DIO NPC (StandBots.spawnCustom, using DIO's real moves plus his vampire moves and look from RaidBoss), fights only the party. Nobody in the party can hurt a teammate or Jonathan (RaidTeam). At 66% and 33% health his ultimate is charged at once (ZA WARUDO / ROAD ROLLER) and zombies climb out of the graveyard. 5. THE END: DIO falls -> everyone in the party gets Cash, the "THE END?" lineup and achievement, then they're sent back to where they were on the map. Everyone in it goes down (or time runs out) -> the raid fails. Someone who goes down is out of the raid (and free to switch characters again). Only one raid at a time (there's one raid mansion). Numbers: TuskConfig.Raid.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **RaidService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	RaidService  (ServerScriptService.SpinServer.RaidService)

	BOSS RAID: DIO'S MANSION. (The client side, the RAID button and its
	board, is UI/RaidUI; remote "Raid".)
	  1. THE PARTY: anyone opens the RAID board and makes a party. The leader
	     invites anyone in the server (they get an ACCEPT / DECLINE card) or
	     goes alone; there's no fixed size (up to TuskConfig.Raid.MaxParty).
	     Everyone in the party is shown on the board.
	  2. PICK YOUR FIGHTER: the leader starts it; everyone has 10 s to pick a
	     character. Then characters are LOCKED for the whole raid (TuskService
	     refuses "Select"/"Character" while the player has RaidLocked).
	  3. THE LINEUP: the party is brought into the Mansion's court and stood
	     in two rows (the front row kneeling) for a lineup shot.
	  0. WHICH RAID: the leader picks on the board (TuskConfig.Raid.List):
	     DIO'S MANSION (Vampire DIO; solo ally Jonathan) or THE PRESIDENT'S
	     TRAIN (Funny Valentine and D4C on a sunset railroad; solo ally
	     Gyro). Everything below is the same for both, with each raid's
	     own boss, place, minions, ally, cutscene and reward.
	  4. THE FIGHT: VAMPIRE DIO, a big DIO NPC (StandBots.spawnCustom, using
	     DIO's real moves plus his vampire moves and look from RaidBoss),
	     fights only the party. Nobody in the party can hurt a teammate or
	     Jonathan (RaidTeam). At 66% and 33% health his
	     ultimate is charged at once (ZA WARUDO / ROAD ROLLER) and zombies
	     climb out of the graveyard.
	  5. THE END: DIO falls -> everyone in the party gets Cash, the "THE END?"
	     lineup and achievement, then they're sent back to where they
	     were on the map. Everyone in it goes down (or time runs out) ->
	     the raid fails. Someone who goes down is out of the raid
	     (and free to switch characters again).
	Only one raid at a time (there's one raid mansion). Numbers: TuskConfig.Raid.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local Net = require(Shared.Net)

local RaidService = {}
local GYRO_LOOK, dressGyro, gyroAttack -- (the raid's Gyro without his pack; below)
local cfg = TuskConfig.Raid or {}
local S
local Remote
local parties = {} -- [leader] = party { Leader, Members = { player... }, Invited = {[player] = expires} }
local partyOf = {} -- [player] = party
local raid -- the raid under way: { Party, Alive = {[player] = true}, Boss, Minions = {}, Phase, Token, Center }
local StandBots

-- Which raids there are (TuskConfig.Raid.List), and the one a party picked.
local DEFAULT_LIST = {
	{ Id = "Dio", Name = "DIO'S MANSION", Boss = "VAMPIRE DIO", Who = "Dio", Arena = "Mansion", Ally = "Jonathan", AllyName = "JONATHAN JOESTAR", Minion = "Zombie", Tagline = "VAMPIRE DIO AWAITS", Reward = 400, Achievement = "The End?" },
}
local function raidList()
	return cfg.List or DEFAULT_LIST
end
local function raidDef(id)
	for _, d in ipairs(raidList()) do
		if d.Id == id then
			return d
		end
	end
	return raidList()[1]
end
RaidService.raidDef = raidDef

local function now()
	return workspace:GetServerTimeNow()
end

local function standBots()
	if StandBots == nil then
		local ok, mod = pcall(function()
			return require(script.Parent.StandBots)
		end)
		StandBots = ok and mod or false
	end
	return StandBots or nil
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

local function tell(player, reason)
	if S and S.tell then
		S.tell(player, "Denied", { Reason = reason })
	end
end

local function listOf(party)
	local out = {}
	local n = #party.Members
	local back = math.ceil(n / 2)
	for i, p in ipairs(party.Members) do
		table.insert(out, { UserId = p.UserId, Name = p.DisplayName, Leader = p == party.Leader, Row = i <= back and "Back" or "Front" })
	end
	return out
end

local function sendLobby(party)
	local invited = {}
	for p, expires in pairs(party.Invited) do
		if expires > now() and p.Parent then
			table.insert(invited, p.UserId)
		end
	end
	for _, p in ipairs(party.Members) do
		send(p, "Lobby", { Leader = party.Leader.UserId, Members = listOf(party), Invited = invited, Busy = raid ~= nil and raid.Party ~= party, InRaid = raid ~= nil and raid.Party == party, Phase = party.Phase or "Lobby", Raid = raidDef(party.Raid).Id })
	end
end

local RaidBossMod
local function raidBoss()
	if RaidBossMod == nil then
		local ok, mod = pcall(function()
			return require(script.Parent.RaidBoss)
		end)
		RaidBossMod = ok and mod or false
		if not ok then
			warn("[RaidService] RaidBoss: " .. tostring(mod))
		end
	end
	return RaidBossMod or nil
end

local RaidArena
local function arena(kind)
	if RaidArena == nil then
		local ok, mod = pcall(function()
			return require(script.Parent.RaidArena)
		end)
		RaidArena = ok and mod or false
		if not ok then
			warn("[RaidService] RaidArena: " .. tostring(mod))
		end
	end
	return RaidArena and RaidArena.ensure(kind) or nil
end

---------------------------------------------------------------------------
-- Parties
---------------------------------------------------------------------------
local function leave(player)
	local party = partyOf[player]
	if not party then
		return
	end
	partyOf[player] = nil
	for i, p in ipairs(party.Members) do
		if p == player then
			table.remove(party.Members, i)
			break
		end
	end
	send(player, "Closed", {})
	if raid and raid.Party == party then
		raid.Alive[player] = nil
		player:SetAttribute("RaidLocked", nil)
	end
	if #party.Members == 0 then
		parties[party.Leader] = nil
		return
	end
	if party.Leader == player then
		parties[player] = nil
		party.Leader = party.Members[1]
		parties[party.Leader] = party
	end
	sendLobby(party)
end
RaidService.leave = leave

local function create(player)
	if partyOf[player] then
		sendLobby(partyOf[player])
		return partyOf[player]
	end
	local party = { Leader = player, Members = { player }, Invited = {}, Phase = "Lobby", Raid = raidList()[1].Id }
	parties[player] = party
	partyOf[player] = party
	sendLobby(party)
	return party
end
RaidService.create = create

local function invite(leader, target)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Lobby" then
		return
	end
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == leader or partyOf[target] == party then
		return
	end
	if #party.Members >= (cfg.MaxParty or 12) then
		return
	end
	party.Invited[target] = now() + (cfg.InviteTimeout or 30)
	send(target, "Invite", { From = leader.UserId, FromName = leader.DisplayName, Count = #party.Members, Timeout = cfg.InviteTimeout or 30, Raid = raidDef(party.Raid).Id })
	sendLobby(party)
end
RaidService.invite = invite

local function accept(player, leader)
	local party = leader and parties[leader]
	if not party or party.Phase ~= "Lobby" or not party.Invited[player] or party.Invited[player] < now() then
		return
	end
	party.Invited[player] = nil
	if partyOf[player] then
		leave(player)
	end
	table.insert(party.Members, player)
	partyOf[player] = party
	sendLobby(party)
end
RaidService.accept = accept

---------------------------------------------------------------------------
-- The raid
---------------------------------------------------------------------------

local function bossAct(def)
	local order = { "Dio", "Diavolo", "Pucci", "Jotaro", "Kira", "Johnny" }
	if def and def.Who then
		table.insert(order, 1, def.Who)
	end
	for _, who in ipairs(order) do
		local act = Registry.StartAct[who]
		if act and S.hasAct and S.hasAct(act) then
			return act, who
		end
	end
	return 1, "Johnny"
end

-- Jonathan fights with Hamon (Joseph's moves); Gyro with his own steel
-- balls; or whoever else is installed.
local function allyAct(def)
	local order = { "Joseph", "Jotaro", "Johnny" }
	if def and def.Ally == "Gyro" then
		order = { "Gyro", "Johnny", "Jotaro" }
	end
	for _, who in ipairs(order) do
		local act = Registry.StartAct[who]
		if act and S.hasAct and S.hasAct(act) then
			return act, who
		end
	end
	return nil
end

-- JONATHAN JOESTAR's own look (the raid's NPC skips character outfits):
-- blue-black hair, a dark navy sleeveless top, bracers, a belt, dark
-- trousers, and Hamon crackling on his hands.
local JONATHAN = {
	Skin = Color3.fromRGB(234, 196, 160),
	Torso = Color3.fromRGB(30, 38, 70),
	Legs = Color3.fromRGB(34, 32, 44),
	Hair = Color3.fromRGB(26, 30, 56),
	Bracer = Color3.fromRGB(90, 70, 50),
	Belt = Color3.fromRGB(60, 44, 32),
	Hamon = Color3.fromRGB(255, 214, 90),
}
local function dressJonathan(model)
	local function add(name, size, partName, offset, color, material)
		local base = model:FindFirstChild(partName)
		if not base then
			return nil
		end
		local ok, k = pcall(function()
			return model:GetScale()
		end)
		k = (ok and type(k) == "number" and k > 0) and k or 1
		size = size * k
		offset = CFrame.new(offset.Position * k) * (offset - offset.Position)
		local p = Instance.new("Part")
		p.Name = "Jonathan" .. name
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = base.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = base
		w.Part1 = p
		w.Parent = p
		p.Parent = model
		return p
	end
	for _, acc in ipairs(model:GetChildren()) do
		if acc:IsA("Accessory") then
			acc:Destroy()
		end
	end
	add("Hair", Vector3.new(1.35, 0.55, 1.3), "Head", CFrame.new(0, 0.5, 0.05), JONATHAN.Hair, Enum.Material.Fabric)
	add("HairBack", Vector3.new(1.3, 1.0, 0.4), "Head", CFrame.new(0, 0.05, 0.55), JONATHAN.Hair, Enum.Material.Fabric)
	add("HairTuft", Vector3.new(0.5, 0.35, 0.5), "Head", CFrame.new(0.3, 0.75, -0.3) * CFrame.Angles(0.4, 0, 0.3), JONATHAN.Hair, Enum.Material.Fabric)
	add("Belt", Vector3.new(2.05, 0.3, 1.1), "LowerTorso", CFrame.new(0, 0.1, 0), JONATHAN.Belt, Enum.Material.Leather)
	add("Buckle", Vector3.new(0.4, 0.3, 0.1), "LowerTorso", CFrame.new(0, 0.1, -0.56), Color3.fromRGB(200, 170, 80), Enum.Material.Metal)
	for _, side in ipairs({ "Left", "Right" }) do
		add(side .. "Bracer", Vector3.new(1.08, 0.6, 1.08), side .. "LowerArm", CFrame.new(0, -0.1, 0), JONATHAN.Bracer, Enum.Material.Leather)
		local hand = add(side .. "Hamon", Vector3.new(0.9, 0.9, 0.9), side .. "Hand", CFrame.new(), JONATHAN.Hamon, Enum.Material.ForceField)
		if hand then
			hand.Transparency = 0.35
			local l = Instance.new("PointLight")
			l.Color = JONATHAN.Hamon
			l.Range = 8
			l.Brightness = 2
			l.Parent = hand
			local sparks = Instance.new("ParticleEmitter")
			sparks.Color = ColorSequence.new(JONATHAN.Hamon)
			sparks.LightEmission = 1
			sparks.Size = NumberSequence.new(0.25, 0)
			sparks.Lifetime = NumberRange.new(0.2, 0.4)
			sparks.Rate = 18
			sparks.Speed = NumberRange.new(2, 4)
			sparks.SpreadAngle = Vector2.new(180, 180)
			sparks.Parent = hand
		end
	end
	model:SetAttribute("RaidAlly", "Jonathan")
end
RaidService.dressJonathan = dressJonathan

-- Jonathan's own move: SUNLIGHT YELLOW OVERDRIVE. A Hamon punch that sends
-- golden ripples through whoever it hits (double damage on DIO's vampires
-- and zombies). He does it every few seconds when he's close; the rest of
-- the time he throws Hamon punches (Joseph's M1 combo, with no Stand).
local function ripple(at, size)
	local ring = Instance.new("Part")
	ring.Name = "HamonRipple"
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = JONATHAN.Hamon
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.3, 2, 2)
	ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Parent = workspace
	local ok, TweenService = pcall(function()
		return game:GetService("TweenService")
	end)
	if ok and TweenService and TweenService.Create then
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.3, size, size), Transparency = 1 }):Play()
	end
	task.delay(0.5, function()
		ring:Destroy()
	end)
end

local function overdriveText(model, text, color)
	local head = model and model:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "OverdriveLine"
	bb.Size = UDim2.fromOffset(320, 44)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 120
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text or "SUNLIGHT YELLOW OVERDRIVE!"
	t.TextColor3 = color or JONATHAN.Hamon
	t.TextStrokeTransparency = 0
	t.Parent = bb
	bb.Parent = head
	task.delay(1.4, function()
		bb:Destroy()
	end)
end

local function jonathanAttack(r)
	local c = cfg.Ally or {}
	return function(bot, target, dist, aim)
		local now = os.clock()
		if dist > (c.OverdriveRange or 9) or now < (bot.NextOverdrive or 0) then
			return false
		end
		bot.NextOverdrive = now + (c.OverdriveEvery or 4.5)
		local root = bot.Model and bot.Model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		if S.States and bot.State and S.lock then
			S.lock(bot.State, 0.7)
		end
		overdriveText(bot.Model)
		ripple(root.Position + aim * 2, 10)
		task.delay(0.3, function()
			if raid ~= r or not target.Parent then
				return
			end
			local undead = (r.Boss and target == r.Boss.Model and r.Def.Id == "Dio") or target.Name == "Zombie"
			local damage = (c.OverdriveDamage or 30) * (undead and 2 or 1)
			S.hit(bot.Player, target, { Damage = damage, Stun = 0.8, Knockback = 40, Launch = 8, Direction = aim, Position = tr.Position, Unblockable = true, Source = "JonathanOverdrive" })
			ripple(tr.Position, 16)
			task.delay(0.12, function()
				if tr.Parent then
					ripple(tr.Position, 22)
				end
			end)
		end)
		return true
	end
end

-- GYRO without his pack: his look, and steel balls (a built-in kit).
GYRO_LOOK = { Skin = Color3.fromRGB(226, 186, 146), Torso = Color3.fromRGB(110, 70, 150), Legs = Color3.fromRGB(80, 60, 110) }
dressGyro = function(model)
	local head = model:FindFirstChild("Head")
	if not head then
		return
	end
	local function add(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name = "Gyro" .. name
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Fabric
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = head.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = p
		w.Parent = p
		p.Parent = model
	end
	add("HatBrim", Vector3.new(3, 0.18, 3), CFrame.new(0, 0.55, 0), Color3.fromRGB(214, 196, 150))
	add("HatCrown", Vector3.new(1.3, 0.8, 1.3), CFrame.new(0, 0.95, 0), Color3.fromRGB(214, 196, 150))
	add("HatBand", Vector3.new(1.34, 0.18, 1.34), CFrame.new(0, 0.66, 0), Color3.fromRGB(110, 70, 150))
	add("Hair", Vector3.new(1.3, 1, 0.4), CFrame.new(0, -0.1, 0.55), Color3.fromRGB(240, 210, 120))
end

local function steelBall(from, to, time)
	local ball = Instance.new("Part")
	ball.Name = "RaidSteelBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(1.2, 1.2, 1.2)
	ball.Material = Enum.Material.Metal
	ball.Color = Color3.fromRGB(190, 196, 206)
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CFrame = CFrame.new(from)
	ball.Parent = workspace
	local trail = Instance.new("PointLight")
	trail.Color = Color3.fromRGB(120, 230, 110)
	trail.Range = 8
	trail.Parent = ball
	pcall(function()
		game:GetService("TweenService"):Create(ball, TweenInfo.new(time, Enum.EasingStyle.Linear), { CFrame = CFrame.new(to) * CFrame.Angles(0, math.pi * 6, 0) }):Play()
	end)
	task.delay(time + 0.05, function()
		ball:Destroy()
	end)
end

gyroAttack = function(r)
	return function(bot, target, dist, aim)
		local now = os.clock()
		local root = bot.Model and bot.Model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		-- BALL BREAKER up close every so often; otherwise a steel ball.
		if dist <= 14 and now >= (bot.NextBreaker or 0) then
			bot.NextBreaker = now + 12
			if S.lock and bot.State then
				S.lock(bot.State, 0.8)
			end
			overdriveText(bot.Model, "BALL BREAKER!", Color3.fromRGB(120, 230, 110))
			task.delay(0.5, function()
				if raid == r and target.Parent then
					S.hit(bot.Player, target, { Damage = 28, Stun = 1.2, Knockback = 45, Launch = 12, Direction = aim, Position = tr.Position, Unblockable = true, Source = "RaidGyroBreaker" })
				end
			end)
			return true
		end
		if dist <= 40 and now >= (bot.NextBall or 0) then
			bot.NextBall = now + 2.2
			if S.lock and bot.State then
				S.lock(bot.State, 0.4)
			end
			local from = root.Position + Vector3.new(0, 1, 0)
			local time = math.clamp(dist / 80, 0.1, 0.6)
			steelBall(from, tr.Position, time)
			task.delay(time, function()
				if raid == r and target.Parent then
					S.hit(bot.Player, target, { Damage = 12, Stun = 0.8, Knockback = 18, Direction = aim, Position = tr.Position, Source = "RaidGyroBall" })
				end
			end)
			return true
		end
		return false
	end
end

local function aliveCount(r)
	local n = 0
	for _ in pairs(r.Alive) do
		n = n + 1
	end
	return n
end

-- TEAMS: everyone in the raid (and Jonathan) share one RaidTeam tag, and
-- DIO and his zombies share another. CombatAdapter refuses any hit between
-- two characters with the same tag: no hurting your teammates or Jonathan
-- (and DIO's freeze can't hurt his own zombies).
local function tagTeam(model, team)
	if model then
		model:SetAttribute("RaidTeam", team)
	end
end
RaidService.tagTeam = tagTeam

local function raidTargets(r)
	return function()
		local out = {}
		for p in pairs(r.Alive) do
			local c = r.Characters[p]
			if c and c.Parent then
				table.insert(out, c)
			end
		end
		if r.Ally and r.Ally.Model and r.Ally.Model.Parent then
			table.insert(out, r.Ally.Model)
		end
		return out
	end
end

-- Teleport someone far away safely: ask Roblox to load the area round the
-- spot first (with Workspace.StreamingEnabled the player would otherwise land
-- in nothing and get "Gameplay Paused" while it loads).
local function streamTo(player, position)
	if typeof(player) == "Instance" and player.RequestStreamAroundAsync then
		pcall(function()
			player:RequestStreamAroundAsync(position, 5)
		end)
	end
end
RaidService.streamTo = streamTo

-- Everyone in the raid goes back to where they were on the map.
local function sendHome(r, player)
	local back = r.Return[player]
	r.Return[player] = nil
	local c = player.Parent and player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if back and c and hum and hum.Health > 0 and c == r.Characters[player] then
		streamTo(player, back.Position)
		c:PivotTo(back)
	end
end

local function endRaid(won)
	local r = raid
	if not r then
		return
	end
	raid = nil
	local party = r.Party
	party.Phase = "Lobby"
	local B = standBots()
	if B then
		for _, bot in ipairs({ r.Boss, r.Ally }) do
			if bot then
				B.removeCustom(bot)
			end
		end
		for _, m in ipairs(r.Minions) do
			B.removeCustom(m)
		end
	end
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
	end
	for _, c in pairs(r.Characters) do
		if c.Parent then
			c:SetAttribute("RaidTeam", nil)
		end
	end
	local homeIn = 0
	if won then
		-- The lineup in the hall where DIO fell, and the reward.
		local spot = r.Arena.Victory
		local reward = r.Def.Reward or cfg.Reward or 400
		local order = {}
		for i, p in ipairs(party.Members) do
			local c = p.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local pos, row = spot(i, #party.Members)
			if c and hum and hum.Health > 0 and r.Return[p] then
				c:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(0, 0, 10)))
			end
			table.insert(order, { UserId = p.UserId, Row = row })
			local ls = p:FindFirstChild("leaderstats")
			local cash = ls and ls:FindFirstChild("Cash")
			if cash then
				cash.Value = cash.Value + reward
			end
			-- (A raid cleared counts for Speedwagon's quests.)
			pcall(function()
				require(script.Parent.QuestService).progress(p, "Raids", 1)
			end)
		end
		for _, p in ipairs(party.Members) do
			send(p, "Victory", { Members = order, Center = r.Arena.VictoryCenter or (r.Arena.Center + Vector3.new(0, 0, -30)), Facing = Vector3.new(0, 0, 1), Reward = reward, Names = listOf(party), Raid = r.Def.Id, RaidName = r.Def.Name, Boss = r.Def.Boss, Achievement = r.Def.Achievement })
		end
		homeIn = cfg.VictoryStay or 8
	else
		for _, p in ipairs(party.Members) do
			send(p, "Failed", { Reason = r.FailReason or "THE PARTY FELL" })
		end
		homeIn = 3
	end
	task.delay(homeIn, function()
		for p in pairs(r.Return) do
			task.spawn(function()
				sendHome(r, p)
			end)
		end
	end)
	sendLobby(party)
end
RaidService.endRaid = endRaid

local function npcTargets(r, forAlly)
	return function()
		local out = {}
		if forAlly then
			if r.Boss and r.Boss.Model then
				table.insert(out, r.Boss.Model)
			end
			for _, m in ipairs(r.Minions) do
				if m.Model then
					table.insert(out, m.Model)
				end
			end
		elseif r.Ally and r.Ally.Model then
			table.insert(out, r.Ally.Model)
		end
		return out
	end
end

local function spawnMinions(r, count)
	local B = standBots()
	if not B then
		return
	end
	local act = bossAct(r.Def)
	local valentine = r.Def.Id == "Valentine"
	for k = 1, count do
		local a = k / count * math.pi * 2
		local bot = B.spawnCustom({
			Act = act, Name = r.Def.Minion or "Zombie", Position = r.Arena.Graveyard + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8),
			Health = cfg.MinionHealth or 90, WalkSpeed = valentine and 15 or 13, NoAbilities = true, NoUlt = true,
			-- (Zombies; or, for Valentine, the pale white figures from the parallel world.)
			Look = valentine and { Skin = Color3.fromRGB(246, 246, 250), Torso = Color3.fromRGB(236, 238, 244), Legs = Color3.fromRGB(226, 228, 236) }
				or { Skin = Color3.fromRGB(120, 150, 110), Torso = Color3.fromRGB(70, 60, 60), Legs = Color3.fromRGB(50, 46, 44) },
			SkipOutfits = true, NoStand = valentine or nil,
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			TargetModels = npcTargets(r, false),
			Aggro = 400, Leash = 600,
		})
		if bot then
			tagTeam(bot.Model, "Boss" .. r.Token)
			table.insert(r.Minions, bot)
		end
	end
	for p in pairs(r.Alive) do
		send(p, "Minions", { Count = count, Raid = r.Def.Id })
	end
end

local function watch(r)
	task.spawn(function()
		while raid == r do
			task.wait(0.5)
			if raid ~= r then
				return
			end
			-- The boss: phases.
			local boss = r.Boss
			local hum = boss and boss.Humanoid
			if hum and not r.Ending then -- (DIO down: the cutscene, then victory)
				local frac = hum.Health / math.max(1, hum.MaxHealth)
				local extra = math.max(0, #r.Party.Members - 1)
				-- (Each raid can set its own minion counts, speed, and whether a
				-- phase change fills the boss's ultimate.)
				local minions = r.Def.Minions or cfg.Minions or { 2, 4 }
				if r.Phase == 1 and frac <= 0.66 then
					r.Phase = 2
					if r.Def.ChargeUlt ~= false then
						standBots().chargeUlt(boss)
					end
					spawnMinions(r, minions[1] + extra)
				elseif r.Phase == 2 and frac <= 0.33 then
					r.Phase = 3
					if r.Def.ChargeUlt ~= false then
						standBots().chargeUlt(boss)
					end
					hum.WalkSpeed = (r.Def.WalkSpeed or cfg.BossWalkSpeed or 17) * 1.2
					local RB = raidBoss()
					local BS = RB and RB.forRaid(r.Def.Id)
					if BS then
						BS.enrage(boss.Model)
					end
					spawnMinions(r, minions[2] + extra)
				end
				local ally = r.Ally and r.Ally.Humanoid
				for p in pairs(r.Alive) do
					send(p, "Boss", {
						Health = hum.Health, MaxHealth = hum.MaxHealth, Phase = r.Phase, Name = r.Def.Boss,
						Ally = ally and { Name = r.Def.AllyName or "JONATHAN", Health = math.max(0, ally.Health), MaxHealth = ally.MaxHealth } or nil,
					})
				end
			end
			-- Party members: who's still in. (Someone who goes down respawns
			-- back on the map, out of the raid.)
			for p in pairs(r.Alive) do
				local c = p.Parent and p.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if not h or h.Health <= 0 or c ~= r.Characters[p] then
					r.Alive[p] = nil
					r.Return[p] = nil
					p:SetAttribute("RaidLocked", nil)
					if c then
						c:SetAttribute("RaidTeam", nil)
					end
					send(p, "Out", {})
				end
			end
			if aliveCount(r) == 0 and not r.Ending then
				r.FailReason = "THE PARTY FELL"
				endRaid(false)
				return
			end
			if now() > r.Deadline and not r.Ending then
				r.FailReason = "OUT OF TIME"
				endRaid(false)
				return
			end
		end
	end)
end

-- One of Funny Valentine's parallel-world selves (his DOJYAAAN~ move): a
-- weaker Valentine that fights for him until it's beaten or he falls.
function RaidService.spawnClone(r, position)
	local B = standBots()
	if not B or raid ~= r or r.Ending then
		return nil
	end
	local vc = cfg.Valentine or {}
	local act = bossAct(r.Def)
	local bot = B.spawnCustom({
		Act = act, Who = r.Def.Who, Name = "Parallel Valentine", Position = position,
		Health = vc.CloneHealth or 160, WalkSpeed = 16, NoUlt = true, NoStand = true,
		Filter = function(player)
			return raid == r and r.Alive[player] == true
		end,
		TargetModels = npcTargets(r, false),
		Aggro = 400, Leash = 600,
	})
	if bot then
		tagTeam(bot.Model, "Boss" .. r.Token)
		bot.Model:SetAttribute("ParallelClone", true)
		table.insert(r.Minions, bot)
	end
	return bot
end

-- DIO falls: the zombies crumble, the party can't be hurt, and everyone in
-- it sees the death cutscene (the sun rises; he turns to dust). Then the
-- victory lineup.
function RaidService.bossDown(r)
	r.Ending = true
	local B = standBots()
	for _, m in ipairs(r.Minions) do
		if B then
			B.removeCustom(m)
		end
	end
	r.Minions = {}
	local model = r.Boss and r.Boss.Model
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local pos = root and root.Position or r.Arena.Boss
	local time = cfg.DeathCutscene or 5
	for p in pairs(r.Alive) do
		local c = r.Characters[p]
		if c then
			c:SetAttribute(S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames", true)
		end
		local state = S.States and S.States[p]
		if state and S.lock then
			S.lock(state, time)
		end
		send(p, "BossDown", { Boss = model, Position = pos, Time = time, Name = r.Def.Boss, Raid = r.Def.Id })
	end
	task.delay(time, function()
		for p in pairs(r.Alive) do
			local c = r.Characters[p]
			if c then
				c:SetAttribute(S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames", nil)
			end
		end
		if raid == r then
			endRaid(true)
		end
	end)
end

local function begin(party)
	local def = raidDef(party.Raid)
	local spots = arena(def.Arena)
	if not spots then
		party.Phase = "Lobby"
		tell(party.Leader, "RaidBusy")
		sendLobby(party)
		return
	end
	local act, who = bossAct(def)
	local token = tostring({})
	local r = { Def = def, Party = party, Alive = {}, Characters = {}, Return = {}, Minions = {}, Phase = 1, Token = token, Arena = spots, Center = spots.Center, Deadline = now() + (cfg.TimeLimit or 600) }
	raid = r
	party.Phase = "Fight"
	-- Lock characters; take everyone to the raid's own mansion, in two rows
	-- in its court, facing the doors.
	local order = {}
	local n = #party.Members
	for i, p in ipairs(party.Members) do
		local c = p.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if c and hum and root and hum.Health > 0 then
			p:SetAttribute("RaidLocked", true)
			r.Alive[p] = true
			r.Characters[p] = c
			tagTeam(c, "Party" .. token)
			r.Return[p] = root.CFrame + Vector3.new(0, 2, 0)
			hum.Health = hum.MaxHealth
			local pos, row = spots.Entrance(i, n)
			streamTo(p, pos)
			c:PivotTo(CFrame.lookAt(pos, pos + spots.Facing))
			local state = S.States and S.States[p]
			if state and S.lock then
				S.lock(state, cfg.LineupTime or 4)
			end
			table.insert(order, { UserId = p.UserId, Row = row })
		end
	end
	if aliveCount(r) == 0 then
		raid = nil
		party.Phase = "Lobby"
		sendLobby(party)
		return
	end
	-- Going alone: Jonathan Joestar comes to help.
	local solo = aliveCount(r) == 1 and cfg.SoloAlly ~= false
	local lead = next(r.Alive)
	local B = standBots()
	if solo and B then
		local aAct = allyAct(def)
		local gyro = def.Ally == "Gyro"
		-- Gyro fights with his own pack's moves (Steel Ball Throw, Spin
		-- Tornado, Spin Vibration, Ball Breaker). Without the Gyro pack he
		-- still looks like Gyro and throws steel balls (gyroAttack).
		local realGyro = gyro and Registry.StartAct.Gyro and aAct == Registry.StartAct.Gyro
		if gyro and not realGyro then
			warn("[RaidService] The Gyro pack (Gyro_Server / Gyro_Client) isn't installed: the raid's Gyro uses built-in steel balls instead of his full moveset.")
		end
		-- He starts at the mansion doors and goes straight in after DIO.
		local pos = spots.AllyStart or (spots.Entrance(1, 1) + Vector3.new(6, 0, 0))
		local ally = aAct and B.spawnCustom({
			Act = aAct, Name = gyro and "Gyro Zeppeli" or "Jonathan Joestar", Position = pos,
			Health = cfg.AllyHealth or 700, Scale = gyro and 1 or 1.12, WalkSpeed = (cfg.Ally or {}).WalkSpeed or 19,
			-- Jonathan: his own look, no Stand, Hamon only. Gyro: his own
			-- outfit and steel balls (no ultimate).
			Look = (not gyro) and JONATHAN or (not realGyro and GYRO_LOOK) or nil,
			SkipOutfits = not realGyro, NoStand = not realGyro,
			NoAbilities = not realGyro, NoUlt = not realGyro, AbilityEvery = realGyro and 1.7 or nil,
			Attack = (not gyro) and jonathanAttack(r) or (not realGyro and gyroAttack(r)) or nil,
			Filter = function()
				return false -- (he never fights players)
			end,
			TargetModels = npcTargets(r, true),
			Follow = function()
				-- Nothing to hit yet: head for DIO (or the hall where he waits).
				local boss = r.Boss and r.Boss.Model
				local broot = boss and boss.Parent and boss:FindFirstChild("HumanoidRootPart")
				return broot and broot.Position or spots.Boss
			end,
			Aggro = 600, Leash = 900,
		})
		if ally then
			r.Ally = ally
			tagTeam(ally.Model, "Party" .. token)
			if not gyro then
				dressJonathan(ally.Model)
			else
				ally.Model:SetAttribute("RaidAlly", "Gyro")
				if not realGyro then
					dressGyro(ally.Model)
				end
			end
			ally.Model:PivotTo(CFrame.lookAt(pos, spots.Boss))
		end
	end
	for _, p in ipairs(party.Members) do
		send(p, "Lineup", {
			Members = order, Center = spots.LineupCenter or (spots.Center + Vector3.new(0, 0, 175)), Facing = spots.Facing, Time = cfg.LineupTime or 4,
			Names = listOf(party), Boss = def.Boss, Ally = r.Ally and def.AllyName or nil, Raid = def.Id, RaidName = def.Name, Tagline = def.Tagline,
		})
	end
	sendLobby(party)
	-- Then DIO, in the hall.
	task.delay(cfg.LineupTime or 4, function()
		if raid ~= r then
			return
		end
		local RB = raidBoss()
		local BS = RB and RB.forRaid(def.Id, {
			-- (Valentine's clones: more of him from the parallel world.)
			Spawn = function(position)
				return RaidService.spawnClone(r, position)
			end,
		}) or nil
		local boss = B and B.spawnCustom({
			Act = act, Who = who, Name = def.Boss,
			Position = spots.Boss,
			Health = (def.Health or cfg.BossHealth or 900) + (def.HealthPerPlayer or cfg.HealthPerPlayer or 500) * math.max(0, aliveCount(r) - 1),
			Scale = cfg.BossScale or 1.45, WalkSpeed = def.WalkSpeed or cfg.BossWalkSpeed or 17,
			Look = BS and BS.Look or nil, SkipOutfits = BS ~= nil and BS.Look ~= nil,
			Attack = BS and BS.attack(raidTargets(r), function(bot, character, info)
				return raid == r and S.hit(bot.Player, character, info)
			end, function(bot, seconds)
				if bot.State and S.lock then
					S.lock(bot.State, seconds)
				end
			end) or nil,
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			TargetModels = npcTargets(r, false),
			Aggro = 400, Leash = 600,
			OnDied = function()
				if raid == r and not r.Ending then
					RaidService.bossDown(r)
				end
			end,
		})
		if not boss then
			r.FailReason = "THE BOSS COULDN'T BE SUMMONED (IS A CHARACTER PACK INSTALLED?)"
			endRaid(false)
			return
		end
		r.Boss = boss
		tagTeam(boss.Model, "Boss" .. token)
		if BS then
			BS.dress(boss.Model)
		end
		for p in pairs(r.Alive) do
			send(p, "Started", { Boss = def.Boss, Health = boss.Humanoid.MaxHealth, TimeLimit = cfg.TimeLimit or 600, Ally = r.Ally and def.AllyName or nil, Raid = def.Id })
		end
		watch(r)
	end)
end
RaidService.begin = begin

-- The team pose: who's in it and what they look like right now. Sent again
-- whenever someone in the party changes fighter.
local function sendPose(party)
	for _, p in ipairs(party.Members) do
		local def = raidDef(party.Raid)
		send(p, "Pose", { Leader = party.Leader.UserId, Members = listOf(party), Busy = raid ~= nil, Solo = #party.Members == 1 and cfg.SoloAlly ~= false, Raid = def.Id, RaidName = def.Name, Boss = def.Boss, Ally = def.Ally, AllyName = def.AllyName })
	end
end
RaidService.sendPose = sendPose

local function watchPose(party)
	task.spawn(function()
		local seen = {}
		while party.Phase == "Pose" and parties[party.Leader] == party do
			local changed = false
			local count = 0
			for _, p in ipairs(party.Members) do
				count = count + 1
				local c = p.Character
				local id = c and (tostring(c) .. ":" .. tostring(p:GetAttribute("TuskAct")) .. ":" .. tostring(p:GetAttribute("OutfitVariant"))) or "none"
				if seen[p] ~= id then
					seen[p] = id
					changed = true
				end
			end
			if count ~= seen.__n then
				seen.__n = count
				changed = true
			end
			if changed and seen.__sent then
				sendPose(party)
			end
			seen.__sent = true
			task.wait(1)
		end
	end)
end

-- The START RAID button: the team pose (nobody goes anywhere yet).
local function start(leader)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Lobby" then
		return
	end
	if raid then
		tell(leader, "RaidBusy")
		return
	end
	party.Phase = "Pose"
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
	end
	sendPose(party)
	sendLobby(party)
	watchPose(party)
end
RaidService.start = start

-- The START button on the pose: a short countdown, then off to the mansion.
local function launch(leader)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Pose" then
		return
	end
	if raid then
		tell(leader, "RaidBusy")
		return
	end
	party.Phase = "Countdown"
	local t = cfg.LaunchCountdown or 3
	for _, p in ipairs(party.Members) do
		send(p, "Countdown", { Time = t, Members = listOf(party) })
	end
	sendLobby(party)
	task.delay(t, function()
		if party.Phase ~= "Countdown" or parties[party.Leader] ~= party then
			return
		end
		if raid then
			party.Phase = "Lobby"
			tell(party.Leader, "RaidBusy")
			sendLobby(party)
			return
		end
		begin(party)
	end)
end
RaidService.launch = launch

-- BACK (on the pose): the leader goes back to the party board.
local function back(leader)
	local party = partyOf[leader]
	if party and party.Leader == leader and party.Phase == "Pose" then
		party.Phase = "Lobby"
		sendLobby(party)
	end
end
RaidService.back = back

function RaidService.current()
	return raid
end

function RaidService.partyOf(player)
	return partyOf[player]
end

local started = false
function RaidService.init(service)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	S = service
	-- "Gameplay Paused: please wait while the game content loads" comes from
	-- Roblox's content streaming, when a character lands somewhere that hasn't
	-- loaded yet (a big hit, a teleport). Try to turn the pause off; if Roblox
	-- won't let a script set it, set Workspace > StreamingIntegrityMode to
	-- Disabled in Studio (or turn StreamingEnabled off).
	pcall(function()
		if workspace.StreamingEnabled then
			workspace.StreamingIntegrityMode = Enum.StreamingIntegrityMode.Disabled
		end
	end)
	Remote = Net.get("Raid")
	Remote.OnServerEvent:Connect(function(player, action, a)
		if action == "Create" then
			create(player)
		elseif action == "Invite" then
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if target then
				invite(player, target)
			end
		elseif action == "Accept" then
			accept(player, typeof(a) == "number" and Players:GetPlayerByUserId(a) or nil)
		elseif action == "Decline" then
			local leader = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			local party = leader and parties[leader]
			if party then
				party.Invited[player] = nil
				sendLobby(party)
			end
		elseif action == "Leave" then
			if not (raid and raid.Party == partyOf[player] and raid.Alive[player]) then
				leave(player)
			end
		elseif action == "Kick" then
			local party = partyOf[player]
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if party and party.Leader == player and target and target ~= player and partyOf[target] == party and party.Phase == "Lobby" then
				leave(target)
			end
		elseif action == "Start" then
			start(player)
		elseif action == "Raid" then
			-- The leader picks which raid (on the board, before starting).
			local party = partyOf[player]
			if party and party.Leader == player and party.Phase == "Lobby" and typeof(a) == "string" and raidDef(a).Id == a then
				party.Raid = a
				sendLobby(party)
			end
		elseif action == "Launch" then
			launch(player)
		elseif action == "Back" then
			back(player)
		elseif action == "Refresh" then
			local party = partyOf[player]
			if party then
				sendLobby(party)
			else
				send(player, "Closed", { Busy = raid ~= nil })
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		for _, party in pairs(parties) do
			party.Invited[player] = nil
		end
	end)
end

return RaidService
```
