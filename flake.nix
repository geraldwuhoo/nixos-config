{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hydra builds darwin binaries for this branch, not for nixos-*
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager/trunk";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    arkenfox = {
      url = "github:arkenfox/user.js";
      flake = false;
    };

    firefox-csshacks = {
      url = "github:MrOtherGuy/firefox-csshacks";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      sops-nix,
      home-manager,
      nix-darwin,
      plasma-manager,
      ...
    }@inputs:
    let
      overlay-unstable = final: prev: {
        unstable = import nixpkgs-unstable {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfreePredicate =
            pkg:
            builtins.elem (nixpkgs.lib.getName pkg) [
              # VSCode extensions
              "vscode-extension-MS-python-vscode-pylance"
              "vscode-extension-signageos-signageos-vscode-sops"
              "vscode-extension-anthropic-claude-code"

              # Clanker
              "claude-code"
              "grok-build"
            ];
        };
      };
      overlay-hydrus = final: prev: {
        hydrus = prev.hydrus.overrideAttrs (oldAttrs: {
          doCheck = false;
          doInstallCheck = false;
          propagatedBuildInputs = builtins.filter (
            dep: dep != final.python3Packages.psd-tools
          ) oldAttrs.propagatedBuildInputs;
        });
      };
    in
    {
      nixosConfigurations = {
        NixDesktop = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
          };
          modules = [
            (
              { config, pkgs, ... }:
              {
                nixpkgs.overlays = [
                  overlay-unstable
                  overlay-hydrus
                ];
              }
            )
            ./hosts/NixDesktop

            home-manager.nixosModules.home-manager
            (
              { config, ... }:
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  backupFileExtension = "bak";
                  extraSpecialArgs = { inherit inputs; };

                  sharedModules = [
                    plasma-manager.homeModules.plasma-manager
                    sops-nix.homeManagerModules.sops
                  ];
                  users.jerry = import ./home;
                };
              }
            )
          ];
        };
      };

      darwinConfigurations = {
        DarwinMBA = nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit inputs;
          };
          modules = [
            { nixpkgs.overlays = [ overlay-unstable ]; }
            ./hosts/DarwinMBA

            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "bak";
                extraSpecialArgs = { inherit inputs; };
                users.jerry = import ./home/darwin.nix;
              };
            }
          ];
        };
      };
    };
}
