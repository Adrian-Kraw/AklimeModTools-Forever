-- Modules/Backup/BackupCooldownManager.lua
-- Layout of the Blizzard Cooldown Manager. Blizzard hands it out as one text,
-- which is stored and written back as it is. Class specific.
-- The Cooldown Manager keeps its own copy in memory and writes it back at
-- times. To keep the loaded layout, a hook writes it again whenever the game
-- stores something else and the Cooldown Manager window is closed. The layout
-- becomes visible after a reload.

AklimeMod_BackupCooldownManager = {}
local CooldownManager = AklimeMod_BackupCooldownManager
local Result = AklimeMod_BackupResult

local pendingText = nil
local isWriting   = false
local hookIsSet   = false

function CooldownManager.IsAvailable()
    if not (C_CooldownViewer and C_CooldownViewer.GetLayoutData and C_CooldownViewer.SetLayoutData) then
        return false
    end
    if C_CooldownViewer.IsCooldownViewerAvailable then
        return (C_CooldownViewer.IsCooldownViewerAvailable()) and true or false
    end
    return true
end

-- Returns the layout text or nil.
function CooldownManager.Capture()
    if not CooldownManager.IsAvailable() then return nil end
    local text = C_CooldownViewer.GetLayoutData()
    if text and text ~= "" then return text end
end

local function IsSettingsWindowShown()
    return CooldownViewerSettings ~= nil
        and CooldownViewerSettings.IsShown ~= nil
        and CooldownViewerSettings:IsShown()
end

local function Write(text)
    isWriting = true
    C_CooldownViewer.SetLayoutData(text)
    isWriting = false
end

local function OnLayoutStored(storedText)
    if isWriting or not pendingText or storedText == pendingText then return end
    if IsSettingsWindowShown() then
        -- The player saved something in the window, that wins.
        pendingText = nil
        return
    end
    Write(pendingText)
end

local function EnsureHook()
    if hookIsSet then return end
    hooksecurefunc(C_CooldownViewer, "SetLayoutData", OnLayoutStored)
    hookIsSet = true
end

function CooldownManager.Apply(text)
    local result = Result.New()
    if not text or text == "" or not CooldownManager.IsAvailable() then return result end
    EnsureHook()
    pendingText = text
    Write(text)
    Result.AddOk(result)
    result.needsReload = true
    return result
end
