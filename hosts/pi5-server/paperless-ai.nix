{
  nixos =
    { config, ... }:
    {
      sops.secrets."omlx-api-key" = { };
      sops.templates."paperless-ai-env" = {
        content = ''
          CUSTOM_API_KEY=${config.sops.placeholder."omlx-api-key"}
        '';
        restartUnits = [ "podman-paperless-ai.service" ];
      };

      # Use the upstream image until Paperless-AI is available in nixpkgs.
      virtualisation.oci-containers = {
        backend = "podman";
        containers.paperless-ai = {
          image = "docker.io/clusterzx/paperless-ai:4.9.1@sha256:465869dd1a2803cbae9da8f383d903c2a4f30fcebffc470abbfdd612ecae9359";
          environment = {
            PAPERLESS_AI_HOST = "0.0.0.0";
            PAPERLESS_AI_PORT = "3000";
            PAPERLESS_AI_URL = "https://docs.benjaminderksen.com";
            PAPERLESS_AI_ARCHIVE = "builtin";
            AI_PROVIDER = "custom";
            CUSTOM_BASE_URL = "http://192.168.178.33:8000/v1";
            TRUST_PROXY = "1";
            TZ = "Europe/Berlin";
          };
          environmentFiles = [ config.sops.templates."paperless-ai-env".path ];
          ports = [ "127.0.0.1:3000:3000" ];
          volumes = [ "/var/lib/paperless-ai:/app/data" ];
          extraOptions = [
            "--cap-drop=ALL"
            "--security-opt=no-new-privileges"
          ];
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/paperless-ai 0700 root root -"
      ];

      my.restic.paperless-ai = {
        repository = "/mnt/nas/restic/paperless-ai-restic";
        paths = [ "/var/lib/paperless-ai" ];
        services = [ "podman-paperless-ai.service" ];
        mountPoint = "/mnt/nas/restic";
      };
    };
}
