# Proposal

Bean: [mipnix-wzz0](../../../.beans/mipnix-wzz0--changing-from-dirtyrepo-list-should-switch-to-exis.md)

## Why

The dirty repo popover in mipbar shows which repos need attention, but the rows do nothing. To act on one you go to a terminal, open the drs popup and pick the same repo again. The drs popup already knows how to reach the right tmux window, so a click in mipbar should end up in the same place, also when no tmux client is open yet.

## What Changes

- Each row in the dirty repo popover becomes a button that opens the repo in tmux and closes the popover.
- With a local tmux client: the most recently active one switches to the repo's window, and its terminal window gets focus.
- Without a local tmux client: a new Ghostty window opens, attached to the repo's window. If no tmux server runs, only the session for that repo is created; `lobby` and `nixos` are not started.
- A new `drs-open` command does this work. It uses `drs-switch` to choose the session and window, so mipbar and `prefix + R` always agree.
- `drs-switch` and `hip-tmux-switch` can be told which client to switch, or to report the target without switching. Their default behaviour stays the same.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `mipbar-dirty-repos`: rows in the popover get an action; opening a repo in tmux is added.
- `drs-tmux-switcher`: the caller can name the client, or ask for the target only.

`mipbar-dirty-repos` is still an open change. It has to be archived before this one, because this change modifies one of its requirements.

## Impact

- `packages/tmux-switch/`: new `drs-open.sh`, small changes in `drs-switch.sh` and `hip-tmux-switch.sh`, more cases in `test.sh`.
- `flake.nix`: a `drs-open` package.
- `modules/USERS/pim/programs/tmux/default.nix`: install `drs-open`.
- `packages/mipbar/widget/DirtyRepos.tsx` and `style.scss`.
- Rollout: `home-manager switch` and a mipbar restart.
