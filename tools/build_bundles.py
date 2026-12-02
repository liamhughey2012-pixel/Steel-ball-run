"""Packs the modular source into the owner's preferred format:
  Spin_Server.lua  -> Script in ServerScriptService            (small: loads the core parts, starts it all)
  Spin_Client.lua  -> LocalScript in StarterPlayerScripts       (small: loads the core parts, starts it all)
  core/SpinCore_Server_N.lua -> ModuleScripts in ServerScriptService > SpinCore (the server core, ~100 KB each)
  core/SpinCore_Client_N.lua -> ModuleScripts in ReplicatedStorage > SpinCore (the client core, ~100 KB each)
  SpinConfig.lua, TuskConfig.lua -> ModuleScripts in ReplicatedStorage (settings, shared by both)
  characters/<Name>_Server.lua -> ModuleScript in ServerScriptService > SpinCharacters
  characters/<Name>_Client.lua -> ModuleScript in ReplicatedStorage > SpinCharacters
Each character (and the map) is its own small script so pasting stays fast
(owner's request). Modules are inlined behind a tiny __require registry; a
character script returns a function that adds its modules to that registry."""
import os, re

EXTERNAL = {"SpinConfig", "TuskConfig"}  # real ModuleScripts in ReplicatedStorage

def modules_in(*dirs):
    out = {}
    for d in dirs:
        for dp, _, fs in os.walk(d):
            for f in sorted(fs):
                if f.endswith(".lua") and not f.startswith("init."):
                    out[f[:-4]] = open(os.path.join(dp, f)).read()
    return out

def rewrite(name, code):
    # Drop "local Shared = ...SpinShared..." lines (that folder no longer exists).
    code = re.sub(r'^local Shared = .*SpinShared.*$', 'local Shared = nil -- (bundled: modules are inlined)', code, flags=re.M)
    # Custom-model override folder moves to ReplicatedStorage.SpinAssets.
    code = code.replace('script.Parent:FindFirstChild("Assets")', 'game:GetService("ReplicatedStorage"):FindFirstChild("SpinAssets")')
    if name == "TuskService":
        old = '''	local actsFolder = script.Parent:WaitForChild("TuskActs")
	for act, info in pairs(Registry.Acts) do
		local moduleScript = actsFolder:FindFirstChild(info.Module or ("TuskAct" .. act))
		if moduleScript and Registry.isImplemented(act) then
			actModules[act] = require(moduleScript)
		end
	end'''
        assert old in code, "TuskService patch"
        code = code.replace(old, '''	for act, info in pairs(Registry.Acts) do
		local name = info.Module or ("TuskAct" .. act)
		if Registry.isImplemented(act) and __hasModule(name) then
			-- One broken character script must not take the whole game down.
			local ok, result = pcall(__require, name)
			if ok then
				actModules[act] = result
			else
				warn("[Spin] Couldn't load " .. name .. " (character " .. tostring(info.Character) .. "): " .. tostring(result))
			end
		end
	end''')
    if name == "TuskController":
        old = '''	local actsFolder = script.Parent:WaitForChild("TuskActVFX")
	for act, info in pairs(Registry.Acts) do
		local m = actsFolder:FindFirstChild(info.ClientModule or ("Act" .. act))
		if m then
			actVFX[act] = require(m)
		end
	end'''
        assert old in code, "TuskController patch"
        code = code.replace(old, '''	for act, info in pairs(Registry.Acts) do
		local name = info.ClientModule or ("Act" .. act)
		if __hasModule(name) then
			-- One broken character script must not take the whole UI down.
			local ok, result = pcall(__require, name)
			if ok then
				actVFX[act] = result
			else
				warn("[Spin] Couldn't load " .. name .. " (character " .. tostring(info.Character) .. "): " .. tostring(result))
			end
		end
	end''')
    # Static requires: require(<path ending in .Name>) -> __require("Name")
    def sub(m):
        target = m.group(1).split(".")[-1].strip()
        if target == "TuskConfig":
            # (filled in from the copy built into this script if the place's TuskConfig is older)
            return '__withTuskDefaults(require(game:GetService("ReplicatedStorage"):WaitForChild("TuskConfig")))'
        if target in EXTERNAL:
            return f'require(game:GetService("ReplicatedStorage"):WaitForChild("{target}"))'
        return f'__require("{target}")'
    code = re.sub(r'require\(game:GetService\("ReplicatedStorage"\):WaitForChild\("SpinShared"\)\.([A-Za-z_][A-Za-z0-9_]*)\)',
                  lambda m: sub(type("M", (), {"group": lambda self, i: "Shared." + m.group(1)})()), code)
    code = re.sub(r'require\(((?:script|Shared|game:GetService\("ReplicatedStorage"\))(?:\.[A-Za-z_][A-Za-z0-9_]*|\.SpinShared)+)\)', sub, code)
    # Safety net: nothing in a bundle may still look for the SpinShared folder
    # (it doesn't exist in this install; a WaitForChild on it hangs forever).
    stripped = re.sub(r'--\[(=*)\[.*?\]\1\]', '', code, flags=re.S)
    # Guard: a require the bundler couldn't rewrite would look for a script
    # that doesn't exist in the pasted install (and crash or hang).
    for line in re.sub(r'--\[(=*)\[.*?\]\1\]', '', code, flags=re.S).splitlines():
        bare = line.split("--")[0]
        if re.search(r'\brequire\s*,\s*script|\brequire\(\s*script\b', bare):
            raise SystemExit(f"[build_bundles] {name} has a require the bundler can't rewrite: {line.strip()}")
    for line in stripped.splitlines():
        bare = line.split("--")[0]
        if "SpinShared" in bare:
            raise SystemExit(f"[build_bundles] {name} still references SpinShared at runtime: {line.strip()}")
    return code

PRELUDE = '''-- Private copies of the built-ins we print with, so nothing loaded later can break them.
local print, warn = print, warn
local __modules = {}
local __loaded = {}
local function __hasModule(name)
	return __modules[name] ~= nil
end
local function __require(name)
	local value = __loaded[name]
	if value == nil then
		local loader = __modules[name]
		assert(loader, "[Spin] missing bundled module: " .. tostring(name))
		value = loader()
		__loaded[name] = value
	end
	return value
end
'''

