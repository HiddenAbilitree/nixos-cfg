{
  config,
  lib,
  pkgs,
  ...
}:
let
  obsBasePackage = pkgs.symlinkJoin {
    pname = "obs-studio-amd-dcc-workaround";
    inherit (pkgs.obs-studio) version;
    paths = [ pkgs.obs-studio ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/obs \
        --set AMD_DEBUG nodcc
    '';
  };
in
{
  options.desktop.obs.enable = lib.mkEnableOption "obs";

  config = lib.mkIf config.desktop.obs.enable {
    programs.obs-studio = {
      enable = true;
      package = if config.gpu.vendor == "amd" then obsBasePackage else pkgs.obs-studio;
      enableVirtualCamera = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-pipewire-audio-capture
        obs-vaapi
        obs-gstreamer
        obs-vkcapture
      ];
    };
  };
}
