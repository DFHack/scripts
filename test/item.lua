config.mode = 'fortress'
config.target = 'item'

local item = reqscript('item')

function test.condition_position()
    local conds = {}
    item.condition_position(conds, xyz2pos(1, 2, 3))
    local here, carried = xyz2pos(1, 2, 3), xyz2pos(1, 2, 3)
    mock.patch({
        {dfhack.items, 'getPosition', function(pos) return pos.x, pos.y, pos.z end},
        {dfhack.items, 'getHolderUnit', function(it) return it == carried and {} or nil end},
        {dfhack.items, 'getContainer', mock.func()},
    }, function()
        expect.true_(conds[1](here))
        expect.false_(conds[1](xyz2pos(1, 2, 4)))
        expect.false_(conds[1](carried)) -- a creature on the tile carries it
    end)
    mock.patch(dfhack.items, 'getPosition', mock.func(), function() -- item has no position
        expect.false_(conds[1]({}))
    end)
end

function test.is_held_by_unit()
    local unit, bag, coin, loose = {}, {}, {}, {}
    local container = {[coin] = bag}
    mock.patch({
        {dfhack.items, 'getHolderUnit', function(it) return it == bag and unit or nil end},
        {dfhack.items, 'getContainer', function(it) return container[it] end},
    }, function()
        expect.true_(item.is_held_by_unit(bag))
        expect.true_(item.is_held_by_unit(coin)) -- inside a carried container
        expect.false_(item.is_held_by_unit(loose))
    end)
end

-- the test runner loads its own copy of gui.dwarfmode, so set the cursor itself
local function cursor_at(pos)
    local c = df.global.cursor
    return {c, 'x', pos and pos.x or -30000}, {c, 'y', pos and pos.y or -30000}, {c, 'z', pos and pos.z or -30000}
end

local function with_here(selected, cursor, held, fn)
    local cx, cy, cz = cursor_at(cursor)
    mock.patch({
        cx, cy, cz,
        {dfhack.gui, 'getSelectedItem', mock.func(selected)},
        {dfhack.items, 'getPosition', function() return 1, 2, 3 end},
        {dfhack.items, 'getHolderUnit', mock.func(held)},
        {dfhack.items, 'getContainer', mock.func()},
    }, fn)
end

function test.get_here_pos()
    with_here({}, xyz2pos(7, 8, 9), nil, function() -- selected item wins over the cursor
        expect.table_eq(xyz2pos(1, 2, 3), item.get_here_pos())
    end)
    with_here(nil, xyz2pos(7, 8, 9), nil, function()
        expect.table_eq(xyz2pos(7, 8, 9), item.get_here_pos())
    end)
    with_here({}, xyz2pos(7, 8, 9), {}, function()
        expect.error_match('carried by a creature', item.get_here_pos)
    end)
    with_here(nil, nil, nil, function()
        expect.error_match('needs a selected item', item.get_here_pos)
    end)
end

function test.here_needs_cursor_or_selected_item()
    local cx, cy, cz = cursor_at(nil)
    mock.patch({
        cx, cy, cz,
        {dfhack.gui, 'getSelectedItem', mock.func()},
    }, function()
        expect.error_match('needs a selected item', function()
            dfhack.run_script('item', 'count', '--here')
        end)
    end)
end

function test.here_filters_the_command()
    local _, on_ground = item.execute('count', {function(it) return it.flags.on_ground end}, {}, true)
    local selected = on_ground[1]
    local conds = {}
    item.condition_position(conds, xyz2pos(dfhack.items.getPosition(selected)))
    local here, everywhere = item.execute('count', conds, {}), item.execute('count', {}, {})
    expect.lt(here, everywhere, 'needs items on other tiles')
    mock.patch(dfhack.gui, 'getSelectedItem', mock.func(selected), function()
        local output = dfhack.run_command_silent('item', 'count', '--here')
        expect.eq(here, tonumber(output:match('%d+')))
    end)
end
