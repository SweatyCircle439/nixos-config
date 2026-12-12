{
    flake.nixosModules.caddy =
        {
            config,
            lib,
            ...
        }:
        let
            cfg = config.reverse_proxy;
            mkTLS = mode: ''
                tls /var/lib/acme/439te.ch/fullchain.pem /var/lib/acme/439te.ch/key.pem {
                    client_auth {
                        mode ${mode}
                        trust_pool file {
                            pem_file ${./root_ca.crt}
                        }
                    }
                }
            '';
            caddyGlobal = # mkTLS "verify_if_given" +
            ''
                tls /var/lib/acme/439te.ch/fullchain.pem /var/lib/acme/439te.ch/key.pem 
                @origin header_regexp origin Origin ^(https://([a-z0-9-]+\.)?439te.ch|https?://(localhost|127\.0\.0.\1)(:[0-9]+)?)$
                @preflight {
                    method OPTIONS
                    header_regexp origin Origin ^(https://([a-z0-9-]+\.)?439te.ch|https?://(localhost|127\.0\.0.\1)(:[0-9]+)?)$
                }

                handle @preflight {
                    header Access-Control-Allow-Origin "{http.request.header.Origin}"
                    header Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS"
                    header Access-Control-Allow-Headers "Content-Type, Authorization"
                    header Access-Control-Allow-Credentials "true"
                    header Access-Control-Max-Age "3600"
                    Header Vary Origin
                    respond "" 204
                }

                header @origin {
                    Access-Control-Allow-Origin "{http.request.header.Origin}"
                    Access-Control-Allow-Credentials "true"
                    Vary Origin
                }
            ''
            + cfg.extra;
            caddySecure =
                mkTLS "require_and_verify"
                + ''
                    @direct not expression `{http.request.tls.client.subject} == "CN=proxy"`
                    @proxy_unverified expression `{http.request.tls.client.subject} == "CN=proxy" && {http.request.header.X-Client-Verified} != "true"`

                    respond @proxy_unverified "Forbidden" 403
                    request_header @direct X-Client-Verified "true"
                    request_header @direct X-Client-DN "{http.request.tls.client.subject}"
                ''
                + cfg.extra;
        in
        {
            options.reverse_proxy = {
                extra = lib.mkOption {
                    type = lib.types.str;
                    default = "";
                };
            };
            config = {
                security.acme = {
                    acceptTerms = true;
                    defaults.email = "acme@439te.ch";
                    certs = {
                        "439te.ch" = {
                            extraDomainNames = [
                                "*.439te.ch"
                                "*.cdn.439te.ch"
                                "*.mc.439te.ch"
                            ];
                            dnsProvider = "cloudflare";
                            environmentFile = config.sops.secrets.cloudflare_acme.path;

                            group = config.services.caddy.group;
                            reloadServices = [ "caddy" ];
                        };
                    };
                };

                services.caddy = {
                    enable = true;
                    #        package = pkgs.caddy.withPlugins {
                    #            plugins = [
                    #                "github.com/mholt/caddy-l4"
                    #            ];
                    #            sha256 = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
                    #        };
                    virtualHosts = {
                        "*.cdn.439te.ch".extraConfig = caddyGlobal + ''
                            reverse_proxy http://127.0.0.1:9001
                        '';
                        "439te.ch".extraConfig = caddyGlobal + ''
                            reverse_proxy http://127.0.0.1:9001
                        '';
                        "cdn.439te.ch".extraConfig = caddyGlobal + ''
                            reverse_proxy http://127.0.0.1:9000
                        '';
                        "obsidian.439te.ch".extraConfig = caddySecure + ''
                            reverse_proxy http://127.0.0.1:3462
                        '';
                        "wsvpn.439te.ch".extraConfig = caddySecure + ''
                            reverse_proxy http://127.0.0.1:4321
                        '';
                        "${config.networking.hostName}.439te.ch".extraConfig = caddySecure + ''
                            handle_path /api/* {
                                reverse_proxy http://127.0.0.1:4587
                            }
                            reverse_proxy http://127.0.0.1:3903
                        '';
                        "ca.439te.ch".extraConfig = caddyGlobal + ''
                            reverse_proxy https://127.0.0.1:9048 {
                                transport http {
                                    tls_trust_pool file ${./root_ca.crt}
                                    tls_server_name ca.439te.ch
                                }
                            }
                        '';
                        ":443".extraConfig = caddyGlobal + ''
                            respond "Not Found" 404
                        '';
                    };
                };

                services.step-ca = {
                    enable = true;
                    address = "0.0.0.0";
                    port = 9048;
                    intermediatePasswordFile = config.sops.secrets.ca_intermediate_pass.path;

                    settings = {
                        dnsNames = [ "ca.439te.ch" ];
                        root = ./root_ca.crt;
                        crt = ./intermediate_ca.crt;
                        key = "/run/credentials/step-ca.service/intermediate_ca.key";
                        db = {
                            type = "badgerv2";
                            dataSource = "/var/lib/step-ca/db";
                        };
                        authority.provisioners = [
                            {
                                type = "JWK";
                                name = "mTLS";
                                encryptedKey = "eyJhbGciOiJQQkVTMi1IUzI1NitBMTI4S1ciLCJjdHkiOiJqd2sranNvbiIsImVuYyI6IkEyNTZHQ00iLCJwMmMiOjYwMDAwMCwicDJzIjoiUlVLdnlPUm9TeEZ5cFJaRjBmcEJZdyJ9.vWD1mr6klFMePJb85hblY-_0rmzM0NgaiQnv-rxbR4ZD7YwPbp6Zww.PIyK0h3v5aB5pida.WB_T5rdkAV596JyBRZ3wA5uXaCsJ3E9lW2E9BPlw9iH9BHu9nLT8EdQY-_9YaAFLNcCtLWe-M0ozSnGrDEeRnVEsy8bBv1V4hXqE-bZ3z8xpThoan27qGArOME9N_u0hylvkHeuDwUCJLrZsqJ14xegrGXpTFqzKkBffhF1mJ-L-zMntdH16rze2mIETK7vcLPbaEQg7OupqFfaKSawFaXUXoVi89iz1-uGkU0P_1y3FIC0c4IlY_GDOzl_duzg6M2XODrk2i1j_Wo6CYR0LLI3GTcbYkfWU-3XmEhTczWPqnCUK5m4ABC0Oi-95ScYyzC1vm8NJ_6kuKonB1Nc.jPctdSWPukKZFv5FLs-2tQ";
                                key = {
                                    use = "sig";
                                    kty = "EC";
                                    kid = "fIdVduRH84drP55OnRkZLwhRcgLFHF_GUVqLjupFjOw";
                                    crv = "P-256";
                                    alg = "ES256";
                                    x = "GWUk1kuY2PfdST5K7IrF43VWphHTveDj-nI1PAWzyo4";
                                    y = "FQKKCorxwrgp4QKntlZOGd5noy07p4cacNWv3czkjHA";
                                };
                            }
                            {
                                type = "JWK";
                                name = "longLived";
                                encryptedKey = "eyJhbGciOiJQQkVTMi1IUzI1NitBMTI4S1ciLCJjdHkiOiJqd2sranNvbiIsImVuYyI6IkEyNTZHQ00iLCJwMmMiOjYwMDAwMCwicDJzIjoiUlVLdnlPUm9TeEZ5cFJaRjBmcEJZdyJ9.vWD1mr6klFMePJb85hblY-_0rmzM0NgaiQnv-rxbR4ZD7YwPbp6Zww.PIyK0h3v5aB5pida.WB_T5rdkAV596JyBRZ3wA5uXaCsJ3E9lW2E9BPlw9iH9BHu9nLT8EdQY-_9YaAFLNcCtLWe-M0ozSnGrDEeRnVEsy8bBv1V4hXqE-bZ3z8xpThoan27qGArOME9N_u0hylvkHeuDwUCJLrZsqJ14xegrGXpTFqzKkBffhF1mJ-L-zMntdH16rze2mIETK7vcLPbaEQg7OupqFfaKSawFaXUXoVi89iz1-uGkU0P_1y3FIC0c4IlY_GDOzl_duzg6M2XODrk2i1j_Wo6CYR0LLI3GTcbYkfWU-3XmEhTczWPqnCUK5m4ABC0Oi-95ScYyzC1vm8NJ_6kuKonB1Nc.jPctdSWPukKZFv5FLs-2tQ";
                                key = {
                                    use = "sig";
                                    kty = "EC";
                                    kid = "fIdVduRH84drP55OnRkZLwhRcgLFHF_GUVqLjupFjOw";
                                    crv = "P-256";
                                    alg = "ES256";
                                    x = "GWUk1kuY2PfdST5K7IrF43VWphHTveDj-nI1PAWzyo4";
                                    y = "FQKKCorxwrgp4QKntlZOGd5noy07p4cacNWv3czkjHA";
                                };
                                claims = {
                                    defaultTLSCertDuration = "26280h";
                                    maxTLSCertDuration = "26280h";
                                };
                            }
                        ];
                        claims = {
                            defaultTLSCertDuration = "24h";
                            maxTLSCertDuration = "72h";
                        };
                    };
                };
                systemd.services.step-ca.serviceConfig.LoadCredential = [
                    "intermediate_ca.key:${config.sops.secrets.ca_intermediate_key.path}"
                ];
            };
        };
}
