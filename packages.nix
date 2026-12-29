{
  pkgs,
  pkgs_bleeding,
  pkgs_old,
  config,
  lib,
  inputs,
  prism,
  ...
}:
let
  bleed = pkgs_bleeding;
  py = pkgs.python314Packages;
in
{
  environment.systemPackages = with pkgs; [
    #pkgs.nur.repos.ilyasturki.citron-neo
    prism.packages."${pkgs.stdenv.hostPlatform.system}".prismlauncher
    typescript-language-server
    typescript
    eslint
    vtsls
    zsh
    bash
    gnupg

    pkgs.tree-sitter-grammars.tree-sitter-typescript
    pkgs.tree-sitter-grammars.tree-sitter-tsx

    # General
    man-pages-posix
    vivid
    pkg-config
    nixd

    #protonvpn-cli
    openvpn
    #bespokesynth
    zlib
    zip
    imhex
    gzip
    lz4
    gnutar
    cheat
    tldr
    most
    less

    wineasio
    unzip
    #surge
    #sfizz
    rmpc
    poppler-utils
    pnpm
    p7zip
    nvme-cli
    ardour
    arch-install-scripts
    veracrypt
    hdparm
    libreoffice-qt6-fresh
    #rpcs3
    vitetris
    joystickwake
    sdl-jstest
    jstest-gtk
    linuxConsoleTools
    hyprpicker
    cachix
    nicotine-plus
    filezilla
    mokuro
    jellyfin-mpv-shim
    bleed.osu-lazer-bin
    anki-bin
    anki-sync-server

    #Dicts
    hunspellDicts.ko_KR
    hunspellDicts.en_GB-ize
    hunspell

    (aspellWithDicts (
      dicts: with dicts; [
        en
        en-computers
        en-science
      ]
    ))

    xeyes
    stuntman
    heimdall
    simple-mtpfs
    android-tools

    #Emacs
    cmigemo
    tidyp
    html-tidy
    gnumake
    cmake
    libtool
    libvterm
    sbcl
    libxml2
    gore
    haskell-language-server
    pandoc
    nixfmt
    shfmt
    shellcheck
    stylelint
    graphviz
    tk
    tree
    ocrmypdf
    sl
    lsof
    hdparm
    gocryptfs
    fscryptctl

    #Python
    py.python
    py.black
    py.nose2
    py.pyflakes
    py.pytest
    py.isort
    py.tkinter

    pipenv
    poetry
    pyenv

    mumble
    shadow
    wget
    coreutils
    alsa-plugins
    alsa-firmware
    alsa-tools
    alsa-utils
    xinit
    unrar
    kdePackages.ark

    # Project Zomboid
    dwarfs
    fuse-overlayfs
    libarchive

    #OVMF
    qemu
    bleed.umu-launcher

    cowsay
    kittysay
    smartmontools
    pkgs.blender
    keyutils
    compsize
    udisks
    timewarrior
    zenity

    vulkan-loader

    pavucontrol
    #audacity
    bleed.mpv
    htop
    fastfetch
    speedcrunch
    openssl

    bleed.lutris
    #lutris-unwrapped
    bleed.protonplus
    bleed.protontricks

    fd
    ripgrep
    clang
    gcc
    rustup
    rust-analyzer

    # QT
    qimgv

    (retroarch.withCores (
      cores: with cores; [
        mgba
        #mame2003-plus
        mame2010
        snes9x
        #nestopia
        ppsspp
        #dolphin
        swanstation
        #bsnes-mercury-performance
        #bsnes-mercury
        #fbalpha2012
        pcsx-rearmed
        #genesis-plus-gx
        #mame2000
        #melonds
      ]
    ))
    retroarch-assets

    # Python
    #System
    py.pip
    py.yt-dlp

    #Misc
    hyprpolkitagent

    # System Utilities
    discord
    bleed.bitwarden-desktop
    git

    #makemkv
    btrfs-progs
    vulkan-tools
    rsync
    xdotool
    yarn
    brightnessctl
    ffmpeg-full
    yt-dlp
    zig
    (ghc.withPackages (
      hp: with hp; [
        zlib
        cabal-install
      ]
    ))

    # Thumbnailers
    ffmpegthumbnailer
    #JAVA
    openjdk21
    openjdk17

    # WINE
    #wireshark
    wireguard-tools
    duperemove

    # Programs
    #wineWow64Packages.waylandFull
    wineWow64Packages.stableFull
    #wineWow64Packages.unstableFull
    #wineWow64Packages.stagingFull
    winetricks
    grim
    slurp
    hyprpaper
    wl-clip-persist
    wl-clipboard
    cliphist
    telegram-desktop
    qbittorrent
    rose-pine-cursor
    aria2

    # Icon_Themes
    papirus-icon-theme
  ];

  programs = {
    obs-studio = {
      enable = true;
      package = pkgs.obs-studio;
      plugins = [ pkgs.obs-studio-plugins.wlrobs ];
    };
    tmux.enable = true;
    xfconf.enable = true;
    dconf.enable = true;
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-volman
        thunar-archive-plugin
        catfish
        garcon
        #exo
        tumbler

        totem
        webp-pixbuf-loader
        mcomix
        f3d
        gnome-epub-thumbnailer
      ];
    };
    steam = {
      enable = true;
      protontricks.enable = true;
      gamescopeSession.enable = false;
    };
    gamemode = {
      enable = true;
      enableRenice = true;
    };
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
      ];
    };
    fuse = {
      userAllowOther = true;
      mountMax = 20;
    };
    labwc.enable = true;

    appimage = {
      enable = true;
      binfmt = true;

      package = pkgs.appimage-run.override {
        extraPkgs =
          pkgs: with pkgs; [
            libgpg-error
            libGL
            libglvnd
          ];
      };
    };
  };

  # Services
  services.sunshine = {
    enable = true;
    autoStart = false;
    capSysAdmin = true;
  };
  services.seatd.enable = true;
  services.vsftpd.enable = true;
  services.openssh = {
    enable = true;
  };

  services.tumbler.enable = true;

  services.jellyfin = {
    enable = true;
    package = bleed.jellyfin;
    dataDir = "/system/programs/jellyfin";
  };

  services.flatpak.enable = true;

  services.dnsmasq = {
    enable = true;
    settings = {
      # Listen only on the local loopback interface
      listen-address = [
        "11.0.0.2"
      ];
      interface = [
        "enp42s0"
      ];
      bind-interfaces = true;

      # Upstream DNS servers
      server = [
        "10.0.0.254"
      ];

      address = [
        "/.vault.tld/11.0.0.2"
      ];

      # Optional: Cache size and optimization
      cache-size = 1000;
    };
  };
  systemd.services.dnsmasq = {
    after = [ "NetworkManager-wait-online.service" ];
  };

  services.vaultwarden = {
    enable = true;
    package = bleed.vaultwarden;
    environmentFile = "/system/programs/Vaultwarden/env.env";
    #config = "";
    dbBackend = "sqlite";
    config = {
      DATA_FOLDER = "/system/programs/Vaultwarden";
      ROCKET_ADDRESS = "0.0.0.0";
      ROCKET_PORT = "37344";
    };
  };
  systemd.services.vaultwarden = {
    serviceConfig = {
      ProtectSystem = lib.mkForce "off";
    };
  };

  services.murmur = {
    enable = true;
    port = 37374;
    registerName = "Mumbone";
    bonjour = true;
    users = 7;
    welcometext = "Welcome to the Abyss";
  };

  services.mongodb = {
    enable = false;
  };
  virtualisation.docker = {
    enable = false;
  };

  services.komga = {
    enable = true;
    stateDir = "/system/programs/komga";
    settings.server = {
      port = 37322;
    };
  };
  systemd.services.komga = {
    wants = [
      "mounts.service"
    ];
    after = [
      "mounts.service"
    ];
  };

  services.nix-serve = {
    enable = true;
    port = 32999;
    secretKeyFile = "/system/programs/nixserve/cache.key";
  };

  services.aria2 = {
    enable = true;
    rpcSecretFile = "/system/programs/aria2/rpcsecret.txt";
    settings = {
      dir = "/home/jwm/Downloads/Aria";
      conf-path = "/system/programs/aria2/aria2.conf";
    };
  };
  systemd.services.aria2 = {
    serviceConfig = {
      User = "aria2";
      Group = "aria2";
    };
  };

  virtualisation.waydroid.enable = true;

  xdg = {
    terminal-exec.enable = true;
    terminal-exec.settings = {
      default = [ "alacritty.desktop" ];
    };
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal
        xdg-desktop-portal-gtk
      ];
      xdgOpenUsePortal = true;
    };
    icons.enable = true;
    menus.enable = true;
    mime.enable = true;
  };

  # Fonts
  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji

      fira-code
      fira-code-symbols
      proggyfonts
      font-awesome

      # Fallback
      unifont
    ];

    fontconfig = {
      useEmbeddedBitmaps = true;
      localConf = ''
        <alias>
          <family>sans-serif</family>
          <prefer>
            <family>Noto Sans</family>
            <family>Noto Color Emoji</family>
          </prefer>
        </alias>
      '';

      defaultFonts = {
        emoji = [
          "Noto Color Emoji"
          "Unifont"
        ];
        sansSerif = [
          "Noto Sans"
          "Noto Sans CJK JP"
          "Unifont"
        ];
        serif = [
          "Noto Serif"
          "Noto Serif CJK JP"
          "Unifont"
        ];
        monospace = [
          "Noto Sans Mono"
          "Noto Sans Mono CJK JP"
          "Unifont"
        ];
      };
    };
  };
}
