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
      overlay = final: _: {
        clipy = final.callPackage ./nix/pkgs/clipy.nix { };
        honyo = final.callPackage ./nix/pkgs/honyo.nix { };
      };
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
              paths = import ./nix/cli-packages.nix pkgs ++ [ pkgs.ghostty ];
            };
        })
        // {
          aarch64-darwin = {
            inherit (pkgsFor "aarch64-darwin") clipy honyo;
            inherit (nix-darwin.packages.aarch64-darwin) darwin-rebuild;
          };
        };
    };
}
