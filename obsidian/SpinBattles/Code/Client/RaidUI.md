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

**What it does:** BOSS RAID: DIO'S MANSION, on screen (server: RaidService, remote "Raid"). a RAID button at the top right (under OUTFITS and VFX) THE RAID BOARD: YOUR PARTY (everyone in it, the leader crowned, X to kick for the leader) and IN THE LOBBY (everyone else in the server with INVITE). The leader starts it: GO ALONE, or START RAID · n PLAYERS. LEAVE PARTY. It says if the Mansion is busy. an invite card: "<name> invited you to raid DIO's Mansion" with ACCEPT / DECLINE (it goes away after a while) PICK YOUR FIGHTER · 10: a countdown before characters are locked the LINEUP: the party stood in two rows in the Mansion's court (the front row kneeling), shot from low in front, like the crusaders at the end of their journey (TuskConfig.Cutscenes.RaidLineup) in the raid: VAMPIRE DIO's health bar at the top (phase pips), the party down the left with their health the end: the lineup again on the rubble, an "Achievement Made! / The End?" toast, and the reward; or "THE RAID FAILED"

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

	BOSS RAID: DIO'S MANSION, on screen (server: RaidService, remote "Raid").
	  * a RAID button at the top right (under OUTFITS and VFX)
	  * THE RAID BOARD: YOUR PARTY (everyone in it, the leader crowned, X to
	    kick for the leader) and IN THE LOBBY (everyone else in the server
	    with INVITE). The leader starts it: GO ALONE, or START RAID · n
	    PLAYERS. LEAVE PARTY. It says if the Mansion is busy.
	  * an invite card: "<name> invited you to raid DIO's Mansion" with
	    ACCEPT / DECLINE (it goes away after a while)
	  * PICK YOUR FIGHTER · 10: a countdown before characters are locked
	  * the LINEUP: the party stood in two rows in the Mansion's court (the
	    front row kneeling), shot from low in front, like the crusaders at
	    the end of their journey (TuskConfig.Cutscenes.RaidLineup)
	  * in the raid: VAMPIRE DIO's health bar at the top (phase pips), the
	    party down the left with their health
	  * the end: the lineup again on the rubble, an "Achievement Made! /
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
local lobby -- the last "Lobby" state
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
	startButton.Visible = leader and mine.Phase == "Lobby" and not mine.Busy
	startButton.Text = n <= 1 and "GO ALONE" or ("START RAID · " .. n .. " PLAYERS")
	leaveButton.Visible = mine ~= nil and not mine.InRaid
	if mine and mine.Busy then
		status.Text = "SOMEONE IS ALREADY RAIDING THE MANSION · WAIT FOR THEM TO FINISH"
	elseif mine and mine.Phase == "Pick" then
		status.Text = "PICK YOUR FIGHTER: THE RAID IS ABOUT TO BEGIN"
	elseif mine and mine.InRaid then
		status.Text = "THE RAID IS UNDER WAY"
	elseif mine and not leader then
		status.Text = "WAITING FOR THE LEADER TO START"
	else
		status.Text = "INVITE ANYONE FROM THE LOBBY, OR GO ALONE"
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
	board = new("Frame", { Name = "RaidBoard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(600, 430), Visible = false, ZIndex = 40 }, gui)
	UITheme.wood(board, { Planks = 6, Border = 6, Radius = 10, Nails = true })
	UITheme.sign(board, "BOSS RAID · DIO'S MANSION", "VAMPIRE DIO AWAITS", { Position = UDim2.new(0.5, 0, 0, -18), Size = UDim2.fromOffset(380, 52), ZIndex = 44 })
	local close = UITheme.button(board, "X", RED, { Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(32, 32), ZIndex = 44 })
	close.MouseButton1Click:Connect(function()
		setOpen(false)
	end)
	title = UITheme.label(board, { Position = UDim2.fromOffset(18, 46), Size = UDim2.new(0.5, -26, 0, 26), Text = "YOUR PARTY", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	UITheme.label(board, { Position = UDim2.new(0.5, 8, 0, 46), Size = UDim2.new(0.5, -26, 0, 26), Text = "IN THE LOBBY", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	local function column(x)
		local f = new("ScrollingFrame", { BackgroundColor3 = C.WOOD_DARK, BackgroundTransparency = 0.3, Position = UDim2.new(x, x == 0 and 18 or 8, 0, 76), Size = UDim2.new(0.5, -26, 1, -170), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BorderSizePixel = 0, ZIndex = 41 }, board)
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
	UITheme.label(inviteCard, { Position = UDim2.fromOffset(14, 40), Size = UDim2.new(1, -28, 0, 20), Text = "BOSS RAID · DIO'S MANSION · " .. tostring(data.Count or 1) .. " IN THE PARTY", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 51 })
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
			Title = victory and "THE END?" or "DIO'S MANSION", Subtitle = table.concat(names, " · "), Color = victory and Color3.new(1, 1, 1) or GOLDEN },
		-- Across their faces.
		{ From = CFrame.lookAt(mid + out * 9 + side * 7 + Vector3.new(0, 0.6, 0), mid + side * 2 + Vector3.new(0, 1.5, 0)), To = CFrame.lookAt(mid + out * 9 - side * 7 + Vector3.new(0, 0.6, 0), mid - side * 2 + Vector3.new(0, 1.5, 0)), Time = time * 0.45, FOV = { 50, 50 },
			Title = victory and "VAMPIRE DIO HAS FALLEN" or (string.upper(tostring(data.Boss or "VAMPIRE DIO")) .. " AWAITS"), Color = victory and GOLDEN or RED },
	}, { Priority = 3, Skippable = true })
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local function onEvent(kind, data)
	data = typeof(data) == "table" and data or {}
	if kind == "Lobby" then
		lobby = data
		refresh()
		if data.InRaid and not inRaid then
			inRaid = true
		end
	elseif kind == "Closed" then
		lobby = nil
		refresh()
	elseif kind == "Invite" then
		showInvite(data)
	elseif kind == "Pick" then
		setOpen(false)
		pickEnds = os.clock() + (data.Time or 10)
		pickBanner.Visible = true
		Cinematic.title("THE RAID IS ABOUT TO BEGIN", "PICK YOUR FIGHTER", GOLDEN, "OPEN THE CHARACTER LIST · YOU CAN'T SWITCH ONCE IT STARTS", 2)
	elseif kind == "Lineup" then
		pickEnds = nil
		pickBanner.Visible = false
		inRaid = true
		rebuildPartyHud(data.Names)
		partyHud.Visible = true
		lineup(data, false)
	elseif kind == "Started" then
		bossBar.Visible = true
		bossName.Text = tostring(data.Boss or "VAMPIRE DIO")
		bossFill.Size = UDim2.fromScale(1, 1)
		Cinematic.title("THE RAID HAS BEGUN", tostring(data.Boss or "VAMPIRE DIO"), RED, "TAKE HIM DOWN BEFORE TIME RUNS OUT", 2)
	elseif kind == "Boss" then
		bossBar.Visible = true
		bossFill.Size = UDim2.fromScale(math.clamp((data.Health or 0) / math.max(1, data.MaxHealth or 1), 0, 1), 1)
		bossPips.Text = string.rep("◆", data.Phase or 1) .. string.rep("◇", 3 - (data.Phase or 1))
	elseif kind == "Minions" then
		Cinematic.title("THE GRAVES OPEN", "ZOMBIES RISE", Color3.fromRGB(140, 200, 120), tostring(data.Count or 0) .. " OF DIO'S ZOMBIES", 1.6)
	elseif kind == "Out" then
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		Cinematic.title("YOU'RE DOWN", "OUT OF THE RAID", RED, "YOUR PARTY FIGHTS ON", 2)
	elseif kind == "Victory" then
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		lineup(data, true)
		achievement("Achievement Made!", "The End?")
		task.delay(6.2, function()
			Cinematic.title("DIO'S MANSION", "RAID CLEARED", GOLDEN, "+$" .. tostring(data.Reward or 0) .. " TO EVERYONE IN THE PARTY", 2.6)
		end)
	elseif kind == "Failed" then
		bossBar.Visible = false
		partyHud.Visible = false
		inRaid = false
		pickEnds = nil
		pickBanner.Visible = false
		Cinematic.title("DIO'S MANSION", "THE RAID FAILED", RED, tostring(data.Reason or ""), 2.6)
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
	RunService.RenderStepped:Connect(stepHud)
end

return RaidUI
```
