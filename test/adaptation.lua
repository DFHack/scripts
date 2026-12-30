config.target = 'adaptation'

function test.all_requires_fortress_mode()
    mock.patch(dfhack.world, 'isFortressMode', mock.func(false), function()
        expect.error_match('requires fortress mode', curry(dfhack.run_script, 'adaptation', '--all'))
    end)
end
