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

## Work machine: personal profile

On a work machine `~/.claude` belongs to the work account (not synced with this repo). The personal subscription runs as a separate profile with its own login, settings, plugins and memory:

```bash
A=~/dotfiles/agents P=~/.claude-personal
mkdir -p $P/hooks
ln -sf  $A/AGENTS.md                  $P/CLAUDE.md
ln -sf  $A/claude/statusline.sh       $P/statusline.sh
ln -sf  $A/claude/hooks/speak-summary.py $P/hooks/speak-summary.py
ln -sfn $A/claude/output-styles       $P/output-styles
cp      $A/claude/settings.json       $P/settings.json
CLAUDE_CONFIG_DIR=$P claude   # run the personal profile; once: /login with the personal account
```

`statusLine` resolves `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/statusline.sh`, so one `settings.json` works in both profiles. Keep work content out of the personal profile: it sends what it reads to the personal account.
