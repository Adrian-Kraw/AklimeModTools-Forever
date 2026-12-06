-- Modules/Interface/DamageMeterCollapseDown.lua
-- Damage meter: hide the empty area by collapsing it downward.
-- Blizzard hides the MinimizeContainer but leaves the frame at full height.
-- We set the height to the header height after the click.
-- Width, position and full height are always read from the live frame and never
-- stored, so sizes changed in the Edit Mode stay untouched.

local DEFAULT_HEADER_HEIGHT = 32

local function GetDB()
    return AklimeModDB and AklimeModDB.damageMeterCollapseDown
end

local function IsEnabled()
    local db = GetDB()
    return db and db.enabled
end

local function PatchWindow(sw)
    if not sw or sw._dmcd_patched then return end
    sw._dmcd_patched = true

    local mb = sw.MinimizeButton
    if not mb then return end

    local header = sw.Header

    local function ReadGeometry()
        return sw:GetLeft(), sw:GetBottom(), sw:GetWidth(), sw:GetHeight()
    end

    -- sw._dmcd_fullH is only set while we hold the window collapsed.
    -- It is the one value we must remember, because the frame itself forgets it.
    local function Apply(left, bottom, width, height)
        if not left or not bottom then return end

        local targetHeight
        if sw.isMinimized then
            if sw._dmcd_fullH then return end
            sw._dmcd_fullH = height
            targetHeight = header and math.ceil(header:GetHeight()) or DEFAULT_HEADER_HEIGHT
        else
            targetHeight = sw._dmcd_fullH
            if not targetHeight then return end
            sw._dmcd_fullH = nil
        end

        -- The bottom edge stays where it is, so the window only grows or shrinks upward
        sw:ClearAllPoints()
        sw:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, bottom)
        sw:SetWidth(width)
        sw:SetHeight(targetHeight)
    end

    -- On login: a window that was left minimized comes back at full height
    C_Timer.After(0.5, function()
        Apply(ReadGeometry())
    end)

    mb:HookScript("OnClick", function()
        if not IsEnabled() then return end

        -- Read now, Blizzard may touch the frame again on a later frame
        local left, bottom, width, height = ReadGeometry()
        C_Timer.After(0, function()
            Apply(left, bottom, width, height)
        end)
    end)
end

local function PatchAllWindows()
    if not DamageMeter then return end
    local maxCount = (DamageMeterMixin and DamageMeterMixin:GetMaxSessionWindowCount()) or 5
    for i = 1, maxCount do
        PatchWindow(_G["DamageMeterSessionWindow" .. i])
    end
    if not DamageMeter._dmcd_hooked then
        DamageMeter._dmcd_hooked = true
        hooksecurefunc(DamageMeter, "SetupSessionWindow", function(_, _, idx)
            C_Timer.After(0.1, function()
                PatchWindow(_G["DamageMeterSessionWindow" .. idx])
            end)
        end)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")

frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == "AklimeModTools-Forever" then
            frame:RegisterEvent("PLAYER_ENTERING_WORLD")
        elseif arg1 == "Blizzard_DamageMeter" then
            C_Timer.After(1.0, function()
                if IsEnabled() then PatchAllWindows() end
            end)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if DamageMeter and IsEnabled() then
            C_Timer.After(1.0, PatchAllWindows)
        end
    end
end)

AklimeMod_DamageMeterCollapseDown = {
    IsEnabled  = function() return IsEnabled() end,
    SetEnabled = function(v)
        local db = GetDB()
        if db then db.enabled = v end
        if v and DamageMeter then PatchAllWindows() end
    end,
}
