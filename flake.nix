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
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    openwhispr = {
    	url = "github:OpenWhispr/openwhispr";
    	inputs.nixpkgs.follows = "nixpkgs";
    };
    blender-cuda.url = "github:adithyagenie/blender-cuda-nixos";
  };

  outputs = inputs@{ self, nixpkgs, hytale-launcher, home-manager, nix-cachyos-kernel, openwhispr, blender-cuda, ... }: {
    nixosConfigurations.SPQR = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
			{
        		nixpkgs.overlays = [
					nix-cachyos-kernel.overlays.pinned
					openwhispr.overlays.default
				];
			}
		{
        	environment.systemPackages = [
				hytale-launcher.packages.x86_64-linux.default
				openwhispr.packages.x86_64-linux.default
			];
        }

        openwhispr.nixosModules.default
        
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
