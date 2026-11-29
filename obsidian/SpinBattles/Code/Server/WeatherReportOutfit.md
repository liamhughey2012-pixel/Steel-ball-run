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

**What it does:** Gives a character the look of Weather Report (Part 6) while they play him (TuskAct 35), built from blocky parts (no catalog asset ids): a white FLUFFY HOOD-HAT over his head, down to his jaw, with a shaggy edge, two little GOLD HORNS on top and a dark triangle mark under each heavy-lidded dark eyes, pale brows, full lips a dark navy top TORN full of ragged holes (front, back and the short sleeves), a wide torn neckline dark trousers, dark boots, bare forearms The player's own hats/hair are hidden while they play him and come back when they switch. Built on the server so every player sees it.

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
	  * a white FLUFFY HOOD-HAT over his head, down to his jaw, with a
	    shaggy edge, two little GOLD HORNS on top and a dark triangle
	    mark under each
	  * heavy-lidded dark eyes, pale brows, full lips
	  * a dark navy top TORN full of ragged holes (front, back and the
	    short sleeves), a wide torn neckline
	  * dark trousers, dark boots, bare forearms
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local WeatherReportOutfit = {}
WeatherReportOutfit.Act = 35

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "WeatherReport" -- (for its alternate looks)

local C = {
	Hood = Color3.fromRGB(246, 246, 250),
	HoodShade = Color3.fromRGB(214, 212, 224),
	Horn = Color3.fromRGB(176, 112, 30),
	HornTip = Color3.fromRGB(120, 72, 16),
	Mark = Color3.fromRGB(28, 28, 36),
	Brow = Color3.fromRGB(200, 196, 206),
	Skin = Color3.fromRGB(238, 196, 160),
	Top = Color3.fromRGB(34, 44, 104),
	TopShade = Color3.fromRGB(20, 26, 70),
	Pants = Color3.fromRGB(40, 46, 80),
	Boot = Color3.fromRGB(30, 32, 44),
	Eye = Color3.fromRGB(40, 36, 40),
	Lips = Color3.fromRGB(214, 150, 130),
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
	-- The white fluffy hood-hat: over the top, down the back and both sides
	-- to his jaw, with a shaggy edge round his face.
	piece(head, outfit, "HoodTop", Vector3.new(head.Size.X + 0.3 * s, 0.4 * s, head.Size.Z + 0.3 * s), C.Hood, CFrame.new(0, h + 0.12 * s, 0.05 * s))
	ball(head, outfit, "HoodDome", head.Size.X + 0.25 * s, C.Hood, CFrame.new(0, h + 0.05 * s, 0.12 * s))
	piece(head, outfit, "HoodBack", Vector3.new(head.Size.X + 0.34 * s, head.Size.Y + 0.4 * s, 0.24 * s), C.Hood, CFrame.new(0, -0.12 * s, d + 0.12 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HoodSide", Vector3.new(0.2 * s, head.Size.Y + 0.25 * s, head.Size.Z + 0.25 * s), C.Hood, CFrame.new(side * (w + 0.1 * s), -0.15 * s, 0.08 * s))
		-- Shaggy fur along the brow and down the cheeks.
		for k = 0, 3 do
			ball(head, outfit, "Fur", (0.2 + (k % 2) * 0.06) * s, k % 2 == 0 and C.Hood or C.HoodShade, CFrame.new(side * (w + 0.02 * s), 0.2 * s - k * 0.22 * s, -d + 0.02 * s))
		end
		for k = 0, 2 do
			ball(head, outfit, "Fur", (0.22 + (k % 2) * 0.05) * s, k % 2 == 0 and C.HoodShade or C.Hood, CFrame.new(side * (0.15 + k * 0.17) * s, h + 0.02 * s, -d - 0.02 * s))
		end
		-- A little gold horn on each side of the top, curving forward, with a
		-- dark triangle mark under it.
		local base = CFrame.new(side * 0.42 * s, h + 0.42 * s, -d + 0.05 * s) * CFrame.Angles(-0.35, 0, side * -0.55)
		piece(head, outfit, "Horn", Vector3.new(0.24 * s, 0.32 * s, 0.24 * s), C.Horn, base)
		piece(head, outfit, "HornMid", Vector3.new(0.18 * s, 0.22 * s, 0.18 * s), C.Horn, base * CFrame.new(0, 0.24 * s, -0.05 * s) * CFrame.Angles(-0.5, 0, 0))
		piece(head, outfit, "HornTip", Vector3.new(0.11 * s, 0.18 * s, 0.11 * s), C.HornTip, base * CFrame.new(0, 0.38 * s, -0.17 * s) * CFrame.Angles(-1.0, 0, 0))
		piece(head, outfit, "HornMark", Vector3.new(0.2 * s, 0.2 * s, 0.03 * s), C.Mark, CFrame.new(side * 0.36 * s, h + 0.22 * s, -d - 0.17 * s) * CFrame.Angles(0, 0, math.pi / 4))
		-- Heavy-lidded dark eyes under pale brows.
		piece(head, outfit, "EyeWhite", Vector3.new(0.2 * s, 0.08 * s, 0.025 * s), Color3.fromRGB(246, 240, 234), CFrame.new(side * 0.2 * s, 0.05 * s, -d - 0.008 * s))
		piece(head, outfit, "Eye", Vector3.new(0.08 * s, 0.075 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, -d - 0.012 * s))
		piece(head, outfit, "Lid", Vector3.new(0.23 * s, 0.045 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.2 * s, 0.1 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * 0.12))
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.2 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * 0.1))
	end
	-- Full lips, a cleft chin.
	piece(head, outfit, "Lips", Vector3.new(0.22 * s, 0.07 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, -d - 0.01 * s))
	piece(head, outfit, "Chin", Vector3.new(0.02 * s, 0.08 * s, 0.03 * s), Color3.fromRGB(190, 140, 110), CFrame.new(0, -0.45 * s, -d - 0.01 * s))
end

-- A ragged hole torn in his top: a skin patch with a jagged dark rim.
local function tear(parent, outfit, x, y, z, size, angle)
	piece(parent, outfit, "TearRim", Vector3.new(size.X + 0.08, size.Y + 0.06, 0.02), C.TopShade, CFrame.new(x, y, z) * CFrame.Angles(0, 0, angle))
	piece(parent, outfit, "Tear", Vector3.new(size.X, size.Y, 0.025), C.Skin, CFrame.new(x, y, z - (z < 0 and 0.006 or -0.006)) * CFrame.Angles(0, 0, angle))
	piece(parent, outfit, "TearJag", Vector3.new(size.X * 0.45, size.X * 0.45, 0.025), C.Skin, CFrame.new(x + size.X * 0.45, y, z - (z < 0 and 0.006 or -0.006)) * CFrame.Angles(0, 0, angle + math.pi / 4))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		local tsize = s + Vector3.new(0.08, 0.02, 0.08)
		piece(upper, outfit, "Top", tsize, C.Top, CFrame.new())
		local zf, zb = -tsize.Z / 2 - 0.012, tsize.Z / 2 + 0.012
		-- A wide, torn neckline.
		piece(upper, outfit, "Neck", Vector3.new(s.X * 0.5, 0.3, 0.03), C.Skin, CFrame.new(0, hy - 0.12, zf - 0.004))
		piece(upper, outfit, "NeckV", Vector3.new(0.3, 0.3, 0.03), C.Skin, CFrame.new(0, hy - 0.28, zf - 0.004) * CFrame.Angles(0, 0, math.pi / 4))
		-- Holes torn all over it, front and back.
		for _, hole in ipairs({ { -0.55, 0.22, 0.55, 0.26, 0.4 }, { 0.45, 0.02, 0.6, 0.22, -0.3 }, { -0.15, -0.32, 0.5, 0.2, 0.2 }, { 0.6, -0.4, 0.4, 0.2, 0.6 } }) do
			tear(upper, outfit, hole[1] * s.X / 2, hole[2] * s.Y, zf - 0.008, Vector2.new(hole[3], hole[4]), hole[5])
		end
		for _, hole in ipairs({ { 0.4, 0.3, 0.6, 0.24, -0.4 }, { -0.5, -0.2, 0.55, 0.22, 0.3 } }) do
			tear(upper, outfit, hole[1] * s.X / 2, hole[2] * s.Y, zb + 0.008, Vector2.new(hole[3], hole[4]), hole[5])
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.08, 0.02, 0.08), C.Pants, CFrame.new())
		piece(lower, outfit, "TopHem", Vector3.new(ls.X + 0.1, 0.2, ls.Z + 0.1), C.Top, CFrame.new(0, ls.Y / 2 - 0.05, 0))
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			local upperArm = name:find("Upper") ~= nil
			if upperArm then
				-- Short torn sleeves over the shoulders.
				piece(arm, outfit, "Sleeve", as + Vector3.new(0.06, 0.01, 0.06), C.Top, CFrame.new())
				local side = name:find("Left") and -1 or 1
				tear(arm, outfit, 0, -as.Y * 0.15, -as.Z / 2 - 0.04, Vector2.new(as.X * 0.7, as.Y * 0.26), side * 0.3)
				piece(arm, outfit, "SleeveEnd", Vector3.new(as.X + 0.02, as.Y * 0.25, as.Z + 0.02), C.Skin, CFrame.new(0, -as.Y * 0.38, 0))
			else
				piece(arm, outfit, "Skin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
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

function WeatherReportOutfit.applyLook(character)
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

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function WeatherReportOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(WeatherReportOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[WeatherReportOutfit] " .. tostring(err))
	end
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
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		WeatherReportOutfit.remove(character)
		update()
	end)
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
