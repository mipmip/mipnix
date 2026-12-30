# Tasks

## 1. Fix

- [x] 1.1 Combine `./hypr` and generated `binds.lua` into one store derivation in `default.nix`, and verify `Hyprland --verify-config` reports "config ok" against the resolved path

## 2. Verify

- [x] 2.1 Run `home-manager switch`, verify both `hyprland.lua` and `binds.lua` resolve to the same store directory, and confirm the running Hyprland still has all 66 binds after reload
