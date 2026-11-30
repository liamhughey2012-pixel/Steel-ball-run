---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# PacoOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `PacoOutfit` (capitals matter) |

**What it does:** Paco Laburantes (Part 9) while they play him (TuskAct 48): an original blocky look built from parts: a big build: bulked-up shoulders, chest and arms a dark buzzcut with a red headband tied at the back a white tank top olive cargo trousers with side pockets and a belt heavy brown work boots dark tattoo bands round both upper arms and a mark on the forearm The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **PacoOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	PacoOutfit  (ServerScriptService.SpinServer.PacoOutfit)

	Paco Laburantes (Part 9) while they play him (TuskAct 48): an original
	blocky look built from parts:
	  * a big build: bulked-up shoulders, chest and arms
	  * a dark buzzcut with a red headband tied at the back
	  * a white tank top
	  * olive cargo trousers with side pockets and a belt
	  * heavy brown work boots
	  * dark tattoo bands round both upper arms and a mark on the forearm
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local PacoOutfit = {}
PacoOutfit.Act = 48

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Paco" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(40, 32, 28),
	Band = Color3.fromRGB(200, 46, 40),
	Tank = Color3.fromRGB(236, 232, 222),
	TankShade = Color3.fromRGB(206, 200, 188),
	Skin = Color3.fromRGB(196, 146, 108),
	Ink = Color3.fromRGB(40, 44, 60),
	Pants = Color3.fromRGB(96, 104, 70),
	PantsShade = Color3.fromRGB(72, 80, 52),
	Belt = Color3.fromRGB(60, 42, 30),
	Buckle = Color3.fromRGB(170, 178, 190),
	Boot = Color3.fromRGB(110, 72, 44),
	Sole = Color3.fromRGB(36, 30, 26),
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
	-- A dark buzzcut: a thin cap of hair.
	piece(head, outfit, "Buzzcut", Vector3.new(head.Size.X + 0.04 * s, 0.14 * s, head.Size.Z + 0.04 * s), C.Hair, CFrame.new(0, h - 0.02 * s, 0.01 * s))
	piece(head, outfit, "BuzzBack", Vector3.new(head.Size.X + 0.04 * s, 0.34 * s, 0.06 * s), C.Hair, CFrame.new(0, h - 0.24 * s, d + 0.01 * s))
	-- A red headband, tied at the back with two tails.
	piece(head, outfit, "Headband", Vector3.new(head.Size.X + 0.1 * s, 0.18 * s, head.Size.Z + 0.1 * s), C.Band, CFrame.new(0, h - 0.2 * s, 0))
	piece(head, outfit, "Knot", Vector3.new(0.2 * s, 0.2 * s, 0.12 * s), C.Band, CFrame.new(0, h - 0.2 * s, d + 0.1 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "BandTail", Vector3.new(0.12 * s, 0.4 * s, 0.06 * s), C.Band, CFrame.new(side * 0.1 * s, h - 0.44 * s, d + 0.14 * s) * CFrame.Angles(0.3, 0, side * 0.3))
		piece(head, outfit, "Sideburn", Vector3.new(0.06 * s, 0.22 * s, 0.18 * s), C.Hair, CFrame.new(side * (w + 0.01 * s), h - 0.32 * s, 0.05 * s))
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		-- A big build: a broad chest and shoulders under the tank top.
		piece(upper, outfit, "Bulk", Vector3.new(s.X + 0.3, s.Y + 0.06, s.Z + 0.3), C.Skin, CFrame.new(0, 0.02, 0))
		piece(upper, outfit, "Tank", Vector3.new(s.X + 0.34, s.Y * 0.82, s.Z + 0.34), C.Tank, CFrame.new(0, -s.Y * 0.09, 0))
		piece(upper, outfit, "TankHem", Vector3.new(s.X + 0.38, 0.12, s.Z + 0.38), C.TankShade, CFrame.new(0, -s.Y * 0.47, 0))
		piece(upper, outfit, "Neckline", Vector3.new(s.X * 0.36, 0.14, 0.04), C.TankShade, CFrame.new(0, s.Y * 0.31, front - 0.19))
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Strap", Vector3.new(0.3, s.Y * 0.2, s.Z + 0.36), C.Tank, CFrame.new(side * s.X * 0.2, top - s.Y * 0.1, 0))
			piece(upper, outfit, "Trap", Vector3.new(s.X * 0.32, 0.3, s.Z * 0.8), C.Skin, CFrame.new(side * s.X * 0.38, top + 0.05, 0.04))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Cargo", ls + Vector3.new(0.2, 0.02, 0.2), C.Pants, CFrame.new())
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.26, 0.18, ls.Z + 0.26), C.Belt, CFrame.new(0, ls.Y / 2 - 0.06, 0))
		piece(lower, outfit, "Buckle", Vector3.new(0.3, 0.2, 0.05), C.Buckle, CFrame.new(0, ls.Y / 2 - 0.06, -ls.Z / 2 - 0.15)).Material = Enum.Material.Metal
	end
	for _, side in ipairs({ "Left", "Right" }) do
		local sx = side == "Left" and -1 or 1
		for _, part in ipairs({ "UpperArm", "LowerArm" }) do
			local arm = character:FindFirstChild(side .. part)
			if arm then
				-- Bulked-up arms.
				piece(arm, outfit, "Muscle", arm.Size + Vector3.new(0.3, 0.02, 0.3), C.Skin, CFrame.new())
				if part == "UpperArm" then
					piece(arm, outfit, "Tattoo", Vector3.new(arm.Size.X + 0.34, 0.16, arm.Size.Z + 0.34), C.Ink, CFrame.new(0, -arm.Size.Y * 0.1, 0))
					piece(arm, outfit, "Tattoo2", Vector3.new(arm.Size.X + 0.34, 0.08, arm.Size.Z + 0.34), C.Ink, CFrame.new(0, -arm.Size.Y * 0.1 - 0.2, 0))
				elseif sx > 0 then
					piece(arm, outfit, "Mark", Vector3.new(0.06, 0.5, 0.4), C.Ink, CFrame.new(arm.Size.X / 2 + 0.16, 0.05, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local sx = name:find("Left") and -1 or 1
			piece(leg, outfit, "Cargo", leg.Size + Vector3.new(0.14, 0.02, 0.14), C.Pants, CFrame.new())
			piece(leg, outfit, "Pocket", Vector3.new(0.12, leg.Size.Y * 0.45, leg.Size.Z * 0.6), C.PantsShade, CFrame.new(sx * (leg.Size.X / 2 + 0.1), -leg.Size.Y * 0.1, 0))
			piece(leg, outfit, "Flap", Vector3.new(0.14, 0.1, leg.Size.Z * 0.64), C.Belt, CFrame.new(sx * (leg.Size.X / 2 + 0.11), leg.Size.Y * 0.13, 0))
		end
	end
	for _, name in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Cargo", leg.Size + Vector3.new(0.14, 0.02, 0.14), C.Pants, CFrame.new())
			piece(leg, outfit, "Boot", Vector3.new(leg.Size.X + 0.22, leg.Size.Y * 0.5, leg.Size.Z + 0.22), C.Boot, CFrame.new(0, -leg.Size.Y * 0.25, 0))
			piece(leg, outfit, "Laces", Vector3.new(0.3, leg.Size.Y * 0.4, 0.04), C.Sole, CFrame.new(0, -leg.Size.Y * 0.25, -leg.Size.Z / 2 - 0.13))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.22, 0.14, 0.24), C.Boot, CFrame.new(0, 0.04, -0.06))
			piece(foot, outfit, "Sole", Vector3.new(foot.Size.X + 0.24, 0.14, foot.Size.Z + 0.28), C.Sole, CFrame.new(0, -foot.Size.Y / 2 - 0.04, -0.06))
		end
	end
end

function PacoOutfit.applyLook(character)
	if character:FindFirstChild("PacoOutfit") then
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
	outfit.Name = "PacoOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function PacoOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(PacoOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[PacoOutfit] " .. tostring(err))
	end
end

function PacoOutfit.remove(character)
	local outfit = character:FindFirstChild("PacoOutfit")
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
		if character:GetAttribute("TuskAct") == PacoOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == PacoOutfit.Act then
					PacoOutfit.apply(character)
				end
			end)
		else
			PacoOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		PacoOutfit.remove(character)
		update()
	end)
	update()
end

function PacoOutfit.init()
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

return PacoOutfit
```
