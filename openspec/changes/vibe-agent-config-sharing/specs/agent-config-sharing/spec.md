# Spec Delta

## MODIFIED Requirements

### Requirement: Commands Are Defined Once
The slash commands SHALL be defined once, as a single Nix attribute set, and
SHALL be given to every agent without per-agent editing of the command text.

#### Scenario: A command is added
- **WHEN** an attribute is added to the shared command set
- **AND** the configuration is rebuilt
- **THEN** the command SHALL appear in Claude Code under `~/.claude/commands/`
- **AND** the command SHALL appear in opencode under
  `~/.config/opencode/commands/`
- **AND** the command SHALL appear as a Vibe skill under `~/.vibe/skills/`
- **AND** Claude Code and opencode SHALL answer to the same slash name

#### Scenario: A namespaced command name
- **WHEN** the attribute is named with a colon, such as `mip:ship`
- **THEN** the file SHALL be written as `mip:ship.md` in both Claude Code and
  opencode locations
- **AND** `/mip:ship` SHALL invoke it in both agents, because opencode derives a
  command's name by stripping the directory prefix and the `.md` suffix from its
  path and matches the text up to the first whitespace after the slash

#### Scenario: Vibe skill naming constraint
- **WHEN** a command is rendered as a Vibe skill
- **THEN** the colon in the attribute name SHALL be replaced with a hyphen, so
  `mip:ship` becomes the skill `mip-ship` invoked as `/mip-ship`
- **AND** the name SHALL match Vibe's skill name pattern `^[a-z0-9]+(-[a-z0-9]+)*$`

#### Scenario: Frontmatter one agent does not know
- **WHEN** a command carries frontmatter an agent has no key for, such as
  `argument-hint`
- **THEN** that key SHALL be ignored rather than rejected
- **AND** the command SHALL still load

#### Scenario: Arguments and interpolation
- **WHEN** a command uses `$ARGUMENTS`, a positional `$1`, a shell injection or
  an `@file` reference
- **THEN** it SHALL behave equivalently in Claude Code and opencode, because both
  implement all four
- **AND** in Vibe, `$ARGUMENTS` SHALL be replaced with prose explaining that the
  user's arguments arrive as the message text after the skill body, because Vibe
  appends the skill body to the user message and keeps the typed arguments as the
  message text

### Requirement: Global Context Is Defined Once
The global context SHALL be defined once and SHALL reach every agent: at
`~/.claude/CLAUDE.md` for Claude Code, `~/.config/opencode/AGENTS.md` for
opencode, `~/.codex/AGENTS.md` for codex, and `~/.vibe/AGENTS.md` for Vibe.

#### Scenario: Starting a session in any repository
- **WHEN** any agent starts in any directory on this machine
- **THEN** the same global context SHALL be present in its context
- **AND** no agent's context file SHALL be maintained by hand

#### Scenario: Relying on a fallback is not sufficient
- **WHEN** opencode 2 is in use
- **THEN** the context SHALL be written to `AGENTS.md` explicitly
- **AND** the configuration SHALL NOT rely on a `~/.claude/CLAUDE.md` fallback,
  because opencode 2 reads only `AGENTS.md` and the fallback that existed in
  opencode 1 is gone

#### Scenario: The commit attribution rule covers all agents
- **WHEN** the global context is rendered for any agent
- **THEN** the Git-Commit rule SHALL prohibit attribution trailers from any AI
  tool, not only Claude, so the rule text SHALL name the prohibition generally
  rather than naming specific tools

### Requirement: Writing Rules Reach Both Agents
The writing rules SHALL be defined once and SHALL reach every agent. The
mechanism differs by agent and the difference SHALL be recorded, because one
agent receives them as separate documents and the others do not.

#### Scenario: Rules in Claude Code
- **WHEN** Claude Code starts
- **THEN** each rule SHALL be a separate document under `~/.claude/rules/`
- **AND** each SHALL be loaded as memory without the user asking

