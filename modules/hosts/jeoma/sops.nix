{
    flake.nixosModules.sops-jeoma = {
        sops = {
            defaultSopsFile = ../../../secrets.yaml;
            age.keyFile = "/var/lib/sops-nix/key.txt";

            secrets = {
                ca_jwk_pass = { };
            };
        };
    };
}
