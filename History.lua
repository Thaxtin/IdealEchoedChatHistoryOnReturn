-- Ideal Echoed Chat History, On Return (IECHO) history
-- engine. Snapshot route, peer-proven (ChatMate Forever
-- + ChatPilot code read 2026-12-26): at PLAYER_LOGOUT
-- read each permanent tab's lines back with
-- GetNumMessages / GetMessageInfo; the 8th return is
-- the chat event, which classifies whispers and
-- Battle.net exactly -- no hooks at all. Restored lines
-- carry our own word in that event slot, so the next
-- snapshot knows them again: divider and stand-down
-- lines are never re-saved, restored whispers stay
-- whispers. Colours stored per line; inline |c codes
-- and |H game links ride inside the text.
-- Never replaces Blizzard chat functions, no event
-- filters, no frame replacement.

local E = IECHO

E.MARK_EARLIER = "IECHO_EARLIER"
E.MARK_EARLIER_WHISPER = "IECHO_EARLIER_WHISPER"
E.MARK_DIVIDER = "IECHO_DIVIDER"
E.MARK_STANDDOWN = "IECHO_STANDDOWN"

local WHISPERS = {
  CHAT_MSG_WHISPER = true,
  CHAT_MSG_WHISPER_INFORM = true,
  [E.MARK_EARLIER_WHISPER] = true,
}
local BNET = {
  CHAT_MSG_BN_WHISPER = true,
  CHAT_MSG_BN_WHISPER_INFORM = true,
  CHAT_MSG_BN_INLINE_TOAST_ALERT = true,
  CHAT_MSG_BN_INLINE_TOAST_BROADCAST = true,
}
local NEVER_SAVE = {
  [E.MARK_DIVIDER] = true,
  [E.MARK_STANDDOWN] = true,
}

-- Clear boundary (Thaxtin live catch 2026-12-26):
-- clearing stored history alone resurrected on reload,
-- because the snapshot re-saved lines still sitting in
-- the live windows. At clear time we note each window's
-- message count; snapshots afterwards keep only lines
-- that arrived after the clear.
local clearedBoundary = {}
function E.MarkClearedBoundary()
  clearedBoundary = {}
  local function mark(frame)
    if frame and type(frame.GetNumMessages) == "function" then
      local ok, n = pcall(frame.GetNumMessages, frame)
      if ok and type(n) == "number"
        and not E.IsSecret(n) then
        clearedBoundary[frame] = n
      end
    end
  end
  for id = 1, E.MaxWindows() do
    mark(E.ChatWindowUsable(id))
  end
  if type(CHAT_FRAMES) == "table" then
    for _, name in ipairs(CHAT_FRAMES) do
      local frame = _G[name]
      if frame and frame.isTemporary then mark(frame) end
    end
  end
end
function E._ClearBoundaryForTest()
  clearedBoundary = {}
end

local function MaxWindows()
  local constants = Constants and Constants.ChatFrameConstants
  return (constants and constants.MaxChatWindows)
    or NUM_CHAT_WINDOWS or 10
end
E.MaxWindows = MaxWindows

-- Permanent tabs only: ChatFrame1..MaxChatWindows, in
-- use, never the combat log. Temporary whisper windows
-- are untouched (no stable identity).
function E.ChatWindowUsable(id)
  local frame = _G["ChatFrame" .. id]
  if not frame
    or type(frame.GetNumMessages) ~= "function"
    or type(frame.GetMessageInfo) ~= "function" then
    return nil
  end
  if IsCombatLog and IsCombatLog(frame) then return nil end
  if id ~= 1 and FCF_GetChatWindowInfo then
    local ok, _, _, _, _, _, _, shown, _, docked =
      pcall(FCF_GetChatWindowInfo, id)
    if ok and not shown and not docked then return nil end
  end
  return frame
end

function E.ChatWindowName(id, frame)
  if FCF_GetChatWindowInfo then
    local ok, name = pcall(FCF_GetChatWindowInfo, id)
    if ok and type(name) == "string" and name ~= ""
      and not E.IsSecret(name) then
      return name
    end
  end
  local tab = frame and frame.GetName and frame:GetName()
    and _G[frame:GetName() .. "Tab"]
  local text = tab and tab.GetText and tab:GetText()
  if type(text) == "string" and text ~= ""
    and not E.IsSecret(text) then
    return text
  end
  return "Chat " .. id
