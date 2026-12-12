{
  flake.modules.nixos.JosefDesktop = {
    boot.initrd = {
      # Answers the LUKS prompt from the sss binding (TPM2 PCR 7 + Tang on live) next to the typed passphrase.
      clevisLuksAskpass = {
        enable = true;
        useTang = true;
      };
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
