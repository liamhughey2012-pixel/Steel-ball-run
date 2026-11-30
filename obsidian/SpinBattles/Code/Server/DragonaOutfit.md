---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# DragonaOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `DragonaOutfit` (capitals matter) |

**What it does:** Dragona Joestar (Part 9) while they play her (TuskAct 47): an original blocky look built from parts: short two-tone hair: hot pink on top, blonde underneath and at the tips, with a side-swept fringe a cropped pink jacket (white trim, big collar) over a white top dark high-waisted trousers with a wide belt and a gold buckle chunky white-soled boots jewellery: gold hoop earrings, a choker with a pink gem, bangles The player's own hats/hair are hidden while they play her.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **DragonaOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	DragonaOutfit  (ServerScriptService.SpinServer.DragonaOutfit)

	Dragona Joestar (Part 9) while they play her (TuskAct 47): an original
	blocky look built from parts:
	  * short two-tone hair: hot pink on top, blonde underneath and at the
	    tips, with a side-swept fringe
	  * a cropped pink jacket (white trim, big collar) over a white top
	  * dark high-waisted trousers with a wide belt and a gold buckle
	  * chunky white-soled boots
	  * jewellery: gold hoop earrings, a choker with a pink gem, bangles
	The player's own hats/hair are hidden while they play her.
]]

local Players = game:GetService("Players")

