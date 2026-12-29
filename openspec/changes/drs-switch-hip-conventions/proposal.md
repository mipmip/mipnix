# Proposal

## Why

The dirty-repo switcher (`prefix + R`) and the hip switcher (`prefix + G`) open the same
repositories in different places. hip puts a repo in session `<short>-><owner>` with a
three-pane window; drs puts it in session `dirtyrepos` with a single pane. The same repo
then ends up open twice, with two layouts, depending on which popup was used.

## What Changes

- `drs-switch` first looks for an existing tmux window, in any session, that already has a
  pane on the selected repo's directory, and switches to it without creating anything.
- When no such window exists and the path matches the hip clone pattern
  `~/<short>.<owner>/<repo>`, `drs-switch` opens it the way hip does: session
  `<short>-><owner>`, window `<repo>`, three-pane layout.
- Paths that do not match the pattern (`~/mipnix`, `~/secondbrain`, nested repos) keep
  going to session `dirtyrepos`, but now also get the three-pane layout.
- `drs-switch` delegates session/window creation, layout and name sanitising to the
  `hip-tmux-switch` wrapper, so both switchers share one implementation.
- **BREAKING** (behavioural): window names in `dirtyrepos` are sanitised like hip's
  (`.` and `:` become `-`), so a repo `mip.rs` gets window `mip-rs`. Existing windows
  are still found by path, so nothing is duplicated.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `drs-tmux-switcher`: session and window selection change from "always `dirtyrepos`,
  window per basename" to "existing window by path, else hip convention, else
  `dirtyrepos`", and created windows get the three-pane layout.

## Impact

- `modules/USERS/pim/programs/tmux/default.nix`: `drs-switch` rewritten.
- `modules/USERS/pim/programs/hip/default.nix`: `hip-tmux-switch` moves out of the hip
  module's `let` so the tmux module can reference it by store path. Its behaviour and the
  `hip-tmux-switcher` spec do not change.
- `modules/USERS/pim/programs/dirty-repo-scanner/config.yml`: `switch_command` unchanged.
- The hip clone pattern (`clone_pattern_tpl`) becomes a convention that `drs-switch` parses;
  changing it later means updating both.
