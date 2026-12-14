{
  description = "Home Manager configuration of dliebgold";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    ...
  }: let
    systems = ["x86_64-darwin" "x86_64-linux"];

    # Config names match $USER so `home-manager switch --flake .` finds them.
    mkHome = {
      system,
      username,
      homeDirectory,
    }:
      home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        modules = [
          ./home.nix
          (
            if nixpkgs.lib.hasSuffix "darwin" system
            then ./darwin.nix
            else ./linux.nix
          )
          {home = {inherit username homeDirectory;};}
        ];
      };
  in {
    homeConfigurations = {
      "danl" = mkHome {
        system = "x86_64-darwin";
        username = "danl";
        homeDirectory = "/Users/danl";
      };
      "danl653" = mkHome {
        system = "x86_64-linux";
        username = "danl653";
        homeDirectory = "/home/danl653";
      };
    };

    formatter = nixpkgs.lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
