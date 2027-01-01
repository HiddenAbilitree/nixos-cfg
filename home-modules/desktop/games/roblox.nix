{
  config,
  lib,
  packages-nix,
  pkgs,
  ...
}:
let
  inherit (packages-nix.packages.${pkgs.stdenv.hostPlatform.system}) rustudio tuxblox;
in
lib.mkIf config.desktop.games.roblox.enable {
  home.packages = [
    rustudio
    tuxblox
  ];
  ai.mcp.servers.roblox-studio.command = lib.getExe tuxblox.studio-mcp;
  services.flatpak.packages = [
    "org.vinegarhq.Sober"
  ];
  misc.flatpak.enable = lib.mkDefault true;
}
