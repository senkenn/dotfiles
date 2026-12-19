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
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      neru,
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
          ./nix/darwin.nix
          ./nix/dotfiles-update/darwin.nix
          {
            nixpkgs.overlays = [
              neru.overlays.default
              overlay
            ];
            system.configurationRevision = self.rev or self.dirtyRev or null;
          }
        ];
      };

      packages =
        nixpkgs.lib.genAttrs linuxSystems (system: {
          default =
            let
              pkgs = pkgsFor system;
            in
            pkgs.buildEnv {
              name = "dotfiles";
              paths =
                import ./nix/common-packages.nix pkgs
                ++ import ./nix/linux-packages.nix pkgs
                ++ [ (pkgs.callPackage ./nix/dotfiles-update/linux.nix { }) ];
            };
        })
        // {
          # The Mac installs through darwinConfigurations; these are for nix-update and the first darwin-rebuild on a new Mac.
          aarch64-darwin = ownPackages (pkgsFor "aarch64-darwin") // {
            inherit (nix-darwin.packages.aarch64-darwin) darwin-rebuild;
          };
        };
    };
}
