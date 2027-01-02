-- Ideal Echoed Chat History, On Return (IECHO) panel:
-- Settings / What's New / About tabs, Family Panel SOP
-- dress (IRS/IDLE/IDATA shipped patterns). Panel floor
-- (brief ledger 13): Save whispers tick, Clear saved
-- history button with confirm, one plain line that
-- saved chat is plain text on the player's own
-- computer. Family furniture: Show minimap button tick,
-- banner plate, house X, footer signature. No status
-- line, no on/off switch, no cap setting. While
-- standing down the panel carries the stand-down words,
-- identical to chat and tooltip.

local E = IECHO
local panel, pages, tabBtns = nil, {}, {}
local whisperCheck, reopenCheck, fadeCheck, hoverCheck, minimapCheck, standDownText
local tabDropBtn, tabSaveCheck, tabMenu
local selectedTab = nil

-- SOP section 7 house kit.
local HOUSE_EDGE = { 0.85, 0.65, 0.25 }
local function HouseBackdrop(frame, bgR, bgG, bgB)
  frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  frame:SetBackdropColor(bgR, bgG, bgB, 1)
  frame:SetBackdropBorderColor(HOUSE_EDGE[1], HOUSE_EDGE[2],
    HOUSE_EDGE[3], 1)
end
local function HouseButton(parent, label, w, h)
  local btn = CreateFrame("Button", nil, parent,
    "BackdropTemplate")
  btn:SetSize(w or 80, h or 22)
  HouseBackdrop(btn, 0.23, 0.06, 0.05)
  local fs = btn:CreateFontString(nil, "OVERLAY",
    "GameFontNormal")
  fs:SetAllPoints(btn)
  fs:SetText(label or "")
  fs:SetTextColor(1, 0.87, 0.60)
  btn:SetFontString(fs)
  btn.label = fs
  local hi = btn:CreateTexture()
  hi:SetAllPoints(btn)
  hi:SetColorTexture(1, 0.85, 0.4, 0.16)
  btn:SetHighlightTexture(hi)
  local pu = btn:CreateTexture()
  pu:SetAllPoints(btn)
  pu:SetColorTexture(0, 0, 0, 0.28)
  btn:SetPushedTexture(pu)
  return btn
end

-- Clear-history confirm (IDATA factory-reset popup
-- shape): house dark frame, banner plate, HouseButtons.
-- The wording spells out exactly what dies.
local clearConfirm
local function ConfirmClearHistory()
  if not clearConfirm then
    local f = CreateFrame("Frame", "IECHOClearConfirm",
      UIParent, "BackdropTemplate")
    f:SetSize(420, 216)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetBackdrop({
      bgFile =
        "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
      edgeFile =
        "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
      tile = true, tileSize = 32, edgeSize = 32,
      insets = { left = 11, right = 12, top = 12,
        bottom = 11 },
    })
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetClampedToScreen(true)
    f:SetScript("OnDragStart",
      function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",
      function(self) self:StopMovingOrSizing() end)
    if UISpecialFrames then
      UISpecialFrames[#UISpecialFrames + 1] =
        "IECHOClearConfirm"
    end
    local sheet = f:CreateTexture(nil, "BACKGROUND")
    sheet:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -18)
    sheet:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT",
      -18, 18)
    sheet:SetColorTexture(0.04, 0.04, 0.05, 0.97)
    local bannerPath = "Interface\\AddOns\\"
      .. E.ADDON_FOLDER .. "\\IdealBanner"
    local function BannerSlice(l, r)
      local t = f:CreateTexture(nil, "ARTWORK")
      t:SetTexture(bannerPath)
      t:SetTexCoord(l, r, 0, 1)
      t:SetHeight(40)
      return t
    end
    local bLeft = BannerSlice(0, 0.125)
    bLeft:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -8)
    bLeft:SetWidth(80)
    local bRight = BannerSlice(0.875, 1)
    bRight:SetPoint("TOPRIGHT", f, "TOPRIGHT", -20, -8)
    bRight:SetWidth(80)
    local bCenter = BannerSlice(0.125, 0.875)
    bCenter:SetPoint("TOPLEFT", bLeft, "TOPRIGHT", 0, 0)
    bCenter:SetPoint("TOPRIGHT", bRight, "TOPLEFT", 0, 0)
    -- Addon's own icon centred on the banner plate,
    -- IMOB/IDATA popup shape (Thaxtin, 2026-12-26).
    local icon = f:CreateTexture(nil, "OVERLAY")
    icon:SetTexture(E.BUTTON_ICON)
    icon:SetSize(36, 36)
    icon:SetPoint("TOP", f, "TOP", 0, -10)
    local text = f:CreateFontString(nil, "OVERLAY",
      "GameFontNormal")
    text:SetPoint("TOPLEFT", f, "TOPLEFT", 36, -62)
    text:SetPoint("TOPRIGHT", f, "TOPRIGHT", -36, -62)
    text:SetJustifyH("CENTER")
    text:SetTextColor(0.92, 0.90, 0.84)
    text:SetText("Clear this character's saved chat "
      .. "history?\n\nThe lines IECHO kept for this "
      .. "character will be wiped, and nothing will "
      .. "be restored next login.\n\n"
      .. "This cannot be undone.")
    local clearBtn = HouseButton(f, "Clear history",
      140, 24)
    clearBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT",
      52, 24)
    clearBtn.label:SetTextColor(1, 0.38, 0.32)
    clearBtn:SetScript("OnClick", function()
      f:Hide()
      E.ClearHistory(true)
      E.RefreshPanel()
    end)
    local cancelBtn = HouseButton(f, "Cancel", 120, 24)
    cancelBtn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT",
      -52, 24)
    cancelBtn:SetScript("OnClick",
      function() f:Hide() end)
    clearConfirm = f
  end
  clearConfirm:Show()
  clearConfirm:Raise()
