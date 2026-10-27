{ config, pkgs, ... }:

{
    sops = {
        defaultSopsFile = ../../secrets.yaml;
        age.keyFile = "/var/lib/sops-nix/key.txt";
        
        secrets = {
            "cloudflare_tunnel_creds" = { 
                owner = "sweatycircle439";
                group = "users";
            };
            ssh_key_vps2 = { };
            rattenhol_secret = { };
            velocity_secret = {
                owner = "minecraft";
                group = "minecraft";
            };
        };
    };
}
