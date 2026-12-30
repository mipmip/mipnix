{ inputs, ... } : {
  flake.modules.homeManager.vibecoding-vibe = { config, pkgs, lib, ... }:
    let
      agentRules = import ./_agent-rules.nix { inherit lib; };
      vibeSkills = import ./_agent-vibe-skills.nix { inherit lib; };

      proseLint = inputs.self.packages."${pkgs.stdenv.hostPlatform.system}".prose-lint;
      vibeProseLintHook = import ./_vibe-prose-lint-hook.nix { inherit pkgs proseLint; };
    in
    {
      home.packages = [
        pkgs.mistral-vibe
        vibeProseLintHook
      ];

      home.file = lib.mkMerge [
        {
          ".vibe/AGENTS.md".text = lib.concatStringsSep "\n" (
            [ (import ./_agent-context.nix) ] ++ lib.attrValues agentRules
          );

          ".vibe/config.toml".source = ./_vibe-config.toml;

          ".vibe/hooks.toml".text = ''
            [[hooks]]
            name = "prose-lint"
            type = "post_tool"
            match = "re:file_system\\.(write_file|edit)"
            command = "${vibeProseLintHook}/bin/vibe-prose-lint-hook"
            description = "Run prose-lint on files written or edited"
          '';
        }

        # Slash commands rendered from the shared _agent-commands.nix, one
        # skill directory per command under ~/.vibe/skills/.
        (lib.mapAttrs' (name: content: lib.nameValuePair ".vibe/skills/${name}/SKILL.md" { text = content; }) vibeSkills)

        # Shared skills, same sources Claude Code declares.
        {
          ".vibe/skills/humanizer/SKILL.md".source = "${inputs.humanizer}/SKILL.md";
          ".vibe/skills/writing-clearly-and-concisely-dutch".source =
            "${inputs.dutch-style-guide}/skills/writing-clearly-and-concisely-dutch";
          ".vibe/skills/move-project/SKILL.md".source = ./_skill-move-project.md;
        }
      ];
    };
}
