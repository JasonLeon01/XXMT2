local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Test = {}
local pause = asyncio.sleep
local event = Engine.InjectedInputEvent

function Test.Run(s, cap)
    local p = s.player
    local up = sf.Vector2i.new(0, -1)
    local function go(x, y)
        s:gotoMapAndPos("R4.json", sf.Vector2i.new(x, y), true)
        pause(.55)
    end
    local function walk(x)
        go(x, 7)
        local hp = p.attributes.HP
        local frames = {}
        for i = 1, 3 do
            local started = p:MapMove(up)
            local ticks = 0
            while p:isMoving() and ticks < 60 do
                p:fixedUpdate(1 / 60)
                ticks = ticks + 1
                if ticks==4 then assert(p:isMoving() and p.attributes.HP==hp) end
            end
            frames[i] = ticks
            assert(started and ticks > 0 and p:getMapCell().y == 7 - i)
            if x==4 then hp=hp-50 end
            assert(p.attributes.HP == hp)
        end
        Log.info("XX2 R4 x=%d ticks at 60Hz %s", x, table.concat(frames, ","))
        return table.concat(frames, ",")
    end
    local normal = walk(1)
    local lava = walk(4)
    assert(lava == normal)
    local hp = p.attributes.HP
    pause(.4)
    assert(p.attributes.HP == hp)
    s:gotoMapAndPos("R23.json", sf.Vector2i.new(7, 0), true)
    pause(.5)
    for i = 1, 2 do
        assert(p:MapMove(sf.Vector2i.new(1, 0)))
        local ticks = 0
        while p:isMoving() and ticks < 60 do
            p:fixedUpdate(1 / 60)
            ticks = ticks + 1
        end
        assert(ticks == tonumber(normal:match("^%d+")) and p:getMapCell().x == 7 + i)
        assert(p.attributes.HP == hp - 50)
    end
    hp = p.attributes.HP
    go(4, 7)
    p.xx.poison = true
    Engine.Input.injectEvent(event.new({ type = event.KEY_PRESSED, key = "Up" }))
    pause(.49)
    Engine.Input.injectEvent(event.new({ type = event.KEY_RELEASED, key = "Up" }))
    pause(.31)
    assert(p:getMapCell().y == 4 and p.attributes.HP == hp - 165 and s.inst:getVariable("poisonLoss") == 15)
    cap("Lava")
    p.xx.eternalIce = true
    assert(p:MapMove(sf.Vector2i.new(0, 1)))
    pause(.32)
    assert(p.attributes.HP == hp - 180 and p.xx.poisonLoss == 20)
    local file = os.getenv("XX2_OUT") .. "/Ice.json"
    Save.SaveGame(file, s.inst)
    s:applyLoadedGame(assert(Save.LoadGame(file)))
    pause(.55)
    p = s.player
    assert(not s:getGameMap():getActorByTag("R4_5_6_f4"))
    p.xx.eternalIce = false
    p:setAttr("HP", 50)
    assert(p:MapMove(up))
    pause(.4)
    assert(s.tower.mode == "Death" and p.attributes.HP == 0 and p.xx.poisonLoss == 20)
    Log.info("XX2 lava speed, overlap, poison, ice, persistence and death passed")
end
return Test
