{ pkgs, ... }:

{
    imports = [
        ./certify.nix
    ];
    environment.etc = {
        "wsvpn/wsvpn" = {
            enable = true;
            mode = "0777";
            source = pkgs.fetchurl {
                url = "https://github.com/Doridian/wsvpn/releases/download/v5.43.0/wsvpn-linux-amd64";
                sha256 = "uJV4SSZsiVxIdb7QKAzMsA5snK0Ik/mghrJt76LcDfk=";
                executable = true;
            };
        };
        "wsvpn/config.yml" = {
            enable = true;
            source = (pkgs.formats.yaml { }).generate "config.yml" {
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
                        certificate = "/tmp/cert.pem";
                        key = "/tmp/cert.key";
                    };
                };
            };
        };
        "netns/vpn_zone/resolv.conf".text = ''
            nameserver 1.1.1.1
        '';
    };

    systemd.services.wsvpn = {
        description = "wsvpn";
        after = [ "certify.service" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        path = with pkgs; [ iproute2 ];
        script = ''
            /etc/wsvpn/wsvpn --mode=client --config=/etc/wsvpn/config.yml
        '';

        serviceConfig = {
            Type = "simple";
            User = "root";
            Restart = "always";
            RestartSec = "10s";
        };
    };

    # services.nscd.enable = false;
    systemd.services."wsvpn-netns" = {
        description = "net namespace for wsvpn";
        wantedBy = [ "multi-user.target" ];
        path = with pkgs; [
            iproute2
            coreutils
        ];
        serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
        };
        wants = [ "wsvpn.service" ];
        after = [ "wsvpn.service" ];
        script = ''
            sleep 3
            ip netns add homerun
            ip link set tun0 netns homerun
            ip -n homerun addr add 192.168.3.2 peer 192.168.3.1 dev tun0
            ip -n homerun link set tun0 up
            ip -n homerun route add default dev tun0
        '';
        preStop = ''
            ip netns del homerun || true
        '';
    };
    environment.systemPackages = [
        (pkgs.writeShellScriptBin "homerun" ''
            exec sudo ${pkgs.iproute2}/bin/ip netns exec homerun unshare -m sh -c 'mount -t tmpfs tmpfs /run/nscd && exec sudo -u "$0" -- "$@"' "$USER" "$@"
        '')
    ];
}
