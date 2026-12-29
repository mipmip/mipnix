# Design

## Context

Two wrappers live in two home-manager modules:

- `hip-tmux-switch` is a `let` binding inside `pim-hip`
  (`modules/USERS/pim/programs/hip/default.nix`). It takes `<session> <repo> <target>`,
  sanitises `.`/`:` to `-`, creates session/window if absent, applies the three-pane layout
  only to a window it just created, and switches with `=$sess:$win`.
- `drs-switch` is a `let` binding inside the tmux module
  (`modules/USERS/pim/programs/tmux/default.nix`). It takes `<dir>`, always uses session
  `dirtyrepos`, keeps the raw basename and switches by window id to stay dot-safe.

drs passes only `%WORKING_DIRECTORY`; hip passes resolved names. See proposal.md (Why).

## Goals / Non-Goals

**Goals:**
- One implementation of session/window creation, layout and sanitising.
- `drs-switch` logic testable without a running tmux server.

**Non-Goals:**
- Collection awareness in drs. A repo opened from a hip collection is found by path; a repo
  not open yet goes to `<short>-><owner>`, never to `col-><name>`.
- Changing hip's own behaviour or the `hip-tmux-switcher` spec.
- Disambiguating repos that share a basename.

## Decisions

### `hip-tmux-switch` becomes a flake package

Move the wrapper body to `packages/tmux-switch/hip-tmux-switch.sh` and expose it as
`packages.hip-tmux-switch` in `perSystem`, the same pattern as `ssh-key-state`. `pim-hip`
references `inputs.self.packages.<system>.hip-tmux-switch` by store path, so its rendered
`switch_command` stays hermetic.

Alternative: install it in `home.packages` and call it by name from `drs-switch`. Rejected:
breaks the store-path hermeticity both wrappers rely on and couples them through PATH.

### `drs-switch` becomes a thin resolver in front of `hip-tmux-switch`

`packages/tmux-switch/drs-switch.sh`, exposed as `packages.drs-switch`, does three steps:

```
dir ──▶ 1. tmux list-panes -a -F '#{window_id} #{pane_current_path} #{pane_start_path}'
           exact match on dir? ──yes──▶ switch-client -t <window_id>; exit
        2. dir =~ ^$HOME/([^/.]+)\.([^/]+)/([^/]+)$ ?
           yes ──▶ hip-tmux-switch "<short>-><owner>" "<repo>" "<dir>"
        3. no  ──▶ hip-tmux-switch "dirtyrepos" "$(basename dir)" "<dir>"
```

The `hip-tmux-switch` store path is injected through an environment variable at build time
(`HIP_TMUX_SWITCH=...`), the same way `tmux-dirty-repos` receives `DRS`.

Step 1 compares both `pane_current_path` and `pane_start_path` (tmux 3.8 provides both):
the start path keeps a window found after the user `cd`s into a subdirectory; the current
path finds windows opened by hand. Matching is exact string equality after stripping a
trailing `/`, so a pane in a parent directory or in a nested repo never matches. The first
match in `list-panes -a` order wins.

Alternative: prefix match (pane inside the repo). Rejected: `~/gh.ekstranix/x` would match a
pane in the nested repo `~/gh.ekstranix/x/themes/y`, and vice versa for parent repos.

### Pattern accepts any `<short>.<owner>`

Step 2 accepts any first-level directory containing a `.`, not only `gh`. `~/cb.DAWO/...`
becomes session `cb->DAWO`, consistent if a codeberg provider is ever added to hip. Owner is
taken from the directory as-is; hip's `clone_pattern_tpl` already writes `OwnerLower`.

### Switching by `=$sess:$win` is safe after sanitising

The old window-id switch existed because `mip.rs` broke the target. `hip-tmux-switch`
sanitises before targeting, so the shared path no longer needs window ids. Step 1 still
switches by window id, since it never builds a name.

## Risks / Trade-offs

- [The clone pattern is duplicated: hip's template and drs's regex] → Both live in this repo;
  the test suite covers each path shape, so a change to `clone_pattern_tpl` that drs no
  longer understands fails the check.
- [Existing `dirtyrepos` windows with a dot in the name (`mip.rs`)] → Step 1 finds them by
  path before a sanitised duplicate could be created.
- [Step 1 may pick an unrelated window in a session like `doen`] → Intended: the spec says
  "reuse a window already open on the repo", wherever it is.
- [A `<repo>` window name taken by a different path in the target session] → Reused, as hip
  does today; rare, and the spec accepts it.

## Migration Plan

`rme up_home` applies it. No state migration: existing windows keep working through the path
lookup. Rollback is reverting the commit and running `up_home` again.

## Open Questions

(none)
