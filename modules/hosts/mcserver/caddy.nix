{
    flake.nixosModules.dc0n1-caddy =
        { config, ... }:
        let
            caddyGlobal = ''
                tls /var/lib/acme/439te.ch/fullchain.pem /var/lib/acme/439te.ch/key.pem
            '' + config.reverse_proxy.extra;
        in
        {
            reverse_proxy = {
                extra = ''
                    @libhttp header User-Agent libhttpclient/*
                    handle @libhttp {
                        reverse_proxy 127.0.0.1:19132
                    }
                '';
            };

            services.caddy.virtualHosts."djomc.439te.ch".extraConfig = caddyGlobal + ''
                reverse_proxy http://127.0.0.1:8100
            '';
        };
}
