-- Modules/Backup/BackupAccountSettings.lua
-- Flows around the saved settings of the game menus Gameplay and Accessibility:
-- save them once for the whole account, restore them, delete the saved copy.
-- There is one saved state, it does not belong to a class or a character.

AklimeMod_BackupAccountSettings = {}
local AccountSettings = AklimeMod_BackupAccountSettings
local L = AklimeModL or {}
local Api = AklimeMod_BackupApi
local Store = AklimeMod_BackupStore
local GameSettings = AklimeMod_BackupGameSettings

local MAX_NAMES_IN_CHAT = 12
local NAME_SEPARATOR    = ", "

-- Why the settings cannot be read or changed right now, as a locale key, or nil.
function AccountSettings.GetBlocker()
    if not GameSettings.IsAvailable() then return "bk_settings_unavailable" end
    if InCombatLockdown() then return "bk_combat" end
    -- An open options window may hold values that are not applied yet
    if SettingsPanel:IsShown() then return "bk_settings_panel_open" end
end

-- Saves the current settings and replaces the saved state.
-- Returns the number of saved settings, or nil and the key of the reason.
function AccountSettings.Save()
    local blocker = AccountSettings.GetBlocker()
    if blocker then return nil, blocker end
    local snapshot = GameSettings.Capture()
    if snapshot.count == 0 then return nil, "bk_settings_none_found" end
    Store.SaveSettings({
        savedAt = time(),
        savedBy = Api.GetCharacterKey(),
        count   = snapshot.count,
        values  = snapshot.values,
        colors  = snapshot.colors,
    })
    return snapshot.count
end

-- "A, B, C and 4 more", the names cut to what fits in the chat.
local function JoinNames(names)
    local shown = {}
    for index = 1, math.min(#names, MAX_NAMES_IN_CHAT) do shown[index] = names[index] end
    local text = table.concat(shown, NAME_SEPARATOR)
    if #names > MAX_NAMES_IN_CHAT then
        text = text .. " " .. string.format(L["bk_settings_more"], #names - MAX_NAMES_IN_CHAT)
    end
    return text
end

local function PrintResult(result)
    Api.Print(string.format(L["bk_settings_restored"], #result.changed, result.unchanged, #result.failed))
    if #result.changed > 0 then
        Api.Print("  " .. string.format(L["bk_settings_changed_list"], JoinNames(result.changed)))
    end
    if #result.failed > 0 then
        Api.Print("  " .. string.format(L["bk_settings_failed_list"], JoinNames(result.failed)))
    end
end

-- Writes the saved values back and prints what changed. Returns the result,
-- or nil and the key of the reason.
function AccountSettings.Restore()
    local blocker = AccountSettings.GetBlocker()
    if blocker then return nil, blocker end
    local saved = Store.GetSettings()
    if not saved then return nil, "bk_no_settings" end
    local result = GameSettings.Apply(saved)
    PrintResult(result)
    return result
end

function AccountSettings.Delete()
    Store.DeleteSettings()
end
