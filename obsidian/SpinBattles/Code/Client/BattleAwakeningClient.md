---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient"
updated: 2026-11-22
---
# BattleAwakeningClient

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| **Exact name** | `BattleAwakeningClient` (capitals matter) |

**What it does:** Visuals for the battle AWAKENING (server: BattleAwakening): the shout: a big line over the head in the act's colours ("<NAME> AWAKENS!" or the act's own line), a burst and shockwave at the feet, and for the one awakening: an FOV punch, a shake and an impact frame the aura: while a character has the Awakened attribute, a glow outline, rising sparks and a light in the act's colours (driven by the attribute, so it also shows for players who join late) The timer itself is on the HUD (AwakenUntil).

## How to add it
1. In Studio's Explorer, find **SpinClient** (StarterPlayer › StarterPlayerScripts › SpinClient).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **BattleAwakeningClient**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	BattleAwakeningClient  (StarterPlayerScripts.SpinClient.BattleAwakeningClient)

	Visuals for the battle AWAKENING (server: BattleAwakening):
	  * the shout: a big line over the head in the act's colours ("<NAME>
	    AWAKENS!" or the act's own line), a burst and shockwave at the feet,
	    and for the one awakening: an FOV punch, a shake and an impact frame
	  * the aura: while a character has the Awakened attribute, a glow
	    outline, rising sparks and a light in the act's colours (driven by the
	    attribute, so it also shows for players who join late)
	The timer itself is on the HUD (AwakenUntil).
]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Registry = require(Shared.TuskActRegistry)
local Net = require(Shared.Net)
local VFXLib = require(script.Parent.VFXLib)
local CameraFX = require(script.Parent.CameraFX)

local BattleAwakeningClient = {}

local auras = {} -- [character] = { parts to destroy }

local function colours(act)
	local info = act and Registry.Acts[act]
	local theme = info and info.Theme
	return theme and theme.Primary or Color3.fromRGB(255, 200, 80), theme and theme.Secondary or Color3.fromRGB(255, 245, 220)
end

local function displayName(act)
	local info = act and Registry.Acts[act]
	if not info then
		return "YOU"
	end
	local who = info.CardTitle and string.match(info.CardTitle, "·%s*(.+)$")
	return who or info.Name or "YOU"
end

local function addAura(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local main, second = colours(character:GetAttribute("TuskAct"))
	local list = {}
	local glow = Instance.new("Highlight")
	glow.Name = "AwakenAura"
	glow.FillColor = main
	glow.FillTransparency = 0.82
	glow.OutlineColor = second
	glow.OutlineTransparency = 0.15
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Parent = character
	table.insert(list, glow)
	local att = Instance.new("Attachment")
	att.Name = "AwakenAura"
	att.Position = Vector3.new(0, -2.4, 0)
	att.Parent = root
	table.insert(list, att)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(main, second)
	sparks.LightEmission = 0.8
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	sparks.Lifetime = NumberRange.new(0.6, 1.1)
	sparks.Rate = VFXLib.particleCount and VFXLib.particleCount(22) or 22
	sparks.Speed = NumberRange.new(5, 9)
	sparks.SpreadAngle = Vector2.new(18, 18)
	sparks.Acceleration = Vector3.new(0, 6, 0)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Shape = Enum.ParticleEmitterShape.Disc
	sparks.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	sparks.Parent = att
	local light = Instance.new("PointLight")
	light.Color = main
	light.Brightness = 1.6
	light.Range = 12
	light.Parent = root
	table.insert(list, light)
	auras[character] = list
end

local function removeAura(character)
	for _, item in ipairs(auras[character] or {}) do
		item:Destroy()
	end
	auras[character] = nil
end

local function shout(data)
	local character = data.Character
	local head = character and character:FindFirstChild("Head")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (head and root) then
		return
	end
	local main, second = colours(data.Act)
	-- The line over the head, punching in.
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(420, 84)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = head
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Position = UDim2.fromScale(0.5, 0.5)
	text.Size = UDim2.fromScale(0.4, 0.4)
	text.Font = Enum.Font.Bangers
	text.TextScaled = true
	text.Text = data.Line or (displayName(data.Act) .. " AWAKENS!")
	text.TextColor3 = main
	text.TextStrokeColor3 = Color3.fromRGB(30, 18, 10)
	text.TextStrokeTransparency = 0
	text.Parent = bb
	local stroke = Instance.new("UIStroke")
	stroke.Color = second
	stroke.Thickness = 2
	stroke.Parent = text
	bb.Parent = head
	VFXLib.animate(0.25, function(a)
		local s = 0.4 + 0.6 * VFXLib.easeOut(a)
		text.Size = UDim2.fromScale(s * 1.05, s)
	end)
	task.delay((data.Shout or 1.2) + 1.6, function()
		bb:Destroy()
	end)
	-- Burst at the feet.
	local feet = root.Position - Vector3.new(0, 2.6, 0)
	VFXLib.shockwave(CFrame.new(feet), { Color = main, Radius = 14, Width = 0.8, Duration = 0.45 })
	VFXLib.burst(root.Position, { Count = 26, Color = second, Speed = 30, Lifetime = 0.6, Direction = Vector3.new(0, 1, 0), Spread = 50 })
	VFXLib.flash(root.Position, main, 6, 26, 0.5)
	local sounds = TuskConfig.Sounds
	if sounds and sounds.AwakeningBuild then
		VFXLib.sound(sounds.AwakeningBuild, root, 0.7, 1)
	end
	if character == Players.LocalPlayer.Character then
		CameraFX.fovPunch(-10, 0.6)
		CameraFX.shake(0.6, 0.5)
		CameraFX.impactFrame(main)
	end
end

function BattleAwakeningClient.init()
	Net.get("TuskFX").OnClientEvent:Connect(function(name, data)
		if name ~= "BattleAwaken" or type(data) ~= "table" then
			return
		end
		if data.Phase == "Shout" then
			shout(data)
		elseif data.Phase == "End" and data.Character then
			removeAura(data.Character)
		end
	end)
	-- The aura follows the Awakened attribute (cheap check, twice a second).
	task.spawn(function()
		while true do
			task.wait(0.5)
			local seen = {}
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				if character and character:GetAttribute("Awakened") then
					seen[character] = true
					if not auras[character] then
						addAura(character)
					end
				end
			end
			for character in pairs(auras) do
				if not seen[character] then
					removeAura(character)
				end
			end
		end
	end)
end

return BattleAwakeningClient
```
