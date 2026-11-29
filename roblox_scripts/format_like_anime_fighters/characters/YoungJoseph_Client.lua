--[[
	YoungJoseph_Client  (ModuleScript)
	PUT IT IN: ReplicatedStorage > SpinCharacters   (make a Folder named SpinCharacters there if it doesn't exist)

	Joseph Joestar (Part 2): Hamon and tricks; his ultimate is a plane you fly and crash into people.
	Its other half is YoungJoseph_Server in ServerScriptService > SpinCharacters.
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
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "youngjoseph" or __expect.Side ~= "client") then
		error("this is the code for YoungJoseph_Client, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to YoungJoseph_Client and put it in ReplicatedStorage > SpinCharacters).", 0)
	end

-- ======================================================================
-- MODULE: YoungJosephVFX
-- ======================================================================
__modules["YoungJosephVFX"] = function()
--[[
	TuskActVFX.YoungJosephVFX  (StarterPlayerScripts.SpinClient.TuskActVFX.YoungJosephVFX)

	JOSEPH JOESTAR, PART 2 (43; server: TuskActs/YoungJoseph). No Stand:
	Hamon and tricks.
	  * M1: Hamon swipes with golden ripples
	  * CLACKER VOLLEY: two Hamon-charged clacker balls on a cord, whirling
	    out down the line and back to his hand
	  * "YOUR NEXT LINE IS...!": he points; if they attack in time, a big
	    "...!? HOW DID YOU KNOW?!" over them and a Hamon counter
	  * NIGERUNDAYO!: he sprints away, dust kicking up
	  * I'M CRASHING THIS PLANE!: a plane drops in and he's flying it.
	    FOR THE PILOT: the camera follows the plane, and it flies where the
	    camera looks (move the mouse with right-click held, drag on a
	    phone, or the right stick); a HUD shows the fuel and "R: DIVE".
	    FOR EVERYONE: the engine drone, and when it hits, a huge fireball,
	    a shockwave, flying debris and "I CRASHED ANOTHER PLANE!"
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Shared = nil -- (bundled: modules are inlined)
local TuskConfig = __withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))
local Net = __require("Net")
local VFXLib = __require("VFXLib")
local CameraFX = __require("CameraFX")
local TuskAnimation = __require("TuskAnimation")
local Common = __require("TuskActCommon")

local YoungJosephVFX = {}
local ACT = 43
local pal = Common.palette(ACT)
local sounds = TuskConfig.Sounds
local localPlayer = Players.LocalPlayer

local HAMON = Color3.fromRGB(255, 214, 80)
local HAMON_LIGHT = Color3.fromRGB(255, 246, 190)
local FIRE = Color3.fromRGB(255, 140, 40)
local SMOKE = Color3.fromRGB(60, 56, 52)

local function label(adornee, text, color, duration, size)
	if not adornee then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(size or 280, (size or 280) / 5)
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
	VFXLib.animate(duration or 1.2, function(a)
		bb.StudsOffset = Vector3.new(0, 3 + a * 1.2, 0)
		t.TextTransparency = math.max(0, a * 1.6 - 0.6)
		t.TextStrokeTransparency = 0.1 + 0.9 * a
	end, function()
		bb:Destroy()
	end)
end

local function ripple(at, size)
	size = size or 1
	for k = 0, 2 do
		task.delay(k * 0.07, function()
			local ring = VFXLib.part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 0.4, 0.4), Color = k == 1 and HAMON_LIGHT or HAMON, Transparency = 0.15, CFrame = CFrame.new(at) * CFrame.Angles(math.random() * math.pi, math.random() * math.pi, 0) })
			VFXLib.animate(0.3, function(a)
				local d = (0.5 + a * 3.2) * size
				ring.Size = Vector3.new(0.08, d, d)
				ring.Transparency = 0.15 + 0.85 * a
			end, function()
				ring:Destroy()
			end)
		end)
	end
	VFXLib.burst(at, { Count = math.floor(6 * size), Color = HAMON, Speed = 10 * size, Lifetime = 0.3 })
end

