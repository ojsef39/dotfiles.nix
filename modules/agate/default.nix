{
  flake.modules.homeManager.darwin = {inputs, ...}: {
    imports = [
      inputs.agate.homeManagerModules.default
    ];

    services.agate = {
      enable = true;
      config = builtins.readFile ./init.lua;
    };

    # Without it, activating an app (Zen) pulls you to the Space of its key window
    # (Little Zen); the Dock ignores AppleSpacesSwitchOnActivate for this.
    targets.darwin.defaults."com.apple.dock".workspaces-auto-swoosh = false;
  };
}
