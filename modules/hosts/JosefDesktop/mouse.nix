{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    services.logiops = {
      enable = true;
      config.devices = [
        {
          name = "MX Master 3S";
          # TODO: enable hires once hid-logitech-dj supports the Bolt receiver (046d:c548, merged then reverted in 7.3); hid-generic counts each hi-res tick as a notch
          # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/2841
          # labels: os:nix
          hiresscroll = {
            hires = false;
            invert = false;
            target = false;
          };
          # libinput can only flip both axes; the Mac has vertical reversed (Scroll Reverser) and the thumb wheel natural.
          # Diverted so logid re-emits it with a multiplier: undiverted, each tick scrolls too little.
          thumbwheel = let
            scroll = multiplier: {
              mode = "Axis";
              # keyd grabs logid's virtual device and only forwards low-res wheel events.
              axis = "REL_HWHEEL";
              axis_multiplier = multiplier;
              threshold = 1;
            };
          in {
            divert = true;
            invert = true;
            left = scroll 0.4;
            right = scroll (-0.4);
          };
          # Gesture button + left/right: hyper+N/P (next/previous workspace on this monitor), natural direction like macOS;
          # up: hyper+O (overview, like Mission Control).
          buttons = [
            {
              cid = 195; # 0xc3, gesture button
              action = {
                type = "Gestures";
                gestures =
                  map (g: {
                    inherit (g) direction;
                    mode = "OnRelease";
                    threshold = 100;
                    action = {
                      type = "Keypress";
                      keys = (pkgs.formats.libconfig {}).lib.mkArray ["KEY_LEFTCTRL" "KEY_LEFTALT" "KEY_LEFTMETA" g.key];
                    };
                  }) [
                    {
                      direction = "Left";
                      key = "KEY_N";
                    }
                    {
                      direction = "Right";
                      key = "KEY_P";
                    }
                    {
                      direction = "Up";
                      key = "KEY_O";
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
