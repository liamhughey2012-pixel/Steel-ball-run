---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# EmoteClient

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `EmoteClient` (capitals matter) |

**What it does:** THE JOJO POSE EMOTE WHEEL (server: EmoteService, remote "Emote"; the poses: TuskConfig.Emotes.List, TuskAnimation "Pose..." / "KarsRise"). hold B (or tap POSES at the top right; ButtonSelect on a gamepad): a wheel of 8 poses: JOTARO, JOSUKE (PART 4), JOHNNY, JOSEPH, KARS RISES, GIORNO, DIO, PUCCI. Point at one and let go (or click / tap it) the pose plays on your character for everyone: a snap into the pose with an overshoot. KARS RISES is the whole clip: on his back, sitting up, kneeling, standing tall, head back, then THE ULTIMATE LIFE FORM: arms spread and his whole body glowing (light fill, rainbow outline, sparkles, rays from behind him) ゴゴゴゴ letters float round whoever is posing, and their line shows over their head ("YARE YARE DAZE") moving, jumping or attacking ends it (their old stance comes back)

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **EmoteClient**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	EmoteClient  (StarterPlayerScripts.SpinClient.UI.EmoteClient)

	THE JOJO POSE EMOTE WHEEL (server: EmoteService, remote "Emote";
	the poses: TuskConfig.Emotes.List, TuskAnimation "Pose..." / "KarsRise").
	  * hold B (or tap POSES at the top right; ButtonSelect on a gamepad):
	    a wheel of 8 poses: JOTARO, JOSUKE (PART 4), JOHNNY, JOSEPH,
	    KARS RISES, GIORNO, DIO, PUCCI. Point at one and let go (or click /
	    tap it)
	  * the pose plays on your character for everyone: a snap into the pose
	    with an overshoot. KARS RISES is the whole clip: on his back, sitting
	    up, kneeling, standing tall, head back, then THE ULTIMATE LIFE FORM:
	    arms spread and his whole body glowing (light fill, rainbow outline,
	    sparkles, rays from behind him)
	  * ゴゴゴゴ letters float round whoever is posing, and their line shows
	    over their head ("YARE YARE DAZE")
	  * moving, jumping or attacking ends it (their old stance comes back)
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local UITheme = require(script.Parent.UITheme)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local VFXLib = require(script.Parent.Parent.VFXLib)

local EmoteClient = {}
local cfg = TuskConfig.Emotes or {}
local C = UITheme.C
local F = UITheme.Font
local player = Players.LocalPlayer
local PURPLE = Color3.fromRGB(150, 70, 200)

local Remote
local gui, wheel, centerName, centerLine, button
local slots = {}
local hovered
local wheelOpen = false
local posing = {} -- [character] = { Entry, Prev, Start, Letters, Root }

local function entryOf(id)
	for _, e in ipairs(cfg.List or {}) do
		if e.Id == id then
			return e
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- Posing (on every client, for every character)
---------------------------------------------------------------------------
local function stopPose(character)
	local p = posing[character]
	if not p then
		return
	end
	posing[character] = nil
	if p.Aura then
		pcall(p.Aura)
	end
	-- Cut the pose's own clip short (e.g. Kars still rising) and glide out.
	if TuskAnimation.cancel then
		pcall(TuskAnimation.cancel, character, p.Entry.Seq, 0.35)
	end
	pcall(TuskAnimation.stopHold, character, p.Entry.Pose, 0.35)
	if p.Prev and p.Prev ~= p.Entry.Pose then
		pcall(TuskAnimation.hold, character, p.Prev)
	end
	if p.Letters then
		p.Letters:Destroy()
	end
end
EmoteClient.stop = stopPose

local function menacing(root, color)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Menacing"
	bb.Size = UDim2.fromOffset(260, 260)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Adornee = root
	local spots = { { 0.05, 0.1, 1.1 }, { 0.78, 0.04, 1.3 }, { 0.0, 0.55, 0.9 }, { 0.82, 0.5, 1.0 }, { 0.12, 0.82, 0.8 }, { 0.72, 0.8, 0.9 } }
	local labels = {}
	for k, s in ipairs(spots) do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromScale(s[1], s[2])
		t.Size = UDim2.fromOffset(44 * s[3], 44 * s[3])
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.Text = "ゴ"
		t.TextColor3 = k % 2 == 0 and color or PURPLE
		t.TextStrokeColor3 = Color3.fromRGB(30, 10, 40)
		t.TextStrokeTransparency = 0
		t.Rotation = (k % 2 == 0 and 1 or -1) * 12
		t.TextTransparency = 1
		t.Parent = bb
		labels[k] = { Label = t, Base = s }
	end
	bb.Parent = VFXLib.Folder
	return bb, labels
