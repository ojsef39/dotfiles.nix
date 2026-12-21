# Runs the script from its ghq checkout: the repo is private, so nix can't fetch it.
# renovate comes from PATH, since this overlay sees prev and not nixkit's renovate-jhc.
{
  pkgs,
  vars,
}:
pkgs.writeShellApplication {
  name = "renovate-summary";
  runtimeInputs = [(pkgs.python3.withPackages (ps: [ps.tabulate]))];
  text = ''
    exec python3 "$HOME/${vars.git.ghq}/github.com/ojsef39/renovate-dependency-summary-no-config/renovate-summary.py" "$@"
  '';
}
