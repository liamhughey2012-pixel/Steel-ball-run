--[[
	Ojiro_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Ojiro Sasame (Part 8): Born This Way, a motorcycle Stand on the wind that strikes whoever opens a door.
	Its other half is Ojiro_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.BornThisWay = {
	M1 = { -- WIND SLASH COMBO; the 4th knocks them back
		Interval = 0.25, ResetAfter = 1.1, EndLag = 0.8, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5, 7), HitboxForward = 3.8, MaxTargets = 3,
		Hits = {
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 3.6, Stun = 0.45, Knockback = 4 },
			{ Damage = 4, Stun = 0.45, Knockback = 5 },
			{ Damage = 8, Stun = 0.6, Knockback = 40, Launch = 8, ShockwaveRadius = 7, AoeRadius = 6.5 },
		},
	},
	RideBy = { -- 1: the motorcycle Stand runs down a line, knocking everyone up
		Cooldown = 9, Windup = 0.3, Range = 40, Speed = 95, Width = 6, Damage = 12, Stun = 0.8, Knockback = 20, Launch = 22,
	},
	OpenTrap = { -- 2: a door; the first enemy to walk into it gets run over (up to Max traps)
		Cooldown = 8, Ahead = 6, Max = 2, Life = 25, ArmTime = 0.6, Tick = 0.15, Radius = 4.5,
		Damage = 18, Stun = 1.2, Knockback = 36, Launch = 26,
	},
	Gale = { -- 3: a blast of wind in front: thrown back and slowed
		Cooldown = 11, Windup = 0.25, Range = 24, Cone = 75, Damage = 5, Stun = 0.4, Knockback = 55, Launch = 6,
		Slow = 0.6, SlowTime = 2.5,
	},
	Ultimate = { -- BORN THIS WAY RAMPAGE: a tornado ring of motorcycle wind that drags in and keeps hitting, then launches
		Windup = 0.6, Time = 3, Tick = 0.25, Radius = 18, TickDamage = 2.5, Pull = 14,
		FinalDamage = 14, FinalStun = 1.2, FinalKnockback = 30, FinalLaunch = 55,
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "ojiro" or __expect.Side ~= "server") then
		error("this is the code for Ojiro_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Ojiro_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: BornThisWay
-- ======================================================================
__modules["BornThisWay"] = function()
--[[
	BornThisWay  (ServerScriptService.SpinServer.TuskActs.BornThisWay)

	OJIRO SASAME (Part 8: JoJolion) and BORN THIS WAY, a Stand that rides a
	motorcycle on the wind and strikes whoever OPENS something. Registered
	as 46.
	  M1        WIND SLASH COMBO: cutting gusts; the 4th knocks them back
	  Ability 1 RIDE BY: Born This Way roars down a line on its motorcycle,
	            running over everyone in the way and knocking them up
	  Ability 2 OPEN TRAP: Ojiro sets a door down where he stands. The first
	            enemy to walk into it opens it, and Born This Way bursts out
	            on the bike and runs them down (up to two traps at once)
	  Ability 3 GALE: a blast of wind in front of him that throws enemies
	            back and slows them for a while
	  Ultimate  BORN THIS WAY RAMPAGE: the motorcycle circles him faster and
	            faster, a ring of tornado wind that drags everyone near in and
	            keeps hitting them, then launches them all sky-high
	Numbers: TuskConfig.BornThisWay. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local BornThisWay = {}
local cfg = TuskConfig.BornThisWay
local ACT = 46

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

function BornThisWay.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: RIDE BY
---------------------------------------------------------------------------
local function rideBy(S, player, state, aim)
	local c = cfg.RideBy
	if not ready(S, player, state, "RideBy", 1) then
		return
	end
	S.startCooldown(player, state, "RideBy", c.Cooldown, 1)
	S.lock(state, c.Windup + 0.3)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "RideBy", Phase = "Rev", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position - dir * 4
		S.fx("Ability", { Character = char, Act = ACT, Move = "RideBy", Phase = "Ride", From = from, Direction = dir, Range = c.Range, Time = c.Range / c.Speed })
		local hitList = {}
		local steps = 6
		for k = 1, steps do
			task.delay((c.Range / c.Speed) * k / steps, function()
				local a = from + dir * (c.Range * (k - 1) / steps)
				local b = from + dir * (c.Range * k / steps)
				local mid = (a + b) / 2
				for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, (b - a).Magnitude + 1), 8)) do
					if not hitList[target] then
						hitList[target] = true
						local tr = target:FindFirstChild("HumanoidRootPart")
						S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr and tr.Position or mid, Source = "BornRideBy" })
					end
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 2: OPEN TRAP (a door: open it and Born This Way comes out)
---------------------------------------------------------------------------
local traps = setmetatable({}, { __mode = "k" }) -- [state] = { trap... }

local function removeTrap(S, state, trap, why)
	trap.Gone = true
	local list = traps[state]
	if list then
		for i, t in ipairs(list) do
			if t == trap then
				table.remove(list, i)
				break
			end
		end
	end
	S.fx("Ability", { Character = trap.Character, Act = ACT, Move = "OpenTrap", Phase = why or "Fade", Id = trap.Id, Position = trap.Position })
end