---------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------
local function clackers(data)
	local character = data.Character
	local from, dir = data.From, data.Direction
	if typeof(from) ~= "Vector3" or typeof(dir) ~= "Vector3" then
		return
	end
	local range, time = data.Range or 26, data.Time or 0.4
	local balls = {}
	for k = 1, 2 do
		balls[k] = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Color = Color3.fromRGB(40, 40, 44), Material = Enum.Material.Metal, Transparency = 0 })
	end
	local cord = VFXLib.part({ Size = Vector3.new(0.08, 0.08, 1), Color = HAMON, Material = Enum.Material.Neon, Transparency = 0.2 })
	VFXLib.animate(time * 2, function(a)
		local root = Common.rootOf(character)
		local t = a < 0.5 and a * 2 or (1 - a) * 2
		local base = (a >= 0.5 and root) and root.Position or from
		local center = base + dir * range * t + Vector3.new(0, 0.8, 0)
		local spin = a * 40
		local offset = Vector3.new(math.cos(spin), math.sin(spin) * 0.5, math.sin(spin)) * 1.1
		balls[1].CFrame = CFrame.new(center + offset)
		balls[2].CFrame = CFrame.new(center - offset)
		cord.Size = Vector3.new(0.08, 0.08, 2.2)
		cord.CFrame = CFrame.lookAt(center, center + offset)
		if math.random() < 0.25 then
			VFXLib.burst(center, { Count = 2, Color = HAMON, Speed = 6, Lifetime = 0.15 })
		end
	end, function()
		for _, b in ipairs(balls) do
			b:Destroy()
		end
		cord:Destroy()
	end)
	VFXLib.sound(sounds.Swing, from, 0.6, 1.3)
end

local function onAbility(data)
	local character = data.Character
	local root = Common.rootOf(character)
	local move, phase = data.Move, data.Phase
	if move == "Clackers" and phase == "Wind" and character then
		TuskAnimation.play(character, "DIO_M1_2")
		label(character:FindFirstChild("Head"), "CLACKER VOLLEY!", HAMON, 1.1)
	elseif move == "Clackers" and phase == "Throw" then
		clackers(data)
	elseif move == "NextLine" and phase == "Call" and character then
		pcall(TuskAnimation.hold, character, "PoseJoseph")
		task.delay(data.Time or 1.6, function()
			pcall(TuskAnimation.stopHold, character, "PoseJoseph")
		end)
		label(character:FindFirstChild("Head"), "YOUR NEXT LINE IS...!", Color3.new(1, 1, 1), data.Time or 1.6, 320)
	elseif move == "NextLine" and phase == "Called" and character then
		pcall(TuskAnimation.stopHold, character, "PoseJoseph")
		local target = data.Target
		if typeof(target) == "Instance" then
			label(target:FindFirstChild("Head"), "\"...!? HOW DID YOU KNOW?!\"", Color3.fromRGB(255, 120, 120), 1.6, 340)
			local tr = target:FindFirstChild("HumanoidRootPart")
			if tr then
				task.delay(0.15, function()
					ripple(tr.Position, 1.8)
				end)
			end
		end
		label(character:FindFirstChild("Head"), "HAMON COUNTER!", HAMON, 1.2)
		if Common.isLocal(character) or (typeof(target) == "Instance" and Common.isLocal(target)) then
			CameraFX.impactFrame(HAMON)
		end
	elseif move == "NextLine" and phase == "Miss" and character then
		pcall(TuskAnimation.stopHold, character, "PoseJoseph")
	elseif move == "Nigerundayo" and phase == "Run" and character and root then
		label(character:FindFirstChild("Head"), "NIGERUNDAYO!", Color3.new(1, 1, 1), 1.6, 300)
		if TuskAnimation.sprint then
			TuskAnimation.sprint(character, true)
			task.delay(data.Time or 3.5, function()
				TuskAnimation.sprint(character, false)
			end)
		end
		VFXLib.burst(root.Position - Vector3.new(0, 2.5, 0), { Count = 14, Color = Color3.fromRGB(220, 200, 160), Speed = 12, Lifetime = 0.5 })
		if Common.isLocal(character) then
			CameraFX.speedLines(0.6, Color3.new(1, 1, 1))
			CameraFX.fovPunch(10, 0.5)
		end
	end
end

---------------------------------------------------------------------------
-- THE PLANE
---------------------------------------------------------------------------
local pilot -- (this player flying) { Plane, Hud, NextSend, Ends }
local Request

local function planeOf(character)
	local link = character and character:FindFirstChild("PilotPlane")
	local model = link and link.Value
	return model and model.Parent and model or nil
end

local function endPilot()
	if not pilot then
		return
	end
	local camera = workspace.CurrentCamera
	local character = localPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if camera and hum then
		camera.CameraSubject = hum
	end
	if pilot.Hud then
		pilot.Hud:Destroy()
	end
	if character then
		pcall(TuskAnimation.stopHold, character, "JASit")
	end
	CameraFX.setFovHold(0)
	pilot = nil
end

