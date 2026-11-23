-- Modules/DataCollector.lua
-- Collects all character data, instance lockouts and currencies on login.
-- Everything is stored under AklimeModDB.tracker in a stable shared structure
-- that the character tracker UI reads from.

-- ============================================================
-- Tracked currency IDs, resolved through C_CurrencyInfo.
-- ============================================================
local CURRENCY_IDS = {
    515,   -- Darkmoon Prize Ticket
    1792,  -- Honor
    3402,  -- Merchant's Favor
    3468,  -- Rank Points
    3469,  -- Tarnished Undermine Real
}

-- ============================================================
-- EJ cache: name (normalized) + EJ ID maps to expansion (only Classic = 0)
-- Global so it can be debugged via /dump AklimeMod_InstExpCache.
-- The expansion comes from the tier index, not from the tier name. Tier names
-- are localized and inconsistently spelled, so any name table goes stale on
-- the next rename.
-- ============================================================
-- Forever only has Classic content
local MAX_EXPANSION = 0

-- The journal abbreviates articles that the lockout API spells out. EJ has
-- "Terrasse d. endlosen Fruehlings" where GetSavedInstanceInfo returns
-- "Terrasse des Endlosen Fruehlings", so comparing the spelling fails.
-- Both sides are reduced to their significant words instead. Articles drop
-- out, and so does every byte that is not an ASCII letter or digit. That
-- covers typographic apostrophes as well as umlauts, which fall out on both
-- sides alike and therefore do not affect the comparison.
local NAME_ARTICLES = {
    ["d"]   = true, ["die"] = true, ["der"] = true, ["das"] = true,
    ["des"] = true, ["dem"] = true, ["den"] = true,
}

local function NormName(name)
    if not name then return "" end
    local key = ""
    for word in string.gmatch(string.lower(name), "%S+") do
        local clean = string.gsub(word, "[^%w]", "")
        if clean ~= "" and not NAME_ARTICLES[clean] then
            key = key .. clean
        end
    end
    return key
end

-- An instance can sit in more than one tier. Terrasse der Magister is listed
-- under The Burning Crusade and again under Midnight. Tiers run oldest first
-- and the first one wins, so the instance keeps its original expansion.
local function CacheInstance(instID, name, exp)
    local key = name and NormName(name) or ""
    if key ~= "" and AklimeMod_InstExpCache[key] == nil then
        AklimeMod_InstExpCache[key] = exp
    end
    if AklimeMod_InstExpCache[instID] == nil then
        AklimeMod_InstExpCache[instID] = exp
    end
end

local function BuildInstanceExpCache()
    AklimeMod_InstExpCache = {}  -- global, debuggable via /dump
    local numTiers = EJ_GetNumTiers and EJ_GetNumTiers() or 0
    -- EJ tiers run oldest first, so the index maps straight to the expansion:
    -- tier 1 = Classic = 0, tier 12 = Midnight = 11.
    -- Trailing tiers without an expansion of their own, such as the current
    -- season, exceed MAX_EXPANSION and are skipped. Their instances already
    -- carry an entry from their real expansion tier.
    for tier = 1, numTiers do
        local exp = tier - 1
        if exp <= MAX_EXPANSION then
            EJ_SelectTier(tier)
            for i = 1, 500 do
                local instID, name = EJ_GetInstanceByIndex(i, true)
                if not instID then break end
                CacheInstance(instID, name, exp)
            end
            for i = 1, 500 do
                local instID, name = EJ_GetInstanceByIndex(i, false)
                if not instID then break end
                CacheInstance(instID, name, exp)
            end
        end
    end
end

local function HasInstanceExpCache()
    return AklimeMod_InstExpCache ~= nil and next(AklimeMod_InstExpCache) ~= nil
end

-- Returns the expansion for an instance name, or nil when the cache cannot
-- answer. nil must never be written as 0, that would pin the instance to
-- Classic in the saved variables even after the cache is available.
local function ResolveExpansion(name)
    if not name or not HasInstanceExpCache() then return nil end
    local exp = AklimeMod_InstExpCache[NormName(name)]
    if type(exp) == "number" then return exp end
    return nil
end

