-- Free Bars - options window (/fb)

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local scope = "global"          -- "global" or bar number
local needReload = false

local cards = { { title = "General", state = function() return ns.conflict and "Paused" or "Fonts, style" end,
                  selected = function() return scope == "global" end, onClick = function() scope = "global" end } }
for i = 1, ns.NUM do
    cards[#cards + 1] = {
        title = "Bar " .. i,
        state = function()
            local c = ns.Bar(i); if not c then return "" end
            if not c.enable then return "Off" end
            return c.layout == "ARC" and (c.buttons .. " · arc") or (c.buttons .. " buttons")
        end,
        on = function() local c = ns.Bar(i); return c and c.enable end,
        selected = function() return scope == i end,
        onClick = function() scope = i end,
    }
end

local kit = UI:New({ name = "FreeBarsOptions", title = "Free Bars", sub = "Action bars", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 1000, h = 680, row = 36,
                     cards = cards,
                     -- 1.6: side list under the cards (LibFreeUI 6); was tabs Layout / Look / General / Profiles
                     nav = {
                         { "Bar", { { "size", "Size and layout" }, { "grid", "Grid and arc" }, { "look", "Look" }, { "texts", "Texts and visibility" } } },
                         { "General", { { "general", "Game bars and style" }, { "font", "Font" }, { "keys", "Keys and paging" } } },
                         { false, { { "profiles", "Profiles" } } },
                     },
                     navShown = function(key)
                         local bar = key == "size" or key == "grid" or key == "look" or key == "texts"
                         if scope == "global" then return not bar end
                         return bar
                     end,
                     crumb = function() return scope == "global" and "General" or ("Bar " .. scope) end,
                     subFn = function()
                         if ns.conflict then return "  ·  |cffff6b61paused: " .. ns.conflict .. " draws the bars|r" end
                         return "  ·  Profile: " .. ((ns.profiles and ns.profiles:Current()) or "Default")
                     end })

local function Bar() return type(scope) == "number" and ns.Bar(scope) end
local function BGet(k) return function() local c = Bar(); return c and c[k] end end
-- a slider drag fires once per step: apply the bar once per frame (the value is stored at once)
local queued = {}
local function QueueBar(i)
    if queued[i] then return end
    queued[i] = true
    C_Timer.After(0, function() queued[i] = nil; ns.UpdateBar(i) end)
end
local function BSet(k) return function(v) local c = Bar(); if c then c[k] = v; QueueBar(scope); kit:Refresh() end end end
local function GGet(k) return function() local g = ns.Global(); return g and g[k] end end
local function GSet(k, reload) return function(v)
    local g = ns.Global(); if not g then return end
    g[k] = v
    if reload then needReload = true end
    ns.UpdateAll(); kit:Refresh()
end end
local function Pct(get) return function() return math.floor((get() or 0) * 100 + 0.5) end end
local function FromPct(set) return function(v) set(v / 100) end end

-- fonts: the saved value is a LibFreeMedia key ("ARIALN") or, in older settings, a file path ("Fonts\\ARIALN.TTF");
-- the list shows the font really in use (Arial Narrow when the saved one is not on this computer)
local function FontKey()
    local v = (ns.Global() or {}).font
    local LFM = LibStub("LibFreeMedia-1.0", true)
    if LFM and type(v) == "string" then
        local norm = ns.FontFile(v):gsub("/", "\\"):lower()
        for _, f in ipairs(LFM:ListFonts()) do
            if f.key == v or (f.path and f.path:gsub("/", "\\"):lower() == norm) then return f.key end
        end
    end
    return v
end

