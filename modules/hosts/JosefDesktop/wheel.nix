{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    # The G923 Xbox edition boots in console mode (c26d) with no input node; switch it to HID++ mode (c26e).
    # usb-modeswitch-data only covers the G920.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c26d", RUN+="${pkgs.usb-modeswitch}/bin/usb_modeswitch -b $attr{busnum} -g $attr{devnum} -v 046d -p c26d -M 0f00010142 -m 01 -r 81 -C 0x03"
    '';
  };
}
