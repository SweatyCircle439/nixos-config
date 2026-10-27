{ config, pkgs, lib, ... }:

let
    velocityConfig = {
        "config-version" = "2.9";
        bind = "0.0.0.0:25565";
        motd = "<#09add3>A Velocity Server";
        "show-max-players" = 500;

        "online-mode" = true;
        "force-key-authentication" = true;
        "prevent-client-proxy-connections" = false;
        "player-info-forwarding-mode" = "MODERN";
        "forwarding-secret-file" = config.sops.secrets.velocity_secret.path;

        "announce-forge" = false;
        "kick-existing-players" = false;
        "sample-players-in-ping" = false;
        "enable-player-address-logging" = true;

        "ping-passthrough" = {
            version = false;
            players = false;
            description = false;
            favicon = false;
            modinfo = false;
        };

        "packet-limiter" = {
            interval = 7;
            "packets-per-second" = -1;
            "bytes-per-second" = -1;
            "decompressed-bytes-per-second" = 5242880;
        };

        servers = {
            lobby = "127.0.0.1:25567";
            djomc = "127.0.0.1:25566";
            warcraft = "127.0.0.1:25568";
            try = [ ];
        };

        "forced-hosts" = {
            "djomc.mc.439te.ch" = [ "djomc" ];
            "warcraft.mc.439te.ch" = [ "warcraft" ];
        };

        advanced = {
            "compression-threshold" = 256;
            "compression-level" = -1;
            "login-ratelimit" = 3000;
            "connection-timeout" = 5000;
            "read-timeout" = 30000;
            "haproxy-protocol" = false;
            "tcp-fast-open" = false;
            "bungee-plugin-message-channel" = true;
            "show-ping-requests" = false;
            "failover-on-unexpected-server-disconnect" = true;
            "announce-proxy-commands" = true;
            "log-command-executions" = false;
            "log-player-connections" = true;
            "accepts-transfers" = false;
            "enable-reuse-port" = false;
            "command-rate-limit" = 50;
            "forward-commands-if-rate-limited" = true;
            "kick-after-rate-limited-commands" = 0;
            "tab-complete-rate-limit" = 10;
            "kick-after-rate-limited-tab-completes" = 0;
        };

        query = {
            enabled = false;
            port = 25565;
            map = "Velocity";
            "show-plugins" = false;
        };
    };

    velocityToml = (pkgs.formats.toml {}).generate "velocity.toml" velocityConfig;
in
{
    services.minecraft-servers.servers.velocity = {
        enable = true;
        package = pkgs.velocityServers.velocity.override { jre_headless = pkgs.openjdk25_headless; };

        symlinks."velocity.toml" = velocityToml;
        symlinks."plugins/geyser.jar" = pkgs.fetchurl {
            url = "https://download.geysermc.org/v2/projects/geyser/versions/latest/builds/latest/downloads/velocity";
            sha256 = "0bgw9ff6nn0r0f2f6gpvgbqjnjmy2wq1q788sd2z7w1ibh7d9dl8";
        };
        symlinks."plugins/floodgate.jar"= pkgs.fetchurl {
            url = "https://download.geysermc.org/v2/projects/floodgate/versions/latest/builds/latest/downloads/velocity";
            sha256 = "07806yzi47pmy7x0syyh4sws7hkvzr5nsqpwan9g0zz35l13b634";
        };
    };
}
