local Log=require("Global.Utils.Logging")
local Data=require("Source.XX2.Catalog")
local Save=require("Source.Save")
local R={}
local pause=asyncio.sleep
function R.Run(scene,cap,touch,dismiss)
    local t=scene.tower
    local p=scene.player
    local function map() return scene.inst:getCurrentMapPath():gsub(".json$","") end
    local function visit(target)
        local old=map()
        local edge
        for _,s in ipairs(Data.stairs[old]) do if s.target==target then edge=s end end
        assert(edge,old.." to "..target)
        touch(scene,edge.tag)
        pause(.55)
        local pt=p:getMapCell()
        assert(map()==target and pt.x==edge.x and pt.y==edge.y,"transfer: "..old.." > "..map())
        Log.info("Stairs %s -> %s (%d,%d)",old,target,pt.x,pt.y)
        cap("Floor_"..target)
    end
    local function talk(tag)
        touch(scene,tag)
        return dismiss(scene)
    end
    local function save(key)
        local file=os.getenv("XX2_OUT").."/"..key..".json"
        Save.SaveGame(file,scene.inst)
        local check=assert(Save.LoadGame(file))
        assert(check:getCurrentMapPath()==scene.inst:getCurrentMapPath())
        assert(check:getPlayer().attributes.HP==p.attributes.HP)
    end
    for _,key in ipairs({"M2","M3","M4","M5"}) do visit(key) end
    assert(not p:hasItem("Teleport"))
    talk("M5_1_1_h2")
    assert(p:hasItem("Teleport") and p.xx.achievements.n18)
    save("Pilot5")
    visit("M6_0")
    visit("M7_0")
    talk("M7_0_9_6_i35")
    assert(p.attributes.ATK==15 and p.xx.criatk==16 and p.xx.book)
    t:open("Blade")
    pause(.2)
    cap("Learned")
    t:finish()
    visit("M8_0")
    visit("M9_0")
    visit("M10")
    talk("M10_2_2_f2")
    assert(map()=="M10")
    save("Pilot10")
    visit("M9_0")
    visit("M10")
    visit("M9_1")
    visit("M8_1")
    visit("M7_1")
    visit("M6_1")
    visit("M5")
    for _,key in ipairs({"M6_1","M7_1","M8_1","M9_1","M10"}) do visit(key) end
    assert(#scene.inst:getVisitedMapPaths()==14)
    save("AllVisited")
    assert(scene:showFloorTeleporter())
    pause(.65)
    cap("Fly")
    Log.info("All 14 maps and both stair chains OK")
end
return R
