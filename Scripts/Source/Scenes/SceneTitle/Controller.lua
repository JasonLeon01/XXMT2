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
    for i = 1, 4 do
        local function selectOption(owner)
            if owner.active and not owner.story and not owner.first then owner:select(i) end
        end
        Actions.BindButton(self, "Select" .. i, function (owner)
            selectOption(owner)
            owner:confirm()
        end, selectOption
        )
    end
    Actions.BindButton(self, "Continue", Controller.confirm)
end
function Controller:select(index)
    if index == self.index then return end
    self.index = index
    Actions.Sound(3917)
    self:refresh()
end
function Controller:refresh()
    self:setText("Unavailable", self.index == 4 and Locale.GetContent("XX_SOON") or "")
    local c = self.ui.controls
    c.Focus1:setVisible(self.index == 1)
    c.Focus4:setVisible(self.index == 4)
    c.Label2:setColour(self.index == 2 and sf.Color.new(44, 255, 147, 255) or sf.Color.White)
    c.Label3:setColour(self.index == 3 and sf.Color.new(44, 255, 147, 255) or sf.Color.White)
    local story = self.story or self.first ~= nil
    c.Story:setVisible(story)
    c.Continue:setVisible(self.active and story)
    for i = 1, 4 do
        c["Select" .. i]:setVisible(self.active and not story)
    end
    self.view:reflow()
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

function Controller:confirm()
    if not self.active then return end
    if self.first then
        self:advance(3)
    elseif self.story then
        self.active = false
        self:refresh()
        self.model:startGame()
    elseif self.index == 1 then
        Actions.Sound(3915)
        self.story = true
        self.time = 0
        self.first = 63
        self.last = 119
        self:advance(0)
        self:refresh()
    elseif self.index == 2 then
        self.model:openLoad()
        self:refresh()
    elseif self.index == 3 then
        self.model:toggleConfig()
        self:refresh()
    else
        Actions.Sound(3919)
    end
end

function Controller:handleInput()
    if not self.active then return end
    if Actions.Confirm() then
        self:confirm()
    elseif self.first then
        if Actions.Back() then self:advance(3) end
    elseif self.story then
        if Actions.Back() then
            self.story = false
            self:refresh()
        end
    else
        local step = Actions.Step()
        if step ~= 0 then self:select((self.index - 1 + step) % 4 + 1) end
    end
end
return Ui.Define(View, Controller)
