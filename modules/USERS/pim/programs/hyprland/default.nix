{
inputs,
...
}:
{
  flake.modules.homeManager.pim-hyprland = { pkgs, lib, ... }:
    let
      # binds.lua is generated from the hotkey registry (binds.nix beside this
      # file), so a Hyprland key is declared once and reaches the compositor,
      # the myhotkeys sheet and the keyb sheet from that one declaration.
      bindsLua = pkgs.writeText "hypr-binds.lua" ''
        -- GENERATED from modules/USERS/pim/programs/hyprland/binds.nix.
        -- Edit the registry, not this file.

        local vars = require("vars")
        local mainMod = "SUPER"

        ${inputs.self.lib.hotkeys.toHyprland inputs.self.hotkeys}
      '';

      # All Lua files Hyprland loads via require() must live in the same
      # store directory. When Hyprland resolves the hyprland.lua symlink,
      # Lua's require() searches that resolved directory, not ~/.config/hypr,
      # so a binds.lua in a separate store path would not be found.
      hyprConfig = pkgs.runCommand "hypr-config" { } ''
        mkdir -p $out
        cp -r ${./hypr}/. $out/
        cp ${bindsLua} $out/binds.lua
      '';
    in
    {

    # Reload Hyprland after home-manager links new config files, so monitor/
    # keybind/etc. changes apply deterministically on `home-manager switch`.
    # Without this, Hyprland's own file-watcher can fire mid-swap and read stale
    # config (e.g. leaving a monitor at its fallback `auto` position). Runs after
    # onFilesChange (files already linked); no-op when Hyprland isn't running.
    home.activation.reloadHyprland = lib.hm.dag.entryAfter [ "onFilesChange" ] ''
      run ${pkgs.hyprland}/bin/hyprctl reload > /dev/null 2>&1 || true
    '';

    #wayland.windowManager.hyprland.systemd.enable = false;

    #    wayland.windowManager.hyprland.enable = true;
    #    wayland.windowManager.hyprland.plugins = [
    #      unstable-hyprland.hyprlandPlugins.hyprbars
    #      #unstable-hyprland.hyprlandPlugins.hyprexpo
    #    ];

    home.file = {
      ".config/hypr" = {
        source = hyprConfig;
        recursive = true;
      };
      ".config/hypr/scripts" = {
        source = ./scripts;
        recursive = true;
      };
      ".config/uwsm/env".text = ''
        export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent"
        export HYPRSHOT_DIR="$HOME/Afbeeldingen/Schermafbeeldingen"
      '';
      ".config/uwsm/env-hyprland".text = ''
        export HYPRCURSOR_THEME=rose-pine-hyprcursor
        export HYPRCURSOR_SIZE=28
      '';
    };

    programs.hm-ricing-mode.apps.hypr = {
      dest_dir = ".config/hypr";
      source_dir = "$HOME/nixos/home/pim/_hm-modules/programs/hyprland/hypr";
      type = "symlink";
    };

    # ashell config removed — replaced by mipbar

    # Walker + Elephant from official nixpkgs/home-manager (golden path).
    # Walker via the home-manager services.walker module (package defaults to
    # pkgs.walker); Elephant as the pkgs.elephant package with default config.
    # Custom Elephant providers/settings were dropped — see openspec change
    # walker-elephant-from-nixpkgs; re-add declaratively if missed.
    services.walker = {
      enable = true;
      systemd.enable = true;
    };

    # hyprpolkitagent: a polkit authentication agent for the Hyprland session.
    # Without a running agent, polkit-mediated auth prompts have nowhere to
    # appear — which is why Bitwarden greys out "Unlock with system
    # authentication" (its biometric/system-auth unlock goes through polkit).
    #
    # The package installs only a libexec binary (no bin/) plus a systemd user
    # unit. Starting it via the unit makes the Qt6 agent crash (SIGABRT) under
    # the unit's restricted environment; launched directly from the Hyprland
    # session it runs fine. So expose a small PATH wrapper and exec-once it from
    # autostart.lua. The wrapper keeps the nix-store path out of the static conf.
    home.packages = [
      pkgs.elephant
      (pkgs.writeShellScriptBin "hypr-exec"
        ''exec hyprctl dispatch "hl.dsp.exec_cmd([==[$*]==])"'')
      (pkgs.writeShellScriptBin "hyprpolkitagent-start"
        "exec ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent")
    ];

    home.file = {
      ".config/wpaperd" = {
        source = ./wpaperd;
        recursive = true;
      };
    };

  };
}
