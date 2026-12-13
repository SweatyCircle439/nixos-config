nix build .#benedisoft-iso
nix run nixpkgs#caligula -- burn result/iso/*.iso
