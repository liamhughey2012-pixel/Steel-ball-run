---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# BattleHUD

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `BattleHUD` (capitals matter) |

**What it does:** The battlegrounds layout (TuskConfig.BGHud), in our own frontier style: bottom-centre HOTBAR: M1, 1, 2, 3 and the ULT as numbered wooden slots with the move names (TuskActRegistry), a cooldown shade that drains with a countdown (TuskUI.cooldownInfo: the same cooldowns the server sends), a hold-move charge fill, and the ULT slot filling up above it: your HEALTH bar, a big ULTIMATE meter (player attribute TuskUlt; "AWAKENED 23s" while the character's Awakened attribute is on, timed by AwakenUntil) and a thin EVASIVE bar (character attribute Evasive, 0-100; hidden until it ever appears) ONE "MENU" button (top right): every side button of the right-hand column (OUTFITS, VFX, RAID, POSES, CREW, TUSK ACTS, HUD...) moves into its drop-down panel; they still do exactly what they did the old TuskUI hotbar hides (its toasts, combo counter and banners stay) touch screens: MobileControls keeps the move buttons, so only the bars show, at the top centre (clear of the thumb cluster) "Classic HUD" (the HUD button, SettingsUI) sets the player attribute ClassicHUD and everything goes back to the old layout.

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BattleHUD**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BattleHUD  (StarterPlayerScripts.SpinClient.UI.BattleHUD)

	The battlegrounds layout (TuskConfig.BGHud), in our own frontier style:
	  * bottom-centre HOTBAR: M1, 1, 2, 3 and the ULT as numbered wooden
	    slots with the move names (TuskActRegistry), a cooldown shade that
	    drains with a countdown (TuskUI.cooldownInfo: the same cooldowns the
	    server sends), a hold-move charge fill, and the ULT slot filling up
	  * above it: your HEALTH bar, a big ULTIMATE meter (player attribute
	    TuskUlt; "AWAKENED 23s" while the character's Awakened attribute is
	    on, timed by AwakenUntil) and a thin EVASIVE bar (character attribute
	    Evasive, 0-100; hidden until it ever appears)
	  * ONE "MENU" button (top right): every side button of the right-hand
	    column (OUTFITS, VFX, RAID, POSES, CREW, TUSK ACTS, HUD...) moves
	    into its drop-down panel; they still do exactly what they did
	  * the old TuskUI hotbar hides (its toasts, combo counter and banners
	    stay)
	  * touch screens: MobileControls keeps the move buttons, so only the
	    bars show, at the top centre (clear of the thumb cluster)
	"Classic HUD" (the HUD button, SettingsUI) sets the player attribute
	ClassicHUD and everything goes back to the old layout.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local UITheme = require(script.Parent.UITheme)
local TuskUI = require(script.Parent.TuskUI)
local C = UITheme.C
local F = UITheme.Font
local new = UITheme.new

local BattleHUD = {}
local player = Players.LocalPlayer
local cfg = TuskConfig.BGHud or {}
local SLOT, GAP = cfg.SlotSize or 74, 8
local WIDTH = SLOT * 5 + GAP * 4
local EVASIVE = Color3.fromRGB(120, 190, 255)
local WHITE = Color3.new(1, 1, 1)

local gui, root, row, bars, nameLabel, sneakChip
local hpFill, hpText, ultFill, ultText, evBar, evFill
local menuButton, menuPanel
local slots = {}
local shownAct, awakenMax = nil, 0
local moved = {} -- [button] = { Parent, Position, LayoutOrder }
local active = false

local function touchOnly()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function bar(parent, y, h, color)
	local back = new("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.SHADOW, BackgroundTransparency = 0.15 }, parent)
	UITheme.corner(back, 4)
	UITheme.stroke(back, C.WOOD_EDGE, 2)
	local fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color }, back)
	UITheme.corner(fill, 4)
	return back, fill
end

local function label(parent, props)
	local l = UITheme.label(parent, { Font = F.Title, TextScaled = false, TextColor3 = C.PAPER, TextStrokeColor3 = C.SHADOW, TextStrokeTransparency = 0.2, ZIndex = 3 })
	for k, v in pairs(props) do
		l[k] = v
	end
	return l
end

