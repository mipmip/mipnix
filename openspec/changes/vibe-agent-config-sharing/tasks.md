# Tasks

## 1. Generalize the commit rule in shared context

- [x] 1.1 Edit `_agent-context.nix` to replace the Claude-specific commit rule with a general "no AI attribution from any tool" rule, and verify the text renders correctly in `nix eval` of the vibe AGENTS.md output

## 2. Create the Vibe skill renderer

- [x] 2.1 Create `_agent-vibe-skills.nix` that imports `_agent-commands.nix`, transforms each entry (colon to hyphen in name, add `name`/`user-invocable` frontmatter, drop `argument-hint`, replace `$ARGUMENTS` with prose), and verify with `nix eval` that all 9 commands produce valid SKILL.md content

## 3. Create the prose-lint hook wrapper

- [x] 3.1 Create `_vibe-prose-lint-hook.nix` with a shell script that reads JSON from stdin, extracts `tool_input.path // tool_input.file_path` via jq, and execs prose-lint on it, and verify by piping a sample post_tool JSON payload through the built script

## 4. Expand vibe.nix

- [x] 4.1 Add `home.file` entries for each Vibe skill under `~/.vibe/skills/<name>/SKILL.md`, referencing `_agent-vibe-skills.nix` output and the shared skills (humanizer, dutch guide, move-project), and verify the file tree with `nix build` of the home-manager config
- [x] 4.2 Add `home.file.".vibe/hooks.toml"` with the prose-lint `post_tool` hook matching `re:file_system\.(write_file|edit)`, referencing the wrapper from task 3
- [x] 4.3 Add `home.file.".vibe/config.toml"` with `include_commit_signature = false`, theme, and all tool allowlists currently in the file, dropping session-specific TMP entries
- [x] 4.4 Keep the existing `~/.vibe/AGENTS.md` write (picks up the updated context from task 1 automatically)

## 5. Verify end-to-end

- [x] 5.1 Run `home-manager switch` and verify `~/.vibe/config.toml` contains `include_commit_signature = false`, `~/.vibe/hooks.toml` exists with the prose-lint hook, and `~/.vibe/skills/` contains all expected skill directories
- [x] 5.2 Start Vibe, verify `/mip-ship` appears in the slash menu, write a test file with an em dash and confirm prose-lint reports it, and run `git commit` in a test repo to confirm no Co-Authored-By trailer appears

## Workflow follow-up

- Archive the change after review and verification pass.
