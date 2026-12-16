{ lib, config, pkgs, inputs, ... }: {

  imports = [ inputs.umbriel.homeModules.default ];

  programs.umbriel = {
    enable = true;
    settings = {

      appearance = {
        border_width = 2;
        corner_radius = 20;
        prefer_no_csd = true;
      };

      colors.border = {
        focused = "#89b4fa";
        unfocused = "#313244";
      };

      events = {
        lid_close = "noctalia msg session lock-and-suspend";
      };

      general = {
        autostart = [ "noctalia" ];
      };

      # Noctalia's umbriel template writes noctalia.toml next to this file and
      # expects this include; pre-adding it keeps the template apply a no-op
      # even though config.toml is a read-only store symlink.
      include.optional = {
        files = [ "noctalia.toml" ];
      };

      input = {
        cursor = {
          hide_when_typing = true;
          size = 24;
          theme = "Nordzy-cursors";
        };
        keyboard.layout = "us";
        touchpad.tap = true;
      };

      keybinds = {
        # Launchers and panels
        "Mod+Return" = "spawn wezterm";
        "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
        "Mod+C" = "spawn noctalia msg panel-toggle control-center";
        "Mod+Comma" = "spawn noctalia msg settings-toggle";
        "Mod+P" = "spawn noctalia msg panel-toggle session";
        "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
        "Mod+Q" = "window-close";
        "Mod+Shift+E" = "session-quit skip-confirmation";

        # Overview
        "Alt+Tab" = "overview-toggle";
        "Mod+W" = "overview-toggle";

        # Focus
        "Mod+H" = "window-focus-left";
        "Mod+Left" = "window-focus-left";
        "Mod+L" = "window-focus-right";
        "Mod+Right" = "window-focus-right";
        "Mod+J" = "window-focus-down";
        "Mod+K" = "window-focus-up";
        "Mod+Down" = "workspace-next";
        "Mod+Up" = "workspace-previous";

        # Move windows and columns
        "Mod+Shift+H" = "column-move-left";
        "Mod+Shift+L" = "column-move-right";
        "Mod+Shift+J" = "window-move-down";
        "Mod+Shift+K" = "window-move-up";

        # Workspaces
        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+5" = "workspace-switch --index 5";

        "Mod+Shift+1" = "window-move-to-workspace --index 1";
        "Mod+Shift+2" = "window-move-to-workspace --index 2";
        "Mod+Shift+3" = "window-move-to-workspace --index 3";
        "Mod+Shift+4" = "window-move-to-workspace --index 4";
        "Mod+Shift+5" = "window-move-to-workspace --index 5";

        # Window sizing
        "Mod+F" = "window-toggle-fullscreen";
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Minus" = "window-modify-primary-extent -0.1";
        "Mod+Equal" = "window-modify-primary-extent 0.1";
        "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
        "Mod+Shift+Equal" = "window-modify-secondary-extent 0.1";

        # Screenshots
        "Print" = "spawn noctalia msg screenshot-region";
        "Mod+Shift+S" = "spawn noctalia msg screenshot-fullscreen";

        # Media keys: allow_when_locked keeps them working while the session
        # is locked, matching niri behaviour and noctalia's umbriel docs.
        "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up"; allow_when_locked = true; };
        "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down"; allow_when_locked = true; };
        "XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up"; allow_when_locked = true; };
        "XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down"; allow_when_locked = true; };
        "XF86AudioMute" = { action = "spawn noctalia msg volume-mute"; allow_when_locked = true; };
        "XF86AudioMicMute" = { action = "spawn noctalia msg mic-mute"; allow_when_locked = true; };
        "XF86AudioPlay" = { action = "spawn noctalia msg media toggle"; allow_when_locked = true; };
        "XF86AudioPrev" = { action = "spawn noctalia msg media previous"; allow_when_locked = true; };
        "XF86AudioNext" = { action = "spawn noctalia msg media next"; allow_when_locked = true; };
      };

      layout = {
        extent_presets = [ 0.33333 0.5 0.66667 1.0 ];
        gap = 8;
      };

      output."eDP-1" = {
        scale = 2.0;
      };

      window_rule = [
        {
          match.app_id = "^dev[.]noctalia[.]Noctalia[.]Settings$";
          default_floating = true;
          default_floating_size_px = {
            width = 1080;
            height = 920;
          };
        }
      ];
    };
  };
}