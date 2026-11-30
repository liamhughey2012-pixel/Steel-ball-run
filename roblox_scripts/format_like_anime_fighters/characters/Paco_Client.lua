--[[
	Paco_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Paco Laburantes (Part 9): The Hustle, a muscle machine: shrink down, pump up, a shoulder rush, a giant ground slam.
	Its other half is Paco_Server in ServerScriptService > SpinCharacters.
	Loaded by Spin_Client: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
local __withTuskDefaults
do
	local defaults = (function()
		local TuskConfig = {}
TuskConfig.Sounds = {
	Rain = "", -- a looping rain sound id (optional)
	Swing = "", -- tusk_swing.ogg
	Hit = "", -- tusk_hit.ogg
	Finisher = "", -- tusk_finisher.ogg
	NailFire = "", -- tusk_nail_fire.ogg
	NailImpact = "", -- tusk_nail_impact.ogg
	ChargeLoop = "", -- tusk_charge_loop.ogg
	ChargeFull = "", -- tusk_charge_full.ogg
	AwakeningBuild = "", -- tusk_awakening_build.ogg
	AwakeningBurst = "", -- tusk_awakening_burst.ogg
	SneakIn = "", -- tusk_sneak_in.ogg
	Burrow = "", -- tusk_burrow.ogg
	Warning = "", -- tusk_warning.ogg
	Emerge = "", -- tusk_emerge.ogg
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "paco" or __expect.Side ~= "client") then
		error("this is the code for Paco_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to Paco_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: TheHustleVFX
-- ======================================================================
__modules["TheHustleVFX"] = function()
--[[
	TuskActVFX.TheHustleVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.TheHustleVFX)

	Client visuals for Paco Laburantes / THE HUSTLE. Blocky.
	  * no floating Stand: The Hustle is Paco's own body (it works on his
	    muscles), so every move shows on him, not on a separate figure
	  * HUSTLE PUNCHES: heavy blows with puffs of steam off the fists
	  * SHRINK DOWN: a hiss of steam as he squeezes down, then a little
	    orange ring that follows his feet while he's small (so he still
	    reads as "small" even when his rig couldn't be scaled). The pop back
	    up: "POP!" and an uppercut burst
	  * PUMP UP: valves blow steam off him and an orange glow pulses round
	    his body while pumped
	  * HUSTLE RUSH: dust kicked up along the line, and shoulder rings
	  * THE HUSTLE: steam columns as he swells, then a ground slam: a wide
	    double shockwave, slabs of ground flipping up, everyone launched
]]

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskVFX = __require("TuskVFX")
local Common = __require("TuskActCommon")

local TheHustleVFX = {}
local ACT = 48
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds

local ORANGE = pal.Main
local STEEL = pal.Second
local STEAM = Color3.fromRGB(236, 236, 240)
local DUST = Color3.fromRGB(176, 156, 130)

local small = {} -- [character] = { Until, Ring }
local pumped = {} -- [character] = { Until, Glow }

---------------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------------
local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 220, (size or 220) / 5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = adornee
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Bangers
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.1
	t.Parent = bb
	bb.Parent = VFXLib.Folder
	VFXLib.animate(duration or 1.1, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
	end, function()
		bb:Destroy()
	end)
end

local function steam(position, count, direction)
	VFXLib.burst(position, { Count = count or 10, Color = STEAM, Speed = 12, Lifetime = 0.7, Direction = direction or Vector3.new(0, 1, 0), Spread = 30, LightEmission = 0.2, Drag = 3 })
end

local function clearSmall(character)
	local s = small[character]
	if s then
		small[character] = nil
		s.Ring:Destroy()
	end
end

local function clearPumped(character)
	local p = pumped[character]
	if p then
		pumped[character] = nil
		p.Glow:Destroy()
	end
end

-- A slab of ground flipping up out of the slam.
local function slab(at, outward)
	local size = Vector3.new(2 + math.random() * 2, 0.6, 2 + math.random() * 2)
	local rock = VFXLib.part({ Size = size, CFrame = CFrame.new(at), Color = DUST, Material = Enum.Material.Slate })
	local tilt = (math.random() - 0.5) * 1.2
	VFXLib.animate(0.9, function(a)
		local up = math.sin(math.min(1, a * 2) * math.pi / 2) * 1.6
		rock.CFrame = CFrame.lookAt(at, at + outward) * CFrame.new(0, up - 0.3, 0) * CFrame.Angles(math.rad(-50) * math.min(1, a * 3), 0, tilt)
		rock.Transparency = math.max(0, a * 3 - 2)
	end, function()
		rock:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "ShrinkDown" then
		if phase == "Shrink" and character and root then
			clearSmall(character)
			steam(root.Position, 18)
			label(character:FindFirstChild("Head"), "SHRINK DOWN", ORANGE, 0.9)
			local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, 3, 3), Color = ORANGE, Transparency = 0.35 })
			small[character] = { Until = os.clock() + (data.Time or 6), Ring = ring }
			VFXLib.sound(sounds.SneakIn, root, 0.6, 1.4)
		elseif phase == "Grow" and character then
			clearSmall(character)
			if root then
				steam(root.Position, 12)
			end
		elseif phase == "Pop" and character then
			clearSmall(character)
			local tr = typeof(data.Target) == "Instance" and data.Target:FindFirstChild("HumanoidRootPart")
			if root then
				steam(root.Position, 20)
			end
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 4, Rays = 10, Color = ORANGE, Color2 = STEEL, Duration = 0.25 })
				VFXLib.burst(tr.Position, { Count = 18, Color = ORANGE, Speed = 30, Lifetime = 0.45, Direction = Vector3.new(0, 1, 0), Spread = 25 })
				label(data.Target:FindFirstChild("Head"), "POP!", ORANGE, 0.9)
				VFXLib.sound(sounds.Finisher, tr.Position, 0.8, 1.1)
				CameraFX.shakeAt(tr.Position, 0.6, 40)
			end
		end
	elseif move == "PumpUp" then
		if phase == "Pump" and character and root then
			clearPumped(character)
			clearSmall(character)
			label(character:FindFirstChild("Head"), "PUMP UP", ORANGE, 1.0)
			for _, side in ipairs({ -1, 1 }) do
				steam((root.CFrame * CFrame.new(side * 1.2, 1.6, 0.3)).Position, 14, Vector3.new(side * 0.5, 1, 0.4))
			end
			local glow = Instance.new("Highlight")
			glow.Name = "HustlePump"
			glow.Adornee = character
			glow.FillColor = ORANGE
			glow.OutlineColor = Color3.fromRGB(255, 220, 160)
			glow.FillTransparency = 0.7
			glow.OutlineTransparency = 0.2
			glow.DepthMode = Enum.HighlightDepthMode.Occluded
			glow.Parent = VFXLib.Folder
			pumped[character] = { Until = os.clock() + (data.Time or 6), Glow = glow }
			VFXLib.shockwave(CFrame.new(root.Position - Vector3.new(0, 2.5, 0)), { Color = ORANGE, Radius = 6, Width = 0.5, Duration = 0.3 })
			if Common.isLocal(character) then
				CameraFX.fovPunch(-5, 0.4)
			end
		elseif phase == "Deflate" and character then
			clearPumped(character)
			if root then
				steam(root.Position + Vector3.new(0, 1, 0), 10)
			end
		end
	elseif move == "HustleRush" then
		if phase == "Brace" and character and root then
			steam((root.CFrame * CFrame.new(0, 1, 1)).Position, 10, -root.CFrame.LookVector)
		elseif phase == "Charge" and data.From and data.To then
			local from, to, time = data.From, data.To, data.Time or 0.4
			local dir = data.Direction or Vector3.new(0, 0, -1)
			for k = 0, 6 do
				task.delay(time * k / 6, function()
					local p = from:Lerp(to, k / 6)
					VFXLib.burst(p - Vector3.new(0, 2.5, 0), { Count = 6, Color = DUST, Speed = 10, Lifetime = 0.5, LightEmission = 0, Direction = -dir + Vector3.new(0, 0.6, 0), Spread = 40 })
					if k % 2 == 0 then
						VFXLib.shockwave(CFrame.lookAt(p + dir * 1.5, p + dir * 3) * CFrame.Angles(math.pi / 2, 0, 0), { Color = ORANGE, Radius = 3, Width = 0.35, Duration = 0.22 })
					end
				end)
			end
			if character then
				label(character:FindFirstChild("Head"), "HUSTLE RUSH", ORANGE, 0.8)
				if Common.isLocal(character) then
					CameraFX.speedLines(time + 0.1, ORANGE)
				end
			end
			CameraFX.shakeAt(from, 0.4, 40)
		end
	end
