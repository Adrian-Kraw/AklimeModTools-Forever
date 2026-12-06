-- Modules/Backup/BackupProfiles.lua
-- Profiles of the interface backup: capture the state of the game, save,
-- update, load and delete. The confirmation dialogs live in the UI, this file
-- holds the rules.
--
-- A profile has two layers:
--   general   (bindings, account macros) can be loaded by every class
--   classData (action bars, pet bar, character macros, click bindings,
--             Cooldown Manager) only by the class that saved it,
--             because the slots hold spells of that class

AklimeMod_BackupProfiles = {}
local Profiles = AklimeMod_BackupProfiles
local L = AklimeModL or {}
local Api = AklimeMod_BackupApi
local Store = AklimeMod_BackupStore
local Bindings = AklimeMod_BackupBindings
local Macros = AklimeMod_BackupMacros
local ActionBars = AklimeMod_BackupActionBars
local ClickBindings = AklimeMod_BackupClickBindings
local CooldownManager = AklimeMod_BackupCooldownManager

-- A saved profile with at least this many entries counts as "full".
local MIN_ENTRIES_FOR_EMPTY_WARNING = 20
-- Fewer than this share of the saved entries looks like a reset game.
local EMPTY_WARNING_RATIO           = 0.5
local MAX_DETAILS_IN_CHAT           = 3
local DATE_FORMAT                   = "%d.%m.%Y %H:%M"

local lastReport = nil

-- Capture -----------------------------------------------------------------

