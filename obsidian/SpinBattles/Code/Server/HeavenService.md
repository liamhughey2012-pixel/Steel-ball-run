---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# HeavenService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `HeavenService` (capitals matter) |

**What it does:** THE WAY TO HEAVEN: how Enrico Pucci's C-MOON becomes MADE IN HEAVEN. 1. While he's C-Moon (Act 37), a GRAVITY POINT is chosen for him: the rocket pad at the LAUNCH SITE (Cape Canaveral) on the map, or somewhere far out if the map has none. Only he sees it: a green-white beam and a spiral (HeavenVFX via the character attribute NewMoonPoint), and only he gets its "hold E" prompt. 2. At the point he says the FOURTEEN WORDS, one by one, standing still (about 12 s). If he's hit, or steps off the point, or stops being C-Moon, the words break: he has to start again after a moment. 3. With the fourteenth word: the cutscene (he can't be hurt while it plays; WorldFX "Heaven" Phase "Ascend"), then C-Moon becomes MADE IN HEAVEN (Act 38) until he goes down. Next time he's C-Moon he gets a new point. Started by the Pucci pack (TuskActs/Pucci Init). Numbers: TuskConfig.Heaven.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **HeavenService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	HeavenService  (ServerScriptService.SpinServer.HeavenService)

	THE WAY TO HEAVEN: how Enrico Pucci's C-MOON becomes MADE IN HEAVEN.
	  1. While he's C-Moon (Act 37), a GRAVITY POINT is chosen for him:
	     the rocket pad at the LAUNCH SITE (Cape Canaveral) on the map, or
	     somewhere far out if the map has none. Only he sees
	     it: a green-white beam and a spiral (HeavenVFX via the character
	     attribute NewMoonPoint), and only he gets its "hold E" prompt.
	  2. At the point he says the FOURTEEN WORDS, one by one, standing still
	     (about 12 s). If he's hit, or steps off the point, or stops being
	     C-Moon, the words break: he has to start again after a moment.
	  3. With the fourteenth word: the cutscene (he can't be hurt while it
	     plays; WorldFX "Heaven" Phase "Ascend"), then C-Moon becomes MADE
	     IN HEAVEN (Act 38) until he goes down. Next time he's C-Moon he
	     gets a new point.
	Started by the Pucci pack (TuskActs/Pucci Init). Numbers:
	TuskConfig.Heaven.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage").SpinShared
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local HeavenService = {}
local cfg = TuskConfig.Heaven or {}
local S
local CMOON, HEAVEN = 37, 38
local rng = Random.new()
local WorldFX
local points = {} -- [player] = { Part, Position, Channel = token?, RetryAt }

HeavenService.WORDS = {
	"SPIRAL STAIRCASE", "RHINOCEROS BEETLE", "DESOLATION ROW", "FIG TART",
	"RHINOCEROS BEETLE", "VIA DOLOROSA", "RHINOCEROS BEETLE", "SINGULARITY POINT",
	"GIOTTO", "ANGEL", "HYDRANGEA", "RHINOCEROS BEETLE", "SINGULARITY POINT",
	"SECRET EMPEROR",
}

local function now()
	return workspace:GetServerTimeNow()
end

local function fx(data)
	WorldFX = WorldFX or Net.get("WorldFX")
	WorldFX:FireAllClients("Heaven", data)
end

-- On the launch site's pad (Cape Canaveral, from SBRMapBuilder), if the
-- map has one; otherwise far out on open, low ground.
local function launchPad()
	if cfg.UseLaunchSite == false then
		return nil
	end
	local map = workspace:FindFirstChild("SBRMap")
	local site = (map and map:FindFirstChild("LaunchSite")) or workspace:FindFirstChild("LaunchSite")
	local pad = site and site:FindFirstChild("NewMoonPad")
	if pad and pad:IsA("BasePart") then
		return pad.Position + Vector3.new(0, 0.1, 0)
	end
	return nil
end

local function findSpot()
	local pad = launchPad()
	if pad then
		return pad
	end
	local map = workspace:FindFirstChild("SBRMap")
	local origin = map and map:GetAttribute("Origin") or Vector3.new()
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
	local lo, hi = cfg.MinRadius or 180, cfg.MaxRadius or 340
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(lo, hi)
		local x, z = origin.X + math.cos(a) * r, origin.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, origin.Y + 250, z), Vector3.new(0, -400, 0), params)
		if hit and hit.Normal.Y > 0.85 and hit.Position.Y < origin.Y + (cfg.MaxHeight or 12) and hit.Material ~= Enum.Material.Water then
			return hit.Position
		end
	end
	return origin + Vector3.new(lo, 0, 0)
end

local function clearPoint(player)
	local pt = points[player]
	if not pt then
		return
	end
	points[player] = nil
	if pt.Part and pt.Part.Parent then
		pt.Part:Destroy()
	end
	local character = player.Character
	if character then
		character:SetAttribute("NewMoonPoint", nil)
		character:SetAttribute("HeavenChannel", nil)
	end
end

local function breakWords(player, reason)
	local pt = points[player]
	if not pt or not pt.Channel then
		return
	end
	pt.Channel = nil
	pt.RetryAt = now() + (cfg.RetryDelay or 4)
	local character = player.Character
	if character then
		character:SetAttribute("HeavenChannel", nil)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum and S and S.Adapter then
			S.Adapter.setMoveModifier(hum, "HeavenWords", nil)
		end
	end
	fx({ Phase = "Broken", Player = player.UserId, Character = character, Reason = reason })
