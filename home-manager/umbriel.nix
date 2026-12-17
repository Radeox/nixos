{ config, pkgs, ... }:
let
  umbrielToggleSplit = pkgs.writeShellApplication {
    name = "umbriel-toggle-split";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      windows=$(umbriel windows --json)
      outputs=$(umbriel outputs --json)

      read -r w1_id w2_id target < <(
        jq -rn --argjson ws "$windows" --argjson outs "$outputs" '
          ($ws | map(select(.active and (.floating | not))) | first) as $cur |
          if $cur == null then empty else
            ($outs | map(select(.name == $cur.output)) | first | .usable_area.width) as $ow |
            ($ws | map(select(.workspace == $cur.workspace and .output == $cur.output and (.floating | not)))) as $same |
            (
              ($same | map(select(.column == ($cur.column + 1))) | first) //
              ($same | map(select(.column == ($cur.column - 1))) | first)
            ) as $next |
            if $next == null then
              "\($cur.id) - 1.0"
            else
              (if ($cur.w <= ($ow * 0.55)) and ($next.w <= ($ow * 0.55)) then "1.0" else "0.5" end) as $frac |
              "\($cur.id) \($next.id) \($frac)"
            end
          end
        '
      )

      [ -n "''${w1_id:-}" ] || exit 0

      if [ "''${w2_id:-}" = "-" ]; then
        umbriel msg window-set-primary-extent 1.0
      else
        umbriel msg window-focus "$w2_id"
        umbriel msg window-set-primary-extent "$target"
        umbriel msg window-focus "$w1_id"
        umbriel msg window-set-primary-extent "$target"
      fi
    '';
  };

  umbrielCycleLayout = pkgs.writeShellApplication {
    name = "umbriel-cycle-layout";
    runtimeInputs = [
      pkgs.jq
      pkgs.libnotify
    ];
    text = ''
      umbriel msg workspace-set-layout toggle
      layout=$(umbriel workspaces --json | jq -r 'map(select(.focused)) | first | .layout // empty')
      [ -n "$layout" ] || exit 0
      label="''${layout^}"
      notify-send -a "Umbriel" -t 1500 -h string:x-canonical-private-synchronous:umbriel-layout "Layout" "$label"
    '';
  };
