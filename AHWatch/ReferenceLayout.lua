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

-- Actual texture assets from the AHWatch Ledger Art Pack. They are optional:
-- all functional frames and the opaque panel fills remain without the files.
-- The updater preserves the art directory once the pack has been installed.
local artwork = {}
local function Art(x, y, w, h, file, alpha, tint, parent)
    local host = parent or main
    local t = host:CreateTexture(nil, "ARTWORK", nil, -8)
    if host == main then t:SetPoint("TOPLEFT", main, "TOPLEFT", x, -y) else t:SetAllPoints() end
    if host == main then t:SetSize(w, h) end
    t:SetTexture("Interface\\AddOns\\AHWatch\\art\\" .. file)
    if tint then t:SetVertexColor(tint[1],tint[2],tint[3],1) end
    t:SetAlpha(alpha or 1)
    t:Hide()
    artwork[#artwork+1] = t
    return t
end

-- Burnished, engraved border pieces. The 1.45 all-gold frames were
-- visually overpowering; use narrow bronze fittings and restrained corners.
-- Every texture is decorative, not clickable, and exists only in Ledger mode.
local function OrnateBorder(x, y, w, h, prominent)
    local corner = prominent and 20 or 15
    local edge = prominent and 7 or 5
    local alpha = prominent and 0.69 or 0.61
    local bronze = prominent and {0.60, 0.43, 0.27} or {0.55, 0.42, 0.28}
    local function Piece(px, py, pw, ph, file)
        return Art(px, py, pw, ph, file, alpha, bronze)
    end
    -- Corners are larger and more detailed than the slim continuous edges.
    Piece(x, y, corner, corner, "ledger_border_corner_tl")
    Piece(x+w-corner, y, corner, corner, "ledger_border_corner_tr")
    Piece(x, y+h-corner, corner, corner, "ledger_border_corner_bl")
    Piece(x+w-corner, y+h-corner, corner, corner, "ledger_border_corner_br")
    local left, right = x+corner, x+w-corner
    local pos = left
    while pos < right do
        local n = math.min(128, right-pos)
        Piece(pos, y, n, edge, "ledger_border_horizontal")
        Piece(pos, y+h-edge, n, edge, "ledger_border_horizontal")
        pos = pos+n
    end
    local top, bottom = y+corner, y+h-corner
    pos = top
    while pos < bottom do
        local n = math.min(128, bottom-pos)
        Piece(x, pos, edge, n, "ledger_border_vertical")
        Piece(x+w-edge, pos, edge, n, "ledger_border_vertical")
        pos = pos+n
    end
end

-- Textured dark panels with two thin embossed gold borders.
local function Panel(x, y, w, h, heading)
    Solid(x, y, w, h, {0.33, 0.22, 0.11, 0.85}, "BORDER", 0)
    Solid(x + 2, y + 2, w - 4, h - 4, {0.055, 0.045, 0.037, 0.98}, "BORDER", 1)
    Solid(x + 5, y + 5, w - 10, h - 10, {0.16, 0.13, 0.10, 0.98}, "BORDER", 2)
    Solid(x + 8, y + 7, w - 16, 1, {0.65, 0.45, 0.23, 0.22}, "BORDER", 3)
    if heading then
        -- Engraved title band; title lettering remains above the decorative ink.
        local band = main:CreateTexture(nil, "ARTWORK", nil, -7)
        band:SetPoint("TOPLEFT", main, "TOPLEFT", x + 9, -(y + 8))
        band:SetSize(w - 18, 21)
        band:SetColorTexture(0.16, 0.092, 0.045, 0.44)
        band:Hide()
        artwork[#artwork+1] = band
        local fs = main:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        paint[#paint+1] = fs
        fs:SetPoint("TOPLEFT", main, "TOPLEFT", x + 27, -(y + 12))
        fs:SetText(heading)
        fs:SetTextColor(1, 0.84, 0.35)
        -- A fine bookkeeper's rule below the title, not through the values.
        local underline = main:CreateTexture(nil, "ARTWORK", nil, -6)
        underline:SetPoint("TOPLEFT", main, "TOPLEFT", x + 12, -(y + 28))
        underline:SetSize(w - 24, 1)
        underline:SetColorTexture(0.90, 0.70, 0.34, 0.26)
        underline:Hide()
        artwork[#artwork + 1] = underline
    end
end

-- Real panels, not screenshot backgrounds: existing controls remain clickable.
Panel(12, 42, 346, 258)
Panel(372, 57, 273, 238, "Pricing Summary")
Panel(12, 307, 633, 264, "Watched Items")
Panel(12, 575, 633, 62)
Panel(12, 641, 633, 63)
Panel(662, 42, 356, 662)

-- Inset price-entry desk: distinguish interactive pricing controls from
-- the search results above, without covering search rows or changing inputs.
-- All decorations are below the controls and Ledger-only.
local priceDesk = main:CreateTexture(nil, "ARTWORK", nil, -7)
priceDesk:SetPoint("TOPLEFT", main, "TOPLEFT", 23, -194)
priceDesk:SetSize(327, 95)
priceDesk:SetColorTexture(0.17, 0.10, 0.055, 0.22)
priceDesk:Hide()
artwork[#artwork + 1] = priceDesk

local priceRule = main:CreateTexture(nil, "ARTWORK", nil, -6)
priceRule:SetPoint("TOPLEFT", main, "TOPLEFT", 27, -190)
priceRule:SetSize(319, 1)
priceRule:SetColorTexture(0.88, 0.66, 0.32, 0.45)
priceRule:Hide()
artwork[#artwork + 1] = priceRule

-- Small antique tool marks rather than another heavy gold frame.
for _, px in ipairs({27, 342}) do
    local stud = main:CreateTexture(nil, "ARTWORK", nil, -5)
    stud:SetPoint("TOPLEFT", main, "TOPLEFT", px, -189)
    stud:SetSize(3, 3)
    stud:SetColorTexture(0.76, 0.51, 0.22, 0.68)
    stud:Hide()
    artwork[#artwork + 1] = stud
end

-- Matching carved gilt trim throughout the Ledger; heavier tooling belongs
-- to the outer binding, thinner engraved metal around each inset page.
OrnateBorder(0, 0, 1030, 716, true)
OrnateBorder(12, 42, 346, 258, false)
OrnateBorder(372, 57, 273, 238, false)
OrnateBorder(12, 307, 633, 264, false)
OrnateBorder(12, 575, 633, 62, false)
OrnateBorder(12, 641, 633, 63, false)
OrnateBorder(662, 42, 356, 662, false)

-- Parchment textures sit above the solid dark panel fills, not over controls.
-- They are intentionally tinted and translucent so WoW's golden text stays clear.
Art(20, 50, 330, 242, "parchment_panel", 0.56, {0.61,0.52,0.42})
-- Summary uses blank parchment with rules aligned precisely to each text baseline.
Art(380, 65, 257, 220, "parchment_panel", 0.53, {0.59,0.51,0.41})
Art(20, 315, 617, 246, "ledger_ruled_page", 0.44, {0.58,0.49,0.39})
-- A quieter inset page replaces the harsh, pixelated torn strip at Spend Limit.
Art(20, 581, 617, 50, "parchment_panel", 0.31, {0.52,0.45,0.36})
Art(20, 647, 617, 50, "parchment_panel", 0.25, {0.47,0.41,0.34})
-- Graph card textures are now controlled by Prices.lua within the graph frame.
-- Torn side edges and flourishes lend a physical ledger quality.
Art(18, 322, 20, 237, "torn_edge_left", 0.42, {0.69,0.56,0.42})
Art(619, 322, 18, 237, "torn_edge_right", 0.42, {0.69,0.56,0.42})
Art(20, 531, 615, 28, "gold_divider", 0.10, {0.64,0.53,0.41})
-- Removed the floating gold-corner artwork that was not attached to a panel.


-- A narrow aged fold along the left edge gives the watch page a bound-book
-- spine, without creating an opaque band over item icons or descriptions.
local foldShade = main:CreateTexture(nil, "ARTWORK", nil, -7)
foldShade:SetPoint("TOPLEFT", main, "TOPLEFT", 33, -343)
foldShade:SetSize(11, 211)
foldShade:SetColorTexture(0.17, 0.09, 0.052, 0.12)
foldShade:Hide()
artwork[#artwork + 1] = foldShade

-- Ledger ruling and the red ink accounting margin, kept faint so that
-- printed item text and the green scan progress bars stay legible.
local margin = main:CreateTexture(nil, "ARTWORK", nil, -7)
margin:SetPoint("TOPLEFT", main, "TOPLEFT", 58, -350)
margin:SetSize(1, 204)
margin:SetColorTexture(0.40, 0.19, 0.14, 0.23)
margin:Hide()
artwork[#artwork + 1] = margin
for i = 1, 8 do
    local rule = main:CreateTexture(nil, "ARTWORK", nil, -7)
    rule:SetPoint("TOPLEFT", main, "TOPLEFT", 35, -(365 + i * 22))
    rule:SetSize(579, 1)
    rule:SetColorTexture(0.31, 0.23, 0.16, 0.08)
    rule:Hide()
    artwork[#artwork + 1] = rule
end

-- The target artwork has fine gilded inset separators rather than thick orange blocks.
Solid(16, 307, 625, 1, {0.56, 0.38, 0.20, 0.72}, "BORDER", 4)
Solid(16, 575, 625, 1, {0.56, 0.38, 0.20, 0.72}, "BORDER", 4)

local function Text(x, y, size, color)
    local t = main:CreateFontString(nil, "OVERLAY", size or "GameFontHighlight")
    paint[#paint+1] = t
    t:SetPoint("TOPLEFT", main, "TOPLEFT", x, -y)
    t:SetWidth(244)
    t:SetJustifyH("LEFT")
    if color then t:SetTextColor(unpack(color)) end
    return t
end

-- Ruled lines are anchored to the writing baselines (not a scaled
-- background texture), so values appear written directly on the paper.
-- Each row starts 24px below the previous one; the rule sits just below
-- the text, never through the center of the glyphs.
local summaryRowYs = {98, 122, 146, 170, 194, 218}
for _, topY in ipairs(summaryRowYs) do
    -- Draw OVER the parchment (rather than below it): the textured page
    -- covers ARTWORK rules, which is why 1.49 looked blank in game.
    -- The rule is one pixel below each live FontString's visual baseline.
    local line = main:CreateTexture(nil, "OVERLAY", nil, -7)
    line:SetPoint("TOPLEFT", main, "TOPLEFT", 391, -(topY + 16))
    line:SetSize(236, 1)
    line:SetColorTexture(0.28, 0.14, 0.07, 0.78)
    line:Hide()
    artwork[#artwork + 1] = line
end
local title = Text(393, summaryRowYs[1], "GameFontHighlight")
title:SetText("Select a watched item")
local available = Text(393, summaryRowYs[2], "GameFontHighlight")
local market = Text(393, summaryRowYs[3], "GameFontHighlight")
local last = Text(393, summaryRowYs[4], "GameFontHighlight")
local vendor = Text(393, summaryRowYs[5], "GameFontHighlight")
local maximum = Text(393, summaryRowYs[6], "GameFontHighlight")
local help = Text(393, 254, "GameFontHighlightSmall", {0.78,0.70,0.51})
help:SetText("Prices shown per item · saved AH scans")
-- Softer cream reads more like ink on aged paper than stark white.
for _, value in ipairs({title, available, market, last, vendor, maximum}) do
    value:SetTextColor(0.97, 0.90, 0.76)
end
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
for _, row in ipairs(ui.watchRows or {}) do Capture(row); Capture(row.info); Capture(row.name); Capture(row.age) end
for _, obj in ipairs({ui.manualBtn, ui.goBtn, ui.resetBtn}) do Capture(obj) end
local originalBrowseHint = ui.browseHint and ui.browseHint:GetText()
Capture(ui.browseHint)
 

-- Old narrow-window headings and spend controls are anchored into the
-- watch-list area. Reposition them only for the Ledger theme.
local labels = {}
for _, region in ipairs({ main:GetRegions() }) do
    if region:GetObjectType() == "FontString" then
        local value = region:GetText()
        if value == "Watch list:" then
            labels.watch = region
        elseif value == "Spend limit:" then
            labels.spend = region
            Capture(region)
        end
    end
end
labels.spent = ui.spendLabel
local spendEntry = ui.spendInput
Capture(labels.spent)
Capture(spendEntry)
Capture(ui.autoBox)


local function Restore(obj)
    local s = saved[obj]
    if not s then return end
    obj:SetSize(s.width,s.height)
    obj:ClearAllPoints()
    for _, a in ipairs(s.anchors) do
        obj:SetPoint(a[1],a[2],a[3],a[4],a[5])
    end
end

-- A slim green progress indicator per watched row. It advances when a
-- completed AH search is observed (not while buying or while throttled).
-- Rechecking the item restarts the visual fill, even if the prior bar is full.
local bars = {}
for _, row in ipairs(ui.watchRows or {}) do
    -- A translucent ink-wash strip separates entries without covering text.
    local entry = row:CreateTexture(nil, "ARTWORK", nil, -7)
    entry:SetPoint("TOPLEFT", row, "TOPLEFT", 28, -1)
    entry:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -34, 1)
    entry:SetColorTexture(0.20, 0.14, 0.085, 0.13)
    entry:Hide()
    local bg = row:CreateTexture(nil,"ARTWORK")
    bg:SetColorTexture(0.04,0.13,0.06,0.95)
    bg:SetPoint("BOTTOMLEFT",row,"BOTTOMLEFT",33,1)
    bg:SetSize(440,3)
    bg:Hide()
    local fill = row:CreateTexture(nil,"OVERLAY")
    fill:SetColorTexture(0.18,0.90,0.33,1)
    fill:SetPoint("LEFT",bg,"LEFT",0,0)
    fill:SetSize(1,3)
    fill:Hide()
    bars[row] = {bg=bg,fill=fill,entry=entry,stamp=nil,started=nil}
end

local function SetLayout(on)
    for obj in pairs(saved) do Restore(obj) end
    if ui.browseHint then
        if on then
            ui.browseHint:ClearAllPoints()
            ui.browseHint:SetPoint("TOPLEFT", main, "TOPLEFT", 34, -110)
            ui.browseHint:SetWidth(296)
            ui.browseHint:SetJustifyH("CENTER")
            ui.browseHint:SetText("Search above, then select an item.\nSet your maximum price below\nand add it to your watch list.")
            ui.browseHint:SetTextColor(0.96, 0.88, 0.70)
        else
            ui.browseHint:SetText(originalBrowseHint or "")
        end
    end
    if on then
        for i, row in ipairs(ui.watchRows or {}) do
            row:SetSize(598, 32)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT",main,"TOPLEFT",20,-342-(i-1)*32)
            row.name:SetWidth(300)
            row.name:ClearAllPoints()
            row.name:SetPoint("TOPLEFT",row,"TOPLEFT",33,-2)
            row.info:SetWidth(475)
            row.info:ClearAllPoints()
            row.info:SetPoint("TOPLEFT",row,"TOPLEFT",33,-16)
            row.age:SetWidth(94)
            row.age:ClearAllPoints()
            row.age:SetPoint("TOPRIGHT",row,"TOPRIGHT",-60,-3)
        end
        if ui.manualBtn then
            ui.manualBtn:SetWidth(288)
            ui.manualBtn:ClearAllPoints()
            ui.manualBtn:SetPoint("BOTTOMLEFT",main,"BOTTOMLEFT",24,40)
        end
        if ui.goBtn then
            ui.goBtn:SetSize(292,30)
            ui.goBtn:ClearAllPoints()
            ui.goBtn:SetPoint("BOTTOMLEFT",main,"BOTTOMLEFT",330,38)
        end
        if labels.spend then
            labels.spend:SetWidth(116)
            labels.spend:SetWordWrap(false)
            labels.spend:ClearAllPoints()
            labels.spend:SetPoint("TOPLEFT",main,"TOPLEFT",22,-583)
        end
        if labels.spent then
            labels.spent:ClearAllPoints()
            labels.spent:SetPoint("TOPLEFT",main,"TOPLEFT",22,-621)
        end
        if spendEntry then
            spendEntry:ClearAllPoints()
            spendEntry:SetPoint("TOPLEFT",main,"TOPLEFT",22,-600)
        end
        if ui.autoBox then
            ui.autoBox:ClearAllPoints()
            ui.autoBox:SetPoint("TOPLEFT",main,"TOPLEFT",525,-313)
        end
        if ui.resetBtn then
            ui.resetBtn:ClearAllPoints()
            ui.resetBtn:SetPoint("TOPLEFT",main,"TOPLEFT",530,-598)
        end
    end
    if labels.watch then labels.watch:SetShown(not on) end
    design:SetShown(on)
    for _, obj in ipairs(paint) do obj:SetShown(on) end
    for _, obj in ipairs(artwork) do obj:SetShown(on) end
    for row, bar in pairs(bars) do
        bar.bg:SetShown(on and row:IsShown())
        bar.entry:SetShown(on and row:IsShown())
        bar.fill:SetShown(on and row:IsShown() and bar.stamp ~= nil)
    end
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
    if not design:IsShown() then return end
    -- React immediately to new completed searches, then fill over 0.65s.
    for row, bar in pairs(bars) do
        local stamp = row.ahwScanAt
        local active = row:IsShown() and row.index ~= nil
        bar.bg:SetShown(active)
        bar.entry:SetShown(active)
        if not active or row.index ~= bar.itemID then
            bar.stamp = nil
            bar.started = nil
            bar.itemID = active and row.index or nil
        end
        if active and stamp and stamp ~= bar.stamp then
            bar.stamp = stamp
            bar.started = GetTime()
        elseif active and not stamp then
            bar.stamp = nil
            bar.started = nil
        end
        if active and bar.started then
            local fraction = math.min(1, math.max(0, (GetTime()-bar.started)/0.65))
            bar.fill:SetWidth(math.max(1,440*fraction))
            bar.fill:Show()
        else
            bar.fill:Hide()
        end
    end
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
