-- AHWatch reference-matched Ledger presentation. No purchase hooks.
-- Loaded after Theme.lua, so the live frames and theme switcher exist.
local _, ns = ...
local main = _G.AHWatchFrame
if not main then return end

local design = CreateFrame("Frame", nil, main)
design:SetAllPoints(main)
design:EnableMouse(false)
design:Hide()
local paint = {}

local function Solid(x, y, w, h, color, layer, sub)
    local t = main:CreateTexture(nil, "BACKGROUND", nil, (sub or 0) - 4)
    t:SetPoint("TOPLEFT", main, "TOPLEFT", x, -y)
    t:SetSize(w, h)
    t:SetColorTexture(unpack(color))
    paint[#paint+1] = t
    return t
end

-- Textured dark panels with two thin embossed gold borders.
local function Panel(x, y, w, h, heading)
    Solid(x, y, w, h, {0.64, 0.43, 0.18, 0.85}, "BORDER", 0)
    Solid(x + 2, y + 2, w - 4, h - 4, {0.055, 0.045, 0.037, 0.98}, "BORDER", 1)
    Solid(x + 5, y + 5, w - 10, h - 10, {0.16, 0.13, 0.10, 0.98}, "BORDER", 2)
    Solid(x + 8, y + 7, w - 16, 1, {0.84, 0.65, 0.31, 0.30}, "BORDER", 3)
    if heading then
        local fs = main:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        paint[#paint+1] = fs
        fs:SetPoint("TOPLEFT", main, "TOPLEFT", x + 13, -(y + 11))
        fs:SetText(heading)
        fs:SetTextColor(1, 0.81, 0.27)
    end
end

-- Real panels, not screenshot backgrounds: existing controls remain clickable.
Panel(12, 42, 633, 258)
Panel(372, 57, 273, 238, "Pricing Summary")
Panel(12, 307, 633, 229)
Panel(12, 540, 633, 91)
Panel(12, 635, 633, 69)
Panel(662, 42, 356, 627)

-- The target artwork has fine gilded inset separators rather than thick orange blocks.
Solid(16, 307, 625, 2, {0.86, 0.64, 0.25, 1}, "BORDER", 4)
Solid(16, 540, 625, 2, {0.86, 0.64, 0.25, 1}, "BORDER", 4)

local function Text(x, y, size, color)
    local t = main:CreateFontString(nil, "OVERLAY", size or "GameFontHighlight")
    paint[#paint+1] = t
    t:SetPoint("TOPLEFT", main, "TOPLEFT", x, -y)
    t:SetWidth(244)
    t:SetJustifyH("LEFT")
    if color then t:SetTextColor(unpack(color)) end
    return t
end

local title = Text(389, 94, "GameFontHighlight")
title:SetText("Select a watched item")
local available = Text(389, 124, "GameFontHighlight")
local market = Text(389, 149, "GameFontHighlight")
local last = Text(389, 174, "GameFontHighlight")
local vendor = Text(389, 199, "GameFontHighlight")
local maximum = Text(389, 224, "GameFontHighlight")
local help = Text(389, 258, "GameFontHighlightSmall", {0.78,0.70,0.51})
help:SetText("Prices shown per item · saved AH scans")
local summary = { title=title, available=available, market=market, last=last, vendor=vendor, maximum=maximum }

local ui = ns.ui or {}
local saved = {}
local function Capture(obj)
    if not obj then return end
    local a = { width = obj:GetWidth(), height = obj:GetHeight(), anchors = {} }
    for i = 1, obj:GetNumPoints() do
        local p, f, r, x, y = obj:GetPoint(i)
        a.anchors[#a.anchors+1] = {p,f,r,x,y}
    end
    saved[obj] = a
end
for _, row in ipairs(ui.watchRows or {}) do Capture(row); Capture(row.info); Capture(row.name) end
for _, obj in ipairs({ui.manualBtn, ui.goBtn, ui.resetBtn}) do Capture(obj) end

local function Restore(obj)
    local s = saved[obj]
    if not s then return end
    obj:SetSize(s.width,s.height)
    obj:ClearAllPoints()
    for _, a in ipairs(s.anchors) do
        obj:SetPoint(a[1],a[2],a[3],a[4],a[5])
    end
end

local function SetLayout(on)
    for obj in pairs(saved) do Restore(obj) end
    if on then
        for _, row in ipairs(ui.watchRows or {}) do
            row:SetWidth(598)
            row.name:SetWidth(360)
            row.info:SetWidth(510)
        end
        if ui.manualBtn then
            ui.manualBtn:SetWidth(288)
            ui.manualBtn:ClearAllPoints()
            ui.manualBtn:SetPoint("BOTTOMLEFT",main,"BOTTOMLEFT",24,55)
        end
        if ui.goBtn then
            ui.goBtn:SetSize(292,30)
            ui.goBtn:ClearAllPoints()
            ui.goBtn:SetPoint("BOTTOMLEFT",main,"BOTTOMLEFT",330,53)
        end
        if ui.resetBtn then
            ui.resetBtn:ClearAllPoints()
            ui.resetBtn:SetPoint("TOPLEFT",main,"TOPLEFT",530,-575)
        end
    end
    design:SetShown(on)
    for _, obj in ipairs(paint) do obj:SetShown(on) end
end

local function DisplayMoney(n)
    if not n or n <= 0 then return "unknown" end
    if ns.ShortMoney then return ns.ShortMoney(n) end
    if GetMoneyString then return GetMoneyString(n,true) end
    return tostring(n) .. " copper"
end

local function Refresh()
    if not design:IsShown() then return end
    local ws = AHWatchDB and AHWatchDB.watch or {}
    local selected = ws[1]
    for _, row in ipairs(ui.watchRows or {}) do
        if row:IsShown() and row.next and row.next:IsShown() and row.index then
            selected = ws[row.index] or selected
            break
        end
    end
    if not selected then
        summary.title:SetText("No watched item selected")
        summary.available:SetText("Available: -")
        summary.market:SetText("Market: -")
        summary.last:SetText("Last AH: -")
        summary.vendor:SetText("Vendor: -")
        summary.maximum:SetText("Your max: -")
        return
    end
    local itemID = selected.itemID
    local record = ns.GetPriceRecord and ns.GetPriceRecord(itemID)
    local latest = record and record.l
    local price, kind = ns.GetDisplayedAHPrice and ns.GetDisplayedAHPrice(itemID)
    local marketPrice = ns.MarketPrice and ns.MarketPrice(itemID)
    local vend = ns.VendorPrice and ns.VendorPrice(itemID)
    local maxPrice = selected.maxCopper
    if selected.maxPct and marketPrice then maxPrice = math.floor(marketPrice * selected.maxPct / 100) end
    summary.title:SetText(selected.name or "Selected item")
    summary.available:SetText("Last scan qty: " .. (latest and tostring(latest[4] or "-") or "unknown"))
    summary.market:SetText("Market: " .. DisplayMoney(marketPrice))
    summary.last:SetText((kind or "Last AH price") .. ": " .. DisplayMoney(price))
    summary.vendor:SetText("Vendor: " .. DisplayMoney(vend))
    summary.maximum:SetText("Your max: " .. (selected.margin and "dynamic" or DisplayMoney(maxPrice)))
end

local clock = 0
design:SetScript("OnUpdate", function(_,elapsed)
    clock = clock + elapsed
    if clock < 0.5 then return end
    clock = 0
    Refresh()
end)

-- Apply after the existing theme layout has restored its own anchors.
hooksecurefunc(ns, "ApplyTheme", function(theme)
    SetLayout(theme == "ledger")
    if theme == "ledger" then Refresh() end
end)

-- Existing theme selection is re-applied by Theme.lua on ADDON_LOADED.
-- This fallback also works when UI initialization ordering varies.
local event = CreateFrame("Frame")
event:RegisterEvent("PLAYER_LOGIN")
event:SetScript("OnEvent",function()
    SetLayout(ns.theme == "ledger")
    Refresh()
end)