local function startPilot(model, time)
	endPilot()
	local character = localPlayer.Character
	local camera = workspace.CurrentCamera
	local body = model:FindFirstChild("Body")
	if camera and body then
		camera.CameraSubject = body
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlaneHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -120)
	frame.Size = UDim2.fromOffset(440, 64)
	frame.BackgroundColor3 = Color3.fromRGB(30, 26, 22)
	frame.BackgroundTransparency = 0.25
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.Size = UDim2.new(1, -16, 0, 34)
	text.Position = UDim2.fromOffset(8, 2)
	text.Font = Enum.Font.Bangers
	text.TextScaled = true
	text.TextColor3 = Color3.fromRGB(255, 220, 120)
	text.Text = "I'M FLYING THIS PLANE!"
	text.Parent = frame
	local sub = Instance.new("TextLabel")
	sub.Name = "Sub"
	sub.BackgroundTransparency = 1
	sub.Size = UDim2.new(1, -16, 0, 22)
	sub.Position = UDim2.fromOffset(8, 38)
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.new(1, 1, 1)
	sub.Text = "AIM WITH THE CAMERA · CRASH INTO THEM · R: DIVE"
	sub.Parent = frame
	-- (A DIVE button too, for phones and controllers.)
	local dive = Instance.new("TextButton")
	dive.Name = "Dive"
	dive.AnchorPoint = Vector2.new(1, 0.5)
	dive.Position = UDim2.new(1, 120, 0.5, 0)
	dive.Size = UDim2.fromOffset(104, 52)
	dive.BackgroundColor3 = Color3.fromRGB(190, 40, 40)
	dive.Font = Enum.Font.Bangers
	dive.TextScaled = true
	dive.TextColor3 = Color3.new(1, 1, 1)
	dive.Text = "DIVE!"
	dive.Parent = frame
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(0, 10)
	dc.Parent = dive
	dive.MouseButton1Click:Connect(function()
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Special")
	end)
	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	if character then
		pcall(TuskAnimation.hold, character, "JASit")
	end
	CameraFX.setFovHold(12)
	pilot = { Plane = model, Hud = gui, NextSend = 0, Ends = os.clock() + (time or 9) }
end

local function stepPilot()
	local character = localPlayer.Character
	local model = planeOf(character)
	if pilot and (not model or not character:GetAttribute("PlaneFlying")) then
		endPilot()
		return
	end
	if not pilot and model and character:GetAttribute("PlaneFlying") then
		local untilT = character:GetAttribute("PlaneFlying")
		startPilot(model, type(untilT) == "number" and (untilT - workspace:GetServerTimeNow()) or 9)
	end
	if not pilot then
		return
	end
	local camera = workspace.CurrentCamera
	local t = os.clock()
	if camera and t >= pilot.NextSend then
		pilot.NextSend = t + 0.08
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Steer", camera.CFrame.LookVector)
	end
	local left = math.max(0, math.ceil(pilot.Ends - t))
	local hud = pilot.Hud and pilot.Hud:FindFirstChildOfClass("Frame")
	if hud then
		hud.Text.Text = left > 0 and ("FUEL · " .. left .. "s") or "OUT OF FUEL · GOING DOWN!"
	end
end

-- Everyone: an engine drone and a smoke trail behind each plane in the air.
local trails = {}
local function stepPlanes()
	for _, fighter in ipairs(Players:GetPlayers()) do
		local model = planeOf(fighter.Character)
		if model and not trails[model] then
			local body = model:FindFirstChild("Body")
			if body then
				local trail = Instance.new("ParticleEmitter")
				trail.Color = ColorSequence.new(Color3.fromRGB(230, 230, 230))
				trail.Size = NumberSequence.new(1.2, 3.5)
				trail.Transparency = NumberSequence.new(0.4, 1)
				trail.Lifetime = NumberRange.new(0.6, 1)
				trail.Rate = 30
				trail.Speed = NumberRange.new(1, 2)
				trail.Parent = body
				local hum = VFXLib.sound(sounds.Charge or sounds.Swing, body, 0.5, 0.5, true)
				trails[model] = { Trail = trail, Sound = hum }
			end
		end
	end
	for model, t in pairs(trails) do
		if not model.Parent then
			trails[model] = nil
			if t.Sound then
				pcall(function()
					t.Sound:Destroy()
				end)
			end
		end
	end
end

