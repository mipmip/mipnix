{ inputs, ... } : {
  flake.modules.homeManager.vibecoding-vibe = { config, pkgs, lib, ... }:
    let
      agentRules = import ./_agent-rules.nix { inherit lib; };
    in
    {
      home.packages = [
        pkgs.mistral-vibe
      ];

      home.file.".vibe/AGENTS.md".text = lib.concatStringsSep "\n" (
        [ (import ./_agent-context.nix) ] ++ lib.attrValues agentRules
      );
    };
}
