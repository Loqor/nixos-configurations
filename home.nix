{ inputs, config, pkgs, ... }:

let
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.username = "loqor";
  home.homeDirectory = "/home/loqor";
  
  fonts.fontconfig.enable = true;

  services.gnome-keyring.enable = true;

  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    nerd-fonts.adwaita-mono
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    font-awesome
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    steam
    blockbench
    (callPackage ./idea.nix {})    
    gcr
    inputs.hytale-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  imports = [
	inputs.zen-browser.homeModules.beta
        inputs.spicetify-nix.homeManagerModules.default
  ];

  programs.zen-browser.enable = true;
  programs.spicetify = {
  	enable = true;
	
	enabledCustomApps = with spicePkgs.apps; [
		marketplace
	];
	
	theme = spicePkgs.themes.catppuccin;
	colorScheme = "mocha";

  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/loqor/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  programs.home-manager.enable = true;

  home.pointerCursor = {
  	gtk.enable = true;
	name = "macOS";
	package = pkgs.apple-cursor;
	size = 24;
  };

  home.shell.enableFishIntegration = true;

  programs = {
	direnv = {
		enable = true;
		enableFishIntegration = true;
		nix-direnv.enable = true;
	};	
  };

  programs.fish = {
	enable = true;
	
	interactiveShellInit = "fastfetch";
	shellAliases = {
		ls = "eza";
		os-clean = "nh clean all && sudo journalctl --vacuum-time=7d";
		os-build = "nh os switch";
		fixidea="cd ~/.var/app/com.jetbrains.IntelliJ-IDEA-Ultimate/config/JetBrains/ && rm .lock";
	};
	functions = {
		fish_prompt = ''
		  set_color cyan
		  echo (prompt_pwd)
		  set_color blue
		  echo -n '❱ '
		  set_color normal
		'';
	};
  };
}
