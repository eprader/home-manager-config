{ pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfree = true;

  imports = [
    /etc/nixos/hardware-configuration.nix
    ./modules/hyprland.nix
    ./modules/thunar.nix
    # ./modules/steam.nix
    # ./modules/nvidia.nix
  ];

  nix.settings.download-buffer-size = 1073741824; # 1 GiB in bytes

  hardware = {
    bluetooth.enable = true;
    graphics.enable = true;
    graphics.enable32Bit = true;
  };

  services.blueman.enable = true;

  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = false;
    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
    kernelModules = [ "rtc_cmos" ];
    # kernelParams = [ "video=DP-1:1920x1080@60" "video=eDP-1:1920x1080@60" ];
  };

  networking = {
    hostName = "ENVY-EP";
    networkmanager = {

      enable = true;
      plugins = with pkgs; [
        networkmanager-openconnect
        networkmanager-openvpn
      ];
    };
  };
  users.extraGroups.networkmanager.members = [
    "root"
    "eprader"
  ];

  time.timeZone = "Europe/Berlin";
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "de_AT.UTF-8";
      LC_IDENTIFICATION = "de_AT.UTF-8";
      LC_MEASUREMENT = "de_AT.UTF-8";
      LC_MONETARY = "de_AT.UTF-8";
      LC_NAME = "de_AT.UTF-8";
      LC_NUMERIC = "de_AT.UTF-8";
      LC_PAPER = "de_AT.UTF-8";
      LC_TELEPHONE = "de_AT.UTF-8";
      LC_TIME = "de_AT.UTF-8";
    };
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "de";

    colors = [
      "282828" # black
      "cc241d" # red
      "98971a" # green
      "d79921" # yellow
      "458588" # blue
      "b16286" # magenta
      "689d6a" # cyan
      "a89984" # white

      # bright versions of the above
      "928374"
      "fb4934"
      "b8bb26"
      "fabd2f"
      "83a598"
      "d3869b"
      "8ec07c"
      "ebdbb2"
    ];
  };

  environment = {
    systemPackages = with pkgs; [
      brightnessctl
    ];

    interactiveShellInit = ''
      alias nrs="sudo nixos-rebuild switch"
    '';
  };

  virtualisation = {
    docker = {
      enable = true;
      package = pkgs.docker_29;
      # BUG: Not working with `k3d` due to `cgroup` issue
      # rootles = {
      #     enable = true;
      #     setSocketVariable = true;
      # };
    };
    # virtualbox.host.enable = true;
    # waydroid.enable = true;
  };
  # users.extragroups.vboxusers.members = [ "eprader" ];

  # NOTE: used by pipewire
  security.rtkit.enable = true;

  services = {
    chrony.enable = true;
    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
    };

    openssh.enable = false;
  };

  programs = {
    neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
    };

    nix-ld = {
      enable = false;
      libraries = with pkgs; [
      ];
    };
  };

  users = {
    mutableUsers = true;
    users.eprader = {
      isNormalUser = true;
      description = "Emanuel Prader";
      extraGroups = [
        "wheel"
        "docker"
      ];
      # INFO:
      # This password will only be set during the initial creation of this user.
      # Make sure to change the password using `passwd`
      password = "42";
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # avahi's hardened unit lacks CAP_DAC_OVERRIDE, so its own cleanup of a stale
  # /run/avahi-daemon/pid fails; clear it with full privileges before each start.
  # shortcut: nixpkgs unit workaround, drop once upstream stale-PID cleanup works.
  systemd.services.avahi-daemon.serviceConfig.ExecStartPre =
    "+${pkgs.coreutils}/bin/rm -f /run/avahi-daemon/pid";

  # xdg-desktop-portal.service ships with `Requisite=graphical-session.target`
  # in 26.11. The portal front-end is D-Bus activated early during tty logins
  # and nixos-rebuild switches, where no graphical session is active, so it
  # fails with "Dependency failed". An empty `Requisite=` drop-in cannot clear
  # dependency lists in systemd 262, so patch the installed unit instead
  # (UWSM sessions still activate graphical-session.target and
  # PartOf=graphical-session.target still ties the portal to session shutdown).
  nixpkgs.overlays = [
    (final: prev: {
      xdg-desktop-portal = prev.runCommand "${prev.xdg-desktop-portal.name}-no-requisite" { } ''
        cp -a --no-preserve=mode,ownership ${prev.xdg-desktop-portal}/. $out/
        sed -i '/^Requisite=graphical-session\.target$/d' $out/share/systemd/user/xdg-desktop-portal.service
      '';
    })
  ];

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };
  services.ipp-usb.enable = true; # Discovery of USB printers

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion.
  system.stateVersion = "24.05"; # Did you read the comment?

}
