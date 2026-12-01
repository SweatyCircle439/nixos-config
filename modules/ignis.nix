{
    flake.nixosModules.ignis =
        { pkgs, config, ... }:
        {
            virtualisation.podman.enable = true;
            virtualisation.oci-containers.backend = "podman";
            virtualisation.oci-containers.containers.ignis = {
                image = "nobbe/ignis:latest";
                ports = [ "0.0.0.0:3462:8080" ];
                environment = {
                    PUID = "1000";
                    PGID = "1000";
                };
                volumes = [
                    "/mnt/ignis-vaults:/vaults"
                    "/var/lib/ignis/data:/app/data"
                    "obsidian-app:/app/obsidian-app"
                ];
            };

            systemd.tmpfiles.rules = [
                "d /var/lib/ignis 0750 1000 1000 -"
                "d /var/lib/ignis/data 0750 1000 1000 -"
            ];

            programs.fuse.userAllowOther = true;
            environment.systemPackages = with pkgs; [ rclone ];
            fileSystems."/mnt/ignis-vaults" = {
                device = "ignis:obsidian";
                fsType = "rclone";
                options = [
                    "nodev"
                    "nofail"
                    "allow_other"
                    "args2env"
                    "config=${config.sops.secrets.ignis_credentials.path}"
                    "vfs-cache-mode=writes"
                    "s3-no-check-bucket=true"
                    "dir-cache-time=24h"
                    "x-systemd.automount"
                ];
            };
        };
}
