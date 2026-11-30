---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# YasuhoOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `YasuhoOutfit` (capitals matter) |

**What it does:** Yasuho Hirose (Part 8) while they play her (TuskAct 45): an original, everyday blocky look built from parts: long dark wavy hair to the shoulders, with a gold star hair clip a pale-blue zip hoodie with a white drawstring and a teal stripe down each sleeve a dark pleated skirt over black leggings white-and-teal sneakers The player's own hats/hair are hidden while they play her.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **YasuhoOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	YasuhoOutfit  (ServerScriptService.SpinServer.YasuhoOutfit)

	Yasuho Hirose (Part 8) while they play her (TuskAct 45): an original,
	everyday blocky look built from parts:
	  * long dark wavy hair to the shoulders, with a gold star hair clip
	  * a pale-blue zip hoodie with a white drawstring and a teal stripe
	    down each sleeve
	  * a dark pleated skirt over black leggings
	  * white-and-teal sneakers
	The player's own hats/hair are hidden while they play her.
]]

local Players = game:GetService("Players")

local YasuhoOutfit = {}
YasuhoOutfit.Act = 45

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Yasuho" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(46, 36, 40),
	HairShade = Color3.fromRGB(70, 54, 60),
	Clip = Color3.fromRGB(240, 200, 90),
	Hoodie = Color3.fromRGB(160, 204, 236),
	HoodieShade = Color3.fromRGB(128, 174, 210),
	Stripe = Color3.fromRGB(70, 196, 190),
	String = Color3.fromRGB(244, 244, 248),
	Skirt = Color3.fromRGB(46, 52, 74),
	SkirtShade = Color3.fromRGB(34, 38, 56),
	Leggings = Color3.fromRGB(30, 30, 38),
	Shoe = Color3.fromRGB(240, 240, 244),
	Sole = Color3.fromRGB(70, 196, 190),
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
	-- Long dark wavy hair: a cap, a fringe, and waves down to the shoulders.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.12 * s, 0.36 * s, head.Size.Z + 0.14 * s), C.Hair, CFrame.new(0, h + 0.02 * s, 0.04 * s))
	piece(head, outfit, "Fringe", Vector3.new(head.Size.X * 0.95, 0.22 * s, 0.14 * s), C.Hair, CFrame.new(0.05 * s, h - 0.16 * s, -d - 0.04 * s) * CFrame.Angles(0, 0, -0.08))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.14 * s, 1.2 * s, 0.22 * s), C.Hair, CFrame.new(0, h - 0.66 * s, d + 0.08 * s))
	for k = 0, 2 do
		piece(head, outfit, "Wave", Vector3.new(head.Size.X * 0.34, 0.18 * s, 0.26 * s), C.HairShade, CFrame.new((k - 1) * 0.34 * s, -h - 0.04 * s - (k % 2) * 0.1 * s, d + 0.1 * s))
	end
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.16 * s, 1.05 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.06 * s), h - 0.6 * s, 0.06 * s))
		piece(head, outfit, "SideWave", Vector3.new(0.2 * s, 0.22 * s, 0.4 * s), C.HairShade, CFrame.new(side * (w + 0.08 * s), -h + 0.06 * s, 0.1 * s))
	end
	-- A little gold star clip over the left temple.
	for k = 0, 1 do
		piece(head, outfit, "Clip", Vector3.new(0.18 * s, 0.18 * s, 0.05 * s), C.Clip, CFrame.new(-w * 0.6, h - 0.2 * s, -d - 0.08 * s) * CFrame.Angles(0, 0, k * math.pi / 4))
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		-- A pale-blue zip hoodie.
		piece(upper, outfit, "Hoodie", Vector3.new(s.X + 0.1, s.Y + 0.04, s.Z + 0.1), C.Hoodie, CFrame.new())
		piece(upper, outfit, "Zip", Vector3.new(0.06, s.Y * 0.9, 0.04), C.HoodieShade, CFrame.new(0, 0, front - 0.07))
		piece(upper, outfit, "Pocket", Vector3.new(s.X * 0.7, s.Y * 0.26, 0.05), C.HoodieShade, CFrame.new(0, -s.Y * 0.3, front - 0.07))
		piece(upper, outfit, "Hood", Vector3.new(s.X * 0.86, 0.36, s.Z * 0.7), C.HoodieShade, CFrame.new(0, top - 0.02, s.Z * 0.3))
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Drawstring", Vector3.new(0.05, 0.5, 0.05), C.String, CFrame.new(side * 0.18, top - 0.35, front - 0.09))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Skirt", Vector3.new(ls.X + 0.3, ls.Y + 0.3, ls.Z + 0.3), C.Skirt, CFrame.new(0, -0.1, 0))
		for k = -2, 2 do
			piece(lower, outfit, "Pleat", Vector3.new(0.04, ls.Y + 0.28, 0.04), C.SkirtShade, CFrame.new(k * ls.X * 0.2, -0.1, -ls.Z / 2 - 0.17))
		end
		piece(lower, outfit, "HoodieHem", Vector3.new(ls.X + 0.14, 0.2, ls.Z + 0.14), C.Hoodie, CFrame.new(0, ls.Y / 2 - 0.02, 0))
	end
	for _, side in ipairs({ "Left", "Right" }) do
		for _, part in ipairs({ "UpperArm", "LowerArm" }) do
			local arm = character:FindFirstChild(side .. part)
			if arm then
				piece(arm, outfit, "Sleeve", arm.Size + Vector3.new(0.08, 0.02, 0.08), C.Hoodie, CFrame.new())
				piece(arm, outfit, "SleeveStripe", Vector3.new(0.05, arm.Size.Y, 0.12), C.Stripe, CFrame.new((side == "Left" and -1 or 1) * (arm.Size.X / 2 + 0.05), 0, 0))
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Leggings", leg.Size + Vector3.new(0.04, 0.02, 0.04), C.Leggings, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.1, 0.12, 0.14), C.Shoe, CFrame.new(0, 0.04, -0.04))
			piece(foot, outfit, "Sole", Vector3.new(foot.Size.X + 0.12, 0.08, foot.Size.Z + 0.16), C.Sole, CFrame.new(0, -foot.Size.Y / 2 - 0.02, -0.04))
		end
	end
end

function YasuhoOutfit.applyLook(character)
	if character:FindFirstChild("YasuhoOutfit") then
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
	outfit.Name = "YasuhoOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function YasuhoOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(YasuhoOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[YasuhoOutfit] " .. tostring(err))
	end
end

function YasuhoOutfit.remove(character)
	local outfit = character:FindFirstChild("YasuhoOutfit")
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
		if character:GetAttribute("TuskAct") == YasuhoOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == YasuhoOutfit.Act then
					YasuhoOutfit.apply(character)
				end
			end)
		else
			YasuhoOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		YasuhoOutfit.remove(character)
		update()
	end)
	update()
end

function YasuhoOutfit.init()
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

return YasuhoOutfit
```
