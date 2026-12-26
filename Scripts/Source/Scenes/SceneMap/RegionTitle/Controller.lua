local GlobalCore = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.RegionTitle")

---@class Source.Scenes.SceneMap.RegionTitle.Controller: Internal.UIBase.UiController
local Controller = {}

function Controller:init(logicalSize)
    self._logicalSize = logicalSize
    self._showing = false
    super(Controller, self).init(nil, nil)
end

function Controller:prepare(logicalSize)
    return super(Controller, self).prepare(logicalSize or self._logicalSize)
end

function Controller:refresh()
    self.ui.controls.Cover:setVisible(self._showing)
end

function Controller:showDeparture(onCovered)
    self._showing = true
    self.ui.controls.Cover:setVisible(true)
    self:playAnimation("Departure", "Cover", onCovered)
end

function Controller:showArrival(onRevealed)
    self._firstArrivalFrame = true
    self:playAnimation("Display", "Cover", function ()
        self._showing = false
        self.ui.controls.Cover:setVisible(false)
        onRevealed()
    end)
end

function Controller:cancel()
    self:stopAnimation("Departure", "Cover")
    self:stopAnimation("Display", "Cover")
    self._showing = false
    self._firstArrivalFrame = false
    self.ui.controls.Cover:setVisible(false)
end

function Controller:update(deltaTime)
    if not self._showing then return end
    -- The first delta includes the cost of loading the destination world.
    -- Present its first frame fully covered before starting the reveal.
    if self._firstArrivalFrame then
        self._firstArrivalFrame = false
        return
    end
    self.root:update(deltaTime)
end

function Controller:getVisible()
    return self._showing
end

function Controller:draw()
    self.root:render()
    GlobalCore.Graphics.draw(self.root)
end

return Ui.Define(View, Controller)
