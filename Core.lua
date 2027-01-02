-- Ideal Echoed Chat History, On Return (IECHO)
-- Restore-only chat history: coloured lines back in their
-- tabs after a reload or relog, gold divider under them.
-- No copy window, no frame replacement, no helpers.
-- Chat output: nothing prints on its own initiative
-- (SOP section 18) except the settled stand-down line,
-- once per login while another history addon is keeping
-- chat, and answers to the player's own /iecho command.

IECHO = IECHO or {}
local E = IECHO

E.FULL_NAME = "Ideal Echoed Chat History, On Return"
-- Own folder from the load vararg: T staging folder
-- differs from live, hardcoded name read live toc
-- version on test builds (Thaxtin 2027-01-01).
local ADDON_NAME = ...
E.ADDON_FOLDER = type(ADDON_NAME) == "string"
  and ADDON_NAME ~= "" and ADDON_NAME
  or "IdealEchoedChatHistoryOnReturn"
E.HOOK = "/reload — You mean your chat didn't get the memo?"
E.SUBTITLE = "Your chat, back in colour after a reload."
E.BUTTON_ICON = "Interface\\AddOns\\"
  .. "IdealEchoedChatHistoryOnReturn\\IECHOBubble"
E.KEEP_LINES = 250
E.EXPIRY_SECONDS = 7 * 24 * 60 * 60
E.MIN_MAX_LINES = 512

-- Version read from the .toc metadata, never hand-typed
-- in code (suite row 13).
local function TocVersion()
  local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata)
    or GetAddOnMetadata
  if type(getMeta) == "function" then
    local ok, v = pcall(getMeta, E.ADDON_FOLDER, "Version")
    if ok and type(v) == "string" and v ~= "" then
      return v
    end
  end
  return ""
end
E.VERSION = TocVersion()
-- Test-build tell (SOP section 27): active only while
-- the toc version carries -T; publish drops the T and
-- the marker goes dark with it.
E.IsTestBuild = E.VERSION:sub(-2) == "-T"

-- Secret-value guard (converged peer shape): pcall so a
-- missing/odd client function can never break a read.
function E.IsSecret(v)
  if type(issecretvalue) ~= "function" then return false end
  local ok, secret = pcall(issecretvalue, v)
  return ok and secret == true
end
function E.Readable(v)
  return v ~= nil and not E.IsSecret(v)
end

-- John Proof defaults (brief ledger 17): restore on,
-- 250 per tab, whispers saved, Battle.net never, 7-day
-- expiry, minimap button shown, zero setup. The numbers
-- are fixed in code; stored choices are the whisper
-- tick, reopen-whisper-tabs tick, per-tab recording
-- opt-outs, and the minimap button.
local DEFAULTS = {
  saveWhispers = true,
  reopenWhisperTabs = true,
  keepLinesLonger = true,
  hoverBackground = true,
  minimapShow = true,
  minimapAngle = 200,
}
E.DEFAULTS = DEFAULTS

local dbInitializedFor = nil
function E.DB()
  local db = IdealEchoedChatHistoryOnReturnDB or {}
  IdealEchoedChatHistoryOnReturnDB = db
  if dbInitializedFor == db then return db end
  for k, v in pairs(DEFAULTS) do
    if db[k] == nil then db[k] = v end
  end
  if type(db.history) ~= "table" then db.history = {} end
  dbInitializedFor = db
  return db
end

-- Chat fade (Thaxtin 2026-12-27): stock lines fade
-- invisible after 120s but keep their space, leaving
-- holes mid-conversation. Tick on (default) holds
-- every chat frame at 600s; off restores stock 120s
-- (Blizzard ChatFrameOverrides.lua:2 SetTimeVisible).
function E.ApplyFade()
  local secs = E.DB().keepLinesLonger ~= false
    and 600 or 120
  local seen = {}
  local function Apply(frame)
    if frame and not seen[frame]
      and type(frame.SetTimeVisible) == "function" then
      seen[frame] = true
      pcall(frame.SetTimeVisible, frame, secs)
    end
  end
  for id = 1, (E.MaxWindows and E.MaxWindows() or 10) do
    Apply(_G["ChatFrame" .. id])
  end
  if type(CHAT_FRAMES) == "table" then
    for _, name in ipairs(CHAT_FRAMES) do
      Apply(_G[name])
    end
  end
end
-- Hover background (Thaxtin 2026-12-28): stock hover
-- fade exists but is finicky -- mouse must sit still
-- 0.2s, background only 25%, 1s to leave (Blizzard
-- FloatingChatFrame.lua:9-10,22,1236-1244,1305-1350).
-- Tick on (default): instant, 60%, quick leave. Off
-- restores stock numbers exactly. Prat peer carries
-- separate mouseover alpha the same way.
function E.ApplyHoverBackground()
  local on = E.DB().hoverBackground ~= false
  DEFAULT_CHATFRAME_ALPHA = on and 0.6 or 0.25
  CHAT_TAB_SHOW_DELAY = on and 0 or 0.2
  CHAT_TAB_HIDE_DELAY = on and 0.2 or 1
end
function E.SetHoverBackground(on)
  E.DB().hoverBackground = on and true or false
  E.ApplyHoverBackground()
  if E.RefreshPanel then E.RefreshPanel() end
end
function E.SetKeepLinesLonger(on)
  E.DB().keepLinesLonger = on and true or false
  E.ApplyFade()
  if E.RefreshPanel then E.RefreshPanel() end
end