# Which modules live in which separate script. Johnny (the default character,
# Tusk Stands, Tusk Sneak) is built into the core so the core always works on
# its own, and so is the map; every other character is an optional extra script.
PACKS = [
    ("Gyro", {"server": ["GyroZeppeli", "GyroOutfit", "GyroEyes"], "client": ["Gyro", "SteelBallModel", "WreckingBallModel", "GyroEyesVFX"]},
     "Gyro Zeppeli: Steel Balls and Ball Breaker."),
    ("Diego", {"server": ["DiegoBrando", "DiegoOutfit"], "client": ["Diego", "RaptorModel"]},
     "Diego Brando: Scary Monsters."),
    ("PorkPie", {"server": ["PorkPieHatKid", "PorkPieOutfit"], "client": ["PorkPie"]},
     "Pork Pie Hat Kid: Wired."),
    ("Sandman", {"server": ["Sandman", "SandmanOutfit"], "client": ["SandmanVFX", "SilentWayStand"]},
     "Sandman (Soundman): In a Silent Way."),
    ("MountainTim", {"server": ["MountainTim", "MountainTimOutfit"], "client": ["MountainTimVFX"]},
     "Mountain Tim: Oh! Lonesome Me."),
    ("HotPants", {"server": ["HotPants", "HotPantsOutfit"], "client": ["HotPantsVFX"]},
     "Hot Pants: Cream Starter."),
    ("Blackmore", {"server": ["Blackmore", "BlackmoreOutfit"], "client": ["BlackmoreVFX"]},
     "Blackmore: Catch the Rainbow."),
    ("Axl", {"server": ["Axl", "AxlOutfit"], "client": ["AxlVFX", "CivilWarStand"]},
     "Axl RO: Civil War."),
    ("Valentine", {"server": ["Valentine", "ValentineOutfit", "LoveTrain"], "client": ["ValentineVFX", "D4CStand", "LoveTrainVFX", "LoveTrainStand"]},
     "Funny Valentine: D4C (Dirty Deeds Done Dirt Cheap), and D4C -Love Train- with the complete Saint's Corpse."),
    ("DiegoAU", {"server": ["DiegoAU", "DiegoAUOutfit"], "client": ["DiegoAUVFX", "TheWorldStand"]},
     "Diego Brando from another world: The World."),
    ("Josuke", {"server": ["Josuke", "JosukeOutfit"], "client": ["JosukeVFX", "SoftAndWetStand"]},
     "Josuke Higashikata (JoJolion): Soft & Wet."),
    ("Tooru", {"server": ["Tooru", "TooruOutfit"], "client": ["TooruVFX", "WonderOfUStand"]},
     "Tooru (JoJolion): Wonder of U."),
    ("Jodio", {"server": ["Jodio", "JodioOutfit"], "client": ["JodioVFX", "NovemberRainStand"]},
     "Jodio Joestar (The JOJOLands): November Rain."),
    ("JohnRod", {"server": ["JohnRod"], "client": ["JohnRodVFX", "JohnRodStand"]},
     "John Rod: a remote-control Stand."),
    ("Ringo", {"server": ["Ringo", "RingoOutfit"], "client": ["RingoVFX", "MandomStand"]},
     "Ringo Roadagain: Mandom (six seconds back)."),
    ("Jotaro", {"server": ["Jotaro", "JotaroOutfit"], "client": ["JotaroVFX", "StarPlatinumStand"]},
     "Jotaro Kujo: Star Platinum (and its time stop)."),
    ("Dio", {"server": ["Dio", "DioOutfit", "OverHeaven", "OverHeavenOutfit"], "client": ["DioVFX", "TheWorldDioStand", "OverHeavenVFX", "OverHeavenStand"]},
     "DIO (Part 3): The World, knives and a road roller; The World Over Heaven from the Saint's Corpse."),
    ("Joseph", {"server": ["Joseph", "JosephOutfit"], "client": ["JosephVFX", "HermitPurpleStand"]},
     "Joseph Joestar (Part 3): Hermit Purple and Hamon."),
    ("Polnareff", {"server": ["Polnareff", "PolnareffOutfit", "ChariotRequiem"], "client": ["PolnareffVFX", "SilverChariotStand", "ChariotRequiemVFX", "ChariotRequiemStand"]},
     "Jean Pierre Polnareff (Part 3): Silver Chariot."),
    ("Josuke4", {"server": ["Josuke4", "Josuke4Outfit"], "client": ["Josuke4VFX", "CrazyDiamondStand"]},
     "Josuke Higashikata (Part 4): Crazy Diamond."),
    ("Kira", {"server": ["Kira", "KiraOutfit", "BitesTheDust"], "client": ["KiraVFX", "KillerQueenStand", "BitesTheDustVFX"]},
     "Yoshikage Kira (Part 4): Killer Queen."),
    ("Okuyasu", {"server": ["Okuyasu", "OkuyasuOutfit"], "client": ["OkuyasuVFX", "TheHandStand"]},
     "Okuyasu Nijimura (Part 4): The Hand."),
    ("Rohan", {"server": ["Rohan", "RohanOutfit"], "client": ["RohanVFX", "HeavensDoorStand"]},
     "Rohan Kishibe (Part 4): Heaven's Door."),
    ("Giorno", {"server": ["Giorno", "GiornoOutfit", "GoldExperienceRequiem"], "client": ["GiornoVFX", "GoldExperienceStand", "GERVFX", "GERStand"]},
     "Giorno Giovanna (Part 5): Gold Experience, and Gold Experience Requiem from the Requiem Arrow."),
    ("Diavolo", {"server": ["Diavolo", "DiavoloOutfit"], "client": ["DiavoloVFX", "KingCrimsonStand"]},
     "Diavolo (Part 5): King Crimson."),
    ("Jolyne", {"server": ["Jolyne", "JolyneOutfit"], "client": ["JolyneVFX", "StoneFreeStand"]},
     "Jolyne Cujoh (Part 6): Stone Free."),
    ("WeatherReport", {"server": ["WeatherReport", "WeatherReportOutfit"], "client": ["WeatherReportVFX", "WeatherReportStand"]},
     "Weather Report (Part 6): Weather Report."),
    ("Pucci", {"server": ["Pucci", "PucciOutfit", "CMoon", "GreenBabyService", "MadeInHeaven", "HeavenService"], "client": ["PucciVFX", "WhitesnakeStand", "CMoonVFX", "CMoonStand", "MadeInHeavenVFX", "MadeInHeavenStand"]},
     "Enrico Pucci (Part 6): Whitesnake; C-Moon from the Green Baby; Made in Heaven from the fourteen words."),
    ("Kars", {"server": ["Kars", "KarsOutfit", "UltimateKars"], "client": ["KarsVFX", "UltimateKarsVFX"]},
     "Kars (Part 2): the Pillar Man's blades of light; the Ultimate Lifeform from the Red Stone of Aja."),
    ("YoungJoseph", {"server": ["YoungJoseph", "YoungJosephOutfit"], "client": ["YoungJosephVFX"]},
     "Joseph Joestar (Part 2): Hamon and tricks; his ultimate is a plane you fly and crash into people."),
    ("Caesar", {"server": ["Caesar", "CaesarOutfit"], "client": ["CaesarVFX"]},
     "Caesar Zeppeli (Part 2): Hamon through soap bubbles; the Bubble Lens sunlight beam."),
    ("Yasuho", {"server": ["PaisleyPark", "YasuhoOutfit"], "client": ["PaisleyParkVFX", "PaisleyParkStand"]},
     "Yasuho Hirose (Part 8): Paisley Park guides the way: marks, signal jams, safe routes, a navigation chain strike."),
    ("Ojiro", {"server": ["BornThisWay", "OjiroOutfit"], "client": ["BornThisWayVFX", "BornThisWayStand"]},
     "Ojiro Sasame (Part 8): Born This Way, a motorcycle Stand on the wind that strikes whoever opens a door."),
    ("Dragona", {"server": ["SmoothOperators", "DragonaOutfit"], "client": ["SmoothOperatorsVFX", "SmoothOperatorsStand"]},
     "Dragona Joestar (Part 9): Smooth Operators, a swarm of tiny operators that moves people: shift, relocate, slide, a swarm pile-up."),
    ("Paco", {"server": ["TheHustle", "PacoOutfit"], "client": ["TheHustleVFX"]},
     "Paco Laburantes (Part 9): The Hustle, a muscle machine: shrink down, pump up, a shoulder rush, a giant ground slam."),
]

def deps(code):
    return set(re.findall(r'__require\("([A-Za-z0-9_]+)"\)', code))

def closure(roots, mods):
    """Every module reachable from roots (so each side only carries what it uses)."""
    seen, todo = set(), list(roots)
    while todo:
        n = todo.pop()
        if n in seen or n not in mods:
            continue
        seen.add(n)
        todo.extend(deps(rewrite(n, mods[n])))
    return seen

