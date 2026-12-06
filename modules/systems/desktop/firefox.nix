{
  pkgs,
  config,
  lib,
  local,
  ...
}: {
  programs.firefox =
    import ./firefox-base.nix {inherit pkgs lib local;}
    // {configPath = "${config.xdg.configHome}/mozilla/firefox";};

  stylix.targets.firefox.profileNames = ["mawz"];
}
