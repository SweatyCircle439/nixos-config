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
