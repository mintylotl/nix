{
  description = "NixOS Flake Configuration";

  nixConfig = {
    extra-experimental-features = "nix-command flakes";
    trusted-users = [ "root" "panda" "jwm" ];
    max-jobs = 2;
    max-substitution-jobs = 1;
    cores = 4;

    extra-substituters = [ "http://11.0.0.2:32999" ];
    extra-trusted-public-keys = [ "priv-store:MtGbDlqRfc9d/YJelbP1EonSU64ABKVWJUMOcv5lmbs=" ];
  };

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    #nixpkgs_unstable = { url = "github:nixos/nixpkgs?ref=nixos-unstable"; };
    nixpkgs = { url = "github:nixos/nixpkgs?ref=nixos-26.05"; };

    home-manager = {
      url = "github:nix-community/home-manager?ref=release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    prism = {
      url = "github:Diegiwg/PrismLauncher-Cracked";
    };

    catpuccin = {
      url = "github:catppuccin/nix/release-26.05";
    };
  };

  outputs = { self, nixpkgs, home-manager, prism, catpuccin, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      #pkgs_unst = import nixpkgs_unstable {
      #  system = system;
      #  config.allowUnfree = true;
      #};

      packages.x86_64-linux = nixpkgs.legacyPackages.${system};
      pkgsPath = nixpkgs.outPath;
    in {
      nixosConfigurations = {
        banana = nixpkgs.lib.nixosSystem {
          modules = [
            ./configuration.nix
            home-manager.nixosModules.default
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              
	      home-manager.users.panda = import ./home.nix;
	      home-manager.users.jwm = {
	        imports = [ 
		  ./home_jwm.nix
		  catpuccin.homeModules.catppuccin
		];
	      };

	      home-manager.extraSpecialArgs = {
	      	inherit pkgsPath;
	      };
            }
          ];
          specialArgs = {
            inherit inputs;
	    inherit prism;
          };
        };
      };
    };
}
