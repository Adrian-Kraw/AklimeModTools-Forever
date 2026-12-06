-- Modules/Backup/BackupBindings.lua
-- Key bindings. They are stored as one text with a line per command:
-- COMMAND<TAB>key1<TAB>key2 ...
-- Commands without a key are kept too, so a default key that the player
-- removed stays removed after loading.
-- Bindings stick to the position (ACTIONBUTTON1 and so on), not to a spell,
-- so they are the same for every class and belong to the general part.

AklimeMod_BackupBindings = {}
local Bindings = AklimeMod_BackupBindings
local Result = AklimeMod_BackupResult

local unpack = unpack or table.unpack

local FIELD_SEPARATOR      = "\t"
local LINE_SEPARATOR       = "\n"
local FIRST_KEY_INDEX      = 3
local INCLUDE_GAMEPAD_KEYS = true

local function Pack(...)
    return { n = select("#", ...), ... }
end

-- Returns the command and the list of its keys for a binding index.
local function ReadBinding(index)
    local packed = Pack(GetBinding(index, INCLUDE_GAMEPAD_KEYS))
    local keys = {}
    for position = FIRST_KEY_INDEX, packed.n do
        if packed[position] then keys[#keys + 1] = packed[position] end
    end
    return packed[1], keys
end

local function SplitFields(line)
    local fields, from = {}, 1
    while true do
        local separatorAt = string.find(line, FIELD_SEPARATOR, from, true)
        if not separatorAt then
            fields[#fields + 1] = string.sub(line, from)
            return fields
        end
        fields[#fields + 1] = string.sub(line, from, separatorAt - 1)
        from = separatorAt + 1
    end
end

local function GetContext(command)
    if not (C_KeyBindings and C_KeyBindings.GetBindingContextForAction) then return nil end
    local ok, context = pcall(C_KeyBindings.GetBindingContextForAction, command)
    if ok then return context end
end

-- Returns the text and the number of commands that have a key.
function Bindings.Capture()
    local lines, withKeys = {}, 0
    for index = 1, GetNumBindings() do
        local command, keys = ReadBinding(index)
        if command then
            if #keys > 0 then withKeys = withKeys + 1 end
            lines[#lines + 1] = table.concat({ command, unpack(keys) }, FIELD_SEPARATOR)
        end
    end
    return table.concat(lines, LINE_SEPARATOR), withKeys
end

local function ReadCurrentKeys()
    local current = {}
    for index = 1, GetNumBindings() do
        local command, keys = ReadBinding(index)
        if command then current[command] = keys end
    end
    return current
end

-- Commands that no longer exist (for example from an addon that is not
-- loaded) are left out.
local function ParseWanted(text, current)
    local wanted = {}
    for line in string.gmatch(text, "[^" .. LINE_SEPARATOR .. "]+") do
        local fields = SplitFields(line)
        local command = table.remove(fields, 1)
        if current[command] then
            wanted[#wanted + 1] = { command = command, keys = fields }
        end
    end
    return wanted
end

-- First free every key that a command should no longer have, then set the
-- wanted keys. Doing it in two passes avoids stealing keys back and forth
-- when two commands swapped their keys.
local function FreeUnwantedKeys(wanted, current)
    for _, entry in ipairs(wanted) do
        local keep = {}
        for _, key in ipairs(entry.keys) do keep[key] = true end
        local context = GetContext(entry.command)
        for _, key in ipairs(current[entry.command]) do
            if not keep[key] then SetBinding(key, nil, context) end
        end
    end
end

local function SetWantedKeys(wanted, result)
    for _, entry in ipairs(wanted) do
        local context = GetContext(entry.command)
        for _, key in ipairs(entry.keys) do
            if key ~= "" then
                if SetBinding(key, entry.command, context) then
                    Result.AddOk(result)
                else
                    Result.AddFailed(result, entry.command .. " (" .. key .. ")")
                end
            end
        end
    end
end

function Bindings.Apply(text)
    local result = Result.New()
    local current = ReadCurrentKeys()
    local wanted = ParseWanted(text or "", current)
    FreeUnwantedKeys(wanted, current)
    SetWantedKeys(wanted, result)
    SaveBindings(GetCurrentBindingSet())
    return result
end
