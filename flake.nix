{
    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    inputs.helium.url = "github:tomsch/helium-nix";
    inputs.literate-waffle = {
        url = "git+ssh://git@github.com/SweatyCircle439/literate-waffle";
        flake = false;
    };
    inputs.nix-minecraft.url = "github:Infinidoge/nix-minecraft";
    inputs.sops-nix.url = "github:Mic92/sops-nix";
    inputs.sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    inputs.vieb-nix.url = "github:sweatycircle439/vieb-nix/feature/drm";
    inputs.vieb-nix.inputs.nixpkgs.follows = "nixpkgs";
    inputs.electron-castlabs.url = "github:SweatyCircle439/nix-castlabs-electron";
    inputs.electron-castlabs.inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager = {
        url = "github:nix-community/home-manager/release-26.11";
        inputs.nixpkgs.follows = "nixpkgs";
    };
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
    inputs.import-tree.url = "github:vic/import-tree";
    inputs.wrappers.url = "github:lassulus/wrappers";
    inputs.disko.url = "github:nix-community/disko";
    inputs.disko.inputs.nixpkgs.follows = "nixpkgs";
    inputs.preservation.url = "github:nix-community/preservation";
    inputs.fsel.url = "github:Mjoyufull/fsel";
    inputs.nix-css.url = "github:ursi/nix-css";
    inputs.stylix.url = "github:nix-community/stylix/release-26.11";
    inputs.benedisoft-dist = {
        url = "path:/home/sweatycircle439/projects/dosdoos/dist";
        flake = false;
    };
    inputs.nvf = {
        url = "github:notashelf/nvf";
        inputs.nixpkgs.follows = "nixpkgs";
    };
    outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

    # outputs = { self, nixpkgs, sops-nix, nix-minecraft, home-manager, ... }@attrs:
    # {
    #     nixosConfigurations.nixinator = nixpkgs.lib.nixosSystem {
    #         system = "x86_64-linux";
    #         specialArgs = attrs;
    #         modules = [
    #             ./hosts/nixinator/configuration.nix
    #             home-manager.nixosModules.default
    #             sops-nix.nixosModules.sops
    #             {
    #                 home-manager = {
    #                     useGlobalPkgs = true;
    #                     useUserPackages = true;
    #                     extraSpecialArgs = { inherit attrs; };
    #                     users.sweatycircle439 = ./hosts/nixinator/home.nix;
    #                 };
    #             }
    #         ];
    #     };
    #     nixosConfigurations.dc0n1 = nixpkgs.lib.nixosSystem {
    #         system = "x86_64-linux";
    #         specialArgs = attrs;
    #         modules = [
    #             ./hosts/mcserver/configuration.nix
    #             sops-nix.nixosModules.sops
    #             nix-minecraft.nixosModules.minecraft-servers
    #             {
    #                 nixpkgs.overlays = [
    #                     nix-minecraft.overlay
    #                 ];
    #             }
    #         ];
    #     };
    #     nixosConfigurations.literate-waffle = nixpkgs.lib.nixosSystem {
    #         system = "aarch64-linux";
    #         specialArgs = attrs;
    #         modules = [
    #             ./hosts/literate-waffle/configuration.nix
    #             {
    #                 nixpkgs.overlays = [
    #                     (final: prev: {
    #                         bun = prev.bun.overrideAttrs (old: {
    #                             postPhases = builtins.filter
    #                                 (phase: phase != "postPatchelf")
    #                                 old.postPhases;
    #                         });
    #                     })
    #                 ];
    #             }
    #         ];
    #     };

    #     nixosConfigurations.literate-waffle-image = nixpkgs.lib.nixosSystem {
    #         system = "aarch64-linux";
    #         specialArgs = attrs;
    #         modules = [
    #             ./hosts/literate-waffle/configuration.nix
    #             "${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
    #             {
    #                 nixpkgs.overlays = [
    #                     (final: prev: {
    #                         bun = prev.bun.overrideAttrs (old: {
    #                             postPhases = builtins.filter
    #                                 (phase: phase != "postPatchelf")
    #                                 old.postPhases;
    #                         });
    #                     })
    #                 ];
    #             }
    #         ];
    #     };
    # };
}
