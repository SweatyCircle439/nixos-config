let
    network = ID: {
        connection = {
            id = ID;
            type = "wifi";
        };
        wifi = {
            ssid = "\$${ID}_SSID";
            mode = "infrastructure";
        };
        wifi-security = {
            key-mgmt = "wpa-psk";
            psk = "\$${ID}_PSK";
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
    };
in
{
    flake.nixosModules.networking-wireless = { config, ... }: {
        sops.secrets.wifi_pass = { };
        networking.networkmanager.ensureProfiles = {
            environmentFiles = [ config.sops.secrets.wifi_pass.path ];
            profiles.B = network "B";
            profiles.D = network "D";
        };
    };
}
