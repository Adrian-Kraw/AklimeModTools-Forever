-- UI/InfoCard.lua
-- Box with a title and bullet lines for the lists of the settings window.
-- Same look as the cards of the News tab. The text wraps to the width of the
-- list, so the height is measured whenever the list asks for it.

AklimeMod_InfoCard = {}
local InfoCard = AklimeMod_InfoCard

local TEMPLATE = "AklimeMod_InfoCardTemplate"

-- Layout in pixels
local CARD_PAD            = 12
local TITLE_GAP           = 8
local LINE_GAP            = 5
local BULLET_INDENT       = 14
local BULLET_SIZE         = 4
-- Space the list keeps free left and right (SetPadding in UI/MainWindow.lua)
-- and the indent the tree adds per level
local LIST_SIDE_PADDING   = 20
local INDENT_PER_LEVEL    = 10
local FALLBACK_LIST_WIDTH = 500

-- Filled box without a border
local CARD_BACKDROP = {
    bgFile = "Interface\\BUTTONS\\WHITE8X8",
}

-- Measuring -------------------------------------------------------------------

local bodyMeasure, titleMeasure

-- Hidden texts with the fonts of the card. The real rows are recycled, so the
-- height cannot be read from them.
local function EnsureMeasureTexts()
    if bodyMeasure then return end
    local holder = CreateFrame("Frame")
    holder:Hide()
    bodyMeasure = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    bodyMeasure:SetJustifyH("LEFT")
    titleMeasure = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
end

local function GetTextWidth(depth)
    local rightInset = AklimeModFrame and AklimeModFrame.rightInset
    local scrollBox = rightInset and rightInset.scrollBox
    local listWidth = scrollBox and scrollBox:GetWidth() or 0
    if listWidth <= 0 then listWidth = FALLBACK_LIST_WIDTH end
    return listWidth - LIST_SIDE_PADDING - (depth - 1) * INDENT_PER_LEVEL - CARD_PAD * 2 - BULLET_INDENT
end

-- Height of a card. The list calls this for every card whenever it lays out.
function InfoCard.MeasureNode(node)
    local data = node:GetData()
    EnsureMeasureTexts()
    titleMeasure:SetText(data.title)
    bodyMeasure:SetWidth(GetTextWidth(node:GetDepth()))
    local height = CARD_PAD + titleMeasure:GetStringHeight() + TITLE_GAP + CARD_PAD
    for index, text in ipairs(data.lines) do
        bodyMeasure:SetText(text)
        height = height + bodyMeasure:GetStringHeight()
        if index > 1 then height = height + LINE_GAP end
    end
    return math.ceil(height)
end

-- Row ---------------------------------------------------------------------------

local function ApplyTheme(frame)
    local colors = AklimeMod_RowColors
    local bg = (colors and colors.bg) or AklimeMod_Theme.rowBg
    frame:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
end

local function CreateLine(frame)
    local bullet = frame:CreateTexture(nil, "OVERLAY")
    bullet:SetSize(BULLET_SIZE, BULLET_SIZE)
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetJustifyH("LEFT")
    return { bullet = bullet, text = text }
end

-- The first line sits below the title, every other line below the one before.
-- Anchoring both sides lets the text wrap to the real width of the row.
local function PlaceLine(frame, line, previous)
    line.text:ClearAllPoints()
    if previous then
        line.text:SetPoint("TOPLEFT", previous.text, "BOTTOMLEFT", 0, -LINE_GAP)
        line.text:SetPoint("TOPRIGHT", previous.text, "BOTTOMRIGHT", 0, -LINE_GAP)
    else
        local y = -(CARD_PAD + frame.title:GetStringHeight() + TITLE_GAP)
        line.text:SetPoint("TOPLEFT", frame, "TOPLEFT", CARD_PAD + BULLET_INDENT, y)
        line.text:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -CARD_PAD, y)
    end
    -- Centered on the first text line, not on the whole wrapped block
    local _, fontHeight = line.text:GetFont()
    line.bullet:ClearAllPoints()
    line.bullet:SetPoint("CENTER", line.text, "TOPLEFT", -BULLET_INDENT / 2, -fontHeight / 2)
end

-- Initializer of the list rows, rows come from a pool.
function InfoCard.Init(frame, node)
    local data = node:GetData()
    if not frame.title then
        frame:SetBackdrop(CARD_BACKDROP)
        frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", CARD_PAD, -CARD_PAD)
        frame.lines = {}
    end
    ApplyTheme(frame)
    frame.title:SetText(data.title)

    local accent = AklimeMod_Theme.accent
    local previous
    for index, text in ipairs(data.lines) do
        local line = frame.lines[index]
        if not line then
            line = CreateLine(frame)
            frame.lines[index] = line
        end
        line.text:SetText(text)
        line.bullet:SetColorTexture(accent.r, accent.g, accent.b, accent.a)
        PlaceLine(frame, line, previous)
        line.text:Show()
        line.bullet:Show()
        previous = line
    end
    for index = #data.lines + 1, #frame.lines do
        frame.lines[index].text:Hide()
        frame.lines[index].bullet:Hide()
    end
end

-- Adds a card to a node or data provider. Every line of text is one bullet.
function InfoCard.Add(parent, title, text)
    local lines = {}
    for line in text:gmatch("[^\n]+") do lines[#lines + 1] = line end
    parent:Insert({ Template = TEMPLATE, title = title, lines = lines, getExtent = InfoCard.MeasureNode })
end
