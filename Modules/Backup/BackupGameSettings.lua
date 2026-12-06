-- Modules/Backup/BackupGameSettings.lua
-- The settings of the game menus Gameplay and Accessibility. The menu System and
-- the key bindings are not part of it. The key bindings page of the options
-- window is left out as a whole, because its checkbox for character specific
-- bindings switches the binding set, which the profiles handle.
-- A setting that is a console variable is read and written as that variable.
-- That keeps the work of Blizzard's own options code out of our execution, which
-- would taint it. Every other setting is read and written through its Settings
-- object, the same way the options window does it.
-- Two things in these menus are no Settings objects and are handled apart: the
-- health bar color of the raid frames and the item quality colors.

AklimeMod_BackupGameSettings = {}
local GameSettings = AklimeMod_BackupGameSettings

local NUMBER_TOLERANCE = 0.0001
local SAVEABLE_TYPES   = { boolean = true, number = true, string = true }

-- The options window changes the binding set with this setting
local BINDING_SET_VARIABLE = "PROXY_CHARACTER_SPECIFIC_BINDINGS"

-- Console variables of the menus that the options window writes from its own
-- color picker, so no Settings object exists for them.
local EXTRA_CVARS = {
    raidFramesHealthBarColor = "COMPACT_UNIT_FRAME_PROFILE_HEALTH_BAR_COLOR",
}

-- Item quality colors have an own panel in the Colors menu. The first is the
-- name in Enum.ColorOverride, the second the name in Enum.ItemQuality.
local COLOR_OVERRIDES = {
    { "ItemQualityPoor", "Poor" },
    { "ItemQualityCommon", "Common" },
    { "ItemQualityUncommon", "Uncommon" },
    { "ItemQualityRare", "Rare" },
    { "ItemQualityEpic", "Epic" },
    { "ItemQualityLegendary", "Legendary" },
    { "ItemQualityArtifact", "Artifact" },
    { "ItemQualityAccount", "Heirloom" },
}

function GameSettings.IsAvailable()
    return SettingsPanel ~= nil
        and SettingsPanel.settings ~= nil
        and SettingsPanel.CategoryList ~= nil
        and SettingsPanel.CategoryList.groups ~= nil
        and SETTING_GROUP_GAMEPLAY ~= nil
        and SETTING_GROUP_ACCESSIBILITY ~= nil
        and C_CVar ~= nil
end

-- The main categories of the two menus, as a set. The key bindings page is not in it.
local function CollectWantedCategories()
    local wanted = {}
    for _, group in ipairs(SettingsPanel.CategoryList.groups) do
        if group.groupText == SETTING_GROUP_GAMEPLAY or group.groupText == SETTING_GROUP_ACCESSIBILITY then
            for _, category in ipairs(group.categories) do wanted[category] = true end
        end
    end
    if SettingsPanel.keybindingsCategory then wanted[SettingsPanel.keybindingsCategory] = nil end
    return wanted
end

local function GetMainCategory(category)
    while category:HasParentCategory() do category = category:GetParentCategory() end
    return category
end

