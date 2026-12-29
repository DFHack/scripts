config.target = 'item'

local item = reqscript('item')

local function fake_item(item_type)
    return {getType=function() return item_type end}
end

function test.condition_type()
    local weapon, armor = fake_item(df.item_type.WEAPON), fake_item(df.item_type.ARMOR)
    for _, match in ipairs{'weapon', df.item_type.WEAPON} do
        local conds = {}
        item.condition_type(conds, match)
        item.condition_type(conds, match, {negate=true})
        expect.true_(conds[1](weapon), match)
        expect.false_(conds[1](armor), match)
        expect.false_(conds[2](weapon), match)
        expect.true_(conds[2](armor), match)
    end
    expect.error_match('must be string or number', function() item.condition_type({}, true) end)
end
