local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local System = require("Source.System")
local sounds = require("Source.XX2.Catalog").sfx
local Input = Engine.Input
local Actions = {}
function Actions.Confirm()
    return Input.getKeyPressed(sf.Keyboard.Key.Enter, true) or Input.getKeyPressed(sf.Keyboard.Key.Space, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getA(), true)
end
function Actions.Back()
    return Input.isActionTriggered(Input.getCancelKeys(), true)
end
function Actions.Step()
    if Input.isActionTriggered(Input.getLeftKeys(), true) or Input.isActionTriggered(Input.getUpKeys(), true) then
        return -1
    end
    if Input.isActionTriggered(Input.getRightKeys(), true) or Input.isActionTriggered(Input.getDownKeys(), true) then
        return 1
    end
    return 0
end
function Actions.Sound(name)
    return System.PlaySE(assert(sounds[name], name))
end
-- The canvas owns playback, audio cues and retirement of finished clips.
function Actions.Play(canvas, name, x, y)
    local data = Data.GetAnimation(name)
    local animation = GlobalCore.Animation.new(data, false)
    animation:setPosition(sf.Vector2f.new(x, y))
    canvas:addAnim(animation)
    return animation, data.frameRate
end
function Actions.Tag(animation, name)
    for _, cue in ipairs(animation:getAllTimeTags()) do
        if cue.tag==name then return cue.time end
    end
    error("Missing animation tag: " .. name)
end
-- Ludork resolves the authored button bounds, touch capture and release.
-- Directional input stays on the same selection as pointer input.
function Actions.BindButton(owner, name, click, hover)
    local button = owner:requireControl(name)
    ---@cast button Engine.Button
    button:setCanReceiveFocus(false)
    button:addClickCallback(owner:bindCallback(function (controller, _, event)
            if event.button == sf.Mouse.Button.Left then
                -- A short click can press and release in one update. Consume it
                -- before the callback reveals another button under the pointer.
                Input.getMouseButtonPressed(event.button, true)
                Input.getMouseButtonReleased(event.button, true)
            elseif event.button ~= nil then
                return
            end
            click(controller)
        end))
    if hover then
        local track = owner:bindCallback(function (controller)
            if Input.isMouseInputMode() and Input.isMouseMoved() then hover(controller) end
        end)
        button:addHoverCallback(track)
        button:addMouseMovedCallback(track)
    end
end
-- The SWF scales mybar in whole percentage points inside a fixed gold frame.
function Actions.ChargeBar(image, value, limit, height)
    local percent = math.clamp(math.floor(value * 100 / math.max(1, limit) + .5), 0, 100)
    image:setVisible(percent > 0)
    if percent > 0 then image:setScale(sf.Vector2f.new(percent / 100, height / 3)) end
end
return Actions
