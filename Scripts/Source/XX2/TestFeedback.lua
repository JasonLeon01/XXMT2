local Instance = require("Source.GameInstance")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Test = {}

local function expect(actual, expected, message)
    assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

function Test.Run(scene, capture, touch, dismiss)
    local tower = scene.tower
    local player = scene.player
    touch(scene, "M1_4_2_m32")
    local fight = assert(tower.fight)
    fight:tick(6 / 26)
    local slash = tower.c.Fxg3
    fight:tick(0.5 / 26)
    -- Sample each frame before, at and after the SWF's scripted exit.
    for i = 1, 12 do
        if i>1 then fight:tick(1/26) end
        expect(slash:getVisible(), i <= 10, "slash visibility frame " .. i)
        if i <= 10 then
            expect(slash:getTextureRect().position.x, (i - 1) * 81, "normal strike frame")
        end
    end
    fight:tick(1 / 26)
    expect(slash:getVisible(), false, "hero hidden during counter")
    expect(tower.c.Fxg2:getVisible(), true, "counter starts after pause")
    fight:tick(1)
    assert(slash:getVisible() and slash:getTextureRect().position.x == 0)
    fight:finish(false)
    player.xx.ki = 1
    touch(scene, "M1_4_2_m32")
    fight = assert(tower.fight)
    fight:command(1)
    fight:tick(6 / 26)
    expect(slash:getTextureRect().position.x, 13 * 81, "critical starts on frame 14")
    fight:tick(1)
    fight:tick(1)
    expect(slash:getTextureRect().position.x, 0, "normal restarts on frame 1")
    fight:finish(false)
    expect(player.attributes.EXP, 0, "retreat")
    Log.info("XX2 slash / pause / counter / normal after critical OK")
    scene:gotoMapAndPos("M2.json", sf.Vector2i.new(5, 0), true)
    asyncio.sleep(.45)
    local keys = player:getItemCount("KEY_Y")
    local defense = player.attributes.DEF
    touch(scene, "M2_1_1_i1")
    expect(tower.mode, "Tip", "first yellow key")
    dismiss(scene)
    touch(scene, "M2_1_3_i1")
    expect(tower.mode, nil, "second yellow key")
    expect(player:getItemCount("KEY_Y"), keys + 2, "keys still applied")
    touch(scene, "M2_2_1_i5")
    expect(tower.mode, "Tip", "first blue gem")
    dismiss(scene)
    local file = os.getenv("XX2_OUT") .. "/pickup.json"
    Save.SaveGame(file, scene.inst)
    local restored = assert(Save.LoadGame(file))
    scene:applyLoadedGame(restored)
    asyncio.sleep(.45)
    touch(scene, "M2_10_3_i5")
    expect(tower.mode, nil, "gem after reload")
    expect(scene.player.attributes.DEF, defense + 4, "gems still applied")
    touch(scene, "M2_11_7_i1")
    expect(tower.mode, nil, "key after reload")
    expect(scene.player:getItemCount("KEY_Y"), keys + 3, "key still applied after reload")
    scene:gotoMapAndPos("M3.json", sf.Vector2i.new(1, 10), true)
    asyncio.sleep(.4)
    touch(scene, "M3_11_9_i1")
    expect(tower.mode, nil, "key on new floor")
    expect(scene.player:getItemCount("KEY_Y"), keys + 4, "new floor key applied")
    local old = assert(Save.LoadGame("Review/Saves/Save_495.json"))
    assert(old:getCachedNewItem("XX2.i1") and old:getCachedNewItem("XX2.i5"))
    scene:applyLoadedGame(old)
    asyncio.sleep(.4)
    touch(scene, "M5_8_2_i1")
    expect(tower.mode, nil, "legacy repeated pickup")
    assert(not Instance.new():getCachedNewItem("XX2.i1"))
    tower:notice("{XX_END}")
    expect(tower.mode, "Tip", "non-pickup notice")
    dismiss(scene)
    tower:notice("{XX_END}")
    expect(tower.mode, "Tip", "non-pickup notice again")
    dismiss(scene)
    capture("Picked")
    Log.info("XX2 pickup and battle transitions passed")
end
return Test