end

local function line(character, text, color)
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(420, 70) -- (room for the full quotes, two lines)
	bb.StudsOffset = Vector3.new(0, 3.4, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = head
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.TextWrapped = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	VFXLib.animate(2.2, function(a)
		bb.StudsOffset = Vector3.new(0, 3.4 + a * 0.8, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

---------------------------------------------------------------------------
-- THE ULTIMATE LIFE FORM (end of KARS RISES): the poser's own body glows.
-- A white-gold light fill pulsing toward green, a rainbow outline, a warm
-- light round him, rainbow sparkles drifting off him, and short rainbow
-- rays fanning out from behind his body toward each viewer's camera (so he
-- is lit from behind), plus a flash for anyone close. Returns a function
-- that fades it all out.
---------------------------------------------------------------------------
local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = VFXLib.Folder
	return p
end

local function ultimateLife(character, root)
	local parts, alive = {}, true
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or root
	local cam = workspace.CurrentCamera

	-- The glow on the body itself.
	local glow = Instance.new("Highlight")
	glow.FillColor = Color3.fromRGB(255, 244, 205)
	glow.FillTransparency = 1
	glow.OutlineTransparency = 1
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Adornee = character
	glow.Parent = VFXLib.Folder

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 238, 200)
	light.Range = 18
	light.Brightness = 0
	light.Shadows = false
	light.Parent = torso

	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkle.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 250, 220)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(140, 255, 170)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(200, 150, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 220)),
	})
	sparkle.LightEmission = 1
	sparkle.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparkle.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	sparkle.Lifetime = NumberRange.new(0.6, 1.2)
	sparkle.Speed = NumberRange.new(1.5, 4)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Acceleration = Vector3.new(0, 3, 0)
	sparkle.Rate = 0
	sparkle.Parent = torso

	-- Short rainbow rays fanning out from just behind his body.
	local rays = {}
	for i = 1, 14 do
		local len = 4 + (i % 3) * 1.6
		local r = part({ Size = Vector3.new(0.25 + (i % 2) * 0.2, len, 0.05), Material = Enum.Material.Neon, Color = Color3.fromHSV((i / 14) % 1, 0.45, 1), Transparency = 1, CFrame = torso.CFrame })
		table.insert(parts, r)
		table.insert(rays, { Part = r, Angle = (i / 14) * math.pi * 2, Len = len, Hue = i / 14 })
	end
	local function behind()
		local at = torso.Position
		local d = cam and (at - cam.CFrame.Position) or root.CFrame.LookVector * -1
		if d.Magnitude < 0.01 then
			d = Vector3.new(0, 0, 1)
		end
		-- faces the camera, sitting a little behind him
		return CFrame.lookAt(at + d.Unit * 0.9, at - d.Unit)
	end

	-- A flash for the camera, if it's close enough to see it.
	local flash
	if cam and (cam.CFrame.Position - root.Position).Magnitude < 100 then
		flash = Instance.new("ColorCorrectionEffect")
		flash.TintColor = Color3.fromRGB(255, 246, 225)
		flash.Parent = Lighting
	end

	local start, fade = os.clock(), nil
	local job = VFXLib.animate(1e6, function()
		local t = os.clock() - start
		local out = fade and math.clamp(1 - (os.clock() - fade) / 0.45, 0, 1) or 1
		local grow = 1 - (1 - math.clamp(t / 0.6, 0, 1)) ^ 3
		local pulse = 0.5 + 0.5 * math.sin(t * 3)
		glow.FillColor = Color3.fromRGB(255, 244, 205):Lerp(Color3.fromRGB(130, 255, 160), pulse * 0.6)
		glow.FillTransparency = 1 - (0.45 + 0.15 * pulse) * grow * out
		glow.OutlineColor = Color3.fromHSV((t * 0.5) % 1, 0.65, 1)
		glow.OutlineTransparency = 1 - grow * out
		light.Brightness = (3 + pulse * 1.5) * grow * out
		sparkle.Rate = fade and 0 or 40 * grow
		if torso.Parent then
			local at = behind()
			for _, r in ipairs(rays) do
				local a = r.Angle + t * 0.6
				local len = r.Len * grow * out * (1 + math.sin(t * 4 + r.Angle * 3) * 0.18)
				r.Part.Size = Vector3.new(r.Part.Size.X, math.max(len, 0.05), r.Part.Size.Z)
				r.Part.CFrame = at * CFrame.Angles(0, 0, a) * CFrame.new(0, len / 2 + 0.6, 0)
				r.Part.Color = Color3.fromHSV((r.Hue + t * 0.25) % 1, 0.45, 1)
				r.Part.Transparency = 1 - 0.5 * grow * out * (0.7 + 0.3 * math.sin(t * 6 + r.Angle * 5))
			end
		end
		if flash then
			local f = math.clamp(1 - t / 0.9, 0, 1)
			flash.Brightness = 0.35 * f * f
			flash.Contrast = 0.1 * f
		end
		if fade and out <= 0 then
			alive = false
		end
	end)
	-- Tidy up once faded (or if the character goes away).
	task.spawn(function()
		while alive and character.Parent do
			task.wait(0.2)
		end
		VFXLib.cancel(job)
		for _, p in ipairs(parts) do
			p:Destroy()
		end
		glow:Destroy()
		light:Destroy()
		sparkle:Destroy()
		if flash then
			flash:Destroy()
		end
	end)
	return function()
		fade = fade or os.clock()
	end
