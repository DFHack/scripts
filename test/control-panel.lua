config.target = 'control-panel'

local common = reqscript('internal/control-panel/common')

function test.set_boolean_preference_from_string()
    local set_fn = mock.func()
    local data = {name='TEST_BOOL_PREF', default=false, set_fn=set_fn}
    local prefs = {}
    -- an in-memory config, so nothing is written to control-panel.json
    mock.patch(common, 'config', {data={preferences=prefs}}, function()
        common.set_preference(data, 'true')
        expect.eq(1, set_fn.call_count)
        expect.eq(true, set_fn.call_args[1][1])
        expect.eq(true, prefs.TEST_BOOL_PREF.val)
        expect.error_match('unknown value', curry(common.set_preference, data, 'maybe'))
        expect.eq(1, set_fn.call_count)
        expect.eq(true, prefs.TEST_BOOL_PREF.val)
    end)
end
