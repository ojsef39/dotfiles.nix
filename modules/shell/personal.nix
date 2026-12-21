{
  flake.modules.homeManager.personal = {pkgs, ...}: {
    programs.fish = {
      functions = {
        renovate_debug = ''
          set -l token (gh auth token)

          if test -z "$token"
              echo "Error: Could not get GitHub token. Make sure you're authenticated with 'gh auth login'"
              return 1
          end

          LOG_LEVEL=debug GITHUB_COM_TOKEN=$token ${pkgs.renovate}/bin/renovate --platform=local

          # podman run --rm -it \
          #     -v $PWD:/usr/src/app \
          #     -e LOG_LEVEL=debug \
          #     -e GITHUB_COM_TOKEN=$token \
          #     ghcr.io/jhofer-cloud/renovate \
          #     --platform=local
        '';
      };
    };
  };
}
