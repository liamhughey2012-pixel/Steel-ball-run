--[[
	Jolyne_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Jolyne Cujoh (Part 6): Stone Free.
	Its other half is Jolyne_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Jolyne = {
	M1 = { -- STONE FREE COMBO: ORA punches; the 4th is a string lash that reaches further and launches
		Interval = 0.26, ResetAfter = 1.1, EndLag = 0.85, Windup = 0.07,
		HitboxSize = Vector3.new(5.5, 5.5, 8), HitboxForward = 4.4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 4 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 6 },
			{ Damage = 8, Stun = 0.6, Knockback = 44, Launch = 14, ShockwaveRadius = 6, AoeRadius = 7 },
		},
	},
	Lasso = { -- 1: STRING LASSO: hooks the first enemy in line and yanks them in (then a punch); hits a wall: pulls HER there
		Cooldown = 9, MissCooldown = 3, ZipCooldown = 5, Windup = 0.2,
		Range = 38, Width = 4,
		Damage = 4, Stun = 1.0,
		PullTime = 0.4, StopDistance = 4,
		PunchDamage = 8, PunchStun = 0.7, PunchKnockback = 22,
		MinZip = 8, ZipTime = 0.35,
	},
	Web = { -- 2: STRING WEB: a web on the ground in front; anyone in it is stopped once, then slowed and cut
		Cooldown = 15, Windup = 0.3,
		Forward = 9, Radius = 9, Time = 5, TickEvery = 0.5,
		CatchDamage = 6, CatchStun = 1.2, TickDamage = 1.2, Slow = 0.45,
	},
	Unravel = { -- 3: UNRAVEL: string-form dash; untouchable; everyone passed through is bound and hurt
		Cooldown = 10, Distance = 26, Time = 0.35, ExtraIFrames = 0.15,
		Width = 5, Damage = 9, Stun = 1.3, Knockback = 6,
	},
	Ultimate = { -- ORA ORA STRING RUSH: bind the nearest enemy in front, reel them in, a rush of punches, a final ORA
		Windup = 0.5, Range = 40, Cone = 120,
		BindDamage = 4, PullTime = 0.45, StopDistance = 3.5,
		Hits = 12, HitEvery = 0.11, HitDamage = 2.2,
		FinalDamage = 16, FinalStun = 1.2, FinalKnockback = 60, FinalLaunch = 24,
	},
	CorpseCage = { Radius = 16, Damage = 8, Stun = 1.4 }, -- corpse move STRING CAGE: a cage of string round her binds everyone near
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "jolyne" or __expect.Side ~= "server") then
		error("this is the code for Jolyne_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Jolyne_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: Jolyne
-- ======================================================================
__modules["Jolyne"] = function()
--[[
	Jolyne  (ServerScriptService.SpinServer.TuskActs.Jolyne)

	Jolyne Cujoh (Part 6, Stone Ocean): STONE FREE. Registered as "Act" 34.
	Stone Free unravels her body into string: it can stretch, bind, catch,
	and come back together.
	  M1        STONE FREE COMBO: ORA punches; the 4th is a string lash
	            that reaches further and launches
	  Ability 1 STRING LASSO: a line of string shoots forward. It hooks the
	            first enemy on it and yanks them to her (then a punch); if
	            it hits a wall instead, it pulls HER to the wall
	  Ability 2 STRING WEB: a web of string spreads across the ground in
	            front of her for a few seconds. Anyone in it is caught
	            (stopped for a moment the first time), slowed and cut
	  Ability 3 UNRAVEL: she comes apart into string and whips forward:
	            nothing can touch her while she's string, and everyone she
	            passes through is bound up and hurt
	  Ultimate  ORA ORA STRING RUSH: strings bind the nearest enemy and
	            reel them in; Stone Free beats them with a rush of punches,
	            then one last ORA sends them flying
	Numbers: TuskConfig.Jolyne. All damage goes through S.hit.
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local Jolyne = {}
local cfg = TuskConfig.Jolyne
local ACT = 34

local function alive(S, player)
	return S.Adapter.getAlive(player)
end

local function now()
	return workspace:GetServerTimeNow()
end

local function aliveModel(model)
	local h = model and model.Parent and model:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function ready(S, player, state, name, slot)
	return not S.isBusy(state) and not state.Charging and S.cooldownReady(player, state, name, slot)
end

-- Slowed for a while (only the latest call ends it).
local function slow(S, target, key, multiplier, seconds)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	S.Adapter.setMoveModifier(humanoid, key, multiplier)
	local token = tostring({})
	target:SetAttribute(key .. "Token", token)
	task.delay(seconds, function()
		if humanoid.Parent and target:GetAttribute(key .. "Token") == token then
			S.Adapter.setMoveModifier(humanoid, key, nil)
			target:SetAttribute(key .. "Token", nil)
		end
	end)
end

-- Drag `target` to just in front of `root` over `time` seconds.
local function reel(S, player, target, time, stopDistance, onDone)
	local tr = target:FindFirstChild("HumanoidRootPart")
	if not tr then
		return
	end
	local start = tr.Position
	local steps = 7
	for k = 1, steps do
		task.delay(time * k / steps, function()
			local _, _, rr = alive(S, player)
			if not rr or not target.Parent or not tr.Parent or tr.Anchored then
				return
			end
			local stopAt = rr.Position + Moves.flat(rr.CFrame.LookVector) * stopDistance
			local p = start:Lerp(Vector3.new(stopAt.X, start.Y, stopAt.Z), k / steps)
			target:PivotTo(CFrame.lookAt(p, Vector3.new(rr.Position.X, p.Y, rr.Position.Z)))
			tr.AssemblyLinearVelocity = Vector3.new()
			if k == steps and onDone then
				onDone(tr)
			end
		end)
	end
end

function Jolyne.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: STRING LASSO (hook an enemy and yank them in, or zip to a wall)
---------------------------------------------------------------------------
local function stringLasso(S, player, state, aim)
	local c = cfg.Lasso
	if not ready(S, player, state, "Lasso", 1) then
		return
	end
	local character = alive(S, player)
	local life = state.Life
	S.lock(state, c.Windup + c.PullTime + 0.2)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Lasso", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local from = r.Position
		-- Where the string stops (a wall, not a person).
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local wall = workspace:Raycast(from, dir * c.Range, params)
		local reach = c.Range
		local wallHit = nil
		if wall and not (wall.Instance.Parent and wall.Instance.Parent:FindFirstChildOfClass("Humanoid")) then
			reach = (wall.Position - from).Magnitude
			wallHit = wall.Position
		end
		-- The first enemy along the line.
		local mid = from + dir * (reach / 2)
		local best, bestD, bestRoot
		for _, target in ipairs(S.Hitbox.inBox(char, CFrame.lookAt(mid, mid + dir), Vector3.new(c.Width, 6, reach), 8)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local d = (tr.Position - from):Dot(dir)
				if d > 0 and (not bestD or d < bestD) then
					best, bestD, bestRoot = target, d, tr
				end
			end
		end
		if best and S.hit(player, best, { Damage = c.Damage, Stun = c.Stun, Knockback = 0, Direction = -dir, Position = bestRoot.Position, Source = "JolyneLasso" }) then
			S.startCooldown(player, state, "Lasso", c.Cooldown, 1)
			S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Hook", Target = best, From = from, PullTime = c.PullTime })
			reel(S, player, best, c.PullTime, c.StopDistance, function(tr)
				local _, _, rr = alive(S, player)
				if not rr or not aliveModel(best) then
					return
				end
				S.hit(player, best, { Damage = c.PunchDamage, Stun = c.PunchStun, Knockback = c.PunchKnockback, Direction = Moves.flat(rr.CFrame.LookVector), Position = tr.Position, Source = "JolyneOra" })
				S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Ora", Target = best })
			end)
			return
		end
		if wallHit and reach > c.MinZip then
			-- Pull herself to the wall.
			S.startCooldown(player, state, "Lasso", c.ZipCooldown, 1)
			local to = Moves.safeStep(char, r, dir, reach - 1) or nil
			S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Zip", From = from, To = wallHit, Time = c.ZipTime })
			if to then
				local steps = 6
				for k = 1, steps do
					task.delay(c.ZipTime * k / steps, function()
						local c2, _, rr = alive(S, player)
						if not rr or state.Life ~= life then
							return
						end
						local p = from:Lerp(to, k / steps)
						c2:PivotTo(CFrame.lookAt(p, p + dir))
						rr.AssemblyLinearVelocity = Vector3.new()
					end)
				end
			end
			return
		end
		S.startCooldown(player, state, "Lasso", c.MissCooldown, 1)
		S.fx("Ability", { Character = char, Act = ACT, Move = "Lasso", Phase = "Miss", From = from, To = from + dir * reach })
	end)
end

---------------------------------------------------------------------------
-- 2: STRING WEB (a snare on the ground)
---------------------------------------------------------------------------
local webs = {} -- [player] = token (one web at a time)

local function stringWeb(S, player, state, aim)
	local c = cfg.Web
	if not ready(S, player, state, "Web", 2) then
		return
	end
	S.startCooldown(player, state, "Web", c.Cooldown, 2)
	S.lock(state, c.Windup + 0.2)
	local character = alive(S, player)
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Web", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if not S.stillValid(player, state, life) then
			return
		end
		local char, _, r = alive(S, player)
		local dir = Moves.flat(S.aim(aim, r))
		local center = Moves.groundBelow(r.Position + dir * c.Forward, { char })
		local token = {}
		webs[player] = token
		S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Spread", Position = center, Radius = c.Radius, Time = c.Time, Direction = dir })
		local caught = {} -- [target] = true once they've been stopped
		local ticks = math.floor(c.Time / c.TickEvery)
		for k = 1, ticks do
			task.delay(k * c.TickEvery, function()
				if webs[player] ~= token then
					return
				end
				for _, target in ipairs(S.Hitbox.inRadius(char, center + Vector3.new(0, 2.5, 0), c.Radius, 10)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and aliveModel(target) then
						local first = not caught[target]
						caught[target] = true
						if S.hit(player, target, { Damage = first and c.CatchDamage or c.TickDamage, Stun = first and c.CatchStun or 0.05, Knockback = 0, Position = tr.Position, Source = "JolyneWeb" }) then
							slow(S, target, "StoneFreeWeb", c.Slow, c.TickEvery + 0.3)
							if first then
								S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Catch", Target = target, Position = center })
							end
						end
					end
				end
				if k == ticks then
					webs[player] = nil
					S.fx("Ability", { Character = char, Act = ACT, Move = "Web", Phase = "Fade", Position = center })
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: UNRAVEL (string-form dash; binds everyone she passes through)
---------------------------------------------------------------------------
local function unravel(S, player, state, aim)
	local c = cfg.Unravel
	if not ready(S, player, state, "Unravel", 3) then
		return
	end
	local character, _, root = alive(S, player)
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position
	local to = Moves.safeStep(character, root, dir, c.Distance)
	if not to then
		S.tell(player, "Denied", { Reason = "Blocked" })
		return
	end
	S.startCooldown(player, state, "Unravel", c.Cooldown, 3)
	S.lock(state, c.Time + 0.15)
	local life = state.Life
	local iframes = S.Adapter.Settings.IFrameAttribute
	local untilT = now() + c.Time + c.ExtraIFrames
	character:SetAttribute("StringFormUntil", untilT)
	character:SetAttribute(iframes, true)
	S.fx("Ability", { Character = character, Act = ACT, Move = "Unravel", Phase = "Unravel", From = from, To = to, Time = c.Time })
	local steps = 6
	for k = 1, steps do
		task.delay(c.Time * k / steps, function()
			local c2, _, rr = alive(S, player)
			if not rr or state.Life ~= life then
				return
			end
			local p = from:Lerp(to, k / steps)
			c2:PivotTo(CFrame.lookAt(p, p + dir))
			rr.AssemblyLinearVelocity = Vector3.new()
		end)
	end
	task.delay(c.Time, function()
		if state.Life ~= life then
			return
		end
		local char = alive(S, player)
		if not char then
			return
		end
		-- Everyone near the line she whipped along is bound.
		local hit = {}
		local len = (to - from).Magnitude
		for _, target in ipairs(S.Hitbox.inRadius(char, (from + to) / 2, len / 2 + c.Width, 10)) do
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				local along = math.clamp((tr.Position - from):Dot(dir), 0, len)
				if (tr.Position - (from + dir * along)).Magnitude <= c.Width and S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Direction = dir, Position = tr.Position, Source = "JolyneUnravel" }) then
					table.insert(hit, target)
				end
			end
		end
		S.fx("Ability", { Character = char, Act = ACT, Move = "Unravel", Phase = "Reform", Position = to, Targets = hit, Stun = c.Stun })
	end)
	task.delay(c.Time + c.ExtraIFrames, function()
		if character.Parent and character:GetAttribute("StringFormUntil") == untilT then
			character:SetAttribute("StringFormUntil", nil)
			character:SetAttribute(iframes, nil)
		end
	end)
end

function Jolyne.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		stringLasso(S, player, state, aim)
	elseif slot == 2 then
		stringWeb(S, player, state, aim)
	elseif slot == 3 then
		unravel(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- ORA ORA STRING RUSH (ultimate)
---------------------------------------------------------------------------
function Jolyne.Ultimate(S, player, state, aim)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, u.Range, u.Cone, Moves.flat(S.aim(aim, root)))
	if not target then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	local total = u.Windup + u.PullTime + u.Hits * u.HitEvery + 0.5
	S.lock(state, total)
	character:SetAttribute("Armored", true)
	task.delay(total, function()
		if character.Parent and state.Life == life then
			character:SetAttribute("Armored", nil)
		end
	end)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Bind", Target = target, Windup = u.Windup, PullTime = u.PullTime })
	task.delay(u.Windup, function()
		if state.Life ~= life or not alive(S, player) or not aliveModel(target) then
			if character.Parent then
				character:SetAttribute("Armored", nil)
			end
			return
		end
		S.finishUltimate(player, state)
		local tr = target:FindFirstChild("HumanoidRootPart")
		S.hit(player, target, { Damage = u.BindDamage, Stun = u.PullTime + u.Hits * u.HitEvery + 0.2, Knockback = 0, Direction = Vector3.new(0, 0, 0), Position = tr and tr.Position or root.Position, Source = "JolyneBind", Unblockable = true })
		reel(S, player, target, u.PullTime, u.StopDistance, function()
			S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rush", Target = target, Time = u.Hits * u.HitEvery })
			for k = 1, u.Hits do
				task.delay(k * u.HitEvery, function()
					if state.Life ~= life or not aliveModel(target) then
						return
					end
					local _, _, rr = alive(S, player)
					local t2 = target:FindFirstChild("HumanoidRootPart")
					if not rr or not t2 then
						return
					end
					local dir = Moves.flat(t2.Position - rr.Position)
					if k < u.Hits then
						S.hit(player, target, { Damage = u.HitDamage, Stun = 0.4, Knockback = 0, Direction = dir, Position = t2.Position, Source = "JolyneRush", Unblockable = true })
					else
						S.hit(player, target, { Damage = u.FinalDamage, Stun = u.FinalStun, Knockback = u.FinalKnockback, Launch = u.FinalLaunch, Direction = dir, Position = t2.Position, Source = "JolyneRushFinal", Unblockable = true })
						S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Final", Target = target, Direction = dir })
					end
				end)
			end
			task.delay(u.Hits * u.HitEvery + 0.1, function()
				if character.Parent then
					character:SetAttribute("Armored", nil)
				end
			end)
		end)
	end)
end

function Jolyne.Cleanup(S, player, state)
	webs[player] = nil
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		if character:GetAttribute("StringFormUntil") then
			character:SetAttribute("StringFormUntil", nil)
			character:SetAttribute(S.Adapter.Settings.IFrameAttribute, nil)
		end
	end
end

function Jolyne.Init(S) end

return Jolyne
end

-- ======================================================================
-- MODULE: JolyneOutfit
-- ======================================================================
__modules["JolyneOutfit"] = function()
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

local OutfitVariants = __require("OutfitVariants")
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
end
end
