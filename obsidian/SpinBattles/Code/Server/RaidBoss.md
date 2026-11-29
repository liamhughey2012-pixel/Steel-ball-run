---
tags: [code, server]
type: ModuleScript
location: "ServerScriptService › SpinServer"
updated: 2026-11-22
---
# RaidBoss

| | |
|---|---|
| **Type** | ModuleScript |
| **Put it in** | `ServerScriptService › SpinServer` |
| **Exact name** | `RaidBoss` (capitals matter) |

**What it does:** The raid bosses (RaidService spawns them; RaidBoss.forRaid(id) gives a raid's kit). VAMPIRE DIO for DIO'S MANSION, below; FUNNY VALENTINE for THE PRESIDENT'S TRAIN, further down.

## How to add it
1. In Studio's Explorer, find **SpinServer** (ServerScriptService › SpinServer).
2. Right-click it › **Insert Object** › **ModuleScript**.
3. Rename it to **RaidBoss**.
4. Open it, select all (Ctrl+A), and paste the code below over it.

Back to [[Where To Put Code]]

## Code
```lua
--[[
	RaidBoss  (ServerScriptService.SpinServer.RaidBoss)

	The raid bosses (RaidService spawns them; RaidBoss.forRaid(id) gives a
	raid's kit). VAMPIRE DIO for DIO'S MANSION, below; FUNNY VALENTINE for
	THE PRESIDENT'S TRAIN, further down.

	THE LOOK (his own; character outfits skip him): pale skin, glowing red
	eyes, swept-back golden hair with bangs and spikes, a gold heart
	headband, a high-collared dark green vest with gold trim and a heart on
	the chest, gold heart knee pads, a long crimson cape, and a red mist
	round him (it thickens in phase 3).

	THE MOVES (on top of DIO's own: M1s, knives, ZA WARUDO). Each one is
	warned first so it can be dodged:
	  * SPACE RIPPER STINGY EYES: his eyes flare and a red line marks the
	    ground, then two pressurised beams shoot straight down it. Hits
	    everyone on the line.
	  * VAPORIZATION FREEZING: frost creeps out round his feet, then
	    everything close freezes: damage and a long stun.
	  * BLOOD DRAIN: he lunges at someone, grabs them and drinks: damage,
	    and he heals.
	  * PHASE 3 (under 33%): the mist turns thick, his eyes burn brighter
	    and every move comes back faster.
	Numbers: TuskConfig.Raid.Boss.
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SpinShared")
local TuskConfig = require(Shared.TuskConfig)

local RaidBoss = {}

local COL = {
	Skin = Color3.fromRGB(242, 228, 214),
	Vest = Color3.fromRGB(34, 74, 52),
	VestDark = Color3.fromRGB(22, 48, 34),
	Legs = Color3.fromRGB(28, 28, 34),
	Hair = Color3.fromRGB(255, 214, 92),
	HairDark = Color3.fromRGB(222, 170, 52),
	Gold = Color3.fromRGB(232, 186, 64),
	Eye = Color3.fromRGB(255, 30, 40),
	Cape = Color3.fromRGB(140, 16, 28),
	Frost = Color3.fromRGB(170, 220, 255),
	Blood = Color3.fromRGB(200, 10, 30),
}
RaidBoss.Look = { Skin = COL.Skin, Torso = COL.Vest, Legs = COL.Legs }

local function cfgBoss()
	return (TuskConfig.Raid or {}).Boss or {}
end

-- How big the model is (the boss is scaled up).
local function scaleOf(model)
	local ok, s = pcall(function()
		return model:GetScale()
	end)
	return (ok and type(s) == "number" and s > 0) and s or 1
end

-- Weld a piece onto a body part (sizes and offsets in normal-size studs).
local function piece(model, k, partName, name, size, offset, color, material, props)
	local base = model:FindFirstChild(partName)
	if not base then
		return nil
	end
	local p = Instance.new("Part")
	p.Name = "Boss" .. name
	p.Size = size * k
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CFrame = base.CFrame * (CFrame.new(offset.Position * k) * (offset - offset.Position))
	if props then
		for key, v in pairs(props) do
			p[key] = v
		end
	end
	local w = Instance.new("WeldConstraint")
	w.Part0 = base
	w.Part1 = p
	w.Parent = p
	p.Parent = model
	return p
end

function RaidBoss.dress(model)
	local k = scaleOf(model)
	for _, acc in ipairs(model:GetChildren()) do
		if acc:IsA("Accessory") then
			acc:Destroy()
		end
	end
	local neon = Enum.Material.Neon
	-- Hair: swept back and up, bangs over the forehead, spikes behind.
	piece(model, k, "Head", "Hair", Vector3.new(1.3, 0.5, 1.3), CFrame.new(0, 0.52, 0.06), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "HairBack", Vector3.new(1.32, 1.1, 0.45), CFrame.new(0, 0.1, 0.56), COL.Hair, Enum.Material.Fabric)
	for i, x in ipairs({ -0.42, 0, 0.42 }) do
		piece(model, k, "Head", "Spike" .. i, Vector3.new(0.34, 0.75, 0.34), CFrame.new(x, 0.7, 0.42) * CFrame.Angles(-0.7, 0, x * 0.6), COL.HairDark, Enum.Material.Fabric)
	end
	piece(model, k, "Head", "BangL", Vector3.new(0.3, 0.6, 0.18), CFrame.new(-0.36, 0.2, -0.62) * CFrame.Angles(0, 0, 0.25), COL.Hair, Enum.Material.Fabric)
	piece(model, k, "Head", "BangR", Vector3.new(0.3, 0.6, 0.18), CFrame.new(0.36, 0.2, -0.62) * CFrame.Angles(0, 0, -0.25), COL.Hair, Enum.Material.Fabric)
	-- The heart headband.
	piece(model, k, "Head", "Band", Vector3.new(1.26, 0.16, 1.26), CFrame.new(0, 0.3, 0), COL.Gold, Enum.Material.Metal)
	piece(model, k, "Head", "BandHeart", Vector3.new(0.28, 0.28, 0.08), CFrame.new(0, 0.32, -0.64) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	-- Glowing red eyes.
	for _, x in ipairs({ -0.2, 0.2 }) do
		local eye = piece(model, k, "Head", "Eye", Vector3.new(0.18, 0.08, 0.05), CFrame.new(x, 0.06, -0.6), COL.Eye, neon)
		if eye then
			local l = Instance.new("PointLight")
			l.Name = "EyeLight"
			l.Color = COL.Eye
			l.Range = 4 * k
			l.Brightness = 2
			l.Parent = eye
		end
	end
	-- High collar, vest trim, the heart on the chest.
	piece(model, k, "UpperTorso", "Collar", Vector3.new(1.6, 0.55, 1.15), CFrame.new(0, 0.95, 0.05), COL.VestDark, Enum.Material.Fabric)
	piece(model, k, "UpperTorso", "Trim", Vector3.new(0.14, 1.5, 0.06), CFrame.new(0, 0, -0.53), COL.Gold, Enum.Material.Metal)
	piece(model, k, "UpperTorso", "ChestHeart", Vector3.new(0.42, 0.42, 0.08), CFrame.new(0, 0.25, -0.56) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
	piece(model, k, "LowerTorso", "Belt", Vector3.new(2.04, 0.3, 1.08), CFrame.new(0, 0.1, 0), COL.Gold, Enum.Material.Metal)
	-- Gold heart knee pads.
	for _, side in ipairs({ "Left", "Right" }) do
		piece(model, k, side .. "LowerLeg", "Knee", Vector3.new(0.55, 0.55, 0.1), CFrame.new(0, 0.45, -0.52) * CFrame.Angles(0, 0, math.pi / 4), COL.Gold, Enum.Material.Metal)
		piece(model, k, side .. "UpperArm", "Shoulder", Vector3.new(1.12, 0.32, 1.12), CFrame.new(0, 0.35, 0), COL.VestDark, Enum.Material.Fabric)
	end
	-- The long crimson cape.
	piece(model, k, "UpperTorso", "Cape", Vector3.new(2.3, 4.4, 0.12), CFrame.new(0, -1.3, 0.62) * CFrame.Angles(0.12, 0, 0), COL.Cape, Enum.Material.Fabric)
	-- The red mist.
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then
		local mist = Instance.new("ParticleEmitter")
		mist.Name = "BossMist"
		mist.Color = ColorSequence.new(COL.Blood)
		mist.LightEmission = 0.6
		mist.Transparency = NumberSequence.new(0.6, 1)
		mist.Size = NumberSequence.new(1.5 * k, 3 * k)
		mist.Lifetime = NumberRange.new(0.8, 1.4)
		mist.Rate = 10
		mist.Speed = NumberRange.new(1, 3)
		mist.SpreadAngle = Vector2.new(180, 180)
		mist.Parent = root
		local light = Instance.new("PointLight")
		light.Name = "BossGlow"
		light.Color = COL.Blood
		light.Range = 14 * k
		light.Brightness = 1.2
		light.Parent = root
	end
	model:SetAttribute("RaidBossLook", "VampireDio")
end

-- Phase 3: the mist turns thick and his eyes burn.
function RaidBoss.enrage(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local mist = root and root:FindFirstChild("BossMist")
	if mist then
		mist.Rate = 34
	end
	local glow = root and root:FindFirstChild("BossGlow")
	if glow then
		glow.Brightness = 3
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d.Name == "EyeLight" then
			d.Brightness = 5
			d.Range = d.Range * 2
		end
	end
	model:SetAttribute("Enraged", true)
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function fxPart(props, life)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	for key, v in pairs(props) do
		p[key] = v
	end
	p.Parent = workspace
	task.delay(life or 0.5, function()
		p:Destroy()
	end)
	return p
end

local function grow(part, time, goal)
	local ok, TweenService = pcall(function()
		return game:GetService("TweenService")
	end)
	if ok and TweenService and TweenService.Create and TweenInfo then
		TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
end

-- The move's name over his head.
local function shout(model, text, color)
	local head = model and model:FindFirstChild("Head")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "BossLine"
	bb.Size = UDim2.fromOffset(380, 46)
	bb.StudsOffset = Vector3.new(0, 4.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 160
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0
	t.Parent = bb
	bb.Parent = head
	task.delay(1.6, function()
		bb:Destroy()
	end)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- Distance from a point to a segment (for the eye beams).
local function toSegment(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (a + ab * t - p).Magnitude
end
RaidBoss.toSegment = toSegment

-- bot.Attack for the boss. targets() -> { character... } (the raid party
-- and their ally); hit(bot, character, info) deals the damage.
function RaidBoss.attack(targets, hit, lock)
	local c = cfgBoss()
	return function(bot, target, dist, aim)
		local now = os.clock()
		local model = bot.Model
		local root = model and model:FindFirstChild("HumanoidRootPart")
		local tr = target and target:FindFirstChild("HumanoidRootPart")
		if not root or not tr then
			return false
		end
		bot.Moves = bot.Moves or { Eyes = now + 3, Freeze = now + 5, Drain = now + 7 }
		local rate = model:GetAttribute("Enraged") and (c.EnragedCooldown or 0.65) or 1
		local k = scaleOf(model)
		local M = bot.Moves

		-- VAPORIZATION FREEZING: someone's right next to him.
		if dist <= (c.FreezeRange or 13) and now >= M.Freeze then
			M.Freeze = now + (c.FreezeEvery or 9) * rate
			local windup = c.FreezeWindup or 0.8
			lock(bot, windup + 0.4)
			shout(model, "VAPORIZATION FREEZING!", COL.Frost)
			local radius = c.FreezeRadius or 14
			local ground = root.Position - Vector3.new(0, 2.6 * k, 0)
			local warn = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 2, 2), CFrame = CFrame.new(ground) * CFrame.Angles(0, 0, math.pi / 2), Color = COL.Frost, Transparency = 0.5 }, windup + 0.1)
			grow(warn, windup, { Size = Vector3.new(0.2, radius * 2, radius * 2) })
			task.delay(windup, function()
				if not model.Parent then
					return
				end
				local burst = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(root.Position), Color = COL.Frost, Transparency = 0.3, Material = Enum.Material.Ice }, 0.6)
				grow(burst, 0.4, { Size = Vector3.new(radius * 2, radius * 2, radius * 2), Transparency = 1 })
				for _, ch in ipairs(targets()) do
					local r2 = ch:FindFirstChild("HumanoidRootPart")
					if r2 and (flat(r2.Position) - flat(root.Position)).Magnitude <= radius then
						hit(bot, ch, { Damage = c.FreezeDamage or 20, Stun = c.FreezeStun or 1.8, Knockback = 0, Direction = r2.Position - root.Position, Position = r2.Position, Source = "VampireFreeze" })
						-- (Ice on them while they're frozen.)
						local ice = fxPart({ Size = Vector3.new(3, 5.5, 3), CFrame = r2.CFrame, Color = COL.Frost, Transparency = 0.45, Material = Enum.Material.Ice }, c.FreezeStun or 1.8)
						ice.Name = "FrozenIce"
					end
				end
			end)
			return true
		end

		-- BLOOD DRAIN: a lunge at someone in reach.
		if dist <= (c.DrainRange or 26) and dist > 6 and now >= M.Drain then
			M.Drain = now + (c.DrainEvery or 11) * rate
			lock(bot, 1.1)
			shout(model, "YOUR BLOOD IS MINE!", COL.Blood)
			local trail = fxPart({ Size = Vector3.new(0.6 * k, 0.6 * k, dist), CFrame = CFrame.lookAt((root.Position + tr.Position) / 2, tr.Position), Color = COL.Blood, Transparency = 0.4 }, 0.35)
			grow(trail, 0.3, { Transparency = 1 })
			task.delay(0.35, function()
				if not model.Parent or not target.Parent or not tr.Parent then
					return
				end
				local to = tr.Position - flat(tr.Position - root.Position).Unit * 3
				model:PivotTo(CFrame.lookAt(to, Vector3.new(tr.Position.X, to.Y, tr.Position.Z)))
				if hit(bot, target, { Damage = c.DrainDamage or 22, Stun = 1, Knockback = 0, Direction = tr.Position - root.Position, Position = tr.Position, Source = "VampireDrain" }) then
					local hum = bot.Humanoid
					if hum and hum.Health > 0 then
						hum.Health = math.min(hum.MaxHealth, hum.Health + (c.DrainHeal or 50))
					end
					for i = 1, 6 do
						local drop = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(tr.Position + Vector3.new(math.random() - 0.5, math.random(), math.random() - 0.5) * 2), Color = COL.Blood }, 0.5)
						grow(drop, 0.45, { CFrame = CFrame.new(root.Position + Vector3.new(0, 1, 0)), Transparency = 1 })
					end
				end
			end)
			return true
		end

		-- SPACE RIPPER STINGY EYES: down a line, at range.
		if dist <= (c.EyesRange or 70) and dist > 8 and now >= M.Eyes then
			M.Eyes = now + (c.EyesEvery or 7) * rate
			local windup = c.EyesWindup or 0.75
			lock(bot, windup + 0.5)
			shout(model, "SPACE RIPPER STINGY EYES!", COL.Eye)
			local head = model:FindFirstChild("Head")
			local from = head and head.Position or root.Position
			local dir = (tr.Position - from).Unit
			local length = c.EyesLength or 80
			local to = from + dir * length
			-- The warning line on the ground.
			local mid = (flat(from) + flat(to)) / 2 + Vector3.new(0, tr.Position.Y - 2.8, 0)
			fxPart({ Size = Vector3.new(1.2, 0.1, length), CFrame = CFrame.lookAt(mid, mid + flat(dir)), Color = COL.Eye, Transparency = 0.55 }, windup)
			task.delay(windup, function()
				if not model.Parent then
					return
				end
				for _, side in ipairs({ -0.25, 0.25 }) do
					local offset = (head and head.CFrame.RightVector or Vector3.new(1, 0, 0)) * side * k
					local beam = fxPart({ Size = Vector3.new(0.3 * k, 0.3 * k, length), CFrame = CFrame.lookAt(from + offset + dir * length / 2, to + offset), Color = COL.Eye }, 0.3)
					grow(beam, 0.28, { Transparency = 1 })
				end
				for _, ch in ipairs(targets()) do
					local r2 = ch:FindFirstChild("HumanoidRootPart")
					if r2 and toSegment(r2.Position, from, to) <= (c.EyesWidth or 3) then
						hit(bot, ch, { Damage = c.EyesDamage or 28, Stun = 0.6, Knockback = 30, Direction = dir, Position = r2.Position, Unblockable = false, Source = "VampireEyes" })
					end
				end
			end)
			return true
		end
		return false
	end
end

---------------------------------------------------------------------------
-- FUNNY VALENTINE (THE PRESIDENT'S TRAIN raid). He wears his own outfit
-- (ValentineOutfit) and fights with D4C's real moves; on top of those,
-- each warned first:
--   * FLAG HOP: a Stars and Stripes flag unfurls right behind someone; a
--     moment later he steps out of it (between two things, into another
--     world and back) and strikes them from behind.
--   * DOJYAAAN~: two flags drop beside him and parallel-world Valentines
--     step out of them and join the fight.
--   * LOVE TRAIN (from phase 2): a wall of golden light wraps him for a
--     few seconds and he takes only a fifth of the damage ("LOVE TRAIN!").
--   * PHASE 3: every move comes back faster.
-- A shimmer of other worlds (blue and pink motes) always hangs round him.
---------------------------------------------------------------------------
local V = {
	Red = Color3.fromRGB(196, 32, 44),
	White = Color3.fromRGB(244, 244, 240),
	Blue = Color3.fromRGB(34, 56, 132),
	Pink = Color3.fromRGB(240, 120, 190),
	Sky = Color3.fromRGB(120, 170, 255),
	Gold = Color3.fromRGB(255, 214, 110),
}

local function vcfg()
	return (TuskConfig.Raid or {}).Valentine or {}
end

-- A Stars and Stripes flag standing at a spot (for a while).
local function flagAt(position, facing, life, scale)
	scale = scale or 1
	local model = Instance.new("Model")
	model.Name = "D4CFlag"
	local base = CFrame.lookAt(position, position + facing)
	local function p(size, cf, color, material)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Size = size * scale
		part.CFrame = base * CFrame.new(cf.Position * scale)
		part.Color = color
		part.Material = material or Enum.Material.Fabric
		part.Parent = model
		return part
	end
	p(Vector3.new(0.3, 9, 0.3), CFrame.new(-2.6, 1.5, 0), Color3.fromRGB(214, 170, 70), Enum.Material.Metal)
	for k = 0, 6 do
		p(Vector3.new(5, 0.55, 0.12), CFrame.new(0, 5.4 - k * 0.55, 0), k % 2 == 0 and V.Red or V.White)
	end
	p(Vector3.new(2.2, 2.2, 0.14), CFrame.new(-1.3, 4.8, 0), V.Blue)
	model.Parent = workspace
	task.delay(life or 1.5, function()
		model:Destroy()
	end)
	return model
end

local function sparkle(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "WorldMotes"
	motes.Color = ColorSequence.new(V.Sky, V.Pink)
	motes.LightEmission = 1
	motes.Size = NumberSequence.new(0.35, 0)
	motes.Lifetime = NumberRange.new(0.8, 1.4)
	motes.Rate = 14
	motes.Speed = NumberRange.new(1, 3)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.Parent = root
	local light = Instance.new("PointLight")
	light.Name = "BossGlow"
	light.Color = V.Sky
	light.Range = 12
	light.Brightness = 1
	light.Parent = root
end

local Valentine = {}
Valentine.Look = nil -- (his own ValentineOutfit)

function Valentine.dress(model)
	sparkle(model)
	model:SetAttribute("RaidBossLook", "Valentine")
end

function Valentine.enrage(model)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local motes = root and root:FindFirstChild("WorldMotes")
	if motes then
		motes.Rate = 40
	end
	model:SetAttribute("Enraged", true)
end

function Valentine.attack(ctx)
	return function(targets, hit, lock)
		local c = vcfg()
		return function(bot, target, dist, aim)
			local now = os.clock()
			local model = bot.Model
			local root = model and model:FindFirstChild("HumanoidRootPart")
			local tr = target and target:FindFirstChild("HumanoidRootPart")
			if not root or not tr then
				return false
			end
			bot.Moves = bot.Moves or { Hop = now + 4, Clones = now + 9, Love = now + 6 }
			local M = bot.Moves
			local rate = model:GetAttribute("Enraged") and (c.EnragedCooldown or 0.65) or 1
			local hum = bot.Humanoid
			local frac = hum and hum.Health / math.max(1, hum.MaxHealth) or 1

			-- LOVE TRAIN (phase 2 and on): almost nothing gets through.
			if frac <= 0.66 and now >= M.Love then
				M.Love = now + (c.LoveTrainEvery or 18) * rate
				local time = c.LoveTrainTime or 5
				lock(bot, 0.6)
				shout(model, "LOVE TRAIN!", V.Gold)
				model:SetAttribute("LoveTrainKeep", c.LoveTrainKeep or 0.2)
				local shell = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = root.CFrame, Color = V.Gold, Transparency = 0.55, Material = Enum.Material.ForceField }, time)
				grow(shell, 0.4, { Size = Vector3.new(11, 11, 11) })
				local weld = Instance.new("WeldConstraint")
				shell.Anchored = false
				shell.Massless = true
				weld.Part0 = root
				weld.Part1 = shell
				weld.Parent = shell
				local beam = fxPart({ Size = Vector3.new(2, 200, 2), CFrame = CFrame.new(root.Position + Vector3.new(0, 100, 0)), Color = V.Gold, Transparency = 0.5 }, time)
				beam.Anchored = false
				beam.Massless = true
				local w2 = Instance.new("WeldConstraint")
				w2.Part0 = root
				w2.Part1 = beam
				w2.Parent = beam
				task.delay(time, function()
					if model.Parent then
						model:SetAttribute("LoveTrainKeep", nil)
					end
				end)
				return true
			end

			-- DOJYAAAN~: parallel-world selves.
			if now >= M.Clones and ctx and ctx.Spawn then
				M.Clones = now + (c.ClonesEvery or 16) * rate
				lock(bot, 1.2)
				shout(model, "DOJYAAAN~", V.Sky)
				local count = c.ClonesCount or 2
				for k = 1, count do
					local side = (k % 2 == 0) and 1 or -1
					local spot = root.Position + root.CFrame.RightVector * side * (5 + k) - root.CFrame.LookVector * 2
					flagAt(spot - Vector3.new(0, 2.5, 0), root.CFrame.LookVector, 1.4, 1.2)
					task.delay(0.8, function()
						if model.Parent then
							ctx.Spawn(spot)
						end
					end)
				end
				return true
			end

			-- FLAG HOP: out of a flag right behind them.
			if dist <= (c.HopRange or 45) and dist > 5 and now >= M.Hop then
				M.Hop = now + (c.HopEvery or 8) * rate
				local windup = c.HopWindup or 0.8
				lock(bot, windup + 0.5)
				shout(model, "D4C!", V.Pink)
				local look = tr.CFrame.LookVector
				local behind = tr.Position - Vector3.new(look.X, 0, look.Z).Unit * 3.5
				flagAt(behind - Vector3.new(0, 2.5, 0), Vector3.new(look.X, 0, look.Z).Unit, windup + 0.8, 1)
				flagAt(root.Position - Vector3.new(0, 2.5, 0), root.CFrame.LookVector, windup + 0.2, 1)
				task.delay(windup, function()
					if not model.Parent or not target.Parent or not tr.Parent then
						return
					end
					local l2 = tr.CFrame.LookVector
					local spot = tr.Position - Vector3.new(l2.X, 0, l2.Z).Unit * 3
					model:PivotTo(CFrame.lookAt(spot, Vector3.new(tr.Position.X, spot.Y, tr.Position.Z)))
					hit(bot, target, { Damage = c.HopDamage or 26, Stun = 0.8, Knockback = 34, Direction = tr.Position - spot, Position = tr.Position, Source = "D4CFlagHop" })
					local flash = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(tr.Position), Color = V.Pink, Transparency = 0.3 }, 0.5)
					grow(flash, 0.4, { Size = Vector3.new(10, 10, 10), Transparency = 1 })
				end)
				return true
			end
			return false
		end
	end
end
RaidBoss.Valentine = Valentine

-- The boss kit for a raid: { Look, dress(model), attack(targets, hit, lock),
-- enrage(model) }. ctx.Spawn(position) brings in a minion (Valentine's
-- clones).
function RaidBoss.forRaid(id, ctx)
	if id == "Valentine" then
		local make = Valentine.attack(ctx)
		return { Look = Valentine.Look, dress = Valentine.dress, enrage = Valentine.enrage, attack = make }
	end
	return { Look = RaidBoss.Look, dress = RaidBoss.dress, enrage = RaidBoss.enrage, attack = RaidBoss.attack }
end

return RaidBoss
```
