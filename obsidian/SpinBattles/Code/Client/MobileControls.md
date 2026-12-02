---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# MobileControls

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `MobileControls` (capitals matter) |

**What it does:** Touch controls for phones and tablets, plus aim assist for touch. Started by TuskController (MobileControls.init(callbacks)), stepped every frame by it (MobileControls.step(dt, act)).

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **MobileControls**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	MobileControls  (StarterPlayerScripts.SpinClient.UI.MobileControls)

	Touch controls for phones and tablets, plus aim assist for touch.
	Started by TuskController (MobileControls.init(callbacks)), stepped every
	frame by it (MobileControls.step(dt, act)).

	THE LAYOUT (around the right thumb, clear of Roblox's jump button):
	  * a big M1 button (hold to keep attacking)
	  * 1 / 2 / 3 in an arc round it, with the move names from
	    TuskActRegistry and a cooldown shade + countdown (from TuskUI)
	  * G: the ultimate, its meter filling up from the bottom, glowing when
	    it's ready
	  * R: the Special, only for an act that has one (C-Moon's remote)
	  * BLOCK (hold) and DASH
	  * V: the corpse move, only while you carry a Saint's Corpse part
	  * T: the character menu (when the game allows it)
	Buttons call the SAME functions the keyboard keys do (TuskController's
	ability / ultimate / M1, and the same server requests DefenseClient,
	CorpseClient and CMoonVFX send), so "Hold" abilities get Press on touch
	and Release on lift, exactly like a held key. Roblox's own auto-made touch
	buttons for those actions are hidden while this layout is up.

	AIM ASSIST (touch only): skillshots aim at the nearest enemy within
	CONFIG.AssistRange in a cone in front of the camera (with line of sight);
	otherwise straight where the camera looks.

	All tunables are in CONFIG below.
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)

local MobileControls = {}

local CONFIG = {
	Enabled = true,
	ForceTouch = false, -- show the layout even with a keyboard (testing in Studio)
	-- Size: everything scales with the short side of the screen.
	BaseShortSide = 400, MinScale = 0.82, MaxScale = 1.5,
	-- Button centres, as offsets from the bottom-right corner at scale 1,
	-- and their diameters. Roblox's jump button lives in the far corner
	-- (x -95..-25, y -90..-20 on phones; x -170..-50, y -210..-90 on
	-- tablets), so nothing goes there.
	Layout = {
		M1 = { -175, -78, 90 },
		Ability1 = { -272, -62, 62 },
		Ability2 = { -258, -152, 62 },
		Ability3 = { -178, -186, 62 },
		Ultimate = { -76, -192, 68 },
		Special = { -96, -270, 52 },
		Corpse = { -176, -266, 52 },
		Block = { -350, -52, 54 },
		Dash = { -352, -128, 54 },
		Evasive = { -340, -200, 46 }, -- EVADE (battlegrounds Evasive, when the meter is full)
	},
	Menu = { -14, 232, 44 }, -- the T button: from the TOP-right corner (under OUTFITS, VFX, RAID, POSES, TUSK ACTS and CREW)
	-- Aim assist (touch only).
	AssistTouch = true,
	AssistGamepad = false,
	AssistRange = 60, -- studs
	AssistCone = 35, -- degrees either side of the camera's look
	-- Look.
	Colors = {
		Plate = Color3.fromRGB(34, 26, 22),
		Ring = Color3.fromRGB(240, 210, 150),
		Text = Color3.fromRGB(255, 244, 222),
		Shade = Color3.fromRGB(10, 8, 8),
		Ready = Color3.fromRGB(255, 214, 90),
		Block = Color3.fromRGB(110, 170, 230),
		Dash = Color3.fromRGB(150, 230, 170),
		Evasive = Color3.fromRGB(235, 245, 255),
		Corpse = Color3.fromRGB(255, 214, 110),
		Menu = Color3.fromRGB(196, 150, 96),
	},
	PlateTransparency = 0.28,
	-- Roblox's auto-made touch buttons this layout replaces.
	HideActions = { "TuskM1", "SpinBlock", "SpinDash", "CMoonSpecial" },
}
MobileControls.CONFIG = CONFIG

local player = Players.LocalPlayer
local cb -- callbacks from TuskController
local gui, cluster, menuButton
local buttons = {} -- [key] = { Button, Name, Label, Shade, Timer, Fill, Stroke, Size }
local shownAct
local scale = 1
local hideTimer = 0
local pulse = 0

---------------------------------------------------------------------------
-- When to show it
---------------------------------------------------------------------------
function MobileControls.isTouchMode()
	if not CONFIG.Enabled then
		return false
	end
	if CONFIG.ForceTouch then
		return true
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

---------------------------------------------------------------------------
-- Aim assist
---------------------------------------------------------------------------
local function enemyRoots(myCharacter)
	local out = {}
	local seen = {}
	local function add(model)
		if model and model ~= myCharacter and not seen[model] then
			seen[model] = true
			local hum = model:FindFirstChildOfClass("Humanoid")
			local root = model:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0 then
				table.insert(out, root)
			end
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			add(p.Character)
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		add(model)
	end
	return out
end

-- The aim direction for a touch (or, if allowed, gamepad) skillshot, or nil.
function MobileControls.assistAim(origin)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	if not root or not camera then
		return nil
	end
	origin = origin or root.Position
	local look = camera.CFrame.LookVector
	local cosLimit = math.cos(math.rad(CONFIG.AssistCone))
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local best, bestScore
	for _, target in ipairs(enemyRoots(character)) do
		local offset = target.Position - origin
		local dist = offset.Magnitude
		if dist > 0.5 and dist <= CONFIG.AssistRange then
			local dir = offset / dist
			local dot = dir:Dot(look)
			if dot >= cosLimit then
				params.FilterDescendantsInstances = { character, target.Parent }
				local wall = workspace:Raycast(origin, offset, params)
				if not wall then
					-- Prefer close and centred.
					local score = (1 - dot) * 2 + dist / CONFIG.AssistRange
					if not bestScore or score < bestScore then
						best, bestScore = dir, score
					end
				end
			end
		end
	end
	return best
end

-- Should this input type use aim assist?
function MobileControls.wantsAssist(lastInputType)
	if lastInputType == Enum.UserInputType.Touch then
		return CONFIG.AssistTouch
	end
	if lastInputType and string.find(lastInputType.Name, "Gamepad") then
		return CONFIG.AssistGamepad
	end
	return false
end

---------------------------------------------------------------------------
-- Building the buttons
---------------------------------------------------------------------------
local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(1, 0)
	c.Parent = parent
	return c
end

local function label(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextColor3 = CONFIG.Colors.Text
	t.TextStrokeTransparency = 0.4
	t.Size = UDim2.fromScale(1, 1)
	t.ZIndex = 4
	for k, v in pairs(props) do
		t[k] = v
	end
	t.Parent = parent
	return t
end

-- Calls down(input) when a finger (or click) goes down on the button and
-- up() when THAT input ends, wherever the finger is by then.
local function track(button, down, up)
	button.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then
			return
		end
		down()
		local done = false
		local conn
		conn = input.Changed:Connect(function()
			if not done and (input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel) then
				done = true
				conn:Disconnect()
				up()
			end
		end)
		button:SetAttribute("Held", true)
		-- (some inputs end without a Changed event on the object: InputEnded backs it up)
		local endConn
		endConn = button.InputEnded:Connect(function(ended)
			if ended == input and not done then
				done = true
				conn:Disconnect()
				up()
			end
			if done then
				endConn:Disconnect()
				button:SetAttribute("Held", false)
			end
		end)
	end)
end
MobileControls._track = track

local function makeButton(key, text, color, onDown, onUp)
	local spec = CONFIG.Layout[key]
	local b = Instance.new("ImageButton")
	b.Name = "Mobile" .. key
	b.AutoButtonColor = false
	b.BackgroundColor3 = CONFIG.Colors.Plate
	b.BackgroundTransparency = CONFIG.PlateTransparency
	b.Image = ""
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.ZIndex = 2
	corner(b)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or CONFIG.Colors.Ring
	stroke.Thickness = 2.5
	stroke.Transparency = 0.1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = b
	local entry = { Button = b, Stroke = stroke, Spec = spec, Color = color or CONFIG.Colors.Ring }
	-- Ultimate meter: rises from the bottom.
	if key == "Ultimate" then
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.AnchorPoint = Vector2.new(0, 1)
		fill.Position = UDim2.fromScale(0, 1)
		fill.Size = UDim2.fromScale(1, 0)
		fill.BackgroundColor3 = CONFIG.Colors.Ready
		fill.BackgroundTransparency = 0.45
		fill.BorderSizePixel = 0
		fill.ZIndex = 2
		corner(fill)
		fill.Parent = b
		entry.Fill = fill
	end
	-- Cooldown shade (drains from the top) and countdown.
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.BackgroundColor3 = CONFIG.Colors.Shade
	shade.BackgroundTransparency = 0.35
	shade.BorderSizePixel = 0
	shade.Size = UDim2.fromScale(1, 0)
	shade.ZIndex = 3
	shade.Visible = false
	corner(shade)
	shade.Parent = b
	entry.Shade = shade
	entry.Label = label(b, { Name = "Key", Size = UDim2.fromScale(0.62, 0.42), Position = UDim2.fromScale(0.19, key == "M1" and 0.29 or 0.16), Text = text })
	entry.Name = label(b, { Name = "MoveName", Font = Enum.Font.GothamBold, Size = UDim2.fromScale(0.8, 0.2), Position = UDim2.fromScale(0.1, 0.6), Text = "", TextStrokeTransparency = 0.2 })
	entry.Timer = label(b, { Name = "Timer", Size = UDim2.fromScale(0.6, 0.4), Position = UDim2.fromScale(0.2, 0.3), Text = "", ZIndex = 5, Visible = false })
	track(b, function()
		entry.Down = true
		onDown()
	end, function()
		entry.Down = false
		if onUp then
			onUp()
		end
	end)
	b.Parent = cluster
	buttons[key] = entry
	return entry
end

local function place()
	for _, entry in pairs(buttons) do
		local s = entry.Spec
		if s then
			entry.Button.Position = UDim2.new(1, s[1] * scale, 1, s[2] * scale)
			entry.Button.Size = UDim2.fromOffset(s[3] * scale, s[3] * scale)
		end
	end
	if menuButton then
		local m = CONFIG.Menu
		menuButton.Position = UDim2.new(1, m[1] * scale, 0, m[2] * scale)
		menuButton.Size = UDim2.fromOffset(m[3] * scale * 1.6, m[3] * scale * 0.7)
	end
end

local function rescale()
	local camera = workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(844, 390)
	local short = math.min(size.X, size.Y)
	scale = math.clamp(short / CONFIG.BaseShortSide, CONFIG.MinScale, CONFIG.MaxScale)
	MobileControls.Scale = scale
	place()
end

local function request(...)
	if cb and cb.Request then
		cb.Request(...)
	end
end

local function moveDirection()
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if hum and hum.MoveDirection.Magnitude > 0.1 then
		return hum.MoveDirection
	end
	return root and root.CFrame.LookVector or Vector3.new(0, 0, -1)
end

local blockHeld = false

function MobileControls.build()
	if gui then
		return gui
	end
	gui = Instance.new("ScreenGui")
	gui.Name = "SpinMobileControls"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false -- (stays below the top bar)
	gui.DisplayOrder = 5
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- clear of notches
	end)
	gui.Enabled = false
	cluster = Instance.new("Frame")
	cluster.Name = "Cluster"
	cluster.BackgroundTransparency = 1
	cluster.Size = UDim2.fromScale(1, 1)
	cluster.Parent = gui

	makeButton("M1", "M1", CONFIG.Colors.Ring, function()
		cb.M1(true)
	end, function()
		cb.M1(false)
	end)
	for i = 1, 3 do
		makeButton("Ability" .. i, tostring(i), CONFIG.Colors.Ring, function()
			cb.Ability(i, true)
		end, function()
			cb.Ability(i, false)
		end)
	end
	makeButton("Ultimate", "G", CONFIG.Colors.Ready, function()
		cb.Ultimate()
	end)
	makeButton("Special", "R", CONFIG.Colors.Ring, function()
		request("Special")
	end)
	makeButton("Corpse", "V", CONFIG.Colors.Corpse, function()
		request("CorpseMove", cb.Aim and cb.Aim() or nil)
	end)
	makeButton("Block", "BLOCK", CONFIG.Colors.Block, function()
		blockHeld = true
		request("Block", true)
	end, function()
		if blockHeld then
			blockHeld = false
			request("Block", false)
		end
	end)
	makeButton("Dash", "DASH", CONFIG.Colors.Dash, function()
		request("Dash", moveDirection())
	end)
	makeButton("Evasive", "EVADE", CONFIG.Colors.Evasive, function()
		request("Evasive")
	end)
	buttons.Evasive.Label.Size = UDim2.fromScale(0.8, 0.3)
	buttons.Evasive.Label.Position = UDim2.fromScale(0.1, 0.35)
	buttons.Block.Label.Size = UDim2.fromScale(0.74, 0.34)
	buttons.Block.Label.Position = UDim2.fromScale(0.13, 0.33)
	buttons.Dash.Label.Size = UDim2.fromScale(0.74, 0.34)
	buttons.Dash.Label.Position = UDim2.fromScale(0.13, 0.33)

	-- T: the character menu, a small pill at the top right.
	menuButton = Instance.new("TextButton")
	menuButton.Name = "MobileMenu"
	menuButton.AnchorPoint = Vector2.new(1, 0)
	menuButton.AutoButtonColor = true
	menuButton.BackgroundColor3 = CONFIG.Colors.Menu
	menuButton.BackgroundTransparency = 0.1
	menuButton.Font = Enum.Font.GothamBlack
	menuButton.TextScaled = true
	menuButton.TextColor3 = CONFIG.Colors.Text
	menuButton.Text = "T · MENU"
	menuButton.ZIndex = 2
	corner(menuButton, UDim.new(0, 10))
	menuButton.Parent = gui
	menuButton.Activated:Connect(function()
		if cb.Menu then
			cb.Menu()
		end
	end)

	rescale()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
	gui.Parent = player:WaitForChild("PlayerGui")
	return gui
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function setAct(act)
	shownAct = act
	local info = act and Registry.get(act)
	for i = 1, 3 do
		local e = buttons["Ability" .. i]
		e.Name.Text = info and info.Abilities and info.Abilities[i] or ""
		e.Button.Visible = info ~= nil and info.Abilities ~= nil and info.Abilities[i] ~= nil
	end
	buttons.Ultimate.Name.Text = info and info.Ultimate or ""
	buttons.M1.Name.Text = ""
	local special = info and info.Special
	buttons.Special.Button.Visible = special ~= nil
	buttons.Special.Name.Text = special and (special:gsub("%s*%(R%)", "")) or ""
	local theme = info and info.Theme
	if theme then
		buttons.M1.Stroke.Color = theme.Primary
		for i = 1, 3 do
			buttons["Ability" .. i].Stroke.Color = theme.Primary
		end
	end