end

-- Blizzard frames hold 128 lines by default; at 250
-- stored the restore would silently truncate (Natter
-- lesson). Raise permanent frames, never lower.
function E.RaiseMaxLines(frame)
  if not frame or type(frame.SetMaxLines) ~= "function" then
    return
  end
  local current = 0
  if type(frame.GetMaxLines) == "function" then
    local ok, v = pcall(frame.GetMaxLines, frame)
    if ok and type(v) == "number" and not E.IsSecret(v) then
      current = v
    end
  end
  local target = math.max(current, E.MIN_MAX_LINES)
  if target > current then
    pcall(frame.SetMaxLines, frame, target)
  end
end

function E.RaiseAllMaxLines()
  for id = 1, MaxWindows() do
    local frame = E.ChatWindowUsable(id)
    if frame then E.RaiseMaxLines(frame) end
  end
end

-- One tab's last lines, oldest first, as
-- { t = text, r, g, b, w = true for a whisper }.
-- Secret text/colour/event lines are skipped, never
-- read further. Battle.net dropped always; whispers
-- dropped when the tick is off; our divider and
-- stand-down marks dropped always.
function E.CollectLines(frame, max, opts)
  opts = opts or {}
  local lines = {}
  local ok, count = pcall(frame.GetNumMessages, frame)
  if not ok or type(count) ~= "number"
    or E.IsSecret(count) then
    return lines
  end
  local floor = (opts.afterIndex or 0) + 1
  for index = count, floor, -1 do
    if #lines >= max then break end
    local got, text, r, g, b, _, _, _, event =
      pcall(frame.GetMessageInfo, frame, index)
    if got and type(text) == "string"
      and not E.IsSecret(text) then
      if E.IsSecret(event) or type(event) ~= "string" then
        event = nil
      end
      local colourOk = true
      for _, v in ipairs({ r, g, b }) do
        if v ~= nil and (type(v) ~= "number"
          or E.IsSecret(v)) then
          colourOk = false
        end
      end
      if colourOk then
        local whisper = event and WHISPERS[event] or false
        local keep = true
        if event and NEVER_SAVE[event] then keep = false end
        if event and BNET[event] then keep = false end
        if whisper and not opts.whispers then keep = false end
        if keep then
          lines[#lines + 1] = {
            t = text,
            r = r or 1, g = g or 1, b = b or 1,
            w = whisper or nil,
          }
        end
      end
    end
  end
  local ordered = {}
  for index = #lines, 1, -1 do
    ordered[#ordered + 1] = lines[index]
  end
  return ordered
end

-- Snapshot every usable tab into this character's saved
-- history. Standing down: nothing is read or written.
function E.Snapshot()
  if E.StandDownName() then return false end
  local key = E.CharacterKey()
  if not key then return false end
  local db = E.DB()
  local tabs = {}
  for id = 1, MaxWindows() do
    local frame = E.ChatWindowUsable(id)
    local tabName = frame and E.ChatWindowName(id, frame)
    if frame and not (type(db.tabSaveOff) == "table"
      and tabName and db.tabSaveOff[tabName]) then
      local lines = E.CollectLines(frame, E.KEEP_LINES,
        { whispers = db.saveWhispers,
          afterIndex = clearedBoundary[frame] })
      if #lines > 0 then
        tabs[id] = {
          name = tabName,
          lines = lines,
        }
      end
    end
  end
  -- Open whisper tabs (Thaxtin 2026-12-26): remembered
  -- only while both ticks are on, capped at five,
  -- Battle.net tabs never. Closed tabs are simply not
  -- here, so they stay closed.
  local whisperTabs = {}
  if db.saveWhispers and db.reopenWhisperTabs
    and type(CHAT_FRAMES) == "table" then
    for _, name in ipairs(CHAT_FRAMES) do
      local frame = _G[name]
      if frame and frame.isTemporary and frame.inUse
        and frame.chatType == "WHISPER"
        and type(frame.chatTarget) == "string"
        and frame.chatTarget ~= ""
        and not E.IsSecret(frame.chatTarget)
        and not (type(db.tabSaveOff) == "table"
          and db.tabSaveOff["W:" .. frame.chatTarget])
        and #whisperTabs < 5 then
        local lines = E.CollectLines(frame,
          E.KEEP_LINES, { whispers = true,
            afterIndex = clearedBoundary[frame] })
        if #lines > 0 then
          whisperTabs[#whisperTabs + 1] = {
            target = frame.chatTarget,
            lines = lines,
          }
        end
      end
    end
  end
  db.history[key] = { savedAt = time(), tabs = tabs,
    whisperTabs = whisperTabs }
  return true
end

-- Per-tab held counts for the Titan tooltip, whisper
-- tabs included (Thaxtin 2026-12-26).
function E.SavedBreakdown()
  local out = {}
  local key = E.CharacterKey()
  local charHist = key and E.DB().history[key]
  if type(charHist) ~= "table" then return out end
  if type(charHist.tabs) == "table" then
    local ids = {}
    for id in pairs(charHist.tabs) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b)
      return tostring(a) < tostring(b) end)
    for _, id in ipairs(ids) do
      local tab = charHist.tabs[id]
      if type(tab) == "table"
        and type(tab.lines) == "table" then
        out[#out + 1] = (tab.name or ("Chat " .. id))
          .. ": " .. #tab.lines
          .. (#tab.lines == 1 and " line" or " lines")
      end
    end
  end
  if type(charHist.whisperTabs) == "table" then
    for _, tab in ipairs(charHist.whisperTabs) do
      if type(tab) == "table"
        and type(tab.lines) == "table" then
        out[#out + 1] = "Whisper: "
          .. tostring(tab.target) .. ": "
          .. #tab.lines
          .. (#tab.lines == 1 and " line" or " lines")
      end
    end
  end
  return out
end

-- Lines currently held for this character (the stored
-- snapshot a reload/relog would restore). Titan readout.
function E.SavedLineCount()
  local key = E.CharacterKey()
  local charHist = key and E.DB().history[key]
  if type(charHist) ~= "table"
    or type(charHist.tabs) ~= "table" then return 0 end
  local n = 0
  for _, tab in pairs(charHist.tabs) do
    if type(tab) == "table" and type(tab.lines) == "table" then
      n = n + #tab.lines
    end
  end
  if type(charHist.whisperTabs) == "table" then
    for _, tab in ipairs(charHist.whisperTabs) do
      if type(tab) == "table"
        and type(tab.lines) == "table" then
        n = n + #tab.lines
      end
    end
  end
  return n
end

-- Toggle-off purge: stored whisper lines removed for
-- every character (the tick is account-wide, so the
-- promise is too).
function E.PurgeStoredWhispers()
  local db = E.DB()
  for _, charHist in pairs(db.history) do
    if type(charHist) == "table" then
      charHist.whisperTabs = nil
    end
    if type(charHist) == "table"
      and type(charHist.tabs) == "table" then
      for _, tab in pairs(charHist.tabs) do
        if type(tab) == "table"
          and type(tab.lines) == "table" then
          local kept = {}
          for _, line in ipairs(tab.lines) do
            if not (type(line) == "table" and line.w) then
              kept[#kept + 1] = line
            end
          end
          tab.lines = kept
        end
      end
    end
  end
end

-- Divider fills the chat window's width: dashes split
-- evenly either side of the words, measured against
-- that frame's own width and font each restore, so any
-- window size fits itself. Safety margin keeps the
-- line off the edge so it never wraps. Any measure
-- failure falls back to the plain one-dash form.
local measureFS = nil
local function MeasureWidth(frame, text)
  if not frame or type(frame.CreateFontString)
    ~= "function" then return nil end
  if not measureFS then
    local ok, fs = pcall(frame.CreateFontString, frame)
    if not ok or not fs then return nil end
    measureFS = fs
  end
  if type(frame.GetFont) == "function"
    and type(measureFS.SetFont) == "function" then
    local ok, font, size, flags = pcall(frame.GetFont, frame)
    if ok and font and size then
      pcall(measureFS.SetFont, measureFS, font, size, flags)
    end
  end
  if type(measureFS.SetText) ~= "function"
    or type(measureFS.GetStringWidth) ~= "function" then
    return nil
  end
  measureFS:SetText(text)
  local ok, w = pcall(measureFS.GetStringWidth, measureFS)
  if ok and type(w) == "number" and w > 0 then
    return w
  end
  return nil
end

function E.DividerText(savedAt, frame)
  -- 12-hour with AM/PM always; date joins when the
  -- restore is not from today (Thaxtin, 2026-12-27).
  local when
  if type(savedAt) == "number" and date then
    local clock = date("%I:%M %p", savedAt)
      :gsub("^0", "")
    if date("%Y-%j", savedAt) == date("%Y-%j") then
      when = clock
    else
      when = date("%b %d, ", savedAt)
        :gsub(" 0", " ") .. clock
    end
  end
  local core = when
    and (" restored chat above · " .. when .. " ")
    or " restored chat above "
  local dashes = 1
  if frame and type(frame.GetWidth) == "function" then
    local ok, frameW = pcall(frame.GetWidth, frame)
    local coreW = MeasureWidth(frame, core)
    local dashW = MeasureWidth(frame, "—")
    if ok and type(frameW) == "number" and coreW
      and dashW then
      -- 6px slack only: the 28px margin left the line
      -- visibly short of the right edge (live catch
      -- 2026-12-26). Frame width already excludes the
      -- scrollbar side in practice.
      local spare = frameW - 6 - coreW
      dashes = math.floor(spare / (2 * dashW))
      if dashes < 1 then dashes = 1 end
      if dashes > 60 then dashes = 60 end
    end
  end
  local side = string.rep("—", dashes)
  return side .. core .. side
end

local restoredThisSession = false
local standDownPrinted = false

-- Test seam: bench suite resets session guards between
-- scenarios. Never called in game.
function E._ResetSessionGuards()
  restoredThisSession = false
  standDownPrinted = false
  clearedBoundary = {}
end

local function RestoreTab(frame, saved, saveWhispers)
  local lines = {}
  for _, line in ipairs(saved.lines) do
    if type(line) == "table" and type(line.t) == "string"
      and (saveWhispers or not line.w) then
      lines[#lines + 1] = line
    end
  end
  while #lines > E.KEEP_LINES do table.remove(lines, 1) end
  if #lines == 0 then return 0 end
  local divider = E.DividerText(saved.savedAt, frame)
  local function Args(line)
    return line.t, line.r or 1, line.g or 1, line.b or 1,
      nil, nil, nil,
      line.w and E.MARK_EARLIER_WHISPER or E.MARK_EARLIER
  end
  if type(frame.BackFillMessage) == "function" then
    -- Each line lands above everything already there:
    -- divider first, then lines newest to oldest, so
    -- the restored block sits over the login lines with
    -- the divider under it.
    pcall(frame.BackFillMessage, frame, divider,
      1, 0.82, 0.35, nil, nil, nil, E.MARK_DIVIDER)
    for index = #lines, 1, -1 do
      pcall(frame.BackFillMessage, frame, Args(lines[index]))
    end
  else
    for _, line in ipairs(lines) do
      pcall(frame.AddMessage, frame, Args(line))
    end
    pcall(frame.AddMessage, frame, divider,
      1, 0.82, 0.35, nil, nil, nil, E.MARK_DIVIDER)
  end
  return #lines
end

-- Restore once per session. Standing down: no restore,
-- no SetMaxLines raise, one chat line naming the other
-- addon (the settled SOP section 18 exception).
function E.Restore()
  if restoredThisSession then return 0 end
  restoredThisSession = true
  local standDown = E.StandDownName()
  if standDown then
    if not standDownPrinted then
      standDownPrinted = true
      local frame = DEFAULT_CHAT_FRAME
        or E.ChatWindowUsable(1)
      if frame and frame.AddMessage then
        pcall(frame.AddMessage, frame,
          E.StandDownText(standDown),
          1, 0.82, 0.35, nil, nil, nil, E.MARK_STANDDOWN)
      end
    end
    return 0
  end
  E.RaiseAllMaxLines()
  local key = E.CharacterKey()
  if not key then return 0 end
  local db = E.DB()
  local charHist = db.history[key]
  if type(charHist) ~= "table"
    or type(charHist.tabs) ~= "table" then
    return 0
  end
  -- 7-day expiry, fixed: expired history is wiped.
  if type(charHist.savedAt) ~= "number"
    or time() - charHist.savedAt > E.EXPIRY_SECONDS then
    db.history[key] = nil
    return 0
  end
  -- Tab match by name first, index fallback: survives
  -- tab reorder; a renamed tab falls back to its slot.
  local byName = {}
  for id = 1, MaxWindows() do
    local frame = E.ChatWindowUsable(id)
    if frame then
      local name = E.ChatWindowName(id, frame)
      if name and not byName[name] then
        byName[name] = frame
      end
    end
  end
  local total = 0
  for id, saved in pairs(charHist.tabs) do
    if type(saved) == "table"
      and type(saved.lines) == "table" then
      local frame = (saved.name and byName[saved.name])
        or (type(id) == "number"
          and E.ChatWindowUsable(id))
      if frame then
        local tabSaved = {
          savedAt = charHist.savedAt,
          lines = saved.lines,
        }
        total = total + RestoreTab(frame, tabSaved,
          db.saveWhispers)
      end
    end
  end
  -- Reopen saved whisper tabs through Blizzard's own
  -- door, no source frame (nothing stripped from
  -- General), never stealing the selected tab. Both
  -- ticks gate it; a tab already open is reused.
  if db.saveWhispers and db.reopenWhisperTabs
    and type(charHist.whisperTabs) == "table" then
    for _, saved in ipairs(charHist.whisperTabs) do
      if type(saved) == "table"
        and type(saved.target) == "string"
        and type(saved.lines) == "table" then
        local frame = nil
        if type(CHAT_FRAMES) == "table" then
          for _, name in ipairs(CHAT_FRAMES) do
            local f = _G[name]
            if f and f.isTemporary and f.inUse
              and f.chatType == "WHISPER"
              and f.chatTarget == saved.target then
              frame = f
              break
            end
          end
        end
        if not frame
          and type(FCF_OpenTemporaryWindow) == "function" then
          local ok, opened = pcall(
            FCF_OpenTemporaryWindow, "WHISPER",
            saved.target, nil, false)
          if ok then frame = opened end
        end
        if frame then
          E.RaiseMaxLines(frame)
          total = total + RestoreTab(frame, {
            savedAt = charHist.savedAt,
            lines = saved.lines,
          }, true)
        end
      end
    end
  end
  return total
end

local ev = CreateFrame("Frame")
local function SafeRegister(event)
  pcall(ev.RegisterEvent, ev, event)
end
SafeRegister("PLAYER_ENTERING_WORLD")
SafeRegister("PLAYER_LOGOUT")
ev:SetScript("OnEvent", function(_, event, isLogin, isReload)
  if event == "PLAYER_LOGOUT" then
    pcall(E.Snapshot)
  elseif event == "PLAYER_ENTERING_WORLD"
    and (isLogin or isReload) then
    -- One second later, once the game has set its chat
    -- tabs up (Thaxtin 2027-01-01: instant restore
    -- overlapped General into the whisper tab and ate
    -- the tab; ChatMate shape, longer settle).
    if C_Timer and C_Timer.After then
      C_Timer.After(1, function()
        if E.IsTestBuild and DEFAULT_CHAT_FRAME then
          DEFAULT_CHAT_FRAME:AddMessage(
            "|cffffd200TEST BUILD RUNNING: IECHO "
            .. E.VERSION .. "|r")
        end
        pcall(E.ApplyFade) pcall(E.ApplyHoverBackground) pcall(E.Restore)
      end)
    else
      pcall(E.ApplyFade) pcall(E.ApplyHoverBackground)
      pcall(E.Restore)
    end
  end
end)