end

local function onUltimate(data)
	local character = data.Character
	local root = Common.rootOf(character)
	if data.Phase == "Swell" and character and root then
		clearSmall(character)
		label(character:FindFirstChild("Head"), "THE HUSTLE", ORANGE, 1.6, 320)
		local windup = data.Windup or 0.9
		for k = 0, 4 do
			task.delay(k * windup / 5, function()
				local r = Common.rootOf(character)
				if r then
					for _, side in ipairs({ -1, 1 }) do
						steam((r.CFrame * CFrame.new(side * 1.5, 2, 0.5)).Position, 10, Vector3.new(side * 0.3, 1, 0.3))
					end
				end
			end)
		end
		VFXLib.sound(sounds.AwakeningBuild, root, 0.6, 0.8)
		if Common.isLocal(character) then
			CameraFX.fovPunch(-10, windup)
		end
	elseif data.Phase == "Slam" and data.Position then
		local p = data.Position
		local r = data.Radius or 26
		VFXLib.shockwave(CFrame.new(p + Vector3.new(0, 0.3, 0)), { Color = ORANGE, Radius = r, Width = 1.2, Duration = 0.5 })
		task.delay(0.08, function()
			VFXLib.shockwave(CFrame.new(p + Vector3.new(0, 0.5, 0)), { Color = STEAM, Radius = r * 0.7, Width = 0.8, Duration = 0.45 })
		end)
		for k = 1, 14 do
			local a = k / 14 * math.pi * 2 + math.random() * 0.3
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			task.delay(k * 0.012, function()
				slab(p + out * (4 + math.random() * r * 0.5), out)
			end)
		end
		VFXLib.burst(p, { Count = 34, Color = DUST, Speed = 40, Lifetime = 0.8, LightEmission = 0, Direction = Vector3.new(0, 1, 0), Spread = 60 })
		VFXLib.flash(p, ORANGE, 7, 30, 0.45)
		for _, t in ipairs(data.Targets or {}) do
			local tr = typeof(t) == "Instance" and t:FindFirstChild("HumanoidRootPart")
			if tr then
				TuskVFX.CreateImpactStar(tr.Position, { Size = 3.6, Rays = 8, Color = ORANGE, Color2 = STEEL, Duration = 0.22 })
			end
		end
		VFXLib.sound(sounds.AwakeningBurst, p, 1, 0.8)
		CameraFX.shakeAt(p, 1.1, 70)
		if character and Common.isLocal(character) then
			CameraFX.impactFrame(ORANGE)
		end
	elseif data.Phase == "Shrink" and root then
		steam(root.Position + Vector3.new(0, 1, 0), 16)
	end
