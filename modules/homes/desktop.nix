{
    self,
    ...
}:

{
    flake.homeModules.desktop =
        { lib, pkgs, ... }:

        let
            mod = "SUPER";

            mkBind = key: action: {
                _args = [
                    (builtins.concatStringsSep " + " key)
                    (lib.generators.mkLuaInline action)
                ];
            };
            mkMonitor = output: x: y: scale: {
                _args = [
                    {
                        output = output;
                        mode = "preferred";
                        position = "${toString x}x${toString y}";
                        scale = toString scale;
                    }
                ];
            };
            mkConfig = configuration: [
                {
                    _args = [ configuration ];
                }
            ];

            dspExec = cmd: "hl.dsp.exec_cmd(\"${cmd}\")";
            dspFocusWorkspace = ws: "hl.dsp.focus({ workspace = ${toString ws} })";
            dspFocusDirection = dir: "hl.dsp.focus({ direction = \"${dir}\" })";
            dspMoveToWorkspace = ws: "hl.dsp.window.move({ workspace = ${toString ws} })";
            dspSetMaster = "hl.dsp.layout(\"swapwithmaster\")";
            dspClose = "hl.dsp.window.close()";
        in
        {
            stylix.targets.hyprland.enable = false;
            stylix.targets.hyprlock.enable = false;
            # home.pointerCursor = {
            #     gtk.enable = true;
            #     package = pkgs.bibata-cursors;
            #     name = "Bibate-Modern-Classic";
            #     size = 16;
            # };
            # gtk = {
            #     enable = true;
            #     theme = {
            #         package = pkgs.flat-remix-gtk;
            #         name = "Flat-Remix-GTK-Grey-Darkest";
            #     };

            #     iconTheme = {
            #         package = pkgs.adwaita-icon-theme;
            #         name = "Adwaita";
            #     };

            #     font = {
            #         name = "JetBrainsMono Nerd Font";
            #         size = 11;
            #     };
            # };
            # dconf.enable = true;
            # dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
            xdg.portal = {
                enable = true;
                extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
                config.hyprland = {
                    default = [
                        "hyprland"
                        "gtk"
                    ];
                };
            };
            wayland.windowManager.sway.enable = true;
            wayland.windowManager.sway.config = {
                "Mod4+space" = "exec = ${lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.applications}";
            };
            wayland.windowManager.hyprland.settings = {
                config = mkConfig {
                    general = {
                        gaps_in = 2;
                        gaps_out = 5;
                        border_size = 1;
                        layout = "master";
                    };
                    master = {
                        mfact = 0.6;
                    };
                    animations.enabled = false;
                    decoration = {
                        shadow.enabled = false;
                        blur.enabled = false;
                    };
                    input = {
                        natural_scroll = true;
                    };
                    cursor = {
                        inactive_timeout = 0.01;
                    };
                };
                monitor = [
                    (mkMonitor "eDP-1" 0 0 1)
                ];
                bind = [
                    (mkBind [ mod "F" ] (dspExec "vieb"))
                    (mkBind [ mod "Q" ] (dspExec "ghostty"))
                    (mkBind [ mod "H" ] (dspFocusDirection "left"))
                    (mkBind [ mod "J" ] (dspFocusDirection "down"))
                    (mkBind [ mod "K" ] (dspFocusDirection "up"))
                    (mkBind [ mod "L" ] (dspFocusDirection "right"))
                    (mkBind [ mod "I" ] dspSetMaster)
                    (mkBind [ mod "D" ] dspClose)
                    (mkBind [ mod "RETURN" ] (dspExec "hyprlock"))
                    (mkBind [ "XF86AudioRaiseVolume" ] (dspExec "swayosd-client --output-volume raise"))
                    (mkBind [ "XF86AudioLowerVolume" ] (dspExec "swayosd-client --output-volume lower"))
                    (mkBind [ "XF86AudioMute" ] (dspExec "swayosd-client --output-volume mute-toggle"))
                ]
                ++ (
                    # workspaces
                    # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
                    builtins.concatLists (
                        builtins.genList (
                            i:
                            let
                                ws = i + 1;
                            in
                            [
                                (mkBind [ mod "code:1${toString i}" ] (dspFocusWorkspace ws))
                                (mkBind [ mod "SHIFT" "code:1${toString i}" ] (dspMoveToWorkspace ws))
                            ]
                        ) 9
                    )
                );
                on = {
                    _args = [
                        "hyprland.start"
                        (lib.generators.mkLuaInline ''
                            function()
                                hl.exec_cmd("swayosd-server")
                            end
                        '')
                    ];
                };
            };
            # programs.hyprlock.enable = true;
            # programs.hyprlock.settings = {
            #     general = {
            #         hide_cursor = true;
            #         ignore_empty_input = true;
            #     };
            #     animations.enabled = false;
            #     input-field = [
            #         {
            #             size = "200, 50";
            #             position = "0, -80";
            #             monitor = "";
            #             dots_center = true;
            #             fade_on_empty = false;
            #             font_color = "rgb(255, 255, 255)";
            #             inner_color = "rgb(0, 0, 0)";
            #             outer_color = "rgb(255, 255, 255)";
            #             outline_thickness = 1;
            #             shadow_passes = 0;
            #         }
            #     ];
            # };
        };
}
