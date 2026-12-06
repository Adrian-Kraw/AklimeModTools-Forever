-- Modules/Backup/BackupActionBars.lua
-- Action bar slots and the pet bar. Class specific, because the slots hold
-- spells of one class.
-- Capture reads GetActionInfo for every slot and keeps only plain data.
-- Restore picks the thing up onto the cursor and places it in the slot, the
-- same way a drag and drop does. Whether a slot worked is checked afterwards.

AklimeMod_BackupActionBars = {}
local ActionBars = AklimeMod_BackupActionBars
local Api = AklimeMod_BackupApi
local Macros = AklimeMod_BackupMacros
local Result = AklimeMod_BackupResult

local MAX_ACTION_SLOT          = 180
local MOUNT_RANDOM_FAVORITE_ID = 0x0FFFFFFF
local DEFAULT_PET_SLOT_COUNT   = 10
local TOKEN_PREFIX             = "t:"
local SPELL_PREFIX             = "s:"
local PREFIX_LENGTH            = 2

-- Slots that are cleared when the profile has them empty. The pages in between
-- (stance bars, skyriding bar) are filled by the game itself, so they are
-- only restored and never cleared.
local CLEARABLE_SLOT_RANGES = { { 1, 72 }, { 145, 180 } }

-- Action type names of GetActionInfo by the type name of a saved entry.
local ACTION_TYPE_OF = {
    spell     = "spell",
    item      = "item",
    macro     = "macro",
    flyout    = "flyout",
    companion = "companion",
    mount     = "summonmount",
    pet       = "summonpet",
    set       = "equipmentset",
    outfit    = "outfit",
}

local function IsClearable(slot)
    for _, range in ipairs(CLEARABLE_SLOT_RANGES) do
        if slot >= range[1] and slot <= range[2] then return true end
    end
    return false
end

-- Capture -----------------------------------------------------------------

local function CaptureMacro(slot, id, subType, macroIndex)
    local text = Api.GetActionText(slot)
    local name, body
    -- With a spell as subType the id is the spell and not the macro.
    if subType == nil and type(id) == "number" then
        local candidate, _, candidateBody = GetMacroInfo(id)
        if candidate and (not text or text == "" or candidate == text) then
            name, body = candidate, candidateBody
        end
    end
    if not name and text and text ~= "" then
        local found = macroIndex.byName[text]
        if found then
            local foundName, _, foundBody = GetMacroInfo(found)
            name, body = foundName, foundBody
        end
        name = name or text
    end
    if not name then return nil end
    return { type = "macro", name = name, body = body }
end

local function CaptureSpell(id, subType)
    if subType == "assistedcombat" and C_AssistedCombat and C_AssistedCombat.GetActionSpell then
        id = C_AssistedCombat.GetActionSpell() or id
    end
    return { type = "spell", id = id }
end

local function CaptureOutfit(id)
    return { type = "outfit", id = id }
end

local function BuildEntry(slot, actionType, id, subType, macroIndex)
    local entry
    if actionType == "spell" then entry = CaptureSpell(id, subType)
    elseif actionType == "item" then entry = { type = "item", id = id }
    elseif actionType == "macro" then entry = CaptureMacro(slot, id, subType, macroIndex)
    elseif actionType == "flyout" then entry = { type = "flyout", id = id }
    elseif actionType == "companion" then entry = { type = "companion", id = id }
    elseif actionType == "summonmount" then entry = { type = "mount", id = id }
    elseif actionType == "summonpet" then entry = { type = "pet", text = id }
    elseif actionType == "equipmentset" then entry = { type = "set", text = id }
    elseif actionType == "outfit" then entry = CaptureOutfit(id)
    end
    if entry then entry.slot = slot end
    return entry
end

