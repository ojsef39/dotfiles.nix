# cert-manager package from github:nklmilojevic/sofka-plugins, laid out under
# share/sofka/plugins/ where sofka finds read-only packages via XDG_DATA_DIRS.
{
  rustPlatform,
  inputs,
}: let
  src = inputs.sofka-plugins;
in
  rustPlatform.buildRustPackage {
    pname = "sofka-plugin-cert-manager";
    version = (fromTOML (builtins.readFile "${src}/plugins/cert-manager/plugin.toml")).package.version;
    inherit src;
    cargoLock.lockFile = "${src}/Cargo.lock";
    cargoBuildFlags = ["-p" "sofka-plugin-cert-manager"];
    doCheck = false;

    postInstall = ''
      dir=$out/share/sofka/plugins/cert-manager
      install -Dm755 $out/bin/sofka-plugin-cert-manager $dir/adapter
      install -Dm644 -t $dir plugins/cert-manager/plugin.toml plugins/cert-manager/README.md LICENSE-MIT LICENSE-APACHE
      rm -r $out/bin
    '';
  }
