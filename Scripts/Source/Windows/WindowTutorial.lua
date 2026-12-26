local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowTutorial")

---@class Source.Windows.WindowTutorial.Controller
local Controller = {
    _EXPLANATION_HORIZONTAL_PADDING = 2,
}

Controller.windowOptions = { screen = true, hidden = true, focusable = false }
Controller.SHRINK_DURATION = 0.25
local DEFAULT_DURATION = Controller.SHRINK_DURATION

function Controller:init()
    self._capture = nil
    self._rect = nil
    self._ready = false
    self._finished = true
end

function Controller:open(rect, text)
    assert(self._finished, "Tutorial window is already showing a tutorial")
    local size = GlobalCore.Display.getGameSize()
    assert(rect.size.x > 0 and rect.size.y > 0, "Tutorial rectangle must have positive dimensions")
    assert(rect.position.x >= 0 and rect.position.y >= 0
            and rect.position.x + rect.size.x <= size.x and rect.position.y + rect.size.y <= size.y,
        "Tutorial rectangle must fit within the logical screen")
    self._rect = rect:copy()
    self._ready = false
    self.host:resize(size)
    self:prepare(size)
    self:refreshText(text)
    self.ui.controls["Explanation"]:setVisible(false)
    self.ui.controls["Border"]:setVisible(false)
    self:_layoutOpening()
    self._capture = Engine.Input.captureInput()
    self._finished = false
    self.host:setVisible(true)
    for _, name in ipairs({ "Top", "Bottom", "Left", "Right", "TopLeft", "TopRight", "BottomLeft" }) do
        self:playAnimation("Open", name .. "Curtain")
    end
    self:playAnimation("Open", "BottomRightCurtain", function ()
        self._ready = true
        self.ui.controls.Explanation:setVisible(true)
        self.ui.controls.Border:setVisible(true)
        self:playAnimation("Flash", "Border")
        assert(self._capture):setConfirmEnabled(true)
    end)
end

function Controller:refreshText(text)
    if self._rect == nil then
        return
    end
    local size = GlobalCore.Display.getGameSize()
    local wrapped = Engine.TextLayout.wrapPlainText(
        text, size.x - Controller._EXPLANATION_HORIZONTAL_PADDING, self.ui.controls["Explanation"]
    )
    self.ui.controls["Explanation"]:setString(wrapped)
    local bounds = self.ui.controls["Explanation"]:getLocalBounds()
    local x = math.max(0, math.min(self._rect.position.x + self._rect.size.x / 2, size.x - bounds.size.x))
    local y = self._rect.position.y + self._rect.size.y + 0.0
    if y + bounds.size.y > size.y then
        y = self._rect.position.y - bounds.size.y
    end
    self.ui.controls["Explanation"]:setOrigin(bounds.position)
    self.ui.controls["Explanation"]:setPosition(sf.Vector2f.new(x, math.max(0, y)))
end

local function place(control, x, y, w, h)
    control:setPosition(sf.Vector2f.new(x, y))
    control:setSize(sf.Vector2f.new(w, h))
end

-- Layout is fixed at open. The corner pieces shrink vertically while the
-- side curtains grow, keeping translucent regions disjoint during the reveal.
function Controller:_layoutOpening()
    local rect = assert(self._rect)
    local size = GlobalCore.Display.getGameSize()
    local x, y = rect.position:unpack()
    local w, h = rect.size:unpack()
    local right, bottom = x + w, y + h
    local controls = self.ui.controls
    place(controls.TopCurtain, 0, 0, size.x, y)
    place(controls.BottomCurtain, 0, bottom, size.x, size.y - bottom)
    place(controls.LeftCurtain, 0, y, x, h)
    place(controls.RightCurtain, right, y, size.x - right, h)
    place(controls.TopLeftCurtain, 0, 0, x, y)
    place(controls.TopRightCurtain, right, 0, size.x - right, y)
    place(controls.BottomLeftCurtain, 0, bottom, x, size.y - bottom)
    place(controls.BottomRightCurtain, right, bottom, size.x - right, size.y - bottom)
    place(controls.Border, x, y, w, h)
end

function Controller:update(deltaTime)
    if not self._ready and not self._finished then
        deltaTime = deltaTime * DEFAULT_DURATION / self.host.SHRINK_DURATION
    end
    super(Class.type(self.host), self.host).update(deltaTime)
end

function Controller:onTick(_deltaTime)
    if self._ready and self._capture and self._capture:consumeConfirm() then
        self:close()
    end
end

function Controller:isFinished()
    return self._finished
end

function Controller:close()
    if self._capture ~= nil then
        self._capture:release()
        self._capture = nil
    end
    self:stopAnimation("Open", "BottomRightCurtain")
    self:stopAnimation("Flash", "Border")
    self._finished = true
    self._ready = false
    self.host:setVisible(false)
end

function Controller:dispose()
    self:close()
    super(Controller, self).dispose()
end

return Ui.DefineWindow(View, Controller)