-- ============================================================
-- DB access
-- ============================================================
local function GetTrackerDB()
    if not AklimeModDB then return nil end
    AklimeModDB.tracker = AklimeModDB.tracker or {}
    AklimeModDB.tracker.Toons     = AklimeModDB.tracker.Toons     or {}
    AklimeModDB.tracker.Instances = AklimeModDB.tracker.Instances or {}
    return AklimeModDB.tracker
end

-- ============================================================
-- Re-resolve the expansion of every stored instance.
-- An instance entry is only touched while the logged in character holds a
-- lockout on it, so a value written before the cache existed would survive
-- forever. This runs once per login, right after the cache is built.
-- ============================================================
local function RefreshInstanceExpansions()
    local db = GetTrackerDB()
    if not db or not db.Instances then return end
    for name, inst in pairs(db.Instances) do
        local exp = ResolveExpansion(name)
        if exp then inst.Expansion = exp end
    end
end

-- ============================================================
-- Warband bank money. Account wide, so it is stored once next to the
-- characters and not per character. The client only knows the amount while
-- the bank is viewable, outside of that a read would return 0 and wipe the
-- stored value.
-- ============================================================
local function CollectWarbandMoney()
    if not C_Bank or not C_Bank.FetchDepositedMoney or not Enum or not Enum.BankType then return end
    if not BankFrame or not BankFrame:IsShown() then return end

    local bankType = Enum.BankType.Account
    if not bankType then return end

    if C_Bank.CanViewBank then
        local okView, canView = pcall(C_Bank.CanViewBank, bankType)
        if not okView or not canView then return end
    end

    local ok, amount = pcall(C_Bank.FetchDepositedMoney, bankType)
    if not ok or type(amount) ~= "number" then return end
    if issecretvalue and issecretvalue(amount) then return end

    local db = GetTrackerDB()
    if not db then return end
    db.WarbandMoney   = amount
    db.WarbandMoneyAt = time()
end

-- ============================================================
-- Build the character key in the form "Name - Realm".
-- Core/ToonKey.lua falls back to the known realm when the client sends none.
-- ============================================================
local GetToonKey = AklimeMod_GetToonKey

-- ============================================================
-- Collect the player's currency amounts.
-- ============================================================
local function CollectCurrencies(toon)
    toon.currency = toon.currency or {}
    for _, id in ipairs(CURRENCY_IDS) do
        if C_CurrencyInfo then
            local ok, data = pcall(C_CurrencyInfo.GetCurrencyInfo, id)
            if ok and data and data.discovered then
                toon.currency[id] = toon.currency[id] or {}
                toon.currency[id].amount = data.quantity
                if data.maxQuantity and data.maxQuantity > 0 then
                    toon.currency[id].totalMax = data.maxQuantity
                end
                if data.quantityEarnedThisWeek and data.quantityEarnedThisWeek > 0 then
                    toon.currency[id].earnedThisWeek = data.quantityEarnedThisWeek
                end
            elseif ok and data and not data.discovered then
                toon.currency[id] = nil
            end
        end
    end
end

-- ============================================================
-- Collect the player's profession skills.
-- Stored as toon.professions = { primary = {...}, secondary = {...} }, every
-- entry has name, icon, rank and maxRank.
-- Fishing, Cooking and First Aid count as secondary, the rest as primary.
-- Skill line IDs are used because names are localized.
-- ============================================================
local SECONDARY_SKILL_LINES = {
    [129] = true,  -- First Aid
    [185] = true,  -- Cooking
    [356] = true,  -- Fishing
}
-- The Classic skill list has no IDs, so its section headers decide instead
local PRIMARY_HEADERS = {
    ["professions"] = true, ["berufe"] = true,
}
local SECONDARY_HEADERS = {
    ["secondary skills"] = true, ["nebenberufe"] = true, ["sekundäre fertigkeiten"] = true,
}

