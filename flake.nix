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
  description = "stol - git worktree manager for reflink-capable filesystems";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ self, ... }:
    let
      overlay = final: _: {
        stol = final.callPackage ./nix/package.nix {
          version = self.shortRev or self.dirtyShortRev or "dev";
        };
      };
      homeManagerModule = import ./nix/home-manager.nix self;
      nixosModule = import ./nix/nixos.nix;
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake = {
        overlays.default = overlay;
        homeManagerModules = {
          default = homeManagerModule;
          stol = homeManagerModule;
        };
        nixosModules = {
          default = nixosModule;
          stol = nixosModule;
        };
      };

      perSystem =
        { pkgs, ... }:
        let
          stol = (overlay pkgs { }).stol;
        in
        {
          packages = {
            inherit stol;
            default = stol;
          };
          checks.package = pkgs.runCommand "stol-package-check" { } ''
            ${pkgs.coreutils}/bin/env -i ${stol}/bin/stol --help > help 2>&1
            grep -qx '   import' help
            grep -qx '   scd' help
            ${pkgs.coreutils}/bin/env -i ${stol}/bin/stol-format-drive --help
            test -x ${stol}/bin/stol-relocate-index
            test -s ${stol}/share/licenses/stol/LICENSE
            for shell in bash zsh fish; do
              test -s "${stol}/share/stol/stol.$shell"
            done
            touch "$out"
          '';
          formatter = pkgs.nixfmt;
        };
    };
}
