-- Modules/Backup/BackupEditMode.lua
-- Edit Mode layouts. Only the own layouts (account and character layouts) are
-- handled, the Blizzard presets come back by themselves.
-- Restoring adds the layout the same way Blizzard's own import does: the saved
-- list is extended and written back with C_EditMode.SaveLayouts, then the game
-- is told about the new layout. Existing layouts are never touched, and a
-- layout whose name is taken is not added under another name, so no copy exists.

AklimeMod_BackupEditMode = {}
local EditMode = AklimeMod_BackupEditMode
local Api = AklimeMod_BackupApi

local DEFAULT_MAX_LAYOUTS_PER_TYPE = 5
local FALLBACK_PRESET_COUNT        = 3

function EditMode.IsAvailable()
    return C_EditMode ~= nil
        and C_EditMode.GetLayouts ~= nil
        and C_EditMode.SaveLayouts ~= nil
        and C_EditMode.OnLayoutAdded ~= nil
        and Enum ~= nil
        and Enum.EditModeLayoutType ~= nil
end

local function IsOwnLayoutType(layoutType)
    return layoutType == Enum.EditModeLayoutType.Account
        or layoutType == Enum.EditModeLayoutType.Character
end

local function MaxLayoutsPerType()
    local consts = Constants and Constants.EditModeConsts
    return (consts and consts.EditModeMaxLayoutsPerType) or DEFAULT_MAX_LAYOUTS_PER_TYPE
end

-- Number of Blizzard presets in front of the saved layouts. The active layout
-- index of the game counts them.
local function PresetCount()
    local meta = Enum.EditModePresetLayoutsMeta
    return (meta and meta.NumValues) or FALLBACK_PRESET_COUNT
end

local function CountLayoutsOfType(layouts, layoutType)
    local count = 0
    for _, layout in ipairs(layouts) do
        if layout.layoutType == layoutType then count = count + 1 end
    end
    return count
end

-- A layout with this name exists, whatever its type. Restore does not rename,
-- so no numbered copy can appear.
local function IsNameTaken(layouts, name)
    for _, layout in ipairs(layouts) do
        if layout.layoutName == name then return true end
    end
    return false
end

-- Account layouts stand before character layouts in the saved list.
local function FindInsertPosition(layouts, layoutType)
    local lastOfType, lastAccount
    for index, layout in ipairs(layouts) do
        if layout.layoutType == layoutType then lastOfType = index end
        if layout.layoutType == Enum.EditModeLayoutType.Account then lastAccount = index end
    end
    if lastOfType then return lastOfType + 1 end
    if layoutType == Enum.EditModeLayoutType.Character then return (lastAccount or 0) + 1 end
    return 1
end

-- Returns the own layouts of the game as entries for the store.
function EditMode.CaptureAll()
    local entries = {}
    if not EditMode.IsAvailable() then return entries end
    local info = C_EditMode.GetLayouts()
    for _, layout in ipairs(info.layouts) do
        if IsOwnLayoutType(layout.layoutType) then
            local isCharacterLayout = layout.layoutType == Enum.EditModeLayoutType.Character
            entries[#entries + 1] = {
                name       = layout.layoutName,
                layoutType = layout.layoutType,
                savedAt    = time(),
                savedBy    = Api.GetCharacterKey(),
                -- Only a character layout belongs to one character
                ownerKey   = isCharacterLayout and Api.GetCharacterKey() or nil,
                data       = CopyTable(layout),
            }
        end
    end
    return entries
end

-- Why layouts cannot be changed right now, or nil.
local function GetBlocker()
    if not EditMode.IsAvailable() then return "unavailable" end
    if InCombatLockdown() then return "combat" end
    if EditModeManagerFrame and EditModeManagerFrame:IsShown() then return "editModeOpen" end
end

-- Adds the saved layout to the game. Returns true and the name, or false and
-- a reason: unavailable, combat, editModeOpen, full, nameTaken, invalidName, failed.
function EditMode.Restore(entry, activate)
    local blocker = GetBlocker()
    if blocker then return false, blocker end

    local info = C_EditMode.GetLayouts()
    if IsNameTaken(info.layouts, entry.name) then return false, "nameTaken" end
    if CountLayoutsOfType(info.layouts, entry.layoutType) >= MaxLayoutsPerType() then
        return false, "full"
    end

    local layout = CopyTable(entry.data)
    layout.layoutName = entry.name
    layout.layoutType = entry.layoutType
    if not C_EditMode.IsValidLayoutName(layout.layoutName) then return false, "invalidName" end

    local position = FindInsertPosition(info.layouts, entry.layoutType)
    table.insert(info.layouts, position, layout)
    local gameIndex = PresetCount() + position
    if info.activeLayout >= gameIndex then info.activeLayout = info.activeLayout + 1 end

    if not pcall(C_EditMode.SaveLayouts, info) then return false, "failed" end
    C_EditMode.OnLayoutAdded(gameIndex, activate and true or false, true)
    return true, layout.layoutName
end

-- Game index of an own layout with this type and name, or nil when the game
-- has no such layout.
function EditMode.FindIndex(layoutType, name)
    if not EditMode.IsAvailable() then return nil end
    local info = C_EditMode.GetLayouts()
    for position, layout in ipairs(info.layouts) do
        if layout.layoutType == layoutType and layout.layoutName == name then
            return PresetCount() + position
        end
    end
end

-- Switches to a layout that already exists in the game, without the Edit Mode.
-- Returns true, or false and a reason: unavailable, combat, editModeOpen, notInGame.
function EditMode.Activate(entry)
    local blocker = GetBlocker()
    if blocker then return false, blocker end
    local gameIndex = EditMode.FindIndex(entry.layoutType, entry.name)
    if not gameIndex then return false, "notInGame" end
    C_EditMode.SetActiveLayout(gameIndex)
    return true
end
