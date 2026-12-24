local Core = require("GlobalCore")
local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Keys = require("Source.XX2.TestKeys")
local Event = Engine.InjectedInputEvent
local pause = asyncio.sleep
local Test = {}

local function expect(actual, expected)
    assert(actual == expected, string.format("expected %s, got %s", tostring(expected), tostring(actual)))
end
local function center(rect)
    return sf.Vector2f.new(rect.position.x + rect.size.x / 2, rect.position.y + rect.size.y / 2)
end
local function mouse(control, hoverOnly)
    local pos = center(control:getAbsoluteBounds())
    local function send(kind)
        Engine.Input.injectEvent(Event.new({ type = kind, x = math.floor(pos.x), y = math.floor(pos.y) }))
        pause(.07)
    end
    send(Event.MOUSE_MOVED)
    if hoverOnly then return end
    send(Event.MOUSE_BUTTON_PRESSED)
    send(Event.MOUSE_BUTTON_RELEASED)
    pause(.21)
end
-- The desktop injector supplies mouse events only. Exercise the native
-- touch callback separately using its event shape, with no mouse button.
local function tap(control)
    assert(control:getVisible())
    local bounds = assert(control:getAbsoluteTouchHitBounds())
    local pos = center(bounds)
    assert(bounds:contains(pos))
    control:onClick(Engine.UiInputEventArguments.new({ position = pos }))
    pause(.38)
end
function Test.Title(scene, capture)
    local t = scene._ui
    local c = t.ui.controls
    local scale = Core.Display.getConfiguredScale()
    for _, value in ipairs({ 2, 1, 1.5 }) do
        Core.Display.applyScale(value)
        pause(.42)
        local bounds = c.Select2:getAbsoluteBounds()
        Log.info(
            "XX2 %.1fx load bounds %.1f %.1f %.1f %.1f", Core.Display.getScale(), bounds.position.x, bounds.position.y,
            bounds.size.x, bounds.size.y
        )
        mouse(c.Select2, true)
        expect(t.index, 2)
        mouse(c.Select2)
        assert(scene._windowSaveLoad:get():getVisible(), "click load")
        Keys.Send("Escape")
        pause(.2)
        assert(t.active)
        mouse(c.Select3)
        assert(scene._configWindow:get():isOpen(), "click settings")
        Keys.Send("Escape")
        pause(.2)
        mouse(c.Select4)
        assert(t.active and not t.story, "silver")
        expect(t.index, 4)
        capture("Silver" .. value)
        Keys.Send("Right")
        assert(t.index == 1, "stationary pointer should not override navigation")
    end
    Core.Display.applyScale(scale)
    pause(.4)
    tap(c.Select2)
    assert(scene._windowSaveLoad:get():getVisible())
    Keys.Send("Escape")
    pause(.2)
    tap(c.Select3)
    assert(scene._configWindow:get():isOpen())
    Keys.Send("Escape")
    pause(.2)
    tap(c.Select4)
    assert(t.index == 4)
    mouse(c.Select1)
    assert(t.story and t.first, "start click must not also skip the intro")
    mouse(c.Continue)
    assert(t.story and not t.first)
    tap(c.Continue)
    Log.info("XX2 native title buttons passed")
end
function Test.Run(scene, capture, touch)
    local t = scene.tower
    local c = t.c
    local hud = scene._playerHUD.ui.controls
    mouse(hud.MenuButton)
    assert(scene._windows._windowMenu:get():getVisible())
    Keys.Send("Escape")
    pause(.3)
    mouse(hud.HelpButton)
    assert(t.mode == "Help")
    capture("HelpButtons")
    mouse(c.ShortcutButton0)
    assert(scene._windows._windowEnemyBook:get():getVisible())
    Keys.Send("Escape")
    pause(.3)
    tap(hud.HelpButton)
    tap(c.HelpClose)
    assert(not t.mode)
    t:open("Trophy")
    mouse(c.Next)
    expect(t.index, 2)
    tap(c.Previous)
    assert(t.index == 1)
    mouse(c.TrophyClose)
    assert(not t.mode)
    t:open("Blade")
    mouse(c.BladeQuit)
    assert(not t.mode)
    t:open("Guard")
    pause(.15)
    tap(c.GuardQuit)
    assert(not t.mode)
    t:open("Reset")
    mouse(c.ConfirmNo)
    assert(not t.mode)
    touch(scene, "M1_8_2_h2")
    mouse(c.Continue)
    expect(t.mode, "Self")
    tap(c.Continue)
    expect(t.mode, "Npc")
    while t.mode do
        t:finish(true)
        pause(.06)
    end
    scene.player.xx.ki = 4
    touch(scene, "M1_4_2_m32")
    local battle = assert(t.fight)
    battle.cooldown = 30
    mouse(c.Critical)
    assert(battle.action == 1)
    battle.fatigue = 10
    tap(c.Breathe)
    assert(battle.fatigue < 10)
    battle.action = 0
    battle.v.equipped = true
    tap(c.SwordSkill)
    assert(battle.action == 2)
    mouse(c.Retreat)
    assert(not t.mode and not t.fight)
    Log.info("XX2 native button checks passed")
end
return Test
