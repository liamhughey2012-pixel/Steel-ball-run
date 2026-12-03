---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# QuestUI

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `QuestUI` (capitals matter) |

**What it does:** SPEEDWAGON'S QUESTS on screen (server: QuestService, remote "Quest"). talk to him (E) -> his dialogue panel at the bottom: his name plate, what he says (typed out), the quest (name, goal, reward, which number of how many) and ACCEPT / TURN IN / GOODBYE a quest tracker on the left while you have one: the quest, the goal and a progress bar; "RETURN TO SPEEDWAGON" when it's done toasts: quest accepted, quest complete, reward the marker over his head is yours: "!" (a quest for you), "?" (hand one in), nothing while you're on one or when you've done them all

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **QuestUI**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	QuestUI  (StarterPlayerScripts.SpinClient.UI.QuestUI)

	SPEEDWAGON'S QUESTS on screen (server: QuestService, remote "Quest").
	  * talk to him (E) -> his dialogue panel at the bottom: his name plate,
	    what he says (typed out), the quest (name, goal, reward, which
	    number of how many) and ACCEPT / TURN IN / GOODBYE
	  * a quest tracker on the left while you have one: the quest, the goal
	    and a progress bar; "RETURN TO SPEEDWAGON" when it's done
	  * toasts: quest accepted, quest complete, reward
	  * the marker over his head is yours: "!" (a quest for you), "?" (hand
	    one in), nothing while you're on one or when you've done them all
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local UITheme = require(script.Parent.UITheme)

local QuestUI = {}
local C = UITheme.C
local F = UITheme.Font
local player = Players.LocalPlayer
local GOLD = Color3.fromRGB(255, 205, 90)
local BROWN = Color3.fromRGB(110, 76, 50)

local Remote
local gui, panel, speech, qName, qGoal, qReward, qCount, acceptBtn, turnBtn, byeBtn
local tracker, tName, tGoal, tFill, tStatus, toast
local state
local typing

local function new(class, props, parent)
	return UITheme.new(class, props, parent)
end

local function showToast(text, color)
	if toast then
		toast:Destroy()
	end
	toast = UITheme.label(gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 120), Size = UDim2.fromOffset(560, 40), Text = text, Font = F.Title, TextColor3 = color or GOLD, TextStrokeTransparency = 0.1, ZIndex = 60 })
	local t = toast
	UITheme.pop(t)
	task.delay(3.2, function()
		if t.Parent then
			t:Destroy()
		end
	end)
end

