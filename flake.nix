{
  description = "Radeox - NixOS";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # NixOS hardware configurations
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Flatpak manager
    nix-flatpak.url = "github:gmodena/nix-flatpak/latest";

    # Manage dotfiles
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure boot
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Stylix
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Umbriel
    umbriel = {
      url = "github:noctalia-dev/umbriel";
    };

    # Zen Browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Antigravity
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Craftapps
    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Monique
    monique = {
      url = "github:ToRvaLDz/monique";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Chaotic-Nyx
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Pixel Access
    pixel-access.url = "path:/home/radeox/Sources/Pixel/pixel-access-nix";
  };

  outputs =
    inputs@{
      nixpkgs,
      chaotic,
      home-manager,
      lanzaboote,
      monique,
      umbriel,
      nix-flatpak,
      nixos-hardware,
      stylix,
      zen-browser,
      ...
    }:
    {
      nixosConfigurations = {
        # ----- Legion Nix configuration -----
        Legion-Nix = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            # Lanzaboote - Secure boot
            lanzaboote.nixosModules.lanzaboote

            # NixOS hardware config for Lenovo Legion 5
            nixos-hardware.nixosModules.lenovo-legion-16iah7h

            # Flatpak module
            nix-flatpak.nixosModules.nix-flatpak

            # Stylix - Theme manager
            stylix.nixosModules.stylix

            # Monique
            monique.nixosModules.default

            # Umbriel
            umbriel.nixosModules.default

            # Chaotic Nyx
            chaotic.nixosModules.default

            # Home Manager - Manage dotfiles
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = false;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.radeox = {
                imports = [
                  umbriel.homeModules.default
                  stylix.homeModules.stylix
                  zen-browser.homeModules.beta
                  ./home-manager
                ];
              };
            }

            # My NixOS configuration
            ./environment
            ./hardware
            ./software
            ./system

            # Host specific configuration
            ./hosts/legion.nix
          ];
        };

        # ----- Monoco configuration -----
        Monoco = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            # Lanzaboote - Secure boot
            lanzaboote.nixosModules.lanzaboote

            # Flatpak module
            nix-flatpak.nixosModules.nix-flatpak

            # Stylix - Theme manager
            stylix.nixosModules.stylix

            # Monique
            monique.nixosModules.default

            # Umbriel
            umbriel.nixosModules.default

            # Chaotic Nyx
            chaotic.nixosModules.default

            # Setup Home Manager
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = false;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.radeox = {
                imports = [
                  umbriel.homeModules.default
                  stylix.homeModules.stylix
                  zen-browser.homeModules.beta
                  ./home-manager
                ];
              };
            }

            # My NixOS configuration
            ./environment
            ./hardware
            ./software
            ./system

            # Host specific configuration
            ./hosts/monoco.nix
          ];
        };
      };
    };
}
