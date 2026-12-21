{
    self,
    inputs,
    ...
}:

{
    flake.homeModules.desktop =
        {
            lib,
            pkgs,
            config,
            ...
        }:

        let
            mod = "Mod4";

            submenu =
                items: repeat:
                let
                    conf = (
                        pkgs.writeText "config.yaml" (
                            lib.generators.toYAML { } {
                                anchor = "top-right";
                                font = "${config.stylix.fonts.monospace.name} 10.5";
                                background = config.lib.stylix.colors.withHashtag.base00;
                                color = config.lib.stylix.colors.withHashtag.base0B;
                                border = config.lib.stylix.colors.withHashtag.base03;
                                separator = ">";
                                corner_r = 0;
                                padding = 10;
                                border_width = 1;
                                margin_right = 10;
                                margin_top = 10;
                                menu =
                                    if repeat then
                                        map (item: {
                                            cmd = "sh -c \"${item.cmd} ; $SELF\"";
                                            desc = item.desc;
                                            key = item.key;
                                        }) items
                                    else
                                        items;
                            }
                        )
                    );
                in
                lib.getExe (
                    inputs.wrappers.lib.wrapPackage {
                        inherit pkgs;
                        package = pkgs.wlr-which-key;
                        runtimeInputs = [
                            config.stylix.fonts.monospace.package
                            pkgs.coreutils
                        ];
                        args = [
                            conf
                        ];
                        preHook = ''
                            # !!! lang sh
                            export SELF="$0";
                            export PID="$$";
                            sh -c "sleep 2; kill $PID" &
                            # lang sh !!!
                        '';
                    }
                );
            menu = items: repeat: "exec ${submenu items repeat}";
            system = pkgs.stdenv.hostPlatform.system;
            shift = lib.replaceStrings (lib.stringToCharacters "1234567890") (
                lib.stringToCharacters "!@#$%^&*()"
            );
        in
        {
            wayland.windowManager.sway.enable = true;
            wayland.windowManager.sway.config = {
                keybindings = {
                    "${mod}+space" = menu [
                        {
                            cmd = "vieb";
                            desc = "Vieb";
                            key = "f";
                        }
                        {
                            cmd = lib.getExe pkgs.kitty;
                            desc = "Kitty";
                            key = "q";
                        }
                        {
                            desc = "Media";
                            key = "m";
                            submenu = [
                                {
                                    cmd = lib.getExe self.packages.${system}.spotify;
                                    desc = "Spotify";
                                    key = "s";
                                }
                            ];
                        }
                        {
                            desc = "Games";
                            key = "g";
                            submenu = [
                                {
                                    cmd = "steam";
                                    desc = "Steam";
                                    key = "s";
                                }
                                {
                                    cmd = "prismlauncher";
                                    desc = "Minecraft";
                                    key = "m";
                                }
                                {
                                    cmd = "flatpak run org.vinegarhq.Sober";
                                    desc = "Roblox";
                                    key = "r";
                                }
                            ];
                        }
                    ] false;
                    "${mod}+s" = menu [
                        {
                            cmd = submenu [
                                {
                                    cmd = "swayosd-client --output-volume raise";
                                    desc = "Volume up";
                                    key = "k";
                                }
                                {
                                    cmd = "swayosd-client --output-volume lower";
                                    desc = "Volume down";
                                    key = "j";
                                }
                            ] true;
                            key = "s";
                            desc = "+Sound";
                        }
                        {
                            submenu = [
                                {
                                    cmd = "systemctl suspend";
                                    desc = "Suspend";
                                    key = "s";
                                }
                                {
                                    cmd = "shutdown now";
                                    desc = "Shut down";
                                    key = "q";
                                }
                                {
                                    cmd = "reboot";
                                    desc = "Reboot";
                                    key = "r";
                                }
                                {
                                    cmd = "swaylock";
                                    desc = "Lock";
                                    key = "l";
                                }
                                {
                                    cmd = "swaylock -f ; swaymsg exec \"systemctl suspend\"";
                                    desc = "Lock + Suspend";
                                    key = "L";
                                }
                            ];
                            key = "p";
                            desc = "Power";
                        }
                    ] false;
                    "${mod}+w" = menu (
                        [
                            {
                                key = "d";
                                desc = "Kill window";
                                cmd = "swaymsg kill";
                            }
                            {
                                key = "w";
                                desc = "Next workspace";
                                cmd = "swaymsg workspace next_on_output";
                            }
                            {
                                key = "b";
                                desc = "Previous workspace";
                                cmd = "swaymsg workspace prev_on_output";
                            }
                            {
                                key = "W";
                                desc = "Move to next workspace";
                                cmd = "swaymsg move to workspace next_on_output ; swaymsg workspace next_on_output";
                            }
                            {
                                key = "B";
                                desc = "Move to previous workspace";
                                cmd = "swaymsg move to workspace prev_on_output ; swaymsg workspace prev_on_output";
                            }
                            {
                                key = "h";
                                desc = "Move 1 window left";
                                cmd = "swaymsg focus left";
                            }
                            {
                                key = "j";
                                desc = "Move 1 window down";
                                cmd = "swaymsg focus down";
                            }
                            {
                                key = "k";
                                desc = "Move 1 window up";
                                cmd = "swaymsg focus up";
                            }
                            {
                                key = "l";
                                desc = "Move 1 window right";
                                cmd = "swaymsg focus right";
                            }
                            {
                                key = "H";
                                desc = "Move window left";
                                cmd = "swaymsg move left";
                            }
                            {
                                key = "J";
                                desc = "Move window down";
                                cmd = "swaymsg move down";
                            }
                            {
                                key = "K";
                                desc = "Move window up";
                                cmd = "swaymsg move up";
                            }
                            {
                                key = "L";
                                desc = "Move window right";
                                cmd = "swaymsg move right";
                            }
                        ]
                        ++ lib.genList (i: {
                            key = toString (i + 1);
                            desc = "Workspace ${toString (i + 1)}";
                            cmd = "swaymsg workspace ${toString (i + 1)}";
                        }) 9
                        ++ lib.genList (i: {
                            key = shift (toString (i + 1));
                            desc = "Move to workspace ${toString (i + 1)}";
                            cmd = "swaymsg move to workspace ${toString (i + 1)} ; swaymsg workspace ${toString (i + 1)}";
                        }) 9
                    ) false;
                    "${mod}+shift+r" = "reload";
                };
                startup = [
                    { command = "swayosd-server"; }
                    { command = "waybar"; }
                ];
                input = {
                    "type:touchpad" = {
                        tap = "enabled";
                        natural_scroll = "enabled";
                        dwt = "disabled";
                        click_method = "clickfinger";
                        tap_button_map = "lrm";
                    };
                };
                bars = [ ];
            };
            wayland.windowManager.sway.extraConfig = ''
                default_border pixel 2
            '';
            programs.kitty.enable = true;
            programs.btop.enable = true;
            programs.btop.settings = {
                vim_keys = true;
                graph_symbol = "tty";
            };
            programs.yazi.enable = true;
            programs.opencode.enable = true;
            programs.swaylock.enable = true;
            programs.swaylock.package = pkgs.swaylock-effects;
            programs.swaylock.settings = {
                clock = true;
                timestr = "%H:%M";
                datestr = "%a, %d %b";

                # fade-in = 0.1;
            };
            programs.waybar.enable = true;
            programs.waybar.style = ''
                @import "${
                    (inputs.nix-css { system = system; } (
                        let
                            scheme = config.lib.stylix.colors.withHashtag;
                        in
                        {
                            rules = {
                                "#workspaces" = {
                                    background-color = scheme.base01;
                                };
                            };
                        }
                    )).bundle
                }/main.css";
            '';
        };
}
