local Core = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Ending")
local Actions = require("Source.XX2.Actions")

---@class Source.Scenes.SceneEnding.Controller: Internal.UIBase.UiController
local Controller = {}

function Controller:bind()
    local controls = self.ui.controls
    controls.Fade:setVisible(false)
    Actions.BindButton(self, "Skip", function (owner)
        owner.model:finish()
    end)
    self:playAnimation("Finale", "Whiteout")
    self:playAnimation("Finale", "Pulse")
    self:playAnimation("Finale", "Tableau")
    self:playAnimation("Finale", "Blackout")
    self:playAnimation("Finale", "Veil", function ()
        Actions.Sound("fracture")
    end)
    self:playAnimation("Finale", "Cracks", function ()
        self.discharge = Actions.Sound("discharge")
        if self.discharge then self.discharge:setLooping(true) end
    end)
    self:playAnimation("Finale", "Bolt", function ()
        if self.discharge then
            self.discharge:stop()
            self.discharge = nil
        end
    end)
    self:playAnimation("Finale", "Palace", function ()
        controls.Finale:setVisible(false)
        local music = Core.AudioManager.playMusic("BGM", "/Game/Assets/Musics/3680.mp3")
        if music then
            music:setLooping(true)
        end
    end)
    self:playAnimation("Finale", "Shade", function ()
        self:playAnimation("Roll", "Credits", function ()
            controls.Credits:setVisible(false)
            controls.Fade:setVisible(true)
            self:playAnimation("Close", "Fade", function ()
                self.model:finish()
            end)
        end)
    end)
end

return Ui.Define(View, Controller)
