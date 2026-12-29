## 1. Shared wrapper package

- [x] 1.1 Move the `hip-tmux-switch` body from `modules/USERS/pim/programs/hip/default.nix` to `packages/tmux-switch/hip-tmux-switch.sh` and expose `packages.hip-tmux-switch` in `flake.nix` `perSystem`; verify with `nix build .#hip-tmux-switch`
- [x] 1.2 Point `pim-hip`'s multiplex `switch_command` at `inputs.self.packages.<system>.hip-tmux-switch`; verify the rendered `~/.config/hip/config.yaml` differs only in the store path and `hip config check` passes

## 2. drs-switch resolver

- [x] 2.1 Write `packages/tmux-switch/drs-switch.sh`: exact path lookup over `list-panes -a` (current and start path), then hip pattern `$HOME/<short>.<owner>/<repo>`, else `dirtyrepos`, delegating creation to `$HIP_TMUX_SWITCH`; verify with `bash -n`
- [x] 2.2 Expose `packages.drs-switch` with `HIP_TMUX_SWITCH` set to the store path of `hip-tmux-switch`; verify with `nix build .#drs-switch`
- [x] 2.3 Replace the `drs-switch` `let` binding in `modules/USERS/pim/programs/tmux/default.nix` with the package; verify `pim@delliebellie` evaluates and `drs-switch` resolves to the new store path

## 3. Tests

- [x] 3.1 Add `packages/tmux-switch/test.sh` with a stub `tmux` and stub `hip-tmux-switch` that log their calls, covering: exact match on current path, match on start path, parent and nested dir not matching, `~/gh.mipmip/ook` routed to `gh->mipmip`, `~/cb.DAWO/x` routed to `cb->DAWO`, `~/mipnix` and nested repos routed to `dirtyrepos`, empty argument exits 0
- [x] 3.2 Add `checks.tmux-switch` to `flake.nix` running the test script; verify with `nix build .#checks.x86_64-linux.tmux-switch`

## 4. Live verification

- [x] 4.1 Run `rme up_home`, open a repo with `prefix + G`, then pick the same repo with `prefix + R`; verify the client lands on the hip window and no `dirtyrepos` window is created
- [x] 4.2 Pick a dirty repo under `~/gh.*` that is not open with `prefix + R`; verify it opens in `<short>-><owner>` with the three-pane layout
- [x] 4.3 Pick `~/mipnix` with `prefix + R` while no pane is on it; verify a three-pane window in `dirtyrepos`

## Workflow follow-up

- Archive the change and sync the `drs-tmux-switcher` spec delta
