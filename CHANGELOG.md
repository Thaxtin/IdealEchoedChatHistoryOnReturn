# Changelog

## 1.0.3
- Restore waits a second for chat tabs to settle: no overlapped lines, whisper tab reopens.

## 1.0.2
- New tick "Chat background on hover" (default on): instant, stronger hover background; off restores stock.
- Banner title shrinks sooner so version clears the close button.

## 1.0.1
- Divider: AM/PM always, date when restored chat is not from today.
- About gold boxes: mouse-up re-selects the address.
- New tick "Keep chat lines longer" (default on): chat lines stay visible 10 minutes instead of fading at 2 and leaving holes; off restores stock.

## 1.0.0 (2026-12-26, first published release)

- Coloured chat restore after reload and relog, gold divider,
  whisper tabs reopen, per-tab recording control, Titan line
  count with per-tab breakdown, Clear that sticks.

## 0.1.15 (2026-12-26, unpublished)

- Clear saved history now sticks: lines already in
  your windows at clear time never re-save on the next
  reload; only chat after the clear is kept.

## 0.1.14 (2026-12-26, unpublished)

- Clear-history confirm popup carries the IECHO bubble
  icon centred on its banner, IMOB/IDATA popup shape.
- Tooltip breakdown grammar: "1 line", not "1 lines".

## 0.1.13 (2026-12-26, unpublished)

- Titan tooltip breaks the held-lines count down per tab,
  whisper tabs included.

## 0.1.12 (2026-12-26, unpublished)

- Open whisper tabs now appear in the Record this tab
  dropdown as "Whisper: <name>", with their own Save it
  choice per person.

## 0.1.11 (2026-12-26, unpublished)

- Per-tab choice is now an ever-changing dropdown of your
  current tabs plus one Save it tick, so any tab count
  fits the same panel.

## 0.1.10 (2026-12-26, unpublished)

- One tick per chat tab in Settings: choose which tabs get
  recorded, all on by default, Combat Log never listed.
  Turning a tab off drops its stored history at once.

## 0.1.9 (2026-12-26, unpublished)

- Whisper tabs reopen on login/reload with their conversation
  restored (up to five, Battle.net never). New panel tick
  "Reopen whisper tabs", on by default; Save whispers off
  also stops it.

## 0.1.8 (2026-12-26, unpublished)

- Icon recoloured ice blue on deep navy (Thaxtin pick from
  six colourways; in-game icons stay distinct per addon).

## 0.1.7 (2026-12-26, unpublished)

- New custom minimap/Titan icon: gold speech bubble with echo
  arcs on a dark disc, drawn centred. The stock whistle sat
  off-centre in its square no matter the size.

## 0.1.6 (2026-12-26, unpublished)

- Titan readout text now actually shows: Titan keeps its own
  copy of the feed text and drops early updates, so IECHO
  writes that copy directly (ITCH-proven mechanism).

## 0.1.5 (2026-12-26, unpublished)

- Gold divider now truly fills the chat window width (safety
  margin cut; it was stopping short of the right edge).
- Minimap button gains the family highlight (SOP section 22).

## 0.1.4 (2026-12-26, unpublished)

- Titan readout now shows how many lines are held for this
  character (IECHO: 183 lines).
- Right-click menus drop "Open the panel" — left click already
  opens it. Save whispers tick stays.

## 0.1.3 (2026-12-26, unpublished)

- Minimap whistle now sits inside its ring (icon sized to the
  family square-icon geometry instead of touching the border).

## 0.1.2 (2026-12-26, unpublished)

- About page family list now includes Ideal Detailed Analysis &
  Threat Analyzer (IDATA).

## 0.1.1 (2026-12-26, unpublished)

- The gold divider now fills the chat window's full width, dashes
  measured to each window so any size fits itself.

## 0.1.0 (2026-12-26, unpublished first build)

- First build. Coloured in-window restore of the last 250 lines per
  permanent chat tab after /reload and relog, gold divider under the
  restored lines.
- Whispers saved by default with one tick to exclude them (turning it off
  purges stored whispers); Battle.net whispers never saved.
- 7-day expiry, per-character storage, combat log untouched.
- Stands down for ChatMate and Chattynator with one chat line per login
  naming the other addon; identical words in panel and tooltip.
- Family panel (Settings / What's New / About), minimap and Titan buttons
  with mirror menus and tooltips, /iecho slash command.