def module_block(name, code):
    body = rewrite(name, code).rstrip()
    return f'\n-- ======================================================================\n-- MODULE: {name}\n-- ======================================================================\n__modules["{name}"] = function()\n{body}\nend\n'

def bundle(title, header, mods, main):
    parts = [header, PRELUDE]
    for name in sorted(mods):
        parts.append(module_block(name, mods[name]))
    parts.append("\n-- ======================================================================\n-- START\n-- ======================================================================\n" + main)
    return "".join(parts)

LOAD_PACKS = '''
-- Character scripts: each character is its own ModuleScript named like
-- "Gyro_Server" / "Gyro_Client". They're found by name anywhere in the usual
-- places (a SpinCharacters folder is tidy but not required), and anything
-- set up wrong is explained in the Output window.
local __packsLoaded = {}
local __packProblems = {} -- plain-English setup problems (shown on screen too)
local function __problem(text)
	table.insert(__packProblems, text)
	warn("[Spin] " .. text)
end
local function __loadPacks(side)
	local suffix = side == "server" and "_server" or "_client"
	local roots = side == "server"
		and { game:GetService("ServerScriptService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage") }
		or { game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst") }
	-- Only the real character scripts are loaded (e.g. "Gyro_Server"); other
	-- scripts in the game that happen to end in _Server / _Client are ignored.
	local allowed = {}
	for id in pairs(__require("TuskActRegistry").StartAct) do
		allowed[string.lower(id) .. suffix] = id
	end
	local found = 0
	for _, root in ipairs(roots) do
		for _, pack in ipairs(root:GetDescendants()) do
			local name = string.lower(pack.Name):gsub("%.lua$", ""):gsub("%s", "")
			local builtIn = name == "johnny" .. suffix or name == "map" .. suffix -- (now inside Spin_Server / Spin_Client)
			if builtIn and pack:IsA("LuaSourceContainer") and not __packsLoaded[name] then
				__packsLoaded[name] = true
				print("[Spin] " .. pack:GetFullName() .. " isn't needed any more (it's built into Spin_" .. (side == "server" and "Server" or "Client") .. "). You can delete it.")
			elseif not allowed[name] and not __packsLoaded[name] and pack:IsA("ModuleScript")
				and pack.Parent and pack.Parent.Name == "SpinCharacters" and name:match("^%w+" .. suffix .. "$") then
				-- A character script this copy of the game doesn't know about:
				-- Spin_Server / Spin_Client is older than the character.
				__packsLoaded[name] = true
				__problem(pack.Name .. " is a character this Spin_" .. (side == "server" and "Server" or "Client")
					.. " doesn't know yet. Replace Spin_" .. (side == "server" and "Server" or "Client") .. " (and TuskConfig) with the newest version.")
			elseif allowed[name] and not __packsLoaded[name] then
				if pack:IsA("ModuleScript") then
					local ok, install = pcall(require, pack)
					if ok and type(install) == "function" then
						local ok2, err = pcall(install, __modules, __require, __hasModule, { Name = allowed[name], Side = side, Script = pack.Name })
						if ok2 then
							__packsLoaded[name] = true
							found = found + 1
						else
							__problem(pack.Name .. ": " .. tostring(err))
						end
					else
						__problem(pack.Name .. " didn't load (is the whole file pasted in, and nothing else?): " .. tostring(install))
					end
				elseif pack:IsA("LuaSourceContainer") then
					__problem(pack.Name .. " is a " .. pack.ClassName .. ". It must be a ModuleScript: delete it, insert a ModuleScript with the same name, and paste the code into that.")
				end
			end
		end
	end
	if side == "server" then
		-- A _Client script the server can see but players can't.
		for _, where in ipairs({ game:GetService("ServerScriptService"), game:GetService("ServerStorage") }) do
			for _, pack in ipairs(where:GetDescendants()) do
				local lname = string.lower(pack.Name):gsub("%.lua$", ""):gsub("%s", "")
				local isPack = false
				for id in pairs(__require("TuskActRegistry").StartAct) do
					if lname == string.lower(id) .. "_client" then
						isPack = true
					end
				end
				if isPack and pack:IsA("LuaSourceContainer") then
					__problem(pack.Name .. " is in " .. where.Name .. ", where players can't see it. Move it to ReplicatedStorage > SpinCharacters.")
				end
			end
		end
	end
	return found
end
'''

def pack_source(name, side, mods, about):
    where = "ServerScriptService > SpinCharacters" if side == "server" else "ReplicatedStorage > SpinCharacters"
    other = "ReplicatedStorage > SpinCharacters" if side == "server" else "ServerScriptService > SpinCharacters"
    other_name = f"{name}_Client" if side == "server" else f"{name}_Server"
    parts = [f'''--[[
	{name}_{side.capitalize()}  (ModuleScript)
	PUT IT IN: {where}   (make a Folder named SpinCharacters there if it doesn't exist)

	{about}
	Its other half is {other_name} in {other}.
	Loaded by Spin_{side.capitalize()}: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule, __expect)
	-- Pasted into the wrong script? (e.g. Gyro_Client's code in Gyro_Server)
	if type(__expect) == "table" and (string.lower(tostring(__expect.Name)) ~= "{name.lower()}" or __expect.Side ~= "{side}") then
		error("this is the code for {name}_{side.capitalize()}, but it's in the ModuleScript named " .. tostring(__expect.Script) .. ". Paste " .. tostring(__expect.Script) .. "'s own code into it (or rename it to {name}_{side.capitalize()} and put it in {where}).", 0)
	end
''']
    for n in sorted(mods):
        parts.append(module_block(n, mods[n]))
    parts.append("end\n")
    return "".join(parts)