end

local function ShowPage(name)
  for key, page in pairs(pages) do
    if key == name then
      page:Show()
      if page.ResetScroll then page.ResetScroll() end
    else
      page:Hide()
    end
  end
  for key, btn in pairs(tabBtns) do
    if key == name then
      btn.label:SetTextColor(1, 0.87, 0.60)
      btn.underline:Show()
    else
      btn.label:SetTextColor(0.70, 0.64, 0.55)
      btn.underline:Hide()
    end
  end
end

-- SOP section 8 tabs: house kit, 104x24, pitch 110,
-- TOPLEFT (16,-68), selection pair.
local function MakeTab(parent, label, x, pageName)
  local btn = HouseButton(parent, label, 104, 24)
  btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -68)
  btn.label:SetTextColor(0.70, 0.64, 0.55)
  local ul = btn:CreateTexture(nil, "OVERLAY")
  ul:SetSize(100, 2)
  ul:SetPoint("BOTTOM", 0, 2)
  ul:SetColorTexture(1, 0.82, 0.35, 1)
  ul:Hide()
  btn.underline = ul
  btn:SetScript("OnClick", function() ShowPage(pageName) end)
  tabBtns[pageName] = btn
  return btn
end

-- Scrolling text page with visible scrollbar (SOP
-- section 8, IDATA pattern): bar hides when content
-- fits, opens at its own top on tab select.
local function TextPage(parent)
  local page = CreateFrame("Frame", nil, parent)
  page:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -100)
  page:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT",
    -8, 40)
  local sf = CreateFrame("ScrollFrame", nil, page)
  sf:SetPoint("TOPLEFT", 0, 0)
  sf:SetPoint("BOTTOMRIGHT", -14, 0)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(514, 300)
  sf:SetScrollChild(child)
  sf:EnableMouseWheel(true)
  local bar = CreateFrame("Slider", nil, page)
  bar:SetOrientation("VERTICAL")
  bar:SetWidth(10)
  bar:SetPoint("TOPRIGHT", 0, 0)
  bar:SetPoint("BOTTOMRIGHT", 0, 0)
  bar:SetMinMaxValues(0, 0)
  bar:SetValueStep(1)
  bar:SetValue(0)
  local thumb = bar:CreateTexture(nil, "OVERLAY")
  thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
  thumb:SetVertexColor(0.55, 0.48, 0.3)
  thumb:SetSize(10, 36)
  bar:SetThumbTexture(thumb)
  local function MaxOff()
    return math.max(0, child:GetHeight() - sf:GetHeight())
  end
  local function SetScroll(v)
    local m = MaxOff()
    if v < 0 then v = 0 elseif v > m then v = m end
    sf:SetVerticalScroll(v)
  end
  local function SyncBar()
    local maxOff = MaxOff()
    bar:SetMinMaxValues(0, maxOff)
    bar._syncing = true
    bar:SetValue(sf:GetVerticalScroll())
    bar._syncing = false
    if maxOff > 0 then bar:Show() else bar:Hide() end
  end
  sf:SetScript("OnMouseWheel", function(self, delta)
    SetScroll(self:GetVerticalScroll() - delta * 30)
    SyncBar()
  end)
  bar:EnableMouseWheel(true)
  bar:SetScript("OnMouseWheel", function(_, delta)
    SetScroll(sf:GetVerticalScroll() - delta * 30)
    SyncBar()
  end)
  bar:SetScript("OnValueChanged", function(self, value)
    if self._syncing then return end
    SetScroll(value)
  end)
  page.child = child
  page.SyncBar = SyncBar
  page.ResetScroll = function()
    SetScroll(0)
    SyncBar()
  end
  page:Hide()
  return page
