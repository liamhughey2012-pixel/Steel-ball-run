--[[
	EmoteService  (ServerScriptService.SpinServer.EmoteService)

	The JOJO POSE EMOTE WHEEL's server side: a player asks to pose (remote
	"Emote", an Id from TuskConfig.Emotes.List); if they're alive and not
	posing too often, every client is told to play it on their character
	(EmoteClient does the posing and the ゴゴゴ letters).
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)

local EmoteService = {}
local cfg = TuskConfig.Emotes or {}
local last = setmetatable({}, { __mode = "k" })

local function valid(id)
	for _, e in ipairs(cfg.List or {}) do
		if e.Id == id then
			return true
		end
	end
	return false
end

local started = false
function EmoteService.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	local Remote = Net.get("Emote")
	Remote.OnServerEvent:Connect(function(player, id)
		if typeof(id) ~= "string" or not valid(id) then
			return
		end
		local t = os.clock()
		if (last[player] or 0) + (cfg.Cooldown or 1) > t then
			return
		end
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or character:GetAttribute("TimeStopped") then
			return
		end
		last[player] = t
		Remote:FireAllClients("Pose", { Character = character, Id = id, UserId = player.UserId })
	end)
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
	end)
end

return EmoteService