-- Returns the settings of the two menus sorted by variable, so the order of
-- saving, loading and the report is always the same.
local function ListSettings()
    local wanted = CollectWantedCategories()
    local list = {}
    for setting, category in pairs(SettingsPanel.settings) do
        local isWanted = wanted[GetMainCategory(category)] and setting:GetVariable() ~= BINDING_SET_VARIABLE
        if isWanted then list[#list + 1] = setting end
    end
    table.sort(list, function(a, b) return tostring(a:GetVariable()) < tostring(b:GetVariable()) end)
    return list
end

-- The name of a setting as the options window shows it.
local function GetDisplayName(setting)
    local ok, name = pcall(setting.GetName, setting)
    if ok and type(name) == "string" and name ~= "" then return name end
    return tostring(setting:GetVariable())
end

local function SameValue(a, b)
    if type(a) == "number" and type(b) == "number" then return math.abs(a - b) < NUMBER_TOLERANCE end
    return a == b
end

-- The text of a console variable, or nil when the variable does not exist.
local function ReadCVar(variable)
    local ok, text = pcall(C_CVar.GetCVar, variable)
    if ok then return text end
end

local function ExtraCVarName(variable)
    return _G[EXTRA_CVARS[variable]] or variable
end

-- Item quality colors ---------------------------------------------------------

-- The color overrides this game version knows, as { overrideType, name }.
local function ListColorOverrides()
    local list = {}
    if not (C_ColorOverrides and Enum and Enum.ColorOverride and Enum.ItemQuality) then return list end
    for _, names in ipairs(COLOR_OVERRIDES) do
        local overrideType = Enum.ColorOverride[names[1]]
        local quality = Enum.ItemQuality[names[2]]
        if overrideType ~= nil and quality ~= nil then
            list[#list + 1] = { overrideType = overrideType, name = _G["ITEM_QUALITY" .. quality .. "_DESC"] or names[1] }
        end
    end
    return list
end

-- Returns true and the color of the override, or only true when there is none,
-- or false when it cannot be read.
local function ReadColorOverride(overrideType)
    local ok, info = pcall(C_ColorOverrides.GetColorOverrideInfo, overrideType)
    if not ok then return false end
    if info and info.overrideColor then return true, info.overrideColor:GetRGBA() end
    return true
end

local function SameColor(r, g, b, color)
    return r ~= nil
        and math.abs(r - color.r) < NUMBER_TOLERANCE
        and math.abs(g - color.g) < NUMBER_TOLERANCE
        and math.abs(b - color.b) < NUMBER_TOLERANCE
end

-- Returns { [overrideType] = { r, g, b, a } } for the overrides that are set and
-- the number of them, or nil when the game cannot tell.
local function CaptureColors()
    local overrides = ListColorOverrides()
    if #overrides == 0 then return nil, 0 end
    local colors, count = {}, 0
    for _, data in ipairs(overrides) do
        local readable, r, g, b, a = ReadColorOverride(data.overrideType)
        if not readable then return nil, 0 end
        if r ~= nil then
            colors[data.overrideType] = { r = r, g = g, b = b, a = a }
            count = count + 1
        end
    end
    return colors, count
end

-- Sets or removes one override so it matches the saved state. Returns true when
-- it matches afterwards and true when something had to be written.
local function ApplyColorOverride(overrideType, color)
    local readable, r, g, b = ReadColorOverride(overrideType)
    if not readable then return false, false end
    if color then
        if SameColor(r, g, b, color) then return true, false end
        pcall(C_ColorOverrides.SetColorOverride, overrideType, CreateColor(color.r, color.g, color.b, color.a))
        local _, afterR, afterG, afterB = ReadColorOverride(overrideType)
        return SameColor(afterR, afterG, afterB, color), true
    end
    if r == nil then return true, false end
    pcall(C_ColorOverrides.RemoveColorOverride, overrideType)
    local _, afterR = ReadColorOverride(overrideType)
    return afterR == nil, true
end

-- Capture and apply ---------------------------------------------------------------

-- Reads everything. Returns { values, colors, count }. values holds
-- { [variable] = entry } with the name and either cvar, the text of the console
-- variable, or value, the value of the Settings object. colors holds the item
-- quality colors and is nil when the game cannot tell. A setting that cannot be
-- read is left out.
function GameSettings.Capture()
    local values, count = {}, 0
    for _, setting in ipairs(ListSettings()) do
        local variable = tostring(setting:GetVariable())
        local cvarText = ReadCVar(variable)
        if cvarText ~= nil then
            values[variable] = { name = GetDisplayName(setting), cvar = cvarText }
            count = count + 1
        else
            local ok, value = pcall(setting.GetValue, setting)
            if ok and SAVEABLE_TYPES[type(value)] then
                values[variable] = { name = GetDisplayName(setting), value = value }
                count = count + 1
            end
        end
    end
    for variable in pairs(EXTRA_CVARS) do
        local cvarText = ReadCVar(variable)
        if cvarText ~= nil then
            values[variable] = { name = ExtraCVarName(variable), cvar = cvarText }
            count = count + 1
        end
    end
    local colors, colorCount = CaptureColors()
    return { values = values, colors = colors, count = count + colorCount }
end

local function SortedVariables(values)
    local variables = {}
    for variable in pairs(values) do variables[#variables + 1] = variable end
    table.sort(variables)
    return variables
end

-- Returns true when the console variable has the saved text afterwards and
-- true when it had to be written.
local function ApplyCVar(variable, text)
    if ReadCVar(variable) == text then return true, false end
    pcall(C_CVar.SetCVar, variable, text)
    return ReadCVar(variable) == text, true
end

-- Returns true when the setting reads back the saved value afterwards and
-- true when it had to be written.
local function ApplyValue(setting, value)
    local readable, current = pcall(setting.GetValue, setting)
    if readable and SameValue(current, value) then return true, false end
    -- true writes at once, without waiting for the Apply button
    local written = pcall(setting.SetValue, setting, value, true)
    local readBack, after = pcall(setting.GetValue, setting)
    return written and readBack and SameValue(after, value), true
end

local function AddOutcome(result, name, isSet, wasWritten)
    if not isSet then
        result.failed[#result.failed + 1] = name
    elseif wasWritten then
        result.changed[#result.changed + 1] = name
    else
        result.unchanged = result.unchanged + 1
    end
end

local function ApplyValues(saved, result)
    local lookup = {}
    for _, setting in ipairs(ListSettings()) do lookup[tostring(setting:GetVariable())] = setting end

    for _, variable in ipairs(SortedVariables(saved)) do
        local entry = saved[variable]
        local setting = lookup[variable]
        if setting and entry.cvar ~= nil then
            AddOutcome(result, GetDisplayName(setting), ApplyCVar(variable, entry.cvar))
        elseif setting then
            AddOutcome(result, GetDisplayName(setting), ApplyValue(setting, entry.value))
        elseif EXTRA_CVARS[variable] and entry.cvar ~= nil then
            AddOutcome(result, entry.name, ApplyCVar(variable, entry.cvar))
        else
            result.failed[#result.failed + 1] = entry.name
        end
    end
end

-- The colors only apply after a reload, because the game rebuilds its color
-- tables then. Calling the Blizzard function that does it now would run its code
-- in our execution.
local function ApplyColors(savedColors, result)
    if savedColors == nil then return end
    for _, data in ipairs(ListColorOverrides()) do
        local color = savedColors[data.overrideType]
        local isSet, wasWritten = ApplyColorOverride(data.overrideType, color)
        -- A quality that was saved without override and has none is nothing to report
        if color ~= nil or wasWritten or not isSet then AddOutcome(result, data.name, isSet, wasWritten) end
        if isSet and wasWritten then result.needsReload = true end
    end
end

-- Writes the saved state, an entry as Capture returns it. A value counts as set
-- only when it reads back the same afterwards. Returns { changed = names,
-- unchanged = number, failed = names, needsReload = boolean }, the names sorted.
function GameSettings.Apply(saved)
    local result = { changed = {}, unchanged = 0, failed = {}, needsReload = false }
    ApplyValues(saved.values, result)
    ApplyColors(saved.colors, result)
    table.sort(result.changed)
    table.sort(result.failed)
    return result
end
