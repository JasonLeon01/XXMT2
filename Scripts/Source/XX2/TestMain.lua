local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Catalog = require("Source.XX2.Catalog")
local Test = {}
local pause = asyncio.sleep
function Test.Run(scene, cap, touch)
    local output = os.getenv("XX2_OUT")
    scene:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_500.json")))
    pause(.5)
    local function floor()
        return assert(scene.inst:getCurrentMapPath()):match("M%d+")
    end
    assert(floor() == "M10")
    local function visit(target, side)
        local from = floor()
        local dest = "M" .. target
        local map = scene:getGameMap()
        ---@type Source.XX2.Stair | nil
        local selected
        for _, step in ipairs(Catalog.stairs[from]) do
            local pos = sf.Vector2i.new(step.x, step.y)
            if step.target == dest and map:isCellVisible(pos) then
                if not side or step.targetSide == side then
                    selected = step
                    break
                end
            end
        end
        local edge = assert(selected, from .. " -> " .. dest)
        touch(scene, edge.tag)
        pause(.58)
        assert(floor() == dest, edge.tag .. " arrived " .. tostring(floor()))
        local cell = scene.player:getMapCell()
        assert(cell.x == edge.x and cell.y == edge.y, edge.tag)
        if side then
            for _, stair in ipairs(Catalog.stairs[dest]) do
                local pos = sf.Vector2i.new(stair.x, stair.y)
                assert(scene:getGameMap():isCellVisible(pos) == (stair.side == side), dest .. " side " .. side)
            end
        end
        Log.info("XX2 stairs %s -> %s %d,%d", edge.tag, dest, cell.x, cell.y)
        local key = dest .. (side and "_" .. side or "")
        cap(key)
        if dest=="M17" or dest=="M25" or dest=="M23" then Save.SaveGame(output.."/"..key..".json",scene.inst) end
    end
    for n = 11, 20 do
        visit(n)
    end
    for n = 21, 23 do
        visit(n, 2)
    end
    for n = 22, 21, -1 do
        visit(n, 2)
    end
    visit(20)
    for n = 21, 23 do
        visit(n, 1)
        local expected = n == 23 and 2 or 3
        assert(#scene.inst:getTelepointsForMap("M" .. n) == expected, "points " .. n)
    end
    visit(24)
    for n = 21, 23 do
        assert(#scene.inst:getTelepointsForMap("M" .. n) == #Catalog.stairs["M" .. n])
    end
    visit(25)
    assert(not scene:showFloorTeleporter(), "mage blocks flight")
    assert(#scene.inst:getVisitedMapPaths() == 25)
    Log.info("XX2 all main floors and upper routes passed")
end
return Test
