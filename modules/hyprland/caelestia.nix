{
  flake.modules.homeManager.JosefDesktop = {
    config,
    inputs,
    lib,
    ...
  }: {
    programs.caelestia = {
      enable = true;
      systemd.enable = false; # Started from hyprland directly
      cli = {
        enable = true;
        # Only the shell takes the scheme; the apps have their own Catppuccin config.
        settings.theme = lib.genAttrs [
          "enableBtop"
          "enableCava"
          "enableChromium"
          "enableDiscord"
          "enableFuzzel"
          "enableGtk"
          "enableHtop"
          "enableHypr"
          "enableNvtop"
          "enablePandora"
          "enableQt"
          "enableSpicetify"
          "enableTerm"
          "enableWarp"
          "enableZed"
        ] (_: false);
      };
      settings = {
        bar.statusIcons = map (id: {
          inherit id;
          enabled = true;
        }) ["lockStatus" "microphone" "network" "bluetooth"];
        lock.hideNotifs = true;
        # Hibernate is disabled (no swap), so its session button suspends instead.
        session = {
          commands.hibernate = ["suspend"];
          icons.hibernate = "bedtime";
        };
        sidebar.showOnHover = true;
        general = {
          # Mac: screensaver/lock 3m, display off 20m; suspend later than the Mac on purpose.
          idle = {
            lockBeforeSleep = true;
            inhibitWhenAudio = true;
            timeouts = [
              {
                timeout = 180;
                idleAction = "lock";
              }
              {
                timeout = 1200;
                idleAction = "dpms off";
                returnAction = "dpms on";
              }
              {
                timeout = 1800;
                idleAction = ["suspend"];
              }
            ];
          };
          apps.terminal = ["kitty"];
        };
        paths.wallpaperDir = "${inputs.catppuccin-wallpapers}";
      };
    };

    # The colour scheme is CLI state (~/.local/state/caelestia/scheme.json), not shell.json.
    home.activation.caelestiaScheme = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run ${config.programs.caelestia.cli.package}/bin/caelestia scheme set -n catppuccin -f macchiato -m dark
    '';
  };
}