SERVER_HEADER = '''--[[
	Spin_Server  (Script)
	PUT IT IN: ServerScriptService

	Spin Battlegrounds server CORE: combat, cooldowns, projectiles, NPCs and
	Studio practice dummies. Each character is its own script (ModuleScripts
	in ServerScriptService > SpinCharacters): Gyro_Server, Diego_Server,
	PorkPie_Server. Johnny and the SBR map (built automatically when the
	server starts) are built in, so this works on its own.

	Needs these ModuleScripts in ReplicatedStorage: SpinConfig, TuskConfig.
	Works with the LocalScript Spin_Client in StarterPlayerScripts.

	MAP SETTINGS (change here):
]]
-- Safety check: this code must be in a Script in ServerScriptService.
if not game:GetService("RunService"):IsServer() or script:IsA("LocalScript") then
	error("[Spin] This is the Spin_SERVER code. It must go in a Script in ServerScriptService, not a LocalScript. Paste Spin_Client.lua into the LocalScript instead.")
end

local BUILD_MAP_ON_START = true -- false = don't build the SBR map
local MAP_ORIGIN = Vector3.new(0, 0, 0) -- move the map away from an existing one, e.g. Vector3.new(1500, 0, 0)

'''
SERVER_MAIN = '''
-- Only ONE Spin_Server may run. A second copy (an old one left in the game)
-- would spawn every NPC twice (stacked on the same camp: one NPC with two
-- Stands) and double all the work (lag).
if _G.__SpinServerRunning then
	warn("[Spin] Another Spin_Server is already running (" .. tostring(_G.__SpinServerRunning) .. "). This copy (" .. script:GetFullName() .. ") is NOT starting. Delete the extra copy: two copies spawn every NPC twice and lag the game.")
	return
end
_G.__SpinServerRunning = script:GetFullName()

-- Client check: every player's Spin_Client says "started" when it runs. If
-- one never does (it didn't compile, isn't a LocalScript, is in the wrong
-- place, or is disabled), the SERVER puts a notice on that player's screen,
-- since Spin_Client can't. What each client reports is printed here too.
do
	local Players = game:GetService("Players")
	local ok, remote = pcall(function()
		return __require("Net").get("ClientCheck")
	end)
	if ok and remote then
		local started = {}
		local function notice(player, text, color)
			local pg = player:FindFirstChild("PlayerGui")
			if not pg then
				return
			end
			local old = pg:FindFirstChild("SpinClientCheck")
			if old then
				old:Destroy()
			end
			local gui = Instance.new("ScreenGui")
			gui.Name = "SpinClientCheck"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 100
			local box = Instance.new("TextButton")
			box.AnchorPoint = Vector2.new(0.5, 0)
			box.Position = UDim2.new(0.5, 0, 0, 210)
			box.Size = UDim2.fromOffset(700, 110)
			box.BackgroundColor3 = color or Color3.fromRGB(120, 30, 36)
			box.TextColor3 = Color3.fromRGB(255, 240, 210)
			box.Font = Enum.Font.GothamBold
			box.TextWrapped = true
			box.TextSize = 14
			box.Text = text .. "  (click to close)"
			box.Parent = gui
			box.Activated:Connect(function()
				gui:Destroy()
			end)
			gui.Parent = pg
		end
		remote.OnServerEvent:Connect(function(player, kind, info)
			if kind == "Started" then
				started[player] = true
				print("[Spin] " .. player.Name .. "'s Spin_Client started (" .. tostring(info) .. ")")
			elseif kind == "Report" and type(info) == "string" then
				print("[Spin] " .. player.Name .. "'s client report: " .. string.sub(info, 1, 1500))
				if string.find(info, "PROBLEM", 1, true) then
					notice(player, "SPIN CLIENT REPORT: " .. string.sub(info, 1, 400))
				end
			end
		end)
		local function watch(player)
			task.delay(30, function()
				if player.Parent and not started[player] then
					warn("[Spin] " .. player.Name .. "'s Spin_Client never started. Open View > Output and look for a red error mentioning Spin_Client.")
					notice(player, "SPIN_CLIENT IS NOT RUNNING, so there's no UI. Check: Spin_Client is a LocalScript (not a Script or ModuleScript) in StarterPlayer > StarterPlayerScripts, it isn't Disabled, and it holds the whole newest Spin_Client.lua. Then open View > Output and send the red error that mentions Spin_Client.")
				end
			end)
		end
		Players.PlayerAdded:Connect(watch)
		for _, player in ipairs(Players:GetPlayers()) do
			watch(player)
		end
		Players.PlayerRemoving:Connect(function(player)
			started[player] = nil
		end)
	end
end
''' + LOAD_PACKS + '''
__loadPacks("server")
game:GetService("ReplicatedStorage"):SetAttribute("SpinServerProblems", table.concat(__packProblems, "\\n"))
local ProjectileService = __require("ProjectileService")
local TuskService = __require("TuskService")
local NPCService = __require("NPCService")
local TestDummies = __require("TestDummies")
__require("StandAssetLoader").init()

ProjectileService.MaxActivePerPlayer = 20
TuskService.init()
for _, outfit in ipairs({ "JohnnyOutfit", "GyroOutfit", "DiegoOutfit", "PorkPieOutfit", "SandmanOutfit", "MountainTimOutfit", "HotPantsOutfit", "BlackmoreOutfit", "AxlOutfit", "ValentineOutfit", "DiegoAUOutfit", "JosukeOutfit", "TooruOutfit", "JodioOutfit", "RingoOutfit", "JotaroOutfit", "DioOutfit", "OverHeavenOutfit", "JosephOutfit", "PolnareffOutfit", "Josuke4Outfit", "KiraOutfit", "OkuyasuOutfit", "RohanOutfit", "GiornoOutfit", "DiavoloOutfit", "JolyneOutfit", "WeatherReportOutfit", "PucciOutfit", "KarsOutfit", "YoungJosephOutfit", "CaesarOutfit", "YasuhoOutfit", "OjiroOutfit", "DragonaOutfit", "PacoOutfit" }) do
	if __hasModule(outfit) then
		__require(outfit).init()
	end
end
if BUILD_MAP_ON_START and __hasModule("SBRMapBuilder") and not workspace:FindFirstChild("SBRMap") then
	local ok, err = pcall(function()
		__require("SBRMapBuilder").Build({ Origin = MAP_ORIGIN })
	end)
	if not ok then
		warn("[Spin] Map build failed: " .. tostring(err))
	end
end
-- Spiral Heights and the newer places (Mansion, Colosseum, Prison, Launch Site) go into a map saved before they existed.
if BUILD_MAP_ON_START and __hasModule("SBRMapBuilder") then
	local ok, err = pcall(function()
		local builder = __require("SBRMapBuilder")
		if builder.BuildGravityDistrict then
			builder.BuildGravityDistrict({ Origin = MAP_ORIGIN })
		end
		if builder.BuildExtraDistricts then
			builder.BuildExtraDistricts({ Origin = MAP_ORIGIN })
		end
	end)
	if not ok then
		warn("[Spin] Spiral Heights build failed: " .. tostring(err))
	end
end
-- Each system starts in its own thread: one that fails OR gets stuck
-- waiting can't stop the rest. A watchdog names any still not started.
local __starting = {}
local function __start(name, ...)
	local args = table.pack(...)
	__starting[name] = true
	task.spawn(function()
		local ok, err = pcall(function()
			__require(name).init(table.unpack(args, 1, args.n))
		end)
		__starting[name] = nil
		if not ok then
			warn("[Spin] " .. name .. " failed to start: " .. tostring(err))
		end
	end)
end
task.delay(15, function()
	local stuck = {}
	for name in pairs(__starting) do
		table.insert(stuck, name)
	end
	if #stuck > 0 then
		table.sort(stuck)
		warn("[Spin] Still starting after 15 s (stuck waiting on something): " .. table.concat(stuck, ", "))
	end
end)
__start("StandBots", TuskService)
__start("BountyService")
__start("DataService")
__start("WeatherService")
__start("CorpseService", TuskService)
__start("ArrowService", TuskService)
__start("OutfitService", TuskService)
__start("DevilsPalmService", TuskService)
__start("RaidService", TuskService)
__start("EmoteService")
__start("VoidRescue")
__start("CrewService")
__start("QuestService")
__start("KillFeedService")
__start("ShopBalls", TuskService)
__start("RaceService")
__start("NPCService")
__start("TestDummies")
print("[Spin] Server ready")
'''
CLIENT_HEADER = '''--[[
	Spin_Client  (LocalScript)
	PUT IT IN: StarterPlayer > StarterPlayerScripts

	Spin Battlegrounds client CORE: controls (PC, controller, mobile), HUD,
	character card, shared VFX, NPC bubbles, dust. Each character's visuals
	are their own script (ModuleScripts in ReplicatedStorage > SpinCharacters):
	Gyro_Client, Diego_Client, PorkPie_Client. Johnny is built in.

	Needs these ModuleScripts in ReplicatedStorage: SpinConfig, TuskConfig.
	Works with the Script Spin_Server in ServerScriptService.
]]

-- Safety check: this code must be in a LocalScript in StarterPlayerScripts.
if game:GetService("RunService"):IsServer() then
	error("[Spin] This is the Spin_CLIENT code. It must go in a LocalScript in StarterPlayer > StarterPlayerScripts. Paste Spin_Server.lua into the Script in ServerScriptService instead.")
end

'''
CLIENT_MAIN = '''
-- Only ONE Spin_Client may run (a second copy draws every Stand and effect
-- twice and lags the game).
if _G.__SpinClientRunning then
	warn("[Spin] Another Spin_Client is already running (" .. tostring(_G.__SpinClientRunning) .. "). This copy (" .. script:GetFullName() .. ") is NOT starting. Delete the extra copy.")
	return
end
_G.__SpinClientRunning = script:GetFullName()

-- Tell the server this Spin_Client is running (if it never hears this, the
-- server puts a "Spin_Client is not running" notice on screen).
local function __clientCheck(kind, info)
	task.spawn(function()
		pcall(function()
			local folder = game:GetService("ReplicatedStorage"):WaitForChild("SpinRemotes", 60)
			local remote = folder and folder:WaitForChild("ClientCheck", 30)
			if remote then
				remote:FireServer(kind, info)
			end
		end)
	end)
end
__clientCheck("Started", script:GetFullName())
-- Each system starts on its own: if one fails, the rest (HUD, menus, bounty
-- board) still work, and the Output window says what went wrong.
local __starting, __startFailed = {}, {}
local function __start(name)
	__starting[name] = true
	task.spawn(function()
		local ok, err = pcall(function()
			__require(name).init()
		end)
		__starting[name] = nil
		if not ok then
			table.insert(__startFailed, name .. ": " .. tostring(err))
			warn("[Spin] " .. name .. " failed to start: " .. tostring(err))
		end
	end)
end
-- The watchdog: anything that failed or is still stuck after 15 s is named
-- in Output and on screen (so a broken part never just leaves a blank UI).
task.delay(15, function()
	local stuck = {}
	for name in pairs(__starting) do
		table.insert(stuck, name)
	end
	table.sort(stuck)
	-- Report to the server (printed in Output there): what's stuck or
	-- failed, and which screens exist in PlayerGui.
	pcall(function()
		local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
		local screens, hidden = {}, 0
		for _, g in ipairs(pg and pg:GetChildren() or {}) do
			if g:IsA("ScreenGui") then
				table.insert(screens, g.Name .. (g.Enabled and "" or "(off)"))
				if not g.Enabled then
					hidden = hidden + 1
				end
			end
		end
		local bad = #stuck > 0 or #__startFailed > 0 or #screens < 3
		__clientCheck("Report", (bad and "PROBLEM. " or "OK. ")
			.. (#stuck > 0 and ("Stuck: " .. table.concat(stuck, ", ") .. ". ") or "")
			.. (#__startFailed > 0 and ("Failed: " .. table.concat(__startFailed, " | ") .. ". ") or "")
			.. #screens .. " screens (" .. hidden .. " switched off): " .. table.concat(screens, ", "))
	end)
	if #stuck == 0 and #__startFailed == 0 then
		return
	end
	local text = ""
	if #stuck > 0 then
		text = "STILL STARTING (stuck): " .. table.concat(stuck, ", ") .. ". "
		warn("[Spin] Still starting after 15 s (stuck waiting on something): " .. table.concat(stuck, ", "))
	end
	if #__startFailed > 0 then
		text = text .. "FAILED: " .. __startFailed[1] .. (#__startFailed > 1 and ("  (+" .. (#__startFailed - 1) .. " more in Output)") or "")
	end
	local playerGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
	if playerGui then
		local gui = Instance.new("ScreenGui")
		gui.Name = "SpinStartProblem"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 51
		local box = Instance.new("TextButton")
		box.AnchorPoint = Vector2.new(0.5, 0)
		box.Position = UDim2.new(0.5, 0, 0, 116)
		box.Size = UDim2.fromOffset(660, 84)
		box.BackgroundColor3 = Color3.fromRGB(120, 30, 36)
		box.TextColor3 = Color3.fromRGB(255, 236, 200)
		box.Font = Enum.Font.GothamBold
		box.TextWrapped = true
		box.TextSize = 13
		box.Text = "SPIN START PROBLEM: " .. text .. " Send this (or the Output window) to fix it. (click to close)"
		box.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = box
		gui.Parent = playerGui
		box.Activated:Connect(function()
			gui:Destroy()
		end)
	end
end)
''' + LOAD_PACKS + '''
-- No waiting on the folder (it's optional): just make sure the game has loaded.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
-- (Counted by the watchdog too: a character script that hangs or breaks
-- while loading is named on screen instead of leaving a blank UI.)
__starting["character scripts (_Client)"] = true
do
	local ok, err = pcall(__loadPacks, "client")
	if not ok then
		table.insert(__startFailed, "loading character scripts: " .. tostring(err))
		warn("[Spin] Loading character scripts failed: " .. tostring(err))
	end
end
__starting["character scripts (_Client)"] = nil
-- Is anything the server plays missing here? (e.g. DIO is installed on the
-- server but Dio_Client isn't in ReplicatedStorage > SpinCharacters, or this
-- Spin_Client is older than the character): then that character would have
-- no Stand, effects or animations. Say so in Output and on screen.
task.spawn(function()
	local rs = game:GetService("ReplicatedStorage")
	local list
	for _ = 1, 40 do
		list = rs:GetAttribute("SpinInstalledCharacters")
		if list then
			break
		end
		task.wait(0.5)
	end
	if not list then
		return
	end
	local Registry = __require("TuskActRegistry")
	local problems = {}
	-- What went wrong loading the scripts, on the server and here.
	local serverProblems = rs:GetAttribute("SpinServerProblems")
	if type(serverProblems) == "string" then
		for line in string.gmatch(serverProblems, "[^\\n]+") do
			table.insert(problems, "(server) " .. line)
		end
	end
	for _, line in ipairs(__packProblems) do
		table.insert(problems, line)
	end
	for id in string.gmatch(list, "[^,]+") do
		local act = Registry.StartAct[id]
		local info = act and Registry.Acts[act]
		if not info then
			table.insert(problems, id .. ": this Spin_Client is older than the server. Replace Spin_Client with the newest version.")
		elseif info.ClientModule and not __hasModule(info.ClientModule) and not __packsLoaded[string.lower(id) .. "_client"] then
			table.insert(problems, id .. ": " .. id .. "_Client is missing or didn't load. Put it in ReplicatedStorage > SpinCharacters (as a ModuleScript).")
		end
	end
	-- A character the menu would call NOT INSTALLED: why.
	for id, act in pairs(Registry.StartAct) do
		local found = false
		for listed in string.gmatch(list, "[^,]+") do
			if listed == id then
				found = true
			end
		end
		if not found and id ~= "Johnny" and __packsLoaded[string.lower(id) .. "_client"] then
			table.insert(problems, id .. ": " .. id .. "_Client is here but the server didn't install " .. id .. ". Check " .. id .. "_Server is a ModuleScript in ServerScriptService > SpinCharacters with " .. id .. "_Server's code in it.")
		end
	end
	for _, p in ipairs(problems) do
		warn("[Spin] No effects or animations for " .. p)
	end
	if #problems > 0 then
		local text = #problems <= 2 and table.concat(problems, "  |  ") or (problems[1] .. "  |  (+" .. (#problems - 1) .. " more in the Output window)")
		-- Our own notice (not StarterGui:SetCore, which errors until Roblox's
		-- CoreScripts are ready and stops Studio's debugger).
		local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 10)
		if playerGui then
			local gui = Instance.new("ScreenGui")
			gui.Name = "SpinSetupProblem"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 50
			local box = Instance.new("TextButton")
			box.AnchorPoint = Vector2.new(0.5, 0)
			box.Position = UDim2.new(0.5, 0, 0, 12)
			box.Size = UDim2.fromOffset(640, 96)
			box.BackgroundColor3 = Color3.fromRGB(92, 58, 32)
			box.TextColor3 = Color3.fromRGB(255, 236, 200)
			box.Font = Enum.Font.GothamBold
			box.TextWrapped = true
			box.TextSize = 14
			box.AutoButtonColor = false
			box.Text = "SPIN SETUP PROBLEM: " .. text .. "  (click to close)"
			box.Parent = gui
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = box
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(40, 24, 12)
			stroke.Thickness = 2
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = box
			gui.Parent = playerGui
			box.Activated:Connect(function()
				gui:Destroy()
			end)
			task.delay(20, function()
				if gui.Parent then
					gui:Destroy()
				end
			end)
		end
	end
end)
for _, name in ipairs({ "SettingsUI", "HitFX", "TuskStand", "TuskProjectiles", "TuskSneakController", "TuskController", "WorldClient", "CharacterCard", "CombatUI", "DefenseClient", "BountyUI", "WeatherClient", "CorpseClient", "RaceClient", "Cutscenes", "Cinematic", "RequiemClient", "ShopBallClient", "JohnnyArmCutscene", "OutfitClient", "DevilsPalmClient", "RaidUI", "EmoteClient", "CrewUI", "QuestUI", "BattleHUD", "KillFeedUI", "BattleAwakeningClient" }) do
	__start(name)
end
print("[Spin] Client ready")
'''

