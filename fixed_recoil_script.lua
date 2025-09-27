LC = 1   -- Left-Click (Fire)
RC = 3   -- Right-Click (Aim)

EnablePrimaryMouseButtonEvents(true)

-- Recoil control stages with different intensities and horizontal adjustments
local stages = {
    {name = "Off", value = 0, horizontal = 0},
    {name = "Mozzie", value = 25, horizontal = 0},
    {name = "Valk/Lession/Thunderbolt", value = 30, horizontal = 0},
    {name = "Ela", value = 53, horizontal = 1},
    {name = "Capitao", value = 14, horizontal = 0},
    {name = "Alibi/Nomad", value = 45, horizontal = -1},
    {name = "Vigil SMG", value = 65, horizontal = 3},
    {name = "Doc", value = 20, horizontal = 0},
    {name = "ACE/Zofia", value = 60, horizontal = -1},
    {name = "Zero", value = 21, horizontal = 0},
    {name = "Goyo/Mira", value = 47, horizontal = -1},
    {name = "DMR Rapid", value = 18, horizontal = 0, rapidFire = true, clickHold = 8, fireDelay = 0, startDelay = 0},  -- Rapid-fire DMR macro with light pull-down
    {name = "Twitch", value = 102, horizontal = -1}  -- Twitch has more horizontal recoil
}

local currentStage = 1  -- Start with first stage (Off)
local isEnabled = false
local recoilDelay = 10  -- Added delay between adjustments

local function ButtonsHeld()
    return IsMouseButtonPressed(LC) and IsMouseButtonPressed(RC)
end

local function WaitIfHeld(duration)
    if not duration or duration <= 0 then
        return ButtonsHeld()
    end

    local waited = 0
    while waited < duration and ButtonsHeld() do
        Sleep(1)
        waited = waited + 1
    end

    return ButtonsHeld()
end

function OnEvent(event, arg)
    -- Middle mouse button toggles through stages
    if event == "MOUSE_BUTTON_PRESSED" and arg == 3 then
        currentStage = currentStage + 1
        if currentStage > #stages then
            currentStage = 1
        end
        isEnabled = (currentStage ~= 1)  -- Disable if stage is "Off"
        local stage = stages[currentStage]
        local modeNote = stage.rapidFire and " | Rapid Fire" or ""
        OutputLogMessage("Recoil Control: %s (Vertical: %d, Horizontal: %d%s)\n",
                       stage.name,
                       stage.value,
                       stage.horizontal,
                       modeNote)
    end
    
    -- Left mouse button recoil control when enabled
    if isEnabled and IsKeyLockOn("capslock") then
        if event == "MOUSE_BUTTON_PRESSED" and arg == LC and IsMouseButtonPressed(RC) then
            local stage = stages[currentStage]

            if stage.rapidFire then
                -- Rapid fire mode - continuous firing without delays
                while ButtonsHeld() do
                    -- Press and release mouse button quickly
                    PressMouseButton(LC)
                    Sleep(stage.clickHold or 8)
                    ReleaseMouseButton(LC)
                    
                    -- Apply recoil compensation
                    if stage.horizontal ~= 0 or stage.value ~= 0 then
                        MoveMouseRelative(stage.horizontal, stage.value)
                    end
                    
                    -- Small delay between shots for rapid fire (adjust as needed)
                    Sleep(2)
                    
                    -- Check if still holding buttons
                    if not ButtonsHeld() then
                        break
                    end
                end
            else
                local shotCount = 0

                while ButtonsHeld() do
                    if shotCount > 5 then  -- After 5 shots, full pattern
                        MoveMouseRelative(stage.horizontal, stage.value)
                    elseif shotCount > 2 then  -- After 2 shots, moderate pattern
                        MoveMouseRelative(stage.horizontal, stage.value)
                    elseif shotCount > 1 then  -- After first shot, light pattern
                        MoveMouseRelative(stage.horizontal, stage.value)
                    end

                    if not WaitIfHeld(recoilDelay) then
                        break
                    end

                    shotCount = shotCount + 1
                end
            end
        end
    end
    
    if IsKeyLockOn("scrolllock")then
        if event == "MOUSE_BUTTON_PRESSED" and arg == 5 then
            -- Q (15ms) -> 29ms delay -> E (15ms) -> 15ms delay -> Q (15ms) -> 15ms delay -> E (15ms)
            PressKey("q")
            Sleep(1)
            ReleaseKey("q")
            Sleep(3)
            PressKey("e")
            Sleep(1)
            ReleaseKey("e")
            Sleep(1)
            PressMouseButton(1)
            Sleep(1)
            ReleaseMouseButton(1)
            ReleaseMouseButton(2)
            Sleep(1)
            PressKey("q")
            Sleep(1)
            ReleaseKey("q")
            Sleep(1)
            PressKey("e")
            Sleep(1)
            ReleaseKey("e")
        end

        -- For side button 5 (usually the 'forward' button) - remove if not needed
        if event == "MOUSE_BUTTON_PRESSED" and arg == 4 then
            PressKey("e")
            Sleep(15)
            ReleaseKey("e")
            Sleep(29)
            PressKey("q")
            Sleep(15)
            ReleaseKey("q")
            Sleep(15)
            PressMouseButton(1)
            Sleep(15)
            ReleaseMouseButton(1)
            PressKey("e")
            Sleep(15)
            ReleaseKey("e")
            Sleep(15)
            PressKey("q")
            Sleep(15)
            ReleaseKey("q")
        end
    end
    if IsKeyLockOn("numlock")then
    if event == "MOUSE_BUTTON_PRESSED" and arg == 5 then
           -- Q (15ms) -> 29ms delay -> E (15ms) -> 15ms delay -> Q (15ms) -> 15ms delay -> E (15ms)
            PressKey("q")
            Sleep(13)
            ReleaseKey("q")
            Sleep(20)
            PressKey("e")
            Sleep(13)
            ReleaseKey("e")
            Sleep(13)
            PressKey("q")
            Sleep(13)
            ReleaseKey("q")
        end
    
        -- For side button 5 (usually the 'forward' button) - remove if not needed
        if event == "MOUSE_BUTTON_PRESSED" and arg == 4 then
            PressKey("e")
            Sleep(13)
            ReleaseKey("e")
            Sleep(20)
            PressKey("q")
            Sleep(13)
            ReleaseKey("q")
            Sleep(13)
            PressKey("e")
            Sleep(13)
            ReleaseKey("e")
        end
    end
end