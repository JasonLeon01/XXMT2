-- Start beside each event and let MotaActor dispatch the actual arrival.
local Engine = require("Engine")
local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local Test = {}
local pause = asyncio.sleep
function Test.Run(s, cap, touch, dismiss)
    local function actor(tag)
        return s:getGameMap():getActorByTag(tag)
    end
    local function go(map, x, y)
        s:gotoMapAndPos(map .. ".json", sf.Vector2i.new(x, y), true)
        pause(.64)
    end
    local function load(slot)
        s:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_" .. slot .. ".json")))
        pause(.6)
    end
    local function reload()
        local path = os.getenv("XX2_OUT") .. "/Arrival.json"
        Save.SaveGame(path, s.inst)
        s:applyLoadedGame(assert(Save.LoadGame(path)))
        pause(.6)
    end
    local reference
    local function walk(dx, dy, tag)
        local p = s.player
        local initial = p:getMapCell()
        local target = sf.Vector2i.new(initial.x + dx, initial.y + dy)
        local obj = tag and assert(actor(tag), tag)
        if obj then
            assert(obj:getMapCell() == target and not obj:getCollisionEnabled(), tag)
            -- A companion or another Actor must not start the event.
            Engine.Actor.BlueprintEvent(obj, Engine.Actor, "onOverlap", { other = { obj } })
            assert(not s.tower.mode and not obj:isDestroyed(), tag)
        end
        local before = p.xx.gemPickaxe
        assert(p:MapMove(sf.Vector2i.new(dx, dy)), tag)
        assert(p:isMoving() and p:getMapCell() == initial and not s.tower.mode)
        local ticks = 0
        while p:isMoving() and ticks < 60 do
            p:fixedUpdate(1 / 60)
            ticks = ticks + 1
            -- isMoving also reports the preceding tick for walk animation.
            if p:getStepOriginCell() == initial then
                assert(not s.tower.mode and p.xx.gemPickaxe == before and (not obj or not obj:isDestroyed()), tag)
            end
        end
        reference = reference or ticks
        assert(ticks == reference and ticks > 1 and p:getMapCell() == target, tag)
        Log.info("XX2 %s arrived after %d ticks at 60 Hz, dialogue %s", tag or "floor", ticks, tostring(s.tower.mode))
    end
    local function finish(count)
        assert(dismiss(s) == count)
        pause(.14)
    end
    go("M1", 5, 8)
    walk(0, -1)
    walk(0, 1)
    walk(0, 1, "M1_6_10_f5")
    finish(1)
    assert(not actor("M1_6_10_f5"))
    go("M1", 4, 2)
    walk(0, -1, "M1_5_2_f5")
    finish(4)
    load(494)
    go("M1", 5, 8)
    walk(0, 1, "M1_return_6_10_f5")
    finish(7)
    load(482)
    go("R25", 1, 3)
    walk(-1, 0, "R25_1_4_f5")
    finish(6)
    assert(actor("R25_1_1_f10"))
    go("R1", 5, 2)
    walk(0, -1, "R1_6_2_f5")
    finish(6)
    go("X14", 5, 5)
    s.player.xx.iceBlock = false
    walk(0, -1, "X14_6_5_f5")
    assert(not s.tower.mode and not s.player.xx.springFrozen)
    walk(0, 1)
    s.player.xx.iceBlock = true
    walk(0, -1, "X14_6_5_f5")
    finish(2)
    assert(s.player.xx.springFrozen and not s.player.xx.iceBlock)
    load(491)
    touch(s, "M17_3_7_d3")
    pause(.45)
    go("M17", 2, 6)
    walk(0, -1, "M17_3_6_f5")
    assert(not s.tower.mode and actor("M17_3_5_m2"))
    go("Vault16/_world", 18, 3)
    s.player:addItem("KEY_R", 1)
    touch(s, "X16_6_2_d3")
    pause(.45)
    assert(not actor("X16_6_2_d3"))
    walk(0, -1)
    s.player.xx.pickaxe = false
    walk(0, -1, "X16_6_1_f8")
    assert(not s.tower.mode and not actor("X16_2_6_i14"))
    walk(0, 1)
    s.player.xx.pickaxe = true
    walk(0, -1, "X16_6_1_f8")
    assert(s.tower.mode and not actor("X16_2_6_i14"))
    cap("ForgeArrival")
    finish(4)
    assert(not s.player.xx.pickaxe and actor("X16_2_6_i14"))
    reload()
    go("Vault16/_world", 13, 6)
    walk(1, 0, "X16_2_6_i14")
    assert(s.player.xx.gemPickaxe and s.player.xx.achievements.n13)
    finish(1)
    assert(not actor("X16_2_6_i14"))
    reload()
    assert(not actor("X16_2_6_i14"))
    go("M17", 2, 6)
    walk(0, -1, "M17_3_6_f5")
    assert(not s.player.xx.gemPickaxe and s.player.xx.dragonTransformed)
    assert(actor("M17_3_5_m2") and not actor("M17_3_5_m71"))
    finish(4)
    assert(actor("M17_3_5_m71") and not actor("M17_3_5_m2"))
    walk(0, 1)
    walk(0, -1, "M17_3_6_f5")
    assert(not s.tower.mode and actor("M17_3_5_m71"))
    Log.info("XX2 player-only floor events, forge and transformation passed")
end
return Test
