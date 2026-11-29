---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# OverHeavenOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `OverHeavenOutfit` (capitals matter) |

**What it does:** DIO's look as THE WORLD OVER HEAVEN (TuskAct 39), built from blocky parts, matched to his art (2026-11-29). Not his Part 3 look (DioOutfit): pale LAVENDER skin all over (head and bare arms) LONG, flowing BLOND hair: wild on top, falling past his shoulders and down his back to the waist a GOLD DIADEM across his forehead rising to a point in the middle, and a gold mark down his left cheek; gold eyes a huge GOLD BROAD COLLAR over his shoulders and chest, ribbed, with a gold "D" hanging at the front a sleeveless WHITE top, a white sash with a long panel hanging in front, baggy WHITE trousers, and a long WHITE CAPE behind gold armbands, gold bracelets, gold anklets with a "D", gold shoes The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OverHeavenOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OverHeavenOutfit  (ServerScriptService.SpinServer.OverHeavenOutfit)

	DIO's look as THE WORLD OVER HEAVEN (TuskAct 39), built from blocky
	parts, matched to his art (2026-11-29). Not his Part 3 look (DioOutfit):
	  * pale LAVENDER skin all over (head and bare arms)
	  * LONG, flowing BLOND hair: wild on top, falling past his shoulders
	    and down his back to the waist
	  * a GOLD DIADEM across his forehead rising to a point in the
	    middle, and a gold mark down his left cheek; gold eyes
	  * a huge GOLD BROAD COLLAR over his shoulders and chest, ribbed,
	    with a gold "D" hanging at the front
	  * a sleeveless WHITE top, a white sash with a long panel hanging in
	    front, baggy WHITE trousers, and a long WHITE CAPE behind
	  * gold armbands, gold bracelets, gold anklets with a "D", gold shoes
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local OverHeavenOutfit = {}
OverHeavenOutfit.Act = 39

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Dio" -- (for its alternate looks)

