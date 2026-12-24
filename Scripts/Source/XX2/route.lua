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
        ---@type number
        local crossings = 0
        ---@type { x: integer, y: integer, tag: string, target: string }?
        local edge
        for _, s in ipairs(Data.stairs[old]) do
            if s.target == target and seen:isCellVisible(sf.Vector2i.new(s.x, s.y)) then
                if crossings==branch or not edge then edge=s end
                crossings = crossings + 1
            end
        end
        if (old == "M5" and target == "M6") or (old == "M10" and target == "M9") then
            for _, s in ipairs(Data.stairs[old]) do
                if s.target==target and (s.x>7)==(branch==1) then edge=s end
            end
        end
        assert(edge, old .. " to " .. target)
        touch(scene, edge.tag)
        pause(.55)
        local pt = p:getMapCell()
        assert(map() == target and pt.x == edge.x and pt.y == edge.y, "transfer: " .. old .. " > " .. map())
        Log.info("Stairs %s -> %s (%d,%d)", old, target, pt.x, pt.y)
        local regions = Data.landings[target]
        if #regions > 1 then
            local active = scene:getGameMap()
            assert(active:getHideDisconnectedRegions())
            for i, route in ipairs(regions) do
                local vis = active:isCellVisible(sf.Vector2i.new(route.up[1], route.up[2]))
                assert(vis == (i == branch + 1), target .. " visibility " .. i)
            end
            local count = #scene.inst:getTelepointsForMap(target)
            Log.info("%s area %d only / visited points %d", target, branch, count)
            if target == "M8" then
                local merchant = active:getActorByTag("M8_4_6_h5")
                assert(active:isActorVisibleOnMap(merchant) == (branch == 0))
                if count == 2 then
                    for i, entry in ipairs(regions) do
                        local pos = sf.Vector2u.new(entry.up[1], entry.up[2])
                        local preview = scene:buildFloorMapPreview("M8", pos, 352, 1, false)
                        preview:copyToImage():saveToFile(os.getenv("XX2_OUT") .. "/Preview" .. i .. ".png")
                    end
                end
            end
        end
        cap("Floor_" .. target .. (#regions > 1 and "_" .. branch or ""))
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
    talk("M10_2_2_f2")
    assert(map() == "M10")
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
    assert(#scene.inst:getVisitedMapPaths() == 10)
    save("AllVisited")
    assert(scene:showFloorTeleporter())
    pause(.65)
    cap("Fly")
    Log.info("All 10 maps and both stair chains OK")
end
return R
