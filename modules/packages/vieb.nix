{
    inputs,
    ...
}:
{
    perSystem =
        { pkgs, lib, ... }:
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
                                rev = "39d2c1fe4f2586476df6eb8e85f0527ddc8c3d10";
                                hash = "sha256-u2LKKjqXV5Ac28vh4gN2RbKpxmfZ0cqEVxPaDUbuOsY=";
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
