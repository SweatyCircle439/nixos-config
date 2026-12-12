{
    inputs,
    ...
}:
{
    perSystem = { pkgs, ... }: {
        packages.git =
            (inputs.wrappers.wrapperModules.git.apply {
                inherit pkgs;
                settings = {
                    user = {
                        email = "sweatycircle439@439te.ch";
                        name = "SweatyCircle439";
                    };
                    push.autoSetupRemote = "current";
                };
            }).wrapper;
    };
}
