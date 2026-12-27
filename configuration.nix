{ config, lib, inputs, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./local-ai.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;

  boot.kernelParams = [ "pcie_aspm=off" ];

  boot.loader.systemd-boot.configurationLimit = 4;

  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "SPQR";

  networking.networkmanager.enable = true;

  security.pam.services.sddm.enableGnomeKeyring = true;

  services.resolved.enable = true;

  time.timeZone = "America/Chicago";

  virtualisation.libvirtd.enable = true;

  services.xserver.videoDrivers = ["nvidia"];

  programs.dconf.enable = true;
  
  programs.niri = {
    enable = true;
  };

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;

    extraPortals = with pkgs; [
    	xdg-desktop-portal-gnome
    	xdg-desktop-portal-gtk
    ];
  };

  services.displayManager.sddm = {
      enable = true;
      package = pkgs.kdePackages.sddm;
      theme = "${pkgs.callPackage ./gruvbox-login-theme.nix { }}/share/sddm/themes/gruvbox-login-theme";
  
      wayland = {
        enable = true;
        # Weston's kiosk shell (the default) stacks every greeter window on
        # one output, leaving the others black. KWin gives each screen its own.
        compositor = "kwin";
      };
  
      extraPackages = [
        (pkgs.callPackage ./gruvbox-login-theme.nix { })
      ];
    };
  
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  nixpkgs.config = {
  	allowUnfree = true;
  	allowInsecure = true;
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
  	wayland
  	libdecor
  	libGL
  ];

  users.users.loqor = {
    isNormalUser = true;
    extraGroups = [ "wheel" "libvirtd" "docker" ];
    packages = with pkgs; [
      tree
    ];
  };

  services.flatpak.enable = true;

  virtualisation.docker.enable = true;

  programs.gamemode.enable = true;

  programs.neovim = {
 	enable = true;
	defaultEditor = false;
  };

  programs.steam = {
  	enable = true;
  	remotePlay.openFirewall = true;
  	localNetworkGameTransfers.openFirewall = true;
  	package = pkgs.steam.override {
  		extraLibraries = pkgs': [
  			config.boot.kernelPackages.nvidia_x11
  		];
  	};
  };

  programs.gamescope = {
  	enable = true;
  };

  nix = {
    package = pkgs.lixPackageSets.stable.lix;

    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
    daemonIOSchedPriority = 7;

    settings = {
      substituters = [
        "https://cache.nixos.org?priority=10"
        "https://nix-community.cachix.org"
        "https://cache.lantian.pub/lantian"
      ];
      
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      ];

      extra-substituters = [
        "https://cache.nixos-cuda.org"
        "https://adithyagenie.cachix.org"
      ];
      
      extra-trusted-public-keys = [
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "adithyagenie.cachix.org-1:h6BSMboeVfxyrULWuRQqAyweo4AJRATekb88xotfQwc="
      ];

      auto-optimise-store = true;
      
      trusted-users = [
        "root"
        "@wheel"
      ];

      max-jobs = "auto";

      experimental-features = [ 
        "nix-command"
        "flakes" 
      ];

      system-features = ["nixos-test" "kvm" "recursive-nix" "big-parallel"];
    };
  };

  programs.obs-studio = {
  	enable = true;
        enableVirtualCamera = true;
 	plugins = with pkgs.obs-studio-plugins; [
        	droidcam-obs
        ];
  };

  services.udev.packages = with pkgs; [ yubikey-personalization  ];

  environment.systemPackages = with pkgs; [
    vim
    wget
    xwayland-satellite
    gcc
    gnumake
    tree-sitter
    direnv
    slurp
    sameboy
    cmatrix
    freerdp
    nwg-look
    hyprpicker
    grim
    ffmpeg
    grimblast
    egl-wayland
    nautilus
    zed-editor
    v4l-utils
    jmc2obj
    btop-cuda
    sbctl
    tty-clock
    ckan
    inputs.blender-cuda.packages.${pkgs.stdenv.hostPlatform.system}.blender-with-cuda-unstable
    equibop
    kitty
    wofi
    gtk3
    gtk4
    zig
    zip
    unzip
    git
    playerctl
    waybar
    pavucontrol
    pulseaudio
    winboat
    fastfetch
    renderdoc
    yazi
    apple-cursor
    aseprite
    yt-dlp
    eza
    micro-with-wl-clipboard
    lazygit
    nh
    cmake
    gh
    github-copilot-cli
    zenity
    p7zip
    protontricks
    wineWow64Packages.stable
    winetricks
    vlc
    qbittorrent
    baobab
    alsa-utils
    libreoffice
    movim    
    audacity
    helix
    eclipses.eclipse-java
    claude-code
    wl-clipboard
    wl-clip-persist
    orca-slicer
    yubikey-manager
    yubikey-personalization
    element-desktop
    revolt-desktop
    github-desktop
    qlcplus
    dosbox
    virt-manager
    qemu
    libfido2
    rpcs3
    dolphin-emu
    jdk17
    jdk21
    jdk25
    jq
    kdePackages.kdenlive
    kdePackages.kpat
    kdePackages.koko
    kdePackages.kalk
    kdePackages.krecorder
    kdePackages.kmail
    kdePackages.qtmultimedia
    kdePackages.kolourpaint
    kdePackages.isoimagewriter
  ];

  services.usbmuxd.enable = true;

  networking.firewall.allowedTCPPorts = [
	7070
	4447
	4444
  ];

  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
    #"emSign ECC Root CA - G3"
  ];

  services.i2pd = {
	enable = true;
  };

  services.openssh = {
	enable = true;
	settings.PasswordAuthentication = false;
	settings.KbdInteractiveAuthentication = false;
  };

  system.stateVersion = "25.11";
}

