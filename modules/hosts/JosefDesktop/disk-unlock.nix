{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    boot.initrd = {
      # Answers the LUKS prompt from the sss binding (TPM2 PCR 7 + Tang on live) next to the typed passphrase.
      clevisLuksAskpass = {
        enable = true;
        useTang = true;
      };
      availableKernelModules = ["r8169"];
      network.flushBeforeStage2 = true;
      # nixpkgs' clevisLuksAskpass copies only some tpm2-tools binaries; clevis 24's tpm2 pin also needs
      # tpm2_startauthsession and tpm2_policypcr.
      systemd.storePaths = [pkgs.tpm2-tools];
      systemd.network = {
        enable = true;
        networks."10-lan" = {
          matchConfig.Driver = "r8169";
          networkConfig.DHCP = "ipv4";
          # The SLAAC address arrives first and would release network-online.target before Tang (IPv4) is reachable.
          linkConfig.RequiredFamilyForOnline = "ipv4";
        };
      };
    };
  };
}
