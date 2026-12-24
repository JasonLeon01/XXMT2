local Engine=require("Engine")
local Locale=require("Source.Locale.Core")
local Ui=require("Internal.UIBase.Ui")
local View=require("Internal.UI.Title")
local Actions=require("Source.XX2.Actions")
local EventKey=require("Enums.EventKey")
---@class Source.Scenes.SceneTitle.Controller
local Controller={refreshEvents={EventKey.LocaleChanged}}
function Controller:bind()
    self.active=true
    self.index=1
    self.story=false
end
function Controller:refresh()
    self:setText("Label2",Locale.GetContent("XX_LOAD"))
    self:setText("Label3",Locale.GetContent("XX_CONFIG"))
    self:setText("Unavailable",self.index==4 and Locale.GetContent("XX_SOON") or "")
    for i=1,4 do self.ui.controls["Focus"..i]:setVisible(self.index==i) end
    self.ui.controls.Story:setVisible(self.story)
end
function Controller:handleInput()
    if not self.active then return end
    local click=Actions.Click()
    local accept=Actions.Confirm()
    if self.story then
        if accept or click then
            self.active=false
            self.model:startGame()
        elseif Actions.Back() then
            self.story=false
            self:refresh()
        end
        return
    end
    local pos=Engine.Input.getMousePosition()
    local step=Actions.Step()
    local idx=self.index
    local over=math.floor((pos.x-11)/140)+1
    local hit=pos.y>=363 and pos.y<395 and over>=1 and over<=4 and (pos.x-11)%140<128
    if hit and (click or pos.x~=self.mouseX or pos.y~=self.mouseY) then idx=over end
    self.mouseX=pos.x
    self.mouseY=pos.y
    if step~=0 then idx=(idx-1+step)%4+1 end
    if idx~=self.index then
        self.index=idx
        Actions.Sound(3917)
        self:refresh()
    end
    if accept or (click and hit) then
        if self.index==1 then
            Actions.Sound(3915)
            self.story=true
            self:refresh()
        elseif self.index==2 then self.model:openLoad()
        elseif self.index==3 then self.model:toggleConfig()
        else Actions.Sound(3919) end
    end
end
return Ui.Define(View,Controller)
