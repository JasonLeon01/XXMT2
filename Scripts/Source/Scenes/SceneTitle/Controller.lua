local Engine = require("Engine")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Title")
local Actions = require("Source.XX2.Actions")
local EventKey = require("Enums.EventKey")
---@class Source.Scenes.SceneTitle.Controller
local Controller = {
    refreshEvents = { EventKey.LocaleChanged },
}
function Controller:bind()
    self.active = true
    self.index = 1
    self.story = false
    self.time = 0
    self.first = 7
    self.last = 59
end
function Controller:refresh()
    self:setText("Unavailable", self.index == 4 and Locale.GetContent("XX_SOON") or "")
    local c = self.ui.controls
    c.Focus1:setVisible(self.index == 1)
    c.Focus4:setVisible(self.index == 4)
    c.Label2:setColour(self.index == 2 and sf.Color.new(44, 255, 147, 255) or sf.Color.White)
    c.Label3:setColour(self.index == 3 and sf.Color.new(44, 255, 147, 255) or sf.Color.White)
    c.Story:setVisible(self.story or self.first ~= nil)
end
function Controller:advance(dt)
    if not self.first then return end
    self.time = self.time + dt
    local frame = self.first + math.floor(self.time * 26)
    if frame==self.frame then return end
    self.frame = frame
    if frame > self.last then
        self.first = nil
        self:setProperty("Story", "texture", "/Game/Assets/System/XX2/Prologue.png")
        self:refresh()
    else
        self.ui.controls.Story:setVisible(true)
        self:setProperty("Story", "texture", "/Game/Assets/System/XX2/Opening/" .. frame .. ".png")
    end
end

function Controller:handleInput()
    if not self.active then return end
    local click = Actions.Click()
    local accept = Actions.Confirm()
    if self.first then
        if click or accept or Actions.Back() then self:advance(3) end
        return
    end
    if self.story then
        if accept or click then
            self.active = false
            self.model:startGame()
        elseif Actions.Back() then
            self.story = false
            self:refresh()
        end
        return
    end
    local pos = Engine.Input.getMousePosition()
    local step = Actions.Step()
    local idx = self.index
    local over = math.floor((pos.x - 11) / 140) + 1
    local hit = pos.y >= 363 and pos.y < 395 and over >= 1 and over <= 4 and (pos.x - 11) % 140 < 128
    if hit and (click or pos.x~=self.mouseX or pos.y~=self.mouseY) then idx=over end
    self.mouseX = pos.x
    self.mouseY = pos.y
    if step~=0 then idx=(idx-1+step)%4+1 end
    if idx ~= self.index then
        self.index = idx
        Actions.Sound(3917)
        self:refresh()
    end
    if accept or (click and hit) then
        if self.index == 1 then
            Actions.Sound(3915)
            self.story = true
            self.time = 0
            self.first = 63
            self.last = 119
            self:advance(0)
            self:refresh()
        elseif self.index == 2 then
            self.model:openLoad()
        elseif self.index == 3 then
            self.model:toggleConfig()
        else
            Actions.Sound(3919)
        end
    end
end
return Ui.Define(View, Controller)
