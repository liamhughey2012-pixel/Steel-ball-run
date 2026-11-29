---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# KarsOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `KarsOutfit` (capitals matter) |

**What it does:** Gives a character the look of KARS (Part 2) while they play him and as the ULTIMATE LIFEFORM, built from blocky parts, matched to his art (2026-11-29): pale skin and a huge muscled torso (pecs, a line down the middle, eight abs drawn on) very long, wild PURPLE-BLACK hair: a heavy mass down his back to his waist, locks at the sides, spikes flung back a LEOPARD-PRINT headwrap (pink-violet, dark spots) trailing back, a pointed ornament on his forehead, gold earrings a purple SCARF round his neck, an end over his shoulder big ribbed purple BRACERS on his forearms, purple armlets a purple LOINCLOTH with a drape; bare legs; ankle wraps and sandals as the ULTIMATE LIFEFORM: red glowing eyes, small white wings at his temples, glowing streaks in his hair, and a soft light on him The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **KarsOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	KarsOutfit  (ServerScriptService.SpinServer.KarsOutfit)

	Gives a character the look of KARS (Part 2) while they play him and as
	the ULTIMATE LIFEFORM, built from blocky parts, matched to his art
	(2026-11-29):
	  * pale skin and a huge muscled torso (pecs, a line down the middle,
	    eight abs drawn on)
	  * very long, wild PURPLE-BLACK hair: a heavy mass down his back to his
	    waist, locks at the sides, spikes flung back
	  * a LEOPARD-PRINT headwrap (pink-violet, dark spots) trailing back,
	    a pointed ornament on his forehead, gold earrings
	  * a purple SCARF round his neck, an end over his shoulder
	  * big ribbed purple BRACERS on his forearms, purple armlets
	  * a purple LOINCLOTH with a drape; bare legs; ankle wraps and sandals
	  * as the ULTIMATE LIFEFORM: red glowing eyes, small white wings at his
	    temples, glowing streaks in his hair, and a soft light on him
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")
local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Kars" -- (for its alternate looks)

local KarsOutfit = {}
KarsOutfit.Acts = { [41] = true, [42] = true }

