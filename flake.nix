# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
# SPDX-License-Identifier: Unlicense

{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    lutgen.url = "github:ozwaldorf/lutgen-rs";
    # Flake-parts
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  description = "A flake which takes an image repository and adjusts them to all of the themes in lutgen";

  nixConfig = {
    extra-substituters =
      "https://cache.nixos.org https://nix-community.cachix.org https://cache.garnix.io";
    extra-trusted-public-keys =
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs= cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g=";
    extra-experimental-features = "nix-command flakes";
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = with inputs; [
        flake-parts.flakeModules.partitions
      ];

      # Specify which attributes come from the dev partition
      partitionedAttrs = {
        devShells = "dev";
      };

      # Configure the dev partition
      partitions.dev = {
        extraInputsFlake = ./partitions/dev;
        module = _: {
          imports = [
            ./partitions/dev/flake-module.nix
          ];
        };
      };

      perSystem = { config, self', inputs', pkgs, ... }: {
        # Packages for every supported theme if you want to use them without a theme applied refer to the wallpapers input
        packages =
          let
            themeList = with builtins; (attrNames (fromTOML (readFile "${inputs'.lutgen.packages.lutgen.src}/crates/palettes/palettes.toml")));
            themed-wallpapers = with builtins;
              # Apply each theme to wallpapers
              listToAttrs (map
                (theme: {
                  name = "${theme}";
                  value = pkgs.callPackage
                    (import ./theme.nix {
                      inherit theme themeList;
                      src = pkgs.fetchgit {
                        url = "https://github.com/carsonhenrich/wallpapers";
                        branchName = "main";
                        fetchLFS = true;
                        sha256 = "sha256-jHREsl8IH2fbD6eyFqk96Yf2MdoZHvVwn7vYRJmHrCw=";
                      };
                    })
                    {
                      inherit (inputs'.lutgen.packages) lutgen;
                    };
                })
                themeList);
          in
          themed-wallpapers;
      };
    };
}