local C = {
	Skin = Color3.fromRGB(196, 186, 230),
	SkinShade = Color3.fromRGB(160, 148, 206),
	Hair = Color3.fromRGB(240, 206, 96),
	HairShade = Color3.fromRGB(196, 158, 52),
	Gold = Color3.fromRGB(226, 184, 64),
	GoldDark = Color3.fromRGB(160, 120, 36),
	GoldLight = Color3.fromRGB(250, 220, 120),
	White = Color3.fromRGB(246, 244, 240),
	WhiteShade = Color3.fromRGB(214, 210, 214),
	Eye = Color3.fromRGB(250, 210, 80),
	Lips = Color3.fromRGB(110, 70, 120),
	Brow = Color3.fromRGB(150, 110, 40),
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

-- A gold "D" on the front face of a part.
local function letterD(part, size)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Fondamento
	t.TextScaled = true
	t.Text = "D"
	t.TextColor3 = Color3.fromRGB(120, 84, 20)
	t.Parent = gui
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Pale lavender skin over the head; the face drawn on top.
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	local zf = -d - 0.012 * s
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.16 * s, zf) * CFrame.Angles(0, 0, side * -0.3))
		piece(head, outfit, "EyeWhite", Vector3.new(0.19 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(250, 246, 236), CFrame.new(side * 0.2 * s, 0.05 * s, zf + 0.004 * s))
		piece(head, outfit, "Eye", Vector3.new(0.08 * s, 0.065 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, zf - 0.002 * s), Enum.Material.Neon)
		piece(head, outfit, "LidLine", Vector3.new(0.21 * s, 0.025 * s, 0.03 * s), C.SkinShade, CFrame.new(side * 0.2 * s, 0.095 * s, zf - 0.002 * s))
	end
	piece(head, outfit, "Nose", Vector3.new(0.06 * s, 0.16 * s, 0.05 * s), C.SkinShade, CFrame.new(0, -0.06 * s, zf - 0.01 * s))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.05 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, zf))
	-- The gold mark down his left cheek (and a small one under the right eye).
	piece(head, outfit, "CheekMark", Vector3.new(0.06 * s, 0.34 * s, 0.03 * s), C.Gold, CFrame.new(0.33 * s, -0.12 * s, zf), Enum.Material.Metal)
	piece(head, outfit, "CheekMarkTip", Vector3.new(0.12 * s, 0.05 * s, 0.03 * s), C.Gold, CFrame.new(0.3 * s, 0.04 * s, zf), Enum.Material.Metal)
	-- The diadem: a band across the forehead rising to a point in the middle.
	piece(head, outfit, "Diadem", Vector3.new(head.Size.X + 0.12 * s, 0.09 * s, head.Size.Z + 0.12 * s), C.Gold, CFrame.new(0, h - 0.24 * s, 0), Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "DiademRise", Vector3.new(0.08 * s, 0.34 * s, 0.05 * s), C.Gold, CFrame.new(side * 0.08 * s, h - 0.08 * s, -d - 0.06 * s) * CFrame.Angles(0, 0, side * 0.45), Enum.Material.Metal)
	end
	piece(head, outfit, "DiademGem", Vector3.new(0.1 * s, 0.1 * s, 0.05 * s), C.GoldLight, CFrame.new(0, h + 0.04 * s, -d - 0.07 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
	-- Hair: a wild cap with spikes, long locks at the sides and back.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.14 * s, 0.36 * s, head.Size.Z + 0.16 * s), C.Hair, CFrame.new(0, h - 0.04 * s, 0.04 * s))
	local spikes = {
		{ 0, 0.12, 0.05, 0.6, -15, 0 }, { -0.25, 0.08, 0.05, 0.6, -20, 30 }, { 0.25, 0.08, 0.05, 0.6, -20, -30 },
		{ -0.42, -0.05, 0.1, 0.55, -10, 65 }, { 0.42, -0.05, 0.1, 0.55, -10, -65 }, { 0, 0.0, 0.35, 0.7, -60, 0 },
		{ -0.2, 0.0, 0.32, 0.65, -55, 25 }, { 0.2, 0.0, 0.32, 0.65, -55, -25 },
	}
	for i, sp in ipairs(spikes) do
		local cf = CFrame.new(sp[1] * s, h + sp[2] * s, sp[3] * s) * CFrame.Angles(math.rad(sp[5]), 0, math.rad(sp[6]))
		piece(head, outfit, "Spike", Vector3.new(0.24 * s, sp[4] * s, 0.2 * s), i % 3 == 0 and C.HairShade or C.Hair, cf * CFrame.new(0, sp[4] * 0.45 * s, 0))
	end
	-- Fringe strands falling over the diadem.
	for _, x in ipairs({ -0.3, -0.12, 0.14, 0.32 }) do
		piece(head, outfit, "Fringe", Vector3.new(0.1 * s, 0.36 * s, 0.05 * s), C.Hair, CFrame.new(x * s, h - 0.12 * s, -d - 0.04 * s) * CFrame.Angles(0, 0, x * 0.8))
	end
	-- Long locks at the sides, falling past his jaw.
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideLock", Vector3.new(0.18 * s, 1.15 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.1 * s, 0.08 * s))
		piece(head, outfit, "SideLockTip", Vector3.new(0.14 * s, 0.4 * s, head.Size.Z * 0.5), C.HairShade, CFrame.new(side * (w + 0.12 * s), -0.75 * s, 0.12 * s) * CFrame.Angles(0, 0, side * 0.2))
	end
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.18 * s, 1.1 * s, 0.3 * s), C.Hair, CFrame.new(0, -0.05 * s, d + 0.12 * s))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		-- The sleeveless white top.
		piece(upper, outfit, "Top", s + Vector3.new(0.06, 0.02, 0.06), C.White, CFrame.new())
		piece(upper, outfit, "TopFold", Vector3.new(0.04, s.Y * 0.6, 0.04), C.WhiteShade, CFrame.new(0, -0.15, front - 0.04))
		piece(upper, outfit, "Neck", Vector3.new(0.6, 0.3, 0.55), C.Skin, CFrame.new(0, top + 0.12, 0))
		-- The broad gold collar: plates fanning round the neck over shoulders and chest.
		local n = 9
		for k = 0, n - 1 do
			local a = (k / (n - 1) - 0.5) * math.pi * 0.95
			local r = 0.62
			local cf = CFrame.new(0, top - 0.02, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(math.rad(28), 0, 0)
			piece(upper, outfit, "Collar", Vector3.new(0.36, 0.08, 0.62), k % 2 == 0 and C.Gold or C.GoldLight, cf, Enum.Material.Metal)
			piece(upper, outfit, "CollarRib", Vector3.new(0.38, 0.09, 0.05), C.GoldDark, cf * CFrame.new(0, 0, -0.2), Enum.Material.Metal)
		end
		-- (and across the back and over the shoulders)
		piece(upper, outfit, "CollarBack", Vector3.new(s.X * 0.9, 0.08, 0.6), C.Gold, CFrame.new(0, top + 0.02, back - 0.2) * CFrame.Angles(math.rad(-20), 0, 0), Enum.Material.Metal)
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "CollarShoulder", Vector3.new(0.75, 0.1, s.Z + 0.12), C.Gold, CFrame.new(side * (s.X / 2 - 0.1), top + 0.02, 0) * CFrame.Angles(0, 0, side * -0.3), Enum.Material.Metal)
			piece(upper, outfit, "CollarShoulderRib", Vector3.new(0.05, 0.11, s.Z + 0.14), C.GoldDark, CFrame.new(side * (s.X / 2 + 0.08), top - 0.04, 0) * CFrame.Angles(0, 0, side * -0.3), Enum.Material.Metal)
		end
		piece(upper, outfit, "CollarRim", Vector3.new(s.X * 0.75, 0.07, 0.07), C.GoldDark, CFrame.new(0, top - 0.32, front - 0.12), Enum.Material.Metal)
		-- The gold "D" hanging at the front.
		local dPlate = piece(upper, outfit, "DPlate", Vector3.new(0.34, 0.38, 0.06), C.GoldLight, CFrame.new(0, top - 0.5, front - 0.08), Enum.Material.Metal)
		letterD(dPlate)
		-- The cape: long white panels hanging from the shoulders behind, flaring out.
		for k = -2, 2 do
			local len = 4.6 - math.abs(k) * 0.25
			local cf = CFrame.new(k * 0.42, top - 0.1, back + 0.12) * CFrame.Angles(math.rad(8), math.rad(k * 6), math.rad(k * 3)) * CFrame.new(0, -len / 2, 0.05 * math.abs(k))
			piece(upper, outfit, "Cape", Vector3.new(0.46, len, 0.06), k % 2 == 0 and C.White or C.WhiteShade, cf, Enum.Material.Fabric)
		end
		-- His long hair falling down his back to the waist, over the cape.
		for k = -2, 2 do
			local len = 2.2 - math.abs(k) * 0.25
			local hairCf = CFrame.new(k * 0.22, top + 0.5, back + 0.24) * CFrame.Angles(math.rad(6), 0, math.rad(k * -4)) * CFrame.new(0, -len / 2, 0)
			piece(upper, outfit, "LongHair", Vector3.new(0.26, len, 0.14), math.abs(k) == 1 and C.HairShade or C.Hair, hairCf)
		end
		-- The mane: big locks spilling out to both sides, past his shoulders.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 3 do
				local len = 1.9 - k * 0.15
				local cf = CFrame.new(side * (0.55 + k * 0.08), top + 1.0 - k * 0.1, 0.1 + k * 0.1) * CFrame.Angles(math.rad(-8 + k * 6), 0, side * math.rad(28 + k * 9)) * CFrame.new(0, -len / 2, 0)
				piece(upper, outfit, "Mane", Vector3.new(0.3, len, 0.42 - k * 0.04), k % 2 == 0 and C.Hair or C.HairShade, cf)
				piece(upper, outfit, "ManeTip", Vector3.new(0.16, 0.36, 0.2), C.Hair, cf * CFrame.new(side * 0.04, -len / 2 - 0.12, 0) * CFrame.Angles(0, 0, side * 0.35))
			end
		end
		-- Locks over his shoulders, falling down his chest.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "ShoulderLock", Vector3.new(0.22, 1.1, 0.16), C.Hair, CFrame.new(side * 0.55, top - 0.15, front - 0.18) * CFrame.Angles(math.rad(-6), 0, side * 0.12))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.1, 0.02, 0.1), C.White, CFrame.new(), Enum.Material.Fabric)
		-- The white sash, a gold edge, and the long panel hanging in front.
		piece(lower, outfit, "Sash", Vector3.new(ls.X + 0.2, 0.28, ls.Z + 0.2), C.WhiteShade, CFrame.new(0, ls.Y / 2, 0), Enum.Material.Fabric)
		piece(lower, outfit, "SashEdge", Vector3.new(ls.X + 0.22, 0.05, ls.Z + 0.22), C.Gold, CFrame.new(0, ls.Y / 2 + 0.14, 0), Enum.Material.Metal)
		piece(lower, outfit, "Panel", Vector3.new(0.5, 2.0, 0.06), C.White, CFrame.new(0, ls.Y / 2 - 1.05, -ls.Z / 2 - 0.12), Enum.Material.Fabric)
		piece(lower, outfit, "PanelHem", Vector3.new(0.52, 0.06, 0.07), C.Gold, CFrame.new(0, ls.Y / 2 - 2.03, -ls.Z / 2 - 0.12), Enum.Material.Metal)
	end
	-- Bare lavender arms, gold armbands and bracelets.
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "ArmSkin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") or name == "Left Arm" or name == "Right Arm" then
				local y = name:find("Upper") and -as.Y * 0.05 or as.Y * 0.2
				piece(arm, outfit, "Armband", Vector3.new(as.X + 0.14, 0.2, as.Z + 0.14), C.Gold, CFrame.new(0, y, 0), Enum.Material.Metal)
				piece(arm, outfit, "ArmbandEdge", Vector3.new(as.X + 0.16, 0.05, as.Z + 0.16), C.GoldDark, CFrame.new(0, y + 0.1, 0), Enum.Material.Metal)
			end
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				piece(arm, outfit, "Bracelet", Vector3.new(as.X + 0.14, 0.24, as.Z + 0.14), C.Gold, CFrame.new(0, -as.Y / 2 + 0.14, 0), Enum.Material.Metal)
			end
		end
	end
	-- Baggy white trousers, gold anklets with a "D", gold shoes.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "Trousers", ls + Vector3.new(0.26, 0.02, 0.26), C.White, CFrame.new(), Enum.Material.Fabric)
			piece(leg, outfit, "Fold", Vector3.new(ls.X + 0.28, 0.05, 0.06), C.WhiteShade, CFrame.new(0, ls.Y * 0.1, -ls.Z / 2 - 0.14))
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				local y = -ls.Y / 2 + 0.22
				piece(leg, outfit, "Anklet", Vector3.new(ls.X + 0.32, 0.26, ls.Z + 0.32), C.Gold, CFrame.new(0, y, 0), Enum.Material.Metal)
				local tab = piece(leg, outfit, "AnkletD", Vector3.new(0.3, 0.3, 0.05), C.GoldLight, CFrame.new(0, y, -ls.Z / 2 - 0.19), Enum.Material.Metal)
				letterD(tab)
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Shoe", fs + Vector3.new(0.1, 0.04, 0.14), C.Gold, CFrame.new(0, 0, -0.04), Enum.Material.Metal)
			piece(foot, outfit, "ShoeToe", Vector3.new(fs.X * 0.5, fs.Y * 0.6, 0.3), C.GoldLight, CFrame.new(0, -0.04, -fs.Z / 2 - 0.18), Enum.Material.Metal)
		end
	end
end

function OverHeavenOutfit.applyLook(character)
	if character:FindFirstChild("OverHeavenOutfit") then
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
	-- (the face decal is covered by his skin; hide it so it doesn't show through)
	local face = head:FindFirstChildOfClass("Decal")
	if face then
		store.Hidden[face] = face.Transparency
		face.Transparency = 1
	end
	local outfit = Instance.new("Model")
	outfit.Name = "OverHeavenOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function OverHeavenOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(OverHeavenOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[OverHeavenOutfit] " .. tostring(err))
	end
end

function OverHeavenOutfit.remove(character)
	local outfit = character:FindFirstChild("OverHeavenOutfit")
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
		if character:GetAttribute("TuskAct") == OverHeavenOutfit.Act then
			task.delay(0.35, function()
				if character.Parent and character:GetAttribute("TuskAct") == OverHeavenOutfit.Act then
					OverHeavenOutfit.apply(character)
				end
			end)
		else
			OverHeavenOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		OverHeavenOutfit.remove(character)
		update()
	end)
	update()
end

function OverHeavenOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Stand-user NPCs (StandBots) wear it too.
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return OverHeavenOutfit
```
