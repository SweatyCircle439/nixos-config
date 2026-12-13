{
    self,
    ...
}:

{
    perSystem = { pkgs, ... }: {
        packages.certify = pkgs.writeShellApplication {
            name = "certify";
            runtimeInputs = with pkgs; [
                step-cli
                jq
                curl
                openssl
                coreutils
                util-linux
                nssTools
                bash
            ];
            text = ''
                # !!! lang sh
                dir=/tmp/certify-$(uuidgen)
                owner=$1
                jwk_pass_file=$2
                user=''${3:-$owner}
                nssdb=''${4:-/home/$owner/.pki/nssdb}

                mkdir -p "$dir"
                TOKEN=$(step ca token "$owner" --provisioner mTLS --key ${./jwk.key} --ca-url https://ca.439te.ch --root ${./isrgrootx1.pem} --password-file "$jwk_pass_file")
                step certificate create "$dir/cert.csr" --no-password --insecure --kty EC --curve P-256 --csr "$user" ./cert.key
                curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr "$dir/cert.csr" --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > "$dir/cert.json"
                jq -r '.certChain[]' "$dir/cert.json" > ./cert.pem

                openssl pkcs12 -export -inkey ./cert.key -in ./cert.pem -name "$user" -passout pass: -out ./cert.p12
                chown "$owner" ./cert.p12
                rm -rf "$dir"

                if [[ "$nssdb" != "false" ]]; then
                    # shellcheck disable=SC2016
                    runuser -u "$user" -- bash -c '
                        mkdir -p "$1"
                        [[ -f "$1/cert9.db" ]] || certutil -N -d "sql:$1" --empty-password
                        while certutil -d "sql:$1" -D -n "$2" >/dev/null; do :; done
                        pk12util -d "sql:$1" -i ./cert.p12 -W ""
                    ' _ "$nssdb" "$user"
                fi
                # lang sh !!!
            '';
        };
    };

    flake.nixosModules.certify =
        { pkgs, config, lib, ... }:
        let
            cfg = config.services.certify;
        in
        {
            options.services.certify = {
                enable = lib.mkEnableOption "enable certify service";
                user = lib.mkOption {
                    type = lib.types.str;
                };
            };

            config = lib.mkIf cfg.enable {
                systemd.services.certify = {
                    description = "obtain mTLS certificates";
                    after = [ "network-online.target" ];
                    wants = [ "network-online.target" ];
                    serviceConfig = {
                        Type = "oneshot";
                        StateDirectory = "certify";
                        StateDirectoryMode = "0755";
                        WorkingDirectory = "/var/lib/certify";
                    };
                    path = [
                        self.packages.${pkgs.stdenv.hostPlatform.system}.certify
                    ];
                    script = ''
                        # !!! lang sh
                        (rm ./* || true)
                        certify ${cfg.user} ${config.sops.secrets.ca_jwk_pass.path}
                        # lang sh !!!
                    '';
                };
                systemd.timers.certify = {
                    wantedBy = [ "timers.target" ];
                    timerConfig = {
                        OnCalendar = "*-*-* 00,12:00:00";
                        Persistent = true;
                    };
                };
            };
        };
}
