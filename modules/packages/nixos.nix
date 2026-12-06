{
  flake.modules.nixos.base = {
    pkgs,
    vars,
    ...
  }: {
    environment = {
      systemPackages = with pkgs; [
        net-tools
        pciutils
        usbutils
      ];
      # 1Password only talks to browsers it knows; Zen's binary is named `zen`.
      etc."1password/custom_allowed_browsers" = {
        text = "zen\n";
        mode = "0755";
      };
    };

    # The desktop app only accepts CLI connections from the setgid `op` wrapper.
    programs = {
      firefox.enable = true;
      _1password.enable = true;
      _1password-gui = {
        enable = true;
        polkitPolicyOwners = [vars.user.name];
      };
    };
  };
}
