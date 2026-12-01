{
  profiles,
  sopsModule,
}:

let
  ollama = import ./ollama.nix;
in
{
  darwin = {
    home-manager = {
      extraSpecialArgs = {
        nixConfig = "/Users/benjaminderksen/Repos/nix-config";
        flakeHost = "mbp-personal";
      };
      users.benjaminderksen = {
        imports = [
          profiles.apps.homeManager
          profiles.terminal.homeManager
          profiles.macos.homeManager
          sopsModule.homeManager
          ollama.homeManager
        ];

        home.stateVersion = "26.05";
        my.sops.yubikeyIdentity = "AGE-PLUGIN-YUBIKEY-19TEYVQ5ZLFFEFYSGZHTZ3";
      };
    };
  };
}
