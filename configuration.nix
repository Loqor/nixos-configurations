{ config, lib, inputs, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;

  # limit amount of generations
  boot.loader.systemd-boot.configurationLimit = 4;

  # Allow NTFS
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "SPQR"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Enable gnome keyring on startup
  security.pam.services.sddm.enableGnomeKeyring = true;

  # set resolve
  services.resolved.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Start SSH Agent
  # programs.ssh.startAgent = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  virtualisation.libvirtd.enable = true;
  # virtualisation.vmware.host.enable = true;

  # Enable Wayland
  services.xserver.videoDrivers = ["nvidia"];

  programs.dconf.enable = true;
  
  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Enable Niri (FUCK VAXRY OH MY GOD HES HORRIBLE)
  programs.niri = {
    enable = true;
  };

  # XDG PORTAL I SUMMON THEE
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

  # Bluetooth shii
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.allowInsecure = true;  
  
  # Enable sound.
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.loqor = {
    isNormalUser = true;
    extraGroups = [ "wheel" "libvirtd" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
  };

  services.flatpak.enable = true;

  programs.gamemode.enable = true;

  programs.neovim = {
 	enable = true;
	defaultEditor = true;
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

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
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
    # kdePackages.dolphin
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

    # Claude Code
    claude-code
    
    wl-clipboard
    orca-slicer

    yubikey-manager
    yubikey-personalization

    # FALLOUT???
    fallout-ce
    fallout2-ce

    # FUCK Element
    element-desktop

    # nheko aaand its compromised
    fluffychat
    revolt-desktop

    github-desktop
    qlcplus

    # VM
    dosbox
    virt-manager
    qemu
    libfido2
    
    # Emulators
    rpcs3
    dolphin-emu

    # Java versions
    jdk17
    jdk21
    jdk25

    # Json parsing
    jq

    # KDE packages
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

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
	enable = true;
	settings.PasswordAuthentication = false;
	settings.KbdInteractiveAuthentication = false;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.11"; # Did you read the comment?

}