-- One wooden hotbar slot: key tag, move name, theme stripe, cooldown shade.
local function slot(key, order)
	local b = new("TextButton", { Name = "Slot" .. key, LayoutOrder = order, Size = UDim2.fromOffset(SLOT, SLOT), BackgroundColor3 = C.WOOD_DARK, AutoButtonColor = false, Text = "", ClipsDescendants = true }, row)
	UITheme.corner(b, 7)
	local edge = UITheme.stroke(b, C.WOOD_EDGE, 2)
	local s = { Button = b, Edge = edge }
	s.Meter = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.GOLD, BackgroundTransparency = 0.45, ZIndex = 2 }, b)
	s.Stripe = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = C.GOLD, ZIndex = 3 }, b)
	local tag = new("Frame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(30, 18), BackgroundColor3 = C.BRASS, ZIndex = 4 }, b)
	UITheme.corner(tag, 4)
	s.Key = label(tag, { Size = UDim2.fromScale(1, 1), TextSize = 14, TextColor3 = C.INK, TextStrokeTransparency = 1, Text = key, ZIndex = 5 })
	s.Name = label(b, { Position = UDim2.fromOffset(4, 24), Size = UDim2.new(1, -8, 1, -30), TextScaled = true, TextWrapped = true, Text = "", ZIndex = 4 })
	s.Shade = new("Frame", { Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, ZIndex = 6 }, b)
	s.Timer = label(b, { Size = UDim2.fromScale(1, 1), TextSize = 26, Text = "", ZIndex = 7 })
	UITheme.hover(b)
	slots[key] = s
	return s
end

local function build()
	gui = new("ScreenGui", { Name = "SpinBattleHUD", ResetOnSpawn = false, DisplayOrder = 8, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	root = new("Frame", { Name = "Hotbar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(WIDTH, SLOT + 74), BackgroundTransparency = 1, Visible = false }, gui)
	new("UIScale", {}, root)
	row = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, SLOT), BackgroundTransparency = 1 }, root)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	slot("M1", 0)
	for i = 1, 3 do
		local s = slot(tostring(i), i)
		s.Button.MouseButton1Down:Connect(function()
			local cb = TuskUI.Callbacks
			if cb then
				cb.Ability(i, true)
			end
		end)
		s.Button.MouseButton1Up:Connect(function()
			local cb = TuskUI.Callbacks
			if cb then
				cb.Ability(i, false)
			end
		end)
	end
	slot("G", 4).Button.Activated:Connect(function()
		local cb = TuskUI.Callbacks
		if cb then
			cb.Ultimate()
		end
	end)

	-- The bars (their own frame, so touch screens can move them on their own).
	bars = new("Frame", { Name = "Bars", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -(SLOT + 8)), Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1 }, root)
	nameLabel = label(bars, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.7, 0, 0, 22), TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	sneakChip = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1), Size = UDim2.fromOffset(92, 20), BackgroundColor3 = C.WOOD_DARK, AutoButtonColor = false, Font = F.Title, TextSize = 15, TextColor3 = C.PAPER, Text = "SNEAK (C)", ZIndex = 3 }, bars)
	UITheme.corner(sneakChip, 5)
	UITheme.stroke(sneakChip, C.WOOD_EDGE, 2)
	sneakChip.Activated:Connect(function()
		local cb = TuskUI.Callbacks
		if cb and cb.Sneak then
			cb.Sneak()
		end
	end)
	local hp
	hp, hpFill = bar(bars, 24, 18, C.GREEN)
	hpText = label(hp, { Size = UDim2.fromScale(1, 1), TextSize = 15, Text = "", ZIndex = 4 })
	evBar, evFill = bar(bars, 45, 5, EVASIVE)
	evBar.Visible = false
	local ult
	ult, ultFill = bar(bars, 53, 11, C.GOLD)
	ultText = label(ult, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(160, 14), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Text = "", ZIndex = 4 })

	-- MENU: one button; the side column goes into its panel.
	menuButton = UITheme.button(gui, "MENU  ▾", C.BURNT, { Name = "Menu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(130, 32), Visible = false, ZIndex = 30 })
	menuPanel = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 50), Size = UDim2.fromOffset(150, 40), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.WOOD_DARK, Visible = false, ZIndex = 29 }, gui)
	UITheme.corner(menuPanel, 8)
	UITheme.stroke(menuPanel, C.WOOD_EDGE, 3)
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, menuPanel)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, menuPanel)
	menuButton.Activated:Connect(function()
		menuPanel.Visible = not menuPanel.Visible
		menuButton.Text = menuPanel.Visible and "CLOSE  ▴" or "MENU  ▾"
	end)
