---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# RaidUI

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `RaidUI` (capitals matter) |

**What it does:** BOSS RAIDS, on screen (server: RaidService, remote "Raid"). WHICH RAID: a card per raid at the top of the board (DIO'S MANSION, THE PRESIDENT'S TRAIN); the leader picks, everyone sees it. The train raid tints your screen to a sunset while you're in it. a RAID button at the top right (under OUTFITS and VFX) THE RAID BOARD: YOUR PARTY (everyone in it, the leader crowned, X to kick for the leader) and IN THE LOBBY (everyone else in the server with INVITE). The leader starts it: GO ALONE, or START RAID · n PLAYERS. LEAVE PARTY. It says if the Mansion is busy. an invite card: "<name> invited you to raid DIO's Mansion" with ACCEPT / DECLINE (it goes away after a while) THE TEAM POSE (START RAID): nobody is sent anywhere yet. The whole party is shown posed together, like the crusaders: the back row standing, the front row sitting on desert rocks, a blue sky behind (their real characters, copied into a 3D view). Going alone, JONATHAN JOESTAR stands with you. CHANGE FIGHTER tucks it away so you can pick someone else (the pose updates for everyone). The leader presses START -> a countdown -> characters lock and the party goes to the raid's own mansion. BACK returns to the board. the LINEUP: the party stood in two rows in the mansion's court (the front row kneeling), shot from low in front, like the crusaders at the end of their journey (TuskConfig.Cutscenes.RaidLineup) in the raid: VAMPIRE DIO's health bar at the top (phase pips), the party down the left with their health DIO's death (the victory cutscene): he screams, the sun breaks through the hall, and he crumbles into dust ("IT'S OVER, DIO!") the end: the lineup again in the hall, an "Achievement Made! / The End?" toast, and the reward; or "THE RAID FAILED"

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **RaidUI**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	RaidUI  (StarterPlayerScripts.SpinClient.UI.RaidUI)

	BOSS RAIDS, on screen (server: RaidService, remote "Raid").
	  * WHICH RAID: a card per raid at the top of the board (DIO'S MANSION,
	    THE PRESIDENT'S TRAIN); the leader picks, everyone sees it. The
	    train raid tints your screen to a sunset while you're in it.
	  * a RAID button at the top right (under OUTFITS and VFX)
	  * THE RAID BOARD: YOUR PARTY (everyone in it, the leader crowned, X to
	    kick for the leader) and IN THE LOBBY (everyone else in the server
	    with INVITE). The leader starts it: GO ALONE, or START RAID · n
	    PLAYERS. LEAVE PARTY. It says if the Mansion is busy.
	  * an invite card: "<name> invited you to raid DIO's Mansion" with
	    ACCEPT / DECLINE (it goes away after a while)
	  * THE TEAM POSE (START RAID): nobody is sent anywhere yet. The whole
	    party is shown posed together, like the crusaders: the back row
	    standing, the front row sitting on desert rocks, a blue sky behind
	    (their real characters, copied into a 3D view). Going alone, JONATHAN
	    JOESTAR stands with you. CHANGE FIGHTER tucks it away so you can
	    pick someone else (the pose updates for everyone). The leader presses
	    START -> a countdown -> characters lock and the party goes to the
	    raid's own mansion. BACK returns to the board.
	  * the LINEUP: the party stood in two rows in the mansion's court (the
	    front row kneeling), shot from low in front, like the crusaders at
	    the end of their journey (TuskConfig.Cutscenes.RaidLineup)
	  * in the raid: VAMPIRE DIO's health bar at the top (phase pips), the
	    party down the left with their health
	  * DIO's death (the victory cutscene): he screams, the sun breaks
	    through the hall, and he crumbles into dust ("IT'S OVER, DIO!")
	  * the end: the lineup again in the hall, an "Achievement Made! /
	    The End?" toast, and the reward; or "THE RAID FAILED"
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local UITheme = require(script.Parent.UITheme)
local Cinematic = require(script.Parent.Parent.Cinematic)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)

local RaidUI = {}
local C = UITheme.C
local F = UITheme.Font
local player = Players.LocalPlayer
local RED = Color3.fromRGB(176, 30, 40)
local GOLDEN = Color3.fromRGB(255, 205, 90)

local Remote
local gui, openButton, board, partyList, lobbyList, startButton, leaveButton, status, title
local inviteCard, pickBanner, bossBar, bossFill, bossName, bossPips, partyHud, toast
local poseScreen, poseView, poseWorld, poseCam, poseNames, poseStart, poseWait, poseBack, poseCount, poseTab
local poseData, poseCountEnds, poseClock
local lobby -- the last "Lobby" state
local raidTabs, poseSub
local currentRaid = "Dio" -- (the raid under way, for titles)

-- The raids (TuskConfig.Raid.List) and one by id.
local function raidList()
	local list = (TuskConfig.Raid or {}).List
	if type(list) ~= "table" or #list == 0 then
		list = { { Id = "Dio", Name = "DIO'S MANSION", Boss = "VAMPIRE DIO", AllyName = "JONATHAN JOESTAR", Tagline = "VAMPIRE DIO AWAITS", Achievement = "The End?" } }
	end
	return list
end
local function defOf(id)
	for _, d in ipairs(raidList()) do
		if d.Id == id then
			return d
		end
	end
	return raidList()[1]
end
RaidUI.defOf = defOf
local isOpen = false
local pickEnds
local inRaid = false

local function new(class, props, parent)
	return UITheme.new(class, props, parent)
end

local function clear(frame)
	for _, c in ipairs(frame:GetChildren()) do
		if c:IsA("Frame") or c:IsA("TextButton") then
			c:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- The board
---------------------------------------------------------------------------
local function memberRow(parent, order, info, canKick)
	local row = new("Frame", { LayoutOrder = order, BackgroundColor3 = C.PAPER, Size = UDim2.new(1, -6, 0, 34), ZIndex = 42 }, parent)
	UITheme.corner(row, 6)
	UITheme.stroke(row, C.PAPER_DARK, 2)
	local crown = info.Leader and "♛ " or ""
	UITheme.label(row, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -60, 1, -8), Text = crown .. string.upper(info.Name), Font = F.Title, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = info.Leader and C.BURNT or C.INK, ZIndex = 43 })
	if canKick then
		local x = UITheme.button(row, "X", RED, { Position = UDim2.new(1, -36, 0, 4), Size = UDim2.fromOffset(30, 26), ZIndex = 43 })
		x.MouseButton1Click:Connect(function()
			Remote:FireServer("Kick", info.UserId)
		end)
	end
	return row
end

