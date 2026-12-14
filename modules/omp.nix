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
    };
  };
}
