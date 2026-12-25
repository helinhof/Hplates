-- Hplates options: minimap button + settings window with a live preview.
-- The window has the look of the PullSim launcher: dark and lit from above, panels are wells pressed into it,
-- whatever can be clicked stands up from them, and your class colour is only an accent. The shapes are the
-- .tga files in media\, the font is Inter. Nothing here is created until the window is first opened.
local MDP = Hplates
local L = Hplates.L
local UI_FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local DIR = "Interface\\AddOns\\Hplates\\media\\"
-- Inter has Latin letters only here: these clients keep their own font
local OWN_FONT = { ruRU = true, koKR = true, zhCN = true, zhTW = true }
local useInter = not OWN_FONT[GetLocale()]

local TEXT  = { 1, 1, 1 }
local DIM   = { 0.74, 0.75, 0.79 }
local FAINT = { 0.55, 0.56, 0.61 }

local PAD, OUT = 22, 10            -- window edge to content; how far wells reach out beside it
local CW       = 500               -- content width
local WIDE     = CW + OUT * 2      -- wells and tab bar
local PANEL_W  = CW + PAD * 2
local GAP      = 10                -- between wells
local COLW     = (WIDE - GAP) / 2  -- one of two columns of wells
local TITLE_H, PREVIEW_H, PREVIEW_SCALE, TAB_H, FOOT_H = 38, 170, 1.5, 30, 28
local PAGE_Y   = TITLE_H + PREVIEW_H + GAP + TAB_H + GAP