in
{
  programs.umbriel = {
    enable = true;

    settings = {
      include.optional.files = [
        "monitors.toml"
      ];

      general = {
        autostart = [ "noctalia" ];
        show_cheatsheet = false;
      };

      input = {
        keyboard = {
          layout = "us,it";
          options = "caps:escape";
          numlock_toggle = true;
        };

        touchpad = {
          tap = true;
          disable_while_typing = true;
          natural_scroll = false;
        };

        mouse = {
          sensitivity = 0.0;
        };

        focus = {
          follows_mouse = "sloppy";
          follows_mouse_max_scroll = 0.0;
        };

        cursor = {
          hide_when_typing = true;
          hide_timeout_ms = 1000;
        };
      };

      layout = {
        mode = "scrolling";
        gap = 14;
        extent_presets = [
          0.333
          0.5
          0.667
        ];

        scrolling = {
          default_extent_fraction = 1.0;
          center_focused = "never";
        };
      };

      appearance = {
        prefer_no_csd = true;
        border_width = 2;
        corner_radius = 12;

        blur = {
          enabled = true;
        };
      };

      colors.border = {
        focused = "#${config.lib.stylix.colors.base0D}";
        unfocused = "#${config.lib.stylix.colors.base03}";
      };

      hot_corners = {
        top_left.enabled = false;
        top_right.enabled = false;
        bottom_left.enabled = false;
        bottom_right.enabled = false;
      };

      keybinds = {
        # Launchers
        "Mod+T" = {
          action = "spawn ghostty";
          repeat = false;
        };
        "Mod+H" = {
          action = "spawn obsidian";
          repeat = false;
        };
        "Mod+M" = {
          action = "spawn thunderbird";
          repeat = false;
        };
        "Mod+J" = {
          action = "spawn Telegram";
          repeat = false;
        };
        "Mod+N" = {
          action = "spawn spotify";
          repeat = false;
        };
        "Mod+Y" = {
          action = "spawn luciole";
          repeat = false;
        };
        "Mod+B" = {
          action = "spawn zen-beta";
          repeat = false;
        };
        "Mod+G" = {
          action = "spawn herdr-app";
          repeat = false;
        };

        # Close window
        "Mod+Q" = {
          action = "window-close";
          repeat = false;
        };

        # Toggle 50/50 split with next column (or back to 100%) / Fullscreen
        "Mod+F" = {
          action = "spawn ${umbrielToggleSplit}/bin/umbriel-toggle-split";
          repeat = false;
        };
        "Mod+Shift+F" = {
          action = "window-toggle-fullscreen";
          repeat = false;
        };

        # Overview (spread on Mod+D, workspace overview on Mod+Shift+D)
        "Mod+D" = {
          action = "overview-toggle spread";
          repeat = false;
        };
        "Mod+Shift+D" = {
          action = "overview-toggle";
          repeat = false;
        };

        # Scratchpad
        "Mod+F1" = "scratchpad-toggle";
        "Mod+Shift+F1" = {
          action = "window-toggle-scratchpad";
          repeat = false;
        };

        # Escape hatch for apps/games inhibiting shortcuts
        "Mod+Shift+Escape" = {
          action = "shortcuts-inhibit-toggle";
          allow_when_inhibited = true;
          repeat = false;
        };

        # App launcher (Noctalia)
        "Mod+Space" = {
          action = "spawn noctalia msg panel-toggle launcher";
          repeat = false;
        };

        # Lock screen (Noctalia)
        "Mod+L" = {
          action = "spawn noctalia msg session lock";
          repeat = false;
        };

        # Screenshots (Noctalia)
        "Mod+Shift+S" = {
          action = "spawn noctalia msg screenshot-region";
          repeat = false;
        };
        "Print" = {
          action = "spawn noctalia msg screenshot-fullscreen";
          repeat = false;
        };

        # Clipboard history (Noctalia)
        "Mod+V" = {
          action = "spawn noctalia msg panel-toggle clipboard";
          repeat = false;
        };

        # Color picker (Noctalia built-in)
        "Mod+Shift+C" = {
          action = "spawn noctalia msg color-pick";
          repeat = false;
        };

        # Focus movement
        "Mod+Left" = "window-focus-left";
        "Mod+Right" = "window-focus-right";
        "Mod+Up" = "window-focus-or-workspace-up";
        "Mod+Down" = "window-focus-or-workspace-down";

        # Move windows
        "Mod+Shift+Left" = "window-move-or-output-left";
        "Mod+Shift+Right" = "window-move-or-output-right";
        "Mod+Shift+Up" = "window-move-or-workspace-up";
        "Mod+Shift+Down" = "window-move-or-workspace-down";

        # Move between monitors
        "Mod+Ctrl+Left" = "output-focus-left";
        "Mod+Ctrl+Right" = "output-focus-right";
        "Mod+Ctrl+Up" = "output-focus-up";
        "Mod+Ctrl+Down" = "output-focus-down";

        # Switch workspaces
        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";

        # Move active column to a workspace
        "Mod+Shift+1" = "column-move-to-workspace --index 1";
        "Mod+Shift+2" = "column-move-to-workspace --index 2";
        "Mod+Shift+3" = "column-move-to-workspace --index 3";
        "Mod+Shift+4" = "column-move-to-workspace --index 4";

        # Zoom
        "Mod+WheelUp" = "zoom-in";
        "Mod+WheelDown" = "zoom-out";

        # Window switcher (Noctalia)
        "Alt+Tab" = "spawn noctalia msg window-switcher hold";
        "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";

        # Cycle workspace layout (with notification)
        "Mod+grave" = {
          action = "spawn ${umbrielCycleLayout}/bin/umbriel-cycle-layout";
          repeat = false;
        };

        # Switch keyboard layout
        "Alt+space" = {
          action = "keyboard-layout-next";
          repeat = false;
        };

        # Power menu (Noctalia)
        "Mod+Shift+E" = {
          action = "spawn noctalia msg panel-toggle session";
          repeat = false;
        };

        # Audio (Noctalia)
        "XF86AudioRaiseVolume" = {
          action = "spawn noctalia msg volume-up";
          allow_when_locked = true;
        };
        "XF86AudioLowerVolume" = {
          action = "spawn noctalia msg volume-down";
          allow_when_locked = true;
        };
        "XF86AudioMute" = {
          action = "spawn noctalia msg volume-mute";
          allow_when_locked = true;
          repeat = false;
        };

        # Media (Noctalia)
        "XF86AudioPlay" = {
          action = "spawn noctalia msg media toggle";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86AudioNext" = {
          action = "spawn noctalia msg media next";
          allow_when_locked = true;
        };
        "XF86AudioPrev" = {
          action = "spawn noctalia msg media previous";
          allow_when_locked = true;
        };
        "XF86AudioStop" = {
          action = "spawn noctalia msg media stop";
          allow_when_locked = true;
          repeat = false;
        };

        # Brightness (Noctalia)
        "XF86MonBrightnessUp" = {
          action = "spawn noctalia msg brightness-up";
          allow_when_locked = true;
        };
        "XF86MonBrightnessDown" = {
          action = "spawn noctalia msg brightness-down";
          allow_when_locked = true;
        };

        # Calculator
        "XF86Calculator" = {
          action = "spawn gnome-calculator";
          repeat = false;
        };

        # Resizing
        "Mod+bracketleft" = "window-modify-primary-extent -0.1";
        "Mod+bracketright" = "window-modify-primary-extent +0.1";
      };

      window_rule = [
        {
          match.app_id = "^dev\\.noctalia\\.Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
        {
          match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
        }
        {
          match.app_id = "^dev\\.noctalia\\.UmbrielShortcuts$";
          default_floating = true;
          default_floating_size_px = {
            width = 940;
            height = 640;
          };
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
        }
        {
          match.app_id = "^org\\.gnome\\.Calculator$";
          default_floating = true;
        }
        {
          match.app_id = "^com\\.mitchellh\\.ghostty$";
          blur = true;
        }
      ];

      layer_rule = [
        {
          match.namespace = ''^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^"]*)$'';
          blur = true;
          blur_ignore_alpha = 0.4;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];
    };
  };
}
