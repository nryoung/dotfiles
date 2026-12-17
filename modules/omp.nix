{ lib, config, pkgs, inputs, ... }: {
  programs.omp = {
    enable = true;
    package = pkgs.omp;
    settings = {
      symbolPreset = "nerd";
      composer.shape = "band";
      theme.dark = "titanium";
      setupVersion = 3;
      modelRoles = { };
      skills.enabled = true;
      skills.customDirectories = [ "${config.home.homeDirectory}/.kiro/skills" ];
      input.confirmInterrupt = true;
      memory.backend = "mnemopi";
    };
  };
  # Custom provider config for omp (separate from settings/config.yml)
  home.file.".omp/agent/models.yml".text = builtins.toJSON {
    providers = {
      homeserver = {
        baseUrl = "http://10.0.0.99:11434/v1";
        api = "openai-completions";
        auth = "none";
        models = [
          {
            id = "qwen4-merged";
            name = "Qwen4 Merged (Home)";
            contextWindow = 65536;
            maxTokens = 8192;
          }
          {
            id = "gemma4-12b";
            name = "Gemma 4 12B (Home)";
            contextWindow = 32768; # match m.ctx
            maxTokens = 4096;
          }
        ];
      };
    };
  };
}
