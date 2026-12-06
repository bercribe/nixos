{lib, ...}: let
  hypr = import ../../modules/systems/desktop/environment/hyprland/lib.nix {inherit lib;};
in {
  wayland.windowManager.hyprland.settings = {
    on = [
      (hypr.onStartWith {workspace = "1 silent";} "$TERMINAL")
      (hypr.onStartWith {workspace = "6 silent";} "firefox")
      (hypr.onStartWith {workspace = "7 silent";} "obsidian")
      (hypr.onStartWith {workspace = "8 silent";} "beeper")
      (hypr.onStartWith {workspace = "9 silent";} "$TERMINAL -e ncspot")
      (hypr.onStartWith {workspace = "10 silent";} "keepassxc")
    ];
  };
  local.waybar.compactMode = true;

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
