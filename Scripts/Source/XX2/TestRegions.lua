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
    for index, landing in ipairs({ { 1, 3 }, { 8, 10 }, { 10, 10 }, { 0, 0 } }) do
        assert(scene:showFloorTeleporter())
        asyncio.sleep(.45)
        local window = scene._windows._windowFloorTeleporter:get()
        local points = window:getTelepointsForMap("M8")
        assert(#points == 4)
        local position = points[index].position
        assert(position.x == landing[1] and position.y == landing[2])
        scene._windows:onFloorTeleporterConfirm("M8", position)
        asyncio.sleep(.75)
        local map = scene:getGameMap()
        local merchant = assert(map:getActorByTag("M8_4_6_h5"))
        assert(map:isActorVisibleOnMap(merchant) == (index <= 2))
        assert(scene.inst:getCurrentMapPath() == "M8.json")
        cap("Area" .. index)
        if index == 1 or index == 4 then
            local slot = index == 1 and 498 or 499
            SaveWindows.CaptureScreenSnapshot()
            Save.SaveSlot(slot, scene.inst, System.GetSavedScreenImage())
            local restored = assert(Save.LoadGame(Save.GetSavePath(slot)))
            scene:applyLoadedGame(restored)
            asyncio.sleep(.66)
            local restoredMap = scene:getGameMap()
            local restoredActor = assert(restoredMap:getActorByTag("M8_4_6_h5"))
            assert(restoredMap:isActorVisibleOnMap(restoredActor) == (index <= 2))
        end
    end
    Log.info("XX2 same-floor flight and save visibility passed")
end
return Check