local function lobbyRow(parent, order, p, invited)
	local row = new("Frame", { LayoutOrder = order, BackgroundColor3 = C.WOOD_LIGHT, Size = UDim2.new(1, -6, 0, 34), ZIndex = 42 }, parent)
	UITheme.corner(row, 6)
	UITheme.stroke(row, C.WOOD_EDGE, 2)
	UITheme.label(row, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -110, 1, -8), Text = string.upper(p.DisplayName), Font = F.Title, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.PAPER, ZIndex = 43 })
	if invited then
		UITheme.label(row, { Position = UDim2.new(1, -96, 0, 6), Size = UDim2.fromOffset(88, 22), Text = "INVITED", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 43 })
	else
		local b = UITheme.button(row, "INVITE", C.GREEN, { Position = UDim2.new(1, -96, 0, 4), Size = UDim2.fromOffset(88, 26), ZIndex = 43 })
		b.MouseButton1Click:Connect(function()
			Remote:FireServer("Invite", p.UserId)
		end)
	end
end

local function refresh()
	if not board then
		return
	end
	clear(partyList)
	clear(lobbyList)
	local mine = lobby
	local inParty = {}
	local leader = mine and mine.Leader == player.UserId
	if mine then
		for i, info in ipairs(mine.Members or {}) do
			inParty[info.UserId] = true
			memberRow(partyList, i, info, leader and info.UserId ~= player.UserId and mine.Phase == "Lobby")
		end
	end
	local invited = {}
	for _, id in ipairs(mine and mine.Invited or {}) do
		invited[id] = true
	end
	local k = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not inParty[p.UserId] then
			k = k + 1
			lobbyRow(lobbyList, k, p, invited[p.UserId])
		end
	end
	if k == 0 then
		local row = new("Frame", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 34), ZIndex = 42 }, lobbyList)
		UITheme.label(row, { Size = UDim2.fromScale(1, 1), Text = "NOBODY ELSE IS HERE · GO ALONE?", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 43 })
	end
	local n = mine and #(mine.Members or {}) or 1
	title.Text = "YOUR PARTY (" .. n .. ")"
	local picked = defOf(mine and mine.Raid)
	for id, tab in pairs(raidTabs or {}) do
		local on = id == picked.Id
		tab.Text = (on and "▶ " or "") .. string.upper(defOf(id).Name)
		tab.BackgroundTransparency = on and 0 or 0.45
		tab.AutoButtonColor = leader == true
	end
	startButton.Visible = leader and mine.Phase == "Lobby" and not mine.Busy
	startButton.Text = n <= 1 and "GO ALONE" or ("START RAID · " .. n .. " PLAYERS")
	leaveButton.Visible = mine ~= nil and not mine.InRaid
	if mine and mine.Busy then
		status.Text = "ANOTHER PARTY IS IN A RAID · WAIT FOR THEM TO FINISH"
	elseif mine and (mine.Phase == "Pose" or mine.Phase == "Countdown") then
		status.Text = "THE TEAM IS POSING · THE RAID IS ABOUT TO BEGIN"
	elseif mine and mine.InRaid then
		status.Text = "THE RAID IS UNDER WAY"
	elseif mine and not leader then
		status.Text = "THE LEADER PICKS THE RAID · " .. string.upper(picked.Name)
	else
		status.Text = string.upper(picked.Name) .. " · INVITE ANYONE, OR GO ALONE (" .. tostring(picked.AllyName or "AN ALLY") .. " HELPS)"
	end
end

local function setOpen(v)
	isOpen = v
	board.Visible = v
	if v then
		Remote:FireServer("Create")
		refresh()
		UITheme.pop(board)
	end
end

local function buildBoard()
	board = new("Frame", { Name = "RaidBoard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(600, 500), Visible = false, ZIndex = 40 }, gui)
	UITheme.wood(board, { Planks = 6, Border = 6, Radius = 10, Nails = true })
	UITheme.sign(board, "BOSS RAIDS", "PICK A RAID · GATHER A PARTY", { Position = UDim2.new(0.5, 0, 0, -18), Size = UDim2.fromOffset(380, 52), ZIndex = 44 })
	-- WHICH RAID: one card per raid; the leader picks.
	raidTabs = {}
	local list = raidList()
	for i, d in ipairs(list) do
		local w = 1 / #list
		local tab = UITheme.button(board, string.upper(d.Name), d.Color or RED, { Position = UDim2.new(w * (i - 1), i == 1 and 18 or 6, 0, 46), Size = UDim2.new(w, i == 1 and -24 or -24, 0, 56), ZIndex = 42 })
		tab.Name = "Raid_" .. d.Id
		UITheme.label(tab, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, -10, 0, 16), Text = string.upper(tostring(d.Boss)) .. " · $" .. tostring(d.Reward or 400), Font = F.Body, TextColor3 = d.Accent or GOLDEN, TextScaled = true, ZIndex = 43 })
		tab.MouseButton1Click:Connect(function()
			Remote:FireServer("Raid", d.Id)
		end)
		raidTabs[d.Id] = tab
	end
	local close = UITheme.button(board, "X", RED, { Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(32, 32), ZIndex = 44 })
	close.MouseButton1Click:Connect(function()
		setOpen(false)
	end)
	title = UITheme.label(board, { Position = UDim2.fromOffset(18, 112), Size = UDim2.new(0.5, -26, 0, 26), Text = "YOUR PARTY", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	UITheme.label(board, { Position = UDim2.new(0.5, 8, 0, 112), Size = UDim2.new(0.5, -26, 0, 26), Text = "IN THE LOBBY", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	local function column(x)
		local f = new("ScrollingFrame", { BackgroundColor3 = C.WOOD_DARK, BackgroundTransparency = 0.3, Position = UDim2.new(x, x == 0 and 18 or 8, 0, 142), Size = UDim2.new(0.5, -26, 1, -236), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BorderSizePixel = 0, ZIndex = 41 }, board)
		UITheme.corner(f, 6)
		new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, f)
		new("UIPadding", { PaddingTop = UDim.new(0, 5) }, f)
		return f
	end
	partyList = column(0)
	lobbyList = column(0.5)
	status = UITheme.label(board, { Position = UDim2.new(0, 18, 1, -90), Size = UDim2.new(1, -36, 0, 22), Text = "", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 42 })
	startButton = UITheme.button(board, "GO ALONE", RED, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -16), Size = UDim2.new(0.6, -24, 0, 48), ZIndex = 42 })
	startButton.MouseButton1Click:Connect(function()
		Remote:FireServer("Start")
	end)
	leaveButton = UITheme.button(board, "LEAVE PARTY", C.STEEL, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -16), Size = UDim2.new(0.4, -24, 0, 48), ZIndex = 42 })
	leaveButton.MouseButton1Click:Connect(function()
		Remote:FireServer("Leave")
		lobby = nil
		refresh()
	end)
end

