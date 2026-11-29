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

**What it does:** Gives a character the look of KARS (Part 2) while they play him (TuskAct 41) and as the ULTIMATE LIFEFORM (TuskAct 42), built from blocky parts: pale skin; long, wavy BLACK hair with a blue sheen down his back a white HEADWRAP with a gold ornament in front and curling side pieces; big gold hoop earrings bare chest with a crossed leather HARNESS and a gold disc at the middle; violet arm guards a white WRAP round his hips with a long hanging cloth, dark trousers with leg wraps, sandals as the ULTIMATE LIFEFORM: great white feathered WINGS, gold horns at his temples, glowing red eyes, and red markings on his chest The player's own hats/hair are hidden while they play him.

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

	Gives a character the look of KARS (Part 2) while they play him (TuskAct
	41) and as the ULTIMATE LIFEFORM (TuskAct 42), built from blocky parts:
	  * pale skin; long, wavy BLACK hair with a blue sheen down his back
	  * a white HEADWRAP with a gold ornament in front and curling side
	    pieces; big gold hoop earrings
	  * bare chest with a crossed leather HARNESS and a gold disc at the
	    middle; violet arm guards
	  * a white WRAP round his hips with a long hanging cloth, dark
	    trousers with leg wraps, sandals
	  * as the ULTIMATE LIFEFORM: great white feathered WINGS, gold horns
	    at his temples, glowing red eyes, and red markings on his chest
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")
local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Kars" -- (for its alternate looks)

local KarsOutfit = {}
KarsOutfit.Acts = { [41] = true, [42] = true }

