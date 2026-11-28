---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# WeatherReportOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `WeatherReportOutfit` (capitals matter) |

**What it does:** Gives a character the look of Weather Report (Part 6) while they play him (TuskAct 35), built from blocky parts (no catalog asset ids): a big puffy CLOUD cap (a cluster of white-lavender puffs) over dark navy hair that falls to his neck at the sides and back calm narrow eyes under straight brows a pale grey sleeveless top with a high collar and navy ridges across it, a navy sash at the waist dark slate trousers, dark boots; pale grey arm guards The player's own hats/hair are hidden while they play him and come back when they switch. Built on the server so every player sees it.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **WeatherReportOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	WeatherReportOutfit  (ServerScriptService.SpinServer.WeatherReportOutfit)

	Gives a character the look of Weather Report (Part 6) while they play
	him (TuskAct 35), built from blocky parts (no catalog asset ids):
	  * a big puffy CLOUD cap (a cluster of white-lavender puffs) over dark
	    navy hair that falls to his neck at the sides and back
	  * calm narrow eyes under straight brows
	  * a pale grey sleeveless top with a high collar and navy ridges
	    across it, a navy sash at the waist
	  * dark slate trousers, dark boots; pale grey arm guards
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local WeatherReportOutfit = {}
WeatherReportOutfit.Act = 35

local C = {
	Cloud = Color3.fromRGB(240, 242, 250),
	CloudShade = Color3.fromRGB(200, 206, 230),
	Hair = Color3.fromRGB(34, 40, 70),
	HairShade = Color3.fromRGB(24, 28, 52),
	Skin = Color3.fromRGB(236, 204, 176),
	Top = Color3.fromRGB(222, 224, 234),
	Ridge = Color3.fromRGB(56, 70, 120),
	Sash = Color3.fromRGB(50, 64, 116),
	Pants = Color3.fromRGB(70, 76, 100),
	Boot = Color3.fromRGB(36, 38, 50),
	Guard = Color3.fromRGB(190, 196, 214),
	Eye = Color3.fromRGB(90, 120, 170),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = material or Enum.Material.SmoothPlastic
	p.Size = size
	p.Color = color
	p.CFrame = parent.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = p
	weld.Parent = p
	p.Parent = outfit
	return p
end

local function ball(parent, outfit, name, d, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(d, d, d), color, offset)
	p.Shape = Enum.PartType.Ball
	return p
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Dark navy hair at the sides and back, to his neck.
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.12 * s, head.Size.Y * 0.95, 0.18 * s), C.Hair, CFrame.new(0, -0.1 * s, d + 0.07 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.14 * s, 0.95 * s, head.Size.Z * 0.9), C.Hair, CFrame.new(side * (w + 0.05 * s), -0.1 * s, 0.04 * s))
		piece(head, outfit, "HairFront", Vector3.new(0.16 * s, 0.6 * s, 0.1 * s), C.HairShade, CFrame.new(side * (w - 0.05 * s), -0.15 * s, -d - 0.02 * s))
		-- Calm narrow eyes, straight brows.
		piece(head, outfit, "Eye", Vector3.new(0.18 * s, 0.05 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.2 * s, 0.06 * s, -d - 0.01 * s))
		piece(head, outfit, "Lid", Vector3.new(0.22 * s, 0.035 * s, 0.03 * s), C.HairShade, CFrame.new(side * 0.2 * s, 0.1 * s, -d - 0.012 * s))
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.04 * s, 0.03 * s), C.HairShade, CFrame.new(side * 0.2 * s, 0.2 * s, -d - 0.012 * s))
	end
	piece(head, outfit, "Mouth", Vector3.new(0.16 * s, 0.025 * s, 0.03 * s), Color3.fromRGB(150, 100, 100), CFrame.new(0, -0.25 * s, -d - 0.01 * s))
	-- The big puffy cloud cap: a band round his brow and puffs piled on top.
	piece(head, outfit, "CapBand", Vector3.new(head.Size.X + 0.16 * s, 0.22 * s, head.Size.Z + 0.16 * s), C.CloudShade, CFrame.new(0, h - 0.02 * s, 0))
	for _, p in ipairs({
		{ 0, 0.3, 0, 0.9 }, { -0.4, 0.2, -0.15, 0.6 }, { 0.4, 0.2, -0.15, 0.6 }, { -0.35, 0.22, 0.3, 0.62 }, { 0.35, 0.22, 0.3, 0.62 },
		{ 0, 0.25, -0.4, 0.55 }, { 0, 0.3, 0.42, 0.6 }, { -0.18, 0.55, 0.05, 0.5 }, { 0.2, 0.52, -0.05, 0.48 }, { 0.62, 0.05, 0.05, 0.42 }, { -0.62, 0.05, 0.05, 0.42 },
	}) do
		ball(head, outfit, "CloudPuff", p[4] * s, (p[2] > 0.4 or math.abs(p[1]) > 0.5) and C.CloudShade or C.Cloud, CFrame.new(p[1] * s, h + p[2] * s, p[3] * s))
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		local tsize = s + Vector3.new(0.08, 0.02, 0.08)
		piece(upper, outfit, "Top", tsize, C.Top, CFrame.new())
		-- A high collar.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.55, 0.35, s.Z + 0.16), C.Top, CFrame.new(0, hy + 0.12, 0))
		piece(upper, outfit, "CollarRim", Vector3.new(s.X * 0.57, 0.06, s.Z + 0.18), C.Ridge, CFrame.new(0, hy + 0.3, 0))
		-- Navy ridges across the top, a seam down the front.
		for k = 0, 3 do
			piece(upper, outfit, "Ridge", Vector3.new(tsize.X + 0.02, 0.06, tsize.Z + 0.02), C.Ridge, CFrame.new(0, hy * 0.55 - k * s.Y * 0.22, 0))
		end
		piece(upper, outfit, "Seam", Vector3.new(0.06, s.Y, 0.03), C.Ridge, CFrame.new(0, 0, -tsize.Z / 2 - 0.01))
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.08, 0.02, 0.08), C.Pants, CFrame.new())
		piece(lower, outfit, "Sash", Vector3.new(ls.X + 0.14, 0.26, ls.Z + 0.14), C.Sash, CFrame.new(0, ls.Y / 2 - 0.05, 0))
		piece(lower, outfit, "SashTail", Vector3.new(0.22, 0.6, 0.06), C.Sash, CFrame.new(ls.X / 2 - 0.2, -0.15, -ls.Z / 2 - 0.1) * CFrame.Angles(0, 0, 0.15))
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "Skin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				piece(arm, outfit, "Guard", Vector3.new(as.X + 0.1, as.Y * 0.5, as.Z + 0.1), C.Guard, CFrame.new(0, -as.Y * 0.2, 0))
				piece(arm, outfit, "GuardBand", Vector3.new(as.X + 0.12, 0.06, as.Z + 0.12), C.Ridge, CFrame.new(0, as.Y * 0.04, 0))
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.1, 0.02, 0.1), C.Pants, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.08, 0.1, 0.16), C.Boot, CFrame.new(0, 0.03, -0.04))
		end
	end
