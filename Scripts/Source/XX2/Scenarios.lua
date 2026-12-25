local Logging = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Tests = {}
local pause = asyncio.sleep
function Tests.Run(scene, capture, touch, dismiss, mode)
    local tower = scene.tower
    local function shot(name)
        pause(.25)
        capture(name)
    end
    if mode == "TestAudio" or mode == "TestArrival" or mode == "TestWalls"
        or mode == "TestFaceBook" or mode == "TestCamera"
        or mode == "TestLava" or mode == "TestRooms"
        or mode == "TestSilver" or mode == "TestSideSaves"
        or mode == "TestMagicRoute" or mode == "TestMagic"
        or mode == "TestMagicSaves" or mode == "TestLayout"
        or mode == "TestLayers" or mode == "TestDragon"
        or mode == "TestStairs" or mode == "TestCheckpoints"
        or mode == "TestMain" or mode == "TestStory"
        or mode == "TestUpper" or mode == "TestUnlock"
        or mode == "TestPointer" or mode == "TestDetails"
        or mode == "TestDoors" or mode == "TestFeedback"
        or mode == "TestRegions" or mode == "TestSaves"
        or mode == "TestKeys" or mode == "bench"
        or mode == "route" or mode == "systems"
        or mode == "play" then
        local suite = require("Source.XX2." .. mode)
        return suite.Run(scene, capture, touch, dismiss)
    end
    local p = scene.player
    local function up()
        p:MapMove(sf.Vector2i.new(0, -1))
        pause(.32)
    end
    up()
    assert(tower.mode == "Self", "start event " .. tostring(tower.mode))
    dismiss(scene)
    for _ = 1, 12 do
        if p:getMapCell().y<=2 then break end
        up()
    end
    p:MapMove(sf.Vector2i.new(-1, 0))
    pause(.32)
    up()
    dismiss(scene)
    shot("Before")
    Logging.info("Moved to %d,%d", p:getMapCell().x, p:getMapCell().y)
    assert(p:getMapCell().y == 1)
    p:MapMove(sf.Vector2i.new(-1, 0))
    shot("Battle")
    assert(tower.fight)
    pause(1.1)
    capture("Counter")
    local battle = assert(tower.fight)
    while battle.state == "playing" do
        pause(0)
    end
    assert(battle.state == "win")
    pause(.06)
    capture("Victory")
    pause(.35)
    assert(tower.fight == nil and tower.mode == nil, "victory must close without input")
    assert(p.attributes.HP == 855 and p.attributes.EXP == 1, "slime " .. p.attributes.HP .. "/" .. p.attributes.EXP)
    up()
    p:MapMove(sf.Vector2i.new(1, 0))
    pause(.7)
    shot("M2")
    assert(scene.inst:getCurrentMapPath() == "M2.json")
    touch(scene, "M2_2_7_h2")
    dismiss(scene)
    assert(p.xx.door == 3)
    local path = os.getenv("XX2_OUT") .. "/check.json"
    Save.SaveGame(path, scene.inst)
    local restored = assert(Save.LoadGame(path))
    assert(restored:getPlayer().xx.door == 3 and restored:getVariable("elder2"))
    scene:applyLoadedGame(restored)
    pause(.3)
    touch(scene, "M2_2_7_h2")
    shot("Shop")
    assert(scene.player.xx.door == 3)
    Logging.info("XX2 play through M2 OK")
end
return Tests
