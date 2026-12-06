-- UI/BackupPanel.lua
-- The section "Interface Absicherung" at the top of the Interface category.
-- It only builds rows and starts the flows of the backup modules. Every
-- change that overwrites or loads something goes through a dialog first.

AklimeMod_BackupPanel = {}
local Panel = AklimeMod_BackupPanel
local L = AklimeModL or {}
local Api = AklimeMod_BackupApi
local Store = AklimeMod_BackupStore
local Profiles = AklimeMod_BackupProfiles
local Layouts = AklimeMod_BackupLayouts
local AccountSettings = AklimeMod_BackupAccountSettings
local Dialog = AklimeMod_BackupDialog
local InfoCard = AklimeMod_InfoCard

local MODULE_TEMPLATE  = "AklimeMod_ModuleHeaderTemplate"
local GREY             = "|cFFAAAAAA"
local RED              = "|cFFFF4040"
-- Names of saved profiles and layouts. The buttons that start something keep
-- the normal color, so a name is not mistaken for one.
local NAME_GREEN       = "|cFF66DD66"
local COLOR_END        = "|r"

-- The class whose profiles are listed. It starts with the one of the current
-- character.
local viewClass = nil
-- Every row starts closed, only the player opens one. A rebuild the panel causes
-- itself (save, delete, filter) keeps what the player opened. Any other build
-- of the list, for example a new visit of the tab, starts closed again.
local expandedState = {}
local trackedNodes = {}
local keepExpandedState = false

-- Rows ----------------------------------------------------------------------

local function Track(key, node)
    trackedNodes[key] = node
    node:SetCollapsed(not expandedState[key])
    return node
end

local function RememberExpandedState()
    for key, node in pairs(trackedNodes) do
        -- A row hidden by the search is a dummy without a state
        local collapsed = node:IsCollapsed()
        if collapsed ~= nil then expandedState[key] = not collapsed end
    end
    trackedNodes = {}
end

local function Rebuild()
    keepExpandedState = true
    if AklimeMod_BuildInterfaceContent then AklimeMod_BuildInterfaceContent() end
end

local function AddChildHeader(parent, name)
    return parent:Insert({ Template = MODULE_TEMPLATE, name = name, noToggle = true })
end

local function AddButton(parent, label, onClick)
    parent:Insert({ Template = "AklimeMod_ActionButtonTemplate", label = label, onClick = onClick })
end

-- Checks ---------------------------------------------------------------------

-- Returns true when the action may go on. Otherwise the reason is printed.
local function CheckReady()
    local blocker = Profiles.GetBlocker()
    if blocker then
        Api.Print(L[blocker])
        return false
    end
    return true
end

-- Texts ----------------------------------------------------------------------

