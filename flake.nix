{
  description = "xqiuc-misky の開発環境";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rust-overlay, ... }:
    let
      # x86_64-darwin は nixpkgs 26.11 でサポートが終了したため対象外
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ rust-overlay.overlays.default ];
            }
          )
        );
    in
    {
      packages = forAllSystems (pkgs: {
        ael = pkgs.callPackage ./nix/ael.nix { };
        openspec = pkgs.callPackage ./nix/openspec { nodejs = pkgs.nodejs_24; };
      });

      devShells = forAllSystems (
        pkgs:
        let
          # バージョンは rust-toolchain.toml に従い、エディタ用の部品だけを足す
          rustToolchain = (pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml).override {
            extensions = [
              "rustfmt"
              "clippy"
              "rust-src"
              "rust-analyzer"
            ];
          };
          postgres = pkgs.callPackage ./nix/postgres.nix { postgresql = pkgs.postgresql_16; };
        in
        {
          default = pkgs.mkShell {
            packages = [
              rustToolchain
              pkgs.cmake # aws-lc-sys のビルド用
              pkgs.nodejs_24
              pkgs.protobuf
              pkgs.buf
              pkgs.postgresql_16
              postgres.start
              postgres.stop
              (pkgs.callPackage ./nix/ael.nix { })
              (pkgs.callPackage ./nix/openspec { nodejs = pkgs.nodejs_24; })
            ];

            OPENSPEC_TELEMETRY = "0";
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
