{
  flake.modules.generic.base = {pkgs, ...}: {
    # packages/renovate-summary/default.nix
    environment.systemPackages = [pkgs.renovate-summary];
    vars.git.repos."github.com".ojsef39 = ["renovate-dependency-summary-no-config"];
  };
}
