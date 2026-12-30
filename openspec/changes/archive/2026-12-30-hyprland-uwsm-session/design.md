# Design

## Context

GDM starts the plain `hyprland` session. Nothing in it activates `graphical-session.target`,
so units bound to it fail (`xdg-desktop-portal`, which is `Requisite=` since 26.11) or never
start (hypridle, walker). Those were moved to `exec-once` in `autostart.conf`. Hyprland's
`env =` lines in `envs.conf` reach Hyprland's children but not systemd user units. See
proposal.md (Why).

With `programs.hyprland.withUWSM = true`, NixOS registers an extra GDM session
`hyprland-uwsm` next to the existing `hyprland` one (checked by evaluating delliebellie with
the option set).

## Goals / Non-Goals

**Goals:**
- `graphical-session.target` active for the life of the Hyprland session.
- hypridle and walker each started once, by their own units.

**Non-Goals:**
- Moving the polkit agent to its unit. Its spec requires `exec-once` because the unit
  crashed; retrying that is a separate change once this one runs.
- Wrapping every `exec-once` in `uwsm app --`. The other autostart entries keep working as
  children of Hyprland.
- Elephant: it stays on `exec-once`; the walker unit only needs it running.

## Decisions

### UWSM instead of a hand-made session target

UWSM is the launcher the NixOS option text recommends. It imports the environment, binds
`graphical-session.target` and `wayland-session@Hyprland.target`, and stops them when
Hyprland exits.

Alternative: a home-made `hyprland-session.target` with `BindsTo=graphical-session.target`,
started from `exec-once` after `dbus-update-activation-environment --systemd`, as the
home-manager Hyprland module does. Rejected: this repo does not use that module (the config
is linked from `hypr/`), so it would be one more custom piece, and stopping the target on
exit would also be hand-made.

### Default session switches, plain session stays

`services.displayManager.defaultSession = "hyprland-uwsm"`. The plain `hyprland` session
stays in GDM's menu as a fallback when the UWSM start breaks.

### Environment moves to UWSM env files

UWSM sources `~/.config/uwsm/env` (every compositor) and `~/.config/uwsm/env-hyprland`
(Hyprland only) as shell, before starting the compositor, and exports the result to
systemd. Placement:

| Variable          | File            |
|-------------------|-----------------|
| `SSH_AUTH_SOCK`   | `env`           |
| `HYPRSHOT_DIR`    | `env`           |
| `HYPRCURSOR_THEME`| `env-hyprland`  |
| `HYPRCURSOR_SIZE` | `env-hyprland`  |

Both files are written by home-manager. `envs.conf` keeps the same lines, so the plain
fallback session still sets them.

### dbus-broker replaces dbus-daemon

The UWSM module sets `services.dbus.implementation = "broker"`, which is also the NixOS
default since 26.05. `desktop-system-services` overrode it to `"dbus"` because on 26.05
the portal refused Slack's ScreenCast with `Unable to open /proc/<pid>/root` under
dbus-broker. The override is removed so the session follows both UWSM and the NixOS
default; screen sharing is tested live.

Alternative: keep `"dbus"` with `lib.mkForce`. Rejected as the first choice because it
leaves both defaults; kept as the fallback if screen sharing breaks again.

### hypridle and walker back to units

- hypridle: drop `exec-once = hypridle`. The package's unit is already linked into
  `graphical-session.target.wants`, so it starts once the target is active.
- walker: `services.walker.systemd.enable = true`; drop `exec-once = walker
  --gapplication-service`.

## Risks / Trade-offs

- [UWSM start fails and the default session gives no desktop] → The plain `hyprland`
  session stays selectable in GDM.
- [In the plain fallback session hypridle and walker no longer start] → Accepted: the
  fallback is for recovery, and `hypridle` can be started by hand there.
- [A variable missing from systemd breaks a unit] → The spec checks
  `systemctl --user show-environment` after login.
- [hypridle unit also starts in a GNOME session on the same host] → It already does today
  (its unit is in the wants of `graphical-session.target`); unchanged by this change.

- [Slack screen sharing breaks again under dbus-broker] → Restore
  `services.dbus.implementation = lib.mkForce "dbus"` and record it here.

## Migration Plan

1. `rme up_machine` and `rme up_home` on delliebellie.
2. Reboot (the D-Bus implementation only changes at boot), choose "Hyprland (UWSM)" if GDM does not preselect it, log in.
3. Check the spec scenarios. On failure: log in with the plain `hyprland` session and revert.
