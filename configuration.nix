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
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    package = pkgs.kdePackages.sddm;
    theme = "sddm-astronaut-theme";
    
    settings = {
    	Output = {
		"DP-2" = "position 0,0";
	};
    };
  
    extraPackages = [
      (pkgs.sddm-astronaut.override { 
         embeddedTheme = "cyberpunk";
         themeConfig = {
            AccentColor = "#7a64f5";
         };
      })
      pkgs.kdePackages.qtmultimedia
      pkgs.kdePackages.qtsvg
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

  users.users.loqor = {
    isNormalUser = true;
    extraGroups = [ "wheel" "libvirtd" ];
    packages = with pkgs; [
      tree
    ];
  };

  services.flatpak.enable = true;

  programs.gamemode.enable = true;

  programs.neovim = {
 	enable = true;
	defaultEditor = false;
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
        "https://attic.xuyh0120.win/lantian"
        "https://cache.garnix.io"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc="
        "cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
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
    nwg-look
    hyprpicker
    grim
    grimblast
    egl-wayland
    nautilus
    zed-editor
    btop
    tty-clock
    vesktop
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
    fastfetch
    renderdoc
    yazi
    apple-cursor
    aseprite
    yt-dlp
    (prismlauncher.override {
    	jdks = [
		temurin-bin-8
		temurin-bin-17
		temurin-bin-21
		temurin-bin-25
	];
     })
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
    sddm-astronaut
  ];

  services.usbmuxd.enable = true;

  networking.firewall.allowedTCPPorts = [
	7070
	4447
	4444
  ];

  services.i2pd = {
	enable = true;
	address = "127.0.0.1";
	proto = {
		http.enable = true;
		socksProxy.enable = true;
		httpProxy.enable = true;
	};
  };

  services.openssh = {
	enable = true;
	settings.PasswordAuthentication = false;
	settings.KbdInteractiveAuthentication = false;
  };

  system.stateVersion = "25.11";
}

