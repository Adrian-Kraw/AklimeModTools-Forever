-- Modules/QoL/MapNavigation.lua
-- Switches the in-game navigation of the map.
-- Same as /console showInGameNavigation 1. The game does not keep the CVar over a reload,
-- so the choice is kept in the DB and set again on every login. It is on by default.

local CVAR_NAME = "showInGameNavigation"
local VALUE_ON  = "1"
local VALUE_OFF = "0"

local function GetDB()
    if AklimeModDB and AklimeModDB.mapNavigation then return AklimeModDB.mapNavigation end
    return { enabled = true }
end

local function ApplyCVar(enabled)
    -- GetCVar returns nil if the client does not know the CVar
    if GetCVar(CVAR_NAME) == nil then return end
    SetCVar(CVAR_NAME, enabled and VALUE_ON or VALUE_OFF)
end

-- The entry into the world comes after all other login steps, so nothing sets the CVar back afterwards.
-- The client may create the CVar only when the navigation starts to work, which is when a map marker is set
-- or tracked. So the choice is also applied then.
local NAVIGATION_START_EVENTS = { "USER_WAYPOINT_UPDATED", "SUPER_TRACKING_CHANGED" }

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
for _, eventName in ipairs(NAVIGATION_START_EVENTS) do
    pcall(eventFrame.RegisterEvent, eventFrame, eventName)
end
eventFrame:SetScript("OnEvent", function(_, event, isInitialLogin, isReloadingUi)
    if event ~= "PLAYER_ENTERING_WORLD" or isInitialLogin or isReloadingUi then
        ApplyCVar(GetDB().enabled)
    end
end)

AklimeMod_MapNavigation = {
    IsEnabled  = function() return GetDB().enabled == true end,
    SetEnabled = function(v)
        GetDB().enabled = v and true or false
        ApplyCVar(v)
    end,
}
