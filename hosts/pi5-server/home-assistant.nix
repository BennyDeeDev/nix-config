{
  nixos =
    { pkgs, ... }:
    {
      services.home-assistant = {
        enable = true;
        themes = [ pkgs.home-assistant-themes.catppuccin ];
        config = {
          default_config = { };

          homeassistant.auth_providers = [
            {
              type = "trusted_networks";
              trusted_networks = [
                "192.168.178.11/32"
                "192.168.178.27/32"
              ];
              trusted_users = {
                "192.168.178.11" = "83f2b0d4b9bf413e8161fc5acd3bbab5";
                "192.168.178.27" = "83f2b0d4b9bf413e8161fc5acd3bbab5";
              };
              allow_bypass_login = true;
            }
            { type = "homeassistant"; }
          ];
        };
        extraComponents = [
          "analytics"
          "default_config"
          "go2rtc"
          "google_translate"
          "matter"
          "met"
          "otbr"
          "radio_browser"
          "shopping_list"
          "thread"
          "gatus"
          "systemmonitor"
        ];

        customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
          auto-entities
          layout-card
        ];
      };

      my.restic.ha = {
        repository = "/mnt/nas/restic/ha-restic";
        paths = [ "/var/lib/hass" ];
        services = [ "home-assistant.service" ];
        mountPoint = "/mnt/nas/restic";
      };
    };
}