---------------------------------------------------------------------------
-- Invite card, pick countdown, raid HUD, achievement toast
---------------------------------------------------------------------------
local function showInvite(data)
	if inviteCard then
		inviteCard:Destroy()
	end
	inviteCard = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -190), Size = UDim2.fromOffset(420, 120), ZIndex = 50 }, gui)
	UITheme.wood(inviteCard, { Planks = 3, Border = 5 })
	UITheme.label(inviteCard, { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 30), Text = string.upper(tostring(data.FromName)) .. " INVITED YOU", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 51 })
	UITheme.label(inviteCard, { Position = UDim2.fromOffset(14, 40), Size = UDim2.new(1, -28, 0, 20), Text = "BOSS RAID · " .. string.upper(defOf(data.Raid).Name) .. " · " .. tostring(data.Count or 1) .. " IN THE PARTY", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 51 })
	local yes = UITheme.button(inviteCard, "ACCEPT", C.GREEN, { Position = UDim2.new(0, 14, 1, -48), Size = UDim2.new(0.5, -20, 0, 38), ZIndex = 51 })
	local no = UITheme.button(inviteCard, "DECLINE", RED, { Position = UDim2.new(0.5, 6, 1, -48), Size = UDim2.new(0.5, -20, 0, 38), ZIndex = 51 })
	local card = inviteCard
	yes.MouseButton1Click:Connect(function()
		Remote:FireServer("Accept", data.From)
		card:Destroy()
		setOpen(true)
	end)
	no.MouseButton1Click:Connect(function()
		Remote:FireServer("Decline", data.From)
		card:Destroy()
	end)
	UITheme.pop(card)
	task.delay(data.Timeout or 30, function()
		if card.Parent then
			card:Destroy()
		end
	end)
end

local function achievement(top, line)
	if toast then
		toast:Destroy()
	end
	toast = new("Frame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(330, 64), BackgroundColor3 = Color3.fromRGB(33, 33, 33), BackgroundTransparency = 0.05, ZIndex = 60 }, gui)
	UITheme.stroke(toast, Color3.fromRGB(85, 85, 85), 3)
	local icon = new("Frame", { Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Color3.fromRGB(60, 60, 60), ZIndex = 61 }, toast)
	UITheme.label(icon, { Size = UDim2.fromScale(1, 1), Text = "★", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 62 })
	UITheme.label(toast, { Position = UDim2.fromOffset(60, 8), Size = UDim2.new(1, -70, 0, 24), Text = top, Font = Enum.Font.Arcade, TextColor3 = Color3.fromRGB(255, 255, 85), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61 })
	UITheme.label(toast, { Position = UDim2.fromOffset(60, 32), Size = UDim2.new(1, -70, 0, 24), Text = line, Font = Enum.Font.Arcade, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61 })
	local t = toast
	t.Position = UDim2.fromOffset(16, -80)
	t:TweenPosition(UDim2.fromOffset(16, 16), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.4, true)
	task.delay(6, function()
		if t.Parent then
			t:TweenPosition(UDim2.fromOffset(16, -80), Enum.EasingDirection.In, Enum.EasingStyle.Quad, 0.4, true)
			task.delay(0.5, function()
				t:Destroy()
			end)
		end
	end)
end
RaidUI.achievement = achievement

local function buildHud()
	pickBanner = UITheme.label(gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.fromOffset(620, 54), Text = "", Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.1, Visible = false, ZIndex = 45 })
	bossBar = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.fromOffset(520, 42), BackgroundTransparency = 1, Visible = false, ZIndex = 45 }, gui)
	bossName = UITheme.label(bossBar, { Size = UDim2.new(1, 0, 0, 20), Text = "VAMPIRE DIO", Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.1, ZIndex = 46 })
	local back
	back, bossFill = UITheme.bar(bossBar, RED, { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 16), ZIndex = 46 })
	bossPips = UITheme.label(bossBar, { Position = UDim2.new(1, -90, 0, 0), Size = UDim2.fromOffset(90, 20), Text = "", Font = F.Title, TextColor3 = C.PAPER, ZIndex = 46 })
	partyHud = new("Frame", { Position = UDim2.new(0, 12, 0.5, -60), Size = UDim2.fromOffset(170, 240), BackgroundTransparency = 1, Visible = false, ZIndex = 45 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, partyHud)
end

local function rebuildPartyHud(names)
	for _, c in ipairs(partyHud:GetChildren()) do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for i, info in ipairs(names or {}) do
		local row = new("Frame", { Name = tostring(info.UserId), LayoutOrder = i, Size = UDim2.fromOffset(170, 30), BackgroundColor3 = C.WOOD_DARK, BackgroundTransparency = 0.2, ZIndex = 45 }, partyHud)
		UITheme.corner(row, 5)
		UITheme.label(row, { Position = UDim2.fromOffset(6, 1), Size = UDim2.new(1, -12, 0, 15), Text = (info.Leader and "♛ " or "") .. string.upper(info.Name), Font = F.Title, TextColor3 = C.PAPER, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46 })
		local _, fill = UITheme.bar(row, C.GREEN, { Name = "HP", Position = UDim2.fromOffset(6, 17), Size = UDim2.new(1, -12, 0, 9), ZIndex = 46 })
		fill.Name = "Fill"
	end
end

local function stepHud()
	if pickEnds then
		local left = math.max(0, math.ceil(pickEnds - os.clock()))
		pickBanner.Text = "PICK YOUR FIGHTER · " .. left
		if left <= 0 then
			pickEnds = nil
			pickBanner.Visible = false
		end
	end
	if partyHud.Visible then
		for _, row in ipairs(partyHud:GetChildren()) do
			if row:IsA("Frame") then
				local p = Players:GetPlayerByUserId(tonumber(row.Name) or 0)
				local hum = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				local frac = hum and math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1) or 0
				local bar = row:FindFirstChild("HP", true)
				local fill = bar and bar:FindFirstChild("Fill", true)
				if fill then
					fill.Size = UDim2.fromScale(frac, 1)
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- The lineup shots
---------------------------------------------------------------------------
local function lineup(data, victory)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.RaidLineup == false or not data.Center then
		return
	end
	local center = data.Center
	local facing = data.Facing or Vector3.new(0, 0, 1)
	local time = victory and 6 or (data.Time or 4)
	-- The front row kneels.
	local kneeling = {}
	for _, m in ipairs(data.Members or {}) do
		local p = Players:GetPlayerByUserId(m.UserId)
		local c = p and p.Character
		if c and m.Row == "Front" then
			pcall(TuskAnimation.hold, c, "GyroKneel")
			table.insert(kneeling, c)
		end
	end
	task.delay(time, function()
		for _, c in ipairs(kneeling) do
			pcall(TuskAnimation.stopHold, c, "GyroKneel")
		end
	end)
	local names = {}
	for _, n in ipairs(data.Names or {}) do
		table.insert(names, string.upper(n.Name))
	end
	local mid = center + Vector3.new(0, 3, -2)
	local out = facing.Unit
	local side = Vector3.new(out.Z, 0, -out.X)
	Cutscenes.play({
		-- Low and wide in front of them, pushing in.
		{ From = CFrame.lookAt(mid + out * 22 + Vector3.new(0, -1.2, 0), mid + Vector3.new(0, 2.2, 0)), To = CFrame.lookAt(mid + out * 15 + Vector3.new(0, -0.8, 0), mid + Vector3.new(0, 2, 0)), Time = time * 0.55, FOV = { 58, 52 },
			Title = victory and (data.Raid == "Valentine" and "DIRTY DEEDS DONE DIRT CHEAP" or "THE END?") or string.upper(tostring(data.RaidName or defOf(data.Raid).Name)), Subtitle = table.concat(names, " · "), Color = victory and Color3.new(1, 1, 1) or GOLDEN },
		-- Across their faces.
		{ From = CFrame.lookAt(mid + out * 9 + side * 7 + Vector3.new(0, 0.6, 0), mid + side * 2 + Vector3.new(0, 1.5, 0)), To = CFrame.lookAt(mid + out * 9 - side * 7 + Vector3.new(0, 0.6, 0), mid - side * 2 + Vector3.new(0, 1.5, 0)), Time = time * 0.45, FOV = { 50, 50 },
			Title = victory and (string.upper(tostring(data.Boss or defOf(data.Raid).Boss)) .. " HAS FALLEN") or (string.upper(tostring(data.Boss or "VAMPIRE DIO")) .. " AWAITS"), Color = victory and GOLDEN or RED },
	}, { Priority = 3, Skippable = true })
