# Ideal Echoed Chat History, On Return

Status: version 1.0.0. Changes: see the changelog (CHANGELOG.md).

/reload — You mean your chat didn't get the memo?

Lightweight, designed specifically for WoW Forever — not a port — and
works out of the box on sensible defaults: install it and your chat is
simply back. If you like to tinker, the few choices that matter are one
small panel away.

## Description

### What it does

Restores your chat history in the chat window after a reload or relog — in
colour, with a gold divider marking where restored lines end and live chat
begins. The one that only does this: no copy window, no frame replacement,
no themes, no helpers.

### Features

- Last 250 lines per permanent chat tab, restored after /reload and relog
- Coloured exactly as they were, sitting above the login lines
- Whispers saved by default; one tick turns them off, and turning it off
  also wipes whispers already saved
- Battle.net whispers are never saved
- History expires after 7 days, so a weekend player's Sunday guild chat is
  still there on Friday
- Open whisper tabs come back too: up to five reopen on login with the
  conversation restored (one tick turns that off; closed tabs stay closed)
- Per character; combat log never saved
- Record any tab or not: a dropdown lists your current tabs — permanent
  and whisper — and one tick decides for the tab you pick; turning one
  off drops its saved history at once
- Keep chat lines longer (default on): lines stay visible 10 minutes
  instead of fading invisible at 2 and leaving holes in the window;
  one tick restores the stock fade
- Chat background on hover (default on): instant, stronger hover
  background than stock's finicky fade-in; one tick restores stock
- Titan Panel readout shows how many lines are held for your character,
  with a per-tab breakdown in the tooltip
- Clear saved history really clears: chat already in your windows never
  comes back on the next reload
- Stands down with one explanatory chat line if another addon that restores
  chat history by default is already loaded (ChatMate, Chattynator,
  ChatterNatter, ChatPilot Forever, Dan's Chat, Glassy, Prat 3.0,
  EllesmereUI Chat, ElvUI, Everchat, Messenger Chat, FDB Chat or BazChat),
  so nothing is ever restored twice

### How it works

Install and forget. Open with /iecho, the minimap button, or the Titan
Panel readout. The panel holds the Save whispers tick, the Reopen whisper
tabs tick, the Record-this-tab dropdown, and a Clear saved history
button — that is the whole settings surface.

Saved chat is stored as plain text on your own computer, whispers included
while the Save whispers tick is on. Lines the game flags secret (instances,
dungeons, PvP) cannot be read by any addon and will not restore. A crash
loses that session's chat.

Download and unzip into your World of Warcraft Forever folder's
Interface\\AddOns directory, then enable Ideal Echoed Chat History, On
Return in the addons list at the character screen.

## The Ideal Family

Every Ideal addon by Thaxtin: https://www.curseforge.com/members/IdealThaxtin

- Ideal Reminder System (IRS) — Buff, weapon-enchant and item reminders for WoW Forever. Auto class presets, party Soulstone tracking, and click-to-add custom reminders — no IDs to type.
- Ideal Dungeon Level Explorer (IDLE) — dungeon timing at a glance: the level you can pick up ALL of a dungeon's quests, and the level you can realistically complete them all. Opens from its minimap button (the Dungeon Finder eye).
- Ideal Monster Observation Bank (IMOB) — Quietly learns the truth about WoW Forever mobs — what they cast, what they drop, and whether they run — from real fights, and banks it for your tooltips.
- Ideal Talent Comparison Helper (ITCH) — Shows you, in plain English, exactly what a talent or Legacy build does — every effect, with real numbers — and compares two builds side by side so you can see what you would gain and what you would lose.
- Ideal Gold Overview, Live Display (IGOLD) — Goblin-grade accounting. Today's net, yesterday, this week and this month, every character's balance and the all-characters total.
- Ideal One-Click Purveyor, Evaluator & Net (IOPEN) — Shows whether the profession items in your bags are worth more disenchanted or sold — labelled prices on every bag tooltip, and one click to process them.
- Ideal Detailed Analysis & Threat Analyzer (IDATA) — Damage, threat and loot-roll meters, with threat on every nameplate.

## Bug Report Template

```
Reporting a problem? Copy this and fill it in — and post it in CurseForge Comments:
Version:
What happened:
What you expected instead:
Screenshot or error text, if you have it:
Which tab (General, Guild, whisper, other):
Reload or relog:
```
