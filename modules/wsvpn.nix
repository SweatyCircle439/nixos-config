{
    flake.nixosModules.wsvpn =
        {
            pkgs,
            config,
            lib,
            ...
        }:
        let
            cfg = config.services.wsvpn;
            wsvpnExec = pkgs.fetchurl {
                url = "https://github.com/Doridian/wsvpn/releases/download/v5.43.0/wsvpn-linux-amd64";
                sha256 = "uJV4SSZsiVxIdb7QKAzMsA5snK0Ik/mghrJt76LcDfk=";
                executable = true;
            };
            wsvpnConfigClient = (pkgs.formats.yaml { }).generate "config.yml" {
                tunnel = {
                    set-default-gateway = false;
                    ping = {
                        interval = "25s";
                        timeout = "5s";
                    };
                    features.fragmentation = true;
                };
                client = {
                    server = "wss://wsvpn.439te.ch:443";
                    tls = {
                        certificate = "/var/lib/certify/cert.pem";
                        key = "/var/lib/certify/cert.key";
                    };
                };
            };
            wsvpnConfigServer = (pkgs.formats.yaml { }).generate "config.yml" {
                tunnel = {
                    subnet = "192.168.3.0/24";
                };
                server = {
                    listen = ":${toString cfg.port}";
                    enable-http3 = false;
                    authenticator = {
                        type = "allow-all";
                    };
                };
            };

        in
        {
            options.services.wsvpn = {
                enable = lib.mkEnableOption "enable wsvpn";
                mode = lib.mkOption {
                    type = lib.types.enum [
                        "client"
                        "server"
                    ];
                    default = "client";
                };
                port = lib.mkOption {
                    type = lib.types.port;
                    default = 4321;
                };
            };

            config = lib.mkIf cfg.enable {
                environment.etc."netns/vpn_zone/resolv.conf".text = ''
                    nameserver 1.1.1.1
                '';

                systemd.services.wsvpn-client = lib.mkIf (cfg.mode == "client") {
                    description = "wsvpn client";
                    after = [ "certify.service" ];
                    wants = [ "network-online.target" ];
                    wantedBy = [ "multi-user.target" ];
                    onSuccess = [ "wsvpn-netns.service" ];
                    path = with pkgs; [ iproute2 ];
                    script = ''
                        # !!! lang sh
                        ${wsvpnExec} --mode=client --config=${wsvpnConfigClient}
                        # lang sh !!!
                    '';

                    serviceConfig = {
                        Type = "simple";
                        User = "root";
                        Restart = "always";
                        RestartSec = "10s";
                    };
                };

                # services.nscd.enable = false;
                systemd.services."wsvpn-netns" = lib.mkIf (cfg.mode == "client") {
                    path = with pkgs; [
                        iproute2
                        coreutils
                    ];
                    serviceConfig = {
                        Type = "oneshot";
                        RemainAfterExit = true;
                    };
                    script = ''
                        # !!! lang sh
                        sleep 3
                        (ip netns del homerun || true)
                        ip netns add homerun
                        ip link set tun0 netns homerun
                        ip -n homerun addr add 192.168.3.2 peer 192.168.3.1 dev tun0
                        ip -n homerun link set tun0 up
                        ip -n homerun route add default dev tun0
                        # lang sh !!!
                    '';
                    preStop = ''
                        (ip netns del homerun || true)
                    '';
                };

                environment.systemPackages = lib.mkIf (cfg.mode == "client") [
                    (pkgs.writeShellScriptBin "homerun" ''
                        # !!! lang sh
                        exec sudo ${pkgs.iproute2}/bin/ip netns exec homerun unshare -m sh -c 'mount -t tmpfs tmpfs /run/nscd && exec sudo -u "$0" -- "$@"' "$USER" "$@"
                        # lang sh !!!
                    '')
                ];

                systemd.services.wsvpn-server = lib.mkIf (cfg.mode == "server") {
                    description = "wsvpn";
                    after = [ "network-online.target" ];
                    wants = [ "network-online.target" ];
                    wantedBy = [ "multi-user.target" ];
                    path = with pkgs; [
                        iproute2
                    ];
                    script = ''
                        # !!! lang sh
                        ${wsvpnExec} --mode=server --config=${wsvpnConfigServer}
                        # lang sh !!!
                    '';
                    serviceConfig = {
                        Type = "simple";
                        User = "root";
                        Restart = "always";
                        RestartSec = "10s";
                    };
                };

                networking.nat = lib.mkIf (cfg.mode == "server") {
                    enable = true;
                    internalInterfaces = [ "tun0" ];
                    externalInterface = "enp1s0";
                };
                networking.firewall.trustedInterfaces = lib.mkIf (cfg.mode == "server") [ "tun0" ];
            };
        };
}
