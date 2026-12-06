{
  flake.modules.nixos.base = {
    pkgs,
    vars,
    ...
  }: {
    environment.systemPackages = with pkgs; [
      net-tools
      usbutils
      pciutils
    ];

    # The desktop app only accepts CLI connections from the setgid `op` wrapper.
    programs = {
      _1password.enable = true;
      _1password-gui = {
        enable = true;
        polkitPolicyOwners = [vars.user.name];
      };
    };
  };
}
