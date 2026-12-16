# Claude config

- `~/.claude/settings.json` — copy of `settings.json`
- `~/.claude/settings.local.json` — local, not tracked
- `~/.claude.json` — app state and user MCP servers, not tracked

Hook: `Stop` → `speak-summary.py`, works only with `SPEAK_SUMMARY=1`.

MCP: prefer a CLI if there is one. Claude — `claude mcp add -s user`, Codex — `~/.codex/config.toml`. Global MCP is `browseros-neo` only; project ones are kits ([../SETUP.md](../SETUP.md#kits)).