local C = {
	Skin = Color3.fromRGB(232, 210, 186),
	SkinShade = Color3.fromRGB(200, 176, 150),
	Hair = Color3.fromRGB(26, 26, 40),
	HairSheen = Color3.fromRGB(52, 70, 120),
	Wrap = Color3.fromRGB(240, 236, 222),
	WrapShade = Color3.fromRGB(206, 200, 184),
	Gold = Color3.fromRGB(226, 184, 70),
	GoldDark = Color3.fromRGB(160, 120, 40),
	Leather = Color3.fromRGB(96, 60, 40),
	Guard = Color3.fromRGB(110, 80, 150),
	Pants = Color3.fromRGB(40, 36, 52),
	Sandal = Color3.fromRGB(120, 84, 50),
	Feather = Color3.fromRGB(246, 244, 240),
	FeatherShade = Color3.fromRGB(210, 206, 214),
	Horn = Color3.fromRGB(236, 200, 110),
	Mark = Color3.fromRGB(210, 40, 50),
	Eye = Color3.fromRGB(60, 140, 170),
	EyeUltimate = Color3.fromRGB(255, 60, 50),
	Lips = Color3.fromRGB(150, 90, 90),
	Brow = Color3.fromRGB(30, 28, 40),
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

local function headPieces(head, outfit, ultimate)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	piece(head, outfit, "HeadSkin", head.Size + Vector3.new(0.02, 0.01, 0.02), C.Skin, CFrame.new())
	local zf = -d - 0.012 * s
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "Brow", Vector3.new(0.26 * s, 0.06 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.17 * s, zf) * CFrame.Angles(0, 0, side * -0.32))
		piece(head, outfit, "EyeWhite", Vector3.new(0.18 * s, 0.07 * s, 0.025 * s), Color3.fromRGB(250, 246, 236), CFrame.new(side * 0.2 * s, 0.06 * s, zf + 0.004 * s))
		piece(head, outfit, "Eye", Vector3.new(0.08 * s, 0.065 * s, 0.03 * s), ultimate and C.EyeUltimate or C.Eye, CFrame.new(side * 0.19 * s, 0.055 * s, zf - 0.002 * s), ultimate and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		-- Big gold hoop earrings.
		ring(head, outfit, "Earring", 0.36 * s, 0.05 * s, C.Gold, CFrame.new(side * (w + 0.04 * s), -0.28 * s, 0) * CFrame.Angles(0, math.pi / 2, 0))
	end
	piece(head, outfit, "Nose", Vector3.new(0.06 * s, 0.16 * s, 0.05 * s), C.SkinShade, CFrame.new(0, -0.06 * s, zf - 0.01 * s))
	piece(head, outfit, "Lips", Vector3.new(0.2 * s, 0.05 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, zf))
	-- The headwrap: a white band and crown, a gold ornament in front, curling side pieces.
	piece(head, outfit, "Headwrap", Vector3.new(head.Size.X + 0.16 * s, 0.34 * s, head.Size.Z + 0.16 * s), C.Wrap, CFrame.new(0, h - 0.16 * s, 0), Enum.Material.Fabric)
	piece(head, outfit, "WrapCrown", Vector3.new(head.Size.X * 0.8, 0.3 * s, head.Size.Z * 0.85), C.WrapShade, CFrame.new(0, h + 0.12 * s, 0.03 * s), Enum.Material.Fabric)
	piece(head, outfit, "Ornament", Vector3.new(0.26 * s, 0.3 * s, 0.06 * s), C.Gold, CFrame.new(0, h - 0.12 * s, -d - 0.1 * s) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Metal)
	piece(head, outfit, "OrnamentGem", Vector3.new(0.12 * s, 0.12 * s, 0.07 * s), Color3.fromRGB(80, 200, 220), CFrame.new(0, h - 0.12 * s, -d - 0.13 * s), Enum.Material.Neon)
	for _, side in ipairs({ -1, 1 }) do
		for k = 0, 2 do
			piece(head, outfit, "WrapCurl", Vector3.new(0.12 * s, 0.22 * s, 0.22 * s), k % 2 == 0 and C.Wrap or C.WrapShade, CFrame.new(side * (w + 0.12 * s + k * 0.06 * s), h - 0.12 * s + k * 0.12 * s, 0.05 * s) * CFrame.Angles(0, 0, side * (0.4 + k * 0.4)), Enum.Material.Fabric)
		end
		if ultimate then
			-- Gold horns at his temples, curving up and back.
			for k = 0, 3 do
				piece(head, outfit, "Horn", Vector3.new((0.14 - k * 0.025) * s, 0.24 * s, (0.14 - k * 0.025) * s), C.Horn, CFrame.new(side * (w * 0.7 + k * 0.06 * s), h + 0.2 * s + k * 0.18 * s, -0.05 * s + k * 0.08 * s) * CFrame.Angles(math.rad(-15 * k), 0, side * -0.35), Enum.Material.Metal)
			end
		end
	end
	-- Long wavy black hair: from under the wrap, past his shoulders.
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.2 * s, 1.2 * s, 0.3 * s), C.Hair, CFrame.new(0, -0.1 * s, d + 0.14 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.18 * s, 1.0 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.08 * s), -0.18 * s, 0.1 * s))
		piece(head, outfit, "HairSheen", Vector3.new(0.05 * s, 0.7 * s, 0.1 * s), C.HairSheen, CFrame.new(side * (w + 0.18 * s), -0.1 * s, 0.25 * s))
	end
end

