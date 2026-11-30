{
    pkgs,
    lib,
    ...
}:

let
    user = "nixos";
    hashedPassword = "$6$XrgrbCp5PW5gouyn$1qm.eW4ah4MTGyvl/rHNz/uxUMrMyqWMoQ3AymKljj523ftrC1cAcxsfMAJN8adXyk8tJS.4ZgEMV86UKnyZX1";
    interface = "wlan0";
    hostname = "literate-waffle";
in
{
    nixpkgs.hostPlatform = "aarch64-linux";
    nixpkgs.buildPlatform = "x86_64-linux";

    nixpkgs.config.allowUnsupportedSystem = true;
    imports = [
        ../../networks/Benedictus.nix
        ../../networks/DJOAMERSFOORT.nix
    ];

    boot = {
        kernelPackages = pkgs.linuxKernel.packages.linux_rpi3;

        initrd = {
            includeDefaultModules = false;
            availableKernelModules = lib.mkForce [
                "mmc_block"
                "ext4"
                "xhci_pci"
                "usbhid"
                "usb_storage"
            ];
        };

        loader = {
            grub.enable = false;
            generic-extlinux-compatible.enable = true;
        };
    };

    fileSystems = {
        "/" = {
            device = "/dev/disk/by-label/NIXOS_SD";
            fsType = "ext4";
            options = [ "noatime" ];
        };
    };

    networking = {
        hostName = hostname;
        wireless = {
            enable = true;
            interfaces = [ interface ];
        };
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

    environment.systemPackages = with pkgs; [ vim ];

    services.openssh.enable = true;

    users = {
        mutableUsers = false;
        users."${user}" = {
            isNormalUser = true;
            hashedPassword = hashedPassword;
            extraGroups = [ "wheel" ];
        };
    };

    hardware.enableRedistributableFirmware = true;
    system.stateVersion = "23.11";
}
