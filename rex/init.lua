-- Rex config migrated from ~/.config/ghostty/config.
-- tmux runs inside Rex, so ctrl+b and alt+1..9 are left unbound and reach tmux.

-- Ghostty: neovim Neo-tree toggle (~/.config/ghostty/config:6-7, `text:\x1b:Neotree toggle\r`)
-- cmd+shift+e on macOS; ctrl+shift+e is what xremap sends for Super+Shift+E on Linux.
rex.bind("shift+cmd+e", "com.superlogical.terminal.write", { data = "\27:Neotree toggle\r" })
rex.bind("shift+ctrl+e", "com.superlogical.terminal.write", { data = "\27:Neotree toggle\r" })

-- Ghostty: split right (~/.config/ghostty/config:9)
rex.bind("shift+cmd+d", "pane.split", { direction = "right" })

-- Ghostty: goto tab (~/.config/ghostty/config:17-25; xremap sends ctrl+N for cmd+N)
rex.bind("ctrl+1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+9", "client.tab.goto", { index = 9 })
rex.set("resume.trust.claude.flags.--append-system-prompt-file", { "keep", values = 1 })
