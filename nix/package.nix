# Copyright (C) 2026 Applied Intuition
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# Modified for stol.

{
  lib,
  stdenv,
  version,
  bashInteractive,
  coreutils,
  gh,
  git,
  gnused,
  gptfdisk,
  liburing,
  makeWrapper,
  util-linux,
  xfsprogs,
}:
let
  runtimeDeps = [
    coreutils
    gh
    git
    gnused
    gptfdisk
    util-linux
    xfsprogs
  ];
in
stdenv.mkDerivation {
  pname = "stol";
  inherit version;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../LICENSE
      ../makefile
      ../src
      ../stol-relocate-index/makefile
      ../stol-relocate-index/stol-relocate-index.c
    ];
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ liburing ];

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}cc" ];
  buildFlags = [ "stol-relocate-index/stol-relocate-index" ];
  installFlags = [ "PREFIX=$(out)" ];

  # The entry point uses compgen, which minimal Bash omits.
  postPatch = ''
    for script in src/stol src/stol-*; do
      substituteInPlace "$script" --replace-fail '#!/bin/bash' '#!${lib.getExe bashInteractive}'
    done
  '';

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/stol/LICENSE"
  '';

  # Keep subcommands discoverable even when the entry point is called by absolute path.
  postFixup = ''
    for script in src/stol src/stol-*; do
      wrapProgram "$out/bin/''${script##*/}" \
        --prefix PATH : "$out/bin:${lib.makeBinPath runtimeDeps}"
    done
  '';

  meta = {
    description = "Git worktree manager for reflink-capable filesystems";
    homepage = "https://github.com/Applied-Intuition-Open-Source/stol";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "stol";
  };
}
