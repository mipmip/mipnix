# Spec Delta

## ADDED Requirements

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
