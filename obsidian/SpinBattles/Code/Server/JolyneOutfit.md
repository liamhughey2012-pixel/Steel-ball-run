---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# JolyneOutfit

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `JolyneOutfit` (capitals matter) |

**What it does:** Gives a character the look of Jolyne Cujoh (Part 6) while they play her (TuskAct 34), built from blocky parts (no catalog asset ids): BLONDE hair: spiky bangs, locks past her cheeks, a braid up the back of her head, a long tail tied with green, and TWO DARK GREEN BUNS a dark green-black cropped top with a low V and a pale diamond LATTICE all over it, a purple-pink heart at the chest, bare midriff matching lattice trousers with an orange tag at the waist a blue band on her left wrist, a thin pink one on her right arm, the BUTTERFLY TATTOO on her left upper arm lime-green lips, green eyes with heavy lashes The player's own hats/hair are hidden while they play her and come back when they switch. Built on the server so every player sees it.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **JolyneOutfit**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	JolyneOutfit  (ServerScriptService.SpinServer.JolyneOutfit)

	Gives a character the look of Jolyne Cujoh (Part 6) while they play
	her (TuskAct 34), built from blocky parts (no catalog asset ids):
	  * BLONDE hair: spiky bangs, locks past her cheeks, a braid up the back
	    of her head, a long tail tied with green, and TWO DARK GREEN BUNS
	  * a dark green-black cropped top with a low V and a pale diamond
	    LATTICE all over it, a purple-pink heart at the chest, bare midriff
	  * matching lattice trousers with an orange tag at the waist
	  * a blue band on her left wrist, a thin pink one on her right arm,
	    the BUTTERFLY TATTOO on her left upper arm
	  * lime-green lips, green eyes with heavy lashes
	The player's own hats/hair are hidden while they play her and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local JolyneOutfit = {}
JolyneOutfit.Act = 34

local OutfitVariants = require(game:GetService("ReplicatedStorage"):WaitForChild("SpinShared").OutfitVariants)
local WHO = "Jolyne" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(236, 214, 92),
	HairShade = Color3.fromRGB(204, 178, 60),
	Bun = Color3.fromRGB(62, 112, 74),
	BunShade = Color3.fromRGB(40, 80, 52),
	Tie = Color3.fromRGB(110, 190, 110),
	Skin = Color3.fromRGB(240, 206, 180),
	Top = Color3.fromRGB(34, 54, 52),
	Grid = Color3.fromRGB(196, 206, 176),
	Pants = Color3.fromRGB(30, 46, 44),
	Heart = Color3.fromRGB(150, 76, 176),
	HeartLight = Color3.fromRGB(226, 120, 190),
	Tag = Color3.fromRGB(214, 130, 60),
	Shoe = Color3.fromRGB(40, 44, 56),
	Tattoo = Color3.fromRGB(34, 44, 80),
	Lips = Color3.fromRGB(184, 214, 80),
	Eye = Color3.fromRGB(110, 200, 170),
	Lash = Color3.fromRGB(40, 40, 50),
	BandBlue = Color3.fromRGB(70, 150, 230),
	BandPink = Color3.fromRGB(230, 120, 190),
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

