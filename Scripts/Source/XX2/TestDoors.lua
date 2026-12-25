local Engine = require("Engine")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local DoorBase = require("Source.MapActors.DoorBase")
local Test = {}
local pause = asyncio.sleep

function Test.Run(scene, cap, touch)
    local function actor(tag)
        return scene:getGameMap():getActorByTag(tag)
    end
    local function check(tag, key, label)
        local door = assert(actor(tag), tag)
        assert(Class.isInstance(door, DoorBase))
        ---@cast door Source.MapActors.DoorBase.DoorBase
        local pos = door:getMapCell()
        local player = scene.player
        local before = player:getItemCount(key or "KEY_Y")
        cap(label .. "Closed")
        touch(scene, tag)
        assert(door.opening and not door:isDestroyed(), tag .. " opens")
        touch(scene, tag)
        assert(player:getItemCount(key or "KEY_Y") == before - (key and 1 or 0), tag .. " cost")
        local frames = {}
        for _ = 1, 60 do
            if door:isDestroyed() then break end
            local x = door:getTextureRect().position.x
            if frames[#frames] ~= x then
                frames[#frames + 1] = x
                if x==96 then cap(label .. "Opening") end
            end
            pause(0)
        end
        assert(door:isDestroyed() and #frames >= 3, tag .. " animation")
        pause(.12)
        cap(label .. "Open")
        assert(scene:getGameMap():isPassable(player, pos), tag .. " passable")
        Log.info(
            "XX2 %s strip offsets %s, key cost %d", tag, table.concat(frames, ","),
            before - player:getItemCount(key or "KEY_Y")
        )
    end
    local function roundtrip(name)
        local path = os.getenv("XX2_OUT") .. "/" .. name .. ".json"
        Save.SaveGame(path, scene.inst)
        scene:applyLoadedGame(assert(Save.LoadGame(path)))
        pause(.35)
    end
    check("M1_6_7_d4", nil, "Gate")
    scene:gotoMapAndPos("M2.json", sf.Vector2i.new(5, 5), true)
    pause(.35)
    check("M2_6_7_d2", "KEY_B", "Blue")
    roundtrip("BlueOpen")
    assert(not actor("M2_6_7_d2"))
    scene.player:setMapPosition(sf.Vector2f.new(1, 8))
    scene.player.xx.door = 1
    scene.player.direction = Engine.Direction.DOWN
    touch(scene, "M2_2_10_s1")
    assert(scene.player:getItemCount("KEY_Y") == 5)
    scene.tower:open("Door")
    assert(scene.tower.mode == "Door")
    scene.tower:finish(true)
    pause(.25)
    assert(scene.player.xx.door == 0)
    roundtrip("WallRevealed")
    check("M2_2_10_s1_d1", "KEY_Y", "Portable")
    roundtrip("WallOpened")
    assert(not actor("M2_2_10_s1") and not actor("M2_2_10_s1_d1"))
    scene:gotoMapAndPos("M3.json", sf.Vector2i.new(6, 9), true)
    pause(.35)
    local guard = "M3_7_9_d5"
    touch(scene, guard)
    pause(.32)
    assert(actor(guard))
    for _, tag in ipairs({ "M3_6_10_m1", "M3_8_10_m25" }) do
        local enemy = assert(actor(tag))
        scene:recordDestroyedActor(enemy)
        enemy:destroy()
        pause(.12)
        if tag == "M3_6_10_m1" then
            touch(scene, guard)
            pause(.32)
            assert(actor(guard))
        end
    end
    check(guard, nil, "Guard")
    local yellow = "M3_5_6_d1"
    local blue = "M3_3_1_d2"
    touch(scene, blue)
    pause(.32)
    assert(actor(blue), "missing key must not open")
    check(yellow, "KEY_Y", "Yellow")
    roundtrip("YellowOpen")
    assert(not actor(yellow) and not actor(guard))
    Log.info("XX2 animated doors passed")
end
return Test
