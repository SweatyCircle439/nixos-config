{
    lib,
    ...
}:

{
    flake.nixosModules.desktop = { pkgs, config, ... }: {
        # Enable the X11 windowing system.
        # services.xserver.enable = true;

        # Enable the Cinnamon Desktop Environment.
        # services.xserver.displayManager.lightdm.enable = true;
        security.polkit.enable = true;
        programs.sway.enable = true;
        # programs.hyprland.withUWSM = true;
        environment.pathsToLink = [
            "/share/xdg-desktop-portal"
            "/share/applications"
        ];
        programs.dconf.enable = true;
        # services.displayManager.defaultSession = "sway";

        # Configure keymap in X11
        services.xserver.xkb = {
            layout = "us";
            variant = "euro";
            options = "compose:caps";
        };

        # Enable CUPS to print documents.
        services.printing.enable = true;

        # Enable sound with pipewire.
        services.pulseaudio.enable = false;
        security.rtkit.enable = true;
        services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
            # If you want to use JACK applications, uncomment this
            # jack.enable = true;
        };

        fonts.packages = with pkgs; [
            nerd-fonts.departure-mono
            nerd-fonts.jetbrains-mono
        ];

        environment.systemPackages = with pkgs; [
            swayosd
        ];

        services.greetd = {
            enable = true;
            settings = {
                default_session = {
                    command = /* sh */ "${lib.getExe pkgs.tuigreet} --time --cmd sway --greeting \"{{ (~_~) }}\" --background doom";
                    user = "greeter";
                };
            };
        };
    };
}
