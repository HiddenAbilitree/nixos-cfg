{
  imports = [ ./programs ];
  shell = {
    enable = true;
    zellij.autostart = false;
  };
  programs.ghostty.enable = true;
}
