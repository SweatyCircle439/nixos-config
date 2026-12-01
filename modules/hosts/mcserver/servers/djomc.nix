{
    flake.nixosModules.dc0n1-mc-djomc =
        {
            config,
            pkgs,
            ...
        }:

        let
            serverProperties = {
                "allow-flight" = "false";
                difficulty = "easy";
                "enforce-secure-profile" = "false";
                "enforce-whitelist" = "false";
                gamemode = "survival";
                "max-players" = "80";
                motd = "A Minecraft Server";
                "online-mode" = "false";
                "server-port" = "25566";
                "white-list" = "false";
            };
            serverPropertiesFile =
                (pkgs.formats.javaProperties { }).generate "server.properties"
                    serverProperties;

            paperConfig = {
                _version = 31;

                anticheat = {
                    obfuscation = {
                        items = {
                            all-models = {
                                also-obfuscate = [ ];
                                dont-obfuscate = [
                                    "minecraft:lodestone_tracker"
                                ];
                                sanitize-count = true;
                            };
                            enable-item-obfuscation = false;
                            model-overrides = {
                                "minecraft:elytra" = {
                                    also-obfuscate = [ ];
                                    dont-obfuscate = [
                                        "minecraft:damage"
                                    ];
                                    sanitize-count = true;
                                };
                            };
                        };
                    };
                };

                block-updates = {
                    disable-chorus-plant-updates = false;
                    disable-mushroom-block-updates = false;
                    disable-noteblock-updates = false;
                    disable-tripwire-updates = false;
                };

                chunk-loading-advanced = {
                    auto-config-send-distance = true;
                    player-max-concurrent-chunk-generates = 0;
                    player-max-concurrent-chunk-loads = 0;
                };

                chunk-loading-basic = {
                    player-max-chunk-generate-rate = -1.0;
                    player-max-chunk-load-rate = 100.0;
                    player-max-chunk-send-rate = 75.0;
                };

                chunk-system = {
                    io-threads = -1;
                    worker-threads = -1;
                };

                collisions = {
                    enable-player-collisions = true;
                    send-full-pos-for-hard-colliding-entities = true;
                };

                commands = {
                    ride-command-allow-player-as-vehicle = false;
                    suggest-player-names-when-null-tab-completions = true;
                };

                console = {
                    enable-brigadier-completions = true;
                    enable-brigadier-highlighting = true;
                    has-all-permissions = false;
                };

                item-validation = {
                    book = {
                        author = 8192;
                        page = 16384;
                        title = 8192;
                    };
                    book-size = {
                        page-max = 2560;
                        total-multiplier = 0.98;
                    };
                    display-name = 8192;
                    lore-line = 8192;
                    resolve-selectors-in-books = false;
                };

                messages = {
                    kick = {
                        authentication-servers-down = "<lang:multiplayer.disconnect.authservers_down>";
                        connection-throttle = "Connection throttled! Please wait before reconnecting.";
                        flying-player = "<lang:multiplayer.disconnect.flying>";
                        flying-vehicle = "<lang:multiplayer.disconnect.flying>";
                    };
                    no-permission = "<red>I'm sorry, but you do not have permission to perform this command.\nPlease contact the server administrators if you believe that this is in error.";
                    use-display-name-in-quit-message = false;
                };

                misc = {
                    catchup-ticks = "default";
                    chat-threads = {
                        chat-executor-core-size = -1;
                        chat-executor-max-size = -1;
                    };
                    client-interaction-leniency-distance = "default";
                    compression-level = "default";
                    enable-nether = true;
                    load-permissions-yml-before-plugins = true;
                    max-joins-per-tick = 5;
                    max-tracking-combat-entries = 10240;
                    prevent-negative-villager-demand = false;
                    region-file-cache-size = 256;
                    strict-advancement-dimension-check = false;
                    use-alternative-luck-formula = false;
                    use-dimension-type-for-custom-spawners = false;
                    xp-orb-groups-per-area = "default";
                };

                packet-limiter = {
                    all-packets = {
                        action = "KICK";
                        interval = 7.0;
                        max-packet-rate = 500.0;
                    };
                    kick-message = "<red><lang:disconnect.exceeded_packet_rate>";
                    overrides = {
                        "minecraft:place_recipe" = {
                            action = "DROP";
                            interval = 4.0;
                            max-packet-rate = 5.0;
                        };
                    };
                };

                player-auto-save = {
                    max-per-tick = -1;
                    rate = -1;
                };

                proxies = {
                    bungee-cord = {
                        online-mode = true;
                    };
                    proxy-protocol = false;
                    velocity = {
                        enabled = true;
                        online-mode = true;
                        secret = config.sops.placeholder.velocity_secret;
                    };
                };

                scoreboards = {
                    save-empty-scoreboard-teams = true;
                    track-plugin-scoreboards = false;
                };

                spam-limiter = {
                    incoming-packet-threshold = 300;
                    recipe-spam-increment = 1;
                    recipe-spam-limit = 20;
                    tab-spam-increment = 1;
                    tab-spam-limit = 500;
                };

                spark = {
                    enable-immediately = false;
                    enabled = true;
                };

                time = {
                    affects-all-worlds = false;
                };

                unsupported-settings = {
                    allow-headless-pistons = false;
                    allow-permanent-block-break-exploits = false;
                    allow-piston-duplication = false;
                    allow-unsafe-end-portal-teleportation = false;
                    oversized-item-component-sanitizer = {
                        dont-sanitize = [ ];
                    };
                    perform-username-validation = true;
                    skip-tripwire-hook-placement-validation = false;
                    skip-vanilla-damage-tick-when-shield-blocked = false;
                    update-equipment-on-player-actions = true;
                };

                update-checker = {
                    enabled = true;
                };

                watchdog = {
                    early-warning-delay = 10000;
                    early-warning-every = 5000;
                };
            };
            paperGlobalYaml = (pkgs.formats.yaml { }).generate "paper-global.yml" paperConfig;

            luckPermsConfig = {
                server = "djomc";
                use-server-uuid-cache = true;
                enable-ops = false;
                allow-invalid-usernames = true;
                storage-method = "mariadb";
                data = {
                    address = "127.0.0.1:3306";
                    database = "luckperms";
                    username = "luckperms";
                    password = config.sops.placeholder.mariadb_luckperms;
                };
            };
            luckPermsYaml = (pkgs.formats.yaml { }).generate "config.yml" luckPermsConfig;

            customOreGenConf = {
                enable-stone-generator = true;
                enable-particle-effect = true;
                enable-sound-effect = true;

                generators = {
                    generator1 = {
                        blocks = [
                            "COBBLESTONE:58.0"
                            "TUFF:20.0"
                            "COAL_ORE:5.0"
                            "IRON_ORE:5.0"
                            "COPPER_ORE:5.0"
                            "REDSTONE_ORE:3.0"
                            "GOLD_ORE:2.0"
                            "DIAMOND_ORE:1.0"
                            "EMERALD_ORE:1.0"
                        ];
                        permission = "";
                    };
                };
                disabled-worlds = [
                    "world_nether"
                ];
            };
            customOreGenYaml = (pkgs.formats.yaml { }).generate "config.yml" customOreGenConf;

            essentialsConf = {
                "teleport-cooldown" = 30;
                "teleport-delay" = 5;
                "teleport-invulnerability" = 4;
                "teleport-to-center" = true;
                "starting-balance" = 100;
                "command-costs" = {
                    "tpa" = 5;
                };
                "currency-symbol" = "€";
                chat = {
                    format = "&2{PREFIX}{USERNAME}{SUFFIX}&r&2@{townyadvanced_town_tag_override_unformatted}:/{WORLDNAME}$ &f{MESSAGE}";
                };
            };
            essentialsYaml = (pkgs.formats.yaml { }).generate "config.yml" essentialsConf;
        in
        {
            sops.templates."paper-global.yml" = {
                content = builtins.readFile paperGlobalYaml;
                owner = "minecraft";
                group = "minecraft";
                mode = "0440";
            };
            sops.templates."luckperms-djomc.yml" = {
                content = builtins.readFile luckPermsYaml;
                owner = "minecraft";
                group = "minecraft";
                mode = "0440";
            };

            services.minecraft-servers.servers.djomc = {
                enable = true;
                package = pkgs.paperServers.paper-26_3; # .override { jre_headless = pkgs.openjdk25_headless; };

                symlinks = {
                    "server.properties" = serverPropertiesFile;
                    "config/paper-global.yml" = config.sops.templates."paper-global.yml".path;

                    "plugins/VaultUnlocked.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/ayRaM8J7/versions/qZgRzoYs/VaultUnlocked-2.20.3.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "Du3qFZFFnn4ycxW0OvqDShc8jCrjGzsjVYbTGWPfKaSmwO9Ljz/cdG4Vr9R+5Qwf+TWEVDtcLvfCqAE126ETag==";
                    };
                    "plugins/TreeFeller.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/YrkmSvXh/versions/bPFqoFvZ/TreeFeller-1.33.0.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "/C81NlZSlDU+iFN3WG9CZqAjgmupH0PkO60EonPnH28sSnSi2AF81yse8eki4kMkhlyQJ5eo4fzZZBn0KwBXoQ==";
                    };
                    "plugins/Towny.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/Vs77PB2W/versions/pra46LOM/Towny-0.103.2.0.jar?mr_download_reason=standalone&mr_game_version=26.2&mr_loader=paper";
                        sha512 = "aK++LBmmEdI2ZwWVnp0y3wpfiOZW0ejIM0wWato21v+lANsA/jmQrE5Ug3hqr7IMaG1dqtxVr64Led3esBOcLw==";
                    };
                    "plugins/TAB.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/gG7VFbG0/versions/HlsRTW5F/TAB%20v6.2.1.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "FG//HZRQZFmzJTLXB/EeVE2kSLfb/LFseppPuR23vovicrJ18zFeTCEiUpo6wwzMNEZU/AEzA2FWedapAge0HA==";
                    };
                    "plugins/Quickshop-Hikari.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/ijC5dDkD/versions/OxlW1jL5/QuickShop-Hikari-6.3.0.3.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "UlkjeqrADSHd1vlUxwi/xr1Xo1BZYLjq/9JU6nzKDYmZEZWm7E54GUv2fzBoAqfi3F3HghxHJKey4uWpJ95sZA==";
                    };
                    "plugins/PlaceholderAPI.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/lKEzGugV/versions/pIvQcXW8/PlaceholderAPI-2.12.3.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "8EjVW2M/2BbAji5Ecr1Up1/E0TU0aC5ud0VAglPS85Nwbv3DidEsos8o1NwDWpr92j7tns3lHH4zKDE5HZtkeQ==";
                    };
                    "plugins/ModernChatInjector.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/T6TZJYX4/versions/vRo0ydIQ/ModernChatInjector-2.0.0.jar?mr_download_reason=standalone&mr_game_version=26.2&mr_loader=paper";
                        sha512 = "+CMjsaHSDIqH7EpEvH8ClT2S7qq9tZthVkjP6GlIT6G/AOaPAvwbQrM5QjcG+r8m5dTTQnx+YB3XiG5wE8+BRQ==";
                    };
                    "plugins/LuckPerms.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/Vebnzrzj/versions/b0mk8uS6/LuckPerms-Bukkit-5.5.71.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha512 = "GIqR8KVD0jv9oyOF/KbbY9YeScikIr1FKiYL2cvGp9f+RQcRmen8qPPOQ8K0HuhP0xW9FUZFdwKP85UafU+rJw==";
                    };
                    "plugins/Towny-FlagWar.jar" = pkgs.fetchurl {
                        url = "https://github.com/TownyAdvanced/FlagWar/releases/download/0.8.1/FlagWar-0.8.1.jar";
                        sha512 = "62iKMMUHojTRO9qZwfrlmY4sn+0JC7MpYRSs3soneRSOtkb3LBiYUHBhjuvioNW2xvgUY/Gl/2AMS/LT2stgrA==";
                    };
                    "plugins/EssentialsXSpawn.jar" = pkgs.fetchurl {
                        url = "https://ci.ender.zone/job/EssentialsX/lastSuccessfulBuild/artifact/jars/EssentialsXSpawn-2.22.1-dev+28-f8724e2.jar";
                        sha256 = "1qy6ihdx071dn044y1qd23p1fwa4nbb69ipknbs794msqcp3yz3h";
                    };
                    "plugins/EssentialsXChat.jar" = pkgs.fetchurl {
                        url = "https://ci.ender.zone/job/EssentialsX/lastSuccessfulBuild/artifact/jars/EssentialsXChat-2.22.1-dev+28-f8724e2.jar";
                        sha256 = "0qdrcrkac9rxsj9zxqg01sb6aq34v214s6g67kxw07dwl3lvv823";
                    };
                    "plugins/EssentialsX.jar" = pkgs.fetchurl {
                        url = "https://ci.ender.zone/job/EssentialsX/lastSuccessfulBuild/artifact/jars/EssentialsX-2.22.1-dev+28-f8724e2.jar";
                        sha256 = "0aarv6mrj6918f3hjagqdk3k7n3jf9x0gg8nwn0mv920gkmiz2jv";
                    };
                    "plugins/CustomOreGen.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/WjzaSIyu/versions/AMUJ2fNz/CustomOreGen-1.3.40-SNAPSHOT.jar";
                        sha512 = "q+KUB3i/WU+HI9oHAwH0TZfPsgR2i/tLAcc8wdurKzG5YF59q8iEElyzIyAhUUbtVR8Amn9m1JrqwETaCDU0Jw==";
                    };
                    "plugins/BlueMap-Towny.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/Y6O9cRjl/versions/Se05hIu7/BlueMap-Towny-2.4.0.jar";
                        sha512 = "y871W0h9+EjT7DzXcn00BMlJ7BM/tfSH8YAIB1cfPbHxc5xE1FB5b/qZ/ClC9V1ao8k5sEq8aLuBJIapADm2/w==";
                    };
                    "plugins/BlueMap.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/swbUV1cr/versions/uHQIrUdf/bluemap-5.29-paper.jar";
                        sha512 = "6TYZjq9+qDQp4dCLjipUR901nAJS40EMs8wQGGDJM6vMBVRioRsDSk3Xe2mdpUAXQSrHNyiGD9i2imcsMtmSbA==";
                    };
                    "plugins/AuctionHouse.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/l4KUO1hq/versions/weHUInaI/AuctionHouse-1.1.4.jar";
                        sha512 = "6Imc18o32sxpONL2nM0YTBkvOOtitsm6QiGJ73U08fxOKveksXpW3Mos5uSMtcO9NxqCUaehch+jsrQsBGDrCA==";
                    };
                    "plugins/Towny-Quarters.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/nNbzZAAi/versions/FYS2lEqB/Quarters-1.0.9%2Bmaster%2Ba142820.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha256 = "0dxllcddrhvwgwpicbk5lls2ks2n4irf48nw353a64jxmrdny5bv";
                    };
                    "plugins/chunky.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/fALzjamp/versions/MdY6JATr/Chunky-Bukkit-1.5.3.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha256 = "1wrjmza8vai33inqjrbniw8a7nj4w65hidwiffakjsm961s2q3ak";
                    };
                    "plugins/viaversion.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/P1OZGk5p/versions/5WgnasGG/ViaVersion-5.12.1.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha256 = "0xjxd6nh61kbyc5fdz25w8ccalfizns0hbhnd6w8prwjv2pna4jm";
                    };
                    "plugins/viabackwards.jar" = pkgs.fetchurl {
                        url = "https://cdn.modrinth.com/data/NpvuJQoq/versions/dWw67APC/ViaBackwards-5.12.1.jar?mr_download_reason=standalone&mr_game_version=26.3&mr_loader=paper";
                        sha256 = "0ak1kn47k8vbf5g9bdxk7jm3i9qbxn9aq7bqc9wfmwfbb6jgfwnx";
                    };

                    "plugins/CustomOreGen/config.yml" = customOreGenYaml;
                    "plugins/Essentials/config.yml" = essentialsYaml;
                    "plugins/LuckPerms/config.yml" = config.sops.templates."luckperms-djomc.yml".path;
                };
            };
        };
}
