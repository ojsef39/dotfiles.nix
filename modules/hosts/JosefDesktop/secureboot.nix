{inputs, ...}: {
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    imports = [inputs.lanzaboote.nixosModules.lanzaboote];

    # Keys are created once with `sbctl create-keys` and enrolled with `sbctl enroll-keys --microsoft`
    # (the RTX 5080 option ROM is Microsoft-signed).
    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };

    environment.systemPackages = [pkgs.sbctl];
  };
}
