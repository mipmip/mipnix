# Spec Delta

## REMOVED Requirements

### Requirement: popover lists the repos

**Reason**: it says that rows have no actions; clicking a row now opens the repo.
**Migration**: replaced by "popover lists the repos and opens them".

## ADDED Requirements

### Requirement: popover lists the repos and opens them

Clicking the icon SHALL open a popover that lists each dirty repository by its
directory name with its path below it, home abbreviated as `~`, sorted by
path. Each row SHALL be a button that opens the repository in tmux and closes
the popover.

#### Scenario: list

- **WHEN** the user clicks the icon
- **THEN** a popover SHALL list every dirty repository from the latest scan

#### Scenario: click a row

- **WHEN** the user clicks a row
- **THEN** mipbar SHALL run `drs-open` with the full path of that repository
- **AND** the popover SHALL close

### Requirement: open a repo in the local tmux client

When a tmux client runs in a window of the current Hyprland session,
`drs-open` SHALL switch that client to the window `drs-switch` chooses for the
repository, and SHALL focus the client's terminal window. With several local
clients it SHALL use the most recently active one.

#### Scenario: repo already open

- **WHEN** a local client is attached to `gh->mipmip` and the user clicks
  `~/mipnix`, which is open in session `nixos`
- **THEN** the client SHALL switch to that window in `nixos`
- **AND** no session, window or pane SHALL be created

#### Scenario: terminal on another workspace

- **WHEN** the terminal of the local client is on a workspace that is not
  visible
- **THEN** that workspace and the terminal window SHALL get focus

#### Scenario: terminal minimized

- **WHEN** the terminal of the local client is on a special workspace
- **THEN** the terminal window SHALL move to the current workspace and get
  focus

#### Scenario: several terminal windows

- **WHEN** two local clients run in different terminal windows
- **THEN** only the most recently active client SHALL switch, and its window
  SHALL get focus

### Requirement: open a terminal when there is no local client

When no tmux client runs in a window of the current Hyprland session,
`drs-open` SHALL open a new Ghostty window attached to the window `drs-switch`
chooses for the repository. It SHALL NOT start any other session.

#### Scenario: sessions without a client

- **WHEN** the tmux server runs without attached clients and the user clicks a
  repo
- **THEN** a Ghostty window SHALL open, attached to the window of that repo

#### Scenario: no tmux server

- **WHEN** no tmux server runs and the user clicks `~/gh.mipmip/ook`
- **THEN** a Ghostty window SHALL open, attached to window `ook` in a new
  session `gh->mipmip`
- **AND** `lobby` and `nixos` SHALL NOT be started

#### Scenario: only an SSH client

- **WHEN** the only attached client is connected over SSH
- **THEN** that client SHALL NOT be switched to another session
- **AND** a new Ghostty window SHALL open for the repo

### Requirement: use the existing tmux server

`drs-open` SHALL use the same tmux socket directory as the user's shells, also
when `TMUX_TMPDIR` is missing from its environment. A tmux server it causes to
start SHALL NOT inherit the environment of mipbar.

#### Scenario: started from mipbar

- **WHEN** mipbar runs `drs-open` without `TMUX_TMPDIR` while a tmux server
  runs in the runtime directory
- **THEN** `drs-open` SHALL use that server and SHALL NOT start a second one

#### Scenario: clean environment

- **WHEN** a click starts the tmux server
- **THEN** its environment SHALL NOT contain mipbar's own `LD_LIBRARY_PATH`

### Requirement: report a failed open

When a repository cannot be opened, `drs-open` SHALL show a desktop
notification with the reason and exit with an error.

#### Scenario: directory is gone

- **WHEN** the user clicks a repo whose directory no longer exists
- **THEN** a notification SHALL name the missing directory
- **AND** no session or window SHALL be created
