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
        if b.fx then b:tick(.8) end
        assert(b.hp == 0 and b.life > 0, t.kind)
        if b.state=="playing" then b:tick(.4) end
        if b.state=="win" then b:tick(.5) end
        pause(.19)
        assert(not s.tower.fight)
        Log.info("XX2 special %d victory", t.kind)
    end
    local function expect(actual, expected)
        assert(actual == expected, tostring(actual) .. " expected " .. expected)
    end
    load("Side")
    touch(s, "S1_7_3_m37")
    assert(not s.tower.fight and s.tower.mode == "Tip")
    dismiss(s)
    local p = load("Trinity")
    local bag = s._playerHUD.ui.controls.BagButton
    assert(bag:getVisible())
    if s.tower.unlock then pause(4) end
    pause(.1)
    cap("TrinityHUD")
    mouse(bag, true)
    pause(.15)
    expect(s.tower.mode, "Bag")
    Keys.Send("B")
    assert(not s.tower.mode)
    tap(bag)
    pause(.15)
    expect(s.tower.mode, "Bag")
    tap(s.tower.c.BagQuit)
    assert(not s.tower.mode)
    Log.info("XX2 HUD bag mouse and touch access passed")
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
    local function stepFrames(trial, n)
        for _ = 1, n do
            trial:step()
        end
        trial:draw()
    end
    local function effect(fight)
        return assert(fight.fx).name
    end
    local function smooth(trial, object, key, speed)
        for _, rate in ipairs({ 30, 60, 120, 144 }) do
            local initial = object[key]
            trial:tick(1 / rate)
            assert(math.abs(object[key] - initial - speed / rate) < .0001, key .. " motion at " .. rate)
        end
    end
    local function oneDrop(trial, color, track, y)
        trial.elapsed = 0
        trial.frame = trial.frame - trial.frame % 2
        trial.wait = 80
        trial.objects = { { lane = track, color = color, y = y } }
        stepFrames(trial, 2)
    end
    local function expectHealth(fight, expected)
        assert(fight.hp == expected, "monster HP " .. fight.hp .. " expected " .. expected)
    end
    expectHealth(b, 2)
    oneDrop(t, 1, 4, 40)
    stepFrames(t, 26)
    assert(math.abs(t.objects[1].y - 96) < .001, "drop cadence")
    smooth(t, t.objects[1], "y", 52)
    oneDrop(t, 1, 4, 191)
    expect(b.life, before - 5)
    expect(t.stun, 0)
    pause(.06)
    cap("MissedPiece")
    oneDrop(t, 0, 4, 191)
    expect(b.life, before - 5)
    oneDrop(t, 1, 2, 189)
    expect(t.assembled, 1)
    pause(.12)
    cap("SwordJoin")
    oneDrop(t, 3, 2, 181)
    assert(b.life == before - 55 and t.stun > 0 and #c.Trial4:getAnims() > 0)
    pause(.15)
    cap("SwordBreak")
    assert(effect(b) == "Battle_g27" and c.TrialDamage:getString() == "-50")
    pause(.49)
    assert(#c.TrialStrikes:getAnims() == 0 and not b.fx)
    oneDrop(t, 0, 2, 189)
    assert(b.life == before - 105)
    Keys.Send("Q")
    assert(p.attributes.HP == before and actor("R4_9_4_m36") and #c.TrialStrikes:getAnims() == 0)
    Log.info("XX2 missed piece -5, missed ice 0, broken sword -50, ice collision -50 and retreat passed")
    start("R4_9_4_m36")
    mouse(c.Retreat, true)
    pause(.25)
    assert(not s.tower.fight and actor("R4_9_4_m36"))
    t, b = start("R4_9_4_m36")
    local function build(trial)
        for _ = 1, 6000 do
            if trial.aim then break end
            ---@type { color: integer, lane: integer } | nil
            local nearest
            for _, obj in ipairs(trial.objects) do
                if not obj.broken then
                    nearest = obj
                    break
                end
            end
            if nearest then
                if nearest.color == trial.assembled + 1 then
                    trial:steer(nearest.lane)
                elseif nearest.lane == trial.lane then
                    trial:steer(nearest.lane % 5 + 1)
                end
            end
            trial:step()
        end
        local laneId = assert(trial.aim, "no complete sword")
        trial:steer(laneId % 5 + 1)
        trial:press(2)
        assert(trial.shooting == 0, "shot outside target")
        trial:steer(laneId)
        trial:draw()
    end
    build(t)
    pause(.05)
    cap("SwordReady")
    Keys.Send("Num2")
    assert(t.shooting > 0 and not c.Aim:getVisible())
    cap("SwordBeam")
    expectHealth(b, 2)
    for _ = 1, 45 do
        if b.hp<2 then break end
        pause(0)
    end
    expectHealth(b, 1)
    pause(.22)
    assert(effect(b) == "Battle_g18" and c.TrialDamage:getString() == "-1")
    cap("SwordHit")
    pause(.55)
    assert(#c.TrialStrikes:getAnims() == 0 and not c.Win:getVisible() and t.assembled == 0 and not t.aim)
    build(t)
    tap(c.SwordKey2)
    b:tick(.6)
    expectHealth(b, 0)
    assert(b.state == "playing" and effect(b) == "Battle_g18" and not c.Win:getVisible())
    win(t, b)
    Log.info("XX2 two successful shots 2 -> 1 -> 0, beam and impact before victory passed")
    assert(actor("R4_9_4_m36_i43"))
    touch(s, "R4_9_4_m36_i43")
    dismiss(s)
    assert(p.xx.silverCoin > 0)
    t, b = start("R4_7_2_m37")
    local function setBox(trial, index, size, target)
        local box = trial.objects[index]
        box.size, box.target, box.ready, box.success = size, target, trial.frame - 34, nil
    end
    -- Check each physical zone with independently sized targets and no
    -- time pressure from a simultaneous, unrelated timeout.
    for i = 1, 3 do
        setBox(t, i, 77, 30 + i * 5)
    end
    t:draw()
    pause(.05)
    cap("GoldThree")
    smooth(t, t.objects[2], "size", -39)
    setBox(t, 1, 79, 25)
    local old = p.attributes.HP
    tap(c.BoxKey1)
    assert(b.life == old - 150)
    setBox(t, 3, 11, 36)
    stepFrames(t, 4)
    assert(b.life == old - 300)
    pause(.12)
    cap("GoldMiss")
    mouse(c.BoxKey3, false)
    setBox(t, 3, 79, 25)
    mouse(c.BoxKey3, true)
    assert(b.life == old - 450)
    tap(c.Retreat)
    pause(.25)
    assert(p.attributes.HP == old and actor("R4_7_2_m37"))
    Log.info("XX2 early input, timeout and retreat passed")
    t, b = start("R4_7_2_m37")
    mouse(c.BoxKey2, false)
    for _ = 1, 90 do
        if t.objects[2].target then break end
        t:step()
    end
    t:draw()
    pause(.12)
    cap("GoldOpen")
    stepFrames(t, 14)
    pause(.05)
    cap("GoldReady")
    for _ = 1, 200 do
        if t.objects[2].size and math.abs(t.objects[2].size-t.objects[2].target)<=5 then break end
        t:step()
    end
    t:draw()
    pause(.04)
    cap("Golden")
    mouse(c.BoxKey2, true)
    expectHealth(b, 8)
    cap("GoldMatch")
    assert(effect(b) == "Battle_g15")
    for _ = 1, 8 do
        setBox(t, 1, 39, 39)
        tap(c.BoxKey1)
    end
    win(t, b)
    assert(actor("R4_7_2_m37_i44"))
    go("X7", 5, 5)
    local function wave(trial, minimum)
        for _ = 1, 140 do
            if trial.wave and trial.power>=minimum then return trial.wave end
            trial:step()
        end
        error("missing king wave")
    end
    local health = p.attributes.HP
    t, b = start("X7_6_3_m60")
    local wrong = wave(t, 40) % 3 + 1
    t:press(wrong)
    stepFrames(t, 11)
    assert(b.life == health and b.hp == 7)
    stepFrames(t, 1)
    assert(b.life == health - 150 and effect(b) == "Battle_g17")
    pause(.15)
    cap("WaveMiss")
    wave(t, 10)
    stepFrames(t, 110)
    assert(b.life == health - 300)
    Keys.Send("Q")
    assert(p.attributes.HP == health and #c.WaveArea:getAnims() == 0)
    t, b = start("X7_6_3_m60")
    cap("WaveIntro")
    local key = wave(t, 58)
    smooth(t, t, "power", 26)
    t:draw()
    pause(.12)
    cap("SilverKing")
    Keys.Send(key == 1 and "Left" or key == 2 and "Down" or "Right")
    cap("WaveCounter")
    pause(.32)
    expectHealth(b, 6)
    assert(effect(b) == "Battle_g17")
    cap("WaveImpact")
    for n = 6, 1, -1 do
        local value = wave(t, 35)
        t:press(value)
        t:press(value)
        expectHealth(b, n)
        stepFrames(t, 12)
        expectHealth(b, n - 1)
    end
    win(t, b)
    assert(actor("X7_6_3_m60_i45"))
    Log.info("XX2 wave charge, delayed hit, wrong choice, timeout and seven parries passed")
    health = p.attributes.HP
    t, b = start("X7_2_6_m61")
    assert(#t.balls == 5 and #t.reserve == #t.objects - 5 and t.timeLimit == 1200)
    local command = t.objects[1]
    tap(c["BallKey" .. (command % 3 + 1)])
    assert(b.life == health - 200 and t.objects[1] == command and effect(b) == "Battle_g16")
    pause(.21)
    cap("QueueMiss")
    t.wait = 1
    stepFrames(t, 1)
    assert(b.life == health - 400 and t.wait == 1200)
    Keys.Send("Q")
    assert(p.attributes.HP == health and #c.BallPool:getAnims() == 0)
    t, b = start("X7_2_6_m61")
    stepFrames(t, 360)
    pause(.1)
    assert(t.timer and t.timer:getScale().x < .75)
    cap("GoldKing")
    local nextBall = t.balls[2]
    tap(c["BallKey" .. t.objects[1]])
    assert(t.balls[1] == nextBall and #c.BallPool:getAnims() > 0)
    local prior = nextBall.x
    t:tick(1 / 144)
    assert(nextBall.x < prior and nextBall.x > 0)
    pause(.13)
    cap("QueueBurst")
    Log.info("XX2 rolling queue, reserve, timer, damage and retreat passed")
    for n = 7, 1, -1 do
        expectHealth(b, n)
        local count = #t.objects
        assert(count >= (n == 7 and 6 or 7) and count <= 13)
        assert(t.timeLimit == 2 * math.max(100, math.floor(600 * n / 7)))
        for _ = 1, count do
            tap(c["BallKey" .. t.objects[1]])
        end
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
            smooth(t, t.objects[1], "x", t.objects[1].speed)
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
            ---@type string[]
            local recipes = { "112", "133", "333", "222", "123", "223", "111" }
            smooth(t, t.objects[1], "y", 52)
            local seq = assert(recipes[t.objects[1].color])
            for i = 1, 3 do
                t:press(tonumber(string.sub(seq, i, i)))
                if i == 2 then
                    pause(.06)
                    cap("Gems")
                end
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
    p = load("Trinity")
    go("R4", 8, 2)
    p.xx.swordCharm = true
    t, b = start("R4_9_4_m36")
    expectHealth(b, 2)
    build(t)
    t:press(2)
    b:tick(.6)
    win(t, b)
    t, b = start("R4_7_2_m37")
    expectHealth(b, 9)
    setBox(t, 1, 30, 30)
    t:press(1)
    win(t, b)
    Log.info("XX2 strong sword charm defeated full HP 2 and 9 in one hit")
    Log.info("XX2 motion deltas checked at 30, 60, 120 and 144 Hz")
    Log.info("XX2 silver battles passed")
end
return Test
