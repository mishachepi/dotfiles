# Claude plugins

Enabled set: `enabledPlugins` in `settings.json`.

```bash
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add kepano/obsidian-skills
claude plugin marketplace add tobi/qmd
claude plugin marketplace add mishachepi/m-claude
claude plugin marketplace add google/skills

claude plugin install obsidian@obsidian-skills
claude plugin install playwright@claude-plugins-official
claude plugin install zen-browser@m-claude-plugins
claude plugin install google-cloud-developer@google-plugins
# + other m-claude plugins, see https://github.com/mishachepi/m-claude#plugins
```

Vault (project scope): `qmd@qmd`, `plugin-dev`, `telegram`, `hookify`.
The vault's `.claude` is a symlink and `plugin install` won't write through it:

```bash
rm .claude && mv _claude .claude
claude plugin install <plugin> -s project
mv .claude _claude && ln -s _claude .claude
```

Update m-claude after a push + version bump:

```bash
claude plugin marketplace update m-claude-plugins
claude plugin update <plugin>@m-claude-plugins
```

Install plugins from my own session, not from a scion agent.
