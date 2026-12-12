{
  flake.modules.homeManager.personal = {
    baseLib,
    lib,
    pkgs,
    ...
  }: let
    vault = "JHC";
    # Keys are the 1Password item titles holding each talosconfig
    clusters = {
      talos-dev-hla1 = {
        name = "talos-dev";
        server = "https://kube-api.dev.hla1.jhofer.lan:6443";
        ca = ./talos-dev-hla1-ca.crt;
      };
      talos-live-hla1 = {
        name = "talos-live";
        server = "https://kube-api.live.hla1.jhofer.lan:6443";
        ca = ./talos-live-hla1-ca.crt;
      };
    };

    kube-cred = pkgs.writeShellApplication {
      name = "kube-cred";
      text = builtins.readFile ./kube-cred.sh;
      runtimeInputs = [(baseLib.mkOpPkg pkgs)] ++ (with pkgs; [coreutils jq openssl]);
    };

    talos_kube_rotate = pkgs.writeShellApplication {
      name = "talos_kube_rotate";
      text = builtins.readFile ./kube-rotate.sh;
      runtimeEnv = {
        TALOS_VAULT = vault;
        TALOS_CLUSTERS = lib.concatStringsSep " " (lib.attrNames clusters);
      };
      runtimeInputs = [(baseLib.mkOpPkg pkgs)] ++ (with pkgs; [coreutils jq yq-go]);
    };

    perCluster = f: lib.mapAttrsToList f clusters;

    kubeconfig = {
      apiVersion = "v1";
      kind = "Config";
      clusters = perCluster (_: c: {
        inherit (c) name;
        cluster = {
          inherit (c) server;
          certificate-authority = "${c.ca}";
        };
      });
      users = perCluster (item: c: {
        name = "admin@${c.name}";
        user.exec = {
          apiVersion = "client.authentication.k8s.io/v1";
          interactiveMode = "IfAvailable";
          command = lib.getExe kube-cred;
          env = [
            {
              name = "KUBE_CRED_ITEM";
              value = "op://${vault}/kube-${item}";
            }
          ];
        };
      });
      contexts = perCluster (_: c: {
        name = "admin@${c.name}";
        context = {
          cluster = c.name;
          user = "admin@${c.name}";
          namespace = "default";
        };
      });
    };
  in {
    home.packages = [kube-cred talos_kube_rotate];

    # A regular file, so kubectl can still write current-context; that value survives rebuilds
    home.activation.kubeConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
      kubeconfig="$HOME/.kube/config"
      context=""
      if [ -f "$kubeconfig" ]; then
        context=$(${lib.getExe pkgs.yq-go} '.current-context // ""' "$kubeconfig")
      fi
      run mkdir -p "$HOME/.kube"
      run install -m 600 ${(pkgs.formats.yaml {}).generate "kubeconfig" kubeconfig} "$kubeconfig"
      if [ -n "$context" ]; then
        run env CONTEXT="$context" ${lib.getExe pkgs.yq-go} -i '.current-context = strenv(CONTEXT)' "$kubeconfig"
      fi
    '';

    xdg.configFile."fish/completions/talosctl.fish".source = ./completions.fish;

    programs.fish = {
      shellAliases.talos = "talosctl";

      functions = {
        talos_context = ''
          set -l selected (printf '%s\n' ${lib.concatStringsSep " " (perCluster (item: c: "'${item} admin@${c.name}'"))} | fzf --with-nth 1)
          if test -z "$selected"
              echo "No cluster selected."
              return 1
          end

          set -l parts (string split " " -- $selected)
          set -gx TALOS_ITEM $parts[1]
          kubectl config use-context $parts[2]
        '';

        talosctl = ''
          if set -q TALOS_ITEM
              command talosctl --talosconfig (${baseLib.mkOpBin pkgs} read "op://${vault}/$TALOS_ITEM/text" | psub -F) $argv
          else
              command talosctl $argv
          end
        '';

        # TODO: Better cancel behaviour
        # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/399
        # labels: os:darwin, device:personal, enhancement

        # TODO: Dont upgrade nodes when they are already on the target version (unless specified with flag)
        # Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/398
        # labels: os:darwin, device:personal, enhancement
        talos_dashboard = ''
          # Get all cluster members
          echo "🔍 Fetching cluster members..."

          # Parse member hostnames
          set -l control_hostnames
          set -l worker_hostnames
          set -l nodes_args

          # Process the output line by line
          for line in (talosctl get members -o yaml | grep "hostname:" | awk '{print $2}')
              set node_hostname (string trim $line)
              if test -n "$node_hostname"; and not contains $node_hostname $control_hostnames $worker_hostnames
                  # Check if it's a control plane node
                  if string match -q "*control*" "$node_hostname"
                      set -a control_hostnames $node_hostname
                  else
                      set -a worker_hostnames $node_hostname
                  end
                  # Add to nodes_args array
                  set -a nodes_args -n $node_hostname
              end
          end

          # If no members were found, run dashboard without -n flags
          if test (count $nodes_args) -eq 0
              echo "⚠️ No cluster members found. Running dashboard without node specification."
              talosctl dashboard
          else
              echo "🚀 Starting dashboard with nodes:"

              # Display control plane nodes first with special marker
              for node_hostname in $control_hostnames
                  echo "  🎮 $node_hostname"
              end

              # Display worker nodes
              for node_hostname in $worker_hostnames
                  echo "  🛠️ $node_hostname"
              end

              # Run the dashboard with proper array expansion
              talosctl dashboard $nodes_args

              # Return with a clean exit code
              return 0
          end
        '';
      };
    };
  };
}
