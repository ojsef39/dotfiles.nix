{
  flake.modules.homeManager.JosefDesktop = {pkgs, ...}: {
    # prefer-dark is what libadwaita, Zen/Firefox and Electron read (via the portal).
    dconf.settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
    };

    # catppuccin/nix has no GTK theme anymore (upstream archived), only icons.
    gtk = {
      enable = true;
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };
      gtk4.theme = null;
    };

    # Required for catppuccin.kvantum to apply.
    qt = {
      enable = true;
      platformTheme.name = "kvantum";
      style.name = "kvantum";
    };
  };
}
