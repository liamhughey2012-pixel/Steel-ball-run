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

**What it does:** THE JOJO POSE EMOTE WHEEL (server: EmoteService, remote "Emote"; the poses: TuskConfig.Emotes.List, TuskAnimation "Pose..." / "KarsRise"). hold B (or tap POSES at the top right; ButtonSelect on a gamepad): a wheel of 8 poses: JOTARO, JOSUKE (PART 4), JOHNNY, JOSEPH, KARS RISES, GIORNO, DIO, PUCCI. Point at one and let go (or click / tap it) the pose plays on your character for everyone: a snap into the pose with an overshoot. KARS RISES is the whole clip: on his back, sitting up, kneeling, standing tall, head back, then THE ULTIMATE LIFE FORM: arms spread, a blinding sun behind him, rainbow rays, crystal spikes bursting from the ground and a rainbow glow on his outline ゴゴゴゴ letters float round whoever is posing, and their line shows over their head ("YARE YARE DAZE") moving, jumping or attacking ends it (their old stance comes back)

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
	    arms spread, a blinding sun behind him, rainbow rays, crystal spikes
	    bursting from the ground and a rainbow glow on his outline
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
-- THE ULTIMATE LIFE FORM (end of KARS RISES): a blinding sun right behind
-- him, rainbow light rays turning round it, crystal spikes bursting up out
-- of the ground in front, a rainbow outline glow, and a flash for anyone
-- watching close by. Returns a function that fades it all out.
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
	local function add(p)
		table.insert(parts, p)
		return p
	end
	-- Ground under him (for the crystals).
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, VFXLib.Folder }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params)
	local groundY = hit and hit.Position.Y or (root.Position.Y - 3)
	-- Everything is laid out from this viewer's camera (each client draws its
	-- own): the sun always sits on the far side of Kars, so it backlights him
	-- from wherever you watch, and the crystals rise in the foreground.
	local cam = workspace.CurrentCamera
	local function toward()
		local d = cam and (root.Position - cam.CFrame.Position) or root.CFrame.LookVector
		d = Vector3.new(d.X, 0, d.Z)
		if d.Magnitude < 0.01 then
			d = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		end
		return d.Magnitude > 0.01 and d.Unit or Vector3.new(0, 0, -1)
	end
	local feet = Vector3.new(root.Position.X, groundY, root.Position.Z)
	-- base looks back at the camera: its -Z is the viewer's side, +Z the far side.
	local base = CFrame.lookAt(feet, feet - toward())
	local function sunFrame()
		return CFrame.lookAt(feet, feet - toward()) * CFrame.new(2, 8.5, 11)
	end

	-- The sun: layered glowing balls, white-hot core to orange haze.
	local sunAt = sunFrame()
	local layers = {
		{ 5, Color3.fromRGB(255, 255, 250), 0 },
		{ 9, Color3.fromRGB(255, 250, 215), 0.35 },
		{ 15, Color3.fromRGB(255, 226, 140), 0.6 },
		{ 20, Color3.fromRGB(255, 190, 110), 0.8 },
		{ 28, Color3.fromRGB(255, 150, 120), 0.9 },
	}
	local suns = {}
	for _, l in ipairs(layers) do
		local b = add(part({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.1, Material = Enum.Material.Neon, Color = l[2], Transparency = 1, CFrame = sunAt }))
		table.insert(suns, { Part = b, Size = l[1], T = l[3] })
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 236, 190)
	light.Range = 40
	light.Brightness = 0
	light.Shadows = false
	light.Parent = suns[1].Part

	-- Rainbow rays turning slowly round the sun, in the plane behind him.
	local rays = {}
	for i = 1, 16 do
		local len = 18 + (i % 3) * 7
		local r = add(part({ Size = Vector3.new(0.5 + (i % 2) * 0.5, len, 0.1), Material = Enum.Material.Neon, Color = Color3.fromHSV((i / 16) % 1, 0.55, 1), Transparency = 1, CFrame = sunAt }))
		table.insert(rays, { Part = r, Angle = (i / 16) * math.pi * 2, Len = len, Hue = i / 16 })
	end

	-- Crystal spikes bursting up in an arc in front of him.
	local crystals = {}
	local rng = Random.new()
	for i = 1, 22 do
		local side = (i / 22) * 2 - 1
		-- (none straight between you and him: a gap in the middle)
		local ang = (side < 0 and -1 or 1) * (0.5 + math.abs(side) * 1.3)
		local dist = rng:NextNumber(6, 11)
		local h = rng:NextNumber(1.8, 4.8)
		local w = rng:NextNumber(0.7, 1.4)
		local tint = ({ Color3.fromRGB(200, 245, 255), Color3.fromRGB(235, 210, 255), Color3.fromRGB(190, 255, 230), Color3.fromRGB(255, 230, 245) })[i % 4 + 1]
		local at = base * CFrame.new(math.sin(ang) * dist, 0, -math.cos(ang) * dist)
		local tilt = CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.35, 0.35)) * CFrame.Angles(0, math.pi / 4, 0)
		local shell = add(part({ Size = Vector3.new(w, h, w), Material = Enum.Material.Glass, Color = tint, Transparency = 0.35, Reflectance = 0.25, CFrame = at * CFrame.new(0, -h, 0) }))
		local core = add(part({ Size = Vector3.new(w * 0.35, h * 0.92, w * 0.35), Material = Enum.Material.Neon, Color = tint, Transparency = 0.25, CFrame = at * CFrame.new(0, -h, 0) }))
		table.insert(crystals, { Shell = shell, Core = core, At = at, Tilt = tilt, H = h, Delay = math.abs(side) * 0.35 + rng:NextNumber(0, 0.15) })
	end

	-- Rainbow outline glow on Kars himself.
	local glow = Instance.new("Highlight")
	glow.FillColor = Color3.fromRGB(120, 255, 150)
	glow.FillTransparency = 1
	glow.OutlineTransparency = 1
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Adornee = character
	glow.Parent = VFXLib.Folder

	-- A flash for the camera, if it's close enough to see it.
	local flash
	if cam and (cam.CFrame.Position - root.Position).Magnitude < 140 then
		flash = Instance.new("ColorCorrectionEffect")
		flash.TintColor = Color3.fromRGB(255, 244, 220)
		flash.Parent = Lighting
	end

	local start, fade = os.clock(), nil
	local job = VFXLib.animate(1e6, function()
		local t = os.clock() - start
		local out = fade and math.clamp(1 - (os.clock() - fade) / 0.45, 0, 1) or 1
		local grow = 1 - (1 - math.clamp(t / 0.7, 0, 1)) ^ 3
		local throb = 1 + math.sin(t * 5) * 0.04
		-- Follow the camera round, smoothly.
		sunAt = sunAt:Lerp(sunFrame(), 0.12)
		for k, sb in ipairs(suns) do
			sb.Part.CFrame = sunAt * CFrame.new(0, 0, (k - 1) * 0.6)
			sb.Part.Size = Vector3.one * sb.Size * grow * throb
			sb.Part.Transparency = 1 - (1 - sb.T) * grow * out
		end
		light.Brightness = 6 * grow * out
		local spin = t * 0.35
		for _, r in ipairs(rays) do
			local a = r.Angle + spin
			local len = r.Len * grow * (1 + math.sin(t * 3 + r.Angle * 3) * 0.12)
			r.Part.Size = Vector3.new(r.Part.Size.X, math.max(len, 0.1), r.Part.Size.Z)
			r.Part.CFrame = sunAt * CFrame.Angles(0, 0, a) * CFrame.new(0, len / 2 + 2, 0)
			r.Part.Color = Color3.fromHSV((r.Hue + t * 0.25) % 1, 0.5, 1)
			r.Part.Transparency = 1 - 0.55 * grow * out * (0.75 + 0.25 * math.sin(t * 6 + r.Angle * 5))
		end
		for _, c in ipairs(crystals) do
			local e = math.clamp((t - c.Delay) / 0.22, 0, 1)
			e = 1 - (1 - e) ^ 3
			local sink = (1 - e) + (1 - out)
			local cf = c.At * CFrame.new(0, -c.H * sink + c.H / 2 - 0.4, 0) * c.Tilt
			c.Shell.CFrame = cf
			c.Core.CFrame = cf
			c.Shell.Transparency = 0.35 + 0.65 * (1 - out)
			c.Core.Transparency = 0.25 + 0.75 * (1 - out) + math.sin(t * 4 + c.Delay * 20) * 0.1
		end
		glow.OutlineColor = Color3.fromHSV((t * 0.5) % 1, 0.7, 1)
		glow.OutlineTransparency = 1 - grow * out
		glow.FillTransparency = 1 - 0.18 * grow * out
		if flash then
			local f = math.clamp(1 - t / 1.1, 0, 1)
			flash.Brightness = 0.45 * f * f
			flash.Contrast = 0.15 * f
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
