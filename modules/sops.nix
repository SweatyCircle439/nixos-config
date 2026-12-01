{
    flake.nixosModules.sops = {
        sops = {
            defaultSopsFile = ../secrets.yaml;
            age.keyFile = "/var/lib/sops-nix/key.txt";

            secrets = {
                ca_jwk_pass = { };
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
                garage_admin_token = {
                    owner = "garage";
                    group = "garage";
                };
                garage_rpc_token = {
                    owner = "garage";
                    group = "garage";
                };
                mariadb_weaponmechanics = {
                    owner = "minecraft";
                    group = "minecraft";
                };
                mariadb_luckperms = {
                    owner = "minecraft";
                    group = "minecraft";
                };
                cloudflare_acme = { };
                ca_intermediate_key = { };
                ca_intermediate_pass = { };
                deployment_aws_credentials = { };
                ignis_credentials = { };
            };
        };
    };
}
