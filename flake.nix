{
  description = "NixOS configuration for the Latitude 5420";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal home-manager config (a git repo, not a flake). Its home.nix
    # is imported by user/home-manager.nix via specialArgs. Uncommitted
    # changes are NOT visible — commit inside the myhome repo before rebuild.
    myhome = {
      url = "git+file:///home/vestigo/.config/home-manager";
      flake = false;
    };

    # Wayland desktop shell (see desktop/noctalia.nix).
    # Bump the version tag when new releases are cut:
    # https://github.com/noctalia-dev/noctalia/releases
    noctalia = {
      url = "github:noctalia-dev/noctalia/v5.8.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure Boot support (see system/lanzaboote.nix).
    # Bump the version tag when new releases are cut:
    # https://github.com/nix-community/lanzaboote/releases
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v0.4.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, lanzaboote, noctalia, myhome, ... }:
    let
      mkHost = name: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          vars = import ./hosts/${name}/identity.nix;
          inherit myhome;
        };
        modules = [
          ./hosts/${name}
          home-manager.nixosModules.home-manager
          lanzaboote.nixosModules.lanzaboote
          noctalia.nixosModules.default
        ];
      };
    in
    {
      nixosConfigurations = {
        nixos = mkHost "nixos";
      };
    };
}
