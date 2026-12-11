{
    flake.nixosModules.sops-nixinator = {
        sops = {
            defaultSopsFile = ../../../secrets.yaml;
            age.keyFile = "/persistent/sops.key";

            secrets = {
                ca_jwk_pass = { };
                ssh_key_global = {
                    owner = "sweatycircle439";
                    group = "users";
                };
                restic_rclone = { };
                garage_master_rclone = { };
            };
        };
    };
}
