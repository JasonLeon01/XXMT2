local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Keys = require("Source.XX2.TestKeys")
local Test = {}
local pause = asyncio.sleep

function Test.Run(scene, cap, touch)
    local t, w = scene.tower, scene._windows
    local function tip(label, file)
        assert(t.mode == "Tip" and t.c.Tip:getVisible(), file)
        assert(not t.c.Npc:getVisible() and not t.c.Self:getVisible(), "portrait panel left visible")
        assert(t.c.TipLabel:getString() == label, t.c.TipLabel:getString())
        assert(not scene.player:getMoveEnabled(), "movement during " .. file)
        cap(file)
        Keys.Send("Enter")
        assert(not t.mode and scene.player:getMoveEnabled(), "movement after " .. file)
        Log.info("XX2 %s %s", file, label)
    end
    local function dialogue(tag, label, file)
        touch(scene, tag)
        pause(.12)
        assert(t.c.Npc:getVisible())
        if file == "Gift" then
            local face = t.c.NpcFace
            local function pose(x, name)
                for _ = 1, 45 do
                    -- Sample in the middle of the pose, after the canvas has rendered it.
                    local phase = (t.portraitTime % t.portraitInterval) / t.portraitInterval
                    if face:getTextureRect().position.x == x and phase >= .4 and phase < .8 then
                        cap(name)
                        return
                    end
                    pause(0)
                end
                error(name)
            end
            pose(0, "ElderA")
            pose(96, "ElderB")
            pose(0, "ElderLoop")
        end
        for _ = 1, 7 do
            assert(t.mode == "Npc" or t.mode == "Self")
            Keys.Send("Enter")
        end
        tip(label, file)
    end
    scene:gotoMapAndPos("M2.json", sf.Vector2i.new(1, 7), true)
    pause(.5)
    dialogue("M2_2_7_h2", "取得随意门X3", "Gift")
    assert(scene.player.xx.door == 3)
    touch(scene, "M2_2_7_h2")
    pause(.4)
    local shop = w._windowAttrShop:get()
    assert(not shop:isClosed() and scene.player.xx.door == 3)
    local avatar = shop.ui.controls.Avatar
    local left = avatar:getTextureRect().position.x < 64
    for _ = 1, 90 do
        if (avatar:getTextureRect().position.x < 64) ~= left then break end
        pause(0)
    end
    assert((avatar:getTextureRect().position.x < 64) ~= left, "shop portrait")
    cap("DoorShop")
    shop:closeByCancel()
    pause(.5)
    local function saved(slot, file)
        pause(.8)
        assert(scene._playerHUD.ui.controls.Medal:getString() == "", "save text in HUD")
        tip("数据 " .. slot .. " 保存成功！", file)
        local data = assert(Save.LoadGame(Save.GetSavePath(slot)))
        assert(data:getVariable("door") == 3)
    end
    local nextSlot = Save.FindNextEmptySlot(500)
    Keys.Send("LBracket", true)
    saved(nextSlot, "QuickSave")
    for _, menu in ipairs({ false, true }) do
        if menu then
            assert(scene:openMenu())
            pause(.45)
            w._windowMenu:get():openSaveLoad()
        else
            Keys.Send("LBracket")
        end
        pause(.6)
        local window = w._windowSaveLoad:get()
        assert(window:getVisible())
        if menu then window:onTabSelected(1) end
        local slot = Save.FindNextEmptySlot(500)
        window:onSlotConfirm(slot - 1)
        saved(slot, menu and "MenuSave" or "ManualSave")
    end
    local enemy = assert(scene:getGameMap():getActorByTag("M2_2_9_m43"))
    scene:recordDestroyedActor(enemy)
    enemy:destroy()
    scene.player:setMapPosition(sf.Vector2f.new(1, 8))
    scene.player.faceX, scene.player.faceY = 0, 1
    local help = scene._playerHUD.ui.controls.HelpButton
    help:onClick(Engine.UiInputEventArguments.new({}))
    pause(.2)
    assert(t.c.Help:getVisible() and t.c.ShortcutButton3:getActive())
    t.c.ShortcutButton3:onClick(Engine.UiInputEventArguments.new({}))
    pause(.2)
    assert(t.mode == "Door" and t.c.DoorCount:getString() == "3")
    cap("DoorUse")
    Keys.Send("Down")
    assert(t.c.DoorNo:getVisible())
    cap("DoorCancel")
    Keys.Send("Enter")
    assert(not t.mode and scene.player.xx.door == 3)
    scene:gotoMapAndPos("M5.json", sf.Vector2i.new(1, 1), true)
    pause(.5)
    dialogue("M5_1_1_h2", "修理好黄金色羽根，按 F 就可启动能力。", "Feather")
    assert(scene.player:hasItem("Teleport"))
    Log.info("XX2 portrait and short messages passed")
end
return Test
