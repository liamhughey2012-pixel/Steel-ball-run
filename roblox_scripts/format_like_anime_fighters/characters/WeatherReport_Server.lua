--[[
	WeatherReport_Server  (ModuleScript)
	PUT IT IN: ServerScriptService > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Weather Report (Part 6): Weather Report.
	Its other half is WeatherReport_Client in ReplicatedStorage > SpinCharacters.
	Loaded by Spin_Server: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.WeatherReport = {
	M1 = { -- WEATHER REPORT COMBO: punches on gusts of wind; the 4th is a GUST that blasts them away
		Interval = 0.28, ResetAfter = 1.1, EndLag = 0.9, Windup = 0.08,
		HitboxSize = Vector3.new(6, 6, 7.5), HitboxForward = 4, MaxTargets = 3,
		Hits = {
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 3.8, Stun = 0.5, Knockback = 5 },
			{ Damage = 4.2, Stun = 0.5, Knockback = 7 },
			{ Damage = 7.5, Stun = 0.6, Knockback = 58, Launch = 12, ShockwaveRadius = 7, AoeRadius = 7.5 },
		},
	},
	Lightning = { -- 1: LIGHTNING: a bolt from a thundercloud onto the nearest enemy in front; in the rain x1.5 and it jumps
		Cooldown = 10, MissCooldown = 3, Windup = 0.45,
		Range = 45, Cone = 80,
		Damage = 12, Stun = 1.0, Knockback = 10,
		RainMultiplier = 1.5, ChainRange = 14, ChainDamage = 9,
	},
	CloudSuit = { -- 2: CLOUD SUIT: every hit on him does only this much for a few seconds
		Cooldown = 16, Time = 5, Resist = 0.55,
	},
	Cyclone = { -- 3: CYCLONE: a whirlwind tears forward along the ground; anyone it reaches is lifted and thrown
		Cooldown = 11, Windup = 0.25,
		Distance = 32, Time = 1.1, Radius = 5.5,
		Damage = 9, Stun = 0.9, Knockback = 26, Launch = 30,
	},
	Ultimate = { -- HEAVY WEATHER: a rainbow; everyone near who sees it turns slowly into a snail (slowed and hurting); the rain comes
		Windup = 1.0, Radius = 55,
		Damage = 6, Stun = 0.8,
		Time = 6, Slow = 0.35, TickEvery = 0.5, TickDamage = 2,
		RainTime = 25,
	},
	CorpseStorm = { Radius = 20, Damage = 9, Stun = 1.0 }, -- corpse move THUNDERSTORM: lightning strikes everyone within 20 studs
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "weatherreport" or __expect.Side ~= "server") then
		error("this is the code for WeatherReport_Server, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to WeatherReport_Server and put it in ServerScriptService > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: WeatherReport
-- ======================================================================
__modules["WeatherReport"] = function()
--[[
	WeatherReport  (ServerScriptService.SpinServer.TuskActs.WeatherReport)

	Weather Report (Part 6, Stone Ocean): the Stand WEATHER REPORT.
	Registered as "Act" 35. It controls the weather round him.
	  M1        WEATHER REPORT COMBO: punches carried on gusts of wind; the
	            4th is a GUST that blasts them away
	  Ability 1 LIGHTNING: a thundercloud forms over the nearest enemy in
	            front and a bolt comes down on them. While it's RAINING
	            (the server's rain, or his ultimate's) it hits harder and
	            jumps to one more enemy nearby
	  Ability 2 CLOUD SUIT: he wraps himself in cloud for a few seconds:
	            every hit on him lands much softer
	  Ability 3 CYCLONE: a whirlwind tears forward along the ground; anyone
	            it reaches is lifted, spun and thrown
	  Ultimate  HEAVY WEATHER: a rainbow spreads across the sky and the rain
	            comes. Everyone near who sees it starts turning into a SNAIL:
	            crawling slowly and hurting for a while
	Numbers: TuskConfig.WeatherReport. All damage goes through S.hit.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Moves = __require("TuskMoves")

local WeatherReport = {}
local cfg = TuskConfig.WeatherReport
local ACT = 35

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

local function raining()
	return ReplicatedStorage:GetAttribute("SpinRaining") == true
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

function WeatherReport.M1(S, player, state, aim)
	Moves.m1(S, player, state, aim, cfg.M1, ACT)
end

---------------------------------------------------------------------------
-- 1: LIGHTNING (stronger in the rain, and it jumps)
---------------------------------------------------------------------------
local function lightning(S, player, state, aim)
	local c = cfg.Lightning
	if not ready(S, player, state, "Lightning", 1) then
		return
	end
	local character, _, root = alive(S, player)
	local target = Moves.findTarget(S, character, root, c.Range, c.Cone, Moves.flat(S.aim(aim, root)))
	if not target then
		S.startCooldown(player, state, "Lightning", c.MissCooldown, 1)
		S.fx("Ability", { Character = character, Act = ACT, Move = "Lightning", Phase = "Miss", Position = (root.CFrame * CFrame.new(0, 0, -12)).Position })
		return
	end
	S.startCooldown(player, state, "Lightning", c.Cooldown, 1)
	S.lock(state, 0.3)
	local wet = raining()
	local life = state.Life
	S.fx("Ability", { Character = character, Act = ACT, Move = "Lightning", Phase = "Cloud", Target = target, Windup = c.Windup, Rain = wet })
	task.delay(c.Windup, function()
		if state.Life ~= life or not aliveModel(target) then
			return
		end
		local mult = wet and c.RainMultiplier or 1
		local tr = target:FindFirstChild("HumanoidRootPart")
		if not tr then
			return
		end
		local struck = { target }
		S.hit(player, target, { Damage = c.Damage * mult, Stun = c.Stun, Knockback = c.Knockback, Launch = 4, Direction = Moves.flat(tr.Position - root.Position), Position = tr.Position, Source = "WeatherLightning" })
		-- In the rain it jumps to the nearest other enemy.
		local chained
		if wet then
			local char = alive(S, player)
			local best, bestD
			for _, other in ipairs(S.Hitbox.inRadius(char, tr.Position, c.ChainRange, 8)) do
				local orr = other:FindFirstChild("HumanoidRootPart")
				if other ~= target and orr and aliveModel(other) then
					local d = (orr.Position - tr.Position).Magnitude
					if not bestD or d < bestD then
						best, bestD = other, d
					end
				end
			end
			if best then
				local orr = best:FindFirstChild("HumanoidRootPart")
				if S.hit(player, best, { Damage = c.ChainDamage, Stun = c.Stun, Knockback = c.Knockback * 0.5, Direction = Moves.flat(orr.Position - tr.Position), Position = orr.Position, Source = "WeatherLightning" }) then
					chained = best
					table.insert(struck, best)
				end
			end
		end
		S.fx("Ability", { Character = alive(S, player), Act = ACT, Move = "Lightning", Phase = "Strike", Target = target, Chain = chained, Rain = wet })
	end)
end

---------------------------------------------------------------------------
-- 2: CLOUD SUIT (hits on him land softer)
---------------------------------------------------------------------------
local function cloudSuit(S, player, state)
	local c = cfg.CloudSuit
	if not ready(S, player, state, "CloudSuit", 2) then
		return
	end
	S.startCooldown(player, state, "CloudSuit", c.Cooldown, 2)
	S.lock(state, 0.2)
	local character = alive(S, player)
	local untilT = now() + c.Time
	character:SetAttribute("CloudSuitUntil", untilT)
	character:SetAttribute("CloudSuitResist", c.Resist)
	S.fx("Ability", { Character = character, Act = ACT, Move = "CloudSuit", Phase = "On", Time = c.Time })
	task.delay(c.Time, function()
		if character.Parent and character:GetAttribute("CloudSuitUntil") == untilT then
			character:SetAttribute("CloudSuitUntil", nil)
			character:SetAttribute("CloudSuitResist", nil)
		end
	end)
end

---------------------------------------------------------------------------
-- 3: CYCLONE (a whirlwind along the ground)
---------------------------------------------------------------------------
local function cyclone(S, player, state, aim)
	local c = cfg.Cyclone
	if not ready(S, player, state, "Cyclone", 3) then
		return
	end
	S.startCooldown(player, state, "Cyclone", c.Cooldown, 3)
	S.lock(state, c.Windup + 0.2)
	local character, _, root = alive(S, player)
	local life = state.Life
	local dir = Moves.flat(S.aim(aim, root))
	local from = root.Position + dir * 3
	S.fx("Ability", { Character = character, Act = ACT, Move = "Cyclone", Phase = "Wind", Windup = c.Windup })
	task.delay(c.Windup, function()
		if state.Life ~= life then
			return
		end
		S.fx("Ability", { Character = character, Act = ACT, Move = "Cyclone", Phase = "Go", From = from, Direction = dir, Distance = c.Distance, Time = c.Time, Radius = c.Radius })
		local caught = {}
		local steps = 8
		for k = 1, steps do
			task.delay(c.Time * k / steps, function()
				local char = alive(S, player)
				if not char or state.Life ~= life then
					return
				end
				local at = from + dir * (c.Distance * k / steps)
				for _, target in ipairs(S.Hitbox.inRadius(char, at, c.Radius, 8)) do
					local tr = target:FindFirstChild("HumanoidRootPart")
					if tr and not caught[target] then
						caught[target] = true
						if S.hit(player, target, { Damage = c.Damage, Stun = c.Stun, Knockback = c.Knockback, Launch = c.Launch, Direction = dir, Position = tr.Position, Source = "WeatherCyclone" }) then
							S.fx("Ability", { Act = ACT, Move = "Cyclone", Phase = "Lift", Target = target })
						end
					end
				end
			end)
		end
	end)
end

function WeatherReport.Ability(S, player, state, slot, phase, aim)
	if phase ~= "Press" then
		return
	end
	if slot == 1 then
		lightning(S, player, state, aim)
	elseif slot == 2 then
		cloudSuit(S, player, state)
	elseif slot == 3 then
		cyclone(S, player, state, aim)
	end
end

---------------------------------------------------------------------------
-- HEAVY WEATHER (ultimate): the rainbow; everyone near turns into snails
---------------------------------------------------------------------------
local rainToken -- the rain his ultimate started (so it only ends its own)

function WeatherReport.Ultimate(S, player, state)
	local u = cfg.Ultimate
	if S.isBusy(state) or state.Charging then
		return
	end
	local character, _, root = alive(S, player)
	local targets = {}
	for _, target in ipairs(S.Hitbox.inRadius(character, root.Position, u.Radius, 20)) do
		local tr = target:FindFirstChild("HumanoidRootPart")
		if tr and aliveModel(target) and S.Hitbox.lineOfSight(root.Position + Vector3.new(0, 3, 0), tr.Position, { character, target }) then
			table.insert(targets, target)
		end
	end
	if #targets == 0 then
		S.tell(player, "Denied", { Reason = "NoTarget" })
		return
	end
	if not S.spendUlt(player) then
		return
	end
	local life = state.Life
	S.lock(state, u.Windup + 0.3)
	character:SetAttribute("Armored", true)
	S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Rainbow", Windup = u.Windup, Position = root.Position, Radius = u.Radius })
	task.delay(u.Windup, function()
		if character.Parent then
			character:SetAttribute("Armored", nil)
		end
		if state.Life ~= life or not alive(S, player) then
			return
		end
		S.finishUltimate(player, state)
		-- The rain comes (if it isn't raining already).
		if not raining() then
			local ends = now() + u.RainTime
			local token = tostring({})
			rainToken = token
			ReplicatedStorage:SetAttribute("SpinRaining", true)
			ReplicatedStorage:SetAttribute("SpinRainEnds", ends)
			task.delay(u.RainTime, function()
				if rainToken == token and ReplicatedStorage:GetAttribute("SpinRainEnds") == ends then
					rainToken = nil
					ReplicatedStorage:SetAttribute("SpinRaining", nil)
					ReplicatedStorage:SetAttribute("SpinRainEnds", nil)
				end
			end)
		end
		local snails = {}
		for _, target in ipairs(targets) do
			local tr = target.Parent and target:FindFirstChild("HumanoidRootPart")
			if tr and aliveModel(target) and S.hit(player, target, { Damage = u.Damage, Stun = u.Stun, Knockback = 0, Position = tr.Position, Source = "WeatherHeavy", Unblockable = true }) then
				table.insert(snails, target)
				slow(S, target, "HeavyWeather", u.Slow, u.Time)
				target:SetAttribute("SnailUntil", now() + u.Time)
				local ticks = math.floor(u.Time / u.TickEvery)
				for k = 1, ticks do
					task.delay(k * u.TickEvery, function()
						local t2 = target.Parent and target:FindFirstChild("HumanoidRootPart")
						if t2 and aliveModel(target) then
							S.hit(player, target, { Damage = u.TickDamage, Stun = 0.05, Knockback = 0, Position = t2.Position, Source = "WeatherSnail", Unblockable = true })
						end
					end)
				end
				task.delay(u.Time, function()
					if target.Parent and (target:GetAttribute("SnailUntil") or 0) <= now() + 0.05 then
						target:SetAttribute("SnailUntil", nil)
					end
				end)
			end
		end
		S.fx("Ultimate", { Character = character, Act = ACT, Phase = "Snails", Targets = snails, Time = u.Time })
	end)
end

function WeatherReport.Cleanup(S, player, state)
	local character = state.Character
	if character then
		character:SetAttribute("Armored", nil)
		character:SetAttribute("CloudSuitUntil", nil)
		character:SetAttribute("CloudSuitResist", nil)
	end
end

function WeatherReport.Init(S) end

return WeatherReport
end

-- ======================================================================
-- MODULE: WeatherReportOutfit
-- ======================================================================
__modules["WeatherReportOutfit"] = function()
--[[
	WeatherReportOutfit  (ServerScriptService.SpinServer.WeatherReportOutfit)

	Gives a character the look of Weather Report (Part 6) while they play
	him (TuskAct 35), built from blocky parts (no catalog asset ids):
	  * a white FLUFFY HOOD-HAT over his head, down to his jaw, with a
	    shaggy edge, two little GOLD HORNS on top and a dark triangle
	    mark under each
	  * heavy-lidded dark eyes, pale brows, full lips
	  * a dark navy top TORN full of ragged holes (front, back and the
	    short sleeves), a wide torn neckline
	  * dark trousers, dark boots, bare forearms
	The player's own hats/hair are hidden while they play him and come back
	when they switch. Built on the server so every player sees it.
]]

local Players = game:GetService("Players")

local WeatherReportOutfit = {}
WeatherReportOutfit.Act = 35

local OutfitVariants = __require("OutfitVariants")
local WHO = "WeatherReport" -- (for its alternate looks)

local C = {
	Hood = Color3.fromRGB(246, 246, 250),
	HoodShade = Color3.fromRGB(214, 212, 224),
	Horn = Color3.fromRGB(176, 112, 30),
	HornTip = Color3.fromRGB(120, 72, 16),
	Mark = Color3.fromRGB(28, 28, 36),
	Brow = Color3.fromRGB(200, 196, 206),
	Skin = Color3.fromRGB(238, 196, 160),
	Top = Color3.fromRGB(34, 44, 104),
	TopShade = Color3.fromRGB(20, 26, 70),
	Pants = Color3.fromRGB(40, 46, 80),
	Boot = Color3.fromRGB(30, 32, 44),
	Eye = Color3.fromRGB(40, 36, 40),
	Lips = Color3.fromRGB(214, 150, 130),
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

local function headPieces(head, outfit)
	local s = head.Size.Y / 1.2
	local w, h, d = head.Size.X / 2, head.Size.Y / 2, head.Size.Z / 2
	-- The white fluffy hood-hat: over the top, down the back and both sides
	-- to his jaw, with a shaggy edge round his face.
	piece(head, outfit, "HoodTop", Vector3.new(head.Size.X + 0.3 * s, 0.4 * s, head.Size.Z + 0.3 * s), C.Hood, CFrame.new(0, h + 0.12 * s, 0.05 * s))
	ball(head, outfit, "HoodDome", head.Size.X + 0.25 * s, C.Hood, CFrame.new(0, h + 0.05 * s, 0.12 * s))
	piece(head, outfit, "HoodBack", Vector3.new(head.Size.X + 0.34 * s, head.Size.Y + 0.4 * s, 0.24 * s), C.Hood, CFrame.new(0, -0.12 * s, d + 0.12 * s))
	for _, side in ipairs({ -1, 1 }) do
		piece(head, outfit, "HoodSide", Vector3.new(0.2 * s, head.Size.Y + 0.25 * s, head.Size.Z + 0.25 * s), C.Hood, CFrame.new(side * (w + 0.1 * s), -0.15 * s, 0.08 * s))
		-- Shaggy fur along the brow and down the cheeks.
		for k = 0, 3 do
			ball(head, outfit, "Fur", (0.2 + (k % 2) * 0.06) * s, k % 2 == 0 and C.Hood or C.HoodShade, CFrame.new(side * (w + 0.02 * s), 0.2 * s - k * 0.22 * s, -d + 0.02 * s))
		end
		for k = 0, 2 do
			ball(head, outfit, "Fur", (0.22 + (k % 2) * 0.05) * s, k % 2 == 0 and C.HoodShade or C.Hood, CFrame.new(side * (0.15 + k * 0.17) * s, h + 0.02 * s, -d - 0.02 * s))
		end
		-- A little gold horn on each side of the top, curving forward, with a
		-- dark triangle mark under it.
		local base = CFrame.new(side * 0.42 * s, h + 0.42 * s, -d + 0.05 * s) * CFrame.Angles(-0.35, 0, side * -0.55)
		piece(head, outfit, "Horn", Vector3.new(0.24 * s, 0.32 * s, 0.24 * s), C.Horn, base)
		piece(head, outfit, "HornMid", Vector3.new(0.18 * s, 0.22 * s, 0.18 * s), C.Horn, base * CFrame.new(0, 0.24 * s, -0.05 * s) * CFrame.Angles(-0.5, 0, 0))
		piece(head, outfit, "HornTip", Vector3.new(0.11 * s, 0.18 * s, 0.11 * s), C.HornTip, base * CFrame.new(0, 0.38 * s, -0.17 * s) * CFrame.Angles(-1.0, 0, 0))
		piece(head, outfit, "HornMark", Vector3.new(0.2 * s, 0.2 * s, 0.03 * s), C.Mark, CFrame.new(side * 0.36 * s, h + 0.22 * s, -d - 0.17 * s) * CFrame.Angles(0, 0, math.pi / 4))
		-- Heavy-lidded dark eyes under pale brows.
		piece(head, outfit, "EyeWhite", Vector3.new(0.2 * s, 0.08 * s, 0.025 * s), Color3.fromRGB(246, 240, 234), CFrame.new(side * 0.2 * s, 0.05 * s, -d - 0.008 * s))
		piece(head, outfit, "Eye", Vector3.new(0.08 * s, 0.075 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.19 * s, 0.045 * s, -d - 0.012 * s))
		piece(head, outfit, "Lid", Vector3.new(0.23 * s, 0.045 * s, 0.03 * s), C.Eye, CFrame.new(side * 0.2 * s, 0.1 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * 0.12))
		piece(head, outfit, "Brow", Vector3.new(0.24 * s, 0.05 * s, 0.03 * s), C.Brow, CFrame.new(side * 0.2 * s, 0.2 * s, -d - 0.014 * s) * CFrame.Angles(0, 0, side * 0.1))
	end
	-- Full lips, a cleft chin.
	piece(head, outfit, "Lips", Vector3.new(0.22 * s, 0.07 * s, 0.03 * s), C.Lips, CFrame.new(0, -0.27 * s, -d - 0.01 * s))
	piece(head, outfit, "Chin", Vector3.new(0.02 * s, 0.08 * s, 0.03 * s), Color3.fromRGB(190, 140, 110), CFrame.new(0, -0.45 * s, -d - 0.01 * s))
end

-- A ragged hole torn in his top: a skin patch with a jagged dark rim.
local function tear(parent, outfit, x, y, z, size, angle)
	piece(parent, outfit, "TearRim", Vector3.new(size.X + 0.08, size.Y + 0.06, 0.02), C.TopShade, CFrame.new(x, y, z) * CFrame.Angles(0, 0, angle))
	piece(parent, outfit, "Tear", Vector3.new(size.X, size.Y, 0.025), C.Skin, CFrame.new(x, y, z - (z < 0 and 0.006 or -0.006)) * CFrame.Angles(0, 0, angle))
	piece(parent, outfit, "TearJag", Vector3.new(size.X * 0.45, size.X * 0.45, 0.025), C.Skin, CFrame.new(x + size.X * 0.45, y, z - (z < 0 and 0.006 or -0.006)) * CFrame.Angles(0, 0, angle + math.pi / 4))
end

local function body(character, outfit)
	local upper = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	if upper then
		local s = upper.Size
		local hy = s.Y / 2
		local tsize = s + Vector3.new(0.08, 0.02, 0.08)
		piece(upper, outfit, "Top", tsize, C.Top, CFrame.new())
		local zf, zb = -tsize.Z / 2 - 0.012, tsize.Z / 2 + 0.012
		-- A wide, torn neckline.
		piece(upper, outfit, "Neck", Vector3.new(s.X * 0.5, 0.3, 0.03), C.Skin, CFrame.new(0, hy - 0.12, zf - 0.004))
		piece(upper, outfit, "NeckV", Vector3.new(0.3, 0.3, 0.03), C.Skin, CFrame.new(0, hy - 0.28, zf - 0.004) * CFrame.Angles(0, 0, math.pi / 4))
		-- Holes torn all over it, front and back.
		for _, hole in ipairs({ { -0.55, 0.22, 0.55, 0.26, 0.4 }, { 0.45, 0.02, 0.6, 0.22, -0.3 }, { -0.15, -0.32, 0.5, 0.2, 0.2 }, { 0.6, -0.4, 0.4, 0.2, 0.6 } }) do
			tear(upper, outfit, hole[1] * s.X / 2, hole[2] * s.Y, zf - 0.008, Vector2.new(hole[3], hole[4]), hole[5])
		end
		for _, hole in ipairs({ { 0.4, 0.3, 0.6, 0.24, -0.4 }, { -0.5, -0.2, 0.55, 0.22, 0.3 } }) do
			tear(upper, outfit, hole[1] * s.X / 2, hole[2] * s.Y, zb + 0.008, Vector2.new(hole[3], hole[4]), hole[5])
		end
	end
	if lower then
		local ls = lower.Size
		piece(lower, outfit, "Trousers", ls + Vector3.new(0.08, 0.02, 0.08), C.Pants, CFrame.new())
		piece(lower, outfit, "TopHem", Vector3.new(ls.X + 0.1, 0.2, ls.Z + 0.1), C.Top, CFrame.new(0, ls.Y / 2 - 0.05, 0))
	end
	for _, name in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
		local arm = character:FindFirstChild(name)
		if arm then
			local as = arm.Size
			local upperArm = name:find("Upper") ~= nil
			if upperArm then
				-- Short torn sleeves over the shoulders.
				piece(arm, outfit, "Sleeve", as + Vector3.new(0.06, 0.01, 0.06), C.Top, CFrame.new())
				local side = name:find("Left") and -1 or 1
				tear(arm, outfit, 0, -as.Y * 0.15, -as.Z / 2 - 0.04, Vector2.new(as.X * 0.7, as.Y * 0.26), side * 0.3)
				piece(arm, outfit, "SleeveEnd", Vector3.new(as.X + 0.02, as.Y * 0.25, as.Z + 0.02), C.Skin, CFrame.new(0, -as.Y * 0.38, 0))
			else
				piece(arm, outfit, "Skin", as + Vector3.new(0.03, 0.01, 0.03), C.Skin, CFrame.new())
			end
		end
	end
	for _, name in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
		local leg = character:FindFirstChild(name)
		if leg then
			piece(leg, outfit, "Trousers", leg.Size + Vector3.new(0.1, 0.02, 0.1), C.Pants, CFrame.new())
		end
	end
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot then
			piece(foot, outfit, "Boot", foot.Size + Vector3.new(0.08, 0.1, 0.16), C.Boot, CFrame.new(0, 0.03, -0.04))
		end
	end
end

function WeatherReportOutfit.applyLook(character)
	if character:FindFirstChild("WeatherReportOutfit") then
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
	outfit.Name = "WeatherReportOutfit"
	outfit.Parent = character
	headPieces(head, outfit)
	body(character, outfit)
end

-- Built in the look chosen for this character (OutfitVariants), then the colours go back.
function WeatherReportOutfit.apply(character)
	if character:GetAttribute("SkipOutfits") then
		return -- (an NPC with its own look, e.g. the raid's Jonathan)
	end
	local restore = OutfitVariants.push(C, WHO, character)
	local ok, err = pcall(WeatherReportOutfit.applyLook, character)
	restore()
	if not ok then
		warn("[WeatherReportOutfit] " .. tostring(err))
	end
end

function WeatherReportOutfit.remove(character)
	local outfit = character:FindFirstChild("WeatherReportOutfit")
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
		if character:GetAttribute("TuskAct") == WeatherReportOutfit.Act then
			task.delay(0.3, function()
				if character.Parent and character:GetAttribute("TuskAct") == WeatherReportOutfit.Act then
					WeatherReportOutfit.apply(character)
				end
			end)
		else
			WeatherReportOutfit.remove(character)
		end
	end
	character:GetAttributeChangedSignal("TuskAct"):Connect(update)
	-- A different look chosen: rebuild in it.
	character:GetAttributeChangedSignal("OutfitVariant"):Connect(function()
		WeatherReportOutfit.remove(character)
		update()
	end)
	update()
end

function WeatherReportOutfit.init()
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

return WeatherReportOutfit
end
end
