local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Event = Engine.InjectedInputEvent
local Keys = {}
local pause = asyncio.sleep
function Keys.Send(name, shift)
    Engine.Input.injectEvent(Event.new({ type = Event.KEY_PRESSED, key = name, shift = shift or false }))
    pause(.07)
    Engine.Input.injectEvent(Event.new({ type = Event.KEY_RELEASED, key = name, shift = shift or false }))
    pause(.28)
end
function Keys.Run(s, cap)
    local w = s._windows
    local t = s.tower
    local function visible(handle)
        return handle:peek() and handle:get():getVisible()
    end
    for _, pair in ipairs({ { "W", "Blade" }, { "H", "Guard" }, { "L", "Help" }, { "P", "Trophy" } }) do
        Keys.Send(pair[1])
        assert(t.mode == pair[2], pair[1] .. " opens " .. tostring(t.mode))
        cap("Key" .. pair[1])
        Keys.Send("Escape")
        assert(not t.mode)
    end
    Keys.Send("D")
    assert(visible(w._windowEnemyBook), "D")
    Keys.Send("Enter")
    assert(visible(w._windowEnemyEncyclopedia), "Enc")
    cap("Encyclopedia")
    Keys.Send("Escape")
    pause(.3)
    for _, name in ipairs({ "LBracket", "RBracket" }) do
        Keys.Send(name)
        assert(visible(w._windowSaveLoad), name)
        cap(name)
        Keys.Send("Escape")
        pause(.3)
    end
    Keys.Send("LBracket", true)
    pause(.6)
    assert(not visible(w._windowSaveLoad))
    assert(t.mode == "Tip")
    Keys.Send("Enter")
    assert(not t.mode and s.player:getMoveEnabled())
    local hp = s.player.attributes.HP
    s.player:addAttr("HP", -11)
    Keys.Send("RBracket", true)
    pause(1)
    assert(s.player.attributes.HP == hp)
    Log.info("XX2 injected shortcuts passed")
end
return Keys
