-- Isolated review fixtures. Only slot 472 adds challenge enemies to the map.
local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Log = require("Global.Utils.Logging")
local Data = require("Global.Data")
local Test = {}
function Test.Run(scene, cap)
    local root = os.getenv("XX2_OUT")
    local function restore(name)
        local data = assert(Save.LoadGame(root .. "/" .. name .. ".json"))
        data:getVariables().pendingAwards = {}
        scene:applyLoadedGame(data)
        asyncio.sleep(.65)
    end
    local function go(map, x, y)
        scene:gotoMapAndPos(map .. ".json", sf.Vector2i.new(x, y), true)
        asyncio.sleep(.65)
    end
    local function write(slot)
        local map = scene.inst:getCurrentMapPath()
        assert(not scene.tower.mode and not scene.tower.unlock)
        cap("Slot" .. slot)
        SaveWindows.CaptureScreenSnapshot()
        Save.SaveSlot(slot, scene.inst, System.GetSavedScreenImage())
        local saved = assert(Save.LoadGame(Save.GetSavePath(slot)))
        assert(saved:getCurrentMapPath() == map)
        Log.info("XX2 review slot %d %s", slot, map)
    end
    restore("Side")
    write(481)
    restore("LastRelic")
    go("S10", 9, 10)
    write(480)
    restore("Trinity")
    go("R4", 8, 2)
    write(479)
    go("X7", 5, 5)
    write(478)
    for i, name in ipairs({ "Vault8", "Vault1", "Vault5", "Vault16" }) do
        restore("Trinity")
        if i == 1 then
            go("Vault8/_world", 13, 6)
        elseif i == 2 then
            go("Vault1/_world", 10, 14)
        elseif i == 3 then
            go("Vault5/_world", 6, 7)
        else
            go("Vault16/_world", 11, 6)
        end
        assert(scene.inst:getCurrentMapPath() == name .. "/_world.json")
        write(478 - i)
    end
    go("X14", 5, 5)
    scene.player.xx.iceBlock = true
    scene.player.xx.door = 20
    write(473)
    restore("Trinity")
    go("R25", 5, 8)
    for n = 86, 89 do
        local monster = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2.Enemies.BP_m" .. n, "Review_m" .. n))
        monster:setMapPosition(sf.Vector2f.new(n - 83, 7))
        scene:getGameMap():spawnActor(monster, "default")
        scene:recordAddedActor(monster)
    end
    asyncio.sleep(.5)
    write(472)
    scene:applyLoadedGame(assert(Save.LoadGame(Save.GetSavePath(472))))
    asyncio.sleep(.7)
    for n = 86, 89 do
        assert(scene:getGameMap():getActorByTag("Review_m" .. n))
    end
    Log.info("XX2 side saves passed")
end
return Test
