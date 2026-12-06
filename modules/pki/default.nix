{
  flake.modules = {
    nixos.base = {
      security.pki.certificateFiles = [./jhc_root_ca.crt];
      # Firefox and Zen on Linux use their own NSS store, not the system bundle.
      programs.firefox.policies.Certificates.Install = ["${./jhc_root_ca.crt}"];
    };
    homeManager.JosefDesktop.programs.zen-browser.policies.Certificates.Install = ["${./jhc_root_ca.crt}"];
  };
}
