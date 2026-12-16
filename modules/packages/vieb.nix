{
    inputs,
    self,
    ...
}:
{
    flake.lib.mkVieb =
        pkgs: system: scheme:
        inputs.wrappers.lib.wrapPackage {
            inherit pkgs;
            package = self.packages.${system}.vieb;
            flags = {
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
                                    mkFollowOutline = bg: "color-mix(in srgb, ${bg} 75%, ${scheme.base03})";
                                in
                                {
                                    css-imports.urls = [ "builtin:verticaltabsright.css" ];

                                    variables = {
                                        bg = scheme.base00;
                                        fg = scheme.base05;
                                        tab-background = scheme.base01;
                                        tab-suspended = scheme.base00;
                                        visible-tab = scheme.base02;
                                        tab-split = scheme.base0D;
                                        tab-audio = scheme.base09;
                                        tab-muted = scheme.base03;
                                        tab-muted-playing = scheme.base03;
                                        tab-crashed = scheme.base08;
                                        tab-unresponsive = "var(--tab-crashed)";
                                        tab-scrollbar = scheme.base02;
                                        container-background = "none";

                                        mode-normal-fg = scheme.base05;
                                        mode-normal-bg = "none";
                                        mode-command-fg = scheme.base09;
                                        mode-command-bg = "none";
                                        mode-insert-fg = scheme.base0B;
                                        mode-insert-bg = "none";
                                        mode-follow-fg = scheme.base08;
                                        mode-follow-bg = "none";
                                        mode-explore-fg = scheme.base0D;
                                        mode-explore-bg = "none";
                                        mode-search-fg = scheme.base0C;
                                        mode-search-bg = "none";
                                        mode-pointer-fg = scheme.base00;
                                        mode-pointer-bg = scheme.base05;
                                        mode-visual-fg = scheme.base05;
                                        mode-visual-bg = scheme.base02;

                                        url-default = scheme.base01;
                                        url-search = scheme.base0C;
                                        url-searchwords = scheme.base0A;
                                        url-url = scheme.base0D;
                                        url-suggest = scheme.base0F;
                                        url-file = scheme.base09;
                                        url-invalid = scheme.base08;

                                        follow-text = scheme.base00;
                                        follow-url-bg = scheme.base0D;
                                        follow-url-border = mkFollowOutline scheme.base0D;
                                        follow-url-hover = "${scheme.base0D}77";
                                        follow-click-bg = scheme.base0F;
                                        follow-click-border = mkFollowOutline scheme.base0F;
                                        follow-click-hover = "${scheme.base0C}77";
                                        follow-insert-bg = scheme.base0B;
                                        follow-insert-border = mkFollowOutline scheme.base0B;
                                        follow-insert-hover = "${scheme.base0B}77";
                                        follow-onclick-bg = scheme.base0A;
                                        follow-onclick-border = mkFollowOutline scheme.base0A;
                                        follow-onclick-hover = "${scheme.base0A}77";
                                        follow-media-bg = scheme.base08;
                                        follow-media-border = mkFollowOutline scheme.base08;
                                        follow-media-hover = "${scheme.base08}77";
                                        follow-image-bg = scheme.base08;
                                        follow-image-border = mkFollowOutline scheme.base08;
                                        follow-image-hover = "${scheme.base08}77";
                                        follow-other-bg = scheme.base04;
                                        follow-other-border = mkFollowOutline scheme.base04;
                                        follow-other-hover = "${scheme.base01}77";

                                        suggestions-border = scheme.base03;
                                        suggestions-bg = scheme.base01;
                                        suggestions-selected = scheme.base02;
                                        suggestions-searchwords = scheme.base0A;
                                        suggestions-url = scheme.base0D;
                                        suggestions-file = scheme.base09;

                                        notification-border = scheme.base03;
                                        notification-date = scheme.base04;
                                        notification-permission = scheme.base04;
                                        notification-dialog = "var(--notification-permission)";
                                        notification-error = scheme.base08;
                                        notification-warning = scheme.base0A;
                                        notification-info = scheme.base0D;
                                        notification-success = scheme.base0B;

                                        url-hover-fg = scheme.base00;
                                        url-hover-bg = scheme.base05;
                                        screenshot-highlight = scheme.base0C;
                                        screenshot-highlight-background = scheme.base00;

                                        link-color = scheme.base0D;
                                        link-underline = scheme.base0E;
                                        scrollbar-bg = scheme.base01;
                                        scrollbar-thumb = scheme.base02;
                                        button-disabled = scheme.base02;
                                        code-fg = scheme.base05;
                                        code-bg = scheme.base01;
                                        code-command = scheme.base0D;
                                        placeholder-text = scheme.base03;
                                        special-page-element-bg = scheme.base01;
                                        special-page-element-border = scheme.base03;
                                        input-unfocussed = scheme.base01;
                                        input-focussed = scheme.base02;
                                        download-progress-fg = scheme.base0D;
                                        download-progress-bg = scheme.base01;
                                        helppage-h1 = scheme.base0D;
                                        helppage-h2 = scheme.base0E;
                                        helppage-h3 = scheme.base0F;
                                        helppage-countable = scheme.base09;
                                        helppage-range-compat = scheme.base09;
                                        helppage-nativetheme-fg-light = scheme.base00;
                                        helppage-nativetheme-bg-light = scheme.base05;
                                        helppage-nativetheme-fg-dark = scheme.base05;
                                        helppage-nativetheme-bg-dark = scheme.base00;
                                        history-current-page-highlight = "var(--helppage-h1)";

                                        syntax-fg = "var(--fg)";
                                        syntax-bg = "var(--bg)";
                                        syntax-keyword = scheme.base0E;
                                        syntax-entity = scheme.base0F;
                                        syntax-constant = scheme.base09;
                                        syntax-string = scheme.base0B;
                                        syntax-variable = scheme.base08;
                                        syntax-comment = scheme.base03;
                                        syntax-entity-tag = scheme.base0E;
                                        syntax-markup-heading = scheme.base0D;
                                        syntax-markup-list = scheme.base08;
                                        syntax-markup-emphasis = scheme.base0A;
                                        syntax-markup-addition-fg = scheme.base05;
                                        syntax-markup-addition-bg = scheme.base0B;
                                        syntax-markup-deletion-fg = scheme.base05;
                                        syntax-markup-deletion-bg = scheme.base08;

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
                                            background = "${scheme.base05}33";
                                            border = "2px solid ${scheme.base0D}";
                                        };
                                        "#tabs" = {
                                            justify-content = "center";
                                            background = scheme.base00;
                                        };
                                        "#tabs .pinned" = {
                                            padding = "5px !important";
                                            border = "1px solid ${scheme.base03}";
                                            margin-left = "3px";
                                            margin-bottom = "3px";
                                        };
                                        "#tabs .pinned#current-tab" = {
                                            border = "1px solid ${scheme.base0D}";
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

    perSystem =
        {
            pkgs,
            lib,
            system,
            ...
        }:
        let
            vieb =
                (inputs.vieb-nix.packages.${system}.vieb.override {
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
                    filesToExclude = [ "bin/vieb" ];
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
    flake.nixosModules.vieb-default = { pkgs, config, ... }: {
        xdg.mime.defaultApplications = {
            "text/html" = "vieb.desktop";
            "x-scheme-handler/http" = "vieb.desktop";
            "x-scheme-handler/https" = "vieb.desktop";
            "x-scheme-handler/about" = "vieb.desktop";
            "x-scheme-handler/vieb" = "vieb.desktop";
            "x-scheme-handler/unknown" = "vieb.desktop";
        };
        environment.sessionVariables.BROWSER = "vieb";
        environment.systemPackages = [
            (self.lib.mkVieb pkgs pkgs.stdenv.hostPlatform.system config.lib.stylix.colors.withHashtag)
        ];
    };
}
