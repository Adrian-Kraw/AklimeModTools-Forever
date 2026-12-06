-- Modules/Backup/BackupClickBindings.lua
-- Click bindings (mouse clicks on unit frames). Class specific, because they
-- hold spells. Macros are saved by name and text, since the macro index can
-- change when macros were created while loading.

AklimeMod_BackupClickBindings = {}
local ClickBindings = AklimeMod_BackupClickBindings
local Macros = AklimeMod_BackupMacros
local Result = AklimeMod_BackupResult

local FALLBACK_MACRO_TYPE = 2

local function MacroType()
    return (Enum and Enum.ClickBindingType and Enum.ClickBindingType.Macro) or FALLBACK_MACRO_TYPE
end

function ClickBindings.IsAvailable()
    return C_ClickBindings ~= nil
        and C_ClickBindings.GetProfileInfo ~= nil
        and C_ClickBindings.SetProfileByInfo ~= nil
end

-- Returns the list and its length, or nil when the feature does not exist.
function ClickBindings.Capture()
    if not ClickBindings.IsAvailable() then return nil, 0 end
    local list = {}
    for _, info in ipairs(C_ClickBindings.GetProfileInfo()) do
        local entry = {
            type      = info.type,
            actionID  = info.actionID or 0,
            button    = info.button,
            modifiers = info.modifiers or 0,
        }
        if info.type == MacroType() then
            local name, _, body = GetMacroInfo(info.actionID)
            entry.macroName, entry.macroBody = name, body
        end
        list[#list + 1] = entry
    end
    return list, #list
end

local function ResolveMacroId(entry, macroIndex)
    if not entry.macroName then return nil end
    return Macros.Find(macroIndex, entry.macroName, entry.macroBody)
end

-- macroIndex is the lookup of the macro restore.
function ClickBindings.Apply(list, macroIndex)
    local result = Result.New()
    if not ClickBindings.IsAvailable() then return result end
    local profile = {}
    for _, entry in ipairs(list or {}) do
        local actionID = entry.actionID
        local keep = true
        if entry.type == MacroType() then
            actionID = ResolveMacroId(entry, macroIndex)
            keep = actionID ~= nil
        end
        if keep then
            profile[#profile + 1] = {
                type      = entry.type,
                actionID  = actionID,
                button    = entry.button,
                modifiers = entry.modifiers,
            }
            Result.AddOk(result)
        else
            Result.AddFailed(result, entry.macroName or entry.button)
        end
    end
    C_ClickBindings.SetProfileByInfo(profile)
    return result
end
