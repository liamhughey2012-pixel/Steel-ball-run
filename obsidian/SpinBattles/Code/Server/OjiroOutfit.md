---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# OjiroOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `OjiroOutfit` (capitals matter) |

**What it does:** Ojiro Sasame (Part 8) while they play him (TuskAct 46): an original blocky racer look built from parts: short dark hair swept up into a tall quiff a black motorcycle jacket with white shoulder panels, a red stripe down the chest and red cuffs black riding trousers with white knee pads tall black riding boots with red soles The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OjiroOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OjiroOutfit  (ServerScriptService.SpinServer.OjiroOutfit)

	Ojiro Sasame (Part 8) while they play him (TuskAct 46): an original
	blocky racer look built from parts:
	  * short dark hair swept up into a tall quiff
	  * a black motorcycle jacket with white shoulder panels, a red stripe
	    down the chest and red cuffs
	  * black riding trousers with white knee pads
	  * tall black riding boots with red soles
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local OjiroOutfit = {}
OjiroOutfit.Act = 46

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Ojiro" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(34, 30, 36),
	HairShade = Color3.fromRGB(60, 54, 64),
	Jacket = Color3.fromRGB(30, 30, 36),
	JacketShade = Color3.fromRGB(52, 52, 62),
	Panel = Color3.fromRGB(236, 236, 242),
	Stripe = Color3.fromRGB(214, 52, 52),
	Pants = Color3.fromRGB(26, 26, 32),
	Pad = Color3.fromRGB(230, 230, 236),
	Shoe = Color3.fromRGB(24, 24, 28),
	Sole = Color3.fromRGB(214, 52, 52),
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
	-- Short dark hair, swept up into a tall quiff at the front.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.08 * s, 0.3 * s, head.Size.Z + 0.1 * s), C.Hair, CFrame.new(0, h + 0.02 * s, 0.04 * s))
	piece(head, outfit, "Quiff", Vector3.new(head.Size.X * 0.8, 0.55 * s, 0.55 * s), C.Hair, CFrame.new(0, h + 0.26 * s, -d * 0.5) * CFrame.Angles(-0.35, 0, 0))
	piece(head, outfit, "QuiffTip", Vector3.new(head.Size.X * 0.6, 0.3 * s, 0.4 * s), C.HairShade, CFrame.new(0, h + 0.46 * s, -d * 0.95) * CFrame.Angles(-0.6, 0, 0))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.06 * s, 0.5 * s, 0.12 * s), C.Hair, CFrame.new(0, h - 0.3 * s, d + 0.04 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.08 * s, 0.4 * s, head.Size.Z * 0.6), C.Hair, CFrame.new(side * (w + 0.02 * s), h - 0.26 * s, 0.12 * s))
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "Jacket", Vector3.new(s.X + 0.1, s.Y + 0.04, s.Z + 0.1), C.Jacket, CFrame.new())
		piece(upper, outfit, "ChestStripe", Vector3.new(0.22, s.Y + 0.06, 0.04), C.Stripe, CFrame.new(-s.X * 0.18, 0, front - 0.07))
		piece(upper, outfit, "Zip", Vector3.new(0.05, s.Y * 0.9, 0.04), C.JacketShade, CFrame.new(s.X * 0.08, 0, front - 0.07))
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.7, 0.26, s.Z + 0.16), C.JacketShade, CFrame.new(0, top + 0.06, 0))
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "ShoulderPanel", Vector3.new(s.X * 0.3, 0.28, s.Z + 0.14), C.Panel, CFrame.new(side * s.X * 0.36, top - 0.12, 0))
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		piece(lower, outfit, "JacketHem", Vector3.new(ls.X + 0.14, 0.24, ls.Z + 0.14), C.Jacket, CFrame.new(0, ls.Y / 2 - 0.04, 0))
	end
	for _, side in ipairs({ "Left", "Right" }) do
		for _, part in ipairs({ "UpperArm", "LowerArm" }) do
			local arm = character:FindFirstChild(side .. part)
			if arm then
				piece(arm, outfit, "Sleeve", arm.Size + Vector3.new(0.08, 0.02, 0.08), C.Jacket, CFrame.new())
				if part == "UpperArm" then
					piece(arm, outfit, "ArmPanel", Vector3.new(arm.Size.X + 0.1, arm.Size.Y * 0.4, arm.Size.Z + 0.1), C.Panel, CFrame.new(0, arm.Size.Y * 0.28, 0))
				else
					piece(arm, outfit, "Cuff", Vector3.new(arm.Size.X + 0.12, 0.2, arm.Size.Z + 0.12), C.Stripe, CFrame.new(0, -arm.Size.Y / 2 + 0.12, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "LegStripe", Vector3.new(0.05, leg.Size.Y, 0.14), C.Stripe, CFrame.new((name:find("Left") and -1 or 1) * (leg.Size.X / 2 + 0.05), 0, 0))
		end
	end
	for _, name in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Boot", leg.Size + Vector3.new(0.12, 0.02, 0.12), C.Shoe, CFrame.new())
			piece(leg, outfit, "KneePad", Vector3.new(leg.Size.X * 0.8, 0.36, 0.1), C.Pad, CFrame.new(0, leg.Size.Y / 2 - 0.1, -leg.Size.Z / 2 - 0.08))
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

function OjiroOutfit.applyLook(character)
	if character:FindFirstChild("OjiroOutfit") then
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
	outfit.Name = "OjiroOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function OjiroOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(OjiroOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[OjiroOutfit] " .. tostring(err))
	end
end

function OjiroOutfit.remove(character)
	local outfit = character:FindFirstChild("OjiroOutfit")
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
		if character:GetAttribute("TuskAct") == OjiroOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == OjiroOutfit.Act then
					OjiroOutfit.apply(character)
				end
			end)
		else
			OjiroOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		OjiroOutfit.remove(character)
		update()
	end)
	update()
end

function OjiroOutfit.init()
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

return OjiroOutfit
```
