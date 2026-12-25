{ ... }:
{
  programs.rofi = {
    enable = true;
    theme = ./theme.rasi;
    settings = {
      cycle = true;
      modes = [ "drun" ];
      display-drun = "";
      hide-scrollbar = true;
      sidebar-mode = false;
    };
  };
}
