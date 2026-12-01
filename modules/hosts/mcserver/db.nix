{
    flake.nixosModules.db-dc0n1 = { pkgs, config, ... }: {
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
    };
}