local DragonaOutfit = {}
DragonaOutfit.Act = 47

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Dragona" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(232, 78, 158),
	HairShade = Color3.fromRGB(176, 48, 116),
	Blonde = Color3.fromRGB(246, 218, 132),
	Jacket = Color3.fromRGB(226, 70, 150),
	JacketShade = Color3.fromRGB(170, 44, 108),
	Trim = Color3.fromRGB(245, 240, 246),
	Top = Color3.fromRGB(245, 240, 246),
	Pants = Color3.fromRGB(36, 34, 48),
	Belt = Color3.fromRGB(24, 22, 30),
	Gold = Color3.fromRGB(240, 196, 80),
	Gem = Color3.fromRGB(255, 120, 200),
	Boot = Color3.fromRGB(40, 36, 46),
	Sole = Color3.fromRGB(240, 236, 230),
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
	-- Short two-tone hair: pink on top, blonde under it and at the tips.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.12 * s, 0.34 * s, head.Size.Z + 0.12 * s), C.Hair, CFrame.new(0, h + 0.04 * s, 0.03 * s))
	piece(head, outfit, "HairTop", Vector3.new(head.Size.X * 0.8, 0.16 * s, head.Size.Z * 0.8), C.HairShade, CFrame.new(0.06 * s, h + 0.26 * s, 0.05 * s))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.1 * s, 0.6 * s, 0.16 * s), C.Hair, CFrame.new(0, h - 0.32 * s, d + 0.05 * s))
	piece(head, outfit, "BackTips", Vector3.new(head.Size.X + 0.06 * s, 0.16 * s, 0.18 * s), C.Blonde, CFrame.new(0, h - 0.7 * s, d + 0.05 * s))
	-- A side-swept fringe (pink, blonde ends) over one eye's brow.
	piece(head, outfit, "Fringe", Vector3.new(head.Size.X * 0.75, 0.24 * s, 0.14 * s), C.Hair, CFrame.new(-0.1 * s, h - 0.08 * s, -d - 0.05 * s) * CFrame.Angles(0, 0, -0.18))
	piece(head, outfit, "FringeTip", Vector3.new(0.42 * s, 0.24 * s, 0.15 * s), C.Blonde, CFrame.new(w * 0.55, h - 0.26 * s, -d - 0.05 * s) * CFrame.Angles(0, 0, -0.35))
	-- A blonde streak swept back across the top.
	piece(head, outfit, "Streak", Vector3.new(0.3 * s, 0.1 * s, head.Size.Z + 0.1 * s), C.Blonde, CFrame.new(-w * 0.45, h + 0.2 * s, 0.03 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.1 * s, 0.5 * s, head.Size.Z * 0.7), C.Hair, CFrame.new(side * (w + 0.04 * s), h - 0.3 * s, 0.1 * s))
		piece(head, outfit, "SideTip", Vector3.new(0.11 * s, 0.14 * s, head.Size.Z * 0.5), C.Blonde, CFrame.new(side * (w + 0.04 * s), h - 0.6 * s, 0.14 * s))
		-- Gold hoop earrings.
		local hoop = disc(head, outfit, "Earring", 0.24 * s, 0.04 * s, C.Gold, CFrame.new(side * (w + 0.06 * s), -0.22 * s, 0.04 * s) * CFrame.Angles(0, math.pi / 2, 0))
		hoop.Material = Enum.Material.Metal
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "Top", Vector3.new(s.X + 0.04, s.Y + 0.02, s.Z + 0.04), C.Top, CFrame.new())
		-- A cropped jacket: covers the upper part only, open at the front.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "JacketSide", Vector3.new(s.X * 0.36, s.Y * 0.62, s.Z + 0.12), C.Jacket, CFrame.new(side * s.X * 0.33, s.Y * 0.19, 0))
			piece(upper, outfit, "JacketTrim", Vector3.new(0.08, s.Y * 0.62, 0.04), C.Trim, CFrame.new(side * s.X * 0.15, s.Y * 0.19, front - 0.07))
			piece(upper, outfit, "Lapel", Vector3.new(s.X * 0.18, 0.4, 0.06), C.JacketShade, CFrame.new(side * s.X * 0.2, top - 0.2, front - 0.08) * CFrame.Angles(0, 0, side * 0.3))
		end
		piece(upper, outfit, "JacketBack", Vector3.new(s.X + 0.12, s.Y * 0.62, 0.1), C.Jacket, CFrame.new(0, s.Y * 0.19, s.Z / 2 + 0.03))
		piece(upper, outfit, "JacketHem", Vector3.new(s.X + 0.14, 0.12, s.Z + 0.14), C.Trim, CFrame.new(0, -s.Y * 0.12, 0))
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.9, 0.3, s.Z + 0.18), C.JacketShade, CFrame.new(0, top + 0.06, 0.04))
		-- A choker with a pink gem.
		piece(upper, outfit, "Choker", Vector3.new(0.7, 0.12, 0.7), C.Belt, CFrame.new(0, top + 0.2, 0))
		piece(upper, outfit, "Gem", Vector3.new(0.14, 0.14, 0.06), C.Gem, CFrame.new(0, top + 0.16, -0.38)).Material = Enum.Material.Neon
		-- High-waisted trousers come up over the bottom of the top.
		piece(upper, outfit, "HighWaist", Vector3.new(s.X + 0.06, s.Y * 0.32, s.Z + 0.06), C.Pants, CFrame.new(0, -s.Y * 0.34, 0))
		piece(upper, outfit, "Belt", Vector3.new(s.X + 0.1, 0.16, s.Z + 0.1), C.Belt, CFrame.new(0, -s.Y * 0.2, 0))
		piece(upper, outfit, "Buckle", Vector3.new(0.3, 0.2, 0.05), C.Gold, CFrame.new(0, -s.Y * 0.2, front - 0.08)).Material = Enum.Material.Metal
	end
	if lower then
		piece(lower, outfit, "Trousers", lower.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
	end
	for _, side in ipairs({ "Left", "Right" }) do
		for _, part in ipairs({ "UpperArm", "LowerArm" }) do
			local arm = character:FindFirstChild(side .. part)
			if arm then
				piece(arm, outfit, "Sleeve", arm.Size + Vector3.new(0.08, 0.02, 0.08), C.Jacket, CFrame.new())
				if part == "LowerArm" then
					piece(arm, outfit, "Cuff", Vector3.new(arm.Size.X + 0.12, 0.18, arm.Size.Z + 0.12), C.Trim, CFrame.new(0, -arm.Size.Y / 2 + 0.12, 0))
				end
			end
		end
		local hand = character:FindFirstChild(side .. "Hand")
		if hand then
			piece(hand, outfit, "Bangle", Vector3.new(hand.Size.X + 0.14, 0.1, hand.Size.Z + 0.14), C.Gold, CFrame.new(0, hand.Size.Y / 2 + 0.02, 0)).Material = Enum.Material.Metal
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "Boot", Vector3.new(leg.Size.X + 0.16, leg.Size.Y * 0.6, leg.Size.Z + 0.16), C.Boot, CFrame.new(0, -leg.Size.Y * 0.2, 0))
			piece(leg, outfit, "BootCuff", Vector3.new(leg.Size.X + 0.2, 0.14, leg.Size.Z + 0.2), C.Jacket, CFrame.new(0, leg.Size.Y * 0.1, 0))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.14, 0.12, 0.16), C.Boot, CFrame.new(0, 0.04, -0.04))
			piece(foot, outfit, "Sole", Vector3.new(foot.Size.X + 0.16, 0.16, foot.Size.Z + 0.2), C.Sole, CFrame.new(0, -foot.Size.Y / 2 - 0.04, -0.04))
		end
	end
end

function DragonaOutfit.applyLook(character)
	if character:FindFirstChild("DragonaOutfit") then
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
	outfit.Name = "DragonaOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function DragonaOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(DragonaOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[DragonaOutfit] " .. tostring(err))
	end
end

function DragonaOutfit.remove(character)
	local outfit = character:FindFirstChild("DragonaOutfit")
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
		if character:GetAttribute("TuskAct") == DragonaOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == DragonaOutfit.Act then
					DragonaOutfit.apply(character)
				end
			end)
		else
			DragonaOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		DragonaOutfit.remove(character)
		update()
	end)
	update()
end

function DragonaOutfit.init()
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

return DragonaOutfit
```
