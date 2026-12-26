local Core = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Ending")
local Actions = require("Source.XX2.Actions")

---@class Source.Scenes.SceneEnding.Controller: Internal.UIBase.UiController
local Controller = {}

function Controller:bind()
    local controls = self.ui.controls
    controls.Aftermath:setVisible(false)
    controls.Fade:setVisible(false)
    self.intro = Actions.Play(controls.Finale, "Finale", 285, 230)
    self.musicAt = Actions.Tag(self.intro, "music")
    Actions.BindButton(self, "Skip", function (owner)
        owner.model:finish()
    end)
end

function Controller:advance()
    local clip = self.intro
    if not clip then
        return
    end
    if self.musicAt and clip:getFrameIndex() >= self.musicAt * 30 then
        self.musicAt = nil
        local music = Core.AudioManager.playMusic("BGM", "/Game/Assets/Musics/3680.mp3")
        if music then
            music:setLooping(true)
        end
    end
    if not clip:isFinished() then
        return
    end
    self.intro = nil
    local controls = self.ui.controls
    controls.Finale:setVisible(false)
    controls.Aftermath:setVisible(true)
    self:playAnimation("Roll", "Credits", function ()
        controls.Credits:setVisible(false)
        controls.Fade:setVisible(true)
        self:playAnimation("Close", "Fade", function ()
            self.model:finish()
        end)
    end)
end

return Ui.Define(View, Controller)
