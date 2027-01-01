{
  description = "senkenn's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neru = {
      url = "github:y3owk1n/neru";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clipboard-manager = {
      url = "github:senkenn/clipboard-manager";
      flake = false;
    };
    senkenn-ime = {
      url = "git+ssh://git@github.com/senkenn/senkenn-ime";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      neru,
      home-manager,
      clipboard-manager,
      senkenn-ime,
    }:
    let
      linuxSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      ownPackages =
        pkgs:
        nixpkgs.lib.packagesFromDirectoryRecursive {
          inherit (pkgs) callPackage;
          directory = ./nix/own-packages;
        };
      overlay = final: _: ownPackages final;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfreePredicate = import ./nix/unfree.nix nixpkgs.lib;
          overlays = [ overlay ];
        };
    in
    {
      darwinConfigurations.mac = nix-darwin.lib.darwinSystem {
        modules = [
          neru.darwinModules.default
          home-manager.darwinModules.home-manager
          ./nix/darwin.nix
          ./nix/dotfiles-update/darwin.nix
          {
            nixpkgs.overlays = [
              neru.overlays.default
              overlay
              (final: _: {
                clipboard-manager = (final.callPackage "${clipboard-manager}/package.nix" { }).overrideAttrs {
                  version = clipboard-manager.shortRev;
                };
                senkenn-ime =
                  (final.callPackage "${senkenn-ime}/package.nix" { commit = senkenn-ime.shortRev; }).overrideAttrs
                    { version = senkenn-ime.shortRev; };
              })
            ];
            system.configurationRevision = self.rev or self.dirtyRev or null;
          }
        ];
      };

      # The system is read at evaluation (--impure), like the user, so one name serves every Linux machine.
      homeConfigurations.linux = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsFor builtins.currentSystem;
        modules = [
          ./nix/home.nix
          ./nix/linux.nix
          ./nix/dotfiles-update/linux.nix
        ];
      };

      # The machines install through darwinConfigurations and homeConfigurations; these are for the first switch on a new machine and for nix-update.
      packages =
        nixpkgs.lib.genAttrs linuxSystems (system: {
          inherit (home-manager.packages.${system}) home-manager;
        })
        // {
          aarch64-darwin = ownPackages (pkgsFor "aarch64-darwin") // {
            inherit (nix-darwin.packages.aarch64-darwin) darwin-rebuild;
          };
        };
    };
}
