local vars = require("vars")

hl.on("hyprland.start", function()
    hl.exec_cmd("mipbar")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    hl.exec_cmd(vars.terminal)

    hl.exec_cmd("elephant")
    hl.exec_cmd("hypr-longpress")

    -- Polkit authentication agent. Required for polkit-mediated auth prompts to
    -- appear in this session (e.g. Bitwarden's "Unlock with system authentication").
    -- Run the binary DIRECTLY (via a PATH wrapper from the hyprland HM module) so it
    -- inherits the Hyprland session environment. NOTE: starting it via its systemd
    -- user unit instead makes the Qt6 agent crash (SIGABRT): the unit's restricted
    -- environment lacks the session's Qt/Wayland integration.
    hl.exec_cmd("hyprpolkitagent-start")

    -- Keep external workspaces (1-7) on whatever external monitor is connected,
    -- regardless of its connector name (DP-2/DP-3 vary by location). This runtime
    -- listener OWNS the workspace->monitor binding; the declarative monitors.lua
    -- owns monitor GEOMETRY, and workspaces.lua may still carry stale port names.
    -- The listener re-applies the correct binding on every monitor add/remove.
    hl.exec_cmd("~/.config/hypr/scripts/workspace-monitor-rehome")

    hl.exec_cmd("swaync")

    -- Initialize wallpaper symlink based on current theme before starting wpaperd
    hl.exec_cmd("~/.config/hypr/scripts/theme-wallpaper init; wpaperd -d")
end)
