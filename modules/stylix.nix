{
    flake.nixosModules.stylix = { pkgs, config, ... }: {
        stylix.enable = true;
        stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
        stylix.image = ./wallpaper.png;
        stylix.polarity = "dark";
        stylix.fonts = {
            serif = config.stylix.fonts.monospace;

            sansSerif = config.stylix.fonts.monospace;

            monospace = {
                package = pkgs.nerd-fonts.jetbrains-mono;
                name = "JetbrainsMono Nerd Font";
            };

            emoji = {
                package = pkgs.noto-fonts-color-emoji;
                name = "Noto Color Emoji";
            };
        };
        # stylix.opacity.terminal = 0.0;
        stylix.targets.grub.useWallpaper = true;
    };
}
