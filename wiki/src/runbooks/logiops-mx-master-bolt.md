# logiops: MX Master 3S on a Bolt receiver (NixOS)

Config: `modules/hosts/JosefDesktop/mouse.nix` (`services.logiops`).

## Scrolling suddenly very fast

On kernel 7.3 `hid-logitech-dj` does not claim the Bolt receiver (`046d:c548`): Bolt
support was merged and then reverted. The mouse runs on `hid-generic`, which treats every
hi-res tick as a full notch. Keep `hiresscroll.hires = false` in logiops until the
driver supports Bolt.

If scrolling turns fast anyway, the mouse is in hi-res mode from an earlier session and
logid has not re-applied the config (see below).

## logid does not find the mouse after a restart

After `nixos-rebuild switch` (or `systemctl restart logid`), logid may log only
`Detected receiver at /dev/hidraw2`, with no `Device found: MX Master 3S`. Then none of
the config applies: no gestures, no hi-res fix. Switch the mouse off and on (switch on the
bottom) and check:

```fish
journalctl -u logid -b | tail -3
```

The log has shown the mouse on two receiver slots (`hidraw2:1` and `hidraw2:2`), so a
double pairing is a likely cause.

## Gesture button

The gesture button is CID `0xc3`. It sends hyper+P/N on left/right swipes (Hyprland:
previous/next workspace on the current monitor), with `mode = "OnThreshold"` and
`threshold = 100`.

Known issue: gestures sometimes fire twice and keep doing so until a swipe on the other
axis. `OnRelease` fixes that, but the switch then waits for the button release while the
cursor is frozen (logiops diverts movement while the button is held), which feels wrong.
Hyprland's interactive workspace swipe only exists for touchpads.

The libconfig generator (`pkgs.formats.libconfig`) needs:

- `cid` as a plain integer (`195`); a `"0xc3"` string is rendered as a string.
- `keys` wrapped in `(pkgs.formats.libconfig {}).lib.mkArray [...]`; a plain Nix list
  becomes a libconfig list `( )`, not the array `[ ]` logiops expects.

Check the generated file with
`cat (nix-store -qR /run/current-system | grep 'logid.cfg$')`.

## Diagnose

- `logid -v debug` only logs startup (device and CID table), not gestures.
- `sudo nix run nixpkgs#keyd -- monitor` shows the keys logid sends (via keyd's virtual
  keyboard, since keyd grabs `LogiOps Virtual Input`).
