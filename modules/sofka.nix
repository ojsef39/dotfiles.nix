{
  flake.modules.homeManager.base = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    thanos = env: {
      type = "prometheus";
      url = "https://thanos-query.${env}.k8.hla1.jhofer.lan";
    };
  in {
    imports = [inputs.sofka.homeManagerModules.default];

    programs.sofka = {
      enable = lib.mkDefault true;
      settings = {
        mouse = true;
        update_check = false;
        logs = {
          tail = 500;
          buffer = 5000;
        };
        bookmarks = [
          {
            key = "!";
            name = "Pods";
            resource = "pods";
          }
          {
            key = "\"";
            name = "Deployments";
            resource = "deployments";
          }
          {
            key = "§";
            name = "StatefulSets";
            resource = "statefulsets";
          }
          {
            key = "$";
            name = "ConfigMaps";
            resource = "configmaps";
          }
          {
            key = "%";
            name = "Secrets";
            resource = "secrets";
          }
          {
            key = "&";
            name = "Jobs";
            resource = "jobs";
          }
        ];
      };
      skin.name = "catppuccin-macchiato";
      aliases = {
        cr = "clusterroles";
        crb = "clusterrolebindings";
        dp = "deployments";
        jo = "jobs";
        np = "networkpolicies";
        pp = "pods";
        rb = "rolebindings";
        ro = "roles";
        sec = "secrets";
      };
      views."v1/pods".sort = "AGE";
      views."v1/pods".columns = [
        {
          name = "REASON";
          path = "/status/reason";
        }
      ];
      # Autodiscovery picks prometheus-operated, which only sees its local TSDB
      clusters = {
        talos-dev.settings.providers.metrics = thanos "dev";
        talos-live.settings.providers.metrics = thanos "live";
      };
    };

    home.packages = lib.mkIf config.programs.sofka.enable [pkgs.cmctl];
    # The user profile doesn't link share/sofka, so XDG_DATA_DIRS discovery never sees it
    xdg.configFile."sofka/plugins/cert-manager" = lib.mkIf config.programs.sofka.enable {
      source = "${pkgs.sofka-cert-manager}/share/sofka/plugins/cert-manager";
    };
  };
}
