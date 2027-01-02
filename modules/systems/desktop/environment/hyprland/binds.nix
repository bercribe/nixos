{
  config,
  pkgs,
  lib,
  ...
}: let
  hypr = import ./lib.nix {inherit lib;};
  fuzzel = lib.getExe pkgs.fuzzel;
  inherit (hypr) bind bindWith dsp exec;
  bindm = bindWith {mouse = true;};
  bindn = bindWith {non_consuming = true;};
  bindl = bindWith {locked = true;};
  bindel = bindWith {
    locked = true;
    repeating = true;
  };
  binde = bindWith {repeating = true;};
  # toggling dpms directly from a bind is unreliable, so defer it
  dpmsToggle = lib.generators.mkLuaInline ''
    function()
      hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "toggle" }))
      end, { timeout = 500, type = "oneshot" })
    end
  '';
  mod = "SUPER";
in {
  options.local.hyprland.apps = lib.mkOption {
    type = with lib;
    with types;
      attrsOf (submodule ({
        config,
        name,
        ...
      }: {
        options = {
          enable = mkOption {
            type = bool;
            default = true;
          };
          key = mkOption {type = str;};
          desc = mkOption {
            type = str;
            default = name;
          };
          workspace = mkOption {type = int;};
          class = mkOption {
            type = str;
            default = name;
          };
          command = mkOption {
            type = str;
            default = name;
          };
          script = mkOption {
            type = str;
            readOnly = true;
          };
        };
        config.script = "${pkgs.writeShellScript "goto-${name}" ''
          hyprctl eval ${escapeShellArg ''
            hl.dispatch(hl.dsp.focus({ workspace = ${toString config.workspace} }))
            if #hl.get_windows({ class = ${builtins.toJSON config.class} }) == 0 then
              hl.dispatch(hl.dsp.exec_cmd(${builtins.toJSON config.command}))
            end
          ''}
        ''}";
      }));
    default = {};
  };

  config = {
    local.hyprland.apps = {
      foot = {
        key = "t";
        desc = "Terminal";
        workspace = lib.mkDefault 1;
        command = "$TERMINAL";
      };
      glide = {
        key = "b";
        desc = "Browser";
        workspace = lib.mkDefault 6;
        class = "glide-glide";
      };
      obsidian = {
        key = "n";
        desc = "Notes";
        workspace = lib.mkDefault 7;
        class = "md.obsidian.Obsidian";
      };
      beeper = {
        key = "c";
        desc = "Comms";
        workspace = lib.mkDefault 8;
        class = "Beeper";
      };
      ncspot = {
        key = "m";
        desc = "Music";
        workspace = lib.mkDefault 9;
        command = "$TERMINAL --app-id=ncspot -e ncspot";
      };
      keepassxc = {
        key = "p";
        desc = "Passwords";
        workspace = lib.mkDefault 10;
        class = "org.keepassxc.KeePassXC";
      };
    };

    wayland.windowManager.hyprland = {
      settings = {
        # See https://wiki.hyprland.org/Configuring/Keywords/ for more

        # faster launch
        layer_rule = {
          match.namespace = "wlr_which_key";
          no_anim = true;
        };

        # Example binds, see https://wiki.hyprland.org/Configuring/Binds/ for more
        bind = let
          mkMenu = menu: let
            configFile =
              pkgs.writeText "config.yaml"
              (lib.generators.toYAML {} {
                anchor = "bottom-right";
                inherit menu;
              });
          in
            pkgs.writeShellScriptBin "which-key-menu" ''
              exec ${lib.getExe pkgs.wlr-which-key} ${configFile}
            '';

          slurp = lib.getExe pkgs.slurp;
          grim = lib.getExe pkgs.grim;
          swappy = lib.getExe pkgs.swappy;
          wf-recorder = lib.getExe pkgs.wf-recorder;
          wl-copy = "${pkgs.wl-clipboard}/bin/wl-copy";
          wl-paste = "${pkgs.wl-clipboard}/bin/wl-paste";
        in
          [
            # openers
            (bind "${mod} + D" (exec "pkill fuzzel || ${fuzzel}"))
            (bind "${mod} + SPACE" (exec "pkill wlr-which-key || ${lib.getExe (mkMenu [
              {
                key = "a";
                desc = "File actions";
                cmd = let
                  run = pkgs.writeShellScript "fa-clipboard" ''
                    export TMUX_TMPDIR="/run/user/$(id -u)"
                    f=$(pasta)
                    [[ -z "$f" ]] && exit 0
                    cmd=$(fa -l | ${fuzzel} --dmenu --prompt="$(basename "$f"): ")
                    [[ -z "$cmd" ]] && exit 0
                    $TERMINAL -e fa -r "$cmd" "$f"
                  '';
                in "${run}";
              }
              {
                key = "b";
                desc = "Browser";
                cmd = "$BROWSER";
              }
              {
                key = "e";
                desc = "Editor";
                cmd = "$TERMINAL -e nvim";
              }
              {
                key = "f";
                desc = "File manager";
                cmd = "$TERMINAL -e yazi";
              }
              {
                key = "g";
                desc = "Go to app";
                submenu =
                  map (app: {
                    inherit (app) key desc;
                    cmd = app.script;
                  })
                  (lib.filter (a: a.enable) (lib.attrValues config.local.hyprland.apps));
              }
              {
                key = "h";
                desc = "Hints";
                cmd = "$TERMINAL -e yazi ~/Documents/hints/";
              }
              {
                key = "j";
                desc = "Emoji menu";
                cmd = "pkill fuzzel || ${lib.getExe pkgs.bemoji} -n";
              }
              {
                key = "n";
                desc = "Invoke notification";
                cmd = "${pkgs.mako}/bin/makoctl invoke";
              }
              {
                key = "r";
                desc = "Command runner";
                cmd = let
                  commands = [
                    "timer 10m"
                    "timer 30m"
                  ];
                  run-command = pkgs.writeShellScript "run-command" ''
                    cmd=$(echo "${lib.concatStringsSep "\n" commands}" | ${fuzzel} --dmenu)
                    [[ -z "$cmd" ]] && exit 0
                    $TERMINAL -e $cmd
                  '';
                in "${run-command}";
              }
              {
                key = "t";
                desc = "Terminal";
                cmd = "$TERMINAL";
              }
              {
                key = "z";
                desc = "System";
                submenu = [
                  {
                    key = "l";
                    desc = "Lock";
                    cmd = "loginctl lock-session";
                  }
                  {
                    key = "s";
                    desc = "Suspend";
                    cmd = "systemctl suspend";
                  }
                ];
              }
            ])}"))

            # universal copy paste
            (bind "${mod} + X" (dsp "send_shortcut" {
              mods = "";
              key = "XF86Cut";
            }))
            (bind "${mod} + C" (dsp "send_shortcut" {
              mods = "";
              key = "XF86Copy";
            }))
            (bind "${mod} + V" (dsp "send_shortcut" {
              mods = "";
              key = "XF86Paste";
            }))

            # notifications
            (bind "${mod} + B" (exec "${pkgs.mako}/bin/makoctl dismiss"))

            # misc
            (bind "${mod} + H" (dsp "window.float" {action = "toggle";}))
            (bind "${mod} + Y" (dsp "workspace.move" {monitor = "+1";}))

            # applications
            (bind "${mod} + M" (dsp "send_shortcut" {
              mods = "CTRL SHIFT";
              key = "M";
              window = "class:^discord$";
            })) # mute
            (bind "${mod} + Q" (exec "${config.local.hyprland.apps.obsidian.script}; xdg-open 'obsidian://quickadd?choice=Add%20note'"))

            # destructive
            (bind "${mod} + ALT + D" (dsp "window.close" null))
            (bind "${mod} + ALT + K" (dsp "window.kill" null))
            (bind "${mod} + ALT + Q" (dsp "exit" null))

            # scratchpad
            (bind "${mod} + S" (dsp "workspace.toggle_special" "magic"))
            (bind "${mod} + ALT + S" (dsp "window.move" {workspace = "special:magic";}))

            # Move focus with mainMod + movement keys
            (bind "${mod} + N" (dsp "focus" {direction = "left";}))
            (bind "${mod} + E" (dsp "focus" {direction = "up";}))
            (bind "${mod} + I" (dsp "focus" {direction = "down";}))
            (bind "${mod} + O" (dsp "focus" {direction = "right";}))
            (bind "${mod} + ALT + N" (dsp "window.move" {
              direction = "left";
              group_aware = true;
            }))
            (bind "${mod} + ALT + E" (dsp "window.move" {
              direction = "up";
              group_aware = true;
            }))
            (bind "${mod} + ALT + I" (dsp "window.move" {
              direction = "down";
              group_aware = true;
            }))
            (bind "${mod} + ALT + O" (dsp "window.move" {
              direction = "right";
              group_aware = true;
            }))
            (bind "${mod} + Left" (dsp "focus" {direction = "left";}))
            (bind "${mod} + Right" (dsp "focus" {direction = "right";}))
            (bind "${mod} + Up" (dsp "focus" {direction = "up";}))
            (bind "${mod} + Down" (dsp "focus" {direction = "down";}))
            (bind "${mod} + ALT + Left" (dsp "window.move" {
              direction = "left";
              group_aware = true;
            }))
            (bind "${mod} + ALT + Right" (dsp "window.move" {
              direction = "right";
              group_aware = true;
            }))
            (bind "${mod} + ALT + Up" (dsp "window.move" {
              direction = "up";
              group_aware = true;
            }))
            (bind "${mod} + ALT + Down" (dsp "window.move" {
              direction = "down";
              group_aware = true;
            }))

            # to switch between windows in a floating workspace
            (bind "${mod} + Tab" (dsp "window.cycle_next" null)) # change focus to another window
            (bind "${mod} + Tab" (dsp "window.alter_zorder" {mode = "top";})) # bring it to the top

            # toggle between monitors
            (bind "${mod} + ALT + Tab" (dsp "focus" {monitor = "+1";}))

            # Switch workspaces with mainMod + [0-9]
            (bind "${mod} + 1" (dsp "focus" {workspace = 1;}))
            (bind "${mod} + 2" (dsp "focus" {workspace = 2;}))
            (bind "${mod} + 3" (dsp "focus" {workspace = 3;}))
            (bind "${mod} + 4" (dsp "focus" {workspace = 4;}))
            (bind "${mod} + 5" (dsp "focus" {workspace = 5;}))
            (bind "${mod} + 6" (dsp "focus" {workspace = 6;}))
            (bind "${mod} + 7" (dsp "focus" {workspace = 7;}))
            (bind "${mod} + 8" (dsp "focus" {workspace = 8;}))
            (bind "${mod} + 9" (dsp "focus" {workspace = 9;}))
            (bind "${mod} + 0" (dsp "focus" {workspace = 10;}))
            (bind "${mod} + ALT + 1" (dsp "window.move" {workspace = 1;}))
            (bind "${mod} + ALT + 2" (dsp "window.move" {workspace = 2;}))
            (bind "${mod} + ALT + 3" (dsp "window.move" {workspace = 3;}))
            (bind "${mod} + ALT + 4" (dsp "window.move" {workspace = 4;}))
            (bind "${mod} + ALT + 5" (dsp "window.move" {workspace = 5;}))
            (bind "${mod} + ALT + 6" (dsp "window.move" {workspace = 6;}))
            (bind "${mod} + ALT + 7" (dsp "window.move" {workspace = 7;}))
            (bind "${mod} + ALT + 8" (dsp "window.move" {workspace = 8;}))
            (bind "${mod} + ALT + 9" (dsp "window.move" {workspace = 9;}))
            (bind "${mod} + ALT + 0" (dsp "window.move" {workspace = 10;}))

            # Scroll through existing workspaces with mainMod + scroll
            (bind "${mod} + mouse_down" (dsp "focus" {workspace = "e+1";}))
            (bind "${mod} + mouse_up" (dsp "focus" {workspace = "e-1";}))

            # Screenshots
            (bind "Print" (exec "pkill slurp || ${grim} -l 0 -g \"$(${slurp})\" - | ${wl-copy}"))
            (bind "${mod} + Print" (exec "${wl-paste} | ${swappy} -f -"))
            (bind "${mod} + ALT + Print" (exec "pkill wf-recorder || pkill slurp || ${wf-recorder} -g \"$(${slurp})\" -f \"$HOME/Videos/$(date).mkv\""))

            # window management
            (bind "${mod} + W" (dsp "submap" "window"))
          ]
          # Move/resize windows with mainMod + LMB/RMB and dragging
          ++ [
            (bindm "${mod} + mouse:272" (dsp "window.drag" null))
            (bindm "${mod} + mouse:273" (dsp "window.resize" null))
          ]
          # non-consuming
          ++ [
            (bindn "Alt_L" (dsp "pass" {window = "class:^discord$";})) # push to talk
          ]
          # use `wev` to find bind names
          # locked
          ++ [
            # Media keys
            (bindl "XF86AudioPlay" (exec "${pkgs.playerctl}/bin/playerctl play-pause"))
            (bindl "XF86AudioStop" (exec "${pkgs.playerctl}/bin/playerctl stop"))
            (bindl "XF86AudioPrev" (exec "${pkgs.playerctl}/bin/playerctl previous"))
            (bindl "XF86AudioNext" (exec "${pkgs.playerctl}/bin/playerctl next"))

            (bindl "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
            (bindl "${mod} + XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

            (bindl "${mod} + ALT + M" dpmsToggle)
          ]
          # repeat + locked
          ++ [
            # Sound control
            (bindel "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
            (bindel "XF86AudioLowerVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-"))
            (bindel "${mod} + XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SOURCE@ 5%+"))
            (bindel "${mod} + XF86AudioLowerVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SOURCE@ 5%-"))

            # Screen brightness
            (bindel "XF86MonBrightnessDown" (exec "${pkgs.brightnessctl}/bin/brightnessctl --min-value=1 set 5%-"))
            (bindel "XF86MonBrightnessUp" (exec "${pkgs.brightnessctl}/bin/brightnessctl set 5%+"))
          ];
      };

      submaps.window.settings.bind = [
        # misc
        (bind "T" (dsp "layout" "togglesplit")) # dwindle
        (bind "P" (dsp "window.pseudo" null)) # dwindle
        (bind "F" (dsp "window.fullscreen" null))
        (bind "H" (dsp "window.float" {action = "toggle";}))
        (bind "S" (dsp "window.move" {
          workspace = "special:magic";
          follow = false;
        }))
        (bind "SHIFT + S" (dsp "window.move" {workspace = "special:magic";}))

        # groups
        (bind "G" (dsp "group.toggle" null))
        (bind "C" (dsp "group.next" null))
        (bind "SHIFT + G" (dsp "window.move" {out_of_group = true;}))
        (bind "SHIFT + C" (dsp "group.prev" null))

        # move rules
        (bind "N" (dsp "window.move" {
          direction = "left";
          group_aware = true;
        }))
        (bind "E" (dsp "window.move" {
          direction = "up";
          group_aware = true;
        }))
        (bind "I" (dsp "window.move" {
          direction = "down";
          group_aware = true;
        }))
        (bind "O" (dsp "window.move" {
          direction = "right";
          group_aware = true;
        }))
        (bind "Left" (dsp "window.move" {
          direction = "left";
          group_aware = true;
        }))
        (bind "Right" (dsp "window.move" {
          direction = "right";
          group_aware = true;
        }))
        (bind "Up" (dsp "window.move" {
          direction = "up";
          group_aware = true;
        }))
        (bind "Down" (dsp "window.move" {
          direction = "down";
          group_aware = true;
        }))

        (bind "1" (dsp "window.move" {
          workspace = 1;
          follow = false;
        }))
        (bind "2" (dsp "window.move" {
          workspace = 2;
          follow = false;
        }))
        (bind "3" (dsp "window.move" {
          workspace = 3;
          follow = false;
        }))
        (bind "4" (dsp "window.move" {
          workspace = 4;
          follow = false;
        }))
        (bind "5" (dsp "window.move" {
          workspace = 5;
          follow = false;
        }))
        (bind "6" (dsp "window.move" {
          workspace = 6;
          follow = false;
        }))
        (bind "7" (dsp "window.move" {
          workspace = 7;
          follow = false;
        }))
        (bind "8" (dsp "window.move" {
          workspace = 8;
          follow = false;
        }))
        (bind "9" (dsp "window.move" {
          workspace = 9;
          follow = false;
        }))
        (bind "0" (dsp "window.move" {
          workspace = 10;
          follow = false;
        }))
        (bind "SHIFT + 1" (dsp "window.move" {workspace = 1;}))
        (bind "SHIFT + 2" (dsp "window.move" {workspace = 2;}))
        (bind "SHIFT + 3" (dsp "window.move" {workspace = 3;}))
        (bind "SHIFT + 4" (dsp "window.move" {workspace = 4;}))
        (bind "SHIFT + 5" (dsp "window.move" {workspace = 5;}))
        (bind "SHIFT + 6" (dsp "window.move" {workspace = 6;}))
        (bind "SHIFT + 7" (dsp "window.move" {workspace = 7;}))
        (bind "SHIFT + 8" (dsp "window.move" {workspace = 8;}))
        (bind "SHIFT + 9" (dsp "window.move" {workspace = 9;}))
        (bind "SHIFT + 0" (dsp "window.move" {workspace = 10;}))

        # resize rules
        (binde "SHIFT + N" (dsp "window.resize" {
          x = -100;
          y = 0;
          relative = true;
        }))
        (binde "SHIFT + E" (dsp "window.resize" {
          x = 0;
          y = -100;
          relative = true;
        }))
        (binde "SHIFT + I" (dsp "window.resize" {
          x = 0;
          y = 100;
          relative = true;
        }))
        (binde "SHIFT + O" (dsp "window.resize" {
          x = 100;
          y = 0;
          relative = true;
        }))
        (binde "SHIFT + Left" (dsp "window.resize" {
          x = -100;
          y = 0;
          relative = true;
        }))
        (binde "SHIFT + Right" (dsp "window.resize" {
          x = 100;
          y = 0;
          relative = true;
        }))
        (binde "SHIFT + Up" (dsp "window.resize" {
          x = 0;
          y = -100;
          relative = true;
        }))
        (binde "SHIFT + Down" (dsp "window.resize" {
          x = 0;
          y = 100;
          relative = true;
        }))

        # escape hatch for switching focus
        (bind "ALT + N" (dsp "focus" {direction = "left";}))
        (bind "ALT + E" (dsp "focus" {direction = "up";}))
        (bind "ALT + I" (dsp "focus" {direction = "down";}))
        (bind "ALT + O" (dsp "focus" {direction = "right";}))
        (bind "ALT + Left" (dsp "focus" {direction = "left";}))
        (bind "ALT + Right" (dsp "focus" {direction = "right";}))
        (bind "ALT + Up" (dsp "focus" {direction = "up";}))
        (bind "ALT + Down" (dsp "focus" {direction = "down";}))
        (bind "ALT + 1" (dsp "focus" {workspace = 1;}))
        (bind "ALT + 2" (dsp "focus" {workspace = 2;}))
        (bind "ALT + 3" (dsp "focus" {workspace = 3;}))
        (bind "ALT + 4" (dsp "focus" {workspace = 4;}))
        (bind "ALT + 5" (dsp "focus" {workspace = 5;}))
        (bind "ALT + 6" (dsp "focus" {workspace = 6;}))
        (bind "ALT + 7" (dsp "focus" {workspace = 7;}))
        (bind "ALT + 8" (dsp "focus" {workspace = 8;}))
        (bind "ALT + 9" (dsp "focus" {workspace = 9;}))
        (bind "ALT + 0" (dsp "focus" {workspace = 10;}))

        # exit
        (bind "Q" (dsp "submap" "reset"))
        (bind "Escape" (dsp "submap" "reset"))
      ];
    };
  };
}
