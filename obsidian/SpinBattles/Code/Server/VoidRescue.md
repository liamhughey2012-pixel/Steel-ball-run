---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# VoidRescue

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `VoidRescue` (capitals matter) |

**What it does:** A safety net. Every quarter second it looks at each player's character: it remembers the last spot where they were standing on something if they've been thrown somewhere broken (a NaN position, miles off the map, or falling into the void below the map), it puts them back on that last safe spot, stops them dead and clears any pushes on them ("RESCUED FROM THE VOID") Numbers: TuskConfig.VoidRescue.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **VoidRescue**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	VoidRescue  (ServerScriptService.SpinServer.VoidRescue)

	A safety net. Every quarter second it looks at each player's character:
	  * it remembers the last spot where they were standing on something
	  * if they've been thrown somewhere broken (a NaN position, miles off
	    the map, or falling into the void below the map), it puts them back
	    on that last safe spot, stops them dead and clears any pushes on them
	    ("RESCUED FROM THE VOID")
	Numbers: TuskConfig.VoidRescue.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)

local VoidRescue = {}
local cfg = TuskConfig.VoidRescue or {}
local safe = setmetatable({}, { __mode = "k" }) -- [character] = CFrame

local function finite(v)
	return v == v and v > -1e6 and v < 1e6
end

local function broken(pos)
	if not (finite(pos.X) and finite(pos.Y) and finite(pos.Z)) then
		return true
	end
	local floor = workspace.FallenPartsDestroyHeight
	floor = (type(floor) == "number" and floor == floor) and floor or -500
	if pos.Y < math.max(floor + 60, cfg.LowestY or -150) then
		return true
	end
	return math.abs(pos.X) > (cfg.MaxDistance or 20000) or math.abs(pos.Z) > (cfg.MaxDistance or 20000) or pos.Y > (cfg.HighestY or 3000)
end
VoidRescue.broken = broken

local function clearPushes(root)
	for _, child in ipairs(root:GetChildren()) do
		if child:IsA("Attachment") and (child.Name == "SpinKnockback" or child.Name == "SpinDash" or child.Name == "CMoonGravity") then
			child:Destroy()
		end
	end
	pcall(function()
		root.AssemblyLinearVelocity = Vector3.new()
		root.AssemblyAngularVelocity = Vector3.new()
	end)
end

function VoidRescue.check(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local pos = root.Position
	if broken(pos) then
		local back = safe[character]
		if back then
			clearPushes(root)
			character:PivotTo(back)
			clearPushes(root)
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			return true
		end
		return false
	end
	-- Standing on something and not flying fast: a safe spot.
	local v = root.AssemblyLinearVelocity
	if humanoid.FloorMaterial ~= Enum.Material.Air and finite(v.X) and finite(v.Y) and finite(v.Z) and v.Magnitude < 60 then
		safe[character] = CFrame.new(pos + Vector3.new(0, 2, 0)) * (root.CFrame - root.CFrame.Position)
	end
	return false
end

local started = false
function VoidRescue.init()
	if started or cfg.Enabled == false then
		return
	end
	started = true
	task.spawn(function()
		while true do
			task.wait(cfg.Every or 0.25)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, rescued = pcall(VoidRescue.check, player.Character)
				if ok and rescued then
					warn("[Spin] " .. player.Name .. " was thrown out of the map; put back on their last safe spot")
				end
			end
		end
	end)
end

return VoidRescue
```
