# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
    inputs,
    self,
    ...
}:

{
    flake.nixosConfigurations.jeoma = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            self.nixosModules.host-jeoma
            self.nixosModules.hardware-jeoma
            (import ../../../lib/nixos-home.nix ../../../homes/jeoma/home.nix "sweatycircle439" inputs)

            inputs.sops-nix.nixosModules.default
            inputs.home-manager.nixosModules.default

            self.nixosModules.base-system
            self.nixosModules.wsvpn
            self.nixosModules.certify
            self.nixosModules.sops-jeoma
        ];
    };

    flake.nixosModules.host-jeoma = { pkgs, ... }: {
        #  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

        networking.hostName = "jeoma"; # Define your hostname.
        # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

        # Configure network proxy if necessary
        # networking.proxy.default = "http://user:password@proxy:port/";
        # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

        # Enable networking
        #  networking.networkmanager.wifi.powersave = false;

        networking.dhcpcd.extraConfig = ''
            nohook resolv.conf
        '';

        #networkmanager.dns = "none";

        # Enable the X11 windowing system.
        services.xserver.enable = true;

        # Enable the Cinnamon Desktop Environment.
        # services.xserver.displayManager.lightdm.enable = true;
        programs.hyprland.enable = true;
        environment.pathsToLink = [
            "/share/xdg-desktop-portal"
            "/share/applications"
        ];
        programs.dconf.enable = true;
        services.displayManager.defaultSession = "hyprland";
        programs.ssh.startAgent = true;

        # Enable the KDE Desktop Environment.
        services.displayManager.sddm.enable = true;
        # services.desktopManager.plasma6.enable = false;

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

        # Enable touchpad support (enabled default in most desktopManager).
        # services.libinput.enable = true;

        # Define a user account. Don't forget to set a password with ‘passwd’.
        users.groups.plugdev = { };

        #programs.zsh = {
        #    enable = true;
        #    promptInit = ''
        #        autoload -U colors && colors
        #        setopt prompt_subst
        #        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
        #        [[ ! -f /etc/p10k.zsh ]] || source /etc/p10k.zsh
        #        #source /etc/devcontainers.zsh-theme
        #    '';
        #};
        #environment.etc."devcontainers.zsh-theme".source = ../../zsh/devcontainers.zsh-theme;
        # environment.etc."p10k.zsh".source = ../../../zsh/p10k.zsh;

        users.users."sweatycircle439" = {
            shell = self.packages.${pkgs.stdenv.hostPlatform.system}.zsh;
            isNormalUser = true;
            description = "SweatyCircle439";
            extraGroups = [
                "networkmanager"
                "wheel"
                "dialout"
                "plugdev"
                "docker"
            ];
            hashedPassword = "$6$XrgrbCp5PW5gouyn$1qm.eW4ah4MTGyvl/rHNz/uxUMrMyqWMoQ3AymKljj523ftrC1cAcxsfMAJN8adXyk8tJS.4ZgEMV86UKnyZX1";
            packages =
                let
                    zen-browser =
                        import
                            (builtins.fetchTarball {
                                url = "https://github.com/youwen5/zen-browser-flake/archive/master.tar.gz";
                                sha256 = "0bfzn0616by638djkvhwv69glnrbfbvk2n5ba11hy9nhc632ddbq";
                            })
                            {
                                inherit pkgs;
                            };
                in
                with pkgs;
                [
                    thunderbird
                    obsidian
                    zen-browser.default
                    jetbrains.webstorm
                    linux-wallpaperengine
                    bitwarden-desktop
                    libreoffice
                    kicad
                    termius
                    #pkgs.mcpelauncher-ui-qt
                    vscode
                    rustup
                    jetbrains.rust-rover
                    probe-rs-tools
                    jetbrains.clion
                    freecad
                    prismlauncher
                    vlc
                    ghostty
                    jetbrains.idea
                    jetbrains.datagrip
                    chromium
                    (inputs.vieb-nix.packagesFunc pkgs).vieb
                    spotify
                ];
        };

        services.udev.packages = [
            pkgs.probe-rs-tools
        ];
        services.udev.extraRules = ''
            SUBSYSTEM=="usb", ATTR{idVendor}=="2e8a", ATTR{idProduct}=="000c", MODE="0660", GROUP="plugdev"
        '';

        # Install firefox.
        #programs.firefox.enable = true;
        programs.steam = {
            enable = true;
            extraCompatPackages = with pkgs; [
                proton-ge-bin
            ];
        };

        # Allow unfree packages
        nixpkgs.config.allowUnfree = true;

        # List packages installed in system profile.
        # You can use https://search.nixos.org/ to find more packages (and options).
        environment.systemPackages = with pkgs; [
            self.packages.x86_64-linux.vim
            wget
            git
            gh
            pkgs.bun
            rclone
            python3
            nodejs
            cmake
            gnumake
            gcc-arm-embedded
            gcc
            platformio
            docker
            fuse2
            sops
            minio-client
            fzf
            ripgrep
            bat
            nil
            nixfmt
            nixd
        ];

        #  boot.extraModprobeConfig = ''
        #    options iwlwifi power_save=0 11n_disable=1
        #  '';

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
        services.flatpak.enable = true;
        services.wsvpn.enable = true;
        services.certify = {
            enable = true;
            user = "sweatycircle439";
        };

        virtualisation.docker.enable = true;

        programs.fuse.userAllowOther = true;

        services.open-webui = {
            enable = true;
            port = 8080;
            environment = {
                OLLAMA_BASE_URL = "http://127.0.0.1:11434";
            };
        };

        services.ollama = {
            enable = true;
            #    package = pkgs.ollama-cuda;
        };

        fonts.packages = with pkgs; [
            nerd-fonts.departure-mono
            nerd-fonts.jetbrains-mono
        ];

        # Open ports in the firewall.
        # networking.firewall.allowedTCPPorts = [ ... ];
        # networking.firewall.allowedUDPPorts = [ ... ];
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
