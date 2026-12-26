---@meta Source.GameInstance

--- A two-element array containing the normalised map path and raw map-placement tag.
---@alias Source.GameInstance.ShopRecord [string, string]

---@class Source.GameInstance.TelepointRecord
---@field position sf.Vector2u
---@field tag      string      Raw map-placement tag or locale source, resolved only for display.

---@class Source.GameInstance.SavedTelepointRecord
---@field position integer[]
---@field tag      string

---@class Source.GameInstance.SaveData: Source.MapGameInstance.SaveData
---@field obtainedItems      table<string, boolean>
---@field telepoints         table<string, Source.GameInstance.SavedTelepointRecord[]>
---@field shops              Source.GameInstance.ShopRecord[]                          Ordered visited shops.
---@field triggeredTutorials string[]                                                  Ordered tutorial keys.

---@class Source.XX2.SilverRun
---@field standalone boolean
---@field floor integer
---@field rank integer
---@field entryHP? integer
---@field startHP? integer
---@field monsters? integer
---@field potionCredit? integer

--- Runtime variables for the current run. Map tags also index one-time events.
---@class Source.XX2.Progress: table<string, Source.GameInstance.RecordValue>
---@field silver? Source.XX2.SilverRun
---@field helpBook? boolean
---@field rainbowCoin? boolean
---@field princessDef        integer
---@field rescues            integer
---@field MagicPrice         integer
---@field poisonLoss?        integer
---@field herb?              integer
---@field tonic?             integer
---@field silverCoin         integer
---@field goldCoin           integer
---@field bag?               boolean
---@field wings?             boolean
---@field flightReady?       boolean
---@field westGuard          boolean
---@field eastGuard          boolean
---@field palaceCleared      boolean
---@field journeySeconds?    number
---@field reflect?           boolean
---@field spirit?            boolean
---@field demonDead?         boolean
---@field tradeSold?         boolean
---@field herbsSold?         boolean
---@field bonus?             integer
---@field frozenDrop?        string
---@field silverBar          integer
---@field goldBar            integer
---@field orb1?              boolean
---@field orb2?              boolean
---@field orb3?              boolean
---@field hasRelic?          boolean
---@field eternalIce?        boolean
---@field blessing?          integer
---@field pickaxe?           boolean
---@field sage?              boolean
---@field heaven?            boolean
---@field royal?             boolean
---@field iceBlock?          boolean
---@field relic20?           boolean
---@field relic21?           boolean
---@field relic22?           boolean
---@field trinity?           boolean
---@field gemPickaxe?        boolean
---@field dragonDead?        boolean
---@field dragonTransformed? boolean
---@field swordCharm?        boolean
---@field mageDead?          boolean
---@field kingDead?          boolean
---@field maxtired           integer
---@field hpSold?            boolean
---@field princess?          boolean
---@field converter?         boolean
---@field princessHP         integer
---@field blade?             integer
---@field guard?             integer
---@field drain?             boolean
---@field crimson?           boolean
---@field crystal?           boolean
---@field pendingAwards      string[]
---@field criatk             integer
---@field cridef             integer
---@field charge             integer
---@field maxcharge          integer
---@field ki                 integer
---@field door               integer
---@field regen              integer
---@field seedtimes          integer
---@field addseed            integer
---@field kills              integer
---@field achievements       table<string, boolean>
---@field book?              boolean
---@field equipped?          boolean
---@field shield?            boolean
---@field weak?              boolean
---@field poison?            boolean
---@field weakAtk?           integer
---@field weakDef?           integer
---@field blueSold?          boolean

---@class Source.GameInstance.GameInstance: Source.MapGameInstance
---@field EnableShopRecord    boolean                                                                                          Defaults to true. Disabling stops new records and the shop-list shortcut without clearing saved records.
---@field _cachedNewItem      table<string, boolean>
---@field _cachedTelepoints   table<string, Source.GameInstance.TelepointRecord[]>
---@field _shops              Source.GameInstance.ShopRecord[]
---@field _triggeredTutorials list<string>
---@field recordTelepoint     fun(self: Source.GameInstance.GameInstance, mapPath: string, position: sf.Vector2u, tag: string)
local GameInstance = {}

--- The active player shares this dictionary with map events.
---@return Source.XX2.Progress
function GameInstance:getVariables() end

---@param includeScreenshot? boolean
---@return Source.GameInstance.SaveData
function GameInstance:asDict(includeScreenshot) end

---@brief Get an independent, ordered list of maps with recorded telepoints.
---@return string[]
function GameInstance:getVisitedMapPaths() end

function GameInstance:discardSilverFloor() end

---@brief Record a telepoint for persistence.
---
--- Repeated coordinates keep the first recorded position and raw tag unchanged.
---
--- - @param mapPath The map path where the telepoint is located.
--- - @param position The telepoint position after applying the stair offset.
--- - @param tag Raw map-placement tag or locale source. An empty tag uses a numbered display name.
---@param mapPath  string
---@param position sf.Vector2u
---@param tag      string
function GameInstance:recordTelepoint(mapPath, position, tag) end

---@param mapKey string
---@return Source.GameInstance.TelepointRecord[]
function GameInstance:getTelepointsForMap(mapKey) end

---@brief Get telepoint records for a map.
---
--- - @param mapPath The map path.
--- - @return An ordered list of positions and raw tags.
---@param mapPath string
---@return Source.GameInstance.TelepointRecord[]
function GameInstance:getTelepoints(mapPath) end

---@brief Get an independent copy of visited shops in first-visit order.
---@return Source.GameInstance.ShopRecord[]
function GameInstance:getShops() end

---@brief Record a shop once by normalised map path and stable map-placement tag.
---@param mapPath string
---@param mapTag  string Non-empty raw map-placement tag; it is not localised in saves.
--- Publishes ShopRecordsChanged when a record is added.
---@return boolean added False when recording is disabled or the pair already exists.
function GameInstance:recordShop(mapPath, mapTag) end

---@brief Remove a recorded shop by normalised map path and stable map-placement tag.
--- Removal remains available while EnableShopRecord is false. A later visit can record the shop again.
---@param mapPath string
---@param mapTag  string
--- Publishes ShopRecordsChanged when a record is removed.
---@return boolean removed False when the pair does not exist.
function GameInstance:removeShop(mapPath, mapTag) end

---@brief Check whether an item or equip has been obtained before.
---
--- - @param itemID The item ID.
--- - @return True if the item or equip has already been obtained.
---@param itemID string
---@return boolean
function GameInstance:getCachedNewItem(itemID) end

---@brief Mark an item or equip as obtained before.
---
--- - @param itemID The item ID.
---@param itemID string
function GameInstance:setCachedNewItem(itemID) end

---@brief Check whether a tutorial has started in this game instance.
---@param key string
---@return boolean
function GameInstance:hasTriggeredTutorial(key) end

---@brief Append a tutorial once in display-start order, without writing a save slot.
---@param key string Non-empty tutorial configuration key.
function GameInstance:recordTriggeredTutorial(key) end

return GameInstance
