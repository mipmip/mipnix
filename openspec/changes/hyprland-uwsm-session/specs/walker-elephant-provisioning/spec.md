# Spec Delta

## ADDED Requirements

### Requirement: walker-via-home-manager-systemd-unit

Walker SHALL be installed via the official home-manager `services.walker` module (for the package and config) and started by that module's systemd user unit.

#### Scenario: walker module enabled with systemd trigger

- **WHEN** the home configuration is built and activated
- **THEN** `services.walker` SHALL be enabled with `systemd.enable = true`, so its user service starts with `graphical-session.target`

#### Scenario: walker not started from autostart

- **WHEN** the Hyprland session starts
- **THEN** `autostart.conf` SHALL NOT contain `exec-once = walker --gapplication-service`, and exactly one Walker service process SHALL run

## REMOVED Requirements

### Requirement: walker-via-home-manager-module
**Reason**: The Hyprland session now activates `graphical-session.target`, so the systemd trigger it disabled works.
**Migration**: Replaced by `walker-via-home-manager-systemd-unit`; remove `exec-once = walker --gapplication-service` from `autostart.conf`.
