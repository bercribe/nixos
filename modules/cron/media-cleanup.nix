{
  config,
  pkgs,
  lib,
  local,
  ...
}: let
  cfg = config.local.cron.media-cleanup;
  utils = local.utils;
in {
  options.local.cron.media-cleanup.enable = lib.mkEnableOption "media cleanup";

  config = lib.mkIf cfg.enable {
    systemd.timers.media-cleanup = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = "daily";
        Unit = "media-cleanup.service";
      };
    };
    systemd.services.media-cleanup = {
      script = let
        paths = [
          "/zvault/syncthing/media/articles/"
          "/zvault/syncthing/media/vids/"
        ];
      in ''
        ${pkgs.lib.concatMapStringsSep "\n" (
            path: "${pkgs.findutils}/bin/find ${pkgs.lib.escapeShellArg path} -type f -mtime +30 -delete"
          )
          paths}
      '';
      serviceConfig = {
        Type = "oneshot";
        User = "mawz";
      };
    };
  };
}
