{
  nixos = {
    # Use the upstream image until Paperless-AI is available in nixpkgs.
    virtualisation.oci-containers = {
      backend = "podman";
      containers.paperless-ai = {
        image = "docker.io/clusterzx/paperless-ai:4.8.2@sha256:0a69d31e2f9451c342bc53ee1c5bd7bf09da7516427c3da5554d97a49e1c67c0";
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
