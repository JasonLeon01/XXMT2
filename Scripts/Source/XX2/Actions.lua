local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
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
function Actions.Sound(id)
    GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/XX2/" .. id .. ".mp3")
end
-- Ludork resolves the authored button bounds, touch capture and release.
-- Directional input stays on the same selection as pointer input.
function Actions.BindButton(owner, name, click, hover)
    local button = owner:requireControl(name)
    ---@cast button Engine.Button
    button:setCanReceiveFocus(false)
    button:addClickCallback(owner:bindCallback(function (controller, _, event)
            if event.button == nil or event.button == sf.Mouse.Button.Left then
                click(controller)
            end
        end))
    if hover then
        local track = owner:bindCallback(function (controller)
            if Input.isMouseInputMode() and Input.isMouseMoved() then hover(controller) end
        end)
        button:addHoverCallback(track)
        button:addMouseMovedCallback(track)
    end
end
return Actions
