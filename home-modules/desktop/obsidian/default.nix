{
  config,
  lib,
  pkgs,
  ...
}:
let
  theme = "Tokyo Night Storm (nix)";
  obsidianDir = "${config.home.homeDirectory}/notes/.obsidian";
  themeDir = "${obsidianDir}/themes/${theme}";
  manifest = (pkgs.formats.json { }).generate "manifest.json" {
    name = theme;
    version = "1.0.0";
    minAppVersion = "1.0.0";
    author = "HiddenAbilitree";
  };
in
{
  options.desktop.obsidian.enable = lib.mkEnableOption "Obsidian";

  config = lib.mkIf config.desktop.obsidian.enable {
    home.activation.obsidianTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      (
        [[ -d ${lib.escapeShellArg obsidianDir} ]] || exit 0
        run install -D -m 644 ${manifest} ${lib.escapeShellArg "${themeDir}/manifest.json"}
        run install -D -m 644 ${./theme.css} ${lib.escapeShellArg "${themeDir}/theme.css"}
        appearance=${lib.escapeShellArg "${obsidianDir}/appearance.json"}
        live=$appearance
        [[ -e $live ]] || live=/dev/null
        merged=$(${lib.getExe pkgs.jaq} --slurp --arg theme ${lib.escapeShellArg theme} '(.[0] // {}) | .cssTheme = $theme' "$live")
        run install -m 644 /dev/stdin "$appearance.hm.tmp" <<<"$merged"
        run mv -f "$appearance.hm.tmp" "$appearance"
      )
    '';
  };
}
