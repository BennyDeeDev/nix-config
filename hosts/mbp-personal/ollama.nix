{
  homeManager = {
    services.ollama = {
      enable = true;
      host = "0.0.0.0";
      environmentVariables.OLLAMA_NO_CLOUD = "1";
    };
  };
}
