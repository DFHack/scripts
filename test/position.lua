config.target = 'position'

local position = reqscript('position')

-- returns the time, date and month lines that position prints at the given tick
local function time_info(tick, tick_counter)
    local mock_print = mock.func()
    mock.patch({
        {df.global, 'cur_year_tick', tick},
        {df.global.adventure, 'tick_counter', tick_counter or 0},
        {dfhack.world, 'isAdventureMode', mock.func(tick_counter ~= nil)},
        {position, 'print', mock_print},
    }, position.print_time_info)
    return mock_print.call_args[2][1], mock_print.call_args[3][1]:sub(-6), mock_print.call_args[4][1]
end

function test.last_day_of_month()
    local time, date, month = time_info(28 * 1200 - 1)
    expect.eq('    The time is 23:58:48', time)
    expect.eq('-01-28', date)
    expect.eq('    It is the month of Granite, in early Spring.', month)
end

function test.first_day_of_month()
    local time, date, month = time_info(28 * 1200)
    expect.eq('    The time is 00:00:00', time)
    expect.eq('-02-01', date)
    expect.eq('    It is the month of Slate, in mid Spring.', month)
end

function test.last_tick_of_year()
    local _, date, month = time_info(403199)
    expect.eq('-12-28', date)
    expect.eq('    It is the month of Obsidian, in late Winter.', month)
end

function test.adventure_mode_counts_half_seconds()
    expect.eq('    The time is 23:59:59', (time_info(403199, 143)))
    expect.eq('    The time is 00:00:01', (time_info(0, 3)))
end