#### Scenario: Rules in opencode
- **WHEN** opencode, codex, or Vibe starts
- **THEN** the rules SHALL be present in that agent's AGENTS.md, each under its
  own heading
- **AND** they SHALL be inlined rather than offered as paths the agent may read

#### Scenario: Why the rules are not a directory in opencode
- **WHEN** a mechanism for separate rule documents in opencode is looked for
- **THEN** none SHALL be used, because `instructions` is declared in opencode's
  config schema with no consumer and `references` renders a catalogue of paths
  rather than inlined text
- **AND** this SHALL be revisited if opencode gains a rules directory or makes
  `instructions` load

### Requirement: Skills Are Shared Through The Filesystem
The skills SHALL be installed once, under `~/.claude/skills/`, and SHALL also be
placed under `~/.vibe/skills/` for Vibe. They SHALL NOT be declared a second time
for opencode, which reads the `.claude` directory itself.

#### Scenario: A skill is installed
- **WHEN** a skill is added to `programs.claude-code.skills`
- **THEN** it SHALL be available in Claude Code
- **AND** it SHALL be available in opencode without any opencode-side
  declaration, because opencode scans each `.claude` root's `skills` directory
  for `SKILL.md`
- **AND** it SHALL be available in Vibe under `~/.vibe/skills/<name>/SKILL.md`

#### Scenario: Skills are not declared twice
- **WHEN** the configuration is evaluated
- **THEN** `programs.opencode.skills` SHALL be unset
- **AND** no second copy of a skill SHALL be written under
  `~/.config/opencode/skills/`

### Requirement: What Is Deliberately Not Shared
The configuration SHALL NOT attempt to share the parts that have no counterpart
in an agent, and the gaps SHALL be recorded so they are not mistaken for
oversights.

#### Scenario: The prose-lint hook
- **WHEN** the configuration is evaluated
- **THEN** the `prose-lint` check SHALL run as a Claude Code `PostToolUse` hook
  and as a Vibe `post_tool` hook in `~/.vibe/hooks.toml` matching
  `file_system.write_file` and `file_system.edit`
- **AND** opencode SHALL have no equivalent until a plugin on
  `tool.execute.after` is written
- **AND** the typography rules SHALL therefore be enforced in Claude Code and
  Vibe, and advisory in opencode and codex

#### Scenario: Agent settings with no counterpart
- **WHEN** settings such as the status line are considered for sharing
- **THEN** they SHALL remain Claude Code settings, because the other agents have
  no matching key

#### Scenario: Commit signature settings
- **WHEN** commit attribution is configured
- **THEN** Claude Code SHALL set `includeCoAuthoredBy = false`
- **AND** Vibe SHALL set `include_commit_signature = false` in
  `~/.vibe/config.toml`
- **AND** opencode and codex SHALL have no equivalent key, so the AGENTS.md
  commit rule SHALL be the enforcement mechanism for them

## ADDED Requirements

### Requirement: Vibe config.toml Is Owned By Nix
The file `~/.vibe/config.toml` SHALL be written by home-manager from the Nix
configuration, not maintained by Vibe at runtime.

#### Scenario: Configuration is rebuilt
- **WHEN** home-manager activates
- **THEN** `~/.vibe/config.toml` SHALL contain `include_commit_signature = false`
- **AND** it SHALL contain the full tool allowlists and permissions declared in
  Nix
- **AND** any runtime edits made through `/config` SHALL be overwritten on the
  next activation

### Requirement: Vibe Prose-Lint Hook Parses The Hook Payload
The Vibe prose-lint hook SHALL read the JSON payload from stdin, extract the
written file path from `tool_input`, and pass it to `prose-lint`.

#### Scenario: A file is written or edited
- **WHEN** Vibe's `file_system.write_file` or `file_system.edit` tool completes
- **THEN** the hook SHALL receive the post_tool JSON on stdin
- **AND** the wrapper SHALL extract `tool_input.path` or `tool_input.file_path`
- **AND** it SHALL run `prose-lint` on that path
- **AND** a non-zero exit from prose-lint SHALL be reported to the model
