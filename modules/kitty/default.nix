{ lib, ... }:
{

  programs.kitty = {
    enable = true;
    extraConfig = builtins.readFile ./kitty.conf;
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [
        "kitty.desktop"
      ];
    };
  };

  programs.rofi.settings.terminal = "kitty";

  programs.ssh.settings = {
    "*" = {
      setEnv = lib.concatStringsSep " " [
        /*
            HACK: Sometimes the remote server does not know how to handle TERM=xterm-kitty.
            Therefore we set the TERM variable on the remote server to
            xterm-256color which should be more widely supported.
        */
        "TERM=xterm-256color"
      ];
    };
  };

}
