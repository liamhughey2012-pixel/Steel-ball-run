--[[
	Dragona_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Dragona Joestar (Part 9): Smooth Operators, a swarm of tiny operators that moves people: shift, relocate, slide, a swarm pile-up.
	Its other half is Dragona_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.SmoothOperators = {
	M1 = { -- SWARM JABS: a flurry of tiny fists; the 4th scatters them
		Interval = 0.22, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.05,
		HitboxSize = Vector3.new(5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.2, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.2, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 30, Launch = 10, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	Shift = { -- 1: grab the nearest enemy, slide them a few studs and turn them to face away
		Cooldown = 9, MissCooldown = 2, Range = 30, Slide = 8, SlideTime = 0.35, Damage = 5, Stun = 1.1, TurnTime = 1.2, MinGap = 4,
	},
	Relocate = { -- 2: their guard is carried off: can't block for Time, and the next hit on them lands x Bonus
		Cooldown = 13, MissCooldown = 2, Range = 35, Damage = 3, Stun = 0.3, Time = 4, Bonus = 1.6,
	},
	SmoothSlide = { -- 3: a fast glide straight through enemies; untouchable while gliding
		Cooldown = 8, Distance = 22, Time = 0.32, Steps = 6, Width = 5, Damage = 4, Stun = 0.35, IFramesAfter = 0.12,
	},
	Ultimate = { -- OPERATORS SWARM: everyone in range carried into one pile in front of her, then slammed
		Radius = 28, MaxTargets = 8, Windup = 0.5, Carry = 0.7, Ahead = 7, Hold = 0.4,
		Damage = 22, Stun = 1.8, Knockback = 10, Launch = 30,
	},
}
		return TuskConfig
	end)()
	local warned = false
	__withTuskDefaults = function(cfg)
		if type(cfg) ~= "table" then
			return defaults
		end
		for k, v in pairs(defaults) do
			if cfg[k] == nil then
				cfg[k] = v
				if not warned then
					warned = true
					warn("[Spin] ReplicatedStorage.TuskConfig is older than this script (it has no TuskConfig." .. tostring(k) .. "). Using the defaults built into the script for now: replace TuskConfig with the newest version.")
				end
			end
		end
		return cfg
	end
end
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "dragona" or __expect.Side ~= "server") then
		error("this is the code for Dragona_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Dragona_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: DragonaOutfit
-- ======================================================================
__modules["DragonaOutfit"] = function()
--[[
	DragonaOutfit  (ServerScriptService.SpinServer.DragonaOutfit)

	Dragona Joestar (Part 9) while they play her (TuskAct 47): an original
	blocky look built from parts:
	  * short two-tone hair: hot pink on top, blonde underneath and at the
	    tips, with a side-swept fringe
	  * a cropped pink jacket (white trim, big collar) over a white top
	  * dark high-waisted trousers with a wide belt and a gold buckle
	  * chunky white-soled boots
	  * jewellery: gold hoop earrings, a choker with a pink gem, bangles
	The player's own hats/hair are hidden while they play her.
]]

local Players = game:GetService("Players")

local DragonaOutfit = {}
DragonaOutfit.Act = 47

local OutfitVariants = __require("OutfitVariants")
local WHO = "Dragona" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(232, 78, 158),
	HairShade = Color3.fromRGB(176, 48, 116),
	Blonde = Color3.fromRGB(246, 218, 132),
	Jacket = Color3.fromRGB(226, 70, 150),
	JacketShade = Color3.fromRGB(170, 44, 108),
	Trim = Color3.fromRGB(245, 240, 246),
	Top = Color3.fromRGB(245, 240, 246),
	Pants = Color3.fromRGB(36, 34, 48),
	Belt = Color3.fromRGB(24, 22, 30),
	Gold = Color3.fromRGB(240, 196, 80),
	Gem = Color3.fromRGB(255, 120, 200),
	Boot = Color3.fromRGB(40, 36, 46),
	Sole = Color3.fromRGB(240, 236, 230),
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
	-- Short two-tone hair: pink on top, blonde under it and at the tips.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.12 * s, 0.34 * s, head.Size.Z + 0.12 * s), C.Hair, CFrame.new(0, h + 0.04 * s, 0.03 * s))
	piece(head, outfit, "HairTop", Vector3.new(head.Size.X * 0.8, 0.16 * s, head.Size.Z * 0.8), C.HairShade, CFrame.new(0.06 * s, h + 0.26 * s, 0.05 * s))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.1 * s, 0.6 * s, 0.16 * s), C.Hair, CFrame.new(0, h - 0.32 * s, d + 0.05 * s))
	piece(head, outfit, "BackTips", Vector3.new(head.Size.X + 0.06 * s, 0.16 * s, 0.18 * s), C.Blonde, CFrame.new(0, h - 0.7 * s, d + 0.05 * s))
	-- A side-swept fringe (pink, blonde ends) over one eye's brow.
	piece(head, outfit, "Fringe", Vector3.new(head.Size.X * 0.75, 0.24 * s, 0.14 * s), C.Hair, CFrame.new(-0.1 * s, h - 0.08 * s, -d - 0.05 * s) * CFrame.Angles(0, 0, -0.18))
	piece(head, outfit, "FringeTip", Vector3.new(0.42 * s, 0.24 * s, 0.15 * s), C.Blonde, CFrame.new(w * 0.55, h - 0.26 * s, -d - 0.05 * s) * CFrame.Angles(0, 0, -0.35))
	-- A blonde streak swept back across the top.
	piece(head, outfit, "Streak", Vector3.new(0.3 * s, 0.1 * s, head.Size.Z + 0.1 * s), C.Blonde, CFrame.new(-w * 0.45, h + 0.2 * s, 0.03 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.1 * s, 0.5 * s, head.Size.Z * 0.7), C.Hair, CFrame.new(side * (w + 0.04 * s), h - 0.3 * s, 0.1 * s))
		piece(head, outfit, "SideTip", Vector3.new(0.11 * s, 0.14 * s, head.Size.Z * 0.5), C.Blonde, CFrame.new(side * (w + 0.04 * s), h - 0.6 * s, 0.14 * s))
		-- Gold hoop earrings.
		local hoop = disc(head, outfit, "Earring", 0.24 * s, 0.04 * s, C.Gold, CFrame.new(side * (w + 0.06 * s), -0.22 * s, 0.04 * s) * CFrame.Angles(0, math.pi / 2, 0))
		hoop.Material = Enum.Material.Metal
	end
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		piece(upper, outfit, "Top", Vector3.new(s.X + 0.04, s.Y + 0.02, s.Z + 0.04), C.Top, CFrame.new())
		-- A cropped jacket: covers the upper part only, open at the front.
		for _, side in ipairs({ -1, 1 }) do
			piece(upper, outfit, "JacketSide", Vector3.new(s.X * 0.36, s.Y * 0.62, s.Z + 0.12), C.Jacket, CFrame.new(side * s.X * 0.33, s.Y * 0.19, 0))
			piece(upper, outfit, "JacketTrim", Vector3.new(0.08, s.Y * 0.62, 0.04), C.Trim, CFrame.new(side * s.X * 0.15, s.Y * 0.19, front - 0.07))
			piece(upper, outfit, "Lapel", Vector3.new(s.X * 0.18, 0.4, 0.06), C.JacketShade, CFrame.new(side * s.X * 0.2, top - 0.2, front - 0.08) * CFrame.Angles(0, 0, side * 0.3))
		end
		piece(upper, outfit, "JacketBack", Vector3.new(s.X + 0.12, s.Y * 0.62, 0.1), C.Jacket, CFrame.new(0, s.Y * 0.19, s.Z / 2 + 0.03))
		piece(upper, outfit, "JacketHem", Vector3.new(s.X + 0.14, 0.12, s.Z + 0.14), C.Trim, CFrame.new(0, -s.Y * 0.12, 0))
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.9, 0.3, s.Z + 0.18), C.JacketShade, CFrame.new(0, top + 0.06, 0.04))
		-- A choker with a pink gem.
		piece(upper, outfit, "Choker", Vector3.new(0.7, 0.12, 0.7), C.Belt, CFrame.new(0, top + 0.2, 0))
		piece(upper, outfit, "Gem", Vector3.new(0.14, 0.14, 0.06), C.Gem, CFrame.new(0, top + 0.16, -0.38)).Material = Enum.Material.Neon
		-- High-waisted trousers come up over the bottom of the top.
		piece(upper, outfit, "HighWaist", Vector3.new(s.X + 0.06, s.Y * 0.32, s.Z + 0.06), C.Pants, CFrame.new(0, -s.Y * 0.34, 0))
		piece(upper, outfit, "Belt", Vector3.new(s.X + 0.1, 0.16, s.Z + 0.1), C.Belt, CFrame.new(0, -s.Y * 0.2, 0))
		piece(upper, outfit, "Buckle", Vector3.new(0.3, 0.2, 0.05), C.Gold, CFrame.new(0, -s.Y * 0.2, front - 0.08)).Material = Enum.Material.Metal
	end
	if lower then
		piece(lower, outfit, "Trousers", lower.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
	end
	for _, side in ipairs({ "Left", "Right" }) do
		for _, part in ipairs({ "UpperArm", "LowerArm" }) do
			local arm = character:FindFirstChild(side .. part)
			if arm then
				piece(arm, outfit, "Sleeve", arm.Size + Vector3.new(0.08, 0.02, 0.08), C.Jacket, CFrame.new())
				if part == "LowerArm" then
					piece(arm, outfit, "Cuff", Vector3.new(arm.Size.X + 0.12, 0.18, arm.Size.Z + 0.12), C.Trim, CFrame.new(0, -arm.Size.Y / 2 + 0.12, 0))
				end
			end
		end
		local hand = character:FindFirstChild(side .. "Hand")
		if hand then
			piece(hand, outfit, "Bangle", Vector3.new(hand.Size.X + 0.14, 0.1, hand.Size.Z + 0.14), C.Gold, CFrame.new(0, hand.Size.Y / 2 + 0.02, 0)).Material = Enum.Material.Metal
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "Boot", Vector3.new(leg.Size.X + 0.16, leg.Size.Y * 0.6, leg.Size.Z + 0.16), C.Boot, CFrame.new(0, -leg.Size.Y * 0.2, 0))
			piece(leg, outfit, "BootCuff", Vector3.new(leg.Size.X + 0.2, 0.14, leg.Size.Z + 0.2), C.Jacket, CFrame.new(0, leg.Size.Y * 0.1, 0))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Shoe", foot.Size + Vector3.new(0.14, 0.12, 0.16), C.Boot, CFrame.new(0, 0.04, -0.04))
			piece(foot, outfit, "Sole", Vector3.new(foot.Size.X + 0.16, 0.16, foot.Size.Z + 0.2), C.Sole, CFrame.new(0, -foot.Size.Y / 2 - 0.04, -0.04))
		end
	end
