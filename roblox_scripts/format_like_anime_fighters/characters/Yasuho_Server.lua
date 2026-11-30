--[[
	Yasuho_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Yasuho Hirose (Part 8): Paisley Park guides the way: marks, signal jams, safe routes, a navigation chain strike.
	Its other half is Yasuho_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.PaisleyPark = {
	M1 = { -- PAISLEY COMBO: quick, precise strikes
		Interval = 0.23, ResetAfter = 1.1, EndLag = 0.75, Windup = 0.06,
		HitboxSize = Vector3.new(4.5, 5, 6.5), HitboxForward = 3.6, MaxTargets = 3,
		Hits = {
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.4, Stun = 0.45, Knockback = 3 },
			{ Damage = 3.8, Stun = 0.45, Knockback = 4 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 32, Launch = 10, ShockwaveRadius = 6, AoeRadius = 6 },
		},
	},
	Guidance = { -- 1: "THIS WAY!": mark the nearest enemy; your hits on them add Bonus x damage, and you run faster
		Cooldown = 12, MissCooldown = 3, Range = 60, Time = 8, Bonus = 0.35, Speed = 1.25,
	},
	SignalJam = { -- 2: a static burst round her: silences (no abilities) and scrambles their screen
		Cooldown = 14, Windup = 0.35, Radius = 16, Damage = 6, Stun = 0.6, Knockback = 10, Silence = 2.5, Blind = 3,
	},
	SafeRoute = { -- 3: three quick hops along the route it shows her; untouchable while hopping
		Cooldown = 10, Hops = 3, Distance = 9, Weave = 3, Gap = 0.14, IFramesAfter = 0.15,
	},
	Ultimate = { -- PAISLEY PARK NAVIGATION: a guided chain strike through everyone in range, then a stun
		Range = 40, MaxTargets = 6, Windup = 0.8, Gap = 0.32, Damage = 12, FinalDamage = 8, FinalStun = 1.6,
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "yasuho" or __expect.Side ~= "server") then
		error("this is the code for Yasuho_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Yasuho_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: PaisleyPark
-- ======================================================================
__modules["PaisleyPark"] = function()
--[[
	PaisleyPark  (ServerScriptService.SpinServer.TuskActs.PaisleyPark)

	YASUHO HIROSE (Part 8: JoJolion) and PAISLEY PARK, the Stand that guides
	people the right way and slips through phones and machines. Registered
	as 45.
	  M1        PAISLEY COMBO: quick, precise strikes
	  Ability 1 GUIDANCE ("THIS WAY!"): Paisley Park marks the nearest enemy
	            with glowing guide arrows. Every hit Yasuho lands on them adds
	            bonus damage, and she runs faster while it lasts
	  Ability 2 SIGNAL JAM: it dives into the electronics round her; a burst
	            of static silences everyone near (no abilities) and scrambles
	            their screen for a moment
	  Ability 3 SAFE ROUTE: she follows the route it shows her: three quick
	            hops in the direction she's aiming, untouchable while hopping
	  Ultimate  PAISLEY PARK NAVIGATION: it maps the whole area. A guide line
	            runs to every enemy in range, and she goes down the route,
	            appearing beside each one in turn and striking them; at the
	            end of the route all of them are stunned
	Numbers: TuskConfig.PaisleyPark. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local PaisleyPark = {}
local cfg = TuskConfig.PaisleyPark
local ACT = 45

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function idOf(player)
	return typeof(player) == "Instance" and player.UserId or (player and player.UserId) or 0
end

function PaisleyPark.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: GUIDANCE
---------------------------------------------------------------------------
local function guidance(S, player, state, aim)
	local c = cfg.Guidance
	if not ready(S, player, state, "Guidance", 1) then
		return
	end
	local character, humanoid, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, 360, S.aim(aim, root))
	if not target then
		S.startCooldown(player, state, "Guidance", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Guidance", Phase = "Miss" })
		return
	end
	S.startCooldown(player, state, "Guidance", c.Cooldown, 1)
	S.lock(state, 0.25)
	local untilT = now() + c.Time
	target:SetAttribute("PaisleyMarkBy", idOf(player))
	target:SetAttribute("PaisleyMarkUntil", untilT)
	local token = tostring({})
	character:SetAttribute("PaisleyGuideToken", token)
	S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", c.Speed)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Guidance", Phase = "Mark", Target = target, Time = c.Time })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("PaisleyGuideToken") == token then
			character:SetAttribute("PaisleyGuideToken", nil)
			S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", nil)
		end
		if target.Parent and target:GetAttribute("PaisleyMarkUntil") == untilT then
			target:SetAttribute("PaisleyMarkBy", nil)
			target:SetAttribute("PaisleyMarkUntil", nil)
		end
	end)
end

---------------------------------------------------------------------------
-- 2: SIGNAL JAM
---------------------------------------------------------------------------
local function signalJam(S, player, state)
	local c = cfg.SignalJam
	if not ready(S, player, state, "SignalJam", 2) then
		return
	end
	S.startCooldown(player, state, "SignalJam", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.25)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "SignalJam", Phase = "Dive", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local jammed = {}
		for _, target in ipairs(S.Hitbox.inRadius(char, r.Position, c.Radius, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = Moves.flat(tr.Position - r.Position), Position = tr.Position, Source = "PaisleyJam" }) then
				local t = now()
				if (target:GetAttribute("SilencedUntil") or 0) < t + c.Silence then
					target:SetAttribute("SilencedUntil", t + c.Silence)
				end
				target:SetAttribute("BlindUntil", t + c.Blind)
				table.insert(jammed, target)
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "SignalJam", Phase = "Burst", Position = r.Position, Radius = c.Radius, Targets = jammed })
	end)
