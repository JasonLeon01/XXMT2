---@meta Source.Scenes.SceneEnding.Controller

---@class Source.Scenes.SceneEnding.Controller: Internal.UIBase.UiController
---@field ui      Internal.UI.Ending
---@field model   Source.Scenes.SceneEnding
---@field new     fun(model: Source.Scenes.SceneEnding): Source.Scenes.SceneEnding.Controller
---@field intro   GlobalCore.Animation | nil
---@field musicAt number | nil
local Controller = {}

function Controller:bind() end
function Controller:advance() end
return Controller