end

---------------------------------------------------------------------------
-- The team pose
---------------------------------------------------------------------------
local SAND = Color3.fromRGB(214, 176, 120)
local ROCK = Color3.fromRGB(150, 116, 86)
local MESA = Color3.fromRGB(186, 120, 76)
local BACK_POSES = { "PoseJotaro", "RaidArmsCrossed", "RaidStand", "RaidHip", "PoseDio", "RaidArmsCrossed" }
local FRONT_POSES = { "RaidSit", "GyroKneel", "RaidSitLean", "RaidSit" }

local function scenePart(size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Sand
	if shape then
		p.Shape = shape
	end
	p.Parent = poseWorld
	return p
end

-- A still copy of someone's character for the pose.
local function copyCharacter(character)
	local was = character.Archivable
	character.Archivable = true
	local ok, clone = pcall(function()
		return character:Clone()
	end)
	character.Archivable = was
	if not ok or not clone then
		return nil
	end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ForceField") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
		end
	end
	local hum = clone:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.PlatformStand = true
	end
	return clone
end

-- Jonathan, for a raider going alone (the same look as the server's NPC).
local function jonathanFigure(gyro)
	local desc = Instance.new("HumanoidDescription")
	local skin, top, legs = Color3.fromRGB(234, 196, 160), Color3.fromRGB(30, 38, 70), Color3.fromRGB(34, 32, 44)
	if gyro then
		-- (Gyro, for the President's Train: purple top, cowboy hat.)
		skin, top, legs = Color3.fromRGB(226, 186, 146), Color3.fromRGB(120, 86, 150), Color3.fromRGB(88, 70, 110)
	end
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = skin, skin, skin
	desc.TorsoColor, desc.LeftLegColor, desc.RightLegColor = top, legs, legs
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		return nil
	end
	local head = model:FindFirstChild("Head")
	if head and gyro then
		for _, spec in ipairs({ { Vector3.new(3, 0.2, 3), CFrame.new(0, 0.55, 0) }, { Vector3.new(1.3, 0.8, 1.3), CFrame.new(0, 0.95, 0) } }) do
			local hat = Instance.new("Part")
			hat.Size = spec[1]
			hat.Color = Color3.fromRGB(214, 196, 150)
			hat.Material = Enum.Material.Fabric
			hat.CanCollide = false
			hat.Massless = true
			hat.CFrame = head.CFrame * spec[2]
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = head, hat
			w.Parent = hat
			hat.Parent = model
		end
	elseif head then
		for _, spec in ipairs({ { Vector3.new(1.35, 0.55, 1.3), CFrame.new(0, 0.5, 0.05) }, { Vector3.new(1.3, 1, 0.4), CFrame.new(0, 0.05, 0.55) } }) do
			local hair = Instance.new("Part")
			hair.Size = spec[1]
			hair.Color = Color3.fromRGB(26, 30, 56)
			hair.Material = Enum.Material.Fabric
			hair.CanCollide = false
			hair.Massless = true
			hair.CFrame = head.CFrame * spec[2]
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = head, hair
			w.Parent = hair
			hair.Parent = model
		end
	end
	for _, side in ipairs(gyro and {} or { "Left", "Right" }) do
		local hand = model:FindFirstChild(side .. "Hand")
		if hand then
			hand.Color = Color3.fromRGB(255, 214, 90)
			hand.Material = Enum.Material.Neon
		end
	end
	return model
end

local function placeFigure(model, source, pos, poseName)
	local root = model:FindFirstChild("HumanoidRootPart")
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not root then
		model:Destroy()
		return
	end
	root.Anchored = true
	local height = (hum and hum.HipHeight or 2) + root.Size.Y / 2
	model.Parent = poseWorld
	model:PivotTo(CFrame.lookAt(pos + Vector3.new(0, height, 0), pos + Vector3.new(0, height, 10)))
	pcall(TuskAnimation.poseClone, model, source or model, poseName)
end

local function buildPose(data)
	if not poseWorld then
		return
	end
	poseWorld:ClearAllChildren()
	local members = {}
	for _, m in ipairs(data.Members or {}) do
		table.insert(members, m)
	end
	if data.Solo then
		local gyro = data.Ally == "Gyro"
		table.insert(members, { Jonathan = true, Gyro = gyro, Name = gyro and "Gyro Zeppeli" or "Jonathan Joestar", Row = "Back" })
	end
	-- Two rows: half standing at the back, the rest on rocks in front.
	local n = #members
	local backN = math.ceil(n / 2)
	if data.Solo then
		backN = 2
	end
	local frontN = n - backN
	local spacing = 3.6
	local width = math.max(backN, frontN, 1) * spacing
	local b, f = 0, 0
	local names = {}
	for _, m in ipairs(members) do
		local front = (not data.Solo) and f < frontN and b >= backN
		local pos, poseName
		if front then
			f = f + 1
			pos = Vector3.new((f - (frontN + 1) / 2) * spacing, 0, 4.2)
			poseName = FRONT_POSES[(f - 1) % #FRONT_POSES + 1]
			if poseName ~= "GyroKneel" then
				scenePart(Vector3.new(2.8, 1.6, 2.4), CFrame.new(pos + Vector3.new(0, 0.8, -0.5)) * CFrame.Angles(0, f * 0.7, 0.06), ROCK, Enum.Material.Slate)
			end
		else
			b = b + 1
			pos = Vector3.new((b - (backN + 1) / 2) * spacing, 0, 0)
			poseName = BACK_POSES[(b - 1) % #BACK_POSES + 1]
		end
		if m.Jonathan then
			local j = jonathanFigure(m.Gyro)
			if j then
				placeFigure(j, nil, pos, "RaidArmsCrossed")
			end
		else
			local p = Players:GetPlayerByUserId(m.UserId or 0)
			local c = p and p.Character
			local clone = c and copyCharacter(c)
			if clone then
				placeFigure(clone, c, pos, poseName)
			end
		end
		table.insert(names, (m.Leader and "♛ " or "") .. string.upper(tostring(m.Name)))
	end
	-- The desert: sand, rocks, mesas far off.
	scenePart(Vector3.new(400, 1, 400), CFrame.new(0, -0.5, -80), SAND)
	for k = -4, 4 do
		local h = 12 + (k % 3) * 9
		scenePart(Vector3.new(26 + (k % 2) * 14, h, 18), CFrame.new(k * 38, h / 2 - 1, -120 - (k % 2) * 30), MESA, Enum.Material.Sandstone)
	end
	for k = 1, 10 do
		local x = (k % 2 == 0 and 1 or -1) * (width / 2 + 2 + k * 1.3)
		scenePart(Vector3.new(2 + k % 3, 1.4 + k % 2, 2.2), CFrame.new(x, 0.6, -2 + (k % 4) * 2) * CFrame.Angles(0, k, 0.1), ROCK, Enum.Material.Slate)
	end
	scenePart(Vector3.new(width + 14, 0.4, 14), CFrame.new(0, 0.05, 1.5), Color3.fromRGB(200, 160, 108))
	-- The camera: low in front, looking up a little at them.
	local dist = math.max(15, width * 1.15 + 6)
	poseClock = os.clock()
	poseCam.FieldOfView = 46
	poseCam.CFrame = CFrame.lookAt(Vector3.new(0, 2.6, dist), Vector3.new(0, 3.6, 1))
	poseCam:SetAttribute("Dist", dist)
	poseNames.Text = table.concat(names, "   ·   ")
end

local function showPose(data)
	poseData = data
	setOpen(false)
	poseScreen.Visible = true
	poseTab.Visible = false
	local leader = data.Leader == player.UserId
	local def = defOf(data.Raid)
	if poseSub then
		poseSub.Text = "BOSS RAID · " .. string.upper(def.Name) .. " · " .. string.upper(tostring(def.Tagline or ""))
	end
	-- The sky behind the pose: blue for the Mansion, a sunset for the train.
	local sky = poseScreen:FindFirstChild("Sky")
	if sky then
		if data.Raid == "Valentine" then
			sky.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(226, 110, 50)),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(246, 160, 70)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(252, 214, 140)),
			})
		else
			sky.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 104, 206)),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(118, 178, 236)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 232, 246)),
			})
		end
	end
	poseStart.Visible = leader and not poseCountEnds
	poseBack.Visible = leader and not poseCountEnds
	poseWait.Visible = not leader and not poseCountEnds
	buildPose(data)
