---------------------------------------------------------------- utils

local FRACUNIT = FRACUNIT -- i thought it'd be funny

-- why does srb2's min() only take two params
local function min(...)
	local lowest
	for k, v in ipairs({...}) do
		if not lowest or v < lowest then lowest = v end
	end
	return lowest
end

local function between(a, arg, b) return arg >= a and arg <= b end
local function clamp(a, arg, b) return max(a, min(b, arg)) end
local function wrap(min, arg, max) return arg > max and min or arg < min and max or arg end
local function remap(arg, a_min, a_max, b_min, b_max)
	return (arg - a_min) * (b_max - b_min) / (a_max - a_min) + b_min
end

local function findk(arg, result)
	for k,v in pairs(arg) do if v == result then return k end end
end

-- reverse iterate a table
local function ripairs(arg)
	return function(arg, i)
		i = i - 1
		if not (i == 0) then
			return i, arg[i]
		end
	end, arg, #arg + 1
end

-- i love incredibly niche functions
local function slicecentered(arg, center, size)
	local first = max(1, center - (size / 2))
	local last = min(#arg, first + size - 1)
	-- prevent overflow
	first = max(1, last - size + 1)
	
	local t = {}
	for i = first, last do
		table.insert(t, arg[i])
	end
	return t
end

local function validplayer(arg)
	return (arg and arg.valid and (not arg.spectator) and arg.mo and arg.mo.valid) and arg
end

local function color(v, arg) return v.getColormap(TC_RAINBOW, arg) end

local function drawCropped(v, x, y, patch, flags, sx, sy, w, h, colormap)
	v.setClipRect((x+sx)*FRACUNIT, (y+sy)*FRACUNIT, w*FRACUNIT, h*FRACUNIT, flags)
	v.draw(x, y, patch, flags, colormap)
	v.clearClipRect()
end

local drawString, stringWidth = customhud.CustomFontString, customhud.CustomFontStringWidth

---------------------------------------------------------------- testbed extravaganza

if 1 == 0 then
addHook("MapLoad", function()
	
end)

addHook("PreThinkFrame", function()
	--print(leveltime/TICRATE.." "..leveltime%TICRATE)
end)

hud.add(function(v, player, cam)
	
end, "game")
end

--[[ funny findings

leveltime always ticks
starttime is position, introtime is orbit cam before position

timer appears on introtime and slides from the right if top-right anchored

prethinkframe matches when using drawtimer 1

thinkframes don't work when the server is paused lol
hud code is tied to framerate but isn't interpolated

displayplayers is 0-indexed
consoleplayer isn't there in replays (debatable???)

...why does Cv_OnOff not work
and V_VFLIP too
is V_HUDTRANS even used for something? but it interferes with V_X0TRANS

hud code runs per each splitscreen player

mid-round addfile is funny because no laps seem to be recorded, but doesn't error
mid-round joining however works perfectly fine? (maybe because it's sending over the gamestate already)

PlayerThink straight up pauses when you lose a life in GT_VERSUS

no clue how to detect local players other than p1 being consoleplayer
what's up with player.splitscreenindex

something funny happens when you use setviews, as the spectator hud is showing but technically there's no displayplayer attached (well it seems to be consoleplayer but not ingame)

paused doesn't trigger when using pause menu in singleplayer

]]

--[[ how to test

i guess you don't

]]

--[[ known issues

- overlaps every vanilla hud element 
especially POSITION!! hud and on-screen messages
maybe make it half transparent if detected near those? somehow

- this mod forces your showviewpointtext console variable to 1
couldn't think if it's possible to cache and restore those

- timer sliding doesn't match the rest of the hud on unstable 35+ fps

- shows lap times in free cam
the game still assigns a displayplayer, doesn't look like there's an easy way

- timer doens't disappear on "HERE COMES A NEW CHALLENGER!" screen
mapreset timer isn't exposed to lua, so is getting the music playing
maybe it's possible to detect a current fade or stuff from player.karthud

- offset weirdness
looks odd when changing x offset in 3p+ due to trying to detect alignment
y offset (top screens specifically) behaves strangely when 4-5 in 3p+ splitscreen, and when 0-1 in 2p (3p+ too when hybrid)

- customhud library quirks
small fonts getting 1 added on x, due to negative kerning
recolors only green colored images, while TC_RAINBOW tints every color

]]

--[[ todo assorted sort of stream of consciousness

incredibly niche unaccounted situations: 
- local splitscreen while joining a server (should work but basically untested)
- level with no titlecard (mapheaderinfo[gamemap].lvlttl)
- others spectating p1 in local splitscreen
- hybrid 2p splitscreen in a sealed star (the progress bar is exactly in the middle, dummy)

mid-round joining doesn't do slidein properly, even though i tried to prevent that, there's a chance hudclock gets netsynced (it's the opposite actually, since slidetimer is tied to a player that's already long in game)
timer disappears when spectating alone
auto save timer doesn't tick when paused (put it in a hud hook)

no drawfill transparency (and cliprect for them) support in gl

what if i rework how offsets work so in actuality 19, 12 will be treated as 0, 0 and allows negative values
would help with setting up splitscreen too

maybe p3 in 3p should use same offsets as p1

clamp x, y to be current resolution?
maybe a "fake" anchor setting for the sole purpose if someone has timer on the left and changes resolutions constantly
let users apply alignleft and alignbottom?

lap times
for sprint maps (and duels) do between checkpoints? just without diffs (check for LF_SECTIONRACE in level flags)
an option to track checkpoints in general? (maybe mark them with ping font or list along with laps just without a number)
MMAPITEM or K_SPTEXP for a checkpoint icon (check all skincolors that map to V_GREENMAP)
maybe time attack support for lap list specifically (...i forgot, can you do time attack with lua mods??)
looks like 1 tic (?) difference is possible occasionally with my and vanilla lap times
for vs maybe it's possible to "predict" others' time by doing something like `player.realtime - prevlap.when` so that positions won't shift as actively (that would leave empty spots though)

stop the scoreboard timer once all the players have finished? (and no contest'd) (what about all spectating)
check for funny situations when scoreboard timer is not supposed to be there

show best lap even if no contest'd?
don't slide away the timer itself on race finish???
maybe for vanilla still flash the lap time and go away (wouldn't really be vanilla tho)
unfold the whole lap list? kinda dubious if there's 16 players, maybe not
...against everyone's best lap??

option for big sticker, thin font? what else fonts are there lmfao

stretch or tile(!) the middle of the sticker?? or allow setting a skincolor to bg somehow
maybe do offsets on big sticker programmatically, but for now they're hardcoded
K_STIKEN is the right end of the sticker (maybe not? to allow modding the original image)

maybe swap around the order of main.lua and io.lua
would anything bad happen if i keep using print() instead of CONS_Printf() per player
G_TicsToHours could be funny

duel mode margin boost time limit countdown???

hidden(?) cvar for ignoring modify conditions ??
separate presets for record attack and splitscreen??
"allowed" applying only to the timer itself?? sounds like a can of worms
what if modifiers were allowed to control a plethora of things like a second config? sounds painful to maintain version compatibility though

what's even considered a "normal" value in lua_profile 1

i may have gotten tunnel vision and missed some very obvious features

]]

---------------------------------------------------------------- preferably actual code

-------------------------------- constants
local FONT = {
	big = "TMFNT",
	thin = "TMFNS",
	small = "OPPRF",
	console = "STCFN",
	ping = "PINGF",
}
local FORMATS = {
	default = 0,
	seconds_ms = 1,
	seconds = 2,
	minutes = 3,
	tics = 4,
}
local MODES = {
	default = 0,
	small = 1,
	smaller = 2,
	minimal = 3,
	off = 4, -- huh
}
local LAPTIMES = {
	vanilla = 0,
	off = 1,
	show_below = 2,
	list_last = 3,
	list_vs = 4,
}
local SPLITSCREEN = {
	vanilla = 0,
	off = 1,
	per_player = 2,
	hybrid = 3,
}

local LAPTIME_DURATION = 5*TICRATE
local LAPTIME_INTRO = 3*2 -- 2 blinks
local LAPTIME_OUTRO = LAPTIME_DURATION - 3*3 -- 3 blinks
local LAPTIME_FLASH = 3*3
local khud_lapanimation = 7

local grey = 24
local black = 31

local SLIDELENGTH = TICRATE/4
local TOPLEFT = V_SNAPTOTOP|V_SNAPTOLEFT

-------------------------------- config
local config = {
	preset = "default",
	preset_autosave = false,
	bgcolor = grey,
}

local preset = {
	enabled = true,
	offsetx = 19,
	offsety = 12,
	opacity = 10,
	mode = MODES.default,
	format = FORMATS.default,
	inposition = true,
	laptime = LAPTIMES.show_below,
	laptime_list = 3,
	splitscreen = SPLITSCREEN.per_player,
}

-------------------------------- initialization
local conditions, active = hudtimer.conditions, {}
local countdowntime = 0 -- timestamp at which point 3, 2, 1, GO appears
local gametime, positiontime, hudclock = 0, 0, 0 -- tickers
local current = 0 -- the time value being tracked
local haslaps = true -- lap time display

-- can you help these lost variables find their home
local splitscreen, screennum = 1, 1 -- easier splitscreen tracking
local screenw, screenh = 320, 200
local timeprevframe = 0

local function time_nonestring(format)
	if format == FORMATS.default then
		return "--\'--\"--"
	elseif format == FORMATS.seconds_ms then
		return "---\"--"
	elseif format == FORMATS.seconds then
		return "---"
	elseif format == FORMATS.minutes then
		return "--\'--"
	elseif format == FORMATS.tics then
		return "----"
	end
end

local function time_tostring(arg, format)
	arg = clamp(0, arg, INT32_MAX)
	format = $ or FORMATS.default
	if arg == INT32_MAX then return time_nonestring(format) end
	
	local mm = G_TicsToMinutes(arg)
	local ss = G_TicsToSeconds(arg)
	local ms = G_TicsToCentiseconds(arg)
	local sss = arg / TICRATE -- aww, you're sweet
	local tics = arg -- hello, human resources?
	
	if format == FORMATS.default then
		return string.format("%02d\'%02d\"%02d", mm, ss, ms)
	elseif format == FORMATS.seconds_ms then
		return string.format("%03d\"%02d", sss, ms)
	elseif format == FORMATS.seconds then
		return string.format("%03d", sss)
	elseif format == FORMATS.minutes then
		return string.format("%02d\'%02d", mm, ss)
	elseif format == FORMATS.tics then
		return string.format("%04d", tics)
	end
end

-- i learned a new word today
local function place_ordinal(arg)
	if arg == 1 then
		return "st"
	elseif arg == 2 then
		return "nd"
	elseif arg == 3 then
		return "rd"
	else
		return "th"
	end
end

local function check_conditions(player)
	active = {block = {}, allow = {}, modify = {}}
	local allowed, modifiers = true, {}
	local arg = {
		screenw = screenw, screenh = screenh,
		splitscreen = splitscreen, screennum = screennum,
		player = player,
	}
	
	for name, func in pairs(conditions.block) do -- blocks go first, so that allows can override it later
		if func(arg) then allowed = false; table.insert(active.block, name) end
	end
	for name, func in pairs(conditions.allow) do
		if func(arg) then allowed = true; table.insert(active.allow, name) end
	end
	for name, func in pairs(conditions.modify) do
		local result = func(arg)
		if not (type(result) == "table") then continue end
		table.insert(active.modify, name)
		
		-- handle if a table contatins tables
		if type(result[1]) == "table" then
			-- global opacity/side for all contents
			local global = not (type(result[#result]) == "table") and result[#result] or nil
			for k,v in ipairs(result) do
				if not (type(v) == "table") then continue end
				v[5] = global
				table.insert(modifiers, v)
			end
		else
			table.insert(modifiers, result)
		end
	end
	return allowed, modifiers
end

local function apply_modifiers(v, x, y, opacity, modifiers)
	local ox, oy, w, h = 0, 0, screenw, screenh
	for i, rect in ipairs(modifiers) do
		local x1, y1, x2, y2 = rect[1], rect[2], rect[3], rect[4]
		local side = (rect[5] and type(rect[5]) == "string") and rect[5] or nil
		local opacity2 = (rect[5] and type(rect[5]) == "number") and rect[5] or nil
		
		if between(x1, x, x2) and between(y1, y, y2) then -- point in rectangle check
			if not opacity2 then
				-- distances to each side and to screen bounds
				-- which is essentially two rectangles
				local left = side == "left" and INT16_MIN or (x - x1) - (x1 - ox)
				local top = side == "top" and INT16_MIN or (y - y1) - (y1 - oy)
				local right = side == "right" and INT16_MIN or (x2 - x) - (w - x2)
				local bottom = side == "bottom" and INT16_MIN or (y2 - y) - (h - y2)
				
				-- lowest = closest
				local weighted = min(left, top, right, bottom)
				if weighted == left then
					x = x1
				elseif weighted == top then
					y = y1
				elseif weighted == right then
					x = x2
				elseif weighted == bottom then
					y = y2
				end
			else
				opacity = clamp(1, opacity + (10 - opacity2), 9) -- not sure if trying to ratio is worth it
			end
		end
	end
	return x, y, opacity
end

-- V_SLIDEIN recreation without snap flags
local function slideoffset(x, time)
	if time == 0 then return 0 end
	local screenw = splitscreen > 2 and screenw/2 or screenw
	
	time = (SLIDELENGTH - time)*FRACUNIT
	local progress = time / SLIDELENGTH
	local total = (screenw/2)*FRACUNIT
	
	local offset = progress < FRACUNIT and total - FixedMul(total, progress) or total
	return x < screenw/2 and -offset/FRACUNIT or offset/FRACUNIT
end

-------------------------------- the thing that it is
local function MapLoad(mapnum)
	countdowntime = max(0, starttime - 3*TICRATE)
	hudclock, timeprevframe = 0, 0
	haslaps = gametyperules & GTR_CIRCUIT and numlaps > 1
	
	for player in players.iterate do
		player.hudtimer = nil -- clean up
	end
end

-- note to self: thinkers don't run when the server is paused
local function PreThinkFrame()
	-- update tickers
	gametime = leveltime - starttime
	positiontime = countdowntime - leveltime
	current = 0
	
	-- update players
	-- (turns out there's a benefit to doing this instead of PlayerThink)
	for player in players.iterate do
		if not validplayer(player) then continue end
		player.hudtimer = $ or {slidetimer = 0, lap = 0,}
	
		-- update slide in/out timer
		local notitlecard = K_CheckBossIntro() or gametyperules & GTR_SPECIALSTART
		local slideout = player.exiting or player.pflags & PF_NOCONTEST
		if not slideout then
			player.hudtimer.slidetimer = max(0, ((notitlecard and 16 or 3*TICRATE) + SLIDELENGTH) - hudclock)
		else
			player.hudtimer.slidetimer = min(0, $ + 1)
		end
		
		-- update lap times
		if haslaps then
			local laps = player.hudtimer
			
			-- lap finished
			if laps.lap > 0 and player.latestlap > laps.lap then
				local i = laps.lap
				local prevlap = laps[i-1]
				
				local time = player.realtime - (prevlap and prevlap.when or 0)
				local lap = {
					i = i,
					time = time,
					diff = prevlap and (time <= prevlap.time and 1 or -1) or 0,
					when = player.realtime,
					-- current placement?
				}
				laps[i] = lap
			end
			
			laps.lap = player.latestlap
		end
	end
	
	-- update currently tracked time
	if preset.inposition and not (gametyperules & GTR_NOPOSITION) and between(introtime, leveltime, countdowntime) then
		current = positiontime
	end
	if leveltime > starttime then
		current = gametime
	end
end

---------------------------------------------------------------- :fire: the drawing code :fire:
local gfx, cached = {}, false
local reducevfx = false
local mode, format, laptime, laptime_list = 0, 0, 0, 0
local opacity, opacitybit = 0, 0

-------------------------------- giant fuck all debug overlay
local debug = {print = false, green = false, modifiers = false}
local maxw, curscreen, pressedtime = 0, 1, 0
local function debugger(v, t)
	if debug.modifiers then
		for i, rect in ipairs(t.modifiers) do
			local x1, y1, x2, y2 = rect[1], rect[2], rect[3], rect[4]
			v.drawFill(x1, y1, x2 - x1, y2 - y1, TOPLEFT|V_SPLITSCREEN|V_70TRANS|(i%2 == 1 and 34 or 133))
		end
		
		-- draw origin
		local x, y, flags = t.x, t.y, TOPLEFT|V_SPLITSCREEN|V_40TRANS|255
		v.drawFill(x-4, y, 4, 1, flags); v.drawFill(x+1, y, 4, 1, flags)
		v.drawFill(x, y-4, 1, 4, flags); v.drawFill(x, y+1, 1, 4, flags)
		v.drawFill(x, y, 1, 1, TOPLEFT|V_SPLITSCREEN|35) -- dot
	end
	if debug.print then
		-- cycle between screennums (sadly, p1 needs to be in-game)
		curscreen = min($, splitscreen)
		local available = validplayer(consoleplayer) and displayplayers[0] == consoleplayer
		local pressed = consoleplayer and (consoleplayer.cmd.buttons & BT_LUAA) or false
		pressedtime = pressed and $ + 1 or 0
		if pressedtime == 1 then curscreen = wrap(1, $ + 1, splitscreen) end
		if not (screennum == curscreen) then return end
		
		local sx, sy = v.dupx(), v.dupy()
		local flags = TOPLEFT|V_SMALLSCALEPATCH
		local x, y = 16, 40-8
		
		local function rect()
			if v.width() >= 800 then return end -- teehee (i can't do math for shit)
			local pad = 2
			v.drawFill(x/sx-pad, y/sy, maxw/sx+pad*2, 8/sy, flags|V_40TRANS|grey)
		end
		local function space() y = y + 8; rect() end
		local function add(...)
			y = y + 8
			local text = string.format(...)
			maxw = max($, v.stringWidth(text, flags, "thin"))
			rect()
			v.drawString(x, y, text, flags, "thin") -- maybe consider "small"
		end
		local function bool(var, arg) return var and "\131"..arg.."\128" or "\134"..arg.."\128" end
		
		rect()
		add("HUDTIMER v%d.%d", hudtimer._VERSION[1], hudtimer._VERSION[2])
		add("screen: %dx%d  splitscreen: %d  screennum: %d  %s", screenw, screenh, splitscreen, screennum, available and v.parseText(pressed and "<lua1_pressed>" or "<lua1>") or "")
		space()
		add("CONDITIONS")
		for mode, v in pairs(active) do
			for k,v in ipairs(active[mode]) do
				add("    %s: %s", string.upper(mode), v)
			end
		end
		add("MODIFIERS  size: %d", #t.modifiers)
		for i, v in ipairs(t.modifiers) do
			local x1, y1, x2, y2 = v[1], v[2], v[3], v[4]
			add("    %dx%d  (at  %d, %d)", x2 - x1, y2 - y1, x1, y1)
		end
		space()
		add("x: %d  y: %d  opacity: %d", screenw-preset.offsetx, preset.offsety, preset.opacity)
		add("OVERRIDES")
		add("    x: %d  y: %d  opacity: %d", t.x, t.y, 10-opacity)
		add("    mode: %s  format: %s  laptime: %s  laptime_list: %d", findk(MODES, mode), findk(FORMATS, format), findk(LAPTIMES, laptime), laptime_list)
		add("laptimeoffset: %d", t.laptimeoffset)
		space()
		add("%s  %s", bool(consoleplayer, "consoleplayer"), bool(netgame, "netgame"))
		add("%s  %s", bool(haslaps, "haslaps"), bool(reducevfx, "reducevfx"))
		space()
		add("leveltime: %d", leveltime)
		add("%s  %s  %s", bool(leveltime > introtime, "introtime: "..introtime), bool(leveltime > countdowntime, "countdowntime: "..countdowntime), bool(leveltime > starttime, "starttime: "..starttime))
		add("positiontime: %d  gametime: %d  current: %s", max(0, positiontime), max(0, gametime), current == gametime and "gametime" or (current == positiontime and "positiontime" or current))
		space()
		add("hudclock: %d  timediff: %d  accumulated: %d  dt: %d  skipped: %d", hudclock, t.timediff, t.accumulated, t.dt, leveltime-hudclock)
		local function player()
			if not t.player.hudtimer then return end
			space()
			add("PLAYER %s", t.player.name)
			add("splitscreenindex: %d", t.player.splitscreenindex)
			space()
			add("slidetimer: %d", t.player.hudtimer.slidetimer)
			if not haslaps then return end
			local laps = t.player.hudtimer
			local lap, state, timer = laps[#laps], "none", 0
			if lap then
				if laptime == LAPTIMES.show_below then
					if gametime < lap.when + LAPTIME_INTRO then state = "intro" else state = "idle" end
					if gametime > lap.when + LAPTIME_OUTRO then state = "outro" end
					if gametime > lap.when + LAPTIME_DURATION then state = "ended" end
					timer = max(0, (lap.when + LAPTIME_DURATION) - gametime)
				else
					if gametime < lap.when + LAPTIME_FLASH then state = "flash" else state = "idle" end
					timer = max(0, (lap.when + LAPTIME_FLASH) - gametime)
				end
			end
			space()
			add("LAPS  size: %d  tracked lap: %d  anim state: %s  %d", #laps, laps.lap, state, timer)
			for k, lap in ipairs(laps) do
				add("    #%d  time: %s  diff: %d  when: %s", lap.i, time_tostring(lap.time), lap.diff, time_tostring(lap.when))
			end
		end
		player()
		space()
		
	end
end

-------------------------------- scoreboard
local function scoreboard(v)
	drawString(v, 160, 8, time_tostring(current), FONT.console, nil, "center")
	
	if haslaps and not (laptime == LAPTIMES.off) and splitscreen == 1 then
		local laps = consoleplayer and consoleplayer.hudtimer
		local lap = laps and laps[#laps]
		if not lap then return end
		v.drawString(160 + 1, 8 + 8, "LAP: "..time_tostring(lap.time), V_AQUAMAP, "thin-center")
	end
end

-------------------------------- reusable functions
-- small sticker
local function drawstickersmall(v, x, y, w, flags)
	if mode == MODES.minimal then return end
	local padding = 2
	
	if splitscreen < 3 then
		v.draw(x - w - padding, y + 1, gfx.sticker, flags)
		v.draw(x + padding, y + 1, gfx.sticker, V_FLIP|flags)
	else
		if x < (screenw/2)/2 then -- left
			v.drawFill(x - w - padding - gfx.sticker.width, y + 1, gfx.sticker.width, 6, config.bgcolor|flags)
			v.draw(x + padding, y + 1, gfx.sticker, V_FLIP|flags)
		else -- right
			v.draw(x - w - padding, y + 1, gfx.sticker, flags)
			v.drawFill(x + padding, y + 1, gfx.sticker.width, 6, config.bgcolor|flags)
		end
	end
	
	v.drawFill(x - w - padding, y + 1, w + padding*2, 6, config.bgcolor|flags)
end

-- lap time diff arrow
local function drawdiffarrow(v, x, y, diff, flags, offset_up, offset_down)
	if diff == 0 then return end
	local arrow = diff == -1 and gfx.arrow_down or gfx.arrow_up
	local color = diff == -1 and color(v, SKINCOLOR_RUBY) or color(v, SKINCOLOR_MINT)
			  y = diff == -1 and y - (offset_down or 2) or y - (offset_up or 5)
	v.draw(x + 2, y, arrow, flags, color)
end

-- best lap time
local function drawbestlap(v, x, y, laps, flags, alignleft)
	local lap = laps[#laps]
	if laptime == LAPTIMES.show_below then
		if not reducevfx and gametime < lap.when + LAPTIME_INTRO and hudclock % 2 == 0 then return end
		if not reducevfx and gametime > lap.when + LAPTIME_OUTRO and hudclock % 2 == 0 then return end
		if gametime > lap.when + LAPTIME_DURATION then return end
	else
		if not reducevfx and gametime < lap.when + LAPTIME_FLASH and hudclock % 2 == 0 then return end
	end
	
	local sortedlaps = {}
	for i in ipairs(laps) do table.insert(sortedlaps, i) end
	table.sort(sortedlaps, function(a,b) return laps[a].time < laps[b].time end)
	local bestlap = laps[sortedlaps[1]]
	
	local font = splitscreen < 3 and FONT.small or FONT.ping
	local lapstring, text = time_tostring(bestlap.time, format), "Best:"
	local stringw = stringWidth(v, lapstring, font)
	local textw = v.stringWidth(text, flags, "thin")
	local w = stringw + textw + 1
	if alignleft then x = x + w end
	
	drawstickersmall(v, x, y, w, flags)
	drawString(v, x, y, lapstring, font, flags, "right")
	v.drawString(x - stringw - 1, y - 1, text, flags, "thin-right")
end

-- 3p+ splitscreen vanilla timer recreation
local function drawtimer4p(v, slidetimer)
	if not (slidetimer == 0) then return end
	for i=1, 2 do
		local x, y = screenw/2-1, i == 1 and 1 or screenh-9
		drawString(v, x, y, time_tostring(current, format), FONT.small, TOPLEFT, "center")
	end
end 

-------------------------------- moving parts
-- timer, big sticker
local function drawtimer(v, x, y, timerstring, flags, blink, align)
	local stringw = stringWidth(v, timerstring, FONT.big)
	local sticker = {
		w = gfx.sticker_big.width, h = gfx.sticker_big.height,
		left = 33, right = 13, -- offsets for the ends
	}
	if align == true or align == "left" then x = x + sticker.w end
	if align == "center" then x = x + stringw/2; y = y - sticker.h/3 end
	
	drawCropped(v, 
		x - stringw - sticker.left, y - 3, 
		gfx.sticker_big, flags, 
		0, 0, sticker.left, sticker.h
	)
	v.drawFill(x - stringw, y + 2, stringw - 3, 11, config.bgcolor|flags) 
	drawCropped(v, 
		x - (sticker.w - sticker.right) - 3, y - 3, 
		gfx.sticker_big, flags, 
		sticker.w - sticker.right, 0, sticker.right, sticker.h
	)
	
	if not blink then drawString(v, x, y, timerstring, FONT.big, flags, "right") end
end

-- timer, small sticker
local function drawtimersmall(v, x, y, timerstring, flags, blink, align)
	local thin = mode == MODES.small
	local font = thin and FONT.thin or FONT.small
	font = splitscreen > 2 and FONT.ping or $
	
	local stringw = stringWidth(v, timerstring, font)
	local w = stringw + gfx.icon.width + (thin and 1 or 0)
	local yoffset = thin and 4 or 0
	if align == true or align == "left" then x = x + w end
	if align == "center" then x = x + w/2; y = y - (gfx.icon.height + yoffset)/2 end
	
	drawstickersmall(v, x, y + yoffset, w, flags)
	v.draw(x - w - 1, y - 2 + yoffset, gfx.icon, flags)
	
	if not blink then drawString(v, x, y, timerstring, font, flags, "right") end
end

-- lap time, flash below
local function drawlaptime(v, x, y, lap, flags, alignleft)
	if not reducevfx and gametime < lap.when + LAPTIME_INTRO and hudclock % 2 == 0 then return end
	if not reducevfx and gametime > lap.when + LAPTIME_OUTRO and hudclock % 2 == 0 then return end
	if gametime > lap.when + LAPTIME_DURATION then return end
	
	local font = splitscreen < 2 and FONT.small or FONT.ping
	local lapstring = time_tostring(lap.time, format)
	
	local stringw = stringWidth(v, lapstring, font)
	local w = stringw + (gfx.flag.width - 1)
	if alignleft then x = x + w end
	
	drawstickersmall(v, x, y, w, flags|opacitybit)
	v.draw(x - w - 1, y - 1, gfx.flag, flags|opacitybit)
	
	drawString(v, x, y, lapstring, font, flags|opacitybit, "right")
	local opacitybit = min(3+opacity, 9)<<V_ALPHASHIFT
	drawdiffarrow(v, x, y, lap.diff, flags|opacitybit)
end

-- lap time, list last
local function drawlaptimelast(v, x, y, laps, flags, alignleft, alignbottom)
	local lap = laps[#laps]
	local blink = not reducevfx and gametime < lap.when + LAPTIME_FLASH and hudclock % 2 == 0
	local font = splitscreen < 2 and FONT.small or FONT.ping
	
	local i = 0
	for k, lap in ripairs(laps) do
		i = i + 1
		local ix = x
		if i > laptime_list then break end
		
		local lapstring, num = time_tostring(lap.time, format), tostring(lap.i)
		local stringw = stringWidth(v, lapstring, font)
		local numw = #num < 2 and 5 or 9
		
		local w = stringw + numw + 1
		if alignleft then ix = x + w + gfx.flag.width end
		local y = not alignbottom and y + 10*(i-1) or y - 10*(i-1)
		
		local function drawtext(trans) -- based???
			v.drawString(ix - stringw - 1, y - 1, num, flags|trans|V_ORANGEMAP, "thin-right")
			drawString(v, ix, y, lapstring, font, flags|trans, "right")
		end
		
		if i == 1 then
			if not blink then
				local w = w + gfx.flag.width
				
				drawstickersmall(v, ix, y, w, flags|opacitybit)
				v.draw(ix - w, y - 1, gfx.flag, flags|opacitybit)
				
				drawtext(opacitybit)
				local opacitybit = min(3+opacity, 9)<<V_ALPHASHIFT
				drawdiffarrow(v, ix, y, lap.diff, flags|opacitybit)
			end
		else
			if not (mode == MODES.minimal) then
				local bgtrans = min(i%2 == 1 and 7+opacity or 5+opacity, 9)<<V_ALPHASHIFT
				v.drawFill(ix - w, y + 5, w, 3, black|flags|bgtrans)
			end
			
			-- remap to 1-9 range (10% - 90%) for transparency
			local opacitybit = remap(i - 1, 1, min(#laps, laptime_list), 2, 8)
			opacitybit = min($+opacity, 9)<<V_ALPHASHIFT
			
			drawtext(opacitybit)
			local opacitybit = min(4+opacity, 9)<<V_ALPHASHIFT
			drawdiffarrow(v, ix, y, lap.diff, flags|opacitybit, 2, 4)
		end
	end
end

-- lap time, list against other players
local function drawlaptimevs(v, x, y, player, lap, flags, alignleft, alignbottom)
	local blink = not reducevfx and gametime < lap.when + LAPTIME_FLASH and hudclock % 2 == 0
	local font = splitscreen < 2 and FONT.small or FONT.ping
	
	local laprankings = {}
	for player in players.iterate do
		if not validplayer(player) then continue end
		if not player.hudtimer then continue end
		
		local theirlap -- search for the same lap as you
		for k,v in ipairs(player.hudtimer) do theirlap = v.i == lap.i and v or $ end
		
		table.insert(laprankings, theirlap and {
			player = player,
			place = 0,
			time = theirlap.time,
			diff = theirlap.diff,
		} or {time = INT32_MAX}) -- fill with empty spots for each missing player
	end
	
	table.sort(laprankings, function(a,b) return a.time < b.time end)
	
	local you, youi -- your indexes before and after the slice
	for i, ranking in ipairs(laprankings) do
		you = ranking.player == player and i or $
		ranking.place = i -- assign placements now, since that info will be lost later
	end
	
	local slice = slicecentered(laprankings, you, laptime_list)
	-- this is getting ridiculous
	for i, ranking in ipairs(slice) do youi = ranking.player == player and i or $ end
	local before, after = youi - 1, #slice - youi
	
	local i = 0
	--local iterator = not alignbottom and ipairs or ripairs
	for k, ranking in ipairs(slice) do
		i = i + 1
		local ix = x
		
		local lapstring = time_tostring(ranking.time, format)
		local place, ordinal = tostring(ranking.place), place_ordinal(ranking.place)
		local stringw = stringWidth(v, lapstring, font)
		local placew = #laprankings > 1 and (#place < 2 and 5 or 9) or -1
		local ordinalw = #laprankings > 1 and 8 or 0
		
		local w = stringw + placew + ordinalw + 1
		if alignleft then ix = x + w + gfx.flag.width end
		local y = not alignbottom and y + (10+1)*(i-1) or y - (10+1)*(i-1)
		
		local function drawtext(trans) -- based???
			if #laprankings > 1 then
				v.drawString(ix - stringw - 1, y - 1, ordinal, flags|trans|V_GRAYMAP, "thin-right")
				v.drawString(ix - stringw - ordinalw - 1, y - 1, place, flags|trans|V_AQUAMAP, "thin-right")
			end
			drawString(v, ix, y, lapstring, font, flags|trans, "right")
		end
		
		if i == youi then
			if not blink then
				w = w + gfx.flag.width
				
				drawstickersmall(v, ix, y, w, flags|opacitybit)
				v.draw(ix - w, y - 1, gfx.flag, flags|opacitybit)
				
				drawtext(opacitybit)
				local opacitybit = min(3+opacity, 9)<<V_ALPHASHIFT
				drawdiffarrow(v, ix, y, lap.diff, flags|opacitybit)
			end
		else
			w = w + 12 + 1
			
			if not (mode == MODES.minimal) then
				local bgtrans = min(i%2 == 1 and 7+opacity or 5+opacity, 9)<<V_ALPHASHIFT
				v.drawFill(ix - w, y + 5, w, 3, black|flags|bgtrans)
			end
			
			-- remap to 1-9 range (10% - 90%) for transparency
			local size = i - youi < 0 and before or after
			local opacitybit = remap(abs(i - youi), 1, size + 1, 2, 8)
			opacitybit = min($+opacity, 9)<<V_ALPHASHIFT
			
			if ranking.player then
				local minimapicon = v.getSprite2Patch(ranking.player.skin, "XTRA", 2)
				local skincolor = v.getColormap(TC_DEFAULT, ranking.player.skincolor)
				v.draw(ix - w, y - 2, minimapicon, flags|opacitybit, skincolor)
			end
			drawtext(opacitybit)
			local opacitybit = min(4+opacity, 9)<<V_ALPHASHIFT
			drawdiffarrow(v, ix, y, ranking.diff or 0, flags|opacitybit, 2, 4)
		end
	end
end

-------------------------------- the big one
local function draw(v, player, cam)
	-- always update values
	splitscreen, screennum = v.splitscreen() + 1, cam.pnum
	screenw, screenh = v.width()/v.dupx(), v.height()/v.dupy()
	reducevfx = CV_FindVar("reducevfx").value == 1
	
	if not cached then
		gfx = {
			sticker_big = v.cachePatch("K_STTIMW"),
			sticker = v.cachePatch("K_STIKE2"),
			icon = v.cachePatch("K_STTIMS"),
			flag = v.cachePatch("K_SPTLAP"),
			arrow_up = v.cachePatch("TMFNS041"),
			arrow_down = v.cachePatch("TMFNS040"),
		}
		cached = true
	end
	
	if not validplayer(player) then return end -- should i?
	if not preset.enabled then return end
	-- check conditions if allowed to show up and how
	local allowed, modifiers = check_conditions(player)
	if not allowed then return end
	
	-- initialization
	local slidetimer = player.hudtimer and player.hudtimer.slidetimer or 0
	local laps = player.hudtimer
	local lap = laps and laps[#laps]
	
	mode, format, laptime, laptime_list = preset.mode, preset.format, preset.laptime, preset.laptime_list
	local x, y = screenw - preset.offsetx, preset.offsety
	opacity = 10 - preset.opacity
	local vflags = TOPLEFT|V_SPLITSCREEN
	local laptimeoffset = 0
	
	-- i'm so sorry (for 3p+ splitscreen)
	CV_StealthSet(CV_FindVar("showviewpointtext"), 1)
	
	-- timer
	local function dotimer(x, y, flags, align)
		local timerstring = time_tostring(current, format)
		x = x + slideoffset(x, slidetimer)
		
		-- vanilla lap time behavior
		local blinktimer = false
		local lapanimation = player.karthud[khud_lapanimation]
		if (haslaps and lap) and laptime == LAPTIMES.vanilla and lapanimation > 0 then
			timerstring = time_tostring(lap.time, format)
			blinktimer = not ((lapanimation / 5) & 1)
		end
		
		if mode == MODES.default then
			laptimeoffset = 11 + 5
			drawtimer(v, x, y, timerstring, flags|opacitybit, blinktimer, align)
		elseif not (mode == MODES.off) then
			laptimeoffset = 11 + (mode == MODES.small and 4 or 0)
			drawtimersmall(v, x, y, timerstring, flags|opacitybit, blinktimer, align)
		end
	end
	
	-- lap time
	local function dolaptime(x, y, flags, alignleft, alignbottom)
		if laptime < LAPTIMES.show_below then return end
		if not (haslaps and lap) then return end
		
		laptimeoffset = not alignbottom and $ or -$
		
		-- show best lap on finish
		if player.exiting then
			local offset = splitscreen == 1 and 3 or 0 -- accomodate for "save replay" prompt on the finish tally
			laptimeoffset = not alignbottom and 11 + offset or -(11 + offset)
			local color = laptime == LAPTIMES.list_vs and V_AQUAMAP or V_ORANGEMAP
			
			drawbestlap(v, x, y + offset, laps, flags|opacitybit|color, alignleft)
		end
		
		if laptime == LAPTIMES.show_below then
			drawlaptime(v, x, y + laptimeoffset, lap, flags, alignleft)
		elseif laptime == LAPTIMES.list_last then
			drawlaptimelast(v, x, y + laptimeoffset, laps, flags, alignleft, alignbottom)
		elseif laptime == LAPTIMES.list_vs then
			drawlaptimevs(v, x, y + laptimeoffset, player, lap, flags, alignleft, alignbottom)
		end
	end
	
	-- push the timer out of areas to avoid overlap (or make transparent)
	local function domodifiers()
		x, y, opacity = apply_modifiers(v, x, y, opacity, modifiers)
		opacitybit = opacity<<V_ALPHASHIFT
	end
	
	if debug.green and screennum == 1 then v.drawFill(0, 0, 320, 200, 99) end -- what if it was green
	
	-- do the mario
	if splitscreen == 1 then
		domodifiers()
		dotimer(x, y, vflags)
		dolaptime(x, y, vflags)
	else
		-- vanilla splitscreen timers
		if preset.splitscreen == SPLITSCREEN.vanilla then
			mode = MODES.minimal
			format = FORMATS.seconds
			if not (laptime == LAPTIMES.off) then laptime = LAPTIMES.vanilla end -- vanilla doesn't do that though, hm
			
			if splitscreen == 2 then
				dotimer(screenw-3, screennum == 1 and 35 or screenh-42, TOPLEFT)
			else
				drawtimer4p(v, slidetimer)
			end
			
		-- per player and hybrid splitscreen timers
		elseif not (preset.splitscreen == SPLITSCREEN.off) then
			-- goes before cliprects
			if preset.splitscreen == SPLITSCREEN.hybrid and splitscreen > 2 then
				drawtimer4p(v, slidetimer)
			end
			
			-- the doohickey
			local w, h = screenw*FRACUNIT, screenh*FRACUNIT
			if splitscreen == 2 then
				v.setClipRect(0, screennum == 2 and h/2 or 0, w, h/2, TOPLEFT)
				y = remap(y, 0, screenh, 0, screenh/2)
			else
				v.setClipRect(screennum % 2 == 0 and w/2 or 0, screennum > 2 and h/2 or 0, w/2, h/2, TOPLEFT)
				x = remap(x, 0, screenw, 0, screenw/2)
				y = remap(y, 0, screenh, 0, screenh/2)
			end
			
			-- 2p
			if splitscreen == 2 then
				laptime_list = min($, 3)
				
				-- jank
				y = screennum == 1 and y or (screenh/2)-y-11
				domodifiers()
				
				if preset.splitscreen == SPLITSCREEN.per_player then
					mode = max($, MODES.small)
					
					dotimer(x, y - ((screennum == 2 and mode == MODES.small) and 6 or 0), vflags) -- ???
					
				elseif preset.splitscreen == SPLITSCREEN.hybrid then
					if laptime == LAPTIMES.vanilla then laptime = LAPTIMES.off end
					
					dotimer(screenw/2, screenh/2, TOPLEFT, "center")
					laptimeoffset = 0
				end
				
				dolaptime(x, y, vflags, false, screennum == 2)
				
			-- 3p and 4p
			else
				format = max($, FORMATS.seconds_ms)
				
				-- funkytown ii funkycity
				x = screennum % 2 == 1 and x or (screenw/2)-x
				y = screennum < 3 and y-2 or (screenh/2)-y-6
				domodifiers()
				local alignleft = x < (screenw/2)/2
				
				if preset.splitscreen == SPLITSCREEN.per_player then
					mode = max($, MODES.smaller)
					laptime_list = 1
					
					dotimer(x, y, vflags, alignleft)
					
				elseif preset.splitscreen == SPLITSCREEN.hybrid then
					laptime_list = min($, not player.exiting and 2 or 1)
				end
				
				dolaptime(x, y, vflags, alignleft, screennum > 2)
				
				-- viewpoint text replacement (i couldn't think of a better method)
				CV_StealthSet(CV_FindVar("showviewpointtext"), 0)
				if slidetimer == 0 and (replayplayback or not (player == consoleplayer and not player.spectator)) then
					v.drawString((screenw/2)/2, (screenh/2)-((9+3)*2), player.name, vflags|V_50TRANS, "thin-center")
				end
			end
			
			v.clearClipRect()
		end
	end
	
	-- update framerate dependent ticker
	-- do some plausible nonsense to detect frame drops and normalize them
	local dt = v.getDeltaTime()
	local timediff = leveltime - timeprevframe
	local accumulated = max(1, dt < FRACUNIT and (FixedMul(timediff*FRACUNIT, dt) + FRACUNIT/2)/FRACUNIT or 1)
	local paused = paused or ((not netgame and not replayplayback) and menuactive)
	if not paused and screennum == 1 then hudclock = $ + accumulated end
	timeprevframe = leveltime
	
	debugger(v, {
		player = player,
		modifiers = modifiers,
		x = x, y = y, laptimeoffset = laptimeoffset,
		dt = dt, timediff = timediff, accumulated = accumulated,
	})
end

---------------------------------------------------------------- off we go
addHook("MapLoad", MapLoad)
addHook("PreThinkFrame", PreThinkFrame)
hud.add(draw, "game")
hud.add(scoreboard, "scores")

hudtimer.config = config
hudtimer.preset = preset
hudtimer.constants = {
	FORMATS = FORMATS,
	MODES = MODES,
	LAPTIMES = LAPTIMES,
	SPLITSCREEN = SPLITSCREEN,
}
hudtimer.debug = debug
