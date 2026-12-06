{inputs, ...}: {
  flake.modules.generic.base = {
    lib,
    pkgs,
    ...
  }: let
    rom = inputs.rom.packages.${pkgs.stdenv.hostPlatform.system}.default;
    helm-with-plugins = pkgs.wrapHelm pkgs.kubernetes-helm {
      plugins = [
        pkgs.helm-docs
        pkgs.helm-schema-dadav
        pkgs.kubernetes-helmPlugins.helm-diff
        pkgs.kubernetes-helmPlugins.helm-secrets
        pkgs.kubernetes-helmPlugins.helm-unittest
      ];
    };
  in {
    environment.systemPackages = with pkgs;
      [
        # packages from pkgs folder
        kubectl-debug

        act
        btop
        cachix
        devenv
        fh
        gh
        gh-dash
        gh-poi
        ghq
        gitlab-ci-local
        go
        helm-with-plugins
        hwatch
        just
        kubeconform
        kubectl
        kustomize
        minikube
        ncdu
        neovide
        nh
        nix-init # https://github.com/nix-community/nix-init
        nix-tree
        nix-update # https://github.com/Mic92/nix-update
        nixpkgs-review
        nmap
        nurl
        progress
        psleep
        python3
        renovate # nixkit's renovate-jhc (JHOFER-Cloud fork), see flake.nix overlay
        retry
        rom # https://github.com/manic-systems/rom (nix output monitor)
        rsync
        speedtest-cli
        timer
        virt-viewer
        wget
        whois
      ]
      # NixOS gets these from programs._1password{,-gui} (modules/packages/nixos.nix)
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [_1password-cli _1password-gui];
  };
}
