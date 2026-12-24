-- TestMain and TestStory build these fixtures in the isolated review profile.
local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Log = require("Global.Utils.Logging")
local Test = {}
local pause = asyncio.sleep
function Test.Run(scene, cap)
    local out = os.getenv("XX2_OUT")
    local function restore(name, tune)
        local data = assert(Save.LoadGame(out .. "/" .. name .. ".json"))
        data:getVariables().pendingAwards = {}
        if tune then
            local p = data:getPlayer()
            p:setAttr("LEVEL", 26)
            p:setAttr("ATK", 450)
            p:setAttr("DEF", 200)
            p:setAttr("HP", 2500)
            p.xx.achievements.n25 = true
            p.xx.door = 3
            p:addItem("KEY_Y", 3)
        end
        scene:applyLoadedGame(data)
        pause(.6)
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
    restore("M17", false)
    scene:gotoMapAndPos("M11.json", sf.Vector2i.new(9, 9), true)
    pause(.5)
    write(490)
    restore("M17", true)
    write(491)
    restore("M23_1", true)
    write(492)
    restore("M25", true)
    write(493)
    restore("ReturnM1")
    write(494)
    restore("KingDefeated")
    scene:gotoMapAndPos("M25.json", sf.Vector2i.new(5, 3), true)
    pause(.5)
    write(496)
    Log.info("XX2 main tower review saves passed")
end
return Test