local BUILTIN_TEXTURES = {
    { "Hplates Smooth", "Interface\\AddOns\\Hplates\\bar" },
    { "Blizzard",       "Interface\\TargetingFrame\\UI-StatusBar" },
    { "Blizzard Raid",  "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
    { "Skills Bar",     "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
    { "Bar Fill",       "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill" },
    { "Flat",           "Interface\\Buttons\\WHITE8X8" },
}

local textures = {}
local function BuildTextureList()
    wipe(textures)
    local seen = {}
    for _, t in ipairs(BUILTIN_TEXTURES) do
        textures[#textures + 1] = t
        seen[t[2]] = true
    end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        for _, name in ipairs(LSM:List("statusbar")) do
            local path = LSM:Fetch("statusbar", name, true)
            if path and not seen[path] then
                textures[#textures + 1] = { name, path }
                seen[path] = true
            end
        end
    end
end

------------------------------------------------------------------------
-- Look
------------------------------------------------------------------------
-- class colours as PullSim softens them
local ACCENTS = {
    WARRIOR = { 0.773, 0.616, 0.447 }, PALADIN = { 0.945, 0.561, 0.725 }, HUNTER  = { 0.678, 0.827, 0.478 },
    ROGUE   = { 0.914, 0.878, 0.376 }, PRIEST  = { 0.859, 0.859, 0.859 }, DEATHKNIGHT = { 0.706, 0.235, 0.278 },
    SHAMAN  = { 0.165, 0.451, 0.800 }, MAGE    = { 0.443, 0.796, 0.929 }, WARLOCK = { 0.580, 0.514, 0.773 },
    DRUID   = { 0.949, 0.529, 0.251 },
}
local accent = ACCENTS.PRIEST      -- set when the window is created

local panel, mock, UpdatePickers
local swatches, checks, sliders = {}, {}, {}

local function SetUIFont(fs, size, bold)
    if useInter then fs:SetFont(DIR .. (bold and "Inter-Bold.ttf" or "Inter-Medium.ttf"), size) end
    if not useInter or not fs:GetFont() then fs:SetFont(UI_FONT, size) end
end

local function Text(parent, text, size, color, bold)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    SetUIFont(fs, size, bold)
    fs:SetTextColor(unpack(color or TEXT))
    fs:SetText(text or "")
    return fs
end

local function BarBackdrop(frame, a)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture(0, 0, 0, a or 0.85)
    bg:SetPoint("TOPLEFT", -1, 1); bg:SetPoint("BOTTOMRIGHT", 1, -1)
    return bg
end

-- nine-slice: texture size and corner in pixels (two per unit), how far the shadow reaches out in units
local KIT = {
    key = { 64, 22, 4 }, down = { 64, 22, 4 }, on = { 64, 22, 4 }, ring = { 64, 22, 4 }, well = { 64, 26, 4 },
    window = { 128, 46, 10 }, list = { 128, 46, 10 },
    soft = { 32, 12, 0 }, groove = { 32, 10, 2 }, fill = { 32, 6, 0 },
}
local Skin = {}
Skin.__index = Skin
function Skin:Set(name)
    if self.name == name then return end
    self.name = name
    for i = 1, 9 do self[i]:SetTexture(DIR .. name .. ".tga") end
end
function Skin:Color(r, g, b, a)
    for i = 1, 9 do self[i]:SetVertexColor(r, g, b, a or 1) end
end

-- draws a shape on frame, around rect (default: the frame itself)
local function NewSkin(frame, name, layer, rect)
    local k = KIT[name]
    local c, pad, m = k[2] / 2, k[3], k[2] / k[1]
    rect = rect or frame
    local s = setmetatable({}, Skin)
    for i = 1, 9 do
        local t = frame:CreateTexture(nil, layer or "BACKGROUND")
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        t:SetTexCoord(col == 0 and 0 or col == 1 and m or 1 - m, col == 0 and m or col == 1 and 1 - m or 1,
                      row == 0 and 0 or row == 1 and m or 1 - m, row == 0 and m or row == 1 and 1 - m or 1)
        s[i] = t
    end
    local function corner(i, point, x, y)
        s[i]:SetWidth(c); s[i]:SetHeight(c)
        s[i]:SetPoint(point, rect, point, x, y)
    end
    corner(1, "TOPLEFT", -pad, pad);     corner(3, "TOPRIGHT", pad, pad)
    corner(7, "BOTTOMLEFT", -pad, -pad); corner(9, "BOTTOMRIGHT", pad, -pad)
    local function between(i, a, pa, b, pb)
        s[i]:SetPoint("TOPLEFT", s[a], pa)
        s[i]:SetPoint("BOTTOMRIGHT", s[b], pb)
    end
    between(2, 1, "TOPRIGHT", 3, "BOTTOMLEFT")
    between(4, 1, "BOTTOMLEFT", 7, "TOPRIGHT")
    between(5, 1, "BOTTOMRIGHT", 9, "TOPLEFT")
    between(6, 3, "BOTTOMLEFT", 9, "TOPRIGHT")
    between(8, 7, "TOPRIGHT", 9, "BOTTOMLEFT")
    s:Set(name)
    return s
end

local function Bright(c, k)
    return math.min(1, c[1] * k), math.min(1, c[2] * k), math.min(1, c[3] * k)
end

-- tiny animations: a new tween with the same key replaces the running one
local tweens, tweenFrame = {}, CreateFrame("Frame")
tweenFrame:Hide()
tweenFrame:SetScript("OnUpdate", function(self, elapsed)
    for key, tw in pairs(tweens) do
        tw.t = tw.t + elapsed
        local p = math.min(1, tw.t / tw.dur)
        if p >= 1 then tweens[key] = nil end
        tw.set(tw.from + (tw.to - tw.from) * (1 - (1 - p) ^ 3))
    end
    if not next(tweens) then self:Hide() end
end)
local function Tween(key, dur, from, to, set)
    tweens[key] = { t = 0, dur = dur, from = from, to = to, set = set }
    set(from)
    tweenFrame:Show()
end

------------------------------------------------------------------------
-- Animated preview plate
------------------------------------------------------------------------
local MOCK_DEBUFFS = {
    { "Interface\\Icons\\Spell_Shadow_AbominationExplosion", 18, 0 },
    { "Interface\\Icons\\Spell_Shadow_UnstableAffliction_3", 15, 0 },
    { "Interface\\Icons\\Spell_Shadow_CurseOfSargeras",      24, 0 },
    { "Interface\\Icons\\Spell_Shadow_ShadowWordPain",       12, 3 },
}
local RED = { 1, 0, 0 }

local function MockFS(parent)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    MDP.SF(fs, 9)
    return fs
end

local function CreateMock(box)
    mock = CreateFrame("Frame", nil, box)
    mock:SetScale(PREVIEW_SCALE)
    mock:SetWidth(WIDE / PREVIEW_SCALE)
    mock:SetHeight(PREVIEW_H / PREVIEW_SCALE)
    mock:SetPoint("CENTER", box, "CENTER", 0, 0)

    local hp = CreateFrame("StatusBar", nil, mock)
    hp:SetMinMaxValues(0, 100)
    BarBackdrop(hp)
    hp.name = MockFS(hp)
    hp.name:SetPoint("LEFT", 2, 0)
    hp.name:SetJustifyH("LEFT"); hp.name:SetNonSpaceWrap(false)
    hp.pct = MockFS(hp)
    hp.pct:SetPoint("RIGHT", -2, 0)
    mock.hp = hp

    local cast = CreateFrame("StatusBar", nil, mock)
    cast:SetMinMaxValues(0, 1)
    cast:SetPoint("TOP", hp, "BOTTOM", 0, -1)
    BarBackdrop(cast)
    cast.text = MockFS(cast)
    cast.text:SetPoint("LEFT", 2, 0)
    cast.text:SetJustifyH("LEFT"); cast.text:SetNonSpaceWrap(false)
    cast.time = MockFS(cast)
    cast.time:SetPoint("RIGHT", -2, 0)
    mock.cast = cast

    local ci = CreateFrame("Frame", nil, mock)
    ci:SetPoint("TOPRIGHT", hp, "TOPLEFT", -3, 0)
    BarBackdrop(ci, 1)
    ci.tex = ci:CreateTexture(nil, "ARTWORK")
    ci.tex:SetAllPoints()
    ci.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    mock.ci = ci

    mock.icons = {}
    for i, d in ipairs(MOCK_DEBUFFS) do
        local f = CreateFrame("Frame", nil, mock)
        BarBackdrop(f, 1)
        f.tex = f:CreateTexture(nil, "ARTWORK")
        f.tex:SetAllPoints()
        f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        f.tex:SetTexture(d[1])
        f.time = MockFS(f)
        f.time:SetPoint("CENTER")
        f.count = MockFS(f)
        f.count:SetPoint("BOTTOMRIGHT", 1, 0)
        mock.icons[i] = f
    end

    local acc, t = 0, 0
    mock:SetScript("OnUpdate", function(self, el)
        acc = acc + el
        if acc < 0.03 then return end
        t = t + acc; acc = 0
        local db = MDP.db

        hp:SetValue(100 - (t * 3) % 90)
        hp.pct:SetText(string.format("%.1f%%", hp:GetValue()))
        local c
        if db.aggroOn and math.floor(t / 5) % 2 == 1 then c = db.aggroColor
        elseif db.customColors then c = db.hostileColor
        else c = RED end
        hp:SetStatusBarColor(c[1], c[2], c[3])

        -- cast cycle: kickable / interrupted / not kickable
        local k, ph, dur = math.floor(t / 3.6) % 3, t % 3.6, 2.4
        local show = true
        if k == 1 and ph >= 1.3 then
            if ph < 2.3 then
                c = db.interruptColor
                cast:SetValue(1)
                cast.text:SetText(INTERRUPTED or L["Interrupted"])
                cast.time:SetText("")
            else
                show = false
            end
        elseif ph < dur then
            c = (k == 2) and db.shieldColor or db.castColor
            cast:SetValue(ph / dur)
            cast.text:SetText(k == 2 and (GetSpellInfo(69057) or "Bone Spike Graveyard")
                                     or (GetSpellInfo(686) or "Shadow Bolt"))
            cast.time:SetText(string.format("%.1f", dur - ph))
            ci.tex:SetTexture(k == 2 and "Interface\\Icons\\Ability_Warrior_BloodNova"
                                       or "Interface\\Icons\\Spell_Shadow_ShadowBolt")
        else
            show = false
        end
        if show then
            cast:SetStatusBarColor(c[1], c[2], c[3])
            cast:Show(); ci:Show()
        else
            cast:Hide(); ci:Hide()
        end

        for i, d in ipairs(MOCK_DEBUFFS) do
            local icon = mock.icons[i]
            icon.time:SetText(math.ceil(d[2] - t % d[2]))
            icon.count:SetText(d[3] > 1 and d[3] or "")
        end
    end)
end

local function LayoutMock()
    if not mock then return end
    local db = MDP.db
    local w, h, ch, fs = db.width, db.height, db.castHeight, db.fontSize
    local col = h + 1 + ch + 3
    local hp, cast, ci = mock.hp, mock.cast, mock.ci

    hp:ClearAllPoints()
    hp:SetWidth(w); hp:SetHeight(h)
    hp:SetPoint("CENTER", mock, "CENTER", col / 2, -(db.iconSize / 2) + 2)
    hp:SetStatusBarTexture(db.texture)
    MDP.SF(hp.name, fs)
    hp.name:SetHeight(math.max(h, fs + 4))
    MDP.FitText(hp.name, L["Training Dummy"], MDP.NameMaxWidth())
    MDP.SF(hp.pct, fs)

    cast:SetWidth(w); cast:SetHeight(ch)
    cast:SetStatusBarTexture(db.texture)
    MDP.SF(cast.text, fs)
    cast.text:SetWidth(math.max(10, w - fs * 2.6 - 6))
    cast.text:SetHeight(math.max(ch, fs + 4))
    MDP.SF(cast.time, fs)

    local s = h + 1 + ch
    ci:SetWidth(s); ci:SetHeight(s)

    for i, f in ipairs(mock.icons) do
        f:SetWidth(db.iconSize); f:SetHeight(db.iconSize)
        f:ClearAllPoints()
        if i == 1 then
            f:SetPoint("BOTTOMLEFT", hp, "TOPLEFT", 0, 3)
        else
            f:SetPoint("LEFT", mock.icons[i - 1], "RIGHT", 2, 0)
        end
        MDP.SF(f.time, db.timerSize)
        MDP.SF(f.count, db.timerSize > 8 and db.timerSize - 2 or 6)
    end
end

------------------------------------------------------------------------
-- Font list (client default, stock fonts, SharedMedia fonts)
------------------------------------------------------------------------
local BUILTIN_FONTS = {
    { "Friz Quadrata", "Fonts\\FRIZQT__.TTF" },
    { "Arial Narrow",  "Fonts\\ARIALN.TTF" },
    { "Skurri",        "Fonts\\skurri.ttf" },
    { "Morpheus",      "Fonts\\MORPHEUS.ttf" },
}
local fonts = {}

local function BuildFontList()
    wipe(fonts)
    fonts[1] = { L["Default (client)"], false }
    local seen = {}
    for _, f in ipairs(BUILTIN_FONTS) do
        fonts[#fonts + 1] = f
        seen[f[2]:lower()] = true
    end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        local list = LSM:List("font")
        for _, name in ipairs(list) do
            local path = LSM:Fetch("font", name, true)
            if path and not seen[path:lower()] then
                fonts[#fonts + 1] = { name, path }
                seen[path:lower()] = true
            end
        end
    end
end

------------------------------------------------------------------------
-- Controls
------------------------------------------------------------------------
-- a raised key
local function Button(parent, text, w, h, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(w); b:SetHeight(h)
    b.skin = NewSkin(b, "key")
    b.text = Text(b, text, 11, TEXT, true)
    b.text:SetPoint("CENTER")
    local hov = 0
    local function paint()
        if b.down then
            b.skin:Set("down"); b.skin:Color(1, 1, 1)
        else
            local v = 0.84 + 0.16 * hov
            b.skin:Set("key"); b.skin:Color(v, v, v)
        end
    end
    local function hover(to)
        Tween(b, 0.15, hov, to, function(v) hov = v; paint() end)
    end
    b:SetScript("OnEnter", function() hover(1) end)
    b:SetScript("OnLeave", function() hover(0) end)
    b:SetScript("OnMouseDown", function() b.down = true; paint() end)
    b:SetScript("OnMouseUp", function() b.down = nil; paint() end)
    b:SetScript("OnHide", function() b.down = nil; hov = 0; tweens[b] = nil; paint() end)
    b:SetScript("OnClick", onClick)
    paint()
    return b
end

-- small button with only a sign on it
local function SignButton(parent, size, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(size); b:SetHeight(size)
    local back = NewSkin(b, "soft")
    back:Color(1, 1, 1, 0)
    local t = b:CreateFontString(nil, "OVERLAY")
    t:SetFont(DIR .. "Inter-Bold.ttf", size > 18 and 16 or 13)
    if not t:GetFont() then t:SetFont(UI_FONT, 13) end
    t:SetPoint("CENTER", 0, 0)
    t:SetTextColor(unpack(DIM))
    t:SetText("\195\151")            -- multiplication sign
    b:SetScript("OnEnter", function() t:SetTextColor(1, 1, 1); back:Color(1, 1, 1, 0.12) end)
    b:SetScript("OnLeave", function() t:SetTextColor(unpack(DIM)); back:Color(1, 1, 1, 0) end)
    b:SetScript("OnClick", onClick)
    return b
end

-- a well with a title; x, y = its top left corner on the page. Returns a frame covering the content.
local WELL_TOP = 31
local function Well(page, title, x, y, w, h)
    local r = CreateFrame("Frame", nil, page)
    r:SetPoint("TOPLEFT", x - OUT, y)
    r:SetWidth(w); r:SetHeight(h)
    NewSkin(r, "well")
    local c = CreateFrame("Frame", nil, r)
    c:SetPoint("TOPLEFT", OUT, 0)
    c:SetWidth(w - OUT * 2); c:SetHeight(h)
    c.w = w - OUT * 2
    Text(c, title, 12, TEXT, true):SetPoint("TOPLEFT", 0, -11)
    return c
end

local function RowLabel(parent, text, y, room)
    local t = Text(parent, text, 11, DIM)
    t:SetPoint("TOPLEFT", 0, y)
    t:SetWidth(parent.w - room); t:SetHeight(14)
    t:SetJustifyH("LEFT")
    return t
end

local ROW = 28
local function Check(parent, key, text, y, w)
    RowLabel(parent, text, y - 7, 44 + (w and parent.w - w or 0))
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(34); b:SetHeight(18)
    b:SetPoint("TOPRIGHT", parent, "TOPLEFT", w or parent.w, y - 5)
    local groove = b:CreateTexture(nil, "BACKGROUND")
    groove:SetTexture(DIR .. "switch.tga"); groove:SetAllPoints()
    local fill = b:CreateTexture(nil, "BORDER")
    fill:SetTexture(DIR .. "switchon.tga"); fill:SetAllPoints()
    local knob = b:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(DIR .. "knob.tga")
    knob:SetWidth(20); knob:SetHeight(20)
    knob:SetVertexColor(0.88, 0.88, 0.90)
    local at = 0
    local function paint(v)
        at = v
        fill:SetVertexColor(accent[1], accent[2], accent[3], v)
        knob:SetPoint("LEFT", -1 + 16 * v, 0)
    end
    paint(0)
    function b:Refresh()
        local to = MDP.db[key] and 1 or 0
        if at ~= to then Tween(b, 0.18, at, to, paint) end
    end
    b:SetScript("OnClick", function()
        MDP.db[key] = not MDP.db[key]
        b:Refresh()
    end)
    b:SetScript("OnEnter", function() knob:SetVertexColor(1, 1, 1) end)
    b:SetScript("OnLeave", function() knob:SetVertexColor(0.88, 0.88, 0.90) end)
    checks[key] = b
    return b
end

local SLIDER_ROW = 32
local function Slider(parent, key, text, min, max, y)
    local w = parent.w
    RowLabel(parent, text, y - 1, 36)
    local val = Text(parent, "", 11, TEXT, true)
    val:SetPoint("TOPRIGHT", 0, y - 1)
    local s = CreateFrame("Slider", nil, parent)
    s:SetOrientation("HORIZONTAL")
    s:SetWidth(w); s:SetHeight(16)
    s:SetPoint("TOPLEFT", 0, y - 15)
    s:SetMinMaxValues(min, max)
    s:SetValueStep(1)
    s:EnableMouseWheel(true)
    local groove = CreateFrame("Frame", nil, s)
    groove:SetPoint("LEFT"); groove:SetPoint("RIGHT")
    groove:SetHeight(6)
    NewSkin(s, "groove", "BACKGROUND", groove)
    local part = CreateFrame("Frame", nil, s)
    part:SetPoint("LEFT")
    part:SetWidth(6); part:SetHeight(6)
    NewSkin(s, "fill", "BORDER", part):Color(accent[1], accent[2], accent[3])
    s:SetThumbTexture(DIR .. "knob.tga")
    local knob = s:GetThumbTexture()
    knob:SetWidth(18); knob:SetHeight(18)
    knob:SetDrawLayer("OVERLAY")
    knob:SetVertexColor(0.88, 0.88, 0.90)
    local function show(v)
        part:SetWidth(math.max(6, (v - min) / (max - min) * (w - 18) + 9))
        val:SetText(math.floor(v + 0.5))
    end
    function s:Refresh()                   -- (SetValue is silent when the value stays the same)
        self:SetValue(MDP.db[key])
        show(MDP.db[key])
    end
    s:SetScript("OnValueChanged", function(self, v)
        show(v)
        v = math.floor(v + 0.5)
        if MDP.db[key] ~= v then
            MDP.db[key] = v
            MDP.ApplyLayout()
            LayoutMock()
        end
    end)
    s:SetScript("OnMouseWheel", function(self, d) self:SetValue(MDP.db[key] + d) end)
    s:SetScript("OnEnter", function() knob:SetVertexColor(1, 1, 1) end)
    s:SetScript("OnLeave", function() knob:SetVertexColor(0.88, 0.88, 0.90) end)
    sliders[key] = s
    return s
end

local function RefreshControls()
    for key, sw in pairs(swatches) do
        local c = MDP.db[key]
        sw.tex:SetVertexColor(c[1], c[2], c[3])
    end
    for _, b in pairs(checks) do b:Refresh() end
    for _, s in pairs(sliders) do s:Refresh() end
    UpdatePickers()
end

local function OpenColorPicker(key)
    local c = MDP.db[key]
    local function apply(restore)
        local r, g, b
        if restore then r, g, b = unpack(restore) else r, g, b = ColorPickerFrame:GetColorRGB() end
        c[1], c[2], c[3] = r, g, b
        RefreshControls()
        MDP.RefreshCastColors()
    end
    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = nil, nil
    ColorPickerFrame.hasOpacity = false
    ColorPickerFrame.previousValues = { c[1], c[2], c[3] }
    ColorPickerFrame:SetColorRGB(c[1], c[2], c[3])
    ColorPickerFrame.func = function() apply() end
    ColorPickerFrame.cancelFunc = function(prev) apply(prev) end
    ColorPickerFrame:Hide()
    ShowUIPanel(ColorPickerFrame)
end

-- a colour: a pill as large as the switches, at the end of its row
local function Swatch(parent, key, text, y, x)
    x = x or 0
    local t = RowLabel(parent, text, y - 7, 44 + x)
    t:SetPoint("TOPLEFT", x, y - 7)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(34); b:SetHeight(18)
    b:SetPoint("TOPRIGHT", 0, y - 5)
    local edge = b:CreateTexture(nil, "BACKGROUND")
    edge:SetTexture(DIR .. "switchon.tga")
    edge:SetPoint("TOPLEFT", -1.5, 1.5); edge:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
    edge:SetVertexColor(1, 1, 1, 0.22)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetTexture(DIR .. "switchon.tga")
    b.tex:SetAllPoints()
    b:SetScript("OnEnter", function() edge:SetVertexColor(1, 1, 1, 0.65) end)
    b:SetScript("OnLeave", function() edge:SetVertexColor(1, 1, 1, 0.22) end)
    b:SetScript("OnClick", function() OpenColorPicker(key) end)
    swatches[key] = b
    return b
end

------------------------------------------------------------------------
-- Scrolling rows (dropdowns and the hidden lists)
------------------------------------------------------------------------
-- newRow(row) builds a row once, fill(row, entry) shows an entry in it
local function ScrollRows(frame, count, rowH, w, newRow, fill)
    local S = { rows = {}, items = {}, offset = 0 }
    local bar = CreateFrame("Slider", nil, frame)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(6)
    bar:SetPoint("TOPRIGHT", -5, -8); bar:SetPoint("BOTTOMRIGHT", -5, 8)
    bar:SetMinMaxValues(0, 1)
    bar:SetValueStep(1)
    bar:SetThumbTexture(DIR .. "fill.tga")
    local thumb = bar:GetThumbTexture()
    thumb:SetWidth(5); thumb:SetHeight(30)
    thumb:SetVertexColor(1, 1, 1, 0.3)

    for i = 1, count do
        local row = CreateFrame("Button", nil, frame)
        row:SetHeight(rowH)
        row:SetWidth(w)
        row:SetPoint("TOPLEFT", 6, -6 - (i - 1) * rowH)
        row.back = NewSkin(row, "soft")
        row.back:Color(1, 1, 1, 0)
        function row:Paint()
            if self.on then self.back:Color(accent[1], accent[2], accent[3], self.over and 0.42 or 0.32)
            else self.back:Color(1, 1, 1, self.over and 0.10 or 0) end
        end
        row:SetScript("OnEnter", function(self) self.over = true; self:Paint() end)
        row:SetScript("OnLeave", function(self) self.over = nil; self:Paint() end)
        row:SetScript("OnHide", function(self) self.over = nil; self:Paint() end)
        newRow(row)
        S.rows[i] = row
    end

    function S:Refresh()
        local top = math.max(0, #self.items - count)
        self.offset = math.max(0, math.min(top, self.offset))
        for i, row in ipairs(self.rows) do
            local e = self.items[i + self.offset]
            row.entry = e
            if e then fill(row, e); row:Paint(); row:Show() else row:Hide() end
        end
        if top > 0 then
            self.busy = true               -- (changing the range can move the bar by itself)
            bar:SetMinMaxValues(0, top)
            bar:SetValue(self.offset)
            self.busy = nil
            bar:Show()
        else
            bar:Hide()
        end
    end
    bar:SetScript("OnValueChanged", function(_, v)
        v = math.floor(v + 0.5)
        if not S.busy and v ~= S.offset then S.offset = v; S:Refresh() end
    end)
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, d) S.offset = S.offset - d; S:Refresh() end)
    return S
end

local openList
local function CloseList()
    if openList then openList:Hide(); openList = nil end
end

-- a key that shows the choice and opens a list under it. cfg: items() -> { {name, value}, ... }, isOn(entry),
-- pick(entry), newRow(row), fill(row, entry)
local PICK_ROWS, PICK_ROW_H = 10, 26
local function Picker(parent, y, cfg)
    local w = parent.w
    local list
    local b = Button(parent, "", w, 32, function(self)
        if openList == list then CloseList() return end
        CloseList()
        local S = list.rows
        S.items = cfg.items()
        S.offset = 0
        for i, e in ipairs(S.items) do
            if cfg.isOn(e) then S.offset = i - math.floor(PICK_ROWS / 2) end
        end
        list:SetHeight(math.min(#S.items, PICK_ROWS) * PICK_ROW_H + 12)
        S:Refresh()
        list:Show()
        openList = list
        Tween(list, 0.14, 0, 1, function(v) list:SetAlpha(v) end)
    end)
    b:SetPoint("TOPLEFT", 0, y)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", 12, 0)
    b.text:SetWidth(w - 40); b.text:SetHeight(16)
    b.text:SetJustifyH("LEFT")
    local arrow = b:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture(DIR .. "updown.tga")
    arrow:SetWidth(13); arrow:SetHeight(13)
    arrow:SetPoint("RIGHT", -10, 0)
    arrow:SetVertexColor(1, 1, 1, 0.75)

    list = CreateFrame("Frame", nil, b)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:SetWidth(w)
    list:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -6)
    NewSkin(list, "list")
    list:Hide()
    list.rows = ScrollRows(list, PICK_ROWS, PICK_ROW_H, w - 20, function(row)
        cfg.newRow(row)
        row:SetScript("OnClick", function(self)
            cfg.pick(self.entry)
            CloseList()
            UpdatePickers()
            LayoutMock()
        end)
    end, function(row, e)
        row.on = cfg.isOn(e)
        cfg.fill(row, e)
    end)
    return b
end

-- a name in its own font (or the window's, if the file can't be used)
local function FontFS(fs, path, size)
    if not (path and fs:SetFont(path, size)) then SetUIFont(fs, size, true) end
end

local texPick, texBar, fontPick
function UpdatePickers()
    local db = MDP.db
    local c = db.hostileColor
    texBar:SetStatusBarTexture(db.texture)
    texBar:SetStatusBarColor(c[1], c[2], c[3])
    texPick.text:SetText(db.textureName or "?")
    FontFS(fontPick.text, db.font, 12)
    fontPick.text:SetText(db.fontName or L["Default (client)"])
end

local function Sample(parent, w, h)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetWidth(w); bar:SetHeight(h)
    bar:SetMinMaxValues(0, 1); bar:SetValue(1)
    BarBackdrop(bar)
    return bar
end

local function RowText(row, x)
    row.text = Text(row, "", 12, TEXT, true)
    row.text:SetPoint("LEFT", 8, 0)
    row.text:SetWidth(row:GetWidth() - 8 - x); row.text:SetHeight(16)
    row.text:SetJustifyH("LEFT")
end

------------------------------------------------------------------------
-- Lists (hidden debuffs / hidden plates)
------------------------------------------------------------------------
local lists = {}
local LIST_ROWS, LIST_ROW_H = 8, 24

local function RefreshList(LS)
    local data = MDP.db[LS.key]
    local items = LS.rows.items
    wipe(items)
    for k in pairs(data) do items[#items + 1] = k end
    table.sort(items, function(x, y) return data[x]:lower() < data[y]:lower() end)
    LS.rows:Refresh()
    if #items == 0 then LS.empty:Show() else LS.empty:Hide() end
end

local function RefreshLists()
    for _, LS in pairs(lists) do RefreshList(LS) end
end

-- debuffs: spell name or spell ID (stored by name, covers all ranks)
local function ParseSpell(text)
    local id = tonumber(text)
    local name = id and GetSpellInfo(id) or (not id and text)
    if not name then
        print("|cff9999f2Hplates|r: " .. format(L["Unknown spell ID: %s"], text))
        return
    end
    return name:lower(), name
end

-- plates: NPC name or NPC ID
local function ParseNpc(text)
    local id = tonumber(text)
    if id then return "#" .. id, format(L["NPC ID %d"], id) end
    return text:lower(), text
end

-- text box: pressed in, with a rim in your class colour while typing
local function TextBox(parent, w, onEnter)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetWidth(w); e:SetHeight(26)
    e:SetAutoFocus(false)
    SetUIFont(e, 12)
    e:SetTextColor(1, 1, 1)
    e:SetTextInsets(9, 9, 0, 0)
    NewSkin(e, "down")
    local ring = NewSkin(e, "ring", "BORDER")
    local glow = 0
    local function paint(v) glow = v; ring:Color(accent[1], accent[2], accent[3], v) end
    paint(0)
    e:SetScript("OnEditFocusGained", function() Tween(e, 0.15, glow, 1, paint) end)
    e:SetScript("OnEditFocusLost", function() Tween(e, 0.2, glow, 0, paint) end)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnEnterPressed", onEnter)
    return e
end

local function BuildList(page, cfg)
    local LS = { key = cfg.key }
    lists[cfg.key] = LS

    local well = Well(page, L[cfg.title], 0, 0, WIDE, 100)
    local hint = Text(well, L[cfg.hint], 11, FAINT)
    hint:SetWidth(CW); hint:SetJustifyH("LEFT")
    hint:SetPoint("TOPLEFT", 0, -WELL_TOP)
    local y = -WELL_TOP - math.ceil(hint:GetStringHeight()) - 9

    local function store(k, v)
        MDP.db[LS.key][k] = v
        cfg.changed()
        RefreshList(LS)
    end
    local box
    local function add()
        local text = box:GetText():match("^%s*(.-)%s*$")
        box:SetText(""); box:ClearFocus()
        if text == "" then return end
        local k, v = cfg.parse(text)
        if k then store(k, v) end
    end

    local right = 0
    if cfg.targetButton then
        local tb = Button(well, L["Add target"], 120, 26, function()
            local name = UnitName("target")
            if name and not UnitIsPlayer("target") then store(name:lower(), name) end
        end)
        tb:SetPoint("TOPRIGHT", 0, y)
        right = 127
    end
    local btn = Button(well, L["Add"], 84, 26, add)
    btn:SetPoint("TOPRIGHT", -right, y)
    box = TextBox(well, CW - right - 84 - 7, add)
    box:SetPoint("TOPLEFT", 0, y)
    y = y - 26 - 9

    local h = LIST_ROWS * LIST_ROW_H + 12
    local list = CreateFrame("Frame", nil, well)
    list:SetPoint("TOPLEFT", 0, y)
    list:SetWidth(CW); list:SetHeight(h)
    NewSkin(list, "down")
    LS.rows = ScrollRows(list, LIST_ROWS, LIST_ROW_H, CW - 20, function(row)
        RowText(row, 30)
        local del = SignButton(row, 18, function() store(row.entry, nil) end)
        del:SetPoint("RIGHT", -4, 0)
    end, function(row, key) row.text:SetText(MDP.db[LS.key][key]) end)
    LS.empty = Text(list, L[cfg.empty], 11, FAINT)
    LS.empty:SetPoint("CENTER")

    local total = h - y + 12
    well:GetParent():SetHeight(total)
    page.h = total
end

------------------------------------------------------------------------
-- Pages
------------------------------------------------------------------------
local function BuildAppearance(page)
    local x2 = COLW + GAP
    local pickH, tail = WELL_TOP + 32 + 14, 5

    local well = Well(page, L["Bar texture"], 0, 0, COLW, pickH)
    texPick = Picker(well, -WELL_TOP, {
        items = function() BuildTextureList() return textures end,
        isOn  = function(e) return e[2] == MDP.db.texture end,
        pick  = function(e)
            MDP.db.texture, MDP.db.textureName = e[2], e[1]
            MDP.ApplyTexture()
        end,
        newRow = function(row)
            RowText(row, 80)
            row.bar = Sample(row, 70, 12)
            row.bar:SetPoint("RIGHT", -8, 0)
        end,
        fill = function(row, e)
            local c = MDP.db.hostileColor
            row.text:SetText(e[1])
            row.bar:SetStatusBarTexture(e[2])
            row.bar:SetStatusBarColor(c[1], c[2], c[3])
        end,
    })
    texPick.text:SetWidth(texPick:GetWidth() - 120)
    texBar = Sample(texPick, 70, 12)
    texBar:SetPoint("RIGHT", -32, 0)

    well = Well(page, L["Font"], 0, -(pickH + GAP), COLW, pickH)
    fontPick = Picker(well, -WELL_TOP, {
        items = function() BuildFontList() return fonts end,
        isOn  = function(e) return e[2] == (MDP.db.font or false) end,
        pick  = function(e)
            MDP.db.font = e[2]
            MDP.db.fontName = e[2] and e[1] or false
            MDP.ApplyLayout()
        end,
        newRow = function(row) RowText(row, 8) end,
        fill = function(row, e)
            FontFS(row.text, e[2], 12)
            row.text:SetText(e[1])
        end,
    })

    well = Well(page, L["Cast bar"], 0, -(pickH + GAP) * 2, COLW, WELL_TOP + SLIDER_ROW + tail)
    Slider(well, "castHeight", L["Height"], 4, 32, -WELL_TOP)

    local h = WELL_TOP + SLIDER_ROW * 3 + tail
    well = Well(page, L["Health bar"], x2, 0, COLW, h)
    Slider(well, "width",    L["Width"],     50, 220, -WELL_TOP)
    Slider(well, "height",   L["Height"],     4,  32, -WELL_TOP - SLIDER_ROW)
    Slider(well, "fontSize", L["Text size"],  6,  20, -WELL_TOP - SLIDER_ROW * 2)

    well = Well(page, L["Debuff icons"], x2, -(h + GAP), COLW, WELL_TOP + SLIDER_ROW * 2 + tail)
    Slider(well, "iconSize",  L["Icon size"],  10, 40, -WELL_TOP)
    Slider(well, "timerSize", L["Timer text"],  6, 24, -WELL_TOP - SLIDER_ROW)
    page.h = h + GAP + WELL_TOP + SLIDER_ROW * 2 + tail
end

local function BuildColors(page)
    local x2, y = COLW + GAP, -WELL_TOP + 3
    local h = WELL_TOP + ROW * 3 + 6

    local well = Well(page, L["Health bar"], 0, 0, COLW, h)
    Check(well, "customColors", L["Custom hostile / neutral"], y)
    Swatch(well, "hostileColor", L["Hostile"], y - ROW)
    Swatch(well, "neutralColor", L["Neutral"], y - ROW * 2)

    well = Well(page, L["Cast bar"], x2, 0, COLW, h)
    Swatch(well, "castColor",      L["Kickable"], y)
    Swatch(well, "shieldColor",    L["Not kickable"], y - ROW)
    Swatch(well, "interruptColor", INTERRUPTED or L["Interrupted"], y - ROW * 2)

    local h2 = WELL_TOP + ROW + 6
    well = Well(page, L["Threat"], 0, -(h + GAP), WIDE, h2)
    Check(well, "aggroOn", L["Colour mobs attacking you"], y, COLW - OUT * 2)
    Swatch(well, "aggroColor", L["Aggro"], y, x2)

    local reset = Button(page, L["Reset colours"], WIDE, 32, function()
        for _, key in ipairs({ "hostileColor", "neutralColor", "aggroColor",
                               "castColor", "shieldColor", "interruptColor" }) do
            local d, c = MDP.defaults[key], MDP.db[key]
            c[1], c[2], c[3] = d[1], d[2], d[3]
        end
        RefreshControls()
        MDP.RefreshCastColors()
    end)
    reset:SetPoint("TOPLEFT", -OUT, -(h + GAP + h2 + GAP))
    page.h = h + GAP + h2 + GAP + 32
end

local function BuildHiddenDebuffs(page)
    BuildList(page, {
        key = "blacklist", title = "Hidden debuffs", empty = "No hidden debuffs",
        hint = "Your debuffs with these names are never shown. Type a spell name or a spell ID.",
        parse = ParseSpell, changed = function() MDP.PurgeBlacklisted() end,
    })
end

local function BuildHiddenPlates(page)
    BuildList(page, {
        key = "npBlacklist", title = "Hidden plates", empty = "No hidden plates",
        hint = "Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID.",
        parse = ParseNpc, changed = function() MDP.RefreshHiddenPlates() end,
        targetButton = true,
    })
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
local pages, tabs = {}, {}
local currentTab, tabKey
local keyX, keyW, winH = 3, 60, 0

local function SelectTab(i, instant)
    CloseList()
    if i == currentTab then return end
    currentTab = i
    for j, t in ipairs(tabs) do
        t.text:SetTextColor(unpack(j == i and TEXT or DIM))
        if j ~= i then pages[j]:Hide() end
    end
    local p, t = pages[i], tabs[i]
    local x0, w0, h0, h1 = keyX, keyW, winH, PAGE_Y + pages[i].h + FOOT_H
    local function slide(v)
        keyX, keyW = x0 + (t.x - x0) * v, w0 + (t.w - w0) * v
        tabKey:SetPoint("LEFT", keyX, 0)
        tabKey:SetWidth(keyW)
        winH = h0 + (h1 - h0) * v
        panel:SetHeight(winH)
        p:SetAlpha(v)
    end
    p:Show()
    if instant then slide(1) else Tween("tab", 0.25, 0, 1, slide) end
end

local function CreatePanel()
    local _, class = UnitClass("player")
    accent = ACCENTS[class] or accent

    panel = CreateFrame("Frame", "HplatesOptions", UIParent)
    panel:SetWidth(PANEL_W); panel:SetHeight(500)
    panel:SetPoint("TOP", UIParent, "TOP", 0, -90)
    panel:SetFrameStrata("DIALOG")
    NewSkin(panel, "window"):Color(1, 1, 1, 0.985)
    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- keep the top edge in place when the height changes with the tab
        local x, top = self:GetLeft(), self:GetTop()
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, top)
    end)
    panel:SetClampedToScreen(true)
    panel:Hide()
    tinsert(UISpecialFrames, "HplatesOptions")

    -- header
    local title = Text(panel, "Hplates", 15, TEXT, true)
    title:SetPoint("TOPLEFT", PAD - 6, -11)
    local sub = Text(panel, L["nameplates  ·  your debuffs only"], 11, FAINT)
    sub:SetPoint("BOTTOMLEFT", title, "BOTTOMRIGHT", 10, 1)
    SignButton(panel, 22, function() panel:Hide() end):SetPoint("TOPRIGHT", -10, -8)

    -- preview
    local box = CreateFrame("Frame", nil, panel)
    box:SetPoint("TOPLEFT", PAD - OUT, -TITLE_H)
    box:SetWidth(WIDE); box:SetHeight(PREVIEW_H)
    NewSkin(box, "well")
    Text(box, L["PREVIEW"], 9, FAINT, true):SetPoint("TOPLEFT", OUT, -9)
    CreateMock(box)

    -- tabs: a well with one raised key in it, which slides to the chosen tab
    local bar = CreateFrame("Frame", nil, panel)
    bar:SetPoint("TOPLEFT", PAD - OUT, -(TITLE_H + PREVIEW_H + GAP))
    bar:SetWidth(WIDE); bar:SetHeight(TAB_H)
    NewSkin(bar, "well")
    tabKey = CreateFrame("Frame", nil, bar)
    tabKey:SetWidth(60); tabKey:SetHeight(24)
    tabKey:SetPoint("LEFT", 3, 0)
    NewSkin(tabKey, "on"):Color(Bright(accent, 1))
    local names = { L["Appearance"], L["Colours"], L["Hidden debuffs"], L["Hidden plates"] }
    local words, x = 0, 3
    for i, n in ipairs(names) do
        local t = CreateFrame("Button", nil, bar)
        t:SetHeight(TAB_H)
        t:SetFrameLevel(tabKey:GetFrameLevel() + 1)
        t.text = Text(t, n, 12, DIM, true)
        t.text:SetPoint("CENTER")
        t:SetScript("OnEnter", function() t.text:SetTextColor(1, 1, 1) end)
        t:SetScript("OnLeave", function() if currentTab ~= i then t.text:SetTextColor(unpack(DIM)) end end)
        t:SetScript("OnClick", function() SelectTab(i) end)
        tabs[i] = t
        words = words + t.text:GetStringWidth()
    end
    local room = (WIDE - 6 - words) / #tabs       -- the same room beside every word
    for _, t in ipairs(tabs) do
        t.x, t.w = x, t.text:GetStringWidth() + room
        t:SetWidth(t.w)
        t:SetPoint("LEFT", x, 0)
        x = x + t.w
    end

    -- pages
    for i, build in ipairs({ BuildAppearance, BuildColors, BuildHiddenDebuffs, BuildHiddenPlates }) do
        local p = CreateFrame("Frame", nil, panel)
        p:SetPoint("TOPLEFT", PAD, -PAGE_Y)
        p:SetWidth(CW); p:SetHeight(10)
        p:Hide()
        pages[i] = p
        build(p)
    end

    local foot = Text(panel, "/hplates  ·  /hplates minimap", 10, FAINT)
    foot:SetPoint("BOTTOM", 0, 9)

    panel:SetScript("OnHide", CloseList)
    panel:SetScript("OnShow", function()
        RefreshControls()
        RefreshLists()
        LayoutMock()
    end)
    SelectTab(1, true)
end

local function TogglePanel()
    if not panel then CreatePanel() end
    if panel:IsShown() then
        panel:Hide()
    else
        panel:Show()
        Tween(panel, 0.18, 0, 1, function(v) panel:SetAlpha(v) end)
    end
end

------------------------------------------------------------------------
-- Minimap button
------------------------------------------------------------------------
local mmb
local function PositionMinimapButton()
    local a = math.rad(MDP.db.minimapAngle)
    mmb:ClearAllPoints()
    mmb:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

local function MinimapDragUpdate()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local s = Minimap:GetEffectiveScale()
    MDP.db.minimapAngle = math.deg(math.atan2(py / s - my, px / s - mx))
    PositionMinimapButton()
end

local function CreateMinimapButton()
    mmb = CreateFrame("Button", "HplatesMinimapButton", Minimap)
    mmb:SetWidth(31); mmb:SetHeight(31)
    mmb:SetFrameStrata("MEDIUM")
    mmb:SetFrameLevel(8)
    mmb:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = mmb:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetWidth(20); bg:SetHeight(20)
    bg:SetPoint("TOPLEFT", 7, -5)

    local icon = mmb:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\Spell_Shadow_ShadowWordPain")
    icon:SetWidth(20); icon:SetHeight(20)
    icon:SetPoint("TOPLEFT", 7, -5)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local border = mmb:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetWidth(53); border:SetHeight(53)
    border:SetPoint("TOPLEFT")

    mmb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    mmb:RegisterForDrag("LeftButton")
    mmb:SetScript("OnClick", TogglePanel)
    mmb:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", MinimapDragUpdate) end)
    mmb:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    mmb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Hplates")
        GameTooltip:AddLine(L["Click: settings"], 1, 1, 1)
        GameTooltip:AddLine(L["Drag: move"], 1, 1, 1)
        GameTooltip:Show()
    end)
    mmb:SetScript("OnLeave", function() GameTooltip:Hide() end)

    PositionMinimapButton()
    if MDP.db.minimapHide then mmb:Hide() end
end

function MDP.OnLoad()
    if MDP.db.textureName == "MDP Gloss" or MDP.db.textureName == "MDP Smooth" then
        MDP.db.textureName = "Hplates Smooth"
    end
    CreateMinimapButton()
end

SLASH_HPLATES1 = "/hplates"
SLASH_HPLATES2 = "/hpl"
SlashCmdList["HPLATES"] = function(msg)
    if msg and msg:lower():match("minimap") then
        MDP.db.minimapHide = not MDP.db.minimapHide
        if MDP.db.minimapHide then mmb:Hide() else mmb:Show() end
    else
        TogglePanel()
    end
end
