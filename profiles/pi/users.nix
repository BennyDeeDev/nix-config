{
  nixos =
    { pkgs, config, ... }:
    {
      sops.secrets."benjamin-password" = {
        sopsFile = ../../secrets/shared.yaml;
        neededForUsers = true;
      };

      users.users.benjamin = {
        isNormalUser = true;
        shell = pkgs.zsh;
        extraGroups = [ "wheel" ];
        hashedPasswordFile = config.sops.secrets."benjamin-password".path;
        openssh.authorizedKeys.keys = [
          # desktop
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHW2qr7cup1ALuIpnhUoJP8dLjv/yhGfuh/1Vni2lSbd"
          # mbp-personal
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO9DnOaZ6usJVuiYRpenaAERU4VIPrR9J9f/PMdZPI+t"
        ];
      };
    };
}
