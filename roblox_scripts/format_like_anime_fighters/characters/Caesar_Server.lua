--[[
	Caesar_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Caesar Zeppeli (Part 2): Hamon through soap bubbles; the Bubble Lens sunlight beam.
	Its other half is Caesar_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Caesar = {
	M1 = { -- HAMON COMBO; the 4th is a Hamon kick
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5, 5, 6), HitboxForward = 3.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.5, Stun = 0.45, Knockback = 3 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 34, Launch = 14, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	BubbleLauncher = { -- 1: a fan of Hamon bubbles that pop on whoever they touch
		Cooldown = 6, Windup = 0.25, Count = 5, Spread = 9,
		Speed = 45, Radius = 1.4, Range = 45, Damage = 4, Stun = 0.5, Knockback = 6, MaxPerTarget = 2,
	},
	BubbleCutter = { -- 2: spinning bubble discs rip forward in a line
		Cooldown = 9, Windup = 0.3, Range = 40, Speed = 90, Width = 4,
		Damage = 11, Stun = 0.7, Knockback = 14,
	},
	BubbleBarrier = { -- 3: a ring of bubbles round him; anyone close pops one
		Cooldown = 15, Time = 7, Tick = 0.15, Radius = 7, Bubbles = 8, PerTargetGap = 0.8,
		Damage = 6, Stun = 0.9, Knockback = 16,
	},
	Ultimate = { -- BUBBLE LENS: a sunlight beam focused through bubbles
		Windup = 0.9, Range = 70, Width = 5,
		Damage = 32, Stun = 1.2, Knockback = 40, Launch = 10,
		UndeadFactor = 2, LifeformFactor = 0.25, -- (Pillar Men and vampires take double; the Ultimate Lifeform shrugs it off)
	},
	CorpseHamon = { Radius = 16, Damage = 8, Stun = 1.0 },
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "caesar" or __expect.Side ~= "server") then
		error("this is the code for Caesar_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Caesar_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: Caesar
-- ======================================================================
__modules["Caesar"] = function()
--[[
	Caesar  (ServerScriptService.SpinServer.TuskActs.Caesar)

	CAESAR ANTONIO ZEPPELI (Part 2: Battle Tendency). No Stand: HAMON
	through soap bubbles, out of the soap in his gloves. Registered as 44.
	  M1        HAMON COMBO: quick Hamon jabs; the 4th is a Hamon kick
	            that sends them flying
	  Ability 1 BUBBLE LAUNCHER: a fan of five Hamon bubbles; each one
	            that touches someone pops with a Hamon shock
	  Ability 2 BUBBLE CUTTER: two spinning bubble discs rip forward in a
	            line, cutting through everyone in the way
	  Ability 3 BUBBLE BARRIER: a ring of bubbles hangs round him for a
	            while; anyone who comes close pops one (a shock and a stun)
	  Ultimate  BUBBLE LENS: the bubbles line up into a lens, focus the
	            sunlight and fire it in a beam. Double damage on Pillar Men
	            (Kars) and vampires (DIO); the Ultimate Lifeform just shrugs
	            most of it off.
	Numbers: TuskConfig.Caesar. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Caesar = {}
local cfg = TuskConfig.Caesar
local ACT = 44

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

-- Sunlight hurts the undead more (and the Ultimate Lifeform hardly at all).
local function sunFactor(S, target)
	local states = S.States or {}
	for _, st in pairs(states) do
		if st.Character == target then
			if st.Act == 42 then
				return cfg.Ultimate.LifeformFactor or 0.25
			elseif st.Act == 41 or st.Act == 21 or st.Act == 39 then
				return cfg.Ultimate.UndeadFactor or 2
			end
			return 1
		end
	end
	if target:GetAttribute("RaidBossLook") == "VampireDio" or target.Name == "Zombie" then
		return cfg.Ultimate.UndeadFactor or 2
	end
	return 1
end
Caesar.sunFactor = sunFactor

function Caesar.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: BUBBLE LAUNCHER
---------------------------------------------------------------------------
local function bubbleLauncher(S, player, state, aim)
	local c = cfg.BubbleLauncher
	if not ready(S, player, state, "BubbleLauncher", 1) then
		return
	end
	S.startCooldown(player, state, "BubbleLauncher", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleLauncher", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local hitOnce = {}
		for k = 1, c.Count do
			local spread = (k - (c.Count + 1) / 2) * math.rad(c.Spread)
			local d = (CFrame.Angles(0, spread, 0) * CFrame.lookAt(Vector3.new(), dir)).LookVector
			S.Projectiles.fire(player, {
				Kind = "CaesarBubble",
				Origin = S.origin(char, r, Moves.HAND),
				Direction = d,
				Speed = c.Speed,
				Radius = c.Radius,
				Range = c.Range,
				Visual = { Style = "Launcher", Act = ACT },
				OnHit = function(target, position)
					-- (Each bubble pops on its own; one target takes at most two.)
					hitOnce[target] = (hitOnce[target] or 0) + 1
					if hitOnce[target] <= (c.MaxPerTarget or 2) then
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = d, Position = position, Source = "CaesarBubble" })
					end
				end,
			})
		end
	end)
end

---------------------------------------------------------------------------
-- 2: BUBBLE CUTTER
---------------------------------------------------------------------------
local function bubbleCutter(S, player, state, aim)
	local c = cfg.BubbleCutter
	if not ready(S, player, state, "BubbleCutter", 2) then
		return
	end
	S.startCooldown(player, state, "BubbleCutter", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.3)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleCutter", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		S.fx("Ability", { Character = char, Act = ACT, Move = "BubbleCutter", Phase = "Fire", From = from, Direction = dir, Range = c.Range, Speed = c.Speed })
		-- The discs travel down the line; whoever's in it is cut as they pass.
		local cut = {}
		local steps = 6
		for k = 1, steps do
			task.delay((c.Range / c.Speed) * (k - 1) / steps, function()
				local a = from + dir * (c.Range * (k - 1) / steps)
				local b = from + dir * (c.Range * k / steps)
				local mid = (a + b) / 2
				for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 1), 8)) do
					if not cut[target] then
						cut[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr and tr.Position or mid, Source = "CaesarCutter" })
					end
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: BUBBLE BARRIER
---------------------------------------------------------------------------
local function bubbleBarrier(S, player, state)
	local c = cfg.BubbleBarrier
	if not ready(S, player, state, "BubbleBarrier", 3) then
		return
	end
	S.startCooldown(player, state, "BubbleBarrier", c.Cooldown, 3)
	S.lock(state, 0.3)
	local character = alive(S, player)
	local life = state.Life
	local token = tostring({})
	character:SetAttribute("CaesarBarrier", token)
	local left = c.Bubbles
	character:SetAttribute("CaesarBarrierLeft", left)
	S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Up", Count = c.Bubbles, Radius = c.Radius, Time = c.Time })
	local popped = {}
	local ticks = math.floor(c.Time / c.Tick)
	for k = 1, ticks do
		task.delay(k * c.Tick, function()
			if state.Life ~= life or character:GetAttribute("CaesarBarrier") ~= token or left <= 0 then
				return
			end
			local _, _, r = alive(S, player)
			if not r then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(character, r.Position, c.Radius + 1.5, 8)) do
				if left > 0 and (popped[target] or 0) < os.clock() then
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = "CaesarBarrier" }) then
						left = left - 1
						popped[target] = os.clock() + c.PerTargetGap
						character:SetAttribute("CaesarBarrierLeft", left)
						S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Pop", Position = tr.Position, Left = left })
					end
				end
			end
		end)
	end
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("CaesarBarrier") == token then
			character:SetAttribute("CaesarBarrier", nil)
			character:SetAttribute("CaesarBarrierLeft", nil)
			S.fx("Ability", { Character = character, Act = ACT, Move = "BubbleBarrier", Phase = "Down" })
		end
	end)
