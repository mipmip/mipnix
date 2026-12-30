# Proposal

## Why

The Hyprland session never activates `graphical-session.target`. Since 26.11,
`xdg-desktop-portal.service` is `Requisite=graphical-session.target`, so the portal fails
to start and GTK 4 apps and Firefox never learn the dark/light colour scheme. Units such
as hypridle and walker were already moved to `exec-once` for the same reason. Each new
unit that hangs off `graphical-session.target` fails silently in this session.

## What Changes

- Hyprland is started through UWSM (`programs.hyprland.withUWSM`), the launcher NixOS
  recommends. UWSM imports the session environment into systemd and activates
  `graphical-session.target` for the life of the session.
- GDM's default session becomes the UWSM-managed Hyprland session.
- Session environment variables that units need move from `envs.conf` to UWSM's env
  files, so systemd user units see them as well.
- hypridle starts from its systemd user unit; `exec-once = hypridle` is removed so it
  never runs twice.
- Walker starts from its home-manager systemd user unit; `exec-once = walker
  --gapplication-service` is removed.
- The polkit agent stays on `exec-once`: its spec requires that, and moving it is a
  separate question.

## Capabilities

### New Capabilities

- `hyprland-session-systemd`: the Hyprland session is a systemd graphical session, so
  units bound to `graphical-session.target` (portal, idle daemon, launcher) start and stop
  with it and see the session environment.

### Modified Capabilities

- `walker-elephant-provisioning`: Walker is started by its systemd user unit instead of
  Hyprland autostart.

## Impact

- `modules/programs/desktop/de/hyprland.nix`: `withUWSM`.
- `modules/programs/desktop/system/services.nix`: GDM `defaultSession`.
- `modules/USERS/pim/programs/hyprland/`: `autostart.conf`, `envs.conf`, UWSM env files,
  `services.walker.systemd.enable`.
- Login flow on every host with the Hyprland desktop role; a broken session start means
  no desktop, so GDM's plain `hyprland` session stays available as a fallback.
