-- Modules/Backup/BackupMacros.lua
-- Macros. Account macros are part of the general layer, character macros
-- belong to the class layer. A macro counts as present when a macro with the
-- same name and the same text exists, so loading twice creates no duplicates.

AklimeMod_BackupMacros = {}
local Macros = AklimeMod_BackupMacros
local Api = AklimeMod_BackupApi
local Result = AklimeMod_BackupResult

local KEY_SEPARATOR = "\31"

local function ExactKey(name, body)
    return name .. KEY_SEPARATOR .. (body or "")
end

local function CaptureRange(first, last)
    local list = {}
    for index = first, last do
        local name, icon, body = GetMacroInfo(index)
        if name then
            list[#list + 1] = { name = name, icon = icon, body = body or "" }
        end
    end
    return list
end

function Macros.CaptureAccount()
    local maxAccount = Api.GetMacroLimits()
    return CaptureRange(1, maxAccount)
end

function Macros.CaptureCharacter()
    local maxAccount, maxCharacter = Api.GetMacroLimits()
    return CaptureRange(maxAccount + 1, maxAccount + maxCharacter)
end

-- Lookup tables of all macros the character can see right now.
function Macros.BuildIndex()
    local maxAccount, maxCharacter = Api.GetMacroLimits()
    local index = { exact = {}, byName = {} }
    for macroIndex = 1, maxAccount + maxCharacter do
        local name, _, body = GetMacroInfo(macroIndex)
        if name then
            local key = ExactKey(name, body)
            index.exact[key] = index.exact[key] or macroIndex
            index.byName[name] = index.byName[name] or macroIndex
        end
    end
    return index
end

-- Finds a macro by name and text. Falls back to the name alone, so an action
-- bar slot still finds its macro when the text was edited in the meantime.
function Macros.Find(index, name, body)
    local found = body and index.exact[ExactKey(name, body)]
    return found or index.byName[name]
end

local function AddToIndex(index, name, body, macroIndex)
    index.exact[ExactKey(name, body)] = macroIndex
    index.byName[name] = index.byName[name] or macroIndex
end

local function CreateOne(macro, perCharacter, index, result)
    local ok, newIndex = pcall(CreateMacro, macro.name, macro.icon, macro.body, perCharacter)
    if ok and newIndex then
        AddToIndex(index, macro.name, macro.body, newIndex)
        Result.AddOk(result)
    else
        Result.AddFailed(result, macro.name)
    end
end

-- Creates every macro of the list that does not exist yet.
-- Returns the result and the index, which the action bars reuse.
function Macros.Apply(list, perCharacter)
    local result = Result.New()
    local index = Macros.BuildIndex()
    for _, macro in ipairs(list or {}) do
        if index.exact[ExactKey(macro.name, macro.body)] then
            Result.AddOk(result)
        else
            CreateOne(macro, perCharacter, index, result)
        end
    end
    return result, index
end