-- Type a line out like he's saying it.
local function say(text)
	typing = text
	speech.Text = ""
	local n = 0
	task.spawn(function()
		while typing == text and n < #text do
			n = math.min(#text, n + 2)
			speech.Text = string.sub(text, 1, n)
			task.wait(0.02)
		end
	end)
end

local function refreshTracker()
	if not tracker then
		return
	end
	local q = state and state.Quest
	-- Hidden while the character list is open (it drops down over this spot).
	if not q or not state.Accepted or player:GetAttribute("CharacterListOpen") == true then
		tracker.Visible = false
		return
	end
	tracker.Visible = true
	tName.Text = q.Name
	tGoal.Text = string.upper(q.Text) .. "  ·  " .. math.floor(state.Progress or 0) .. "/" .. q.Goal
	tFill.Size = UDim2.fromScale(math.clamp((state.Progress or 0) / math.max(1, q.Goal), 0, 1), 1)
	tStatus.Text = state.Ready and "DONE! RETURN TO SPEEDWAGON" or ("REWARD $" .. tostring(q.Reward))
	tStatus.TextColor3 = state.Ready and C.GREEN or GOLD
end

-- The marker over Speedwagon's head, for this player.
local function refreshMarker()
	local sw = workspace:FindFirstChild("Speedwagon")
	local mark = sw and sw:FindFirstChild("QuestMarker", true)
	local label = mark and mark:FindFirstChild("Mark")
	if not label then
		return
	end
	if not state or state.Finished then
		label.Text = ""
	elseif state.Ready then
		label.Text = "?"
		label.TextColor3 = Color3.fromRGB(120, 230, 110)
	elseif state.Accepted then
		label.Text = ""
	else
		label.Text = "!"
		label.TextColor3 = GOLD
	end
end

local function refreshPanel()
	if not panel then
		return
	end
	local q = state and state.Quest
	acceptBtn.Visible = false
	turnBtn.Visible = false
	if not state or state.Finished or not q then
		qName.Text = "ALL QUESTS DONE"
		qGoal.Text = "The Speedwagon Foundation thanks you."
		qReward.Text = ""
		qCount.Text = ""
		return
	end
	qName.Text = q.Name
	qGoal.Text = "GOAL: " .. string.upper(q.Text) .. (state.Accepted and ("  ·  " .. math.floor(state.Progress or 0) .. "/" .. q.Goal) or "")
	qReward.Text = "REWARD  $" .. tostring(q.Reward)
	qCount.Text = "QUEST " .. tostring(state.Index) .. " OF " .. tostring(state.Total)
	if state.Ready then
		turnBtn.Visible = true
	elseif not state.Accepted then
		acceptBtn.Visible = true
	end
end

local function openPanel()
	panel.Visible = true
	UITheme.pop(panel)
	local q = state and state.Quest
	local lines = (TuskConfig.Quests or {}).Speedwagon or {}
	if not state or state.Finished or not q then
		say(lines.Finished or "You've done it all, friend!")
	elseif state.Ready then
		say("You did it? Ha! Let's have a look, then. Hand it over!")
	elseif state.Accepted then
		say("Still working on it? Don't give up now, friend! " .. tostring(q.Text) .. ".")
	else
		say(q.Line or "I've got a job for you.")
	end
	refreshPanel()
end

local function build()
	gui = new("ScreenGui", { Name = "SpinQuests", ResetOnSpawn = false, DisplayOrder = 12 }, player:WaitForChild("PlayerGui"))
	-- The dialogue panel.
	panel = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(720, 210), Visible = false, ZIndex = 50 }, gui)
	UITheme.wood(panel, { Planks = 4, Border = 6, Radius = 10, Nails = true })
	local plate = new("Frame", { Position = UDim2.fromOffset(16, -18), Size = UDim2.fromOffset(330, 40), BackgroundColor3 = BROWN, ZIndex = 52 }, panel)
	UITheme.corner(plate, 8)
	UITheme.stroke(plate, GOLD, 2)
	UITheme.label(plate, { Size = UDim2.fromScale(1, 1), Text = "ROBERT E. O. SPEEDWAGON", Font = F.Title, TextColor3 = GOLD, ZIndex = 53 })
	local paper = new("Frame", { Position = UDim2.fromOffset(16, 30), Size = UDim2.new(1, -32, 0, 76), BackgroundColor3 = C.PAPER, ZIndex = 51 }, panel)
	UITheme.corner(paper, 8)
	speech = UITheme.label(paper, { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 1, -12), Text = "", Font = F.Body, TextSize = 18, TextScaled = false, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.INK, ZIndex = 52 })
	qName = UITheme.label(panel, { Position = UDim2.fromOffset(18, 112), Size = UDim2.new(0.62, -18, 0, 26), Text = "", Font = F.Title, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52 })
	qCount = UITheme.label(panel, { Position = UDim2.new(0.62, 0, 0, 112), Size = UDim2.new(0.38, -18, 0, 26), Text = "", Font = F.Body, TextColor3 = C.PAPER, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 52 })
	qGoal = UITheme.label(panel, { Position = UDim2.fromOffset(18, 138), Size = UDim2.new(1, -36, 0, 20), Text = "", Font = F.Body, TextColor3 = C.PAPER, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52 })
	qReward = UITheme.label(panel, { Position = UDim2.fromOffset(18, 160), Size = UDim2.fromOffset(240, 34), Text = "", Font = F.Title, TextColor3 = C.GREEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52 })
	acceptBtn = UITheme.button(panel, "ACCEPT", C.GREEN, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -150, 1, -12), Size = UDim2.fromOffset(150, 40), ZIndex = 52 })
	turnBtn = UITheme.button(panel, "TURN IN", GOLD, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -150, 1, -12), Size = UDim2.fromOffset(150, 40), ZIndex = 52 })
	byeBtn = UITheme.button(panel, "GOODBYE", C.STEEL, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -12), Size = UDim2.fromOffset(128, 40), ZIndex = 52 })
	acceptBtn.MouseButton1Click:Connect(function()
		Remote:FireServer("Accept")
	end)
	turnBtn.MouseButton1Click:Connect(function()
		Remote:FireServer("TurnIn")
	end)
	byeBtn.MouseButton1Click:Connect(function()
		panel.Visible = false
		typing = nil
	end)
	-- The tracker.
	-- (top left, just under the character card and its CHARACTERS tab, so it never covers them)
	tracker = new("Frame", { AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(12, 146), Size = UDim2.fromOffset(250, 78), BackgroundColor3 = C.WOOD_DARK, BackgroundTransparency = 0.15, Visible = false, ZIndex = 40 }, gui)
	UITheme.corner(tracker, 8)
	UITheme.stroke(tracker, GOLD, 2)
	UITheme.label(tracker, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 14), Text = "SPEEDWAGON'S QUEST", Font = F.Body, TextColor3 = C.PAPER, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41 })
	tName = UITheme.label(tracker, { Position = UDim2.fromOffset(10, 18), Size = UDim2.new(1, -20, 0, 20), Text = "", Font = F.Title, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41 })
	tGoal = UITheme.label(tracker, { Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 0, 14), Text = "", Font = F.Body, TextColor3 = C.PAPER, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41 })
	local back
	back, tFill = UITheme.bar(tracker, C.GREEN, { Position = UDim2.fromOffset(10, 54), Size = UDim2.new(1, -20, 0, 8), ZIndex = 41 })
	tStatus = UITheme.label(tracker, { Position = UDim2.fromOffset(10, 62), Size = UDim2.new(1, -20, 0, 14), Text = "", Font = F.Body, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41 })