end
HeavenService.breakWords = breakWords

local function ascend(player, character, pt)
	local time = cfg.CutsceneTime or 7.5
	clearPoint(player)
	local iframes = S.Adapter and S.Adapter.Settings and S.Adapter.Settings.IFrameAttribute or "IFrames"
	local token = tostring({})
	character:SetAttribute("HeavenToken", token)
	character:SetAttribute(iframes, true)
	character:SetAttribute("Armored", true)
	local state = S.States[player]
	if state and S.lock then
		S.lock(state, time)
	end
	fx({ Phase = "Ascend", Player = player.UserId, Name = player.DisplayName, Character = character, Position = pt.Position, Time = time })
	task.delay(time, function()
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "HeavenWords", nil)
		end
		if character.Parent and character:GetAttribute("HeavenToken") == token then
			character:SetAttribute("HeavenToken", nil)
			character:SetAttribute(iframes, nil)
			character:SetAttribute("Armored", nil)
		end
		local st = S.States[player]
		if player.Character == character and hum and hum.Health > 0 and st and st.Act == CMOON then
			S.select(player, HEAVEN, true)
			fx({ Phase = "Awakened", Player = player.UserId, Name = player.DisplayName, Character = character })
		end
	end)
end

-- He holds E at his point: the fourteen words begin.
local function begin(player)
	local pt = points[player]
	local character = player.Character
	local state = S and S.States and S.States[player]
	if not pt or not character or not state or state.Act ~= CMOON or pt.Channel then
		return
	end
	if now() < (pt.RetryAt or 0) then
		S.tell(player, "Denied", { Reason = "HeavenRetry" })
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - pt.Position).Magnitude > (cfg.PointRadius or 9) + 3 then
		return
	end
	local token = tostring({})
	pt.Channel = token
	character:SetAttribute("HeavenChannel", token)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HeavenWords", 0)
	end
	fx({ Phase = "Begin", Player = player.UserId, Character = character, Position = pt.Position, Count = #HeavenService.WORDS, Every = cfg.WordEvery or 0.85 })
	for k, word in ipairs(HeavenService.WORDS) do
		task.delay(k * (cfg.WordEvery or 0.85), function()
			if points[player] ~= pt or pt.Channel ~= token then
				return
			end
			local st = S.States[player]
			local r = character.Parent and character:FindFirstChild("HumanoidRootPart")
			local h = character:FindFirstChildOfClass("Humanoid")
			if not st or st.Act ~= CMOON or not r or not h or h.Health <= 0 then
				breakWords(player, "Gone")
				return
			end
			if (r.Position - pt.Position).Magnitude > (cfg.PointRadius or 9) + 3 then
				breakWords(player, "Moved")
				return
			end
			fx({ Phase = "Word", Player = player.UserId, Character = character, Index = k, Word = word, Count = #HeavenService.WORDS })
			if k == #HeavenService.WORDS then
				pt.Channel = nil
				character:SetAttribute("HeavenChannel", nil)
				ascend(player, character, pt)
			end
		end)
	end
end
HeavenService.begin = begin

local function givePoint(player, character)
	local at = findSpot()
	local part = Instance.new("Part")
	part.Name = "NewMoonPoint"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(2, 2, 2)
	part.CFrame = CFrame.new(at + Vector3.new(0, 2.5, 0))
	part:SetAttribute("OwnerId", player.UserId)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SayTheWords"
	prompt.ActionText = "Say the fourteen words"
	prompt.ObjectText = "THE NEW MOON"
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = (cfg.PointRadius or 9) + 3
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false -- (the owner's client turns it on)
	prompt.Parent = part
	CollectionService:AddTag(part, "NewMoonPoint")
	part.Parent = workspace:FindFirstChild("SBRMap") or workspace
	prompt.Triggered:Connect(function(who)
		if who == player then
			begin(player)
		end
	end)
	points[player] = { Part = part, Position = at }
	character:SetAttribute("NewMoonPoint", at)
	fx({ Phase = "Point", Player = player.UserId, Character = character, Position = at })
end
HeavenService.givePoint = givePoint

-- Every second: C-Moons get a point; anyone who isn't loses theirs.
local function tick()
	for player, state in pairs(S.States) do
		if typeof(player) == "Instance" and player:IsA("Player") then
			local character = player.Character
			if state.Act == CMOON and character and not points[player] and not character:GetAttribute("HeavenToken") then
				givePoint(player, character)
			elseif points[player] and (state.Act ~= CMOON or not character) then
				breakWords(player, "Gone")
				clearPoint(player)
			end
		end
	end
	for player in pairs(points) do
		if not player.Parent then
			clearPoint(player)
		end
	end
end
HeavenService.tick = tick

local started = false
function HeavenService.init(service)
	if started then
		return
	end
	started = true
	S = service
	if cfg.Enabled == false then
		return
	end
	-- A hit breaks the words.
	if S.Adapter and S.Adapter.on then
		S.Adapter.on("Hit", function(_, target)
			if not target or not target:GetAttribute("HeavenChannel") then
				return
			end
			for player in pairs(points) do
				if player.Character == target then
					breakWords(player, "Hit")
				end
			end
		end)
	end
	task.spawn(function()
		while true do
			pcall(tick)
			task.wait(1)
		end
	end)
end

return HeavenService
```
