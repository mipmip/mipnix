{ inputs, ... } : {
  flake.modules.homeManager.vibecoding-codex = { config, pkgs, lib, ... }:
    let
      agentRules = import ./_agent-rules.nix { inherit lib; };
    in
    {
      home.packages = [
        pkgs.codex
      ];

      home.file.".codex/AGENTS.md".text = lib.concatStringsSep "\n" (
        [ (import ./_agent-context.nix) ] ++ lib.attrValues agentRules
      );
    };
}