end

local function onEvent(kind, data)
	data = typeof(data) == "table" and data or {}
	if kind == "TurnedIn" then
		showToast("QUEST COMPLETE · " .. tostring(data.Name) .. " · +$" .. tostring(data.Reward), C.GREEN)
		if panel.Visible and data.Line then
			say(data.Line)
		end
		return
	elseif kind == "TooFar" then
		showToast("GO BACK TO SPEEDWAGON TO HAND IT IN", GOLD)
		return
	end
	state = data
	refreshTracker()
	refreshMarker()
	if kind == "Open" then
		openPanel()
	elseif kind == "Accepted" then
		showToast("QUEST ACCEPTED · " .. tostring(data.Quest and data.Quest.Name or ""), GOLD)
		refreshPanel()
		if panel.Visible then
			say("Good! I knew I could count on you. Come back when it's done!")
		end
	elseif kind == "Ready" then
		showToast("QUEST DONE! RETURN TO SPEEDWAGON", C.GREEN)
		refreshPanel()
	else
		if panel.Visible then
			refreshPanel()
		end
	end
end

function QuestUI.init()
	if (TuskConfig.Quests or {}).Enabled == false then
		return
	end
	Remote = Net.get("Quest")
	build()
	Remote.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("CharacterListOpen"):Connect(refreshTracker)
	-- Walk away and the panel closes; the marker updates when he turns up.
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		slow = slow + dt
		if slow < 0.5 then
			return
		end
		slow = 0
		refreshMarker()
		if panel.Visible then
			local sw = workspace:FindFirstChild("Speedwagon")
			local a = sw and sw:FindFirstChild("HumanoidRootPart")
			local c = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if a and c and (a.Position - c.Position).Magnitude > 24 then
				panel.Visible = false
				typing = nil
			end
		end
	end)
	task.delay(5, function()
		Remote:FireServer("Refresh")
	end)
end

return QuestUI
```
