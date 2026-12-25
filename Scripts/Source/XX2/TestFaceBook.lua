local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Keys = require("Source.XX2.TestKeys")
local Test = {}
local pause = asyncio.sleep
local function tap(button)
    local r = button:getAbsoluteTouchHitBounds()
    local pos = sf.Vector2f.new(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
    button:onClick(Engine.UiInputEventArguments.new({ position = pos }))
    pause(.18)
end
local function click(button)
    local event = Engine.InjectedInputEvent
    local r = button:getAbsoluteBounds()
    for _, kind in ipairs({ event.MOUSE_MOVED, event.MOUSE_BUTTON_PRESSED, event.MOUSE_BUTTON_RELEASED }) do
        Engine.Input.injectEvent(event.new({
                type = kind,
                x = math.floor(r.position.x + r.size.x / 2),
                y = math.floor(r.position.y + r.size.y / 2),
            }))
        pause(.12)
    end
end
local function expect(actual, wanted)
    assert(actual == wanted, tostring(actual) .. " expected " .. tostring(wanted))
end
function Test.Run(s, cap, touch, dismiss)
    local t = s.tower
    local c = t.c
    local file = os.getenv("XX2_OUT") .. "/FirstVisit.json"
    local function go(key, x, y)
        s:gotoMapAndPos(key .. ".json", sf.Vector2i.new(x, y), true)
        pause(.5)
    end
    local function use(tag)
        touch(s, tag)
        pause(.29)
    end
    local first = "M3_11_11_h11"
    local rescue = "R25_8_10_h11"
    go("M3", 9, 10)
    use(first)
    cap("FirstBook")
    expect(dismiss(s), 9)
    Save.SaveGame(file, s.inst)
    s:applyLoadedGame(assert(Save.LoadGame(file)))
    pause(.6)
    use(first)
    expect(t.mode, "FaceBook")
    cap("BookShare")
    expect(c.ShareOption1:getString(), "前往盐铁桶子的空间")
    Keys.Send("Down")
    expect(t.bookIndex, 2)
    Keys.Send("Enter")
    assert(not t.mode and not s.player.xx.achievements.n24)
    go("M10", 5, 0)
    local function meet()
        for _, a in ipairs(s:getGameMap():getAllActors()) do
            local tag = a:getMapTag()
            if tag and tag:match("_h11$") then
                use(tag)
                return
            end
        end
        error("missing h11")
    end
    meet()
    expect(t.mode, "FaceBook")
    cap("BookFloor10")
    assert(c.BookWelcome:getString():find("看来你已经"))
    click(c.ShareHit2)
    assert(not t.mode)
    Log.info("XX2 book intro, save, floor message, space link and cancel passed")
    s:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_488.json")))
    pause(.65)
    local hp = s.player.attributes.HP
    use(rescue)
    cap("RescueIntro")
    assert(c.NpcBody:getString():find("1000"))
    expect(dismiss(s), 2)
    use(rescue)
    cap("BookRescue")
    expect(t.mode, "FaceBook")
    assert(c.BookRescue:getString():find("1000体力"))
    tap(c.RescueHit2)
    assert(c.BookRescue:getString():find("没有"))
    tap(c.RescueHit4)
    expect(s.player.attributes.HP, hp)
    tap(c.RescueHit3)
    assert(not t.mode)
    local actual = Engine.OpenWebView
    if os.getenv("XX2_TEST_WEB") == "live" then
        use(rescue)
        Keys.Send("Enter")
        Log.info("XX2 live WebView requested")
        pause(16)
        expect(s.player.attributes.HP, hp + 1000)
        expect(s.player.xx.rescues, 1)
        Log.info("XX2 book live launch passed")
        return
    end
    -- Exercise both host outcomes without opening external pages in the default suite.
    local accept = false
    local calls = 0
    Engine.OpenWebView = function (url)
        expect(url, "https://space.bilibili.com/8183775")
        calls = calls + 1
        return accept
    end
    use(rescue)
    tap(c.RescueHit1)
    expect(t.mode, "Tip")
    dismiss(s)
    expect(s.player.attributes.HP, hp)
    expect(s.player.xx.rescues, 0)
    accept = true
    for n = 1, 3 do
        use(rescue)
        tap(c.RescueHit1)
        expect(s.player.attributes.HP, hp + n * 1000)
        expect(s.player.xx.rescues, n)
    end
    Save.SaveGame(file, s.inst)
    s:applyLoadedGame(assert(Save.LoadGame(file)))
    pause(.6)
    use(rescue)
    tap(c.RescueHit1)
    expect(t.mode, "FaceBook")
    expect(calls, 4)
    cap("Exhausted")
    Keys.Send("Escape")
    go("R21", 5, 5)
    meet()
    cap("BookFloor21")
    tap(c.ShareHit1)
    expect(calls, 5)
    expect(s.player.attributes.HP, hp + 3000)
    assert(s.player.xx.achievements.n24 and not t.mode)
    Engine.OpenWebView = actual
    Log.info("XX2 book windows, decline, host failure, three rescues and cap passed")
end
return Test
