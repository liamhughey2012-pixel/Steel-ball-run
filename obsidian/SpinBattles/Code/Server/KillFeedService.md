---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# KillFeedService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `KillFeedService` (capitals matter) |

**What it does:** The kill feed and kill streaks (TuskConfig.BGHud): every hit that lands (CombatAdapter's "Hit" listener) notes who landed it on whom, and with which move (info.Name / info.Source / info.Move, "SmoothShift" -> "Smooth Shift"), so bots get credit too when a player or NPC dies, the last hitter within TuskConfig.Bounty.KillCreditTime seconds gets the kill (the same rule as bounties: CombatAdapter's LastAttackerId / LastAttackTime) each player's streak is the player attribute TrailStreak (kills since they last died); at 3 / 5 / 10 (BGHud.Streaks) the kill carries an announcement everyone gets WorldFX "KillFeed" { Killer, KillerId, Victim, VictimId, Move, Streak, Announce, AnnounceSub } Training dummies (SpinTestDummies) and kill-less NPC deaths stay out of it.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **KillFeedService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	KillFeedService  (ServerScriptService.SpinServer.KillFeedService)

	The kill feed and kill streaks (TuskConfig.BGHud):
	  * every hit that lands (CombatAdapter's "Hit" listener) notes who landed
	    it on whom, and with which move (info.Name / info.Source / info.Move,
	    "SmoothShift" -> "Smooth Shift"), so bots get credit too
	  * when a player or NPC dies, the last hitter within
	    TuskConfig.Bounty.KillCreditTime seconds gets the kill (the same rule
	    as bounties: CombatAdapter's LastAttackerId / LastAttackTime)
	  * each player's streak is the player attribute TrailStreak (kills since
	    they last died); at 3 / 5 / 10 (BGHud.Streaks) the kill carries an
	    announcement
	  * everyone gets WorldFX "KillFeed" { Killer, KillerId, Victim, VictimId,
	    Move, Streak, Announce, AnnounceSub }
	Training dummies (SpinTestDummies) and kill-less NPC deaths stay out of it.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local Net = require(Shared.Net)
local Adapter = require(script.Parent.CombatAdapter)

local KillFeedService = {}
local cfg = TuskConfig.BGHud or {}
local lastHit = setmetatable({}, { __mode = "k" }) -- [character] = { Attacker, Move, T }
local watched = setmetatable({}, { __mode = "k" })
local streaks = {} -- [Player] = kills since their last death
local Remote

local function now()
	return workspace:GetServerTimeNow()
end

-- "SmoothShift" / "Heart_Punch" -> "Smooth Shift" / "Heart Punch".
function KillFeedService.prettyMove(name)
	if type(name) ~= "string" or name == "" then
		return nil
	end
	name = name:gsub("_", " "):gsub("(%l)(%u)", "%1 %2")
	return name
end

local function nameOf(model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local p = Players:GetPlayerFromCharacter(model)
	if p then
		return p.DisplayName ~= "" and p.DisplayName or p.Name
	end
	return (humanoid and humanoid.DisplayName ~= "" and humanoid.DisplayName) or model.Name
end

local function attackerName(a)
	if typeof(a) == "Instance" and a:IsA("Player") then
		return a.DisplayName ~= "" and a.DisplayName or a.Name
	end
	return type(a) == "table" and tostring(a.Name or "?") or "?"
end

-- The announcement for a streak, if it's one of the milestones.
function KillFeedService.announce(streak)
	local s = (cfg.Streaks or {})[streak]
	if s then
		return s[1], s[2]
	end
	return nil
end

function KillFeedService.onHit(attacker, target, damage, info)
	if not target or not attacker then
		return
	end
	info = type(info) == "table" and info or {}
	lastHit[target] = { Attacker = attacker, Move = KillFeedService.prettyMove(info.Name or info.Source or info.Move), T = now() }
end

-- Who gets the kill: the last hitter, if recent enough. Returns the entry.
function KillFeedService.resolve(model)
	local credit = (TuskConfig.Bounty and TuskConfig.Bounty.KillCreditTime) or 6
	local hit = lastHit[model]
	if hit and now() - hit.T <= credit then
		return hit
	end
	-- (A hit that didn't go through the listener: the bounty attribute.)
	local id = model:GetAttribute("LastAttackerId")
	local when = model:GetAttribute("LastAttackTime") or -math.huge
	local p = id and now() - when <= credit and Players:GetPlayerByUserId(id)
	return p and { Attacker = p } or nil
end

function KillFeedService.onDeath(model)
	local victimPlayer = Players:GetPlayerFromCharacter(model)
	if victimPlayer then
		streaks[victimPlayer] = 0
		victimPlayer:SetAttribute("TrailStreak", 0)
	end
	local inDummies = model:FindFirstAncestor("SpinTestDummies")
	if inDummies and not cfg.FeedDummies then
		return nil
	end
	local hit = KillFeedService.resolve(model)
	if not hit and not victimPlayer then
		return nil -- an NPC that fell on its own
	end
	local killer = hit and hit.Attacker
	local entry = { Victim = nameOf(model), VictimId = victimPlayer and victimPlayer.UserId or 0, Move = hit and hit.Move }
	if killer then
		entry.Killer = attackerName(killer)
		local isPlayer = typeof(killer) == "Instance" and killer:IsA("Player")
		entry.KillerId = isPlayer and killer.UserId or 0
		if isPlayer and killer ~= victimPlayer then
			local n = (streaks[killer] or 0) + 1
			streaks[killer] = n
			killer:SetAttribute("TrailStreak", n)
			entry.Streak = n
			entry.Announce, entry.AnnounceSub = KillFeedService.announce(n)
			if not entry.Move then
				local act = killer.Character and killer.Character:GetAttribute("TuskAct")
				local info = act and Registry.get(act)
				entry.Move = info and info.Name or nil
			end
		end
	end
	if Remote then
		Remote:FireAllClients("KillFeed", entry)
	end
	return entry
end

local function watch(model)
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if not humanoid or watched[humanoid] then
		return
	end
	watched[humanoid] = true
	humanoid.Died:Connect(function()
		-- One frame later: the killing blow's "Hit" listener has run by then.
		task.wait()
		KillFeedService.onDeath(model)
	end)
end

function KillFeedService.init()
	if cfg.KillFeed == false then
		return
	end
	Remote = Net.get("WorldFX")
	Adapter.on("Hit", KillFeedService.onHit)
	local function onPlayer(p)
		p:SetAttribute("TrailStreak", 0)
		p.CharacterAdded:Connect(function(character)
			character:WaitForChild("Humanoid", 10)
			watch(character)
		end)
		if p.Character then
			watch(p.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		streaks[p] = nil
	end)
	-- NPCs (bots, bounty targets, raid enemies): any Humanoid that appears.
	workspace.DescendantAdded:Connect(function(d)
		if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(d.Parent) then
			watch(d.Parent)
		end
	end)
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(d.Parent) then
			watch(d.Parent)
		end
	end
end

return KillFeedService
```
