{ pkgs, ... }:
{
    home.stateVersion = "26.05";

    imports = [
        ./vim.nix
        ./desktop.nix
    ];
}