# Guard: every system the source start-up scripts init() must also be started
# by the bundles (otherwise a feature silently never runs in the pasted game).
for src_main, bundle_main in (("src/client/init.client.lua", CLIENT_MAIN), ("src/server/init.server.lua", SERVER_MAIN)):
    for sys_name in re.findall(r'^(\w+)\.init\(', open(src_main).read(), flags=re.M):
        if f'"{sys_name}"' not in bundle_main:
            raise SystemExit(f"[build_bundles] {src_main} starts {sys_name}, but the bundle never does. Add it to the bundle start-up.")

shared = {k: v for k, v in modules_in("src/shared").items() if k not in EXTERNAL}
server = {**shared, **modules_in("src/server", "src/tools")}
client = {**shared, **modules_in("src/client")}

out = "roblox_scripts/format_like_anime_fighters"
os.makedirs(f"{out}/characters", exist_ok=True)
for f in os.listdir(f"{out}/characters"):
    os.remove(os.path.join(f"{out}/characters", f))
packed = {"server": set(), "client": set()}
for name, sides, about in PACKS:
    for side in ("server", "client"):
        packed[side].update(sides[side])

def split(side, allmods, main):
    core_roots = [n for n in allmods if n not in packed[side] and n not in shared] + list(deps(main))
    core = closure(core_roots, allmods)
    core -= packed[side]
    for name, sides, about in PACKS:
        names = sides[side]
        if not names:
            continue
        # Shared helpers only this character uses travel with it; anything also
        # needed by the core or another character stays in the core.
        mods = {n: allmods[n] for n in names}
        open(f"{out}/characters/{name}_{side.capitalize()}.lua", "w").write(pack_source(name, side, mods, about))
    needed = set(core)
    for name, sides, about in PACKS:
        for n in sides[side]:
            needed |= {d for d in closure([n], allmods) if d not in packed[side]}
    return {n: allmods[n] for n in sorted(needed)}

