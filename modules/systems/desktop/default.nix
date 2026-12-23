{
  config,
  pkgs,
  lib,
  local,
  ...
}: let
  utils = local.utils;
in {
  imports = [
    ../common.nix
    ../hardware/bluray.nix
    ../network/mount.nix
    ./environment/hyprland
    ./keyboard.nix
  ];

  home-manager.users.mawz = {
    imports = [./home.nix];
  };

  # Secrets
  sops.secrets = {
    syncoid-ssh = {
      owner = config.services.syncoid.user;
      key = "${config.networking.hostName}/ssh";
    };
    keepass-keyfile = {
      owner = "mawz";
      path = "/home/mawz/.config/keepassxc/keepassxc.key";
    };
  };

  # Config
  local.rclone.enable = true;
  local.services.syncthing-base.enable = true;

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;

    # send sound to multiple devices
    extraConfig.pipewire-pulse."50-combine-sink" = {
      "pulse.cmd" = [
        {
          cmd = "load-module";
          args = "module-combine-sink";
        }
      ];
    };
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # User env
  environment.systemPackages = config.local.constants.packages.system-desktop;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mawz = {
    extraGroups = [
      "dialout" # required for bluetooth in steam VR
      "scanner"
      "wireshark"
    ];
    packages = config.local.constants.packages.user-desktop;
  };

  # program defaults
  xdg = {
    # fixes issue where some applications would not open `lf` in its own window
    # disabling because it interferes with normal mimetype operation,
    # popping open a picker when it already has a default set
    # portal.xdgOpenUsePortal = true;
    terminal-exec = {
      enable = true;
      settings = {
        default = [
          "foot.desktop"
        ];
      };
    };
    mime = let
      associations = config.local.constants.mime-types.associations;
    in {
      enable = true;
      defaultApplications = associations;
      addedAssociations = associations;
    };
  };

  # Set defaults
  environment.variables = with pkgs;
  with lib; {
    BROWSER = getExe glide;
    EDITOR = "nvim"; # need to use the proper version on the path
    OPENER = "${getExe handlr} open";
    SHELL = getExe zsh;
    TERMINAL = getExe foot;
  };

  # Hardware

  hardware.keyboard.qmk.enable = true;

  # Programs

  # Agent forwarding
  programs.ssh.startAgent = true;

  programs.wireshark.enable = true;

  # to use these, add launch options to game in steam:
  # `gamemoderun %command%` - improves performance
  # `mangohud %command%` - fps monitor
  # `gamescope %command%` - helps with resoltion issues sometimes
  # to resolve issues with steam VR, run this:
  # `sudo setcap CAP_SYS_NICE+ep ~/.local/share/Steam/steamapps/common/SteamVR/bin/linux64/vrcompositor-launcher`
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;

  # Services

  # Systemd service notifications
  systemd.services."notify-failed@" = {
    description = "Logs failures to be reported by user service";
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      reason=$(journalctl -n 1 -g error -o cat -u $1)
      ${pkgs.util-linux}/bin/logger -t journal-notify "Job for '$1' failed: $reason"
    '';
    scriptArgs = "%i";
  };
  systemd.user.services.notify-user = {
    description = "Systemd service journal entry notification service";
    after = ["network.target"];
    wantedBy = ["default.target"];
    serviceConfig = {
      Type = "simple";
    };
    script = ''
      journalctl -f -t journal-notify -o cat | while read -r line; do
        ${pkgs.libnotify}/bin/notify-send "Systemd service failure" "$line"
      done
    '';
  };

  local.cron.disk-monitor.headless = false;

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Printing
  # Enable CUPS to print documents.
  # Manage at http://localhost:631/
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-browsed
      cups-brother-hll2350dw
    ];
  };
  # Auto network discovery
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  # Scanning
  hardware.sane.enable = true;

  # USB drive automount
  services.udisks2 = {
    enable = true;
    mountOnMedia = true;
  };

  # ZFS snapshots and replication
  services.sanoid = {
    enable = true;
    templates.default = {
      autosnap = true;
      autoprune = true;
      hourly = 36;
      daily = 30;
      monthly = 3;
    };
    datasets = {
      "${
        if config.local ? disko.zpoolName
        then config.local.disko.zpoolName
        else "zpool"
      }/home" = {
        useTemplate = ["default"];
        recursive = true;
      };
    };
  };
  # need to `sudo zfs allow -u <user> change-key,compression,create,mount,mountpoint,receive,rollback zvault/hosts`
  # for initial sync,
  # then `sudo zfs unallow -u <user> change-key,compression,create,mount,mountpoint,receive,rollback zvault/hosts`
  # and finally `sudo zfs allow -u <user> compression,mountpoint,create,mount,receive,rollback zvault/hosts/<host>`
  # remember to update sanoid rules!
  # https://github.com/jimsalterjrs/sanoid/wiki/Syncoid#running-without-root
  #
  # troubleshooting:
  # error: cannot receive resume stream: destination zvault/hosts/heavens-door contains partially-complete state from "zfs receive -s"
  # solution: sudo zfs receive -A zvault/hosts/heavens-door
  services.syncoid = let
    hostName = config.networking.hostName;
  in {
    enable = true;
    sshKey = config.sops.secrets.syncoid-ssh.path;
    commands = {
      "${
        if config.local ? disko.zpoolName
        then config.local.disko.zpoolName
        else "zpool"
      }/home" = {
        recursive = true;
        target = "${hostName}@${utils.hostDomain "super-fly"}:zvault/hosts/${hostName}";
      };
    };
    service = {
      onFailure = ["notify-failed@%n.service"];
      serviceConfig = {
        # prevent transient errors from DNS resolution failures
        Restart = "on-failure";
        RestartSec = 10;
        RestartMode = "direct";
      };
      unitConfig = {
        StartLimitBurst = 3;
        StartLimitInterval = 60;
      };
    };
  };
}
