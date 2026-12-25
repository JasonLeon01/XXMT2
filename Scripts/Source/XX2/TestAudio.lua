-- Observe the actual player, transfer and save flows in the isolated review profile.
local Core = require("GlobalCore")
local System = require("Source.System")
---@type { PlaySound: fun(path: string, filter: boolean) }
local Audio = require("GlobalFunctions.Audio")
local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local Keys = require("Source.XX2.TestKeys")
local cues = require("Source.XX2.Catalog").sfx
local pause = asyncio.sleep
local Test = {}

local function points(scene)
    local entries = {}
    for _, key in ipairs(scene.inst:getVisitedMapPaths()) do
        for _, point in ipairs(scene.inst:getTelepointsForMap(key)) do
            local p = point.position
            entries[#entries + 1] = string.format("%s:%d,%d:%s", key, p.x, p.y, point.tag)
        end
    end
    return table.concat(entries, "|")
end

function Test.Run(scene)
    local played = {}
    local play = System.PlaySE
    local playNode = Audio.PlaySound
    Audio.PlaySound = function (path, filter)
        played[#played + 1] = path
        playNode(path, filter)
    end
    System.PlaySE = function (path)
        local sound = play(path)
        played[#played + 1] = path
        if Core.AudioManager.getSoundOn() then
            assert(sound and sound:getBuffer():getDuration():asMicroseconds() > 0, path)
        end
        return sound
    end
    local function expect(action, ...)
        local expected = {}
        for _, cue in ipairs({ ... }) do
            expected[#expected + 1] = assert(cues[cue], cue)
        end
        local actual = table.concat(played, ",")
        Log.info("XX2 sound %s -> %s", action, actual)
        assert(actual == table.concat(expected, ","), action .. ": " .. actual)
        played = {}
    end
    local function go(key, x, y)
        scene:gotoMapAndPos(key .. ".json", sf.Vector2i.new(x, y), true)
        pause(.4)
        expect("place " .. key)
    end
    local function walk(dx, dy, target, x, y, cue)
        assert(scene.player:MapMove(sf.Vector2i.new(dx, dy)), target)
        pause(.95)
        local cell = scene.player:getMapCell()
        assert(scene.inst:getCurrentMapPath() == target .. ".json" and cell.x == x and cell.y == y, target)
        assert(scene.player:getMoveEnabled())
        expect(
            target .. " " .. x .. "," .. y, dx < 0 and "left" or dx > 0 and "right" or dy < 0 and "up" or "down", cue
        )
    end

    -- A real stair remains available after every fall and after saving and loading.
    go("S1", 0, 9)
    walk(0, 1, "S2", 0, 10, "step")
    assert(#scene.inst:getTelepointsForMap("S1") == 1 and #scene.inst:getTelepointsForMap("S2") == 1)
    local stairs = points(scene)
    local falls = 0
    for n = 2, 8 do
        local source = "S" .. n
        go(source, 0, 0)
        local holes = {}
        for _, actor in ipairs(scene:getGameMap():getAllActors()) do
            if (actor:getMapTag() or ""):match("_f14$") then
                holes[#holes + 1] = actor:getMapCell()
            end
        end
        for i, hole in ipairs(holes) do
            -- Several approaches have an item or enemy in the original layout.
            -- Place the fixture one cell away, then perform a normal physical step.
            local dy = hole.y == 0 and -1 or 1
            go(source, hole.x, hole.y - dy)
            walk(0, dy, "S" .. (n - 1), hole.x, hole.y, "fall")
            assert(points(scene) == stairs, source .. " fall " .. i .. " registered a telepoint")
            falls = falls + 1
        end
    end
    assert(falls == 10)
    go("S9", 3, 1)
    walk(0, -1, "S2", 2, 10, "tele")
    assert(#scene.inst:getTelepointsForMap("S9") == 1 and #scene.inst:getTelepointsForMap("S2") == 2)
    go("S3", 6, 0)
    walk(-1, 0, "Vault8/_world", 18, 11, "step")
    go("S2", 8, 6)
    local known = points(scene)
    walk(1, 0, "S1", 9, 6, "fall")
    assert(points(scene) == known)

    local hp = scene.player.attributes.HP
    local slot = Save.FindNextEmptySlot(500)
    local function slots(key)
        Keys.Send(key)
        pause(.45)
        local w = scene._windows._windowSaveLoad:get()
        assert(w:getVisible())
        expect(key)
        return w
    end
    slots("LBracket"):onSlotConfirm(slot - 1)
    pause(.85)
    expect("save", "message")
    Keys.Send("Enter")
    scene.player:addAttr("HP", -11)
    local load = slots("RBracket")
    Keys.Send(load:getSlotWindow().index == 499 and "Up" or "Down")
    expect("change slot", "option")
    load:onSlotConfirm(Save.FindNextEmptySlot(500) - 1)
    pause(.45)
    expect("empty slot", "error")
    assert(load:getVisible() and scene.player.attributes.HP == hp - 11)
    load:onSlotConfirm(slot - 1)
    pause(1)
    expect("load", "ok")
    assert(scene.player.attributes.HP == hp and points(scene) == known)

    Keys.Send("LBracket", true)
    pause(.65)
    expect("quick save", "message")
    Keys.Send("Enter")
    scene.player:addAttr("HP", -22)
    Keys.Send("RBracket", true)
    pause(1)
    expect("quick load", "ok")
    assert(scene.player.attributes.HP == hp and points(scene) == known)
    assert(scene._windows:quickSave() and scene._windows:quickLoad())
    pause(1.1)
    expect("load during write", "ok")
    assert(points(scene) == known)

    -- Preserve the original saved points while exercising extra UI paths.
    go("M1", 4, 0)
    walk(1, 0, "M2", 5, 0, "step")
    assert(not scene:showFloorTeleporter())
    expect("no feather", "error")
    scene.player:addItem("Teleport", 1)
    Keys.Send("F")
    expect("flight window")
    Keys.Send("Enter")
    expect("select floor", "select")
    Keys.Send("Enter")
    pause(.45)
    expect("fly", "tele")

    local player = scene.player
    player.xx.bag = true
    player:addItem("Herb", 1)
    player:addItem("StrongHerb", 1)
    Keys.Send("B")
    Keys.Send("Up")
    expect("top of bag")
    Keys.Send("Enter")
    expect("choose target", "cancel")
    Keys.Send("Enter")
    expect("herb from bag", "regen")
    Keys.Send("B")
    expect("close bag", "cancel")
    Keys.Send("I")
    pause(.35)
    expect("inventory", "select")
    local inventory = scene._windows._windowItem:get()
    local chosen = false
    for i, row in ipairs(inventory._controller._itemList) do
        if row[1] == "StrongHerb" then
            inventory:selectIndex(math.floor(i - 1), true)
            inventory:requestKeyboardFocusAtCursor()
            chosen = true
            break
        end
    end
    assert(chosen)
    pause(.2)
    played = {}
    Keys.Send("Enter")
    pause(.4)
    expect("strong herb from inventory", "regen")
    assert(player.attributes.HP == hp + 260)

    Keys.Send("P")
    Keys.Send("Left")
    expect("first achievement")
    Keys.Send("Right")
    expect("next achievement", "option")
    Keys.Send("Escape")
    expect("close achievements", "cancel")
    go("M2", 1, 10)
    player.xx.door = 1
    player:setMovementPresentation(false, sf.Vector2f.new(0, -1))
    Keys.Send("T")
    Keys.Send("Down")
    Keys.Send("Enter")
    expect("decline portable door", "option", "cancel")
    assert(scene.inst:getVariable("door") == 1)
    Keys.Send("T")
    Keys.Send("Enter")
    expect("use portable door", "ok")
    assert(scene.inst:getVariable("door") == 0)

    player.xx.princess, player.xx.converter, player.xx.princessHP = true, true, 100
    Keys.Send("G")
    Keys.Send("Down")
    expect("converter minimum")
    Keys.Send("Up")
    expect("converter increment", "option")
    Keys.Send("Enter")
    expect("convert HP", "regen")
    Keys.Send("G")
    expect("close converter", "cancel")
    assert(player.xx.princessHP == 150)
    go("R4", 1, 7)
    local up = sf.Vector2i.new(0, -1)
    assert(player:MapMove(up))
    pause(.5)
    expect("first step", "up")
    assert(player:MapMove(up))
    pause(.5)
    expect("companion follows", "up", "princess")

    local title = require("Source.Scenes.SceneTitle").new()
    Core.SceneManager.setScene(title)
    pause(2.5)
    Keys.Send("Down")
    expect("title hover", "hover")
    Keys.Send("Enter")
    pause(.5)
    expect("title load menu", "select")
    title._windowSaveLoad:get():onSlotConfirm(slot - 1)
    pause(1.2)
    expect("title load", "ok")
    local loaded = Core.SceneManager.requireScene()
    assert(loaded ~= title and points(loaded) == known)
    System.PlaySE = play
    Audio.PlaySound = playNode
    Log.info("XX2 audio, 10 side falls and saved telepoints passed")
end
return Test
