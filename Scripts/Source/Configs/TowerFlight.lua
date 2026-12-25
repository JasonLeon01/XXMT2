local Catalog = require("Source.XX2.Catalog")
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
    if here and (here:match("^X%d+") or here:match("^Vault%d+/")) then return false end
    local eyes = here and Catalog.eyes[here:match("^[RS]%d+") or ""]
    if eyes and here then
        local gone = instance:getDestroyedActors(here)
        for _, tag in ipairs(eyes) do
            if not table.contains(gone,tag) then return false end
        end
    end
    return true
end

return TowerFlight
