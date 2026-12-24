local TowerFlight = {}

-- The same two encounters seal the feather and its remote shops.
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
    return true
end

return TowerFlight
