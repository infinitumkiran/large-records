{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    haskell-flake.url = "github:srid/haskell-flake";
    nixpkgs.url = "github:nixos/nixpkgs/89c2b2330e733d6cdb5eae7b899326930c2c0648";
    systems.url = "github:nix-systems/default";
    large-generics = {
      url = "path:../large-generics";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    large-records = {
      url = "path:../large-records";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    large-anon = {
      url = "path:../large-anon";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    typelet = {
      url = "path:../typelet";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs @ {
    self,
    nixpkgs,
    flake-parts,
    ...
  }:
    flake-parts.lib.mkFlake { inputs = inputs // { inherit (inputs) nixpkgs; }; } {
      systems = import inputs.systems;
      imports = [inputs.haskell-flake.flakeModule];

      perSystem = {
        self',
        pkgs,
        lib,
        config,
        ...
      }: {
        haskellProjects.default = {
          basePackages = pkgs.haskell.packages.ghc98;
          devShell.tools = hp: {
            haskell-language-server = null;
          };
          settings = {
            record-dot-preprocessor.broken = false;
            large-anon.broken = false;
            typelet.broken = false;
          };
          packages = {
            large-generics.source = inputs.large-generics;
            large-records.source = inputs.large-records;
            large-anon.source = inputs.large-anon;
            typelet.source = inputs.typelet;
          };
        };
        packages.default = self'.packages.large-records-benchmarks;
      };
    };
}