server_core = split("server", server, SERVER_MAIN)
client_core = split("client", client, CLIENT_MAIN)

# The core is too big to paste as one script (Studio freezes for minutes on
# 400-600 KB). It's split into ModuleScript parts of about PART_LIMIT bytes
# (SpinCore_Server_1, 2, ... / SpinCore_Client_1, 2, ...), and Spin_Server /
# Spin_Client are now small: they load the parts, then start everything.
PART_LIMIT = 100_000
os.makedirs(f"{out}/core", exist_ok=True)
for f in os.listdir(f"{out}/core"):
    os.remove(os.path.join(f"{out}/core", f))

def write_parts(side, mods):
    blocks = [(n, module_block(n, mods[n])) for n in sorted(mods)]
    parts, current, size = [], [], 0
    for n, b in blocks:
        if current and size + len(b) > PART_LIMIT:
            parts.append(current)
            current, size = [], 0
        current.append(b)
        size += len(b)
    if current:
        parts.append(current)
    names = []
    where = "ServerScriptService > SpinCore" if side == "server" else "ReplicatedStorage > SpinCore"
    for i, chunk in enumerate(parts, 1):
        name = f"SpinCore_{side.capitalize()}_{i}"
        names.append(name)
        head = f'''--[[
	{name}  (ModuleScript)  -- part {i} of {len(parts)}
	PUT IT IN: {where}   (make a Folder named SpinCore there if it doesn't exist)

	Part of the Spin Battlegrounds {side} core, split up so pasting is quick.
	Loaded by Spin_{side.capitalize()}: don't put any code in front of this.
]]

return function(__modules, __require, __hasModule)
'''
        open(f"{out}/core/{name}.lua", "w").write(head + "".join(chunk) + "end\n")
    return names

def core_loader(side, names):
    roots = ('{ game:GetService("ServerScriptService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), workspace }' if side == "server"
             else '{ game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), workspace }')
    where = "ServerScriptService > SpinCore" if side == "server" else "ReplicatedStorage > SpinCore"
    other = "Client" if side == "server" else "Server"
    listed = ", ".join(f'"{n}"' for n in names)
    show = SHOW_SETUP if side == "client" else ""
    report = ('game:GetService("ReplicatedStorage"):SetAttribute("SpinServerSetupProblem", table.concat(__problems, "\\n"))' if side == "server"
              else '__showSetupProblem(table.concat(__problems, "\\n"))')
    extra_check = ''
    if side == "server":
        # Client parts / client scripts the players can't see.
        extra_check = r"""
for _, where in ipairs({ game:GetService("ServerScriptService"), game:GetService("ServerStorage") }) do
	for _, d in ipairs(where:GetDescendants()) do
		local n = d.Name
		if (n:match("^SpinCore_Client_%d+$") or n:match("_Client$")) and d:IsA("ModuleScript") then
			table.insert(__notes, n .. " is in " .. where.Name .. ", where players can't see it: move it to ReplicatedStorage.")
		end
	end
end
"""
    return f"""{show}
-- The core is split into ModuleScripts ({len(names)} parts) so it pastes quickly.
-- They're found by name ({where} is the tidy place for them). Anything
-- missing or wrong is shown ON SCREEN (and in Output), and Spin waits for it.
local __coreParts = {{ {listed} }}
local __problems = {{}}
local __notes = {{}} -- (not fatal: shown, but Spin still starts)
local function __findPart(name)
	for _, root in ipairs({roots}) do
		local found = root:FindFirstChild(name, true)
		if found then
			return found
		end
	end
	return nil
end
local __parts = {{}}
for _, partName in ipairs(__coreParts) do
	local part = __findPart(partName)
	local waited = 0
	while not part and waited < 10 do
		task.wait(0.5)
		waited = waited + 0.5
		part = __findPart(partName)
	end
	if not part then
		table.insert(__problems, "Missing " .. partName .. ": make a ModuleScript named " .. partName .. " in {where} and paste " .. partName .. ".lua into it.")
	elseif not part:IsA("ModuleScript") then
		table.insert(__problems, part:GetFullName() .. " is a " .. part.ClassName .. ": it must be a ModuleScript (delete it, insert a ModuleScript with the same name, paste the code in).")
	else
		__parts[partName] = part
	end
end
{extra_check}
if #__problems == 0 then
	for _, partName in ipairs(__coreParts) do
		local ok, install = pcall(require, __parts[partName])
		if ok and type(install) == "function" then
			local ok2, err = pcall(install, __modules, __require, __hasModule)
			if not ok2 then
				table.insert(__problems, partName .. " failed: " .. tostring(err))
			end
		else
			table.insert(__problems, partName .. " didn't load (was the whole file pasted in? is it the right file?): " .. tostring(install))
		end
	end
end
if #__problems > 0 then
	for _, p in ipairs(__problems) do
		warn("[Spin] " .. p)
	end
	warn("[Spin] Spin Battlegrounds can't start until the {side} setup is fixed (see above).")
	{report}
	return
end
if #__notes > 0 then
	for _, p in ipairs(__notes) do
		warn("[Spin] " .. p)
	end
	__problems = __notes
	{report}
end
"""

