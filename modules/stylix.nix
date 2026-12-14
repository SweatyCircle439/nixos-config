{
    flake.nixosModules.stylix = { pkgs, ... }: {
        stylix.enable = true;
        stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
        stylix.image = ./wallpaper.png;
        stylix.polarity = "dark";
    };
}
