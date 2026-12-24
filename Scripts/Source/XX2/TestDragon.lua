local Data = require("Global.Data")
local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local SaveWindows = require("Source.Scenes.SceneMap.SaveWindows")
local System = require("Source.System")
local Test = {}
local function expect(value, wanted)
    assert(value == wanted, tostring(value) .. " expected " .. tostring(wanted))
end
local pause = asyncio.sleep
function Test.Run(scene, cap, touch, dismiss)
    local out = os.getenv("XX2_OUT")
    local function actor(tag)
        return scene:getGameMap():getActorByTag(tag)
    end
    local function saveReload(name)
        local path = out .. "/" .. name .. ".json"
        Save.SaveGame(path, scene.inst)
        scene:applyLoadedGame(assert(Save.LoadGame(path)))
        pause(.6)
        cap(name)
    end
    local function walk()
        scene.player:setMapPosition(sf.Vector2f.new(2, 6))
        scene:getGameMap():updateActorOccupancy(scene.player)
        scene.player:MapMove(sf.Vector2i.new(0, -1))
        pause(.24)
    end
    scene:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_491.json")))
    pause(.5)
    touch(scene, "M17_3_7_d3")
    pause(.4)
    walk()
    assert(not scene.tower.mode and actor("M17_3_5_m2") and not actor("M17_3_5_m71"))
    -- This item is obtained in another tower. Use the real pickup only in this fixture.
    local item = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2.Items.BP_i14", "TestGemPickaxe"))
    item:setMapPosition(sf.Vector2f.new(2, 6))
    scene:getGameMap():spawnActor(item, "default")
    touch(scene, "TestGemPickaxe")
    dismiss(scene)
    assert(scene.player.xx.gemPickaxe and scene.player.xx.achievements.n13)
    scene.player:setAttr("ATK", 2400)
    scene.player:setAttr("DEF", 1600)
    scene.player:setMapPosition(sf.Vector2f.new(2, 6))
    pause(4.2)
    SaveWindows.CaptureScreenSnapshot()
    Save.SaveSlot(489, scene.inst, System.GetSavedScreenImage())
    scene:applyLoadedGame(assert(Save.LoadGame(Save.GetSavePath(489))))
    pause(.6)
    cap("DragonReady")
    walk()
    assert(scene.tower.mode == "Self" and not scene.player.xx.gemPickaxe)
    cap("Pickaxe")
    assert(dismiss(scene) == 4)
    pause(.5)
    assert(scene.player.xx.dragonTransformed and not actor("M17_3_5_m2"))
    saveReload("GoldDragon")
    for _, entry in ipairs(require("Source.XX2.Catalog").dragon.gold) do
        assert(actor(entry[4]), entry[4])
    end
    walk()
    assert(not scene.tower.mode and actor("M17_3_5_m71"))
    local gold = scene.player.attributes.GOLD
    local xp = scene.player.attributes.EXP
    touch(scene, "M17_3_5_m71")
    local fight = assert(scene.tower.fight)
    assert(fight.hp == 3000 and fight.unit.atk == 1530 and fight.unit.defense == 1240)
    pause(.13)
    cap("GoldFight")
    fight:finish(false)
    assert(actor("M17_3_5_m71") and scene.player.attributes.GOLD == gold)
    touch(scene, "M17_3_5_m71")
    local won = assert(scene.tower.fight)
    for _ = 1, 12 do
        if won.state~="playing" then break end
        won:tick(3)
    end
    assert(won.state == "win")
    won:tick(.4)
    pause(.1)
    assert(scene.player.xx.achievements.n31 and scene.player.xx.dragonDead)
    assert(scene.player.attributes.GOLD == gold + 200 and scene.player.attributes.EXP == xp + 180)
    pause(4.2)
    saveReload("GoldDrops")
    assert(not actor("M17_3_5_m71") and not actor("M17_3_6_f5"))
    for _, entry in ipairs(require("Source.XX2.Catalog").dragon.loot) do
        assert(actor(entry[4]), entry[4])
        touch(scene, entry[4])
        dismiss(scene)
    end
    expect(scene.player.attributes.GOLD, gold + 1800)
    assert(scene.player.xx.swordCharm and scene.player.xx.achievements.n4)
    saveReload("Collected")
    assert(not actor("M17_3_5_i11") and not actor("M17_3_4_i16"))
    Log.info("XX2 golden dragon branch passed")
end
return Test
