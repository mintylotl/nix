{
  nixpkgs,
  config,
  lib,
  pkgs,
  pkgs_bleeding,
  inputs,
  ...
}:
let
  #bleed = pkgs_bleeding;

  homeDir = "/home/jwm";
  scriptsDir = "${homeDir}/.scripts";
  programsDir = "${homeDir}/.programs";
in
{
  # nixOS
  imports = [
    ./hw-cfg.nix
    ./services.nix

    # Daemons
    ./daemons/nginx.nix
    ./daemons/vsftpd.nix

    ./nvidia.nix
    ./packages.nix
    ./programs/hyprland.nix

    #Binary Caches
    ./cachix.nix
  ];

  nixpkgs.config = {
    allowUnfree = true;

    permittedInsecurePackages = [
      "electron-39.8.10"
    ];
  };

  nix = {
    package = pkgs.nix;

    registry = {
      devShells = {
        to = {
          type = "path";
          path = "/etc/nixos/devShells";
        };
      };
      nixos = {
        from = {
          type = "indirect";
          id = "nixos";
        };
        to = config.nix.registry.nixpkgs.to;
      };
    };

    optimise = {
      automatic = false;
      dates = [ "06:00" ];
    };
    settings = {
      trusted-users = [ "jwm" ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [ "https://cache.nixos.org/" ];
    };
  };

  services.openssh = {
    settings.PermitRootLogin = "yes";
  };

  documentation = {
    dev.enable = true;
    man = {
      man-db.enable = false;
      mandoc.enable = true;
    };
  };

  # Use the systemd-boot EFI boot loader.
  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
    "riscv64-linux"
    "armv7l-linux"
  ];
  boot = {
    kernelPackages = pkgs.linuxPackages;
    loader = {
      systemd-boot.enable = false;
      efi.canTouchEfiVariables = true;

      grub = {
        enable = true;
        efiSupport = true;
        useOSProber = false;
        efiInstallAsRemovable = false;

        device = "nodev";
        #extraEntries = ''
        #  menuentry "Michaelsoft Binbows 10" {
        #    insmod part_gpt
        #    insmod fat

        #    search --no-floppy --fs-uuid --set=root 14A5-3735
        #    chainload /EFI/BOOT/Microsoft/Boot/bootmgfw.efi
        #  }
        #'';
      };
    };

    initrd.kernelModules = [
      # NVIDIA
      "nvidia"
      "nvidia-drm"
      "bcache"
      "ntsync"
    ];
    kernelModules = [
      # AMDCPU
      "kvm-amd"

      # NVIDIA_GPU
      "nvidia"
      "nvidia_uvm"
      "nvidia_modeset"
    ];
    kernelParams = [
      "nvme_core.default_ps_max_latency_us=0"
      #"nvidia.NVreg_PreserveVideoMemoryAllocations=1"
      #"nvidia_drm.modeset=1"
    ];
    blacklistedKernelModules = [
      #"amdgpu"
      "i915"
      "nouveau"
    ];
  };

  # NETWORKING
  networking.dhcpcd.enable = true;
  services.resolved.enable = false;
  networking.resolvconf.enable = true;
  networking.networkmanager = {
    enable = true;
    dns = "default"; # Lets NM write/update /etc/resolv.conf via resolvconf
  };

  #networking.wireless.enable = true; # Enables wireless through wpa_supplicant
  #networking.nftables.enable = false;
  networking.firewall = {
    # IPtables
    enable = false;
    allowedTCPPortRanges = [
      {
        from = 0;
        to = 65000;
      }
    ];
    allowedUDPPortRanges = [
      {
        from = 0;
        to = 65000;
      }
    ];
  };

  #networking.nameservers = [ "127.0.0.1" ];
  networking.hostName = "cabbage";
  networking.hosts = {
    "127.0.0.1" = [
      "ariaweb.srv"
      "jellyfin.srv"
      "fileserve.srv"
      "komga.srv"
    ];
    "11.0.0.2" = [ "vault.tld" ];
  };
  networking.interfaces.enp42s0.macAddress = "2C:F0:5D:E5:E2:E1";

  time.timeZone = "Africa/Johannesburg";

  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "jwm" ];
        commands = [
          {
            command = "${scriptsDir}/system/mounts.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "${scriptsDir}/system/leds.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "${programsDir}/musicbee/prio.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "${scriptsDir}/system/nixosgarbage.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "${scriptsDir}/programs/musicbee/musicbee.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "/run/current-system/sw/bin/nixos-rebuild";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
        ];
      }
    ];
  };

  # Groups
  users.groups = {
    freezer = { };
    jwm = { };
    gameboy = { };
    ftpsecure = { };
    certs = { };
    aria2 = { };
    pulse = { };
    nm-openconnect = { };
    nicely = { };
    gamers = { };
    postgres = { };
    org = { };
    plugdev = { };
  };
  # Users
  users.users.jwm = {
    isNormalUser = true;
    home = "/home/jwm";
    group = "jwm";
    extraGroups = [
      "wheel"
      "freezer"
      "realtime"
      "nicely"
      "audio"
      "gamers"
      "aria2"
      "seat"
      "render"
      "input"
      "uinput"
      "video"
      "plugdev"
    ];
    linger = false;
    homeMode = "711";
  };
  users.users.gameboy = {
    isNormalUser = true;
    home = "/home/gameboy";
    homeMode = "771";
    group = "gamers";
    extraGroups = [
      "wheel"
      "realtime"
      "nicely"
      "audio"
      "gamers"
      "seat"
      "render"
      "input"
      "uinput"
      "video"
    ];
  };
  users.users.ftpsecure = {
    isNormalUser = true;
    home = "/var/lib/jail";
    group = "ftpsecure";
    password = "123";
    createHome = false;
    homeMode = "755";
  };
  users.users.nginx.extraGroups = [ "certs" ];

  users.users.jellyfin.extraGroups = [ "freezer" ];
  users.users.komga.extraGroups = [ "freezer" ];
  # Sound

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = false;
    enableSSHSupport = true;
  };

  # Services
  services.pipewire = {
    enable = true;
    wireplumber = {
      enable = true;
      extraLv2Packages = [ pkgs.lsp-plugins ];
    };

    audio.enable = true;
    pulse.enable = true;
    jack.enable = true;

    alsa.enable = true;
    alsa.support32Bit = true;
  };

  # IME
  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "ja_JP.UTF-8/UTF-8"
      "ko_KR.UTF-8/UTF-8"
      "zh_CN.UTF-8/UTF-8"
    ];

    inputMethod = {
      enable = true;
      type = "fcitx5";

      fcitx5 = {
        waylandFrontend = true;
        addons = with pkgs; [
          fcitx5-mozc
          fcitx5-gtk
          fcitx5-hangul
        ];
      };
    };

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  # Securitay
  security.rtkit.enable = true;
  security.polkit = {
    enable = true;
    extraConfig = ''
      polkit.addRule(function (action, subject) {
        if ([
          "org.freedesktop.policykit.exec",
          "com.feralinteractive.GameMode.cpu-helper",
          "com.feralinteractive.GameMode.gpu-helper",
          "com.feralinteractive.GameMode.procsys-helper",
          "com.feralinteractive.GameMode.governor-helper",
          "org.freedesktop.RealtimeKit1.acquire-real-time",
          "org.xfce.thunar",
          "org.kde.ksysguard.processlisthelper.renice"
        ].indexOf(action.id) !== -1 && subject.isInGroup("nicely")) {
          return polkit.Result.YES;
        }
      });
    '';
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", MODE="0666", GROUP="plugdev", TAG+="uaccess"
  '';

  security.pam.loginLimits = [
    {
      domain = "@nicely";
      type = "-";
      item = "nice";
      value = -16;
    }
    {
      domain = "@nicely";
      type = "-";
      item = "rtprio";
      value = "88";
    }
  ];

  security.pki.certificateFiles = [ ./resources/certs/ca/rootCA.crt ];

  environment.variables = {
    NIX_CONF_DIR = "/etc/nixos";

    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    NVD_BACKEND = "direct";
  };

  environment.pathsToLink = [
    # NVIDIA DRIVERS
  ];

  environment.etc."wireplumber/wireplumber.conf.d/55-alsa-soft-mixer.conf".text = ''
    monitor.alsa.rules = [
      {
        matches = [
          {
            node.name = "~alsa_output.pci-0000_2d_00.4.+"
          }
        ]
        actions = {
          update-props = {
            api.alsa.soft-mixer = true;
            api.alsa.ignore-dB = true;
          }
        }
      }
    ];
  '';

  system.stateVersion = "26.05";
}
