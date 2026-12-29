{ ... }:
{
  # Hyprland keybindings. This is the source: hypr/binds.lua is generated from
  # it, so a binding is declared once and reaches both the running compositor
  # and the cheatsheets.
  #
  # `app` is the cheatsheet section and is independent of the target: the
  # launcher keys are Hyprland bindings that read better under their own
  # heading, which is how the hand-written cheatsheet grouped them.
  #
  # `document = false` keeps a family member out of the cheatsheets when
  # another entry already covers it, such as the nine further workspace keys
  # behind "Switch to workspace 1 (idem for 2-9, 0 is 10)".
  flake.hotkeys = [

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Return";
      action = ''hl.dsp.exec_cmd(vars.terminal)'';
      desc = "Terminal";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "Return";
      action = ''hl.dsp.exec_cmd(vars.terminalDarkMode)'';
      desc = "Terminal DarkMode";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "B";
      action = ''hl.dsp.exec_cmd(vars.browser)'';
      desc = "Firefox";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Q";
      action = ''hl.dsp.window.close()'';
      desc = "Kill Active";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "M";
      action = ''hl.dsp.exit()'';
      desc = "Exit Hyprland";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "F";
      action = ''hl.dsp.exec_cmd(vars.fileManager)'';
      desc = "Files";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "W";
      action = ''hl.dsp.window.float({ action = "toggle" })'';
      desc = "Toggle Floating";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "S";
      action = ''hl.dsp.exec_cmd("myhotkeys")'';
      desc = "My Hotkeys (your looking at it)";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "space";
      action = ''hl.dsp.exec_cmd("walker")'';
      desc = "App launcher";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "alt" ]; key = "space";
      action = ''hl.dsp.exec_cmd("walker -m clipboard")'';
      desc = "Show clipboard history";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "A";
      action = ''hl.dsp.exec_cmd("nwg-panel")'';
      desc = "Quick settings";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "P";
      action = ''hl.dsp.window.pseudo()'';
      desc = "PSEUDO";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "J";
      action = ''hl.dsp.layout("togglesplit")'';
      desc = "Toggle Split";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "Right";
      action = ''hl.dsp.window.move({ direction = "right" })'';
      desc = "Swap active window with right window";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "Left";
      action = ''hl.dsp.window.move({ direction = "left" })'';
      desc = "Swap active window with left window";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "H";
      action = ''hl.dsp.window.move({ monitor = "l" })'';
      desc = "Move active window to the left monitor";
      note = "Move active window to monitor left/right";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "L";
      action = ''hl.dsp.window.move({ monitor = "r" })'';
      desc = "Move active window to the right monitor";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "D";
      action = ''hl.dsp.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" && ~/.config/hypr/scripts/theme-wallpaper dark]])'';
      desc = "Set darkmode";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "D";
      action = ''hl.dsp.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme "prefer-light" && ~/.config/hypr/scripts/theme-wallpaper light]])'';
      desc = "Set lightmode";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "S";
      action = ''hl.dsp.exec_cmd(vars.signal)'';
      desc = "Signal";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "L";
      action = ''hl.dsp.exec_cmd("pidof hyprlock || hyprlock")'';
      desc = "Lock screen";
      note = ''
        Lock screen.

        These resolve to hyprlock directly rather than to `loginctl lock-session`, so
        a manual lock still works if hypridle is not running. lock-session is a no-op
        with no error when no listener is registered, which would leave an unlocked
        screen behind and say nothing. hypridle's own lock_cmd is this same string,
        so both paths end up in one place without either depending on the other.
      '';
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "L";
      action = ''hl.dsp.exec_cmd("systemctl suspend")'';
      desc = "Lock screen and suspend";
      note = ''
        Suspend only. hypridle's before_sleep_cmd does the locking, and covers lid
        close and a hand-typed `systemctl suspend` at the same time. The old form was
        `hyprlock && systemctl suspend`, which suspended only AFTER the user had
        already come back and unlocked.
      '';
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Tab";
      action = ''hl.dsp.focus({ workspace = "previous" })'';
      desc = "Switch to the previous workspace";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "R";
      action = ''hl.dsp.exec_cmd("hyprshot -m region --silent -- ~/.config/hypr/scripts/shot-notify")'';
      desc = "Screenshot of region";
      note = ''
        Screenshots. Ctrl+Shift+R grabs a region, Ctrl+Shift+W a window, and
        Ctrl+Shift+E reveals the last capture in the file manager.

        --silent suppresses hyprshot's own notification: it is sent without any
        action, and the freedesktop spec only makes a notification clickable when it
        carries one, so clicking it can never do anything. Everything after `--` is
        hyprshot's post-save hook, called with the saved path; shot-notify sends the
        replacement notification and reveals the file when you click it.
      '';
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "W";
      action = ''hl.dsp.exec_cmd("hyprshot -m window --silent -- ~/.config/hypr/scripts/shot-notify")'';
      desc = "Screenshot of window";
    }

    { kind = "chord"; app = "Launchers"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "ctrl_l" "shift" ]; key = "E";
      action = ''hl.dsp.exec_cmd("~/.config/hypr/scripts/shot-reveal-last")'';
      desc = "Reveal the last screenshot";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Left";
      action = ''hl.dsp.focus({ direction = "left" })'';
      desc = "Move focus with Super and the arrow keys";
      note = "Move focus with mainMod + arrow keys";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Right";
      action = ''hl.dsp.focus({ direction = "right" })'';
      desc = "Move focus right"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Up";
      action = ''hl.dsp.focus({ direction = "up" })'';
      desc = "Move focus up"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "Down";
      action = ''hl.dsp.focus({ direction = "down" })'';
      desc = "Move focus down"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "F";
      action = ''hl.dsp.window.fullscreen()'';
      desc = "Fullscreen";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "1";
      action = ''hl.dsp.focus({ workspace = 1 })'';
      desc = "Switch to workspace 1 (idem for 2-9, 0 is 10)";
      note = "Switch workspaces with mainMod + [0-9]";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "2";
      action = ''hl.dsp.focus({ workspace = 2 })'';
      desc = "Switch to workspace 2"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "3";
      action = ''hl.dsp.focus({ workspace = 3 })'';
      desc = "Switch to workspace 3"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "4";
      action = ''hl.dsp.focus({ workspace = 4 })'';
      desc = "Switch to workspace 4"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "5";
      action = ''hl.dsp.focus({ workspace = 5 })'';
      desc = "Switch to workspace 5"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "6";
      action = ''hl.dsp.focus({ workspace = 6 })'';
      desc = "Switch to workspace 6"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "7";
      action = ''hl.dsp.focus({ workspace = 7 })'';
      desc = "Switch to workspace 7"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "8";
      action = ''hl.dsp.focus({ workspace = 8 })'';
      desc = "Switch to workspace 8"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "9";
      action = ''hl.dsp.focus({ workspace = 9 })'';
      desc = "Switch to workspace 9"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "0";
      action = ''hl.dsp.focus({ workspace = 10 })'';
      desc = "Switch to workspace 10"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "1";
      action = ''hl.dsp.window.move({ workspace = 1 })'';
      desc = "Move active window to space 1 (idem for 2-9)";
      note = "Move active window to a workspace with mainMod + SHIFT + [0-9]";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "2";
      action = ''hl.dsp.window.move({ workspace = 2 })'';
      desc = "Move active window to space 2"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "3";
      action = ''hl.dsp.window.move({ workspace = 3 })'';
      desc = "Move active window to space 3"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "4";
      action = ''hl.dsp.window.move({ workspace = 4 })'';
      desc = "Move active window to space 4"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "5";
      action = ''hl.dsp.window.move({ workspace = 5 })'';
      desc = "Move active window to space 5"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "6";
      action = ''hl.dsp.window.move({ workspace = 6 })'';
      desc = "Move active window to space 6"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "7";
      action = ''hl.dsp.window.move({ workspace = 7 })'';
      desc = "Move active window to space 7"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "8";
      action = ''hl.dsp.window.move({ workspace = 8 })'';
      desc = "Move active window to space 8"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "9";
      action = ''hl.dsp.window.move({ workspace = 9 })'';
      desc = "Move active window to space 9"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "0";
      action = ''hl.dsp.window.move({ workspace = 10 })'';
      desc = "Move active window to space 10"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "mouse_down";
      action = ''hl.dsp.focus({ workspace = "e+1" })'';
      desc = "Scroll through workspaces with Super and the wheel";
      note = "Scroll through existing workspaces with mainMod + scroll";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "mouse_up";
      action = ''hl.dsp.focus({ workspace = "e-1" })'';
      desc = "Previous workspace"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "mouse:272"; variant = "bindm";
      action = ''hl.dsp.window.drag()'';
      desc = "Move a window by dragging with Super";
      note = "Move/resize windows with mainMod + LMB/RMB and dragging";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "super" ]; key = "mouse:273"; variant = "bindm";
      action = ''hl.dsp.window.resize()'';
      desc = "Resize a window by dragging with Super";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "mouse:274";
      action = ''hl.dsp.no_op()'';
      desc = "Middle click does nothing"; document = false;
      note = "disable middle click";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "Right";
      action = ''hl.dsp.window.resize({ x = 30, y = 0, relative = true })'';
      desc = "Resize the active window with Super + Shift and the arrows";
      note = "Resize windows with SHIFT + arrow keys";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "Left";
      action = ''hl.dsp.window.resize({ x = -30, y = 0, relative = true })'';
      desc = "Resize narrower"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "Up";
      action = ''hl.dsp.window.resize({ x = 0, y = -30, relative = true })'';
      desc = "Resize shorter"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ "shift" "super" ]; key = "Down";
      action = ''hl.dsp.window.resize({ x = 0, y = 30, relative = true })'';
      desc = "Resize taller"; document = false;
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86AudioRaiseVolume"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+")'';
      desc = "Volume up";
      note = "Laptop multimedia keys for volume and LCD brightness";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86AudioLowerVolume"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")'';
      desc = "Volume down";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86AudioMute"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'';
      desc = "Mute audio";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86AudioMicMute"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")'';
      desc = "Mute the microphone";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86MonBrightnessUp"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+")'';
      desc = "Brightness up";
    }

    { kind = "chord"; app = "Hyprland"; target = "hyprland"; scopes = [ "desktop" ];
      mods = [ ]; key = "XF86MonBrightnessDown"; variant = "bindel";
      action = ''hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-")'';
      desc = "Brightness down";
    }
  ];
}
