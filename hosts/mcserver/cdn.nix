{
    config,
    pkgs,
    lib,
    ...
}:

{
    sops.templates."mysql-init.sql" = {
        content = ''
            CREATE USER IF NOT EXISTS 'weaponmechanics'@'%' IDENTIFIED BY '${config.sops.placeholder.mariadb_weaponmechanics}';
            GRANT ALL PRIVILEGES ON weaponmechanics.* TO 'weaponmechanics'@'%';

            CREATE USER IF NOT EXISTS 'luckperms'@'%' IDENTIFIED BY '${config.sops.placeholder.mariadb_luckperms}';
            GRANT ALL PRIVILEGES ON luckperms.* TO 'luckperms'@'%';


            DROP USER \'\'@'localhost';
            DROP USER \'\'@'nixos';

            FLUSH PRIVILEGES;
        '';
        owner = "mysql";
        group = "mysql";
        mode = "0440";
    };

    services.mysql = {
        enable = true;
        package = pkgs.mariadb;
        initialScript = config.sops.templates."mysql-init.sql".path;

        settings.mysqld = {
            bind-address = "0.0.0.0";
            port = 3306;
        };

        ensureDatabases = [
            "weaponmechanics"
            "luckperms"
        ];
    };

    users.groups.garage = { };

    users.users.garage = {
        isSystemUser = true;
        group = "garage";
        home = "/var/lib/garage";
        createHome = true;
    };

    services.garage = {
        enable = true;
        package = pkgs.garage_2.overrideAttrs (old: rec {
            version = "2.6.0";
            src = old.src.override {
                tag = "v${version}";
                hash = "sha256-Tabc1LHCY5vAmRba5YsOPh+bKhU+Xn8Fc3LUdVgIuFE=";
            };
            cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
                inherit src;
                hash = "sha256-CHOpkA4JZX9ZxLScKW3XsGVp4zFBXHFXmUFcY07tRJg=";
            };
        });

        settings = {
            metadata_dir = "/var/lib/garage/meta";
            data_dir = "/var/lib/garage/data";
            db_engine = "lmdb";

            replication_factor = 1;

            rpc_bind_addr = "127.0.0.1:3901";
            rpc_public_addr = "127.0.0.1:3901";
            rpc_secret_file = config.sops.secrets.garage_rpc_token.path;

            s3_api = {
                api_bind_addr = "0.0.0.0:9000";
                s3_region = "garage";
            };

            admin = {
                api_bind_addr = "127.0.0.1:3903";
                admin_token_file = config.sops.secrets.garage_admin_token.path;
            };

            s3_web = {
                bind_addr = "0.0.0.0:9001";
                root_domain = ".cdn.439te.ch";
            };
        };
    };

    systemd.services.garage.serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = "garage";
        Group = "garage";
    };
}
