# Plugins

Live state: `~/.claude/plugins/installed_plugins.json`. This file is the install playbook.

Install ≠ enable. The enabled set is `enabledPlugins` in `claude/settings.json` (`playwright@claude-plugins-official` is enabled only in the live `~/.claude/settings.json`); after enabling in a running session run `/reload-plugins`. Output styles are plain dotfiles content (`claude/output-styles/`, symlinked into `~/.claude/output-styles`), not a plugin — see [SETUP.md](SETUP.md) §2.

## Marketplaces

```bash
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add kepano/obsidian-skills
claude plugin marketplace add tobi/qmd
claude plugin marketplace add mishachepi/m-claude
```

All four are GitHub sources and are declared in `settings.json` (`extraKnownMarketplaces`), so `marketplace add` is idempotent and nothing needs registering per machine.

## `m-claude` marketplace (`m-claude-plugins`)

`mishachepi/m-claude` is the personal framework: one skill = one plugin, versioned per plugin. The plugin list and install commands are in its [README](https://github.com/mishachepi/m-claude#plugins); the set enabled here is in `claude/settings.json`. The dev checkout is `~/SNV/m-claude`.

```bash
claude plugin install learn@m-claude-plugins     # one line per plugin, see the README
claude plugin install arc@m-claude-plugins       # macOS only
```

Edits in the dev checkout reach other machines only after `git push` **and** a version bump in the plugin's `plugin.json` and its marketplace entry. Then:

```bash
claude plugin marketplace update m-claude-plugins
claude plugin update <plugin>@m-claude-plugins
```

## User scope

```bash
claude plugin install obsidian@obsidian-skills
claude plugin install playwright@claude-plugins-official
# + the m-claude framework plugins — see §`m-claude` marketplace

# Optional — full dev workflow (brainstorm, plan, TDD, parallel agents)
# claude plugin install superpowers@claude-plugins-official
```

## Project scope (vault `<vault>`)

```bash
cd <vault>
claude plugin install qmd@qmd
claude plugin install plugin-dev@claude-plugins-official
claude plugin install telegram@claude-plugins-official
claude plugin install hookify@claude-plugins-official
```

> The vault's `.claude` is a symlink to `_claude`, and `claude plugin install/uninstall` refuses to write through it (`SymlinkWriteRefusedError`). Swap it for the duration of the install, then restore:
> ```bash
> cd <vault> && rm .claude && mv _claude .claude
> claude plugin install <plugin> -s project
> mv .claude _claude && ln -s _claude .claude
> ```

## Local / dev scope (per-project, ad-hoc)

Session-local plugins, stored in that project's gitignored `settings.local.json`. Not part of the canonical setup — install them in whichever code project needs them, from that project's directory:

```bash
claude plugin install code-review@claude-plugins-official
claude plugin install code-simplifier@claude-plugins-official
claude plugin install pyright-lsp@claude-plugins-official
```

> **Install from your own session, never from inside an agent.** The plugin registry (`~/.claude/plugins/`) is shared: scion agents reach it through a symlink from their fake-HOME, so a plugin installed by an agent is recorded with an `installPath` inside that agent's sandbox. The payload lands in the shared cache and works, but the registry entry dies with the agent. `claude plugin list` shows such entries as `Version: unknown`.

## Reference

| Plugin | Purpose |
|--------|---------|
| `*@m-claude-plugins` | Personal framework — one plugin per skill, list in the [m-claude README](https://github.com/mishachepi/m-claude#plugins) |
| `obsidian@obsidian-skills` | Obsidian skills (markdown, bases, canvas, cli, defuddle) |
| `playwright@claude-plugins-official` | Browser automation |
| `qmd@qmd` | MCP server: hybrid search (lex/vec/hyde) over markdown |
| `plugin-dev@claude-plugins-official` | Plugin scaffolding & validation |
| `telegram@claude-plugins-official` | Telegram channel access (project: vault) |
| `hookify@claude-plugins-official` | Convert mistakes into preventive hooks (project: vault) |
| `code-review@claude-plugins-official` | Code review agents (local scope) |
| `code-simplifier@claude-plugins-official` | Code simplification (local scope) |
| `pyright-lsp@claude-plugins-official` | Python LSP integration (local scope) |
| `superpowers@claude-plugins-official` (optional) | Full dev workflow — brainstorm, plan, TDD, subagents |