end

local function hidePose()
	poseData = nil
	poseCountEnds = nil
	if poseScreen then
		poseScreen.Visible = false
		poseTab.Visible = false
		poseCount.Visible = false
		if poseWorld then
			poseWorld:ClearAllChildren()
		end
	end
end
RaidUI.hidePose = hidePose

local function buildPoseScreen()
	poseScreen = new("Frame", { Name = "TeamPose", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(60, 130, 220), BorderSizePixel = 0, Visible = false, ZIndex = 70 }, gui)
	-- The blue sky: deep at the top, pale at the horizon.
	local grad = Instance.new("UIGradient")
	grad.Name = "Sky"
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 104, 206)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(118, 178, 236)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 232, 246)),
	})
	grad.Parent = poseScreen
	for k = 1, 5 do
		local cloud = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35, BorderSizePixel = 0, Position = UDim2.fromScale(0.05 + k * 0.17, 0.06 + (k % 3) * 0.07), Size = UDim2.fromOffset(120 + (k % 2) * 80, 26), ZIndex = 70 }, poseScreen)
		UITheme.corner(cloud, 13)
	end
	poseView = new("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 140, 130), LightColor = Color3.fromRGB(255, 240, 214), LightDirection = Vector3.new(-0.5, -1, -0.6), ZIndex = 71 }, poseScreen)
	poseWorld = Instance.new("WorldModel")
	poseWorld.Parent = poseView
	poseCam = Instance.new("Camera")
	poseCam.Parent = poseView
	poseView.CurrentCamera = poseCam
	UITheme.label(poseScreen, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(700, 44), Text = "THE PARTY", Font = F.Title, TextSize = 40, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2, ZIndex = 73 })
	poseSub = UITheme.label(poseScreen, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(700, 24), Text = "BOSS RAID · DIO'S MANSION · VAMPIRE DIO AWAITS", Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.2, ZIndex = 73 })
	poseNames = UITheme.label(poseScreen, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -86), Size = UDim2.new(1, -40, 0, 28), Text = "", Font = F.Title, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.1, ZIndex = 73 })
	poseStart = UITheme.button(poseScreen, "START", RED, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(240, 54), ZIndex = 74 })
	poseStart.MouseButton1Click:Connect(function()
		Remote:FireServer("Launch")
	end)
	poseWait = UITheme.label(poseScreen, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(500, 40), Text = "WAITING FOR THE LEADER TO PRESS START", Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.1, ZIndex = 74 })
	poseBack = UITheme.button(poseScreen, "BACK", C.STEEL, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -24), Size = UDim2.fromOffset(130, 44), ZIndex = 74 })
	poseBack.MouseButton1Click:Connect(function()
		Remote:FireServer("Back")
	end)
	local change = UITheme.button(poseScreen, "CHANGE FIGHTER", C.GREEN, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -24), Size = UDim2.fromOffset(190, 44), ZIndex = 74 })
	change.MouseButton1Click:Connect(function()
		-- Tuck it away so the character list can be used; the tab brings it back.
		poseScreen.Visible = false
		poseTab.Visible = true
	end)
	local leave = UITheme.button(poseScreen, "LEAVE PARTY", C.STEEL, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.fromOffset(150, 36), ZIndex = 74 })
	leave.MouseButton1Click:Connect(function()
		Remote:FireServer("Leave")
		lobby = nil
		hidePose()
		refresh()
	end)
	poseCount = UITheme.label(poseScreen, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(300, 160), Text = "3", Font = F.Title, TextSize = 140, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, Visible = false, ZIndex = 75 })
	poseTab = UITheme.button(gui, "TEAM POSE ▸", RED, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 100), Size = UDim2.fromOffset(220, 38), Visible = false, ZIndex = 46 })
	poseTab.MouseButton1Click:Connect(function()
		if poseData then
			showPose(poseData)
		else
			poseTab.Visible = false
		end
	end)
