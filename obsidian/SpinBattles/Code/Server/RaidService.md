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

**What it does:** BOSS RAID: DIO'S MANSION. (The client side, the RAID button and its board, is UI/RaidUI; remote "Raid".) 1. THE PARTY: anyone opens the RAID board and makes a party. The leader invites anyone in the server (they get an ACCEPT / DECLINE card) or goes alone; there's no fixed size (up to TuskConfig.Raid.MaxParty). Everyone in the party is shown on the board. 2. PICK YOUR FIGHTER: the leader starts it; everyone has 10 s to pick a character. Then characters are LOCKED for the whole raid (TuskService refuses "Select"/"Character" while the player has RaidLocked). 3. THE LINEUP: the party is brought into the Mansion's court and stood in two rows (the front row kneeling) for a lineup shot. 4. THE FIGHT: VAMPIRE DIO, a big DIO NPC (StandBots.spawnCustom, using DIO's real moves), fights only the party. At 66% and 33% health his ultimate is charged at once (ZA WARUDO / ROAD ROLLER) and zombies climb out of the graveyard. Anyone not in the raid is put outside the gate while it's on. 5. THE END: DIO falls -> everyone in the party gets Cash, the "THE END?" lineup and achievement. Everyone in it goes down (or time runs out) -> the raid fails. Someone who goes down is out of the raid (and free to switch characters again). Only one raid at a time (there's one Mansion). Numbers: TuskConfig.Raid.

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
	  4. THE FIGHT: VAMPIRE DIO, a big DIO NPC (StandBots.spawnCustom, using
	     DIO's real moves), fights only the party. At 66% and 33% health his
	     ultimate is charged at once (ZA WARUDO / ROAD ROLLER) and zombies
	     climb out of the graveyard. Anyone not in the raid is put outside
	     the gate while it's on.
	  5. THE END: DIO falls -> everyone in the party gets Cash, the "THE END?"
	     lineup and achievement. Everyone in it goes down (or time runs
	     out) -> the raid fails. Someone who goes down is out of the raid
	     (and free to switch characters again).
	Only one raid at a time (there's one Mansion). Numbers: TuskConfig.Raid.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local Net = require(Shared.Net)

local RaidService = {}
local cfg = TuskConfig.Raid or {}
local S
local Remote
local parties = {} -- [leader] = party { Leader, Members = { player... }, Invited = {[player] = expires} }
local partyOf = {} -- [player] = party
local raid -- the raid under way: { Party, Alive = {[player] = true}, Boss, Minions = {}, Phase, Token, Center }
local StandBots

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
	for _, p in ipairs(party.Members) do
		table.insert(out, { UserId = p.UserId, Name = p.DisplayName, Leader = p == party.Leader })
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
		send(p, "Lobby", { Leader = party.Leader.UserId, Members = listOf(party), Invited = invited, Busy = raid ~= nil and raid.Party ~= party, InRaid = raid ~= nil and raid.Party == party, Phase = party.Phase or "Lobby" })
	end
end

-- The Mansion (from the map builder's place, or the map's origin).
local function mansionCenter()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local m = map and map:FindFirstChild("DioMansion")
	if m then
		return origin + Vector3.new(-180, 0, 110)
	end
	return origin + Vector3.new(-180, 0, 110)
end
RaidService.mansionCenter = mansionCenter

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
	local party = { Leader = player, Members = { player }, Invited = {}, Phase = "Lobby" }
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
	send(target, "Invite", { From = leader.UserId, FromName = leader.DisplayName, Count = #party.Members, Timeout = cfg.InviteTimeout or 30 })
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
local function bossAct()
	for _, who in ipairs({ "Dio", "Diavolo", "Pucci", "Jotaro", "Kira", "Johnny" }) do
		local act = Registry.StartAct[who]
		if act and S.hasAct and S.hasAct(act) then
			return act, who
		end
	end
	return 1, "Johnny"
end

-- Two rows facing the hall: the back row standing, the front row kneeling.
local function lineupSpots(center, n, z)
	local back = math.ceil(n / 2)
	local front = n - back
	local spots = {}
	for i = 1, back do
		table.insert(spots, { Position = center + Vector3.new((i - (back + 1) / 2) * 4.2, 3, z), Row = "Back" })
	end
	for i = 1, front do
		table.insert(spots, { Position = center + Vector3.new((i - (front + 1) / 2) * 4.2, 3, z - 4), Row = "Front" })
	end
	return spots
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
	if r.Boss and B then
		B.removeCustom(r.Boss)
	end
	for _, m in ipairs(r.Minions) do
		if B then
			B.removeCustom(m)
		end
	end
	local members = {}
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
		table.insert(members, p.UserId)
	end
	if won then
		-- The lineup on the rubble, and the reward.
		local spots = lineupSpots(r.Center, #party.Members, -2)
		local order = {}
		for i, p in ipairs(party.Members) do
			local c = p.Character
			local root = c and c:FindFirstChild("HumanoidRootPart")
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 and spots[i] then
				c:PivotTo(CFrame.lookAt(spots[i].Position, spots[i].Position + Vector3.new(0, 0, 10)))
			end
			table.insert(order, { UserId = p.UserId, Row = spots[i] and spots[i].Row or "Back" })
			local ls = p:FindFirstChild("leaderstats")
			local cash = ls and ls:FindFirstChild("Cash")
			if cash then
				cash.Value = cash.Value + (cfg.Reward or 400)
			end
		end
		for _, p in ipairs(party.Members) do
			send(p, "Victory", { Members = order, Center = r.Center, Facing = Vector3.new(0, 0, 1), Reward = cfg.Reward or 400, Names = listOf(party) })
		end
	else
		for _, p in ipairs(party.Members) do
			send(p, "Failed", { Reason = r.FailReason or "THE PARTY FELL" })
		end
	end
	sendLobby(party)
end
RaidService.endRaid = endRaid

local function spawnMinions(r, count)
	local B = standBots()
	if not B then
		return
	end
	local act = bossAct()
	for k = 1, count do
		local a = k / count * math.pi * 2
		local bot = B.spawnCustom({
			Act = act, Name = "Zombie", Position = r.Center + Vector3.new(-34 + math.cos(a) * 5, 3, 24 + math.sin(a) * 5),
			Health = cfg.MinionHealth or 90, WalkSpeed = 13, NoAbilities = true, NoUlt = true,
			Look = { Skin = Color3.fromRGB(120, 150, 110), Torso = Color3.fromRGB(70, 60, 60), Legs = Color3.fromRGB(50, 46, 44) },
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			Aggro = 140, Leash = 200,
		})
		if bot then
			table.insert(r.Minions, bot)
		end
	end
	for p in pairs(r.Alive) do
		send(p, "Minions", { Count = count })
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
			if hum then
				local frac = hum.Health / math.max(1, hum.MaxHealth)
				local extra = math.max(0, #r.Party.Members - 1)
				if r.Phase == 1 and frac <= 0.66 then
					r.Phase = 2
					standBots().chargeUlt(boss)
					spawnMinions(r, (cfg.Minions or { 2, 4 })[1] + extra)
				elseif r.Phase == 2 and frac <= 0.33 then
					r.Phase = 3
					standBots().chargeUlt(boss)
					hum.WalkSpeed = (cfg.BossWalkSpeed or 17) * 1.2
					spawnMinions(r, (cfg.Minions or { 2, 4 })[2] + extra)
				end
				for p in pairs(r.Alive) do
					send(p, "Boss", { Health = hum.Health, MaxHealth = hum.MaxHealth, Phase = r.Phase, Name = cfg.BossName or "VAMPIRE DIO" })
				end
			end
			-- Party members: who's still in.
			for p in pairs(r.Alive) do
				local c = p.Parent and p.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if not h or h.Health <= 0 or c ~= r.Characters[p] then
					r.Alive[p] = nil
					p:SetAttribute("RaidLocked", nil)
					send(p, "Out", {})
				end
			end
			local anyone = false
			for _ in pairs(r.Alive) do
				anyone = true
			end
			if not anyone then
				r.FailReason = "THE PARTY FELL"
				endRaid(false)
				return
			end
			if now() > r.Deadline then
				r.FailReason = "OUT OF TIME"
				endRaid(false)
				return
			end
			-- Anyone not in the raid is put outside the gate.
			if cfg.KeepOut ~= false then
				for _, p in ipairs(Players:GetPlayers()) do
					if not r.Alive[p] then
						local c = p.Character
						local root = c and c:FindFirstChild("HumanoidRootPart")
						if root then
							local off = root.Position - r.Center
							if math.abs(off.X) < 54 and math.abs(off.Z) < 52 and off.Y < 40 then
								c:PivotTo(CFrame.new(r.Center + Vector3.new(0, 3, 64)))
								tell(p, "RaidUnderWay")
							end
						end
					end
				end
			end
		end
	end)
end

local function begin(party)
	local center = mansionCenter()
	local act, who = bossAct()
	local token = tostring({})
	local r = { Party = party, Alive = {}, Characters = {}, Minions = {}, Phase = 1, Token = token, Center = center, Deadline = now() + (cfg.TimeLimit or 600) }
	raid = r
	party.Phase = "Fight"
	-- Lock characters; bring everyone into the court in two rows.
	local spots = lineupSpots(center, #party.Members, 26)
	local order = {}
	for i, p in ipairs(party.Members) do
		local c = p.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if c and hum and hum.Health > 0 then
			p:SetAttribute("RaidLocked", true)
			r.Alive[p] = true
			r.Characters[p] = c
			hum.Health = hum.MaxHealth
			local spot = spots[i]
			c:PivotTo(CFrame.lookAt(spot.Position, spot.Position + Vector3.new(0, 0, 10)))
			local state = S.States and S.States[p]
			if state and S.lock then
				S.lock(state, cfg.LineupTime or 4)
			end
			table.insert(order, { UserId = p.UserId, Row = spot.Row })
		end
	end
	for _, p in ipairs(party.Members) do
		send(p, "Lineup", { Members = order, Center = center + Vector3.new(0, 0, 26), Facing = Vector3.new(0, 0, 1), Time = cfg.LineupTime or 4, Names = listOf(party), Boss = cfg.BossName or "VAMPIRE DIO" })
	end
	sendLobby(party)
	-- Then DIO.
	task.delay(cfg.LineupTime or 4, function()
		if raid ~= r then
			return
		end
		local B = standBots()
		local n = 0
		for _ in pairs(r.Alive) do
			n = n + 1
		end
		local boss = B and B.spawnCustom({
			Act = act, Who = who, Name = cfg.BossName or "VAMPIRE DIO",
			Position = center + Vector3.new(0, 4, -14),
			Health = (cfg.BossHealth or 900) + (cfg.HealthPerPlayer or 500) * math.max(0, n - 1),
			Scale = cfg.BossScale or 1.45, WalkSpeed = cfg.BossWalkSpeed or 17,
			Filter = function(player)
				return raid == r and r.Alive[player] == true
			end,
			Aggro = 160, Leash = 220,
			OnDied = function()
				if raid == r then
					endRaid(true)
				end
			end,
		})
		if not boss then
			r.FailReason = "THE BOSS COULDN'T BE SUMMONED (IS A CHARACTER PACK INSTALLED?)"
			endRaid(false)
			return
		end
		r.Boss = boss
		for p in pairs(r.Alive) do
			send(p, "Started", { Boss = cfg.BossName or "VAMPIRE DIO", Health = boss.Humanoid.MaxHealth, TimeLimit = cfg.TimeLimit or 600 })
		end
		watch(r)
	end)
end
RaidService.begin = begin

local function start(leader)
	local party = partyOf[leader]
	if not party or party.Leader ~= leader or party.Phase ~= "Lobby" then
		return
	end
	if raid then
		tell(leader, "RaidBusy")
		return
	end
	party.Phase = "Pick"
	local pick = cfg.PickTime or 10
	for _, p in ipairs(party.Members) do
		p:SetAttribute("RaidLocked", nil)
		send(p, "Pick", { Time = pick, Members = listOf(party) })
	end
	sendLobby(party)
	task.delay(pick, function()
		if party.Phase ~= "Pick" or parties[party.Leader] ~= party then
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
RaidService.start = start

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
