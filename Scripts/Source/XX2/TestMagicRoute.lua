-- Follow connected rooms through both directions of the stair maze.
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Data = require("Source.XX2.Catalog")
local Test = {}
local pause = asyncio.sleep
local steps = {
    "R25_4_6_f1", "R24_1_1_f1", "R23_4_11_f1", "R22_6_6_f1", "R21_10_2_f1", "R20_4_1_f1", "R19_1_1_f1", "R18_5_1_f1",
    "R17_3_3_f1", "R16_6_4_f1", "R15_6_7_f1", "R14_6_1_f1", "R13_7_8_f1", "R12_2_8_f1", "R11_7_1_f1", "R10_1_11_f1",
    "R9_1_1_f1", "R8_7_1_f2", "R9_11_1_f1", "R8_10_1_f1", "R7_11_1_f1", "R6_2_10_f1", "R5_10_2_f1", "R4_7_4_f1",
    "R3_5_6_f1", "R2_6_9_f1",
}
function Test.Run(scene, cap, touch, dismiss)
    local out = os.getenv("XX2_OUT")
    scene:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_496.json")))
    pause(.65)
    touch(scene, "M25_return_5_3_h2")
    dismiss(scene)
    touch(scene, "M25_return_6_2_d5")
    pause(.5)
    scene.player:setMapPosition(sf.Vector2f.new(5, 1))
    assert(scene.player:MapMove(sf.Vector2i.new(0, -1)))
    pause(1)
    assert(scene.inst:getCurrentMapPath() == "R25.json" and scene.inst:getCurrentRegion() == "Magic")
    assert(scene.player:getMapCell().y == 10)
    pause(3.6)
    local function save(key)
        local path = out .. "/" .. key .. ".json"
        cap(key)
        Save.SaveGame(path, scene.inst)
        local state = assert(Save.LoadGame(path))
        assert(state:getCurrentMapPath() == key .. ".json")
    end
    save("R25")
    local visited = { R25 = true }
    local function known(key, x, y)
        for _, point in ipairs(scene.inst:getTelepointsForMap(key)) do
            if point.position.x==x and point.position.y==y then return true end
        end
        return false
    end
    for _, tag in ipairs(steps) do
        local key = assert(tag:match("^(R%d+)_"))
        assert(scene.inst:getCurrentMapPath() == key .. ".json", tag)
        ---@type Source.XX2.Stair | nil
        local stair
        for _, edge in ipairs(Data.stairs[key]) do
            if edge.tag == tag then
                stair = edge
                break
            end
        end
        local point = assert(stair)
        assert(scene:getGameMap():isCellVisible(sf.Vector2i.new(point.x, point.y)), tag .. " hidden")
        touch(scene, tag)
        pause(.68)
        local cell = scene.player:getMapCell()
        assert(
            scene.inst:getCurrentMapPath() == point.target .. ".json" and cell.x == point.x and cell.y == point.y, tag
        )
        assert(known(key, cell.x, cell.y) and known(point.target, cell.x, cell.y), tag .. " telepoints")
        Log.info("XX2 %s -> %s (%d,%d)", tag, point.target, cell.x, cell.y)
        if not visited[point.target] then save(point.target) end
        visited[point.target] = true
    end
    for n = 1, 25 do
        assert(visited["R" .. n])
    end
    assert(not scene:showFloorTeleporter() and not scene:showShopRecords())
    Log.info("XX2 all 25 magic floors passed")
end
return Test