end

function DragonaOutfit.applyLook(character)
	if character:FindFirstChild("DragonaOutfit") then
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
	outfit.Name = "DragonaOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function DragonaOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(DragonaOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[DragonaOutfit] " .. tostring(err))
	end
end

function DragonaOutfit.remove(character)
	local outfit = character:FindFirstChild("DragonaOutfit")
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
		if character:GetAttribute("TuskAct") == DragonaOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == DragonaOutfit.Act then
					DragonaOutfit.apply(character)
				end
			end)
		else
			DragonaOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		DragonaOutfit.remove(character)
		update()
	end)
	update()
end

function DragonaOutfit.init()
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

return DragonaOutfit
end

-- ======================================================================
-- MODULE: SmoothOperators
-- ======================================================================
__modules["SmoothOperators"] = function()
--[[
	TuskActs.SmoothOperators  (ServerScriptService.SpinServer.TuskActs.SmoothOperators)

	Dragona Joestar (Part 9) / SMOOTH OPERATORS: a swarm of tiny operators
	that pick things up and set them down somewhere else.
	  M1        SWARM JABS: a flurry of little fists
	  1         SHIFT: the swarm grabs the nearest enemy, slides them a few
	            studs (pulled in towards her, or yanked sideways when
	            they're already close) and turns them round to face away
	  2         RELOCATE: their guard is carried off: they can't block for a
	            few seconds and the next hit on them lands harder
	            (CombatAdapter reads RelocatedUntil / RelocatedBonus)
	  3         SMOOTH SLIDE: a fast glide straight through enemies, nicking
	            each one; untouchable while gliding
	  Ultimate  OPERATORS SWARM: everyone in range is carried into one pile
	            in front of her, then the whole swarm slams it down
	Numbers: TuskConfig.SmoothOperators. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local SmoothOperators = {}
local cfg = TuskConfig.SmoothOperators
local ACT = 47

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function SmoothOperators.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

-- Slide a character from A to B over `time` (a few pivots), facing `face`.
local function carry(target, from, to, face, time, steps)
	steps = steps or 5
	for k = 1, steps do
		task.delay(time * k / steps, function()
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if not tr then
				return
			end
			local p = from:Lerp(to, k / steps)
			target:PivotTo(CFrame.lookAt(p, p + face))
			tr.AssemblyLinearVelocity = Vector3.new()
		end)
	end
end

---------------------------------------------------------------------------
-- 1: SHIFT
---------------------------------------------------------------------------
local function shift(S, player, state, aim)
	local c = cfg.Shift
	if not ready(S, player, state, "Shift", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		S.startCooldown(player, state, "Shift", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Shift", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Shift", c.Cooldown, 1)
	S.lock(state, c.SlideTime + 0.15)
	local from = tr.Position
	local toMe = Moves.flat(root.Position - from)
	local gap = Vector3.new(root.Position.X - from.X, 0, root.Position.Z - from.Z).Magnitude
	local dir, mode
	if gap - c.Slide >= c.MinGap then
		dir, mode = toMe, "Pull" -- pulled in towards her
	else
		dir, mode = Vector3.new(-toMe.Z, 0, toMe.X) * (math.random() < 0.5 and -1 or 1), "Yank" -- yanked aside
	end
	local to = Moves.safeStep(target, tr, dir, c.Slide) or from
	-- Facing away from Dragona when they land.
	local away = Moves.flat(to - root.Position)
	if not S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = from, Source = "SmoothShift" }) then
		return -- (blocked by a perfect block, a teammate, untouchable...)
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "Shift", Phase = mode, Target = target, From = from, To = to, Time = c.SlideTime })
	carry(target, from, to, away, c.SlideTime)
	target:SetAttribute("SmoothTurnedUntil", now() + c.TurnTime)
