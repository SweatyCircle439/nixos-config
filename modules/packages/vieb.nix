{
    inputs,
    ...
}:
{
    perSystem =
        {
            pkgs,
            lib,
            system,
            ...
        }:
        let
            vieb =
                (inputs.vieb-nix.packages.${pkgs.stdenv.hostPlatform.system}.vieb.override {
                    electron = inputs.electron-castlabs.packages.x86_64-linux.default;
                }).overrideAttrs
                    (
                        finalAttrs: old: {
                            version = "13.0.0-dev";
                            src = pkgs.fetchFromGitHub {
                                owner = "Jelmerro";
                                repo = "vieb";
                                rev = "998ca2fbd1b60db000b35490fc2f2cd4363f162e";
                                hash = "sha256-1w2+6hMYYlBdrL+ydAuyN9id+yFKTNO3m5PNRCWJW7c=";
                            };
                            npmDeps = pkgs.fetchNpmDeps {
                                inherit (finalAttrs) src;
                                name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
                                hash = "sha256-b0GVFVjsktSee706xapYkGFZukx8z8GBV2nyyT3rr9c=";
                            };
                        }
                    );
            erwic =
                {
                    url,
                    name,
                    icon,
                }:
                inputs.wrappers.lib.wrapPackage {
                    inherit pkgs;
                    package = vieb.overrideAttrs (old: {
                        desktopItems = [
                            (pkgs.makeDesktopItem {
                                name = lib.strings.toLower name;
                                exec = "${lib.strings.toLower name} %U";
                                icon = icon;
                                desktopName = name;
                                genericName = name;
                                categories = [ "Network" ];
                            })
                        ];
                    });
                    binName = lib.strings.toLower name;
                    flags = {
                        "--erwic" = pkgs.writeTextFile {
                            name = "${name}.json";
                            text = builtins.toJSON {
                                name = name;
                                icon = icon;
                                apps = [
                                    {
                                        container = lib.strings.toLower name;
                                        url = url;
                                    }
                                ];
                            };
                        };
                        "--datafolder" = "$HOME/.browserData/${name}";
                        "--disable-quic" = true;
                        "--ozone-platform" = "wayland";
                    };
                    flagSeparator = "=";
                };
        in
        {
            packages.vieb = inputs.wrappers.lib.wrapPackage {
                inherit pkgs;
                package = vieb;
                flags = {
                    "--disable-quic" = true;
                    "--datafolder" = "$HOME/.browserData/main";
                    "--ozone-platform" = "wayland";
                    "--config-file" = pkgs.writeTextFile {
                        name = "viebrc";
                        text = ''
                            set redirecttohttp
                            set restoretabs=pinned
                            set dialogconfirm=show
                            set dialogprompt=show
                            colorscheme ${
                                (inputs.nix-css { system = system; } (
                                    let
                                        colors = {
                                            rosewater = "#f5e0dc";
                                            flamingo  = "#f2cdcd";
                                            pink      = "#f5c2e7";
                                            mauve     = "#cba6f7";
                                            red       = "#f38ba8";
                                            maroon    = "#eba0ac";
                                            peach     = "#fab387";
                                            yellow    = "#f9e2af";
                                            green     = "#a6e3a1";
                                            teal      = "#94e2d5";
                                            sky       = "#89dceb";
                                            sapphire  = "#74c7ec";
                                            blue      = "#89b4fa";
                                            lavender  = "#b4befe";
                                            text      = "#cdd6f4";
                                            subtext-1 = "#bac2de";
                                            subtext-0 = "#a6adc8";
                                            overlay-2 = "#9399b2";
                                            overlay-1 = "#7f849c";
                                            overlay-0 = "#6c7086";
                                            surface-2 = "#585b70";
                                            surface-1 = "#45475a";
                                            surface-0 = "#313244";
                                            base      = "#1e1e2e";
                                            mantle    = "#181825";
                                            crust     = "#11111b";
                                        };
                                    in
                                    {
                                        css-imports.urls = [ "builtin:verticaltabsright.css" ];

                                        variables = {
                                            bg = colors.base;
                                            fg = colors.text;
                                            tab-background = colors.base;
                                            tab-suspended = colors.crust;
                                            visible-tab = colors.surface-0;
                                            tab-split = colors.teal;
                                            tab-audio = colors.sky;
                                            tab-muted = colors.blue;
                                            tab-muted-playing = colors.sapphire;
                                            tab-crashed = colors.red;
                                            tab-unresponsive = "var(--tab-crashed)";
                                            tab-scrollbar = colors.sky;
                                            container-background = "none";

                                            mode-normal-fg = colors.text;
                                            mode-normal-bg = "none";
                                            mode-command-fg = colors.peach;
                                            mode-command-bg = "none";
                                            mode-insert-fg = colors.green;
                                            mode-insert-bg = "none";
                                            mode-follow-fg = colors.mauve;
                                            mode-follow-bg = "none";
                                            mode-explore-fg = colors.sky;
                                            mode-explore-bg = "none";
                                            mode-search-fg = colors.yellow;
                                            mode-search-bg = "none";
                                            mode-pointer-fg = colors.base;
                                            mode-pointer-bg = colors.text;
                                            mode-visual-fg = colors.base;
                                            mode-visual-bg = colors.blue;

                                            url-default = colors.overlay-0;
                                            url-search = colors.green;
                                            url-searchwords = colors.pink;
                                            url-url = colors.blue;
                                            url-suggest = colors.green;
                                            url-file = colors.yellow;
                                            url-invalid = colors.red;

                                            follow-text = colors.base;
                                            follow-url-bg = colors.sky;
                                            follow-url-border = colors.sapphire;
                                            follow-url-hover = "#7dd7";
                                            follow-click-bg = colors.red;
                                            follow-click-border = colors.maroon;
                                            follow-click-hover = "#d777";
                                            follow-insert-bg = colors.green;
                                            follow-insert-border = colors.teal;
                                            follow-insert-hover = "#7d77";
                                            follow-onclick-bg = colors.yellow;
                                            follow-onclick-border = colors.rosewater;
                                            follow-onclick-hover = "#dd77";
                                            follow-media-bg = colors.pink;
                                            follow-media-border = colors.mauve;
                                            follow-media-hover = "#77d7";
                                            follow-image-bg = colors.mauve;
                                            follow-image-border = colors.pink;
                                            follow-image-hover = "#d7d7";
                                            follow-other-bg = colors.overlay-1;
                                            follow-other-border = colors.crust;
                                            follow-other-hover = "#bbb7";

                                            suggestions-border = colors.surface-0;
                                            suggestions-bg = colors.mantle;
                                            suggestions-selected = colors.base;
                                            suggestions-searchwords = colors.mauve;
                                            suggestions-url = colors.sky;
                                            suggestions-file = colors.yellow;

                                            notification-border = colors.crust;
                                            notification-date = colors.subtext-0;
                                            notification-permission = colors.subtext-0;
                                            notification-dialog = "var(--notification-permission)";
                                            notification-error = colors.red;
                                            notification-warning = colors.peach;
                                            notification-info = colors.teal;
                                            notification-success = colors.green;

                                            url-hover-fg = colors.crust;
                                            url-hover-bg = "${colors.text}99";
                                            screenshot-highlight = colors.teal;
                                            screenshot-highlight-background = "#f907";

                                            link-color = colors.sky;
                                            link-underline = colors.blue;
                                            scrollbar-bg = colors.mantle;
                                            scrollbar-thumb = colors.surface-1;
                                            button-disabled = colors.overlay-0;
                                            code-fg = colors.text;
                                            code-bg = colors.crust;
                                            code-command = colors.peach;
                                            placeholder-text = colors.subtext-1;
                                            special-page-element-bg = colors.mantle;
                                            special-page-element-border = colors.surface-0;
                                            input-unfocussed = colors.crust;
                                            input-focussed = colors.mantle;
                                            download-progress-fg = colors.teal;
                                            download-progress-bg = colors.mantle;
                                            helppage-h1 = colors.peach;
                                            helppage-h2 = colors.yellow;
                                            helppage-h3 = colors.green;
                                            helppage-countable = colors.pink;
                                            helppage-range-compat = colors.pink;
                                            helppage-nativetheme-fg-light = colors.crust;
                                            helppage-nativetheme-bg-light = colors.text;
                                            helppage-nativetheme-fg-dark = colors.text;
                                            helppage-nativetheme-bg-dark = colors.crust;
                                            history-current-page-highlight = "var(--helppage-h1)";

                                            syntax-fg = "var(--fg)";
                                            syntax-bg = "var(--bg)";
                                            syntax-keyword = colors.red;
                                            syntax-entity = colors.mauve;
                                            syntax-constant = colors.blue;
                                            syntax-string = colors.sky;
                                            syntax-variable = colors.peach;
                                            syntax-comment = colors.subtext-0;
                                            syntax-entity-tag = colors.green;
                                            syntax-markup-heading = colors.blue;
                                            syntax-markup-list = colors.yellow;
                                            syntax-markup-emphasis = colors.subtext-1;
                                            syntax-markup-addition-fg = colors.green;
                                            syntax-markup-addition-bg = colors.overlay-0;
                                            syntax-markup-deletion-fg = colors.red;
                                            syntax-markup-deletion-bg = colors.overlay-0;

                                            failedload-main-bg = "var(--tab-background)";

                                            filebrowser-main-bg = "var(--failedload-main-bg)";
                                            filebrowser-dir = "var(--suggestions-file)";
                                            filebrowser-file = "var(--suggestions-url)";
                                            filebrowser-breadcrumb = "var(--suggestions-url)";
                                            filebrowser-error = "var(--notification-error)";
                                        };

                                        rules = { 
                                            "#app #pointer" = {
                                                animation = "none";
                                                # background = "${colors.text}33";
                                                border = "2px solid ${colors.text}";
                                            };
                                            "#tabs" = {
                                                justify-content = "center";
                                                background = colors.crust;
                                            };
                                            "#tabs .pinned" = {
                                                padding = "5px !important";
                                                border = "1px solid ${colors.text}";
                                                margin-left = "3px";
                                                margin-bottom = "3px";
                                            };
                                        };
                                    }
                                )).bundle
                            }/main.css
                        '';
                    };
                };
                flagSeparator = "=";
            };
            packages.spotify = erwic {
                url = "https://open.spotify.com";
                name = "Spotify";
                icon = pkgs.fetchurl {
                    url = "https://storage.googleapis.com/pr-newsroom-wp/1/2023/05/Spotify_Primary_Logo_RGB_Green.png";
                    hash = "sha256-GT7289I22poeHimRv0SnWggvs8mSVcnuybR+pfZkE/E=";
                };
            };
        };
    flake.nixosModules.vieb-default = {
        xdg.mime.defaultApplications = {
            "text/html" = "vieb.desktop";
            "x-scheme-handler/http" = "vieb.desktop";
            "x-scheme-handler/https" = "vieb.desktop";
            "x-scheme-handler/about" = "vieb.desktop";
            "x-scheme-handler/vieb" = "vieb.desktop";
            "x-scheme-handler/unknown" = "vieb.desktop";
        };
        environment.sessionVariables.BROWSER = "vieb";
    };
}
