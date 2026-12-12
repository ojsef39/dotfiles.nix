{
  flake.modules.nixos.JosefDesktop = {
    boot.initrd = {
      availableKernelModules = ["r8169"];
      network.flushBeforeStage2 = true;
      systemd.network = {
        enable = true;
        networks."10-lan" = {
          matchConfig.Driver = "r8169";
          networkConfig.DHCP = "ipv4";
        };
      };
    };
  };
}
