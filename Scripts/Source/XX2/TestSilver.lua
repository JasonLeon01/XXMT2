local Engine = require("Engine")
local Data = require("Global.Data")
local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local Keys = require("Source.XX2.TestKeys")
local Test = {}
local pause = asyncio.sleep
local Event = Engine.InjectedInputEvent
local function mouse(c, click)
    local rect = c:getAbsoluteBounds()
    local function event(kind)
        Engine.Input.injectEvent(Event.new({
                type = kind,
                x = math.floor(rect.position.x + rect.size.x / 2),
                y = math.floor(rect.position.y + rect.size.y / 2),
            }))
        pause(.05)
    end
    if not click then event(Event.MOUSE_MOVED) end
    if click then
        event(Event.MOUSE_BUTTON_PRESSED)
        event(Event.MOUSE_BUTTON_RELEASED)
    end
end
local function tap(control)
    local r = control:getAbsoluteTouchHitBounds()
    local pos = sf.Vector2f.new(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
    control:onClick(Engine.UiInputEventArguments.new({ position = pos }))
end
function Test.Run(s, cap, touch, dismiss)
    local out = os.getenv("XX2_OUT")
    local function go(map, x, y)
        s:gotoMapAndPos(map .. ".json", sf.Vector2i.new(x, y), true)
        pause(.55)
    end
    local function load(name)
        s:applyLoadedGame(assert(Save.LoadGame(out .. "/" .. name .. ".json")))
        pause(.6)
        return s.player
    end
    local function actor(tag)
        return s:getGameMap():getActorByTag(tag)
    end
    ---@return Source.XX2.Trial, Source.XX2.Battle
    local function start(tag)
        touch(s, tag)
        pause(.27)
        local b = assert(s.tower.fight, tag)
        return assert(b.trial), b
    end
    local function win(t, b)
        assert(b.hp == 0 and b.life > 0, t.kind)
        if b.state=="playing" then b:tick(.4) end
        if b.state=="win" then b:tick(.5) end
        pause(.19)
        assert(not s.tower.fight)
        Log.info("XX2 special %d victory", t.kind)
    end
    load("Side")
    touch(s, "S1_7_3_m37")
    assert(not s.tower.fight and s.tower.mode == "Tip")
    dismiss(s)
    local p = load("Trinity")
    go("R4", 8, 2)
    local function lane(actual, n)
        assert(actual == n, tostring(actual))
    end
    local c = s.tower.c
    local before = p.attributes.HP
    local t, b = start("R4_9_4_m36")
    mouse(c.Lane5, false)
    lane(t.lane, 5)
    tap(c.Lane2)
    lane(t.lane, 2)
    Keys.Send("Left")
    lane(t.lane, 1)
    Keys.Send("Num3")
    lane(t.lane, 2)
    t.objects = { { lane = 2, color = 0, y = 189 } }
    t:step()
    assert(b.life == before - 50)
    Keys.Send("Q")
    assert(p.attributes.HP == before and actor("R4_9_4_m36"))
    t, b = start("R4_9_4_m36")
    -- Drive the actual random stream. Avoid debris while catching each part.
    for _ = 1, 4000 do
        ---@type { color: integer, lane: integer } | nil
        local first = t.objects[1]
        if t.aim then break end
        if first then
            if first.color == t.assembled + 1 then
                t:steer(first.lane)
            elseif first.lane == t.lane then
                t:steer(first.lane % 5 + 1)
            end
        end
        t:step()
    end
    assert(t.aim, "sword")
    t:steer(t.aim)
    t:draw()
    pause(.04)
    cap("SwordReady")
    tap(c.SwordKey2)
    b:tick(1)
    win(t, b)
    assert(actor("R4_9_4_m36_i43"))
    touch(s, "R4_9_4_m36_i43")
    dismiss(s)
    assert(p.xx.silverCoin > 0)
    t, b = start("R4_7_2_m37")
    local function setBox(trial, index, size, target)
        local box = trial.objects[index]
        box.size, box.target, box.wait = size, target, 0
    end
    setBox(t, 1, 79, 25)
    local old = p.attributes.HP
    tap(c.BoxKey1)
    assert(b.life == old - 100)
    setBox(t, 3, 11, 36)
    t:step()
    assert(b.life == old - 200)
    mouse(c.BoxKey3, false)
    setBox(t, 3, 79, 25)
    mouse(c.BoxKey3, true)
    assert(b.life == old - 300)
    tap(c.TrialQuit)
    pause(.25)
    assert(p.attributes.HP == old and actor("R4_7_2_m37"))
    Log.info("XX2 early input, timeout and retreat passed")
    t, b = start("R4_7_2_m37")
    mouse(c.BoxKey2, false)
    for _ = 1, 200 do
        if t.objects[2].size and math.abs(t.objects[2].size-t.objects[2].target)<=5 then break end
        t:step()
    end
    t:draw()
    pause(.04)
    cap("Golden")
    mouse(c.BoxKey2, true)
    win(t, b)
    assert(actor("R4_7_2_m37_i44"))
    go("X7", 5, 5)
    t, b = start("X7_6_3_m60")
    for _ = 1, 26 do
        t:step()
    end
    t:draw()
    pause(.04)
    cap("SilverKing")
    Keys.Send(t.wave == 1 and "Left" or t.wave == 2 and "Down" or "Right")
    win(t, b)
    assert(actor("X7_6_3_m60_i45"))
    t, b = start("X7_2_6_m61")
    pause(.04)
    cap("GoldKing")
    while #t.objects > 0 do
        tap(c["BallKey" .. t.objects[1]])
    end
    win(t, b)
    assert(actor("X7_2_6_m61_i46"))
    for _, id in ipairs({ "m86", "m87", "m88", "m89" }) do
        local tag = "QA_" .. id
        local enemy = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2.Enemies.BP_" .. id, tag))
        enemy:setMapPosition(sf.Vector2f.new(5, 3))
        s:getGameMap():spawnActor(enemy, "default")
        t, b = start(tag)
        if t.kind == 7 then
            pause(.04)
            cap("MageTrial")
            t:press(t.objects[1].color)
            t:press(2)
            for _ = 1, 32 do
                t:step()
            end
            t:press(4 - t.ward)
            for _ = 1, 32 do
                t:step()
            end
        elseif t.kind == 8 then
            for _ = 1, 37 do
                t:step()
            end
            t:draw()
            pause(.04)
            cap("Gems")
            local seq = ({ "112", "133", "333", "222", "123", "223", "111" })[t.objects[1].color]
            for i = 1, 3 do
                t:press(tonumber(seq:sub(i, i)))
            end
        elseif t.kind == 5 then
            while not t.objects[1] do
                t:step()
            end
            t:draw()
            pause(.04)
            cap("Bombs")
            local first = t.objects[1]
            for _ = 1, first.count do
                t:press(first.color)
            end
        else
            mouse(c.RoadLane1, false)
            lane(t.lane, 1)
            tap(c.RoadLane3)
            lane(t.lane, 3)
            t.objects = { { lane = 0, y = 199, color = 0 }, { lane = 3, y = 110, color = 0 } }
            t:press(2)
            t:step()
            t:draw()
            pause(.04)
            cap("Priest")
            for _ = 1, 20 do
                t:step()
            end
        end
        win(t, b)
    end
    Log.info("XX2 silver battles passed")
end
return Test
