let
  # Each name is a <name>.conf attachment on this item; the keys are unique to this machine.
  item = "op://JHC/JosefsDesktop-WG";
  tunnels = ["HLA1-WG-Admins" "HLA1-WG_SAdmins"];
in {
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "vpn";
        runtimeInputs = [pkgs.networkmanager pkgs.fzf];
        # op comes from PATH: only the /run/wrappers setgid op can talk to the desktop app.
        text = ''
          tunnels=(${toString tunnels})

          down() {
            local t found=1
            for t in "''${tunnels[@]}"; do
              if nmcli connection delete "$t" >/dev/null 2>&1; then
                echo "Disconnected $t"
                found=0
              fi
            done
            return $found
          }

          case ''${1:-status} in
            up)
              name=''${2:-$(printf '%s\n' "''${tunnels[@]}" | fzf --prompt 'vpn up> ')}
              dir=$(mktemp -d "$XDG_RUNTIME_DIR/vpn.XXXXXX")
              trap 'rm -rf "$dir"' EXIT
              echo "Reading $name.conf from 1Password (approve the prompt)..."
              op read --force --out-file "$dir/$name.conf" "${item}/$name.conf" >/dev/null
              down || true
              echo "Connecting $name..."
              # --temporary keeps the profile (and its private key) in memory only.
              nmcli connection import --temporary type wireguard file "$dir/$name.conf" >/dev/null
              nmcli connection up "$name" >/dev/null
              echo "Connected $name"
              ;;
            down)
              down || echo "No tunnel active"
              ;;
            status)
              active=$(nmcli -t -f NAME connection show --active)
              for t in "''${tunnels[@]}"; do
                if grep -qxF "$t" <<<"$active"; then
                  echo "Connected: $t"
                  exit 0
                fi
              done
              echo "No tunnel active"
              exit 1
              ;;
            *)
              echo "usage: vpn [up [tunnel] | down | status]" >&2
              exit 2
              ;;
          esac
        '';
      })
      (pkgs.writeTextDir "share/fish/vendor_completions.d/vpn.fish" ''
        complete -c vpn -f -n __fish_use_subcommand -a "up down status"
        complete -c vpn -f -n "__fish_seen_subcommand_from up" -a "${toString tunnels}"
      '')
    ];
  };
}