local function crashFx(data)
	local at = data.Position
	if typeof(at) ~= "Vector3" then
		return
	end
	local radius = data.Radius or 22
	local ball = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(at), Color = FIRE, Material = Enum.Material.Neon, Transparency = 0.05 })
	local core = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(at), Color = Color3.fromRGB(255, 240, 180), Material = Enum.Material.Neon, Transparency = 0 })
	VFXLib.animate(0.9, function(a)
		local d = radius * 1.4 * VFXLib.easeOut(a)
		ball.Size = Vector3.new(d, d, d)
		ball.Transparency = 0.05 + 0.95 * a
		local c = radius * 0.7 * VFXLib.easeOut(math.min(1, a * 1.6))
		core.Size = Vector3.new(c, c, c)
		core.Transparency = math.min(1, a * 1.5)
	end, function()
		ball:Destroy()
		core:Destroy()
	end)
	VFXLib.shockwave(CFrame.new(at), { Color = FIRE, Radius = radius * 1.3, Width = 2, Duration = 0.6 })
	VFXLib.flash(at, FIRE, 8, radius * 4, 0.8)
	-- Debris flying out, then smoke.
	for _ = 1, 14 do
		local piece = VFXLib.part({ Size = Vector3.new(0.6 + math.random(), 0.3, 0.6 + math.random()), CFrame = CFrame.new(at), Color = math.random() < 0.5 and Color3.fromRGB(96, 110, 70) or Color3.fromRGB(40, 36, 32), Material = Enum.Material.Metal, Transparency = 0 })
		local v = Vector3.new(math.random() - 0.5, 0.6 + math.random(), math.random() - 0.5).Unit * (30 + math.random() * 30)
		local spinA = Vector3.new(math.random(), math.random(), math.random()) * 10
		VFXLib.animate(1.2, function(a)
			local t = a * 1.2
			local p = at + v * t + Vector3.new(0, -60 * t * t, 0)
			piece.CFrame = CFrame.new(p) * CFrame.Angles(spinA.X * t, spinA.Y * t, spinA.Z * t)
			piece.Transparency = math.max(0, a * 2 - 1)
		end, function()
			piece:Destroy()
		end)
	end
	for k = 1, 6 do
		task.delay(k * 0.08, function()
			local puff = VFXLib.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(6, 6, 6), CFrame = CFrame.new(at + Vector3.new(math.random(-6, 6), k * 2, math.random(-6, 6))), Color = SMOKE, Material = Enum.Material.SmoothPlastic, Transparency = 0.3 })
			VFXLib.animate(1.6, function(a)
				local d = 6 + a * 12
				puff.Size = Vector3.new(d, d, d)
				puff.CFrame = puff.CFrame + Vector3.new(0, 0.3, 0)
				puff.Transparency = 0.3 + 0.7 * a
			end, function()
				puff:Destroy()
			end)
		end)
	end
	CameraFX.shakeAt(at, 1.6, radius * 4)
	VFXLib.sound(sounds.Explosion or sounds.Ultimate or sounds.Swing, at, 1, 0.8)
	local character = data.Character
	if typeof(character) == "Instance" then
		task.delay(0.4, function()
			label(character:FindFirstChild("Head"), "I CRASHED ANOTHER PLANE!", Color3.fromRGB(255, 200, 90), 2.2, 360)
		end)
	end
	if typeof(data.Direct) == "Instance" then
		label(data.Direct:FindFirstChild("Head"), "DIRECT HIT!", FIRE, 1.4)
	end
	if typeof(character) == "Instance" and Common.isLocal(character) then
		endPilot()
		CameraFX.impactFrame(FIRE)
	end
end

local function onUltimate(data)
	local character = data.Character
	if data.Phase == "Call" and typeof(character) == "Instance" then
		pcall(TuskAnimation.play, character, "DIO_M1_3")
		label(character:FindFirstChild("Head"), "I'M TAKING THIS PLANE!", Color3.fromRGB(255, 220, 120), 1.4, 340)
	elseif data.Phase == "Takeoff" and typeof(character) == "Instance" then
		local root = Common.rootOf(character)
		if root then
			VFXLib.burst(root.Position, { Count = 18, Color = Color3.fromRGB(220, 200, 160), Speed = 16, Lifetime = 0.5 })
		end
		if Common.isLocal(character) and typeof(data.Plane) == "Instance" then
			startPilot(data.Plane, data.Time)
		end
	elseif data.Phase == "Dive" and typeof(character) == "Instance" then
		label(character:FindFirstChild("Head"), "DIVE!", Color3.fromRGB(255, 120, 80), 1.2)
	elseif data.Phase == "Crash" then
		crashFx(data)
	end
end

function YoungJosephVFX.handle(name, data)
	if name == "M1" then
		Common.m1(data, pal, { AnimPrefix = "DIO_M1_" })
		local root = Common.rootOf(data.Character)
		if root then
			ripple((root.CFrame * CFrame.new(data.Index % 2 == 0 and -0.7 or 0.7, 0.6, -2.4)).Position, data.Index == 4 and 1.8 or 0.7)
		end
	elseif name == "M1Finisher" then
		Common.finisher(data, pal)
	elseif name == "Ability" then
		onAbility(data)
	elseif name == "Ultimate" then
		onUltimate(data)
	end
end

-- R (or the controller's Y) while flying: dive.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not pilot then
		return
	end
	if input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonY then
		Request = Request or Net.get("TuskRequest")
		Request:FireServer("Special")
	end
end)

local slow = 0
function YoungJosephVFX.step(dt)
	stepPilot()
	slow = slow + (dt or 1 / 60)
	if slow > 0.25 then
		slow = 0
		stepPlanes()
	end
end

return YoungJosephVFX
end
end
