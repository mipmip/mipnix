# drs-tmux-switcher Specification

## Purpose
Switching to a dirty repository from tmux: a `prefix + R` popup running `drs --multiplex` that
reuses a window already open on the repo, or opens it in the session the hip switcher would use.

## Requirements

### Requirement: tmux keybinding launches the drs multiplex popup
The tmux configuration SHALL bind `prefix + R` to open a popup running `drs --multiplex`.

#### Scenario: Open the popup
- **WHEN** the user presses `prefix + R` in tmux
- **THEN** tmux SHALL open a `-E` popup running `drs --multiplex`

#### Scenario: Popup closes on quit
- **WHEN** `drs` exits (after a selection or cancel)
- **THEN** the popup SHALL close automatically

### Requirement: drs switch_command routes selection into the dirtyrepos session
The drs `config.yml` SHALL set `switch_command` to invoke the `drs-switch` wrapper with the
selected repo's working directory.

#### Scenario: Enter runs the switch command
- **WHEN** the user presses Enter on a repo in `drs --multiplex`
- **THEN** drs SHALL run `switch_command` with the selected repo's working directory and then quit

### Requirement: drs-switch creates or selects a dirtyrepos session
When no open window matches and the repo directory does not have the form
`$HOME/<short>.<owner>/<repo>`, the `drs-switch` wrapper SHALL use a tmux session named
`dirtyrepos`, creating it only if absent.

#### Scenario: Session does not exist
- **WHEN** `drs-switch` runs for a non-convention path such as `~/mipnix` and no `dirtyrepos` session exists
- **THEN** it SHALL create a new detached session named `dirtyrepos` with a first window for the selected repo

#### Scenario: Session already exists
- **WHEN** `drs-switch` runs for a non-convention path and a `dirtyrepos` session already exists
- **THEN** it SHALL NOT create a second session

#### Scenario: Nested repo
- **WHEN** the selected repo lies deeper than `$HOME/<short>.<owner>/<repo>`, such as `~/gh.ekstranix/a/themes/b`
- **THEN** `drs-switch` SHALL use the `dirtyrepos` session

### Requirement: drs-switch creates or selects a per-repo window
In the `dirtyrepos` session, the `drs-switch` wrapper SHALL ensure a window named after the
sanitised basename of the selected repo's directory exists, creating it only if absent, and
SHALL start the window in the repo's directory.

#### Scenario: Window does not exist
- **WHEN** the `dirtyrepos` session has no window matching the sanitised repo basename
- **THEN** `drs-switch` SHALL create a new window named after the sanitised basename, started in the repo directory

#### Scenario: Window already exists
- **WHEN** the `dirtyrepos` session already has a window matching the sanitised repo basename
- **THEN** `drs-switch` SHALL reuse that window and SHALL NOT create a duplicate

#### Scenario: Focus the target window
- **WHEN** the session and window are ensured
- **THEN** `drs-switch` SHALL switch the client to that window in `dirtyrepos`

### Requirement: Basename collisions do not error
When two repos that are not open share the same directory basename and fall into the same
session, `drs-switch` SHALL route them to the same window without error; disambiguation is
out of scope.

#### Scenario: Two repos share a basename
- **WHEN** two dirty repos in the `dirtyrepos` session have the same directory basename
- **THEN** `drs-switch` SHALL reuse a single window for both and SHALL NOT error

### Requirement: drs-switch reuses a window already open on the repo
Before creating anything, `drs-switch` SHALL look in every tmux session for a window with a
pane whose current or starting directory equals the selected repo's directory. If one is
found, it SHALL switch the client to that window and SHALL NOT create a session, window or
pane.

#### Scenario: Repo already open through hip
- **WHEN** the user picks a repo in `drs --multiplex` that hip already opened in `gh->mipmip:hip`
- **THEN** `drs-switch` SHALL switch the client to that window
- **AND** SHALL NOT create a window in `dirtyrepos`

#### Scenario: Repo open in an unrelated session
- **WHEN** a pane in any session (for example `doen`) has the repo directory as its current directory
- **THEN** `drs-switch` SHALL switch the client to that pane's window

