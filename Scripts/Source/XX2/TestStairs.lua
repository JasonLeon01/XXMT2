-- Start one step away from each stair and let normal player movement trigger it.
local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local Keys = require("Source.XX2.TestKeys")
local Test = {}
local pause = asyncio.sleep
function Test.Run(scene, cap)
    local function points(key)
        return scene.inst:getTelepointsForMap(key)
    end
    local function cross(from, x, y, dx, dy, target)
        scene:gotoMapAndPos(from .. ".json", sf.Vector2i.new(x, y), true)
        pause(.35)
        local player = scene.player
        assert(player:MapMove(sf.Vector2i.new(dx, dy)), "step " .. from)
        pause(.92)
        local current = scene.inst:getCurrentMapPath()
        local cell = scene.player:getMapCell()
        Log.info("XX2 %s -> %s (%d,%d) points %d/%d", from, current, cell.x, cell.y, #points(from), #points(target))
        assert(
            current == target .. ".json" and cell.x == x + dx and cell.y == y + dy and scene.player:getMoveEnabled(),
            from
        )
    end
    assert(#points("M1") == 0, "starting a game must not unlock a stair")
    cross("M1", 4, 0, 1, 0, "M2")
    assert(#points("M1") == 1 and #points("M2") == 1)
    cross("M2", 5, 1, 0, -1, "M1")
    assert(#points("M1") == 1 and #points("M2") == 1, "deduplicate the return trip")
    scene:gotoMapAndPos("M12.json", sf.Vector2i.new(3, 4), true)
    pause(.4)
    assert(#points("M12") == 0, "loading a floor is not a stair crossing")
    cross("M12", 3, 4, 1, 0, "M13")
    assert(#points("M12") == 1 and #points("M13") == 1)
    cross("M13", 7, 4, -1, 0, "M12")
    cross("M13", 6, 0, 1, 0, "M12")
    cross("M12", 3, 4, 1, 0, "M13")
    scene.player:addItem("Teleport", 1)
    local path = os.getenv("XX2_OUT") .. "/Stairs.json"
    Save.SaveGame(path, scene.inst)
    scene:applyLoadedGame(assert(Save.LoadGame(path)))
    pause(.5)
    for _, key in ipairs({ "M12", "M13" }) do
        assert(#points(key) == 3, key)
    end
    for index, dest in ipairs({ { 4, 4 }, { 6, 4 }, { 7, 0 } }) do
        assert(scene:showFloorTeleporter())
        pause(.38)
        local w = scene._windows._windowFloorTeleporter:get()
        local found = w:getTelepointsForMap("M12")
        assert(#found == 3)
        local point = found[index].position
        assert(point.x == dest[1] and point.y == dest[2])
        local entries = w:getTelepointEntries("M12", found)
        assert(not entries[index][2]:match("M12_"), "internal tag shown to player")
        if index==1 then Keys.Send("Up") end
        assert(w:getCommandWindow():getCurrentMapKey() == "M12")
        Keys.Send("Enter")
        for _ = 2, index do
            Keys.Send("Down")
        end
        local selected = assert(w:getCurrentTelepoint())
        assert(selected.x == point.x and selected.y == point.y)
        cap("ThreeStairs" .. index)
        Keys.Send("Enter")
        pause(.4)
        local cell = scene.player:getMapCell()
        assert(scene.inst:getCurrentMapPath() == "M12.json" and cell.x == point.x and cell.y == point.y)
        assert(#points("M12") == 3)
    end
    local old = assert(Save.LoadGame("Review/Saves/Save_500.json"))
    assert(#old:getTelepointsForMap("M1") == 1)
    for n = 2, 9 do
        assert(#old:getTelepointsForMap("M" .. n) == 2, "legacy " .. n)
    end
    assert(#old:getTelepointsForMap("M10") == 1 and #old:getTelepointsForMap("M11") == 0)
    Save.SaveGame(path, old)
    local restored = assert(Save.LoadGame(path))
    for n = 1, 10 do
        local key = "M" .. n
        assert(#restored:getTelepointsForMap(key) == #old:getTelepointsForMap(key))
    end
    local multiple = assert(Save.LoadGame("Review/Saves/Save_492.json"))
    assert(#multiple:getTelepointsForMap("M12") == 1, "legacy save cannot identify which of three stairs was used")
    Log.info("XX2 legacy slots retained, unique links migrated once")
    Log.info("XX2 individual stair points passed")
end
return Test