-- Runs a capture step. A failing step is noted and the others still run.
local function Guarded(errors, label, step)
    local ok, first, second = pcall(step)
    if not ok then
        errors[#errors + 1] = label .. ": " .. tostring(first)
        return nil, 0
    end
    return first, second or 0
end

local function CaptureList(capture)
    return function()
        local list = capture()
        return list, #list
    end
end

local function CapturePart(snapshot, errors)
    local general, classData, stats = snapshot.general, snapshot.classData, snapshot.stats
    general.bindings, stats.bindings = Guarded(errors, L["bk_part_bindings"], Bindings.Capture)
    general.accountMacros, stats.accountMacros =
        Guarded(errors, L["bk_part_account_macros"], CaptureList(Macros.CaptureAccount))
    classData.characterMacros, stats.characterMacros =
        Guarded(errors, L["bk_part_character_macros"], CaptureList(Macros.CaptureCharacter))
    classData.actions, stats.actions = Guarded(errors, L["bk_part_actions"], ActionBars.Capture)
    classData.petActions, stats.petActions = Guarded(errors, L["bk_part_pet"], ActionBars.CapturePet)
    classData.clickBindings, stats.clickBindings = Guarded(errors, L["bk_part_click"], ClickBindings.Capture)
    classData.cooldownLayout = Guarded(errors, L["bk_part_cooldown"], CooldownManager.Capture)
    stats.hasCooldown = classData.cooldownLayout ~= nil
end

-- Reads the whole state of the game. Returns the snapshot and a list of
-- problems of single steps.
function Profiles.Capture()
    local snapshot = {
        classToken = Api.GetPlayerClassToken(),
        charKey    = Api.GetCharacterKey(),
        savedAt    = time(),
        general    = {},
        classData  = {},
        stats      = {},
    }
    local errors = {}
    CapturePart(snapshot, errors)
    return snapshot, errors
end

function Profiles.TotalCount(stats)
    return (stats.bindings or 0) + (stats.accountMacros or 0) + (stats.characterMacros or 0)
        + (stats.actions or 0) + (stats.petActions or 0) + (stats.clickBindings or 0)
end

-- True when the class layer of the profile fits the current class.
function Profiles.CanLoadClassLayer(profile)
    return profile.classToken == Api.GetPlayerClassToken()
end

-- Class of a profile as one readable text.
function Profiles.OwnerLabel(profile)
    return Api.GetClassName(profile.classToken)
end

local function PrintCaptureErrors(errors)
    for _, line in ipairs(errors) do
        Api.Print(string.format(L["bk_save_failed"], line))
    end
end

local function FormatDate(timestamp)
    return date(DATE_FORMAT, timestamp)
end
Profiles.FormatDate = FormatDate

-- Names ---------------------------------------------------------------------

-- Class of the current character, for example "Hunter".
function Profiles.DefaultName()
    return Api.GetPlayerClassName()
end

-- Save, update, delete ------------------------------------------------------

-- Saves the current state as a new profile. The name must not exist yet.
function Profiles.SaveNew(name)
    local snapshot, errors = Profiles.Capture()
    PrintCaptureErrors(errors)
    snapshot.name = name
    Store.CreateProfile(snapshot)
    Api.Print(string.format(L["bk_saved"], name, Profiles.TotalCount(snapshot.stats)))
    return snapshot
end

-- Reads the current state for an overwrite and checks whether it looks like
-- a reset game. Returns the snapshot, the warning flag and both totals.
function Profiles.PrepareOverwrite(profile)
    local snapshot, errors = Profiles.Capture()
    PrintCaptureErrors(errors)
    local oldTotal = Profiles.TotalCount(profile.stats)
    local newTotal = Profiles.TotalCount(snapshot.stats)
    local looksEmpty = oldTotal >= MIN_ENTRIES_FOR_EMPTY_WARNING
        and newTotal < oldTotal * EMPTY_WARNING_RATIO
    return snapshot, looksEmpty, oldTotal, newTotal
end

function Profiles.CommitOverwrite(profileId, snapshot)
    local old = Store.GetProfile(profileId)
    if not old then return false end
    Store.ReplaceProfileContent(profileId, snapshot)
    Api.Print(string.format(L["bk_updated"], old.name, Profiles.TotalCount(snapshot.stats)))
    return true
end

function Profiles.Delete(profileId)
    local old = Store.GetProfile(profileId)
    if not old then return false end
    Store.DeleteProfile(profileId)
    Api.Print(string.format(L["bk_deleted"], old.name))
    return true
end

-- Load ----------------------------------------------------------------------

local function BuildPart(label, result)
    return { label = label, ok = result.ok, failed = result.failed, details = result.details }
end

local function FailedPart(label, message)
    return { label = label, ok = 0, failed = 1, details = { message } }
end

-- Runs one apply step. A failing step is noted and the next one still runs.
local function RunStep(report, label, step)
    if InCombatLockdown() then
        report.stoppedByCombat = true
        return nil
    end
    local ok, result = pcall(step)
    if not ok then
        report.parts[#report.parts + 1] = FailedPart(label, tostring(result))
        return nil
    end
    report.parts[#report.parts + 1] = BuildPart(label, result)
    if result.needsReload then report.needsReload = true end
    return result
end

local function ApplyGeneral(profile, report)
    RunStep(report, L["bk_part_account_macros"], function()
        return (Macros.Apply(profile.general.accountMacros, false))
    end)
    if profile.general.bindings then
        RunStep(report, L["bk_part_bindings"], function()
            return Bindings.Apply(profile.general.bindings)
        end)
    end
end

local function ApplyClassLayer(profile, report)
    local data = profile.classData
    RunStep(report, L["bk_part_character_macros"], function()
        return (Macros.Apply(data.characterMacros, true))
    end)
    -- Macros are created now, so the index has to be built after the macro steps.
    local macroIndex = Macros.BuildIndex()
    if data.actions then
        RunStep(report, L["bk_part_actions"], function()
            return ActionBars.Apply(data.actions, macroIndex)
        end)
    end
    if data.petActions then
        if ActionBars.IsPetAvailable() then
            RunStep(report, L["bk_part_pet"], function()
                return ActionBars.ApplyPet(data.petActions)
            end)
        else
            report.petSkipped = true
        end
    end
    if data.clickBindings then
        RunStep(report, L["bk_part_click"], function()
            return ClickBindings.Apply(data.clickBindings, macroIndex)
        end)
    end
    if data.cooldownLayout then
        RunStep(report, L["bk_part_cooldown"], function()
            return CooldownManager.Apply(data.cooldownLayout)
        end)
    end
end

-- Why a load cannot start right now, or nil.
function Profiles.GetBlocker()
    if InCombatLockdown() then return "bk_combat" end
    if GetCursorInfo() then return "bk_cursor_busy" end
end

-- Loads a profile. The class layer is only loaded by the same class. Returns
-- the report, or nil and the key of the message that tells why not.
function Profiles.Load(profile)
    local blocker = Profiles.GetBlocker()
    if blocker then return nil, blocker end

    local report = {
        profileName  = profile.name,
        owner        = Profiles.OwnerLabel(profile),
        classSkipped = not Profiles.CanLoadClassLayer(profile),
        parts        = {},
    }
    ApplyGeneral(profile, report)
    if not report.classSkipped and not report.stoppedByCombat then
        ApplyClassLayer(profile, report)
    end
    lastReport = report
    return report
end

-- Report ------------------------------------------------------------------

local function PrintPart(part, maxDetails)
    Api.Print(string.format(L["bk_report_line"], part.label, part.ok, part.failed))
    for index, detail in ipairs(part.details) do
        if index > maxDetails then break end
        Api.Print("  " .. string.format(L["bk_part_failed"], part.label, detail))
    end
end

-- maxDetails limits the failure lines per part, nil prints all of them.
function Profiles.PrintReport(report, maxDetails)
    local limit = maxDetails or math.huge
    Api.Print(string.format(L["bk_load_done"], report.profileName))
    for _, part in ipairs(report.parts) do PrintPart(part, limit) end
    if report.classSkipped then
        Api.Print(string.format(L["bk_load_class_skipped"], report.owner))
    end
    if report.petSkipped then Api.Print(L["bk_pet_skipped"]) end
    if report.stoppedByCombat then Api.Print(L["bk_combat"]) end
end

function Profiles.PrintLoadSummary(report)
    Profiles.PrintReport(report, MAX_DETAILS_IN_CHAT)
end

function Profiles.GetLastReport()
    return lastReport
end

function Profiles.PrintStatus()
    Api.Print(string.format(L["bk_status"], Store.CountProfiles(), Store.CountLayouts(), Store.CountSettings()))
    if lastReport then
        Profiles.PrintReport(lastReport)
    else
        Api.Print(L["bk_report_empty"])
    end
end
