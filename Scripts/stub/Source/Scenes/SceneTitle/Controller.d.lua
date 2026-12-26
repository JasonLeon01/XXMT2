---@meta Source.Scenes.SceneTitle.Controller

---@class Source.Scenes.SceneTitle.Controller: Internal.UIBase.UiController
---@field ui            Internal.UI.Title
---@field model         Source.Scenes.SceneTitle
---@field refreshEvents string[]
---@field active        boolean
---@field index         integer
---@field sequence      "Opening" | "Prologue" | nil
---@field story         boolean
---@field new           fun(model: Source.Scenes.SceneTitle): Source.Scenes.SceneTitle.Controller
local SceneTitleController = {}

function SceneTitleController:bind() end

function SceneTitleController:refresh() end

function SceneTitleController:skip() end

---@param name "Opening" | "Prologue"
function SceneTitleController:playIntro(name) end

---@param index integer
function SceneTitleController:select(index) end

function SceneTitleController:confirm() end

function SceneTitleController:handleInput() end

return SceneTitleController
