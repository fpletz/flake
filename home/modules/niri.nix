{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) genList;
  actions = config.lib.niri.actions;

  noctalia =
    msg:
    actions.spawn (
      [
        "noctalia"
        "msg"
      ]
      ++ msg
    );

  bind = key: action: {
    name = key;
    value.action = action;
  };
  bindWith = props: key: action: {
    name = key;
    value = props // {
      inherit action;
    };
  };

  # Same action on arrow keys and vim keys.
  arrowsAndVim =
    {
      mods,
      action,
      dirs,
    }:
    lib.concatMap (d: [
      (bind "${mods}${d.arrow}" (action d.dir))
      (bind "${mods}${d.vim}" (action d.dir))
    ]) dirs;

  hv = [
    {
      arrow = "Left";
      vim = "H";
      dir = "left";
    }
    {
      arrow = "Down";
      vim = "J";
      dir = "down";
    }
    {
      arrow = "Up";
      vim = "K";
      dir = "up";
    }
    {
      arrow = "Right";
      vim = "L";
      dir = "right";
    }
  ];
  # Left/right move columns, up/down move windows.
  focusAction =
    d: actions.${if d == "left" || d == "right" then "focus-column-${d}" else "focus-window-${d}"};
  moveAction =
    d: actions.${if d == "left" || d == "right" then "move-column-${d}" else "move-window-${d}"};

  workspaces = genList (i: i + 1) 9;
  cooldown = bindWith { cooldown-ms = 150; };
  lockedOk = bindWith { allow-when-locked = true; };

  binds =
    with actions;
    [
      (bind "Mod+Shift+Slash" show-hotkey-overlay)

      (bind "Mod+T" (spawn "ghostty"))
      (bind "Mod+Return" (spawn "ghostty"))
      (bind "Mod+D" (noctalia [
        "panel-open"
        "launcher"
      ]))
      (bind "Mod+P" (spawn "tessen"))

      (bind "Mod+Alt+L" (spawn "loginctl" "lock-session"))
      (bind "Mod+E" (spawn "loginctl" "lock-session"))
      (bind "Ctrl+Alt+Delete" quit)

      (bind "Mod+Space" (noctalia [
        "panel-toggle"
        "launcher"
      ]))
      (bind "Mod+S" (noctalia [
        "panel-toggle"
        "control-center"
      ]))

      (lockedOk "XF86AudioRaiseVolume" (noctalia [ "volume-up" ]))
      (lockedOk "XF86AudioLowerVolume" (noctalia [ "volume-down" ]))
      (lockedOk "XF86AudioMute" (noctalia [ "volume-mute" ]))
      (lockedOk "Mod+XF86AudioRaiseVolume" (noctalia [ "mic-volume-up" ]))
      (lockedOk "Mod+XF86AudioLowerVolume" (noctalia [ "mic-volume-down" ]))
      (lockedOk "Mod+XF86AudioMute" (noctalia [ "mic-mute" ]))
      (lockedOk "XF86AudioMicMute" (noctalia [ "mic-mute" ]))
      (bind "XF86MonBrightnessUp" (noctalia [ "brightness-up" ]))
      (bind "XF86MonBrightnessDown" (noctalia [ "brightness-down" ]))

      (bind "Mod+Q" close-window)
      (bind "Mod+Shift+Q" close-window)
    ]
    ++ arrowsAndVim {
      mods = "Mod+";
      action = focusAction;
      dirs = hv;
    }
    ++ arrowsAndVim {
      mods = "Mod+Shift+";
      action = moveAction;
      dirs = hv;
    }
    ++ [
      (bind "Mod+Home" focus-column-first)
      (bind "Mod+End" focus-column-last)
      (bind "Mod+Shift+Home" move-column-to-first)
      (bind "Mod+Shift+End" move-column-to-last)
    ]
    ++ arrowsAndVim {
      mods = "Mod+Ctrl+";
      action = d: actions."focus-monitor-${d}";
      dirs = hv;
    }
    ++ arrowsAndVim {
      mods = "Mod+Shift+Ctrl+";
      action = d: actions."move-column-to-monitor-${d}";
      dirs = hv;
    }
    ++ map (d: bind "Mod+Shift+Alt+${d.arrow}" actions."move-workspace-to-monitor-${d.dir}") hv
    ++ [
      (bind "Mod+Page_Down" focus-workspace-down)
      (bind "Mod+Page_Up" focus-workspace-up)
      (bind "Mod+U" focus-workspace-down)
      (bind "Mod+I" focus-workspace-up)
      (bind "Mod+Ctrl+Page_Down" move-column-to-workspace-down)
      (bind "Mod+Ctrl+Page_Up" move-column-to-workspace-up)
      (bind "Mod+Ctrl+U" move-column-to-workspace-down)
      (bind "Mod+Ctrl+I" move-column-to-workspace-up)

      (bind "Mod+Shift+Page_Down" move-workspace-down)
      (bind "Mod+Shift+Page_Up" move-workspace-up)
      (bind "Mod+Shift+U" move-workspace-down)
      (bind "Mod+Shift+I" move-workspace-up)

      (cooldown "Mod+WheelScrollDown" focus-workspace-down)
      (cooldown "Mod+WheelScrollUp" focus-workspace-up)
      (cooldown "Mod+Ctrl+WheelScrollDown" move-column-to-workspace-down)
      (cooldown "Mod+Ctrl+WheelScrollUp" move-column-to-workspace-up)

      (bind "Mod+WheelScrollRight" focus-column-right)
      (bind "Mod+WheelScrollLeft" focus-column-left)
      (bind "Mod+Ctrl+WheelScrollRight" move-column-right)
      (bind "Mod+Ctrl+WheelScrollLeft" move-column-left)

      (bind "Mod+Shift+WheelScrollDown" focus-column-right)
      (bind "Mod+Shift+WheelScrollUp" focus-column-left)
      (bind "Mod+Ctrl+Shift+WheelScrollDown" move-column-right)
      (bind "Mod+Ctrl+Shift+WheelScrollUp" move-column-left)
    ]
    # Actions missing from niri-flake's action list are written as plain attrsets.
    ++ map (n: bind "Mod+${toString n}" { focus-workspace = n; }) workspaces
    ++ map (n: bind "Mod+Shift+${toString n}" { move-column-to-workspace = n; }) workspaces
    ++ [
      (bind "Mod+Tab" toggle-overview)
      (bind "Mod+Multi_Key" focus-workspace-previous)

      (bind "Mod+BracketLeft" consume-or-expel-window-left)
      (bind "Mod+BracketRight" consume-or-expel-window-right)

      (bind "Mod+Comma" consume-window-into-column)
      (bind "Mod+Period" expel-window-from-column)

      (bind "Mod+R" switch-preset-column-width)
      (bind "Mod+Shift+R" switch-preset-window-height)
      (bind "Mod+Ctrl+R" reset-window-height)
      (bind "Mod+F" maximize-column)
      (bind "Mod+Shift+F" fullscreen-window)
      (bind "Mod+Ctrl+Shift+F" toggle-windowed-fullscreen)

      (bind "Mod+Ctrl+F" expand-column-to-available-width)

      (bind "Mod+C" center-column)

      (bind "Mod+Ctrl+C" set-dynamic-cast-window)
      (bind "Mod+Alt+C" set-dynamic-cast-monitor)
      (bind "Mod+Shift+c" clear-dynamic-cast-target)

      (bind "Mod+Minus" (set-column-width "-5%"))
      (bind "Mod+Equal" (set-column-width "+5%"))

      (bind "Mod+Shift+Minus" (set-window-height "-5%"))
      (bind "Mod+Shift+Equal" (set-window-height "+5%"))

      (bind "Mod+V" toggle-window-floating)
      (bind "Mod+Shift+V" switch-focus-between-floating-and-tiling)

      (bind "Mod+W" toggle-column-tabbed-display)

      (bind "Mod+Ctrl+Home" { screenshot = [ ]; })
      (bind "Print" { screenshot = [ ]; })
      (bind "Ctrl+Print" { screenshot-screen = [ ]; })
      (bind "Alt+Print" { screenshot-window = [ ]; })

      (bindWith { allow-inhibiting = false; } "Mod+Escape" toggle-keyboard-shortcuts-inhibit)

      (bind "Mod+Shift+P" power-off-monitors)
    ];
