{
  config,
  lib,
  packages-nix,
  pkgs,
  ...
}:
let
  equibop-discord = pkgs.symlinkJoin {
    name = "equibop-discord";
    paths = [ pkgs.equibop ];
    postBuild = ''
      rm $out/share/applications/equibop.desktop
      sed \
        -e 's|^Name=.*|Name=Discord|' \
        -e 's|^Icon=.*|Icon=${pkgs.papirus-icon-theme}/share/icons/Papirus/128x128/apps/discord.svg|' \
        ${pkgs.equibop}/share/applications/equibop.desktop > $out/share/applications/equibop.desktop
    '';
  };
in
lib.mkIf config.desktop.enable {
  home.packages =
    with pkgs;
    lib.optionals stdenv.hostPlatform.isDarwin [
      brave
      nerd-fonts._0xproto
      obsidian
      raycast
      zed-editor
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      blender
      easyeffects
      packages-nix.packages.${pkgs.stdenv.hostPlatform.system}.employment
      font-manager
      google-chrome
      hyprsunset
      libsecret
      losslesscut
      moonlight-qt
      nautilus
      obsidian
      ruff
      obs-cmd
      pavucontrol
      piper
      protonup-qt
      themechanger
      tor-browser
      equibop-discord
      wineWow64Packages.waylandFull
      wl-clipboard
      zoom-us
      zotero
    ];

  home.activation.zoomWayland = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${lib.getExe pkgs.crudini} --ini-options=nospace --set \
        ${lib.escapeShellArg "${config.xdg.configHome}/zoomus.conf"} General xwayland false
    ''
  );
}
