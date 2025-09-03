# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:

{
  imports = with inputs; [
    inputs.devenv.flakeModule
  ];

  perSystem = { config, self', inputs', pkgs, lib, ... }: {
    devenv.shells.default = {
      packages = with pkgs; [
        git
        nix-tree
        # Use lutgen from the repo
        inputs'.lutgen.packages.lutgen
        inputs'.lutgen.packages.lutgen-studio
      ];

      languages.nix = { enable = true; };

      enterShell = ''
        echo "Welcome to the carsonhenrich/wallpapers-themed development environment!"
        echo "Available commands:"
        echo "  nix build - build all themed wallpapers"
        echo "  nix build .#default - build default wallpaper package"
        echo ""
        echo "Using lutgen version: $(lutgen --version)"
      '';

      git-hooks.hooks = {
        check-added-large-files.enable = true;
        conform.enable = true;
        ripsecrets.enable = true;
        typos.enable = true;
        reuse.enable = true;
        nil.enable = true;
        statix.enable = true;
        treefmt = {
          enable = true;
          settings.formatters = with pkgs; [
            nixpkgs-fmt
            prettier
            shfmt
          ];
        };
      };
    };
  };
}
