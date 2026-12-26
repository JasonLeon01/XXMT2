local Item = require("Enums.GeneralData.Item")
local Inventory = {}

-- Order of the three seals on the HUD.
Inventory.Relics = { Item.FairySong, Item.HolyProtection, Item.MagicSource }
Inventory.Tools = { Door = Item.TowerDoorSpell, Bag = Item.AdventureBag, Transfer = Item.LifeConverter }
Inventory.Tokens = { Item.SlimeSilverCoin, Item.SlimeGoldCoin, Item.SlimeSilverBar, Item.SlimeGoldBar }

---@param player Source.MapActors.Player.Player
---@param complete boolean
---@return boolean
function Inventory.HasRelics(player, complete)
    local count = 0
    for _, id in ipairs(Inventory.Relics) do
        if player:hasItem(id) then count = count + 1 end
    end
    return count >= (complete and #Inventory.Relics or 1)
end

---@param player Source.MapActors.Player.Player
---@return integer
function Inventory.SlimeTokens(player)
    local count = 0
    for _, id in ipairs(Inventory.Tokens) do count = count + player:getItemCount(id) end
    return count
end

-- Use the same facing and topmost collision query as movement. Removing
-- the cover exposes the Actor authored on the lower layer.
---@param player Source.MapActors.Player.Player
---@return Engine.Actor | nil
function Inventory.FrontWall(player)
    local cell = require("GlobalFunctions.Player").GetPlayerFrontPosition()
    local map = player:getMap()
    if not cell or not map then return nil end
    ---@cast map GameMap
    local size = map:getSize()
    if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y then return nil end
    local wallClass = assert(require("Global.Data").GetClass("Data.Blueprints.XX2.Doors.BP_PortableWall"))
    for _, actor in ipairs(map:getCollision(player, cell)) do
        if Class.isInstance(actor, wallClass) then return actor end
    end
    return nil
end

---@param player Source.MapActors.Player.Player
---@param id string
---@return boolean
function Inventory.CanUse(player, id)
    if not player:hasItem(id) then return false end
    if id == Item.TowerDoorSpell then return Inventory.FrontWall(player) ~= nil end
    if id == Item.LifeConverter then return player.xx.princess == true end
    return true
end

return Inventory
