{ ... }: {
  services.microsocks = {
    enable = true;
    ip = "10.0.0.99";
    port = 1080;
  };
}
