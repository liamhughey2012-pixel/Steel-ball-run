---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# CrewUI

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `CrewUI` (capitals matter) |

**What it does:** CREWS on screen (server: CrewService, remote "Crew"). a CREW button at the top right (right under POSES) NO CREW YET: type a name, pick one of 8 colours, MAKE CREW IN A CREW: the crew's name in its colour; YOUR CREW (the leader ♛, who's online, X to kick for the leader); IN THE SERVER with INVITE (for the leader, while there's room); LEAVE CREW; and CREW CHAT (a message list and a box: Enter sends) an invite card: "<name> invited you to [CREW]" with ACCEPT / DECLINE a toast when a crewmate's bounty pays you a share

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CrewUI**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	CrewUI  (StarterPlayerScripts.SpinClient.UI.CrewUI)

	CREWS on screen (server: CrewService, remote "Crew").
	  * a CREW button at the top right (right under POSES)
	  * NO CREW YET: type a name, pick one of 8 colours, MAKE CREW
	  * IN A CREW: the crew's name in its colour; YOUR CREW (the leader ♛,
	    who's online, X to kick for the leader); IN THE SERVER with INVITE
	    (for the leader, while there's room); LEAVE CREW; and CREW CHAT (a
	    message list and a box: Enter sends)
	  * an invite card: "<name> invited you to [CREW]" with ACCEPT / DECLINE
	  * a toast when a crewmate's bounty pays you a share
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local UITheme = require(script.Parent.UITheme)

local CrewUI = {}
local C = UITheme.C
local F = UITheme.Font
local player = Players.LocalPlayer
local cfg = TuskConfig.Crews or {}
local GOLDEN = Color3.fromRGB(255, 205, 90)
local RED = Color3.fromRGB(176, 30, 40)

local Remote
local gui, openButton, panel, makePage, crewPage
local nameBox, swatches, crewTitle, memberList, lobbyList, leaveButton, chatList, chatBox, status
local inviteCard, toast
local crew -- the last "Crew" state (nil: not in one)
local pickedColor = 1
local isOpen = false
local messages = {}

local function new(class, props, parent)
	return UITheme.new(class, props, parent)
end

local function colors()
	return cfg.Colors or { Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 190, 50), Color3.fromRGB(170, 90, 220), Color3.fromRGB(240, 130, 180), Color3.fromRGB(60, 200, 200), Color3.fromRGB(240, 140, 50) }
end

local REASONS = {
	CrewNameBad = "THAT NAME WON'T WORK",
	CrewNameLength = "A CREW NAME IS 3 TO 20 LETTERS",
	CrewNameFiltered = "THAT NAME ISN'T ALLOWED",
	CrewFull = "THE CREW IS FULL (" .. tostring(cfg.MaxSize or 4) .. ")",
}

local function clear(frame)
	for _, c in ipairs(frame:GetChildren()) do
		if c:IsA("Frame") or c:IsA("TextButton") or c:IsA("TextLabel") then
			c:Destroy()
		end
	end
end

local function column(parent, x, y, w, h)
	local f = new("ScrollingFrame", { BackgroundColor3 = C.WOOD_DARK, BackgroundTransparency = 0.3, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BorderSizePixel = 0, ZIndex = 41 }, parent)
	UITheme.corner(f, 6)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, f)
	new("UIPadding", { PaddingTop = UDim.new(0, 4) }, f)
	return f
end

