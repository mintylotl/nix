{
  description = "NixOS Flake Configuration";

  nixConfig = {
    extra-experimental-features = "nix-command flakes";
    trusted-users = [ "root" "panda" "jwm" ];
    max-jobs = 1;
    max-substitution-jobs = 1;
    cores = 3;

    extra-substituters = [ "http://11.0.0.2:32999" ];
    extra-trusted-public-keys = [ "priv-store:MtGbDlqRfc9d/YJelbP1EonSU64ABKVWJUMOcv5lmbs=" ];
  };

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs_unstable = { url = "github:nixos/nixpkgs?ref=nixos-unstable"; };
    nixpkgs = { url = "github:nixos/nixpkgs?ref=nixos-25.11"; };

    home-manager = {
      url = "github:nix-community/home-manager?ref=release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    prism = {
      url = "github:Diegiwg/PrismLauncher-Cracked";
    };
  };

  outputs = { self, nixpkgs, nixpkgs_unstable, home-manager, prism, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      pkgs_unst = import nixpkgs_unstable {
        system = system;
        config.allowUnfree = true;
      };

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
	      home-manager.users.jwm = import ./home_jwm.nix;

	      home-manager.extraSpecialArgs = {
	      	inherit pkgsPath;
	      };
            }
          ];
          specialArgs = {
            inherit inputs;
            inherit pkgs_unst;
	    inherit prism;
          };
        };
      };
    };
}
