{
  flake.modules.nixos.JosefDesktop = {
    config,
    lib,
    pkgs,
    vars,
    ...
  }: let
    steam-run-url = pkgs.writeShellApplication {
      name = "steam-run-url";
      text = ''
        echo "$1" > "/run/user/$(id --user)/steam-run-url.fifo"
      '';
      runtimeInputs = [pkgs.coreutils];
    };

    #FIX: https://github.com/NixOS/nixpkgs/issues/463989
    # https://discourse.nixos.org/t/sunshine-self-hosted-game-stream/25608/33
    # labels: upstream, bug, os:nix
    steam-run-url-service-script = pkgs.writeText "steam-run-url-service.py" ''
      import os
      from pathlib import Path
      import subprocess

      pipe_path = Path(f'/run/user/{os.getuid()}/steam-run-url.fifo')
      try:
          pipe_path.parent.mkdir(parents=True, exist_ok=True)
          pipe_path.unlink(missing_ok=True)
          os.mkfifo(pipe_path, 0o600)
          steam_env = os.environ.copy()
          steam_env["QT_QPA_PLATFORM"] = "wayland"
          procs = []
          while True:
              procs = [p for p in procs if p.poll() is None]
              with pipe_path.open(encoding='utf-8') as pipe:
                  url = pipe.read().strip()
                  if url:
                      proc = subprocess.Popen(
                          ['/run/current-system/sw/bin/steam', url],
                          env=steam_env,
                      )
                      procs.append(proc)
      finally:
          pipe_path.unlink(missing_ok=True)
    '';

    # Window rules only fullscreen windows that open in Big Picture, not a running Steam window that switches to it.
    steam-bigpicture-fullscreen = pkgs.writeShellApplication {
      name = "steam-bigpicture-fullscreen";
      runtimeInputs = [pkgs.umbriel pkgs.jq pkgs.coreutils];
      text = ''
        for _ in $(seq 60); do
          window=$(umbriel windows --json | jq -c 'first(.[] | select(.app_id == "steam" and (.title // "" | test("big picture"; "i")))) // empty')
          if [ -n "$window" ]; then
            if [ "$(jq -r .fullscreen <<<"$window")" != true ]; then
              umbriel msg window-focus "$(jq -r .id <<<"$window")"
              umbriel msg window-toggle-fullscreen
            fi
            exit 0
          fi
          sleep 0.5
        done
      '';
    };

    # Each stream gets its own Umbriel output at the client's resolution; see
    # https://github.com/noctalia-dev/umbriel/blob/main/docs/user/streaming.md
    umbriel-stream-output = pkgs.writeShellApplication {
      name = "umbriel-stream-output";
      runtimeInputs = [pkgs.umbriel pkgs.jq pkgs.coreutils pkgs.wlr-randr];
      text = ''
        name=sunshine
        physical=(DP-2 HDMI-A-2)
        # A monitor that slept while disabled comes back as never-lit, and output-enable fails without a mode.
        modes=("--mode 2560x1440@164.802" "--preferred")

        on_stream() {
          umbriel windows --json | jq -r --arg out "$name" '.[] | select(.output == $out) | .id'
        }

        # Destroying an output that still holds windows crashes Umbriel (null output in View::enterForeignOutput).
        evacuate() {
          local index output id
          read -r index output < <(umbriel workspaces --json | jq -r --arg out "$name" '
            [.[] | select(.output != $out and .active)] | (map(select(.focused)) + .) | first
            | "\(.index) \(.output)" // empty') || return 0
          [ -n "$output" ] || return 0
          for id in $(on_stream); do
            umbriel msg window-focus "$id"
            umbriel msg window-move-to-workspace-silent --index "$index" --output "$output"
          done
        }

        destroy_if_empty() {
          if [ -z "$(on_stream)" ]; then
            umbriel output-destroy "$name" >/dev/null 2>&1 || true
          fi
        }

        case "$1" in
          create)
            evacuate
            destroy_if_empty
            umbriel output-create "$name" \
              "''${SUNSHINE_CLIENT_WIDTH:-1920}x''${SUNSHINE_CLIENT_HEIGHT:-1080}@''${SUNSHINE_CLIENT_FPS:-60}" >/dev/null || true
            # The real monitors' workspaces move onto the stream and return when they are enabled again.
            for out in "''${physical[@]}"; do
              umbriel msg output-disable "$out" || true
            done
            ;;
          remove)
            for i in "''${!physical[@]}"; do
              # shellcheck disable=SC2086
              wlr-randr --output "''${physical[$i]}" --on ''${modes[$i]} || true
            done
            # Give returning workspaces and windows the app's undo command closes up to 5 seconds.
            i=0
            while [ -n "$(on_stream)" ] && [ "$i" -lt 25 ]; do
              sleep 0.2
              i=$((i + 1))
            done
            evacuate
            destroy_if_empty
            ;;
        esac
      '';
    };
  in {
    services = {
      sunshine = {
        enable = true;
        autoStart = true;
        openFirewall = true;
        package = pkgs.sunshine.override {cudaSupport = true;};

        settings = {
          sunshine_name = config.networking.hostName;
          port = 48100;
          capture = "wlr";
          output_name = "sunshine";
          global_prep_cmd = builtins.toJSON [
            {
              do = "${umbriel-stream-output}/bin/umbriel-stream-output create";
              undo = "${umbriel-stream-output}/bin/umbriel-stream-output remove";
            }
          ];
          csrf_allowed_origins = "https://josefdesktop:48101";
          external_ip = "dyn-v4-gw-hla1.hofer.network";
        };

        applications = {
          apps = [
            {
              name = "Desktop";
              image-path = "desktop.png";
            }
            {
              name = "Steam Big Picture";
              image-path = "steam.png";
              detached = [
                "${steam-run-url}/bin/steam-run-url steam://open/bigpicture"
                (lib.getExe steam-bigpicture-fullscreen)
              ];
              prep-cmd = [
                {
                  do = "";
                  undo = "${steam-run-url}/bin/steam-run-url steam://close/bigpicture";
                }
              ];
              exclude-global-prep-cmd = "false";
              auto-detach = "true";
            }
          ];
        };
      };
    };

    systemd.user.services = {
      steam-run-url-service = {
        enable = true;
        description = "Listens for steam:// URLs and starts Steam games";
        wantedBy = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        after = ["graphical-session.target"];
        serviceConfig.Restart = "on-failure";
        script = "${pkgs.python3}/bin/python3 ${steam-run-url-service-script}";
      };
      sunshine.path = [steam-run-url];
    };

    # Fix permissions for uinput device, required for mouse/keyboard input
    hardware.uinput.enable = true;
    users.users.${vars.user.name}.extraGroups = ["uinput"];

    # libvirtualhid needs /dev/uhid to emulate a DualSense, otherwise it falls back to Xbox
    services.udev.extraRules = ''
      SUBSYSTEM=="misc", KERNEL=="uhid", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uhid"
    '';
  };
}
