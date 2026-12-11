-- Workaround for the vanilla bug where viewscreen_dwarfmodest's repause
-- field (keyRepeat) is left uninitialized when the viewscreen is created.
-- The field inherits heap garbage; when nonzero, the first unpaused
-- all-clear logic tick writes pause_state = 1, immediately re-pausing the
-- game after the player's first manual unpause. The stray value only
-- survives visibly when "pause on load" is set, since the re-pause
-- machinery can't fire while the game is still paused.
--@ enable = true
--@ module = true

local GLOBAL_KEY = 'fix-repause'

enabled = enabled or false

function isEnabled()
    return enabled
end

local function persist_state()
    dfhack.persistent.saveSiteData(GLOBAL_KEY, {enabled=enabled})
end

-- zero the (potentially garbage-armed) repause field on the fortress mode
-- viewscreen. the only legitimate armer is the single-step key handler,
-- which sets repause together with pause_state=0 in the same feed call, so
-- it can never be armed-but-unconsumed across a map load.
local function clear_stray_repause()
    local vs = dfhack.gui.getViewscreenByType(df.viewscreen_dwarfmodest, 0)
    if vs then
        vs.keyRepeat = 0
    end
end

dfhack.onStateChange[GLOBAL_KEY] = function(sc)
    if sc == SC_MAP_UNLOADED then
        enabled = false
        return
    end

    if sc ~= SC_MAP_LOADED or df.global.gamemode ~= df.game_mode.DWARF then
        return
    end

    local persisted_data = dfhack.persistent.getSiteData(GLOBAL_KEY, {enabled=false})
    enabled = persisted_data.enabled

    if enabled then
        clear_stray_repause()
    end
end

if dfhack_flags.module then
    return
end

if df.global.gamemode ~= df.game_mode.DWARF or not dfhack.isMapLoaded() then
    dfhack.printerr('fix/repause only works in fortress mode')
    return
end

local args = {...}
if dfhack_flags and dfhack_flags.enable then
    args = {dfhack_flags.enable_state and 'enable' or 'disable'}
end

if args[1] == "enable" then
    enabled = true
    clear_stray_repause()
elseif args[1] == "disable" then
    enabled = false
elseif args[1] == "now" then
    clear_stray_repause()
    print("fix/repause - cleared repause flag")
    return
else
    local enabled_str = enabled and "enabled" or "disabled"
    print("fix/repause is currently " .. enabled_str)
    return
end

persist_state()
