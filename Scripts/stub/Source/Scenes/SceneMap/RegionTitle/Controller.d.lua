---@meta Source.Scenes.SceneMap.RegionTitle.Controller

---@class Source.Scenes.SceneMap.RegionTitle.Controller: Internal.UIBase.UiController
---@field ui           Internal.UI.RegionTitle
---@field root         Engine.Canvas
---@field new          fun(logicalSize: sf.Vector2u): Source.Scenes.SceneMap.RegionTitle.Controller
---@field _logicalSize sf.Vector2u
---@field _showing     boolean
---@field _firstArrivalFrame? boolean
local Controller = {}

---@param logicalSize sf.Vector2u
function Controller:init(logicalSize) end

function Controller:refresh() end

---@param logicalSize? sf.Vector2u
---@return Engine.Canvas
function Controller:prepare(logicalSize) end

---@param onCovered fun()
function Controller:showDeparture(onCovered) end

---@param onRevealed fun()
function Controller:showArrival(onRevealed) end

function Controller:cancel() end

---@param deltaTime number
function Controller:update(deltaTime) end

---@return boolean
function Controller:getVisible() end

function Controller:draw() end

return Controller
