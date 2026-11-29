---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# DevilsPalmService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `DevilsPalmService` (capitals matter) |

**What it does:** THE DEVIL'S PALM. In the race, a place in the desert that moves: where the Saint's Corpse is found and where Stands awaken. Every few minutes (TuskConfig.DevilsPalm.Every) it opens somewhere new on open desert ground, far from the middle and from every town and landmark: a sunken basin ringed by giant curved stone FINGERS, like a hand cupped over it, with bones in the sand and a glowing circle in the middle; everyone is told it has appeared (WorldFX "DevilsPalm") a SAINT'S CORPSE part lying out in the desert is drawn into its middle (CorpseService.summon) inside: the sand slows you, and ROCKS fall from the fingers (a warning circle, then 9 damage where it lands) THE TRIAL: stay inside, alive, for 15 s in all and you're AWAKENED (once per Palm): hit harder, take less, the ultimate charges faster and jumps by 50 at once; and Johnny on Tusk Acts 1-3 awakens Tusk one Act higher, as the corpse did for him after a few minutes it sinks back into the sand Numbers: TuskConfig.DevilsPalm. Damage multipliers are read by CombatAdapter (PalmAwakenUntil / PalmDamage / PalmResist) and TuskService (PalmUltGain).

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **DevilsPalmService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	DevilsPalmService  (ServerScriptService.SpinServer.DevilsPalmService)

	THE DEVIL'S PALM. In the race, a place in the desert that moves: where
	the Saint's Corpse is found and where Stands awaken. Every few minutes
	(TuskConfig.DevilsPalm.Every) it opens somewhere new on open desert
	ground, far from the middle and from every town and landmark:
	  * a sunken basin ringed by giant curved stone FINGERS, like a hand
	    cupped over it, with bones in the sand and a glowing circle in the
	    middle; everyone is told it has appeared (WorldFX "DevilsPalm")
	  * a SAINT'S CORPSE part lying out in the desert is drawn into its middle
	    (CorpseService.summon)
	  * inside: the sand slows you, and ROCKS fall from the fingers
	    (a warning circle, then 9 damage where it lands)
	  * THE TRIAL: stay inside, alive, for 15 s in all and you're AWAKENED
	    (once per Palm): hit harder, take less, the ultimate charges faster
	    and jumps by 50 at once; and Johnny on Tusk Acts 1-3 awakens Tusk one
	    Act higher, as the corpse did for him
	  * after a few minutes it sinks back into the sand
	Numbers: TuskConfig.DevilsPalm. Damage multipliers are read by
	CombatAdapter (PalmAwakenUntil / PalmDamage / PalmResist) and TuskService
	(PalmUltGain).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local DevilsPalmService = {}
local cfg = TuskConfig.DevilsPalm or {}
local S
local rng = Random.new()
local palm -- { Model, Position, Until, Time = {[player] = seconds}, Done = {[player] = true}, Token }
local WorldFX

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data, player)
	WorldFX = WorldFX or Net.get("WorldFX")
	if player then
		WorldFX:FireClient(player, "DevilsPalm", data)
	else
		WorldFX:FireAllClients("DevilsPalm", data)
	end
end

function DevilsPalmService.current()
	return palm
end

---------------------------------------------------------------------------
-- Where: open desert ground (terrain, not a building or a landmark)
---------------------------------------------------------------------------
local function findSpot()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local lo, hi = cfg.MinRadius or 150, cfg.MaxRadius or 360
	local r = cfg.Radius or 24
	for _ = 1, 60 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(lo, hi)
		local x, z = origin.X + math.cos(a) * d, origin.Z + math.sin(a) * d
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Instance == workspace.Terrain and hit.Normal.Y > 0.9 and hit.Position.Y < origin.Y + 8 and hit.Material ~= Enum.Material.Water then
			-- (and nothing built within its reach)
			local clear = true
			for k = 0, 7 do
				local ang = k / 8 * math.pi * 2
				local probe = workspace:Raycast(Vector3.new(x + math.cos(ang) * r, origin.Y + 250, z + math.sin(ang) * r), Vector3.new(0, -400, 0), params)
				if not probe or probe.Instance ~= workspace.Terrain or math.abs(probe.Position.Y - hit.Position.Y) > 6 then
					clear = false
					break
				end
			end
			if clear then
				return hit.Position
			end
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- The Palm: a sunken basin cupped by giant stone fingers
---------------------------------------------------------------------------
local ROCK = Color3.fromRGB(118, 92, 72)
local ROCK_DARK = Color3.fromRGB(84, 64, 52)
local SAND = Color3.fromRGB(168, 132, 94)
local BONE = Color3.fromRGB(226, 216, 196)
local GLOW = Color3.fromRGB(190, 120, 255)

