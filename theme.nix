# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ theme, src, extraFlags ? "-S", themeList, }:
{ stdenv, lutgen, lib, toybox, }:
assert (lib.asserts.assertOneOf "theme" theme themeList);
stdenv.mkDerivation rec {
  inherit src;
  pname = "themed-wallpapers-${theme}";
  version = "0.1.0";
  nativeBuildInputs = [ lutgen ];
  buildPhase = ''
    runHook preBuild

    mkdir themed
    shopt -s nullglob
    for f in *.{jpg,png,webp}; do
      lutgen apply -p "${builtins.replaceStrings ["_"] ["-"] theme}" ${extraFlags} "$f" -o "../themed/$f"
    done

    cd ..

    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall

    install -D themed/* -t $out

    runHook postInstall
  '';
}
