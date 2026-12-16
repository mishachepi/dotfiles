# agents

Claude Code, Codex, pi.

- `AGENTS.md` — global instructions for all three
- `skills/` — my skills
- `claude/` — Claude settings, statusline, hooks, output styles
- `kits/` — Claude plugins loaded per session, not globally
- `link.sh` — symlinks everything into place

## Install

```bash
curl -fsSL https://claude.ai/install.sh | bash
brew install --cask codex
npm install -g @earendil-works/pi-coding-agent
bun install -g @tobilu/qmd
uv tool install "junior @ git+https://github.com/mishachepi/junior.git"
uv tool install git+https://github.com/mishachepi/zen-cli
bash ~/dotfiles/agents/link.sh
```

Plugins: [claude/PLUGINS.md](claude/PLUGINS.md)

## Kits

Project-only MCP servers and skills live in `kits/<name>/` as plugins, so they cost no context until needed:

```bash
cck godot sigame            # = claude --plugin-dir agents/kits/godot --plugin-dir agents/kits/sigame
cck davinci -- --resume     # claude flags after --
```

A kit is `.claude-plugin/plugin.json` plus `.mcp.json` and/or `skills/`. Use `${HOME}` and `${CLAUDE_PLUGIN_ROOT}` instead of absolute paths. Kits: `godot`, `davinci`, `comfy` (MCP), `sigame` (skills).

Obsidian vault: `cd <vault> && ln -s _claude .claude`; host crons — `<vault>/_claude/host-setup.md`.

## Notes

- `settings.json` is copied, not linked — Claude rewrites it. Sync by hand with `cp`; when copying back, drop the `sciontool` and `tgch` hook entries (machine state).
- Claude doesn't read `~/.agents/skills`, so skills are linked into `~/.claude/skills` too.
- `~/.codex/skills` must be a real dir, not a link.
