{
    inputs,
    self,
    ...
}:
let
    ghostty-base = {
        font-family = "JetBrainsMono Nerd Font";
    };
in
{
    perSystem =
        { system, lib, pkgs, ... }:
        let
            ghostty = (inputs.wrappers.wrapperModules.ghostty.apply {
                inherit pkgs;
                settings = ghostty-base // { };
            }).wrapper;
            mkGApp =
                command: options:
                inputs.wrappers.lib.wrapPackage (
                    options
                    // {
                        inherit pkgs;
                        package = ghostty;

                        flags = {
                            "-e" = lib.getExe command;
                        };
                    }
                );
        in
        {
            packages.ghostty = ghostty;
            packages.gvim = mkGApp self.packages.${system}.vim {
                binName = "gvim";
            };
            packages.gyazi = mkGApp pkgs.yazi {
                binName = "gyazi";
                env = {
                    EDITOR = lib.getExe self.packages.${system}.gvim;
                };
            };
        };
}
