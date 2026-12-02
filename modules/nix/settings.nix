{
  flake.modules.generic.base = {
    pkgs,
    lib,
    vars,
    ...
  }: let
    cachixHook = pkgs.callPackage ../../packages/cachix-hook {
      inherit vars;
      ignorePatterns =
        [
          "source"
          "*-source"
          "etc"
          "etc-*"
          "launchd"
          "Brewfile"
          "nix-shell*"
          "user-environment"
          "system-*"
          "darwin-system-*"
          "nixos-system-*"
          "home-manager-*"
          "activation-*"
          "hm_*"
          "man-paths"
          "man-cache"
          "*-go-modules"
          "*-vendor*"
          "vendor-*"
          "cargo-package-*"
          "cargo-src-*"
          "*-node_modules-*"
          "crate-*"
          "*-hook"
          "*Hook"
          "*-config"
          "*-configDir"
          "*-directory"
          "*-token"
          "*-fish-completions"
          "*.json"
          "*.plist"
          "*.lua"
          "*.fish"
          "*.toml"
          "*.md"
          "*.rs"
          "*.tar.gz"
          "*.zip"
          "*.dmg"
          "t-*"
          "d-*"
          "topf*"
          "*topf"
          "*${vars.user.name}*"
        ]
        ++ vars.cachix.ignorePatterns;
    };
    # NOTE: stable path — the daemon caches nix.conf, a store path here goes dangling on GC
    cachixHookPath = "/etc/nix/cachix-push-hook";
  in {
    environment.etc = lib.mkIf vars.cachix.push {
      "nix/cachix-push-hook".source = "${cachixHook}/bin/cachix-push-hook";
    };

    _module.args.nixSettings =
      {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          "root"
          "@wheel"
          vars.user.name
        ];
        extra-substituters =
          [
            "https://cache.nixos.org"
            "https://ojsef39.cachix.org"
            "https://nixkit.cachix.org"
            "https://nvf.cachix.org"
            "https://nkl-sofka.cachix.org"
          ]
          ++ lib.optionals vars.cache.community [
            "https://nix-community.cachix.org"
            "https://claude-code.cachix.org"
          ];
        extra-trusted-substituters =
          [
            "https://cache.nixos.org"
            "https://ojsef39.cachix.org"
            "https://nixkit.cachix.org"
            "https://nvf.cachix.org"
            "https://nkl-sofka.cachix.org"
          ]
          ++ lib.optionals vars.cache.community [
            "https://nix-community.cachix.org"
            "https://claude-code.cachix.org"
          ];
        extra-trusted-public-keys =
          [
            "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            "ojsef39.cachix.org-1:Pe8zOhPVMt4fa/2HYlquHkTnGX3EH7lC9xMyCA2zM3Y="
            "nixkit.cachix.org-1:d3yhZjbGSL6QTgzZsxE3lRLIQ8jGmH7/XxiD/5hGmfA="
            "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
            "nkl-sofka.cachix.org-1:hLg9frFNJynrxe7SSBb/p6pbawlpZmG10bw+wLsTufw="
          ]
          ++ lib.optionals vars.cache.community [
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk="
          ];
        lazy-trees = true;
        extra-experimental-features = ["parallel-eval external-builders"];
        eval-cores = 0;
      }
      // lib.optionalAttrs vars.cachix.push {
        post-build-hook = cachixHookPath;
      };

    nixpkgs.config = {
      allowBroken = false;
      allowUnfree = true;
      permittedInsecurePackages = [];
    };
  };
}
