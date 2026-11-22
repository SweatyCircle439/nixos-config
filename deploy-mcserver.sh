set -euo pipefail

OUT=$(nix build ".#nixosConfigurations.dc0n1.config.system.build.toplevel" --no-link --print-out-paths)
nix copy --to "s3://nix?endpoint=cdn.439te.ch&region=garage&scheme=https&secret-key=$HOME/nixos-config/cache.key.pem&compression=zstd" "$OUT" 
printf '%s' "$OUT" | aws --endpoint-url "https://cdn.439te.ch" s3 cp - "s3://nix/deploy/dc0n1"

#sudo --preserve-env=SSH_AUTH_SOCK nixos-rebuild --target-host sweatycircle439@dc0n1.local --sudo --ask-sudo-password switch --flake /home/sweatycircle439/nixos-config#mcserver
