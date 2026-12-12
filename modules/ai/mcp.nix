{
  flake.modules.homeManager.base = {
    baseLib,
    pkgs,
    lib,
    ...
  }: {
    programs.mcp.enable = true;
    ai.mcpServers = {
      "github-mcp-server" = {
        command = baseLib.mkOpBin pkgs;
        args = ["run" "--" "${pkgs.github-mcp-server}/bin/github-mcp-server" "stdio" "--toolsets" "all" "--insiders"];
        env.GITHUB_PERSONAL_ACCESS_TOKEN = lib.mkDefault "op://Personal/GITHUB_TOKEN/mcp";
      };
      "nixos" = {
        command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
      };
      "io.github.upstash/context7" = {
        command = baseLib.mkOpBin pkgs;
        args = ["run" "--" "${pkgs.context7-mcp}/bin/context7-mcp"];
        env.CONTEXT7_API_KEY = lib.mkDefault "op://Personal/Context7/api_key";
      };
    };
  };
}
