# Proposal

## Why

The shared agent configuration in `modules/programs/dev/vibecoding/` covers Claude Code, opencode, and codex, but Vibe gets only a minimal `AGENTS.md`. The `/mip:*` slash commands, the shared skills, the prose-lint hook, and the no-CoAuthoredBy rule do not reach Vibe. Vibe also injects a `Co-Authored-By: Mistral Vibe` trailer into its system prompt by default (`include_commit_signature = true`), which directly conflicts with the user's standing rule that commits carry no AI attribution.

## What Changes

- `vibe.nix` gains: `~/.vibe/skills/` entries for every shared command and skill, `~/.vibe/hooks.toml` with a prose-lint `post_tool` hook, and a Nix-owned `~/.vibe/config.toml` with `include_commit_signature = false`.
- New `_agent-vibe-skills.nix` renders the shared `_agent-commands.nix` entries as Vibe SKILL.md files, converting `mip:ship` to `mip-ship` and replacing `$ARGUMENTS` with prose.
- New `_vibe-prose-lint-hook.nix` wraps prose-lint to parse Vibe's hook JSON stdin and extract the written file path.
- `_agent-context.nix` commit rule is generalized from "no Claude attribution" to "no AI attribution from any tool".
- The `agent-config-sharing` spec is extended from 2 agents to 4.

## Capabilities

### Modified Capabilities
- `agent-config-sharing`: The spec currently documents sharing between Claude Code and opencode only. Vibe (and codex) are now included, the "deliberately not shared" requirement is updated because the prose-lint hook and commit-signature setting now reach Vibe, and new requirements record Vibe's constraints (skill name regex, no `$ARGUMENTS`, Nix-owned config.toml).

## Impact

- `modules/programs/dev/vibecoding/vibe.nix` — expanded from 15 lines to own skills, hooks, and config
- `modules/programs/dev/vibecoding/_agent-context.nix` — commit rule text changes for all 4 agents
- `modules/programs/dev/vibecoding/_agent-vibe-skills.nix` — new file
- `modules/programs/dev/vibecoding/_vibe-prose-lint-hook.nix` — new file
- `openspec/specs/agent-config-sharing/spec.md` — updated via delta
- `~/.vibe/config.toml` — transitions from Vibe-managed to Nix-managed; runtime `/config` edits will be overwritten on next `home-manager switch`
