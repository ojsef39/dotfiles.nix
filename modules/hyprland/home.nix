{
  flake.modules.homeManager.JosefDesktop = {
    pkgs,
    inputs,
    ...
  }: let
    rose-pine-hyprcursor = inputs.rose-pine-hyprcursor.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    # NOTE: the config is Lua now (Hyprland 0.57 dropped hyprlang), so
    # catppuccin/nix's hyprland module could be enabled. It isn't yet: the
    # three Macchiato colours (blue/mauve/surface0) are inlined in hyprland.lua.
    catppuccin = {
      hyprland.enable = false;
      # Cursors are rose-pine here, not catppuccin.
      cursors.enable = false;
    };

    nix.settings = {
      extra-substituters = ["https://hyprland.cachix.org"];
      extra-trusted-substituters = ["https://hyprland.cachix.org"];
      extra-trusted-public-keys = ["hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="];
    };

    # NOTE: If something is broken or didnt change try following first:
    # 1. `hyprctl reload` (and `hyprctl configerrors`)
    # 2. `pkill -f caelestia-shell` wait a sec and then `caelestia shell -d &`

    home.packages = [rose-pine-hyprcursor];

    # hyprland.lua forwards Cmd+C to kitty as super+c; without a kitty selection it reaches the app (Claude Code's own selection).
    programs.kitty.keybindings."super+c" = "copy_or_noop";

    wayland.windowManager.hyprland = {
      enable = true;
      # Hyprland ≥ 0.57 only reads hyprland.lua.
      configType = "lua";

      # Rendered as `hl.plugin.load(...)` at the top of hyprland.lua, so a reload
      # picks up a rebuilt plugin (no more stale exec-once store path).
      plugins = [pkgs.hypr-kinetic-scroll];

      # Everything else lives in plain Lua, laid out like modules/agate/init.lua
      # so the Mac and desktop window managers are easy to keep in sync.
      extraConfig = builtins.readFile ./hyprland.lua;
    };
  };
}