in
{
  config = lib.mkIf config.bpletza.workstation.wayland {
    programs.niri = {
      package = pkgs.niri;

      settings = {
        input = {
          keyboard = {
            xkb = {
              layout = "eu";
              options = "compose:caps";
            };
            repeat-delay = 400;
            repeat-rate = 40;
          };

          touchpad = {
            tap = true;
            dwt = true;
            dwtp = true;
            natural-scroll = true;
            accel-speed = 0.5;
            accel-profile = "adaptive";
            scroll-method = "two-finger";
          };

          mouse = {
            accel-speed = 0.7;
            accel-profile = "flat";
          };

          trackpoint = {
            accel-speed = 0.8;
            accel-profile = "flat";
          };

          power-key-handling.enable = false;

          warp-mouse-to-focus.enable = true;
          focus-follows-mouse = {
            enable = true;
            max-scroll-amount = "33%";
          };

          workspace-auto-back-and-forth = true;
        };

        layout = {
          background-color = "transparent";

          gaps = 8;

          center-focused-column = "never";

          preset-column-widths = map (proportion: { inherit proportion; }) [
            0.33333
            0.5
            0.66667
          ];

          preset-window-heights = map (proportion: { inherit proportion; }) [
            0.33333
            0.5
            0.66667
          ];

          default-column-width.proportion = 0.5;

          focus-ring = {
            enable = false;
            width = 2;
            active.color = "#7fc8ff";
            inactive.color = "#505050";
          };

          border = {
            width = 1;
            inactive.color = "#505050";
            active.gradient = {
              from = "#ffbb66";
              to = "#ffc880";
              angle = 45;
              relative-to = "workspace-view";
              in' = "oklch longer hue";
            };
            urgent.gradient = {
              from = "#800";
              to = "#a33";
              angle = 45;
            };
          };

          shadow = {
            enable = true;
            draw-behind-window = false;
            softness = 20;
            spread = 5;
            offset = {
              x = 0;
              y = 0;
            };
            color = "#000c";
          };
        };

        environment = {
          QT_QPA_PLATFORM = "wayland";
          _JAVA_AWT_WM_NONREPARENTING = "1";
          EGL_PLATFORM = "wayland";
          NIXOS_OZONE_WL = "1";
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
        };

        cursor = {
          theme = "Bibata-Modern-Ice";
          size = 24;
        };

        prefer-no-csd = true;

        screenshot-path = "~/Pictures/Screenshot %Y-%m-%d %H-%M-%S.png";

        hotkey-overlay.skip-at-startup = true;

        blur = {
          passes = 2;
          offset = 2.0;
          noise = 0.03;
          saturation = 1.0;
        };

        animations.slowdown = 0.9;

        gestures.hot-corners = {
          top-left = false;
          top-right = false;
          bottom-left = false;
          bottom-right = false;
        };

        binds = builtins.listToAttrs binds;

        window-rules = [
          {
            matches = [
              { app-id = "librewolf$"; }
              { app-id = "firefox$"; }
              { app-id = "thunderbird$"; }
              { app-id = "chromium$"; }
            ];
            draw-border-with-background = false;
          }
          {
            matches = [
              {
                app-id = "librewolf$";
                title = "^LibreWolf - Choose User Profile$";
              }
              {
                app-id = "librewolf$";
                title = "^LibreWolf - Sharing Indicator$";
              }
              {
                app-id = "librewolf$";
                title = "^Picture-in-Picture$";
              }
              {
                app-id = "librewolf$";
                title = "^Extension:";
              }
              { app-id = ''^org\.keepassxc\.KeePassXC$''; }
              {
                app-id = "thunderbird$";
                title = ".*Reminder.*";
              }
            ];
            open-floating = true;
          }
          {
            matches = [
              { app-id = ''^org\.keepassxc\.KeePassXC$''; }
              { app-id = ''^org\.gnome\.World\.Secrets$''; }
              { app-id = "thunderbird$"; }
            ];
            block-out-from = "screencast";
          }
          {
            geometry-corner-radius = 4.0;
            clip-to-geometry = true;
          }
          {
            matches = [ { is-window-cast-target = true; } ];
            focus-ring = {
              active.color = "#f38ba8";
              inactive.color = "#7d0d2d";
            };
            border = {
              active.color = "#f38ba8";
              inactive.color = "#7d0d2d";
            };
            shadow.color = "#7d0d2d70";
            tab-indicator = {
              active.color = "#f38ba8";
              inactive.color = "#7d0d2d";
            };
          }
          {
            background-effect = {
              blur = true;
              xray = false;
            };
          }
          # Floating Noctalia settings window.
          {
            matches = [ { app-id = "dev.noctalia.Noctalia"; } ];
            open-floating = true;
            default-column-width.fixed = 1080;
            default-window-height.fixed = 920;
          }
        ];

        layer-rules = [
          {
            matches = [ { namespace = "^notifications$"; } ];
            block-out-from = "screencast";
            opacity = 0.8;
            shadow.enable = true;
          }
          {
            matches = [ { namespace = "^launcher$"; } ];
            opacity = 0.9;
            shadow.enable = true;
          }
          {
            matches = [ { namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"; } ];
            background-effect.xray = false;
          }
          {
            matches = [ { namespace = "noctalia-window-switcher"; } ];
            background-effect = {
              blur = true;
              xray = false;
            };
          }
          {
            matches = [ { namespace = "^noctalia-backdrop"; } ];
            place-within-backdrop = true;
          }
        ];

        # Allows notification actions and window activation from Noctalia.
        debug.honor-xdg-activation-with-invalid-serial = [ ];

        includes = lib.mkAfter [ "./noctalia.kdl" ];
      };

    };
  };
}
