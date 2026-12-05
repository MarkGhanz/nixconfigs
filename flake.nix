{
  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1.*";
    llm-agents.url = "github:numtide/llm-agents.nix";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix/release-26.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:niri-wm/niri";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xwayland-satellite = {
      url = "github:Supreeeme/xwayland-satellite";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rust-overlay.follows = "";
    };
    hyprland.url = "github:hyprwm/Hyprland";
  };
  outputs = inputs@{ self, nixpkgs, llm-agents, aagl, home-manager, ... }: {
    nixosConfigurations.MYTB14P = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        ({ pkgs, ... }: {
          imports = [ aagl.nixosModules.default ];
          nix.settings = aagl.nixConfig; # Set up Cachix
          aagl.enableNixpkgsReleaseBranchCheck = false;
          programs.anime-game-launcher = {
            enable = true; # Adds launcher and /etc/hosts rules
            package = aagl.packages.${pkgs.stdenv.hostPlatform.system}.anime-game-launcher;
          };
          programs.anime-games-launcher = {
            enable = true;
            package = aagl.packages.${pkgs.stdenv.hostPlatform.system}.anime-games-launcher;
          };
          programs.honkers-railway-launcher.enable = false;
          programs.honkers-launcher.enable = false;
          programs.wavey-launcher.enable = false;
          programs.sleepy-launcher = {
            enable = true;
            package = aagl.packages.${pkgs.stdenv.hostPlatform.system}.sleepy-launcher;
          };
        })
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.zero = ./home.nix;
        }
      ];
    };
  };
}
