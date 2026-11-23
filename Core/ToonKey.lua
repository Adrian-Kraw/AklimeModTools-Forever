-- Core/ToonKey.lua
-- Builds the character key "Name - Realm" for the tracker and repairs entries
-- that were stored without a realm.
-- The client sometimes returns an empty realm name. Without a fallback the same
-- character would be stored a second time under "Name - ", next to the entry
-- "Name - Realm" that holds the old data and the checkmark of the overview.

local KEY_SEPARATOR = " - "
local KEY_PATTERN   = "^(.-) %- (.*)$"

local function GetTrackerDB()
    local db = AklimeModDB and AklimeModDB.tracker
    if db and db.Toons then return db end
    return nil
end

-- Returns the name and the realm of a key. The realm is nil when it is empty.
local function SplitKey(key)
    local name, realm = key:match(KEY_PATTERN)
    if realm and not realm:find("%S") then realm = nil end
    return name, realm
end

-- The realm of the stored entry with this GUID wins. Without a match the
-- realm of the character seen last is used, because an account usually plays
-- on one realm.
local function FindKnownRealm(toons, guid)
    local newestRealm, newestSeen
    for key, toon in pairs(toons) do
        local _, realm = SplitKey(key)
        if realm then
            if guid and toon.GUID == guid then return realm end
            local seen = toon.LastSeen or 0
            if not newestSeen or seen > newestSeen then
                newestRealm, newestSeen = realm, seen
            end
        end
    end
    return newestRealm
end

-- Realm of the logged in character. Other modules use it for their own keys.
function AklimeMod_GetRealm()
    local realm = GetRealmName()
    if not realm then return nil end

    if realm == "" then
        local db = GetTrackerDB()
        realm = db and FindKnownRealm(db.Toons, UnitGUID("player")) or ""
    end
    return realm
end

function AklimeMod_GetToonKey()
    local name  = UnitName("player")
    local realm = AklimeMod_GetRealm()
    if not name or not realm then return nil end
    return name .. KEY_SEPARATOR .. realm
end

-- Realm of a stored character, found by name. For modules that keep their own
-- keys and only know the name. Without a match the realm of the logged in
-- character is used.
function AklimeMod_FindRealmByName(name)
    local db = GetTrackerDB()
    if db then
        for key in pairs(db.Toons) do
            local toonName, realm = SplitKey(key)
            if toonName == name and realm then return realm end
        end
    end
    return AklimeMod_GetRealm()
end

-- Name of a key stored without realm, like "Name-" or "Name - ". Nil for a key
-- that has a realm. The modules use "-" or " - " as separator.
function AklimeMod_GetBlankRealmKeyName(key)
    return key:match("^(.-)%s*%-%s*$")
end

-- The entry without realm is the newer one, so its fields win. Fields that
-- only the old entry has, like the currencies, stay.
local function MergeToon(toons, fromKey, toKey)
    local from, to = toons[fromKey], toons[toKey]
    if not to then
        toons[toKey] = from
    elseif (from.LastSeen or 0) >= (to.LastSeen or 0) then
        for field, value in pairs(from) do to[field] = value end
    end
    toons[fromKey] = nil
end

local function MoveInstanceEntries(instances, fromKey, toKey)
    for _, inst in pairs(instances) do
        local moved = inst[fromKey]
        if moved then
            inst[toKey] = inst[toKey] or {}
            for difficulty, save in pairs(moved) do inst[toKey][difficulty] = save end
            inst[fromKey] = nil
        end
    end
end

-- The checkmark of the overview must not get lost with the old key.
local function MoveSelection(fromKey, toKey)
    local chars = AklimeModDB.savedInstances and AklimeModDB.savedInstances.chars
    if chars and chars[fromKey] then
        chars[toKey] = true
        chars[fromKey] = nil
    end
end

-- Moves every entry stored without realm to the key with the realm.
function AklimeMod_MergeBlankRealmToons()
    local db = GetTrackerDB()
    if not db then return end

    -- Collected first, because the merge changes db.Toons
    local blankKeys = {}
    for key in pairs(db.Toons) do
        local name, realm = SplitKey(key)
        if name and not realm then blankKeys[#blankKeys + 1] = key end
    end

    for _, blankKey in ipairs(blankKeys) do
        local realm = FindKnownRealm(db.Toons, db.Toons[blankKey].GUID)
        if realm then
            local toKey = SplitKey(blankKey) .. KEY_SEPARATOR .. realm
            MergeToon(db.Toons, blankKey, toKey)
            MoveInstanceEntries(db.Instances or {}, blankKey, toKey)
            MoveSelection(blankKey, toKey)
        end
    end
end
