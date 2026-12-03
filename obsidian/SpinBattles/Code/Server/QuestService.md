---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# QuestService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `QuestService` (capitals matter) |

**What it does:** ROBERT E. O. SPEEDWAGON, the quest giver. He stands by the bounty board in his bowler hat (the scar across his face, the striped shirt under an open vest, the white scarf). Talk to him (E) and he gives you his quests, one after another (TuskConfig.Quests.Speedwagon): accept one -> do it (the tracker on screen counts it) -> go back to him -> TURN IN for the reward -> the next one. Quest goals come from what you already do in the game: damage dealt, Stand users taken down, perfect blocks and dodges, bounties claimed, players taken down, boss raids cleared. (BountyService's job counters call QuestService.progress; RaidService calls it on a victory.) Progress is saved with your data (the "SpeedwagonQuest" attribute). Client: UI/QuestUI. Remote: "Quest".

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **QuestService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	QuestService  (ServerScriptService.SpinServer.QuestService)

	ROBERT E. O. SPEEDWAGON, the quest giver. He stands by the bounty
	board in his bowler hat (the scar across his face, the striped shirt
	under an open vest, the white scarf). Talk to him (E) and he gives you
	his quests, one after another (TuskConfig.Quests.Speedwagon):
	  accept one -> do it (the tracker on screen counts it) -> go back to
	  him -> TURN IN for the reward -> the next one.
	Quest goals come from what you already do in the game: damage dealt,
	Stand users taken down, perfect blocks and dodges, bounties claimed,
	players taken down, boss raids cleared. (BountyService's job counters
	call QuestService.progress; RaidService calls it on a victory.)
	Progress is saved with your data (the "SpeedwagonQuest" attribute).
	Client: UI/QuestUI. Remote: "Quest".
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local QuestService = {}
local cfg = TuskConfig.Quests or {}
local Remote
local npc

local DEFAULT = {
	{ Id = "Welcome", Name = "A GENTLEMAN'S WELCOME", Type = "Damage", Goal = 250, Reward = 150, Text = "Deal 250 damage", Line = "Name's Speedwagon! Show me you can handle yourself out here." },
}
local function quests()
	return (cfg.Speedwagon and cfg.Speedwagon.List) or DEFAULT
end

local function send(player, kind, data)
	if Remote and typeof(player) == "Instance" and player.Parent then
		Remote:FireClient(player, kind, data or {})
	end
end

---------------------------------------------------------------------------
-- Each player's place in the chain: { I = quest number, P = progress, A = accepted }
---------------------------------------------------------------------------
local function load(player)
	local raw = player:GetAttribute("SpeedwagonQuest")
	if typeof(raw) == "string" and raw ~= "" then
		local ok, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if ok and typeof(data) == "table" then
			return { I = math.max(1, math.floor(tonumber(data.I) or 1)), P = math.max(0, tonumber(data.P) or 0), A = data.A == true }
		end
	end
	return { I = 1, P = 0, A = false }
end

local function save(player, st)
	player:SetAttribute("SpeedwagonQuest", HttpService:JSONEncode({ I = st.I, P = st.P, A = st.A }))
end

local function stateFor(player)
	local st = load(player)
	local list = quests()
	local q = list[st.I]
	return {
		Index = st.I, Total = #list, Accepted = st.A, Progress = st.P,
		Quest = q and { Id = q.Id, Name = q.Name, Text = q.Text, Goal = q.Goal, Reward = q.Reward, Line = q.Line, Done = q.DoneLine } or nil,
		Ready = q ~= nil and st.A and st.P >= q.Goal,
		Finished = q == nil,
	}
end
QuestService.stateFor = stateFor

local function sync(player, kind)
	send(player, kind or "State", stateFor(player))
end

-- Something counted towards a quest goal ("Damage", "NPCKills", ...).
function QuestService.progress(player, kind, amount)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or type(amount) ~= "number" or amount <= 0 then
		return
	end
	local st = load(player)
	local q = quests()[st.I]
	if not q or not st.A or q.Type ~= kind or st.P >= q.Goal then
		return
	end
	st.P = math.min(q.Goal, st.P + amount)
	save(player, st)
	if st.P >= q.Goal then
		sync(player, "Ready")
	else
		sync(player, "Progress")
	end
end

local function accept(player)
	local st = load(player)
	if not quests()[st.I] or st.A then
		return
	end
	st.A = true
	st.P = 0
	save(player, st)
	sync(player, "Accepted")
end

local function turnIn(player)
	local st = load(player)
	local q = quests()[st.I]
	if not q or not st.A or st.P < q.Goal then
		return
	end
	-- Close enough to him to hand it in.
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local at = npc and npc:FindFirstChild("HumanoidRootPart")
	if root and at and (root.Position - at.Position).Magnitude > (cfg.TurnInRange or 18) then
		send(player, "TooFar", {})
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local cash = ls and ls:FindFirstChild("Cash")
	if cash then
		cash.Value = cash.Value + (q.Reward or 0)
	end
	st.I = st.I + 1
	st.P = 0
	st.A = false
	save(player, st)
	send(player, "TurnedIn", { Name = q.Name, Reward = q.Reward or 0, Line = q.DoneLine })
	sync(player)
end

---------------------------------------------------------------------------
-- Speedwagon himself
---------------------------------------------------------------------------
local C = {
	Skin = Color3.fromRGB(232, 190, 150),
	Hat = Color3.fromRGB(70, 56, 46),
	HatBand = Color3.fromRGB(36, 30, 26),
	Blade = Color3.fromRGB(200, 204, 214),
	Hair = Color3.fromRGB(196, 150, 90),
	Scar = Color3.fromRGB(170, 90, 80),
	Vest = Color3.fromRGB(90, 64, 44),
	Shirt = Color3.fromRGB(226, 222, 206),
	Stripe = Color3.fromRGB(120, 110, 150),
	Scarf = Color3.fromRGB(244, 242, 236),
	Pants = Color3.fromRGB(56, 50, 46),
	Boot = Color3.fromRGB(40, 32, 26),
}

local function dress(model)
	local function add(partName, name, size, offset, color, material, shape)
		local base = model:FindFirstChild(partName)
		if not base then
			return nil
		end
		local p = Instance.new("Part")
		p.Name = "SW" .. name
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		if shape then
			p.Shape = shape
		end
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
	-- The bowler hat (with the blade in its brim), the hair under it.
	add("Head", "HatCrown", Vector3.new(1.05, 0.62, 1.05), CFrame.new(0, 0.82, 0), C.Hat, Enum.Material.Fabric, Enum.PartType.Ball)
	add("Head", "HatBrim", Vector3.new(1.75, 0.1, 1.75), CFrame.new(0, 0.56, 0), C.Hat, Enum.Material.Fabric)
	add("Head", "HatBand", Vector3.new(1.08, 0.14, 1.08), CFrame.new(0, 0.66, 0), C.HatBand, Enum.Material.Fabric)
	add("Head", "HatBlade", Vector3.new(1.8, 0.03, 0.12), CFrame.new(0, 0.6, -0.84), C.Blade, Enum.Material.Metal)
	add("Head", "Hair", Vector3.new(1.24, 0.5, 0.4), CFrame.new(0, 0.2, 0.5), C.Hair, Enum.Material.Fabric)
	-- The scar across his face.
	add("Head", "Scar", Vector3.new(0.06, 0.7, 0.04), CFrame.new(-0.18, 0.05, -0.61) * CFrame.Angles(0, 0, 0.6), C.Scar)
	-- Striped shirt, open vest, white scarf.
	add("UpperTorso", "Shirt", Vector3.new(2.04, 1.62, 1.04), CFrame.new(), C.Shirt)
	for k = -2, 2 do
		add("UpperTorso", "Stripe", Vector3.new(0.08, 1.6, 1.06), CFrame.new(k * 0.3, 0, 0), C.Stripe)
	end
	add("UpperTorso", "VestL", Vector3.new(0.7, 1.64, 1.08), CFrame.new(-0.68, 0, 0), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "VestR", Vector3.new(0.7, 1.64, 1.08), CFrame.new(0.68, 0, 0), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "VestBack", Vector3.new(2.06, 1.64, 0.2), CFrame.new(0, 0, 0.45), C.Vest, Enum.Material.Leather)
	add("UpperTorso", "Scarf", Vector3.new(1.3, 0.34, 1.2), CFrame.new(0, 0.78, 0), C.Scarf, Enum.Material.Fabric)
	add("UpperTorso", "ScarfTail", Vector3.new(0.34, 0.8, 0.08), CFrame.new(0.3, 0.3, -0.56), C.Scarf, Enum.Material.Fabric)
	for _, n in ipairs({ "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = model:FindFirstChild(n)
		if leg then
			add(n, "Pants" .. n, leg.Size + Vector3.new(0.05, 0.02, 0.05), CFrame.new(), C.Pants, Enum.Material.Fabric)
		end
	end
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = model:FindFirstChild(n)
		if foot then
			add(n, "Boot" .. n, foot.Size + Vector3.new(0.08, 0.14, 0.12), CFrame.new(0, 0.05, -0.03), C.Boot, Enum.Material.Leather)
		end
	end
	for _, side in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" }) do
		local arm = model:FindFirstChild(side)
		if arm then
			add(side, "Sleeve" .. side, arm.Size + Vector3.new(0.05, 0.02, 0.05), CFrame.new(), C.Shirt, Enum.Material.Fabric)
		end
	end
end
QuestService.dress = dress

-- Where he stands: by the bounty board (or the map's spawn, or the origin).
local function standSpot()
	local board = workspace:FindFirstChild("BountyBoard", true)
	if board and board:IsA("Model") then
		local cf = board:GetPivot()
		return cf * CFrame.new(-9, 0, -4) * CFrame.Angles(0, math.rad(20), 0)
	end
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		return spawn.CFrame * CFrame.new(10, 2, 0)
	end
	return CFrame.new(cfg.FallbackPosition or Vector3.new(12, 3, 12))
end

-- Turn him on the spot (yaw only) to look at a point, smoothly. Each new turn
-- cancels the one before. He's anchored, so this moves the whole model.
local turnToken = 0
local function turnTo(model, cf, seconds)
	turnToken = turnToken + 1
	local token = turnToken
	local from = model:GetPivot()
	task.spawn(function()
		local t0 = os.clock()
		while token == turnToken and model.Parent do
			local a = math.clamp((os.clock() - t0) / seconds, 0, 1)
			local e = a * a * (3 - 2 * a)
			model:PivotTo(from:Lerp(cf, e))
			if a >= 1 then
				break
			end
			task.wait()
		end
	end)
	return token
end

local function faceTowards(model, position)
	local from = model:GetPivot()
	local flat = Vector3.new(position.X, from.Position.Y, position.Z)
	if (flat - from.Position).Magnitude < 0.1 then
		return nil
	end
	return turnTo(model, CFrame.lookAt(from.Position, flat), 0.3)
end
QuestService.faceTowards = faceTowards

local function spawnSpeedwagon()
	if npc and npc.Parent then
		return npc
	end
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = C.Skin, C.Skin, C.Skin
	desc.TorsoColor, desc.LeftLegColor, desc.RightLegColor = C.Shirt, C.Pants, C.Pants
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[QuestService] couldn't make Speedwagon: " .. tostring(model))
		return nil
	end
	model.Name = "Speedwagon"
	local hum = model:FindFirstChildOfClass("Humanoid")
	hum.DisplayName = "ROBERT E. O. SPEEDWAGON"
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	hum.NameDisplayDistance = 60
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.WalkSpeed = 0
	model:SetAttribute("NPC", true)
	model:SetAttribute("IFrames", true) -- (nobody can hurt him)
	model:SetAttribute("NoBounty", true)
	model:SetAttribute("QuestGiver", "Speedwagon")
	local root = model:FindFirstChild("HumanoidRootPart")
	local spot = standSpot()
	model:PivotTo(spot + Vector3.new(0, 3, 0))
	if root then
		root.Anchored = true
	end
	dress(model)
	local home -- (his resting pivot, set once he's on the ground)
	-- Stand him on the actual ground (the board's pivot can be up in the air):
	-- find the floor under the spot and put the bottom of his boots on it.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, workspace:FindFirstChild("BountyBoard", true) }
	local hit = workspace:Raycast(spot.Position + Vector3.new(0, 8, 0), Vector3.new(0, -80, 0), params)
	if hit then
		local box, size = model:GetBoundingBox()
		local bottom = box.Position.Y - size.Y / 2
		model:PivotTo(model:GetPivot() + Vector3.new(0, hit.Position.Y - bottom, 0))
	end
	home = model:GetPivot()
	-- A quest marker over his head (a gold "!", or "?" when you've done it).
	local head = model:FindFirstChild("Head")
	if head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "QuestMarker"
		bb.Size = UDim2.fromOffset(60, 60)
		bb.StudsOffset = Vector3.new(0, 3.4, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 140
		local t = Instance.new("TextLabel")
		t.Name = "Mark"
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.Bangers
		t.TextScaled = true
		t.Text = "!"
		t.TextColor3 = Color3.fromRGB(255, 205, 90)
		t.TextStrokeTransparency = 0
		t.Parent = bb
		bb.Parent = head
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "TalkPrompt"
		prompt.ActionText = "Talk"
		prompt.ObjectText = "Speedwagon"
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = root or head
		prompt.Triggered:Connect(function(player)
			-- Turn to look at whoever's talking to him, then back to his
			-- spot by the board after a while if nobody else does.
			local char = player.Character
			local theirs = char and char:FindFirstChild("HumanoidRootPart")
			if theirs then
				local token = faceTowards(model, theirs.Position)
				if token then
					task.delay(cfg.FaceBackAfter or 10, function()
						if token == turnToken and model.Parent then
							turnTo(model, home, 0.6)
						end
					end)
				end
			end
			sync(player, "Open")
		end)
	end
	model.Parent = workspace
	CollectionService:AddTag(model, "QuestGiver")
	npc = model
	return model
end
QuestService.spawnSpeedwagon = spawnSpeedwagon

local started = false
function QuestService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	Remote = Net.get("Quest")
	Remote.OnServerEvent:Connect(function(player, action)
		if action == "Accept" then
			accept(player)
		elseif action == "TurnIn" then
			turnIn(player)
		elseif action == "Refresh" then
			sync(player)
		end
	end)
	-- (Wait for the map and the bounty board to be built first.)
	task.delay(cfg.SpawnDelay or 4, function()
		spawnSpeedwagon()
	end)
	local function onPlayer(player)
		task.delay(4, function()
			if player.Parent then
				sync(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
end

return QuestService
```
