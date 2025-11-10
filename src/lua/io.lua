---------------------------------------------------------------- utils

local function log(arg) print("\131[HUDTIMER]\128: "..arg) end

local function compat(arg)
	if arg == hudtimer._FILEVERSION then return
	else log(string.format("file format version mismatch (given: %s, has: %s)", tostring(arg), hudtimer._FILEVERSION)) end
end

-------------------------------- table utils
-- very naive implementations

local function copy(arg)
	local t = {}
	for k,v in pairs(arg) do
		t[k] = v
	end
	return t
end

local function merge(a, b)
	for k,v in pairs(b) do
		a[k] = v
	end
	return a
end

local function compare(a, b)
	for k,v in pairs(a) do
		if not (a[k] == b[k]) then return false end
	end
	return true
end

--------------------------------  veerus!!

local function exists(path)
	local file = io.openlocal(path, "r")
	if file then
		file:close()
		return true
	else
		log("file at \""..path.."\" doesn't seem to exist")
		return false
	end
end

local function read(path)
	local file = io.openlocal(path, "r")
	local contents = file:read("*a")
	file:close()
	return contents
end

local function write(path, contents)
	local file = io.openlocal(path, "w+")
	file:write(contents)
	file:flush()
    file:close()
end

---------------------------------------------------------------- the

-------------------------------- initialization
local config, preset, constants, debug = hudtimer.config, hudtimer.preset, hudtimer.constants, hudtimer.debug
local cvars = {}

local wallclock = 0
local autosave = {
	interval = 5*TICRATE, 
	dirty = false, 
	lastsave = 0, --unused
	lastdirty = 0,
	
	config = {},
	preset = {},
}

-------------------------------- re-apply cvars
local function apply_cvars(arg)
	for k,v in pairs(arg) do
		local name = k == "enabled" and "hudtimer" or "hudtimer_"..k
		if cvars[name] then
			if type(v) == "boolean" then v = v and 1 or 0 end
			CV_Set(cvars[name], v)
		end
	end
end

-------------------------------- save universal config
local function save_general()
	log("saving preferences...")
	
	autosave.config = copy(config)
	local contents = copy(config)
	contents._fileversion = hudtimer._FILEVERSION
	
	write("client/hudtimer.cfg", json.encode(contents))
end

-------------------------------- save the actual preset
local function save_preset(player, arg)
	local arg = arg or config.preset
	log("saving preset \""..arg.."\"...")
	
	autosave.preset = copy(preset)
	local contents = copy(preset)
	contents._fileversion = hudtimer._FILEVERSION
	
	write("client/hudtimer_"..arg..".cfg", json.encode(contents))
end

-------------------------------- load a preset
local function load_preset(player, arg)
	local arg = arg or config.preset
	if not exists("client/hudtimer_"..arg..".cfg") then return end
	log("loading preset \""..arg.."\"...")
	
	local contents = json.decode(read("client/hudtimer_"..arg..".cfg"))
	compat(contents._fileversion)
	contents._fileversion = nil -- clean up
	preset = merge(preset, contents)
	apply_cvars(contents)
	autosave.preset = copy(contents)
end

-------------------------------- startup
local function init()
	print(string.format("\131HUDTIMER v%d.%d", hudtimer._VERSION[1], hudtimer._VERSION[2]))
	
	if exists("client/hudtimer.cfg") then
		log("loading preferences...")
		
		local contents = json.decode(read("client/hudtimer.cfg"))
		compat(contents._fileversion)
		contents._fileversion = nil -- clean up
		config = merge(config, contents)
		apply_cvars(contents)
		autosave.config = copy(contents)
	else
		save_general()
	end
	
	load_preset()
end

-------------------------------- autosave
local function save()
	autosave.dirty = false
	autosave.lastsave = wallclock
	if not compare(config, autosave.config) then save_general() end
	if config.preset_autosave and not compare(preset, autosave.preset) then save_preset() end
end

local function ThinkFrame()
	wallclock = $ + 1
	if autosave.dirty and wallclock > (autosave.lastdirty + autosave.interval) then
		save()
	end
end

local function GameQuit(exit) save() end

local function autosave_trigger()
	autosave.dirty = true
	autosave.lastdirty = wallclock
end

