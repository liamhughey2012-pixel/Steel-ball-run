---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# GreenBabyService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `GreenBabyService` (capitals matter) |

**What it does:** THE GREEN BABY. Every TuskConfig.GreenBaby.Every seconds (7 minutes) a small green baby turns up somewhere on open, low ground on the map, crawling. Only players playing ENRICO PUCCI (Whitesnake, Act 36) can see it highlighted green and take it (their clients draw the highlight and show the "hold E" prompt; CMoonVFX); the server refuses anyone else. Taking it: the baby is gone, everyone near sees the cutscene start (WorldFX "GreenBaby" Phase "Taken"), Pucci is untouchable while it plays, then Whitesnake becomes C-MOON (Act 37) until he goes down. A baby nobody takes vanishes when the next one turns up. Started by the Pucci pack (TuskActs/Pucci Init), so it only runs in games that have Pucci installed.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **GreenBabyService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	GreenBabyService  (ServerScriptService.SpinServer.GreenBabyService)

	THE GREEN BABY. Every TuskConfig.GreenBaby.Every seconds (7 minutes) a
	small green baby turns up somewhere on open, low ground on the map,
	crawling. Only players playing ENRICO PUCCI (Whitesnake, Act 36) can
	see it highlighted green and take it (their clients draw the highlight
	and show the "hold E" prompt; CMoonVFX); the server refuses anyone else.
	Taking it: the baby is gone, everyone near sees the cutscene start
	(WorldFX "GreenBaby" Phase "Taken"), Pucci is untouchable while it
	plays, then Whitesnake becomes C-MOON (Act 37) until he goes down.
	A baby nobody takes vanishes when the next one turns up.
	Started by the Pucci pack (TuskActs/Pucci Init), so it only runs in
	games that have Pucci installed.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local GreenBabyService = {}
local cfg = TuskConfig.GreenBaby or {}
local S
local current -- { Model, Position, Spawned }
local rng = Random.new()
local WorldFX
local PUCCI, CMOON = 36, 37

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("GreenBaby", data)
end

function GreenBabyService.current()
	return current
end

---------------------------------------------------------------------------
-- The baby (blocky, matched to the art): green all over, a big domed
-- head with ridged plates and a leaf emblem on the brow, pointed ears,
-- red eyes with spiky black lashes, crawling on hands and knees.
---------------------------------------------------------------------------
local GREEN = Color3.fromRGB(130, 170, 100)
local GREEN_SHADE = Color3.fromRGB(96, 134, 74)
local GREEN_LINE = Color3.fromRGB(64, 92, 50)
local RED = Color3.fromRGB(240, 90, 60)
local LASH = Color3.fromRGB(20, 20, 24)

