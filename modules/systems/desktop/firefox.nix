{
  pkgs,
  config,
  lib,
  local,
  ...
}: let
  mozillaAddon = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";
in {
  programs.firefox =
    lib.recursiveUpdate
    (import ./firefox-base.nix {inherit pkgs lib local;})
    {
      configPath = "${config.xdg.configHome}/mozilla/firefox";
      policies.ExtensionSettings."{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
        installation_mode = "normal_installed";
        install_url = mozillaAddon "vimium-ff";
        default_area = "menupanel";
      };
    };

  stylix.targets.firefox.profileNames = ["mawz"];
}