local function body(character, outfit, ultimate)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front, back = s.Y / 2, -s.Z / 2, s.Z / 2
		piece(upper, outfit, "ChestSkin", s + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		piece(upper, outfit, "PecLine", Vector3.new(s.X * 0.5, 0.04, 0.03), C.SkinShade, CFrame.new(0, 0.12, front - 0.03))
		for k = 0, 2 do
			piece(upper, outfit, "AbLine", Vector3.new(0.4, 0.035, 0.03), C.SkinShade, CFrame.new(0, -0.15 - k * 0.2, front - 0.03))
		end
		-- The crossed harness and its gold disc.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Harness", Vector3.new(0.16, s.Y * 1.25, 0.05), C.Leather, CFrame.new(0, 0, front - 0.05) * CFrame.Angles(0, 0, side * 0.62))
			piece(upper, outfit, "HarnessBack", Vector3.new(0.16, s.Y * 1.25, 0.05), C.Leather, CFrame.new(0, 0, back + 0.05) * CFrame.Angles(0, 0, side * 0.62))
		end
		ring(upper, outfit, "HarnessDisc", 0.42, 0.08, C.Gold, CFrame.new(0, 0, front - 0.09))
		-- His long hair falling down his back.
		for k = -2, 2 do
			local len = 2.0 - math.abs(k) * 0.2
			piece(upper, outfit, "LongHair", Vector3.new(0.26, len, 0.14), math.abs(k) == 1 and C.HairSheen or C.Hair, CFrame.new(k * 0.22, top + 0.4, back + 0.2) * CFrame.Angles(math.rad(5), 0, math.rad(k * -3)) * CFrame.new(0, -len / 2, 0))
		end
		if ultimate then
			-- Red markings across his chest.
			for _, side in ipairs({ -1, 1 }) do
				piece(upper, outfit, "Mark", Vector3.new(0.5, 0.06, 0.03), C.Mark, CFrame.new(side * 0.45, 0.35, front - 0.04) * CFrame.Angles(0, 0, side * -0.4), Enum.Material.Neon)
			end
			-- The wings: three long feather rows each side, fanning out.
			for _, side in ipairs({ -1, 1 }) do
				for k = 1, 4 do
					local len = 3.3 - k * 0.35
					local base = CFrame.new(side * 0.4, top - 0.2, back + 0.25) * CFrame.Angles(math.rad(10), side * math.rad(18), side * -math.rad(25 + k * 18))
					piece(upper, outfit, "Wing", Vector3.new(0.5, len, 0.1), k % 2 == 0 and C.FeatherShade or C.Feather, base * CFrame.new(0, len / 2, 0), Enum.Material.Fabric)
					piece(upper, outfit, "WingTip", Vector3.new(0.3, 0.4, 0.11), C.Feather, base * CFrame.new(0, len + 0.1, 0) * CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Fabric)
				end
			end
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		-- The white wrap and its long hanging cloth.
		piece(lower, outfit, "Wrap", Vector3.new(ls.X + 0.24, 0.5, ls.Z + 0.24), C.Wrap, CFrame.new(0, 0, 0), Enum.Material.Fabric)
		piece(lower, outfit, "WrapKnot", Vector3.new(0.3, 0.3, 0.12), C.WrapShade, CFrame.new(-ls.X * 0.3, 0.05, -ls.Z / 2 - 0.14), Enum.Material.Fabric)
		piece(lower, outfit, "Cloth", Vector3.new(0.6, 1.8, 0.06), C.Wrap, CFrame.new(0, -0.9, -ls.Z / 2 - 0.15), Enum.Material.Fabric)
		piece(lower, outfit, "ClothBack", Vector3.new(0.7, 1.6, 0.06), C.WrapShade, CFrame.new(0, -0.8, ls.Z / 2 + 0.15), Enum.Material.Fabric)
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.26, 0.12, ls.Z + 0.26), C.Gold, CFrame.new(0, ls.Y / 2 + 0.02, 0), Enum.Material.Metal)
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "ArmSkin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			if name:find("Upper") or name == "Left Arm" or name == "Right Arm" then
				piece(arm, outfit, "Armband", Vector3.new(as.X + 0.14, 0.16, as.Z + 0.14), C.Gold, CFrame.new(0, as.Y * 0.2, 0), Enum.Material.Metal)
			end
			if name:find("Lower") then
				piece(arm, outfit, "Guard", Vector3.new(as.X + 0.12, as.Y * 0.7, as.Z + 0.12), C.Guard, CFrame.new(0, -as.Y * 0.05, 0))
				piece(arm, outfit, "GuardRim", Vector3.new(as.X + 0.14, 0.08, as.Z + 0.14), C.Gold, CFrame.new(0, as.Y * 0.3, 0), Enum.Material.Metal)
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local ls = leg.Size
			piece(leg, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			if name:find("Lower") or name == "Left Leg" or name == "Right Leg" then
				for k = 0, 3 do
					piece(leg, outfit, "LegWrap", Vector3.new(ls.X + 0.1, 0.1, ls.Z + 0.1), C.WrapShade, CFrame.new(0, -ls.Y / 2 + 0.2 + k * 0.18, 0) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * 0.12), Enum.Material.Fabric)
				end
			end
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			local fs = foot.Size
			piece(foot, outfit, "Sandal", Vector3.new(fs.X + 0.08, 0.1, fs.Z + 0.14), C.Sandal, CFrame.new(0, -fs.Y / 2 + 0.03, -0.04))
			piece(foot, outfit, "SandalStrap", Vector3.new(fs.X + 0.1, 0.08, 0.1), C.Sandal, CFrame.new(0, 0, -fs.Z * 0.2))
			piece(foot, outfit, "Foot", fs + Vector3.new(0.02, 0, 0.02), C.Skin, CFrame.new())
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
