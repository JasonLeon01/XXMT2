---@meta Source.Scenes.SceneTitle.Controller

---@class Source.Scenes.SceneTitle.Controller: Internal.UIBase.UiController
---@field ui            Internal.UI.Title
---@field model         Source.Scenes.SceneTitle
---@field refreshEvents string[]
---@field active        boolean
---@field index         integer
---@field time          number
---@field first         integer?
---@field last          integer
---@field frame         integer?
---@field story         boolean
---@field new           fun(model: Source.Scenes.SceneTitle): Source.Scenes.SceneTitle.Controller
local SceneTitleController = {}

function SceneTitleController:bind() end

function SceneTitleController:refresh() end

---@param dt number
function SceneTitleController:advance(dt) end

---@param index integer
function SceneTitleController:select(index) end

function SceneTitleController:confirm() end

function SceneTitleController:handleInput() end

return SceneTitleController