local function buildPalm(at)
	local r = cfg.Radius or 24
	local model = Instance.new("Model")
	model.Name = "DevilsPalm"
	local function part(name, size, cf, color, material, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if props then
			for k, v in pairs(props) do
				p[k] = v
			end
		end
		p.Parent = model
		return p
	end
	-- The dark basin floor and its rim.
	local floor = part("Basin", Vector3.new(0.4, r * 2, r * 2), CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), SAND:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Sand, { CanCollide = false })
	floor.Shape = Enum.PartType.Cylinder
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		part("Rim", Vector3.new(6, 1.6 + (k % 3) * 0.6, 3), CFrame.new(at + Vector3.new(math.cos(a) * r, 0.6, math.sin(a) * r)) * CFrame.Angles(0, -a, 0.15 * (k % 2 == 0 and 1 or -1)), k % 2 == 0 and ROCK or ROCK_DARK, Enum.Material.Slate)
	end
	-- Five giant fingers rising from the rim and curling in over the basin; a thumb.
	local fingers = { { 0.0, 1.0 }, { 0.9, 1.15 }, { 1.7, 1.25 }, { 2.5, 1.1 }, { 3.3, 0.9 }, { 4.6, 0.75 } }
	for i, f in ipairs(fingers) do
		local a, scale = f[1], f[2]
		local base = CFrame.new(at + Vector3.new(math.cos(a) * (r + 2), 0, math.sin(a) * (r + 2))) * CFrame.lookAt(Vector3.new(), Vector3.new(-math.cos(a), 0, -math.sin(a)))
		local cf = base
		for k = 0, 3 do
			local len = (12 - k * 1.8) * scale
			local thick = (4.2 - k * 0.7) * scale
			cf = cf * CFrame.Angles(math.rad(-22 - k * 6), 0, 0)
			local seg = part("Finger" .. i, Vector3.new(thick, len, thick), cf * CFrame.new(0, len / 2, 0), k % 2 == 0 and ROCK or ROCK_DARK, Enum.Material.Slate)
			seg.CanCollide = k == 0
			-- a knuckle at each joint
			part("Knuckle", Vector3.new(thick * 1.15, thick * 0.6, thick * 1.15), cf * CFrame.new(0, len, 0), ROCK_DARK, Enum.Material.Slate, { CanCollide = false })
			cf = cf * CFrame.new(0, len, 0)
		end
		-- the claw at the tip
		part("Claw", Vector3.new(1.2 * scale, 3 * scale, 1.2 * scale), cf * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 1.2 * scale, 0), BONE, Enum.Material.Marble, { CanCollide = false })
	end
	-- Bones half-buried in the sand.
	for k = 1, 8 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(6, r - 4)
		local p = at + Vector3.new(math.cos(a) * d, 0.3, math.sin(a) * d)
		part("Bone", Vector3.new(0.5, 0.5, rng:NextNumber(2, 4)), CFrame.new(p) * CFrame.Angles(0, a, 0.2), BONE, Enum.Material.Marble, { CanCollide = false })
		if k % 3 == 0 then
			local skull = part("Skull", Vector3.new(1.4, 1.2, 1.4), CFrame.new(p + Vector3.new(1.2, 0.3, 0)) * CFrame.Angles(0, a, 0), BONE, Enum.Material.Marble, { CanCollide = false })
			skull.Shape = Enum.PartType.Ball
		end
	end
	-- The glowing circle in the middle.
	local circle = part("Circle", Vector3.new(0.2, 10, 10), CFrame.new(at + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.pi / 2), GLOW, Enum.Material.Neon, { CanCollide = false, Transparency = 0.45 })
	circle.Shape = Enum.PartType.Cylinder
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 30
	light.Brightness = 1.5
	light.Parent = circle
	model:SetAttribute("Radius", r)
	return model
end

---------------------------------------------------------------------------
-- The trial and the awakening
---------------------------------------------------------------------------
local function awaken(player, character)
	local a = cfg.Awakening or {}
	local untilT = now() + (a.Time or 120)
	character:SetAttribute("PalmAwakenUntil", untilT)
	character:SetAttribute("PalmDamage", a.Damage or 1.15)
	character:SetAttribute("PalmResist", a.Resist or 0.9)
	character:SetAttribute("PalmUltGain", a.UltGain or 1.4)
	if S and S.addUlt and a.UltBonus then
		pcall(S.addUlt, player, a.UltBonus)
	end
	-- Johnny: Tusk awakens one Act higher.
	local state = S and S.States and S.States[player]
	local tuskUp
	if a.TuskAwaken ~= false and state and type(state.Act) == "number" and state.Act >= 1 and state.Act <= 3 and S.select then
		tuskUp = state.Act + 1
		pcall(S.select, player, tuskUp, true)
	end
	fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character, Time = a.Time or 120, TuskAct = tuskUp })
	task.delay(a.Time or 120, function()
		if character.Parent and character:GetAttribute("PalmAwakenUntil") == untilT then
			character:SetAttribute("PalmAwakenUntil", nil)
			fx({ Phase = "AwakeningOver" }, player)
		end
	end)
