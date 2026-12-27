# `man home-configuration.nix` to view configurable options
{
  pkgs,
  config,
  local,
  ...
}: {
  imports = [
    ./firefox.nix
    ./glide.nix
    ../helpers/sops.nix
  ];

  # model for mutable config files:
  # systemd.user.tmpfiles.rules = let
  #   conf = lib.generators.toINI {} {
  #     example.conf = true;
  #   };
  #   escapedConf = with lib; concatStringsSep "\\n" (splitString "\n" conf);
  # in [
  #   "f+ ${config.home.homeDirectory}/.config/dir/file.ini 644 mawz users - ${escapedConf}"
  # ];

  programs.dircolors = {
    enable = true;
    settings = {
      OTHER_WRITABLE = "30;46";
    };
  };

  programs.keepassxc = {
    enable = true;
    settings = {
      Browser.Enabled = true;
      FdoSecrets.Enabled = true;
      FdoSecrets.UnlockBeforeSearch = false;
      General = {
        AutoGeneratePasswordForNewEntries = true;
        ConfigVersion = 2;
      };
      GUI = {
        ApplicationTheme = "dark";
        ShowTrayIcon = true;
        TrayIconAppearance = "colorful";
      };
    };
  };

  programs.vscodium = {
    enable = true;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      bbenoist.nix
      ms-vscode-remote.remote-ssh
    ];
  };

  programs.imv = {
    enable = true;
    settings = {
      options.background = "checks";
      binds = {
        bb = "background 000000";
        bw = "background ffffff";
        bc = "background checks";
      };
    };
  };

  programs.mpv = {
    enable = true;
    config.sub-auto = "fuzzy";
  };

  programs.spotify-player = {
    enable = true;
    settings = {
      notify_timeout_in_secs = 10;
    };
  };

  sops.secrets.karakeep = {};
  programs.karatui = {
    enable = true;
    settings = {
      url = local.utils.serviceUrl "karakeep";
      api_key_path = config.sops.secrets.karakeep.path;
      default_list_id = "ivmnikdds455unndi4nuyoah";
    };
  };

  sops.secrets.karakeep = {
    path = "/home/mawz/.config/karakeep/api_key";
  };
  sops.secrets.miniflux = {
    path = "/home/mawz/.config/miniflux/api_key";
  };
  sops.secrets.readeck = {
    path = "/home/mawz/.config/readeck/api_key";
  };
  xdg.configFile."miniflux/url" = {
    text = local.utils.serviceUrl "miniflux";
  };
  xdg.configFile."readeck/url" = {
    text = local.utils.serviceUrl "readeck";
  };

  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.everforest-gtk-theme;
      name = "Everforest-Dark";
    };
  };

  # default apps
  xdg = {
    mimeApps = let
      associations = config.local.constants.mime-types.associations;
    in {
      enable = true;
      defaultApplications = associations;
      associations.added = associations;
    };
    desktopEntries = {
      spotify_player = {
        name = "Spotify Player";
        exec = "spotify_player";
        terminal = true;
      };
    };
  };
  # home manager keeps reordering these entries, backing up the old version,
  # then refusing to delete the backup automatically.
  # just force overwrite
  xdg.configFile."mimeapps.list".force = true;
}
