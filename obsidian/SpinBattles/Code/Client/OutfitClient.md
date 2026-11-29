---
tags: [code, client]
type: ModuleScript
location: "StarterPlayer › StarterPlayerScripts › SpinClient › UI"
updated: 2026-11-22
---
# OutfitClient

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `StarterPlayer › StarterPlayerScripts › SpinClient › UI` |
| **Exact name** | `OutfitClient` (capitals matter) |

**What it does:** THE WARDROBE: an "OUTFITS" button at the top right (above VFX) opens a board with every look for the character you're playing (SpinShared. OutfitVariants): a swatch, its name, and either WEAR / WEARING or how many KOs it still needs ("12 / 15 KOs"). Wearing one asks the server (remote "Outfit"); OutfitService checks it's unlocked. When a KO unlocks a new look you get a banner.

## How to add it
1. In Studio's Explorer, find **UI** (StarterPlayer › StarterPlayerScripts › SpinClient › UI).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **OutfitClient**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	OutfitClient  (StarterPlayerScripts.SpinClient.UI.OutfitClient)

	THE WARDROBE: an "OUTFITS" button at the top right (above VFX) opens a
	board with every look for the character you're playing (SpinShared.
	OutfitVariants): a swatch, its name, and either WEAR / WEARING or how
	many KOs it still needs ("12 / 15 KOs"). Wearing one asks the server
	(remote "Outfit"); OutfitService checks it's unlocked. When a KO
	unlocks a new look you get a banner.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local Net = require(Shared.Net)
local Registry = require(Shared.TuskActRegistry)
local Variants = require(Shared.OutfitVariants)
local UITheme = require(script.Parent.UITheme)
local Cinematic = require(script.Parent.Parent.Cinematic)

local OutfitClient = {}
local C = UITheme.C
local player = Players.LocalPlayer
local gui, openButton, board, list
local isOpen = false

local function decode(attr)
	local raw = player:GetAttribute(attr)
	if typeof(raw) ~= "string" or raw == "" then
		return {}
	end
	local ok, t = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and typeof(t) == "table" and t or {}
end

local function currentWho()
	local character = player.Character
	local act = character and character:GetAttribute("TuskAct")
	return act and Registry.characterOf(act) or nil
end

local function refresh()
	if not list then
		return
	end
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local who = currentWho()
	if not who then
		return
	end
	local kos = tonumber(decode("OutfitKOs")[who]) or 0
	local wearing = (player.Character and player.Character:GetAttribute("OutfitVariant")) or "Classic"
	for i, v in ipairs(Variants.list(who)) do
		local unlocked = kos >= (v.Need or 0)
		local row = UITheme.new("Frame", { Name = v.Id, LayoutOrder = i, BackgroundColor3 = C.PAPER, Size = UDim2.new(1, 0, 0, 46), ZIndex = 32 }, list)
		UITheme.corner(row, 6)
		UITheme.stroke(row, C.PAPER_DARK, 2)
		local sw = UITheme.new("Frame", { BackgroundColor3 = v.Swatch or C.GOLD, Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(30, 30), ZIndex = 33 }, row)
		UITheme.corner(sw, 15)
		UITheme.stroke(sw, C.INK, 2)
		UITheme.label(row, { Position = UDim2.fromOffset(46, 4), Size = UDim2.new(1, -150, 0, 22), Text = v.Name, Font = UITheme.Font.Title, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 33 })
		UITheme.label(row, { Position = UDim2.fromOffset(46, 25), Size = UDim2.new(1, -150, 0, 15), Text = unlocked and (v.Need > 0 and ("UNLOCKED · " .. v.Need .. " KOs") or "ALWAYS") or string.format("%d / %d KOs", math.min(kos, v.Need), v.Need), Font = UITheme.Font.Body, TextColor3 = unlocked and C.GREEN or C.BURNT, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 33 })
		if unlocked then
			local on = wearing == v.Id
			local b = UITheme.button(row, on and "WEARING" or "WEAR", on and C.GREEN or C.RED, { Position = UDim2.new(1, -96, 0, 8), Size = UDim2.fromOffset(88, 30), ZIndex = 33 })
			b.MouseButton1Click:Connect(function()
				if not on then
					Net.get("Outfit"):FireServer("Choose", v.Id)
					task.delay(0.4, refresh)
				end
			end)
		else
			UITheme.label(row, { Position = UDim2.new(1, -96, 0, 10), Size = UDim2.fromOffset(88, 26), Text = "LOCKED", Font = UITheme.Font.Title, TextColor3 = C.STEEL, ZIndex = 33 })
		end
	end
	if board then
		board.Title.Text = "OUTFITS · " .. string.upper(who) .. " · " .. kos .. " KOs"
	end
end

local function setOpen(v)
	isOpen = v
	if board then
		board.Visible = v
		if v then
			refresh()
			UITheme.pop(board)
		end
	end
end

function OutfitClient.init()
	gui = UITheme.new("ScreenGui", { Name = "SpinOutfits", ResetOnSpawn = false, DisplayOrder = 8 }, player:WaitForChild("PlayerGui"))
	-- Top right, above VFX (it used to sit on the left, over the character list).
	openButton = UITheme.button(gui, "OUTFITS", C.BURNT, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(130, 30), ZIndex = 30 })
	openButton.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)
	board = UITheme.new("Frame", { Name = "Wardrobe", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -152, 0, 12), Size = UDim2.fromOffset(320, 300), Visible = false, ZIndex = 30 }, gui)
	UITheme.wood(board)
	UITheme.label(board, { Name = "Title", Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -54, 0, 26), Text = "OUTFITS", Font = UITheme.Font.Title, TextColor3 = C.GOLD, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 })
	local close = UITheme.button(board, "X", C.RED, { Position = UDim2.new(1, -40, 0, 8), Size = UDim2.fromOffset(30, 30), ZIndex = 32 })
	close.MouseButton1Click:Connect(function()
		setOpen(false)
	end)
	list = UITheme.new("ScrollingFrame", { Name = "List", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 1, -56), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BorderSizePixel = 0, ZIndex = 31 }, board)
	UITheme.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	-- Keep it current.
	player:GetAttributeChangedSignal("OutfitKOs"):Connect(function()
		if isOpen then
			refresh()
		end
	end)
	local function watchCharacter(character)
		character:GetAttributeChangedSignal("TuskAct"):Connect(function()
			if isOpen then
				refresh()
			end
		end)
		character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
			if isOpen then
				refresh()
			end
		end)
	end
	if player.Character then
		watchCharacter(player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)
	-- A new look unlocked.
	Net.get("WorldFX").OnClientEvent:Connect(function(name, data)
		if name == "OutfitUnlocked" and typeof(data) == "table" then
			Cinematic.title("NEW OUTFIT UNLOCKED", tostring(data.Name or "?"), C.GOLD, string.upper(tostring(data.Who or "")) .. " · OPEN OUTFITS TO WEAR IT", 2.6)
		end
	end)
end

return OutfitClient
```
