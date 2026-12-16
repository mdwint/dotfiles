{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixos-hardware, home-manager, nix-darwin, agenix, ... }:
    let
      homeConfig = homeFile: {
        home-manager.backupFileExtension = "hm-bak";
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.matteo = homeFile;
      };
    in
    {
      nixosConfigurations = {
        thinkpad = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./nix/thinkpad/configuration.nix
            nixos-hardware.nixosModules.lenovo-thinkpad-t14-intel-gen1
            agenix.nixosModules.default
            home-manager.nixosModules.home-manager (homeConfig ./nix/thinkpad/home.nix)
          ];
        };

        raspberrypi = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            ./nix/raspberrypi/configuration.nix
            agenix.nixosModules.default
            home-manager.nixosModules.home-manager (homeConfig ./nix/raspberrypi/home.nix)
          ];
        };

        mini = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./nix/mini/configuration.nix
            agenix.nixosModules.default
            home-manager.nixosModules.home-manager (homeConfig ./nix/mini/home.nix)
          ];
        };
      };

      darwinConfigurations = {
        "GORILLA-Matteo-De-Wint-JV2LG3X9JP" = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          modules = [
            ./nix/macbook/configuration.nix
            home-manager.darwinModules.home-manager (homeConfig ./nix/macbook/home.nix)
          ];
        };
      };
    };
}