end

local function stepPose()
	if poseScreen and poseScreen.Visible and poseClock then
		-- A slow push-in.
		local dist = poseCam:GetAttribute("Dist") or 16
		local t = math.min(1, (os.clock() - poseClock) / 6)
		local e = 1 - (1 - t) ^ 3
		poseCam.CFrame = CFrame.lookAt(Vector3.new(math.sin(os.clock() * 0.3) * 0.6, 2.6, dist - e * 2.5), Vector3.new(0, 3.6, 1))
	end
	if poseCountEnds then
		local left = math.max(0, math.ceil(poseCountEnds - os.clock()))
		poseCount.Text = tostring(left)
		poseTab.Text = "THE RAID BEGINS IN " .. left
	end
end

---------------------------------------------------------------------------
-- DIO's death: the victory cutscene (before the lineup)
--   1. close and low on his face as he screams, head thrown back, red
--      light flaring: "WRYYYYYYYY—!"
--   2. wide: a shaft of golden sunlight breaks through the hall and hits
--      him; he goes grey and crumbles into ash, piece by piece:
--      "THE SUN RISES" / "VAMPIRE DIO TURNS TO DUST"
--   3. the dust settling where he stood: "IT'S OVER, DIO!"
-- Everything here is on this client only (a copy of DIO; the real one is
-- hidden), so it's the same for everyone and costs the server nothing.
---------------------------------------------------------------------------
local SUN = Color3.fromRGB(255, 226, 140)
local ASH = Color3.fromRGB(120, 112, 108)

local function tween(obj, time, goal, style)
	pcall(function()
		game:GetService("TweenService"):Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end)
end

local function fxPart(props, life)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = workspace
	if life then
		task.delay(life, function()
			p:Destroy()
		end)
	end
	return p
end

local function deathCutscene(data)
	local cc = TuskConfig.Cutscenes or {}
	local boss = data.Boss
	local pos = typeof(data.Position) == "Vector3" and data.Position or nil
	if not pos then
		return
	end
	local total = data.Time or 5
	-- A copy of DIO to pose and crumble; the real one is hidden here.
	local copy
	if typeof(boss) == "Instance" and boss.Parent then
		local was = boss.Archivable
		boss.Archivable = true
		local ok, c = pcall(function()
			return boss:Clone()
		end)
		boss.Archivable = was
		if ok and c then
			copy = c
			for _, d in ipairs(copy:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("BillboardGui") then
					d:Destroy()
				end
			end
			local hum = copy:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			end
			copy.Name = "DioDeath"
			copy.Parent = workspace
			for _, d in ipairs(boss:GetDescendants()) do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = 1
				elseif d:IsA("ParticleEmitter") or d:IsA("PointLight") then
					pcall(function()
						d.Enabled = false
					end)
				end
			end
			-- Head back, arms flung wide: the scream.
			pcall(TuskAnimation.poseClone, copy, boss, "PoseDio")
		end
	end
	local root = copy and copy:FindFirstChild("HumanoidRootPart")
	local head = copy and copy:FindFirstChild("Head")
	local face = head and head.Position or (pos + Vector3.new(0, 4, 0))
	local look = root and root.CFrame.LookVector or Vector3.new(0, 0, 1)
	look = Vector3.new(look.X, 0, look.Z)
	look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, 1)
	local side = Vector3.new(look.Z, 0, -look.X)

	-- 1. The scream: red flare round him.
	local flare = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(face), Color = Color3.fromRGB(255, 30, 40), Transparency = 0.4 }, 1.6)
	tween(flare, 1.5, { Size = Vector3.new(22, 22, 22), Transparency = 1 })

	-- 2. The sun breaks in, and he crumbles.
	local t2 = total * 0.32
	task.delay(t2, function()
		local top = pos + Vector3.new(0, 70, 30)
		local shaft = fxPart({ Size = Vector3.new(1, 1, 1), CFrame = CFrame.lookAt((top + pos) / 2, pos), Color = SUN, Transparency = 0.2 }, total - t2 + 0.5)
		shaft.Size = Vector3.new(0.5, 0.5, (top - pos).Magnitude)
		tween(shaft, 0.5, { Size = Vector3.new(9, 9, (top - pos).Magnitude), Transparency = 0.45 })
		local glow = Instance.new("PointLight")
		glow.Color = SUN
		glow.Range = 40
		glow.Brightness = 4
		glow.Parent = shaft
		local pool = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 2, 2), CFrame = CFrame.new(pos - Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = SUN, Transparency = 0.3 }, total - t2 + 0.5)
		tween(pool, 0.6, { Size = Vector3.new(0.2, 16, 16) })
		if not copy then
			return
		end
		-- He goes grey...
		local pieces = {}
		for _, d in ipairs(copy:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				table.insert(pieces, d)
				tween(d, 0.6, { Color = ASH })
				pcall(function()
					d.Material = Enum.Material.Sand
				end)
			elseif d:IsA("ParticleEmitter") or d:IsA("Light") then
				d:Destroy()
			end
		end
		-- ...then crumbles from the top down, piece by piece.
		table.sort(pieces, function(a, b)
			return a.Position.Y > b.Position.Y
		end)
		for i, piece in ipairs(pieces) do
			task.delay(0.6 + i / #pieces * 1.4, function()
				if not piece.Parent then
					return
				end
				local drop = piece.Position - Vector3.new(math.random() - 0.5, 2 + math.random() * 2, math.random() - 0.5)
				tween(piece, 0.7, { CFrame = CFrame.new(drop) * CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3), Size = piece.Size * 0.3, Transparency = 1 })
				for _ = 1, 2 do
					local ash = fxPart({ Size = Vector3.new(0.3, 0.3, 0.3), CFrame = CFrame.new(piece.Position), Color = ASH, Material = Enum.Material.Sand }, 1.3)
					tween(ash, 1.2, { CFrame = CFrame.new(piece.Position + Vector3.new((math.random() - 0.5) * 4, 3 + math.random() * 3, (math.random() - 0.5) * 4)), Transparency = 1 })
				end
			end)
		end
	end)
	task.delay(total + 0.5, function()
		if copy then
			copy:Destroy()
		end
	end)

	if cc.Enabled == false or cc.RaidVictory == false then
		Cinematic.title("THE SUN RISES", "VAMPIRE DIO TURNS TO DUST", SUN, "IT'S OVER, DIO!", 2.5)
		return
	end
	Cutscenes.play({
		-- Close and low on his face, pushing in.
		{ From = CFrame.lookAt(face + look * 7 - Vector3.new(0, 2, 0), face), To = CFrame.lookAt(face + look * 4.5 - Vector3.new(0, 1.4, 0), face), Time = total * 0.32, FOV = { 50, 42 },
			Title = "WRYYYYYYYY—!", Subtitle = string.upper(tostring(data.Name or "VAMPIRE DIO")), Color = Color3.fromRGB(255, 60, 60) },
		-- Wide from the side as the sunlight hits him.
		{ From = CFrame.lookAt(pos + side * 26 + look * 8 + Vector3.new(0, 6, 0), pos + Vector3.new(0, 3, 0)), To = CFrame.lookAt(pos + side * 20 + look * 10 + Vector3.new(0, 4, 0), pos + Vector3.new(0, 2, 0)), Time = total * 0.46, FOV = { 60, 56 },
			Title = "THE SUN RISES", Subtitle = "VAMPIRE DIO TURNS TO DUST", Color = SUN },
		-- The dust settling.
		{ From = CFrame.lookAt(pos + look * 10 + Vector3.new(0, 3, 0), pos - Vector3.new(0, 1, 0)), To = CFrame.lookAt(pos + look * 8 + Vector3.new(0, 2, 0), pos - Vector3.new(0, 1.5, 0)), Time = total * 0.22, FOV = { 55, 55 },
			Title = "IT'S OVER, DIO!", Color = Color3.new(1, 1, 1) },
	}, { Priority = 3, Skippable = true })