end

-- SOP section 12 settings separator: drawn gold
-- diamond, caps landmark-gold name, thin rule.
local function SectionHead(parent, text, y)
  local d = parent:CreateTexture(nil, "ARTWORK")
  d:SetSize(7, 7)
  d:SetPoint("TOPLEFT", parent, "TOPLEFT", 19, y - 5)
  d:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2],
    HOUSE_EDGE[3], 1)
  d:SetRotation(math.pi / 4)
  local fs = parent:CreateFontString(nil, "OVERLAY",
    "GameFontNormal")
  fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 32, y)
  fs:SetText(text)
  fs:SetTextColor(1, 0.82, 0.35)
  local rule = parent:CreateTexture(nil, "ARTWORK")
  rule:SetSize(400, 1)
  rule:SetPoint("TOPLEFT", parent, "TOPLEFT", 124, y - 6)
  rule:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2],
    HOUSE_EDGE[3], 0.35)
end

local function CheckRow(parent, label, y, onClick, x)
  local check = CreateFrame("CheckButton", nil, parent,
    "UICheckButtonTemplate")
  check:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 24, y)
  local fs = parent:CreateFontString(nil, "OVERLAY",
    "GameFontNormal")
  fs:SetPoint("LEFT", check, "RIGHT", 4, 0)
  fs:SetText(label)
  fs:SetTextColor(0.92, 0.90, 0.84)
  check:SetScript("OnClick", onClick)
  return check
end

function E.RefreshPanel()
  if whisperCheck then
    whisperCheck:SetChecked(E.DB().saveWhispers == true)
  end
  if reopenCheck then
    reopenCheck:SetChecked(
      E.DB().reopenWhisperTabs ~= false)
  end
  if hoverCheck then
    hoverCheck:SetChecked(
      E.DB().hoverBackground ~= false)
  end
  if fadeCheck then
    fadeCheck:SetChecked(
      E.DB().keepLinesLonger ~= false)
  end
  if tabDropBtn and selectedTab then
    tabDropBtn.label:SetText(selectedTab.label .. "  v")
  end
  if tabSaveCheck and selectedTab then
    local off = E.DB().tabSaveOff
    tabSaveCheck:SetChecked(not (type(off) == "table"
      and off[selectedTab.key]))
  end
  if minimapCheck then
    minimapCheck:SetChecked(E.DB().minimapShow ~= false)
  end
  if standDownText then
    local name = E.StandDownName()
    if name then
      standDownText:SetText(E.StandDownText(name))
      standDownText:Show()
    else
      standDownText:SetText("")
      standDownText:Hide()
    end
  end
end

