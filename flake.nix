{
  #TODO: CI test for external config (nix-work mock)
  #Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/505
  description = "ojsef39 dotfiles.nix configuration";
  inputs = {
    # nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1.tar.gz"; # latest unstable
    nixpkgs.url = "https://flakehub.com/f/JHOFER-Cloud/NixOS-nixpkgs/0.1.tar.gz"; # latest nixpkgs-unstable
    # nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # nixpkgs-stable.url = "https://flakehub.com/f/NixOS/nixpkgs/*"; # latest stable release
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # Recursively imports .nix files, paths containing `/_` are skipped.
    import-tree.url = "github:denful/import-tree";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs_fork = {
      url = "github:ojsef39/nixpkgs/helm-schema-split-fork";
      inputs.nixpkgs.follows = "nixpkgs";
      # url = "/Users/josefhofer/CodeProjects/github.com/ojsef39/nixpkgs";
      # url = "/Users/josefhofer/CodeProjects/github.com/ojsef39/nixpkgs";
    };
    home-manager = {
      url = "https://flakehub.com/f/nix-community/home-manager/0.1.tar.gz"; # latest master
      # url = "/Users/josefhofer/CodeProjects/github.com/nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "https://flakehub.com/f/nix-darwin/nix-darwin/0.1.tar.gz"; # latest master
      inputs.nixpkgs.follows = "nixpkgs";
    };
    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/0.1";
    };
    rom = {
      url = "github:manic-systems/rom";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixkit = {
      url = "https://flakehub.com/f/JHOFER-Cloud/frostplexx-nixkit/0.1.tar.gz";
      # url = "/Users/josefhofer/CodeProjects/github.com/frostplexx/nixkit";
      # inputs.nixpkgs.follows = "nixpkgs"; #NOTE: CI-built binaries only match nixkit's own nixpkgs
    };
    agate = {
      url = "github:frostplexx/agate-wm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # ⬇️ Leave here as example for building from source instead of nixpkg repo:
    # nh = {
    #   url = "github:nix-community/nh";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # IMPORTANT: To ensure compatibility with the latest Firefox version, use nixpkgs-unstable.
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix?ref=latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pinned to 1.0.40; versions after this break MCP integration.
    nixpkgs-copilot-cli.url = "github:NixOS/nixpkgs/3df3d1dbd49472b0cb5b921ef9f3cab8ee39f5f6";
    # TODO: drop once coderabbit-cli is in nixpkgs
    # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/2489
    nixpkgs-coderabbit-cli.url = "github:lucperkins/nixpkgs/coderabbit-cli";
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # No nixpkgs follows: nkl-sofka.cachix.org only has builds against sofka's own nixpkgs
    sofka.url = "github:nklmilojevic/sofka";
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex-app = {
      url = "https://blob.superlogical.com/download/rex-app/preview/latest.dmg";
      flake = false;
    };

    # ==== Pinned sources ====
    archive-linear-issue = {
      url = "github:ddikman/archive-linear-issue";
      flake = false;
    };
    beamng-earth = {
      url = "github:TecnaGamer/BeamNG.Earth";
      flake = false;
    };
    catppuccin-wallpapers = {
      url = "github:orangci/walls-catppuccin-mocha";
      flake = false;
    };
    fish-completion-sync = {
      url = "github:pfgray/fish-completion-sync";
      flake = false;
    };
    midnight-discord = {
      url = "github:refact0r/midnight-discord";
      flake = false;
    };
    noctalia-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    sofka-plugins = {
      url = "github:nklmilojevic/sofka-plugins";
      flake = false;
    };
    smart-splits-nvim = {
      url = "github:smart-splits-nvim/smart-splits.nvim";
      flake = false;
    };
    smart-splits-backend-kitty = {
      url = "github:smart-splits-nvim/backend-kitty";
      flake = false;
    };
    smart-splits-backend-rex = {
      url = "github:rawnly/smart-splits-backend-rex";
      flake = false;
    };
  };

  # Dendritic pattern: see README.md for the module aggregates this flake
  # publishes and how a downstream flake consumes them.
  outputs = inputs: inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}
