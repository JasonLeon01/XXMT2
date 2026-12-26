local Catalog = require("Source.XX2.Catalog")
local MapPath = require("Global.Utils.MapPath")
local TowerFlight = {}

-- Both the feather and the remote shops require every seal on this floor to be cleared.
---@param instance Source.GameInstance.GameInstance
---@return boolean
function TowerFlight.CanDepart(instance)
    local here = instance:getCurrentMapPath()
    if here == "M25.json" then
        return instance:getVariable("mageDead") == true
    end
    if here == "M1.json" and instance:getVariable("mageDead") then
        return instance:getVariable("kingDead") == true
    end
    if here=="R1.json" then return instance:getVariable("demonDead")==true end
    if here and (here == "Z.json" or here:match("^X%d+")) then return false end
    if here and here:match("^Vault%d+/") and not Catalog.vaultPoints[here] then return false end
    if not here or here:match("^O%d+%.json$") or here == "P15.json" then
        return false
    end
    local room = here:match("^[RS]%d+")
    -- A seal belongs to its original room, even if adjacent rooms are streamed.
    if Catalog.worlds[here] then
        local player = instance:getPlayer()
        local world = player:getMap()
        if not world then
            return false
        end
        ---@cast world Global.WorldGameMap.WorldGameMap
        local region = world:getRegionPosition(player:getMapCell())
        if not region then
            return false
        end
        room = region.path:match("([^/]+)%.json$")
    end
    local eyes = room and Catalog.eyes[room]
    if eyes then
        local gone = instance:getDestroyedActors(here)
        for _, tag in ipairs(eyes) do
            if not table.contains(gone,tag) then return false end
        end
    end
    return true
end

-- Vault entrances and other portals can already be present in older saves.
-- Only a named seam on this world is a destination. Keep the saved tags intact.
---@param instance Source.GameInstance.GameInstance
---@param mapKey string
---@return Source.GameInstance.TelepointRecord[]
function TowerFlight.GetPoints(instance, mapKey)
    local here = instance:getCurrentMapPath()
    local target = MapPath.WithoutExtension(mapKey) .. ".json"
    local names = Catalog.vaultPoints[target]
    if here ~= target and (names or here and Catalog.vaultPoints[here]) then return {} end
    local points = instance:getTelepointsForMap(mapKey)
    if not names then return points end
    local active = {}
    for _, point in ipairs(points) do
        local name = names[point.tag]
        if name then
            point.tag = name
            active[#active + 1] = point
        end
    end
    return active
end

---@param instance Source.GameInstance.GameInstance
---@param mapKey string
---@param position sf.Vector2u
---@return boolean
function TowerFlight.CanLand(instance, mapKey, position)
    if not TowerFlight.CanDepart(instance) then return false end
    for _, point in ipairs(TowerFlight.GetPoints(instance, mapKey)) do
        if point.position == position then return true end
    end
    return false
end

return TowerFlight
