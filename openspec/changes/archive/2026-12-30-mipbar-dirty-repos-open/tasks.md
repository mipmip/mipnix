# Tasks

## 1. Prerequisite

- [x] 1.1 User: finish checks 4.2 and 4.3 of `mipbar-dirty-repos`; archive that change before archiving this one

## 2. Switch scripts

- [x] 2.1 Support `TMUX_SWITCH_CLIENT` and `TMUX_SWITCH_PRINT` in `hip-tmux-switch.sh` and `drs-switch.sh`
- [x] 2.2 Extend `packages/tmux-switch/test.sh`: named client, printed target for an open and a new window, unchanged default

## 3. drs-open

- [x] 3.1 Write `packages/tmux-switch/drs-open.sh`: socket directory, directory check, local client lookup, switch and focus
- [x] 3.2 Add the path without a local client: Ghostty through `hypr-exec` with a login shell, and `--attach`
- [x] 3.3 Add tests with stubbed `tmux`, `ps`, `hyprctl`, `hypr-exec` and `notify-send`: local client, two clients, shared PID, special workspace, SSH client only, no server, missing directory, path with a space
- [x] 3.4 Add the `drs-open` package in `flake.nix`, install it in the tmux module, run `checks.tmux-switch`
- [x] 3.5 Check cold start and attach on an isolated tmux server with its own `TMUX_TMPDIR`

## 4. mipbar

- [x] 4.1 Turn the rows in `DirtyRepos.tsx` into buttons that run `drs-open` and close the popover
- [x] 4.2 Style the rows like the All Windows rows and run the mipbar checks

## 5. Rollout

- [x] 5.1 `home-manager switch` and restart mipbar
- [x] 5.2 User: click a repo with tmux open on another workspace; the terminal gets focus on the right window
- [x] 5.3 User: detach tmux and click a repo; a Ghostty window opens on it
- [x] 5.4 User: `prefix + R` still switches as before
