-- Free Bars - key binding mode (1.5): /fb kb, or "Key bindings" in the options.
-- Hover a button and press a key (with Shift / Ctrl / Alt if you like), or a mouse button (middle, 4, 5) or the
-- wheel: the key is bound to that button. Escape clears the button's keys. "Done" saves (character bindings when the
-- character has its own set, account otherwise), "Cancel" puts everything back as it was.
-- A button of bars 1-5 (and 7-9 when the game has those lines) gets the game's own binding line (ACTIONBUTTON3...),
-- so it also shows in the game's Key Bindings window; the others get their own line (CLICK FreeBarsBarNButtonM).
-- Nothing here is secure: the frame that catches the key is ours and only exists out of combat.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0", true)
local C = UI and UI.C or { accent = { 1, 0.54, 0.24, 1 }, text = { 0.93, 0.94, 0.96, 1 }, muted = { 0.5, 0.52, 0.56, 1 },
                         bg = { 0.07, 0.074, 0.085, 0.97 }, control = { 0.145, 0.151, 0.17, 1 } }

local IGNORED = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true, UNKNOWN = true,
                  LMETA = true, RMETA = true }
local MOUSE = { MiddleButton = "BUTTON3", Button4 = "BUTTON4", Button5 = "BUTTON5" }

-- pure: the binding string of a key press ("ALT-CTRL-SHIFT-Q"); nil = a modifier alone, or a key we leave alone
function ns.KeyName(key, alt, ctrl, shift)
    if not key or IGNORED[key] then return nil end
    key = MOUSE[key] or key
    if key == "LeftButton" or key == "RightButton" then return nil end
    return (alt and "ALT-" or "") .. (ctrl and "CTRL-" or "") .. (shift and "SHIFT-" or "") .. key
end

