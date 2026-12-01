path: username: inputs:

{
    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = inputs;
        users.${username} = path;
    };
}
