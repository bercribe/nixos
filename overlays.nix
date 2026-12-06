{
  nixpkgs-unstable,
  errata,
  glide,
  karatui,
  ...
}: [
  errata.overlays.default

  (final: prev: let
    unstablePackages = [
      "netwatch"
      "obsidian"
    ];
    unstableOverlay = builtins.listToAttrs (map (package: {
        name = package;
        value = final.unstable.${package};
      })
      unstablePackages);
  in
    {
      unstable = import nixpkgs-unstable {
        inherit (final.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
    }
    // unstableOverlay)

  (final: prev: {
    glide = glide.packages.${final.stdenv.hostPlatform.system}.default;

    # personal-packages
    karatui = karatui.packages.${final.stdenv.hostPlatform.system}.default;

    # local packages
    yaziPlugins =
      prev.yaziPlugins
      // {
        mux = final.callPackage ./pkgs/yazi/mux.nix {};
      };

    # album art - currently broken
    # ncspot = prev.ncspot.override (prev: {
    #   withCover = true;
    # });

    # prevent file browser from hijacking default FileChooser status
    thunar = prev.thunar.overrideAttrs (prev: {
      postFixup = ''
        rm -r $out/share/dbus-1
      '';
    });

    waybar = prev.waybar.override (prev: {
      withMediaPlayer = true;
      runTests = false;
    });
  })
]
