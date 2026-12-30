# hyprland-session-systemd Specification

## Purpose

Makes the Hyprland session a proper systemd graphical session, so user units bound to
`graphical-session.target` start with it, stop with it and see its environment.

## Requirements

### Requirement: Hyprland session activates graphical-session.target
Logging in to the default Hyprland session SHALL activate `graphical-session.target` in the
user's systemd instance for as long as the session runs, and SHALL deactivate it when the
session ends.

#### Scenario: Target active after login
- **WHEN** the user logs in to the default Hyprland session from GDM
- **THEN** `systemctl --user is-active graphical-session.target` SHALL report `active`

#### Scenario: Target stops on logout
- **WHEN** the user exits Hyprland
- **THEN** `graphical-session.target` SHALL become inactive

### Requirement: Desktop portal follows the colour scheme
`xdg-desktop-portal.service` SHALL start in the Hyprland session without manual action and
SHALL answer `org.freedesktop.appearance color-scheme` from the GNOME `color-scheme` setting.

#### Scenario: Portal running after login
- **WHEN** the session has started
- **THEN** `xdg-desktop-portal.service` SHALL be active

#### Scenario: Dark mode reaches apps
- **WHEN** the user switches to dark mode with the dark-mode keybinding
- **THEN** the portal SHALL report `color-scheme` 1 and running GTK 4 apps and Firefox SHALL switch to dark

### Requirement: Units see the session environment
User units started by the session SHALL see `WAYLAND_DISPLAY`, `XDG_CURRENT_DESKTOP` and the
session variables currently set in `envs.lua` (cursor theme and size, `SSH_AUTH_SOCK`,
`HYPRSHOT_DIR`).

#### Scenario: Environment in systemd
- **WHEN** the session has started
- **THEN** `systemctl --user show-environment` SHALL contain `WAYLAND_DISPLAY`, `XDG_CURRENT_DESKTOP=Hyprland` and `SSH_AUTH_SOCK`

### Requirement: Idle daemon runs exactly once
hypridle SHALL be started by its systemd user unit and SHALL NOT also be started from
Hyprland autostart.

#### Scenario: Single hypridle process
- **WHEN** the session has started
- **THEN** `hypridle.service` SHALL be active and exactly one `hypridle` process SHALL run

### Requirement: Plain Hyprland session remains as fallback
GDM SHALL keep offering the non-UWSM Hyprland session, so a broken UWSM start does not lock
the user out of a desktop.

#### Scenario: Fallback selectable
- **WHEN** the user opens the session menu in GDM
- **THEN** both the UWSM-managed and the plain Hyprland session SHALL be listed
