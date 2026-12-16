{
    inputs,
    self,
    ...
}:

{
    flake.nixosConfigurations.benedisoft = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
            "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/iso-image.nix"
            "${inputs.nixpkgs}/nixos/modules/profiles/all-hardware.nix"
            self.nixosModules.host-benedisoft
        ];
    };

    flake.nixosModules.host-benedisoft =
        {
            pkgs,
            lib,
            ...
        }:
        {
            isoImage = {
                makeEfiBootable = true;
                makeUsbBootable = true;
                squashfsCompression = "zstd -Xcompression-level 15";
            };
            boot.kernelParams = [
                "copytoram"
                # "quiet"
                # "loglevel=3"
            ];

            nix.enable = false;
            documentation.enable = false;
            environment.defaultPackages = [ ];
            security.sudo.enable = false;
            hardware.graphics.enable = true;
            hardware.enableRedistributableFirmware = true;
            system.stateVersion = "26.11";

            services.caddy = {
                enable = true;
                virtualHosts.":8080".extraConfig = ''
                    bind 127.0.0.1
                    root * ${inputs.benedisoft-dist}
                    file_server
                '';
                globalConfig = ''
                    auto_https off
                    admin off
                '';
            };

            users.users.kiosk = {
                isNormalUser = true;
                extraGroups = [ "video" "render" ];
            };

            services.cage = {
                enable = true;
                user = "kiosk";
                environment = {
                    NIXOS_OZONE_WL = "1";
                };
                program = lib.getExe (inputs.wrappers.lib.wrapPackage {
                    inherit pkgs;
                    package = pkgs.chromium;
                    flags = {
                        "--kiosk" = true;
                        "--ozone-platform" = "wayland";
                        "--incognito" = true;
                        "--no-first-run" = true;
                        "--disable-sync" = true;
                        "--disable-quic" = true;
                        "--disable-features" = "Translate,MediaRouter";
                        "--user-data-dir" = "/tmp/chromium";
                        "127.0.0.1:8080" = true;
                    };
                    flagSeparator = "=";
                });
            };

            systemd.services.cage-tty1.after = [ "caddy.service" ];
            systemd.services.cage-tty1.wants = [ "caddy.service" ];

            programs.chromium = {
                enable = true;
                extraOpts = {
                    URLBlockList = [ "*" ];
                    URLAllowList = [ "127.0.0.1:8080/*" ];
                    DeveloperToolsAvailability = 2;
                    # IncognitoModeAvailability = 2;
                    BrowserSignin = 0;
                    PasswordManagerEnabled = false;
                    DownloadRestrictions = 3;
                    PrintingEnabled = false;
                };
            };

            users.mutableUsers = false;
            users.allowNoPasswordLogin = true;
            users.users.root.hashedPassword = "!";
            networking = {
                hostName = "benedisoft";
                firewall.enable = true;
                useDHCP = false;
            };

            services.openssh.enable = false;
            services.logind.settings.Login.NAutoVTs = 1;
            boot.blacklistedKernelModules = [ "bluetooth" "btusb" ];
            boot.kernel.sysctl."kernel.dmesg_restrict" = 1;
        };
    flake.packages.x86_64-linux.benedisoft-iso = self.nixosConfigurations.benedisoft.config.system.build.isoImage;
}
