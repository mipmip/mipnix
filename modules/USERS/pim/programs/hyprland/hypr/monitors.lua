-- Monitors are matched by their EDID description (make + model + serial),
-- which is stable per physical unit, unlike connector names (DP-2/DP-3/
-- HDMI-A-1) that vary by port and by machine. One file works everywhere.
--
-- To add a monitor: connect it, run `hyprctl monitors all | grep description`,
-- and copy the string after "description:" into a `desc:` output below.

-- Fallback: any monitor not listed below gets its preferred mode
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- peterspav laptop (native 16:9 1080p panel)
hl.monitor({
    output = "desc:Najing CEC Panda FPD Technology CO. ltd 0x0040",
    mode = "1920x1080@60",
    position = "auto",
    scale = 1.33333,
})

-- Dell XPS 13 (delliebellie) sits to the LEFT of the external monitor.
-- 1920x1200 @ scale 1.5 = logical width 1280, so at x=-1280 its right edge
-- meets the external monitor's left edge at x=0.
hl.monitor({
    output = "desc:LG Display 0x06CE",
    mode = "preferred",
    position = "-1280x0",
    scale = 1.5,
})

-- LG UltraFine (home), pinned at origin; the delliebellie panel sits to its left.
hl.monitor({
    output = "desc:LG Electronics LG ULTRAFINE 505NTQDDM164",
    mode = "3840x2160@60",
    position = "0x0",
    scale = 1.5,
})

-- Philips (work), pinned at origin; the delliebellie panel sits to its left.
-- 3840x2160 @ scale 1.5 = logical width 2560 (same as the LG), so the delliebellie
-- panel at x=-1280 lands directly to the left of either external.
hl.monitor({
    output = "desc:Philips Consumer Electronics Company 27E1N1800A UK02524050499",
    mode = "3840x2160@60",
    position = "0x0",
    scale = 1.5,
})
