config.target = 'fix/ownership'
config.mode = 'title' -- no units or buildings are loaded, so the test can add its own

local UNIT_ID = 1

local function owned_zone(id, zone_type)
    local zone = df.building_civzonest:new()
    zone.id = id
    zone.type = zone_type
    zone.assigned_unit_id = UNIT_ID
    return zone
end

function test.relinks_only_rooms_in_buildings_all()
    local units, buildings = df.global.world.units.all, df.global.world.buildings
    expect.eq(0, #units)
    expect.eq(0, #buildings.all)
    expect.eq(0, #buildings.other.ZONE_BEDROOM)

    local unit = df.unit:new()
    unit.id = UNIT_ID
    local bedroom = owned_zone(1, df.civzone_type.Bedroom)
    local tomb = owned_zone(2, df.civzone_type.Tomb)
    local pen = owned_zone(3, df.civzone_type.Pen)
    -- stands in for a deleted zone: a really deleted one would crash the tests instead of failing this one
    local unlisted = owned_zone(4, df.civzone_type.Bedroom)
    local chair = df.building_chairst:new()

    dfhack.with_finalize(function()
        units:resize(0)
        buildings.all:resize(0)
        buildings.other.ZONE_BEDROOM:resize(0)
        for _, obj in ipairs{unit, bedroom, tomb, pen, unlisted, chair} do obj:delete() end
    end, function()
        units:insert('#', unit)
        for _, bld in ipairs{bedroom, tomb, pen, chair} do buildings.all:insert('#', bld) end
        buildings.other.ZONE_BEDROOM:insert('#', bedroom)
        buildings.other.ZONE_BEDROOM:insert('#', unlisted)

        dfhack.run_script('fix/ownership')

        local ids = {}
        for _, zone in ipairs(unit.owned_buildings) do table.insert(ids, zone.id) end
        expect.table_eq({1, 2}, ids)
    end)
end
