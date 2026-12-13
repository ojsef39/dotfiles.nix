{
  flake.modules.nixos.JosefDesktop = {
    lib,
    pkgs,
    vars,
    ...
  }: let
    terminals = ["kitty"];
    combos = lib.mapAttrs' (k: v: lib.nameValuePair "Super-${k}" v);

    config = (pkgs.formats.yaml {}).generate "xremap.yml" {
      # German layout: the key labeled Z sends KEY_Y.
      key_aliases.z = "KEY_Y";
      keymap = [
        # Terminals keep Alt for the shell's word keys and get Home/End/Ctrl+U for Cmd,
        # as kitty does on macOS. Other Cmd keys reach kitty's own super+ binds.
        {
          name = "terminal";
          application.only = terminals;
          exact_match = true;
          remap = combos {
            v = "C-Shift-v";
            t = "C-Shift-t";
            w = "C-Shift-w";
            n = "C-Shift-n";
            Left = "Home";
            Right = "End";
            Shift-Left = "Shift-Home";
            Shift-Right = "Shift-End";
            BackSpace = "C-u";
          };
        }
        {
          name = "browsers";
          application.only = ["zen-beta" "firefox"];
          exact_match = true;
          remap = combos {Enter = "C-Enter";};
        }
        {
          name = "apps";
          application.not = terminals;
          exact_match = true;
          remap =
            combos (lib.genAttrs ["c" "v" "x" "z" "a" "s" "f" "t" "w" "n" "r" "l" "o"] (k: "C-${k}")
              // {
                Shift-z = "C-Shift-z";
                Shift-t = "C-Shift-t";
                Left = "Home";
                Right = "End";
                Shift-Left = "Shift-Home";
                Shift-Right = "Shift-End";
                BackSpace = ["Shift-Home" "BackSpace"];
              }
              // lib.genAttrs (map toString (lib.range 1 9)) (k: "M-${k}"))
            // {
              Alt-BackSpace = "C-BackSpace";
              Alt-Left = "C-Left";
              Alt-Right = "C-Right";
              Alt-Shift-Left = "C-Shift-Left";
              Alt-Shift-Right = "C-Shift-Right";
              Alt_L-dot = "Alt_R-dot";
            };
        }
      ];
    };

    # xremap reads the focused app over the Wayland socket, whose name can change with every
    # Umbriel start, so wait for the newest answering compositor and exit when it stops answering.
    run = pkgs.writeShellScript "xremap-umbriel" ''
      export XDG_RUNTIME_DIR=/run/user/$(${pkgs.coreutils}/bin/id -u ${vars.user.name})
      alive() { UMBRIEL_SOCKET=$1 ${lib.getExe' pkgs.umbriel "umbriel"} outputs >/dev/null 2>&1; }
      sock=
      until [ -n "$sock" ]; do
        for s in $(${pkgs.coreutils}/bin/ls -t "$XDG_RUNTIME_DIR"/umbriel-*.sock 2>/dev/null); do
          if alive "$s"; then sock=$s; break; fi
        done
        [ -n "$sock" ] || sleep 1
      done
      sock_name=''${sock##*/umbriel-}
      export WAYLAND_DISPLAY=''${sock_name%.sock}
      ${lib.getExe pkgs.xremap} --device "keyd virtual keyboard" ${config} &
      pid=$!
      while alive "$sock" && kill -0 "$pid" 2>/dev/null; do sleep 2; done
      kill "$pid" 2>/dev/null
      wait "$pid"
    '';
  in {
    hardware.uinput.enable = true;

    systemd.services.xremap = {
      description = "xremap: per-app Cmd shortcuts and macOS text keys";
      wantedBy = ["multi-user.target"];
      after = ["keyd.service"];
      requires = ["keyd.service"];
      serviceConfig = {
        ExecStart = run;
        Restart = "always";
        RestartSec = 1;
      };
    };
  };
}
