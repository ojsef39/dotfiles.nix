{
  flake.modules.homeManager.JosefDesktop = {
    lib,
    pkgs,
    ...
  }: let
    hyper = "Ctrl+Alt+Mod";
    main = "DP-2";
    left = "HDMI-A-2";

    # agate's spaces. Named workspaces come first on their output, so hyper+1..4 on
    # the main monitor and hyper+1..3 on the left one reach them. Without the left
    # monitor, niri moves its workspaces to the main one.
    spaces = [
      {
        name = "web";
        output = main;
        match = "(?i)^zen.*$";
      }
      {
        name = "term";
        output = main;
        match = "^(kitty|Rex)$";
      }
      {
        name = "notes";
        output = main;
        match = "(?i)^(obsidian|linear)$";
      }
      {
        name = "games";
        output = main;
        match = "(?i)^(steam|steam_app_\\d+|epicgameslauncher|gamescope|.+\\.exe)$";
      }
      {
        name = "watch";
        output = left;
        match = "(?i)^firefox$";
        silent = true;
      }
      {
        name = "comms";
        output = left;
        match = "(?i)^(vesktop|discord|signal|whatsapp.*)$";
        silent = true;
      }
      {
        name = "music";
        output = left;
        match = "(?i)^spotify$";
        silent = true;
      }
    ];

    floating = [
      {app-id = "^(pavucontrol|nm-connection-editor|dev\\.noctalia\\.Noctalia)$";}
      {title = "^(Open File|Save File)$";}
    ];

    workspaceBinds = lib.listToAttrs (lib.concatMap (i: let
      n = toString i;
    in [
      {
        name = "${hyper}+${n}";
        value.focus-workspace = i;
      }
      {
        name = "${hyper}+Shift+${n}";
        value.move-column-to-workspace = i;
      }
    ]) (lib.range 1 9));

    media = lib.mapAttrs (_: cmd: {
      _props.allow-when-locked = true;
      spawn-sh = cmd;
    });
  in {
    home = {
      packages = [pkgs.maple-mono.NF];
      pointerCursor = {
        enable = true;
        name = "BreezeX-RosePine-Linux";
        package = pkgs.rose-pine-cursor;
        size = 24;
        gtk.enable = true;
        x11.enable = true;
      };
    };

    catppuccin.cursors.enable = false;

    # xremap forwards Cmd+C to kitty as super+c; without a kitty selection it reaches the app (Claude Code's own selection).
    programs.kitty.keybindings."super+c" = "copy_or_noop";

    wayland.windowManager.niri = {
      enable = true;
      settings = {
        input = {
          keyboard = {
            xkb.layout = "de";
            numlock = {};
          };
          mouse.accel-speed = -0.6;
          touchpad = {
            natural-scroll = {};
            scroll-factor = 0.4;
          };
          focus-follows-mouse = {};
        };

        cursor = {
          xcursor-theme = "BreezeX-RosePine-Linux";
          xcursor-size = 24;
        };

        layout = {
          gaps = 6;
          center-focused-column = "never";
          preset-column-widths._children = [
            {proportion = 0.33333;}
            {proportion = 0.5;}
            {proportion = 0.66667;}
          ];
          default-column-width.proportion = 1.0;
          focus-ring.off = {};
          border.off = {};
          shadow = {
            on = {};
            softness = 20;
            spread = 2;
            offset._props = {
              x = 0;
              y = 4;
            };
            color = "#00000066";
          };
        };

        hotkey-overlay.skip-at-startup = {};
        screenshot-path = null;

        # Lets Noctalia's notification actions activate windows.
        debug.honor-xdg-activation-with-invalid-serial = {};

        _children =
          [
            {
              output = {
                _args = [main];
                mode = "2560x1440@164.802";
                position._props = {
                  x = 0;
                  y = 0;
                };
              };
            }
            {
              output = {
                _args = [left];
                position._props = {
                  x = -1920;
                  y = 0;
                };
              };
            }
          ]
          ++ map (s: {
            workspace = {
              _args = [s.name];
              open-on-output = s.output;
            };
          })
          spaces
          ++ map (s: {
            window-rule =
              {
                match._props.app-id = s.match;
                # Little Zen opens on the current workspace, like agate.
                exclude._props.title = "^Little Zen$";
                open-on-workspace = s.name;
              }
              // lib.optionalAttrs (s.silent or false) {open-focused = false;};
          })
          spaces
          ++ map (m: {
            window-rule = {
              match._props = m;
              open-floating = true;
            };
          })
          floating
          ++ [
            # Zen sets the page title later, so this matches the title it opens with.
            {
              window-rule = {
                match._props.title = "^Little Zen$";
                open-floating = true;
                default-column-width.proportion = 0.6;
                default-window-height.proportion = 0.75;
              };
            }
            # Friends list, chats and dialogs float; only the main Steam window tiles.
            {
              window-rule = {
                match._props.app-id = "^steam$";
                exclude._props.title = "^Steam$";
                open-floating = true;
              };
            }
          ];

        binds =
          {
            # agate window binds (hyper = held Caps Lock via keyd).
            "${hyper}+H".focus-column-left = {};
            "${hyper}+J".focus-window-or-workspace-down = {};
            "${hyper}+K".focus-window-or-workspace-up = {};
            "${hyper}+L".focus-column-right = {};
            "${hyper}+Shift+H".move-column-left = {};
            "${hyper}+Shift+J".move-window-down = {};
            "${hyper}+Shift+K".move-window-up = {};
            "${hyper}+Shift+L".move-column-right = {};
            "${hyper}+Comma".focus-monitor-left = {};
            "${hyper}+Period".focus-monitor-right = {};
            "${hyper}+Shift+Comma".move-column-to-monitor-left = {};
            "${hyper}+Shift+Period".move-column-to-monitor-right = {};
            "${hyper}+F".maximize-column = {};
            "${hyper}+Shift+F".fullscreen-window = {};
            # Also sent by the MX Master's gesture button.
            "${hyper}+N".focus-workspace-down = {};
            "${hyper}+P".focus-workspace-up = {};
            "${hyper}+Tab".focus-column-right-or-first = {};
            "${hyper}+Shift+Tab".focus-column-left-or-last = {};
            "${hyper}+B".switch-preset-column-width = {};
            "${hyper}+E".expand-column-to-available-width = {};
            "${hyper}+A".toggle-window-floating = {};
            "${hyper}+C".center-column = {};
            # Tabbed columns stand in for agate's stacks.
            "${hyper}+S".toggle-column-tabbed-display = {};
            "${hyper}+X".consume-window-into-column = {};
            "${hyper}+Shift+X".expel-window-from-column = {};
            "${hyper}+minus".set-column-width = "-10%";
            "${hyper}+plus".set-column-width = "+10%";
            "${hyper}+Shift+minus".set-window-height = "-10%";
            "${hyper}+Shift+plus".set-window-height = "+10%";

            # Cmd-style binds (Mod = Cmd). Per-app Cmd+key and text keys live in xremap.
            "Mod+Q".close-window = {};
            "Ctrl+Mod+Q".spawn-sh = "noctalia msg session lock";
            "Mod+Return".spawn = "kitty";
            "Mod+Space".spawn-sh = "noctalia msg panel-toggle launcher";
            "Mod+Tab".spawn-sh = "noctalia msg window-switcher hold";
            "Mod+Shift+Tab".spawn-sh = "noctalia msg window-switcher hold reverse";
            "Mod+E".spawn = "luciole";
            "${hyper}+O".toggle-overview = {};
            "Mod+Shift+1".screenshot-screen = {};
            "Mod+Shift+2".screenshot = {};
            "Mod+Shift+3".spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all toggle";
            # Wayland apps can't grab global keys, so 1Password's own shortcut never fires.
            "Mod+Shift+P".spawn = ["1password" "--quick-access"];
            # Zen routes links from other apps to Little Zen, so this opens it without leaving the current app.
            "Mod+Shift+L".spawn = ["zen-beta" "about:newtab"];
            "Mod+Shift+E".quit = {};
            "Mod+Shift+Slash".show-hotkey-overlay = {};
          }
          // media {
            XF86AudioRaiseVolume = "noctalia msg volume-up";
            XF86AudioLowerVolume = "noctalia msg volume-down";
            XF86AudioMute = "noctalia msg volume-mute";
            XF86MonBrightnessUp = "noctalia msg brightness-up";
            XF86MonBrightnessDown = "noctalia msg brightness-down";
            XF86AudioPlay = "playerctl play-pause";
            XF86AudioPrev = "playerctl previous";
            XF86AudioNext = "playerctl next";
          }
          // workspaceBinds;
      };
    };
  };
}
