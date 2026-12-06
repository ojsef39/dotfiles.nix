{
  flake.modules.nixos.JosefDesktop = {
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
        }
      ];
    };
  };
}