end

-- A side-column button: top-right corner, 12 px in, 130 wide.
local function isSideButton(b)
	return b:IsA("GuiButton") and b.AnchorPoint == Vector2.new(1, 0) and b.Position.X.Scale == 1
		and b.Position.X.Offset == -12 and b.Position.Y.Scale == 0 and b.Size.X.Offset == 130 and b ~= menuButton
end

local function collect()
	local pg = player:FindFirstChild("PlayerGui")
	for _, g in ipairs(pg and pg:GetChildren() or {}) do
		if g:IsA("ScreenGui") and g ~= gui then
			for _, b in ipairs(g:GetChildren()) do
				if not moved[b] and isSideButton(b) then
					moved[b] = { Parent = b.Parent, Position = b.Position, LayoutOrder = b.LayoutOrder }
					b.LayoutOrder = b.Position.Y.Offset
					b.Parent = menuPanel
				end
			end
		end
	end
end

local function release()
	for b, o in pairs(moved) do
		if b.Parent == menuPanel then
			b.Parent = o.Parent
			b.Position = o.Position
			b.LayoutOrder = o.LayoutOrder
		end
	end
	moved = {}
end

local function apply()
	active = cfg.Enabled ~= false and player:GetAttribute("ClassicHUD") ~= true
	TuskUI.setHotbarHidden(active)
	menuButton.Visible = active
	menuPanel.Visible = false
	menuButton.Text = "MENU  ▾"
	if active then
		collect()
	else
		release()
		root.Visible = false
	end
	-- Touch: the move buttons are MobileControls'; only the bars show, top centre.
	local touch = touchOnly()
	row.Visible = not touch
	bars.Parent = touch and gui or root
	bars.AnchorPoint = touch and Vector2.new(0.5, 0) or Vector2.new(0, 1)
	bars.Position = touch and UDim2.new(0.5, 0, 0, 4) or UDim2.new(0, 0, 1, -(SLOT + 8))
	bars.Size = touch and UDim2.fromOffset(280, 64) or UDim2.new(1, 0, 0, 64)
end

-- Which hotbar slot a held (charging) move belongs to.
local function chargeSlot(info, move)
	for i, kind in ipairs(info.AbilityKinds or {}) do
		if kind == "Hold" then
			return tostring(i)
		end
	end
	return nil
end

