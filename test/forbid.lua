config.mode = 'fortress'
config.target = 'forbid'

local function forbidden_ids()
    local ids, unforbidden = {}, 0
    for _, item in ipairs(df.global.world.items.other.IN_PLAY) do
        if item.flags.forbid then ids[item.id] = true else unforbidden = unforbidden + 1 end
    end
    return ids, unforbidden
end

function test.no_command_lists()
    local list_output, list_status = dfhack.run_command_silent('forbid', 'list')
    expect.eq(CR_OK, list_status)
    expect.ne('', list_output)
    local output, status = dfhack.run_command_silent('forbid')
    expect.eq(CR_OK, status)
    expect.eq(list_output, output)
end

function test.unknown_command()
    expect.error_match('Unknown command: foo', curry(dfhack.run_script, 'forbid', 'foo'))
end

function test.help_forbids_nothing()
    local before, unforbidden = forbidden_ids()
    expect.lt(0, unforbidden, 'needs an item that is not forbidden')
    dfhack.run_command_silent('forbid', 'all', '-h')
    local changed = 0
    for _, item in ipairs(df.global.world.items.other.IN_PLAY) do
        local was = before[item.id] or false
        if item.flags.forbid ~= was then
            item.flags.forbid = was -- put back what a failure changed
            changed = changed + 1
        end
    end
    expect.eq(0, changed)
end
