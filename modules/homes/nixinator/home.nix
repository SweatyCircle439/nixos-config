{
    self,
    ...
}:

{
    flake.homeConfigurations.nixinator = {
        home.stateVersion = "26.05";
        imports = [
            self.homeModules.desktop
        ];
    };
}
