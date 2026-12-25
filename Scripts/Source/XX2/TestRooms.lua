local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local pause = asyncio.sleep
local Test = {}
function Test.Run(s, cap, touch, dismiss)
    local out = os.getenv("XX2_OUT")
    local function load(path)
        s:applyLoadedGame(assert(Save.LoadGame(path)))
        pause(.65)
        return s.player
    end
    local function save(name)
        cap(name)
        Save.SaveGame(out .. "/" .. name .. ".json", s.inst)
    end
    local function go(key, x, y)
        s:gotoMapAndPos(key .. ".json", sf.Vector2i.new(x, y), true)
        pause(.52)
    end
    local function actor(tag)
        return s:getGameMap():getActorByTag(tag)
    end
    local function use(tag)
        touch(s, tag)
        dismiss(s)
    end
    local function enter(tag, target, x, y)
        touch(s, tag)
        pause(.9)
        local a = s.inst:getCurrentMapPath()
        local cell = s.player:getMapCell()
        Log.info("XX2 %s -> %s at %d %d", tag, a, cell.x, cell.y)
        assert(a == target .. ".json" and cell.x == x and cell.y == y, tag)
    end
    local function door(tag, dx, dy)
        local wall = assert(actor(tag), tag)
        local cell = wall:getMapCell()
        s.player:setMapPosition(sf.Vector2f.new(cell.x - dx, cell.y - dy))
        s.player:setMovementPresentation(false, sf.Vector2f.new(dx, dy))
        local v = s.player.xx
        local count = v.door
        s.tower:open("Door")
        assert(s.tower.mode == "Door", tag)
        s.tower:finish(true)
        pause(.24)
        assert(not actor(tag) and v.door == count - 1)
    end
    local p = load("Review/Saves/Save_487.json")
    go("R12", 9, 0)
    enter("R12_11_1_f13", "S1", 0, 0)
    save("Side")
    enter("S1_1_11_f2", "S2", 0, 10)
    enter("S2_10_7_f14", "S1", 9, 6)
    go("S3", 6, 0)
    enter("S3_6_1_f10", "Vault8/_world", 18, 11)
    assert(s:getGameMap():isWorldMap() and not s:showShopRecords())
    save("Vault8")
    local function defeat(tag)
        touch(s, tag)
        local b = assert(s.tower.fight)
        for _ = 1, 20 do
            if b.state~="playing" then break end
            b:tick(4)
        end
        assert(b.state == "win", tag)
        b:tick(.5)
        dismiss(s)
        pause(.22)
    end
    go("Vault8/_world", 18, 5)
    defeat("X9_6_4_m47")
    assert(actor("X9_6_4_m47_s4"))
    save("IceWorld")
    p = load(out .. "/IceWorld.json")
    assert(actor("X9_6_4_m47_s4") and not actor("X9_6_4_m47"))
    go("Vault8/_world", 13, 6)
    for _ = 1, 2 do
        assert(p:MapMove(sf.Vector2i.new(-1, 0)))
        pause(.32)
    end
    assert(p:getMapCell().x == 11)
    save("Seam")
    p = load(out .. "/Seam.json")
    assert(p:getMapCell().x == 11)
    cap("SeamRestored")
    go("Vault8/_world", 18, 11)
    enter("X9_6_11_f11", "S3", 5, 0)
    -- Follow all three original approaches. No special enemy has been defeated.
    local function ascend(from, alternate)
        for n = from, 9 do
            local x, y = 0, n % 2 == 1 and 10 or 0
            if alternate == 2 then
                x, y = n % 2 == 1 and 2 or 10, 10
            end
            if alternate == 3 then
                x, y = 10, n % 2 == 1 and 8 or 0
            end
            local tag = string.format("S%d_%d_%d_f2", n, x + 1, y + 1)
            assert(s:getGameMap():isCellVisible(assert(actor(tag)):getMapCell()), tag)
            enter(tag, "S" .. (n + 1), x, y)
        end
    end
    go("S1", 0, 0)
    ascend(1, 1)
    use("S10_1_1_i22")
    enter("S10_5_2_f7", "S9", 5, 8)
    enter("S9_8_1_f7", "S4", 10, 8)
    ascend(4, 3)
    use("S10_11_1_i21")
    assert(not p.xx.trinity)
    go("S9", 5, 8)
    enter("S9_4_1_f7", "S2", 2, 10)
    ascend(2, 2)
    save("LastRelic")
    use("S10_11_11_i20")
    Log.info("XX2 three side routes and all relics passed")
    assert(p.xx.trinity and p.xx.achievements.n6)
    save("Trinity")
    door("S10_7_4_s6", 0, 1)
    enter("S10_7_4_s6_f7", "Vault16/_world", 7, 4)
    save("Vault16")
    door("X17_5_8_s7", 0, 1)
    enter("X17_5_8_s7_f7", "M17", 2, 7)
    go("R11", 1, 3)
    door("R11_2_6_s6", 0, 1)
    enter("R11_2_6_s6_f7", "Vault1/_world", 15, 3)
    save("Vault1")
    go("Vault1/_world", 10, 14)
    assert(p:MapMove(sf.Vector2i.new(1, 0)))
    pause(.45)
    assert(p:getMapCell().x == 11)
    cap("WaterSeam")
    go("Vault1/_world", 14, 20)
    enter("X3_4_10_f7", "Vault5/_world", 6, 23)
    save("Vault5")
    go("Vault5/_world", 6, 7)
    defeat("X5_6_6_m3")
    assert(not actor("X5_5_6_w15"))
    go("Vault1/_world", 25, 17)
    enter("X4_4_7_f7", "Vault1/_world", 30, 19)
    door("X4_11_2_s8", 1, 0)
    enter("X4_11_2_s8_f7", "X7", 5, 5)
    use("X7_11_6_i25")
    assert(p.xx.orb1 and not actor("X7_1_6_i26") and not actor("X7_6_11_i27"))
    go("M25", 4, 2)
    use("XX2_Elder25")
    assert(p.xx.blessing == 1 and not p.xx.orb1)
    for _, floor in ipairs({ 17, 22, 6 }) do
        go("R" .. floor, 0, 0)
        local link = ({
            [17] = { "R17_6_6_s6", "X18", 9, 9 },
            [22] = { "R22_6_8_s5", "X14", 5, 10 },
            [6] = { "R6_7_1_s3", "X20", 5, 5 },
        })[floor]
        door(link[1], 0, -1)
        enter(link[1] .. "_f7", link[2], link[3], link[4])
    end
    go("X14", 5, 5)
    p.xx.iceBlock = true
    p.xx.door = 10
    use("X14_6_5_f5")
    assert(not s.inst:getVariable("iceBlock") and actor("Spring_5_2_s4"))
    door("Spring_5_4_s4", 0, -1)
    door("Spring_5_3_s4", 0, -1)
    door("Spring_5_2_s4", 0, -1)
    use("Spring_5_2_s4_i15")
    assert(p.xx.eternalIce)
    go("R23", 7, 0)
    local hp = p.attributes.HP
    assert(p:MapMove(sf.Vector2i.new(1, 0)))
    pause(.25)
    Log.info(
        "XX2 lava after ice, hp %d -> %d, terrain cleared %s", hp, p.attributes.HP, tostring(not actor("R23_9_1_f4"))
    )
    assert(not actor("R23_9_1_f4") and p.attributes.HP == hp - 10)
    Log.info("XX2 crystal identification, frozen fountain and eternal ice passed")
    p = load("Review/Saves/Save_482.json")
    use("R25_1_4_f5")
    pause(.3)
    enter("R25_1_1_f10", "X15", 0, 10)
    p.xx.door = 20
    door("X15_11_3_s1", 1, 0)
    use("X15_11_3_s1_i13")
    assert(p.xx.pickaxe)
    go("Vault16/_world", 18, 2)
    use("X16_6_1_f8")
    use("X16_2_6_i14")
    assert(p.xx.gemPickaxe and not p.xx.pickaxe)
    Log.info("XX2 room routes and world saves passed")
end
return Test
