{ config, pkgs, ... }:

{
    imports = [
        ./sops.nix
    ];
    systemd.services.certify = {
        description = "obtain mTLS certificates";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig.Type = "oneshot";
        path = with pkgs; [
            step-cli
            jq
            curl
        ];
        script = ''
            TOKEN=$(step ca token sweatycircle439 --provisioner mTLS --key ${./jwk.key} --ca-url https://ca.439te.ch --root ${./isrgrootx1.pem} --password-file ${config.sops.secrets.ca_jwk_pass.path})
            step certificate create /tmp/cert.csr --no-password --insecure --kty EC --curve P-256 --csr sweatycircle439 /tmp/cert.key
            curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr /tmp/cert.csr --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > /tmp/cert.json
            jq -r '.certChain[]' /tmp/cert.json > /tmp/cert.pem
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
