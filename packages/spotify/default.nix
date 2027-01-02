# TODO: drop once nixpkgs stops fetching this from web.archive.org, which blocks Nix:
# Issue URL: https://github.com/ojsef39/dotfiles.nix/issues/3150
# https://github.com/NixOS/nixpkgs/issues/610250
{
  spotify,
  fetchurl,
  nix-update-script,
}:
spotify.overrideAttrs (old: {
  version = "1.3.14.3042";

  # Always serves the latest release, CI keeps the current one pinned in Cachix.
  src = fetchurl {
    url = "https://download.scdn.co/SpotifyARM64.dmg";
    hash = "sha256-wQxHrI8XAaA3W2ogIptM2uVkZ9hnR3cau7UyWh0mhPI=";
  };

  passthru.updateScript = nix-update-script {};
  passthru.renovate.datasource = "custom.spotify";

  # Renovate finds this file through meta.position, which follows the description.
  meta = old.meta // {description = "Play music from the Spotify music service";};
})
