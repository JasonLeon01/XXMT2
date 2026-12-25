local Save = require("Source.Save")
local Log = require("Global.Utils.Logging")
local Test = {}
local pause = asyncio.sleep
function Test.Run(s, cap)
    s:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_476.json")))
    pause(.8)
    local function check(label)
        local camera = assert(s:getGameMap():getCamera())
        local origin = assert(camera:getViewPosition())
        local cell = s.player:getMapCell()
        if label then
            Log.info("XX2 %s hero=(%d,%d) camera=(%.2f,%.2f)", label, cell.x, cell.y, origin.x / 32, origin.y / 32)
            cap(label)
        end
        assert(math.abs(origin.x - 352) < .01 or math.abs(origin.y - 352) < .01)
        assert(origin.x >= 0 and origin.x <= 704 and origin.y >= 0 and origin.y <= 352)
        local hero = s.player:getPosition()
        local pixel = camera:mapCoordsToPixel(hero)
        local world = camera:mapPixelToCoords(pixel)
        assert(math.abs(world.x - hero.x) <= 1 and math.abs(world.y - hero.y) <= 1)
        if label=="Centre" then assert(origin.y<352) end
    end
    local function at(x, y, label)
        s:gotoMapAndPos("Vault1/_world.json", sf.Vector2i.new(x, y), true)
        pause(.38)
        check(label)
    end
    assert(s._playerHUD.ui.controls.Floor:getString() == "密室")
    check("West")
    assert(s.player:MapMove(sf.Vector2i.new(1, 0)))
    pause(.36)
    check("Junction")
    at(16, 14, "Centre")
    do
        for _, dy in ipairs({ -1, 1 }) do
            for _ = 1, 4 do
                assert(s.player:MapMove(sf.Vector2i.new(0, dy)))
                for _ = 1, 30 do
                    pause(0)
                    check()
                    if not s.player:isMoving() then break end
                end
            end
        end
    end
    at(16, 10, "North")
    at(12, 3, "NorthWest")
    at(20, 3, "NorthEast")
    at(22, 15, "East")
    local camera = assert(s:getGameMap():getCamera())
    s.player:setMapPosition(sf.Vector2f.new(8, 6))
    camera:syncFollowTarget()
    local empty = assert(camera:getViewPosition())
    assert(empty.x == 80 and empty.y == 16)
    s.player:setMapPosition(sf.Vector2f.new(10, 14))
    camera:syncFollowTarget()
    assert(assert(camera:getViewPosition()).y == 352)
    local scene = require("GlobalFunctions.Scene")
    scene.UnlockCamera()
    camera:setViewPosition(sf.Vector2f.new(96, 40))
    camera:syncFollowTarget()
    assert(assert(camera:getViewPosition()).y == 40)
    scene.AttachCamera(s.player)
    assert(assert(camera:getViewPosition()).y == 352)
    scene.LockCamera()
    check()
    s:applyLoadedGame(assert(Save.LoadGame("Review/Saves/Save_477.json")))
    pause(.65)
    local plain = assert(assert(s:getGameMap():getCamera()):getViewPosition())
    assert(plain.x == 240 and plain.y == 16)
    assert(s._playerHUD.ui.controls.Floor:getString() == "密室")
    cap("Rectangle")
    Log.info("XX2 camera bounds and movement passed")
end
return Test
