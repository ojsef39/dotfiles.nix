{
  flake.modules.homeManager.JosefDesktop = {
    lib,
    pkgs,
    ...
  }: let
    hyper = "Ctrl+Alt+Mod";
    main = "DP-2";
    left = "HDMI-A-2";
    toml = pkgs.formats.toml {};

    # agate's spaces, homed on their monitor in this order, so hyper+1..4 on the main
    # monitor and hyper+1..3 on the left one reach them. Patterns are case-sensitive.
    spaces = [
      {
        name = "web";
        output = main;
        match = "^[Zz]en";
      }
      {
        name = "term";
        output = main;
        match = "^(kitty|Rex)$";
      }
      {
        name = "notes";
        output = main;
        match = "^([Oo]bsidian|[Ll]inear)$";
      }
      {
        name = "games";
        output = main;
        match = "^([Ss]team|steam_app_[0-9]+|[Ee]pic[Gg]ames[Ll]auncher|epicgameslauncher|gamescope)$|[.][Ee][Xx][Ee]$";
      }
      {
        name = "watch";
        output = left;
        match = "^[Ff]irefox$";
        silent = true;
      }
      {
        name = "comms";
        output = left;
        match = "^([Vv]esktop|[Dd]iscord|com[.]discord[.]libdiscord|[Ss]ignal|[Ww]hats[Aa]pp.*)$";
        silent = true;
      }
      {
        name = "music";
        output = left;
        match = "^[Ss]potify$";
        silent = true;
      }
    ];

    floating = [
      {app_id = "^(pavucontrol|org[.]pulseaudio[.]pavucontrol|nm-connection-editor|dev[.]noctalia[.]Noctalia)$";}
      {title = "^(Open File|Save File)$";}
    ];

    windowRules =
      map (s:
        {
          match = {
            app_id = s.match;
            # Little Zen opens on the current workspace, like agate. Umbriel re-runs these rules on the
            # first title change, so the page title ("<page> — Little Zen") must not match either.
            title = "^(?!.*Little Zen$)";
          };
          default_workspace = s.name;
        }
        // lib.optionalAttrs (s.silent or false) {default_focused = false;})
      spaces
      ++ map (m: {
        match = m;
        default_floating = true;
      })
      floating
      ++ [
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_maximize = false;
          default_focused = false;
          focus_on_activate = false;
          default_floating_size_px = {
            width = 640;
            height = 360;
          };
          default_position = {
            x = 20;
            y = 20;
            anchor = "top_right";
          };
        }
        # Little Zen opens titled "Little Zen", later "<page> — Little Zen".
        {
          match.title = "Little Zen$";
          default_floating = true;
          default_floating_size = {
            width = 0.6;
            height = 0.75;
          };
        }
        # Friends list, chats and dialogs float; the main window and Big Picture tile.
        {
          match = {
            app_id = "^steam$";
            title = "^(?!Steam$|Steam Big Picture)";
          };
          default_floating = true;
        }
        {
          match = {
            app_id = "^steam$";
            title = "^Friends List$";
          };
          default_position = {
            x = 8;
            y = 62;
            anchor = "bottom_right";
          };
        }
        # Only applies when the window opens in Big Picture; Sunshine fullscreens a later switch.
        {
          match = {
            app_id = "^steam$";
            title = "[Bb]ig [Pp]icture";
          };
          default_fullscreen = true;
        }
      ];

    # Umbriel centers tiled columns and floating windows with separate actions.
    center = pkgs.writeShellScript "umbriel-center" ''
      if ${lib.getExe' pkgs.umbriel "umbriel"} focused-window --json | ${lib.getExe pkgs.jq} -e .floating >/dev/null; then
        ${lib.getExe' pkgs.umbriel "umbriel"} msg window-center
      else
        ${lib.getExe' pkgs.umbriel "umbriel"} msg column-center
      fi
    '';

    # Turns the real monitors back on blind if a Sunshine stream ended without its cleanup.
    outputsOn = pkgs.writeShellScript "umbriel-outputs-on" ''
      ${lib.getExe pkgs.wlr-randr} --output ${main} --on --mode 2560x1440@164.802
      ${lib.getExe pkgs.wlr-randr} --output ${left} --on --preferred
    '';

    workspaceBinds = lib.listToAttrs (lib.concatMap (i: let
      n = toString i;
    in [
      {
        name = "${hyper}+${n}";
        value = "workspace-switch --index ${n}";
      }
      {
        name = "${hyper}+Shift+${n}";
        value = "column-move-to-workspace --index ${n}";
      }
    ]) (lib.range 1 9));

    once = action: {
      inherit action;
      repeat = false;
    };

    media = lib.mapAttrs (_: action: {
      action = "spawn ${action}";
      allow_when_locked = true;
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

    xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" {
      general = {
        show_cheatsheet = false;
        # Lets Noctalia's notification actions activate windows.
        focus_on_activate = true;
      };

      input = {
        keyboard = {
          layout = "de";
          numlock_toggle = true;
        };
        mouse.sensitivity = -0.6;
        touchpad = {
          natural_scroll = true;
          scroll_factor = 0.4;
        };
        cursor = {
          theme = "BreezeX-RosePine-Linux";
          size = 24;
        };
        focus.follows_mouse = "sloppy";
      };

      layout = {
        gap = 6;
        extent_presets = [0.33333 0.5 0.66667];
        scrolling = {
          default_extent_fraction = 1.0;
          center_focused = "never";
        };
      };

      appearance = {
        border_width = 0;
        corner_radius = 10;
        shadow = {
          enabled = true;
          softness = 20;
          offset_x = 0;
          offset_y = 4;
        };
      };
      colors.shadow = "#00000066";

      window_rule = windowRules;

      hot_corners.top_left = {
        enabled = true;
        delay_ms = 0;
        action = "overview-toggle";
      };

      output = {
        ${main} = {
          mode = "2560x1440@164.802";
          vrr = "fullscreen";
          position = [0 0];
          focus_at_startup = true;
          workspaces = map (s: s.name) (lib.filter (s: s.output == main) spaces);
        };
        ${left} = {
          position = [(-1920) 0];
          workspaces = map (s: s.name) (lib.filter (s: s.output == left) spaces);
        };
      };

      keybinds =
        {
          # agate window binds (hyper = held Caps Lock via keyd).
          "${hyper}+H" = "window-focus-left";
          "${hyper}+J" = "window-focus-or-workspace-down";
          "${hyper}+K" = "window-focus-or-workspace-up";
          "${hyper}+L" = "window-focus-right";
          "${hyper}+Shift+H" = "column-move-left";
          "${hyper}+Shift+J" = "window-move-down";
          "${hyper}+Shift+K" = "window-move-up";
          "${hyper}+Shift+L" = "column-move-right";
          "${hyper}+Comma" = "output-focus-left";
          "${hyper}+Period" = "output-focus-right";
          "${hyper}+Shift+Comma" = "column-move-to-output-left";
          "${hyper}+Shift+Period" = "column-move-to-output-right";
          "${hyper}+F" = once "window-toggle-maximize";
          "${hyper}+Shift+F" = once "window-toggle-fullscreen";
          # Also sent by the MX Master's gesture button.
          "${hyper}+N" = "workspace-next";
          "${hyper}+P" = "workspace-previous";
          "${hyper}+Tab" = "window-focus-next";
          "${hyper}+Shift+Tab" = "window-focus-previous";
          "${hyper}+B" = "window-cycle-primary-extent";
          "${hyper}+E" = "window-set-primary-extent 1.0";
          "${hyper}+A" = once "window-toggle-floating";
          "${hyper}+C" = once "spawn ${center}";
          # Tabbed columns stand in for agate's stacks.
          "${hyper}+S" = once "column-toggle-tabbed";
          "${hyper}+X" = "window-consume-from-right";
          "${hyper}+Shift+X" = "window-consume-or-expel-right";
          "${hyper}+minus" = "window-modify-primary-extent -0.1";
          "${hyper}+plus" = "window-modify-primary-extent 0.1";
          "${hyper}+Shift+minus" = "window-modify-secondary-extent -0.1";
          "${hyper}+Shift+plus" = "window-modify-secondary-extent 0.1";
          "${hyper}+O" = once "overview-toggle";
          "${hyper}+I" = once "spawn noctalia msg panel-toggle control-center";
          "${hyper}+Shift+M" = {
            action = "spawn ${outputsOn}";
            repeat = false;
            allow_when_locked = true;
          };

          # Cmd-style binds (Mod = Cmd). Per-app Cmd+key and text keys live in xremap.
          "Mod+Q" = once "window-close";
          "Ctrl+Mod+Q" = once "spawn noctalia msg session lock";
          "Ctrl+Mod+Shift+Q" = once "spawn noctalia msg panel-toggle session";
          "Mod+Return" = once "spawn kitty";
          "Mod+Space" = once "spawn noctalia msg panel-toggle launcher";
          "Mod+WheelLeft" = "layout-scroll-left";
          "Mod+WheelRight" = "layout-scroll-right";
          "Mod+Tab" = "spawn noctalia msg window-switcher hold";
          "Mod+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
          "Mod+Alt+Space" = once "spawn luciole";
          "Mod+Shift+V" = once "spawn noctalia msg panel-toggle clipboard";
          "Mod+Shift+1" = once "spawn noctalia msg screenshot-fullscreen";
          "Mod+Shift+2" = once "spawn noctalia msg screenshot-region";
          "Mod+Shift+3" = once "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";
          # Zen routes links from other apps to Little Zen, so this opens it without leaving the current app.
          "Mod+Shift+L" = once "spawn zen-beta about:newtab";
          "Mod+Shift+Slash" = once "cheatsheet-toggle";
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
}
