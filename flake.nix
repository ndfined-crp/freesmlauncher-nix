{
  description = "Freesm Launcher";

  nixConfig = {
    extra-substituters = ["https://freesmlauncher-nix.cachix.org"];
    extra-trusted-public-keys = [
      "freesmlauncher-nix.cachix.org-1:nsRIbz74zh54nqjYmHSTrCrAYX731hKK3dmAY6plXiM="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    libnbtplusplus = {
      url = "github:FreesmTeam/libnbtplusplus/687e43031df0dc641984b4256bcca50d5b3f7de3";
      flake = false;
    };
  };

  outputs = inputs: let
    inherit (inputs) nixpkgs nixpkgs-darwin libnbtplusplus;

    nixpkgsFor = system:
      if system == "x86_64-darwin"
      then nixpkgs-darwin
      else nixpkgs;

    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
    forEachSystem = nixpkgs.lib.genAttrs systems;
  in {
    packages = forEachSystem (
      system: let
        pkgs = import (nixpkgsFor system) {inherit system;};
        freesmlauncher-unwrapped = pkgs.kdePackages.callPackage ./package/unwrapped.nix {inherit libnbtplusplus;};
        freesmlauncher = pkgs.kdePackages.callPackage ./package {
          unwrapped = freesmlauncher-unwrapped;
        };
      in {
        inherit freesmlauncher freesmlauncher-unwrapped;
        default = freesmlauncher;
      }
    );
  };
}