end

function WeatherReportOutfit.apply(character)
	if character:FindFirstChild("WeatherReportOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local store = { Hidden = {} }
	saved[character] = store
	for _, d in ipairs(character:GetChildren()) do
		if d:IsA("Accessory") then
			local handle = d:FindFirstChild("Handle")
			local kind = d.AccessoryType
			if handle and (kind == Enum.AccessoryType.Hat or kind == Enum.AccessoryType.Hair or kind == Enum.AccessoryType.Unknown) then
				store.Hidden[handle] = handle.Transparency
				handle.Transparency = 1
			end
		end
	end
	local outfit = Instance.new("Model")
	outfit.Name = "WeatherReportOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

function WeatherReportOutfit.remove(character)
	local outfit = character:FindFirstChild("WeatherReportOutfit")
	if outfit then
		outfit:Destroy()
	end
	local store = saved[character]
	if not store then
		return
	end
	saved[character] = nil
	for thing, transparency in pairs(store.Hidden) do
		if thing.Parent then
			thing.Transparency = transparency
		end
	end
end

local function watch(character)
	local function update()
		if character:GetAttribute("TuskAct") == WeatherReportOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == WeatherReportOutfit.Act then
					WeatherReportOutfit.apply(character)
				end
			end)
		else
			WeatherReportOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	update()
end

function WeatherReportOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Stand-user NPCs (StandBots) wear the outfit too.
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return WeatherReportOutfit
```
