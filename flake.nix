{
    description = "eepy.page NixOS infrastructure";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
        disko = {
            url = "github:nix-community/disko";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { self, nixpkgs, disko, sops-nix, ... }@inputs:
        let
            mkHost = { hostname, system ? "x86_64-linux", extraModules ? [ ] }:
                nixpkgs.lib.nixosSystem {
                    inherit system;
                    specialArgs = { inherit inputs hostname; };
                    modules = [
                        disko.nixosModules.disko
                        sops-nix.nixosModules.sops
                        ./modules/common
                        ./modules/networking/firewall.nix
                        ./hosts/${hostname}
                    ] ++ extraModules;
                };
        in
        {
            nixosConfigurations = {
                secondary = mkHost { hostname = "secondary"; };
            };
        };
}