local function BuildPanel()
  -- SOP sections 1 + 14: frame, backdrop, 560x450 floor.
  panel = CreateFrame("Frame", "IECHOPanel", UIParent,
    "BackdropTemplate")
  panel:SetSize(560, 450)
  panel:SetPoint("CENTER")
  panel:SetBackdrop({
    bgFile =
      "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile =
      "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12,
      bottom = 11 },
  })
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetClampedToScreen(true)
  panel:SetScript("OnDragStart",
    function(self) self:StartMoving() end)
  panel:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
  end)
  if UISpecialFrames then
    UISpecialFrames[#UISpecialFrames + 1] = "IECHOPanel"
  end

  -- SOP section 2 inner sheet.
  local sheet = panel:CreateTexture(nil, "BACKGROUND")
  sheet:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -18)
  sheet:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT",
    -18, 18)
  sheet:SetColorTexture(0.04, 0.04, 0.05, 0.97)

  -- SOP section 3 watermark: ghosted IdealMark,
  -- family numbers.
  local watermark = panel:CreateTexture(nil, "ARTWORK")
  watermark:SetSize(300, 300)
  watermark:SetPoint("CENTER", panel, "CENTER", 0, -20)
  watermark:SetTexture("Interface\\AddOns\\"
    .. E.ADDON_FOLDER .. "\\IdealMark")
  watermark:SetVertexColor(1, 0.82, 0.35)
  watermark:SetAlpha(0.14)
  watermark:SetDrawLayer("ARTWORK", 7)

  -- SOP section 4 banner plate: three texcoord slices,
  -- height 52.
  local bannerPath = "Interface\\AddOns\\"
    .. E.ADDON_FOLDER .. "\\IdealBanner"
  local function BannerSlice(l, r)
    local t = panel:CreateTexture(nil, "ARTWORK")
    t:SetTexture(bannerPath)
    t:SetTexCoord(l, r, 0, 1)
    t:SetHeight(52)
    return t
  end
  local bLeft = BannerSlice(0, 0.125)
  bLeft:SetPoint("TOPLEFT", panel, "TOPLEFT", 20, -8)
  bLeft:SetWidth(104)
  local bRight = BannerSlice(0.875, 1)
  bRight:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -20, -8)
  bRight:SetWidth(104)
  local bCenter = BannerSlice(0.125, 0.875)
  bCenter:SetPoint("TOPLEFT", bLeft, "TOPRIGHT", 0, 0)
  bCenter:SetPoint("TOPRIGHT", bRight, "TOPLEFT", 0, 0)

  -- SOP section 5 title: Cinzel, full name + version
  -- from the .toc, metallic gold, TOP (0,-17), FitTitle
  -- step-down flooring at 14: start at 20, step down
  -- only while the rendered string crowds the house X.
  local title = panel:CreateFontString(nil, "OVERLAY",
    "GameFontNormalLarge")
  title:SetPoint("TOP", panel, "TOP", 0, -17)
  title:SetText(E.FULL_NAME .. "  v" .. E.VERSION)
  title:SetTextColor(0.83, 0.69, 0.22)
  local size = 20
  local fontPath = "Interface\\AddOns\\" .. E.ADDON_FOLDER
    .. "\\CinzelBold.ttf"
  local okFont = title:SetFont(fontPath, size, "")
  if not okFont then
    title:SetFontObject("GameFontNormalLarge")
  else
    while size > 14 and title:GetStringWidth() > 400 do
      size = size - 1
      title:SetFont(fontPath, size, "")
    end
  end

  -- Functional subtitle (SOP section 5, ALL rule):
  -- pale gold small line under the title. Hook stays
  -- in About.
  local subtitle = panel:CreateFontString(nil, "OVERLAY",
    "GameFontNormalSmall")
  subtitle:SetPoint("TOP", title, "BOTTOM", 0, -2)
  subtitle:SetText(E.SUBTITLE)
  subtitle:SetTextColor(1, 0.87, 0.60)

  -- SOP section 6 house X, the only close.
  local close = HouseButton(panel, "X", 24, 24)
  close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, -6)
  close.label:SetFontObject("GameFontNormalLarge")
  close:SetScript("OnClick", function() panel:Hide() end)

  MakeTab(panel, "Settings", 16, "settings")
  MakeTab(panel, "What's New", 126, "whatsnew")
  MakeTab(panel, "About", 236, "about")

  -- Settings page: the panel floor, nothing more.
  local settings = CreateFrame("Frame", nil, panel)
  settings:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -100)
  settings:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT",
    -8, 40)
  pages.settings = settings

  SectionHead(settings, "GENERAL", -6)
  minimapCheck = CheckRow(settings,
    "Show the minimap button", -30, function(self)
      E.DB().minimapShow =
        self:GetChecked() and true or false
      if E.ApplyMinimapVisibility then
        E.ApplyMinimapVisibility()
      end
    end)
  hoverCheck = CheckRow(settings,
    "Chat background on hover", -56, function(self)
      E.SetHoverBackground(
        self:GetChecked() and true or false)
    end)
  SectionHead(settings, "CHAT HISTORY", -90)
  whisperCheck = CheckRow(settings, "Save whispers", -114,
    function(self)
      E.SetSaveWhispers(
        self:GetChecked() and true or false)
    end)
  reopenCheck = CheckRow(settings,
    "Reopen whisper tabs", -140, function(self)
      E.DB().reopenWhisperTabs =
        self:GetChecked() and true or false
    end)
  fadeCheck = CheckRow(settings,
    "Keep chat lines longer", -166, function(self)
      E.SetKeepLinesLonger(
        self:GetChecked() and true or false)
    end)
  -- Per-tab save choice (Thaxtin 2026-12-26): an
  -- ever-changing dropdown of the player's current
  -- tabs plus one tick, so an insane tab count never
  -- grows the panel. All tabs on by default; Combat
  -- Log never listed, never saved.
  local tabY = -244
  local function CurrentTabs()
    local entries, seen = {}, {}
    for id = 1, (E.MaxWindows and E.MaxWindows() or 10) do
      local frame = E.ChatWindowUsable
        and E.ChatWindowUsable(id)
      if frame then
        local name = E.ChatWindowName(id, frame)
        if name and not seen[name] then
          seen[name] = true
          entries[#entries + 1] =
            { label = name, key = name }
        end
      end
    end
    -- Open whisper tabs ride the same dropdown
    -- (Thaxtin catch 2026-12-26: new whisper tab was
    -- missing from the list).
    if type(CHAT_FRAMES) == "table" then
      for _, frameName in ipairs(CHAT_FRAMES) do
        local frame = _G[frameName]
        if frame and frame.isTemporary and frame.inUse
          and frame.chatType == "WHISPER"
          and type(frame.chatTarget) == "string"
          and frame.chatTarget ~= ""
          and not E.IsSecret(frame.chatTarget) then
          local key = "W:" .. frame.chatTarget
          if not seen[key] then
            seen[key] = true
            entries[#entries + 1] = {
              label = "Whisper: " .. frame.chatTarget,
              key = key,
            }
          end
        end
      end
    end
    return entries
  end
  local firstTabs = CurrentTabs()
  selectedTab = firstTabs[1]
  local dropLabel = settings:CreateFontString(nil,
    "OVERLAY", "GameFontNormal")
  dropLabel:SetPoint("TOPLEFT", settings, "TOPLEFT",
    28, -196)
  dropLabel:SetText("Record this tab:")
  dropLabel:SetTextColor(0.92, 0.90, 0.84)
  tabDropBtn = HouseButton(settings,
    ((selectedTab and selectedTab.label) or "No tabs")
      .. "  v", 200, 24)
  tabDropBtn:SetPoint("TOPLEFT", settings, "TOPLEFT",
    150, -192)
  tabSaveCheck = CheckRow(settings, "Save it", -192,
    function(self)
      if selectedTab then
        E.SetTabSave(selectedTab.key,
          self:GetChecked() and true or false)
      end
    end, 370)
  tabMenu = CreateFrame("Frame", nil, settings,
    "BackdropTemplate")
  HouseBackdrop(tabMenu, 0.10, 0.08, 0.08)
  tabMenu:SetPoint("TOPLEFT", tabDropBtn, "BOTTOMLEFT",
    0, -2)
  tabMenu:SetFrameStrata("DIALOG")
  tabMenu:Hide()
  local menuRows = {}
  tabDropBtn:SetScript("OnClick", function()
    if tabMenu:IsShown() then
      tabMenu:Hide()
      return
    end
    -- Rebuilt every open: tabs come and go.
    local names = CurrentTabs()
    local off = E.DB().tabSaveOff
    for i, entry in ipairs(names) do
      local name = entry.label
      local row = menuRows[i]
      if not row then
        row = HouseButton(tabMenu, "", 200, 22)
        menuRows[i] = row
      end
      row:SetPoint("TOPLEFT", tabMenu, "TOPLEFT",
        2, -2 - (i - 1) * 23)
      local mark = (type(off) == "table"
        and off[entry.key]) and "  (off)" or ""
      row.label:SetText(name .. mark)
      row:SetScript("OnClick", function()
        selectedTab = entry
        tabMenu:Hide()
        E.RefreshPanel()
      end)
      row:Show()
    end
    for i = #names + 1, #menuRows do
      menuRows[i]:Hide()
    end
    tabMenu:SetSize(204, #names * 23 + 4)
    tabMenu:Show()
  end)
  local plain = settings:CreateFontString(nil, "OVERLAY",
    "GameFontNormal")
  plain:SetPoint("TOPLEFT", settings, "TOPLEFT", 28,
    tabY - 4)
  plain:SetWidth(514)
  plain:SetJustifyH("LEFT")
  plain:SetTextColor(0.92, 0.90, 0.84)
  plain:SetText("Saved chat is stored as plain text on "
    .. "your own computer, whispers included while "
    .. "that tick is on. Battle.net whispers are "
    .. "never saved.")
  local clearBtn = HouseButton(settings,
    "Clear saved history", 180, 24)
  clearBtn:SetPoint("TOPLEFT", settings, "TOPLEFT",
    28, tabY - 44)
  clearBtn:SetScript("OnClick", ConfirmClearHistory)
  standDownText = settings:CreateFontString(nil,
    "OVERLAY", "GameFontNormal")
  standDownText:SetPoint("TOPLEFT", settings, "TOPLEFT",
    28, tabY - 80)
  standDownText:SetWidth(514)
  standDownText:SetJustifyH("LEFT")
  standDownText:SetTextColor(1, 0.87, 0.60)
  standDownText:Hide()


  -- What's New (SOP section 11): starts at publish.
  -- Pre-publish the page is present with no fake
  -- history.
  local wn = TextPage(panel)
  pages.whatsnew = wn
  do
    local fs = wn.child:CreateFontString(nil, "OVERLAY",
      "GameFontNormal")
    fs:SetPoint("TOPLEFT", 20, 0)
    fs:SetWidth(494)
    fs:SetJustifyH("LEFT")
    fs:SetTextColor(0.92, 0.90, 0.84)
    -- Two-tier (SOP section 11): version landmark gold,
    -- body cream. "Published <date>" founding line joins
    -- at listing when the date exists.
    fs:SetText("|cffffd200v" .. E.VERSION .. "|r\n\n"
      .. "Whisper tab restore settles before drawing, "
      .. "no more overlapped chat.\n\n"
      .. "|cffffd200v1.0.2|r\n\n"
      .. "New tick: Chat background on hover -- "
      .. "instant, stronger, no sitting still.\n\n"
      .. "|cffffd200v1.0.1|r\n\n"
      .. "Divider shows AM/PM, and the date when the "
      .. "restored chat is not from today. New tick: "
      .. "Keep chat lines longer, so faded lines stop "
      .. "leaving holes in the window.\n\n"
      .. "|cffffd200v1.0.0|r\n\n"
      .. "Published December 26, 2026")
    wn.child:SetSize(514, 60)
  end

  -- About (SOP section 9 shape, unpublished form):
  -- heading, one-liner under the title, author, open
  -- line, licence, Other Ideal addons with the author
  -- address in a gold-box field, family list
  -- (published only, canonical lines from the SOP),
  -- What's New pointer. Own CurseForge pointer and
  -- gold box join at publish.
  local about = TextPage(panel)
  pages.about = about
  do
    local child = about.child
    local y = 0
    local function Block(text, font, r, g, b)
      local fs = child:CreateFontString(nil, "OVERLAY",
        font or "GameFontNormal")
      fs:SetPoint("TOPLEFT", 20, -y)
      fs:SetWidth(494)
      fs:SetJustifyH("LEFT")
      fs:SetTextColor(r or 0.92, g or 0.90, b or 0.84)
      fs:SetText(text)
      local h = 12
      local ok, gh = pcall(function()
        return fs:GetStringHeight()
      end)
      if ok and type(gh) == "number" and gh > 0 then
        h = gh
      end
      y = y + h + 14
      return fs
    end
    -- Gold-box link field (Thaxtin 2026-12-26, SOP
    -- section 9): gold-bordered box, click selects for
    -- Ctrl+C, typing locked -- any edit snaps back.
    local function GoldBox(address)
      local eb = CreateFrame("EditBox", nil, child,
        "BackdropTemplate")
      eb:SetPoint("TOPLEFT", 20, -y)
      eb:SetSize(494, 24)
      HouseBackdrop(eb, 0.04, 0.04, 0.05)
      eb:SetFontObject("GameFontNormal")
      eb:SetTextColor(1, 0.87, 0.60)
      eb:SetAutoFocus(false)
      eb:SetTextInsets(8, 8, 0, 0)
      eb:SetText(address)
      eb:SetCursorPosition(0)
      eb:SetScript("OnEditFocusGained", function(self)
        self:HighlightText()
      end)
      eb:SetScript("OnMouseUp", function(self)
        self:HighlightText()
      end)
      eb:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= address then
          self:SetText(address)
          self:HighlightText()
        end
      end)
      eb:SetScript("OnEditFocusLost", function(self)
        self:SetText(address)
        self:SetCursorPosition(0)
      end)
      eb:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
      end)
      eb:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
      end)
      y = y + 24 + 14
      return eb
    end
    Block("|cffffd200" .. E.FULL_NAME .. " v"
      .. E.VERSION .. "|r", "GameFontNormalLarge")
    Block(E.HOOK)
    Block("Thaxtin, author of the Ideal addons")
    Block("Open with /iecho, the minimap button, "
      .. "or the Titan Panel readout.")
    -- LISTING-TIME SLOT (SOP section 9): set
    -- OWN_CURSEFORGE_ADDRESS to this addon's real
    -- CurseForge address when the listing is created;
    -- pointer + gold box then render between the open
    -- line and the licence. Never invent an address.
    local OWN_CURSEFORGE_ADDRESS =
    "https://www.curseforge.com/wow/addons/ideal-echoed-chat-history-on-return-iecho"
    if OWN_CURSEFORGE_ADDRESS then
      Block("For full instructions, questions, or to "
        .. "report a problem, see this addon's page "
        .. "on CurseForge:")
      GoldBox(OWN_CURSEFORGE_ADDRESS)
    end
    Block("MIT License — Copyright (c) 2026 Thaxtin")
    Block("|cffffd200Other Ideal addons:|r")
    GoldBox("https://www.curseforge.com/members/IdealThaxtin")
    Block("|cffffd200Ideal Reminder System (IRS)|r — Buff, "
      .. "weapon-enchant and item reminders for WoW Forever. Auto "
      .. "class presets, party Soulstone tracking, and "
      .. "click-to-add custom reminders — no IDs to type.")
    Block("|cffffd200Ideal Dungeon Level Explorer (IDLE)|r — "
      .. "dungeon timing at a glance: the level you can pick up "
      .. "ALL of a dungeon's quests, and the level you can "
      .. "realistically complete them all. Opens from its minimap "
      .. "button (the Dungeon Finder eye).")
    Block("|cffffd200Ideal Monster Observation Bank (IMOB)|r — "
      .. "Quietly learns the truth about WoW Forever mobs — what "
      .. "they cast, what they drop, and whether they run — from "
      .. "real fights, and banks it for your tooltips.")
    Block("|cffffd200Ideal Talent Comparison Helper (ITCH)|r — "
      .. "Shows you, in plain English, exactly what a talent or "
      .. "Legacy build does — every effect, with real numbers — "
      .. "and compares two builds side by side so you can see "
      .. "what you would gain and what you would lose.")
    Block("|cffffd200Ideal Gold Overview, Live Display "
      .. "(IGOLD)|r — Goblin-grade accounting. Today's net, "
      .. "yesterday, this week and this month, every character's "
      .. "balance and the all-characters total.")
    Block("|cffffd200Ideal One-Click Purveyor, Evaluator & Net "
      .. "(IOPEN)|r — Shows whether the profession items in your "
      .. "bags are worth more disenchanted or sold — labelled "
      .. "prices on every bag tooltip, and one click to process "
      .. "them.")
    Block("|cffffd200Ideal Detailed Analysis & Threat "
      .. "Analyzer (IDATA)|r — Damage, threat and loot-roll "
      .. "meters, with threat on every nameplate.")
    Block("What changed in each build: see the What's New tab.")
    child:SetSize(514, y + 6)
  end

  -- SOP section 12 footer, final form, bottom centre.
  local foot = panel:CreateFontString(nil, "OVERLAY",
    "GameFontNormalSmall")
  foot:SetPoint("BOTTOM", panel, "BOTTOM", 0, 14)
  foot:SetWidth(524)
  foot:SetJustifyH("CENTER")
  foot:SetText("An Ideal addon by Thaxtin — "
    .. E.FULL_NAME .. " (/iecho)")
  foot:SetTextColor(0.62, 0.53, 0.36)

  E.RefreshPanel()
  ShowPage("settings")
  panel:Hide()
end

function E.TogglePanel()
  if not panel then BuildPanel() end
  if panel:IsShown() then
    panel:Hide()
  else
    E.RefreshPanel()
    panel:Show()
    ShowPage("settings")
  end
end

