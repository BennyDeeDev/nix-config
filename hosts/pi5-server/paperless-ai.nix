{
  nixos = {
    # Use the upstream image until Paperless-AI is available in nixpkgs.
    virtualisation.oci-containers = {
      backend = "podman";
      containers.paperless-ai = {
        image = "docker.io/clusterzx/paperless-ai:4.8.3@sha256:ffcdf8b3e82400b5541bf5183e6f9f3924b9b143cf7e0d8b5c217f3de266af98";
        environment = {
          PAPERLESS_AI_HOST = "0.0.0.0";
          PAPERLESS_AI_PORT = "3000";
          PAPERLESS_AI_URL = "https://docs.benjaminderksen.com";
          PAPERLESS_AI_ARCHIVE = "builtin";
          AI_PROVIDER = "ollama";
          OLLAMA_API_URL = "http://192.168.178.33:11434";
          TRUST_PROXY = "1";
          TZ = "Europe/Berlin";
        };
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