SHOW_SETUP = r"""
-- Setup problems (missing / misplaced scripts) are shown on screen too, so
-- they can't be missed. The server's come through a ReplicatedStorage attribute.
local function __showSetupProblem(text)
	if not text or text == "" then
		return
	end
	local player = game:GetService("Players").LocalPlayer
	local gui = player:WaitForChild("PlayerGui")
	local old = gui:FindFirstChild("SpinSetupProblem")
	local screen = old or Instance.new("ScreenGui")
	screen.Name = "SpinSetupProblem"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 100
	screen.IgnoreGuiInset = true
	local box = screen:FindFirstChild("Box") or Instance.new("TextLabel")
	box.Name = "Box"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromScale(0.7, 0.6)
	box.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
	box.BackgroundTransparency = 0.1
	box.TextColor3 = Color3.fromRGB(255, 230, 200)
	box.Font = Enum.Font.GothamBold
	box.TextScaled = true
	box.TextWrapped = true
	local current = box:GetAttribute("Lines") or ""
	if not current:find(text, 1, true) then
		current = current .. (current ~= "" and "\n" or "") .. text
	end
	box:SetAttribute("Lines", current)
	box.Text = "SPIN BATTLEGROUNDS ISN'T SET UP RIGHT\n\n" .. current
	local limit = box:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 22
	limit.Parent = box
	box.Parent = screen
	screen.Parent = gui
end
do
	local RS = game:GetService("ReplicatedStorage")
	task.spawn(function()
		__showSetupProblem(RS:GetAttribute("SpinServerSetupProblem"))
	end)
	RS:GetAttributeChangedSignal("SpinServerSetupProblem"):Connect(function()
		__showSetupProblem(RS:GetAttribute("SpinServerSetupProblem"))
	end)
end
"""

# The owner prefers ONE big Spin_Server / Spin_Client (set SPLIT_CORE = True to
# split the core into SpinCore_* ModuleScript parts instead).
SPLIT_CORE = False
if SPLIT_CORE:
    server_parts = write_parts("server", server_core)
    client_parts = write_parts("client", client_core)
    open(f"{out}/Spin_Server.lua", "w").write(bundle("server", SERVER_HEADER, {}, core_loader("server", server_parts) + SERVER_MAIN))
    open(f"{out}/Spin_Client.lua", "w").write(bundle("client", CLIENT_HEADER, {}, core_loader("client", client_parts) + CLIENT_MAIN))
else:
    os.rmdir(f"{out}/core")
    open(f"{out}/Spin_Server.lua", "w").write(bundle("server", SERVER_HEADER, server_core, SERVER_MAIN))
    open(f"{out}/Spin_Client.lua", "w").write(bundle("client", CLIENT_HEADER, client_core, CLIENT_MAIN))
for name, where in (("SpinConfig", "src/shared/SpinConfig.lua"), ("TuskConfig", "src/shared/TuskConfig.lua")):
    code = open(where).read()
    code = code.replace(f"({name}  (ReplicatedStorage.SpinShared.{name})", f"{name}  (ModuleScript in ReplicatedStorage)")
    code = code.replace(f"	{name}  (ReplicatedStorage.SpinShared.{name})", f"	{name}  (ModuleScript)\n	PUT IT IN: ReplicatedStorage")
    open(f"{out}/{name}.lua", "w").write(code)
# TuskConfig defaults: every script carries a copy of the TuskConfig sections
# it reads. If the place's ReplicatedStorage.TuskConfig is older than the
# script (a section missing), the copy fills it in and the Output window says
# to replace TuskConfig, instead of the script crashing on a nil section.
def _tusk_blocks():
    lines = open("src/shared/TuskConfig.lua").read().split("\n")
    blocks, cur, buf = {}, None, []
    for l in lines:
        m = re.match(r'^TuskConfig\.([A-Za-z_]\w*) = (.*)$', l)
        if cur is None and m:
            cur, buf = m.group(1), [l]
            if not m.group(2).rstrip().endswith("{"):
                blocks[cur] = "\n".join(buf)
                cur = None
            continue
        if cur is not None:
            buf.append(l)
            if l == "}":
                blocks[cur] = "\n".join(buf)
                cur = None
    return blocks
_TUSK_BLOCKS = _tusk_blocks()

def _defaults_helper(code):
    used, todo = set(), set(re.findall(r'TuskConfig\.([A-Za-z_]\w*)', code)) | set(re.findall(r'\bcfg\s*=\s*TuskConfig\.([A-Za-z_]\w*)', code))
    while todo:
        k = todo.pop()
        if k in used or k not in _TUSK_BLOCKS:
            continue
        used.add(k)
        todo |= set(re.findall(r'TuskConfig\.([A-Za-z_]\w*)', _TUSK_BLOCKS[k].split("=", 1)[1]))
    body = "\n".join(_TUSK_BLOCKS[k] for k in sorted(used))
    return (
        "local __withTuskDefaults\n"
        "do\n"
        "\tlocal defaults = (function()\n\t\tlocal TuskConfig = {}\n" + body + "\n\t\treturn TuskConfig\n\tend)()\n"
        "\tlocal warned = false\n"
        "\t__withTuskDefaults = function(cfg)\n"
        "\t\tif type(cfg) ~= \"table\" then\n\t\t\treturn defaults\n\t\tend\n"
        "\t\tfor k, v in pairs(defaults) do\n"
        "\t\t\tif cfg[k] == nil then\n"
        "\t\t\t\tcfg[k] = v\n"
        "\t\t\t\tif not warned then\n"
        "\t\t\t\t\twarned = true\n"
        "\t\t\t\t\twarn(\"[Spin] ReplicatedStorage.TuskConfig is older than this script (it has no TuskConfig.\" .. tostring(k) .. \"). Using the defaults built into the script for now: replace TuskConfig with the newest version.\")\n"
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\treturn cfg\n"
        "\tend\n"
        "end\n")

for d in [out] + ([f"{out}/core"] if SPLIT_CORE else []) + [f"{out}/characters"]:
    for f in sorted(os.listdir(d)):
        path = os.path.join(d, f)
        if not f.endswith(".lua") or f in ("TuskConfig.lua", "SpinConfig.lua"):
            continue
        code = open(path).read()
        if "__withTuskDefaults(" not in code:
            continue
        helper = _defaults_helper(code)
        m = re.search(r'^return function\(__modules, __require, __hasModule(?:, __expect)?\)\n', code, re.M)
        if m:
            code = code[:m.end()] + helper + code[m.end():]
        else:
            anchor = "local __modules = {}\n"
            assert anchor in code, f
            code = code.replace(anchor, anchor + helper, 1)
        open(path, "w").write(code)

