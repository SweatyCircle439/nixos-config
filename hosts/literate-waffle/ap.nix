{
    pkgs,
    lib,
    literate-waffle,
    ...
}:

let
    iface = "wlan0";
    SSID = "literate waffle";
in
{
    environment.systemPackages = [ pkgs.bun ];
    environment.etc."literate-waffle".source = literate-waffle;

    systemd.services.literate-waffle = {
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];

        serviceConfig = {
            ExecStart = "bun run /etc/literate-waffle/index.ts";
            Restart = "always";
            WorkingDirectory = "/etc/literate-waffle";
        };
    };

    networking.wireless.enable = lib.mkForce false;

    networking.interfaces."${iface}" = {
        ipv4.addresses = [
            {
                address = "192.168.10.1";
                prefixLength = 24;
            }
        ];
    };

    services.hostapd = {
        enable = true;
        radios."${iface}" = {
            networks."${iface}" = {
                ssid = SSID;
                authentication = {
                    mode = "none";
                };
            };
        };
    };

    services.dnsmasq = {
        enable = true;
        settings = {
            interface = iface;
            bind-interfaces = true;
            dhcp-range = [ "192.168.10.10,192.168.10.250,12h" ];

            address = "/#/\${config.networking.interface.${iface}.ipv4.addresses.[0].address}";
        };
    };

    networking.firewall = {
        enable = true;
        allowedUDPPorts = [
            53
            67
        ];
        allowedTCPPorts = [
            80
            3000
            22
        ];

        extraCommands = ''
            iptables -t nat -A PREROUTING -i ${iface} -p tcp --dport 80 -j REDIRECT --to-ports 3000
        '';
        extraStopCommands = ''
            iptables -t nat -D PREROUTING -i ${iface} -p tcp --dport 80 -j REDIRECT --to-ports 3000 || true
        '';
    };
}
