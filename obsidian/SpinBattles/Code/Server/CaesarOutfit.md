---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# CaesarOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `CaesarOutfit` (capitals matter) |

**What it does:** Caesar Antonio Zeppeli (Part 2: Battle Tendency) while they play him (TuskAct 44), built from blocky parts: swept-back blond hair his HEADBAND: pink, with a row of blue and white triangles the two little triangle marks under his eyes a fitted teal top, cropped, with a white scarf-collar fingerless purple gloves (the soap's in them) a black belt, slim dark trousers, dark boots The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **CaesarOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	CaesarOutfit  (ServerScriptService.SpinServer.CaesarOutfit)

	Caesar Antonio Zeppeli (Part 2: Battle Tendency) while they play him
	(TuskAct 44), built from blocky parts:
	  * swept-back blond hair
	  * his HEADBAND: pink, with a row of blue and white triangles
	  * the two little triangle marks under his eyes
	  * a fitted teal top, cropped, with a white scarf-collar
	  * fingerless purple gloves (the soap's in them)
	  * a black belt, slim dark trousers, dark boots
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local CaesarOutfit = {}
CaesarOutfit.Act = 44

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Caesar" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(246, 212, 110),
	HairShade = Color3.fromRGB(220, 180, 80),
	Band = Color3.fromRGB(236, 120, 170),
	Tri = Color3.fromRGB(70, 110, 210),
	TriLight = Color3.fromRGB(244, 244, 248),
	Mark = Color3.fromRGB(226, 90, 140),
	Top = Color3.fromRGB(60, 160, 170),
	TopShade = Color3.fromRGB(44, 124, 134),
	Collar = Color3.fromRGB(244, 244, 240),
	Glove = Color3.fromRGB(120, 70, 160),
	Belt = Color3.fromRGB(30, 30, 34),
	Buckle = Color3.fromRGB(210, 190, 120),
	Pants = Color3.fromRGB(40, 44, 64),
	PantsShade = Color3.fromRGB(30, 32, 48),
	Boot = Color3.fromRGB(34, 30, 34),
}

local saved = setmetatable({}, { __mode = "k" })

local function piece(parent, outfit, name, size, color, offset)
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
	p.Material = Enum.Material.SmoothPlastic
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

-- A flat disc facing forward (-Z).
local function disc(parent, outfit, name, d, depth, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(depth, d, d), color, offset * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Swept-back blond hair.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.1 * s, 0.42 * s, head.Size.Z + 0.12 * s), C.Hair, CFrame.new(0, h + 0.02 * s, 0.06 * s))
	piece(head, outfit, "HairSwept", Vector3.new(head.Size.X * 0.9, 0.3 * s, 0.5 * s), C.HairShade, CFrame.new(0, h + 0.12 * s, d * 0.4) * CFrame.Angles(0.4, 0, 0))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.08 * s, 0.7 * s, 0.14 * s), C.Hair, CFrame.new(0, h - 0.4 * s, d + 0.05 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.1 * s, 0.6 * s, head.Size.Z * 0.7), C.Hair, CFrame.new(side * (w + 0.03 * s), h - 0.36 * s, 0.1 * s))
		-- The two little triangles under his eyes.
		piece(head, outfit, "CheekMark", Vector3.new(0.1 * s, 0.1 * s, 0.04 * s), C.Mark, CFrame.new(side * 0.24 * s, -0.08 * s, -d - 0.02 * s) * CFrame.Angles(0, 0, math.pi / 4))
	end
	-- The headband: pink, with a row of triangles.
	piece(head, outfit, "Headband", Vector3.new(head.Size.X + 0.12 * s, 0.22 * s, head.Size.Z + 0.12 * s), C.Band, CFrame.new(0, h - 0.24 * s, 0))
	for k = -2, 2 do
		local tri = piece(head, outfit, "BandTriangle", Vector3.new(0.14 * s, 0.14 * s, 0.04 * s), k % 2 == 0 and C.Tri or C.TriLight, CFrame.new(k * 0.2 * s, h - 0.24 * s, -d - 0.08 * s) * CFrame.Angles(0, 0, math.pi / 4))
		tri.Material = Enum.Material.SmoothPlastic
	end
	piece(head, outfit, "BandTail", Vector3.new(0.14 * s, 0.6 * s, 0.05 * s), C.Band, CFrame.new(0.18 * s, h - 0.55 * s, d + 0.1 * s) * CFrame.Angles(0, 0, 0.25))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		-- A fitted teal top, cropped above the waist.
		piece(upper, outfit, "Top", Vector3.new(s.X + 0.08, s.Y * 0.78, s.Z + 0.08), C.Top, CFrame.new(0, s.Y * 0.11, 0))
		piece(upper, outfit, "TopHem", Vector3.new(s.X + 0.1, 0.12, s.Z + 0.1), C.TopShade, CFrame.new(0, -s.Y * 0.28, 0))
		-- The white scarf-collar.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.8, 0.3, s.Z + 0.24), C.Collar, CFrame.new(0, top - 0.04, 0))
		piece(upper, outfit, "CollarTail", Vector3.new(0.3, 0.6, 0.06), C.Collar, CFrame.new(0.2, top - 0.45, front - 0.06) * CFrame.Angles(0, 0, -0.2))
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.16, 0.16, ls.Z + 0.16), C.Belt, CFrame.new(0, ls.Y / 2 - 0.06, 0))
		piece(lower, outfit, "Buckle", Vector3.new(0.24, 0.16, 0.06), C.Buckle, CFrame.new(0, ls.Y / 2 - 0.06, -ls.Z / 2 - 0.1))
	end
	-- Teal sleeves to the elbow; purple fingerless gloves.
	for _, side in ipairs({ "Left", "Right" }) do
		local upperArm = character:FindFirstChild(side .. "UpperArm")
		if upperArm then
			piece(upperArm, outfit, "Sleeve", upperArm.Size + Vector3.new(0.08, 0.02, 0.08), C.Top, CFrame.new())
		end
		local hand = character:FindFirstChild(side .. "Hand")
		if hand then
			piece(hand, outfit, "Glove", hand.Size + Vector3.new(0.08, -0.08, 0.08), C.Glove, CFrame.new(0, 0.04, 0))
		end
		local lowerArm = character:FindFirstChild(side .. "LowerArm")
		if lowerArm then
			piece(lowerArm, outfit, "GloveCuff", Vector3.new(lowerArm.Size.X + 0.1, 0.36, lowerArm.Size.Z + 0.1), C.Glove, CFrame.new(0, -lowerArm.Size.Y / 2 + 0.2, 0))
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "Crease", Vector3.new(0.04, leg.Size.Y * 0.9, 0.04), C.PantsShade, CFrame.new(0, 0, -leg.Size.Z / 2 - 0.04))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.1, 0.12, 0.14), C.Boot, CFrame.new(0, 0.04, -0.04))
		end
	end
end

function CaesarOutfit.applyLook(character)
	if character:FindFirstChild("CaesarOutfit") then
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
	outfit.Name = "CaesarOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function CaesarOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(CaesarOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[CaesarOutfit] " .. tostring(err))
	end
end

function CaesarOutfit.remove(character)
	local outfit = character:FindFirstChild("CaesarOutfit")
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
		if character:GetAttribute("TuskAct") == CaesarOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == CaesarOutfit.Act then
					CaesarOutfit.apply(character)
				end
			end)
		else
			CaesarOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		CaesarOutfit.remove(character)
		update()
	end)
	update()
end

function CaesarOutfit.init()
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

return CaesarOutfit
```
