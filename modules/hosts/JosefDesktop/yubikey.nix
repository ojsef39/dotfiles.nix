{
  flake.modules.nixos.JosefDesktop = {
    pkgs,
    vars,
    ...
  }: {
    security.pam = {
      u2f = {
        control = "sufficient";
        settings = {
          cue = true;
          origin = "pam://josef";
          # Primary, then backup key. Register with: pamu2fcfg -o pam://josef -u <user>
          authfile = pkgs.writeText "u2f_keys" "${vars.user.name}:0P19PM5GARHyHmjhOug+73ve7xPBuGTdStHBD5Ofwyoll/5mXQVHhoiJeFUchkkTmCTP26lnpmgnRdmS0vMkpw==,03ODpqfsLEPW8cElk9SkbIO7TJ/08kNLr2CBSAaaPGfM68fM8lgronm70Z3EcSPsfaKFtooSLh2mx4mQD9Zphw==,es256,+presence:wLOki2hDCeBbJr2F2VFjKcgaT+nNETCNVhaMCB7DgTUe156V6kP07CbcemiegleMoK0W6phVhnIQIxe8l8O2Tw==,+WoKSltBoYkzLfaqcmGUKzkp59m0BF3DWKx2p41nAHwFWQ03qVe++VNAEu24UuljyvKsxePzCDmf1F/7NVPibA==,es256,+presence";
        };
      };
      # Opt-in per service: login and the lock screen stay password-only.
      services = {
        sudo.u2f.enable = true;
        polkit-1.u2f.enable = true;
      };
    };
  };
}
