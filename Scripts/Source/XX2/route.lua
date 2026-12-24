local Log = require("Global.Utils.Logging")
local Data = require("Source.XX2.Catalog")
local Save = require("Source.Save")
local R = {}
local pause = asyncio.sleep
function R.Run(scene, cap, touch, dismiss)
    local t = scene.tower
    local p = scene.player
    local function map()
        return scene.inst:getCurrentMapPath():gsub(".json$", "")
    end
    local function visit(target)
        local old = map()
        local branch = tonumber(target:match("_(%d)")) or 0
        target = target:match("M%d+")
        local seen = scene:getGameMap()
        ---@type Source.XX2.Stair | nil
        local edge
        for _, stair in ipairs(Data.stairs[old]) do
            if stair.target == target and stair.targetSide == branch + 1
                and seen:isCellVisible(sf.Vector2i.new(stair.x, stair.y)) then
                edge = stair
                break
            end
        end
        assert(edge, old .. " to " .. target)
        touch(scene, edge.tag)
        pause(.55)
        local pt = p:getMapCell()
        assert(map() == target and pt.x == edge.x and pt.y == edge.y, "transfer: " .. old .. " > " .. map())
        Log.info("Stairs %s -> %s (%d,%d)", old, target, pt.x, pt.y)
        local split = tonumber(target:sub(2)) >= 6 and tonumber(target:sub(2)) <= 9
        if split then
            local active = scene:getGameMap()
            assert(active:getHideDisconnectedRegions())
            for _, stair in ipairs(Data.stairs[target]) do
                local vis = active:isCellVisible(sf.Vector2i.new(stair.x, stair.y))
                assert(vis == (stair.side == branch + 1), target .. " stair " .. stair.tag)
            end
            local count = #scene.inst:getTelepointsForMap(target)
            Log.info("%s area %d only / visited points %d", target, branch, count)
            if target == "M8" then
                local merchant = active:getActorByTag("M8_4_6_h5")
                assert(active:isActorVisibleOnMap(merchant) == (branch == 0))
                if count == 4 then
                    for i, entry in ipairs(scene.inst:getTelepointsForMap(target)) do
                        local preview = scene:buildFloorMapPreview("M8", entry.position, 352, 1, false)
                        preview:copyToImage():saveToFile(os.getenv("XX2_OUT") .. "/Preview" .. i .. ".png")
                    end
                end
            end
        end
        cap("Floor_" .. target .. (split and "_" .. branch or ""))
    end
    local function talk(tag)
        touch(scene, tag)
        return dismiss(scene)
    end
    local function save(key)
        local file = os.getenv("XX2_OUT") .. "/" .. key .. ".json"
        Save.SaveGame(file, scene.inst)
        local check = assert(Save.LoadGame(file))
        assert(check:getCurrentMapPath() == scene.inst:getCurrentMapPath())
        assert(check:getPlayer().attributes.HP == p.attributes.HP)
    end
    for _, key in ipairs({ "M2", "M3", "M4", "M5" }) do
        visit(key)
    end
    assert(not p:hasItem("Teleport"))
    talk("M5_1_1_h2")
    assert(p:hasItem("Teleport") and p.xx.achievements.n18)
    save("Pilot5")
    visit("M6_0")
    visit("M7_0")
    talk("M7_9_6_i35")
    assert(p.attributes.ATK == 15 and p.xx.criatk == 16 and p.xx.book)
    t:open("Blade")
    pause(.2)
    cap("Learned")
    t:finish()
    visit("M8_0")
    visit("M9_0")
    visit("M10")
    visit("M11")
    visit("M10")
    save("Pilot10")
    visit("M9_0")
    visit("M10")
    visit("M9_1")
    visit("M8_1")
    visit("M7_1")
    visit("M6_1")
    visit("M5")
    for _, key in ipairs({ "M6_1", "M7_1", "M8_1", "M9_1", "M10" }) do
        visit(key)
    end
    assert(#scene.inst:getVisitedMapPaths() == 11)
    save("AllVisited")
    assert(scene:showFloorTeleporter())
    pause(.65)
    cap("Fly")
    Log.info("Lower tower stair chains OK")
end
return R
