{pkgs}: {
  rex-track = pkgs.callPackage ./rex-track.nix {};
  rex-sofka = pkgs.callPackage ./rex-sofka.nix {};
}