# Size: Roblox Studio won't run a script of about 1 MB or more (Spin_Client
# passed 1,000,000 bytes and stopped running at all: no UI). The shipped
# Spin_Server / Spin_Client drop their comments and blank lines (the code is
# unchanged; the commented source is in src/ and in the vault), keeping the
# header that says where the script goes and the "-- START" marker.
def strip_comments(src):
    out, i, n = [], 0, len(src)
    head = re.match(r'--\[(=*)\[.*?\]\1\]', src, re.S)
    if head:
        out.append(head.group(0))
        i = head.end()
    while i < n:
        c = src[i]
        if c in "\"'":
            j = i + 1
            while j < n and src[j] != c:
                if src[j] == "\\":
                    j += 1
                elif src[j] == "\n":
                    break
                j += 1
            out.append(src[i:j + 1])
            i = j + 1
        elif c == "[" and re.match(r'\[(=*)\[', src[i:i + 64]):
            m = re.match(r'\[(=*)\[', src[i:i + 64])
            close = "]" + m.group(1) + "]"
            j = src.find(close, i + m.end())
            j = n if j < 0 else j + len(close)
            out.append(src[i:j])
            i = j
        elif src.startswith("--", i):
            m = re.match(r'--\[(=*)\[', src[i:i + 64])
            line_start = src.rfind("\n", 0, i) + 1
            if m:
                close = "]" + m.group(1) + "]"
                j = src.find(close, i + m.end())
                j = n if j < 0 else j + len(close)
                out.append("\x00" + ("\n" if "\n" in src[i:j] else " "))
                i = j
            else:
                j = src.find("\n", i)
                j = n if j < 0 else j
                text = src[i:j]
                if (i == line_start and text.startswith("-- START")) or text.startswith("--!"):
                    out.append(text)
                else:
                    out.append("\x00")
                i = j
        else:
            j = i + 1
            while j < n and src[j] not in "\"'[-":
                j += 1
            out.append(src[i:j])
            i = j
    # Drop only the lines that held nothing but a comment (blank lines inside
    # multi-line strings are left exactly as they are).
    lines = "".join(out).split("\n")
    kept = [l.replace("\x00", "") for l in lines if not ("\x00" in l and not l.replace("\x00", "").strip())]
    return "\n".join(kept)

MAX_SCRIPT_BYTES = 950000
for f in ("Spin_Server.lua", "Spin_Client.lua"):
    path = os.path.join(out, f)
    before = open(path).read()
    after = strip_comments(before)
    open(path, "w").write(after)
    print(f"{f}: comments stripped, {len(before.encode()) // 1024} KB -> {len(after.encode()) // 1024} KB")
for d in [out, f"{out}/characters"]:
    for f in sorted(os.listdir(d)):
        if f.endswith(".lua") and os.path.getsize(os.path.join(d, f)) > MAX_SCRIPT_BYTES:
            raise SystemExit(f"{f} is {os.path.getsize(os.path.join(d, f))} bytes: over {MAX_SCRIPT_BYTES}. Roblox won't run a script that big. Split it or trim it.")

for d in [out] + ([f"{out}/core"] if SPLIT_CORE else []) + [f"{out}/characters"]:
    for f in sorted(os.listdir(d)):
        if f.endswith(".lua"):
            print(os.path.relpath(os.path.join(d, f), out), os.path.getsize(os.path.join(d, f)) // 1024, "KB")

# Safety net: every script we ship must at least compile. (Uses lupa if it's
# installed; Luau-only syntax like `continue` and `+=` is rewritten first.)
try:
    from lupa import LuaRuntime
except ImportError:
    LuaRuntime = None
if LuaRuntime is not None:
    def _plain_lua(src):
        src = re.sub(r'\bcontinue\b', 'do end', src)
        return re.sub(r'(\w+(?:\.\w+|\[[^\]]+\])*)\s*([+\-*/]|\.\.)=\s*', lambda m: f"{m.group(1)} = {m.group(1)} {m.group(2)} ", src)
    _compile = LuaRuntime().eval("function(src, name) local f, err = load(src, '=' .. name) return err end")
    _broken = []
    for d in [out, f"{out}/characters"] + ([f"{out}/core"] if SPLIT_CORE else []):
        for f in sorted(os.listdir(d)):
            if f.endswith(".lua"):
                err = _compile(_plain_lua(open(os.path.join(d, f)).read()), f)
                if err:
                    _broken.append(err)
    if _broken:
        for e in _broken:
            print("SYNTAX ERROR:", e)
        raise SystemExit("Build produced scripts that don't compile (see above). Nothing should be shipped.")
    print("All shipped scripts compile.")

# Safety net: a name written twice in the same table (e.g. two characters'
# animations both called "T_M1_1") silently overwrites the first one.
def _duplicate_keys(path):
    found, cur, seen = [], None, {}
    for n, line in enumerate(open(path).read().split("\n"), 1):
        if re.match(r'^\S.*=\s*\{\s*$', line):
            cur, seen = line.strip(), {}
            continue
        if line.startswith("}"):
            cur = None
            continue
        if cur:
            m = re.match(r'^\t(\[[^\]]+\]|[A-Za-z_]\w*)\s*=', line)
            if m:
                k = m.group(1)
                if k in seen:
                    found.append(f"{os.path.relpath(path)}:{n}: '{k}' is already set on line {seen[k]}")
                else:
                    seen[k] = n
    return found
_dups = []
for _root, _dirs, _files in os.walk(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src")):
    for _f in sorted(_files):
        if _f.endswith(".lua"):
            _dups += _duplicate_keys(os.path.join(_root, _f))
if _dups:
    for e in _dups:
        print("DUPLICATE NAME:", e)
    raise SystemExit("A table sets the same name twice (see above); the second one silently replaces the first.")
print("No duplicate names in tables.")

# Safety net: a local function used ABOVE where it's defined is really a
# (nil) global at that point: calling it errors at runtime.
def _strip_block_comments(src):
    return re.sub(r'--\[(=*)\[.*?\]\1\]', lambda m: "\n" * m.group(0).count("\n"), src, flags=re.S)

def _used_before_defined(path):
    lines = _strip_block_comments(open(path).read()).split("\n")
    defs, fwd, found = {}, set(), []
    for n, line in enumerate(lines):
        m = re.match(r'^\s*local function ([A-Za-z_]\w*)', line)
        if m and m.group(1) not in defs:
            defs[m.group(1)] = n
        m = re.match(r'^\s*local ([A-Za-z_][\w, ]*)\s*$', line)
        if m:
            fwd.update(x.strip() for x in m.group(1).split(","))
    for name, at in defs.items():
        if name in fwd:
            continue
        pat = re.compile(r'(?<![\w.:])' + name + r'\s*\(')
        for n in range(at):
            code = lines[n].split("--")[0]
            if pat.search(code) and not re.search(r'local\s+' + name + r'\b', code):
                found.append(f"{os.path.relpath(path)}:{n + 1}: {name}() is called before its 'local function' on line {at + 1}")
                break
    return found
_early = []
for _root, _dirs, _files in os.walk(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src")):
    for _f in sorted(_files):
        if _f.endswith(".lua"):
            _early += _used_before_defined(os.path.join(_root, _f))
if _early:
    for e in _early:
        print("USED BEFORE DEFINED:", e)
    raise SystemExit("A local function is called before it's defined (see above); move it up.")
print("No local functions used before they're defined.")
