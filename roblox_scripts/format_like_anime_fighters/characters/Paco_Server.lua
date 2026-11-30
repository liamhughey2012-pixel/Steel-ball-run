--[[
	Paco_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Paco Laburantes (Part 9): The Hustle, a muscle machine: shrink down, pump up, a shoulder rush, a giant ground slam.
	Its other half is Paco_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.TheHustle = {
	M1 = { -- HUSTLE PUNCHES: slow, heavy blows; the 4th is a haymaker
		Interval = 0.3, ResetAfter = 1.2, EndLag = 0.9, Windup = 0.09,
		HitboxSize = Vector3.new(6, 5.5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 4.4, Stun = 0.5, Knockback = 6 },
			{ Damage = 5, Stun = 0.5, Knockback = 8 },
			{ Damage = 9.5, Stun = 0.7, Knockback = 46, Launch = 12, ShockwaveRadius = 8, AoeRadius = 7 },
		},
	},
	ShrinkDown = { -- 1: small, fast and hard to hit; his next hit pops him back up with an uppercut
		Cooldown = 12, Time = 6, Scale = 0.55, Speed = 1.35, Resist = 0.55,
		PopDamage = 10, PopStun = 0.8, PopKnockback = 8, PopLaunch = 34,
	},
	PumpUp = { -- 2: swollen muscles: armored for ArmorTime, hits land x Damage with x Knockback for Time
		Cooldown = 15, Time = 6, ArmorTime = 1.5, Damage = 1.3, Knockback = 1.6, Scale = 1.15,
	},
	HustleRush = { -- 3: a shoulder charge that bulldozes through a line
		Cooldown = 9, Windup = 0.2, Distance = 26, Time = 0.4, Steps = 6, Width = 6, Damage = 11, Stun = 0.8, Knockback = 38, Launch = 10,
	},
	Ultimate = { -- THE HUSTLE: swells huge, slams the ground; a shockwave launches everyone, then back to size
		Windup = 0.9, Scale = 1.9, Radius = 26, Damage = 26, Stun = 1.4, Knockback = 45, Launch = 60, Recover = 0.8,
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "paco" or __expect.Side ~= "server") then
		error("this is the code for Paco_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Paco_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: PacoOutfit
-- ======================================================================
__modules["PacoOutfit"] = function()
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

local OutfitVariants = __require("OutfitVariants")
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
end

-- ======================================================================
-- MODULE: TheHustle
-- ======================================================================
__modules["TheHustle"] = function()
--[[
	TuskActs.TheHustle  (ServerScriptService.SpinServer.TuskActs.TheHustle)

	Paco Laburantes (Part 9) / THE HUSTLE: a muscle machine of pipes and
	valves that pumps his body up or squeezes it down.
	  M1        HUSTLE PUNCHES: slow, heavy blows
	  1         SHRINK DOWN: he shrinks (the model is scaled down when the
	            rig allows it): faster and takes less damage. His next hit
	            pops him back to size with a launching uppercut
	  2         PUMP UP: swollen muscles: armored for a moment, and his hits
	            land harder with more knockback for a few seconds
	            (CombatAdapter reads HustleDamage / HustleKnockback)
	  3         HUSTLE RUSH: a shoulder charge that bulldozes through a line
	  Ultimate  THE HUSTLE: he swells huge and slams the ground; a shockwave
	            launches everyone round him, then he shrinks back to size
	Numbers: TuskConfig.TheHustle. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local TheHustle = {}
local cfg = TuskConfig.TheHustle
local ACT = 48

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

function TheHustle.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- Size: Model:ScaleTo relative to his own scale (saved the first time), in
-- a pcall (a rig that can't be scaled just keeps its size: the speed, the
-- resistance and the client's visuals still sell it). Growing lifts him so
-- his feet don't end up under the floor.
---------------------------------------------------------------------------
local function setSize(character, factor)
	local base = character:GetAttribute("HustleBaseScale")
	if not base then
		local ok, s = pcall(function()
			return character:GetScale()
		end)
		base = (ok and type(s) == "number") and s or 1
		character:SetAttribute("HustleBaseScale", base)
	end
	local old = character:GetAttribute("HustleSize") or 1
	pcall(function()
		character:ScaleTo(base * factor)
		if factor > old then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				character:PivotTo(root.CFrame + Vector3.new(0, (factor - old) * 3, 0))
			end
		end
	end)
	if factor == 1 then
		character:SetAttribute("HustleSize", nil)
		character:SetAttribute("HustleBaseScale", nil)
	else
		character:SetAttribute("HustleSize", factor)
	end
end

local function unshrink(S, character)
	if not character:GetAttribute("HustleShrunkUntil") then
		return false
	end
	character:SetAttribute("HustleShrunkUntil", nil)
	character:SetAttribute("HustleResistUntil", nil)
	character:SetAttribute("HustleResist", nil)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HustleShrink", nil)
	end
	setSize(character, character:GetAttribute("HustlePumpToken") and cfg.PumpUp.Scale or 1)
	return true
end

---------------------------------------------------------------------------
-- 1: SHRINK DOWN
---------------------------------------------------------------------------
local function shrinkDown(S, player, state)
	local c = cfg.ShrinkDown
	if not ready(S, player, state, "ShrinkDown", 1) then
		return
	end
	local character, humanoid = alive(S, player)
	if character:GetAttribute("HustleUltimate") then
		return
	end
	S.startCooldown(player, state, "ShrinkDown", c.Cooldown, 1)
	S.lock(state, 0.25)
	local until_ = now() + c.Time
	character:SetAttribute("HustleShrunkUntil", until_)
	character:SetAttribute("HustleResistUntil", until_)
	character:SetAttribute("HustleResist", c.Resist)
	S.Adapter.setMoveModifier(humanoid, "HustleShrink", c.Speed)
	setSize(character, c.Scale)
	S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Shrink", Time = c.Time, Scale = c.Scale })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("HustleShrunkUntil") == until_ then
			unshrink(S, character)
			S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Grow" })
		end
	end)
end

---------------------------------------------------------------------------
-- 2: PUMP UP
---------------------------------------------------------------------------
local function pumpUp(S, player, state)
	local c = cfg.PumpUp
	if not ready(S, player, state, "PumpUp", 2) then
		return
	end
	local character = alive(S, player)
	if character:GetAttribute("HustleUltimate") then
		return
	end
	S.startCooldown(player, state, "PumpUp", c.Cooldown, 2)
	S.lock(state, 0.35)
	unshrink(S, character)
	local token = tostring({})
	local t = now()
	character:SetAttribute("HustlePumpToken", token)
	character:SetAttribute("HustleDamageUntil", t + c.Time)
	character:SetAttribute("HustleDamage", c.Damage)
	character:SetAttribute("HustleKnockback", c.Knockback)
	character:SetAttribute("Armored", true)
	setSize(character, c.Scale)
	S.fx("Ability", { Character = character, Act = ACT, Move = "PumpUp", Phase = "Pump", Time = c.Time, ArmorTime = c.ArmorTime })
	task.delay(c.ArmorTime, function()
		if character.Parent and character:GetAttribute("HustlePumpToken") == token and not character:GetAttribute("HustleUltimate") then
			character:SetAttribute("Armored", nil)
		end
	end)
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("HustlePumpToken") == token then
			character:SetAttribute("HustlePumpToken", nil)
			character:SetAttribute("HustleDamageUntil", nil)
			character:SetAttribute("HustleDamage", nil)
			character:SetAttribute("HustleKnockback", nil)
			if not character:GetAttribute("HustleUltimate") and not character:GetAttribute("HustleShrunkUntil") then
				setSize(character, 1)
			end
			S.fx("Ability", { Character = character, Act = ACT, Move = "PumpUp", Phase = "Deflate" })
		end
	end)
end

---------------------------------------------------------------------------
-- 3: HUSTLE RUSH
---------------------------------------------------------------------------
local function hustleRush(S, player, state, aim)
	local c = cfg.HustleRush
	if not ready(S, player, state, "HustleRush", 3) then
		return
	end
	S.startCooldown(player, state, "HustleRush", c.Cooldown, 3)
	S.lock(state, c.Windup + c.Time + 0.15)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "HustleRush", Phase = "Brace", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		local to = Moves.safeStep(char, r, dir, c.Distance) or from
		S.fx("Ability", { Character = char, Act = ACT, Move = "HustleRush", Phase = "Charge", From = from, To = to, Direction = dir, Time = c.Time })
		local hitList = {}
		for k = 1, c.Steps do
			task.delay(c.Time * k / c.Steps, function()
				local ch, _, rr = alive(S, player)
				if ch ~= char or not rr then
					return
				end
				local a = from:Lerp(to, (k - 1) / c.Steps)
				local b = from:Lerp(to, k / c.Steps)
				ch:PivotTo(CFrame.lookAt(b, b + dir))
				rr.AssemblyLinearVelocity = Vector3.new()
				local mid = (a + b) / 2 + dir * 1.5
				for _, target in ipairs(S.Hitbox.inBox(ch, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 4), 8)) do
					if not hitList[target] then
						hitList[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						-- Bulldozed: thrown forward and off to the side of the line.
						local side = tr and Moves.flat(tr.Position - b) or dir
						local push = Moves.flat(dir * 2 + Vector3.new(-dir.Z, 0, dir.X) * (side:Dot(Vector3.new(-dir.Z, 0, dir.X)) >= 0 and 1 or -1))
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = push, Position = tr and tr.Position or mid, Source = "HustleRush" })
					end
				end
			end)
		end
	end)
end

function TheHustle.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		shrinkDown(S, player, state)
	elseif slot == 2 then
		pumpUp(S, player, state)
	elseif slot == 3 then
		hustleRush(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- THE HUSTLE (ultimate)
---------------------------------------------------------------------------
function TheHustle.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + u.Recover + 0.2)
	unshrink(S, character)
	character:SetAttribute("Armored", true)
	character:SetAttribute("HustleUltimate", true)
	setSize(character, u.Scale)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Swell", Windup = u.Windup, Scale = u.Scale, Radius = u.Radius })
	task.delay(u.Windup, function()
		if state.Life ~= life then
			return
		end
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		local ground = Moves.groundBelow(r.Position, { char })
		local launched = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = u.Knockback, Launch = u.Launch, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Unblockable = true, Source = "HustleSlam" }) then
				table.insert(launched, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Slam", Position = ground, Radius = u.Radius, Targets = launched })
	end)
	task.delay(u.Windup + u.Recover, function()
		if character.Parent then
			character:SetAttribute("HustleUltimate", nil)
			character:SetAttribute("Armored", nil)
			setSize(character, character:GetAttribute("HustlePumpToken") and cfg.PumpUp.Scale or 1)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Shrink" })
	end)
