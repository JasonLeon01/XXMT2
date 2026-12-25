-- TestMagicRoute supplies real stair transfers, without grinding the intervening battles.
local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Log = require("Global.Utils.Logging")
local Test = {}
function Test.Run(scene, cap)
    local out = os.getenv("XX2_OUT")
    for i, n in ipairs({ 25, 21, 11, 8, 3, 1, 25 }) do
        local slot = 489 - i
        local map = "R" .. n .. ".json"
        local data = assert(Save.LoadGame(out .. "/" .. map))
        local v = data:getVariables()
        v.pendingAwards = {}
        if slot == 482 then
            -- The original 496 fixture defeated the entrance slime. Stage the alternate choice.
            for path, tag in pairs({ ["M1.json"] = "M1_4_2_m32", ["R25.json"] = "R25_1_3_m33" }) do
                local gone = data:getDestroyedActors(path)
                table.remove(gone, assert(table.index(gone, tag)))
            end
            local gone = data:getDestroyedActors("R25.json")
            local trigger = table.index(gone, "R25_1_4_f5")
            if trigger then table.remove(gone,trigger) end
        elseif n < 25 then
            local p = data:getPlayer()
            p:setAttr("LEVEL", 65)
            p:setAttr("ATK", 2800)
            p:setAttr("DEF", 1800)
            p:setAttr("HP", 15000)
            p:setAttr("GOLD", 2000)
            p:addItem("KEY_Y", 25)
            p:addItem("KEY_B", 9)
            p:addItem("KEY_R", 7)
            v.princessHP, v.princessDef = 5000, 205
            v.door, v.bag = 10, true
            p:addItem("Herb", 5)
            p:addItem("StrongHerb", 5)
            for _, key in ipairs({ "g3", "n25", "n38", "n10", "n37" }) do
                v.achievements[key] = true
            end
        end
        scene:applyLoadedGame(data)
        asyncio.sleep(.75)
        if slot == 482 then
            scene.player:setMapPosition(sf.Vector2f.new(0, 3))
            scene:getGameMap():updateActorOccupancy(scene.player)
            assert(scene:getGameMap():getActorByTag("R25_1_3_m33"))
            asyncio.sleep(.3)
        end
        assert(not scene.tower.mode and not scene.tower.unlock)
        cap("Slot" .. slot)
        SaveWindows.CaptureScreenSnapshot()
        Save.SaveSlot(slot, scene.inst, System.GetSavedScreenImage())
        local saved = assert(Save.LoadGame(Save.GetSavePath(slot)))
        assert(saved:getCurrentMapPath() == map)
        Log.info("XX2 review slot %d %s", slot, map)
    end
    Log.info("XX2 magic review saves passed")
end
return Test
