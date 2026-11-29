---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# CrewService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `CrewService` (capitals matter) |

**What it does:** CREWS: band together with up to 3 friends (TuskConfig.Crews.MaxSize = 4). The client side is UI/CrewUI (the CREW button); remote "Crew". MAKE ONE: pick a name (filtered by Roblox's text filter) and a colour. You lead it. Invite anyone in the server (they get ACCEPT / DECLINE), kick, or leave (the next member leads when the leader goes). EVERYONE SEES IT: "[CREW NAME]" in the crew's colour over each member's head. NO FRIENDLY FIRE: crewmates can't hurt each other (CombatAdapter refuses a hit between two characters with the same CrewId). A SHARED BOUNTY POT: when a crewmate claims a bounty, everyone else in the crew who's online gets a share on top (TuskConfig.Crews.Share). CREW CHAT: a chat box in the crew panel, only for the crew (every message goes through Roblox's text filter, per reader). SAVED: your crew (its id, name, colour, and who's in it) is saved with your data (DataService, the "Crew" attribute); when crewmates are online together again they're back in the same crew.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CrewService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	CrewService  (ServerScriptService.SpinServer.CrewService)

	CREWS: band together with up to 3 friends (TuskConfig.Crews.MaxSize = 4).
	The client side is UI/CrewUI (the CREW button); remote "Crew".
	  * MAKE ONE: pick a name (filtered by Roblox's text filter) and a colour.
	    You lead it. Invite anyone in the server (they get ACCEPT / DECLINE),
	    kick, or leave (the next member leads when the leader goes).
	  * EVERYONE SEES IT: "[CREW NAME]" in the crew's colour over each
	    member's head.
	  * NO FRIENDLY FIRE: crewmates can't hurt each other (CombatAdapter
	    refuses a hit between two characters with the same CrewId).
	  * A SHARED BOUNTY POT: when a crewmate claims a bounty, everyone else
	    in the crew who's online gets a share on top (TuskConfig.Crews.Share).
	  * CREW CHAT: a chat box in the crew panel, only for the crew (every
	    message goes through Roblox's text filter, per reader).
	  * SAVED: your crew (its id, name, colour, and who's in it) is saved
	    with your data (DataService, the "Crew" attribute); when crewmates
	    are online together again they're back in the same crew.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local CrewService = {}
local cfg = TuskConfig.Crews or {}
local Remote
local crews = {} -- [id] = { Id, Name, Color (index), Leader (UserId), Members = { [UserId] = name } }
local invites = {} -- [player] = { [crewId] = expires }

local function now()
	return os.clock()
end

local function colors()
	return cfg.Colors or { Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 190, 50), Color3.fromRGB(170, 90, 220), Color3.fromRGB(240, 130, 180), Color3.fromRGB(60, 200, 200), Color3.fromRGB(240, 140, 50) }
end
local function colorOf(crew)
	local list = colors()
	return list[crew.Color] or list[1]
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

local function onlineMembers(crew)
	local out = {}
	for userId in pairs(crew.Members) do
		local p = Players:GetPlayerByUserId(userId)
		if p then
			table.insert(out, p)
		end
	end
	return out
end

local function crewOf(player)
	local id = player:GetAttribute("CrewId")
	return id and crews[id] or nil
end
CrewService.crewOf = crewOf

-- Save it on every online member (DataService saves the "Crew" attribute).
local function save(crew)
	-- (String keys: JSON can't hold a table keyed by scattered numbers.)
	local members = {}
	for userId, name in pairs(crew.Members) do
		members[tostring(userId)] = name
	end
	local data = HttpService:JSONEncode({ Id = crew.Id, Name = crew.Name, Color = crew.Color, Leader = crew.Leader, Members = members })
	for _, p in ipairs(onlineMembers(crew)) do
		p:SetAttribute("Crew", data)
	end
end

-- The tag over their head, and the CrewId the combat check reads.
local function tagCharacter(player)
	local character = player.Character
	if not character then
		return
	end
	local crew = crewOf(player)
	character:SetAttribute("CrewId", crew and crew.Id or nil)
	local head = character:FindFirstChild("Head")
	local old = head and head:FindFirstChild("CrewTag")
	if old then
		old:Destroy()
	end
	if crew and head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "CrewTag"
		bb.Size = UDim2.fromOffset(200, 26)
		bb.StudsOffset = Vector3.new(0, 3.2, 0)
		bb.MaxDistance = cfg.TagDistance or 90
		bb.AlwaysOnTop = false
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.Text = "[" .. crew.Name .. "]"
		t.TextColor3 = colorOf(crew)
		t.TextStrokeTransparency = 0.3
		t.Parent = bb
		bb.Parent = head
	end
end

local function sync(crew)
	local list = {}
	for userId, name in pairs(crew.Members) do
		table.insert(list, { UserId = userId, Name = name, Leader = userId == crew.Leader, Online = Players:GetPlayerByUserId(userId) ~= nil })
	end
	table.sort(list, function(a, b)
		return (a.Leader and 0 or 1) < (b.Leader and 0 or 1) or ((a.Leader == b.Leader) and a.Name < b.Name)
	end)
	for _, p in ipairs(onlineMembers(crew)) do
		send(p, "Crew", { Id = crew.Id, Name = crew.Name, Color = crew.Color, Leader = crew.Leader, Members = list, Max = cfg.MaxSize or 4 })
		tagCharacter(p)
	end
end

local function count(crew)
	local n = 0
	for _ in pairs(crew.Members) do
		n = n + 1
	end
	return n
end

-- A crew name: 3 to 20 letters/numbers/spaces, through Roblox's filter.
local function cleanName(player, raw)
	if typeof(raw) ~= "string" then
		return nil, "CrewNameBad"
	end
	local name = raw:gsub("[^%w ]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	if #name < 3 or #name > (cfg.NameMax or 20) then
		return nil, "CrewNameLength"
	end
	local ok, filtered = pcall(function()
		local result = TextService:FilterStringAsync(name, player.UserId)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok or type(filtered) ~= "string" or filtered:find("#") then
		return nil, "CrewNameFiltered"
	end
	return string.upper(filtered)
end

local function leave(player)
	local crew = crewOf(player)
	player:SetAttribute("CrewId", nil)
	player:SetAttribute("Crew", nil)
	tagCharacter(player)
	send(player, "Closed", {})
	if not crew then
		return
	end
	crew.Members[player.UserId] = nil
	if count(crew) == 0 then
		crews[crew.Id] = nil
		return
	end
	if crew.Leader == player.UserId then
		-- The next member (online first) leads.
		local nextLeader
		for _, p in ipairs(onlineMembers(crew)) do
			nextLeader = p.UserId
			break
		end
		if not nextLeader then
			nextLeader = next(crew.Members)
		end
		crew.Leader = nextLeader
	end
	save(crew)
	sync(crew)
end
CrewService.leave = leave

local function create(player, name, color)
	if crewOf(player) then
		return
	end
	local clean, why = cleanName(player, name)
	if not clean then
		send(player, "Denied", { Reason = why })
		return
	end
	local id = HttpService:GenerateGUID(false)
	local crew = { Id = id, Name = clean, Color = math.clamp(math.floor(tonumber(color) or 1), 1, #colors()), Leader = player.UserId, Members = { [player.UserId] = player.DisplayName } }
	crews[id] = crew
	player:SetAttribute("CrewId", id)
	save(crew)
	sync(crew)
end
CrewService.create = create

local function invite(leader, target)
	local crew = crewOf(leader)
	if not crew or crew.Leader ~= leader.UserId or not target or target == leader or crewOf(target) == crew then
		return
	end
	if count(crew) >= (cfg.MaxSize or 4) then
		send(leader, "Denied", { Reason = "CrewFull" })
		return
	end
	invites[target] = invites[target] or {}
	invites[target][crew.Id] = now() + (cfg.InviteTimeout or 30)
	send(target, "Invite", { Crew = crew.Id, Name = crew.Name, Color = crew.Color, From = leader.DisplayName, Timeout = cfg.InviteTimeout or 30 })
	send(leader, "Invited", { Name = target.DisplayName })
end
CrewService.invite = invite

local function accept(player, crewId)
	local crew = typeof(crewId) == "string" and crews[crewId]
	local mine = invites[player]
	if not crew or not mine or not mine[crewId] or mine[crewId] < now() then
		return
	end
	mine[crewId] = nil
	if count(crew) >= (cfg.MaxSize or 4) then
		send(player, "Denied", { Reason = "CrewFull" })
		return
	end
	if crewOf(player) then
		leave(player)
	end
	crew.Members[player.UserId] = player.DisplayName
	player:SetAttribute("CrewId", crew.Id)
	save(crew)
	sync(crew)
end
CrewService.accept = accept

local function kick(leader, userId)
	local crew = crewOf(leader)
	if not crew or crew.Leader ~= leader.UserId or userId == leader.UserId or not crew.Members[userId] then
		return
	end
	crew.Members[userId] = nil
	local p = Players:GetPlayerByUserId(userId)
	if p then
		p:SetAttribute("CrewId", nil)
		p:SetAttribute("Crew", nil)
		tagCharacter(p)
		send(p, "Closed", { Kicked = true })
	end
	save(crew)
	sync(crew)
end
CrewService.kick = kick

-- CREW CHAT: filtered for each reader.
local lastChat = setmetatable({}, { __mode = "k" })
local function chat(player, text)
	local crew = crewOf(player)
	if not crew or typeof(text) ~= "string" or #text == 0 or #text > 200 then
		return
	end
	if (lastChat[player] or 0) > now() then
		return
	end
	lastChat[player] = now() + 0.8
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PrivateChat)
	end)
	if not ok or not result then
		return
	end
	for _, p in ipairs(onlineMembers(crew)) do
		local ok2, msg = pcall(function()
			return result:GetChatForUserAsync(p.UserId)
		end)
		if ok2 and type(msg) == "string" then
			send(p, "Chat", { From = player.DisplayName, Text = msg })
		end
	end
end
CrewService.chat = chat

-- A crewmate claimed a bounty: everyone else in the crew online gets a share.
function CrewService.onBountyPaid(hunter, amount)
	local crew = typeof(hunter) == "Instance" and crewOf(hunter)
	if not crew or type(amount) ~= "number" or amount <= 0 then
		return
	end
	local share = math.floor(amount * (cfg.Share or 0.25) + 0.5)
	if share <= 0 then
		return
	end
	for _, p in ipairs(onlineMembers(crew)) do
		if p ~= hunter then
			local ls = p:FindFirstChild("leaderstats")
			local cash = ls and ls:FindFirstChild("Cash")
			if cash then
				cash.Value = cash.Value + share
				send(p, "Share", { From = hunter.DisplayName, Amount = share })
			end
		end
	end
end

-- Back in the server: rejoin your saved crew (or bring it back).
local function restore(player)
	local raw = player:GetAttribute("Crew")
	if typeof(raw) ~= "string" or raw == "" then
		return
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or typeof(data) ~= "table" or typeof(data.Id) ~= "string" or typeof(data.Name) ~= "string" then
		return
	end
	local crew = crews[data.Id]
	if not crew then
		-- (The first member back brings it back, as it was saved.)
		local members = {}
		for k, v in pairs(data.Members or {}) do
			local userId = tonumber(k)
			if userId and typeof(v) == "string" then
				members[userId] = v
			end
		end
		crew = { Id = data.Id, Name = string.sub(data.Name, 1, 24), Color = tonumber(data.Color) or 1, Leader = tonumber(data.Leader) or player.UserId, Members = members }
		crews[crew.Id] = crew
	end
	if not crew.Members[player.UserId] then
		-- (They were kicked while away.)
		player:SetAttribute("Crew", nil)
		return
	end
	crew.Members[player.UserId] = player.DisplayName
	player:SetAttribute("CrewId", crew.Id)
	sync(crew)
end
CrewService.restore = restore

local started = false
function CrewService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	Remote = Net.get("Crew")
	Remote.OnServerEvent:Connect(function(player, action, a, b)
		if action == "Create" then
			create(player, a, b)
		elseif action == "Invite" then
			local target = typeof(a) == "number" and Players:GetPlayerByUserId(a)
			if target then
				invite(player, target)
			end
		elseif action == "Accept" then
			accept(player, a)
		elseif action == "Decline" then
			if invites[player] and typeof(a) == "string" then
				invites[player][a] = nil
			end
		elseif action == "Leave" then
			leave(player)
		elseif action == "Kick" then
			if typeof(a) == "number" then
				kick(player, a)
			end
		elseif action == "Chat" then
			chat(player, a)
		elseif action == "Refresh" then
			local crew = crewOf(player)
			if crew then
				sync(crew)
			else
				send(player, "Closed", {})
			end
		end
	end)
	local function onPlayer(player)
		player.CharacterAdded:Connect(function()
			task.wait(0.5)
			tagCharacter(player)
		end)
		-- (DataService loads the saved "Crew" attribute a moment after joining.)
		task.delay(cfg.RestoreDelay or 3, function()
			if player.Parent then
				restore(player)
			end
		end)
		player:GetAttributeChangedSignal("Crew"):Connect(function()
			if not player:GetAttribute("CrewId") then
				restore(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		invites[player] = nil
		local crew = crewOf(player)
		if crew then
			-- (Still in it: the crew just shows them offline.)
			task.defer(function()
				sync(crew)
			end)
		end
	end)
end

return CrewService
```
