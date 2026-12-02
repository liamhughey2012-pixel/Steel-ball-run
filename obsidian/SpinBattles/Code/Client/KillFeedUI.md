---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# KillFeedUI

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `KillFeedUI` (capitals matter) |

**What it does:** Top right, under the MENU button (left of the side column with the Classic HUD): the KILL FEED: "KILLER  [move]  VICTIM" on dark see-through strips, the newest on top, BGHud.FeedSize at most, each fading after FeedLife seconds; your own name highlighted, a streak badge on 3+ kills your STREAK counter (player attribute TrailStreak), under the feed the ANNOUNCER: at 3 / 5 / 10 kills a big frontier headline pops up in the middle of your screen; everyone else sees it as a gold feed line From KillFeedService (WorldFX "KillFeed").

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **KillFeedUI**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	KillFeedUI  (StarterPlayerScripts.SpinClient.UI.KillFeedUI)

	Top right, under the MENU button (left of the side column with the
	Classic HUD):
	  * the KILL FEED: "KILLER  [move]  VICTIM" on dark see-through strips, the
	    newest on top, BGHud.FeedSize at most, each fading after FeedLife
	    seconds; your own name highlighted, a streak badge on 3+ kills
	  * your STREAK counter (player attribute TrailStreak), under the feed
	  * the ANNOUNCER: at 3 / 5 / 10 kills a big frontier headline pops up in
	    the middle of your screen; everyone else sees it as a gold feed line
	From KillFeedService (WorldFX "KillFeed").
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local UITheme = require(script.Parent.UITheme)
local C = UITheme.C
local F = UITheme.Font
local new = UITheme.new

local KillFeedUI = {}
local player = Players.LocalPlayer
local cfg = TuskConfig.BGHud or {}
local WHITE, DARK = Color3.new(1, 1, 1), Color3.fromRGB(10, 10, 12)
local ME = Color3.fromRGB(255, 214, 90) -- your own name
local GREY = Color3.fromRGB(170, 170, 178)
local FONT, FONT_BLACK = Enum.Font.GothamBold, Enum.Font.GothamBlack
local gui, feed, streakLabel, headline, subline
local rows = {}
local seq = 0

local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end

local function esc(s)
	return (tostring(s or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- The rich text for one feed line.
function KillFeedUI.lineText(e, myId)
	local function who(name, id)
		local color = (id and id ~= 0 and id == myId) and ME or WHITE
		return '<font color="' .. hex(color) .. '">' .. esc(name) .. "</font>"
	end
	if e.Line then
		return '<font color="' .. hex(ME) .. '">' .. esc(e.Line) .. "</font>"
	end
	if not e.Killer then
		return who(e.Victim, e.VictimId) .. '  <font color="' .. hex(GREY) .. '">fell on the trail</font>'
	end
	local move = e.Move and ('  <font color="' .. hex(GREY) .. '">[' .. esc(e.Move) .. "]</font>  ") or "  ▸  "
	local badge = (e.Streak and e.Streak >= 3) and ('  <font color="' .. hex(Color3.fromRGB(255, 110, 90)) .. '">x' .. e.Streak .. "</font>") or ""
	return who(e.Killer, e.KillerId) .. move .. who(e.Victim, e.VictimId) .. badge
end

local function place()
	local classic = player:GetAttribute("ClassicHUD") == true or cfg.Enabled == false
	feed.Position = classic and UDim2.new(1, -152, 0, 12) or UDim2.new(1, -12, 0, 52)
end

local function push(e)
	seq = seq - 1 -- (newest on top)
	local row = new("Frame", { Size = UDim2.fromOffset(320, 22), BackgroundColor3 = DARK, BackgroundTransparency = 0.4, BorderSizePixel = 0, LayoutOrder = seq }, feed)
	UITheme.corner(row, 3)
	local stroke = Instance.new("UIStroke")
	stroke.Color = e.Line and ME or WHITE
	stroke.Transparency = 0.75
	stroke.Thickness = 1
	stroke.Parent = row
	local text = UITheme.label(row, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = FONT, TextScaled = false, TextSize = 13, RichText = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = WHITE, TextStrokeTransparency = 1, Text = KillFeedUI.lineText(e, player.UserId) })
	table.insert(rows, 1, row)
	while #rows > (cfg.FeedSize or 5) do
		table.remove(rows):Destroy()
	end
	UITheme.pop(row, 0.8)
	task.delay(cfg.FeedLife or 7, function()
		if not row.Parent then
			return
		end
		local info = TweenInfo.new(0.6)
		TweenService:Create(row, info, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(text, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
		task.wait(0.65)
		local i = table.find(rows, row)
		if i then
			table.remove(rows, i)
		end
		row:Destroy()
	end)
end

local function announce(title, sub)
	headline.Text = title
	subline.Text = sub or ""
	headline.TextTransparency, headline.TextStrokeTransparency = 0, 0
	subline.TextTransparency, subline.TextStrokeTransparency = 0, 0.2
	headline.Visible = true
	UITheme.pop(headline, 0.4)
	local token = {}
	KillFeedUI.Token = token
	task.delay(2.4, function()
		if KillFeedUI.Token ~= token then
			return
		end
		local info = TweenInfo.new(0.5)
		TweenService:Create(headline, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		TweenService:Create(subline, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
end

function KillFeedUI.onEvent(e)
	if typeof(e) ~= "table" then
		return
	end
	push(e)
	if e.Announce then
		if e.KillerId == player.UserId then
			announce(e.Announce, e.AnnounceSub)
		else
			push({ Line = string.upper(tostring(e.Killer)) .. ": " .. e.Announce })
		end
	end
end

local function refreshStreak()
	local n = player:GetAttribute("TrailStreak") or 0
	streakLabel.Visible = n > 0
	streakLabel.Text = "STREAK  x" .. n
	if n > 0 then
		UITheme.pop(streakLabel, 0.7)
	end
end

function KillFeedUI.init()
	if cfg.KillFeed == false then
		return
	end
	gui = new("ScreenGui", { Name = "SpinKillFeed", ResetOnSpawn = false, DisplayOrder = 7, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	feed = new("Frame", { AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(320, 200), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, feed)
	streakLabel = UITheme.label(feed, { LayoutOrder = 1e9, Size = UDim2.fromOffset(160, 22), Font = FONT_BLACK, TextScaled = false, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = WHITE, TextStrokeColor3 = DARK, TextStrokeTransparency = 0.4, Visible = false })
	headline = UITheme.label(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(900, 80), Font = FONT_BLACK, TextScaled = false, TextSize = 64, TextColor3 = WHITE, TextStrokeColor3 = DARK, Text = "", Visible = false, ZIndex = 20 })
	subline = UITheme.label(headline, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(700, 26), Font = FONT, TextScaled = false, TextSize = 20, TextColor3 = GREY, TextStrokeColor3 = DARK, Text = "", ZIndex = 20 })
	place()
	player:GetAttributeChangedSignal("ClassicHUD"):Connect(place)
	player:GetAttributeChangedSignal("TrailStreak"):Connect(refreshStreak)
	refreshStreak()
	Net.get("WorldFX").OnClientEvent:Connect(function(name, data)
		if name == "KillFeed" then
			KillFeedUI.onEvent(data)
		end
	end)
end

return KillFeedUI
```
