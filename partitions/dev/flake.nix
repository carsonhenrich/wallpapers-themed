# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  description = "Private inputs for development purposes. These are used by the top level flake in the `dev` partition, but do not appear in consumers' lock files.";
  inputs = {
    devenv.url = "github:cachix/devenv";
    lutgen.url = "github:ozwaldorf/lutgen-rs";
  };
  outputs = _: { };
}
