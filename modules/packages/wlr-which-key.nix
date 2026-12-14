{
    inputs,
    self,
    ...
}:

{
    perSystem =
        { pkgs, lib, system, ... }:
        let
            menu = items: inputs.wrappers.lib.wrapPackage {
                inherit pkgs;
                package = pkgs.wlr-which-key;
                args = [
                    (pkgs.writeText "config.yaml" (lib.generators.toYAML {} {
                        anchor = "bottom-right";
                        menu = items;
                    }))
                ];
            };
        in
        {
            packages.applications = menu [
                {
                    cmd = lib.getExe self.packages.${system}.vieb;
                    desc = "Launch Vieb";
                    key = "f";
                }
                {
                    cmd = lib.getExe pkgs.foot;
                    desc = "Launch Foot";
                    key = "q";
                }
            ];
        };
}
