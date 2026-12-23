{ inputs, lib, config, pkgs, ... }:

let
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in

let
  opencodeConfig = pkgs.writeText "opencode.json" ''
    {
      "$schema": "https://opencode.ai/config.json",
      "provider": {
        "ollama": {
          "npm": "@ai-sdk/openai-compatible",
          "options": {
            "baseURL": "http://localhost:11434/v1"
          },
          "models": {
            "qwen2.5:7b-16k":        { "name": "[LOCAL] - Qwen | General" },
            "qwen3:8b-16k":          { "name": "[LOCAL] - Qwen+ | Reasoning" },
            "deepseek-r1:8b-16k":    { "name": "[LOCAL] - DeepSeek | Analysis" },
            "mistral-small:22b-16k": { "name": "[LOCAL] - Mistral | General (Heavy)" },
            "gemma3:12b-16k":        { "name": "[LOCAL] - Gemma | General" },
            "mistral-nemo:12b-16k":  { "name": "[LOCAL] - Nemo | General" },
            "aya-expanse:8b-16k":    { "name": "[LOCAL] - Aya | Translation" },
            "qwen2.5-coder:7b-16k":  { "name": "[LOCAL] - Qwen Coder | Code" }
          }
        }
      },
      "model": "ollama/qwen2.5:7b-16k",
      "mcp": {
        "searxng": {
          "type": "local",
          "command": ["npx", "-y", "mcp-searxng"],
          "enabled": true,
          "environment": {
            "SEARXNG_URL": "http://localhost:8080"
          }
        }
      }
    }
  '';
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
    nerd-fonts._3270
    krita
    font-awesome
    sdl3
    openjdk25
    parsec-bin
    liberation_ttf
    visualvm
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    blockbench
    (callPackage ./idea.nix {})
    (callPackage ./pkgs/discord-phoenix.nix {})
    gcr_4
    inputs.hytale-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
    (prismlauncher.override {
    	additionalPrograms = with pkgs; [
    		wayland
    		libdecor
    		libGL
    		vulkan-loader
    	];
    })
  ];

  home.activation.opencodeConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      $DRY_RUN_CMD mkdir -p "$HOME/.config/opencode"
      $DRY_RUN_CMD cp ${opencodeConfig} "$HOME/.config/opencode/opencode.json"
      $DRY_RUN_CMD chmod 644 "$HOME/.config/opencode/opencode.json"
    '';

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
	
	theme = {
	      name = "Gruvify";
	      src = pkgs.fetchFromGitHub {
	        owner = "Skaytacium";
	        repo = "Gruvify";
	        rev = "main";
	        hash = "sha256-neV9SMvh1gTxbWDgyX+6tqlPI+yvlNxdXbcAPVdXbds=";
	   };
	};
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
    EDITOR = "micro";
    __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json";
  };

  programs.home-manager.enable = true;

  home.pointerCursor = {
  	enable = true;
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
		  set_color brwhite
		  echo -n (pwd | string replace "$HOME" "~")

	      set_color brwhite
	      echo (fish_git_prompt " (git: %s)")
		  
		  set_color bryellow
		  echo -n '> '
		  set_color normal
		'';
	};
  };
}
