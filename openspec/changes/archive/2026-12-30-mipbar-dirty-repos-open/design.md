# Design

## Context

`drs-switch <dir>` finds a window already open on a repo, or creates one through `hip-tmux-switch`, and ends with `tmux switch-client`. It was written for the popup inside tmux. Four facts, checked on delliebellie, keep mipbar from calling it directly:

- `TMUX_TMPDIR` is set by `hm-session-vars.sh` in shells, not in the environment of Hyprland or mipbar. The server socket is in `/run/user/1001/tmux-1001/`. Called from mipbar, tmux looks in `/tmp`, finds no server and would start a second one.
- `tmux switch-client` without an attached client fails with "no current client".
- mipbar has its own `LD_LIBRARY_PATH` and `GI_TYPELIB_PATH`. A tmux server started by mipbar would hand these to every shell in it.
- Ghostty runs with `gtk-single-instance = detect`, so several windows can share one PID.

## Goals / Non-Goals

**Goals:**

- One click from the popover to the repo, whatever state tmux is in.
- The same session and window as the drs popup.

**Non-Goals:**

- Starting the standard smug sessions on a cold start.
- Switching clients that are not in a window of this Hyprland session, such as SSH clients.
- Support for terminals other than Ghostty when a new window is needed.

## Decisions

### A `drs-open` script, not logic in the widget

```
drs-open <dir>
   |
   |- local client ----> drs-switch (that client) --> focus its window
   |
   '- no local client -> hypr-exec ghostty -e ... drs-open --attach <dir>
                                                      |
                                      drs-switch (target only) --> tmux attach
```

The widget only runs `drs-open <path>`. The script is tested with stubs in `packages/tmux-switch/test.sh`, like the two existing ones, and also works from a shell or a hotkey.

Alternative: do it in TypeScript in the widget. Rejected, because process and tmux handling is easier to write and test in shell.

### Setting the socket directory

`drs-open` sets `TMUX_TMPDIR` to `${XDG_RUNTIME_DIR:-/run/user/$(id -u)}` when it is not set, the same expression home-manager uses.

Alternative: export the variable for the whole Hyprland session. Rejected here: it only takes effect after a new login and touches more than this feature. The open change `hyprland-uwsm-session` is a better place for that.

### Finding the local client

`drs-open` goes through `tmux list-clients` from most to least recently active. For each client it walks up the parent processes until it reaches a PID that `hyprctl clients -j` lists. The first client with such a PID is the local one. SSH clients never reach a Hyprland window, so they drop out.

If several windows have that PID, the one whose title equals the client's expanded `set-titles-string` is used. The title is read before switching, because the switch changes it. If none matches, the first window with that PID is used.

### Focusing

The window is focused by address with the Lua dispatchers. If it is on a special workspace (minimized), it is first moved to the current workspace, as the All Windows picker does. Otherwise its workspace is focused first and then the window.

### No local client: do the work inside the new terminal

Ghostty is started through `hypr-exec`, so it is not a child of mipbar and does not get its environment. Inside Ghostty a login shell runs `drs-open --attach <dir>`, so a new tmux server gets the same environment as one started by hand. The directory is quoted with `printf %q`, because `hypr-exec` passes its command through a shell.

`--attach` asks `drs-switch` for the target and runs `tmux attach-session -t <target>`. Both target forms, `@7` and `=gh->mipmip:ook`, were checked to attach to the right window.

### Passing the client through

Two environment variables, read by `drs-switch` and `hip-tmux-switch` at the point where they now call `switch-client`:

| Variable             | Effect                                          |
| -------------------- | ----------------------------------------------- |
| `TMUX_SWITCH_CLIENT` | adds `-c <client>` to `switch-client`           |
| `TMUX_SWITCH_PRINT`  | prints the target instead of switching          |

Variables pass from `drs-switch` to `hip-tmux-switch` unchanged and leave the positional arguments, which the hip config uses, alone.

### Errors

The click has no terminal to print to, so `drs-open` reports a missing directory or a failed tmux command with `notify-send` and exits non-zero. A directory that no longer exists stops the script before tmux is called.

## Risks / Trade-offs

- [After a cold start `t` attaches to the repo session and does not start `lobby` and `nixos`] -> accepted by Pim; they can be started with `smug start`.
- [An SSH client attached to the same session follows when the window changes] -> tmux shares the current window within a session; the client itself is not moved to another session.
- [Two Ghostty windows with the same title and PID] -> the first one gets focus; both show the same tmux window at that moment.
