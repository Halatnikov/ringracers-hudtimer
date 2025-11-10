---------------------------------------------------------------- utils

local function log(arg) print("\131[HUDTIMER]\128: "..arg) end

local function validplayer(arg) return arg and arg.valid and (not arg.spectator) and arg.mo and arg.mo.valid end
local function playercount()
	local count = 0
	for p in players.iterate do count = $ + (validplayer(p) and 1 or 0) end
	return count
end

---------------------------------------------------------------- probably not utils

local conditions = hudtimer.conditions

local modes_string = ""
for k in pairs(conditions) do modes_string = $.."\""..k.."\" " end

--[[

hey check this out
you can control whether the timer is allowed to appear and what areas of the screen to not occupy from within your mods

conditions are checked every frame
"block" runs first, then does "allow" (to make exceptions for blocks), then "modify"

- "block" needs to return a boolean, if it's true then don't show timer
- "allow" needs to return a boolean, if it's true then yes show timer
- "modify" needs to return a table containing four points of a rectangle, meaning area of the screen to not overlap; it can be the following formats:
	- {left, top, right, bottom} 
	- {left, top, right, bottom, side} (an optional fifth string of which side to push into)
	- {left, top, right, bottom, opacity} (an optional fifth number of how opaque the timer should become (from 9 to 1))
	- {{left, top, right, bottom}, {left, top, right, bottom}} (a table containing multiple areas)
	- {{left, top, right, bottom}, {left, top, right, bottom}, opacity} (opacity/side applying globally to those areas)

it's recommended to leverage that the functions are called with a table parameter, containing:
- screenw and screenh (current resolution at 1x scale, to accomodate for non-green aspect ratios)
- splitscreen (total amount of split screens aka local players, 1-indexed)
- screennum (screen number that is currently running the hud code)
- player (running the hud code)

timer's origin is the top-right spot on its text
for splitscreen coordinates, everything gets treated as if it's player 1
use "hudtimer_debug modifiers" command to assist with modifier areas

]]
function hudtimer.addcondition(mode, name, func)
	assert(mode and conditions[mode], "hudtimer.addcondition: unknown mode given, only "..modes_string.." are accepted")
	assert(name and type(name) == "string", "hudtimer.addcondition: no name given or it's not a string")
	assert(func and type(func) == "function", "hudtimer.addcondition: no function given or it's not a function")
	local success, err = pcall(func, {screenw = 320, screenh = 200, splitscreen = 1, screennum = 1, player = consoleplayer})
	assert(success, "hudtimer.addcondition: your function is malformed? \n"..tostring(err))
	
	-- and after all of that
	log(string.format("%s \"%s\" condition - \"%s\"", conditions[mode][name] and "overwrote" or "added", mode, name))
	conditions[mode][name] = func
end

---------------------------------------------------------------- built-in conditions

-- block
hudtimer.addcondition("block", "not race gametype", function(t) return not (gametype == GT_RACE) end) -- ?
hudtimer.addcondition("block", "time attack", function(t) return modeattacking end)
hudtimer.addcondition("block", "gametype has time limit", function(t) return gametyperules & GTR_TIMELIMIT end)

-- allow
hudtimer.addcondition("allow", "sealed star in GP", function(t) return gametype == GT_SPECIAL and not modeattacking end)
hudtimer.addcondition("allow", "versus not in TA", function(t) return gametype == GT_VERSUS and not modeattacking end)

-- modify
hudtimer.addcondition("modify", "teams hud", function(t)
	return (teamplay and t.splitscreen == 1 and not t.player.exiting) and {t.screenw-150, 0, t.screenw, 40} 
end)

hudtimer.addcondition("modify", "sealed star name", function(t)
	return (gametype == GT_SPECIAL and not modeattacking) and {t.screenw-100, 0, t.screenw, 16} 
end)

hudtimer.addcondition("modify", "2p splitscreen", function(t)
	if not (t.splitscreen == 2 and (gametyperules & GTR_CIRCUIT and not (gametype == GT_SPECIAL))) then return end
	local screenh = t.screenh/2
	local duel = playercount() == 2 and not (mapheaderinfo[gamemap].levelflags & LF_SECTIONRACE) and (CV_FindVar("duel").value == 1 or t.player.duelscore > 0)
	
	if (teamplay or duel) and not t.player.exiting then
		local h = teamplay and 30 or 33
		return t.screennum == 1 and {t.screenw-86, 0, t.screenw, h, "bottom"} or {t.screenw-86, screenh-(h+11+2), t.screenw, screenh, "top"}
	else
		local w = playercount() < 10 and 33 or 50
		return t.screennum == 1 and {t.screenw-w, 0, t.screenw, 33} or {t.screenw-w, screenh-(33+11), t.screenw, screenh}
	end
end)

hudtimer.addcondition("modify", "4p teams", function(t)
	if not (t.splitscreen > 2 and teamplay and not t.player.exiting) then return end
	local screenw, screenh, w = t.screennum % 2 == 1 and t.screenw/2 or 0, t.screenh/2, 80/2
	return t.screennum < 3 and {screenw-w, 2, screenw+w, 25, "bottom"} or {screenw-w, screenh-(30+8), screenw+w, screenh-10, "top"}
end)

hudtimer.addcondition("modify", "4p hybrid preset", function(t)
	if not (t.splitscreen > 2 and hudtimer.preset.splitscreen == hudtimer.constants.SPLITSCREEN.hybrid) then return end
	local screenw, screenh, w = t.screennum % 2 == 1 and t.screenw/2 or 0, t.screenh/2, (52+7)/2
	return t.screennum < 3 and {screenw-w, 0, screenw+w, 10, "bottom"} or {screenw-w, screenh-(10+8), screenw+w, screenh, "top"}
end)

-------------------------------- whatever i felt like

hudtimer.addcondition("allow", "dynamite derby free play", function(t) 
	return bdd and gametype == GT_BDD and (bdd.numplayers <= 1 or mapheaderinfo[gamemap].typeoflevel == 0)
end)
