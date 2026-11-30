{ config, pkgs, ... }:

let 
    user = "sweatycircle439";
    home = config.users.users.${user}.home;
in
{
    imports = [
        ./sops.nix
    ];
    systemd.services.certify = {
        description = "obtain mTLS certificates";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        onSuccess = ["certify-nss.service" ];
        serviceConfig = {
            Type = "oneshot";
            StateDirectory = "certify";
            StateDirectoryMode = "0755";
        };
        path = with pkgs; [
            step-cli
            jq
            curl
            openssl
            coreutils
        ];
        script = ''
            rm -rf /var/lib/certify/*
            TOKEN=$(step ca token ${user} --provisioner mTLS --key ${./jwk.key} --ca-url https://ca.439te.ch --root ${./isrgrootx1.pem} --password-file ${config.sops.secrets.ca_jwk_pass.path})
            step certificate create /var/lib/certify/cert.csr --no-password --insecure --kty EC --curve P-256 --csr ${user} /var/lib/certify/cert.key
            curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr /var/lib/certify/cert.csr --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > /var/lib/certify/cert.json
            jq -r '.certChain[]' /var/lib/certify/cert.json > /var/lib/certify/cert.pem

            openssl pkcs12 -export -inkey /var/lib/certify/cert.key -in /var/lib/certify/cert.pem -name ${user} -passout pass: -out /var/lib/certify/cert.p12
            chown ${user} /var/lib/certify/cert.p12
        '';
    };
    systemd.services.certify-nss = {
        description = "import mTLS certificates into NSS database";
        serviceConfig = {
            Type = "oneshot";
            User = user;
        };
        path = with pkgs; [
            nssTools
            coreutils
        ];
        script = ''
            mkdir -p ${home}/.pki/nssdb
            [ -f ${home}/.pki/nssdb/cert9.db ] || certutil -N -d sql:${home}/.pki/nssdb --empty-password
            while certutil -d sql:${home}/.pki/nssdb -D -n ${user} >/dev/null; do :; done
            pk12util -d sql:${home}/.pki/nssdb -i /var/lib/certify/cert.p12 -W ""
        '';
    };
    systemd.timers.certify = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
            OnCalendar = "*-*-* 00,12:00:00";
            Persistent = true;
        };
    };
}
