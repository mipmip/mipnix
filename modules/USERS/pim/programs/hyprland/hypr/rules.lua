-- SSH passphrase askpass (lxqt-openssh-askpass, fired by the mipbar SshKey
-- widget). It reports an empty window class, so match on its title; float and
-- center it instead of letting it tile into the layout.
hl.window_rule({
    name = "ssh-askpass",
    match = { title = "^(OpenSSH Authentication Passphrase request)$" },
    float = true,
    center = true,
})

-- Screenshot annotator, opened from the Bewerken button on a capture
-- notification. It reports floating=False and tiles into the layout at whatever
-- size is left, which shoves the workspace around for a tool that is open for a
-- few seconds. Float and center it instead.
hl.window_rule({
    name = "satty",
    match = { class = [[^(com\.gabm\.satty)$]] },
    float = true,
    center = true,
})