local function openTrap(S, player, state, aim)
	local c = cfg.OpenTrap
	if not ready(S, player, state, "OpenTrap", 2) then
		return
	end
	S.startCooldown(player, state, "OpenTrap", c.Cooldown, 2)
	S.lock(state, 0.3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local at = (Moves.groundBelow and Moves.groundBelow(root.Position + dir * c.Ahead, { character })) or (root.Position - Vector3.new(0, 3, 0))
	if typeof(at) ~= "Vector3" then
		at = root.Position - Vector3.new(0, 3, 0)
	end
	traps[state] = traps[state] or {}
	local list = traps[state]
	if #list >= c.Max then
		removeTrap(S, state, list[1], "Fade")
	end
	local trap = { Id = tostring({}):sub(8), Position = at, Facing = dir, Character = character, Life = state.Life }
	table.insert(list, trap)
	S.fx("Ability", { Character = character, Act = ACT, Move = "OpenTrap", Phase = "Place", Id = trap.Id, Position = at, Facing = dir, Life = c.Life })
	local born = workspace:GetServerTimeNow()
	local function check()
		if trap.Gone then
			return
		end
		if state.Life ~= trap.Life or workspace:GetServerTimeNow() - born > c.Life then
			removeTrap(S, state, trap, "Fade")
			return
		end
		for _, target in ipairs(S.Hitbox.inRadius(character, at + Vector3.new(0, 3, 0), c.Radius, 4)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				-- They opened it: out comes Born This Way.
				removeTrap(S, state, trap, "Open")
				S.fx("Ability", { Character = character, Act = ACT, Move = "OpenTrap", Phase = "Burst", Position = at, Target = target, Direction = Moves.flat(tr.Position - at) })
				S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = Moves.flat(tr.Position - at), Position = tr.Position, Unblockable = true, Source = "BornOpenTrap" })
				return
			end
		end
		task.delay(c.Tick, check)
	end
	task.delay(c.ArmTime, check)
end

---------------------------------------------------------------------------
-- 3: GALE
---------------------------------------------------------------------------
local function gale(S, player, state, aim)
	local c = cfg.Gale
	if not ready(S, player, state, "Gale", 3) then
		return
	end
	S.startCooldown(player, state, "Gale", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Gale", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local cosLimit = math.cos(math.rad(c.Cone / 2))
		local hit = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Range, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			local hum = target:FindFirstChildOfClass("Humanoid")
			if tr then
				local f = Moves.flat(tr.Position - r.Position)
				if (tr.Position - r.Position).Magnitude < 3 or f:Dot(dir) >= cosLimit then
					if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = f, Position = tr.Position, Source = "BornGale" }) then
						table.insert(hit, target)
						if hum then
							local token = tostring({})
							target:SetAttribute("BornGaleToken", token)
							S.Adapter.setMoveModifier(hum, "BornGale", c.Slow)
							task.delay(c.SlowTime, function()
								if target.Parent and target:GetAttribute("BornGaleToken") == token then
									target:SetAttribute("BornGaleToken", nil)
									S.Adapter.setMoveModifier(hum, "BornGale", nil)
								end
							end)
						end
					end
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Gale", Phase = "Blast", From = r.Position, Direction = dir, Range = c.Range, Cone = c.Cone, Targets = hit })
	end)
end

function BornThisWay.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		rideBy(S, player, state, aim)
	elseif slot == 2 then
		openTrap(S, player, state, aim)
	elseif slot == 3 then
		gale(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- BORN THIS WAY RAMPAGE (ultimate)
---------------------------------------------------------------------------
function BornThisWay.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, u.Windup + u.Time + 0.3)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rampage", Windup = u.Windup, Time = u.Time, Radius = u.Radius })
	local ticks = math.floor(u.Time / u.Tick)
	for k = 1, ticks do
		task.delay(u.Windup + k * u.Tick, function()
			if state.Life ~= life then
				return
			end
			local char, _, r = alive(S, player)
			if not r then
				return
			end
			for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius, 12)) do
				local tr = target:FindFirstChild("HumanoidRootPart")
				if tr then
					-- Dragged in towards the eye of the wind.
					local toward = Moves.flat(r.Position - tr.Position)
					S.hit(player, target, { Damage = u.TickDamage, Stun = u.Tick + 0.15, Knockback = u.Pull, Direction = toward, Position = tr.Position, Source = "BornRampage" })
				end
			end
		end)
	end
	task.delay(u.Windup + u.Time, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		local char, _, r = alive(S, player)
		if not r then
			return
		end
		local launched = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, u.Radius + 3, 12)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = u.FinalKnockback, Launch = u.FinalLaunch, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Unblockable = true, Source = "BornRampageEnd" }) then
				table.insert(launched, target)
			end
		end
		S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Launch", Position = r.Position, Radius = u.Radius, Targets = launched })
	end)
end

function BornThisWay.Cleanup(S, player, state)
	local list = traps[state]
	if list then
		for i = #list, 1, -1 do
			removeTrap(S, state, list[i], "Fade")
		end
	end
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
	end
end

return BornThisWay
end

-- ======================================================================
-- MODULE: OjiroOutfit
-- ======================================================================
__modules["OjiroOutfit"] = function()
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

local OutfitVariants = __require("OutfitVariants")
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
end
end
