local Core = require("GlobalCore")
local Keys = require("Source.XX2.TestKeys")
local Log = require("Global.Utils.Logging")
local Shops = require("Source.Utils.GameInstance.Shops")
local Test = {}
local pause = asyncio.sleep
function Test.Run(s, cap, touch, dismiss)
    local p, t, w = s.player, s.tower, s._windows
    local function shot(name)
        pause(.22)
        cap(name)
    end
    local function checkHUD()
        ---@type number | nil
        local endX
        for _, name in ipairs({ "Lv", "Health", "Attack", "Defense", "Xp", "Gold", "Yellow", "Blue", "Red" }) do
            local bounds = s._playerHUD.ui.controls[name]:getAbsoluteBounds()
            local x = bounds.position.x + bounds.size.x
            Log.info("XX2 HUD %s right %.1f", name, x)
            if endX then assert(math.abs(endX-x)<4,name) end
            endX = x
        end
    end
    local scale = Core.Display.getConfiguredScale()
    for _, value in ipairs({ 1, 1.5, 2 }) do
        Core.Display.applyScale(value)
        pause(.32)
        p:setAttr("HP", 12345)
        p:setAttr("GOLD", 333)
        p.xx.charge = 0
        s._playerHUD:refresh()
        shot("Empty" .. value)
        checkHUD()
        Keys.Send("D")
        Keys.Send("Enter")
        assert(w._windowEnemyEncyclopedia:get():getVisible())
        shot("Encyclopedia" .. value)
        Keys.Send("Escape")
        pause(.34)
        p:setAttr("HP", 98)
        p:setAttr("GOLD", 2)
        p.xx.charge = 20
        s._playerHUD:refresh()
        t:message("{XX_m_11_10_11_5_Name}", "{XX_m_11_10_11_5}", "h2")
        shot("Wrapped" .. value)
        checkHUD()
        Log.info("XX2 body %s", t.c.NpcBody:getString())
        t:finish(true)
        pause(.2)
    end
    p.xx.charge = 40
    s._playerHUD:refresh()
    shot("Full")
    touch(s, "M1_4_2_m32")
    local fight = assert(t.fight)
    fight.cooldown = 40
    for _, v in ipairs({ 0, .5, 1 }) do
        fight.energy = fight.unit.limit * v
        fight.charge = p.xx.maxcharge * v
        fight:refresh()
        shot("Battle" .. v)
    end
    fight:finish(false)
    Core.Display.applyScale(scale)
    pause(.35)
    local before = Shops.Decode(
        { { "M6.json", "M6_8_7_h8" }, { "M13.json", "M13_4_1_h3" }, { "M16.json", "M16_3_4_h8" } }
    )
    assert(#before == 1 and before[1][2] == "M13_4_1_h3")
    for _, event in ipairs({ { 6, "M6_8_7_h8" }, { 16, "M16_3_4_h8" }, { 13, "M13_4_1_h3" } }) do
        s:gotoMapAndPos("M" .. event[1] .. ".json", sf.Vector2i.new(1, 1), true)
        pause(.4)
        touch(s, event[2])
        if event[1] == 13 then
            dismiss(s)
            touch(s, event[2])
        end
        pause(.38)
        local shop = w._windowAttrShop:get()
        assert(not shop:isClosed())
        shop:closeByCancel()
        pause(.42)
    end
    assert(#s.inst:getShops() == 1)
    p:addItem("Teleport", 1)
    assert(s:showShopRecords())
    pause(.5)
    shot("KeysShop")
    Log.info("XX2 layout, gauges and merchants passed")
end
return Test
