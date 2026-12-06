-- Modules/Backup/BackupStore.lua
-- Saved variables access of the interface backup (create, read, update, delete).
-- Layout: AklimeModDB.interfaceBackup = {
--   nextId   = number,
--   profiles = { [id] = profile },
--   layouts  = { [layoutType .. ":" .. name] = layoutEntry,
--                [layoutType .. ":" .. owner .. ":" .. name] = layoutEntry },
--   settings = { savedAt, savedBy, count, values = { [variable] = { value, name } } },
--              missing as long as nothing was saved
-- }

AklimeMod_BackupStore = {}
local Store = AklimeMod_BackupStore

local PROFILE_ID_PREFIX = "p"

local function Root()
    return AklimeModDB.interfaceBackup
end

local function ByLowerName(a, b)
    local nameA, nameB = a.name:lower(), b.name:lower()
    if nameA == nameB then return a.id < b.id end
    return nameA < nameB
end

-- Profiles ----------------------------------------------------------------

function Store.CreateProfile(profile)
    local root = Root()
    local id = PROFILE_ID_PREFIX .. root.nextId
    root.nextId = root.nextId + 1
    profile.id = id
    root.profiles[id] = profile
    return id
end

function Store.GetProfile(id)
    return Root().profiles[id]
end

-- Replaces the content of a profile and keeps its id and name.
function Store.ReplaceProfileContent(id, snapshot)
    local old = Root().profiles[id]
    if not old then return false end
    snapshot.id = id
    snapshot.name = old.name
    Root().profiles[id] = snapshot
    return true
end

function Store.DeleteProfile(id)
    Root().profiles[id] = nil
end

-- classToken is an optional filter, nil returns everything.
function Store.ListProfiles(classToken)
    local list = {}
    for _, profile in pairs(Root().profiles) do
        if not classToken or profile.classToken == classToken then
            list[#list + 1] = profile
        end
    end
    table.sort(list, ByLowerName)
    return list
end

function Store.FindProfileByName(name)
    local wanted = name:lower()
    for _, profile in pairs(Root().profiles) do
        if profile.name:lower() == wanted then return profile end
    end
end

function Store.CountProfiles()
    local count = 0
    for _ in pairs(Root().profiles) do count = count + 1 end
    return count
end

-- Edit Mode layouts ---------------------------------------------------------
-- An account layout is shared by all characters, so type and name identify it.
-- A character layout belongs to one character, so the key holds its owner.
-- That way a character never overwrites the layout of another one.

function Store.LayoutKey(layoutType, name, ownerKey)
    if ownerKey then return layoutType .. ":" .. ownerKey .. ":" .. name end
    return layoutType .. ":" .. name
end

function Store.SaveLayout(entry)
    Root().layouts[Store.LayoutKey(entry.layoutType, entry.name, entry.ownerKey)] = entry
end

function Store.GetLayout(key)
    return Root().layouts[key]
end

function Store.HasLayout(layoutType, name, ownerKey)
    return Root().layouts[Store.LayoutKey(layoutType, name, ownerKey)] ~= nil
end

-- Character layouts were first stored without an owner. The character that
-- saved such a layout is its owner.
function Store.MigrateLayoutKeys()
    local layouts = Root().layouts
    local legacyKeys = {}
    for key, entry in pairs(layouts) do
        if entry.layoutType == Enum.EditModeLayoutType.Character and not entry.ownerKey then
            legacyKeys[#legacyKeys + 1] = key
        end
    end
    for _, key in ipairs(legacyKeys) do
        local entry = layouts[key]
        layouts[key] = nil
        entry.ownerKey = entry.savedBy
        Store.SaveLayout(entry)
    end
end

function Store.DeleteLayout(key)
    Root().layouts[key] = nil
end

function Store.ListLayouts()
    local list = {}
    for key, entry in pairs(Root().layouts) do
        list[#list + 1] = { key = key, entry = entry }
    end
    table.sort(list, function(a, b)
        local nameA, nameB = a.entry.name:lower(), b.entry.name:lower()
        if nameA == nameB then return a.key < b.key end
        return nameA < nameB
    end)
    return list
end

function Store.CountLayouts()
    local count = 0
    for _ in pairs(Root().layouts) do count = count + 1 end
    return count
end

-- Account settings ----------------------------------------------------------
-- One saved state for the whole account, nil as long as nothing was saved.

function Store.SaveSettings(entry)
    Root().settings = entry
end

function Store.GetSettings()
    return Root().settings
end

function Store.DeleteSettings()
    Root().settings = nil
end

function Store.CountSettings()
    local entry = Root().settings
    return entry and entry.count or 0
end