local function AddProfession(list, name, icon, rank, maxRank)
    if not name or not rank or not maxRank or maxRank <= 0 then return end
    list[#list + 1] = { name = name, icon = icon, rank = rank, maxRank = maxRank }
end

-- Retail style API, returns the skill line ID per profession
local function CollectProfessionsFromProfessionApi(primary, secondary)
    local slots = { GetProfessions() }
    for i = 1, 6 do
        local index = slots[i]
        if index then
            local name, icon, rank, maxRank, _, _, skillLine = GetProfessionInfo(index)
            if skillLine and skillLine ~= 794 then  -- 794 is Archaeology
                local target = SECONDARY_SKILL_LINES[skillLine] and secondary or primary
                AddProfession(target, name, icon, rank, maxRank)
            end
        end
    end
end

-- Classic style skill list, sorted into groups by its section headers
local function CollectProfessionsFromSkillList(primary, secondary)
    local target = nil
    for i = 1, GetNumSkillLines() do
        local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
        if name then
            if isHeader and isHeader ~= 0 then
                local key = name:lower()
                if PRIMARY_HEADERS[key] then
                    target = primary
                elseif SECONDARY_HEADERS[key] then
                    target = secondary
                else
                    target = nil
                end
            elseif target then
                AddProfession(target, name, nil, rank, maxRank)
            end
        end
    end
end

local function CollectProfessions(toon)
    local primary, secondary = {}, {}
    if GetProfessions and GetProfessionInfo then
        CollectProfessionsFromProfessionApi(primary, secondary)
    elseif GetNumSkillLines and GetSkillLineInfo then
        CollectProfessionsFromSkillList(primary, secondary)
    else
        return
    end
    toon.professions = { primary = primary, secondary = secondary }
end

-- ============================================================
-- Collect the reputation with every faction the player knows.
-- Stored as toon.reputation = { [factionID or name] = { name, header, standing, value, max } }.
-- value and max count inside the current standing, like the bar of the game.
-- ============================================================
-- Own calls that open and close headers make the game fire the reputation event again.
-- For this time after a collection the event is ignored, so the collection does not start itself over and over.
local REPUTATION_IGNORE_SECONDS = 1
local reputationIgnoreUntil = 0

local function GetReputationCount()
    if C_Reputation and C_Reputation.GetNumFactions then return C_Reputation.GetNumFactions() end
    return GetNumFactions and GetNumFactions() or 0
end

-- One entry of the reputation list, with the fields of both API styles in one table
local function GetReputationEntry(index)
    if C_Reputation and C_Reputation.GetFactionDataByIndex then
        local data = C_Reputation.GetFactionDataByIndex(index)
        if not data then return nil end
        return {
            name = data.name, factionID = data.factionID, standing = data.reaction,
            low = data.currentReactionThreshold, high = data.nextReactionThreshold, current = data.currentStanding,
            isHeader = data.isHeader, isCollapsed = data.isCollapsed, hasRep = data.isHeaderWithRep,
        }
    end
    if not GetFactionInfo then return nil end
    local name, _, standing, low, high, current, _, _, isHeader, isCollapsed, hasRep, _, _, factionID =
        GetFactionInfo(index)
    if not name then return nil end
    return {
        name = name, factionID = factionID, standing = standing,
        low = low, high = high, current = current,
        isHeader = isHeader, isCollapsed = isCollapsed, hasRep = hasRep,
    }
end

local function SetReputationHeaderCollapsed(index, collapsed)
    if C_Reputation and C_Reputation.ExpandFactionHeader and C_Reputation.CollapseFactionHeader then
        if collapsed then C_Reputation.CollapseFactionHeader(index) else C_Reputation.ExpandFactionHeader(index) end
    elseif collapsed then
        CollapseFactionHeader(index)
    else
        ExpandFactionHeader(index)
    end
end

local function CollectReputation(toon)
    local count = GetReputationCount()
    if not count or count == 0 then return end  -- The list is not loaded yet, the old data stays

    -- A collapsed header hides its factions. It is opened for the read and closed again afterwards,
    -- so the reputation window of the player looks the same as before.
    local wasCollapsed = {}
    local index = 1
    while index <= count do
        local entry = GetReputationEntry(index)
        if entry and entry.isHeader and entry.isCollapsed then
            wasCollapsed[entry.name] = true
            SetReputationHeaderCollapsed(index, false)
            count = GetReputationCount()
        end
        index = index + 1
    end

    local reputation = {}
    local header = ""
    for i = 1, count do
        local entry = GetReputationEntry(i)
        if entry and entry.name then
            if entry.isHeader then header = entry.name end
            local isFaction = not entry.isHeader or entry.hasRep
            if isFaction and entry.standing and entry.current and entry.low and entry.high then
                reputation[entry.factionID or entry.name] = {
                    name     = entry.name,
                    header   = header,
                    standing = entry.standing,
                    value    = entry.current - entry.low,
                    max      = entry.high - entry.low,
                }
            end
        end
    end

    -- From the bottom up, so the positions of the headers above stay valid
    for i = count, 1, -1 do
        local entry = GetReputationEntry(i)
        if entry and entry.isHeader and wasCollapsed[entry.name] then
            SetReputationHeaderCollapsed(i, true)
        end
    end

    toon.reputation = reputation
    reputationIgnoreUntil = GetTime() + REPUTATION_IGNORE_SECONDS
end

-- ============================================================
-- Collect saved instance lockouts from the Blizzard API.
-- ============================================================
local function CollectInstances(db, toonKey)
    local numSaved = GetNumSavedInstances()
    if not numSaved or numSaved == 0 then return end

    -- UPDATE_INSTANCE_INFO fires on login before the delayed cache build, so
    -- the cache has to be available here too.
    if not HasInstanceExpCache() then BuildInstanceExpCache() end

    for i = 1, numSaved do
        local name, id, expires, diff, locked, extended, mostsig, isRaid, players, diffName, numBosses, bossesKilled =
            GetSavedInstanceInfo(i)
        if name and expires and expires > 0 then
            -- Create/update instance entry
            if not db.Instances[name] then
                db.Instances[name] = {
                    Raid = isRaid,
                    Show = "saved",
                }
            end
            local inst = db.Instances[name]
            inst.Raid = isRaid

            -- LFDID from link (correct extraction: skip the GUID)
            local link = GetSavedInstanceChatLink(i) or ""
            local lid  = link:match("instancelock:[^:]+:(%d+):")
            if lid then
                inst.LFDID = tonumber(lid)
            end

            -- Expansion by name only. LFDID comes from the instancelock link
            -- and is a map ID, while the cache is keyed by journal instance ID,
            -- so that fallback could only ever hit an unrelated instance.
            local exp = ResolveExpansion(name)
            if exp then inst.Expansion = exp end

            -- Character entry
            inst[toonKey]       = inst[toonKey] or {}
            inst[toonKey][diff] = inst[toonKey][diff] or {}
            local save = inst[toonKey][diff]
            save.Expires  = time() + expires
            save.Locked   = locked
            save.Extended = extended
            save.Link     = link ~= "" and link or nil
            save.ID       = id or -1
            -- Boss kills directly from the API (more reliable than link decoding)
            save.Total    = numBosses    or 0
            save.Killed   = bossesKilled or 0
            -- Per boss status
            save.bosses = {}
            for j = 1, (numBosses or 0) do
                local bossName, _, isKilled = GetSavedInstanceEncounterInfo(i, j)
                if bossName then
                    save.bosses[j] = { name = bossName, killed = isKilled }
                end
            end
        end
    end

    -- Clean up expired entries for this character
    for instName, inst in pairs(db.Instances) do
        if inst[toonKey] then
            for d, save in pairs(inst[toonKey]) do
                if type(d) == "number" and save.Expires and save.Expires < time() then
                    inst[toonKey][d] = nil
                end
            end
            if not next(inst[toonKey]) then
                inst[toonKey] = nil
            end
        end
    end
end

-- ============================================================
-- Main collection function (call on login)
-- ============================================================
-- Identity, level, gold and similar data that the client knows right at login
local function CollectBasicInfo(t)
    local lclass, class = UnitClass("player")
    t.LClass = lclass
    t.Class  = class
    -- The server returns the last name where the realm normally is
    t.LastName = select(2, UnitName("player"))
    t.Level  = UnitLevel("player")

    local IL, ILe = GetAverageItemLevel()
    if IL and tonumber(IL) and tonumber(IL) > 0 then
        t.IL  = tonumber(IL)
        t.ILe = tonumber(ILe)
    end

    local faction = UnitFactionGroup("player")
    t.Faction = faction

    local lrace = UnitRace("player")
    t.Race = lrace

    local zone = GetRealZoneText()
    if zone and #zone > 0 then t.Zone = zone end

    t.Money    = GetMoney()
    t.LastSeen = time()
    t.MaxXP    = UnitXPMax("player")
    -- GUID for unique mapping on currency transfers
    t.GUID     = UnitGUID("player")

    -- Resting state
    t.isResting = IsResting()
end

-- Adds a character the tracker has not seen yet. Runs right at login, so a
-- quick logout before the delayed collection cannot keep it out of the tracker.
local function RegisterNewToon()
    local db = GetTrackerDB()
    if not db then return end

    local toonKey = GetToonKey()
    if not toonKey or db.Toons[toonKey] then return end

    db.Toons[toonKey] = {}
    CollectBasicInfo(db.Toons[toonKey])
end

local function CollectToonData()
    local db = GetTrackerDB()
    if not db then return end

    local toonKey = GetToonKey()
    if not toonKey then return end

    -- Create toon entry
    db.Toons[toonKey] = db.Toons[toonKey] or {}
    local t = db.Toons[toonKey]

    CollectBasicInfo(t)

    -- Collect currencies
    CollectCurrencies(t)

    CollectProfessions(t)

    CollectReputation(t)

    -- Collect instances
    CollectInstances(db, toonKey)
end

-- ============================================================
-- Weekly reset: remove expired instances from the DB
-- ============================================================
local function CleanExpiredInstances()
    local db = GetTrackerDB()
    if not db or not db.Instances then return end
    local now = time()
    for instName, inst in pairs(db.Instances) do
        for key, val in pairs(inst) do
            if type(val) == "table" and type(key) == "string" and key:find(" - ") then
                -- Character entry
                for diff, save in pairs(val) do
                    if type(diff) == "number" and save.Expires and save.Expires > 0
                    and save.Expires < now then
                        val[diff] = nil
                    end
                end
                if not next(val) then inst[key] = nil end
            end
        end
    end
end

-- ============================================================
-- Track instance entries (for the 5/h limit display)
-- Tracks instance entries for the per hour limit display. Each entry is
-- stored with a timestamp and pruned once it is older than one hour.
-- ============================================================
local function TrackInstanceEntry()
    local db = GetTrackerDB()
    if not db then return end

    local instName, instType, diff = GetInstanceInfo()
    if not instName or not instType
    or instType == "none" or instType == "pvp" or instType == "arena" then
        return
    end

    db.instanceHistory = db.instanceHistory or {}
    local now = time()

    -- Store each entry separately (the same instance counts multiple times)
    db.instanceHistory[#db.instanceHistory + 1] = { t = now, name = instName }

    -- Remove entries older than 1 hour
    local cutoff  = now - 3600
    local cleaned = {}
    for _, e in ipairs(db.instanceHistory) do
        if e.t >= cutoff then cleaned[#cleaned + 1] = e end
    end
    db.instanceHistory = cleaned
end

-- ============================================================
-- Currency transfer between your own characters (account currencies)
-- On transfer the balance of the source character changes without it being
-- logged in. After every transfer the real balances of all characters are
-- fetched from the server and written into the tracker DB.
-- ============================================================

local function NormRealm(realm)
    return (realm or ""):gsub("[%s%-']", ""):lower()
end

-- Finds the toon key for an account currency entry.
-- Order: GUID (unique), full name with realm, unique short name.
local function FindToonKey(db, entry)
    if entry.characterGUID then
        for key, toon in pairs(db.Toons) do
            if toon.GUID == entry.characterGUID then return key end
        end
    end
    local full = entry.fullCharacterName
    if full and full ~= "" then
        local n, r = full:match("^([^%-]+)%-(.+)$")
        if n and r then
            local rNorm = NormRealm(r)
            for key in pairs(db.Toons) do
                local kn, kr = key:match("^(.-)%s*%-%s*(.+)$")
                if kn == n and NormRealm(kr) == rNorm then return key end
            end
        end
    end
    if entry.characterName then
        local found, count = nil, 0
        for key in pairs(db.Toons) do
            local kn = key:match("^(.-)%s*%-")
            if kn == entry.characterName then
                found = key
                count = count + 1
            end
        end
        if count == 1 then return found end
    end
    return nil
end

local function SyncCurrencyFromAccountData(currencyID)
    local db = GetTrackerDB()
    if not db or not C_CurrencyInfo.FetchCurrencyDataFromAccountCharacters then return end
    local ok, list = pcall(C_CurrencyInfo.FetchCurrencyDataFromAccountCharacters, currencyID)
    if not ok or type(list) ~= "table" then return end

    -- The logged in character is never included in the account data and is
    -- maintained separately via CollectCurrencies, so it is excluded here.
    local currentKey = GetToonKey()
    local seen = {}
    for _, entry in ipairs(list) do
        local key = FindToonKey(db, entry)
        if key and type(entry.quantity) == "number" then
            seen[key] = true
            local toon = db.Toons[key]
            toon.currency = toon.currency or {}
            toon.currency[currencyID] = toon.currency[currencyID] or {}
            toon.currency[currencyID].amount = entry.quantity
        end
    end

    -- The API only returns characters with a balance > 0. A tracked character
    -- that had this currency but is no longer listed now has 0 (e.g. the
    -- source character after transferring away). Only reconcile when the
    -- account data is reported as ready, otherwise do not wrongly zero it.
    local ready = (not C_CurrencyInfo.IsAccountCharacterCurrencyDataReady)
        or C_CurrencyInfo.IsAccountCharacterCurrencyDataReady()
    if ready then
        for key, toon in pairs(db.Toons) do
            if key ~= currentKey and not seen[key]
            and toon.currency and toon.currency[currencyID]
            and (toon.currency[currencyID].amount or 0) > 0 then
                toon.currency[currencyID].amount = 0
            end
        end
    end

    if AklimeModCTFrame and AklimeModCTFrame:IsShown() and AklimeMod_CT_Refresh then
        AklimeMod_CT_Refresh()
    end
end

-- Currencies with a pending server reconciliation after a transfer
local currencySyncPending = {}

-- Request fresh account data from the server (without argument, fetches all
-- currencies). The response comes asynchronously via the RECEIVED event. The
-- timer fallback reconciles in case this event does not fire.
local function RequestAccountCurrencyData()
    pcall(C_CurrencyInfo.RequestCurrencyDataForAccountCharacters)
    C_Timer.After(2, function()
        for cid in pairs(currencySyncPending) do
            SyncCurrencyFromAccountData(cid)
            currencySyncPending[cid] = nil
        end
    end)
end

-- Own character: update the currency balance on every change (bundled)
local ownCurrencyDirty = false
local function CollectOwnCurrenciesSoon()
    if ownCurrencyDirty then return end
    ownCurrencyDirty = true
    C_Timer.After(1, function()
        ownCurrencyDirty = false
        local db = GetTrackerDB()
        local toonKey = GetToonKey()
        if db and toonKey and db.Toons[toonKey] then
            CollectCurrencies(db.Toons[toonKey])
        end
    end)
end

-- Skill ups fire often, so the profession data is collected once per burst
local professionsDirty = false
local function CollectProfessionsSoon()
    if professionsDirty then return end
    professionsDirty = true
    C_Timer.After(2, function()
        professionsDirty = false
        local db = GetTrackerDB()
        local toonKey = GetToonKey()
        if db and toonKey and db.Toons[toonKey] then
            CollectProfessions(db.Toons[toonKey])
        end
    end)
end

-- Reputation changes fire often, so the data is collected once per burst
local REPUTATION_COLLECT_DELAY = 2
local reputationDirty = false
local function CollectReputationSoon()
    if reputationDirty or GetTime() < reputationIgnoreUntil then return end
    reputationDirty = true
    C_Timer.After(REPUTATION_COLLECT_DELAY, function()
        reputationDirty = false
        local db = GetTrackerDB()
        local toonKey = GetToonKey()
        if db and toonKey and db.Toons[toonKey] then
            CollectReputation(db.Toons[toonKey])
        end
    end)
end

-- ============================================================
-- Event-Frame
-- ============================================================
local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("PLAYER_MONEY")
eventFrame:RegisterEvent("UPDATE_INSTANCE_INFO")
eventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
-- Transfer events: pcall in case an event is missing in this client version
pcall(eventFrame.RegisterEvent, eventFrame, "CURRENCY_TRANSFER_LOG_UPDATE")
pcall(eventFrame.RegisterEvent, eventFrame, "ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED")
-- Warband bank: only readable while the bank is open
pcall(eventFrame.RegisterEvent, eventFrame, "BANKFRAME_OPENED")
pcall(eventFrame.RegisterEvent, eventFrame, "BANK_TABS_CHANGED")
-- Profession skill changes: pcall in case an event is missing in this client version
pcall(eventFrame.RegisterEvent, eventFrame, "SKILL_LINES_CHANGED")
pcall(eventFrame.RegisterEvent, eventFrame, "TRADE_SKILL_LIST_UPDATE")
-- Reputation changes
pcall(eventFrame.RegisterEvent, eventFrame, "UPDATE_FACTION")

eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        if event == "PLAYER_ENTERING_WORLD" then
            AklimeMod_MergeBlankRealmToons()
            RegisterNewToon()
            CleanExpiredInstances()
            -- EJ cache + toon data after a longer delay
            C_Timer.After(3, function()
                BuildInstanceExpCache()
                RefreshInstanceExpansions()
                CollectToonData()
            end)
        else
            -- ZONE_CHANGED_NEW_AREA: count instance entry
            -- Delay: GetInstanceInfo() is not yet stable on a zone change
            C_Timer.After(2, TrackInstanceEntry)
        end

    elseif event == "PLAYER_MONEY" then
        local db = GetTrackerDB()
        if not db then return end
        local toonKey = GetToonKey()
        if toonKey and db.Toons[toonKey] then
            db.Toons[toonKey].Money = GetMoney()
        end
        -- Deposit and withdrawal at the bank also change the player's money
        CollectWarbandMoney()

    elseif event == "BANKFRAME_OPENED" or event == "BANK_TABS_CHANGED" then
        C_Timer.After(0.3, CollectWarbandMoney)

    elseif event == "UPDATE_INSTANCE_INFO" then
        -- Update instances and clean up expired ones
        local db = GetTrackerDB()
        if not db then return end
        local toonKey = GetToonKey()
        if toonKey then
            CollectInstances(db, toonKey)
        end
        CleanExpiredInstances()

    elseif event == "SKILL_LINES_CHANGED" or event == "TRADE_SKILL_LIST_UPDATE" then
        CollectProfessionsSoon()

    elseif event == "UPDATE_FACTION" then
        CollectReputationSoon()

    elseif event == "CURRENCY_DISPLAY_UPDATE" then
        -- Own character: keep the balance current (looting, spending, transfer)
        CollectOwnCurrenciesSoon()

    elseif event == "CURRENCY_TRANSFER_LOG_UPDATE" then
        -- A transfer was booked: determine the affected currencies from the
        -- log and request fresh account data (response is asynchronous)
        if C_CurrencyInfo.FetchCurrencyTransferTransactions then
            local ok, txs = pcall(C_CurrencyInfo.FetchCurrencyTransferTransactions)
            if ok and type(txs) == "table" then
                for _, tx in ipairs(txs) do
                    if tx and tx.currencyType then
                        currencySyncPending[tx.currencyType] = true
                    end
                end
            end
        end
        if C_CurrencyInfo.RequestCurrencyDataForAccountCharacters then
            RequestAccountCurrencyData()
        else
            -- No request API: reconcile directly with the cache
            for cid in pairs(currencySyncPending) do
                SyncCurrencyFromAccountData(cid)
                currencySyncPending[cid] = nil
            end
        end

    elseif event == "ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED" then
        -- Fresh account data has arrived: reconcile all flagged currencies
        -- (event has no payload, so always via the pending list)
        for cid in pairs(currencySyncPending) do
            SyncCurrencyFromAccountData(cid)
            currencySyncPending[cid] = nil
        end
    end
end)