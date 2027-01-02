{
  flake.modules.homeManager.base = {
    pkgs,
    lib,
    vars,
    inputs,
    ...
  }: let
    # Extend lib with nvf's DAG utilities
    nvfLib = inputs.nvf.lib.nvim;
    extendedLib = lib.extend (_: _: {nvim = nvfLib;});
  in {
    imports = [
      inputs.nvf.homeModules.default
    ];

    programs.nvf = {
      enable = lib.mkDefault true;
      settings.vim = lib.mkMerge [
        # Base settings
        {
          viAlias = true;
          vimAlias = true;
          globals.editorconfig = true;

          # Theme
          theme = {
            enable = true;
            default = "catppuccin";
            themes.catppuccin = {
              enable = true;
              setupOpts = {
                flavour = "macchiato";
                transparent_background = true;
                float.transparent = true;
              };
            };
            catppuccin.integrations = {
              gitsigns.enable = true;
              navic.enable = true;
              noice.enable = true;
            };
            extraConfig = ''
              -- Custom LineNr highlights
              vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "#403d52", bold = false })
              vim.api.nvim_set_hl(0, "LineNr", { fg = "#c4a7e7", bold = true })
              vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "#403d52", bold = false })
            '';
          };
        }

        # Import all module files - they return vim.* attribute sets
        (import ./_parts/options.nix {
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/autocmds.nix {
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/keymaps.nix {
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/languages.nix {
          inherit pkgs;
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/plugins.nix {
          inherit pkgs;
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/plugins-custom.nix {
          inherit pkgs inputs;
          lib = extendedLib;
          inherit vars;
        })
        (import ./_parts/extra-config.nix {
          lib = extendedLib;
          inherit vars;
        })
      ];
    };
  };
}
