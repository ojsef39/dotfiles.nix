# niri + Noctalia: input chain and shell state (NixOS)

Config: `modules/niri/` (`niri.nix`, `noctalia.nix`, `xremap.nix`, `system.nix`).

## Input chain

Keyboard → keyd (Caps Lock held = hyper, `C-A-M`) → `keyd virtual keyboard` → xremap
(Cmd shortcuts per app) → `xremap` device (`1234:5678`) → niri. keyd must exclude
`-1234:5678` in `[ids]`, otherwise it grabs xremap's output and every key loops.

## A hyper bind does nothing

Find the stage that drops the key, one at a time:

1. `niri msg action <action>` runs the action without the keyboard. If that works, the bind
   or the key is the problem.
2. `sudo keyd monitor` shows what xremap outputs (device `xremap`).
3. xremap's input and output together, with the service stopped:

   ```fish
   sudo systemctl stop xremap
   sudo env RUST_LOG=debug NIRI_SOCKET=$NIRI_SOCKET timeout 15 (systemctl cat xremap | string match -r '/nix/store/\S+xremap-niri') 2>&1 | grep -iE "=>|dispatcher|error|warn|no device"
   sudo systemctl start xremap
   ```

   `=>` lines come from keyd, `action_dispatcher` lines go to niri.
4. The raw keyboard, without keyd:

   ```fish
   sudo systemctl stop keyd
   sudo keyd monitor
   sudo systemctl start keyd xremap
   ```

If the key is missing in step 4, the keyboard drops it (ghosting). Caps Lock + Shift + G
never reports G on this keyboard; pick another key and test it the same way.

## Settings revert or menu entries are missing

`~/.local/state/noctalia/settings.toml` holds everything changed through the settings
window or `noctalia msg config-set`, and it overrides the Nix config. The first-run setup
wrote `[[shell.session.actions]]` there with lock, logout and reboot disabled. Delete the
offending tables from that file, then `systemctl --user restart noctalia`.
`noctalia msg config-get <path>` shows the effective value.

## Apps close on every switch

Apps started from the launcher run inside `noctalia.service` unless
`shell.launch_apps_as_systemd_services = true`; a Home Manager restart of the service then
kills them. Check with `systemd-cgls --user-unit noctalia.service`.
