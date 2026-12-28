config.target = 'control-panel'

local dialogs = require('gui.dialogs')
local migration = reqscript('internal/control-panel/migration')

function test.migrate_reports_unwritable_files()
    local show_message = mock.func()
    local config_data = {commands={}, preferences={}}
    -- every open fails, so no old file is read and no file is written
    mock.patch({
        {io, 'open', mock.func()},
        {dialogs, 'showMessage', show_message},
    }, function()
        migration.migrate(config_data)
    end)
    expect.eq(4, show_message.call_count)
    for _, args in ipairs(show_message.call_args) do
        expect.eq('Error', args[1])
        expect.str_find('^Cannot open file for writing: "dfhack%-config/init/', args[2])
    end
    expect.table_eq({commands={}, preferences={}}, config_data)
end
