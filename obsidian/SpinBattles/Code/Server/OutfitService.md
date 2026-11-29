---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# OutfitService

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `OutfitService` (capitals matter) |

**What it does:** ALTERNATE OUTFITS (the looks are in SpinShared.OutfitVariants). counts KOs per character: whoever lands the hit that drops someone gets a KO for the character they're playing the counts and the look chosen for each character are player attributes "OutfitKOs" / "OutfitChoice" (JSON), saved by DataService the client asks for a look over the "Outfit" remote; if it's unlocked, the character gets the attribute "OutfitVariant", and every outfit module rebuilds itself in that look

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OutfitService**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OutfitService  (ServerScriptService.SpinServer.OutfitService)

	ALTERNATE OUTFITS (the looks are in SpinShared.OutfitVariants).
	  * counts KOs per character: whoever lands the hit that drops someone
	    gets a KO for the character they're playing
	  * the counts and the look chosen for each character are player
	    attributes "OutfitKOs" / "OutfitChoice" (JSON), saved by DataService
	  * the client asks for a look over the "Outfit" remote; if it's
	    unlocked, the character gets the attribute "OutfitVariant", and every
	    outfit module rebuilds itself in that look
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local Registry = require(Shared.TuskActRegistry)
local Variants = require(Shared.OutfitVariants)
local Net = require(Shared.Net)

local OutfitService = {}
local S

local function decode(player, attr)
	local raw = player:GetAttribute(attr)
	if typeof(raw) ~= "string" or raw == "" then
		return {}
	end
	local ok, t = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and typeof(t) == "table" and t or {}
end

local function encode(player, attr, t)
	local ok, raw = pcall(HttpService.JSONEncode, HttpService, t)
	if ok then
		player:SetAttribute(attr, raw)
	end
end

local function whoOf(player)
	local state = S and S.States and S.States[player]
	return state and state.Act and Registry.characterOf(state.Act) or nil
end
OutfitService.whoOf = whoOf

function OutfitService.kos(player, who)
	return tonumber(decode(player, "OutfitKOs")[who]) or 0
end

function OutfitService.unlocked(player, who, id)
	local v = Variants.find(who, id)
	return v ~= nil and OutfitService.kos(player, who) >= (v.Need or 0)
end

-- Put the chosen look for whoever they're playing on their character.
local function wear(player)
	local character = player.Character
	local who = whoOf(player)
	if not character or not who then
		return
	end
	local id = decode(player, "OutfitChoice")[who]
	if id and not OutfitService.unlocked(player, who, id) then
		id = nil
	end
	if character:GetAttribute("OutfitVariant") ~= id then
		character:SetAttribute("OutfitVariant", id)
	end
end
OutfitService.wear = wear

function OutfitService.choose(player, id)
	local who = whoOf(player)
	if not who or typeof(id) ~= "string" or not OutfitService.unlocked(player, who, id) then
		return false
	end
	local choice = decode(player, "OutfitChoice")
	choice[who] = id ~= "Classic" and id or nil
	encode(player, "OutfitChoice", choice)
	wear(player)
	return true
end

function OutfitService.addKO(player, who)
	local kos = decode(player, "OutfitKOs")
	local before = tonumber(kos[who]) or 0
	kos[who] = before + 1
	encode(player, "OutfitKOs", kos)
	-- A new look unlocked?
	for _, v in ipairs(Variants.list(who)) do
		if (v.Need or 0) > before and (v.Need or 0) <= before + 1 then
			Net.get("WorldFX"):FireClient(player, "OutfitUnlocked", { Who = who, Id = v.Id, Name = v.Name })
		end
	end
end

local started = false
function OutfitService.init(service)
	if started then
		return
	end
	started = true
	S = service
	-- KOs: the hit that drops them.
	if S.Adapter and S.Adapter.on then
		S.Adapter.on("Hit", function(attacker, target)
			if typeof(attacker) ~= "Instance" or not attacker:IsA("Player") or typeof(target) ~= "Instance" then
				return
			end
			local hum = target:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health <= 0 and not target:GetAttribute("OutfitKOCounted") then
				target:SetAttribute("OutfitKOCounted", true)
				local who = whoOf(attacker)
				if who then
					OutfitService.addKO(attacker, who)
				end
			end
		end)
	end
	Net.get("Outfit").OnServerEvent:Connect(function(player, action, id)
		if action == "Choose" then
			OutfitService.choose(player, id)
		end
	end)
	-- Keep the look in step with whoever they play.
	task.spawn(function()
		while true do
			for _, player in ipairs(Players:GetPlayers()) do
				pcall(wear, player)
			end
			task.wait(1)
		end
	end)
end

return OutfitService
```