local function step()
	local act = active and TuskUI.ShownAct or nil
	root.Visible = act ~= nil
	bars.Visible = act ~= nil
	if not act then
		return
	end
	local info = Registry.get(act)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local now = os.clock()
	if act ~= shownAct then
		shownAct = act
		nameLabel.Text = info.Name
		nameLabel.TextColor3 = info.Theme.Primary:Lerp(WHITE, 0.25)
		slots.M1.Name.Text = info.M1 or "M1"
		for i = 1, 3 do
			slots[tostring(i)].Name.Text = info.Abilities and info.Abilities[i] or ""
		end
		slots.G.Name.Text = info.Ultimate or "ULTIMATE"
		for _, s in pairs(slots) do
			s.Stripe.BackgroundColor3 = info.Theme.Primary
		end
		slots.G.Meter.BackgroundColor3 = info.Theme.Primary
	end
	-- Keys and cooldowns.
	local keyOf = { M1 = "M1", ["1"] = "Ability1", ["2"] = "Ability2", ["3"] = "Ability3", G = "Ultimate" }
	for key, s in pairs(slots) do
		local k = TuskUI.keyName and TuskUI.keyName(keyOf[key]) or ""
		s.Key.Text = (k ~= "" and k or key):sub(1, 3)
		local held = TuskUI.keyHeld and TuskUI.keyHeld(keyOf[key])
		s.Edge.Color = held and C.GOLD or C.WOOD_EDGE
		local i = tonumber(key)
		if i then
			local ends, dur = TuskUI.cooldownInfo(i)
			local left = ends - now
			s.Shade.Size = UDim2.fromScale(1, left > 0 and math.clamp(left / math.max(dur, 0.01), 0, 1) or 0)
			s.Timer.Text = left > 0 and (left < 10 and string.format("%.1f", left) or tostring(math.ceil(left))) or ""
		end
	end
	-- Hold-move charge fill.
	local chargeStart = character and character:GetAttribute("TuskCharge")
	local move = character and character:GetAttribute("TuskChargeMove")
	local cs = chargeStart and chargeSlot(info, move)
	for i = 1, 3 do
		local s = slots[tostring(i)]
		if cs == tostring(i) then
			local m = TuskConfig["Act" .. act] and TuskConfig["Act" .. act][move]
			local full = m and (m.FullChargeAt or m.MaxHold) or 1.5
			s.Meter.Size = UDim2.fromScale(1, math.clamp((workspace:GetServerTimeNow() - chargeStart) / full, 0, 1))
		else
			s.Meter.Size = UDim2.fromScale(1, 0)
		end
	end
	-- Health.
	local hp, maxHp = humanoid and humanoid.Health or 0, humanoid and humanoid.MaxHealth or 100
	local k = math.clamp(hp / math.max(maxHp, 1), 0, 1)
	hpFill.Size = UDim2.fromScale(k, 1)
	hpFill.BackgroundColor3 = k > 0.5 and C.GREEN or (k > 0.25 and C.GOLD or C.RED)
	hpText.Text = math.ceil(hp) .. " / " .. math.ceil(maxHp)
	-- Ultimate / awakening.
	local untilT = character and character:GetAttribute("AwakenUntil")
	local awake = character and character:GetAttribute("Awakened") == true
	if awake and untilT then
		local left = math.max(0, untilT - workspace:GetServerTimeNow())
		awakenMax = math.max(awakenMax, left)
		ultFill.Size = UDim2.fromScale(left / math.max(awakenMax, 0.01), 1)
		ultFill.BackgroundColor3 = info.Theme.Primary
		ultText.Text = "AWAKENED  " .. math.ceil(left) .. "s"
		slots.G.Meter.Size = UDim2.fromScale(1, 1)
	else
		awakenMax = 0
		local max = TuskConfig.Ultimate.MaxMeter
		local m = math.clamp((player:GetAttribute("TuskUlt") or 0) / max, 0, 1)
		ultFill.Size = UDim2.fromScale(m, 1)
		local pulse = m >= 1 and (math.sin(now * 6) + 1) / 2 or 0
		ultFill.BackgroundColor3 = C.GOLD:Lerp(WHITE, pulse * 0.5)
		ultText.Text = m >= 1 and ((info.Ultimate or "ULTIMATE") .. " READY (" .. slots.G.Key.Text .. ")") or ("ULTIMATE " .. math.floor(m * 100) .. "%")
		slots.G.Meter.Size = UDim2.fromScale(1, m)
		slots.G.Edge.Color = m >= 1 and C.GOLD:Lerp(WHITE, pulse) or slots.G.Edge.Color
	end
	-- Evasive (shown once the attribute exists).
	local ev = character and character:GetAttribute("Evasive")
	evBar.Visible = ev ~= nil
	if ev then
		evFill.Size = UDim2.fromScale(math.clamp(ev / 100, 0, 1), 1)
		evFill.BackgroundColor3 = ev >= 100 and EVASIVE:Lerp(WHITE, 0.4) or EVASIVE
	end
	-- Sneak chip.
	local sneaking = character and character:GetAttribute("TuskSneaking") == true
	sneakChip.Text = sneaking and "HIDDEN" or ("SNEAK (" .. ((TuskUI.keyName and TuskUI.keyName("Sneak") ~= "") and TuskUI.keyName("Sneak") or "C") .. ")")
	sneakChip.BackgroundColor3 = sneaking and info.Theme.Primary:Lerp(C.SHADOW, 0.3) or C.WOOD_DARK
end

local function rescale()
	local camera = workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(1280, 720)
	root:FindFirstChildOfClass("UIScale").Scale = math.clamp(math.min(size.X / 900, size.Y / 600), 0.7, 1.2)
end

function BattleHUD.init()
	build()
	apply()
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
	player:GetAttributeChangedSignal("ClassicHUD"):Connect(apply)
	-- Side buttons are made by other systems as they start: keep collecting.
	task.spawn(function()
		while gui.Parent do
			if active then
				collect()
			end
			task.wait(1)
		end
	end)
	RunService.RenderStepped:Connect(step)
end

-- For tests: is this button one the MENU collects?
BattleHUD.isSideButton = isSideButton

return BattleHUD
```
