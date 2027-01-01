{
  config,
  lib,
  osConfig,
  packages-nix,
  pkgs,
  ...
}:
{
  ai.mcp.servers = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    deadlock = {
      type = "http";
      url = "https://api.deadlock-api.com/v1/mcp";
    };
    dokploy = {
      command = "npx";
      args = [
        "-y"
        "@dokploy/mcp"
      ];
      env.DOKPLOY_URL = "https://dokploy.seer.nexus";
      secretEnv.DOKPLOY_API_KEY = osConfig.sops.secrets.dokploy-api-key.path;
    };
    markets = {
      type = "http";
      url = "https://backtests.ericzhang.click/mcp";
      bearerTokenFile = osConfig.sops.secrets.markets-mcp-token.path;
    };
    rustudio = lib.mkIf config.desktop.games.roblox.enable {
      command = lib.getExe packages-nix.packages.${pkgs.stdenv.hostPlatform.system}.rustudio;
      args = [ "mcp" ];
    };
  };
}
