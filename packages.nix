{ pkgs, config, lib, pkgs_unst, prism, ... }:
let
  paks = pkgs;
  py = paks.python314Packages;

in {
  nixpkgs = {
    overlays = [
      (final: prev: {
        prismFix = prism.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
          prismlauncher-unwrapped =
            (prism.packages.${pkgs.stdenv.hostPlatform.system}.prismlauncher-unwrapped.override {
              extra-cmake-modules = pkgs.kdePackages.extra-cmake-modules;
            }).overrideAttrs
            (oldAttrs: {
            nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [
              pkgs.pkg-config
            ];
          });
        };
      })
    ];
    config = {
      permittedInsecurePackages = [ "intel-media-sdk-23.2.2" ];
    };
  };

  environment.systemPackages = with pkgs; [
    # General
    pkgs_unst.bitwarden-desktop
    hyprpaper
    wl-clipboard
    cliphist
    fastfetch
    zip
    imhex
    gzip
    lz4
    gnutar
    cheat
    tldr
    most
    less
    
    grim
    slurp

    pkgs.anki-bin
    #pkgs.sddm-astronaut

    stuntman
    gvfs
    simple-mtpfs
    libmtp

    coreutils
    ntfs3g
    libxkbcommon
    alsa-plugins
    alsa-firmware
    alsa-lib
    unrar
    alsa-tools

    # Project Zomboid
    dwarfs
    fuse-overlayfs
    libarchive
    gnutar

    #OVMF
    #qemu_full
    pkgs.umu-launcher

    cowsay
    kittysay
    pokemonsay
    pkgs.vulkan-loader
    smartmontools
    pkgs.vulkan-headers
    keyutils
    compsize
    gtk2
    gtk3
    udisks

    # GTK Libs
    zenity
    pkgs.gst_all_1.gstreamer
    pkgs.gst_all_1.gst-plugins-base
    pkgs.gst_all_1.gst-plugins-good
    pkgs.gst_all_1.gst-plugins-ugly
    pkgs.gst_all_1.gst-plugins-bad
    pkgs.gst_all_1.gst-libav

    mpv
    busybox
    htop
    speedcrunch
    openssl

    lutris
    protontricks

    # PrismLauncher Cracked
    prismFix

    fd
    ripgrep
    paks.rustup

    # QT
    qimgv


    # Python
    #System
    python314.out
    py.pip

    #Misc
    py.yt-dlp

    # System Utilities
    git
    btrfs-progs
    vulkan-tools
    rsync
    ffmpeg-full

    # Thumbnailers
    ffmpegthumbnailer
    #JAVA
    openjdk21
    openjdk17
    openjdk8

    # WINE
    dxvk
    dxvk_2
    vkd3d-proton
    gamescope
    gamemode
    mangohud
    # Programs
    #wineWowPackages.waylandFull
    wineWow64Packages.stableFull
    #wineWowPackages.unstableFull
    #pkgs.wineWowPackages.stagingFull
    winetricks
    firefox
    telegram-desktop
    qbittorrent
    mako
    rose-pine-cursor
    aria2

    # Icon_Themes
    adwaita-icon-theme
    papirus-icon-theme
  ];
	
  programs.fuse = {
    userAllowOther = true;
  };

  programs.obs-studio = {
    enable = true;
  };

  programs.dconf.enable = true;
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    gamescopeSession.enable = false;
  };
  programs.gamemode = {
    enable = true;
    enableRenice = true;
  };

  # Services
  services.openssh.enable = true;

  #xdg = {
  #  terminal-exec.enable = true;
  #  terminal-exec.settings = { default = [ "alacritty.desktop" ]; };
  #  portal = {
  #    enable = true;
  #    extraPortals = with pkgs; [ xdg-desktop-portal xdg-desktop-portal-gtk ];
  #    xdgOpenUsePortal = true;
  #  };
  #  icons.enable = true;
  #  menus.enable = true;
  #  mime.enable = true;
  #};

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
