---@meta Source.Scenes.SceneEnding.Controller

---@class Source.Scenes.SceneEnding.Controller: Internal.UIBase.UiController
---@field ui        Internal.UI.Ending
---@field model     Source.Scenes.SceneEnding
---@field new       fun(model: Source.Scenes.SceneEnding): Source.Scenes.SceneEnding.Controller
---@field discharge sf.Sound | nil
local Controller = {}

function Controller:bind() end
return Controller
