-- Ideal Echoed Chat History, On Return (IECHO)
-- minimap button (hand-rolled, no libraries; IDATA/IRS
-- pattern). Left click toggles the panel, left press
-- and hold drags it around the ring (SOP section 15),
-- right click opens the mirror menu (SOP section 17:
-- Save whispers tick only, same entries as Titan).
-- Hideable from Settings only. Icon is the working
-- pick Ability_Hunter_BeastCall (the whistle: call it
-- back), never the seal; Forever-client texture proof
-- is a live-walk item.

local E = IECHO
local button, dragMoved = nil, false

local function UpdatePosition()
  if not button then return end
  local angle = math.rad(E.DB().minimapAngle or 200)
  local radius = (Minimap:GetWidth() or 0) / 2
  if radius <= 0 then radius = 80 end
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER",
    math.cos(angle) * radius, math.sin(angle) * radius)
end

function E.ApplyMinimapVisibility()
  if not button then return end
  if E.DB().minimapShow == false then
    button:Hide()
  else
    button:Show()
  end
end

local function AngleFromCursor()
  local mx, my = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = GetCursorPosition()
  cx, cy = cx / scale, cy / scale
  return math.deg((math.atan2 or math.atan)(cy - my, cx - mx))
end

function E.InitMinimap()
  if button then return end
  button = CreateFrame("Button", "IECHOMinimapButton",
    Minimap)
  button:SetSize(32, 32)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(23, 23)
  bg:SetPoint("CENTER", button, "CENTER", 0, 0)
  local icon = button:CreateTexture(nil, "ARTWORK")
  -- 20x20 = IRS square-icon geometry. 23 is IDATA's size for
  -- round-masked custom art; a square game icon at 23 touches
  -- the ring (live catch 2026-12-26, whistle).
  icon:SetSize(20, 20)
  icon:SetPoint("CENTER", button, "CENTER", 0, 0)
  icon:SetTexture(E.BUTTON_ICON)
  -- Stock square icon cropped to the round rim.
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

  button:SetHighlightTexture(
    "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetSize(54, 54)
  border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
  border:SetTexture(
    "Interface\\Minimap\\MiniMap-TrackingBorder")

  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    local lines = E.TooltipLines({
      "Left click: toggle panel",
      "Left click and hold: drag",
      "Right click: Options",
    })
    for _, line in ipairs(lines) do
      GameTooltip:AddLine(line)
    end
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave",
    function() GameTooltip:Hide() end)

  button:SetScript("OnDragStart", function(self)
    dragMoved = false
    self:SetScript("OnUpdate", function()
      local angle = AngleFromCursor()
      if math.abs(angle - (E.DB().minimapAngle or 200))
        > 1 then
        dragMoved = true
      end
      E.DB().minimapAngle = angle
      UpdatePosition()
    end)
  end)
  button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
  end)
  button:SetScript("OnClick", function(_, btn)
    if dragMoved then dragMoved = false; return end
    if btn == "RightButton" then
      if E.HideHoverTooltips then
        E.HideHoverTooltips()
      elseif GameTooltip then GameTooltip:Hide() end
      if E.ToggleMenu then E.ToggleMenu(button) end
    elseif btn == "LeftButton" and E.TogglePanel then
      E.TogglePanel()
    end
  end)

  UpdatePosition()
  E.ApplyMinimapVisibility()
end
