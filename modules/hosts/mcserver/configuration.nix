# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
    inputs,
    self,
    ...
}:

{
    flake.nixosConfigurations.dc0n1 = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            self.nixosModules.host-dc0n1
            self.nixosModules.hardware-dc0n1
            self.nixosModules.forwarding-dc0n1
            self.nixosModules.db-dc0n1

            inputs.sops-nix.nixosModules.default
            inputs.nix-minecraft.nixosModules.minecraft-servers
            {
                nixpkgs.overlays = [
                    inputs.nix-minecraft.overlay
                ];
            }

            self.nixosModules.base-system
            self.nixosModules.wsvpn
            self.nixosModules.sops-dc0n1
            self.nixosModules.cdn
            self.nixosModules.caddy
            self.nixosModules.deploy
            self.nixosModules.ignis

            self.nixosModules.dc0n1-mc-proxy
            self.nixosModules.dc0n1-mc-djomc
            {
                services.minecraft-servers = {
                    enable = true;
                    eula = true;
                    openFirewall = false;
                };
            }
            self.nixosModules.dc0n1-caddy
        ];
    };

    flake.nixosModules.host-dc0n1 = { pkgs, ... }: {
        services.wsvpn = {
            enabled = true;
            mode = "server";
        };

        networking.hostName = "dc0n1"; # Define your hostname.

        nix.settings.require-sigs = false;

        services.logind.settings.Login.HandleLidSwitch = "ignore";
        services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";

        # Set your time zone.
        # time.timeZone = "Europe/Amsterdam";

        # Configure network proxy if necessary
        # networking.proxy.default = "http://user:password@proxy:port/";
        # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

        # Select internationalisation properties.
        # i18n.defaultLocale = "en_US.UTF-8";
        # console = {
        #   font = "Lat2-Terminus16";
        #   keyMap = "us";
        #   useXkbConfig = true; # use xkb.options in tty.
        # };

        # Enable the X11 windowing system.
        # services.xserver.enable = true;

        # Configure keymap in X11
        # services.xserver.xkb.layout = "us";
        # services.xserver.xkb.options = "eurosign:e,caps:escape";

        # Enable CUPS to print documents.
        # services.printing.enable = true;

        # Enable sound.
        # services.pulseaudio.enable = true;
        # OR
        # services.pipewire = {
        #   enable = true;
        #   pulse.enable = true;
        # };

        # Enable touchpad support (enabled default in most desktopManager).
        # services.libinput.enable = true;

        # Define a user account. Don't forget to set a password with ‘passwd’.
        users.users.sweatycircle439 = {
            isNormalUser = true;
            extraGroups = [
                "wheel"
                "networkmanager"
                "minecraft"
            ]; # Enable ‘sudo’ for the user.
            hashedPassword = "$6$XrgrbCp5PW5gouyn$1qm.eW4ah4MTGyvl/rHNz/uxUMrMyqWMoQ3AymKljj523ftrC1cAcxsfMAJN8adXyk8tJS.4ZgEMV86UKnyZX1";

            #packages = with pkgs; [
            #  tree
            #];
        };

        # programs.firefox.enable = true;

        # List packages installed in system profile.
        # You can use https://search.nixos.org/ to find more packages (and options).
        environment.systemPackages = with pkgs; [
            vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
            wget
            tmux
        ];

        # Some programs need SUID wrappers, can be configured further or are
        # started in user sessions.
        # programs.mtr.enable = true;
        # programs.gnupg.agent = {
        #   enable = true;
        #   enableSSHSupport = true;
        # };

        # List services that you want to enable:

        # Enable the OpenSSH daemon.
        services.openssh.enable = true;

        # Open ports in the firewall.
        networking.firewall.allowedTCPPorts = [
            22
            19132
            3306
            9000
            4321
        ];
        networking.firewall.allowedUDPPorts = [ 19132 ];
        # Or disable the firewall altogether.
        # networking.firewall.enable = false;

        # Copy the NixOS configuration file and link it from the resulting system
        # (/run/current-system/configuration.nix). This is useful in case you
        # accidentally delete configuration.nix.
        # system.copySystemConfiguration = true;

        # This option defines the first version of NixOS you have installed on this particular machine,
        # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
        #
        # Most users should NEVER change this value after the initial install, for any reason,
        # even if you've upgraded your system to a new NixOS release.
        #
        # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
        # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
        # to actually do that.
        #
        # This value being lower than the current NixOS release does NOT mean your system is
        # out of date, out of support, or vulnerable.
        #
        # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
        # and migrated your data accordingly.
        #
        # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
        system.stateVersion = "26.05"; # Did you read the comment?
    };
}
