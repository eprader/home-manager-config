{ pkgs, ... }:
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;

    # INFO: https://wiki.hypr.land/Useful-Utilities/Systemd-start/#uwsm
    withUWSM = true;
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland";
  };

  # NOTE: XDG portal config is managed by home-manager (modules/hypr/default.nix).
  # `programs.hyprland` still enables the system portal service.

  hardware = {
    graphics.enable = true;
  };

  services.xserver = {
    enable = true;
    xkb.layout = "de";
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        user = "greeter";
        # NOTE: Keep this command on a single line. `pkgs.formats.toml` in 26.11
        # serializes multiline strings as TOML literal blocks (`'''`), which
        # greetd's `inish` config parser cannot read, causing greetd to exit
        # immediately and leaving the boot stuck without a greeter.
        command = builtins.concatStringsSep " " [
          "${pkgs.tuigreet}/bin/tuigreet"
          "--sessions ${pkgs.hyprland}/share/wayland-sessions"
          "--remember"
          "--remember-session"
          "--theme '${
            builtins.concatStringsSep ";" [
              "text=cyan"
              "time=blue"
              "container=black"
              "border=yellow"
              "title=yellow"
              "greet=orange"
              "prompt=green"
              "input=red"
              "action=magenta"
              "button=grey"
            ]
          }'"
          "--asterisks"
          "--asterisks-char O"
        ];
      };
    };
  };
  # NOTE: Setting this fixes the pollution of the login screen by preboot log messages.
  systemd.services.greetd.serviceConfig = {
    # TODO: See if `journal` might be a better fit... ref: https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html#StandardOutput=
    StandardOutput = "tty";
    StandardError = "inherit";
  };
}
