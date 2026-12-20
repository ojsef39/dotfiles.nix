{
  flake.modules.nixos.JosefDesktop =
    # TODO: missing packages for JosefDesktop
    # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/507
    # - audiorelay
    # labels: os:nix
    {
      inputs,
      pkgs,
      ...
    }: {
      services.flatpak = {
        enable = false;
        packages = [
          # "com.geeks3d.furmark" # XWAYLAND GRRRR!!! (doesnt work)
        ];
      };
      environment.systemPackages = with pkgs; [
        beammp-launcher
        (callPackage ../../../packages/beamng-earth {src = inputs.beamng-earth;})
        nvtop
      ];
    };
}
