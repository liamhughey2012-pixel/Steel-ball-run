---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient"
updated: 2026-11-22
---
# DevilsPalmClient

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient` |
| **Exact name** | `DevilsPalmClient` (capitals matter) |

**What it does:** THE DEVIL'S PALM, on screen (server: DevilsPalmService, WorldFX "DevilsPalm"): a title card when it opens ("THE DEVIL'S PALM HAS APPEARED") and a tall column of swirling violet dust over it, so it can be found from far away inside: the world tints violet and dusty falling rocks: a red warning circle, then a boulder drops and bursts THE TRIAL: "THE TRIAL 7 / 15" at the bottom of the screen AWAKENED: a short orbit round you (TuskConfig.Cutscenes.DevilsPalm), a title card, and a violet glow; everyone near hears about it

## How to add it
1. In Studio's Explorer, find **SpinClient** (StarterPlayer › StarterPlayerScripts › SpinClient).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **DevilsPalmClient**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	DevilsPalmClient  (StarterPlayerScripts.SpinClient.DevilsPalmClient)

	THE DEVIL'S PALM, on screen (server: DevilsPalmService, WorldFX
	"DevilsPalm"):
	  * a title card when it opens ("THE DEVIL'S PALM HAS APPEARED") and a
	    tall column of swirling violet dust over it, so it can be found from
	    far away
	  * inside: the world tints violet and dusty
	  * falling rocks: a red warning circle, then a boulder drops and bursts
	  * THE TRIAL: "THE TRIAL 7 / 15" at the bottom of the screen
	  * AWAKENED: a short orbit round you (TuskConfig.Cutscenes.DevilsPalm),
	    a title card, and a violet glow; everyone near hears about it
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)
local Net = require(Shared.Net)
local VFXLib = require(script.Parent.VFXLib)
local CameraFX = require(script.Parent.CameraFX)
local TuskVFX = require(script.Parent.TuskVFX)
local Cinematic = require(script.Parent.Cinematic)
local Cutscenes = require(script.Parent.Cutscenes)
local UITheme = require(script.Parent.UI.UITheme)

local DevilsPalmClient = {}
local player = Players.LocalPlayer
local VIOLET = Color3.fromRGB(190, 120, 255)
local DUST = Color3.fromRGB(150, 110, 170)
local ROCK = Color3.fromRGB(110, 86, 68)
local RED = Color3.fromRGB(230, 60, 50)

local current -- { Position, Radius, Column = {parts}, Tint }
local gui, trialLabel

local function myRoot()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 260, (size or 260) / 5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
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
	VFXLib.animate(duration or 1.5, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
	end, function()
		bb:Destroy()
	end)
end

-- A tall column of swirling dust over the Palm.
local function makeColumn(at, lasts)
	local parts = {}
	for k = 1, 8 do
		local p = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(14, 10 + k * 2, 10 + k * 2), Color = DUST, Material = Enum.Material.ForceField, Transparency = 0.5 })
		p.Shape = Enum.PartType.Cylinder
		table.insert(parts, p)
	end
	local t0 = os.clock()
	VFXLib.animate(lasts, function(a)
		local fade = math.min(1, a * 20) * (a > 0.96 and (1 - a) / 0.04 or 1)
		local t = os.clock() - t0
		for k, p in ipairs(parts) do
			local y = 8 + (k - 1) * 13
			p.CFrame = CFrame.new(at + Vector3.new(math.sin(t * 0.7 + k) * 1.5, y, math.cos(t * 0.6 + k) * 1.5)) * CFrame.Angles(0, t * (0.6 + k * 0.1), math.pi / 2)
			p.Transparency = 1 - 0.45 * fade * (1 - k / 12)
		end
	end, function()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
	return parts
end

local function rockWarn(at, delay, radius)
	local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, radius * 2, radius * 2), CFrame = CFrame.new(at + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = RED, Material = Enum.Material.Neon, Transparency = 0.7 })
	ring.Shape = Enum.PartType.Cylinder
	local rock = VFXLib.part({ Size = Vector3.new(3.4, 3, 3.4), Color = ROCK, Material = Enum.Material.Slate, Transparency = 0 })
	VFXLib.animate(delay, function(a)
		ring.Transparency = 0.7 - 0.4 * a
		local y = 40 * (1 - a * a)
		rock.CFrame = CFrame.new(at + Vector3.new(0, 1.5 + y, 0)) * CFrame.Angles(a * 4, a * 3, 0)
	end, function()
		ring:Destroy()
		rock:Destroy()
	end)
end

local function rockLand(at, radius)
	VFXLib.burst(at + Vector3.new(0, 1, 0), { Count = 12, Color = ROCK, Speed = 18, Lifetime = 0.5 })
	TuskVFX.CreateGroundCracks(at, { Radius = radius, Color = ROCK })
	local r = myRoot()
	if r and (r.Position - at).Magnitude < 30 then
		CameraFX.shake(0.25, 0.15)
	end
end

local function setTrial(text)
	if trialLabel then
		trialLabel.Text = text or ""
		trialLabel.Visible = text ~= nil
	end
end

local function awakenedShot(character)
	local cc = TuskConfig.Cutscenes or {}
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or cc.Enabled == false or cc.DevilsPalm == false then
		return
	end
	local c = root.Position
	local function orbit(a)
		return function()
			return root.Parent and CFrame.lookAt(root.Position + Vector3.new(math.cos(a) * 10, 4, math.sin(a) * 10), root.Position + Vector3.new(0, 1.5, 0)) or nil
		end
	end
	Cutscenes.play({
		{ From = orbit(0), To = orbit(math.pi * 0.8), Time = 2.4, Linear = true, FOV = { 58, 50 }, Title = "THE DEVIL'S PALM", Subtitle = "YOU HAVE BEEN AWAKENED", Color = VIOLET },
	}, { Priority = 2, Skippable = true })
	local burst = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(c), Color = VIOLET, Material = Enum.Material.Neon, Transparency = 0.2 })
	burst.Shape = Enum.PartType.Ball
	VFXLib.animate(0.8, function(a)
		local d = 2 + 20 * VFXLib.easeOut(a)
		burst.Size = Vector3.new(d, d, d)
		burst.Transparency = 0.2 + 0.8 * a
	end, function()
		burst:Destroy()
	end)
end

local function onWorld(kind, data)
	if kind ~= "DevilsPalm" or typeof(data) ~= "table" then
		return
	end
	if data.Phase == "Appeared" and data.Position then
		current = { Position = data.Position, Radius = data.Radius or 24 }
		current.Column = makeColumn(data.Position, data.Lasts or 240)
		Cinematic.title("SOMETHING HAS OPENED IN THE DESERT", "THE DEVIL'S PALM", VIOLET, data.Corpse and "A PART OF THE SAINT'S CORPSE LIES IN IT" or "FOLLOW THE COLUMN OF DUST", 2.6)
	elseif data.Phase == "Vanished" then
		current = nil
		setTrial(nil)
		Cinematic.title("THE SAND CLOSES OVER IT", "THE DEVIL'S PALM IS GONE", VIOLET, "IT WILL OPEN AGAIN SOMEWHERE ELSE", 2)
	elseif data.Phase == "Rock" and data.Position then
		rockWarn(data.Position, data.Delay or 1, data.Radius or 5)
	elseif data.Phase == "RockLand" and data.Position then
		rockLand(data.Position, data.Radius or 5)
	elseif data.Phase == "Progress" then
		if (data.Have or 0) >= (data.Need or 15) then
			setTrial(nil)
		else
			setTrial(string.format("THE TRIAL  %d / %d", data.Have or 0, data.Need or 15))
		end
	elseif data.Phase == "Awakened" then
		local character = data.Character
		if data.Player == player.UserId then
			setTrial(nil)
			awakenedShot(character)
			task.delay(2.5, function()
				Cinematic.title("THE DEVIL'S PALM", data.TuskAct and ("TUSK ACT " .. data.TuskAct) or "AWAKENED", VIOLET, "HIT HARDER · TAKE LESS · ULTIMATE CHARGES FASTER · " .. tostring(data.Time or 120) .. " S", 2.6)
			end)
		elseif typeof(character) == "Instance" then
			label(character:FindFirstChild("Head"), "AWAKENED BY THE DEVIL'S PALM", VIOLET, 2.4, 380)
		end
	end
end

-- Inside: a violet, dusty tint; and a glint round anyone awakened.
local tint
local nextGlint = 0
local function step()
	local r = myRoot()
	local isIn = false
	if current and r then
		local d = Vector3.new(r.Position.X - current.Position.X, 0, r.Position.Z - current.Position.Z).Magnitude
		isIn = d <= current.Radius and math.abs(r.Position.Y - current.Position.Y) < 12
	end
	if isIn and not tint then
		tint = Instance.new("ColorCorrectionEffect")
		tint.Name = "DevilsPalmTint"
		tint.TintColor = Color3.fromRGB(230, 210, 255)
		tint.Saturation = -0.25
		tint.Contrast = 0.1
		tint.Parent = Lighting
	elseif not isIn and tint then
		tint:Destroy()
		tint = nil
		if not current then
			setTrial(nil)
		end
	end
	if os.clock() >= nextGlint then
		nextGlint = os.clock() + 0.3
		local now = workspace:GetServerTimeNow()
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			local pr = c and c:FindFirstChild("HumanoidRootPart")
			if pr and (c:GetAttribute("PalmAwakenUntil") or 0) > now then
				VFXLib.burst(pr.Position + Vector3.new((math.random() - 0.5) * 2, math.random() * 3 - 1, (math.random() - 0.5) * 2), { Count = 2, Color = VIOLET, Speed = 2, Lifetime = 0.5 })
			end
		end
	end
end

function DevilsPalmClient.init()
	if (TuskConfig.DevilsPalm or {}).Enabled == false then
		return
	end
	gui = UITheme.new("ScreenGui", { Name = "SpinDevilsPalm", ResetOnSpawn = false, DisplayOrder = 9 }, player:WaitForChild("PlayerGui"))
	trialLabel = UITheme.label(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -150), Size = UDim2.fromOffset(360, 40), Text = "", Font = UITheme.Font.Title, TextColor3 = VIOLET, TextStrokeTransparency = 0.2, Visible = false })
	Net.get("WorldFX").OnClientEvent:Connect(onWorld)
	RunService.RenderStepped:Connect(step)
end

return DevilsPalmClient
```
