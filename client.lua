-- redm-mapmenu: hold ALT = the map menu of the original RDR2
-- (compass / expanded / regular / off, grey screen while it is open).

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------

local HOLD_TIME = 300 -- ms ALT must be held before the menu opens
local SCREEN_EFFECT = "WheelHUDIn" -- grey screen while the menu is open
local MENU_TITLE = "Map"

-- one prompt per minimap mode; control = the game's own radar key
local MODES = {
    { label = "Compass", control = `INPUT_SIMPLE_RADAR`, mapType = 3 }, -- Z
    { label = "Expanded", control = `INPUT_EXPAND_RADAR`, mapType = 2 }, -- X
    { label = "Regular", control = `INPUT_REGULAR_RADAR`, mapType = 1 }, -- C
    { label = "Off", control = `INPUT_DISABLE_RADAR`, mapType = 0 } -- V
}

local MENU_CONTEXT = `UI_RADAR_EDIT_MODE` -- input context of the radar keys
local FALLBACK_CONTEXT = `OnFoot` -- if the game returns no usable context before the menu opens

local group = GetRandomIntInRange(0, 0xffffff)
local prompts = {}

local held = false
local pressCount = 0
local menuOpen = false
local contextBefore = nil -- input context before the menu opened (set back when it closes)


---------------------------------------------------------------------------
-- Prompts (created once, only shown while the menu is open)
---------------------------------------------------------------------------

for _, mode in ipairs(MODES) do
    local prompt = PromptRegisterBegin()

    PromptSetControlAction(prompt, mode.control)
    PromptSetText(prompt, CreateVarString(10, "LITERAL_STRING", mode.label))
    PromptSetEnabled(prompt, true)
    PromptSetVisible(prompt, true)
    PromptSetGroup(prompt, group, 0)
    PromptRegisterEnd(prompt)

    prompts[#prompts + 1] = prompt
end


---------------------------------------------------------------------------
-- Menu (runs every frame only while ALT is held)
---------------------------------------------------------------------------

local function Pressed(control)
    return IsControlJustPressed(0, control) or IsDisabledControlJustPressed(0, control)
end

-- the prompt of the current minimap mode is greyed out (like in the original game);
-- current comes from the caller: GetMinimapType() still returns the old mode in the frame of SetMinimapType
local function RefreshPrompts(current)
    for index, mode in ipairs(MODES) do
        PromptSetEnabled(prompts[index], mode.mapType ~= current)
    end
end

local function ChooseMode(mode)
    SetMinimapType(mode.mapType)
    RefreshPrompts(mode.mapType)
end

-- the game keeps a set input context: without this the player stays stuck after the menu
local function RestoreContext()
    Citizen.InvokeNative(0x2804658EB7D8A50B, 0, contextBefore) -- _SET_CONTROL_CONTEXT
end

local function OpenMenu()
    menuOpen = true

    contextBefore = Citizen.InvokeNative(0xDDCEB0F26C89C00F, 0, Citizen.ResultAsInteger()) -- _GET_CURRENT_CONTROL_CONTEXT

    -- no context, or still stuck in the radar mode (e.g. after a restart of this script)
    -- (compared unsigned: the game may return the hash signed)
    if not contextBefore or contextBefore == 0 or (contextBefore & 0xFFFFFFFF) == (MENU_CONTEXT & 0xFFFFFFFF) then
        contextBefore = FALLBACK_CONTEXT
    end

    RefreshPrompts(GetMinimapType())
    AnimpostfxPlay(SCREEN_EFFECT)

    while held do
        -- the radar keys only work in the game's radar edit mode (like holding ALT in the original game);
        -- the on-foot keys (V camera, C look behind ...) rest meanwhile
        Citizen.InvokeNative(0x2804658EB7D8A50B, 0, MENU_CONTEXT) -- _SET_CONTROL_CONTEXT

        PromptSetActiveGroupThisFrame(group, CreateVarString(10, "LITERAL_STRING", MENU_TITLE), 0, 0, 0, 0)

        for _, mode in ipairs(MODES) do
            if Pressed(mode.control) then
                ChooseMode(mode)
            end
        end

        Wait(0)
    end

    RestoreContext()
    AnimpostfxStop(SCREEN_EFFECT)

    menuOpen = false
end


---------------------------------------------------------------------------
-- Hold ALT: press opens after HOLD_TIME, release closes
---------------------------------------------------------------------------

RegisterCommand("+mapmenu", function()
    held = true
    pressCount = pressCount + 1

    local thisPress = pressCount

    CreateThread(function()
        Wait(HOLD_TIME)

        -- released meanwhile (short press) or pressed again: nothing to open
        if not held or pressCount ~= thisPress or menuOpen then
            return
        end

        OpenMenu()
    end)
end, false)

RegisterCommand("-mapmenu", function()
    held = false
end, false)

RegisterKeyMapping(
    "+mapmenu",
    "Map Menu (hold)",
    "keyboard",
    "LMENU"
)


---------------------------------------------------------------------------
-- Clean up when the resource stops
---------------------------------------------------------------------------

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    held = false

    if menuOpen then
        RestoreContext()
        AnimpostfxStop(SCREEN_EFFECT)
    end

    for _, prompt in ipairs(prompts) do
        PromptDelete(prompt)
    end
end)
