---
tags: [code, shared]
type: ModuleScript
location: "ReplicatedStorage › SpinShared"
updated: 2026-11-22
---
# OutfitVariants

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ReplicatedStorage › SpinShared` |
| **Exact name** | `OutfitVariants` (capitals matter) |

**What it does:** ALTERNATE OUTFITS. Every character's outfit can be worn in other looks, unlocked by knockouts with that character (OutfitService counts them and saves them): CLASSIC   the normal look (always) MIDNIGHT  dark navy and steel               5 KOs (a hand-made look for some characters)     10 KOs GILDED    gold and ivory                    15 KOs REQUIEM   violet and silver                 30 KOs How it works: an outfit module builds from its colour table C; while it builds, OutfitVariants.push(C, who, character) swaps C's colours for the chosen look (skin, eyes and lips stay) and the returned function puts them back. The look chosen is the character attribute "OutfitVariant".

## How to add it
1. In Studio's Explorer, find **SpinShared** (ReplicatedStorage › SpinShared).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OutfitVariants**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OutfitVariants  (ReplicatedStorage.SpinShared.OutfitVariants)

	ALTERNATE OUTFITS. Every character's outfit can be worn in other looks,
	unlocked by knockouts with that character (OutfitService counts them
	and saves them):
	  CLASSIC   the normal look (always)
	  MIDNIGHT  dark navy and steel               5 KOs
	  (a hand-made look for some characters)     10 KOs
	  GILDED    gold and ivory                    15 KOs
	  REQUIEM   violet and silver                 30 KOs
	How it works: an outfit module builds from its colour table C; while it
	builds, OutfitVariants.push(C, who, character) swaps C's colours for the
	chosen look (skin, eyes and lips stay) and the returned function puts
	them back. The look chosen is the character attribute "OutfitVariant".
]]

local OutfitVariants = {}

OutfitVariants.Generic = {
	{ Id = "Classic", Name = "CLASSIC", Need = 0, Swatch = Color3.fromRGB(200, 190, 170) },
	{ Id = "Midnight", Name = "MIDNIGHT", Need = 5, Transform = "midnight", Swatch = Color3.fromRGB(40, 50, 90) },
	{ Id = "Gilded", Name = "GILDED", Need = 15, Transform = "gilded", Swatch = Color3.fromRGB(230, 190, 80) },
	{ Id = "Requiem", Name = "REQUIEM", Need = 30, Transform = "requiem", Swatch = Color3.fromRGB(150, 90, 210) },
}

local rgb = Color3.fromRGB
-- Hand-made looks: only the listed colours change.
OutfitVariants.Special = {
	Johnny = { Id = "Jockey", Name = "JOCKEY SILKS", Need = 10, Swatch = rgb(220, 40, 50), Colors = {
		Suit = rgb(222, 44, 56), SuitShade = rgb(170, 28, 40), Cap = rgb(246, 246, 246), CapShade = rgb(210, 210, 214), Scarf = rgb(30, 60, 150), Star = rgb(250, 210, 60) } },
	Gyro = { Id = "Racing", Name = "RACING COLOURS", Need = 10, Swatch = rgb(40, 140, 80), Colors = {
		Hat = rgb(40, 130, 76), HatShade = rgb(26, 96, 54), Shirt = rgb(240, 236, 220), Pants = rgb(40, 50, 70), HatBand = rgb(230, 190, 70) } },
	Dio = { Id = "Part1", Name = "PHANTOM BLOOD", Need = 10, Swatch = rgb(40, 80, 130), Colors = {
		Jacket = rgb(40, 70, 120), JacketShade = rgb(26, 48, 90), JacketLight = rgb(70, 104, 160), Pants = rgb(230, 226, 214), Boot = rgb(40, 34, 30), BootDark = rgb(26, 22, 20), Belt = rgb(160, 30, 40), BeltDark = rgb(110, 20, 28) } },
	Jotaro = { Id = "Part4", Name = "WHITE COAT (PART 4)", Need = 10, Swatch = rgb(240, 240, 236), Colors = {
		Coat = rgb(240, 240, 236), CoatShade = rgb(206, 206, 204), CoatLight = rgb(252, 252, 250), Lining = rgb(60, 70, 120), Shirt = rgb(40, 40, 46) } },
	Giorno = { Id = "Pink", Name = "PINK SUIT", Need = 10, Swatch = rgb(230, 130, 170), Colors = {
		Suit = rgb(232, 140, 180), SuitShade = rgb(196, 104, 146), SuitDeep = rgb(160, 70, 116) } },
	Kira = { Id = "Kosaku", Name = "KOSAKU'S SUIT", Need = 10, Swatch = rgb(90, 90, 100), Colors = {
		Suit = rgb(86, 86, 96), SuitShade = rgb(64, 64, 74), SuitLight = rgb(116, 116, 128), Tie = rgb(40, 90, 150) } },
	Jolyne = { Id = "Prison", Name = "PRISON UNIFORM", Need = 10, Swatch = rgb(230, 150, 60), Colors = {
		Top = rgb(232, 146, 52), Pants = rgb(232, 146, 52), Grid = rgb(200, 116, 30) } },
	Diavolo = { Id = "Boss", Name = "THE BOSS", Need = 10, Swatch = rgb(30, 30, 36), Colors = {
		Mesh = rgb(30, 30, 36), Pants = rgb(46, 40, 50), PantsShade = rgb(32, 28, 36), Spot = rgb(200, 30, 40) } },
}

local SKIP = { "Skin", "Eye", "Lip", "Teeth", "Brow", "Mouth", "Scar", "Nose", "Lash", "Pupil", "Iris", "Face", "Blush", "Cheek", "Tattoo" }

local function skipped(key)
	for _, s in ipairs(SKIP) do
		if string.find(key, s, 1, true) then
			return true
		end
	end
	return false
end

-- Every look for a character, in unlock order.
function OutfitVariants.list(who)
	local out = {}
	for _, v in ipairs(OutfitVariants.Generic) do
		table.insert(out, v)
	end
	local special = OutfitVariants.Special[who]
	if special then
		table.insert(out, 3, special)
	end
	return out
end

function OutfitVariants.find(who, id)
	for _, v in ipairs(OutfitVariants.list(who)) do
		if v.Id == id then
			return v
		end
	end
	return nil
end

-- A hue near `target`, keeping a little of the original's variety.
local function aroundHue(h, target)
	return (target + ((h * 7) % 1 - 0.5) * 0.05) % 1
end

function OutfitVariants.transform(kind, c)
	local h, s, v = c:ToHSV()
	local white = v > 0.78 and s < 0.25
	if kind == "midnight" then
		if white then
			return Color3.fromHSV(0.6, 0.12, 0.72) -- whites become steel
		end
		return Color3.fromHSV(aroundHue(h, 0.62), math.clamp(s * 0.5 + 0.35, 0, 1), math.clamp(v * 0.45 + 0.08, 0, 1))
	elseif kind == "gilded" then
		if white then
			return Color3.fromHSV(0.12, 0.12, 0.97) -- whites become ivory
		end
		return Color3.fromHSV(aroundHue(h, 0.12), math.clamp(s * 0.5 + 0.4, 0, 1), math.clamp(v * 0.7 + 0.28, 0, 1))
	elseif kind == "requiem" then
		if white then
			return Color3.fromHSV(0.7, 0.05, 0.86) -- whites become silver
		end
		return Color3.fromHSV(aroundHue(h, 0.76), math.clamp(s * 0.6 + 0.3, 0, 1), math.clamp(v * 0.8 + 0.05, 0, 1))
	end
	return c
end

-- Swap C's colours for the chosen look; returns the function that puts them back.
function OutfitVariants.push(C, who, character)
	local id = character and character:GetAttribute("OutfitVariant")
	local variant = id and OutfitVariants.find(who, id)
	if not variant or (not variant.Colors and not variant.Transform) then
		return function() end
	end
	local saved = {}
	for k, v in pairs(C) do
		if typeof(v) == "Color3" and not skipped(k) then
			local to = variant.Colors and variant.Colors[k] or (variant.Transform and OutfitVariants.transform(variant.Transform, v))
			if to then
				saved[k] = v
				C[k] = to
			end
		end
	end
	return function()
		for k, v in pairs(saved) do
			C[k] = v
		end
	end
end

return OutfitVariants
```
