{
  config,
  lib,
  pkgs,
  system,
  ...
}:
let
  isLinux = lib.hasSuffix "-linux" system;
in
{
  imports =
    lib.optionals isLinux [
      ./brave
      ./cava
      ./doop
      ./games
    ]
    ++ [ ./ghostty ]
    ++ lib.optionals isLinux [
      ./gtk
      ./hyprland
      ./kitty
      ./mpv
      ./noctalia
      ./notifications
      ./obsidian
      ./positron
    ]
    ++ [ ./packages ]
    ++ lib.optionals isLinux [
      ./paper
      ./rofi
    ]
    ++ [ ./spicetify ]
    ++ lib.optionals isLinux [
      ./tern
      ./vicinae
      ./wallpaper
      ./waybar
      ./zathura
      ./zed

    ];
  options.desktop = {
    enable = lib.mkEnableOption "desktop configuration";
    primary-monitor = lib.mkOption {
      type = lib.types.str;
      description = "primary monitor";
    };
    monitors = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.submodule {
          options = {
            left = lib.mkOption {
              type = lib.types.str;
            };
            right = lib.mkOption {
              type = lib.types.str;
            };
            primary = lib.mkOption {
              type = lib.types.enum [
                "left"
                "right"
              ];
            };
          };
        }
      );
      default = null;
      description = "monitor positions and primary monitor";
    };
  };

  config = lib.mkIf config.desktop.enable (
    lib.mkMerge [
      {
        desktop = {
          ghostty.enable = lib.mkDefault true;
          spicetify.enable = lib.mkDefault true;
        };
      }
      (lib.optionalAttrs isLinux {
        home.pointerCursor = {
          enable = true;
          gtk.enable = true;
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
        };

        desktop = {
          browser.enable = lib.mkDefault true;
          cava.enable = lib.mkDefault true;
          dark-mode.enable = lib.mkDefault true;
          doop.enable = lib.mkDefault true;
          hyprland = {
            enable = lib.mkDefault true;
            hyprlock.enable = lib.mkDefault true;
            hyprpaper.enable = lib.mkDefault true;
            hypridle.enable = lib.mkDefault true;
          };
          kitty.enable = lib.mkDefault true;
          mpv.enable = lib.mkDefault true;
          paper.enable = lib.mkDefault true;
          rofi.enable = lib.mkDefault true;
          noctalia.enable = lib.mkDefault false;
          positron.enable = lib.mkDefault true;
          notifications.enable = lib.mkDefault true;
          obsidian.enable = lib.mkDefault true;
          tern.enable = lib.mkDefault true;
          vicinae.enable = lib.mkDefault false;
          waybar.enable = lib.mkDefault true;
          zathura.enable = lib.mkDefault true;
          zed.enable = lib.mkDefault false;
          wallpaper.enable = lib.mkDefault false;
        };

        xdg.mimeApps.defaultApplications = {
          "application/pdf" = [ "zathura" ];
          "text/plain" = [ "kitty" ];
          "text/html" = [ "brave" ];
          "image/png" = [ "brave" ];
          "image/jpeg" = [ "brave" ];
          "image/gif" = [ "brave" ];
        };
      })
    ]
  );
}