end
DevilsPalmService.awaken = awaken

local function inside(position)
	if not palm then
		return false
	end
	local d = Vector3.new(position.X - palm.Position.X, 0, position.Z - palm.Position.Z).Magnitude
	return d <= (cfg.Radius or 24) and math.abs(position.Y - palm.Position.Y) < 12
end
DevilsPalmService.inside = inside

local slowed = setmetatable({}, { __mode = "k" }) -- [humanoid] = true

local function setSlow(humanoid, on)
	if not (S and S.Adapter and S.Adapter.setMoveModifier) then
		return
	end
	if on and not slowed[humanoid] then
		slowed[humanoid] = true
		S.Adapter.setMoveModifier(humanoid, "DevilsPalm", cfg.SlowInside or 0.85)
	elseif not on and slowed[humanoid] then
		slowed[humanoid] = nil
		S.Adapter.setMoveModifier(humanoid, "DevilsPalm", nil)
	end
end

local function step(dt)
	if not palm then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			local isIn = inside(root.Position)
			setSlow(hum, isIn)
			if isIn and not palm.Done[player] then
				local before = palm.Time[player] or 0
				local t = before + dt
				palm.Time[player] = t
				local need = cfg.TrialTime or 15
				if math.floor(t) ~= math.floor(before) then
					fx({ Phase = "Progress", Have = math.floor(t), Need = need }, player)
				end
				if t >= need then
					palm.Done[player] = true
					awaken(player, character)
				end
			end
		end
	end
end
DevilsPalmService.step = step

local function dropRock(token)
	if not palm or palm.Token ~= token then
		return
	end
	local r = (cfg.Radius or 24) - 3
	local a = rng:NextNumber(0, math.pi * 2)
	local d = math.sqrt(rng:NextNumber(0, 1)) * r
	local at = palm.Position + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
	local warnT = cfg.RockWarn or 1
	fx({ Phase = "Rock", Position = at, Delay = warnT, Radius = cfg.RockRadius or 5 })
	task.delay(warnT, function()
		if not palm or palm.Token ~= token then
			return
		end
		local iframes = S and S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0 and not character:GetAttribute(iframes) then
				if Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z).Magnitude <= (cfg.RockRadius or 5) then
					hum:TakeDamage(cfg.RockDamage or 9)
				end
			end
		end
		fx({ Phase = "RockLand", Position = at, Radius = cfg.RockRadius or 5 })
	end)
end

local function close(token)
	if not palm or palm.Token ~= token then
		return
	end
	local old = palm
	palm = nil
	for _, player in ipairs(Players:GetPlayers()) do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			setSlow(hum, false)
		end
	end
	fx({ Phase = "Vanished", Position = old.Position })
	if old.Model and old.Model.Parent then
		old.Model:Destroy()
	end
end

local function open()
	if palm then
		close(palm.Token)
	end
	local at = findSpot()
	if not at then
		warn("[Spin] The Devil's Palm found nowhere open to appear")
		return
	end
	local token = tostring({})
	local model = buildPalm(at)
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	local lasts = cfg.Lasts or 240
	palm = { Model = model, Position = at, Until = now() + lasts, Time = {}, Done = {}, Token = token }
	-- A Saint's Corpse part is drawn into its middle.
	local partId
	if cfg.DrawCorpse ~= false then
		local ok, Corpse = pcall(function()
			return require(script.Parent.CorpseService)
		end)
		if ok and Corpse and Corpse.summon then
			local ok2, id = pcall(Corpse.summon, at + Vector3.new(0, 1, 0))
			partId = ok2 and id or nil
		end
	end
	fx({ Phase = "Appeared", Position = at, Radius = cfg.Radius or 24, Until = palm.Until, Lasts = lasts, Corpse = partId })
	-- Rocks fall while it's open.
	task.spawn(function()
		while palm and palm.Token == token do
			task.wait(cfg.RockEvery or 1.4)
			pcall(dropRock, token)
		end
	end)
	task.delay(lasts, function()
		close(token)
	end)
end
DevilsPalmService.open = open
DevilsPalmService.close = function()
	if palm then
		close(palm.Token)
	end
end

local started = false
function DevilsPalmService.init(service)
	if started or cfg.Enabled == false then
		return
	end
	started = true
	S = service
	RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(step, dt)
		if not ok then
			warn("[Spin] Devil's Palm: " .. tostring(err))
		end
	end)
	task.spawn(function()
		task.wait(RunService:IsStudio() and (cfg.StudioFirstAfter or 20) or (cfg.FirstAfter or 120))
		while true do
			pcall(open)
			task.wait(cfg.Every or 480)
		end
	end)
end

return DevilsPalmService
```
