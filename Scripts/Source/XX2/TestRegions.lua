-- This fixture visits every flight destination. It is separate from the three playthrough saves.
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Check = {}
function Check.Run(scene, cap)
    local game = Save.LoadGame(os.getenv("XX2_OUT") .. "/AllVisited.json")
    assert(game)
    scene:applyLoadedGame(game)
    asyncio.sleep(.7)
    for index, landing in ipairs({ { 1, 3 }, { 0, 0 } }) do
        assert(scene:showFloorTeleporter())
        asyncio.sleep(.45)
        local window = scene._windows._windowFloorTeleporter:get()
        local points = window:getTelepointsForMap("M8")
        assert(#points == 2)
        local position = points[index].position
        if index == 1 then
            -- Descending from 10F uses the 8F exit.
            assert(position.x == 8 and position.y == 10)
        else
            assert(position.x == landing[1] and position.y == landing[2])
        end
        scene._windows:onFloorTeleporterConfirm("M8", position)
        asyncio.sleep(.75)
        local map = scene:getGameMap()
        local merchant = assert(map:getActorByTag("M8_4_6_h5"))
        assert(map:isActorVisibleOnMap(merchant) == (index == 1))
        assert(scene.inst:getCurrentMapPath() == "M8.json")
        cap("Area" .. index)
        SaveWindows.CaptureScreenSnapshot()
        Save.SaveSlot(497 + index, scene.inst, System.GetSavedScreenImage())
        local restored = assert(Save.LoadGame(Save.GetSavePath(497 + index)))
        scene:applyLoadedGame(restored)
        asyncio.sleep(.66)
        local restoredMap = scene:getGameMap()
        local restoredActor = assert(restoredMap:getActorByTag("M8_4_6_h5"))
        assert(restoredMap:isActorVisibleOnMap(restoredActor) == (index == 1))
    end
    Log.info("XX2 same-floor flight and save visibility passed")
end
return Check
