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
  config,
  lib,
  ...
}:
let
  cfg = config.services.stol;
  rootType = import ./root-type.nix lib;
in
{
  options.services.stol = {
    enable = lib.mkEnableOption "worktree directory ownership for stol";

    root = lib.mkOption {
      type = lib.types.addCheck rootType (
        path:
        !(lib.any (char: lib.hasInfix char path) [
          "'"
          "\\"
          "%"
        ])
      );
      default = "/mnt/work";
      description = ''
        Directory on an existing reflink-capable filesystem.
        Its path must not contain apostrophes, backslashes, or percent signs.
      '';
    };

    user = lib.mkOption {
      type = lib.types.str;
      example = "alice";
      description = "Owner of the worktree directory.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "users";
      description = "Group of the worktree directory.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.settings.stol.${cfg.root}.d = {
      # Apply the private default only when creating the directory.
      mode = ":0700";
      inherit (cfg) user group;
    };
  };
}
