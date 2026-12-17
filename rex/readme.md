## Rex
Terminal multiplexer by Superlogical. Docs: https://www.superlogical.com/rex/docs/

Config: `rex/init.lua`

## Remote hosts
- List and check hosts: rex hosts, rex hosts check
- Run on a host: rex -S HOST_LABEL COMMAND
- Over ssh without a saved host: rex -S ssh://USER@HOST ls
- Save a host: rex hosts add LABEL ssh://USER@HOST
- Pass the host's full label to -S, before the command
- Sessions of the host are not yours: name one with -s
- Install Rex on a host: rex server install --label LABEL ssh://USER@HOST

## ssh
- Rex runs the system ssh, so keys, agent and ~/.ssh/config apply
- Check what failed: rex hosts check --json (a detail starting with `ssh:` is ssh's own error)
- Agent choice: Settings > Remote Hosts > SSH (system, Secretive, 1Password, custom socket)

## Second server on the same host
- Address form: ssh://[USER@]HOST[:PORT]/ABSOLUTE_SOCKET_PATH
- Without a path Rex uses the personal server (`~/Library/Application Support/rex/server.sock`)
- Example (CAO server): rex -S ssh://username@192.168.0.2/Users/username/.cao/cao.sock ls
- Save it: rex hosts add LABEL ssh://USER@HOST/ABSOLUTE_SOCKET_PATH
- A server on a non-default socket is never autostarted
- Run your own second server: rex -S PATH server start
- No ssh -L tunnel needed

## Misc
- rex hosts is CLI-only, not synced to the GUI (GUI: Add Remote Host...)
- rex forward new -L 8080:localhost:8080 forwards a port, either end can be a unix socket path
- Linux host: run `loginctl enable-linger` or the personal server dies on logout
