{lib, ...}: let
  hypr = import ../../modules/systems/desktop/environment/hyprland/lib.nix {inherit lib;};
in {
  wayland.windowManager.hyprland.settings = let
    main = "desc:Dell Inc. AW3423DWF 1YVF2S3";
    top = "desc:Ancor Communications Inc ROG PG279Q K5LMQS058625";
  in {
    monitor = lib.mkForce [
      {
        output = main;
        mode = "highrr";
        position = "0x0";
        scale = 1;
      }
      {
        output = top;
        mode = "preferred";
        position = "440x-1440";
        scale = 1;
      }
    ];
    config.cursor = {
      no_hardware_cursors = true;
    };
    workspace_rule = [
      {
        workspace = "1";
        monitor = main;
        default = true;
      }
      {
        workspace = "2";
        monitor = main;
      }
      {
        workspace = "3";
        monitor = main;
      }
      {
        workspace = "4";
        monitor = main;
      }
      {
        workspace = "5";
        monitor = main;
      }
      {
        workspace = "6";
        monitor = top;
        default = true;
      }
      {
        workspace = "7";
        monitor = top;
      }
      {
        workspace = "8";
        monitor = top;
      }
      {
        workspace = "9";
        monitor = top;
      }
      {
        workspace = "10";
        monitor = top;
      }
    ];
    on = [
      (hypr.onStartWith {workspace = "1 silent";} "$TERMINAL")
      (hypr.onStartWith {workspace = "6 silent";} "glide")
      (hypr.onStartWith {workspace = "6 silent";} "obsidian")
      (hypr.onStartWith {workspace = "7 silent";} "beeper")
      (hypr.onStartWith {workspace = "7 silent";} "$TERMINAL -e ncspot")
      (hypr.onStartWith {workspace = "10 silent";} "keepassxc")
    ];
  };

  programs.waybar.settings.mainBar."hyprland/workspaces"."format-icons" = lib.mkForce {
    "1" = "";
    "2" = "";
    "6" = "";
    "7" = "";
    "10" = "";
    "urgent" = "";
    "active" = "";
    "default" = "";
  };

  programs.lf.keybindings = {
    gr = "cd /zrust";
    gs = "cd /zsolid";
  };

  local.yazi.keybinds = {
    goto-zsolid = {
      bind = ["g" "z" "s"];
      command = "cd /zsolid";
    };
    goto-zrust = {
      bind = ["g" "z" "r"];
      command = "cd /zrust";
    };
    goto-libraries = {
      bind = ["g" "s" "l"];
      command = "cd /zsolid/syncthing/libraries";
    };
  };

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "23.11";
}
