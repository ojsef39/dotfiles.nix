_: {
  # Also published as the flake's `lib` output for downstream use.
  flake.lib = rec {
    # ghq-style path of this repo.
    baseRepo = "github.com/ojsef39/dotfiles.nix";

    # Return the 1Password SSH agent socket path for the given platform.
    # Usage: baseLib.mkOpAgentSock pkgs
    mkOpAgentSock = pkgs:
      if pkgs.stdenv.hostPlatform.isDarwin
      then "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
      else "~/.1password/agent.sock";

    # Return the 1Password CLI for the given platform. On NixOS the desktop app
    # only accepts the setgid wrapper from programs._1password, not the store binary.
    # Usage: baseLib.mkOpBin pkgs
    mkOpBin = pkgs:
      if pkgs.stdenv.hostPlatform.isDarwin
      then "${pkgs._1password-cli}/bin/op"
      else "/run/wrappers/bin/op";

    # `op run --` for MCP servers: concurrent starts share one 1Password prompt.
    # flock -o keeps the background `op daemon` from inheriting the lock.
    # Usage: baseLib.mkOpRun pkgs
    mkOpRun = pkgs: let
      op = mkOpBin pkgs;
    in "${pkgs.writeShellScript "op-run" ''
      ${pkgs.flock}/bin/flock -o "''${XDG_RUNTIME_DIR:-''${TMPDIR:-/tmp}}/op-run.lock" ${op} signin </dev/null >/dev/null
      exec ${op} run -- "$@"
    ''}";

    # mkOpBin as a package with only bin/op, for runtimeInputs: it wins over a
    # devshell's store op on the inherited PATH.
    # Usage: baseLib.mkOpPkg pkgs
    mkOpPkg = pkgs:
      pkgs.linkFarm "op-bin" [
        {
          name = "bin/op";
          path = mkOpBin pkgs;
        }
      ];

    # Build the home directory path for the given platform.
    # Usage: baseLib.mkHome vars pkgs
    mkHome = vars: pkgs:
      if pkgs.stdenv.hostPlatform.isDarwin
      then "/Users/${vars.user.name}"
      else "/home/${vars.user.name}";

    # Build the absolute dotfiles repository path for the given platform.
    # Usage: baseLib.mkDotPath vars pkgs
    mkDotPath = vars: pkgs: "${mkHome vars pkgs}/${vars.git.ghq}/${vars.git.dotfiles}";
  };
}
