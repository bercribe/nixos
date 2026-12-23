{
  pkgs,
  lib,
  ...
}: let
  # note: don't forget to follow RSS feeds for packages of interest
  core = with pkgs; [
    bat # better cat
    broot # better tree
    cht-sh # cheat sheet
    croc # file sending util
    doggo # better dig
    dua # disk usage analyzer
    duf # better df
    entr # run command when files change
    fd # better find
    fq # jq for binary files
    fzf # fuzzy find
    git # version control
    gron # grepable json
    hexyl # hex viewer
    jless # interactive json viewer
    jq # json formatter
    jujutsu # version control
    lazygit # git tui
    moreutils # extra coreutils
    nono # agent sandbox
    procs # better ps
    pv # pipe viewer
    python3 # scripting
    ripgrep # file content search
    ripgrep-all # ripgrep on PDFs, etc
    sd # better sed
    tcpdump # network sniffer
    tmux # terminal multiplexer
    tree # directory tree
    unzip # zip extractor
    up # interactive pipe builder
    wget # network util
    yazi # terminal file manager
    yq # jq for yaml and xml
    zip # zip compressor
  ];
  # the following packages would be in `core`
  # if they didn't conflict with the wrapped versions in home manager
  hmConflicts = with pkgs; [
    delta # better diff
    neovim # text editor
  ];

  scripts = with pkgs.errata; [
    ago
    bb
    catbin
    copy
    cpath
    ding
    file-actions
    genpass
    git-branch
    git-commit
    git-mk-remote
    git-resync
    gtgh
    hoy
    httpstatus
    line
    make-shell
    markdownquote
    murder
    myip
    nato
    opn
    pasta
    pastas
    pi-sync
    post
    pr-review
    rn
    running
    scratch
    serveit
    session-tool
    shrinkvid
    speak
    straightquote
    tempe
    timer
    timers
    tmux-move-pane
    trash
    tryna
    tsl
    twl
    url
    vman
    waitfor
    wherebin
    wifi
  ];
in {
  options.local.constants.packages = with lib;
  with types; {
    core = mkOption {
      type = listOf package;
      description = "Core packages";
    };
    scripts = mkOption {
      type = listOf package;
      description = "User defined scripts";
    };
    system = mkOption {
      type = listOf package;
      description = "Installed as system packages on all systems";
    };
    user = mkOption {
      type = listOf package;
      description = "Installed as user packages on all systems";
    };
    system-desktop = mkOption {
      type = listOf package;
      description = "Installed as system packages on GUI systems";
    };
    user-desktop = mkOption {
      type = listOf package;
      description = "Installed as user packages on GUI systems";
    };
  };

  config.local.constants.packages = with pkgs; {
    inherit core scripts;

    system =
      [
        lzop # compression with syncoid
        mbuffer # buffering with syncoid
        rclone # network file mounts
        usbutils # lsusb
      ]
      ++ core ++ hmConflicts ++ scripts;

    system-desktop = [
      libnotify # desktop notification util
      wl-clipboard # clipboard
    ];

    user =
      [
        alejandra # nix formatter
        amdtop # top for AMD GPUs
        bandwhich # network utilization tui
        bluetui # bluetooth device tui
        btop # performance visualizer
        chafa # terminal image viewer
        devenv # nix based developer environments
        difftastic # syntax aware diff
        exiftool # image metadata
        eza # better ls
        fastfetch # system info
        ffmpeg # video utilities
        gh # github cli
        ghgrab # github downloader tui
        glab-tui # tui for github
        glow # cli markdown renderer
        glslviewer # live fragment shader renderer
        grex # regex builder
        hledger # ledger accounting tool
        hledger-ui # hledger tui
        hyperfine # benchmarking util
        isd # systemd TUI
        just # command runner
        lazyrsync # tui for rsync
        lm_sensors # hardware measurements
        mcat # CLI image / document viewer
        mosh # mobile shell
        mtr # ping + traceroute
        netwatch # network diagnostics TUI
        nh # nix helper
        nix-inspect # nix env tui explorer
        restic # backup tool
        snitch # nicer netstat
        sops # secrets management
        termsvg # record terminal as SVG
        usbtree # interactive lsusb
        whosthere # lan discovery tui
        wikiman # CLI docs
        wireguard-tools # wireguard debug
        wol # wake on lan
      ]
      ++ (with errata; [
        check-sync-conflicts # syncthing conflict viewer
        mirror # convenience mount util
        mktrash # fixes gio trash
        resolve-sync-conflicts # syncthing conflict resolver
        snippets # configurable text snippets
        vma # quick connect to VM agent
        zfs-hist # zfs version browser
      ]);

    user-desktop =
      # GUI
      # the following packages shadow their home manager alternatives,
      # which wrap policies into the package def
      # firefox # browser
      # glide # vim flavored firefox
      [
        anki # SRS app
        audacity # audio software
        beeper # universal chat
        beeref # reference image viewer
        blender # 3D modeling
        bs-manager # mod manager for beat saber
        chromium # browser
        czkawka # deduping util
        darktable # photo editor
        discord # voice chat
        elektroid # elektron transfer
        foot # terminal
        gale # thunderstore mod manager
        ghostty # terminal
        gimp # photo editor
        godot_4 # game engine
        handbrake # video transcoding
        imagemagick # image viewer
        imv # image viewer
        inkscape # svg editor
        jupyter # python notebook
        keepassxc # password manager
        libation # audible audiobook manager
        libreoffice # office tools
        localsend # file sending utility
        makemkv # blu-ray ripper
        mangohud # fps overlay
        mpv # video player
        obs-studio # screen recording
        obsidian # PKM tool
        pavucontrol # sound control
        pdfarranger # simple pdf editor
        rapid-photo-downloader # SD card export
        thunar # file browser
        wineWow64Packages.waylandFull # windows game emulator
        wireshark # network analyzer
        xivlauncher # ffxiv
        zathura # pdf viewer
        zoom-us # video conferencing
      ]
      # CLI
      ++ [
        cava # audio visualizer
        deploy-rs # declarative deployments
        ffsubsync # sync subtitles with video
        gtypist # typing tutor
        handlr-regex # better xdg-open
        karatui # karakeep TUI
        ncspot # spotify TUI
        ollama # local LLM
        pandoc # conversion util
        qmk # keyboard firmware
        ttyper # typing speed test
        typst # document editor
        wev # shows keyboard inputs
        yt-dlp # youtube downloader
        zbar # QR code utils
      ]
      ++ (with errata; [
        boop # indicate command success or failure
        dl-vids # batch video download util
        encrypt-pdf # simple pdf util
        epub-clean # ebook utility
        generate-pod # TTS on readeck articles
        getpod # downoad video as podcast
        getsong # download song
        getsubs # download subtitles
        minic # miniflux utilities
        notification # system notification utility
        oo # open obsidian
        printdoc # CLI convenience
        removeexif # strips exif from jpegs
        sandbox # convenience util for code sandbox
        save-links # bulk readeck link saving
        sfx # play sound effect
        timed-reference # drawing helper
        tunes # play music in dir
      ]);
  };
}
