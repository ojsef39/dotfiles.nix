{
  containers,
  zen,
  ...
}: let
  spaces = {
    "JHC" = {
      icon = "chrome://browser/skin/zen-icons/selectable/cloud.svg";
      container = containers."Personal".id;
      position = 2000;
      theme = {
        type = "gradient";
        colors = [
          {
            red = 138;
            green = 173;
            blue = 244;
            algorithm = "floating";
            type = "explicit-lightness";
          }
        ];
        opacity = 0.5;
        texture = 0.5;
      };
    };
  };

  pins = {
    "GitHub PRs" = {
      url = "https://github.com/pulls?max_pr_age=none";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 201;
    };
    "Fleet" = {
      url = "https://github.com/JHOFER-Cloud/fleet";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 202;
    };
    "Slack" = {
      url = "https://jhofer.slack.com";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 203;
    };
    "Pushover" = {
      url = "https://client.pushover.net/";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 204;
    };
    "BetterStack" = {
      url = "https://uptime.betterstack.com/team/t459242/status-pages/225777/reports";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 205;
    };
    "Status" = {
      url = "https://status.jhofer.org";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 206;
    };
    "Renovate" = {
      url = "https://renovate.jhofer.org/?filter=running";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 207;
    };

    # --- START HLA1 folder ---
    "HLA1" = {
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      isGroup = true;
      isFolderCollapsed = true;
      position = 208;
    };
    "deskvms" = {
      url = "https://deskvms.hla1.jhofer.lan/";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 209;
    };
    "ups-a" = {
      url = "http://ups-a.hla1.jhofer.lan/";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 210;
    };
    "pve" = {
      url = "https://pve.hla1.jhofer.lan/";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 211;
    };
    "kube-radar-dev" = {
      url = "https://kube-radar.dev.k8.hla1.jhofer.lan";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 212;
    };
    "kube-radar-live" = {
      url = "https://kube-radar.live.k8.hla1.jhofer.lan";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 213;
    };
    "pve-1-kvm" = {
      url = "https://pve-1-kvm.hla1.jhofer.lan";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 214;
    };
    "bc1-cmc" = {
      url = "https://bc1-cmc.hla1.jhofer.lan";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 215;
    };
    "bc1-b1-p2-idrac" = {
      url = "https://bc1-b1-p2-idrac.hla1.jhofer.lan/restgui/start.html";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 216;
    };
    "bc1-b2-p3-idrac" = {
      url = "https://bc1-b2-p3-idrac.hla1.jhofer.lan/restgui/start.html";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."HLA1".id;
      position = 217;
    };
    # --- END HLA1 folder ---
    "Energy Watchdog" = {
      url = "https://grafana.hla1.jhofer.lan/d/energy-watchdog/energy-watchdog?from=now-12h&to=now&refresh=1m";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 218;
    };
    "Nut Dog" = {
      url = "https://grafana.hla1.jhofer.lan/d/nut-dog/nut-dog?from=now-6h&to=now&refresh=1m";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 219;
    };
    "Rack Temps" = {
      url = "https://grafana.hla1.jhofer.lan/d/rack_temps/rack-temps?from=now-6h&to=now&refresh=1m";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 220;
    };
    "Misc Overview" = {
      url = "https://grafana.hla1.jhofer.lan/d/dcf5mhzhh7gyyoc/misc-overview?from=now-6h&to=now&refresh=1m";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      position = 221;
    };

    # --- START Satisfactory folder ---
    "Satisfactory" = {
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      isGroup = true;
      isFolderCollapsed = true;
      position = 222;
    };
    "satisfaction01-p1" = {
      url = "https://satisfaction01-p1.hla1.jhofer.lan/map";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."Satisfactory".id;
      position = 223;
    };
    "Satisfactory (Grafana)" = {
      url = "https://grafana.hla1.jhofer.lan/d/satisfactory-savegame-exporter/?from=now-6h&to=now";
      container = containers.Personal.id;
      workspace = zen.spaces."JHC".id;
      folderParentId = zen.pins."Satisfactory".id;
      position = 224;
    };
    # --- END Satisfactory folder ---
  };

  joinedTabs = {
    "BetterStack + Status" = {
      id = "betterstack-status-split";
      gridType = "vsep";
      tabs = [
        zen.pins."BetterStack".id
        zen.pins."Status".id
      ];
      sizes = [
        70
        30
      ];
    };
    "Energy Watchdog + Nut Dog" = {
      id = "energy-watchdog-nut-dog-split";
      gridType = "vsep";
      tabs = [
        zen.pins."Energy Watchdog".id
        zen.pins."Nut Dog".id
      ];
      sizes = [
        50
        50
      ];
    };
    "Rack Temps + Misc Overview" = {
      id = "rack-temps-misc-overview-split";
      gridType = "vsep";
      tabs = [
        zen.pins."Rack Temps".id
        zen.pins."Misc Overview".id
      ];
      sizes = [
        65
        35
      ];
    };
  };
in {inherit spaces pins joinedTabs;}
