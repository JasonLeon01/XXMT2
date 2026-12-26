local Core = require("GlobalCore")
local EndingView = require("Source.Scenes.SceneEnding.Controller")
local Actions = require("Source.XX2.Actions")

---@class Source.Scenes.SceneEnding: GlobalCore.SceneBase
local Scene = {}

function Scene:onCreate()
    Core.AudioManager.stopMusic("BGM")
    self._ui = EndingView.new(self)
    self._ui:mount(assert(self:getUIManager()), Core.Display.getGameSize())
end

function Scene:onTick(dt)
    self._ui:advance()
    return super(Scene, self).onTick(dt)
end

function Scene:onInput()
    if Actions.Confirm() or Actions.Back() then
        self:finish()
    end
end

function Scene:finish()
    if self._leaving then
        return
    end
    self._leaving = true
    local Title = require("Source.Scenes.SceneTitle")
    Core.SceneManager.setScene(Title.new())
end

---@diagnostic disable-next-line: unused, engine lifecycle callback
function Scene:onQuit()
    Core.AudioManager.stopSound()
    Core.AudioManager.stopMusic("BGM")
end

function Scene:onDestroy()
    self._ui:dispose()
end

return class(Scene, Core.SceneBase)
