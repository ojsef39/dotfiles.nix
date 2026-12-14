{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    # The G923 Xbox edition boots in console mode (c26d) with no input node; switch it to HID++ mode (c26e).
    # usb-modeswitch-data only covers the G920.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c26d", RUN+="${pkgs.usb-modeswitch}/bin/usb_modeswitch -b $attr{busnum} -g $attr{devnum} -v 046d -p c26d -M 0f00010142 -m 01 -r 81 -C 0x03"
    '';

    # TODO: drop once upstream fixes G920/G923 force feedback init (-110: it runs in hid_connect() while HID IO is stopped)
    # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/2962
    # https://discuss.cachyos.org/t/g923-xbox-pc-force-feedback-initialization-fails-with-errno-110-on-linux-cachyos-7-3/38185
    # https://ratatoskr.run/lkml/2026/08/17359607/t
    # labels: os:nix
    boot.kernelPatches = [
      {
        name = "revert-hidpp-ff-input-configured";
        patch = ./hidpp-g920-ff-probe.patch;
      }
    ];
  };
}
