local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Title")
local Actions = require("Source.XX2.Actions")
local EventKey = require("Enums.EventKey")
---@class Source.Scenes.SceneTitle.Controller
local Controller = {
    refreshEvents = { EventKey.LocaleChanged },
}
local sequences = {
    Opening = { "OpeningWall", "Sky", "Dusk", "Horizon", "Ink" },
    Prologue = { "StoryForest", "StoryShadow", "StoryWall", "StoryShade" },
}

function Controller:bind()
    self.active = true
    self.index = 1
    self.story = false
    self:playIntro("Opening")
    for i = 1, 4 do
        local function selectOption(owner)
            if owner.active and not owner.story and not owner.sequence then owner:select(i) end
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
    Actions.Sound("hover")
    self:refresh()
end
function Controller:refresh()
    local c = self.ui.controls
    c.Focus1:setVisible(self.index == 1)
    c.Focus4:setVisible(self.index == 4)
    for i = 2, 3 do
        if self.index == i then
            self:playAnimation("Focus", "Label" .. i)
        else
            self:stopAnimation("Focus", "Label" .. i)
        end
    end
    local story = self.story or self.sequence ~= nil
    c.Opening:setVisible(not self.story)
    c.Sky:setVisible(self.sequence == "Opening")
    c.Dusk:setVisible(self.sequence == "Opening")
    c.Menu:setVisible(not story)
    c.Prologue:setVisible(self.sequence == "Prologue")
    c.Story:setVisible(self.story)
    c.StoryEnter:setVisible(self.story and not self.sequence)
    c.Continue:setVisible(self.active and story)
    for i = 1, 4 do
        c["Select" .. i]:setVisible(self.active and not story)
    end
    self.view:reflow()
end
function Controller:playIntro(name)
    self.sequence = name
    local targets = sequences[name]
    -- The last target spans the entire transition and hands input back.
    for i = 1, #targets - 1 do
        self:playAnimation(name, targets[i])
    end
    self:playAnimation(name, targets[#targets], self:bindCallback(Controller.skip))
end
function Controller:skip()
    if not self.sequence then return end
    for _, target in ipairs(sequences[self.sequence]) do
        self:stopAnimation(self.sequence, target)
    end
    self.sequence = nil
    self:refresh()
end
function Controller:confirm()
    if not self.active then return end
    if self.sequence then
        self:skip()
    elseif self.story then
        self.active = false
        self:refresh()
        self.model:startGame()
    elseif self.index == 1 then
        Actions.Sound("start")
        self.story = true
        self:playIntro("Prologue")
        self:refresh()
    elseif self.index == 2 then
        self.model:openLoad()
        self:refresh()
    elseif self.index == 3 then
        self.model:toggleConfig()
        self:refresh()
    else
        self.active = false
        self:refresh()
        Actions.Sound("start")
        self.model:startGame(true)
    end
end

function Controller:handleInput()
    if not self.active then return end
    if Actions.Confirm() then
        self:confirm()
    elseif self.sequence then
        if Actions.Back() then self:skip() end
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
