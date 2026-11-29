---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# YoungJosephOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `YoungJosephOutfit` (capitals matter) |

**What it does:** Young Joseph Joestar (Part 2: Battle Tendency) while they play him (TuskAct 43), built from blocky parts: short, scruffy dark-brown hair a black sleeveless tank top, a long striped scarf (gold and dark teal) round his neck with its ends hanging fingerless black gloves, wrist wraps a brown belt with his Hamon clackers hanging from it light-blue jeans, brown boots The player's own hats/hair are hidden while they play him.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **YoungJosephOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	YoungJosephOutfit  (ServerScriptService.SpinServer.YoungJosephOutfit)

	Young Joseph Joestar (Part 2: Battle Tendency) while they play him
	(TuskAct 43), built from blocky parts:
	  * short, scruffy dark-brown hair
	  * a black sleeveless tank top, a long striped scarf (gold and dark
	    teal) round his neck with its ends hanging
	  * fingerless black gloves, wrist wraps
	  * a brown belt with his Hamon clackers hanging from it
	  * light-blue jeans, brown boots
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local YoungJosephOutfit = {}
YoungJosephOutfit.Act = 43

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "YoungJoseph" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(70, 46, 30),
	HairShade = Color3.fromRGB(52, 34, 22),
	Top = Color3.fromRGB(28, 28, 32),
	Scarf = Color3.fromRGB(230, 180, 60),
	ScarfStripe = Color3.fromRGB(40, 90, 100),
	Glove = Color3.fromRGB(24, 24, 28),
	Wrap = Color3.fromRGB(220, 214, 200),
	Belt = Color3.fromRGB(110, 70, 38),
	Buckle = Color3.fromRGB(210, 180, 100),
	Clacker = Color3.fromRGB(46, 46, 50),
	Jeans = Color3.fromRGB(96, 130, 180),
	JeansShade = Color3.fromRGB(76, 104, 150),
	Boot = Color3.fromRGB(96, 60, 34),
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
	-- Short scruffy hair: a cap, spiky tufts, the sides and back.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.08 * s, 0.4 * s, head.Size.Z + 0.08 * s), C.Hair, CFrame.new(0, h - 0.06 * s, 0.03 * s))
	for i, x in ipairs({ -0.36, -0.12, 0.12, 0.36 }) do
		piece(head, outfit, "Tuft", Vector3.new(0.26 * s, 0.3 * s, 0.3 * s), i % 2 == 0 and C.HairShade or C.Hair, CFrame.new(x * s, h + 0.18 * s, -d + 0.2 * s) * CFrame.Angles(-0.5, 0, x))
	end
	piece(head, outfit, "Fringe", Vector3.new(head.Size.X * 0.9, 0.2 * s, 0.1 * s), C.Hair, CFrame.new(0, h - 0.24 * s, -d - 0.03 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.1 * s, 0.6 * s, head.Size.Z * 0.75), C.Hair, CFrame.new(side * (w + 0.03 * s), h - 0.36 * s, 0.08 * s))
		piece(head, outfit, "Brow", Vector3.new(0.26 * s, 0.07 * s, 0.05 * s), C.HairShade, CFrame.new(side * 0.22 * s, 0.16 * s, -d - 0.02 * s) * CFrame.Angles(0, 0, side * -0.15))
	end
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.06 * s, 0.6 * s, 0.12 * s), C.Hair, CFrame.new(0, h - 0.34 * s, d + 0.04 * s))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "TankTop", s + Vector3.new(0.08, 0.02, 0.08), C.Top, CFrame.new())
		-- The striped scarf round his neck, the ends hanging over his shoulder.
		piece(upper, outfit, "Scarf", Vector3.new(s.X * 0.75, 0.34, s.Z + 0.3), C.Scarf, CFrame.new(0, top - 0.05, 0))
		for k = 0, 2 do
			piece(upper, outfit, "ScarfStripe", Vector3.new(s.X * 0.76, 0.08, s.Z + 0.32), C.ScarfStripe, CFrame.new(0, top - 0.16 + k * 0.11, 0))
		end
		piece(upper, outfit, "ScarfEnd", Vector3.new(0.34, s.Y * 0.9, 0.08), C.Scarf, CFrame.new(-0.45, -0.15, front - 0.08) * CFrame.Angles(0, 0, 0.12))
		piece(upper, outfit, "ScarfEndStripe", Vector3.new(0.35, 0.1, 0.09), C.ScarfStripe, CFrame.new(-0.4, -0.5, front - 0.09) * CFrame.Angles(0, 0, 0.12))
		piece(upper, outfit, "ScarfBack", Vector3.new(0.34, s.Y * 0.8, 0.08), C.Scarf, CFrame.new(0.3, -0.2, -front + 0.08) * CFrame.Angles(0, 0, -0.1))
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Jeans", ls + Vector3.new(0.06, 0.02, 0.06), C.Jeans, CFrame.new())
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.16, 0.18, ls.Z + 0.16), C.Belt, CFrame.new(0, ls.Y / 2 - 0.06, 0))
		piece(lower, outfit, "Buckle", Vector3.new(0.26, 0.18, 0.06), C.Buckle, CFrame.new(0, ls.Y / 2 - 0.06, -ls.Z / 2 - 0.1))
		-- The clackers hanging at his hip.
		local cord = piece(lower, outfit, "ClackerCord", Vector3.new(0.05, 0.8, 0.05), C.Buckle, CFrame.new(ls.X / 2 + 0.12, ls.Y / 2 - 0.5, 0))
		cord.Material = Enum.Material.Fabric
		for _, dy in ipairs({ -0.95, -0.55 }) do
			local ball = piece(lower, outfit, "Clacker", Vector3.new(0.34, 0.34, 0.34), C.Clacker, CFrame.new(ls.X / 2 + 0.12 + (dy < -0.7 and 0.12 or -0.1), ls.Y / 2 + dy, 0))
			ball.Shape = Enum.PartType.Ball
			ball.Material = Enum.Material.Metal
		end
	end
	-- Bare arms; fingerless gloves and wrist wraps.
	for _, side in ipairs({ "Left", "Right" }) do
		local hand = character:FindFirstChild(side .. "Hand")
		if hand then
			piece(hand, outfit, "Glove", hand.Size + Vector3.new(0.08, -0.1, 0.08), C.Glove, CFrame.new(0, 0.05, 0))
		end
		local lowerArm = character:FindFirstChild(side .. "LowerArm")
		if lowerArm then
			piece(lowerArm, outfit, "Wrap", Vector3.new(lowerArm.Size.X + 0.08, 0.3, lowerArm.Size.Z + 0.08), C.Wrap, CFrame.new(0, -lowerArm.Size.Y / 2 + 0.18, 0))
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Jeans", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Jeans, CFrame.new())
			piece(leg, outfit, "Seam", Vector3.new(0.04, leg.Size.Y * 0.9, 0.04), C.JeansShade, CFrame.new(leg.Size.X / 2 + 0.03, 0, 0))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.1, 0.12, 0.14), C.Boot, CFrame.new(0, 0.04, -0.04))
		end
	end
end

function YoungJosephOutfit.applyLook(character)
	if character:FindFirstChild("YoungJosephOutfit") then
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
	outfit.Name = "YoungJosephOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function YoungJosephOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(YoungJosephOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[YoungJosephOutfit] " .. tostring(err))
	end
end

function YoungJosephOutfit.remove(character)
	local outfit = character:FindFirstChild("YoungJosephOutfit")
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
		if character:GetAttribute("TuskAct") == YoungJosephOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == YoungJosephOutfit.Act then
					YoungJosephOutfit.apply(character)
				end
			end)
		else
			YoungJosephOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		YoungJosephOutfit.remove(character)
		update()
	end)
	update()
end

function YoungJosephOutfit.init()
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

return YoungJosephOutfit
```
