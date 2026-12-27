{
  description = "A NixOS configuration flake";

  inputs = {
    secrets = {
      url = "git+ssh://git@github.com/bercribe/secrets.git";
      flake = false;
    };

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:nixos/nixos-hardware";

    # nix extensions
    deploy-rs.url = "github:serokell/deploy-rs";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    microvm.inputs.nixpkgs.follows = "nixpkgs-unstable";
    microvm.url = "github:microvm-nix/microvm.nix";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    nix-index-database.url = "github:nix-community/nix-index-database";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix/release-26.11";

    # my packages
    errata = {
      url = "github:bercribe/errata";
      # url = "path:/home/mawz/sources/public/errata";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    karatui = {
      url = "github:bercribe/karatui";
      # url = "path:/home/mawz/sources/karatui";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # other packages
    paisa = {
      url = "github:ananthakumaran/paisa";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    glide = {
      url = "github:glide-browser/glide.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    self,
    deploy-rs,
    disko,
    errata,
    glide,
    home-manager,
    karatui,
    microvm,
    nix-index-database,
    nixos-hardware,
    nixpkgs,
    paisa,
    sops-nix,
    stylix,
    ...
  } @ inputs: let
    homeInstaller = import ./installers/home.nix;

    systems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    forAllSystems = nixpkgs.lib.genAttrs systems;

    homeModules = [
      sops-nix.homeModules.sops
      karatui.homeModules.karatui
      errata.homeModules.file-actions
      errata.homeModules.mirror
      errata.homeModules.oo
      errata.homeModules.session-tool
      errata.homeModules.sfx
      errata.homeModules.snippets
      errata.homeModules.vma
      glide.homeModules.default
    ];
  in {
    nixosConfigurations = let
      commonModules = [
        home-manager.nixosModules.home-manager
        disko.nixosModules.disko
        nix-index-database.nixosModules.default
        sops-nix.nixosModules.sops
        stylix.nixosModules.stylix
        microvm.nixosModules.host
        ./constants
        ./local-args
      ];

      makeConfig = {
        system,
        hostname,
        properties,
      }: let
        specialArgs = {inherit inputs;};
        extraModules = properties.extraModules or [];
      in {
        name = hostname;
        value = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules =
            commonModules
            ++ [
              ./hosts/${hostname}/configuration.nix
            ]
            ++ extraModules
            ++ [
              {
                home-manager.sharedModules = homeModules;
              }
            ];
        };
      };
      makeConfigs = system: hosts: (builtins.listToAttrs (map (hostname:
        makeConfig {
          inherit system hostname;
          properties = hosts.${hostname};
        }) (builtins.attrNames hosts)));

      x86Linux = let
        system = "x86_64-linux";
      in
        makeConfigs system {
          heavens-door = {};
          highway-star.extraModules = [
            nixos-hardware.nixosModules.framework-11th-gen-intel
          ];
          judgement = {};
          moody-blues = {};
          super-fly.extraModules = [
            {
              nixpkgs.overlays = [
                (final: prev: {
                  paisa-cli = paisa.packages.${system}.default;
                })
              ];
            }
          ];
        };
      aarchLinux = let
        system = "aarch64-linux";
      in
        (makeConfigs system {
          echoes = {};
        })
        // {
          hetzner-cloud = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = {nixosVersion = import ./version.nix;};
            modules = [
              disko.nixosModules.disko
              ./installers/hetzner/configuration.nix
            ];
          };
        };
    in
      x86Linux // aarchLinux;

    homeConfigurations = let
      nixos = self.nixosConfigurations;
      makeConfig = hostname: {
        name = "mawz@${hostname}";
        value.config = nixos.${hostname}.config.home-manager.users.mawz;
      };
    in
      builtins.listToAttrs (map makeConfig [
        "heavens-door"
        "highway-star"
        "judgement"
        "moody-blues"
        "super-fly"
        "echoes"
      ]);

    # portable dev environment
    homeModules = let
      minimal = import ./modules/systems/home/minimal.nix;
    in {
      default = minimal;
      inherit minimal;
    };
    apps = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      install = {
        type = "app";
        program = "${pkgs.writeShellScript "install" (homeInstaller system)}";
      };
    });
    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      minimal = pkgs.mkShell {
        shellHook = ''
          home=$HOME
          export HOME=$TMP
          export PATH=$TMP/.nix-profile/bin:$PATH
          ${homeInstaller system}
          export HOME=$home
        '';
      };
    in {
      default = minimal;
      inherit minimal;
    });

    deploy.nodes.echoes = let
      system = "aarch64-linux";
      pkgs = import nixpkgs {inherit system;};
      deployPkgs = import nixpkgs {
        inherit system;
        overlays = [
          deploy-rs.overlays.default
          (self: super: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              lib = super.deploy-rs.lib;
            };
          })
        ];
      };
    in {
      hostname = "echoes.${(import (inputs.secrets + /nix)).personal-domain}";
      profiles.system = {
        user = "root";
        sshUser = "mawz";
        path = deployPkgs.deploy-rs.lib.activate.nixos self.nixosConfigurations.echoes;
      };
    };
  };
}
