set -euo pipefail

SECRETS=$(sops decrypt --output-type json secrets.yaml)
export AWS_ACCESS_KEY_ID=$(nix run nixpkgs#jq -- -r '.garage_sweatycircle439_id' <<< "$SECRETS")
export AWS_SECRET_ACCESS_KEY=$(nix run nixpkgs#jq -- -r '.garage_sweatycircle439_secret' <<< "$SECRETS")
export AWS_DEFAULT_REGION=garage
export AWS_ENDPOINT_URL=https://cdn.439te.ch
OUT=$(nix build ".#nixosConfigurations.dc0n1.config.system.build.toplevel" --no-link --print-out-paths)
nix copy --to "s3://nix?endpoint=cdn.439te.ch&region=garage&scheme=https&secret-key=$HOME/nixos-config/cache.key.pem&compression=zstd" "$OUT" 
printf '%s' "$OUT" | aws --endpoint-url "https://cdn.439te.ch" s3 cp - "s3://nix/deploy/dc0n1"

sudo curl --cert /var/lib/certify/cert.pem --key /var/lib/certify/cert.key https://dc0n1.439te.ch/api/hooks/deploy
