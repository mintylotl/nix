{
  config,
  pkgs,
  lib,
  pkgsPath,
  ...
}:
let
  HOME = "/home/panda";
in
{
  imports = [
    # Services
    ./services_user.nix
    ./programs/fish.nix
  ];

  home.username = "panda";
  home.homeDirectory = "/home/panda";
  home.preferXdgDirectories = false;
  programs.home-manager.enable = true;

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    LD_LIBRARY_PATH = lib.makeLibraryPath (
      with pkgs;
      [
        mesa
        driversi686Linux.mesa
      ]
    );
  };

  home.file = {
    # Scripts & Folders
    ".scripts" = {
      source = ./dots/scripts;
      recursive = true;
    };
  };

  # Programs
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    enableBashIntegration = true;
  };

  programs.bash = {
    enable = true;
    bashrcExtra = "";
    initExtra = ''
      fish
    '';
    profileExtra = "";
  };

  programs.neovim = {
    enable = true;
  };

  programs.kitty.enable = true;
  programs.fish.enable = true;
  programs.alacritty.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user.name = "panda";
      user.email = "panda@proton.me";
    };
  };

  nix.registry = {
    nixos = {
      from = {
        id = "nixos";
	type = "indirect";
      };
      to = {
        type = "path";
	path = pkgsPath;
      };
    };
  };

  home.stateVersion = "26.05";
}