end
RaidUI.deathCutscene = deathCutscene

---------------------------------------------------------------------------
-- THE PRESIDENT'S TRAIN: a sunset (on this client only, while you're in it)
---------------------------------------------------------------------------
local sunsetFX
local function setSunset(on)
	local Lighting = game:GetService("Lighting")
	if on and not sunsetFX then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "RaidSunset"
		cc.TintColor = Color3.fromRGB(255, 214, 170)
		cc.Saturation = 0.15
		cc.Contrast = 0.05
		cc.Parent = Lighting
		local bloom = Instance.new("BloomEffect")
		bloom.Name = "RaidSunsetBloom"
		bloom.Intensity = 0.5
		bloom.Size = 30
		bloom.Threshold = 1.2
		bloom.Parent = Lighting
		sunsetFX = { cc, bloom }
	elseif not on and sunsetFX then
		for _, fx in ipairs(sunsetFX) do
			fx:Destroy()
		end
		sunsetFX = nil
	end
end
RaidUI.setSunset = setSunset

-- FUNNY VALENTINE's death (before the lineup):
--   1. close on his face: "MY... LOVE TRAIN..."
--   2. a huge Stars and Stripes drops over him; when it lifts, he's gone,
--      pulled into another world: "THE PRESIDENT HAS FALLEN"
--   3. wide on the train at sunset: "THE CORPSE IS FREE"
local function valentineDeath(data)
	local boss = data.Boss
	local pos = typeof(data.Position) == "Vector3" and data.Position or nil
	if not pos then
		return
	end
	local total = data.Time or 5
	local root = typeof(boss) == "Instance" and boss:FindFirstChild("HumanoidRootPart")
	local head = typeof(boss) == "Instance" and boss:FindFirstChild("Head")
	local face = head and head.Position or (pos + Vector3.new(0, 1.5, 0))
	local look = root and root.CFrame.LookVector or Vector3.new(0, 0, 1)
	look = Vector3.new(look.X, 0, look.Z)
	look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, 1)
	local side = Vector3.new(look.Z, 0, -look.X)
	local RED_ = Color3.fromRGB(196, 32, 44)
	local WHITE_ = Color3.fromRGB(244, 244, 240)
	local BLUE_ = Color3.fromRGB(34, 56, 132)
	-- 2. The flag falls over him, and he's gone.
	local t2 = total * 0.3
	task.delay(t2, function()
		local stripes = {}
		local base = CFrame.lookAt(pos + Vector3.new(0, 14, 0), pos + Vector3.new(0, 14, 0) + look)
		for k = 0, 6 do
			table.insert(stripes, fxPart({ Size = Vector3.new(9, 1.1, 0.15), CFrame = base * CFrame.new(0, -k * 1.1, 0), Color = k % 2 == 0 and RED_ or WHITE_, Material = Enum.Material.Fabric }, total - t2 + 0.3))
		end
		table.insert(stripes, fxPart({ Size = Vector3.new(4, 4.4, 0.2), CFrame = base * CFrame.new(-2.5, -1.6, -0.05), Color = BLUE_, Material = Enum.Material.Fabric }, total - t2 + 0.3))
		for _, sp in ipairs(stripes) do
			tween(sp, 0.7, { CFrame = sp.CFrame - Vector3.new(0, 11, 0) }, Enum.EasingStyle.Bounce)
		end
		-- Under the flag, he fades out of this world.
		task.delay(0.8, function()
			if typeof(boss) == "Instance" then
				for _, d in ipairs(boss:GetDescendants()) do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = 1
					end
				end
			end
			local motes = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(pos), Color = Color3.fromRGB(120, 170, 255), Transparency = 0.3 }, 1.2)
			tween(motes, 1.1, { Size = Vector3.new(14, 14, 14), Transparency = 1 })
		end)
		task.delay(1.6, function()
			for _, sp in ipairs(stripes) do
				if sp.Parent then
					tween(sp, 0.8, { CFrame = sp.CFrame + Vector3.new(0, 30, 0), Transparency = 1 })
				end
			end
		end)
	end)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.RaidVictory == false then
		Cinematic.title("THE PRESIDENT HAS FALLEN", "FUNNY VALENTINE", Color3.fromRGB(255, 170, 70), "THE CORPSE IS FREE", 2.5)
		return
	end
	local trainView = pos + look * 30 + side * 22 + Vector3.new(0, 10, 0)
	Cutscenes.play({
		{ From = CFrame.lookAt(face + look * 6 - Vector3.new(0, 1.2, 0), face), To = CFrame.lookAt(face + look * 4 - Vector3.new(0, 0.8, 0), face), Time = total * 0.3, FOV = { 50, 44 },
			Title = "MY... LOVE TRAIN...", Subtitle = string.upper(tostring(data.Name or "FUNNY VALENTINE")), Color = Color3.fromRGB(255, 214, 110) },
		{ From = CFrame.lookAt(pos + side * 18 + look * 10 + Vector3.new(0, 6, 0), pos + Vector3.new(0, 3, 0)), To = CFrame.lookAt(pos + side * 14 + look * 12 + Vector3.new(0, 5, 0), pos + Vector3.new(0, 2, 0)), Time = total * 0.45, FOV = { 58, 54 },
			Title = "THE PRESIDENT HAS FALLEN", Subtitle = "PULLED INTO ANOTHER WORLD", Color = Color3.fromRGB(240, 120, 190) },
		{ From = CFrame.lookAt(trainView, pos - look * 60), To = CFrame.lookAt(trainView + Vector3.new(0, 4, 0), pos - look * 80), Time = total * 0.25, FOV = { 62, 62 },
			Title = "THE CORPSE IS FREE", Color = Color3.fromRGB(255, 170, 70) },
	}, { Priority = 3, Skippable = true })