#### Scenario: Pane has moved to a subdirectory
- **WHEN** the only pane started in the repo has since changed directory into a subdirectory
- **THEN** that pane's starting directory SHALL still match and its window SHALL be reused

#### Scenario: Only a parent or nested directory is open
- **WHEN** no pane's current or starting directory equals the repo directory exactly
- **THEN** `drs-switch` SHALL NOT treat a pane in a parent directory or a nested repo as a match

#### Scenario: Existing window layout untouched
- **WHEN** a matching window is reused
- **THEN** its panes SHALL be left exactly as they are

### Requirement: drs-switch follows the hip session convention
When no open window matches and the repo directory is `$HOME/<short>.<owner>/<repo>`,
`drs-switch` SHALL place the repo in session `<short>-><owner>` and window `<repo>`, the
same names the hip switcher uses outside a collection, creating whichever does not exist.

#### Scenario: Repo of an org with an open hip session
- **WHEN** the user picks `~/gh.mipmip/ook` and session `gh->mipmip` exists without an `ook` window
- **THEN** `drs-switch` SHALL create window `ook` in `gh->mipmip` and switch to it

#### Scenario: Repo of an org without a session
- **WHEN** the user picks `~/gh.nivis-project/foo` and no session `gh->nivis-project` exists
- **THEN** `drs-switch` SHALL create session `gh->nivis-project` with window `foo` and switch to it

#### Scenario: Window name already present but on another path
- **WHEN** the target session already has a window named `<repo>` whose panes are not on the repo directory
- **THEN** `drs-switch` SHALL switch to that window and SHALL NOT create a duplicate

### Requirement: Windows created by drs-switch use the three-pane layout
Every window `drs-switch` creates, in a hip-convention session or in `dirtyrepos`, SHALL be
arranged like the hip switcher's windows: a left pane of 50% width and a right half split
into equal top and bottom panes, all three plain shells starting in the repo directory, with
the left pane active.

#### Scenario: New window in a hip-convention session
- **WHEN** `drs-switch` creates window `ook` in `gh->mipmip`
- **THEN** the window SHALL have three panes in the hip layout, all in `~/gh.mipmip/ook`

#### Scenario: New window in dirtyrepos
- **WHEN** `drs-switch` creates a window for `~/mipnix` in `dirtyrepos`
- **THEN** the window SHALL have three panes in the hip layout, all in `~/mipnix`

### Requirement: drs-switch window and session names are target-safe
`drs-switch` SHALL replace `.` and `:` in session and window names with `-`, the same way the
hip switcher does, so names cannot break tmux's `session:window.pane` target syntax.

#### Scenario: Repo basename with a dot
- **WHEN** the user picks a repo directory named `mip.rs` that is not open yet
- **THEN** the created window SHALL be named `mip-rs` and the switch SHALL succeed

### Requirement: Callers can choose the client or ask for the target
`drs-switch` and `hip-tmux-switch` SHALL switch the client named in `TMUX_SWITCH_CLIENT` when
it is set. When `TMUX_SWITCH_PRINT` is set, they SHALL print the tmux target of the window and
SHALL NOT switch any client; a missing session or window SHALL still be created. Without these
variables their behaviour SHALL be unchanged.

#### Scenario: Named client
- **WHEN** `drs-switch` runs with `TMUX_SWITCH_CLIENT=/dev/pts/3`
- **THEN** it SHALL switch client `/dev/pts/3` and no other client

#### Scenario: Print the target of an open window
- **WHEN** `drs-switch` runs with `TMUX_SWITCH_PRINT=1` for a repo open in window `@7`
- **THEN** it SHALL print `@7` as its only output and SHALL NOT switch a client

#### Scenario: Print the target of a new window
- **WHEN** `drs-switch` runs with `TMUX_SWITCH_PRINT=1` for `~/gh.mipmip/ook`, which is not open
- **THEN** window `ook` SHALL be created in `gh->mipmip` with the three-pane layout
- **AND** it SHALL print `=gh->mipmip:ook` as its only output

#### Scenario: Popup unchanged
- **WHEN** the user picks a repo through `prefix + R`
- **THEN** `drs-switch` SHALL switch the client that opened the popup, as before
