{
    flake.nixosModules.forwarding-dc0n1 =
        { config, pkgs, ... }:

        let
            ratholeConf = {
                client.services.mcbedrock_udp.token = config.sops.placeholder.rattenhol_secret;
                #        client.services.mcjava.token = config.sops.placeholder.rattenhol_secret;
                client.services.mcbedrock_tcp.token = config.sops.placeholder.rattenhol_secret;
                #        client.services.http_insecure.token = config.sops.placeholder.rattenhol_secret;
                client.services.http_secure.token = config.sops.placeholder.rattenhol_secret;
            };
            ratholeTOML = (pkgs.formats.toml { }).generate "ratholeSecrets.toml" ratholeConf;
        in
        {
            sops.templates."ratholeSecrets.toml" = {
                content = builtins.readFile ratholeTOML;
            };

            services.cloudflared = {
                enable = true;
                tunnels = {
                    "230b4a60-2df4-4dc6-86b2-1af6546543e8" = {
                        credentialsFile = config.sops.secrets."cloudflare_tunnel_creds".path;
                        default = "http_status:404";
                        ingress = {
                            "*.439te.ch" = {
                                service = "https://localhost:443";
                                originRequest.noTLSVerify = true;
                            };
                            "*.cdn.439te.ch" = {
                                service = "https://localhost:80";
                                originRequest.noTLSVerify = true;
                            };
                        };
                    };
                };
            };

            services.rathole = {
                enable = true;
                role = "client";
                settings = {
                    client = {
                        remote_addr = "vps2.djoleden.nl:49153";
                        services.mcbedrock_udp = {
                            local_addr = "127.0.0.1:19132";
                            type = "udp";
                        };
                        #                services.mcjava = {
                        #                    local_addr = "127.0.0.1:25565";
                        #                    type = "tcp";
                        #                };
                        services.mcbedrock_tcp = {
                            local_addr = "127.0.0.1:443";
                            type = "tcp";
                        };
                        #                services.http_insecure = {
                        #                    local_addr = "127.0.0.1:80";
                        #                    type = "tcp";
                        #                };
                        services.http_secure = {
                            local_addr = "127.0.0.1:443";
                            type = "tcp";
                        };
                    };
                };
                credentialsFile = config.sops.templates."ratholeSecrets.toml".path;
            };

            systemd.services.forward-ssh = {
                description = "Forward port 25565 over SSH via vps2";
                after = [ "network-online.target" ];
                wants = [ "network-online.target" ];
                wantedBy = [ "multi-user.target" ];

                serviceConfig = {
                    Type = "simple";
                    User = "root";
                    ExecStart = pkgs.writeShellScript "start-tunnel" ''
                        ${pkgs.openssh}/bin/ssh \
                        -N -T \
                        -o ServerAliveInterval=30 \
                        -o ServerAliveCountMax=3 \
                        -o ExitOnForwardFailure=true \
                        -i ${config.sops.secrets."ssh_key_vps2".path} \
                        -R 0.0.0.0:49152:localhost:25565 \
                        quint@vps2.djoleden.nl
                    '';
                    Restart = "always";
                    RestartSec = "10s";
                };
            };
        };
}
