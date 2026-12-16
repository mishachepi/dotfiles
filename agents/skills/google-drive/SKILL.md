---
name: google-drive
description: Work with Google Drive files on this Mac (Stream mode) - where they live and how to download them before use. Use when the user mentions Google Drive, My Drive, "гугл диск", or a path under ~/Library/CloudStorage/GoogleDrive-*.
---

# Google Drive on this Mac

Google Drive for desktop runs in **Stream** mode: files are listed locally, content is downloaded on demand.

## Where files are

```bash
GD=(~/Library/CloudStorage/GoogleDrive-*); GD="${GD[1]}"   # zsh
```

- `$GD/My Drive/` - the user's files
- `$GD/Other computers/` - folders backed up from other machines

## Find

```bash
find "$GD/My Drive" -iname '*contract*'
```

Search by name only. `grep -r` over the drive would download everything.

## Download before working

A file flagged `dataless` is not on disk yet. Reading it fully downloads it.

```bash
ls -lO "$FILE"                      # shows "dataless" if not downloaded
cat "$FILE" > /dev/null             # download one file
find "$DIR" -type f -exec sh -c 'for f; do cat "$f" >/dev/null || echo "FAIL $f"; done' _ {} +   # download a folder
find "$DIR" -type f -flags +dataless   # what is still missing (empty = all downloaded)
```

Before downloading a folder, count its size and check free space:

```bash
find "$DIR" -type f -exec stat -f %z {} + | awk '{s+=$1} END {printf "%.1f MB\n", s/1048576}'
df -h ~
```

## Rules

- Edits, moves and deletes sync to the cloud. Ask before deleting or overwriting; to experiment, copy the file out of the drive first.
- `.gdoc` / `.gsheet` / `.gslides` are links, not content. Use the Google Drive connector to read them.
- Downloads are cache: macOS may evict them. Permanent offline copy: Finder → **Available offline**.

## If it hangs or `My Drive` is missing

1. Check the app is running: `pgrep -f "Google Drive.app"`; start it with `open -a "Google Drive"`.
2. A hanging `ls` may be a macOS permission prompt waiting for the user's click.
3. Still missing: ask the user to disconnect and re-add the account in Google Drive Preferences. Do not edit DriveFS databases.
