{
  flake.modules.homeManager.JosefDesktop = {
    inputs,
    pkgs,
    ...
  }: let
    storm = pkgs.fetchurl {
      url = "https://media.githubusercontent.com/media/frostplexx/dotfiles-assets.nix/refs/heads/main/wallpapers/wallpaper.jpg";
      hash = "sha256-bkT9b7BCrtyk9yXcGuqZilxlMy3ipSG34kWYaHrhCSc=";
    };
    # The picker takes one folder: the storm wallpaper plus the Catppuccin set.
    wallpapers = pkgs.runCommandLocal "noctalia-wallpapers" {} ''
      mkdir -p $out
      ln -s ${storm} $out/storm-at-sea.jpg
      ln -s ${inputs.catppuccin-wallpapers}/*.{jpg,png} $out/
    '';
    avatar = pkgs.fetchurl {
      url = "https://github.com/ojsef39.png?size=460";
      hash = "sha256-RNS23zLUoLsELrnHbCGK/EsFZJBuiXJvQQqZoRMW5cM=";
    };
    font = "Maple Mono NF";
    kube-faults = pkgs.writeShellApplication {
      name = "kube-faults";
      text = builtins.readFile ./kube-faults.sh;
      runtimeInputs = [pkgs.coreutils pkgs.jq pkgs.kubectl];
    };
    # Firefox only saves its session when its windows close; on SIGTERM it exits like a crash.
    graceful-power = pkgs.writeShellApplication {
      name = "graceful-power";
      runtimeInputs = [pkgs.coreutils pkgs.glib pkgs.jq pkgs.libnotify];
      text = ''
        action=$1
        windows=$(umbriel windows --json)
        for id in $(jq -r '.[].id' <<<"$windows"); do
          umbriel msg window-close "$id" || true
        done

        pids=$(jq -c '[.[].pid] | unique' <<<"$windows")
        out=$(mktemp)
        notifier=
        shown=
        close_notification() {
          [ -n "$notifier" ] || return 0
          gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications \
            --method org.freedesktop.Notifications.CloseNotification "$(head -1 "$out")" >/dev/null || true
          kill "$notifier" 2>/dev/null || true
        }
        abort() {
          close_notification
          rm -f "$out"
          exit "$1"
        }

        # A failed query must never look like "all apps closed".
        remaining() {
          local windows
          if ! windows=$(umbriel windows --json); then
            notify-send -u critical -a Session "Power action aborted" "Could not list open windows"
            abort 1
          fi
          jq -r --argjson pids "$pids" \
            '[.[] | select(.pid | IN($pids[])) | if (.app_id // "") == "" then "unnamed window" else .app_id end] | unique | join(", ")' \
            <<<"$windows"
        }

        # Prints the chosen action once the notification is gone; dismissing it counts as cancel.
        notification_result() {
          [ -n "$notifier" ] || return 0
          kill -0 "$notifier" 2>/dev/null && return 0
          local act
          act=$(sed -n 2p "$out")
          echo "''${act:-cancel}"
        }

        for _ in $(seq 30); do
          apps=$(remaining) || abort 1
          [ -z "$apps" ] && break
          sleep 0.1
        done

        forced=
        while :; do
          case "$(notification_result)" in
            cancel) abort 0 ;;
            now)
              forced=1
              break
              ;;
          esac
          apps=$(remaining) || abort 1
          [ -n "$apps" ] || break
          if [ "$apps" != "$shown" ]; then
            close_notification
            notify-send -p -u critical -a Session -A now="Continue anyway" -A cancel=Cancel \
              "Waiting for apps to close" "Still open: $apps" >"$out" &
            notifier=$!
            shown=$apps
            for _ in $(seq 10); do [ -s "$out" ] && break; sleep 0.1; done
          fi
          sleep 0.2
        done
        [ "$(notification_result)" = cancel ] && abort 0
        close_notification
        rm -f "$out"

        # Apps that hide to the tray keep running; give the rest time to finish writing state.
        if [ -z "$forced" ]; then
          for _ in $(seq 100); do
            alive=
            for pid in $(jq -r '.[]' <<<"$pids"); do kill -0 "$pid" 2>/dev/null && alive=1; done
            [ -z "$alive" ] && break
            sleep 0.1
          done
        fi
        exec systemctl "$action"
      '';
    };
  in {
    imports = [
      inputs.noctalia.homeModules.default
      inputs.luciole.homeModules.default
    ];

    programs.luciole = {
      enable = true;
      package = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
    xdg.mimeApps.defaultApplications."inode/directory" = ["dev.noctalia.luciole.desktop"];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      extraPackages = [
        pkgs.ddcutil
        pkgs.gpu-screen-recorder
        kube-faults
        pkgs.slurp
      ];
      settings = {
        plugins = {
          enabled = ["noctalia/screen_recorder" "ojsef39/kube-faults"];
          # An explicit source list replaces the defaults, so both repositories are pinned here.
          source = [
            {
              name = "official";
              kind = "path";
              location = "${inputs.noctalia-plugins}";
              enabled = true;
            }
            {
              name = "community";
              kind = "path";
              location = "${inputs.noctalia-community-plugins}";
              enabled = true;
            }
            {
              name = "local";
              kind = "path";
              location = "${./noctalia-plugins}";
              enabled = true;
            }
          ];
        };
        plugin_settings."noctalia/screen_recorder".hide_inactive = true;

        audio.colorize_icons = true;
        battery.device."/org/freedesktop/UPower/devices/battery_hidpp_battery_0".warning_threshold = 25;

        # Neither monitor has a kernel backlight; Noctalia dims them over DDC/CI.
        brightness = {
          enable_ddcutil = true;
          monitor = {
            DP-2.backend = "ddcutil";
            HDMI-A-2.backend = "ddcutil";
          };
        };

        bar.default = {
          background_opacity = 1.0;
          capsule = true;
          capsule_border_width = 0;
          capsule_group = [
            {
              accordion = true;
              accordion_direction = "end";
              border_width = 0;
              enabled = true;
              fill = "surface_container";
              id = "g1";
              members = ["cpu" "gpu" "ram" "temp" "net_down" "net_up"];
              opacity = 1.0;
              padding = 7;
            }
            {
              accordion = false;
              accordion_direction = "end";
              border_width = 0;
              enabled = true;
              fill = "surface_container";
              id = "g2";
              members = ["control-center" "clock"];
              opacity = 1.0;
              padding = 3;
              widget_spacing = 3;
            }
          ];
          capsule_padding = 7;
          capsule_thickness = 0.7;
          center = ["audio_visualizer"];
          compositor_blur = false;
          concave_edge_corners = true;
          end = ["recorder" "group:g1" "kube" "tray"];
          font_family = font;
          margin_edge = 0;
          margin_ends = "0%";
          padding = 7;
          position = "top";
          radius = 0;
          radius_bottom_left = 10;
          radius_bottom_right = 10;
          shadow = false;
          start = ["group:g2" "workspaces"];
          thickness = 35;
          widget_spacing = 10;
        };

        control_center = {
          hidden_tabs = ["weather" "calendar"];
          show_avatar_border = false;
          show_session_button = true;
          calendar.show_events_card = false;
          media.show_visualizer = false;
        };

        # Mac: screensaver/lock 3m, display off 20m; suspend later than the Mac on purpose.
        idle = {
          behavior_order = ["lock" "screen-off" "suspend"];
          behavior = {
            lock = {
              enabled = true;
              timeout = 180;
              action = "lock";
            };
            screen-off = {
              enabled = true;
              timeout = 1200;
              action = "screen_off";
            };
            suspend = {
              enabled = true;
              timeout = 1800;
              action = "lock_and_suspend";
            };
          };
        };

        location = {
          latitude = 48.1;
          longitude = 11.6;
        };
        nightlight = {
          enabled = true;
          temperature_night = 4000;
        };

        lockscreen = {
          blurred_desktop = false;
          transition = ["crt"];
        };

        notification.position = "top_center";

        shell = {
          session.power = {
            reboot = "${pkgs.lib.getExe graceful-power} reboot";
            shutdown = "${pkgs.lib.getExe graceful-power} poweroff";
          };
          avatar_path = "${avatar}";
          launch_apps_as_systemd_services = true;
          screenshot.save_to_file = false;
          animation.speed = 2.0;
          button_borders = false;
          card_borders = false;
          corner_radius_scale = 1.5;
          font_family = font;
          input_borders = false;
          panel = {
            border_width = 0;
            launcher_placement = "floating";
            launcher_position = "center";
            open_near_click_control_center = true;
            session_placement = "floating";
            session_position = "center";
            polkit_placement = "floating";
            polkit_position = "center";
            transparency_mode = "glass";
          };
          polkit_agent = true;
          polkit_colorize_icons = true;
          popup_borders = false;
          settings_show_advanced = true;
        };

        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Catppuccin";
          # Only Noctalia's own apps; the rest have their own Catppuccin config.
          templates.builtin_ids = ["luciole"];
        };

        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          directory = "${wallpapers}";
          default.path = "${wallpapers}/storm-at-sea.jpg";
          transition = ["fade"];
          automation = {
            enabled = true;
            interval_seconds = 1800;
            order = "random";
          };
        };

        widget = {
          audio_visualizer = {
            capsule = false;
            width = 100;
            actions.left = "panel-toggle control-center media";
          };
          clock.actions.left = "panel-toggle control-center notifications";
          "control-center" = {
            custom_label = "󱄅";
            scale = 1.5;
            show_glyph = false;
          };
          cpu = {
            font_family = font;
            font_scale = 0.95;
          };
          gpu = {
            type = "sysmon";
            stat = "gpu_usage";
            font_family = font;
            font_scale = 0.95;
          };
          net_down = {
            type = "sysmon";
            stat = "net_rx";
            network_speed_unit = "mb";
            font_family = font;
            font_scale = 0.95;
          };
          net_up = {
            type = "sysmon";
            stat = "net_tx";
            network_speed_unit = "mb";
            font_family = font;
            font_scale = 0.95;
          };
          ram = {
            font_family = font;
            font_scale = 0.97;
            label_show_units = false;
          };
          temp.label_show_units = false;
          workspaces = {
            style = "focus_hint";
            label_source = "name";
            max_label_chars = 2;
            show_labels = false;
          };
          recorder.type = "noctalia/screen_recorder:recorder";
          kube.type = "ojsef39/kube-faults:status";
        };
      };
    };
  };
}