end

function Caesar.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		bubbleLauncher(S, player, state, aim)
	elseif slot == 2 then
		bubbleCutter(S, player, state, aim)
	elseif slot == 3 then
		bubbleBarrier(S, player, state)
	end
end

---------------------------------------------------------------------------
-- BUBBLE LENS (ultimate)
---------------------------------------------------------------------------
function Caesar.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	S.lock(state, u.Windup + 0.5)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Lens", Windup = u.Windup, Direction = dir })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		local char, _, r = alive(S, player)
		local from = r.Position + Vector3.new(0, 1.5, 0)
		local mid = from + dir * (u.Range / 2)
		local hits = {}
		for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(u.Width, 8, u.Range), 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local f = sunFactor(S, target)
				if S.hit(player, target, { Damage = u.Damage * f, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = dir, Position = tr.Position, Unblockable = true, Source = "CaesarLens" }) then
					table.insert(hits, { Target = target, Factor = f })
				end
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Beam", From = from, Direction = dir, Range = u.Range, Width = u.Width, Hits = hits })
	end)
end

function Caesar.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("CaesarBarrier", nil)
		character:SetAttribute("CaesarBarrierLeft", nil)
	end
end

return Caesar
end

-- ======================================================================
-- MODULE: CaesarOutfit
-- ======================================================================
__modules["CaesarOutfit"] = function()
--[[
	CaesarOutfit  (ServerScriptService.SpinServer.CaesarOutfit)

	Caesar Antonio Zeppeli (Part 2: Battle Tendency) while they play him
	(TuskAct 44), built from blocky parts:
	  * swept-back blond hair
	  * his HEADBAND: pink, with a row of blue and white triangles
	  * the two little triangle marks under his eyes
	  * a fitted teal top, cropped, with a white scarf-collar
	  * fingerless purple gloves (the soap's in them)
	  * a black belt, slim dark trousers, dark boots
	The player's own hats/hair are hidden while they play him.
]]

local Players = game:GetService("Players")

local CaesarOutfit = {}
CaesarOutfit.Act = 44

local OutfitVariants = __require("OutfitVariants")
local WHO = "Caesar" -- (for its alternate looks)

local C = {
	Hair = Color3.fromRGB(246, 212, 110),
	HairShade = Color3.fromRGB(220, 180, 80),
	Band = Color3.fromRGB(236, 120, 170),
	Tri = Color3.fromRGB(70, 110, 210),
	TriLight = Color3.fromRGB(244, 244, 248),
	Mark = Color3.fromRGB(226, 90, 140),
	Top = Color3.fromRGB(60, 160, 170),
	TopShade = Color3.fromRGB(44, 124, 134),
	Collar = Color3.fromRGB(244, 244, 240),
	Glove = Color3.fromRGB(120, 70, 160),
	Belt = Color3.fromRGB(30, 30, 34),
	Buckle = Color3.fromRGB(210, 190, 120),
	Pants = Color3.fromRGB(40, 44, 64),
	PantsShade = Color3.fromRGB(30, 32, 48),
	Boot = Color3.fromRGB(34, 30, 34),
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
	-- Swept-back blond hair.
	piece(head, outfit, "Hair", Vector3.new(head.Size.X + 0.1 * s, 0.42 * s, head.Size.Z + 0.12 * s), C.Hair, CFrame.new(0, h + 0.02 * s, 0.06 * s))
	piece(head, outfit, "HairSwept", Vector3.new(head.Size.X * 0.9, 0.3 * s, 0.5 * s), C.HairShade, CFrame.new(0, h + 0.12 * s, d * 0.4) * CFrame.Angles(0.4, 0, 0))
	piece(head, outfit, "BackHair", Vector3.new(head.Size.X + 0.08 * s, 0.7 * s, 0.14 * s), C.Hair, CFrame.new(0, h - 0.4 * s, d + 0.05 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "SideHair", Vector3.new(0.1 * s, 0.6 * s, head.Size.Z * 0.7), C.Hair, CFrame.new(side * (w + 0.03 * s), h - 0.36 * s, 0.1 * s))
		-- The two little triangles under his eyes.
		piece(head, outfit, "CheekMark", Vector3.new(0.1 * s, 0.1 * s, 0.04 * s), C.Mark, CFrame.new(side * 0.24 * s, -0.08 * s, -d - 0.02 * s) * CFrame.Angles(0, 0, math.pi / 4))
	end
	-- The headband: pink, with a row of triangles.
	piece(head, outfit, "Headband", Vector3.new(head.Size.X + 0.12 * s, 0.22 * s, head.Size.Z + 0.12 * s), C.Band, CFrame.new(0, h - 0.24 * s, 0))
	for k = -2, 2 do
		local tri = piece(head, outfit, "BandTriangle", Vector3.new(0.14 * s, 0.14 * s, 0.04 * s), k % 2 == 0 and C.Tri or C.TriLight, CFrame.new(k * 0.2 * s, h - 0.24 * s, -d - 0.08 * s) * CFrame.Angles(0, 0, math.pi / 4))
		tri.Material = Enum.Material.SmoothPlastic
	end
	piece(head, outfit, "BandTail", Vector3.new(0.14 * s, 0.6 * s, 0.05 * s), C.Band, CFrame.new(0.18 * s, h - 0.55 * s, d + 0.1 * s) * CFrame.Angles(0, 0, 0.25))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local top, front = s.Y / 2, -s.Z / 2
		-- A fitted teal top, cropped above the waist.
		piece(upper, outfit, "Top", Vector3.new(s.X + 0.08, s.Y * 0.78, s.Z + 0.08), C.Top, CFrame.new(0, s.Y * 0.11, 0))
		piece(upper, outfit, "TopHem", Vector3.new(s.X + 0.1, 0.12, s.Z + 0.1), C.TopShade, CFrame.new(0, -s.Y * 0.28, 0))
		-- The white scarf-collar.
		piece(upper, outfit, "Collar", Vector3.new(s.X * 0.8, 0.3, s.Z + 0.24), C.Collar, CFrame.new(0, top - 0.04, 0))
		piece(upper, outfit, "CollarTail", Vector3.new(0.3, 0.6, 0.06), C.Collar, CFrame.new(0.2, top - 0.45, front - 0.06) * CFrame.Angles(0, 0, -0.2))
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
		piece(lower, outfit, "Belt", Vector3.new(ls.X + 0.16, 0.16, ls.Z + 0.16), C.Belt, CFrame.new(0, ls.Y / 2 - 0.06, 0))
		piece(lower, outfit, "Buckle", Vector3.new(0.24, 0.16, 0.06), C.Buckle, CFrame.new(0, ls.Y / 2 - 0.06, -ls.Z / 2 - 0.1))
	end
	-- Teal sleeves to the elbow; purple fingerless gloves.
	for _, side in ipairs({ "Left", "Right" }) do
		local upperArm = character:FindFirstChild(side .. "UpperArm")
		if upperArm then
			piece(upperArm, outfit, "Sleeve", upperArm.Size + Vector3.new(0.08, 0.02, 0.08), C.Top, CFrame.new())
		end
		local hand = character:FindFirstChild(side .. "Hand")
		if hand then
			piece(hand, outfit, "Glove", hand.Size + Vector3.new(0.08, -0.08, 0.08), C.Glove, CFrame.new(0, 0.04, 0))
		end
		local lowerArm = character:FindFirstChild(side .. "LowerArm")
		if lowerArm then
			piece(lowerArm, outfit, "GloveCuff", Vector3.new(lowerArm.Size.X + 0.1, 0.36, lowerArm.Size.Z + 0.1), C.Glove, CFrame.new(0, -lowerArm.Size.Y / 2 + 0.2, 0))
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.06, 0.02, 0.06), C.Pants, CFrame.new())
			piece(leg, outfit, "Crease", Vector3.new(0.04, leg.Size.Y * 0.9, 0.04), C.PantsShade, CFrame.new(0, 0, -leg.Size.Z / 2 - 0.04))
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.1, 0.12, 0.14), C.Boot, CFrame.new(0, 0.04, -0.04))
		end
	end
end

function CaesarOutfit.applyLook(character)
	if character:FindFirstChild("CaesarOutfit") then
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
	outfit.Name = "CaesarOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function CaesarOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(CaesarOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[CaesarOutfit] " .. tostring(err))
	end
end

function CaesarOutfit.remove(character)
	local outfit = character:FindFirstChild("CaesarOutfit")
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
		if character:GetAttribute("TuskAct") == CaesarOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == CaesarOutfit.Act then
					CaesarOutfit.apply(character)
				end
			end)
		else
			CaesarOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		CaesarOutfit.remove(character)
		update()
	end)
	update()
end

function CaesarOutfit.init()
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

return CaesarOutfit
end
end
