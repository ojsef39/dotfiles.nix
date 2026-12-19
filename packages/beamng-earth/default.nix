{
  lib,
  stdenv,
  python3,
  makeWrapper,
  beammp-launcher,
  vulkan-loader,
  src,
}: let
  version = lib.removeSuffix "\n" (builtins.readFile "${src}/VERSION");
  python = python3.withPackages (ps:
    with ps; [
      certifi
      duckdb
      fsspec
      numpy
      pillow
      tifffile
      truststore
    ]);
in
  stdenv.mkDerivation {
    pname = "beamng-earth";
    inherit version src;

    nativeBuildInputs = [makeWrapper];

    # copytree keeps the store's read-only modes; the launcher writes textures into the copied mod.
    postPatch = ''
      substituteInPlace install.py --replace-fail '
                          dirs_exist_ok=True)
      ' '
                          dirs_exist_ok=True)
          for root, _, files in os.walk(dest):
              for p in [root] + [os.path.join(root, f) for f in files]:
                  os.chmod(p, os.stat(p).st_mode | 0o200)
      '
      # The glibc check runs BeamMP-Launcher --help in the caller's cwd, where it writes Launcher.cfg;
      # nixpkgs builds it against the system glibc anyway.
      substituteInPlace launcher.py --replace-fail \
        'too_old = bmplaunch.system_too_old(exe)' 'too_old = None'
    '';

    buildPhase = ''
      runHook preBuild
      BNGE_GCPATCH_OUT=$PWD/gcpatch sh tools/gcpatch/build.sh
      runHook postBuild
    '';

    # The launcher takes ROOT/gcpatch as the release bundle's library (never checked for stale sources).
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/beamng-earth/gcpatch
      cp -r *.py VERSION mod server tools $out/share/beamng-earth/
      cp gcpatch/libbngearth_gcpatch.so $out/share/beamng-earth/gcpatch/
      makeWrapper ${python.interpreter} $out/bin/beamng-earth \
        --add-flags $out/share/beamng-earth/launcher.py \
        --set BEAMMP_LAUNCHER ${lib.getExe' beammp-launcher "BeamMP-Launcher"} \
        --set PYTHONDONTWRITEBYTECODE 1 \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [vulkan-loader]}
      runHook postInstall
    '';

    meta = {
      description = "Streams the real world into BeamNG.drive";
      homepage = "https://github.com/TecnaGamer/BeamNG.Earth";
      license = lib.licenses.mit;
      mainProgram = "beamng-earth";
      platforms = ["x86_64-linux"];
    };
  }