end

---------------------------------------------------------------------------
-- 2: RELOCATE (their guard is moved somewhere else)
---------------------------------------------------------------------------
local function relocate(S, player, state, aim)
	local c = cfg.Relocate
	if not ready(S, player, state, "Relocate", 2) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	local tr = target and target:FindFirstChild("HumanoidRootPart")
	if not tr then
		S.startCooldown(player, state, "Relocate", c.MissCooldown, 2)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Relocate", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Relocate", c.Cooldown, 2)
	S.lock(state, 0.3)
	if not S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Position = tr.Position, Unblockable = true, Source = "SmoothRelocate" }) then
		return
	end
	local t = now()
	-- No guard: drop any block they're holding and lock it out.
	local blockAttr = S.Adapter.Settings.BlockAttribute or "Blocking"
	if target:GetAttribute(blockAttr) then
		target:SetAttribute(blockAttr, nil)
		local hum = target:FindFirstChildOfClass("Humanoid")
		if hum then
			S.Adapter.setMoveModifier(hum, "Block", nil)
		end
	end
	if (target:GetAttribute("GuardBrokenUntil") or 0) < t + c.Time then
		target:SetAttribute("GuardBrokenUntil", t + c.Time)
	end
	target:SetAttribute("RelocatedUntil", t + c.Time)
	target:SetAttribute("RelocatedBonus", c.Bonus)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Relocate", Phase = "Mark", Target = target, Time = c.Time })
