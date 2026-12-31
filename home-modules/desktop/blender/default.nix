{
  config,
  lib,
  pkgs,
  ...
}:
let
  version = "1.0.3";
  url = "https://projects.blender.org/lab/blender_mcp.git";
  src = pkgs.fetchgit {
    inherit url;
    tag = "v${version}";
    sparseCheckout = [ "addon" ];
    hash = "sha256-o701g3SXzpu3tzSFv4kNAXy45Q5MHBOk/pUECFiK0M0=";
  };
  extensions = pkgs.runCommand "blender-extensions" { } ''
    mkdir -p $out/system
    ln -s ${src}/addon/blender_mcp_addon $out/system/mcp
  '';
  enableAddon = pkgs.writeText "enable-blender-mcp.py" ''
    import addon_utils

    addon_utils.enable("bl_ext.system.mcp", default_set=True)
  '';
  blender = pkgs.symlinkJoin {
    name = "blender-${pkgs.blender.version}";
    paths = [ pkgs.blender ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/blender \
        --set BLENDER_SYSTEM_EXTENSIONS ${extensions} \
        --add-flags "--online-mode --python ${enableAddon}"
    '';
  };
in
lib.mkIf config.desktop.enable {
  home.packages = [ blender ];
  ai.mcp.servers.blender = {
    command = "uvx";
    args = [
      "--from"
      "git+${url}@v${version}#subdirectory=mcp"
      "blender-mcp"
    ];
  };
}
