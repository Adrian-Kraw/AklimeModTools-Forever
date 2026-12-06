-- Modules/Backup/BackupApi.lua
-- Thin wrappers around game functions used by the interface backup.
-- Blizzard moves functions between globals and C_ namespaces from patch to
-- patch, so each wrapper looks up the new name first and falls back to the old.

AklimeMod_BackupApi = {}
local Api = AklimeMod_BackupApi
local L = AklimeModL or {}

local DEFAULT_MAX_ACCOUNT_MACROS   = 120
local DEFAULT_MAX_CHARACTER_MACROS = 30

local function Pick(namespace, name)
    local fromNamespace = namespace and namespace[name]
    if fromNamespace then return fromNamespace end
    return _G[name]
end

function Api.Print(message)
    print("|cFFFFD100" .. L["bk_prefix"] .. "|r " .. message)
end

function Api.PickupSpell(spellID)
    local fn = Pick(C_Spell, "PickupSpell")
    if fn then fn(spellID) end
end

function Api.PickupItem(itemID)
    local fn = Pick(C_Item, "PickupItem")
    if fn then fn(itemID) end
end

function Api.PickupMacro(index)
    if PickupMacro then PickupMacro(index) end
end

-- Puts the cursor content into the slot. The old content of the slot
-- ends up on the cursor and is dropped by the caller with ClearCursor.
function Api.PlaceAction(slot)
    if PlaceAction then
        PlaceAction(slot)
    elseif C_ActionBar and C_ActionBar.PutActionInSlot then
        C_ActionBar.PutActionInSlot(slot)
    end
end

function Api.GetActionText(slot)
    local fn = Pick(C_ActionBar, "GetActionText")
    if fn then return fn(slot) end
end

function Api.CursorHasContent()
    return GetCursorInfo() ~= nil
end

function Api.GetMacroLimits()
    local consts = Constants and Constants.MacroConsts
    local maxAccount = (consts and consts.MAX_ACCOUNT_MACROS) or MAX_ACCOUNT_MACROS or DEFAULT_MAX_ACCOUNT_MACROS
    local maxCharacter = (consts and consts.MAX_CHARACTER_MACROS) or MAX_CHARACTER_MACROS or DEFAULT_MAX_CHARACTER_MACROS
    return maxAccount, maxCharacter
end

function Api.GetPlayerClassToken()
    local _, classToken = UnitClass("player")
    return classToken
end

function Api.GetPlayerClassName()
    return (UnitClass("player"))
end

function Api.GetClassName(classToken)
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classToken]) or classToken
end

function Api.GetCharacterKey()
    local name = UnitName("player")
    local realm = GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName()
    return name .. "-" .. (realm or "")
end

-- Returns the playable classes as { token, name }, sorted by name.
-- CLASS_SORT_ORDER holds only the classes a player can create. Special classes
-- of events like Adventurer and Traveler are known to the game but not in it.
function Api.ListClasses()
    local list = {}
    for _, classToken in ipairs(CLASS_SORT_ORDER) do
        list[#list + 1] = { token = classToken, name = Api.GetClassName(classToken) }
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end
