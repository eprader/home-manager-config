{ pkgs, lib, ... }:
let
  unstable = import <unstable> {
    config = {
      allowUnfree = true;
    };
  };
in
{
  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  imports = [
    ./modules/git
    ./modules/hypr
    ./modules/waybar
    ./modules/dunst
    ./modules/gtk.nix
    ./modules/rofi
    ./modules/kitty
    ./modules/fzf-completion
    ./modules/readline
    ./modules/starship
    ./modules/lsd.nix
    ./modules/lazygit
    ./modules/direnv.nix
    ./modules/btop
    ./modules/nvim
    # ./modules/latex.nix
    ./modules/hyprmoncfg.nix
    ./modules/k9s
    ./modules/dagger
    ./modules/opencode
  ];

  home = {
    username = "eprader";
    homeDirectory = "/home/eprader";

    sessionVariables = {
      VISUAL = lib.mkDefault "$EDITOR";
    };

    shellAliases = {
      hms = "home-manager switch";
    };

    packages = with pkgs; [
      # NOTE: These packages are used for `fonts.fontconfig`.
      nerd-fonts.fira-code
      noto-fonts-color-emoji

      wl-clipboard

      zip
      unzip
      curl
      wget
      jq
      tailspin
      ncdu # disk usage explorer
      tectonic
      (discord-ptb.override {
        commandLineArgs = "--force-device-scale-factor=1.2";
      })
      cheese # camera program
      pangolin-cli

      jetbrains.idea

      grim # flameshot
      slurp # flameshot
    ];

    pointerCursor = {
      enable = true;
      x11.enable = true; # INFO: Sets `XCURSOR_THEME` and `XCURSOR_SIZE`
      package = pkgs.capitaine-cursors;
      name = "capitaine-cursors";
      size = 24;
    };
  };

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      emoji = [ "Noto Color Emoji" ];
      monospace = [ "FiraCode Nerd Font Mono" ];
      sansSerif = [ "FiraCode Nerd Font" ];
      serif = [ "FiraCode Nerd Font" ];
    };
  };

  programs.bash = {
    enable = true;
    # INFO:
    # `.profile` include is needed for `home.sessionVariables` to work.
    initExtra = /* bash */ ''
      [[ -f ~/.profile ]] && . ~/.profile
      # NOTE: Allow `source` and POSIX `.` to complete commands from `$PATH`
      # INFO: This requires the files to be executable!
      complete -c source
      complete -c .
    '';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      # "*" =
      # {
      # ForwardAgent = false;
      # AddKeysToAgent = false;
      #
      # ServerAliveInterval = 30;
      # ServerAliveCountMax = 2;
      #
      # Compression = false;
      # HashKnownHosts no
      # UserKnownHostsFile ~/.ssh/known_hosts
      # ControlMaster no
      # ControlPath ~/.ssh/master-%r@%n:%p
      # ControlPersist no
      # };
      "gpl" = {
        user = "csaz9581";
        hostname = "zid-gpl.uibk.ac.at";
      };
    };
  };

  programs.chromium.enable = true;
  programs.brave = {
    enable = true;
    # INFO: Font size is managed via `gtk.nix`.
    # default pagesize needs to be scaled separately.
    commandLineArgs = [ "--force-device-scale-factor=1.2" ];
    extensions = [
      "fphegifdehlodcepfkgofelcenelpedj" # 7tv
      # TODO: Figure out way to use language tool with local server.
      "oldceeleldhonbafppcapldpdifcinji" # LanguageTool (not free unless own server hosted)
      "kbfnbcaeplbcioakkpcpgfkobkghlhen" # Grammarly (current alternative)
      "ghbmnnjooekpmoecnnnilnnbdlolhkhi" # Google Docs Offline
      "eljmjmgjkbmpmfljlmklcfineebidmlo" # p s o n o
      "mlomiejdfkolichcflejclcbmpeaniij" # ghostery
      "kplfenefaakjhjkklghidleljeocgdap" # Qwant
    ];
  };

  services.flameshot = {
    enable = true;
    package = unstable.flameshot;
    settings = {
      General = {
        buttons = "@Variant(\\0\\0\\0\\x7f\\0\\0\\0\\vQList<int>\\0\\0\\0\\0\\x4\\0\\0\\0\\x2\\0\\0\\0\\x3\\0\\0\\0\\x5\\0\\0\\0\\x6)";
        uiColor = "#b6b2b7";
        contrastUiColor = "#282828";
        contrastOpacity = 188;

        startupLaunch = false;
        showStartupLaunchMessage = false;
        showSidePanelButton = false;
        showAbortNotification = false;
        disabledTrayIcon = true;
      };
      Shortcuts = {
        TYPE_COPY = "Return";
      };
    };
  };

  services.hyprmoncfg.enable = true;
  programs.dagger = {
    enable = true;
    engine = "podman";
  };

  programs.home-manager.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.
}
