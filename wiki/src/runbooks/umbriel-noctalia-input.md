# Umbriel + Noctalia: input chain, focus and shell state (NixOS)

Config: `modules/umbriel/` (`umbriel.nix`, `noctalia.nix`, `xremap.nix`, `system.nix`).

Check a config change before deploying (fish, from the repo root):
`umbriel config validate -c (nix build --no-link --print-out-paths '.#nixosConfigurations.JosefDesktop.config.home-manager.users.josefhofer.xdg.configFile."umbriel/config.toml".source')`.
It reports unknown actions, invalid regexes and bad values. Rule patterns are ECMAScript regexes, so `(?i)` is invalid.

## Input chain

Keyboard → keyd (Caps Lock held = hyper, `C-A-M`) → `keyd virtual keyboard` → xremap
(Cmd shortcuts per app) → `xremap` device (`1234:5678`) → Umbriel. keyd must exclude
`-1234:5678` in `[ids]`, otherwise it grabs xremap's output and every key loops.

## A hyper bind does nothing

Find the stage that drops the key, one at a time:

1. `umbriel msg <action>` runs the action without the keyboard. If that works, the bind
   or the key is the problem.
2. `sudo keyd monitor` shows what xremap outputs (device `xremap`).
3. xremap's input and output together, with the service stopped:

   ```fish
   sudo systemctl stop xremap
   sudo env RUST_LOG=debug timeout 15 (systemctl cat xremap | string match -r '/nix/store/\S+xremap-umbriel') 2>&1 | grep -iE "=>|dispatcher|error|warn|no device"
   sudo systemctl start xremap
   ```

   `=>` lines come from keyd, `action_dispatcher` lines go to Umbriel.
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

## A window steals focus despite `default_focused = false`

`default_focused` only applies when the window maps. Apps can request focus right after
through xdg-activation (Firefox does this for auto picture-in-picture on tab switch).
`~/.cache/umbriel/umbriel.log` shows it as `xdg-activation policy ... action=focus`.
A token from the user's focused window is trusted and focuses even with
`general.focus_on_activate = false`; only `focus_on_activate = false` in the window's own
rule blocks it.

Test rule changes without a rebuild: copy `~/.config/umbriel/config.toml`, edit it,
`umbriel config-replace <copy>`, and `umbriel config-replace ~/.config/umbriel/config.toml`
to go back. `umbriel subscribe windows` streams focus changes (`active` is the focused window).

## Apps close on every switch

Apps started from the launcher run inside `noctalia.service` unless
`shell.launch_apps_as_systemd_services = true`; a Home Manager restart of the service then
kills them. Check with `systemd-cgls --user-unit noctalia.service`.

## Refresh rate follows the mouse with VRR

With `vrr` on, a software cursor makes Umbriel recomposite on every mouse move, so the
refresh rate jumps to the max and drops when the mouse stops (VA panels show this as
flicker). `umbriel outputs` shows `Direct scanout: inactive (software cursor)` while a
fullscreen window is in front. Cause: `WLR_NO_HARDWARE_CURSORS=1` in the compositor's env,
which overrides `input.cursor.hardware_cursor`. Check it with
`tr '\0' '\n' < /proc/(pgrep -f 'bin/umbriel$')/environ | grep WLR`.

## A removed session variable is still set

`umbriel.service` takes its env from the systemd user manager, which lives from boot to
shutdown and keeps variables imported by earlier sessions. After removing one from
`environment.sessionVariables`, a re-login is not enough: reboot, or
`systemctl --user unset-environment <NAME>` from a fresh login and log in again.
`systemctl --user show-environment` shows what the next compositor start inherits.
