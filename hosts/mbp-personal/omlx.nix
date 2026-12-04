{
  homeManager = {
    programs.opencode.settings = {
      "$schema" = "https://opencode.ai/config.json";
      providers.omlx = {
        name = "oMLX";
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "http://127.0.0.1:8000/v1";
          apiKey = "{file:~/.config/omlx/api-key}";
        };
        models = {
          ornith = {
            name = "Ornith 1.5 35B (6-bit)";
            modelID = "Ornith-1.5-35B-A3B-MLX-6bit";
            capabilities = {
              tools = true;
              input = [ "text" ];
              output = [ "text" ];
              reasoning.supported = true;
            };
            compatibility = {
              reasoningField = "reasoning_content";
              maxTokensField = "max_tokens";
            };
            limit = {
              context = 229376;
              output = 16384;
            };
          };
          qwen = {
            name = "Qwen3.8 27B (6-bit)";
            modelID = "Qwen3.8-27B-MLX-6bit";
            capabilities = {
              tools = true;
              input = [ "text" ];
              output = [ "text" ];
              reasoning.supported = true;
            };
            compatibility = {
              reasoningField = "reasoning_content";
              maxTokensField = "max_tokens";
            };
            limit = {
              context = 229376;
              output = 16384;
            };
          };
          gemma = {
            name = "Gemma 4 26B-A4B (6-bit)";
            modelID = "gemma-4-26b-a4b-it-6bit";
            capabilities = {
              tools = true;
              input = [ "text" ];
              output = [ "text" ];
              reasoning.supported = true;
            };
            compatibility = {
              reasoningField = "reasoning_content";
              maxTokensField = "max_tokens";
            };
            limit = {
              context = 229376;
              output = 16384;
            };
          };
        };
      };
    };
  };

  darwin.homebrew = {
    taps = [
      {
        name = "jundot/omlx";
        clone_target = "https://github.com/jundot/omlx";
        trusted = true;
      }
    ];
    # Homebrew builds the native Metal kernels using full Xcode.
    brews = [
      {
        name = "jundot/omlx/omlx";
        args = [ "with-custom-kernel" ];
        restart_service = "changed";
      }
    ];
  };
}
