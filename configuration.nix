{
  nixpkgs,
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  homePanda = "/home/panda";
  homeDir = "/home/jwm";
  scriptsDir = "$(homeDir}/.scripts";
in
{
  # nixOS
  imports = [
    ./hw-cfg.nix
    ./services.nix

    ./intel.nix
    ./packages.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix = {
    package = pkgs.nix;
    extraOptions = "experimental-features = nix-command flakes";
    settings = {
      trusted-users = [ "panda" "jwm" ];
      substituters = [ 
      "https://cache.nixos.org"
      #"http://11.0.0.2:32999"
      ];
      
      extra-trusted-public-keys = [ "priv-store:MtGbDlqRfc9d/YJelbP1EonSU64ABKVWJUMOcv5lmbs=" ];
    };

    optimise = {
      automatic = false;
      dates = [ "06:00" ];
    };
  };

  documentation = {
    dev.enable = true;
    man = {
      man-db.enable = false;
      mandoc.enable = true;
    };
  };

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      systemd-boot.enable = false;
      efi.canTouchEfiVariables = false;

      grub = {
        enable = true;
        efiSupport = true;
        useOSProber = false;
        efiInstallAsRemovable = true;
	
	device = "nodev";
	#devices = [ "/dev/disk/by-uuid/076b45ce-1dce-48a3-b2d6-487e1437155b" ];

	#extraEntries = ''
	#  # Windows 10 Entry
	#  menuentry "Michaelsoft Bindows 10" {
	#    insmod fat
	#    search --no-floppy --fs-uuid --set=root 4796-24D2
	#    
	#    chainloader /hidden/Microsoft/Boot/bootmgfw.efi
	#  }
	#'';
      };
    };
    kernelPackages = pkgs.linuxPackages;

    kernelParams = [ 
      "module_blacklist=amdgpu"
      "intel_pstate=active"
      "nvme_core.default_ps_max_latency_us=0"
    ];
    blacklistedKernelModules = [
      "nouveau"
      "nvidia"
      "nvidia_drm"
      "nvidia_uvm"
      "nvidia_modeset"
      "nvidiafb"
    ];

    kernel.sysctl = {
      "vm.swappiness" = 10;
      "vm.page-cluster" = 0;
      "vm.watermark_boost_factor" = 0;
    };
  };
	
  # Openssh
  services.openssh = {
    settings.PermitRootLogin = "yes";
  };

  # NETWORKING

  networking.hostName = "banana";
  networking.hosts = {
    "127.0.0.1" = [ "localhost" ];
    "11.0.0.2" = [ "vault.tld" "jellyfin.srv" "komga.srv" ];
  };

  networking = {
    wireless.enable = lib.mkDefault false;
    dhcpcd.enable = false;
    nftables.enable = true;
    networkmanager.enable = true;
    firewall.enable = false;
  };

  time.timeZone = "Africa/Johannesburg";

  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "panda" "jwm" ];
        commands = [
          {
            command = "/system/scripts/mounts.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
          {
            command = "/system/scripts/nixosgarbage.sh";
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
          {
            command = "${homeDir}/.scripts/system/leds.sh";
            options = [
              "SETENV"
              "NOPASSWD"
            ];
          }
        ];
      }
    ];
  };

  # Locale
  i18n.defaultLocale = "en_US.UTF-8";

  # Groups
  users.groups = {
    panda = { };
    jwm = { };
    pulse = { };
    nm-openconnect = { };
    nicy = { };
  };
  # Users
  users.users = {
    panda = {
      isNormalUser = true;
      home = "/home/panda";
      group = "panda";
      extraGroups = [
        "wheel"
        "realtime"
        "nicy"
        "audio"
      ];
      linger = false;
      homeMode = "711";
    };
    jwm = {
      isNormalUser = true;
      home = "/home/jwm";
      group = "jwm";
      extraGroups = [
        "wheel"
        "realtime"
        "nicy"
        "audio"
      ];
      linger = false;
      homeMode = "711";
    };
  };

  # Sound

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # Services

  programs = {
    xfconf.enable = true;
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin # Requires an Archive manager like file-roller, ark, etc
        thunar-volman

      ];
    };
  };
  services = {
    gvfs.enable = true; # Mount, trash, and other functionalities
    tumbler.enable = true; # Thumbnail support for images
    
    pipewire = {
      enable = true;

      wireplumber.enable = true;

      audio.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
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
          "org.kde.ksysguard.processlisthelper.renice",
        ].indexOf(action.id) !== -1 && subject.isInGroup("nicely")) {
          return polkit.Result.YES;
        }
      });
    '';
  };

  security = {
    pam.loginLimits = [
      {
        domain = "@nicy";
        type = "-";
        item = "nice";
        value = -16;
      }
    ];
    pki.certificateFiles = [ ./resources/certs/ca/cabbage.crt ];
  };

  environment.variables = {
    NIX_CONF_DIR = "/etc/nixos";

    LIBVA_DRIVER_NAME = "iHD";
    MESA_LOADER_DRIVER_OVERRIDE = "iris";

    #VK_ICD_FILENAMES = "${pkgs.mesa}/share/vulkan/icd.d/intel_icd.x86_64.json";
  };
  system.stateVersion = "26.05";
}
