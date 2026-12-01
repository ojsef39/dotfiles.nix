# Zen: spaces sync deletes spaces pruned by nix

## Problem

Zen's `spaces` sync engine (`services.sync.engine.spaces`, with
`zen.spaces-sync.normal-tabs`) syncs spaces and their tabs, including deletions.
With `spacesForce = true`, home-manager removes every undeclared space from
`zen-sessions.jsonlz4`. Zen then uploads that as a deletion, and the other devices
apply it: their tabs in that space are closed right away, and deleting the space
itself waits for a confirmation prompt (`#confirmRemoteSpaceDelete`). The result is
an empty space on the device that created it.

## Fix

Keep `spacesForce = false` on every machine that has sync enabled
(`modules/zen/default.nix`). Spaces dropped from nix are then no longer removed
automatically: delete them in the browser.

## Recover tabs

Zen keeps session snapshots in
`~/Library/Application Support/zen/Profiles/default/zen-sessions-backup/`. They are
mozlz4 (8-byte magic, 4-byte little-endian size, then an lz4 block):

```python
import json, lz4.block
d = open(path, 'rb').read()
j = json.loads(lz4.block.decompress(d[12:], uncompressed_size=int.from_bytes(d[8:12], 'little')))
```

Tabs are in `j['tabs']`, and each tab's `zenWorkspace` matches a `j['spaces'][].uuid`.
Run the script with `nix shell --impure --expr 'with import (builtins.getFlake "nixpkgs") {}; python3.withPackages (p: [p.lz4])' -c python3 script.py`.

## Diagnose

The sync log in `<profile>/weave/logs/error-sync-*.txt` shows a `GET .../storage/spaces`
followed by a burst of `Sync.Engine.Tabs.Tracker` tab changes when a remote deletion
is applied.
