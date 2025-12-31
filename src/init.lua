-- game version check
if not (VERSION >= 2 and SUBVERSION >= 4) then
	local function notice() print(string.format("\131[HUDTIMER]\128: this mod requires at least Ring Racers v2.4 and won't do anything on v%d.%d, you should disable it", VERSION, SUBVERSION)) end
	
	addHook("MapLoad", notice)
	notice()
	return
end

dofile("libs/json.lua") -- borrowed from srb2 infinity by lat', it's really neat!!!
dofile("libs/customhud.lua") -- i didn't realize the entirety of ring racers ui scripting is being held up by sal
-- honorable mention to bean's dynamite derby hud code being a great reference

customhud.SetupFont("TMFNT", 0, 0, 12) -- big font
customhud.SetupFont("TMFNS", -1, 0, 6) -- thin font
customhud.SetupFont("OPPRF", -1, 0, 7) -- small font
customhud.SetupFont("STCFN", -1, 0, 8) -- monospace console font (for scoreboard)
customhud.SetupFont("PINGF", -1, 0, 5) -- ping font (for splitscreen)

rawset(_G, "hudtimer", {})
hudtimer._VERSION = {1,0}
hudtimer._FILEVERSION = 1
hudtimer.constants = {}
hudtimer.config = {}
hudtimer.preset = {}
hudtimer.conditions = {allow = {}, block = {}, modify = {}} -- use hudtimer.addcondition()
hudtimer.debug = {}

dofile("main.lua")
dofile("io.lua")
dofile("io_mods.lua")
