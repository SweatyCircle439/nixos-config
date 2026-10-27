sudo nix build /etc/nixos#nixosConfigurations.literate-waffle-image.config.system.build.sdImage
sudo zstd -d result/sd-image/*.img.zst -o ./literate-waffle.img
