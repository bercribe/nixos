{
  config,
  lib,
  ...
}: let
  cfg = config.local.microvm-client;
  vms = import ./vms.nix;
in {
  options.local.microvm-client = with lib; {
    enable = mkEnableOption "microvm SSH client config";
  };

  config = lib.mkIf cfg.enable {
    programs.ssh.settings = lib.mapAttrs' (name: vm:
      lib.nameValuePair "${name}-microvm" {
        HostName = vm.ipAddress;
        StrictHostKeyChecking = "no";
        UserKnownHostsFile = "/dev/null";
      })
    vms;

    programs.vma = {
      enable = true;
      host = "sources-microvm";
    };
  };
}
