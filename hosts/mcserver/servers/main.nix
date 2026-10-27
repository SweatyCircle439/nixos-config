{ config, pkgs, lib, ... }:

{
    imports = [
        ./proxy.nix
        ./djomc.nix  
    ]; 

    services.minecraft-servers = {
        enable = true;
        eula = true;
        openFirewall = false;
    };
}
