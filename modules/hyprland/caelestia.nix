{
  flake.modules.homeManager.JosefDesktop = {inputs, ...}: {
    programs.caelestia = {
      enable = true;
      systemd.enable = false; # Started from hyprland directly
      cli = {
        enable = true;
        settings.theme.enableGtk = false;
      };
      settings = {
        bar.status = {
          showBattery = false;
          showMicrophone = true;
          showWifi = false;
        };
        menu.layout = "modern";
        lock.hideNotifs = true;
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
        theme = {
          preset = "custom";
          fonts = {
            default = "Maple Mono NF";
            icon = "Material Symbols Rounded";
          };
          colors = {
            background = "#24273A"; # base
            backgroundAlt = "#363A4F"; # surface0
            foreground = "#CAD3F5"; # text
            foregroundAlt = "#A5ADCB"; # subtext0
            primary = "#8AADF4"; # blue
            primaryAlt = "#B7BDF8"; # lavender
            secondary = "#C6A0F6"; # mauve
            error = "#ED8796"; # red
            success = "#A6DA95"; # green
            warning = "#EED49F"; # yellow
          };
          rounding = 10;
          blur = true;
        };
      };
    };
  };
}
