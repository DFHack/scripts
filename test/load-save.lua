config.mode = 'title'
config.target = 'load-save'

function test.needs_a_folder_name()
    expect.error_match('No folder name given', function()
        dfhack.run_script('load-save')
    end)
end

-- reads the title screen's save list, so it fails if DF renames what the script uses there
function test.unknown_save()
    expect.error_match("Can't find save: no such save", function()
        dfhack.run_script('load-save', 'no such save')
    end)
end

-- the flag is set and restored within this call, before DF draws the prompt
function test.delete_prompt_open()
    local title = dfhack.gui.getViewscreenByType(df.viewscreen_titlest, 0)
    mock.patch(title, 'deleting_savegame_game', true, function()
        expect.error_match('Close the delete prompt first', function()
            dfhack.run_script('load-save', 'no such save')
        end)
    end)
end
