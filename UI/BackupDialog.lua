-- UI/BackupDialog.lua
-- Small dialog of the interface backup: a message, a confirmation or a text
-- prompt. It is an own frame on purpose. A StaticPopup shown by an addon
-- taints Blizzard's popup list.

AklimeMod_BackupDialog = {}
local Dialog = AklimeMod_BackupDialog
local L = AklimeModL or {}

-- Not the name of the module table above. The game looks the name up in the
-- global table when it closes windows with Escape and expects a frame there.
local FRAME_NAME         = "AklimeMod_BackupDialogFrame"
local FRAME_WIDTH        = 420
local FRAME_OFFSET_Y     = -170
local PADDING            = 22
local BUTTON_WIDTH       = 120
local BUTTON_HEIGHT      = 24
local BUTTON_GAP         = 12
local EDIT_HEIGHT        = 26
local ELEMENT_GAP        = 12
local MAX_NAME_LETTERS   = 40

local frame = nil

local function Accept()
    local callback = frame.onAccept
    local value = frame.edit:IsShown() and frame.edit:GetText() or nil
    frame:Hide()
    if callback then callback(value) end
end

local function CreateButton(parent, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    button:SetScript("OnClick", onClick)
    return button
end

local function BuildFrame()
    local f = CreateFrame("Frame", FRAME_NAME, UIParent, "BackdropTemplate")
    f:SetWidth(FRAME_WIDTH)
    f:SetPoint("TOP", UIParent, "TOP", 0, FRAME_OFFSET_Y)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:Hide()
    tinsert(UISpecialFrames, FRAME_NAME)

    -- Catches clicks on the settings window while the dialog is open, so the
    -- list cannot change underneath it.
    f.blocker = CreateFrame("Frame", nil, UIParent)
    f.blocker:SetAllPoints(UIParent)
    f.blocker:SetFrameStrata("FULLSCREEN")
    f.blocker:EnableMouse(true)
    f.blocker:Hide()
    f:SetScript("OnShow", function() f.blocker:Show() end)
    f:SetScript("OnHide", function() f.blocker:Hide() end)

    f:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
        tile = true, tileSize = 32, edgeSize = 26,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })

    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.text:SetPoint("TOP", 0, -PADDING)
    f.text:SetWidth(FRAME_WIDTH - 2 * PADDING)

    f.edit = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    f.edit:SetSize(FRAME_WIDTH - 2 * PADDING - 10, EDIT_HEIGHT)
    f.edit:SetAutoFocus(false)
    f.edit:SetMaxLetters(MAX_NAME_LETTERS)
    f.edit:SetScript("OnEnterPressed", Accept)
    f.edit:SetScript("OnEscapePressed", function() f:Hide() end)

    f.acceptButton = CreateButton(f, Accept)
    f.cancelButton = CreateButton(f, function() f:Hide() end)
    return f
end

local function LayoutButtons(f, hasCancel)
    f.acceptButton:ClearAllPoints()
    f.cancelButton:ClearAllPoints()
    f.cancelButton:SetShown(hasCancel)
    if hasCancel then
        f.acceptButton:SetPoint("BOTTOMRIGHT", f, "BOTTOM", -BUTTON_GAP / 2, PADDING)
        f.cancelButton:SetPoint("BOTTOMLEFT", f, "BOTTOM", BUTTON_GAP / 2, PADDING)
    else
        f.acceptButton:SetPoint("BOTTOM", f, "BOTTOM", 0, PADDING)
    end
end

-- options: text, onAccept(value), acceptLabel, cancelLabel, hasCancel, editDefault.
-- editDefault shows a text field and hands its text to onAccept.
local function Show(options)
    frame = frame or BuildFrame()
    frame.onAccept = options.onAccept
    frame.text:SetText(options.text)
    frame.acceptButton:SetText(options.acceptLabel)
    frame.cancelButton:SetText(options.cancelLabel or CANCEL)
    LayoutButtons(frame, options.hasCancel)

    local height = PADDING + frame.text:GetStringHeight() + ELEMENT_GAP + BUTTON_HEIGHT + PADDING
    frame.edit:ClearAllPoints()
    if options.editDefault then
        frame.edit:SetPoint("TOP", frame.text, "BOTTOM", 0, -ELEMENT_GAP)
        frame.edit:SetText(options.editDefault)
        frame.edit:Show()
        height = height + EDIT_HEIGHT + ELEMENT_GAP
    else
        frame.edit:Hide()
    end
    frame:SetHeight(height)
    frame:Show()
    if options.editDefault then
        frame.edit:SetFocus()
        frame.edit:HighlightText()
    end
end

function Dialog.Confirm(text, onAccept)
    Show({ text = text, onAccept = onAccept, acceptLabel = YES, cancelLabel = NO, hasCancel = true })
end

function Dialog.Prompt(text, defaultText, onAccept)
    Show({
        text = text, onAccept = onAccept, acceptLabel = ACCEPT,
        hasCancel = true, editDefault = defaultText,
    })
end

function Dialog.Message(text)
    Show({ text = text, acceptLabel = L["bk_ok"], hasCancel = false })
end