-- Returns the list of entries, their count and how many slots had a type
-- that is not supported (for example futurespell).
function ActionBars.Capture()
    local entries, unsupported = {}, 0
    local macroIndex = Macros.BuildIndex()
    for slot = 1, MAX_ACTION_SLOT do
        local actionType, id, subType = GetActionInfo(slot)
        if actionType then
            local entry = BuildEntry(slot, actionType, id, subType, macroIndex)
            if entry then
                entries[#entries + 1] = entry
            else
                unsupported = unsupported + 1
            end
        end
    end
    return entries, #entries, unsupported
end

-- Restore -----------------------------------------------------------------

local function FindFlyoutSlot(flyoutID)
    local book = C_SpellBook
    if not (book and book.GetNumSpellBookSkillLines and Enum and Enum.SpellBookSpellBank) then return nil end
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, book.GetNumSpellBookSkillLines() do
        local lineInfo = book.GetSpellBookSkillLineInfo(line)
        if lineInfo and not lineInfo.offSpecID then
            local first = lineInfo.itemIndexOffset + 1
            local last = lineInfo.itemIndexOffset + lineInfo.numSpellBookItems
            for bookSlot = first, last do
                local info = book.GetSpellBookItemInfo(bookSlot, bank)
                if info and info.itemType == Enum.SpellBookItemType.Flyout and info.actionID == flyoutID then
                    return bookSlot, bank
                end
            end
        end
    end
end

local function FindMountDisplayIndex(mountID)
    local journal = C_MountJournal
    if not (journal and journal.GetNumDisplayedMounts and journal.GetDisplayedMountInfo) then return nil end
    for displayIndex = 1, journal.GetNumDisplayedMounts() do
        local info = { journal.GetDisplayedMountInfo(displayIndex) }
        local isCollected, id = info[11], info[12]
        if isCollected and id == mountID then return displayIndex end
    end
end

local function PickupSpellWithFallbacks(spellID)
    Api.PickupSpell(spellID)
    if Api.CursorHasContent() then return end
    local override = C_Spell and C_Spell.GetOverrideSpell and C_Spell.GetOverrideSpell(spellID)
    if override and override ~= spellID then Api.PickupSpell(override) end
    if Api.CursorHasContent() then return end
    local base = _G.FindBaseSpellByID and FindBaseSpellByID(spellID)
    if base and base ~= spellID then Api.PickupSpell(base) end
end

local function PickupMount(mountID)
    if mountID == MOUNT_RANDOM_FAVORITE_ID then
        C_MountJournal.Pickup(0)
        return
    end
    local displayIndex = FindMountDisplayIndex(mountID)
    if displayIndex then C_MountJournal.Pickup(displayIndex) end
    if Api.CursorHasContent() then return end
    local _, mountSpellID = C_MountJournal.GetMountInfoByID(mountID)
    if mountSpellID then Api.PickupSpell(mountSpellID) end
end

local PICKERS = {
    spell = function(entry) PickupSpellWithFallbacks(entry.id) end,
    companion = function(entry) Api.PickupSpell(entry.id) end,
    item = function(entry) Api.PickupItem(entry.id) end,
    macro = function(entry, macroIndex)
        local index = Macros.Find(macroIndex, entry.name, entry.body)
        if index then Api.PickupMacro(index) end
    end,
    flyout = function(entry)
        local bookSlot, bank = FindFlyoutSlot(entry.id)
        if bookSlot then C_SpellBook.PickupSpellBookItem(bookSlot, bank) end
    end,
    mount = function(entry) PickupMount(entry.id) end,
    pet = function(entry)
        C_PetJournal.PickupPet(entry.text, false)
        if not Api.CursorHasContent() then C_PetJournal.PickupPet(entry.text, true) end
    end,
    set = function(entry)
        local setID = C_EquipmentSet and C_EquipmentSet.GetEquipmentSetID and C_EquipmentSet.GetEquipmentSetID(entry.text)
        if setID then C_EquipmentSet.PickupEquipmentSet(setID) end
    end,
    outfit = function(entry)
        if C_TransmogOutfitInfo and C_TransmogOutfitInfo.PickupOutfit then
            C_TransmogOutfitInfo.PickupOutfit(entry.id)
        end
    end,
}

local function Describe(entry)
    local label = entry.name or entry.text or entry.id
    if entry.type == "spell" and entry.id and C_Spell and C_Spell.GetSpellName then
        label = C_Spell.GetSpellName(entry.id) or label
    end
    return string.format("%d: %s %s", entry.slot, entry.type, tostring(label or ""))
end

local function IsAlreadyPlaced(entry)
    local actionType, id = GetActionInfo(entry.slot)
    if actionType ~= ACTION_TYPE_OF[entry.type] then return false end
    if entry.type == "macro" then return Api.GetActionText(entry.slot) == entry.name end
    local expectedId = entry.id or entry.text
    return expectedId == nil or id == expectedId
end

-- Returns true when the slot holds something afterwards, else false and a line
-- that tells which slot failed.
local function RestoreSlot(entry, macroIndex)
    if IsAlreadyPlaced(entry) then return true end
    local picker = PICKERS[entry.type]
    if not picker then return false, Describe(entry) end
    ClearCursor()
    pcall(picker, entry, macroIndex)
    if not Api.CursorHasContent() then
        return false, Describe(entry)
    end
    Api.PlaceAction(entry.slot)
    -- The old content of the slot is on the cursor now and is dropped here.
    ClearCursor()
    if GetActionInfo(entry.slot) then return true end
    return false, Describe(entry)
end

local function ClearUnwantedSlots(wanted)
    for slot = 1, MAX_ACTION_SLOT do
        if not wanted[slot] and IsClearable(slot) and GetActionInfo(slot) then
            PickupAction(slot)
            ClearCursor()
        end
    end
end

-- macroIndex is the lookup of the macro restore, so macros that were just
-- created are found by their name.
function ActionBars.Apply(entries, macroIndex)
    local result = Result.New()
    local wanted = {}
    for _, entry in ipairs(entries or {}) do
        wanted[entry.slot] = true
        local placed, detail = RestoreSlot(entry, macroIndex)
        if placed then
            Result.AddOk(result)
        else
            Result.AddFailed(result, detail)
        end
    end
    ClearUnwantedSlots(wanted)
    return result
end

-- Pet bar -----------------------------------------------------------------

local function PetSlotCount()
    return NUM_PET_ACTION_SLOTS or DEFAULT_PET_SLOT_COUNT
end

function ActionBars.IsPetAvailable()
    return IsPetActive ~= nil and IsPetActive() and true or false
end

local function PetKey(slot)
    local name, _, isToken, _, _, _, spellID = GetPetActionInfo(slot)
    if isToken and name then return TOKEN_PREFIX .. name end
    if spellID then return SPELL_PREFIX .. spellID end
end

-- Returns the entries and the number of filled slots, or nil when no pet is active.
function ActionBars.CapturePet()
    if not ActionBars.IsPetAvailable() then return nil, 0 end
    local entries, filled = {}, 0
    for slot = 1, PetSlotCount() do
        local name, _, isToken, _, _, _, spellID = GetPetActionInfo(slot)
        if isToken and name then
            entries[#entries + 1] = { slot = slot, token = name }
            filled = filled + 1
        elseif spellID then
            entries[#entries + 1] = { slot = slot, spell = spellID }
            filled = filled + 1
        elseif not name then
            entries[#entries + 1] = { slot = slot, empty = true }
        end
    end
    return entries, filled
end

local function WantedPetKey(entry)
    if entry.token then return TOKEN_PREFIX .. entry.token end
    if entry.spell then return SPELL_PREFIX .. entry.spell end
    return false
end

local function FindPetKeyOnBar(key, target, done)
    for slot = 1, PetSlotCount() do
        if slot ~= target and not done[slot] and PetKey(slot) == key then return slot end
    end
end

local function FindFreePetSlot(target, done)
    for slot = 1, PetSlotCount() do
        if slot ~= target and not done[slot] and not GetPetActionInfo(slot) then return slot end
    end
end

local function PickupPetCommandFromSpellBook(token)
    local label = _G[token]
    local book = C_SpellBook
    if not (label and book and book.HasPetSpells and Enum and Enum.SpellBookSpellBank) then return end
    local bank = Enum.SpellBookSpellBank.Pet
    for bookSlot = 1, book.HasPetSpells() or 0 do
        local info = book.GetSpellBookItemInfo(bookSlot, bank)
        if info and info.itemType == Enum.SpellBookItemType.PetAction and info.name == label then
            book.PickupSpellBookItem(bookSlot, bank)
            return
        end
    end
end

-- Moves an action that already sits on the bar to the wanted slot.
local function MovePetActionWithinBar(source, slot)
    PickupPetAction(source)
    if not Api.CursorHasContent() then return end
    PickupPetAction(slot)
    -- What was in the target slot goes back to where the action came from.
    if Api.CursorHasContent() then PickupPetAction(source) end
end

local function AddPetActionFromSpellBook(key, slot, done)
    local current = PetKey(slot)
    local displacedCommand = current and string.sub(current, 1, PREFIX_LENGTH) == TOKEN_PREFIX
    -- A displaced pet command with no free slot would be lost with the cursor.
    if displacedCommand and not FindFreePetSlot(slot, done) then return end
    local value = string.sub(key, PREFIX_LENGTH + 1)
    if string.sub(key, 1, PREFIX_LENGTH) == TOKEN_PREFIX then
        PickupPetCommandFromSpellBook(value)
    elseif _G.PickupPetSpell then
        PickupPetSpell(tonumber(value))
    end
    if not Api.CursorHasContent() then return end
    PickupPetAction(slot)
    if Api.CursorHasContent() then
        local free = FindFreePetSlot(slot, done)
        if free then PickupPetAction(free) end
    end
end

local function PlacePetAction(key, slot, done)
    local source = FindPetKeyOnBar(key, slot, done)
    if source then
        MovePetActionWithinBar(source, slot)
    else
        AddPetActionFromSpellBook(key, slot, done)
    end
    ClearCursor()
end

local function ClearEmptyPetSlots(entries)
    for _, entry in ipairs(entries) do
        local key = PetKey(entry.slot)
        -- Pet commands stay, some clients cannot add them again.
        if WantedPetKey(entry) == false and key and string.sub(key, 1, PREFIX_LENGTH) == SPELL_PREFIX then
            PickupPetAction(entry.slot)
            ClearCursor()
        end
    end
end

function ActionBars.ApplyPet(entries)
    local result = Result.New()
    local done = {}
    for _, entry in ipairs(entries or {}) do
        local key = WantedPetKey(entry)
        if key then
            if PetKey(entry.slot) ~= key then PlacePetAction(key, entry.slot, done) end
            done[entry.slot] = PetKey(entry.slot) == key
            if done[entry.slot] then
                Result.AddOk(result)
            else
                Result.AddFailed(result, "pet " .. entry.slot .. ": " .. (entry.token or tostring(entry.spell)))
            end
        end
    end
    ClearEmptyPetSlots(entries or {})
    return result
end
