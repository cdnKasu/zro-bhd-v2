local sampleData <const> = {
    header = "Weapons Testing",
    listed = {
        [1] = {label= "Material Hit", content = "-5125522"},
        [2] = {label = "Weapon Hash", content = "WEAPON_PISTOL"},
        [3] = {label = "Weapon Type", content = "Pistol"},
        [4] = {label = "Distance Fired", content = "84.5M"},
        [5] = {label = "Impact Coordinate", content = "vector3(242.0, 2428.0, 42.2)", copy = true},
    },
    footer = "Resource: zro-weapons_testing"
} -- only using temp

local currentDataInMenu = {} -- Has All of the Data currently in the menu.

function DisplayData(data)
    if not ValidateData(data) then
        return false, "Cannot validate data!", data
    end

    SendNuiMessage(json.encode({
        event = 'updateList',
        options = data,
    }, {}))

    Wait(50)

    SetUiVisible(true)
end

function ShowListedContent(data)
    if not data then
        data = currentDataInMenu

        if not next(currentDataInMenu) then
            return false, "There is no data provided!"
        end

        print("Showing Previous Data, because no data was provided!")
    end

    DisplayData(data)
end

exports("ShowListedContent", ShowListedContent)

local UiPanelOpen = false
local isUiVisible = false

function GiveFocus(state)
    SetNuiFocus(state, state)
    UiPanelOpen = state
end

function SetUiVisible(state)
    -- SendNuiMessage to be visible.
    isUiVisible = state
end

RegisterCommand("+give_dev_tool_list_menu_ui_focus", function ()
    GiveFocus(not UiPanelOpen)
end, false)

exports['zro-keybinds']:InitKeybind('+give_dev_tool_list_menu_ui_focus', "Dev | Give List Menu UI Focus", 'keyboard', 'U')

RegisterCommand("dev_list_menu", function ()
    SetUiVisible(not isUiVisible)
end, false)

exports['zro-keybinds']:InitKeybind('dev_list_menu', "Dev | Open List Menu", 'keyboard', 'H')