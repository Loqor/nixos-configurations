{ inputs, config, pkgs, ... }:

let
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.system};
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "loqor";
  home.homeDirectory = "/home/loqor";

  nixpkgs.config.allowUnfree = true;
  
  fonts.fontconfig.enable = true;

  services.gnome-keyring.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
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
    # dina-font
    # proggyfonts
    steam
    blockbench
    # for IntelliJ
    (callPackage ./idea.nix {})
    
    # Gnome Keyring
    gcr

    # Hytale
    inputs.hytale-launcher.packages.${pkgs.system}.default
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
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

  # Let Home Manager install and manage itself.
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
