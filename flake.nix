{
  description = "NixOS configuration with Home Manager for loqor";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = { 
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hytale-launcher = {
      url = "github:JPyke3/hytale-launcher-nix";
    };
    caelestia-shell.url = "github:caelestia-dots/shell";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
  };

  outputs = inputs@{ self, nixpkgs, hytale-launcher, caelestia-shell, home-manager, nix-cachyos-kernel, ... }: {
    # NixOS system configuration
    nixosConfigurations.SPQR = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        # Your existing NixOS configuration
        ./configuration.nix
        
        # CachyOS kernel configuration
	{
        	nixpkgs.overlays = [
			nix-cachyos-kernel.overlays.pinned
		];
	}

	# System Packages
	{
        	environment.systemPackages = [
			hytale-launcher.packages.x86_64-linux.default
			caelestia-shell.packages.x86_64-linux.with-cli
		];
        }
        
        # Integrate Home Manager as a NixOS module
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.loqor = import ./home.nix;
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
      specialArgs = { inherit inputs; };
    };
  };
}