-------------------------------- register cvar shorthand
local function add_cvar(t)
	t.target = $ or preset
	
	local new = {}
	new.name = t.name == "enabled" and "hudtimer" or "hudtimer_"..t.name
	new.description = t.description or nil
	new.defaultvalue = t.target[t.name]
	new.flags = t.flags and CV_CALL|t.flags or CV_CALL|CV_SHOWMODIFONETIME
	new.func = function(cvar)
		t.target[t.name] = cvar.value
		autosave_trigger()
	end
	
	if t.toggle then
		new.defaultvalue = t.target[t.name] and 1 or 0
		new.PossibleValue = {off = 0, on = 1} -- i don't know why Cv_OnOff isn't working
		new.func = function(cvar)
			t.target[t.name] = cvar.value == 1
			autosave_trigger()
		end
	elseif t.range then
		new.PossibleValue = {MIN = t.range[1], MAX = t.range[2]}
	elseif t.enum then
		new.PossibleValue = t.enum
	elseif t.string then -- hehe
		new.func = function(cvar)
			t.target[t.name] = cvar.string
			autosave_trigger()
		end
	end
	
	cvars[new.name] = CV_RegisterVar(new)
end

-------------------------------- debug command
local function debugger(player, arg)
	arg = string.lower(tostring($))
	if arg == "0" or arg == "false" then arg = "off" end -- convenience
	
	if arg == "off" then
		for k,v in pairs(debug) do debug[k] = false end
		log("hudtimer_debug: DISABLED")
	elseif not (debug[arg] == nil) then
		debug[arg] = not $
		log(string.format("hudtimer_debug: %s %s", string.upper(arg), debug[arg] and "ENABLED" or "DISABLED"))
	else
		log("hudtimer_debug accepts following arguments:")
		print("    off - disable everything")
		print("    print - toggle displaying relevant info on screen")
		print("    green - toggle solid color background")
		print("    modifiers - toggle drawing modifier areas")
	end
end

---------------------------------------------------------------- configuration

-------------------------------- preset cvars

add_cvar({
	name = "enabled",
	description = "Enable the HUD timer",
	toggle = true,
})

add_cvar({
	name = "offsetx",
	description = "Horizontal offset of the timer. Right-aligned",
	range = {0, 999}
})

add_cvar({
	name = "offsety",
	description = "Vertical offset of the timer. Top-aligned",
	range = {0, 999}
})

add_cvar({
	name = "opacity",
	description = "Opacity of the timer",
	range = {1, 10}
})

add_cvar({
	name = "format",
	description = "Appearance of text on the timer",
	enum = constants.FORMATS,
})

add_cvar({
	name = "mode",
	description = "Appearance of the timer itself",
	enum = constants.MODES,
})

add_cvar({
	name = "inposition",
	description = "Show a countdown during POSITION!!",
	toggle = true,
})

add_cvar({
	name = "laptime",
	description = "Show your current lap time",
	enum = constants.LAPTIMES,
})

add_cvar({
	name = "laptime_list",
	description = "If lap times are set to display as a list, how many are maximum",
	range = {1, 10},
})

add_cvar({
	name = "splitscreen",
	description = "Appearance of the timer in splitscreen",
	enum = constants.SPLITSCREEN,
})

-------------------------------- config cvars

add_cvar({
	name = "preset",
	description = "Current preset name for saving. For use with different gametypes and such",
	target = config,
	flags = CV_SHOWMODIF,
	string = true,
})

add_cvar({
	name = "preset_autosave",
	description = "Auto save changes to your preset, instead of manually",
	target = config,
	flags = CV_SHOWMODIF,
	toggle = true,
})

-- hidden, but can still be set if you know what's up
add_cvar({
	name = "bgcolor",
	target = config,
	flags = CV_SHOWMODIF|CV_HIDDEN,
	range = {0, 255},
})

-------------------------------- commands

-- these two allow a parameter for a preset other than hudtimer_preset
COM_AddCommand("hudtimer_preset_save", save_preset, COM_LOCAL)
COM_AddCommand("hudtimer_preset_load", load_preset, COM_LOCAL)

COM_AddCommand("hudtimer_debug", debugger, COM_LOCAL)

---------------------------------------------------------------- who the fuck put michael jackson in the fridge
addHook("ThinkFrame", ThinkFrame)
addHook("GameQuit", GameQuit)

init()