end

-- SHRINK DOWN's pop: his next landed hit while small puts him back to size
-- with a launching uppercut on whoever he hit.
local started = false
function TheHustle.Init(S)
	if started or not S.Adapter or not S.Adapter.on then
		return
	end
	started = true
	S.Adapter.on("Hit", function(attacker, target, _, info)
		if not attacker or not target or (info and info.Source == "HustlePop") then
			return
		end
		local character = attacker.Character
		if not character or (character:GetAttribute("HustleShrunkUntil") or 0) < now() then
			return
		end
		local c = cfg.ShrinkDown
		unshrink(S, character)
		local root = character:FindFirstChild("HumanoidRootPart")
		local tr = target:FindFirstChild("HumanoidRootPart")
		local dir = (root and tr) and Moves.flat(tr.Position - root.Position) or Vector3.new(0, 0, -1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "ShrinkDown", Phase = "Pop", Target = target })
		S.hit(attacker, target, { Damage = c.PopDamage, Stun = c.PopStun, Knockback = c.PopKnockback, Launch = c.PopLaunch, Direction = dir, Position = tr and tr.Position, Source = "HustlePop" })
	end)
end

function TheHustle.Cleanup(S, player, state)
	local character = state.Character
	if not character then
		return
	end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		S.Adapter.setMoveModifier(hum, "HustleShrink", nil)
	end
	for _, k in ipairs({ "HustleShrunkUntil", "HustleResistUntil", "HustleResist", "HustlePumpToken", "HustleDamageUntil", "HustleDamage", "HustleKnockback", "HustleUltimate", "Armored" }) do
		character:SetAttribute(k, nil)
	end
	if character:GetAttribute("HustleSize") then
		setSize(character, 1)
	end
end

return TheHustle
end
end
