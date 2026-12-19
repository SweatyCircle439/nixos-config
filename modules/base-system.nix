{
    flake.nixosModules.base-system = {
        nix.settings.experimental-features = [
            "nix-command"
            "flakes"
        ];
        # Use the systemd-boot EFI boot loader.
        # boot.loader.systemd-boot.enable = true;
        # boot.loader.systemd-boot.configurationLimit = 50;
        boot.loader.grub = {
            enable = true;
            device = "nodev";
            efiSupport = true;
        };
        boot.loader.efi.canTouchEfiVariables = true;

        networking.networkmanager.enable = true;
        networking.nameservers = [
            "1.1.1.1"
            "9.9.9.9"
        ];

        # Set your time zone.
        time.timeZone = "Europe/Amsterdam";

        # Select internationalisation properties.
        i18n.defaultLocale = "en_US.UTF-8";

        i18n.extraLocaleSettings = {
            LC_ADDRESS = "nl_NL.UTF-8";
            LC_IDENTIFICATION = "nl_NL.UTF-8";
            LC_MEASUREMENT = "nl_NL.UTF-8";
            LC_MONETARY = "nl_NL.UTF-8";
            LC_NAME = "nl_NL.UTF-8";
            LC_NUMERIC = "nl_NL.UTF-8";
            LC_PAPER = "nl_NL.UTF-8";
            LC_TELEPHONE = "nl_NL.UTF-8";
            LC_TIME = "nl_NL.UTF-8";
        };

        services.avahi = {
            enable = true;
            nssmdns4 = true;
            publish = {
                enable = true;
                addresses = true;
                workstation = true;
            };
        };

        services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";
        programs.nix-ld.enable = true;

        powerManagement.cpuFreqGovernor = "performance";
    };
}
