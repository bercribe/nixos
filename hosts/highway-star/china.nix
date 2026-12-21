{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ../../modules/systems/network/mullvad.nix
  ];

  specialisation.china = {
    configuration = {
      environment.variables.NIXOS_SPECIALISATION = "china";

      time.timeZone = lib.mkForce "Asia/Shanghai";

      users.users.mawz.packages = [
        (pkgs.writeShellScriptBin "cvpn" ''
          nmcli connection up home-lan
          mullvad connect
        '')
        (pkgs.writeShellScriptBin "hotspot" ''
          mullvad disconnect
          wifi switch whitesnake
        '')
      ];

      local.network.mullvad.enable = true;
    };
  };
}