local C = {
	Skin = Color3.fromRGB(238, 208, 182),
	SkinShade = Color3.fromRGB(196, 158, 134),
	Hair = Color3.fromRGB(46, 28, 60),
	HairSheen = Color3.fromRGB(120, 64, 150),
	HairDeep = Color3.fromRGB(28, 18, 38),
	Leopard = Color3.fromRGB(206, 118, 196),
	LeopardSpot = Color3.fromRGB(70, 24, 80),
	Ornament = Color3.fromRGB(222, 190, 236),
	Scarf = Color3.fromRGB(104, 44, 146),
	ScarfShade = Color3.fromRGB(74, 30, 110),
	Bracer = Color3.fromRGB(150, 60, 170),
	BracerRim = Color3.fromRGB(200, 120, 210),
	Loin = Color3.fromRGB(78, 28, 96),
	LoinShade = Color3.fromRGB(54, 18, 70),
	Sandal = Color3.fromRGB(90, 40, 100),
	Earring = Color3.fromRGB(226, 184, 70),
	Feather = Color3.fromRGB(250, 246, 240),
	Glow = Color3.fromRGB(255, 200, 240),
	Eye = Color3.fromRGB(70, 40, 90),
	EyeUltimate = Color3.fromRGB(255, 70, 60),
	Lips = Color3.fromRGB(150, 90, 100),
	Brow = Color3.fromRGB(46, 28, 60),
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

local function ring(parent, outfit, name, d, depth, color, offset)
	local p = piece(parent, outfit, name, Vector3.new(depth, d, d), color, offset * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Metal)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Leopard spots scattered over one face of a piece.
local function spots(base, outfit, size, face, count, seed)
	local rnd = Random.new(seed)
	for _ = 1, count do
		local u, v = rnd:NextNumber(-0.42, 0.42), rnd:NextNumber(-0.4, 0.4)
		local d = rnd:NextNumber(0.07, 0.13)
		local off
		if face == "Front" then
			off = CFrame.new(u * size.X, v * size.Y, -size.Z / 2 - 0.006)
		elseif face == "Back" then
			off = CFrame.new(u * size.X, v * size.Y, size.Z / 2 + 0.006)
		elseif face == "Top" then
			off = CFrame.new(u * size.X, size.Y / 2 + 0.006, v * size.Z)
		elseif face == "Left" then
			off = CFrame.new(-size.X / 2 - 0.006, v * size.Y, u * size.Z)
		else
			off = CFrame.new(size.X / 2 + 0.006, v * size.Y, u * size.Z)
		end
		local thin = (face == "Front" or face == "Back") and Vector3.new(d, d * 0.8, 0.02) or (face == "Top" and Vector3.new(d, 0.02, d * 0.8) or Vector3.new(0.02, d * 0.8, d))
		piece(base, outfit, "LeopardSpot", thin, C.LeopardSpot, off)
	end
end

local function headPieces(head, outfit, ultimate)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	local zf = -d - 0.012 * s
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Brow", Vector3.new(0.26 * s, 0.06 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.15 * s, zf) * CFrame.Angles(0, 0, side * -0.28))
		piece(head, outfit, "EyeWhite", Vector3.new(0.18 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(250, 246, 236), CFrame.new(side * 0.2 * s, 0.05 * s, zf + 0.004 * s))
		piece(head, outfit, "Eye", Vector3.new(0.07 * s, 0.065 * s, 0.03 * s), ultimate and C.EyeUltimate or C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, zf - 0.002 * s), ultimate and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		piece(head, outfit, "Cheekbone", Vector3.new(0.12 * s, 0.03 * s, 0.03 * s), C.SkinShade, CFrame.new(side * 0.26 * s, -0.12 * s, zf) * CFrame.Angles(0, 0, side * 0.5))
		ring(head, outfit, "Earring", 0.3 * s, 0.05 * s, C.Earring, CFrame.new(side * (w + 0.04 * s), -0.3 * s, 0) * CFrame.Angles(0, math.pi / 2, 0))
	end
	piece(head, outfit, "Nose", Vector3.new(0.06 * s, 0.18 * s, 0.05 * s), C.SkinShade, CFrame.new(0, -0.06 * s, zf - 0.01 * s))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.05 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, zf))
	-- The LEOPARD-PRINT headwrap: a band round his brow and a wrap over the crown that trails back.
	local band = piece(head, outfit, "Headwrap", Vector3.new(head.Size.X + 0.16 * s, 0.32 * s, head.Size.Z + 0.16 * s), C.Leopard, CFrame.new(0, h - 0.14 * s, 0), Enum.Material.Fabric)
	spots(band, outfit, band.Size, "Front", 6, 1)
	spots(band, outfit, band.Size, "Left", 4, 2)
	spots(band, outfit, band.Size, "Right", 4, 3)
	local crown = piece(head, outfit, "WrapCrown", Vector3.new(head.Size.X * 0.85, 0.3 * s, head.Size.Z * 1.05), C.Leopard, CFrame.new(0, h + 0.12 * s, 0.1 * s), Enum.Material.Fabric)
	spots(crown, outfit, crown.Size, "Top", 7, 4)
	local tail = piece(head, outfit, "WrapTail", Vector3.new(0.5 * s, 0.9 * s, 0.22 * s), C.Leopard, CFrame.new(0, h - 0.1 * s, d + 0.3 * s) * CFrame.Angles(math.rad(-35), 0, 0), Enum.Material.Fabric)
	spots(tail, outfit, tail.Size, "Back", 5, 5)
	-- The ornament on his forehead, rising to a point.
	piece(head, outfit, "Ornament", Vector3.new(0.2 * s, 0.34 * s, 0.06 * s), C.Ornament, CFrame.new(0, h + 0.02 * s, -d - 0.1 * s), Enum.Material.Metal)
	piece(head, outfit, "OrnamentTip", Vector3.new(0.14 * s, 0.14 * s, 0.06 * s), C.Ornament, CFrame.new(0, h + 0.2 * s, -d - 0.1 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Metal)
	if ultimate then
		-- Small white wings at his temples, and a glow.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 2 do
				piece(head, outfit, "HeadWing", Vector3.new(0.08 * s, (0.5 - k * 0.1) * s, 0.22 * s), C.Feather, CFrame.new(side * (w + 0.14 * s), h - 0.05 * s + k * 0.12 * s, 0.05 * s + k * 0.08 * s) * CFrame.Angles(math.rad(-20 - k * 15), 0, side * -0.6), Enum.Material.Fabric)
			end
		end
	end
	-- Long, wild hair: a heavy mass behind, locks at the sides, spikes flung back.
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.3 * s, 1.3 * s, 0.4 * s), C.Hair, CFrame.new(0, -0.05 * s, d + 0.18 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.22 * s, 1.15 * s, head.Size.Z * 0.9), C.Hair, CFrame.new(side * (w + 0.1 * s), -0.22 * s, 0.1 * s))
		piece(head, outfit, "HairSheen", Vector3.new(0.05 * s, 0.8 * s, 0.12 * s), C.HairSheen, CFrame.new(side * (w + 0.22 * s), -0.15 * s, 0.25 * s))
		for k = 0, 2 do
			local cf = CFrame.new(side * (0.2 + k * 0.15) * s, h + 0.05 * s, (0.3 + k * 0.1) * s) * CFrame.Angles(math.rad(-55 - k * 10), 0, side * math.rad(20 + k * 15))
			local tip = (ultimate and k == 1) and C.Glow or (k % 2 == 0 and C.Hair or C.HairSheen)
			piece(head, outfit, "HairSpike", Vector3.new(0.26 * s, (0.8 + k * 0.15) * s, 0.22 * s), tip, cf * CFrame.new(0, 0.4 * s, 0), (ultimate and k == 1) and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
	end
end

local function body(character, outfit, ultimate)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		local chest = piece(upper, outfit, "ChestSkin", s + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		-- Muscles drawn on: pecs, a deep line down the middle, eight abs.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "PecLine", Vector3.new(s.X * 0.32, 0.05, 0.03), C.SkinShade, CFrame.new(side * s.X * 0.2, 0.08, front - 0.03) * CFrame.Angles(0, 0, side * 0.18))
			for k = 0, 3 do
				piece(upper, outfit, "Ab", Vector3.new(0.26, 0.04, 0.03), C.SkinShade, CFrame.new(side * 0.16, -0.12 - k * 0.15, front - 0.03))
			end
		end
		piece(upper, outfit, "MidLine", Vector3.new(0.04, s.Y * 0.75, 0.03), C.SkinShade, CFrame.new(0, -0.12, front - 0.03))
		-- The purple SCARF wrapped round his neck, one end over his shoulder.
		piece(upper, outfit, "Scarf", Vector3.new(s.X * 0.62, 0.42, s.Z + 0.24), C.Scarf, CFrame.new(0, top + 0.08, 0), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfFold", Vector3.new(s.X * 0.66, 0.1, s.Z + 0.28), C.ScarfShade, CFrame.new(0, top - 0.08, 0), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfEnd", Vector3.new(0.4, 1.1, 0.08), C.Scarf, CFrame.new(-s.X * 0.28, top - 0.5, back + 0.08) * CFrame.Angles(0, 0, 0.15), Enum.Material.Fabric)
		piece(upper, outfit, "ScarfEnd2", Vector3.new(0.34, 0.7, 0.08), C.ScarfShade, CFrame.new(s.X * 0.2, top - 0.3, front - 0.06) * CFrame.Angles(0, 0, -0.25), Enum.Material.Fabric)
		-- His long hair falling down his back, wild and wide.
		for k = -4, 4 do
			local len = 2.8 - math.abs(k) * 0.22
			local col = math.abs(k) % 2 == 1 and C.HairSheen or (k == 0 and C.HairDeep or C.Hair)
			if ultimate and math.abs(k) == 2 then
				col = C.Glow
			end
			piece(upper, outfit, "LongHair", Vector3.new(0.26, len, 0.16), col, CFrame.new(k * 0.2, top + 0.5, back + 0.26 + math.abs(k) * 0.03) * CFrame.Angles(math.rad(8), 0, math.rad(k * -6)) * CFrame.new(0, -len / 2, 0), (ultimate and math.abs(k) == 2) and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
		-- The MANE: big wild locks spilling out to both sides and back, past his shoulders.
		for _, side in ipairs({ -1, 1 }) do
			for k = 0, 4 do
				local len = 2.3 - k * 0.12
				local cf = CFrame.new(side * (0.5 + k * 0.07), top + 1.05 - k * 0.08, 0.15 + k * 0.12) * CFrame.Angles(math.rad(-10 + k * 7), 0, side * math.rad(22 + k * 10)) * CFrame.new(0, -len / 2, 0)
				local col = k % 2 == 0 and C.Hair or C.HairSheen
				local glow = ultimate and k == 2
				piece(upper, outfit, "Mane", Vector3.new(0.32, len, 0.46 - k * 0.04), glow and C.Glow or col, cf, glow and Enum.Material.Neon or Enum.Material.SmoothPlastic)
				piece(upper, outfit, "ManeTip", Vector3.new(0.18, 0.4, 0.22), col, cf * CFrame.new(side * 0.05, -len / 2 - 0.14, 0) * CFrame.Angles(0, 0, side * 0.4))
			end
			-- and locks flung up and back over his head, as if in a wind
			for k = 0, 2 do
				local len = 1.4 + k * 0.2
				local cf = CFrame.new(side * (0.25 + k * 0.2), top + 1.4, back + 0.1) * CFrame.Angles(math.rad(-40 - k * 12), 0, side * math.rad(25 + k * 15)) * CFrame.new(0, len / 2, 0)
				piece(upper, outfit, "WindLock", Vector3.new(0.3, len, 0.3), k == 1 and C.HairSheen or C.Hair, cf)
			end
		end
		if ultimate then
			-- The Ultimate Lifeform glows.
			local light = Instance.new("PointLight")
			light.Color = C.Glow
			light.Range = 14
			light.Brightness = 1.6
			light.Parent = chest
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "HipSkin", ls + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		-- The purple loincloth, a drape hanging in front.
		piece(lower, outfit, "Loincloth", Vector3.new(ls.X + 0.1, ls.Y * 0.7, ls.Z + 0.1), C.Loin, CFrame.new(0, -ls.Y * 0.15, 0), Enum.Material.Fabric)
		piece(lower, outfit, "LoinBand", Vector3.new(ls.X + 0.12, 0.08, ls.Z + 0.12), C.LoinShade, CFrame.new(0, ls.Y * 0.18, 0), Enum.Material.Fabric)
		piece(lower, outfit, "Drape", Vector3.new(0.5, 0.9, 0.06), C.Loin, CFrame.new(-ls.X * 0.12, -0.5, -ls.Z / 2 - 0.1) * CFrame.Angles(0, 0, 0.08), Enum.Material.Fabric)
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "ArmSkin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") then
				piece(arm, outfit, "Armlet", Vector3.new(as.X + 0.14, 0.18, as.Z + 0.14), C.Bracer, CFrame.new(0, as.Y * 0.25, 0), Enum.Material.Fabric)
			end
			-- Big ribbed purple bracers on his forearms.
			if name:find("Lower") or name == "Left Arm" or name == "Right Arm" then
				local y0 = name:find("Lower") and -as.Y * 0.05 or -as.Y * 0.25
				for k = 0, 4 do
					piece(arm, outfit, "Bracer", Vector3.new(as.X + (k % 2 == 0 and 0.2 or 0.14), 0.12, as.Z + (k % 2 == 0 and 0.2 or 0.14)), k % 2 == 0 and C.BracerRim or C.Bracer, CFrame.new(0, y0 - 0.25 + k * 0.13, 0), Enum.Material.Fabric)
				end
			end
		end
	end
	-- Bare legs; purple ankle wraps and sandals.
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "LegSkin", ls + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") then
				piece(leg, outfit, "LoinLeg", Vector3.new(ls.X + 0.08, ls.Y * 0.22, ls.Z + 0.08), C.Loin, CFrame.new(0, ls.Y * 0.38, 0), Enum.Material.Fabric)
			end
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				for k = 0, 1 do
					piece(leg, outfit, "AnkleWrap", Vector3.new(ls.X + 0.08, 0.1, ls.Z + 0.08), C.Sandal, CFrame.new(0, -ls.Y / 2 + 0.12 + k * 0.14, 0), Enum.Material.Fabric)
				end
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Foot", fs + Vector3.new(0.02, 0, 0.02), C.Skin, CFrame.new())
			piece(foot, outfit, "Sandal", Vector3.new(fs.X + 0.08, 0.1, fs.Z + 0.14), C.Sandal, CFrame.new(0, -fs.Y / 2 + 0.03, -0.04))
		end
	end
end

function KarsOutfit.applyLook(character)
	if character:FindFirstChild("KarsOutfit") then
		return
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end
	local ultimate = character:GetAttribute("TuskAct") == 42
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
	local face = head:FindFirstChildOfClass("Decal")
	if face then
		store.Hidden[face] = face.Transparency
		face.Transparency = 1
	end
	local outfit = Instance.new("Model")
	outfit.Name = "KarsOutfit"
	outfit:SetAttribute("Ultimate", ultimate)
	outfit.Parent = character
	headPieces(head, outfit, ultimate)
	body(character, outfit, ultimate)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function KarsOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(KarsOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[KarsOutfit] " .. tostring(err))
	end
end

function KarsOutfit.remove(character)
	local outfit = character:FindFirstChild("KarsOutfit")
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
		local act = character:GetAttribute("TuskAct") or 0
		local current = character:FindFirstChild("KarsOutfit")
		-- (Kars <-> Ultimate Lifeform: rebuild, wings and all)
		if current and current:GetAttribute("Ultimate") ~= (act == 42) then
			KarsOutfit.remove(character)
		end
		if KarsOutfit.Acts[act] then
			task.delay(0.3, function()
				if character.Parent and KarsOutfit.Acts[character:GetAttribute("TuskAct") or 0] then
					KarsOutfit.apply(character)
				end
			end)
		else
			KarsOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		KarsOutfit.remove(character)
		update()
	end)
	update()
end

function KarsOutfit.init()
	local function onPlayer(player)
		player.CharacterAppearanceLoaded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	local CollectionService = game:GetService("CollectionService")
	for _, model in ipairs(CollectionService:GetTagged("SpinFighter")) do
		watch(model)
	end
	CollectionService:GetInstanceAddedSignal("SpinFighter"):Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

return KarsOutfit
```
