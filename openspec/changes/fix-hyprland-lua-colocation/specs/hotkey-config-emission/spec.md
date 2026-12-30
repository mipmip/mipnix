## ADDED Requirements

### Requirement: Generated Lua files are co-located with the static Hyprland config
Every Lua file that Hyprland loads via `require()` from `hyprland.lua` SHALL
reside in the same Nix store directory as `hyprland.lua` itself, so that
`require()` finds it after Hyprland resolves the `hyprland.lua` symlink to its
store path.

#### Scenario: Config path is resolved through symlinks
- **WHEN** Hyprland resolves `~/.config/hypr/hyprland.lua` through its home-manager
  symlink chain to the underlying store directory
- **THEN** every `require()` call in `hyprland.lua` SHALL find its module in that
  same store directory
- **AND** `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua` SHALL report
  "config ok" rather than "module not found"

#### Scenario: A generated file is added to the Hyprland config
- **WHEN** a new Lua file is generated (e.g. `binds.lua` from the hotkey registry)
- **THEN** it SHALL be placed in the same store derivation as the static files
  from `hypr/`, not as a separate `home.file` entry with its own store path