-- Per-character storage key: Name-Realm, spaces stripped
-- (ChatPilot keyed name only and collided across realms;
-- brief ledger 10).
function E.CharacterKey()
  local name = UnitName and UnitName("player")
  local realm = GetRealmName and GetRealmName()
  if not E.Readable(name) or type(name) ~= "string"
    or name == "" then
    return nil
  end
  if not E.Readable(realm) or type(realm) ~= "string" then
    realm = ""
  end
  return name .. "-" .. realm:gsub("%s+", "")
end

-- Stand-down (brief ledger 12; expanded Thaxtin
-- 2026-12-26): Forever addons that restore chat history
-- in-window (or their replacement frame) ON by default,
-- folders verified in research/standdown-sweep-20261226.md.
-- Opt-in/off-by-default history (NatterForever,
-- ForeverTools, WoWForeverSuite, Leatrix_Plus et al.) is
-- deliberately NOT a trigger: standing down on presence
-- would kill IECHO for players who never enabled theirs.
-- CCat is copy-window only, also not a trigger.
local STAND_DOWN = {
  { folder = "ChatMate", display = "ChatMate" },
  { folder = "Chattynator", display = "Chattynator" },
  { folder = "ChatterNatter", display = "ChatterNatter" },
  { folder = "ChatPilot", display = "ChatPilot Forever" },
  { folder = "DansChat", display = "Dan's Chat" },
  { folder = "Glassy", display = "Glassy" },
  { folder = "Prat-3.0", display = "Prat 3.0" },
  { folder = "EllesmereUIChat", display = "EllesmereUI Chat" },
  { folder = "ElvUI", display = "ElvUI" },
  { folder = "Everchat", display = "Everchat" },
  { folder = "MessengerChat", display = "Messenger Chat" },
  { folder = "ForeverDB_Chat", display = "FDB Chat" },
  { folder = "BazChat", display = "BazChat" },
}
E.STAND_DOWN_LIST = STAND_DOWN

local function AddOnLoaded(folder)
  local fn = (C_AddOns and C_AddOns.IsAddOnLoaded)
    or IsAddOnLoaded
  if type(fn) ~= "function" then return false end
  local ok, loaded = pcall(fn, folder)
  return ok and loaded == true
end

-- Display name of the addon we stand down for, or nil.
function E.StandDownName()
  for _, entry in ipairs(STAND_DOWN) do
    if AddOnLoaded(entry.folder) then
      return entry.display
    end
  end
  return nil
end

-- The one settled chat line (Thaxtin 2026-12-26: chat is
-- the project, so the notice lives in chat). Identical
-- words in chat, panel and tooltip.
function E.StandDownText(display)
  return "IECHO standing down — " .. display
    .. " is already keeping your chat history, so "
    .. "nothing gets restored twice. Turn its history "
    .. "off, or disable one of us."
end

-- Slash-command answers only (player action, SOP 18).
function E.Print(msg)
  local f = DEFAULT_CHAT_FRAME
  if f and f.AddMessage then
    f:AddMessage("|cffffd200IECHO|r " .. tostring(msg))
  end
end

-- Single write path for the whisper tick: panel tick and
-- both right-click menus land here (mirror standard,
-- SOP section 17). Turning it off purges stored whisper
-- lines at once, so the tick never lies about lines
-- saved while it was on.
function E.SetSaveWhispers(on)
  local db = E.DB()
  db.saveWhispers = on and true or false
  if not db.saveWhispers and E.PurgeStoredWhispers then
    E.PurgeStoredWhispers()
  end
  if E.RefreshPanel then E.RefreshPanel() end
  if E.RefreshBroker then E.RefreshBroker() end
end

-- Per-tab save tick (Thaxtin 2026-12-26): every tab
-- defaults on; turning one off stops recording it and
-- drops its stored history at once.
function E.SetTabSave(name, on)
  if type(name) ~= "string" or name == "" then return end
  local db = E.DB()
  if type(db.tabSaveOff) ~= "table" then
    db.tabSaveOff = {}
  end
  db.tabSaveOff[name] = (not on) and true or nil
  if not on then
    for _, charHist in pairs(db.history) do
      if type(charHist) == "table"
        and type(charHist.tabs) == "table" then
        for id, tab in pairs(charHist.tabs) do
          if type(tab) == "table" and tab.name == name then
            charHist.tabs[id] = nil
          end
        end
        if type(charHist.whisperTabs) == "table" then
          for i = #charHist.whisperTabs, 1, -1 do
            local tab = charHist.whisperTabs[i]
            if type(tab) == "table"
              and ("W:" .. tostring(tab.target)) == name then
              table.remove(charHist.whisperTabs, i)
            end
          end
        end
      end
    end
  end
  if E.RefreshPanel then E.RefreshPanel() end
  if E.RefreshBroker then E.RefreshBroker() end
end

-- Clear saved history for THIS character only. The panel
-- confirm gate is the only caller and passes true; any
-- other call is refused (suite row 11).
function E.ClearHistory(confirmed)
  if confirmed ~= true then return false end
  local key = E.CharacterKey()
  if not key then return false end
  E.DB().history[key] = nil
  if E.MarkClearedBoundary then
    E.MarkClearedBoundary()
  end
  if E.RefreshPanel then E.RefreshPanel() end
  if E.RefreshBroker then E.RefreshBroker() end
  return true
end

local ev = CreateFrame("Frame")
local function SafeRegister(event)
  pcall(ev.RegisterEvent, ev, event)
end
SafeRegister("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    E.DB()
    if E.InitMinimap then E.InitMinimap() end
    if E.InitBroker then E.InitBroker() end
  end
end)

SLASH_IECHO1 = "/iecho"
SlashCmdList.IECHO = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "help" then
    E.Print("/iecho opens the panel. Your last "
      .. E.KEEP_LINES .. " lines per tab come back, "
      .. "in colour, after a reload or relog.")
  else
    if E.TogglePanel then E.TogglePanel() end
  end
end
