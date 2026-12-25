-- Exercise the actual movement collision layer and built-in direction, including
-- a click that turns the character without attempting a movement step.
local Engine = require("Engine")
local MapInstance = require("Source.MapGameInstance")
local Click = require("Source.SceneComponents.MapClickAutoPathRuntime")
local Keys = require("Source.XX2.TestKeys")
local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local pause = asyncio.sleep
local Test = {}

function Test.Run(s, cap, touch, dismiss)
    local path = os.getenv("XX2_OUT") .. "/Covers.json"
    local function go(name, x, y)
        s:gotoMapAndPos(name .. ".json", sf.Vector2i.new(x, y), true)
        pause(.72)
        return s:getGameMap()
    end
    local function actor(tag)
        return s:getGameMap():getActorByTag(tag)
    end
    local function reload()
        Save.SaveGame(path, s.inst)
        s:applyLoadedGame(assert(Save.LoadGame(path)))
        pause(.68)
        return s:getGameMap()
    end
    local function top(x, y, tag)
        local hits = s:getGameMap():getCollision(s.player, sf.Vector2i.new(x, y))
        assert(#hits == 1 and hits[1]:getMapTag() == tag, tag)
    end
    local function open(tag)
        local count = s.player.xx.door
        s.tower:open("Door")
        assert(s.tower.mode == "Door", tag)
        s.tower:finish(true)
        pause(.18)
        assert(s.player.xx.door == count - 1 and not actor(tag), tag)
    end
    local map = go("M2", 1, 10)
    local player = s.player
    player.xx.door = 4
    local wall = "M2_2_10_s1"
    local door = assert(actor(wall .. "_d1"))
    assert(map:getActorLayer(door) == "floor")
    top(1, 9, wall)
    local count = player:getItemCount("KEY_Y")
    assert(not player:MapMove(sf.Vector2i.new(0, -1)))
    assert(player:getItemCount("KEY_Y") == count)
    local pos = player:getMapCell()
    Click.SetActorDirection(player, pos, sf.Vector2i.new(2, 10), false)
    assert(player.direction == Engine.Direction.RIGHT)
    Keys.Send("T")
    assert(not s.tower.mode and actor(wall) and player.xx.door == 4)
    Click.SetActorDirection(player, pos, pos, true)
    assert(player.direction == Engine.Direction.UP)
    Keys.Send("T")
    assert(s.tower.mode == "Door")
    player.direction = Engine.Direction.LEFT
    s.tower:finish(true)
    top(1, 9, wall)
    assert(s.player.xx.door == 4)
    player.direction = Engine.Direction.UP
    open(wall)
    top(1, 9, wall .. "_d1")
    assert(actor(wall .. "_d1") == door and #s.inst:getAddedActors("M2.json") == 0)
    Log.info("XX2 front-only targeting, turn during confirmation, no early key use and same door passed")

    map = go("X15", 8, 6)
    player.xx.door = 10
    player.direction = Engine.Direction.RIGHT
    open("X15_10_7_s1")
    assert(map:getTerrainTile("floor", sf.Vector2i.new(9, 6)) == 1)
    assert(map:isPassable(player, sf.Vector2i.new(9, 6)))
    assert(player:MapMove(sf.Vector2i.new(1, 0)))
    pause(.28)
    for y = 6, 3, -1 do
        player.direction = Engine.Direction.UP
        open("X15_10_" .. y .. "_s1")
        assert(player:MapMove(sf.Vector2i.new(0, -1)))
        pause(.3)
    end
    local pick = "X15_11_3_s1"
    top(10, 2, pick)
    local item = assert(actor(pick .. "_i13"))
    assert(map:getActorLayer(item) == "floor")
    assert(not player:MapMove(sf.Vector2i.new(1, 0)))
    assert(not player.xx.pickaxe)
    cap("PickaxeCovered")
    open(pick)
    top(10, 2, pick .. "_i13")
    assert(actor(pick .. "_i13") == item and #s.inst:getAddedActors("X15.json") == 0)
    cap("PickaxeRevealed")
    map = reload()
    top(10, 2, pick .. "_i13")
    s.player:MapMove(sf.Vector2i.new(1, 0))
    pause(.15)
    dismiss(s)
    assert(s.player.xx.pickaxe)
    map = reload()
    assert(not actor(pick) and not actor(pick .. "_i13") and s.player.xx.pickaxe)
    Log.info("XX2 X15 floor, covered pickup, reveal, reload and one-time pickup passed")

    map = go("X14", 5, 4)
    s.player.xx.iceBlock = true
    s.player.xx.door = 4
    local spring = "Spring_5_2_s4"
    assert(#map:getTerrainTilePositions("floor", "XX2Water") == 18)
    assert(not actor(spring):isVisibleInHierarchy() and not actor(spring .. "_i15"):isVisibleInHierarchy())
    s.player.direction = Engine.Direction.UP
    s.tower:open("Door")
    assert(not s.tower.mode and s.player.xx.door == 4)
    cap("SpringWater")
    touch(s, "X14_6_5_f5")
    dismiss(s)
    pause(.33)
    assert(s.player.xx.springFrozen and #map:getTerrainTilePositions("floor", "XX2Water") == 0)
    top(5, 1, spring)
    cap("SpringIce")
    map = reload()
    top(5, 1, spring)
    assert(map:getTerrainTile("floor", sf.Vector2i.new(5, 1)) == 0)
    Log.info("XX2 water blocks the unfrozen spring, ice survives reload and covers the crystal")

    -- Simulate an old save which spawned the now-authored world portal.
    local data = s.inst:asDict(false)
    data.variables.springFrozen = nil
    local key = "Vault16/_world.json"
    local cover = "X17_5_8_s7"
    data.destroyedActors[key] = { cover }
    data.addedActors[key] = {
        {
            bp = "Data.Blueprints.XX2.Events.BP_Secret_" .. cover,
            layer = "default",
            position = { 5, 8 },
            tag = cover .. "_f7",
        },
    }
    local restored = MapInstance.FromDict(data)
    assert(#restored:getAddedActors(key) == 0 and restored:getVariable("springFrozen"))
    s:applyLoadedGame(restored)
    pause(.7)
    map = go("Vault16/_world", 6, 6)
    assert(not actor(cover) and map:getActorLayer(assert(actor(cover .. "_f7"))) == "floor")
    assert(not map:isPassable(s.player, sf.Vector2i.new(6, 4)))
    assert(map:getTerrainTile("floor", sf.Vector2i.new(6, 4)) == "XX2Stars")
    Log.info("XX2 legacy world portal restored without duplicate tags")
    local function samples(name)
        for i = 1, 12 do
            cap(name .. i)
            pause(.18)
        end
    end
    samples("Stars")
    touch(s, "X17_10_6_m15")
    local b = assert(s.tower.fight)
    b.cooldown = 30
    local portrait = s.tower.c.EnemyArt
    local frames = {}
    for _ = 1, 14 do
        pause(.04)
        local x = portrait:getFrameRect().position.x
        if not frames[x] then cap("Mercury"..x) end
        frames[x] = true
    end
    assert(frames[0] and frames[64] and portrait:getAnimatable())
    b:finish(false)
    map = go("Vault1/_world", 15, 3)
    assert(not map:isPassable(s.player, sf.Vector2i.new(11, 2)))
    samples("Water")
    map = go("Vault8/_world", 13, 6)
    assert(not map:isPassable(s.player, sf.Vector2i.new(12, 0)))
    samples("Lava")
    Log.info("XX2 wall layers, facing, AutoTiles and animated portrait passed")
end
return Test
