# Claude config

- `~/.claude/settings.json` — copy of `settings.json`
- `~/.claude/settings.local.json` — local, not tracked
- `~/.claude.json` — app state and user MCP servers, not tracked

Hook: `Stop` → `speak-summary.py`, works only with `SPEAK_SUMMARY=1`.

MCP: prefer a CLI if there is one. Claude — `claude mcp add -s user`, Codex — `~/.codex/config.toml`. Global MCP: `browseros-neo`, `comfy-mcp` (tool search keeps them cheap). Project-only servers go in that project's `.mcp.json` (godot → `~/GD/AI/ai`).
