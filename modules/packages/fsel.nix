{
    inputs,
    ...
}:

{
    perSystem =
        { system, pkgs, ... }:
        {
            packages.fsel = inputs.wrappers.lib.wrapPackage {
                inherit pkgs;
                package = inputs.fsel.packages.${system}.default;
                runtimeInputs = with pkgs; [ uwsm ];
                flags = {
                    "--uwsm" = true;
                    "-c" = (pkgs.formats.toml { }).generate "fsel.toml" {
                    };
                };
            };
        };
}
