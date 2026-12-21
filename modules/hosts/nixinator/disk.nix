{
    flake.nixosModules.disk-nixinator = {
        fileSystems."/nix".neededForBoot = true;
        fileSystems."/persistent".neededForBoot = true;

        disko.devices.nodev = {
            "/" = {
                fsType = "tmpfs";
                mountOptions = [
                    "size=25%"
                    "mode=755"
                ];
            };
        };

        disko.devices.disk.main = {
            device = "/dev/nvme0n1";
            type = "disk";

            content.type = "gpt";

            content.partitions.boot = {
                name = "boot";
                size = "1M";
                type = "EF02";
            };

            content.partitions.esp = {
                name = "ESP";
                size = "1G";
                type = "EF00";

                content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                };
            };

            content.partitions.swap = {
                size = "32G";

                content = {
                    type = "swap";
                    resumeDevice = true;
                };
            };

            content.partitions.root = {
                name = "root";
                size = "100%";

                content = {
                    type = "btrfs";
                    extraArgs = [ "-f" ];

                    subvolumes = {
                        "/persistent" = {
                            mountOptions = [
                                "subvol=persistent"
                                "compress=zstd:3"
                                "noatime"
                            ];
                            mountpoint = "/persistent";
                        };

                        "/nix" = {
                            mountOptions = [
                                "subvol=nix"
                                "compress=zstd:3"
                                "noatime"
                            ];
                            mountpoint = "/nix";
                        };
                    };
                };
            };
        };

        preservation = {
            enable = true;

            preserveAt."/persistent" = {
                directories = [
                    "/var/lib/flatpak"
                ];
                files = [
                    # {
                    #     file = "/etc/machine-id";
                    #     inInitrd = true;
                    # }
                ];
                users.sweatycircle439 = {
                    directories = [
                        ".config/coc/extensions"
                        ".browserData"
                        "projects"
                        "nixos-config"
                        ".config/github-copilot"
                        ".steam"
                        ".local/share/Stream"
                        ".platformio"
                        ".local/share/PrismLauncher"
                        ".var/app"
                        ".local/share/flatpak"
                    ];
                    files = [
                        ".zsh_history"
                        ".config/sops/age/keys.txt"
                    ];
                };
                users.root = {
                    directories = [
                        ".config/coc/extensions"
                    ];
                };
            };
        };
    };
}
