local Catalog = require("Source.XX2.Catalog")
local TowerFlight = {}

-- The feather and remote shops share the current room's seals.
---@param instance Source.GameInstance.GameInstance
---@return boolean
function TowerFlight.CanDepart(instance)
    local here = instance:getCurrentMapPath()
    if not here or here == "Z.json" or here:match("^X%d+") or here:match("^O%d+%.json$") or here == "P15.json" then
        return false
    end
    if here == "M25.json" then
        return instance:getVariable("mageDead") == true
    end
    if here == "M1.json" and instance:getVariable("mageDead") then
        return instance:getVariable("kingDead") == true
    end
    if here == "R1.json" then
        return instance:getVariable("demonDead") == true
    end
    local room = here:match("^[RS]%d+")
    local player = instance:getPlayer()
    local map = player:getMap()
    ---@cast map GameMap | nil
    if map and map:isWorldMap() then
        ---@cast map Global.WorldGameMap.WorldGameMap
        local region = map:getRegionPosition(player:getMapCell())
        if not region then
            return false
        end
        room = region.path:match("([^/]+)%.json$")
    end
    local eyes = room and Catalog.eyes[room]
    if eyes then
        local gone = instance:getDestroyedActors(here)
        for _, tag in ipairs(eyes) do
            if not table.contains(gone, tag) then
                return false
            end
        end
    end
    return true
end

return TowerFlight