end

---------------------------------------------------------------------------
-- 3: SMOOTH SLIDE
---------------------------------------------------------------------------
local function smoothSlide(S, player, state, aim)
	local c = cfg.SmoothSlide
	if not S.cooldownReady(player, state, "SmoothSlide", 3) or state.Charging then
		return
	end
	S.startCooldown(player, state, "SmoothSlide", c.Cooldown, 3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position
	local to = Moves.safeStep(character, root, dir, c.Distance) or from
	local iframes = S.Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute("SmoothSlideToken", token)
	character:SetAttribute(iframes, true)
	S.lock(state, c.Time + 0.05)
	S.fx("Ability", { Character = character, Act = ACT, Move = "SmoothSlide", Phase = "Glide", From = from, To = to, Time = c.Time })
	local hitList = {}
	for k = 1, c.Steps do
		task.delay(c.Time * k / c.Steps, function()
			local char, _, r = alive(S, player)
			if char ~= character or not r then
				return
			end
			local a = from:Lerp(to, (k - 1) / c.Steps)
			local b = from:Lerp(to, k / c.Steps)
			char:PivotTo(CFrame.lookAt(b, b + dir))
			r.AssemblyLinearVelocity = Vector3.new()
			local mid = (a + b) / 2
			local len = (b - a).Magnitude + 2
			for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, len), 8)) do
				if not hitList[target] then
					hitList[target] = true
					local tr = target:FindFirstChild("HumanoidRootPart")
					S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = dir, Position = tr and tr.Position or mid, Source = "SmoothSlide" })
				end
			end
		end)
	end
	task.delay(c.Time + c.IFramesAfter, function()
		if character.Parent and character:GetAttribute("SmoothSlideToken") == token then
			character:SetAttribute("SmoothSlideToken", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function SmoothOperators.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		shift(S, player, state, aim)
	elseif slot == 2 then
		relocate(S, player, state, aim)
	elseif slot == 3 then
		smoothSlide(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- OPERATORS SWARM (ultimate)
---------------------------------------------------------------------------
function SmoothOperators.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	if #S.Hitbox.inRadius(character, root.Position, u.Radius, u.MaxTargets) == 0 then
		if S.tell then
			S.tell(player, "Denied", { Reason = "NoTargets" })
		end
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	local total = u.Windup + u.Carry + u.Hold
	S.lock(state, total + 0.3)
	character:SetAttribute("Armored", true)
	local dir = Moves.flat(S.aim(aim, root))
	local pile = Moves.groundBelow(root.Position + dir * u.Ahead, { character }) + Vector3.new(0, 3, 0)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Swarm", Windup = u.Windup, Carry = u.Carry, Hold = u.Hold, Radius = u.Radius, Pile = pile })
	local carried = {}
	task.delay(u.Windup, function()
		if state.Life ~= life then
			return
		end
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, u.MaxTargets)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = 1, Stun = u.Carry + u.Hold + 0.2, Knockback = 0, Position = tr.Position, Unblockable = true, Source = "SmoothCarry" }) then
				table.insert(carried, target)
				-- Stacked into a heap: a little ring, rising as it fills.
				local n = #carried
				local a = n * 2.4
				local spot = pile + Vector3.new(math.cos(a) * 1.4, (n - 1) * 1.1, math.sin(a) * 1.4)
				carry(target, tr.Position, spot, Moves.flat(r.Position - spot), u.Carry, 6)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Carry", Pile = pile, Targets = carried, Time = u.Carry })
	end)
	task.delay(total, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		local char = alive(S, player)
		local slammed = {}
		for _, target in ipairs(carried) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = Moves.flat(tr.Position - pile), Position = tr.Position, Unblockable = true, Source = "SmoothSwarm" }) then
				table.insert(slammed, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Slam", Position = pile, Radius = 8, Targets = slammed })
	end)
end

function SmoothOperators.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("SmoothSlideToken") then
			character:SetAttribute("SmoothSlideToken", nil)
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
	end
end

return SmoothOperators
end
end
