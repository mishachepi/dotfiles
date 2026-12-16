---
name: sigame-host
disable-model-invocation: true
description: Run a SIGame «Своя игра» party on the user's local self-hosted server and drive the game in the browser — start/check the Docker server, create a room, upload a .siq, set the user up as showman (ведущий) with ×0.5/×2 judging, give invite and Viewer links for the projector, add player seats, restart from scratch, return a dropped host. Use whenever the user says запусти игру/сервер, создай комнату, дай ссылку, я ведущий, я вылетел, рестартани, добавь игрока — anything about playing a pack, not building it (that is sigame-pack).
---

# SIGame host

Reference docs:

- `~/quiz_creation/04-server.md` — the Docker server, why `PublicUrl` and `0.0.0.0` matter
- `~/quiz_creation/05-game-settings.md` — room tabs, exact checkbox/time indices for each mode, host-mode behaviour

## Before starting the server

Ask whether the user is on a trusted network if they haven't said so this session. The server listens on the LAN; the user once said «не запускай сервер, я не в доверенной сети». Packs and games never go to the official SIGame server.

## Server

```bash
~/.claude/skills/sigame-host/scripts/server.sh status   # colima, container, PublicUrl vs current LAN IP, /health
~/.claude/skills/sigame-host/scripts/server.sh start    # starts; recreates the container if the LAN IP changed
```

The LAN IP changes between networks. Recreating the container wipes all rooms and uploaded packs, so never recreate during a game.

## Room (browser neo)

Load the browseros-neo skill first. Open your own tab at `http://<LAN_IP>:5080/` (not localhost: the invite link is built from the page address). A new origin shows «Server license»; the user ticks Accept themselves — ask them, don't click it.

The client is a canvas-heavy SPA; snapshots are poor. Work by screenshot, click by `innerText` via `evaluate_in_page`, set inputs and selects with the native value setter plus `input`/`change` events.

New game → tabs Room / Rules / Time:

1. Room: Name = pack title; My role per mode (below). Pack upload: 📂 icon → «File with questions…» → `upload` with the .siq path. If upload says «No file chooser pending», the dialog layout moved — re-screenshot and click again.
2. Rules and Time: set by index per `05-game-settings.md`.
3. Create. The page URL is now `?gameId=N&host=...` — that is the invite link for players and for Viewer.

Modes:

- User hosts (showman): My role Showman, Oral game on, players' actions in oral off, Managed game on, right answers to showman on, appellations off, Pressing button 7 s, Showman decisions 120 s.
- No host: My role Player, Oral off, Managed off, appellations on, Pressing button 7 s.

## During the game

- Two windows: the host window (neo tab) on the second monitor, Viewer on the projector — same invite link opened in another browser (e.g. Safari) with role Viewer.
- Judging Да / ×0.5 / ×2 / Нет appears only after a seated player presses the button. Stake questions have no multipliers (engine rule).
- More seats: 👤+ in the host window. Players join by the invite link.
- No restart button. «С нуля» = new room with the same settings (re-upload the pack). Within a game the host can move rounds ◀ ▶ and edit scores.
- Host dropped: open the invite link with the same name, pick Showman — scores and board are kept.
- A tab with a running game that the user took over or owns: don't touch it unless asked. If neo says the person took over the page, stop and ask.

## Reply to the user

Short: what is running, the invite link, the Viewer link (same link, role Viewer), and anything they must click themselves (license, Join).
