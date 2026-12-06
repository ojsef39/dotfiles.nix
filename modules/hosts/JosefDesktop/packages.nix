{
  flake.modules.nixos.JosefDesktop =
    # TODO: missing packages for JosefDesktop
    # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/507
    # - BeamMP
    # - audiorelay
    # labels: os:nix
    {pkgs, ...}: {
      services.flatpak = {
        enable = false;
        packages = [
          # "com.geeks3d.furmark" # XWAYLAND GRRRR!!! (doesnt work)
        ];
      };
      environment.systemPackages = with pkgs; [
        nvtopPackages.full
      ];
    };
}