end

---------------------------------------------------------------------------
-- 3: SAFE ROUTE
---------------------------------------------------------------------------
local function safeRoute(S, player, state, aim)
	local c = cfg.SafeRoute
	if not S.cooldownReady(player, state, "SafeRoute", 3) or state.Charging then
		return
	end
	S.startCooldown(player, state, "SafeRoute", c.Cooldown, 3)
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local iframes = S.Adapter.Settings.IFrameAttribute
	local token = tostring({})
	character:SetAttribute("PaisleyRouteToken", token)
	character:SetAttribute(iframes, true)
	S.lock(state, c.Hops * c.Gap + 0.1)
	-- The route: where each hop lands (it stops at walls).
	local points = {}
	local from = root.Position
	for k = 1, c.Hops do
		local side = (k % 2 == 0) and 1 or -1
		local step = (dir * c.Distance + Vector3.new(-dir.Z, 0, dir.X) * side * c.Weave)
		local to = Moves.safeStep(character, { Position = from }, step.Unit, step.Magnitude) or from
		table.insert(points, to)
		from = to
	end
	S.fx("Ability", { Character = character, Act = ACT, Move = "SafeRoute", Phase = "Route", Points = points, Gap = c.Gap })
	for k, p in ipairs(points) do
		task.delay(k * c.Gap, function()
			local char, _, r = alive(S, player)
			if char ~= character or not r then
				return
			end
			char:PivotTo(CFrame.lookAt(p, p + dir))
			r.AssemblyLinearVelocity = Vector3.new()
		end)
	end
	task.delay(c.Hops * c.Gap + c.IFramesAfter, function()
		if character.Parent and character:GetAttribute("PaisleyRouteToken") == token then
			character:SetAttribute("PaisleyRouteToken", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function PaisleyPark.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		guidance(S, player, state, aim)
	elseif slot == 2 then
		signalJam(S, player, state)
	elseif slot == 3 then
		safeRoute(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- PAISLEY PARK NAVIGATION (ultimate)
---------------------------------------------------------------------------
function PaisleyPark.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local route = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, u.Range, u.MaxTargets)) do
		if target:FindFirstChild("HumanoidRootPart") then
			table.insert(route, target)
		end
	end
	if #route == 0 then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	-- Nearest first, so the route makes sense.
	local dist = {}
	for _, target in ipairs(route) do
		dist[target] = (target:FindFirstChild("HumanoidRootPart").Position - root.Position).Magnitude
	end
	table.sort(route, function(a, b)
		return dist[a] < dist[b]
	end)
	local life = state.Life
	local total = u.Windup + #route * u.Gap + 0.4
	S.lock(state, total)
	local iframes = S.Adapter.Settings.IFrameAttribute
	character:SetAttribute("Armored", true)
	character:SetAttribute(iframes, true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Map", Targets = route, Windup = u.Windup, Gap = u.Gap })
	for k, target in ipairs(route) do
		task.delay(u.Windup + (k - 1) * u.Gap, function()
			if state.Life ~= life then
				return
			end
			local char, _, r = alive(S, player)
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if not char or not r or not tr then
				return
			end
			local look = Moves.flat(tr.CFrame.LookVector)
			local spot = tr.Position - look * 3
			char:PivotTo(CFrame.lookAt(spot, Vector3.new(tr.Position.X, spot.Y, tr.Position.Z)))
			S.hit(player, target, { Damage = u.Damage, Stun = u.Gap + 0.3, Knockback = 6, Direction = look, Position = tr.Position, Unblockable = true, Source = "PaisleyNavigation" })
			S.fx("Ultimate", { Character = char, Act = ACT, Phase = "Strike", Target = target, Index = k, Count = #route })
		end)
	end
	task.delay(total - 0.3, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
			character:SetAttribute(iframes, nil)
		end
		if state.Life ~= life then
			return
		end
		S.finishUltimate(player, state)
		for _, target in ipairs(route) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr then
				S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = 20, Launch = 10, Direction = Vector3.new(0, 1, 0), Position = tr.Position, Unblockable = true, Source = "PaisleyArrival" })
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Arrive", Targets = route })
	end)
end

function PaisleyPark.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("PaisleyRouteToken") then
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
		character:SetAttribute("PaisleyRouteToken", nil)
		character:SetAttribute("PaisleyGuideToken", nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			S.Adapter.setMoveModifier(humanoid, "PaisleyGuide", nil)
		end
	end
end

-- GUIDANCE's bonus: Yasuho's hits on whoever Paisley Park marked hit harder.
local started = false
function PaisleyPark.Init(S)
	if started or not S.Adapter or not S.Adapter.on then
		return
	end
	started = true
	S.Adapter.on("Hit", function(attacker, target, damage, info)
		if not attacker or not target or (info and info.Source == "PaisleyBonus") then
			return
		end
		if target:GetAttribute("PaisleyMarkBy") ~= idOf(attacker) or (target:GetAttribute("PaisleyMarkUntil") or 0) < now() then
			return
		end
		local bonus = (damage or 0) * (cfg.Guidance.Bonus or 0.35)
		if bonus > 0 then
			S.hit(attacker, target, { Damage = bonus, Stun = 0, Knockback = 0, Position = info and info.Position, Source = "PaisleyBonus" })
		end
	end)
end

return PaisleyPark
end

-- ======================================================================
-- MODULE: YasuhoOutfit
-- ======================================================================
__modules["YasuhoOutfit"] = function()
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

local OutfitVariants = __require("OutfitVariants")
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
end
end
