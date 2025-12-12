{
  description = "Handy - Voice-to-text transcription app";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        packages = {
          default = pkgs.callPackage ./nix/package.nix { };
          handy = pkgs.callPackage ./nix/package.nix { };
        };

        devShells.default = pkgs.callPackage ./nix/shell.nix { };
      }
    ) // {
      overlays.default = final: prev: {
        handy = final.callPackage ./nix/package.nix { };
      };
    };
}
