{
  pkgs,
  inputs,
  vars ? {},
}:
{
  kubectl-debug = pkgs.callPackage ./kubectl-debug {inherit vars;};
  jhcode = pkgs.callPackage ./jhcode {};
  renovate-summary = pkgs.callPackage ./renovate-summary {inherit vars;};
  archive-linear-issue = pkgs.callPackage ./archive-linear-issue {inherit inputs;};
  sofka-cert-manager = pkgs.callPackage ./sofka-cert-manager {inherit inputs;};
  # Future packages can be added here...
}
// import ./notify {inherit pkgs;}
// import ./rex {inherit pkgs;}
// pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
  spotify = pkgs.callPackage ./spotify {inherit (pkgs) spotify;};
}
