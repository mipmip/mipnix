-- Workspaces 1-7 are NOT owned by this file. The connector names below vary
-- by location (DP-2/DP-3), so the runtime `workspace-monitor-rehome` listener
-- owns that binding; see the hyprland-monitor-topology spec.
for i = 1, 7 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-3", default = i == 1 })
end
for i = 8, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", default = i == 8 })
end