-- The pale diamond LATTICE all over her top and trousers: two sets of
-- diagonal lines across one face, clipped to it. `face` = the face's
-- centre (X/Y span it, -Z points out); w/h its size; gap between lines.
local function lattice(parent, outfit, face, w, h, gap)
	local hw, hh = w / 2, h / 2
	for _, sgn in ipairs({ 1, -1 }) do
		-- lines y = sgn * x + c
		local reach = hw + hh
		local c = -reach + gap / 2
		while c < reach do
			-- clip the line to the rectangle
			local xs = {}
			for _, x in ipairs({ -hw, hw }) do
				local y = sgn * x + c
				if y >= -hh and y <= hh then
					table.insert(xs, x)
				end
			end
			for _, y in ipairs({ -hh, hh }) do
				local x = (y - c) * sgn
				if x > -hw and x < hw then
					table.insert(xs, x)
				end
			end
			if #xs >= 2 then
				table.sort(xs)
				local x0, x1 = xs[1], xs[#xs]
				local len = (x1 - x0) * math.sqrt(2)
				if len > 0.05 then
					local mx = (x0 + x1) / 2
					local my = sgn * mx + c
					piece(parent, outfit, "Lattice", Vector3.new(len, 0.035, 0.02), C.Grid, face * CFrame.new(mx, my, 0) * CFrame.Angles(0, 0, sgn * math.pi / 4))
				end
			end
			c = c + gap
		end
	end
end

-- Lattice on all four sides of a box (a limb or the top).
local function latticeAround(parent, outfit, size, centre, gap)
	local cy = centre or CFrame.new()
	lattice(parent, outfit, cy * CFrame.new(0, 0, -size.Z / 2 - 0.012), size.X, size.Y, gap)
	lattice(parent, outfit, cy * CFrame.new(0, 0, size.Z / 2 + 0.012) * CFrame.Angles(0, math.pi, 0), size.X, size.Y, gap)
	lattice(parent, outfit, cy * CFrame.new(size.X / 2 + 0.012, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), size.Z, size.Y, gap)
	lattice(parent, outfit, cy * CFrame.new(-size.X / 2 - 0.012, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), size.Z, size.Y, gap)
end

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- Blonde hair: a cap, long spiky bangs across her brow (parted to one
	-- side), locks down past her cheeks.
	piece(head, outfit, "HairCap", Vector3.new(head.Size.X + 0.1 * s, 0.3 * s, head.Size.Z + 0.12 * s), C.Hair, CFrame.new(0, h + 0.06 * s, 0.03 * s))
	piece(head, outfit, "HairBack", Vector3.new(head.Size.X + 0.12 * s, head.Size.Y * 0.85, 0.16 * s), C.Hair, CFrame.new(0, 0.02 * s, d + 0.06 * s))
	for k, b in ipairs({ { -0.36, 0.5, 0.45 }, { -0.12, 0.42, -0.2 }, { 0.12, 0.38, 0.15 }, { 0.34, 0.46, -0.4 } }) do
		piece(head, outfit, "Bang", Vector3.new(0.24 * s, b[2] * s, 0.1 * s), k % 2 == 0 and C.HairShade or C.Hair, CFrame.new(b[1] * s, h - 0.15 * s, -d - 0.03 * s) * CFrame.Angles(0, 0, b[3]))
	end
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HairSide", Vector3.new(0.14 * s, 0.9 * s, head.Size.Z * 0.85), C.Hair, CFrame.new(side * (w + 0.05 * s), -0.05 * s, 0.05 * s))
		piece(head, outfit, "SideLock", Vector3.new(0.16 * s, 0.7 * s, 0.1 * s), C.HairShade, CFrame.new(side * (w - 0.04 * s), -0.3 * s, -d - 0.02 * s) * CFrame.Angles(0, 0, side * -0.12))
		-- The two dark green buns on top.
		ball(head, outfit, "Bun", 0.62 * s, C.Bun, CFrame.new(side * 0.32 * s, h + 0.34 * s, 0.08 * s))
		ball(head, outfit, "BunShade", 0.5 * s, C.BunShade, CFrame.new(side * 0.36 * s, h + 0.3 * s, 0.2 * s))
		-- Green eyes with heavy lashes.
		piece(head, outfit, "EyeWhite", Vector3.new(0.2 * s, 0.1 * s, 0.025 * s), Color3.fromRGB(245, 245, 240), CFrame.new(side * 0.2 * s, 0.06 * s, -d - 0.008 * s))
		piece(head, outfit, "Eye", Vector3.new(0.09 * s, 0.09 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.2 * s, 0.06 * s, -d - 0.012 * s))
		piece(head, outfit, "Lash", Vector3.new(0.25 * s, 0.04 * s, 0.03 * s), C.Lash, CFrame.new(side * 0.2 * s, 0.125 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * -0.15))
		piece(head, outfit, "Brow", Vector3.new(0.22 * s, 0.035 * s, 0.03 * s), C.HairShade, CFrame.new(side * 0.2 * s, 0.22 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * -0.2))
	end
	-- Lime-green lips.
	piece(head, outfit, "Lips", Vector3.new(0.24 * s, 0.06 * s, 0.035 * s), C.Lips, CFrame.new(0, -0.25 * s, -d - 0.012 * s))
	piece(head, outfit, "LipLine", Vector3.new(0.2 * s, 0.015 * s, 0.04 * s), Color3.fromRGB(110, 140, 40), CFrame.new(0, -0.25 * s, -d - 0.014 * s))
	-- A blonde braid running up the back of her head between the buns...
	for k = 0, 3 do
		piece(head, outfit, "BraidUp", Vector3.new(0.2 * s, 0.2 * s, 0.14 * s), k % 2 == 0 and C.Hair or C.HairShade, CFrame.new(0, h - 0.05 * s - k * 0.2 * s, d + 0.14 * s) * CFrame.Angles(0, 0, (k % 2 == 0 and 1 or -1) * 0.5))
	end
	-- ...and the long blonde tail at the back, tied with green.
	piece(head, outfit, "Tie", Vector3.new(0.26 * s, 0.14 * s, 0.26 * s), C.Tie, CFrame.new(0, -0.55 * s, d + 0.2 * s))
	for k = 0, 5 do
		local size = (0.34 - k * 0.03) * s
		piece(head, outfit, "Tail", Vector3.new(size, 0.3 * s, size * 0.8), k % 2 == 0 and C.Hair or C.HairShade, CFrame.new(0, -0.8 * s - k * 0.27 * s, d + 0.24 * s + k * 0.03 * s) * CFrame.Angles(math.rad(10), 0, (k % 2 == 0 and 1 or -1) * 0.3))
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		-- Bare midriff under a dark cropped top with the pale lattice.
		piece(upper, outfit, "Skin", s + Vector3.new(0.04, 0.01, 0.04), C.Skin, CFrame.new())
		local topH = s.Y * 0.66
		local topSize = Vector3.new(s.X + 0.08, topH, s.Z + 0.08)
		local topCf = CFrame.new(0, hy - topH / 2, 0)
		piece(upper, outfit, "Top", topSize, C.Top, topCf)
		latticeAround(upper, outfit, topSize, topCf, 0.42)
		-- The low V neckline with the purple-pink heart / butterfly at her chest.
		local zf = -s.Z / 2 - 0.07
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "Neckline", Vector3.new(0.08, 0.6, 0.03), C.Skin, CFrame.new(side * 0.16, hy - 0.22, zf) * CFrame.Angles(0, 0, side * 0.45))
			piece(upper, outfit, "Heart", Vector3.new(0.26, 0.26, 0.03), C.Heart, CFrame.new(side * 0.1, hy - 0.5, zf - 0.005) * CFrame.Angles(0, 0, side * 0.6))
			piece(upper, outfit, "HeartWing", Vector3.new(0.12, 0.12, 0.035), C.HeartLight, CFrame.new(side * 0.1, hy - 0.48, zf - 0.008) * CFrame.Angles(0, 0, math.pi / 4))
		end
		piece(upper, outfit, "Strap", Vector3.new(0.12, 0.04, s.Z + 0.12), C.Top, CFrame.new(0, hy + 0.01, 0))
	end
	if lower then
		local ls = lower.Size
		local psize = ls + Vector3.new(0.08, 0.02, 0.08)
		piece(lower, outfit, "Trousers", psize, C.Pants, CFrame.new())
		latticeAround(lower, outfit, psize, CFrame.new(), 0.42)
		piece(lower, outfit, "Tag", Vector3.new(0.3, 0.1, 0.03), C.Tag, CFrame.new(0.3, ls.Y / 2 - 0.1, -ls.Z / 2 - 0.07))
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			piece(arm, outfit, "Skin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			local isLeft = name:find("Left") ~= nil
			local isUpper = name:find("Upper") ~= nil or name == "Left Arm" or name == "Right Arm"
			local isLower = name:find("Lower") ~= nil or name == "Left Arm" or name == "Right Arm"
			-- The butterfly tattoo on her left upper arm.
			if isLeft and isUpper then
				local x = -as.X / 2 - 0.03
				local y = name == "Left Arm" and as.Y * 0.25 or 0
				piece(arm, outfit, "TattooBody", Vector3.new(0.02, 0.28, 0.05), C.Tattoo, CFrame.new(x, y, 0))
				for _, wing in ipairs({ { 1, 0.08, 0.2 }, { -1, 0.08, 0.2 }, { 1, -0.1, 0.14 }, { -1, -0.1, 0.14 } }) do
					piece(arm, outfit, "TattooWing", Vector3.new(0.02, wing[3], wing[3] * 1.1), C.Tattoo, CFrame.new(x, y + wing[2], wing[1] * 0.1) * CFrame.Angles(wing[1] * 0.5, 0, 0))
				end
			end
			-- A blue band on her left wrist; a thin pink one on her right forearm.
			if isLower then
				local y = -as.Y / 2 + 0.18
				if isLeft then
					piece(arm, outfit, "Wristband", Vector3.new(as.X + 0.14, 0.24, as.Z + 0.14), C.BandBlue, CFrame.new(0, y, 0))
				else
					piece(arm, outfit, "Band", Vector3.new(as.X + 0.08, 0.07, as.Z + 0.08), C.BandPink, CFrame.new(0, y + 0.25, 0))
				end
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			local lsz = leg.Size + Vector3.new(0.1, 0.02, 0.1)
			piece(leg, outfit, "Trousers", lsz, C.Pants, CFrame.new())
			latticeAround(leg, outfit, lsz, CFrame.new(), 0.44)
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.08, 0.06, 0.16), C.Shoe, CFrame.new(0, 0, -0.04))
		end
	end
end

function JolyneOutfit.applyLook(character)
	if character:FindFirstChild("JolyneOutfit") then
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
	outfit.Name = "JolyneOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function JolyneOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(JolyneOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[JolyneOutfit] " .. tostring(err))
	end
end

function JolyneOutfit.remove(character)
	local outfit = character:FindFirstChild("JolyneOutfit")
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
		if character:GetAttribute("TuskAct") == JolyneOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == JolyneOutfit.Act then
					JolyneOutfit.apply(character)
				end
			end)
		else
			JolyneOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		JolyneOutfit.remove(character)
		update()
	end)
	update()
end

function JolyneOutfit.init()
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

return JolyneOutfit
```
