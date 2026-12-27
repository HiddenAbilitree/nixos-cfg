{
  config,
  lib,
  packages-nix,
  pkgs,
  system,
  ...
}:
lib.mkIf config.desktop.services.scroll.enable {
  hardware.uinput.enable = true;

  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "scroll-udev";
      text = ''
        SUBSYSTEM=="input", KERNEL=="event*", ENV{ID_INPUT_MOUSE}=="1", ATTRS{idVendor}=="3710", ATTRS{idProduct}=="3414|5406", TAG+="systemd", ENV{SYSTEMD_WANTS}+="scroll@%k.service"
      '';
      destination = "/etc/udev/rules.d/70-scroll.rules";
    })
  ];

  systemd.services."scroll@" = {
    description = "Scroll wheel jump filter for /dev/input/%I";
    bindsTo = [ "dev-input-%i.device" ];
    after = [ "dev-input-%i.device" ];
    serviceConfig = {
      ExecStart = "${
        lib.getExe packages-nix.packages.${system}.scroll
      } /dev/input/%I /var/lib/scroll/%I.log";
      StateDirectory = "scroll";
      Restart = "on-failure";
      CPUSchedulingPolicy = "fifo";
      CPUSchedulingPriority = 1;
    };
  };
}
