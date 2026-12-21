# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  lib,
  config,
  local,
  inputs,
  ...
}: {
  imports = let
  in [
    ../cron
    ../services
    ./helpers/local-healthchecks.nix
    ./helpers/sops.nix
    ./home/stylix.nix
    ./microvm
    ./network/rclone.nix
    ./network/ssh-client.nix
    ./network/ssh-server.nix
  ];

  home-manager.users.mawz = {
    imports = [./home];
  };

  # Config

  # Flakes + pipes
  nix.settings.experimental-features = ["nix-command" "flakes" "pipe-operators"];
  # needed for devenv automatic cache management
  nix.settings.trusted-users = ["root" "mawz"];

  nix.gc.automatic = true;
  nix.optimise.automatic = true;

  # stable reference for `nix shell`
  nix.registry.stable.flake = inputs.nixpkgs;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Bootloader.
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.grub.configurationLimit = 5;

  # Networking
  # Pick only one of the below networking options.
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.
  # networking.wireless.enable = true;      # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Set your time zone.
  time.timeZone = lib.mkDefault "America/Los_Angeles";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_GB.UTF-8"; # start week on Monday
  };

  # Configure keymap in X11
  services.xserver.xkb.layout = "us";
  console.keyMap = "us";

  # User env
  nixpkgs.overlays = import ../../overlays.nix inputs;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = config.local.constants.packages.system;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mawz = {
    isNormalUser = true;
    description = "mawz";
    extraGroups = [
      "networkmanager"
      "wheel" # Enable ‘sudo’ for the user.
      "ledger"
    ];
    packages = config.local.constants.packages.user;
  };

  # Home manager
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # fixes issue where login can fail due to home-manager
    backupFileExtension = "backup";
    extraSpecialArgs = {inherit local;};
  };

  environment.variables.SOPS_AGE_KEY_FILE = config.sops.age.keyFile;
  environment.enableAllTerminfo = true;

  # Programs

  # To fix database error, run:
  # sudo -i
  # nix-channel --update
  programs.command-not-found.enable = false;
  # Alternate command-not-found functionality for flakes
  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.nix-index-database.comma.enable = true;

  # shell
  programs.zsh.enable = true;
  environment.pathsToLink = ["/share/zsh"]; # for completions

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  programs.bandwhich.enable = true;

  # Services

  local.cron.disk-monitor.enable = true;

  # Firmware updater - `fwupdmgr update`
  services.fwupd.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;
}