-- pure: the binding line of button b of bar i (bind = the bar's game line prefix, nil = our CLICK line)
function ns.BindCommand(i, b, bind)
    if bind then return bind .. b end
    return "CLICK FreeBarsBar" .. i .. "Button" .. b .. ":LeftButton"
end

-- pure: a short label for keys shown on the overlay ("SHIFT-Q, BUTTON4" -> "sQ, M4")
-- Same order as the library's ShortKey table (LibActionButton, SHORT_KEYS): the NUMPAD names before "NUMPAD",
-- so NUMPADDECIMAL reads "N." and not "N" followed by "DECIMAL" (audit 1.7.x: META and NUMPAD were shown in full)
local SHORT = {
    { "ALT%-", "a" }, { "CTRL%-", "c" }, { "SHIFT%-", "s" }, { "META%-", "m" },
    { "MOUSEWHEELUP", "WU" }, { "MOUSEWHEELDOWN", "WD" }, { "BUTTON(%d)", "M%1" },
    { "NUMPADDECIMAL", "N." }, { "NUMPADDIVIDE", "N/" }, { "NUMPADMULTIPLY", "N*" },
    { "NUMPADMINUS", "N-" }, { "NUMPADPLUS", "N+" }, { "NUMPAD", "N" },
}
function ns.ShortKeys(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local s = k
        for _, r in ipairs(SHORT) do s = s:gsub(r[1], r[2]) end
        out[#out + 1] = s
    end
    return table.concat(out, ", ")
end

local active, current, changed = false, nil, false
local binder, panel

local function Command(btn)
    local i, b = btn.fbBar, btn.id or btn:GetID()
    if not b or b == 0 then b = tonumber((btn:GetName() or ""):match("Button(%d+)$")) end
    local def = ns.BARS and ns.BARS[i]
    return ns.BindCommand(i, b, def and def.bind)
end

local function Keys(cmd)
    local t = {}
    for _, k in ipairs({ GetBindingKey(cmd) }) do t[#t + 1] = k end
    return t
end

local function ShowKeys()
    if not current then return end
    local keys = Keys(Command(current))
    binder.keys:SetText(#keys > 0 and ns.ShortKeys(keys) or "")
    if GameTooltip then
        GameTooltip:SetOwner(binder, "ANCHOR_TOP")
        GameTooltip:AddLine("Bar " .. current.fbBar .. " · button " .. (current.id or "?"), 1, 0.54, 0.24)
        GameTooltip:AddLine(#keys > 0 and ("Keys: " .. table.concat(keys, ", ")) or "No key", 1, 1, 1)
        GameTooltip:AddLine("Press a key to add it · Esc = clear", 0.6, 0.6, 0.65)
        GameTooltip:Show()
    end
end

local function Bind(key)
    if not current or InCombatLockdown() then return end
    local cmd = Command(current)
    if key == "ESCAPE" then
        for _, k in ipairs(Keys(cmd)) do SetBinding(k, nil) end
    else
        SetBinding(key, cmd)
    end
    changed = true
    if ns.UpdateBindings then ns.UpdateBindings() end
    ShowKeys()
end

local function Build()
    binder = CreateFrame("Button", "FreeBarsKeyBinder", UIParent)
    binder:SetFrameStrata("DIALOG")
    binder:EnableMouse(true); binder:EnableKeyboard(true); binder:EnableMouseWheel(true)
    binder:RegisterForClicks("AnyUp")
    local fill = binder:CreateTexture(nil, "OVERLAY"); fill:SetAllPoints(); fill:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.35)
    binder.keys = binder:CreateFontString(nil, "OVERLAY")
    if UI then UI.SetFont(binder.keys, 11, "OUTLINE") else binder.keys:SetFontObject(GameFontHighlightSmall) end
    binder.keys:SetPoint("CENTER")
    binder:SetScript("OnKeyDown", function(_, key)
        local k = key == "ESCAPE" and "ESCAPE" or ns.KeyName(key, IsAltKeyDown(), IsControlKeyDown(), IsShiftKeyDown())
        if k then Bind(k) end
    end)
    binder:SetScript("OnMouseDown", function(_, button)
        local k = ns.KeyName(button, IsAltKeyDown(), IsControlKeyDown(), IsShiftKeyDown())
        if k then Bind(k) end
    end)
    binder:SetScript("OnMouseWheel", function(_, d)
        Bind(ns.KeyName(d > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN", IsAltKeyDown(), IsControlKeyDown(), IsShiftKeyDown()))
    end)
    binder:SetScript("OnLeave", function(self)
        self:Hide(); current = nil
        if GameTooltip then GameTooltip:Hide() end
    end)
    binder:Hide()

    -- the little panel at the top of the screen
    panel = CreateFrame("Frame", "FreeBarsKeyBindPanel", UIParent)
    panel:SetSize(460, 74); panel:SetPoint("TOP", 0, -90); panel:SetFrameStrata("DIALOG")
    panel:EnableMouse(true); panel:SetMovable(true); panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving); panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    local bg = panel:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(C.bg[1], C.bg[2], C.bg[3], 0.97)
    local top = panel:CreateTexture(nil, "BORDER"); top:SetHeight(2); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT")
    top:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
    local t = panel:CreateFontString(nil, "OVERLAY"); if UI then UI.SetFont(t, 14) end
    t:SetPoint("TOPLEFT", 12, -10); t:SetText("Free Bars · key bindings"); t:SetTextColor(C.text[1], C.text[2], C.text[3])
    local h = panel:CreateFontString(nil, "OVERLAY"); if UI then UI.SetFont(h, 11) end
    h:SetPoint("TOPLEFT", 12, -32); h:SetWidth(300); h:SetJustifyH("LEFT")
    h:SetText("Hover a button, press a key. Esc clears the button."); h:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
    local function Btn(text, primary, x, fn)
        local b = CreateFrame("Button", nil, panel); b:SetSize(76, 26); b:SetPoint("BOTTOMRIGHT", x, 10)
        local bb = b:CreateTexture(nil, "BACKGROUND"); bb:SetAllPoints()
        local c = primary and C.accent or C.control
        bb:SetColorTexture(c[1], c[2], c[3], 1)
        local l = b:CreateFontString(nil, "OVERLAY"); if UI then UI.SetFont(l, 13) end
        l:SetPoint("CENTER"); l:SetText(text)
        if primary then l:SetTextColor(0.1, 0.05, 0.02) else l:SetTextColor(C.text[1], C.text[2], C.text[3]) end
        b:SetScript("OnClick", fn)
        return b
    end
    Btn("Done", true, -10, function() ns.KeyBindMode(false, true) end)
    Btn("Cancel", false, -92, function() ns.KeyBindMode(false, false) end)
    panel:Hide()
end

local hooked = {}
local function OnEnter(btn)
    if not active or InCombatLockdown() or not btn:IsVisible() then return end
    current = btn
    binder:ClearAllPoints(); binder:SetAllPoints(btn)
    binder:Show()
    ShowKeys()
end
local function HookButtons()
    for _, h in pairs(ns.bars or {}) do
        for _, btn in ipairs(h.buttons or {}) do
            if not hooked[btn] then hooked[btn] = true; btn:HookScript("OnEnter", OnEnter) end
        end
    end
end

-- on = true/false; save = keep the changes (false = put the bindings back as they were)
function ns.KeyBindMode(on, save)
    if on == nil then on = not active end
    if on and InCombatLockdown() then ns.Print("not during a fight.") return end
    if not binder then Build() end
    if on then
        if ns.conflict then ns.Print("paused: " .. ns.conflict .. " draws the action bars.") return end
        HookButtons()
        active, changed = true, false
        panel:Show()
        -- empty buttons must be visible to be hovered
        ns.keyBindGrid = true
        if ns.UpdateAll then ns.UpdateAll() end
        ns.Print("key binding mode: hover a button and press a key.")
    else
        active = false; current = nil
        binder:Hide(); panel:Hide()
        if GameTooltip then GameTooltip:Hide() end
        ns.keyBindGrid = nil
        if changed then
            local set = GetCurrentBindingSet and GetCurrentBindingSet() or 1
            if save then
                if SaveBindings then SaveBindings(set) end
                ns.Print("key bindings saved.")
            else
                if LoadBindings then LoadBindings(set) end
                ns.Print("key bindings put back.")
            end
        end
        if ns.UpdateAll and not InCombatLockdown() then ns.UpdateAll() end
        if ns.UpdateBindings then ns.UpdateBindings() end
    end
end
function ns.IsKeyBindMode() return active end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:SetScript("OnEvent", function() if active then ns.KeyBindMode(false, true) end end)
