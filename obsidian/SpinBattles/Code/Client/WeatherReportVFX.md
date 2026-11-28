---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX"
updated: 2026-11-22
---
# WeatherReportVFX

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX` |
| **Exact name** | `WeatherReportVFX` (capitals matter) |

**What it does:** Client visuals for WEATHER REPORT. Blocky. the Stand (WeatherReportStand) floats behind him with a pale aura; he stands tall and calm WEATHER REPORT COMBO: punches with white gust streaks; the 4th is a GUST: a fan of wind streaks blasting forward LIGHTNING: a dark thundercloud gathers over the target (it follows them), then a jagged white-blue bolt and a flash. In the rain it's bigger and jumps on to a second enemy CLOUD SUIT: cloud puffs swirl round him while it lasts CYCLONE: a spinning funnel of wind rings tears along the ground; anyone it lifts gets a burst of dust HEAVY WEATHER (ultimate): a short cutscene for him (from behind and below as he raises his arms and the RAINBOW arcs across the sky; TuskConfig.Cutscenes.HeavyWeather). Everyone near sees the sky darken and the rainbow. Those caught get a snail SHELL on their back, a slime trail, and (for them) a slow greenish tint: "SNAIL..."

## How to add it
1. In Studio's Explorer, find **TuskActVFX** (StarterPlayer › StarterPlayerScripts › SpinClient › TuskActVFX).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **WeatherReportVFX**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	TuskActVFX.WeatherReportVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.WeatherReportVFX)

	Client visuals for WEATHER REPORT. Blocky.
	  * the Stand (WeatherReportStand) floats behind him with a pale aura;
	    he stands tall and calm
	  * WEATHER REPORT COMBO: punches with white gust streaks; the 4th is a
	    GUST: a fan of wind streaks blasting forward
	  * LIGHTNING: a dark thundercloud gathers over the target (it follows
	    them), then a jagged white-blue bolt and a flash. In the rain it's
	    bigger and jumps on to a second enemy
	  * CLOUD SUIT: cloud puffs swirl round him while it lasts
	  * CYCLONE: a spinning funnel of wind rings tears along the ground;
	    anyone it lifts gets a burst of dust
	  * HEAVY WEATHER (ultimate): a short cutscene for him (from behind and
	    below as he raises his arms and the RAINBOW arcs across the sky;
	    TuskConfig.Cutscenes.HeavyWeather). Everyone near sees the sky
	    darken and the rainbow. Those caught get a snail SHELL on their back,
	    a slime trail, and (for them) a slow greenish tint: "SNAIL..."
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local TuskStandModels = require(Shared.TuskStandModels)
local VFXLib = require(script.Parent.Parent.VFXLib)
local CameraFX = require(script.Parent.Parent.CameraFX)
local TuskVFX = require(script.Parent.Parent.TuskVFX)
local TuskAnimation = require(script.Parent.Parent.TuskAnimation)
local Common = require(script.Parent.Parent.TuskActCommon)
local Fighters = require(script.Parent.Parent.Fighters)
local TuskStand = require(script.Parent.Parent.TuskStand)
local Cutscenes = require(script.Parent.Parent.Cutscenes)
local WeatherReportStand = require(script.Parent.WeatherReportStand)

local WeatherReportVFX = {}
local ACT = 35
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

TuskStandModels.register(ACT, WeatherReportStand.build, { Aura = WeatherReportStand.Aura, AuraLight = WeatherReportStand.AuraLight, Offset = WeatherReportStand.Offset })

local WIND = Color3.fromRGB(235, 242, 255)
local BOLT = Color3.fromRGB(220, 236, 255)
local STORM = Color3.fromRGB(70, 76, 96)
local STORM_LIGHT = Color3.fromRGB(110, 116, 136)
local SKY = Color3.fromRGB(170, 200, 235)
local RAINBOW = {
	Color3.fromRGB(240, 70, 70), Color3.fromRGB(250, 150, 60), Color3.fromRGB(250, 230, 80),
	Color3.fromRGB(110, 210, 100), Color3.fromRGB(80, 170, 240), Color3.fromRGB(90, 90, 210), Color3.fromRGB(170, 90, 210),
}
local SHELL = Color3.fromRGB(176, 120, 70)
local SHELL_DARK = Color3.fromRGB(110, 70, 40)

local stanced = {}
local lastUltCut

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function isMe(character)
	return character ~= nil and localPlayer ~= nil and character == localPlayer.Character
end

local function nearMe(pos, range)
	local r = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	return r ~= nil and (r.Position - pos).Magnitude <= range
end

local function label(adornee, text, color, duration, size, offset)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 240, (size or 240) / 5)
	bb.StudsOffset = offset or Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	local base = bb.StudsOffset
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = base + Vector3.new(0, a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

local function rootPos(model)
	local r = model and model.Parent and model:FindFirstChild("HumanoidRootPart")
	return r and r.Position or nil
end

-- White wind streaks blowing along `dir` from `at`.
local function gust(at, dir, count, length, spread)
	for k = 1, count do
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local off = side * ((math.random() - 0.5) * (spread or 2)) + Vector3.new(0, (math.random() - 0.3) * (spread or 2) * 0.6, 0)
		local p = VFXLib.part({ Size = Vector3.new(0.08, 0.08, length or 3), Color = WIND, Material = Enum.Material.Neon, Transparency = 0.3 })
		local start = at + off
		task.delay(k * 0.015, function()
			VFXLib.animate(0.28, function(a)
				local c = start + dir * (a * (length or 3) * 2.2)
				p.CFrame = CFrame.lookAt(c, c + dir)
				p.Transparency = 0.3 + 0.7 * a
			end, function()
				p:Destroy()
			end)
		end)
	end
end

-- A jagged bolt from `a` to `b`.
local function bolt(a, b, width, time)
	local segs = 7
	local parts = {}
	local prev = a
	for k = 1, segs do
		local t = k / segs
		local p = a:Lerp(b, t)
		if k < segs then
			p = p + Vector3.new((math.random() - 0.5) * 2.2, 0, (math.random() - 0.5) * 2.2)
		end
		local len = (p - prev).Magnitude
		local part = VFXLib.part({ Size = Vector3.new(width, width, len + width), CFrame = CFrame.lookAt((p + prev) / 2, p), Color = BOLT, Material = Enum.Material.Neon, Transparency = 0 })
		table.insert(parts, part)
		prev = p
	end
	local light = Instance.new("PointLight")
	light.Color = BOLT
	light.Range = 24
	light.Brightness = 6
	light.Parent = parts[#parts]
	VFXLib.animate(time or 0.35, function(t)
		local flick = (math.floor(t * 20) % 2 == 0) and 0 or 0.4
		for _, p in ipairs(parts) do
			p.Transparency = math.min(1, t + flick * (1 - t))
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

-- A dark thundercloud (a heap of grey puffs) that follows `getPos`.
local function thundercloud(getPos, time, size)
	local puffs = {}
	for k = 1, 9 do
		local a = k / 9 * math.pi * 2
		local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (size or 3) * (0.6 + (k % 3) * 0.2), Color = k % 2 == 0 and STORM or STORM_LIGHT, Transparency = 1 })
		p.Shape = Enum.PartType.Ball
		puffs[k] = { Part = p, Off = Vector3.new(math.cos(a) * (size or 3) * 0.6, (k % 3) * 0.4, math.sin(a) * (size or 3) * 0.6) }
	end
	local last
	VFXLib.animate(time, function(a)
		local at = getPos() or last
		if not at then
			return
		end
		last = at
		local grow = math.min(1, a * 3)
		for _, q in ipairs(puffs) do
			q.Part.CFrame = CFrame.new(at + Vector3.new(0, 14, 0) + q.Off * (0.5 + 0.5 * grow))
			q.Part.Transparency = a > 0.85 and 0.15 + (a - 0.85) / 0.15 * 0.85 or 1 - 0.85 * grow
		end
	end, function()
		for _, q in ipairs(puffs) do
			q.Part:Destroy()
		end
	end)
end

-- A snail shell on someone's back and a slime trail, for `time` seconds.
local function snailShell(target, time)
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	local shell = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.4, 2.4, 2.4), Color = SHELL, Transparency = 1 })
	shell.Shape = Enum.PartType.Ball
	local swirl = {}
	for k = 1, 3 do
		swirl[k] = VFXLib.part({ Size = Vector3.new(0.12, 2.4 - k * 0.6, 2.4 - k * 0.6), Color = SHELL_DARK, Transparency = 1 })
	end
	local nextSlime = 0
	VFXLib.animate(time, function(a)
		if not tr.Parent then
			return
		end
		local grow = math.min(1, a * 4)
		local cf = tr.CFrame * CFrame.new(0, 0.9, 1.0 + 0.3 * grow)
		shell.Size = Vector3.new(2.4, 2.4, 2.4) * (0.3 + 0.7 * grow)
		shell.CFrame = cf
		local fadeOut = a > 0.9 and (a - 0.9) / 0.1 or 0
		shell.Transparency = fadeOut
		for k, s in ipairs(swirl) do
			s.CFrame = cf * CFrame.new(0.05 + k * 0.1, 0, 0) * CFrame.Angles(a * 3, 0, 0)
			s.Size = Vector3.new(0.12, (2.4 - k * 0.6) * (0.3 + 0.7 * grow), (2.4 - k * 0.6) * (0.3 + 0.7 * grow))
			s.Transparency = math.max(0.1, fadeOut)
		end
		if os.clock() >= nextSlime then
			nextSlime = os.clock() + 0.25
			local slime = VFXLib.part({ Size = Vector3.new(1.4, 0.05, 1.4), CFrame = CFrame.new(tr.Position - Vector3.new(0, 2.9, 0)), Color = Color3.fromRGB(200, 230, 180), Material = Enum.Material.Glass, Transparency = 0.4 })
			VFXLib.animate(1.5, function(b)
				slime.Transparency = 0.4 + 0.6 * b
			end, function()
				slime:Destroy()
			end)
		end
	end, function()
		shell:Destroy()
		for _, s in ipairs(swirl) do
			s:Destroy()
		end
	end)
end

local function rainbowArc(center, radius, time, right)
	right = right or Vector3.new(1, 0, 0)
	local bands = {}
	local segs = 18
	for b, color in ipairs(RAINBOW) do
		local r = radius * 0.9 - (b - 1) * 1.6
		for k = 1, segs do
			local a0, a1 = (k - 1) / segs * math.pi, k / segs * math.pi
			local p0 = center + right * (math.cos(a0) * r) + Vector3.new(0, math.sin(a0) * r * 0.55, 0)
			local p1 = center + right * (math.cos(a1) * r) + Vector3.new(0, math.sin(a1) * r * 0.55, 0)
			local part = VFXLib.part({ Size = Vector3.new(1.6, 1.6, (p1 - p0).Magnitude + 0.3), CFrame = CFrame.lookAt((p0 + p1) / 2, p1), Color = color, Material = Enum.Material.Neon, Transparency = 1 })
			table.insert(bands, { Part = part, K = k })
		end
	end
	VFXLib.animate(time, function(a)
		local grow = math.min(1, a * 3)
		for _, q in ipairs(bands) do
			local shown = q.K / segs <= grow
			local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
			q.Part.Transparency = shown and (0.35 + 0.65 * fadeOut) or 1
		end
	end, function()
		for _, q in ipairs(bands) do
			q.Part:Destroy()
		end
	end)
end

local function darkenSky(time, amount)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "HeavyWeatherSky"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.15 and a / 0.15 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.Brightness = -0.12 * amount * k
		cc.Saturation = -0.3 * amount * k
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(200, 210, 240), k * amount)
	end, function()
		cc:Destroy()
	end)
end

local function snailTint(time)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "HeavyWeatherSnail"
	cc.Parent = game:GetService("Lighting")
	VFXLib.animate(time, function(a)
		local k = a < 0.1 and a / 0.1 or (a > 0.85 and (1 - a) / 0.15 or 1)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(210, 235, 190), k)
		cc.Saturation = -0.2 * k
	end, function()
		cc:Destroy()
	end)
end

---------------------------------------------------------------------------
-- The ultimate's cutscene (for him)
---------------------------------------------------------------------------
local function ultCutscene(character, time)
	local cc = TuskConfig.Cutscenes or {}
	if cc.Enabled == false or cc.HeavyWeather == false or (lastUltCut and os.clock() - lastUltCut < 8) then
		return false
	end
	local root = Common.rootOf(character)
	if not root then
		return false
	end
	lastUltCut = os.clock()
	local ok = Cutscenes.play({
		-- From behind and below, looking up past him at the sky.
		{ From = function()
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 7 + root.CFrame.RightVector * 2 - Vector3.new(0, 1.5, 0), root.Position + root.CFrame.LookVector * 10 + Vector3.new(0, 14, 0)) or nil
		end, To = function()
			return root.Parent and CFrame.lookAt(root.Position - root.CFrame.LookVector * 9 + root.CFrame.RightVector * 2.6 - Vector3.new(0, 1.8, 0), root.Position + root.CFrame.LookVector * 10 + Vector3.new(0, 18, 0)) or nil
		end, Time = time, FOV = { 60, 72 }, Title = "HEAVY WEATHER", Subtitle = "WEATHER REPORT", Color = SKY },
	}, { Priority = 2, Skippable = true })
	return ok
end
WeatherReportVFX.ultCutscene = ultCutscene

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onM1(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if not root then
		return
	end
	local index = data.Index or 1
	TuskAnimation.play(character, "WR_M1_" .. math.clamp(index, 1, 4))
	TuskStand.action(character, "Lunge", { Target = CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.9, -3.4), Duration = 0.28 })
	VFXLib.sound(sounds.Swing, root, 0.5, 1.0 + index * 0.05)
	local look = root.CFrame.LookVector
	if index == 4 then
		gust((root.CFrame * CFrame.new(0, 0.6, -1.5)).Position, look, 14, 3.5, 4)
		label(character:FindFirstChild("Head"), "GUST!", WIND, 0.7, 150)
	else
		gust((root.CFrame * CFrame.new(index % 2 == 0 and -0.6 or 0.6, 0.8, -1.8)).Position, look, 4, 2, 1.2)
	end
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Lightning" then
		local target = typeof(data.Target) == "Instance" and data.Target or nil
		if phase == "Cloud" and target then
			if character then
				TuskAnimation.play(character, "WRLightning")
			end
			thundercloud(function()
				return rootPos(target)
			end, (data.Windup or 0.45) + 0.6, data.Rain and 4 or 3)
			if character then
				label(character:FindFirstChild("Head"), data.Rain and "THUNDERSTORM!" or "LIGHTNING!", BOLT, 1.0, 220)
			end
		elseif phase == "Strike" and target then
			local p = rootPos(target)
			if p then
				bolt(p + Vector3.new(0, 14, 0), p + Vector3.new(0, -2.5, 0), data.Rain and 0.6 or 0.4, 0.35)
				TuskVFX.CreateImpactStar(p, { Size = data.Rain and 5 or 4, Rays = 10, Color = BOLT, Color2 = SKY, Duration = 0.2 })
				VFXLib.burst(p - Vector3.new(0, 2.5, 0), { Count = 10, Color = BOLT, Speed = 14, Lifetime = 0.3 })
				CameraFX.shakeAt(p, 0.6, 50)
				if isMe(character) or Players:GetPlayerFromCharacter(target) == localPlayer then
					CameraFX.impactFrame(Color3.new(1, 1, 1))
				end
				local chain = typeof(data.Chain) == "Instance" and data.Chain or nil
				local cp = chain and rootPos(chain)
				if cp then
					bolt(p + Vector3.new(0, 0.5, 0), cp + Vector3.new(0, 0.5, 0), 0.3, 0.3)
					TuskVFX.CreateImpactStar(cp, { Size = 3.5, Rays = 8, Color = BOLT, Color2 = SKY, Duration = 0.18 })
				end
			end
		elseif phase == "Miss" and data.Position then
			bolt(data.Position + Vector3.new(0, 14, 0), data.Position - Vector3.new(0, 2.5, 0), 0.3, 0.25)
		end
	elseif move == "CloudSuit" then
		if phase == "On" and character and root then
			TuskAnimation.play(character, "WRCloud")
			label(character:FindFirstChild("Head"), "CLOUD SUIT", WIND, 1.0, 200)
			local time = data.Time or 5
			local puffs = {}
			for k = 1, 10 do
				local p = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1) * (1.2 + (k % 3) * 0.4), Color = k % 2 == 0 and Color3.fromRGB(250, 250, 255) or Color3.fromRGB(220, 224, 240), Transparency = 1 })
				p.Shape = Enum.PartType.Ball
				puffs[k] = p
			end
			VFXLib.animate(time, function(a)
				local r = Common.rootOf(character)
				if not r then
					return
				end
				local grow = math.min(1, a * 6)
				local fadeOut = a > 0.85 and (a - 0.85) / 0.15 or 0
				for k, p in ipairs(puffs) do
					local ang = k / #puffs * math.pi * 2 + a * time * 1.6
					local y = -1.8 + (k % 5) * 0.9
					p.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(ang) * 1.9, y, math.sin(ang) * 1.9))
					p.Transparency = math.min(1, 1 - 0.6 * grow + 0.6 * fadeOut)
				end
			end, function()
				for _, p in ipairs(puffs) do
					p:Destroy()
				end
			end)
		end
	elseif move == "Cyclone" then
		if phase == "Wind" and character then
			TuskAnimation.play(character, "WRCyclone")
			TuskStand.action(character, "Lunge", { Target = CFrame.new(0, 0.6, -3), Duration = (data.Windup or 0.25) + 0.3 })
		elseif phase == "Go" and data.From and data.Direction then
			local from, dir = data.From, data.Direction
			local dist, time, radius = data.Distance or 32, data.Time or 1.1, data.Radius or 5.5
			local rings = {}
			for k = 1, 6 do
				local segs = {}
				for j = 1, 8 do
					segs[j] = VFXLib.part({ Size = Vector3.new(0.18, 0.18, 1), Color = WIND, Material = Enum.Material.Neon, Transparency = 0.3 })
				end
				rings[k] = segs
			end
			local ground = Vector3.new(0, -2.6, 0)
			VFXLib.animate(time + 0.2, function(a)
				local at = from + dir * dist * math.min(1, a * (time + 0.2) / time) + ground
				for k, segs in ipairs(rings) do
					local r = radius * (0.35 + k * 0.13)
					local y = k * 1.2
					for j, p in ipairs(segs) do
						local a0 = j / 8 * math.pi * 2 + a * 30 + k
						local a1 = a0 + math.pi / 4
						local p0 = at + Vector3.new(math.cos(a0) * r, y, math.sin(a0) * r)
						local p1 = at + Vector3.new(math.cos(a1) * r, y, math.sin(a1) * r)
						p.Size = Vector3.new(0.18, 0.18, (p1 - p0).Magnitude)
						p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						p.Transparency = a > 0.8 and 0.3 + (a - 0.8) / 0.2 * 0.7 or 0.3
					end
				end
			end, function()
				for _, segs in ipairs(rings) do
					for _, p in ipairs(segs) do
						p:Destroy()
					end
				end
			end)
			if character and isMe(character) then
				label(character:FindFirstChild("Head"), "CYCLONE!", WIND, 1.0, 200)
			end
		elseif phase == "Lift" and typeof(data.Target) == "Instance" then
			local p = rootPos(data.Target)
			if p then
				VFXLib.burst(p - Vector3.new(0, 2, 0), { Count = 12, Color = Color3.fromRGB(220, 200, 160), Speed = 12, Lifetime = 0.5, Acceleration = Vector3.new(0, 20, 0) })
			end
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Rainbow" and character and root then
		TuskAnimation.play(character, "WRHeavy")
		local seen = isMe(character) or nearMe(root.Position, (data.Radius or 55) + 30)
		if isMe(character) then
			ultCutscene(character, data.Windup or 1.0)
		else
			label(character:FindFirstChild("Head"), "HEAVY WEATHER", SKY, 1.4, 280)
		end
		if seen then
			darkenSky((data.Windup or 1) + 7, isMe(character) and 0.7 or 1)
			local center = root.Position + root.CFrame.LookVector * 18 + Vector3.new(0, 4, 0)
			rainbowArc(center, data.Radius or 55, (data.Windup or 1) + 7, root.CFrame.RightVector)
		end
	elseif data.Phase == "Snails" then
		for _, target in ipairs(data.Targets or {}) do
			if typeof(target) == "Instance" then
				snailShell(target, data.Time or 6)
				label(target:FindFirstChild("Head"), "SNAIL...", Color3.fromRGB(200, 230, 170), 1.6, 200)
				if Players:GetPlayerFromCharacter(target) == localPlayer then
					snailTint(data.Time or 6)
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------------
local function stepStance()
	for _, fighter in ipairs(Fighters.list()) do
		local character = fighter.Character
		if character then
			local want = character:GetAttribute("TuskAct") == ACT
			if want and not stanced[character] then
				stanced[character] = true
				TuskAnimation.hold(character, "WRStance")
			elseif not want and stanced[character] then
				stanced[character] = nil
				TuskAnimation.stopHold(character, "WRStance")
			end
		end
	end
	for character in pairs(stanced) do
		if not character.Parent then
			stanced[character] = nil
		end
	end
end

function WeatherReportVFX.handle(name, data)
	if name == "M1" then
		onM1(data)
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

local slowTimer = 0
function WeatherReportVFX.step(dt)
	dt = dt or 1 / 60
	slowTimer = slowTimer + dt
	if slowTimer > 0.1 then
		slowTimer = 0
		stepStance()
	end
end

return WeatherReportVFX
```
