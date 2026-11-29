---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# PucciOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `PucciOutfit` (capitals matter) |

**What it does:** Gives a character the look of Enrico Pucci (Part 6) while they play him (TuskAct 36), built from blocky parts (no catalog asset ids), matched to his art: short WHITE hair, cropped close with dark lines shaved into it brown skin, a scar line down the middle of his forehead, sharp brows a long charcoal-black PRIEST'S ROBE to his ankles, with a silver clerical COLLAR, an ornate GOLD CROSS across his chest, two gold stripes running down the front to the hem, and a gold cuff band on one wrist The player's own hats/hair are hidden while they play him and come back when they switch. Built on the server so every player sees it.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PucciOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	PucciOutfit  (ServerScriptService.SpinServer.PucciOutfit)

	Gives a character the look of Enrico Pucci (Part 6) while they play him
	(TuskAct 36), built from blocky parts (no catalog asset ids), matched to
	his art:
	  * short WHITE hair, cropped close with dark lines shaved into it
	  * brown skin, a scar line down the middle of his forehead, sharp brows
	  * a long charcoal-black PRIEST'S ROBE to his ankles, with a silver
	    clerical COLLAR, an ornate GOLD CROSS across his chest, two gold
	    stripes running down the front to the hem, and a gold cuff band
	    on one wrist
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local PucciOutfit = {}
PucciOutfit.Act = 36
-- He keeps the robe as C-Moon (37) and Made in Heaven (38) too.
PucciOutfit.Acts = { [36] = true, [37] = true, [38] = true }

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Pucci" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(232, 230, 244),
	HairLine = Color3.fromRGB(150, 148, 168),
	Skin = Color3.fromRGB(150, 98, 72),
	Scar = Color3.fromRGB(96, 56, 40),
	Brow = Color3.fromRGB(60, 50, 50),
	Robe = Color3.fromRGB(34, 34, 38),
	RobeShade = Color3.fromRGB(22, 22, 26),
	Gold = Color3.fromRGB(226, 164, 78),
	GoldLight = Color3.fromRGB(244, 214, 140),
	Collar = Color3.fromRGB(196, 200, 206),
	Eye = Color3.fromRGB(70, 60, 60),
	Lips = Color3.fromRGB(110, 66, 56),
	Shoe = Color3.fromRGB(26, 26, 30),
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
	-- His brown skin over the head (the face is drawn on top of it).
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	-- Short white hair cropped close, a flat top with lines shaved in.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.06 * s, 0.32 * s, head.Size.Z + 0.08 * s), C.Hair, CFrame.new(0, h + 0.06 * s, 0.03 * s))
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.06 * s, head.Size.Y * 0.55, 0.08 * s), C.Hair, CFrame.new(0, h * 0.35, d + 0.03 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.06 * s, head.Size.Y * 0.45, head.Size.Z * 0.8), C.Hair, CFrame.new(side * (w + 0.02 * s), h * 0.45, 0.06 * s))
		-- The shaved lines: curving back from his temples.
		for k = 0, 1 do
			piece(head, outfit, "HairLine", Vector3.new(0.08 * s, 0.03 * s, head.Size.Z * 0.6), C.HairLine, CFrame.new(side * (w + 0.05 * s), h * 0.6 - k * 0.12 * s, 0.1 * s) * CFrame.Angles(side * 0.25, 0, 0))
		end
		piece(head, outfit, "TopLine", Vector3.new(0.03 * s, 0.03 * s, head.Size.Z * 0.7), C.HairLine, CFrame.new(side * 0.2 * s, h + 0.23 * s, 0.05 * s))
		-- Sharp brows, hooded eyes.
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.18 * s, -d - 0.01 * s) * CFrame.Angles(0, 0, side * -0.25))
		piece(head, outfit, "EyeWhite", Vector3.new(0.18 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(240, 236, 230), CFrame.new(side * 0.2 * s, 0.06 * s, -d - 0.008 * s))
		piece(head, outfit, "Eye", Vector3.new(0.07 * s, 0.065 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.055 * s, -d - 0.012 * s))
	end
	-- The scar down the middle of his forehead.
	piece(head, outfit, "Scar", Vector3.new(0.035 * s, 0.32 * s, 0.03 * s), C.Scar, CFrame.new(0, 0.32 * s, -d - 0.01 * s))
	piece(head, outfit, "ScarFork", Vector3.new(0.03 * s, 0.14 * s, 0.03 * s), C.Scar, CFrame.new(0.05 * s, 0.42 * s, -d - 0.01 * s) * CFrame.Angles(0, 0, -0.6))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.06 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.26 * s, -d - 0.01 * s))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		local tsize = s + Vector3.new(0.08, 0.02, 0.08)
		piece(upper, outfit, "Robe", tsize, C.Robe, CFrame.new())
		local zf = -tsize.Z / 2 - 0.012
		-- The silver clerical collar, standing up round his neck.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.45, 0.3, s.Z * 0.75), C.Robe, CFrame.new(0, hy + 0.12, 0))
		piece(upper, outfit, "CollarBand", Vector3.new(0.3, 0.2, 0.04), C.Collar, CFrame.new(0, hy + 0.12, -s.Z * 0.375 - 0.02), Enum.Material.Metal)
		-- Two gold stripes down the front.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Stripe", Vector3.new(0.08, s.Y + 0.02, 0.02), C.Gold, CFrame.new(side * 0.08, 0, zf))
		end
		-- The ornate gold cross across his chest: a bar with curled, forked
		-- ends, and a short upright.
		local cy = hy * 0.35
		piece(upper, outfit, "CrossBar", Vector3.new(s.X * 0.75, 0.12, 0.025), C.Gold, CFrame.new(0, cy, zf - 0.004))
		piece(upper, outfit, "CrossUp", Vector3.new(0.12, 0.42, 0.025), C.Gold, CFrame.new(0, cy + 0.12, zf - 0.004))
		for _, side in ipairs({ -1, 1 }) do
			local ex = side * s.X * 0.375
			piece(upper, outfit, "CrossEnd", Vector3.new(0.12, 0.3, 0.025), C.Gold, CFrame.new(ex, cy, zf - 0.004))
			piece(upper, outfit, "CrossCurlUp", Vector3.new(0.18, 0.08, 0.025), C.Gold, CFrame.new(ex - side * 0.06, cy + 0.17, zf - 0.004) * CFrame.Angles(0, 0, side * 0.6))
			piece(upper, outfit, "CrossCurlDown", Vector3.new(0.18, 0.08, 0.025), C.Gold, CFrame.new(ex - side * 0.06, cy - 0.17, zf - 0.004) * CFrame.Angles(0, 0, side * -0.6))
			piece(upper, outfit, "CrossBead", Vector3.new(0.08, 0.08, 0.03), C.GoldLight, CFrame.new(side * 0.2, cy, zf - 0.008) * CFrame.Angles(0, 0, math.pi / 4))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Robe", ls + Vector3.new(0.08, 0.02, 0.08), C.Robe, CFrame.new())
		-- The long skirt of the robe, flaring a little to his ankles, with the
		-- gold stripes running on down it and a slit at the front.
		local skirtH = 2.0
		local skirt = piece(lower, outfit, "RobeSkirt", Vector3.new(ls.X + 0.25, skirtH, ls.Z + 0.3), C.Robe, CFrame.new(0, -skirtH / 2 + ls.Y / 2 - 0.1, 0.02))
		piece(lower, outfit, "RobeHem", Vector3.new(ls.X + 0.35, 0.15, ls.Z + 0.4), C.RobeShade, CFrame.new(0, -skirtH + ls.Y / 2 - 0.05, 0.02))
		local zf = -(ls.Z + 0.3) / 2 - 0.01 + 0.02
		for _, side in ipairs({ -1, 1 }) do
			piece(lower, outfit, "Stripe", Vector3.new(0.08, skirtH + ls.Y, 0.02), C.Gold, CFrame.new(side * 0.08, -skirtH / 2 + 0.1, zf))
		end
		piece(lower, outfit, "Slit", Vector3.new(0.06, skirtH * 0.35, 0.02), C.RobeShade, CFrame.new(0.32, -skirtH + ls.Y / 2 + skirtH * 0.17, zf))
		piece(lower, outfit, "SlitGold", Vector3.new(0.04, skirtH * 0.35, 0.025), C.Gold, CFrame.new(0.36, -skirtH + ls.Y / 2 + skirtH * 0.17, zf - 0.003))
		skirt.Name = "RobeSkirt"
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "Sleeve", as + Vector3.new(0.08, 0.01, 0.08), C.Robe, CFrame.new())
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				-- A wide cuff; a gold band on his right wrist.
				piece(arm, outfit, "Cuff", Vector3.new(as.X + 0.16, 0.26, as.Z + 0.16), C.Robe, CFrame.new(0, -as.Y / 2 + 0.18, 0))
				if name:find("Right") then
					piece(arm, outfit, "GoldCuff", Vector3.new(as.X + 0.18, 0.14, as.Z + 0.18), C.Gold, CFrame.new(0, -as.Y / 2 + 0.38, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftHand", "RightHand" }) do
		local hand = character:FindFirstChild(name)
		if hand then
			piece(hand, outfit, "Skin", hand.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Robe", leg.Size + Vector3.new(0.1, 0.02, 0.1), C.Robe, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.06, 0.06, 0.14), C.Shoe, CFrame.new(0, 0, -0.04))
		end
	end
end

function PucciOutfit.applyLook(character)
	if character:FindFirstChild("PucciOutfit") then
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
	outfit.Name = "PucciOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function PucciOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(PucciOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[PucciOutfit] " .. tostring(err))
	end
end

function PucciOutfit.remove(character)
	local outfit = character:FindFirstChild("PucciOutfit")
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
		if PucciOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
			task.delay(0.3, function()
				if character.Parent and PucciOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
					PucciOutfit.apply(character)
				end
			end)
		else
			PucciOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		PucciOutfit.remove(character)
		update()
	end)
	update()
end

function PucciOutfit.init()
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

return PucciOutfit
```
