# agents

Claude Code, Codex, pi.

- `AGENTS.md` — global instructions for all three
- `skills/` — my skills; rarely used ones set `disable-model-invocation: true` (no context cost, call with `/name`)
- `claude/` — Claude settings, statusline, hooks, output styles
- `link.sh` — symlinks everything into place

## Install

```bash
curl -fsSL https://claude.ai/install.sh | bash
brew install --cask codex
npm install -g @earendil-works/pi-coding-agent
bun install -g @tobilu/qmd
uv tool install "junior @ git+https://github.com/mishachepi/junior.git"
uv tool install git+https://github.com/mishachepi/zen-cli
npx skills add mishachepi/zen-cli -g     # zen-browser skill
bash ~/dotfiles/agents/link.sh
```

Plugins: [claude/PLUGINS.md](claude/PLUGINS.md)

Obsidian vault: `cd <vault> && ln -s _claude .claude`; host crons — `<vault>/_claude/host-setup.md`.

## Notes

- `settings.json` is copied, not linked — Claude rewrites it. Sync by hand with `cp`; when copying back, drop the `sciontool` and `tgch` hook entries (machine state).
- Claude doesn't read `~/.agents/skills`, so skills are linked into `~/.claude/skills` too.
- `~/.codex/skills` must be a real dir, not a link.
