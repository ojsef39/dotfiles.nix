let
  justCommand = dotPath: recipe: "NIX_GIT_PATH=${dotPath} just ${recipe}";
in {
  flake.modules.homeManager.darwin = {
    vars,
    pkgs,
    lib,
    baseLib,
    ...
  }: let
    dotPath = baseLib.mkDotPath vars pkgs;
  in {
    programs = {
      mac-mouse-fix.enable = true;
      default-browser = {
        enable = true;
        browser = "zen"; # browser = Arc.
      };
      nixupdater = {
        enable = true;
        flake = dotPath;
        terminal = "rex";
        command = lib.mkDefault (justCommand dotPath "upgrade");
      };
    };
  };

  # NOTE: not homeManager.personal: NixOS hosts import that too and nixupdater is
  # darwin-only, so setting it there fails their eval.
  flake.modules.darwin.personal = {
    vars,
    config,
    ...
  }: let
    nixupdater = config.home-manager.users.${vars.user.name}.programs.nixupdater;
  in {
    home-manager.users.${vars.user.name}.programs.nixupdater.command = justCommand nixupdater.flake "deploy";
  };
}