end
RaidUI.valentineDeath = valentineDeath

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local function onEvent(kind, data)
	data = typeof(data) == "table" and data or {}
	if kind == "Lobby" then
		lobby = data
		refresh()
		if data.Phase == "Lobby" and poseData then
			hidePose() -- (the leader went BACK to the board)
			setOpen(true)
		end
		if data.InRaid and not inRaid then
			inRaid = true
		end
	elseif kind == "Closed" then
		lobby = nil
		hidePose()
		refresh()
	elseif kind == "Invite" then
		showInvite(data)
	elseif kind == "Pick" then
		setOpen(false)
		pickEnds = os.clock() + (data.Time or 10)
		pickBanner.Visible = true
		Cinematic.title("THE RAID IS ABOUT TO BEGIN", "PICK YOUR FIGHTER", GOLDEN, "OPEN THE CHARACTER LIST · YOU CAN'T SWITCH ONCE IT STARTS", 2)
	elseif kind == "Pose" then
		poseCountEnds = nil
		poseCount.Visible = false
		if poseScreen.Visible or not poseTab.Visible then
			showPose(data)
		else
			poseData = data -- (tucked away: the tab brings back the new pose)
		end
	elseif kind == "Countdown" then
		poseCountEnds = os.clock() + (data.Time or 3)
		poseCount.Visible = true
		poseStart.Visible = false
		poseBack.Visible = false
		poseWait.Visible = false
		if poseData and not poseScreen.Visible and not poseTab.Visible then
			showPose(poseData)
		end
		Cinematic.title("THE RAID IS ABOUT TO BEGIN", "TO " .. string.upper(defOf(poseData and poseData.Raid).Name), GOLDEN, "CHARACTERS LOCK WHEN THE COUNT ENDS", 1.6)
	elseif kind == "Lineup" then
		currentRaid = data.Raid or "Dio"
		setSunset(currentRaid == "Valentine")
		hidePose()
		pickEnds = nil
		pickBanner.Visible = false
		inRaid = true
		rebuildPartyHud(data.Names)
		if data.Ally then
			local row = new("Frame", { Name = "Ally", LayoutOrder = 99, Size = UDim2.fromOffset(170, 30), BackgroundColor3 = Color3.fromRGB(30, 38, 70), BackgroundTransparency = 0.15, ZIndex = 45 }, partyHud)
			UITheme.corner(row, 5)
			UITheme.label(row, { Position = UDim2.fromOffset(6, 1), Size = UDim2.new(1, -12, 0, 15), Text = "✦ " .. tostring(data.Ally), Font = F.Title, TextColor3 = Color3.fromRGB(255, 214, 90), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46 })
			local _, fill = UITheme.bar(row, Color3.fromRGB(255, 200, 70), { Name = "AllyHP", Position = UDim2.fromOffset(6, 17), Size = UDim2.new(1, -12, 0, 9), ZIndex = 46 })
			fill.Name = "AllyFill"
		end
		partyHud.Visible = true
		lineup(data, false)
	elseif kind == "Started" then
		bossBar.Visible = true
		bossName.Text = tostring(data.Boss or "VAMPIRE DIO")
		bossFill.Size = UDim2.fromScale(1, 1)
		Cinematic.title("THE RAID HAS BEGUN", tostring(data.Boss or "VAMPIRE DIO"), RED, data.Ally and (tostring(data.Ally) .. " FIGHTS BY YOUR SIDE") or "TAKE HIM DOWN BEFORE TIME RUNS OUT", 2)
	elseif kind == "Boss" then
		bossBar.Visible = true
		bossFill.Size = UDim2.fromScale(math.clamp((data.Health or 0) / math.max(1, data.MaxHealth or 1), 0, 1), 1)
		bossPips.Text = string.rep("◆", data.Phase or 1) .. string.rep("◇", 3 - (data.Phase or 1))
		local allyFill = partyHud:FindFirstChild("AllyFill", true)
		if allyFill and typeof(data.Ally) == "table" then
			allyFill.Size = UDim2.fromScale(math.clamp((data.Ally.Health or 0) / math.max(1, data.Ally.MaxHealth or 1), 0, 1), 1)
		end
	elseif kind == "Minions" then
		if data.Raid == "Valentine" then
			Cinematic.title("ANOTHER WORLD OPENS", "PARALLEL SOLDIERS", Color3.fromRGB(150, 190, 255), tostring(data.Count or 0) .. " STEP THROUGH FROM ANOTHER WORLD", 1.6)
		else
			Cinematic.title("THE GRAVES OPEN", "ZOMBIES RISE", Color3.fromRGB(140, 200, 120), tostring(data.Count or 0) .. " OF DIO'S ZOMBIES", 1.6)
		end
	elseif kind == "Out" then
		setSunset(false)
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		Cinematic.title("YOU'RE DOWN", "OUT OF THE RAID", RED, "YOUR PARTY FIGHTS ON", 2)
	elseif kind == "BossDown" then
		bossBar.Visible = false
		if data.Raid == "Valentine" then
			valentineDeath(data)
		else
			deathCutscene(data)
		end
	elseif kind == "Victory" then
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		lineup(data, true)
		local def = defOf(data.Raid)
		achievement("Achievement Made!", tostring(data.Achievement or def.Achievement or "The End?"))
		task.delay(6.2, function()
			Cinematic.title(string.upper(def.Name), "RAID CLEARED", GOLDEN, "+$" .. tostring(data.Reward or 0) .. " TO EVERYONE IN THE PARTY", 2.6)
		end)
		task.delay(8, function()
			setSunset(false)
		end)
	elseif kind == "Failed" then
		hidePose()
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		pickEnds = nil
		pickBanner.Visible = false
		Cinematic.title(string.upper(defOf(currentRaid).Name), "THE RAID FAILED", RED, tostring(data.Reason or ""), 2.6)
		task.delay(3, function()
			setSunset(false)
		end)
	end
end

function RaidUI.init()
	if (TuskConfig.Raid or {}).Enabled == false then
		return
	end
	Remote = Net.get("Raid")
	gui = new("ScreenGui", { Name = "SpinRaid", ResetOnSpawn = false, DisplayOrder = 10 }, player:WaitForChild("PlayerGui"))
	-- Top right, under OUTFITS and VFX.
	openButton = UITheme.button(gui, "RAID", RED, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 84), Size = UDim2.fromOffset(130, 30), ZIndex = 30 })
	openButton.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)
	buildBoard()
	buildHud()
	buildPoseScreen()
	Remote.OnClientEvent:Connect(onEvent)
	Players.PlayerAdded:Connect(function()
		if isOpen then
			refresh()
		end
	end)
	Players.PlayerRemoving:Connect(function()
		task.defer(function()
			if isOpen then
				refresh()
			end
		end)
	end)
	RunService.RenderStepped:Connect(function()
		stepHud()
		stepPose()
	end)
end

return RaidUI
```