local function Build()
    local pages, footer = kit:Build()
    local PAD = kit.PAD

    -- ------------------------------------------------ Bar: size and layout
    local c = kit:Column(pages.size)
    c:Section("Bar")
    c:Status(nil, function() return type(scope) == "number" and ("|cffff9a4d" .. ns.BARS[scope].label .. "|r: " .. ns.BARS[scope].hint .. ".") or "" end)
    c:Switch("Enabled", BGet("enable"), BSet("enable"))
    c:Section("Size")
    c:Slider("Buttons", BGet("buttons"), BSet("buttons"), { lo = 1, hi = 12, step = 1, min = 1, max = 12 })
    c:Slider("Button size", BGet("size"), BSet("size"), { lo = 16, hi = 80, step = 1, min = 8 })
    c:Slider("Button height", BGet("height"), BSet("height"), { lo = 0, hi = 80, step = 1, min = 0 })
    c:Slider("Spacing", BGet("spacing"), BSet("spacing"), { lo = -1, hi = 20, step = 1 })
    c:Slider("Scale", BGet("scale"), BSet("scale"), { lo = 0.5, hi = 2, step = 0.05, min = 0.2 })
    c:Hint("Button height 0 = square buttons. Scale also grows the texts.")
    c:Section("Layout")
    c:Choice("Layout", { { "GRID", "Grid" }, { "ARC", "Arc of a circle" } }, BGet("layout"), BSet("layout"))

    c = kit:Column(pages.grid)
    c:Section("Grid")
    c:Slider("Buttons per row", BGet("perRow"), BSet("perRow"), { lo = 1, hi = 12, step = 1, min = 1, max = 12 })
    c:Choice("First button", { { "TOPLEFT", "Top left" }, { "TOPRIGHT", "Top right" }, { "BOTTOMLEFT", "Bottom left" }, { "BOTTOMRIGHT", "Bottom right" } },
        BGet("point"), BSet("point"))
    c:Section("Arc of a circle")
    c:Slider("Radius", BGet("arcRadius"), BSet("arcRadius"), { lo = 20, hi = 600, step = 1, min = 10 })
    c:Slider("Arc size (%)", BGet("arcPercent"), BSet("arcPercent"), { lo = 5, hi = 100, step = 1, min = 1, max = 100 })
    c:Slider("Rotation (deg)", BGet("arcRotation"), BSet("arcRotation"), { lo = 0, hi = 359, step = 1 })
    c:Switch("Other direction", BGet("arcReverse"), BSet("arcReverse"))
    c:Hint("50% = half a circle, 100% = a full circle. Rotation is where the middle of the arc points: 90 = up (a rainbow), 270 = down (a smile), 0 = right, 180 = left.")

    -- ------------------------------------------------ Bar: look
    c = kit:Column(pages.look)
    c:Section("Opacity")
    c:Slider("Opacity (%)", Pct(BGet("alpha")), FromPct(BSet("alpha")), { lo = 0, hi = 100, step = 5, min = 0, max = 100 })
    c:Switch("Show on mouseover only", BGet("mouseover"), BSet("mouseover"))
    c:Slider("Faded opacity (%)", Pct(BGet("fadeAlpha")), FromPct(BSet("fadeAlpha")), { lo = 0, hi = 100, step = 5, min = 0, max = 100 })
    c:Section("Backdrop")
    c:Switch("Backdrop", BGet("backdrop"), BSet("backdrop"))
    c:Slider("Backdrop padding", BGet("backdropPad"), BSet("backdropPad"), { lo = 0, hi = 20, step = 1, min = 0 })
    c:Section("Empty buttons")
    c:Switch("Show empty buttons", BGet("showGrid"), BSet("showGrid"))
    -- background of the buttons that have no action (Flat style), with its opacity
    c:Color("Empty button colour", function() local b = Bar(); return b and b.emptyColor or { 0, 0, 0, 1 } end, function(col)
        local key = scope
        local bc = type(key) == "number" and ns.Bar(key); if not bc then return end
        -- the picker also calls this on cancel and on a close without change: write only a real change
        local old = bc.emptyColor or { 0, 0, 0, 1 }
        if old[1] == col[1] and old[2] == col[2] and old[3] == col[3] and old[4] == col[4] then return end
        bc.emptyColor = col
        ns.PaintEmptyBar(key); kit:Refresh()
    end, true)
    c:ButtonRow("All bars", { { "Copy colour to all bars", function()
        local b = Bar(); if not (b and b.emptyColor) then return end
        for k = 1, ns.NUM do
            local bc = ns.Bar(k)
            if bc then bc.emptyColor = { b.emptyColor[1], b.emptyColor[2], b.emptyColor[3], b.emptyColor[4] or 1 }; ns.PaintEmptyBar(k) end
        end
    end, false, 190 } })
    c:Hint("Shown behind buttons with no action (Flat style); the alpha makes them see-through.")

    c = kit:Column(pages.texts)
    c:Section("Texts")
    c:Switch("Key binding", BGet("hotkey"), BSet("hotkey"))
    c:Switch("Macro name", BGet("macro"), BSet("macro"))
    c:Switch("Stack count / charges", BGet("count"), BSet("count"))
    c:Section("Visibility")
    c:Input("Macro condition", function() return (Bar() and Bar().visibility) or "" end, function(t) BSet("visibility")(t or "") end)
    c:Hint("Applied when you press Enter. Examples: \"[combat] show; hide\"  ·  \"[@target,exists] show; hide\"  ·  \"[petbattle] hide; show\" (default).")

    -- ------------------------------------------------ General
    c = kit:Column(pages.general)
    c:Section("The game's bars")
    c:Switch("Hide the game's action bars", GGet("hideBlizzard"), GSet("hideBlizzard", true))
    c:Hint("Applies after a reload, both ways: turning it off does not bring the game's bars back before then (\"Reload to apply\" below). The pet and stance bars of the game stay.")
    c:Section("Buttons")
    c:Choice("Button style", { { "FLAT", "Flat" }, { "BLIZZARD", "Blizzard" } }, GGet("style"), GSet("style", true))
    c:Switch("Cast when the key goes down", GGet("keyDown"), GSet("keyDown"))
    c:Switch("Out of range in red", GGet("rangeColor"), GSet("rangeColor"))

    c = kit:Column(pages.font)
    c:Section("Font")
    c:Font("Font", FontKey, GSet("font"))
    c:Slider("Size", GGet("fontSize"), GSet("fontSize"), { lo = 6, hi = 24, step = 1, min = 4 })
    c:Outline("Outline", GGet("outline"), GSet("outline"))

    c = kit:Column(pages.keys)
    c:Section("Key bindings")
    local kb = c:ButtonRow("Bind mode", { { "Bind keys on the bars", function() if ns.KeyBindMode then ns.KeyBindMode(true) end end, true, 200 } })
    c:Hint("Or /fb kb: hover a button, press a key (Esc clears). Bars 1 to 5 (and 7 to 9) use the game's own lines, so the keys also show in the game's Key Bindings; bars 6 to 9 have their own lines under AddOns > Free Bars.")
    c:Section("Bar 1 paging (advanced)")
    c:Input("Paging", function() return (ns.Global() and ns.Global().paging) or ns.DefaultPaging() end,
        function(t) GSet("paging")((t and t ~= "") and t or nil) end)
    c:ButtonRow("Default", { { "Automatic", function() GSet("paging")(nil) end, false, 110 } })
    c:Hint("Which action page bar 1 shows: forms, stances, stealth, vehicles. Change it only if you know macro conditions; \"Automatic\" puts back the one made for your class.")

    -- ------------------------------------------------ Profiles
    local PM = function() return ns.profiles end
    c = kit:ProfilesPage(pages.profiles, { mgr = PM, title = "Free Bars" })
    c:Section("New profile")
    local nb = c:Input("Name", function() return "" end, function() end)
    local function nn() local t = (nb:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", ""); return t ~= "" and t or nil end
    c:ButtonRow("Create", {
        { "Empty", function() local n = nn(); if n and PM() then nb:SetText(""); nb:ClearFocus(); PM():Set(n); kit:Refresh() end end, false, 90 },
        { "Copy of this one", function() local n = nn(); if n and PM() then nb:SetText(""); nb:ClearFocus(); PM():Set(n, PM():Current()); kit:Refresh() end end, true, 150 } })
    c:Hint("Each character remembers its profile. \"Copy of this one\" starts the new profile from the current one.")
    c:Section("Presets")
    c:ButtonRow("Free UI", { { "Apply Free UI bars", function() ns.ApplyPreset("freeui"); kit:Refresh() end, false, 160 } })
    c:Hint("Bars, sizes, places and texts of the Free UI layout (same action pages as ElvUI, so your spells stay). Replaces the bars of this profile: make a new profile first to keep yours.")

    -- ------------------------------------------------ footer
    local reset
    reset = kit:Button(footer, "Reset bar", 110, false, function()
        if type(scope) ~= "number" then return end
        local now = GetTime and GetTime() or 0
        if reset.armed and now - reset.armed < 4 then
            reset.armed = nil; reset.label:SetText("Reset bar")
            ns.ResetBar(scope); ns.UpdateBar(scope); kit:Refresh()
        else
            reset.armed = now; reset.label:SetText("Click again")
        end
    end)
    reset:SetPoint("LEFT", PAD, 0)
    local reload = kit:Button(footer, "Reload to apply", 140, false, function() end)
    reload:SetPoint("LEFT", reset, "RIGHT", 8, 0)
    -- ReloadUI() is protected on WoW Forever: a secure macro button (/reload) sits over ours
    if not InCombatLockdown() then
        local sec = CreateFrame("Button", nil, reload, "SecureActionButtonTemplate")
        sec:SetAllPoints(reload); sec:SetFrameLevel(reload:GetFrameLevel() + 5)
        sec:SetAttribute("type", "macro"); sec:SetAttribute("macrotext", "/reload")
        sec:RegisterForClicks("AnyUp", "AnyDown")
    end
    local lock = kit:Button(footer, "Unlock", 120, true, function() ns.SetUnlocked(not ns.IsUnlocked()) end)
    lock:SetPoint("RIGHT", -PAD, 0)
    kit:OnRefresh(function()
        reset:SetShown(type(scope) == "number")
        reset.armed = nil; reset.label:SetText("Reset bar")
        reload:SetShown(needReload)
        lock.label:SetText(ns.IsUnlocked() and "Lock" or "Unlock")
        kb.label:SetText(ns.IsKeyBindMode and ns.IsKeyBindMode() and "Binding keys..." or "Bind keys on the bars")
    end)
end

local function DoBuild() if not kit.frame then Build() end end

ns.OnChanged = function() kit:Refresh() end
function ns.OpenBar(i)
    scope = i
    if not (kit.frame and kit.frame:IsShown()) then ns.ToggleConfig() end
    kit:Refresh()
end

kit:RegisterHub("FreeBars", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)

ns.ToggleConfig = function()
    if not ns.GetDB() then return end
    kit:Toggle("FreeBars", DoBuild)
end
