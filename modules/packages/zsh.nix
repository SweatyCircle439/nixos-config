{
    inputs,
    ...
}:

{
    perSystem = { pkgs, ... }: {
        packages.zsh =
            (inputs.wrappers.wrapperModules.zsh.apply {
                inherit pkgs;
                extraPackages = with pkgs; [
                    oh-my-posh
                ];
                settings = {
                    keyMap = "vicmd";
                    autocd = true;
                    integrations = {
                        # fzf.enable = true;
                        # oh-my-posh.enable = true;
                        pay-respects.enable = true;
                        zoxide.enable = true;
                    };

                    completion.enable = true;
                    autoSuggestions.enable = true;

                    history.share = true;

                    env = {
                        EDITOR = "vim";
                        KEYTIMEOUT = "1";
                    };
                };
                extraRC = ''
                    eval "$(oh-my-posh init zsh --config ${pkgs.oh-my-posh}/share/oh-my-posh/themes/lambdageneration.omp.json)"
                '';
            }).wrapper;
    };
}
