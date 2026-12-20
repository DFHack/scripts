-- load a save non-interactively - intended to be run on startup

local gui = require('gui')
local script = require('gui.script')

local folder_name = ({...})[1] or qerror("No folder name given")

local title = dfhack.gui.getViewscreenByType(df.viewscreen_titlest, 0) or
    qerror("Can't find the title screen")
-- the clicks below would land in Settings, Mods or a screen opened from the menu
local top = dfhack.gui.getDFViewscreen(true)
if not dfhack.gui.matchFocusString('title/Default', top) then
    qerror(("Close %s first"):format(dfhack.gui.getFocusStrings(top)[1]))
end
-- the focus string does not show these prompts
if title.deleting_savegame_game or title.deleting_savegame_world or title.deleting_region then
    qerror("Close the delete prompt first")
end

local function find_save(headers)
    for idx, header in ipairs(headers) do
        if header.filename_noext == folder_name then return idx, header end
    end
end

local _, save = find_save(title.savegame_header)
if not save then qerror("Can't find save: " .. folder_name) end
-- keep the world's ids, not the header: the title screen may rebuild its lists
local id1, id2 = save.world_header.id1, save.world_header.id2

local function wait_for(what, done)
    local deadline = dfhack.getTickCount() + 10000
    while not done() do
        if dfhack.getTickCount() > deadline then
            qerror("load-save: timed out waiting for " .. what)
        end
        script.sleep(1, 'frames')
    end
end

local function in_mode(mode)
    return function() return title.mode == mode end
end

local function loading()
    return dfhack.gui.getViewscreenByType(df.viewscreen_loadgamest, 0)
end

-- The title screen takes only mouse clicks. Its menu and lists start on the same
-- row and list entries are 3 rows tall with no gap between them, so scroll the
-- wanted entry to the top and click there (the spot ci/test.lua clicks).
local function click_top(what, done)
    local sw, sh = dfhack.screen.getWindowSize()
    local gps = df.global.gps
    gps.mouse_x = sw // 2
    gps.mouse_y = sh < 60 and 25 or (sh // 2) + 3
    gps.precise_mouse_x = gps.mouse_x * gps.tile_pixel_x
    gps.precise_mouse_y = gps.mouse_y * gps.tile_pixel_y
    gui.simulateInput(title, '_MOUSE_L')
    wait_for(what, done)
end

-- errors raised from here on are printed without the script name, so they add it
script.start(function()
    while title.mode ~= df.title_mode_type.MAIN_MENU do
        local mode = title.mode
        gui.simulateInput(title, 'LEAVESCREEN')
        wait_for("the main menu", function() return title.mode ~= mode end)
    end
    if title.menu_line_id[0] ~= df.main_choice_type.Continue then
        qerror("load-save: can't find the 'Continue active game' option")
    end
    click_top("the world list", in_mode(df.title_mode_type.CONTINUE_ACTIVE_WORLD))

    local world_idx
    for idx, world in ipairs(title.savegame_header_world) do
        if world.world_header.id1 == id1 and world.world_header.id2 == id2 then
            world_idx = idx
            break
        end
    end
    if not world_idx then qerror("load-save: can't find the world of save: " .. folder_name) end
    title.scroll_position_world_choice = world_idx
    click_top("the save list", in_mode(df.title_mode_type.CONTINUE_ACTIVE))

    local save_idx = find_save(title.savegame_header_game) or
        qerror("load-save: can't find save " .. folder_name .. " in its world")
    title.scroll_position_game_choice = save_idx
    click_top("the save to start loading", loading)
    print("Loading save: " .. folder_name)

    -- a wrong click would load another save, and a failed load ends without any other warning
    while loading() do script.sleep(1, 'frames') end
    local loaded = df.global.world.cur_savegame.save_dir
    if not dfhack.isWorldLoaded() then
        dfhack.printerr("load-save: " .. folder_name .. " did not load")
    elseif loaded ~= folder_name then
        dfhack.printerr(("load-save: loaded %s instead of %s"):format(loaded, folder_name))
    end
end)
