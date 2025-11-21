{ 
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

    crane.url = "github:ipetkov/crane";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };
  };
  nixConfig = {
    extra-substituters = [ "http://nix-cache.ant-lab.tw" ];
    extra-trusted-public-keys = [ "nix-cache.ant-lab.tw-1:zIdryBfFvXk6AyoaN8P5WWFELzDWOK7bQvIzl8nL5Y8=" ];
  };

  outputs = { self, nixpkgs, rust-overlay, flake-utils, crane, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];

        pkgs = import nixpkgs {
          inherit system overlays;
        };
        cargoToml = "${self}/Cargo.toml";
        cargoTomlConfig = builtins.fromTOML (builtins.readFile cargoToml);
        nativeBuildInputs = with pkgs; [ 
          pkg-config
        ];
      in
      {
        devShells = {
          default = pkgs.mkShell (rec {
            buildInputs = nativeBuildInputs ++ [ 
              pkgs.rust-bin.stable.latest.minimal
              pkgs.openssl
              pkgs.gdk-pixbuf-xlib
              pkgs.gatk
              pkgs.glib
              # pkgs.gtk3-x11
              pkgs.gtk3
              pkgs.pango
            ];
            inherit nativeBuildInputs;
            LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath buildInputs;
          });
        };
      }
    );
}
