{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    services.logiops = {
      enable = true;
      config.devices = [
        {
          name = "MX Master 3S";
          # TODO: enable hires once hid-logitech-dj supports the Bolt receiver (046d:c548, merged then reverted in 7.3); hid-generic counts each hi-res tick as a notch
          # labels: os:nix
          hiresscroll = {
            hires = false;
            invert = false;
            target = false;
          };
          # libinput can only flip both axes; the Mac has vertical reversed (Scroll Reverser) and the thumb wheel natural.
          thumbwheel = {
            divert = false;
            invert = true;
          };
          # Gesture button + left/right: hyper+P/N (previous/next workspace on this monitor).
          buttons = [
            {
              cid = 195; # 0xc3, gesture button
              action = {
                type = "Gestures";
                gestures = map (g: {
                  inherit (g) direction;
                  mode = "OnThreshold";
                  threshold = 100;
                  action = {
                    type = "Keypress";
                    keys = (pkgs.formats.libconfig {}).lib.mkArray ["KEY_LEFTCTRL" "KEY_LEFTALT" "KEY_LEFTMETA" g.key];
                  };
                }) [
                  {
                    direction = "Left";
                    key = "KEY_P";
                  }
                  {
                    direction = "Right";
                    key = "KEY_N";
                  }
                ];
              };
            }
          ];
        }
      ];
    };
  };
}