end

local function stepCooldown(entry, slot, now)
	local left, dur = 0, 0
	if cb.Cooldown then
		local finish, duration = cb.Cooldown(slot)
		left = (finish or 0) - now
		dur = duration or 0
	end
	if left > 0 and dur > 0 then
		entry.Shade.Visible = true
		entry.Shade.Size = UDim2.fromScale(1, math.clamp(left / dur, 0, 1))
		entry.Timer.Visible = true
		entry.Timer.Text = left >= 10 and tostring(math.ceil(left)) or string.format("%.1f", left)
		entry.Label.Visible = false
	else
		entry.Shade.Visible = false
		entry.Timer.Visible = false
		entry.Label.Visible = true
	end
end

-- Hide Roblox's auto-made touch buttons for the actions this layout covers.
local function hideAutoButtons()
	for _, name in ipairs(CONFIG.HideActions) do
		local ok, b = pcall(function()
			return ContextActionService:GetButton(name)
		end)
		if ok and b then
			b.Visible = false
		end
	end
end
MobileControls.hideAutoButtons = hideAutoButtons

function MobileControls.step(dt, act)
	if not gui then
		return
	end
	local touch = MobileControls.isTouchMode()
	local character = player.Character
	local alive = character and character:FindFirstChildOfClass("Humanoid")
	alive = alive and alive.Health > 0
	gui.Enabled = touch
	cluster.Visible = touch and act ~= nil and alive == true
	menuButton.Visible = touch and TuskConfig.Progression.ShowSelectionMenu == true
	if not touch then
		return
	end
	hideTimer = hideTimer - (dt or 0)
	if hideTimer <= 0 then
		hideTimer = 0.5
		hideAutoButtons()
	end
	if not cluster.Visible then
		return
	end
	if act ~= shownAct then
		setAct(act)
	end
	local now = os.clock()
	for i = 1, 3 do
		stepCooldown(buttons["Ability" .. i], i, now)
	end
	-- Ultimate meter and ready glow.
	local max = TuskConfig.Ultimate.MaxMeter
	local meter = player:GetAttribute("TuskUlt") or 0
	local ult = buttons.Ultimate
	ult.Fill.Size = UDim2.fromScale(1, math.clamp(meter / max, 0, 1))
	pulse = pulse + (dt or 0)
	if meter >= max then
		ult.Stroke.Thickness = 3 + math.sin(pulse * 6) * 1.5
		ult.Stroke.Color = CONFIG.Colors.Ready
		ult.Stroke.Transparency = 0
	else
		ult.Stroke.Thickness = 2
		ult.Stroke.Transparency = 0.45
	end
	-- V only while carrying a corpse part.
	buttons.Corpse.Button.Visible = character ~= nil and character:GetAttribute("CorpseParts") ~= nil
	-- EVADE lights up when the Evasive meter is full.
	local evade = buttons.Evasive
	if evade then
		local full = character ~= nil and (character:GetAttribute("Evasive") or 0) >= ((TuskConfig.BGCombat or {}).EvasiveMax or 100)
		evade.Stroke.Transparency = full and 0 or 0.75
	end
	-- Pressed look.
	for _, entry in pairs(buttons) do
		entry.Button.BackgroundTransparency = entry.Down and 0.05 or CONFIG.PlateTransparency
	end
end

function MobileControls.init(callbacks)
	cb = callbacks or {}
	if not CONFIG.Enabled then
		return
	end
	MobileControls.build()
end

MobileControls._buttons = buttons
return MobileControls
```
