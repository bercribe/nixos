{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.local;
in {
  imports = [
    ./file-actions.nix
    ./nono.nix
    ./tmux.nix
    ./vim.nix
    ./yazi.nix
    ./zsh.nix
    ../../../constants
  ];

  options.local = with lib;
  with types; {
    packages.includeScripts = mkEnableOption "scripts";
  };

  config = {
    home.packages = let
      packages = config.local.constants.packages;
    in
      packages.core ++ (lib.optionals cfg.packages.includeScripts packages.scripts);

    home.sessionVariables = {
      # colored man pages
      MANROFFOPT = "-P -c";
      MANPAGER = "less --use-color -Dd+r -Du+b";
    };

    home.shellAliases = {
      cat = "bat";
      cd = "z";
      diff = "delta";
    };

    # shell integrations
    programs.fzf = {
      enable = true;
      historyWidget.command = "";
    };
    programs.zoxide.enable = true;
    programs.atuin = {
      enable = true;
      flags = [
        "--disable-up-arrow"
      ];
      settings = {
        inline_height = 16;
      };
      # improves performance on zfs systems
      daemon.enable = true;
    };
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    programs.devenv.enable = true;
    programs.secretspec = {
      enable = true;
      package = config.programs.devenv.package;
      settings = {
        defaults = {
          provider = "sops";
          profile = "development";
        };
      };
    };

    programs.delta = {
      enable = true;
      package = pkgs.delta;
      enableGitIntegration = true;
      options = {
        features = "decorations";
        decorations = {
          file-decoration-style = "none";
          file-style = "bold yellow ul";
          hunk-header-decoration-style = "none";
        };
      };
    };

    local.programs.nono = {
      enable = true;
      pi.allowedDirs = ["~/sources"];
    };
    programs.sfx = {
      enable = true;
      sounds = let
        assets = ../../../assets;
      in {
        failure = assets + /failure.mp3;
        ringaling = assets + /ringaling.mp3;
        success = assets + /success.mp3;
      };
    };

    # Let Home Manager install and manage itself.
    programs.home-manager.enable = true;
  };
}
