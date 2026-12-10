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
                                            bg = colors.mantle;
                                            fg = colors.text;
                                            tab-background = colors.base;
                                            tab-suspended = colors.crust;
                                            visible-tab = colors.surface-0;
                                            tab-split = colors.green;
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

                                            notification-border = "#111";
                                            notification-date = "#aaa";
                                            notification-permission = "#aaa";
                                            notification-dialog = "var(--notification-permission)";
                                            notification-error = "#f33";
                                            notification-warning = "#fd0";
                                            notification-info = "#0cf";
                                            notification-success = "#3f3";

                                            url-hover-fg = "#000";
                                            url-hover-bg = "#fff9";
                                            screenshot-highlight = "#f90";
                                            screenshot-highlight-background = "#f907";

                                            link-color = "#0cf";
                                            link-underline = "#059";
                                            scrollbar-bg = "#444";
                                            scrollbar-thumb = "#bbb9";
                                            button-disabled = "#999";
                                            code-fg = "#fff";
                                            code-bg = "#111";
                                            code-command = "#f88";
                                            placeholder-text = "#ccc";
                                            special-page-element-bg = "#444";
                                            special-page-element-border = "#222";
                                            input-unfocussed = "#666";
                                            input-focussed = "#aaa";
                                            download-progress-fg = "#ccc";
                                            download-progress-bg = "#666";
                                            helppage-h1 = "#d33";
                                            helppage-h2 = "#f76";
                                            helppage-h3 = "#fb9";
                                            helppage-countable = "#fc0";
                                            helppage-range-compat = "#fc0";
                                            helppage-nativetheme-fg-light = "#aaa";
                                            helppage-nativetheme-bg-light = "#fff";
                                            helppage-nativetheme-fg-dark = "#666";
                                            helppage-nativetheme-bg-dark = "#000";
                                            history-current-page-highlight = "var(--helppage-h1)";

                                            syntax-fg = "var(--fg)";
                                            syntax-bg = "var(--bg)";
                                            syntax-keyword = "#f77";
                                            syntax-entity = "#daf";
                                            syntax-constant = "#8cf";
                                            syntax-string = "#adf";
                                            syntax-variable = "#fa5";
                                            syntax-comment = "#89a";
                                            syntax-entity-tag = "#8e8";
                                            syntax-markup-heading = "#27e";
                                            syntax-markup-list = "#fc6";
                                            syntax-markup-emphasis = "#cde";
                                            syntax-markup-addition-fg = "#bfb";
                                            syntax-markup-addition-bg = "#041";
                                            syntax-markup-deletion-fg = "#fdd";
                                            syntax-markup-deletion-bg = "#600";

                                            failedload-main-bg = "var(--tab-background)";

                                            filebrowser-main-bg = "var(--failedload-main-bg)";
                                            filebrowser-dir = "var(--suggestions-file)";
                                            filebrowser-file = "var(--suggestions-url)";
                                            filebrowser-breadcrumb = "var(--suggestions-url)";
                                            filebrowser-error = "var(--notification-error)";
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
