-- Ideal Echoed Chat History, On Return (IECHO) Titan
-- surface (Family Panel SOP sections 15-17, 19; IDATA
-- shipped mechanism adopted): LibDataBroker feed for
-- Titan Panel, one shared tooltip composer and one
-- shared right-click menu model for minimap + Titan.
-- Left click toggles the panel on both; right click
-- opens the mirror menu (Save whispers tick only;
-- left click already opens the panel, Thaxtin
-- 2026-12-26). Minimap hide tick lives in Settings
-- only, never in either menu. Self-guards to a no-op
-- when Titan/LibDataBroker is absent.

local E = IECHO
local NAME = E.FULL_NAME
local feedObject = nil

-- Shared tooltip lines (SOP section 19): acronym +
-- version header, live-state information block, click
-- lines. Embedded colours so every host renders
-- identically. While standing down the information
-- block is the stand-down words, identical to chat
-- and panel.
-- Family colour scheme (AGENTS 2026-12-24): header
-- gold, information cream, click lines grey, embedded
-- in the shared lines so every host renders identical.
local CREAM = "|cffebe6d6"
local function LineWord(n)
  return n == 1 and "1 line" or (n .. " lines")
end
E.LineWord = LineWord

function E.TooltipLines(clickLines)
  local lines = {
    "|cffffd200IECHO " .. E.VERSION .. "|r",
  }
  local standDown = E.StandDownName()
  if standDown then
    lines[#lines + 1] = CREAM
      .. E.StandDownText(standDown) .. "|r"
  else
    lines[#lines + 1] = CREAM .. "Holding: "
      .. LineWord(E.SavedLineCount())
      .. " for this character|r"
    for _, line in ipairs(E.SavedBreakdown()) do
      lines[#lines + 1] = CREAM .. "  " .. line .. "|r"
    end
    lines[#lines + 1] = CREAM .. "Keeping: last "
      .. E.KEEP_LINES .. " lines per tab|r"
    lines[#lines + 1] = CREAM .. "Whispers: "
      .. (E.DB().saveWhispers and "saved" or "not saved")
      .. "|r"
  end
  for _, line in ipairs(clickLines or {}) do
    lines[#lines + 1] = "|cffb3b3b3" .. line .. "|r"
  end
  return lines
end

-- Hover-away rule: a right click closes BOTH hover
-- tooltips the moment it lands, before either menu
-- opens (Titan's hover is TitanPanelTooltip).
function E.HideHoverTooltips()
  for _, name in ipairs({ "TitanPanelTooltip",
      "GameTooltip" }) do
    local tip = _G[name]
    if tip and type(tip.Hide) == "function" then
      pcall(tip.Hide, tip)
    end
  end
end

-- Mirror menu model (SOP section 17): the frequent
-- tick only, same entries both surfaces. No Open entry
-- -- left click already opens the panel (Thaxtin
-- 2026-12-26). The tick writes exactly what the panel
-- tick writes.
function E.MenuModel()
  return {
    { kind = "whispers", label = "Save whispers",
      selected = E.DB().saveWhispers == true },
    { kind = "fade", label = "Keep chat lines longer",
      selected = E.DB().keepLinesLonger == true },
    { kind = "hover", label = "Chat background on hover",
      selected = E.DB().hoverBackground ~= false },
  }
end

local function MenuAction(entry)
  if entry.kind == "whispers" then
    E.SetSaveWhispers(not E.DB().saveWhispers)
  elseif entry.kind == "fade" then
    E.SetKeepLinesLonger(not E.DB().keepLinesLonger)
  elseif entry.kind == "hover" then
    E.SetHoverBackground(E.DB().hoverBackground == false)
  end
end
E.MenuAction = MenuAction

-- Minimap dropdown: own entries only, no Titan
-- standard block (the one sanctioned difference).
local dropdown = nil
local function DressMenuBackdrop()
  local list = _G.DropDownList1
  local bg = list and list.MenuBackdrop
  if bg and bg.SetBackdropColor then
    if not E._menuBackdropOrig then
      E._menuBackdropOrig = { bg:GetBackdropColor() }
      list:HookScript("OnHide", function()
        local o = E._menuBackdropOrig
        if o and bg.SetBackdropColor then
          bg:SetBackdropColor(o[1], o[2], o[3], o[4])
        end
      end)
    end
    bg:SetBackdropColor(0.04, 0.04, 0.04, 0.97)
  end
end

-- Menu stands until pick/outside click, no timeout
-- (Thaxtin 2027-01-01, both surfaces): stock dropdown
-- OnUpdate auto-hides; park while open, restore on hide.
local function ParkMenuTimeout()
  local list = _G.DropDownList1
  if list and list:IsShown() then
    if not E._menuOnUpdate then
      E._menuOnUpdate = list:GetScript("OnUpdate")
      list:HookScript("OnHide", function()
        if E._menuOnUpdate then
          list:SetScript("OnUpdate", E._menuOnUpdate)
          E._menuOnUpdate = nil
        end
      end)
    end
    list:SetScript("OnUpdate", nil)
  end
end

function E.ToggleMenu(anchor)
  E.HideHoverTooltips()
  if not dropdown then
    dropdown = CreateFrame("Frame", "IECHOMenu",
      UIParent, "UIDropDownMenuTemplate")
  end
  UIDropDownMenu_Initialize(dropdown, function(_, level)
    if level ~= 1 then return end
    for _, entry in ipairs(E.MenuModel()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text = "|cffebe6d6" .. entry.label .. "|r"
      info.checked = entry.selected
      info.notCheckable = entry.notCheckable == true
      info.isNotRadio = true
      info.keepShownOnClick = true
      local e = entry
      info.func = function() MenuAction(e) end
      UIDropDownMenu_AddButton(info, level)
    end
  end, "MENU")
  ToggleDropDownMenu(1, nil, dropdown, anchor, 0, 0)
  DressMenuBackdrop()
  ParkMenuTimeout()
end

-- Titan menu prepare: gold full-name title, own
-- entries, then AddControlVars last so Titan's
-- standard block survives whole.
local function PrepareTitanMenu()
  E.HideHoverTooltips()
  local addTitle = _G.TitanPanelRightClickMenu_AddTitle
  local addButton = _G.TitanPanelRightClickMenu_AddButton
  if type(addTitle) == "function" then
    pcall(addTitle, NAME)
  end
  for _, entry in ipairs(E.MenuModel()) do
    local e = entry
    if type(addButton) == "function" then
      pcall(addButton, {
        text = "|cffebe6d6" .. entry.label .. "|r",
        checked = entry.selected,
        notCheckable = entry.notCheckable == true,
        isNotRadio = true,
        keepShownOnClick = true,
        func = function() MenuAction(e) end,
      })
    end
  end
  local addControl =
    _G.TitanPanelRightClickMenu_AddControlVars
  if type(addControl) == "function" then
    pcall(addControl, NAME)
  end
end

local function EnsureIdealCategory()
  local cats = _G.TITAN_PANEL_BUTTONS_PLUGIN_CATEGORY
  if type(cats) == "table" then
    local found = false
    for _, c in ipairs(cats) do
      if c == "Ideal" then found = true end
    end
    if not found then cats[#cats + 1] = "Ideal" end
  end
end

-- Titan registry patch: full name in the plugin list,
-- prepare function for the right-click menu.
local function FixTitanRegistry()
  local frame = _G["TitanPanel" .. NAME .. "Button"]
  local registry = frame and frame.registry
  if type(registry) == "table" then
    registry.menuText = NAME
    registry.menuText_NC = NAME
    registry.menuTextFunction = PrepareTitanMenu
  end
end

-- Titan does not read the LDB object when it draws:
-- TitanLDB copies label/text into the registry's
-- LDBVariables and updates that copy only from the
-- attribute-changed callback, dropping changes that
-- land before Titan's entering-world init finishes.
-- LDB then suppresses same-value reassignments, so a
-- blank copy sits blank (ITCH 1.0.33 live catch,
-- mechanism adopted). Write Titan's copy directly
-- when it differs and ask for a redraw.
local function SyncTitanDisplay(label, text)
  local tg = _G.Titan_G
  local plugins = tg and tg.plugins
  if not plugins or type(plugins.Get) ~= "function" then
    return
  end
  local ok, plugin = pcall(plugins.Get, NAME)
  if not ok or type(plugin) ~= "table" then return end
  local ldb = plugin.LDBVariables
  if type(ldb) ~= "table" then return end
  if ldb.text == text and ldb.label == label then return end
  ldb.text = text
  ldb.label = label
  if type(plugins.UpdateButton) == "function" then
    pcall(plugins.UpdateButton, NAME)
  end
end

function E.RefreshBroker()
  if feedObject then
    local text = LineWord(E.SavedLineCount())
    feedObject.label = E.IsTestBuild and "IECHO |cffff0000T|r" or "IECHO"
    feedObject.text = text
    SyncTitanDisplay(feedObject.label, text)
  end
  FixTitanRegistry()
end

-- Safe LDB registration: colon calls only, pcall
-- guarded (IDATA/IMAGE peer shape).
local function RegisterFeed(ldb, name, attrs)
  if type(ldb) ~= "table" then return nil end
  if type(ldb.GetDataObjectByName) == "function" then
    local ok, existing = pcall(
      ldb.GetDataObjectByName, ldb, name)
    if ok and existing then return existing end
  end
  if type(ldb.NewDataObject) ~= "function" then
    return nil
  end
  local ok, obj = pcall(ldb.NewDataObject, ldb, name, attrs)
  if ok then return obj end
  return nil
end

function E.InitBroker()
  if feedObject then E.RefreshBroker() return end
  local libStub = _G.LibStub
  if type(libStub) ~= "function"
    and type(libStub) ~= "table" then return end
  local ok, ldb = pcall(libStub, "LibDataBroker-1.1", true)
  if not ok or not ldb then return end
  EnsureIdealCategory()
  feedObject = RegisterFeed(ldb, NAME, {
    type = "data source",
    category = "Ideal",
    tocname = E.ADDON_FOLDER,
    label = E.IsTestBuild and "IECHO |cffff0000T|r" or "IECHO",
    text = LineWord(E.SavedLineCount()),
    icon = E.BUTTON_ICON,
    OnClick = function(frame, button)
      if button == "RightButton" then
        FixTitanRegistry()
        E.HideHoverTooltips()
        local toggle = _G.TitanPanelRightClickMenu_Toggle
        if type(toggle) == "function" and frame then
          pcall(toggle, frame)
          DressMenuBackdrop()
          ParkMenuTimeout()
        else
          E.ToggleMenu(frame)
        end
      elseif button == "LeftButton" and E.TogglePanel then
        E.TogglePanel()
      end
    end,
    OnTooltipShow = function(tooltip)
      local lines = E.TooltipLines({
        "Left click: toggle panel",
        "Right click: Options",
      })
      for _, line in ipairs(lines) do
        tooltip:AddLine(line)
      end
    end,
  })
  if not feedObject then return end
  E.RefreshBroker()
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    FixTitanRegistry()
    E.RefreshBroker()
    if C_Timer and C_Timer.After then
      C_Timer.After(2, E.RefreshBroker)
      C_Timer.After(10, E.RefreshBroker)
    end
  end)
end