local function ProfileDetails(profile)
    local stats = profile.stats
    local lines = {
        string.format(L["bk_detail_saved"], profile.charKey, Profiles.FormatDate(profile.savedAt)),
        string.format(L["bk_detail_counts"],
            stats.bindings or 0, stats.accountMacros or 0, stats.characterMacros or 0,
            stats.actions or 0, stats.petActions or 0, stats.clickBindings or 0,
            stats.hasCooldown and L["bk_yes"] or L["bk_no"]),
    }
    if not Profiles.CanLoadClassLayer(profile) then
        lines[#lines + 1] = string.format(L["bk_class_only_note"], Profiles.OwnerLabel(profile))
    end
    return table.concat(lines, "\n")
end

local function ColoredName(name)
    return NAME_GREEN .. name .. COLOR_END
end

local function ProfileHeaderName(profile)
    return ColoredName(profile.name) .. "  " .. GREY .. "(" .. profile.charKey .. ")" .. COLOR_END
end

-- Profile flows ----------------------------------------------------------------

local function RunLoad(profile)
    local report, blockerKey = Profiles.Load(profile)
    if not report then
        Api.Print(L[blockerKey])
        return
    end
    Profiles.PrintLoadSummary(report)
    if report.needsReload then Dialog.Confirm(L["bk_reload_needed"], ReloadUI) end
end

local function AskLoad(profile)
    if not CheckReady() then return end
    local text = string.format(L["bk_confirm_load"], profile.name) .. "\n\n"
    if Profiles.CanLoadClassLayer(profile) then
        text = text .. L["bk_load_full"]
    else
        text = text .. string.format(L["bk_load_general_only"], Profiles.OwnerLabel(profile))
    end
    Dialog.Confirm(text, function() RunLoad(profile) end)
end

local function AskOverwrite(profile)
    if not CheckReady() then return end
    if not Profiles.CanLoadClassLayer(profile) then
        Dialog.Message(string.format(L["bk_wrong_class_overwrite"], profile.name, Profiles.OwnerLabel(profile)))
        return
    end
    local snapshot, looksEmpty, oldTotal, newTotal = Profiles.PrepareOverwrite(profile)
    local text = string.format(L["bk_confirm_overwrite"],
        profile.name, Profiles.FormatDate(profile.savedAt), profile.charKey)
    if looksEmpty then
        text = text .. "\n\n" .. RED .. string.format(L["bk_warn_empty"], newTotal, oldTotal) .. COLOR_END
    end
    Dialog.Confirm(text, function()
        if not CheckReady() then return end
        Profiles.CommitOverwrite(profile.id, snapshot)
        Rebuild()
    end)
end

local function SaveWithName(input)
    local name = strtrim(input or "")
    if name == "" then
        Dialog.Message(L["bk_name_empty"])
        return
    end
    local existing = Store.FindProfileByName(name)
    if existing then
        AskOverwrite(existing)
        return
    end
    Profiles.SaveNew(name)
    Rebuild()
end

local function AskSaveNew()
    if not CheckReady() then return end
    Dialog.Prompt(L["bk_prompt_name"], Profiles.DefaultName(), SaveWithName)
end

local function AskDelete(profile)
    Dialog.Confirm(string.format(L["bk_confirm_delete"], profile.name), function()
        Profiles.Delete(profile.id)
        Rebuild()
    end)
end

-- Lists the names of all profiles, whatever class is shown.
-- A click on a name asks before the profile is deleted.
local function ShowDeleteMenu(anchor)
    local profiles = Store.ListProfiles()
    MenuUtil.CreateContextMenu(anchor or UIParent, function(_, rootDescription)
        if #profiles == 0 then
            rootDescription:CreateTitle(L["bk_no_profile_any"])
            return
        end
        rootDescription:CreateTitle(L["bk_delete_menu_title"])
        for _, profile in ipairs(profiles) do
            local label = ColoredName(profile.name) .. "  " .. GREY .. "(" .. Profiles.OwnerLabel(profile) .. ")" .. COLOR_END
            rootDescription:CreateButton(label, function() AskDelete(profile) end)
        end
    end)
end

-- Profile rows -------------------------------------------------------------------

local function AddProfileNode(parent, profile, helpers)
    local node = Track("profile:" .. profile.id, AddChildHeader(parent, ProfileHeaderName(profile)))
    helpers.addInfo(node, ProfileDetails(profile))
    AddButton(node, L["bk_btn_load"], function() AskLoad(profile) end)
    if Profiles.CanLoadClassLayer(profile) then
        AddButton(node, L["bk_btn_update"], function() AskOverwrite(profile) end)
    end
end

local function BuildClassOptions()
    local options = {}
    for _, class in ipairs(Api.ListClasses()) do
        options[#options + 1] = { value = class.token, label = class.name }
    end
    return options
end

local function AddClassFilter(parent, helpers)
    helpers.addDropdown(parent, L["bk_filter_class"], BuildClassOptions(),
        function() return viewClass end,
        function(token)
            viewClass = token
            -- The menu is still closing, so the list is rebuilt a moment later.
            C_Timer.After(0, Rebuild)
        end
    )
end

local function AddProfileSection(parent, helpers)
    local node = Track("profiles", AddChildHeader(parent, L["bk_profiles"]))
    InfoCard.Add(node, L["bk_profiles_title"], L["bk_profiles_lines"])
    AddClassFilter(node, helpers)
    AddButton(node, L["bk_btn_save_new"], AskSaveNew)
    AddButton(node, L["bk_btn_delete_profile"], ShowDeleteMenu)
    local profiles = Store.ListProfiles(viewClass)
    if #profiles == 0 then helpers.addInfo(node, L["bk_no_profiles"]) end
    for _, profile in ipairs(profiles) do
        AddProfileNode(node, profile, helpers)
    end
end

-- Layout flows and rows ------------------------------------------------------------

local function AskSaveLayouts()
    local entries, conflicts = Layouts.Prepare()
    if #entries == 0 then
        Api.Print(L["bk_layout_none"])
        return
    end
    local function commit()
        Layouts.Commit(entries)
        Rebuild()
    end
    if #conflicts == 0 then
        commit()
        return
    end
    Dialog.Confirm(string.format(L["bk_confirm_layouts_overwrite"], table.concat(conflicts, ", ")), commit)
end

local function AskDeleteLayout(key, entry)
    Dialog.Confirm(string.format(L["bk_confirm_delete_layout"], entry.name), function()
        Layouts.Delete(key)
        Rebuild()
    end)
end

local function LayoutTypeLabel(layoutType)
    if layoutType == Enum.EditModeLayoutType.Character then return L["bk_layout_type_character"] end
    return L["bk_layout_type_account"]
end

-- A character layout is shown with its owner.
local function LayoutOwnerLabel(entry)
    local label = LayoutTypeLabel(entry.layoutType)
    if entry.ownerKey then label = label .. ", " .. entry.ownerKey end
    return label
end

local function AddLayoutNode(parent, item, helpers)
    local entry = item.entry
    local name = ColoredName(entry.name) .. "  " .. GREY .. "(" .. LayoutOwnerLabel(entry) .. ")" .. COLOR_END
    local node = Track("layout:" .. item.key, AddChildHeader(parent, name))
    local details = string.format(L["bk_detail_layout"], entry.savedBy, Profiles.FormatDate(entry.savedAt))
    if Layouts.IsUsableHere(entry) then
        helpers.addInfo(node, details)
        AddButton(node, L["bk_btn_use_layout"], function() Layouts.Use(item.key) end)
    else
        helpers.addInfo(node, details .. "\n" .. string.format(L["bk_layout_other_note"], entry.ownerKey))
    end
    AddButton(node, L["bk_btn_delete"], function() AskDeleteLayout(item.key, entry) end)
end

local function AddLayoutSection(parent, helpers)
    local node = Track("layouts", AddChildHeader(parent, L["bk_layouts"]))
    InfoCard.Add(node, L["bk_layouts_title"], L["bk_layouts_lines"])
    AddButton(node, L["bk_btn_save_layouts"], AskSaveLayouts)
    local saved = Store.ListLayouts()
    if #saved == 0 then
        helpers.addInfo(node, L["bk_no_layouts"])
        return
    end
    AddButton(node, L["bk_btn_restore_all"], Layouts.RestoreAll)
    -- Marks where the names of the saved layouts start
    node:Insert({ Template = "AklimeMod_SeparatorTemplate", label = L["bk_saved_layouts"] })
    for _, item in ipairs(saved) do
        AddLayoutNode(node, item, helpers)
    end
end

-- Account settings flows and rows -----------------------------------------------------

local function PrintReason(reasonKey)
    Api.Print(L[reasonKey])
end

local function SaveSettings()
    local count, reasonKey = AccountSettings.Save()
    if not count then
        PrintReason(reasonKey)
        return
    end
    Api.Print(string.format(L["bk_settings_saved"], count))
    Rebuild()
end

local function AskSaveSettings()
    local blocker = AccountSettings.GetBlocker()
    if blocker then
        PrintReason(blocker)
        return
    end
    local saved = Store.GetSettings()
    if not saved then
        SaveSettings()
        return
    end
    Dialog.Confirm(string.format(L["bk_confirm_settings_overwrite"],
        Profiles.FormatDate(saved.savedAt), saved.savedBy, saved.count), SaveSettings)
end

local function AskRestoreSettings()
    local blocker = AccountSettings.GetBlocker()
    if blocker then
        PrintReason(blocker)
        return
    end
    local saved = Store.GetSettings()
    Dialog.Confirm(string.format(L["bk_confirm_settings_restore"],
        Profiles.FormatDate(saved.savedAt), saved.savedBy, saved.count), function()
        local result, reasonKey = AccountSettings.Restore()
        if not result then
            PrintReason(reasonKey)
        elseif result.needsReload then
            Dialog.Confirm(L["bk_settings_reload_needed"], ReloadUI)
        end
    end)
end

local function AskDeleteSettings()
    Dialog.Confirm(L["bk_confirm_delete_settings"], function()
        AccountSettings.Delete()
        Rebuild()
    end)
end

local function AddSettingsSection(parent, helpers)
    local node = Track("settings", AddChildHeader(parent, L["bk_settings"]))
    InfoCard.Add(node, L["bk_settings_title"], L["bk_settings_lines"])
    local saved = Store.GetSettings()
    if saved then
        helpers.addInfo(node, string.format(L["bk_settings_saved_info"],
            saved.savedBy, Profiles.FormatDate(saved.savedAt), saved.count))
    else
        helpers.addInfo(node, L["bk_no_settings"])
    end
    AddButton(node, L["bk_btn_save_settings"], AskSaveSettings)
    if saved then
        AddButton(node, L["bk_btn_restore_settings"], AskRestoreSettings)
        AddButton(node, L["bk_btn_delete_settings"], AskDeleteSettings)
    end
end

-- Entry point ---------------------------------------------------------------------------

-- helpers: addPlainModule, addInfo, addDropdown of UI/Categories.lua.
function Panel.AddNodes(dp, helpers)
    if not viewClass then
        viewClass = Api.GetPlayerClassToken()
    end
    -- The rows of the last build still know whether they were expanded. Only a
    -- rebuild the panel asked for keeps that, every other build starts closed.
    RememberExpandedState()
    if not keepExpandedState then expandedState = {} end
    keepExpandedState = false
    -- Everything lives in one row that starts closed, so the section only takes
    -- room once it is opened.
    local root = Track("backup", helpers.addPlainModule(dp, L["bk_section"]))
    InfoCard.Add(root, L["bk_intro_title"], L["bk_intro_lines"])
    AddProfileSection(root, helpers)
    AddLayoutSection(root, helpers)
    AddSettingsSection(root, helpers)
end