end

local function startPose(character, id)
	local entry = entryOf(id)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not entry or not root then
		return
	end
	stopPose(character)
	local prev = TuskAnimation.currentHold and TuskAnimation.currentHold(character)
	TuskAnimation.hold(character, entry.Pose)
	TuskAnimation.play(character, entry.Seq)
	local letters, labels = menacing(root, entry.Color or PURPLE)
	posing[character] = { Entry = entry, Prev = prev, Start = os.clock(), Letters = letters, Labels = labels, Root = root }
	if entry.Aura == "UltimateLife" then
		task.delay(4.75, function()
			local p = posing[character]
			if p and p.Letters == letters then
				local ok, stop = pcall(ultimateLife, character, root)
				if ok then
					p.Aura = stop
				else
					warn("[Spin] Ultimate life form aura: " .. tostring(stop))
				end
			end
		end)
	end
	task.delay(entry.Rise and 5.0 or 0.3, function()
		if posing[character] and posing[character].Letters == letters then
			line(character, entry.Line, entry.Color or PURPLE)
		end
	end)
end
EmoteClient.start = startPose

local function stepPoses()
	local t = os.clock()
	for character, p in pairs(posing) do
		local root = p.Root
		if not character.Parent or not root.Parent then
			stopPose(character)
		else
			-- The letters fade in (after the rise for Kars) and throb.
			local since = t - p.Start
			local delay = p.Entry.Rise and 4.8 or 0.2
			local show = math.clamp((since - delay) / 0.5, 0, 1)
			for k, l in ipairs(p.Labels) do
				l.Label.TextTransparency = 1 - show
				l.Label.TextStrokeTransparency = 1 - show
				l.Label.Position = UDim2.new(l.Base[1], 0, l.Base[2], math.sin(t * 3 + k) * 6)
			end
			-- Moving or jumping ends it (after a moment, so the pose can start).
			local v = root.AssemblyLinearVelocity
			if since > 0.4 and (Vector3.new(v.X, 0, v.Z).Magnitude > 2.5 or v.Y > 6) then
				stopPose(character)
			end
		end
	end
end

---------------------------------------------------------------------------
-- The wheel
---------------------------------------------------------------------------
local function setHover(i)
	hovered = i
	for k, s in ipairs(slots) do
		local on = k == i
		s.Frame.BackgroundColor3 = on and (cfg.List[k].Color or C.GOLD) or C.WOOD
		s.Frame.Size = on and UDim2.fromOffset(122, 64) or UDim2.fromOffset(110, 56)
	end
	local e = i and cfg.List[i]
	centerName.Text = e and e.Name or "POSE"
	centerLine.Text = e and e.Line or "PICK ONE"
end

local function choose(i)
	local e = i and cfg.List[i]
	if e then
		Remote:FireServer(e.Id)
	end
end

