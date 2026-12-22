{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  virtualization.enable = true;

  environment.localBinInPath = true;

  ssh = {
    enable = true;
    x11forwarding = true;
    fail2ban.enable = false;
  };

  bootx = {
    bootloader.enable = true;
  };

  boot = {
    lanzaboote.pkiBundle = lib.mkForce "/var/lib/sbctl";
    kernel.sysctl = {
      "vm.max_map_count" = 1048576;
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.dirty_bytes" = 268435456;
      "vm.dirty_background_bytes" = 67108864;
    };
  };

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  syncthing.enable = false;
  distributed-builds.enable = true;

  mullvad.enable = true;
  ollama.enable = true;
  paddleocr.enable = false;
  tern.server.enable = true;

  gpu = {
    vendor = "amd";
    passthrough = {
      enable = true;
      ids = [
        "1002:164e"
        "1002:1640"
      ];
    };
  };

  dev.enable = true;

  printing.enable = true;

  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
  ];

  services = {
    fstrim.enable = false;

    paseo = {
      enable = true;
      user = "ezhang";
      group = "users";
      listenAddress = "10.100.0.3";
      port = 6767;
      hostnames = [ "winner" ];
      relay = {
        enable = true;
        mode = "hosted";
      };
      environment.PASEO_RELAY_ENABLED = "true";
    };

    resolved = {
      enable = true;
      settings.Resolve.FallbackDNS = [
        "8.8.8.8"
        "8.8.4.4"
      ];
    };

    displayManager.autoLogin = {
      enable = true;
      user = "ezhang";
    };
  };

  wireguard.enable = true;

  desktop = {
    enable = true;
    games = {
      moe = {
        honkers.enable = true;
        aagl.enable = true;
      };
    };
    services = {
      ratbagd.enable = true;
      keyboard.enable = true;
      mouse.enable = true;
      scroll.enable = true;
      sunshine.enable = true;
    };
  };

  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    gamescope = {
      package = pkgs.gamescope.overrideAttrs (_: {
        NIX_CFLAGS_COMPILE = [ "-fno-fast-math" ];
      });
      enable = true;
    };
    gamemode.enable = true;
    nix-ld.enable = true;
  };

  nix.settings.system-features = [
    "kvm"
    "big-parallel"
    "benchmark"
    "nixos-test"
  ];
}