local function part(model, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

local function egg(model, name, size, cf, color)
	local p = part(model, name, size, cf, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- `at` is the ground point; the baby faces `yaw`.
local function buildBaby(at, yaw)
	local model = Instance.new("Model")
	model.Name = "GreenBaby"
	local base = CFrame.new(at) * CFrame.Angles(0, yaw or 0, 0)
	local function c(x, y, z)
		return base * CFrame.new(x, y, z)
	end
	-- Body on hands and knees, tilted forward.
	local body = egg(model, "Body", Vector3.new(1.1, 0.95, 1.5), c(0, 0.95, 0.2) * CFrame.Angles(-0.25, 0, 0), GREEN)
	model.PrimaryPart = body
	egg(model, "Belly", Vector3.new(0.9, 0.6, 1.1), c(0, 0.8, 0.15), GREEN_SHADE)
	egg(model, "Bottom", Vector3.new(1.0, 0.8, 0.8), c(0, 1.0, 0.85), GREEN)
	-- Arms down to the ground, legs folded under.
	for _, side in ipairs({ -1, 1 }) do
		part(model, "Arm", Vector3.new(0.3, 0.9, 0.3), c(side * 0.5, 0.5, -0.45) * CFrame.Angles(0.2, 0, side * 0.1), GREEN)
		egg(model, "Hand", Vector3.new(0.38, 0.16, 0.42), c(side * 0.55, 0.08, -0.6), GREEN_SHADE)
		part(model, "Thigh", Vector3.new(0.36, 0.36, 0.8), c(side * 0.42, 0.45, 0.7) * CFrame.Angles(0.5, 0, 0), GREEN)
		egg(model, "Foot", Vector3.new(0.34, 0.2, 0.5), c(side * 0.45, 0.12, 1.05), GREEN_SHADE)
	end
	-- The big domed head with ridged plates and a leaf emblem.
	local headCf = c(0, 1.55, -0.75)
	local head = egg(model, "Head", Vector3.new(1.35, 1.3, 1.35), headCf, GREEN)
	for k = -1, 1 do
		part(model, "Ridge", Vector3.new(0.05, 0.04, 1.0), headCf * CFrame.new(k * 0.3, 0.6 - math.abs(k) * 0.12, 0.05) * CFrame.Angles(0, 0, k * 0.4), GREEN_LINE)
	end
	part(model, "BrowPlate", Vector3.new(0.9, 0.2, 0.08), headCf * CFrame.new(0, 0.18, -0.64), GREEN_SHADE)
	part(model, "Leaf", Vector3.new(0.18, 0.28, 0.06), headCf * CFrame.new(0, 0.38, -0.64) * CFrame.Angles(0, 0, math.pi / 4), GREEN_LINE)
	part(model, "LeafStem", Vector3.new(0.04, 0.22, 0.06), headCf * CFrame.new(0, 0.18, -0.66), GREEN_LINE)
	for _, side in ipairs({ -1, 1 }) do
		-- Pointed ears.
		part(model, "Ear", Vector3.new(0.12, 0.25, 0.55), headCf * CFrame.new(side * 0.7, 0.1, 0.05) * CFrame.Angles(0.5, side * 0.6, side * -0.6), GREEN)
		-- Red eyes with spiky black lashes.
		local eyeCf = headCf * CFrame.new(side * 0.26, -0.02, -0.62)
		egg(model, "EyeRim", Vector3.new(0.34, 0.24, 0.08), eyeCf, LASH)
		part(model, "Eye", Vector3.new(0.26, 0.18, 0.1), eyeCf * CFrame.new(0, 0, -0.01), RED, Enum.Material.Neon, Enum.PartType.Ball).Size = Vector3.new(0.24, 0.24, 0.24)
		for k = -1, 1 do
			part(model, "Lash", Vector3.new(0.05, 0.16, 0.04), eyeCf * CFrame.new(side * 0.12 + k * 0.08, 0.16, -0.02) * CFrame.Angles(0, 0, side * (0.5 + k * 0.3)), LASH)
		end
	end
	part(model, "Mouth", Vector3.new(0.18, 0.05, 0.04), headCf * CFrame.new(0, -0.35, -0.62), Color3.fromRGB(60, 50, 50))
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p ~= body then
			local w = Instance.new("WeldConstraint")
			w.Part0 = body
			w.Part1 = p
			w.Parent = p
		end
	end
	-- Hold E: only Pucci's client shows it (CMoonVFX); the server checks too.
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TakeGreenBaby"
	prompt.ActionText = "Take in the green baby"
	prompt.ObjectText = "GREEN BABY"
	prompt.HoldDuration = cfg.TakeTime or 1.2
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = head
	CollectionService:AddTag(model, "GreenBaby")
	return model, prompt
end
GreenBabyService.buildBaby = buildBaby

---------------------------------------------------------------------------
-- Where: random open, low ground
---------------------------------------------------------------------------
local function findSpot()
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
	local radius = cfg.Radius or 340
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, m in ipairs(CollectionService:GetTagged("SpinFighter")) do
		table.insert(ignore, m)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber(0.05, 1)) * radius
		local x, z = origin.X + math.cos(a) * r, origin.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Normal.Y > 0.85 and hit.Position.Y < origin.Y + (cfg.MaxHeight or 10) and hit.Material ~= Enum.Material.Water then
			return hit.Position
		end
	end
	return origin
end

---------------------------------------------------------------------------
-- Taking it (Pucci only)
---------------------------------------------------------------------------
local function take(player)
	if not current or not current.Model or not current.Model.Parent then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local state = S and S.States and S.States[player]
	if not state or state.Act ~= PUCCI then
		if S and S.tell then
			S.tell(player, "Denied", { Reason = state and state.Act == CMOON and "AlreadyCMoon" or "OnlyPucci" })
		end
		return
	end
	local at = current.Position
	current.Model:Destroy()
	current = nil
	-- Untouchable while the cutscene plays.
	local iframes = S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local time = cfg.CutsceneTime or 6.5
	local token = tostring({})
	character:SetAttribute("GreenBabyToken", token)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	if S.lock then
		S.lock(state, time)
	end
	fx({ Phase = "Taken", Player = player.UserId, Name = player.DisplayName, Character = character, Position = at, Time = time })
	task.delay(time, function()
		if character.Parent and character:GetAttribute("GreenBabyToken") == token then
			character:SetAttribute("GreenBabyToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		if player.Character == character and humanoid.Health > 0 and S.select then
			local st = S.States[player]
			if st and st.Act == PUCCI then
				S.select(player, CMOON, true)
				fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
			end
		end
	end)
end
GreenBabyService.take = take

local function spawnBaby()
	if current and current.Model and current.Model.Parent then
		current.Model:Destroy()
		fx({ Phase = "Vanished" })
	end
	local at = findSpot()
	local model, prompt = buildBaby(at, rng:NextNumber(0, math.pi * 2))
	model.Parent = workspace:FindFirstChild("SBRMap") or workspace
	current = { Model = model, Position = at, Spawned = now() }
	prompt.Triggered:Connect(take)
	fx({ Phase = "Spawned", Position = at })
	-- It crawls slowly round where it turned up.
	local me = current
	local yaw = rng:NextNumber(0, math.pi * 2)
	local pos = at
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	task.spawn(function()
		while current == me and model.Parent do
			task.wait(0.25)
			yaw = yaw + rng:NextNumber(-0.25, 0.35)
			local step = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * 0.35
			local want = pos + step
			if (want - at).Magnitude > 8 then
				yaw = math.atan2(-(at - pos).X, -(at - pos).Z)
				want = pos + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * 0.35
			end
			local hit = workspace:Raycast(want + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), params)
			if hit then
				pos = hit.Position
				model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0.95, 0.2) * CFrame.Angles(-0.25, 0, 0))
				if current == me then
					current.Position = pos
				end
			end
		end
	end)
end
GreenBabyService.spawnNow = spawnBaby

local started = false
function GreenBabyService.init(service)
	if started then
		return
	end
	started = true
	S = service
	if cfg.Enabled == false then
		return
	end
	task.spawn(function()
		local first = RunService:IsStudio() and (cfg.StudioFirstAfter or cfg.FirstAfter) or cfg.FirstAfter
		task.wait(first or 90)
		while true do
			pcall(spawnBaby)
			task.wait(cfg.Every or 420)
		end
	end)
end

return GreenBabyService
```
