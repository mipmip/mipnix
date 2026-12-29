## 1. Session

- [x] 1.1 Set `programs.hyprland.withUWSM = true` in `modules/programs/desktop/de/hyprland.nix`; verify delliebellie evaluates and its session names include `hyprland` and `hyprland-uwsm`
- [x] 1.2 Set `services.displayManager.defaultSession = "hyprland-uwsm"` in `modules/programs/desktop/system/services.nix`; verify by evaluating `services.displayManager.defaultSession` for delliebellie

- [x] 1.3 Remove the `services.dbus.implementation = "dbus"` override so dbus-broker (UWSM and NixOS default) is used; verify delliebellie builds

## 2. Environment

- [x] 2.1 Write `~/.config/uwsm/env` (`SSH_AUTH_SOCK`, `HYPRSHOT_DIR`) and `~/.config/uwsm/env-hyprland` (`HYPRCURSOR_THEME`, `HYPRCURSOR_SIZE`) from the Hyprland home-manager module; verify both files appear in the evaluated `home.file` set

## 3. Units instead of autostart

- [x] 3.1 Remove `exec-once = hypridle` from `hypr/autostart.conf`; verify with `grep`
- [x] 3.2 Set `services.walker.systemd.enable = true` and remove `exec-once = walker --gapplication-service`; verify the walker user unit is in the evaluated home configuration
- [x] 3.3 Update the comments in the Hyprland modules that say the session does not populate `graphical-session.target`; verify with `grep -rn "graphical-session" modules`

## 4. Live verification

- [ ] 4.1 Run `rme up_machine` and `rme up_home`, reboot, log in to the UWSM session; verify `systemctl --user is-active graphical-session.target xdg-desktop-portal hypridle` all report `active`
- [ ] 4.2 Verify `systemctl --user show-environment` contains `WAYLAND_DISPLAY`, `XDG_CURRENT_DESKTOP=Hyprland` and `SSH_AUTH_SOCK`
- [ ] 4.3 Verify exactly one `hypridle` and one walker service process run (`pgrep -c`), and that the launcher returns results
- [ ] 4.4 Toggle dark and light mode with the keybindings; verify Firefox and a GTK 4 app follow
- [ ] 4.5 Verify the idle lock still triggers and the plain `hyprland` session is still listed in GDM
- [ ] 4.6 Screen-share a window from Slack; verify it works under dbus-broker, else restore `lib.mkForce "dbus"`

## Workflow follow-up

- Archive the change and sync the spec deltas
- Separate change: retry the polkit agent as a systemd unit now that the session environment reaches systemd
