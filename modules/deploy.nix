{
    flake.nixosModules.deploy =
        { config, pkgs, ... }:
        {
            nix.settings.trusted-public-keys = [
                (builtins.readFile ../cache.pem)
            ];

            nix.settings.experimental-features = [
                "nix-command"
                "flakes"
            ];

            systemd.services.deploy = {
                description = "fetch and deploy configuration";
                path = with pkgs; [
                    nix
                    awscli2
                    coreutils
                ];
                environment = {
                    AWS_SHARED_CREDENTIALS_FILE = config.sops.secrets.deployment_aws_credentials.path;
                    AWS_DEFAULT_REGION = "garage";
                };
                serviceConfig.Type = "oneshot";
                script = ''
                    #!!! lang sh
                    set -euo pipefail
                    new=$(aws --endpoint-url http://localhost:9000 s3 cp s3://nix/deploy/${config.networking.hostName} -)
                    [ "$(readlink -f /run/current-system)" = "$new" ] && exit 0

                    nix copy --from "s3://nix?endpoint=localhost:9000&region=garage&scheme=http" "$new"
                    nix-env -p /nix/var/nix/profiles/system --set "$new"
                    "$new/bin/switch-to-configuration" switch
                    #lang sh !!!
                '';
            };

            systemd.timers.deploy = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                    OnCalendar = "hourly";
                    Persistent = true;
                    RandomizedDelaySec = "2m";
                };
            };

            services.webhook = {
                enable = true;
                ip = "0.0.0.0";
                port = 4587;
                hooks.deploy = {
                    execute-command = "${pkgs.systemd}/bin/systemctl";
                    pass-arguments-to-command = [
                        {
                            source = "string";
                            name = "start";
                        }
                        {
                            source = "string";
                            name = "--no-block";
                        }
                        {
                            source = "string";
                            name = "deploy";
                        }
                    ];
                    response-message = "triggered deploy.service";
                };
            };

            security.polkit.extraConfig = ''
                polkit.addRule(function(action, subject) {
                    if (action.id == "org.freedesktop.systemd1.manage-units" &&
                        action.lookup("unit") == "deploy.service" &&
                        subject.user == "webhook"
                    ) {
                       return polkit.Result.YES;
                    }
                });
            '';
        };
}
