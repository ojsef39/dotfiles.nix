{inputs, ...}: {
  flake.modules.nixos.JosefDesktop = {vars, ...}: {
    imports = [inputs.rex.nixosModules.default];

    # Rex embeds its own tailnet node (tsnet) instead of a host tailscaled, so the
    # host gets no 100.64.0.0/10 routes. First start logs a login URL to enroll it.
    services.rex = {
      enable = true;
      user = vars.user.name;
      allowAnonymous = false;
      tailscale = {
        enable = true;
        hostname = "josefdesktop-rex";
      };
    };
  };
}
