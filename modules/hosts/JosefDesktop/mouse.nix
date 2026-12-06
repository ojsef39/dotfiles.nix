{
  flake.modules.nixos.JosefDesktop = {
    services.logiops = {
      enable = true;
      config.devices = [
        {
          name = "MX Master 3S";
          hiresscroll = {
            hires = true;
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