local function showStatus(text, color)
	if status then
		status.Text = text
		status.TextColor3 = color or C.PAPER
	end
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------
local function refresh()
	if not panel then
		return
	end
	makePage.Visible = crew == nil
	crewPage.Visible = crew ~= nil
	for i, sw in ipairs(swatches or {}) do
		sw.BorderSizePixel = i == pickedColor and 3 or 0
		local stroke = sw:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Transparency = i == pickedColor and 0 or 1
		end
	end
	if not crew then
		return
	end
	local color = colors()[crew.Color] or colors()[1]
	crewTitle.Text = "[" .. tostring(crew.Name) .. "]"
	crewTitle.TextColor3 = color
	local leader = crew.Leader == player.UserId
	clear(memberList)
	local inCrew = {}
	for i, m in ipairs(crew.Members or {}) do
		inCrew[m.UserId] = true
		local row = new("Frame", { LayoutOrder = i, BackgroundColor3 = C.PAPER, Size = UDim2.new(1, -8, 0, 30), ZIndex = 42 }, memberList)
		UITheme.corner(row, 6)
		UITheme.label(row, { Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -50, 1, -6), Text = (m.Leader and "♛ " or "") .. string.upper(m.Name) .. (m.Online and "" or "  (OFFLINE)"), Font = F.Title, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = m.Online and C.INK or Color3.fromRGB(130, 120, 110), ZIndex = 43 })
		if leader and m.UserId ~= player.UserId then
			local x = UITheme.button(row, "X", RED, { Position = UDim2.new(1, -34, 0, 3), Size = UDim2.fromOffset(28, 24), ZIndex = 43 })
			x.MouseButton1Click:Connect(function()
				Remote:FireServer("Kick", m.UserId)
			end)
		end
	end
	clear(lobbyList)
	local full = #(crew.Members or {}) >= (crew.Max or 4)
	local k = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not inCrew[p.UserId] then
			k = k + 1
			local row = new("Frame", { LayoutOrder = k, BackgroundColor3 = C.WOOD_LIGHT, Size = UDim2.new(1, -8, 0, 30), ZIndex = 42 }, lobbyList)
			UITheme.corner(row, 6)
			UITheme.label(row, { Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -100, 1, -6), Text = string.upper(p.DisplayName), Font = F.Title, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.PAPER, ZIndex = 43 })
			if leader and not full then
				local b = UITheme.button(row, "INVITE", C.GREEN, { Position = UDim2.new(1, -84, 0, 3), Size = UDim2.fromOffset(78, 24), ZIndex = 43 })
				b.MouseButton1Click:Connect(function()
					Remote:FireServer("Invite", p.UserId)
				end)
			end
		end
	end
	if k == 0 then
		local row = new("Frame", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 30), ZIndex = 42 }, lobbyList)
		UITheme.label(row, { Size = UDim2.fromScale(1, 1), Text = "NOBODY ELSE IS HERE", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 43 })
	end
	if full then
		showStatus("THE CREW IS FULL · " .. #(crew.Members or {}) .. "/" .. tostring(crew.Max or 4))
	elseif leader then
		showStatus("YOU LEAD THE CREW · INVITE UP TO " .. tostring((crew.Max or 4) - #(crew.Members or {})) .. " MORE")
	else
		showStatus("NO FRIENDLY FIRE · BOUNTIES ARE SHARED")
	end
end

local function renderChat()
	if not chatList then
		return
	end
	clear(chatList)
	for i, m in ipairs(messages) do
		local l = UITheme.label(chatList, { LayoutOrder = i, Size = UDim2.new(1, -8, 0, 18), Text = m.From .. ": " .. m.Text, Font = F.Body, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.PAPER, TextScaled = false, TextSize = 14, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 43 })
		l.RichText = false
	end
	chatList.CanvasPosition = Vector2.new(0, 1e6)
end

local function setOpen(v)
	isOpen = v
	panel.Visible = v
	if v then
		Remote:FireServer("Refresh")
		refresh()
		UITheme.pop(panel)
	end
end

---------------------------------------------------------------------------
-- Build
---------------------------------------------------------------------------
local function buildPanel()
	panel = new("Frame", { Name = "CrewPanel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(620, 450), Visible = false, ZIndex = 40 }, gui)
	UITheme.wood(panel, { Planks = 6, Border = 6, Radius = 10, Nails = true })
	UITheme.sign(panel, "CREWS", "UP TO " .. tostring(cfg.MaxSize or 4) .. " · NO FRIENDLY FIRE · SHARED BOUNTIES", { Position = UDim2.new(0.5, 0, 0, -18), Size = UDim2.fromOffset(400, 52), ZIndex = 44 })
	local close = UITheme.button(panel, "X", RED, { Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(32, 32), ZIndex = 44 })
	close.MouseButton1Click:Connect(function()
		setOpen(false)
	end)
	status = UITheme.label(panel, { Position = UDim2.new(0, 18, 1, -32), Size = UDim2.new(1, -36, 0, 22), Text = "", Font = F.Body, TextColor3 = C.PAPER, ZIndex = 42 })

	-- MAKE A CREW
	makePage = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 41 }, panel)
	UITheme.label(makePage, { Position = UDim2.fromOffset(18, 56), Size = UDim2.new(1, -36, 0, 30), Text = "MAKE A CREW", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 42 })
	nameBox = new("TextBox", { Position = UDim2.new(0.5, -200, 0, 100), Size = UDim2.fromOffset(400, 44), BackgroundColor3 = C.PAPER, Text = "", PlaceholderText = "CREW NAME (3-20 LETTERS)", Font = F.Title, TextScaled = true, TextColor3 = C.INK, ClearTextOnFocus = false, ZIndex = 42 }, makePage)
	UITheme.corner(nameBox, 8)
	UITheme.label(makePage, { Position = UDim2.fromOffset(18, 160), Size = UDim2.new(1, -36, 0, 24), Text = "PICK A COLOUR", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 42 })
	swatches = {}
	local list = colors()
	for i, col in ipairs(list) do
		local sw = new("TextButton", { Text = "", Position = UDim2.new(0.5, -((#list * 56) / 2) + (i - 1) * 56 + 4, 0, 196), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = col, AutoButtonColor = true, ZIndex = 42 }, makePage)
		UITheme.corner(sw, 10)
		local stroke = UITheme.stroke(sw, Color3.new(1, 1, 1), 3)
		sw.MouseButton1Click:Connect(function()
			pickedColor = i
			refresh()
		end)
		swatches[i] = sw
	end
	local make = UITheme.button(makePage, "MAKE CREW", C.GREEN, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 280), Size = UDim2.fromOffset(260, 52), ZIndex = 42 })
	make.MouseButton1Click:Connect(function()
		Remote:FireServer("Create", nameBox.Text, pickedColor)
		showStatus("MAKING YOUR CREW…")
	end)
	UITheme.label(makePage, { Position = UDim2.fromOffset(18, 350), Size = UDim2.new(1, -36, 0, 40), Text = "CREWMATES CAN'T HURT EACH OTHER · WHEN ONE CLAIMS A BOUNTY, THE REST GET A SHARE · YOUR CREW IS SAVED", Font = F.Body, TextWrapped = true, TextColor3 = C.PAPER, ZIndex = 42 })

	-- YOUR CREW
	crewPage = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 41 }, panel)
	crewTitle = UITheme.label(crewPage, { Position = UDim2.fromOffset(18, 44), Size = UDim2.new(1, -36, 0, 34), Text = "", Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.2, ZIndex = 42 })
	UITheme.label(crewPage, { Position = UDim2.fromOffset(18, 80), Size = UDim2.fromOffset(190, 22), Text = "YOUR CREW", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	UITheme.label(crewPage, { Position = UDim2.fromOffset(216, 80), Size = UDim2.fromOffset(190, 22), Text = "IN THE SERVER", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	UITheme.label(crewPage, { Position = UDim2.fromOffset(414, 80), Size = UDim2.fromOffset(190, 22), Text = "CREW CHAT", Font = F.Title, TextColor3 = GOLDEN, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 })
	memberList = column(crewPage, 18, 104, 190, 240)
	lobbyList = column(crewPage, 216, 104, 190, 240)
	chatList = column(crewPage, 414, 104, 190, 200)
	chatBox = new("TextBox", { Position = UDim2.fromOffset(414, 308), Size = UDim2.fromOffset(190, 36), BackgroundColor3 = C.PAPER, Text = "", PlaceholderText = "SAY SOMETHING (ENTER)", Font = F.Body, TextSize = 14, TextColor3 = C.INK, ClearTextOnFocus = false, ZIndex = 42 }, crewPage)
	UITheme.corner(chatBox, 6)
	chatBox.FocusLost:Connect(function(enter)
		if enter and chatBox.Text ~= "" then
			Remote:FireServer("Chat", string.sub(chatBox.Text, 1, 200))
			chatBox.Text = ""
		end
	end)
	leaveButton = UITheme.button(crewPage, "LEAVE CREW", C.STEEL, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40), Size = UDim2.fromOffset(220, 44), ZIndex = 42 })
	leaveButton.MouseButton1Click:Connect(function()
		Remote:FireServer("Leave")
	end)
end

local function showInvite(data)
	if inviteCard then
		inviteCard:Destroy()
	end
	local col = colors()[data.Color or 1] or GOLDEN
	inviteCard = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -320), Size = UDim2.fromOffset(420, 120), ZIndex = 50 }, gui)
	UITheme.wood(inviteCard, { Planks = 3, Border = 5 })
	UITheme.label(inviteCard, { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 30), Text = string.upper(tostring(data.From)) .. " INVITED YOU", Font = F.Title, TextColor3 = GOLDEN, ZIndex = 51 })
	UITheme.label(inviteCard, { Position = UDim2.fromOffset(14, 40), Size = UDim2.new(1, -28, 0, 22), Text = "TO THE CREW [" .. tostring(data.Name) .. "]", Font = F.Title, TextColor3 = col, ZIndex = 51 })
	local yes = UITheme.button(inviteCard, "ACCEPT", C.GREEN, { Position = UDim2.new(0, 14, 1, -48), Size = UDim2.new(0.5, -20, 0, 38), ZIndex = 51 })
	local no = UITheme.button(inviteCard, "DECLINE", RED, { Position = UDim2.new(0.5, 6, 1, -48), Size = UDim2.new(0.5, -20, 0, 38), ZIndex = 51 })
	local card = inviteCard
	yes.MouseButton1Click:Connect(function()
		Remote:FireServer("Accept", data.Crew)
		card:Destroy()
	end)
	no.MouseButton1Click:Connect(function()
		Remote:FireServer("Decline", data.Crew)
		card:Destroy()
	end)
	UITheme.pop(card)
	task.delay(data.Timeout or 30, function()
		if card.Parent then
			card:Destroy()
		end
	end)
end

local function showToast(text)
	if toast then
		toast:Destroy()
	end
	toast = UITheme.label(gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.fromOffset(520, 36), Text = text, Font = F.Title, TextColor3 = GOLDEN, TextStrokeTransparency = 0.1, ZIndex = 55 })
	local t = toast
	task.delay(3.5, function()
		if t.Parent then
			t:Destroy()
		end
	end)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local function onEvent(kind, data)
	data = typeof(data) == "table" and data or {}
	if kind == "Crew" then
		crew = data
		refresh()
	elseif kind == "Closed" then
		crew = nil
		messages = {}
		renderChat()
		refresh()
		if data.Kicked then
			showToast("YOU WERE REMOVED FROM THE CREW")
		end
	elseif kind == "Invite" then
		showInvite(data)
	elseif kind == "Invited" then
		showStatus("INVITE SENT TO " .. string.upper(tostring(data.Name)))
	elseif kind == "Denied" then
		showStatus(REASONS[data.Reason] or tostring(data.Reason), Color3.fromRGB(255, 120, 110))
	elseif kind == "Chat" then
		table.insert(messages, { From = tostring(data.From), Text = tostring(data.Text) })
		while #messages > 40 do
			table.remove(messages, 1)
		end
		renderChat()
		if not isOpen then
			showToast("[CREW] " .. tostring(data.From) .. ": " .. string.sub(tostring(data.Text), 1, 60))
		end
	elseif kind == "Share" then
		showToast("+$" .. tostring(data.Amount) .. " · " .. string.upper(tostring(data.From)) .. " CLAIMED A BOUNTY FOR THE CREW")
	end
end

function CrewUI.init()
	if cfg.Enabled == false then
		return
	end
	Remote = Net.get("Crew")
	gui = new("ScreenGui", { Name = "SpinCrew", ResetOnSpawn = false, DisplayOrder = 10 }, player:WaitForChild("PlayerGui"))
	-- Top right, right under POSES.
	openButton = UITheme.button(gui, "CREW", Color3.fromRGB(60, 110, 170), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 156), Size = UDim2.fromOffset(130, 30), ZIndex = 30 })
	openButton.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)
	buildPanel()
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
	task.delay(4, function()
		Remote:FireServer("Refresh")
	end)
end

return CrewUI
```
