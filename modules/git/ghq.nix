{
  flake.modules.homeManager.base = {
    pkgs,
    lib,
    vars,
    baseLib,
    ...
  }: let
    extraRepos = lib.flatten (lib.mapAttrsToList (host:
        lib.mapAttrsToList (owner: map (name: "${host}/${owner}/${name}")))
      vars.git.repos);
    repos = lib.unique ([baseLib.baseRepo vars.git.dotfiles] ++ extraRepos);
  in {
    ## GHQ -> This must run after the linkGeneration to make sure gitconfig with ghq settings is set
    home.activation = {
      ghqGetRepos = lib.hm.dag.entryAfter ["linkGeneration"] ''
        export PATH=$PATH:/usr/bin:${pkgs.git}/bin
        export GIT_TERMINAL_PROMPT=0
        ${lib.concatMapStrings (repo: ''
            ${pkgs.ghq}/bin/ghq get -u https://${repo} 2>&1 | grep -E "clone|update|error:" || true
          '')
          repos}
      '';
    };
  };
}
