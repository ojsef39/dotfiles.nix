# 1Password CLI on NixOS: "connecting to desktop app: read: connection reset"

## Problem

`op` fails with `connecting to desktop app: read: connection reset` even though
the app is running and CLI integration is enabled. The app log shows the
rejection:

```fish
grep -h "invalid group" ~/.config/1Password/logs/1Password_rCURRENT.log
```

The desktop app only accepts connections from a process running with the
`onepassword-cli` group, which only the setgid wrapper `/run/wrappers/bin/op`
from `programs._1password` provides. A plain store `op`
(`/nix/store/...-1password-cli-*/bin/op`) is rejected. It ends up first on PATH
through a devshell or direnv that lists `_1password-cli`, or through a script
that calls `${pkgs._1password-cli}/bin/op`.

If it works in one directory and fails in another, a direnv devshell is the cause.

## Fix

- Devshells: add `_1password-cli` on Darwin only:
  `++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [pkgs._1password-cli]`.
- Scripts in this repo: call `baseLib.mkOpBin pkgs`, or put
  `baseLib.mkOpPkg pkgs` first in `runtimeInputs` so a devshell's `op` on the
  inherited PATH cannot shadow it.

## Verify

```fish
command -v op   # in the failing directory: must be /run/wrappers/bin/op
op account list >/dev/null; and echo ok
```
