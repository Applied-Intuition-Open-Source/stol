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

self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.stol;
  shellScript = shell: "${cfg.package}/share/stol/stol.${shell}";
in
{
  options.programs.stol = {
    enable = lib.mkEnableOption "stol worktree management and shell integration";

    package = lib.mkOption {
      type = lib.types.package;
      default = (self.overlays.default pkgs { }).stol;
      defaultText = lib.literalExpression "(stol.overlays.default pkgs { }).stol";
      description = "The stol package to install.";
    };

    enableBashIntegration = lib.hm.shell.mkBashIntegrationOption { inherit config; };
    enableZshIntegration = lib.hm.shell.mkZshIntegrationOption { inherit config; };
    enableFishIntegration = lib.hm.shell.mkFishIntegrationOption { inherit config; };

    root = lib.mkOption {
      type = import ./root-type.nix lib;
      default = "/mnt/work";
      description = "Normalized absolute directory path exported as STOL_ROOT, without a trailing slash.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
    home.sessionVariables.STOL_ROOT = cfg.root;

    programs = {
      bash.initExtra = lib.mkIf cfg.enableBashIntegration ''
        source ${shellScript "bash"}
      '';
      zsh.initContent = lib.mkIf cfg.enableZshIntegration (
        lib.mkOrder 1100 ''
          source ${shellScript "zsh"}
        ''
      );
      fish.interactiveShellInit = lib.mkIf cfg.enableFishIntegration ''
        source ${shellScript "fish"}
      '';
    };
  };
}
