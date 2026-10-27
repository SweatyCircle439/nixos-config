sudo --preserve-env=SSH_AUTH_SOCK nixos-rebuild --target-host root@192.168.1.177 switch --flake /etc/nixos#literate-waffle #--option sandbox false --option filter-syscalls false