local function openWheel(v)
	wheelOpen = v
	wheel.Visible = v
	if v then
		setHover(nil)
		UITheme.pop(wheel)
	end
end

local function buildWheel()
	wheel = UITheme.new("Frame", { Name = "PoseWheel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 420), BackgroundTransparency = 1, Visible = false, ZIndex = 50 }, gui)
	local hub = UITheme.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(150, 150), BackgroundColor3 = Color3.fromRGB(40, 20, 50), BackgroundTransparency = 0.15, ZIndex = 50 }, wheel)
	UITheme.corner(hub, 75)
	UITheme.stroke(hub, C.GOLD, 3)
	centerName = UITheme.label(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(130, 34), Text = "POSE", Font = F.Title, TextColor3 = C.GOLD, ZIndex = 51 })
	centerLine = UITheme.label(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.68), Size = UDim2.fromOffset(124, 40), Text = "PICK ONE", Font = F.Body, TextWrapped = true, TextColor3 = C.PAPER, ZIndex = 51 })
	for i, e in ipairs(cfg.List or {}) do
		local a = (i - 1) / #cfg.List * math.pi * 2
		local x, y = math.sin(a) * 150, -math.cos(a) * 150
		local f = UITheme.new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(110, 56), BackgroundColor3 = C.WOOD, AutoButtonColor = false, Text = "", ZIndex = 52 }, wheel)
		UITheme.corner(f, 10)
		UITheme.stroke(f, e.Color or C.GOLD, 3)
		UITheme.label(f, { Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 26), Text = e.Name, Font = F.Title, TextColor3 = C.PAPER, ZIndex = 53 })
		UITheme.label(f, { Position = UDim2.fromOffset(6, 30), Size = UDim2.new(1, -12, 0, 18), Text = "ゴゴゴ", Font = Enum.Font.GothamBlack, TextColor3 = e.Color or C.GOLD, ZIndex = 53 })
		f.MouseEnter:Connect(function()
			setHover(i)
		end)
		f.Activated:Connect(function()
			choose(i)
			openWheel(false)
		end)
		slots[i] = { Frame = f, Angle = a }
	end
end

-- Hold B: point with the mouse; let go to pose.
local function stepWheel()
	if not wheelOpen or not UserInputService.KeyboardEnabled then
		return
	end
	local m = UserInputService:GetMouseLocation()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local c = cam.ViewportSize / 2
	local d = m - c
	if d.Magnitude < 60 then
		return
	end
	local a = math.atan2(d.X, -d.Y) % (math.pi * 2)
	local n = #cfg.List
	local i = math.floor(a / (math.pi * 2) * n + 0.5) % n + 1
	if i ~= hovered then
		setHover(i)
	end
end

function EmoteClient.init()
	if cfg.Enabled == false then
		return
	end
	Remote = Net.get("Emote")
	gui = UITheme.new("ScreenGui", { Name = "SpinPoses", ResetOnSpawn = false, DisplayOrder = 11 }, player:WaitForChild("PlayerGui"))
	-- Top right, under OUTFITS, VFX and RAID.
	button = UITheme.button(gui, "POSES (B)", Color3.fromRGB(110, 50, 150), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 120), Size = UDim2.fromOffset(130, 30), ZIndex = 30 })
	button.MouseButton1Click:Connect(function()
		openWheel(not wheelOpen)
	end)
	buildWheel()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == (cfg.Key or Enum.KeyCode.B) then
			openWheel(true)
		elseif input.KeyCode == (cfg.Gamepad or Enum.KeyCode.ButtonSelect) then
			openWheel(not wheelOpen)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == (cfg.Key or Enum.KeyCode.B) and wheelOpen then
			local pick = hovered
			openWheel(false)
			choose(pick)
		end
	end)
	Remote.OnClientEvent:Connect(function(kind, data)
		if kind == "Pose" and typeof(data) == "table" and typeof(data.Character) == "Instance" then
			startPose(data.Character, data.Id)
		end
	end)
	-- Any move (M1, ability, ultimate) by someone posing ends their pose.
	Net.get("TuskFX").OnClientEvent:Connect(function(_, data)
		if typeof(data) == "table" and typeof(data.Character) == "Instance" and posing[data.Character] then
			stopPose(data.Character)
		end
	end)
	RunService.RenderStepped:Connect(function()
		stepWheel()
		stepPoses()
	end)
end

return EmoteClient
```