end

---------------------------------------------------------------------------
-- Every frame: the "small" ring and the pump glow
---------------------------------------------------------------------------
local function stepStates()
	local t = os.clock()
	for character, s in pairs(small) do
		local root = Common.rootOf(character)
		if not root or not character.Parent or t > s.Until + 0.5 then
			clearSmall(character)
		else
			local pulse = 1 + math.sin(t * 8) * 0.12
			s.Ring.Size = Vector3.new(0.12, 3 * pulse, 3 * pulse)
			local feet = character:GetAttribute("HustleSize") and 1.4 or 2.8
			s.Ring.CFrame = CFrame.new(root.Position - Vector3.new(0, feet, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end
	for character, p in pairs(pumped) do
		if not character.Parent or t > p.Until + 0.5 then
			clearPumped(character)
		else
			p.Glow.FillTransparency = 0.65 + math.sin(t * 6) * 0.1
		end
	end
end

function TheHustleVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root and math.random() < 0.6 then
			steam((root.CFrame * CFrame.new(1.2, 0.6, -1.6)).Position, 5, root.CFrame.LookVector + Vector3.new(0, 0.5, 0))
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
		if data.Position then
			VFXLib.burst(data.Position - Vector3.new(0, 2, 0), { Count = 12, Color = DUST, Speed = 18, Lifetime = 0.5, LightEmission = 0 })
		end
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

function TheHustleVFX.step()
	stepStates()
end

return TheHustleVFX
end
end
