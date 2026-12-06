-- Modules/Backup/BackupLayouts.lua
-- Flows around the saved Edit Mode layouts: save the own layouts of the game,
-- use one of them, restore the missing ones, delete a saved copy.
-- The layouts are not tied to a class. An account layout works for every
-- character. A character layout is only used by its owner, because using it on
-- another character would add a copy there.

AklimeMod_BackupLayouts = {}
local Layouts = AklimeMod_BackupLayouts
local L = AklimeModL or {}
local Api = AklimeMod_BackupApi
local Store = AklimeMod_BackupStore
local EditMode = AklimeMod_BackupEditMode

local RESTORE_FAILURE_TEXT_KEYS = {
    combat       = "bk_combat",
    editModeOpen = "bk_layout_editmode_open",
    unavailable  = "bk_layout_unavailable",
}

-- True when this character may use the saved layout.
function Layouts.IsUsableHere(entry)
    return not entry.ownerKey or entry.ownerKey == Api.GetCharacterKey()
end

-- Reads the own layouts of the game. Returns the entries and the names of
-- the ones that are already saved, because saving would overwrite them.
function Layouts.Prepare()
    local entries = EditMode.CaptureAll()
    local conflicts = {}
    for _, entry in ipairs(entries) do
        if Store.HasLayout(entry.layoutType, entry.name, entry.ownerKey) then
            conflicts[#conflicts + 1] = entry.name
        end
    end
    return entries, conflicts
end

function Layouts.Commit(entries)
    for _, entry in ipairs(entries) do Store.SaveLayout(entry) end
    Api.Print(string.format(L["bk_layout_saved"], #entries))
end

local function ReportRestoreFailure(entry, reason)
    if reason == "full" then
        Api.Print(string.format(L["bk_layout_full"], entry.name))
    elseif reason == "nameTaken" then
        Api.Print(string.format(L["bk_layout_name_taken"], entry.name))
    elseif reason == "otherCharacter" then
        Api.Print(string.format(L["bk_layout_other_character"], entry.name, entry.ownerKey))
    elseif RESTORE_FAILURE_TEXT_KEYS[reason] then
        Api.Print(L[RESTORE_FAILURE_TEXT_KEYS[reason]])
    else
        Api.Print(string.format(L["bk_layout_failed"], entry.name, tostring(reason)))
    end
end

-- Returns true when the layout was added, else false and the reason.
function Layouts.RestoreOne(key, activate)
    local entry = Store.GetLayout(key)
    if not entry then return false, "missing" end
    if not Layouts.IsUsableHere(entry) then
        ReportRestoreFailure(entry, "otherCharacter")
        return false, "otherCharacter"
    end
    local ok, resultOrReason = EditMode.Restore(entry, activate)
    if ok then
        Api.Print(string.format(L["bk_layout_restored"], resultOrReason))
        return true
    end
    ReportRestoreFailure(entry, resultOrReason)
    return false, resultOrReason
end

-- Uses a saved layout. A layout that already exists in the game is only
-- activated. Otherwise it is added first and then activated.
-- Returns true, or false and the reason.
function Layouts.Use(key)
    local entry = Store.GetLayout(key)
    if not entry then return false, "missing" end
    if not Layouts.IsUsableHere(entry) then
        ReportRestoreFailure(entry, "otherCharacter")
        return false, "otherCharacter"
    end
    local ok, reason = EditMode.Activate(entry)
    if ok then
        Api.Print(string.format(L["bk_layout_activated"], entry.name))
        return true
    end
    if reason == "notInGame" then return Layouts.RestoreOne(key, true) end
    ReportRestoreFailure(entry, reason)
    return false, reason
end

-- Adds every saved layout of this character the game does not have yet. A full
-- layout type only blocks that layout, the others are still tried. When the
-- game cannot take layouts at all, the rest is skipped.
function Layouts.RestoreAll()
    for _, item in ipairs(Store.ListLayouts()) do
        local entry = item.entry
        if Layouts.IsUsableHere(entry) and not EditMode.FindIndex(entry.layoutType, entry.name) then
            local ok, reason = Layouts.RestoreOne(item.key, false)
            if not ok and RESTORE_FAILURE_TEXT_KEYS[reason] then return end
        end
    end
end

function Layouts.Delete(key)
    Store.DeleteLayout(key)
end
