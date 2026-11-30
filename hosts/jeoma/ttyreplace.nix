{
    pkgs,
    ...
}:

{
    systemd.services."getty@tty2".enable = false;
    systemd.services."autovt@tty2".enable = false;
    environment.etc."tty-vim/tty-vim.sh" = {
        enable = true;
        source = pkgs.writeShellScript "tty-vim.sh" ''
            while true; do
                ${pkgs.sudo}/bin/sudo -iu sweatycircle439 /etc/profiles/per-user/sweatycircle439/bin/vim
            done
        '';
    };
    systemd.services.tty-vim = {
        enable = true;
        serviceConfig.Type = "simple";
        description = "Vim on tty2";
        after = [
            "systemd-user-sessions.service"
            "plymouth-quit-wait.service"
            "getty-pre.target"
        ];
        before = [ "getty.target" ];
        wantedBy = [ "multi-user.target" ];

        script = ''
            ${pkgs.kmscon}/bin/kmscon --vt 2 --no-switchvt --font-name "JetBrainsMono Nerd Font Mono" --no-mouse --font-size 12 --login "/etc/tty-vim/tty-vim.sh"
        '';
    };
}
