local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Log = require("Global.Utils.Logging")
local Keys = require("Source.XX2.TestKeys")
local Check = {}
function Check.Run(scene, cap)
    local base = os.getenv("XX2_OUT")
    for _, floor in ipairs({ 5, 7, 10 }) do
        local state = assert(Save.LoadGame(base .. "/WalkM" .. floor .. ".json"))
        scene:applyLoadedGame(state)
        asyncio.sleep(.7)
        assert(scene.inst:getCurrentMapPath() == "M" .. floor .. ".json")
        local idx = 490 + floor
        SaveWindows.CaptureScreenSnapshot()
        Save.SaveSlot(idx, scene.inst, System.GetSavedScreenImage())
        cap("SavePreview" .. floor)
        local reread = assert(Save.LoadGame(Save.GetSavePath(idx)))
        assert(reread:getVariable("kills") == state:getVariable("kills"))
    end
    Keys.Send("RBracket")
    local window = scene._windows._windowSaveLoad:get()
    asyncio.sleep(.7)
    window:onSlotConfirm(496)
    asyncio.sleep(1)
    assert(scene.inst:getCurrentMapPath() == "M7.json")
    cap("Restored")
    Log.info("XX2 review saves with thumbnails verified")
end
return Check
