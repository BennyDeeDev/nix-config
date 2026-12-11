{
  nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      users.users.kiosk = {
        isNormalUser = true;
        description = "Kiosk display session";
        home = "/home/kiosk";
        createHome = true;
        hashedPassword = "!";
      };

      programs.firefox = {
        enable = true;
        autoConfig = ''
          lockPref("layout.css.devPixelsPerPx", "1.5");
        '';
      };

      services.cage = {
        enable = true;
        restartIfChanged = true;
        user = "kiosk";
        program = pkgs.writeShellScript "firefox-kiosk" ''
          dashboard='http://[::1]:8123/nixos-lovelace/infrastructure'
          ${lib.getExe pkgs.curl} --globoff --noproxy '*' --fail --silent --show-error \
            --output /dev/null --max-time 3 --retry 30 --retry-connrefused \
            --retry-delay 2 --retry-max-time 90 "$dashboard" || exit 1
          exec ${lib.getExe config.programs.firefox.finalPackage} --kiosk "$dashboard"
        '';
      };

      # Ignore HDMI remote pointers without affecting touch or real mice.
      services.udev.extraRules = ''
        ACTION=="add|change", SUBSYSTEM=="input", ENV{ID_INPUT_POINTINGSTICK}=="1", ENV{ID_PATH}=="platform-107c701400.hdmi|platform-107c706400.hdmi", ENV{LIBINPUT_IGNORE_DEVICE}="1"
      '';

      systemd.services = {
        "autovt@tty1".enable = false;
        "cage-tty1".serviceConfig.SupplementaryGroups = [ "input" ];
      };
    };
}
